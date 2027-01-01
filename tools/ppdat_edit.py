#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""ppdat_edit.py - PvZ2 4.3.42 pp.dat (RTON) 编解码、查看与离线修改工具。

功能：
  * 完整标准 RTON v1 解码/编码（保留原始类型、字符串池、RTID/Binary 原样载荷、
    数组容量与提前终止符、0xBC 布尔载荷、浮点位模式；无修改时字节级往返一致）。
  * pp.dat 容器加解密：10 00 + Rijndael(24 字节块, 256 位密钥) CBC + ZeroPadding。
  * PlayerInfo 货币语义：g=钻石总数（Pvz2NumberCrypt 加密），gg=免费/赠送钻（明文），
    c=金币（Pvz2NumberCrypt 加密）；付费钻 = g - gg。
  * 安全原地修改：默认先备份再原子替换，修改后回读校验；也可 --out 写新文件。
  * 只处理本地离线副本，不调用 adb，不接触设备。

重要更正：4.3.42 / RTON v21 存档中的 g、c 不是旧 1.7.5 事实里误判的简单 `值 << 13`，
而是 Pvz2NumberCrypt 位重排：encrypt(v) = ROL32(v, 13) ^ 0x1A000。
因此 106496 是 encrypt(0)（真实值 0），不是 13；18407424 是 encrypt(2250)（2250 金币）。
详见 work/research/saveedit.md。
"""

from __future__ import annotations

import argparse
import copy
import datetime as _dt
import hashlib
import json
import os
import re
import stat
import struct
import sys
import tempfile
from dataclasses import dataclass, field
from pathlib import Path
from typing import Any, Iterable, Optional

# =============================================================================
# 常量 / 异常 / 基础工具
# =============================================================================

PP_HEADER = b"\x10\x00"
PP_PASSWORD = b"com_popcap_pvz2_magento_product_2013_05_05"
PP_BLOCK = 24
PP_KEY = hashlib.md5(PP_PASSWORD).hexdigest().encode("ascii")  # 32 字节 ASCII hex
PP_IV = PP_KEY[4:28]  # 24 字节
RTON_MAGIC = b"RTON"
RTON_FOOTER = b"DONE"
AUTH_MAX = 0x7FFFFFFF


class PpDatError(Exception):
    """pp.dat / 编辑相关的可预期错误。"""


class RtonError(PpDatError):
    """RTON 数据格式错误。"""


class RtonEditError(PpDatError):
    """RTON 字段编辑错误。"""


def sha256_hex(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def parse_int_text(text: str, *, nonnegative: bool = False, unsigned32: bool = False) -> int:
    s = text.strip().replace("_", "").replace(",", "")
    try:
        value = int(s, 0)
    except ValueError as exc:
        raise PpDatError(f"无效整数: {text!r}") from exc
    if nonnegative and value < 0:
        raise PpDatError(f"数值不能为负: {value}")
    if unsigned32 and not (0 <= value <= 0xFFFFFFFF):
        raise PpDatError(f"数值超出 uint32 范围: {value}")
    if value < -(1 << 63) or value > (1 << 64) - 1:
        raise PpDatError(f"数值超出 64 位整数范围: {value}")
    return value


def _as_s32(v: int) -> int:
    v &= 0xFFFFFFFF
    return v - 0x100000000 if v & 0x80000000 else v


def _as_s64(v: int) -> int:
    v &= 0xFFFFFFFFFFFFFFFF
    return v - 0x10000000000000000 if v & 0x8000000000000000 else v


def _rol32(v: int, n: int) -> int:
    v &= 0xFFFFFFFF
    return ((v << n) | (v >> (32 - n))) & 0xFFFFFFFF


# =============================================================================
# Pvz2NumberCrypt（与 Pvz2Tool Pvz2NumberCrypt.kt 逐位一致）
# =============================================================================

_NC_IARR = (13, 12, 15, 14, 9, 8, 11, 10, 5, 4, 7, 6, 1, 0, 3, 2)


def nc_encrypt(real: int) -> int:
    """真实值 -> 存档内 32 位密文（以无符号 0..2^32-1 返回）。

    与 Kotlin 参考实现等价：ROL32(real, 13) ^ 0x1A000。
    real 允许范围 0..2^31-1（游戏按有符号 int32 使用）。
    """
    if isinstance(real, bool) or not isinstance(real, int):
        raise PpDatError(f"Pvz2NumberCrypt 只接受整数: {real!r}")
    if real < 0 or real > AUTH_MAX:
        raise PpDatError(f"数值超出 0..{AUTH_MAX}（游戏有符号 int32 显示范围）: {real}")
    return _rol32(real, 13) ^ 0x1A000


def nc_decrypt(stored: int) -> int:
    """存档内 32 位值（允许负数）-> 真实值（带符号 int32 结果）。"""
    j = stored & 0xFFFFFFFF
    j2 = (j >> 13) & 0xF
    j5 = ((j >> 17) << 4) + _NC_IARR[j2] + ((j & 0x1FFF) << 19)
    if j5 >= 0x80000000:
        j5 -= 0x100000000
    return j5


def nc_encrypt_signed(real: int) -> int:
    return _as_s32(nc_encrypt(real))


# =============================================================================
# pp.dat 容器（Rijndael / 24 字节块 / CBC / ZeroPadding）
# =============================================================================

def _make_rijndael():
    try:
        from py3rijndael import RijndaelCbc, ZeroPadding
    except ImportError as exc:  # pragma: no cover
        raise PpDatError(
            "缺少 py3rijndael 依赖，请先运行: python -m pip install py3rijndael"
        ) from exc
    return RijndaelCbc(PP_KEY, PP_IV, ZeroPadding(PP_BLOCK), PP_BLOCK)


def decrypt_rt_bytes(ciphertext: bytes) -> bytes:
    if len(ciphertext) == 0 or len(ciphertext) % PP_BLOCK != 0:
        raise PpDatError(
            f"密文长度 {len(ciphertext)} 不是 {PP_BLOCK} 的正整数倍，不是合法 pp.dat"
        )
    return _make_rijndael().decrypt(ciphertext)


def encrypt_rt_bytes(plain: bytes) -> bytes:
    return _make_rijndael().encrypt(plain)


def encrypt_pp(plain: bytes) -> bytes:
    """RTON 明文（含 RTON..DONE）-> 完整 pp.dat（10 00 + 密文）。"""
    if not plain.startswith(RTON_MAGIC) or not plain.endswith(RTON_FOOTER):
        raise PpDatError("RTON 明文缺少 RTON 头或 DONE 尾")
    ct = encrypt_rt_bytes(plain)
    return PP_HEADER + ct


def decrypt_pp(raw: bytes) -> bytes:
    """完整 pp.dat -> RTON 明文（去掉 10 00 头与 ZeroPadding）。"""
    if len(raw) < 2 + PP_BLOCK or raw[:2] != PP_HEADER:
        raise PpDatError(
            f"文件头不是 10 00（实际 {raw[:2].hex() or '空'}）；本工具只处理 PvZ2 加密 pp.dat"
        )
    return decrypt_rt_bytes(raw[2:])


# =============================================================================
# RTON 编解码（标准 RTON v1，无损）
# =============================================================================

ZERO_INT_TAGS = {
    0x09: 0x08,  # sbyte zero
    0x0B: 0x0A,  # byte zero
    0x11: 0x10,  # int16 zero
    0x13: 0x12,  # uint16 zero
    0x21: 0x20,  # int32 zero
    0x27: 0x26,  # uint32 zero
    0x41: 0x40,  # int64 zero
    0x47: 0x46,  # uint64 zero
}
ZERO_FLOAT_TAGS = {0x23: 0x22, 0x43: 0x42}
FIXED_INT_TAGS = {0x08, 0x0A, 0x10, 0x12, 0x20, 0x26, 0x40, 0x46}
VARINT_INT_TAGS = {0x24, 0x25, 0x28, 0x44, 0x45, 0x48}
INT_TAGS = FIXED_INT_TAGS | VARINT_INT_TAGS | set(ZERO_INT_TAGS)
FLOAT_TAGS = {0x22, 0x42} | set(ZERO_FLOAT_TAGS)
STRING_TAGS = {0x81, 0x82, 0x90, 0x91, 0x92, 0x93}
SPECIAL_TOKEN_TAGS = {0x02, 0x83, 0x84, 0x87}

TAG_NAMES = {
    0x00: "bool_false", 0x01: "bool_true", 0x02: "null",
    0x08: "int8", 0x09: "int8_zero", 0x0A: "uint8", 0x0B: "uint8_zero",
    0x10: "int16", 0x11: "int16_zero", 0x12: "uint16", 0x13: "uint16_zero",
    0x20: "int32", 0x21: "int32_zero", 0x22: "float32", 0x23: "float32_zero",
    0x24: "varint32", 0x25: "zigzag32", 0x26: "uint32", 0x27: "uint32_zero", 0x28: "uvarint32",
    0x40: "int64", 0x41: "int64_zero", 0x42: "float64", 0x43: "float64_zero",
    0x44: "varint64", 0x45: "zigzag64", 0x46: "uint64", 0x47: "uint64_zero", 0x48: "uvarint64",
    0x81: "str", 0x82: "str_utf8", 0x83: "rtid", 0x84: "rtid0", 0x85: "object",
    0x86: "array", 0x87: "binary", 0x90: "pool_str", 0x91: "pool_ref",
    0x92: "pool_utf8", 0x93: "pool_utf8_ref", 0xBC: "bool_bc",
    0xFD: "array_begin", 0xFE: "array_end", 0xFF: "object_end",
}


@dataclass
class StrToken:
    tag: int
    kind: str  # string / null / rtid / binary
    text: Optional[str]
    raw: bytes = b""  # 原始 tag 之后的载荷（未修改时逐字节回放）
    pool: Optional[str] = None
    ref_index: Optional[int] = None
    declared_chars: Optional[int] = None
    declared_bytes: Optional[int] = None
    original_text: Optional[str] = None
    dirty: bool = False
    start: int = -1
    end: int = -1

    def __post_init__(self):
        if self.original_text is None:
            self.original_text = self.text


@dataclass
class Node:
    tag: int
    kind: str  # bool / int / float / string / null / rtid / binary / object / array
    value: Any = None
    raw: bytes = b""
    token: Optional[StrToken] = None
    props: list = field(default_factory=list)  # [(StrToken, Node)]
    items: list = field(default_factory=list)  # [Node]
    capacity: int = 0
    early: bool = False
    dirty: bool = False
    start: int = -1
    end: int = -1


@dataclass
class RtonDocument:
    version: int
    root: Node
    plain: bytes = b""


def _decode_text(raw: bytes) -> str:
    try:
        return raw.decode("utf-8")
    except UnicodeDecodeError:
        return raw.decode("latin-1")


class _RtonReader:
    def __init__(self, data: bytes):
        self.data = bytes(data)
        self.pos = 0
        self.pool_ascii: list = []
        self.pool_utf8: list = []

    def rb(self, n: int) -> bytes:
        if n < 0 or self.pos + n > len(self.data):
            raise RtonError(
                f"RTON 截断: 偏移 {self.pos:#x} 需要 {n} 字节，仅剩 {len(self.data) - self.pos}"
            )
        b = self.data[self.pos:self.pos + n]
        self.pos += n
        return b

    def u8(self) -> int:
        return self.rb(1)[0]

    def u32(self) -> int:
        return struct.unpack("<I", self.rb(4))[0]

    def uvar(self) -> int:
        value = 0
        shift = 0
        for _ in range(10):
            b = self.u8()
            value |= (b & 0x7F) << shift
            if b < 0x80:
                return value
            shift += 7
        raise RtonError(f"varint 过长（偏移 {self.pos:#x}）")

    def svar32(self) -> int:
        return _as_s32(self.uvar())

    def svar64(self) -> int:
        return _as_s64(self.uvar())

    def zigzag32(self) -> int:
        u = self.uvar() & 0xFFFFFFFF
        return (u >> 1) ^ -(u & 1)

    def zigzag64(self) -> int:
        u = self.uvar() & 0xFFFFFFFFFFFFFFFF
        return (u >> 1) ^ -(u & 1)

    def _varstring(self) -> str:
        n = self.uvar()
        return _decode_text(self.rb(n))

    def _rtid_text(self) -> str:
        sub = self.u8()
        if sub == 0:
            return "RTID(0)"
        if sub == 1:
            v2 = self.svar32(); v1 = self.svar32(); x = self.u32()
            return f"RTID({v1}.{v2}.{x:08x}@)"
        if sub == 2:
            self.svar32(); s = self._varstring(); v2 = self.svar32(); v1 = self.svar32(); x = self.u32()
            return f"RTID({v1}.{v2}.{x:08x}@{s})"
        if sub == 3:
            self.svar32(); s2 = self._varstring(); self.svar32(); s1 = self._varstring()
            return f"RTID({s1}@{s2})"
        raise RtonError(f"未知 RTID 子类型 {sub:#x}（偏移 {self.pos - 1:#x}）")

    def _binary_text(self) -> str:
        subtype = self.u8()
        enc = self._varstring()
        length = self.uvar()
        return f"$BINARY(\"{enc}\", {length}; subtype={subtype})"

    def read_token(self, tag: int, start: int, *, is_key: bool = False) -> StrToken:
        if tag == 0x00 and is_key:
            return StrToken(tag, "null", "*", b"", start=start, end=self.pos)
        if tag == 0x02:
            return StrToken(tag, "null", "*" if is_key else None, b"", start=start, end=self.pos)
        if tag == 0x84:
            return StrToken(tag, "rtid", "RTID(0)", b"", start=start, end=self.pos)
        if tag == 0x83:
            p0 = self.pos
            text = self._rtid_text()
            return StrToken(tag, "rtid", text, self.data[p0:self.pos], start=start, end=self.pos)
        if tag == 0x87:
            p0 = self.pos
            text = self._binary_text()
            return StrToken(tag, "binary", text, self.data[p0:self.pos], start=start, end=self.pos)
        if tag == 0x81:
            p0 = self.pos; n = self.uvar(); raw = self.rb(n)
            return StrToken(tag, "string", _decode_text(raw), self.data[p0:self.pos],
                            declared_bytes=n, start=start, end=self.pos)
        if tag == 0x82:
            p0 = self.pos; chars = self.uvar(); n = self.uvar(); raw = self.rb(n)
            return StrToken(tag, "string", raw.decode("utf-8", "replace"), self.data[p0:self.pos],
                            declared_chars=chars, declared_bytes=n, start=start, end=self.pos)
        if tag == 0x90:
            p0 = self.pos; n = self.uvar(); raw = self.rb(n); self.pool_ascii.append(raw)
            return StrToken(tag, "string", _decode_text(raw), self.data[p0:self.pos], pool="ascii",
                            declared_bytes=n, start=start, end=self.pos)
        if tag == 0x91:
            p0 = self.pos; idx = self.uvar()
            if idx >= len(self.pool_ascii):
                raise RtonError(f"ASCII 字符串池索引越界: {idx} >= {len(self.pool_ascii)}（偏移 {self.pos:#x}）")
            return StrToken(tag, "string", _decode_text(self.pool_ascii[idx]), self.data[p0:self.pos],
                            pool="ascii", ref_index=idx, start=start, end=self.pos)
        if tag == 0x92:
            p0 = self.pos; chars = self.uvar(); n = self.uvar(); raw = self.rb(n); self.pool_utf8.append(raw)
            return StrToken(tag, "string", raw.decode("utf-8", "replace"), self.data[p0:self.pos], pool="utf8",
                            declared_chars=chars, declared_bytes=n, start=start, end=self.pos)
        if tag == 0x93:
            p0 = self.pos; idx = self.uvar()
            if idx >= len(self.pool_utf8):
                raise RtonError(f"UTF-8 字符串池索引越界: {idx} >= {len(self.pool_utf8)}（偏移 {self.pos:#x}）")
            return StrToken(tag, "string", self.pool_utf8[idx].decode("utf-8", "replace"), self.data[p0:self.pos],
                            pool="utf8", ref_index=idx, start=start, end=self.pos)
        raise RtonError(f"未知 RTON 键/字符串类型 0x{tag:02X}（偏移 {start:#x}）")

    def read_object(self, start: int, depth: int) -> Node:
        if depth > 256:
            raise RtonError("RTON 嵌套过深")
        node = Node(tag=0x85, kind="object", start=start)
        while True:
            key_start = self.pos
            kt = self.u8()
            if kt == 0xFF:
                node.end = self.pos
                return node
            if kt == 0xFE:
                raise RtonError(f"对象中出现意外的 0xFE 数组结束符（偏移 {key_start:#x}）")
            key = self.read_token(kt, key_start, is_key=True)
            vt_start = self.pos
            vt = self.u8()
            val = self.read_value(vt, vt_start, depth + 1)
            node.props.append((key, val))

    def read_array(self, start: int, depth: int) -> Node:
        if depth > 256:
            raise RtonError("RTON 嵌套过深")
        node = Node(tag=0x86, kind="array", start=start)
        marker = self.u8()
        if marker != 0xFD:
            raise RtonError(f"数组缺少 0xFD 起始符（偏移 {self.pos - 1:#x} 读到 {marker:#x}）")
        node.capacity = self.uvar()
        for _ in range(node.capacity):
            item_start = self.pos
            t = self.u8()
            if t == 0xFE:
                node.early = True
                node.end = self.pos
                return node
            node.items.append(self.read_value(t, item_start, depth + 1))
        endb = self.u8()
        if endb != 0xFE:
            raise RtonError(f"数组缺少 0xFE 结束符（偏移 {self.pos - 1:#x} 读到 {endb:#x}）")
        node.end = self.pos
        return node

    def read_value(self, tag: int, start: int, depth: int) -> Node:
        if depth > 256:
            raise RtonError("RTON 嵌套过深")
        p0 = self.pos
        if tag == 0x00:
            return Node(tag, "bool", False, b"", start=start, end=self.pos)
        if tag == 0x01:
            return Node(tag, "bool", True, b"", start=start, end=self.pos)
        if tag == 0x02:
            tok = self.read_token(tag, start)
            return Node(tag, "null", None, b"", token=tok, start=start, end=self.pos)
        if tag == 0x08:
            v = struct.unpack("<b", self.rb(1))[0]
            return Node(tag, "int", v, self.data[p0:self.pos], start=start, end=self.pos)
        if tag in (0x09, 0x0B, 0x11, 0x13, 0x21, 0x27, 0x41, 0x47):
            return Node(tag, "int", 0, b"", start=start, end=self.pos)
        if tag == 0x0A:
            v = self.rb(1)[0]
            return Node(tag, "int", v, self.data[p0:self.pos], start=start, end=self.pos)
        if tag == 0x10:
            v = struct.unpack("<h", self.rb(2))[0]
            return Node(tag, "int", v, self.data[p0:self.pos], start=start, end=self.pos)
        if tag == 0x12:
            v = struct.unpack("<H", self.rb(2))[0]
            return Node(tag, "int", v, self.data[p0:self.pos], start=start, end=self.pos)
        if tag == 0x20:
            v = struct.unpack("<i", self.rb(4))[0]
            return Node(tag, "int", v, self.data[p0:self.pos], start=start, end=self.pos)
        if tag in (0x22, 0x23):
            if tag == 0x23:
                return Node(tag, "float", 0.0, b"", start=start, end=self.pos)
            payload = self.rb(4)
            return Node(tag, "float", struct.unpack("<f", payload)[0], payload, start=start, end=self.pos)
        if tag == 0x24:
            v = self.svar32()
            return Node(tag, "int", v, self.data[p0:self.pos], start=start, end=self.pos)
        if tag == 0x25:
            v = self.zigzag32()
            return Node(tag, "int", v, self.data[p0:self.pos], start=start, end=self.pos)
        if tag == 0x26:
            v = struct.unpack("<I", self.rb(4))[0]
            return Node(tag, "int", v, self.data[p0:self.pos], start=start, end=self.pos)
        if tag == 0x28:
            v = self.uvar() & 0xFFFFFFFF
            return Node(tag, "int", v, self.data[p0:self.pos], start=start, end=self.pos)
        if tag == 0x40:
            v = struct.unpack("<q", self.rb(8))[0]
            return Node(tag, "int", v, self.data[p0:self.pos], start=start, end=self.pos)
        if tag in (0x42, 0x43):
            if tag == 0x43:
                return Node(tag, "float", 0.0, b"", start=start, end=self.pos)
            payload = self.rb(8)
            return Node(tag, "float", struct.unpack("<d", payload)[0], payload, start=start, end=self.pos)
        if tag == 0x44:
            v = self.svar64()
            return Node(tag, "int", v, self.data[p0:self.pos], start=start, end=self.pos)
        if tag == 0x45:
            v = self.zigzag64()
            return Node(tag, "int", v, self.data[p0:self.pos], start=start, end=self.pos)
        if tag == 0x46:
            v = struct.unpack("<Q", self.rb(8))[0]
            return Node(tag, "int", v, self.data[p0:self.pos], start=start, end=self.pos)
        if tag == 0x48:
            v = self.uvar() & 0xFFFFFFFFFFFFFFFF
            return Node(tag, "int", v, self.data[p0:self.pos], start=start, end=self.pos)
        if tag in STRING_TAGS or tag in SPECIAL_TOKEN_TAGS:
            tok = self.read_token(tag, start)
            kind = "string" if tok.kind == "string" else tok.kind
            if tok.kind == "null":
                val = None
            else:
                val = tok.text
            return Node(tag, kind, val, tok.raw, token=tok, start=start, end=self.pos)
        if tag == 0x85:
            return self.read_object(start, depth)
        if tag == 0x86:
            return self.read_array(start, depth)
        if tag == 0xBC:
            b = self.rb(1)
            return Node(tag, "bool", b[0] != 0, b, start=start, end=self.pos)
        if 0xB0 <= tag <= 0xBB:
            raise RtonError(f"不支持紧凑 RTON 类型 0x{tag:02X}（偏移 {start:#x}）")
        raise RtonError(f"未知 RTON 值类型 0x{tag:02X}（偏移 {start:#x}）")


def _svar32_payload(v: int) -> bytes:
    u = v & 0xFFFFFFFF if v < 0 else v
    return _uvarint(u)


def _uvarint(value: int) -> bytes:
    out = bytearray()
    while value >= 0x80:
        out.append((value & 0x7F) | 0x80)
        value >>= 7
    out.append(value & 0x7F)
    return bytes(out)


def encode_int_payload(tag: int, value: int) -> bytes:
    """按指定整数 tag 编码，超出该 tag 范围则抛错。零值 tag 不走这里。"""
    if tag in ZERO_INT_TAGS:
        if value != 0:
            raise RtonEditError(f"零值 tag 0x{tag:02X} 不能编码非零值 {value}")
        return b""
    try:
        if tag == 0x08:
            return struct.pack("<b", value)
        if tag == 0x0A:
            return struct.pack("<B", value)
        if tag == 0x10:
            return struct.pack("<h", value)
        if tag == 0x12:
            return struct.pack("<H", value)
        if tag == 0x20:
            return struct.pack("<i", value)
        if tag == 0x26:
            return struct.pack("<I", value)
        if tag == 0x40:
            return struct.pack("<q", value)
        if tag == 0x46:
            return struct.pack("<Q", value)
    except struct.error as exc:
        raise RtonEditError(f"值 {value} 超出 tag 0x{tag:02X} 的范围") from exc
    if tag == 0x24:
        if value < -(1 << 31) or value > (1 << 31) - 1:
            raise RtonEditError(f"值 {value} 超出 varint32 范围")
        return _svar32_payload(value)
    if tag == 0x25:
        if value < -(1 << 31) or value > (1 << 31) - 1:
            raise RtonEditError(f"值 {value} 超出 zigzag32 范围")
        return _uvarint(((value << 1) ^ (value >> 31)) & 0xFFFFFFFF)
    if tag == 0x28:
        if not (0 <= value <= 0xFFFFFFFF):
            raise RtonEditError(f"值 {value} 超出 uvarint32 范围")
        return _uvarint(value)
    if tag == 0x44:
        if value < -(1 << 63) or value > (1 << 63) - 1:
            raise RtonEditError(f"值 {value} 超出 varint64 范围")
        return _uvarint(value & 0xFFFFFFFFFFFFFFFF if value < 0 else value)
    if tag == 0x45:
        if value < -(1 << 63) or value > (1 << 63) - 1:
            raise RtonEditError(f"值 {value} 超出 zigzag64 范围")
        return _uvarint(((value << 1) ^ (value >> 63)) & 0xFFFFFFFFFFFFFFFF)
    if tag == 0x48:
        if not (0 <= value <= 0xFFFFFFFFFFFFFFFF):
            raise RtonEditError(f"值 {value} 超出 uvarint64 范围")
        return _uvarint(value)
    raise RtonEditError(f"不支持编码整数 tag 0x{tag:02X}")


def normalize_string_tokens(node: Node) -> None:
    """编辑后的字符串 token 选择最终 tag（0x81 非 ASCII -> 0x82，池引用 -> 直接串）。"""
    if node.kind == "object":
        for key, val in node.props:
            if key.dirty:
                _normalize_str_token(key)
            normalize_string_tokens(val)
    elif node.kind == "array":
        for item in node.items:
            normalize_string_tokens(item)
    elif node.token is not None and node.token.dirty:
        tok = node.token
        _normalize_str_token(tok)
        if node.kind == "string":
            node.tag = tok.tag
            node.value = tok.text


def _normalize_str_token(tok: StrToken) -> None:
    if tok.kind != "string" or not tok.dirty:
        return
    text = tok.text or ""
    tag = tok.tag
    if tag in (0x91, 0x93):
        tag = 0x81 if text.isascii() else 0x82
    if tag == 0x81 and not text.isascii():
        tag = 0x82
    if tag == 0x90 and not text.isascii():
        raise RtonEditError(
            "不支持把 0x90 ASCII 字符串池定义改成非 ASCII 文本（会改变字符串池索引）；"
            "请改非池化字段，或先手工处理字符串池"
        )
    tok.tag = tag


class _RtonWriter:
    def __init__(self):
        self.out = bytearray()

    def write_token(self, tok: StrToken, *, is_key: bool = False) -> None:
        if not tok.dirty:
            self.out.append(tok.tag)
            self.out.extend(tok.raw)
            return
        if tok.kind != "string":
            raise RtonEditError(f"特殊 token (kind={tok.kind}) 不支持编辑")
        text = tok.text or ""
        tag = tok.tag
        if tag in (0x81, 0x90):
            try:
                b = text.encode("ascii")
            except UnicodeEncodeError as exc:
                raise RtonEditError("0x81/0x90 字符串只能包含 ASCII") from exc
            self.out.append(tag)
            self.out.extend(_uvarint(len(b)))
            self.out.extend(b)
        elif tag in (0x82, 0x92):
            b = text.encode("utf-8")
            self.out.append(tag)
            self.out.extend(_uvarint(len(text)))
            self.out.extend(_uvarint(len(b)))
            self.out.extend(b)
        else:
            raise RtonEditError(f"无法编码 dirty 字符串 tag 0x{tag:02X}")

    def write_value(self, node: Node) -> None:
        if node.kind == "object":
            self.out.append(0x85)
            for key, val in node.props:
                self.write_token(key, is_key=True)
                self.write_value(val)
            self.out.append(0xFF)
            return
        if node.kind == "array":
            self.out.append(0x86)
            self.out.append(0xFD)
            cap = max(node.capacity, len(node.items))
            self.out.extend(_uvarint(cap))
            for item in node.items:
                self.write_value(item)
            self.out.append(0xFE)
            return
        if node.token is not None:
            self.write_token(node.token, is_key=False)
            return
        self.out.append(node.tag)
        self.out.extend(node.raw)


def decode_rt(data: bytes) -> RtonDocument:
    data = bytes(data)
    r = _RtonReader(data)
    if r.rb(4) != RTON_MAGIC:
        raise RtonError("RTON magic 不是 'RTON'")
    version = r.u32()
    if version != 1:
        raise RtonError(f"不支持的 RTON 版本 {version}（仅支持 v1）")
    # 注意：RTON 顶层对象没有 0x85 前缀，直接是属性列表 + 0xFF。
    root = r.read_object(r.pos, 0)
    footer = r.rb(4)
    if footer != RTON_FOOTER:
        raise RtonError(f"RTON 缺少 DONE 结尾（读到 {footer!r}）")
    if r.pos != len(data):
        raise RtonError(f"RTON DONE 之后还有 {len(data) - r.pos} 字节")
    return RtonDocument(version=version, root=root, plain=data)


def encode_rt(doc: RtonDocument) -> bytes:
    if doc.version != 1:
        raise RtonError(f"不支持编码 RTON 版本 {doc.version}")
    if doc.root.kind != "object":
        raise RtonError("RTON 根必须是对象")
    normalize_string_tokens(doc.root)
    w = _RtonWriter()
    # 顶层对象不写 0x85 tag，直接写键值对 + 0xFF。
    for key, val in doc.root.props:
        w.write_token(key, is_key=True)
        w.write_value(val)
    w.out.append(0xFF)
    return RTON_MAGIC + struct.pack("<I", doc.version) + bytes(w.out) + RTON_FOOTER


# =============================================================================
# 文件读取 / PlayerInfo 访问 / 字段路径
# =============================================================================

@dataclass
class LoadedPp:
    path: Path
    raw: bytes
    plain: bytes
    doc: RtonDocument
    sha256: str


def load_pp(path: str | Path) -> LoadedPp:
    p = Path(path)
    if not p.exists():
        raise PpDatError(f"文件不存在: {p}")
    if not p.is_file():
        raise PpDatError(f"不是普通文件: {p}")
    raw = p.read_bytes()
    plain = decrypt_pp(raw)
    doc = decode_rt(plain)
    return LoadedPp(path=p, raw=raw, plain=plain, doc=doc, sha256=sha256_hex(raw))


def build_pp_from_doc(doc: RtonDocument) -> tuple:
    rt = encode_rt(doc)
    raw = encrypt_pp(rt)
    if decrypt_pp(raw) != rt:
        raise PpDatError("内部校验失败: 重新加密/解密后 RTON 明文不一致")
    return raw, rt


def find_prop(obj: Node, key: str) -> int:
    if obj.kind != "object":
        raise PpDatError("期望 object 节点")
    for i, (k, _v) in enumerate(obj.props):
        if k.text == key:
            return i
    return -1


def get_prop(obj: Node, key: str) -> Node:
    idx = find_prop(obj, key)
    if idx < 0:
        raise PpDatError(f"字段不存在: {key}")
    return obj.props[idx][1]


def get_objects(doc: RtonDocument) -> Node:
    root = doc.root
    if root.kind != "object":
        raise PpDatError("RTON 根节点不是对象")
    idx = find_prop(root, "objects")
    if idx < 0:
        raise PpDatError("RTON 根对象缺少 'objects' 字段")
    node = root.props[idx][1]
    if node.kind != "array":
        raise PpDatError("RTON.objects 不是数组")
    return node


def get_profile(doc: RtonDocument, object_index: int) -> tuple:
    objs = get_objects(doc)
    if not (0 <= object_index < len(objs.items)):
        raise PpDatError(f"--object {object_index} 越界（共有 {len(objs.items)} 个对象/存档槽）")
    obj = objs.items[object_index]
    if obj.kind != "object":
        raise PpDatError(f"objects[{object_index}] 不是对象")
    uid = ""
    if find_prop(obj, "uid") >= 0:
        uid_node = get_prop(obj, "uid")
        if uid_node.kind == "string":
            uid = uid_node.value or ""
    objclass = ""
    if find_prop(obj, "objclass") >= 0:
        cls_node = get_prop(obj, "objclass")
        if cls_node.kind == "string":
            objclass = cls_node.value or ""
    if find_prop(obj, "objdata") < 0:
        raise PpDatError(f"objects[{object_index}] 缺少 objdata")
    od = get_prop(obj, "objdata")
    if od.kind != "object":
        raise PpDatError(f"objects[{object_index}].objdata 不是对象")
    return obj, uid, objclass, od


def format_tokens(tokens: Iterable) -> str:
    out = ""
    for tok in tokens:
        if isinstance(tok, int):
            out += f"[{tok}]"
        else:
            out += "/" + str(tok)
    return out or "/"


def walk_tokens(root: Node, tokens: Iterable) -> Node:
    node = root
    tokens = list(tokens)
    for pos, tok in enumerate(tokens):
        if isinstance(tok, int):
            if node.kind != "array":
                raise PpDatError(f"路径 {format_tokens(tokens[:pos + 1])} 处不是数组")
            if not (0 <= tok < len(node.items)):
                raise PpDatError(f"数组下标越界: {format_tokens(tokens[:pos + 1])}（长度 {len(node.items)}）")
            node = node.items[tok]
        else:
            if node.kind != "object":
                raise PpDatError(f"路径 {format_tokens(tokens[:pos + 1])} 处不是对象")
            idx = find_prop(node, str(tok))
            if idx < 0:
                raise PpDatError(f"字段不存在: {format_tokens(tokens[:pos + 1])}")
            node = node.props[idx][1]
    return node


def parse_field_path(text: str) -> list:
    text = text.strip()
    if text.startswith("/"):
        text = text[1:]
    tokens: list = []
    buf = ""
    i = 0
    while i < len(text):
        c = text[i]
        if c == ".":
            if buf:
                tokens.append(buf)
                buf = ""
            i += 1
        elif c == "[":
            if buf:
                tokens.append(buf)
                buf = ""
            j = text.find("]", i)
            if j < 0:
                raise PpDatError(f"字段路径括号不匹配: {text!r}")
            inner = text[i + 1:j].strip()
            if not inner.isdigit():
                raise PpDatError(f"数组下标必须是非负整数: [{inner}]（路径 {text!r}）")
            tokens.append(int(inner))
            i = j + 1
        else:
            buf += c
            i += 1
    if buf:
        tokens.append(buf)
    if not tokens:
        raise PpDatError("字段路径为空")
    return tokens


def resolve_field(doc: RtonDocument, object_index: int, path_text: str) -> tuple:
    """返回 (node, tokens, 完整显示路径)。相对路径以当前 objdata 为基准。"""
    obj, _uid, _cls, od = get_profile(doc, object_index)
    base = ["objects", object_index, "objdata"]
    text = path_text.strip()
    # 1) 直接字段名（允许名字里含点/括号等罕见情况）
    if not text.startswith("/") and "." not in text and "[" not in text:
        idx = find_prop(od, text)
        if idx >= 0:
            tokens = tuple(base + [text])
            return od.props[idx][1], tokens, format_tokens(tokens)
    # 2) 绝对路径（/objects[0]/objdata/...）或 objects[...] 开头
    if text.startswith("/"):
        tokens = tuple(parse_field_path(text))
    elif text.startswith("objects[") or text.startswith("objects."):
        tokens = tuple(parse_field_path(text))
    else:
        tokens = tuple(base + parse_field_path(text))
    node = walk_tokens(doc.root, tokens)
    return node, tokens, format_tokens(tokens)


# =============================================================================
# 展示 / JSON / 字段语义注释
# =============================================================================

CURRENCY_LABELS = {
    "g": "钻石总数 (gems total)",
    "gg": "免费/赠送钻 (give gems, 明文)",
    "c": "金币 (coins)",
}

# 在 4.3.42 (RTON v21) 与 Pvz2Tool 的 v19 样例中观察到使用 Pvz2NumberCrypt 的字段。
# 这些字段的“零”在盘上是 0x1A000 (106496)；不要把它误读为 13。
KNOWN_CIPHER_FIELDS = {
    "g", "c", "s",
    "wks", "newrcc", "ttrc", "trc", "mtrc", "mrc", "ptss", "sc", "rp",
    "glli.gltc", "glli.glrc",
    "ainfo.ytl", "ainfo.tcylc", "ainfo.tgclc", "ainfo.tdilc",
    "ainfo.yetiCountPerDayVersion", "ainfo.yetiCountPerDay", "ainfo.acl", "ainfo.sptlc",
}

SIGNATURE_FIELDS = [
    "csign", "gs", "wkssign", "ssign", "rpsign", "lsign", "ks", "prs",
    "pprs", "psls", "ups", "ugfs", "wes", "uas", "aps", "asps", "ais", "paws",
]


def node_type_name(node: Node) -> str:
    return node.kind


def tag_label(tag: int) -> str:
    return f"0x{tag:02x} {TAG_NAMES.get(tag, '?')}"


def node_to_python(node: Node) -> Any:
    if node.kind == "object":
        return {str(k.text): node_to_python(v) for k, v in node.props}
    if node.kind == "array":
        return [node_to_python(it) for it in node.items]
    if node.kind == "null":
        return None
    return node.value


def describe_node(node: Node, max_len: int = 100) -> str:
    if node.kind == "object":
        text = json.dumps(node_to_python(node), ensure_ascii=False, default=str)
        extra = f" ({len(node.props)} fields)"
        return (text if len(text) <= max_len else text[:max_len - 1] + "...") + extra
    if node.kind == "array":
        text = json.dumps(node_to_python(node), ensure_ascii=False, default=str)
        extra = f" ({len(node.items)} items" + (", early" if node.early else "") + ")"
        return (text if len(text) <= max_len else text[:max_len - 1] + "...") + extra
    if node.kind == "string":
        text = json.dumps(node.value, ensure_ascii=False)
        return text if len(text) <= max_len else text[:max_len - 1] + '..."'
    if node.kind in ("null",):
        return "null"
    if node.kind == "bool":
        return "true" if node.value else "false"
    if node.kind == "float":
        return repr(node.value)
    if node.kind in ("rtid", "binary"):
        return str(node.value)
    return str(node.value)


def int_cipher_real(node: Node) -> int:
    if node.kind != "int":
        raise PpDatError(f"字段不是整数类型（实际 {node.kind}）")
    if node.tag in ZERO_INT_TAGS:
        return 0
    return nc_decrypt(node.value & 0xFFFFFFFF)


def field_note(relpath: str, node: Node) -> str:
    relpath = relpath.replace("/", ".")
    if node.kind != "int":
        if relpath == "n" and node.kind == "string":
            return "玩家名"
        if relpath == "l" and node.kind == "string":
            return "当前/最后关卡（实测随进度 egypt1 -> egypt3）"
        if relpath == "disl" and node.kind == "string":
            return "显示用关卡名（实测与 l 同步变化）"
        if relpath == "p" and node.kind == "array":
            return "植物/解锁列表（save-editor 与 Pvz2Tool 均按植物数使用）"
        if relpath == "etnpa" and node.kind == "array":
            return "疑似已完成的引导/教学 ID 向量（task-2 线索：SkipTutorials 补 19..25；clean=[19,20,21]）"
        if relpath == "wmed" and node.kind == "array":
            return "世界地图节点进度（实测随进度增长）"
        if relpath == "kz" and node.kind == "array":
            return "实测随进度增长的关卡/节点 ID 列表"
        if relpath == "psla" and node.kind == "array":
            return "植物列表/等级记录（{icpi,icl}）"
        return ""
    if relpath == "g":
        real = int_cipher_real(node)
        if node.tag in ZERO_INT_TAGS:
            return f"{CURRENCY_LABELS['g']} = 0（零值 tag，未加密）"
        return f"{CURRENCY_LABELS['g']} -> {real}（Pvz2NumberCrypt）"
    if relpath == "gg":
        return f"{CURRENCY_LABELS['gg']} = {node.value}"
    if relpath == "c":
        real = int_cipher_real(node)
        if node.tag in ZERO_INT_TAGS:
            return f"{CURRENCY_LABELS['c']} = 0（零值 tag，未加密）"
        return f"{CURRENCY_LABELS['c']} -> {real}（Pvz2NumberCrypt）"
    if relpath == "hter":
        return f"疑似教学/引导步骤（task-2 线索：profile+0x60；实测 2/27/33），当前={node.value}"
    if relpath in ("td", "md"):
        return f"疑似教学/首次引导状态（实测 -1 -> 1270002 / 12700，语义待证实），当前={node.value}"
    if relpath == "mcnobp":
        return f"未知/疑似内部计数（实测 29794 -> 29588），当前={node.value}"
    if relpath == "kzn":
        return f"疑似进度计数（实测 0/16/42），当前={node.value}"
    if relpath in KNOWN_CIPHER_FIELDS:
        if node.tag in ZERO_INT_TAGS:
            return "已知加密字段；当前为零值 tag = 0"
        return f"已知加密字段 Pvz2NumberCrypt -> {int_cipher_real(node)}"
    if node.tag in ZERO_INT_TAGS:
        return ""
    if node.value == 0x1A000:
        return "0x1A000 = Pvz2NumberCrypt(0)；该字段若为加密字段则实为 0"
    return ""


def get_currency(objdata: Node) -> dict:
    out: dict = {}
    for field in ("g", "gg", "c"):
        idx = find_prop(objdata, field)
        if idx < 0:
            out[field] = None
            continue
        node = objdata.props[idx][1]
        if node.kind != "int":
            raise PpDatError(f"PlayerInfo.{field} 不是整数类型（实际 {node.kind}）")
        if field == "gg" or node.tag in ZERO_INT_TAGS:
            real = node.value
            cipher_applied = False
        else:
            real = nc_decrypt(node.value & 0xFFFFFFFF)
            cipher_applied = True
        out[field] = {
            "node": node,
            "stored": node.value,
            "real": real,
            "tag": node.tag,
            "cipher_applied": cipher_applied,
        }
    if out.get("g") and out.get("gg"):
        out["paid"] = out["g"]["real"] - out["gg"]["real"]
    if out.get("c"):
        out["coins"] = out["c"]["real"]
    return out


# =============================================================================
# 编辑原语
# =============================================================================

def _bool_parse(text: str) -> bool:
    s = text.strip().lower()
    if s in ("true", "1", "yes", "on", "y"):
        return True
    if s in ("false", "0", "no", "off", "n"):
        return False
    raise PpDatError(f"无效布尔值: {text!r}（可用 true/false/1/0）")


def set_int_node(node: Node, value: int, *, compact: bool = False) -> bool:
    if node.kind != "int":
        raise RtonEditError(f"字段不是整数（实际 {node.kind}）")
    if isinstance(value, bool) or not isinstance(value, int):
        raise RtonEditError(f"不是整数: {value!r}")
    orig_tag = node.tag
    if orig_tag in ZERO_INT_TAGS:
        if value == 0:
            return False
        if compact and 0 <= value < (1 << 21):
            tag = 0x24
        else:
            tag = ZERO_INT_TAGS[orig_tag]
    elif compact and orig_tag == 0x24:
        if 0 <= value < (1 << 21):
            tag = 0x24
        else:
            tag = 0x20
    else:
        tag = orig_tag
    payload = encode_int_payload(tag, value)
    if node.tag == tag and node.raw == payload and node.value == value:
        return False
    node.tag = tag
    node.value = value
    node.raw = payload
    node.dirty = True
    return True


def _choose_cipher_tag(orig_tag: int, stored_u: int, stored_s: int) -> int:
    fits3 = 0 <= stored_u < (1 << 21)
    if orig_tag in ZERO_INT_TAGS:
        return 0x24 if fits3 else 0x20
    if orig_tag == 0x20:
        return 0x20
    if orig_tag == 0x24:
        return 0x24 if fits3 else 0x20
    if orig_tag == 0x25:
        return 0x25
    if orig_tag in (0x26, 0x28):
        return orig_tag if stored_s >= 0 else 0x20
    if orig_tag in (0x40, 0x44, 0x45, 0x46, 0x48):
        return orig_tag
    if orig_tag in (0x08, 0x0A, 0x10, 0x12):
        try:
            encode_int_payload(orig_tag, stored_s)
            return orig_tag
        except RtonEditError:
            return 0x20
    return 0x20


def set_cipher_node(node: Node, real: int) -> bool:
    if isinstance(real, bool) or not isinstance(real, int):
        raise RtonEditError(f"不是整数: {real!r}")
    if not (0 <= real <= AUTH_MAX):
        raise RtonEditError(f"数值超出 0..{AUTH_MAX}: {real}")
    if node.kind != "int":
        raise RtonEditError(f"字段不是整数（实际 {node.kind}）")
    orig_tag = node.tag
    if orig_tag in ZERO_INT_TAGS:
        if real == 0:
            return False
    else:
        current_real = nc_decrypt(node.value & 0xFFFFFFFF)
        if current_real == real:
            return False
    stored_u = nc_encrypt(real)
    stored_s = _as_s32(stored_u)
    tag = _choose_cipher_tag(orig_tag, stored_u, stored_s)
    payload = encode_int_payload(tag, stored_s)
    if node.tag == tag and node.raw == payload and node.value == stored_s:
        return False
    node.tag = tag
    node.value = stored_s
    node.raw = payload
    node.dirty = True
    return True


def set_bool_node(node: Node, value: bool) -> bool:
    if node.kind != "bool":
        raise RtonEditError(f"字段不是布尔（实际 {node.kind}）")
    if bool(node.value) == value:
        return False
    if node.tag == 0xBC:
        node.raw = bytes([1 if value else 0])
        node.tag = 0xBC
    else:
        node.tag = 0x01 if value else 0x00
        node.raw = b""
    node.value = value
    node.dirty = True
    return True


def set_float_node(node: Node, value: float) -> tuple:
    if node.kind != "float":
        raise RtonEditError(f"字段不是浮点（实际 {node.kind}）")
    orig_tag = node.tag
    if orig_tag in ZERO_FLOAT_TAGS:
        if value == 0.0:
            return False, None
        tag = ZERO_FLOAT_TAGS[orig_tag]
    else:
        tag = orig_tag
    try:
        payload = struct.pack("<f" if tag == 0x22 else "<d", value)
    except (struct.error, OverflowError) as exc:
        raise RtonEditError(f"无法按 tag 0x{tag:02X} 编码浮点值 {value}") from exc
    if node.tag == tag and node.raw == payload:
        return False, None
    node.tag = tag
    node.value = value
    node.raw = payload
    node.dirty = True
    return True, payload


def set_string_node(node: Node, text: str) -> bool:
    if node.kind != "string" or node.token is None:
        raise RtonEditError(f"字段不是字符串（实际 {node.kind}）")
    tok = node.token
    if text == tok.text and not tok.dirty:
        return False
    if text == tok.original_text:
        tok.text = tok.original_text
        tok.dirty = False
        node.dirty = False
        node.value = text
        return True
    tok.text = text
    tok.dirty = True
    node.dirty = True
    node.value = text
    return True


# =============================================================================
# 编辑记录 / 校验
# =============================================================================

@dataclass
class Claim:
    tokens: tuple
    label: str
    before: dict
    expectation: dict


def snapshot_node(node: Node) -> dict:
    snap = {
        "tag": node.tag,
        "kind": node.kind,
        "value": node_to_python(node),
        "raw": node.raw,
    }
    if node.kind == "int":
        snap["stored"] = node.value
        snap["real"] = 0 if node.tag in ZERO_INT_TAGS else nc_decrypt(node.value & 0xFFFFFFFF)
    elif node.kind == "string":
        snap["text"] = node.value
    return snap


class Editor:
    def __init__(self, doc: RtonDocument, object_index: int):
        self.doc = doc
        self.object_index = object_index
        self.claims: list = []
        self.claimed: set = set()
        _obj, _uid, _cls, self.objdata = get_profile(doc, object_index)

    def apply(self, tokens: Iterable, label: str, mutator) -> bool:
        tokens = tuple(tokens)
        if tokens in self.claimed:
            raise PpDatError(f"同一字段被重复修改: {format_tokens(tokens)}")
        node = walk_tokens(self.doc.root, tokens)
        before = snapshot_node(node)
        expectation = mutator(node)
        if expectation is None:
            return False
        self.claimed.add(tokens)
        self.claims.append(Claim(tokens, label, before, expectation))
        return True

    def apply_cipher(self, tokens: Iterable, label: str, real: int) -> bool:
        return self.apply(tokens, label, lambda node: {"kind": "cipher", "real": real} if set_cipher_node(node, real) else None)

    def apply_plain_int(self, tokens: Iterable, label: str, value: int, *, compact: bool = False) -> bool:
        return self.apply(tokens, label, lambda node: {"kind": "int", "value": value} if set_int_node(node, value, compact=compact) else None)

    def apply_bool(self, tokens: Iterable, label: str, value: bool) -> bool:
        return self.apply(tokens, label, lambda node: {"kind": "bool", "value": value} if set_bool_node(node, value) else None)

    def apply_float(self, tokens: Iterable, label: str, value: float) -> bool:
        def mut(node):
            changed, payload = set_float_node(node, value)
            if not changed:
                return None
            return {"kind": "raw_payload", "payload": payload, "tag": node.tag}
        return self.apply(tokens, label, mut)

    def apply_string(self, tokens: Iterable, label: str, text: str) -> bool:
        return self.apply(tokens, label, lambda node: {"kind": "string", "text": text} if set_string_node(node, text) else None)


def verify_expectation(node: Node, exp: dict) -> None:
    kind = exp["kind"]
    if kind == "cipher":
        if node.kind != "int":
            raise PpDatError(f"校验失败: 期望整数，实际 {node.kind}")
        real = int_cipher_real(node)
        if real != exp["real"]:
            raise PpDatError(f"校验失败: Pvz2NumberCrypt 解密值 {real} != 目标 {exp['real']}")
        stored_expected = nc_encrypt(exp["real"]) & 0xFFFFFFFF
        if (node.value & 0xFFFFFFFF) != stored_expected:
            raise PpDatError(
                f"校验失败: 存储密文 0x{node.value & 0xFFFFFFFF:08x} != 期望 0x{stored_expected:08x}"
            )
    elif kind == "int":
        if node.kind != "int" or node.value != exp["value"]:
            raise PpDatError(f"校验失败: 整数字段值 {node.value!r} != {exp['value']!r}")
    elif kind == "bool":
        if node.kind != "bool" or bool(node.value) != bool(exp["value"]):
            raise PpDatError(f"校验失败: 布尔字段值 {node.value!r} != {exp['value']!r}")
    elif kind == "string":
        if node.kind != "string" or node.value != exp["text"]:
            raise PpDatError(f"校验失败: 字符串值 {node.value!r} != {exp['text']!r}")
    elif kind == "raw_payload":
        if node.raw != exp["payload"] or node.tag != exp.get("tag", node.tag):
            raise PpDatError("校验失败: 浮点/原始载荷与目标不一致")
    else:
        raise PpDatError(f"未知校验类型: {kind}")


def compare_trees(a: Node, b: Node, tokens: tuple, edited: set, stats: dict) -> None:
    if tokens in edited:
        stats["edited"] = stats.get("edited", 0) + 1
        return
    if a.kind != b.kind:
        raise PpDatError(f"校验失败: 非目标字段 {format_tokens(tokens)} 类型变化 {a.kind} -> {b.kind}")
    if a.kind == "object":
        if a.tag != b.tag or len(a.props) != len(b.props):
            raise PpDatError(f"校验失败: 对象 {format_tokens(tokens)} 结构变化")
        for (ka, va), (kb, vb) in zip(a.props, b.props):
            if ka.tag != kb.tag or ka.raw != kb.raw or ka.text != kb.text:
                raise PpDatError(f"校验失败: 对象 {format_tokens(tokens)} 的键 {ka.text!r} 编码变化")
            compare_trees(va, vb, tokens + (ka.text,), edited, stats)
        return
    if a.kind == "array":
        if a.tag != b.tag or a.capacity != b.capacity or a.early != b.early or len(a.items) != len(b.items):
            raise PpDatError(f"校验失败: 数组 {format_tokens(tokens)} 结构/容量变化")
        for i, (ia, ib) in enumerate(zip(a.items, b.items)):
            compare_trees(ia, ib, tokens + (i,), edited, stats)
        return
    if a.tag != b.tag or a.raw != b.raw:
        raise PpDatError(
            f"校验失败: 非目标字段 {format_tokens(tokens)} 的编码变化 "
            f"(tag 0x{a.tag:02x}->0x{b.tag:02x}, raw {a.raw.hex()}->{b.raw.hex()})"
        )
    stats["unchanged_leaf"] = stats.get("unchanged_leaf", 0) + 1


# =============================================================================
# 安全写入 / 备份 / 守卫
# =============================================================================

PROTECTED_DIR_NAMES = {"clean_install_profile_backup", "device_backups", "refs"}


def check_write_allowed(path: Path, allow_protected: bool = False) -> None:
    resolved = Path(path).resolve()
    parts = [p.lower() for p in resolved.parts]
    if any(p in PROTECTED_DIR_NAMES for p in parts) and not allow_protected:
        raise PpDatError(
            f"拒绝写入受保护目录（原始备份/参考副本）: {resolved}\n"
            "需要覆盖时加 --allow-protected-path，或改用 --out 写到工作副本。"
        )
    s = str(resolved).lower().replace("\\", "/")
    if s.startswith(("/sdcard/", "/storage/", "/data/", "/mnt/")) or s.startswith("adb:"):
        raise PpDatError(f"拒绝写入设备/挂载路径: {resolved}（本工具只处理本地离线副本）")


def _fsync_dir(path: Path) -> None:
    try:
        fd = os.open(str(path), os.O_RDONLY)
        try:
            os.fsync(fd)
        finally:
            os.close(fd)
    except OSError:
        pass


def atomic_write(path: Path, data: bytes) -> None:
    path = Path(path)
    path.parent.mkdir(parents=True, exist_ok=True)
    fd, tmpname = tempfile.mkstemp(prefix=path.name + ".tmp-", dir=str(path.parent))
    try:
        with os.fdopen(fd, "wb") as f:
            f.write(data)
            f.flush()
            os.fsync(f.fileno())
        try:
            if path.exists():
                os.chmod(tmpname, stat.S_IMODE(os.stat(path).st_mode))
        except OSError:
            pass
        os.replace(tmpname, path)
        _fsync_dir(path.parent)
    except BaseException:
        try:
            os.unlink(tmpname)
        except OSError:
            pass
        raise


def make_backup(path: Path, data: bytes) -> Path:
    path = Path(path)
    stamp = _dt.datetime.now().strftime("%Y%m%d-%H%M%S")
    base = path.with_name(f"{path.name}.bak.{stamp}")
    cand = base
    n = 1
    while cand.exists():
        cand = path.with_name(f"{base.name}-{n}")
        n += 1
    with open(cand, "xb") as f:
        f.write(data)
        f.flush()
        os.fsync(f.fileno())
    if sha256_hex(cand.read_bytes()) != sha256_hex(data):
        raise PpDatError(f"备份校验失败: {cand}")
    return cand


# =============================================================================
# 展示辅助
# =============================================================================

def _sf(od: Node, key: str):
    idx = find_prop(od, key)
    return None if idx < 0 else od.props[idx][1]


def _text_field(od: Node, key: str):
    n = _sf(od, key)
    return n.value if n is not None and n.kind == "string" else None


def _num_field(od: Node, key: str):
    n = _sf(od, key)
    return n.value if n is not None and n.kind == "int" else None


def progress_summary(od: Node) -> dict:
    worlds = []
    wmed = _sf(od, "wmed")
    if wmed is not None and wmed.kind == "array":
        for item in wmed.items:
            if item.kind != "object":
                continue
            w = _num_field(item, "w")
            e = _sf(item, "e")
            worlds.append({"w": w, "entries": len(e.items) if e is not None and e.kind == "array" else 0})
    kz = _sf(od, "kz")
    p = _sf(od, "p")
    psla = _sf(od, "psla")
    s = _sf(od, "s")
    return {
        "l": _text_field(od, "l"),
        "disl": _text_field(od, "disl"),
        "wmed_worlds": worlds,
        "kz": node_to_python(kz) if kz is not None else None,
        "p": node_to_python(p) if p is not None else None,
        "psla_count": len(psla.items) if psla is not None and psla.kind == "array" else None,
        "etnpa": node_to_python(_sf(od, "etnpa")) if _sf(od, "etnpa") is not None else None,
        "s": {"stored": s.value, "tag": s.tag, "real": int_cipher_real(s)} if s is not None and s.kind == "int" else None,
        "hter": _num_field(od, "hter"),
        "td": _num_field(od, "td"),
        "md": _num_field(od, "md"),
        "mcnobp": _num_field(od, "mcnobp"),
        "kzn": _num_field(od, "kzn"),
        "ffc": _text_field(od, "ffc"),
        "v": _num_field(od, "v"),
        "dc": _num_field(od, "dc"),
        "mlgic": _num_field(od, "mlgic"),
        "upk": _num_field(od, "upk"),
        "mcs": _num_field(od, "mcs"),
    }


def signature_summary(od: Node) -> dict:
    fields = {}
    for key in SIGNATURE_FIELDS:
        n = _sf(od, key)
        if n is None:
            continue
        fields[key] = n.value if n.kind == "string" else node_to_python(n)
    return {"fields": fields, "non_empty": [k for k, v in fields.items() if v]}


def currency_json(cur: dict) -> dict:
    out: dict = {}
    for k in ("g", "gg", "c"):
        d = cur.get(k)
        if d is None:
            out[k] = None
        else:
            out[k] = {
                "stored": d["stored"],
                "real": d["real"],
                "tag": f"0x{d['tag']:02x}",
                "cipher": d["cipher_applied"],
            }
    if "paid" in cur:
        out["paid_gems"] = cur["paid"]
    return out


def entry_from_node(relpath: str, node: Node, full_tokens: tuple) -> dict:
    d = {
        "path": relpath,
        "full_path": format_tokens(full_tokens),
        "tag": f"0x{node.tag:02x}",
        "tag_name": TAG_NAMES.get(node.tag, "?"),
        "kind": node.kind,
        "value": node_to_python(node),
        "offset": node.start,
        "encoded_len": node.end - node.start if node.start >= 0 and node.end >= node.start else None,
    }
    if node.kind == "int":
        d["stored"] = node.value
        d["hex"] = f"0x{node.value & 0xFFFFFFFF:08x}"
        d["cipher_decoded"] = 0 if node.tag in ZERO_INT_TAGS else nc_decrypt(node.value & 0xFFFFFFFF)
    if node.kind == "string":
        d["text"] = node.value
    if node.kind == "array":
        d["items"] = len(node.items)
        d["capacity"] = node.capacity
        d["early"] = node.early
    if node.kind == "object":
        d["fields"] = len(node.props)
    note = field_note(relpath, node)
    if note:
        d["note"] = note
    return d


def _print_json(obj) -> None:
    print(json.dumps(obj, ensure_ascii=False, indent=2, default=str))


def _collect_entries(objdata: Node, object_index: int, nested: bool, filter_re):
    base = ("objects", object_index, "objdata")
    entries = []

    def add(relpath: str, node: Node, tokens: tuple):
        if filter_re is not None and not filter_re.search(relpath):
            return
        entries.append((relpath, node, tokens))

    def walk(relpath: str, node: Node, tokens: tuple):
        if nested and node.kind == "object" and node.props:
            for k, v in node.props:
                sub = (relpath + "." if relpath else "") + str(k.text)
                walk(sub, v, tokens + (k.text,))
            return
        if nested and node.kind == "array" and node.items:
            for i, item in enumerate(node.items):
                walk(f"{relpath}[{i}]", item, tokens + (i,))
            return
        add(relpath, node, tokens)

    for k, v in objdata.props:
        key = str(k.text)
        walk(key, v, base + (key,))
    return entries


# =============================================================================
# 命令：info / list / get
# =============================================================================

def cmd_info(args) -> int:
    loaded = load_pp(args.file)
    doc = loaded.doc
    rton_rt = encode_rt(doc)
    rt_ok = rton_rt == loaded.plain
    enc_ok = encrypt_pp(loaded.plain) == loaded.raw
    if not rt_ok or not enc_ok:
        raise PpDatError(f"无修改往返校验失败（RTON={rt_ok}, 重加密={enc_ok}）")
    objs = get_objects(doc)
    root_keys = [str(k.text) for k, _v in doc.root.props]
    ct_len = len(loaded.raw) - 2
    padding = ct_len - len(loaded.plain)
    objects_info = []
    for i in range(len(objs.items)):
        _obj, uid, objclass, od = get_profile(doc, i)
        cur = get_currency(od)
        objects_info.append({
            "index": i,
            "uid": uid,
            "objclass": objclass,
            "fields": len(od.props),
            "name": _text_field(od, "n"),
            "currency": currency_json(cur),
            "progress": progress_summary(od),
            "signatures": signature_summary(od),
        })
    info = {
        "file": str(loaded.path),
        "size": len(loaded.raw),
        "sha256": loaded.sha256,
        "container": {
            "header": loaded.raw[:2].hex(),
            "ciphertext_len": ct_len,
            "block_size": PP_BLOCK,
            "blocks": ct_len // PP_BLOCK if ct_len % PP_BLOCK == 0 else None,
            "rt_plaintext_len": len(loaded.plain),
            "zero_padding": padding,
        },
        "rt_version": doc.version,
        "root_keys": root_keys,
        "roundtrip": {"rton_byte_exact": rt_ok, "reencrypt_byte_exact": enc_ok},
        "objects": objects_info,
    }
    if args.json:
        _print_json(info)
        return 0
    print("== 文件 ==")
    print(f"  路径: {loaded.path}")
    print(f"  大小: {len(loaded.raw)} bytes  SHA-256: {loaded.sha256}")
    print(f"  容器: header={loaded.raw[:2].hex()} + Rijndael(24B 块, CBC, ZeroPadding) 密文 {ct_len} bytes = {ct_len // PP_BLOCK} 块")
    print(f"  RTON 明文: {len(loaded.plain)} bytes; 零填充: {padding} bytes")
    print(f"  RTON: magic=RTON version={doc.version} footer=DONE; root keys={root_keys}")
    print(f"  对象/存档槽: {len(objs.items)} 个")
    for oi in objects_info:
        print(f"\n== objects[{oi['index']}] {oi['objclass']} (uid={oi['uid']}, 字段数={oi['fields']}) ==")
        print(f"  玩家名 n: {oi['name']!r}")
        cur = oi["currency"]
        print("  货币:")
        for f, label in (("g", "钻石总数"), ("gg", "免费/赠送钻(明文)"), ("c", "金币")):
            d = cur.get(f)
            if d is None:
                print(f"    {f:<2} {label}: 缺失")
            else:
                kind = "密文 Pvz2NumberCrypt" if d["cipher"] else "明文"
                print(f"    {f:<2} {label}: 存储={d['stored']} (tag {d['tag']}) -> 真实值={d['real']} [{kind}]")
        if "paid_gems" in cur:
            print(f"    付费钻 (GetRechargeGems = g - gg): {cur['paid_gems']}")
        p = oi["progress"]
        print("  世界/进度字段（实测随存档进度变化）:")
        print(f"    l={p['l']!r} disl={p['disl']!r} ffc={p['ffc']!r} v={p['v']} wmed={p['wmed_worlds']} psla={p['psla_count']}")
        print(f"    kz={p['kz']}")
        print(f"    p={p['p']}")
        if p["s"] is not None:
            print(f"    s: 存储={p['s']['stored']} -> Pvz2NumberCrypt={p['s']['real']}")
        print(f"    教学/引导候选: hter={p['hter']} td={p['td']} md={p['md']} etnpa={p['etnpa']} mcnobp={p['mcnobp']} kzn={p['kzn']} dc={p['dc']} mlgic={p['mlgic']} upk={p['upk']} mcs={p['mcs']}")
        sig = oi["signatures"]
        print(f"  签名类字段: 非空 {len(sig['non_empty'])}/{len(sig['fields'])} 个 -> {sig['non_empty']}")
    print("\n== 往返自检 ==")
    print(f"  [OK] 无修改 RTON 解码->编码 字节一致 ({len(loaded.plain)} bytes)")
    print(f"  [OK] RTON 重新加密 与原文件逐字节一致 ({len(loaded.raw)} bytes)")
    print("  注: 本工具不修改签名；旧版 1.7.5 装机实测改 g/c 后签名未拦截，4.3.42 未在本任务做真机验证。")
    return 0


def cmd_list(args) -> int:
    loaded = load_pp(args.file)
    _obj, uid, objclass, od = get_profile(loaded.doc, args.object_index)
    filter_re = None
    if args.filter:
        try:
            filter_re = re.compile(args.filter, re.I)
        except re.error as exc:
            raise PpDatError(f"无效 --filter 正则: {exc}") from exc
    entries = _collect_entries(od, args.object_index, args.nested, filter_re)
    if args.json:
        _print_json({
            "file": str(loaded.path), "object": args.object_index, "uid": uid, "objclass": objclass,
            "name": _text_field(od, "n"),
            "fields": [entry_from_node(rel, node, toks) for rel, node, toks in entries],
        })
        return 0
    print(f"{loaded.path}  objects[{args.object_index}] {objclass} uid={uid}  字段数={len(od.props)}  列出={len(entries)}")
    w_path = max([len(r) for r, _n, _t in entries] + [4])
    w_path = min(w_path, 38)
    print(f"{'字段'.ljust(w_path)}  {'tag':<6} {'值':<58} 说明")
    print("-" * (w_path + 80))
    for rel, node, _toks in entries:
        tag = f"0x{node.tag:02x}"
        val = describe_node(node, 58)
        note = field_note(rel, node)
        print(f"{rel[:w_path].ljust(w_path)}  {tag:<6} {val[:58].ljust(58)} {note}")
    return 0


def cmd_get(args) -> int:
    loaded = load_pp(args.file)
    node, tokens, full_path = resolve_field(loaded.doc, args.object_index, args.field)
    base = ("objects", args.object_index, "objdata")
    if tuple(tokens[:3]) == base:
        rel_parts = []
        for tok in tokens[3:]:
            if isinstance(tok, int):
                rel_parts.append(f"[{tok}]")
            else:
                rel_parts.append(("." if rel_parts else "") + str(tok))
        rel = "".join(rel_parts)
    else:
        rel = full_path
    entry = entry_from_node(rel, node, tokens)
    entry["file"] = str(loaded.path)
    if args.json:
        _print_json(entry)
        return 0
    print(f"路径: {full_path}")
    print(f"类型: {node.kind}; tag 0x{node.tag:02x} ({TAG_NAMES.get(node.tag, '?')})")
    if node.kind == "int":
        print(f"存储值: {node.value} (0x{node.value & 0xFFFFFFFF:08x})")
        if node.tag in ZERO_INT_TAGS:
            print("零值 tag（无载荷）: 该字段按 0 处理")
        else:
            dec = nc_decrypt(node.value & 0xFFFFFFFF)
            known = rel in KNOWN_CIPHER_FIELDS
            tagtxt = "加密字段" if known else "该字段未必使用该加密，仅供参考"
            print(f"Pvz2NumberCrypt.decrypt(存储值) = {dec}  [{tagtxt}]")
            if known and 0 <= dec <= AUTH_MAX:
                enc = nc_encrypt_signed(dec)
                print(f"Pvz2NumberCrypt.encrypt(decrypt) = {enc}  (回环: {'OK' if enc == node.value else '不一致'})")
            elif known:
                print("  (decrypt 结果超出 0..2147483647，不是合法真实值；该字段可能并非加密字段)")
    elif node.kind == "string":
        print(f"文本: {json.dumps(node.value, ensure_ascii=False)}")
        print(f"字符数: {len(node.value or '')}; UTF-8 字节数: {len((node.value or '').encode('utf-8'))}")
    else:
        print(f"值: {describe_node(node, 300)}")
    note = field_note(rel, node)
    if note:
        print(f"语义/说明: {note}")
    if node.kind == "object":
        print(f"字段数: {len(node.props)}")
    if node.kind == "array":
        print(f"元素数: {len(node.items)}; capacity={node.capacity}; early={node.early}")
    if node.start >= 0 and node.end >= node.start:
        print(f"RTON 明文偏移: 0x{node.start:x}; 编码长度: {node.end - node.start} bytes")
    return 0


# =============================================================================
# 命令：set
# =============================================================================

def _spec_split(spec: str) -> tuple:
    if "=" not in spec:
        raise PpDatError(f"参数格式应为 PATH=VALUE: {spec!r}")
    name, value = spec.split("=", 1)
    if not name:
        raise PpDatError(f"字段路径为空: {spec!r}")
    return name, value


def _format_change(claim: Claim, after: Node) -> str:
    b = claim.before
    exp = claim.expectation
    if exp["kind"] == "cipher":
        return (
            f"{claim.label}: stored {b.get('stored')} -> {after.value}; "
            f"real {b.get('real')} -> {int_cipher_real(after)}; "
            f"tag 0x{b['tag']:02x} -> 0x{after.tag:02x}"
        )
    if exp["kind"] == "int":
        return f"{claim.label}: {b.get('value')} -> {after.value}; tag 0x{b['tag']:02x} -> 0x{after.tag:02x}"
    if exp["kind"] == "string":
        return f"{claim.label}: {b.get('value')!r} -> {after.value!r}; tag 0x{b['tag']:02x} -> 0x{after.tag:02x}"
    if exp["kind"] == "bool":
        return f"{claim.label}: {b.get('value')} -> {after.value}; tag 0x{b['tag']:02x} -> 0x{after.tag:02x}"
    if exp["kind"] == "raw_payload":
        return f"{claim.label}: {b.get('value')!r} -> {after.value!r}; tag 0x{b['tag']:02x} -> 0x{after.tag:02x}"
    return f"{claim.label}: 已修改"


def cmd_set(args) -> int:
    loaded = load_pp(args.file)
    doc = loaded.doc
    editor = Editor(doc, args.object_index)
    _obj, uid, objclass, od = get_profile(doc, args.object_index)
    base = ("objects", args.object_index, "objdata")
    cur = get_currency(od)
    notices: list = []

    # ---- 货币选项 ----
    gem_opts = (args.set_gems is not None) or (args.give_gems is not None) or (args.set_recharge_gems is not None)
    if gem_opts:
        if objclass != "PlayerInfo":
            raise PpDatError(f"货币选项只支持 PlayerInfo 对象（当前 objclass={objclass!r}）")
        for f in ("g", "gg"):
            if cur.get(f) is None:
                raise PpDatError(f"当前 PlayerInfo 缺少字段 {f!r}，无法修改钻石")
        old_total = cur["g"]["real"]
        old_free = cur["gg"]["real"]
        if args.set_gems is not None and args.set_recharge_gems is not None:
            raise PpDatError("--set-gems 与 --set-recharge-gems 不能同时使用（付费钻由 g - gg 推导）")
        new_free = old_free
        if args.give_gems is not None:
            new_free = parse_int_text(args.give_gems, nonnegative=True)
            if new_free > AUTH_MAX:
                raise PpDatError(f"免费钻超出范围 0..{AUTH_MAX}: {new_free}")
        if args.set_gems is not None:
            new_total = parse_int_text(args.set_gems, nonnegative=True)
            if new_total > AUTH_MAX:
                raise PpDatError(f"钻石总数超出范围 0..{AUTH_MAX}: {new_total}")
            if args.give_gems is None and new_free > new_total:
                notices.append(
                    f"钻石总数下调为 {new_total}，低于当前免费钻 {new_free}；"
                    f"按 Lua SmartSetGems 语义将免费钻夹到 {new_total}"
                )
                new_free = new_total
        elif args.set_recharge_gems is not None:
            recharge = parse_int_text(args.set_recharge_gems, nonnegative=True)
            new_total = new_free + recharge
            if new_total > AUTH_MAX:
                raise PpDatError(f"免费钻 + 付费钻超出范围 0..{AUTH_MAX}: {new_total}")
        else:
            new_total = old_total
            if new_free > new_total:
                raise PpDatError(
                    f"免费钻 {new_free} 不能超过钻石总数 {new_total}；请同时用 --set-gems 提高总数"
                )
        if new_free > new_total:
            raise PpDatError(f"免费钻 {new_free} 不能超过钻石总数 {new_total}")
        if new_total != old_total:
            editor.apply_cipher(base + ("g",), "钻石总数 g", new_total)
        if new_free != old_free:
            editor.apply_plain_int(base + ("gg",), "免费/赠送钻 gg", new_free, compact=True)

    if args.set_coins is not None:
        if objclass != "PlayerInfo":
            raise PpDatError(f"货币选项只支持 PlayerInfo 对象（当前 objclass={objclass!r}）")
        if cur.get("c") is None:
            raise PpDatError("当前 PlayerInfo 缺少字段 'c'，无法修改金币")
        new_coins = parse_int_text(args.set_coins, nonnegative=True)
        if new_coins > AUTH_MAX:
            raise PpDatError(f"金币超出范围 0..{AUTH_MAX}: {new_coins}")
        if new_coins != cur["c"]["real"]:
            editor.apply_cipher(base + ("c",), "金币 c", new_coins)

    # ---- 通用字段 ----
    for spec in args.set_field:
        name, text = _spec_split(spec)
        node, tokens, full_path = resolve_field(doc, args.object_index, name)
        label = f"字段 {full_path}"
        if name in ("g", "c"):
            hint = "--set-gems" if name == "g" else "--set-coins"
            notices.append(f"--set-field 修改 {name} 写的是原始存储值（密文）；按真实值改请用 {hint}")
        elif name == "gg":
            notices.append("--set-field 修改 gg 写的是明文存储值（等价于 --set-give-gems）")
        if node.kind == "int":
            value = parse_int_text(text)
            editor.apply_plain_int(tokens, label, value)
        elif node.kind == "bool":
            value = _bool_parse(text)
            editor.apply_bool(tokens, label, value)
        elif node.kind == "float":
            try:
                value = float(text)
            except ValueError as exc:
                raise PpDatError(f"无效浮点数: {text!r}") from exc
            editor.apply_float(tokens, label, value)
        elif node.kind == "string":
            editor.apply_string(tokens, label, text)
        else:
            raise PpDatError(f"--set-field 只支持标量（bool/int/float/string），{full_path} 是 {node.kind}")

    for spec in args.set_cipher_field:
        name, text = _spec_split(spec)
        node, tokens, full_path = resolve_field(doc, args.object_index, name)
        if node.kind != "int":
            raise PpDatError(f"--set-cipher-field 只支持整数字段，{full_path} 是 {node.kind}")
        value = parse_int_text(text, nonnegative=True)
        if value > AUTH_MAX:
            raise PpDatError(f"数值超出范围 0..{AUTH_MAX}: {value}")
        editor.apply_cipher(tokens, f"字段 {full_path} (Pvz2NumberCrypt)", value)

    if not editor.claims:
        for notice in notices:
            print("注意:", notice)
        print("没有实际变化（目标值与当前值相同），未写文件。")
        return 0

    # ---- 编码 + 校验 ----
    orig_doc = decode_rt(loaded.plain)
    new_rt = encode_rt(doc)
    new_raw, rt2 = build_pp_from_doc(doc)
    if rt2 != new_rt:
        raise PpDatError("内部校验失败: 两次编码结果不一致")
    reload_doc = decode_rt(decrypt_pp(new_raw))
    if encode_rt(reload_doc) != new_rt:
        raise PpDatError("校验失败: 修改后 RTON 解码再编码不稳定")
    edited = {c.tokens for c in editor.claims}
    after_nodes = []
    for c in editor.claims:
        after_node = walk_tokens(reload_doc.root, c.tokens)
        verify_expectation(after_node, c.expectation)
        after_nodes.append(after_node)
    stats: dict = {}
    compare_trees(orig_doc.root, reload_doc.root, (), edited, stats)
    if stats.get("edited", 0) != len(edited):
        raise PpDatError(f"校验失败: 编辑路径计数不一致 ({stats.get('edited', 0)} != {len(edited)})")

    old_len, new_len = len(loaded.raw), len(new_raw)
    if old_len != new_len and not args.allow_resize:
        padding = (old_len - 2) - len(loaded.plain)
        raise PpDatError(
            f"修改后文件长度会变化: {old_len} -> {new_len} bytes ({new_len - old_len:+d})；"
            f"当前未指定 --allow-resize，拒绝写入。原文件零填充余量为 {padding} bytes。"
        )
    new_sha = sha256_hex(new_raw)

    if not args.quiet:
        print(f"文件: {loaded.path}")
        print(f"对象: objects[{args.object_index}] {objclass} uid={uid} 玩家名={_text_field(od, 'n')!r}")
        for notice in notices:
            print("注意:", notice)
        print(f"修改 {len(editor.claims)} 处:")
        for i, (c, after) in enumerate(zip(editor.claims, after_nodes), 1):
            print(f"  [{i}] {_format_change(c, after)}")
        if old_len == new_len:
            print(f"文件长度: {old_len} -> {new_len} bytes（保持不变）")
        else:
            print(f"文件长度: {old_len} -> {new_len} bytes（--allow-resize 已允许）")
        print(
            f"校验: 目标字段语义 OK；非目标字段原始编码保持 OK（{stats.get('unchanged_leaf', 0)} 个未变叶子）；"
            "往返稳定 OK"
        )
    else:
        for notice in notices:
            print("注意:", notice)
        for c, after in zip(editor.claims, after_nodes):
            print(_format_change(c, after))

    if args.dry_run:
        print("dry-run: 已完成计算与校验，未写入任何文件。")
        return 0

    in_path = loaded.path.resolve()
    out_path = Path(args.out).resolve() if args.out else in_path
    same = (out_path == in_path)
    if same:
        check_write_allowed(in_path, args.allow_protected_path)
        backup_path = None
        if not args.no_backup:
            backup_path = make_backup(in_path, loaded.raw)
        try:
            atomic_write(in_path, new_raw)
            if sha256_hex(in_path.read_bytes()) != new_sha:
                raise PpDatError("写入后回读校验失败")
        except BaseException:
            if backup_path is not None and backup_path.exists():
                try:
                    atomic_write(in_path, backup_path.read_bytes())
                except OSError:
                    pass
            raise
        if not args.quiet:
            print(f"已原地写入: {in_path}  ({len(new_raw)} bytes, SHA-256 {new_sha})")
            if backup_path is not None:
                print(f"备份: {backup_path}")
            else:
                print("警告: 未创建备份（--no-backup）")
        else:
            print(f"已写入 {in_path}; 备份 {backup_path if backup_path is not None else '无'}")
        return 0

    check_write_allowed(out_path, args.allow_protected_path)
    existed = out_path.exists()
    if existed and not args.force:
        raise PpDatError(f"输出文件已存在: {out_path}；如要覆盖请加 --force（覆盖前会备份）")
    backup_path = None
    if existed and not args.no_backup:
        backup_path = make_backup(out_path, out_path.read_bytes())
    try:
        atomic_write(out_path, new_raw)
        if sha256_hex(out_path.read_bytes()) != new_sha:
            raise PpDatError("输出文件写入后回读校验失败")
    except BaseException:
        if backup_path is not None and backup_path.exists():
            try:
                atomic_write(out_path, backup_path.read_bytes())
            except OSError:
                pass
        raise
    if not args.quiet:
        print(f"已写入新文件: {out_path}  ({len(new_raw)} bytes, SHA-256 {new_sha})")
        print(f"原文件未修改: {in_path}")
        if backup_path is not None:
            print(f"已备份被覆盖的输出: {backup_path}")
    else:
        print(f"已写入 {out_path}（原文件未修改）")
    return 0


# =============================================================================
# 自检
# =============================================================================

def _make_rt_fixture() -> bytes:
    def uv(v: int) -> bytes:
        return _uvarint(v)
    def key(name: str) -> bytes:
        b = name.encode("ascii")
        return b"\x81" + uv(len(b)) + b
    def s81(text: str) -> bytes:
        b = text.encode("ascii")
        return b"\x81" + uv(len(b)) + b
    def s82(text: str) -> bytes:
        b = text.encode("utf-8")
        return b"\x82" + uv(len(text)) + uv(len(b)) + b
    out = bytearray(RTON_MAGIC + struct.pack("<I", 1))
    # 顶层对象无 0x85 tag，直接写属性。
    def prop(name: str, payload: bytes) -> None:
        out.extend(key(name)); out.extend(payload)
    prop("f", b"\x00"); prop("t", b"\x01"); prop("bc", b"\xbc\x02"); prop("nul", b"\x02")
    prop("i8", b"\x08" + struct.pack("<b", -5)); prop("i8z", b"\x09")
    prop("u8", b"\x0a" + bytes([250])); prop("u8z", b"\x0b")
    prop("i16", b"\x10" + struct.pack("<h", -1234)); prop("i16z", b"\x11")
    prop("u16", b"\x12" + struct.pack("<H", 65000)); prop("u16z", b"\x13")
    prop("i32", b"\x20" + struct.pack("<i", -123456)); prop("i32z", b"\x21")
    prop("f32", b"\x22" + struct.pack("<f", 1.5)); prop("f32z", b"\x23")
    prop("v32", b"\x24" + uv((-300) & 0xFFFFFFFF))
    prop("z32", b"\x25" + uv(((-300 << 1) ^ (-300 >> 31)) & 0xFFFFFFFF))
    prop("u32", b"\x26" + struct.pack("<I", 4000000000)); prop("u32z", b"\x27")
    prop("uv32", b"\x28" + uv(4000000000))
    prop("i64", b"\x40" + struct.pack("<q", -1234567890123)); prop("i64z", b"\x41")
    prop("f64", b"\x42" + struct.pack("<d", 1.25)); prop("f64z", b"\x43")
    prop("v64", b"\x44" + uv((-1234567890123) & 0xFFFFFFFFFFFFFFFF))
    prop("z64", b"\x45" + uv(((-5 << 1) ^ (-5 >> 63)) & 0xFFFFFFFFFFFFFFFF))
    prop("u64", b"\x46" + struct.pack("<Q", (1 << 63) + 5)); prop("u64z", b"\x47")
    prop("uv64", b"\x48" + uv((1 << 63) + 5))
    prop("s81", s81("abc")); prop("s82", s82("中文"))
    b0 = b"pkey"; out.append(0x90); out.extend(uv(len(b0))); out.extend(b0)
    out.append(0x91); out.extend(uv(0))
    b1 = b"poolval"; out.extend(key("s90")); out.append(0x90); out.extend(uv(len(b1))); out.extend(b1)
    out.extend(key("s91")); out.append(0x91); out.extend(uv(1))
    t = "中文池"; tb = t.encode("utf-8")
    out.extend(key("s92")); out.append(0x92); out.extend(uv(len(t))); out.extend(uv(len(tb))); out.extend(tb)
    out.extend(key("s93")); out.append(0x93); out.extend(uv(0))
    out.extend(key("obj")); out.append(0x85); out.extend(key("inner")); out.append(0x21); out.append(0xFF)
    out.extend(key("arr_early")); out.append(0x86); out.append(0xFD); out.extend(uv(3))
    out.append(0x01); out.append(0x24); out.extend(uv(7)); out.append(0xFE)
    out.extend(key("arr")); out.append(0x86); out.append(0xFD); out.extend(uv(2))
    out.extend(s81("a")); out.append(0x21); out.append(0xFE)
    out.extend(key("rtid")); out.append(0x83); out.append(0x01); out.extend(uv(2)); out.extend(uv(1)); out.extend(struct.pack("<I", 0x1234abcd))
    out.extend(key("rtid0")); out.append(0x84)
    out.extend(key("bin")); out.append(0x87); out.append(0x00)
    bb = b"0102"; out.extend(uv(len(bb))); out.extend(bb); out.extend(uv(3))
    out.append(0xFF)
    out.extend(RTON_FOOTER)
    return bytes(out)


def cmd_selftest(args) -> int:
    import contextlib
    import io
    import shutil
    failures: list = []

    def check(name: str, cond: bool, detail: str = "") -> None:
        if cond:
            print(f"[PASS] {name}" + (f"  ({detail})" if detail else ""))
        else:
            print(f"[FAIL] {name}" + (f"  ({detail})" if detail else ""))
            failures.append(name)

    # 1) Pvz2NumberCrypt 向量
    for real in (0, 1, 2, 13, 15, 22, 27, 105, 255, 256, 2250, 262143, 180840, 200000, 12345678, 2147483647):
        check(f"NumberCrypt roundtrip {real}", nc_decrypt(nc_encrypt(real)) == real)
    check("encrypt(0) == 106496", nc_encrypt(0) == 106496)
    check("decrypt(106496) == 0", nc_decrypt(106496) == 0)
    check("encrypt(2250) == 18407424", nc_encrypt(2250) == 18407424)
    check("decrypt(18407424) == 2250", nc_decrypt(18407424) == 2250)
    check("旧事实 200000<<13 -> 200013", nc_decrypt(200000 << 13) == 200013)
    check("encrypt(200000) == 1638506496", nc_encrypt(200000) == 1638506496)
    check("encrypt(200013) == 200000<<13", nc_encrypt(200013) == (200000 << 13))

    # 2) 实际存档字节往返
    for p in (
        args.save,
        "work/clean_install_profile_backup/No_Backup/pp.dat",
        "work/device_backups/before_new_features/No_Backup/pp.dat",
        "tools/research_save/save_1.pp.dat",
        "tools/research_save/save_multi2.pp.dat",
        "tools/research_save/save_multi5.pp.dat",
    ):
        pp = Path(p)
        if not pp.exists():
            print(f"[SKIP] {p} 不存在")
            continue
        try:
            loaded = load_pp(pp)
            rt = encode_rt(loaded.doc)
            raw = encrypt_pp(loaded.plain)
            ok = (rt == loaded.plain and raw == loaded.raw)
            check(f"字节往返 {p}", ok, f"{len(loaded.raw)}B / RTON {len(loaded.plain)}B")
        except Exception as exc:
            check(f"字节往返 {p}", False, repr(exc))

    # 3) 合成 RTON 全类型 fixture
    try:
        fx = _make_rt_fixture()
        d = decode_rt(fx)
        check("合成 fixture 字节往返", encode_rt(d) == fx, f"{len(fx)}B")
        root = node_to_python(d.root)
        expected = {
            "f": False, "t": True, "bc": True, "nul": None,
            "i8": -5, "i8z": 0, "u8": 250, "u8z": 0,
            "i16": -1234, "i16z": 0, "u16": 65000, "u16z": 0,
            "i32": -123456, "i32z": 0, "f32": 1.5, "f32z": 0.0,
            "v32": -300, "z32": -300, "u32": 4000000000, "u32z": 0, "uv32": 4000000000,
            "i64": -1234567890123, "i64z": 0, "f64": 1.25, "f64z": 0.0,
            "v64": -1234567890123, "z64": -5, "u64": (1 << 63) + 5, "u64z": 0, "uv64": (1 << 63) + 5,
            "s81": "abc", "s82": "中文", "pkey": "pkey", "s90": "poolval", "s91": "poolval",
            "s92": "中文池", "s93": "中文池", "obj": {"inner": 0}, "arr": ["a", 0],
            "rtid": "RTID(1.2.1234abcd@)", "rtid0": "RTID(0)",
        }
        bad = [k for k, v in expected.items() if root.get(k) != v]
        check("合成 fixture 全类型解码", not bad, f"bad={bad}")
        arr_early = [v for k, v in d.root.props if k.text == "arr_early"][0]
        check("提前终止数组 capacity=3/items=2", arr_early.capacity == 3 and len(arr_early.items) == 2 and arr_early.early)
        check("RTID 原样载荷往返", [v for k, v in d.root.props if k.text == "rtid"][0].raw.hex() == "010201cdab3412")
        # 编辑测试：字符串 0x81 -> 0x82、池定义 ASCII 修改共享引用
        d2 = decode_rt(fx)
        s81n = [v for k, v in d2.root.props if k.text == "s81"][0]
        check("编辑 0x81 非 ASCII -> 0x82", set_string_node(s81n, "héllo"))
        b2 = encode_rt(d2); d3 = decode_rt(b2)
        check("编辑后 RTON 稳定", encode_rt(d3) == b2)
        check("编辑后字符串值", [v for k, v in d3.root.props if k.text == "s81"][0].value == "héllo")
    except Exception as exc:
        check("合成 fixture", False, repr(exc))

    # 4) 临时副本上的端到端编辑
    tmpdir = None
    try:
        saved = Path(args.save)
        if not saved.exists():
            print(f"[SKIP] 编辑测试: {saved} 不存在")
        else:
            base_dir = Path("tools/research_save") if Path("tools/research_save").is_dir() else None
            tmpdir = Path(tempfile.mkdtemp(prefix="ppdat_selftest_", dir=str(base_dir) if base_dir else None))
            tmp = tmpdir / "pp_work.dat"
            shutil.copyfile(saved, tmp)
            orig = tmp.read_bytes()
            src_orig = saved.read_bytes()
            buf = io.StringIO()
            with contextlib.redirect_stdout(buf):
                rc = main(["set", str(tmp), "--set-gems", "200000", "--set-coins", "12345", "--set-give-gems", "678", "--quiet"])
            check("CLI set 返回 0", rc == 0)
            after = tmp.read_bytes()
            check("编辑后文件长度不变", len(after) == len(orig), f"{len(orig)} -> {len(after)}")
            backups = sorted(tmpdir.glob("pp_work.dat.bak.*"))
            check("原地编辑自动备份", len(backups) == 1 and backups[0].read_bytes() == orig)
            reloaded = load_pp(tmp)
            cur = get_currency(get_profile(reloaded.doc, 0)[3])
            check("真实值: 钻石=200000", cur.get("g", {}).get("real") == 200000, str(cur.get("g", {}).get("real")))
            check("真实值: 金币=12345", cur.get("c", {}).get("real") == 12345, str(cur.get("c", {}).get("real")))
            check("真实值: 免费钻=678", cur.get("gg", {}).get("real") == 678, str(cur.get("gg", {}).get("real")))
            check("付费钻=200000-678", cur.get("paid") == 199322, str(cur.get("paid")))
            check("原输入文件未被修改", saved.read_bytes() == src_orig)
            check("修改后 RTON 稳定", encode_rt(reloaded.doc) == encode_rt(decode_rt(encode_rt(reloaded.doc))))

            tmp2 = tmpdir / "pp_dry.dat"
            shutil.copyfile(tmp, tmp2)
            before2 = tmp2.read_bytes()
            buf = io.StringIO()
            with contextlib.redirect_stdout(buf):
                rc = main(["set", str(tmp2), "--set-gems", "1", "--dry-run", "--quiet"])
            check("--dry-run 不写文件", rc == 0 and tmp2.read_bytes() == before2)

            pdir = tmpdir / "device_backups"
            pdir.mkdir()
            pfile = pdir / "pp.dat"
            shutil.copyfile(saved, pfile)
            before_p = pfile.read_bytes()
            buf = io.StringIO()
            err = io.StringIO()
            with contextlib.redirect_stdout(buf), contextlib.redirect_stderr(err):
                rc = main(["set", str(pfile), "--set-gems", "1", "--quiet"])
            check("受保护目录原地写入被拒绝", rc != 0 and pfile.read_bytes() == before_p)
            out_ok = tmpdir / "out_from_protected.dat"
            buf = io.StringIO()
            with contextlib.redirect_stdout(buf):
                rc = main(["set", str(pfile), "--set-gems", "1", "--out", str(out_ok), "--quiet"])
            check("受保护目录只读 + --out 写新文件", rc == 0 and out_ok.exists() and pfile.read_bytes() == before_p)

            tmp3 = tmpdir / "pp_field.dat"
            shutil.copyfile(saved, tmp3)
            buf = io.StringIO()
            with contextlib.redirect_stdout(buf):
                rc = main(["set", str(tmp3), "--set-field", "mcnobp=12345", "--quiet"])
            mcn = _num_field(get_profile(load_pp(tmp3).doc, 0)[3], "mcnobp")
            check("--set-field mcnobp=12345", rc == 0 and mcn == 12345, str(mcn))
            check("原输入文件仍未被修改(2)", saved.read_bytes() == src_orig)
    except Exception as exc:
        check("端到端编辑测试", False, repr(exc))
    finally:
        if tmpdir is not None:
            shutil.rmtree(tmpdir, ignore_errors=True)

    print()
    if failures:
        print(f"自检失败 {len(failures)} 项:")
        for f in failures:
            print("  -", f)
        return 1
    print("自检全部通过。")
    return 0


# =============================================================================
# CLI 入口
# =============================================================================

def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(
        prog="ppdat_edit.py",
        description="PvZ2 4.3.42 pp.dat (RTON) 离线查看/修改工具。只处理本地工作区副本，不调用 adb、不接触设备。",
        epilog=("示例:\n"
                "  python tools/ppdat_edit.py info work/pp.dat\n"
                "  python tools/ppdat_edit.py list work/pp.dat --filter '^(g|gg|c|s|l|p)$'\n"
                "  python tools/ppdat_edit.py get work/pp.dat g\n"
                "  python tools/ppdat_edit.py set work/pp_copy.dat --set-gems 200000 --set-coins 100000 --out work/pp_edit.dat\n"
                "  python tools/ppdat_edit.py set work/pp_copy.dat --set-gems 200000 --dry-run\n"
                "  python tools/ppdat_edit.py set work/pp_copy.dat --set-give-gems 500 --set-recharge-gems 1500\n"
                "  python tools/ppdat_edit.py set work/pp_copy.dat --set-cipher-field s=10 --set-field mcnobp=12345\n"
                "  python tools/ppdat_edit.py selftest\n"),
        formatter_class=argparse.RawDescriptionHelpFormatter,
    )
    sub = parser.add_subparsers(dest="command", required=True)

    p_info = sub.add_parser("info", help="查看存档概览、货币真实值、进度字段并做往返自检")
    p_info.add_argument("file", help="pp.dat 路径（工作区离线副本）")
    p_info.add_argument("--json", action="store_true", help="输出 JSON")

    p_list = sub.add_parser("list", help="列出 PlayerInfo 字段（默认顶层）")
    p_list.add_argument("file", help="pp.dat 路径")
    p_list.add_argument("--object", type=int, default=0, dest="object_index", help="存档槽/对象下标（默认 0）")
    p_list.add_argument("--filter", help="按字段路径正则过滤（不区分大小写）")
    p_list.add_argument("--nested", action="store_true", help="递归展开对象/数组，列出叶子字段")
    p_list.add_argument("--json", action="store_true", help="输出 JSON")

    p_get = sub.add_parser("get", help="查看单个字段（存储值、密文解密、语义、RTON 偏移）")
    p_get.add_argument("file", help="pp.dat 路径")
    p_get.add_argument("field", help="字段路径，如 g / ainfo.ytl / psla[0].icl / /objects[0]/objdata/g")
    p_get.add_argument("--object", type=int, default=0, dest="object_index", help="存档槽/对象下标（默认 0）")
    p_get.add_argument("--json", action="store_true", help="输出 JSON")

    p_set = sub.add_parser("set", help="修改货币/字段；默认原地修改 + 自动备份 + 回读校验")
    p_set.add_argument("file", help="pp.dat 路径（只应指向工作区离线副本）")
    p_set.add_argument("--object", type=int, default=0, dest="object_index", help="存档槽/对象下标（默认 0）")
    p_set.add_argument("--set-gems", metavar="N", help="钻石总数真实值；写入 Pvz2NumberCrypt.encrypt(N)，上限 2147483647")
    p_set.add_argument("--set-coins", metavar="N", help="金币真实值；写入 Pvz2NumberCrypt.encrypt(N)")
    p_set.add_argument("--set-give-gems", "--set-free-gems", dest="give_gems", metavar="N", help="免费/赠送钻（明文 gg）；需 <= 钻石总数")
    p_set.add_argument("--set-recharge-gems", metavar="N", help="付费/充值钻；设置 g = 免费钻 + N")
    p_set.add_argument("--set-field", action="append", default=[], metavar="PATH=VALUE", help="按原始存储值改任意标量字段；g/c 为密文，建议用 --set-gems/--set-coins")
    p_set.add_argument("--set-cipher-field", action="append", default=[], metavar="PATH=VALUE", help="按 Pvz2NumberCrypt 真实值改加密整数（如 s / wks / ainfo.ytl）")
    p_set.add_argument("--out", metavar="PATH", help="写入新文件（不修改输入）；省略则原地修改并备份")
    p_set.add_argument("--dry-run", action="store_true", help="只计算并校验，不写任何文件")
    p_set.add_argument("--allow-resize", action="store_true", help="允许输出文件字节数变化（默认要求文件长度不变）")
    p_set.add_argument("--no-backup", action="store_true", help="不创建备份（不推荐；原地修改默认自动备份）")
    p_set.add_argument("--force", action="store_true", help="--out 目标已存在时覆盖（覆盖前仍备份）")
    p_set.add_argument("--allow-protected-path", action="store_true", help="允许写入备份/参考目录（默认拒绝）")
    p_set.add_argument("--quiet", action="store_true", help="精简输出")

    p_self = sub.add_parser("selftest", help="运行 RTON/加解密/编辑回归自检（只读存档，写入临时目录）")
    p_self.add_argument("--save", default="work/pp.dat", help="用于自检的存档副本（默认 work/pp.dat）")
    return parser


def main(argv: Optional[list] = None) -> int:
    parser = build_parser()
    args = parser.parse_args(argv)
    try:
        if args.command == "info":
            return cmd_info(args)
        if args.command == "list":
            return cmd_list(args)
        if args.command == "get":
            return cmd_get(args)
        if args.command == "set":
            return cmd_set(args)
        if args.command == "selftest":
            return cmd_selftest(args)
        parser.error(f"未知命令: {args.command}")
    except (PpDatError, OSError, ValueError) as exc:
        print(f"错误: {exc}", file=sys.stderr)
        return 1
    return 2


if __name__ == "__main__":
    try:
        sys.stdout.reconfigure(encoding="utf-8", errors="replace")
        sys.stderr.reconfigure(encoding="utf-8", errors="replace")
    except Exception:
        pass
    sys.exit(main())