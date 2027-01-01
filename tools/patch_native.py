import os, struct
from capstone import Cs, CS_ARCH_ARM64, CS_MODE_ARM
src = r'work/extracted_libs/libSrc.so'
dst = r'work/patched_libs/libSrc.so'
data = bytearray(open(src, 'rb').read())
md = Cs(CS_ARCH_ARM64, CS_MODE_ARM)
addr_mov, addr_movk = 0x5b20cf8, 0x5b20cfc
print('Before:')
for off in (addr_mov, addr_movk):
    for ins in md.disasm(bytes(data[off:off+4]), off):
        print(hex(off), ins.mnemonic, ins.op_str, ins.bytes.hex())
# This block is reached for 0x3eddd200 < sign <= 0x70213926; our sign 0x64187ec9 is in this range.
movz = 0x52800000 | (8 << 0) | (0x7ec9 << 5)               # movz w8, #0x7ec9
movk = 0x72a00000 | (8 << 0) | (0x6418 << 5) | (1 << 21)  # movk w8, #0x6418, lsl #16
data[addr_mov:addr_mov+4] = struct.pack('<I', movz)
data[addr_movk:addr_movk+4] = struct.pack('<I', movk)
open(dst, 'wb').write(data)
print('After:')
for off in (addr_mov, addr_movk):
    for ins in md.disasm(bytes(data[off:off+4]), off):
        print(hex(off), ins.mnemonic, ins.op_str)
