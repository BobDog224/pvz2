# PvZ2 4.3.42 存档（pp.dat）字段研究、RTON 编解码与编辑工具

> 范围：只处理工作区里的离线副本（`work/pp.dat`、`work/clean_install_profile_backup/...`、`work/device_backups/...` 以及 `tools/research_save/` 下的下载样例）。**没有 adb、没有改设备、没有写回当前 APK 使用的存档，也没有修改 `work/pp.dat` 原件**。
> 产出：`tools/ppdat_edit.py`（编解码 + 查看 + 安全修改 + 自检）、`work/research/saveedit.md`（本文）、`tools/research_save/`（探针脚本、Pvz2Tool 参考资料与验证输出）。

## 0. 结论速览（含对旧事实的两处重要更正）

1. **`g` / `c` 不是 `值 << 13`；`106496` 的真实值是 `0`，不是 `13`。**
   4.3.42 的货币字段使用 `Pvz2NumberCrypt` 位重排加密（与 Pvz2Tool `Pvz2NumberCrypt.kt` 逐位一致）：
   - `encrypt(v) = ROL32(v, 13) ^ 0x1A000`；`decrypt` 为其逆变换。
   - `encrypt(0) = 0x1A000 = 106496`，所以工作档 `g=106496`、`c=106496` 实为 **0 钻石、0 金币**；clean 档 `c=18407424 = encrypt(2250)` 实为 **2250 金币**（不是 2247）。
   - 旧事实 `v-pvz2-ppdat-save-crack.md` 里“装机显示 200,013 钻石/金币”恰好是反证：旧工具写入的 `200000 << 13 = 1,638,400,000`，而 `Pvz2NumberCrypt.decrypt(1638400000) = 200013`；正确地写 `encrypt(200000) = 1,638,506,496` 才会显示 `200000`。
2. **4.3.42 的 `g/c` 不一定是定长 INT32（0x20）**：工作档 / before 档的 `g`、`c` 是 `0x24` varint32，clean 档的 `c` 是 `0x20`；编码器按“哪种编码更短”选 tag（≤3 字节用 0x24，否则用 0x20）。工具必须**保留原 tag / 动态选 tag**，不能按旧事实写死 0x20。
3. **货币映射**：`g` = 钻石总数（加密）；`gg` = 免费/赠送钻（明文）；`c` = 金币（加密）；付费钻 = `g - gg`。对应 Lua `GetNumGems / GetGiveGems / GetRechargeGems / GetNumCoins / SetGems / AddGems / SetGiveGems / SetRechargeGems / SetCoins`。
4. **RTON 编解码器**已实现标准 v1 全部类型并保证无修改时字节级往返；`work/pp.dat` 解密→编码→重加密与原文件逐字节一致（4514 B，SHA-256 `33ac176c...`）。
5. **签名**：旧版 1.7.5 真机实测改 `g/c` 未更新签名被接受并持久化；4.3.42 二进制存在 `ErrorCode_FakeCoinSign / FakeGemSign / FakePlantPieceSign ...` 等服务端错误码，**离线本地是否拦截未在 4.3.42 真机验证**（本任务禁止碰设备）。工具不改签名；离线测试先用副本、保留备份，在线同步风险自担。

---

## 1. 货币字段：从位重排加密到 Lua/原生对应关系

### 1.1 三个字段与四个语义

| 存档字段 | 含义 | 盘上编码 | 读取方式 | 工作档存储 → 真实值 | clean 档存储 → 真实值 |
|---|---|---|---|---|---|
| `g` | 钻石总数（`GetNumGems`） | `Pvz2NumberCrypt` 密文；tag 可为 0x24/0x20 | `decrypt(stored)` | 106496 → **0** | 106496 → **0** |
| `gg` | 免费/赠送钻（`GetGiveGems`） | 明文整数；工作档是零值 tag 0x21 | 直接读 | 0 → **0** | 0 → **0** |
| `c` | 金币（`GetNumCoins`） | `Pvz2NumberCrypt` 密文；tag 可为 0x24/0x20 | `decrypt(stored)` | 106496 → **0** | 18407424 → **2250** |
| 派生 | 付费/充值钻（`GetRechargeGems` = g − gg） | — | `decrypt(g) − gg` | **0** | **0** |

工作档 = `work/pp.dat`；clean 档 = `work/clean_install_profile_backup/No_Backup/pp.dat`；before 档 = `work/device_backups/before_new_features/No_Backup/pp.dat`。

三个 4.3.42 快照（`v=21`，411 个 PlayerInfo 字段）与旧样例的实测值：

| 存档 / 字段 | 存储值（tag） | 按旧公式 `>>13` | 正确 `decrypt` |
|---|---|---|---|
| work `g` / `c` / `s` | 106496 (0x24) / 106496 (0x24) / 106496 (0x24) | 13 / 13 / 13 | **0 / 0 / 0** |
| before `g` / `c` / `s` | 106496 (0x24) / 106496 (0x24) / 106496 (0x24) | 13 / 13 / 13 | **0 / 0 / 0** |
| clean `g` / `c` / `s` | 106496 (0x24) / 18407424 (0x20) / 122880 (0x24) | 13 / 2247 / 15 | **0 / 2250 / 2** |
| Pvz2Tool `save_1` `g` / `gg` / `c` | 180224 (0x24) / 7 (0x24) / 1481416704 (0x20) | 22 / — / 180861(原文) | **27 / 7 / 180840** |
| Pvz2Tool `save_multi2` 槽0 `g` / `c` | 39477248 (0x20) / 1244798978 (0x20) | 4819 / 151953 | **4830 / 1200540** |
| Pvz2Tool `save_multi2` 槽1 `g` / `c` | 2138112 (0x20) / **−1540939776** (0x20) | 261 / — | **264 / 336180** |
| Pvz2Tool `save_multi5` 槽2 `g` / `gg` / `c` | 122880 (0x24) / 2 (0x24) / 860160 (0x24) | 15 / — / 105 | **15 / 2 / 100** |
| 旧事实真机（1.7.5）写 `200000 << 13` | 1638400000 | 200000 | **200013**（游戏实际显示值） |
| 正确写法 `encrypt(200000)` | 1638506496 | 200013 | **200000** |

注意 `save_multi2` 槽1：**加密后的值可以是负数 int32**（−1540939776），解密按无符号 32 位再做位重排后还原为 336180。所以旧事实“上限 262143”也不成立：真实金币可以超过 26 万（样例里已有 1,200,540、336,180），4.3.42 的有效真实值范围按游戏有符号 int32 是 **0..2,147,483,647**。

### 1.2 算法（与 Pvz2Tool `Pvz2NumberCrypt.kt` 等价）

```python
IARR = (13, 12, 15, 14, 9, 8, 11, 10, 5, 4, 7, 6, 1, 0, 3, 2)

def encrypt(v: int) -> int:            # 真实值 -> 盘上 32 位密文（无符号）
    return (((v << 13) | (v >> 19)) & 0xFFFFFFFF) ^ 0x1A000

def decrypt(x: int) -> int:            # 盘上 32 位值（允许负数）-> 有符号 int32 真实值
    j = x & 0xFFFFFFFF
    v = ((j >> 17) << 4) + IARR[(j >> 13) & 0xF] + ((j & 0x1FFF) << 19)
    return v - 0x100000000 if v >= 0x80000000 else v
```

- `encrypt(v)` 也可写成 `ROL32(v, 13) ^ 0x1A000`；`IARR[v & 0xF] = (v & 0xF) ^ 13`，所以 `xor 0x1A000` 正好等价于低 4 位的查表重排。
- 4.3.42 `libSrc.so` 的 `GetNumCoins` 实现（VA `0x254f434`）里也出现了同一变换：`mov w8,#0xa000; movk w8,#1,lsl #16; eor w8,w8,w0,lsl #13; orr w21,w8,w0,asr #19` → `ROL32(w0,13) ^ 0x1A000`。这坐实了该加密在 4.3.42 native 中存在。
- 旧事实只做了 `>>13`，相当于把密文当成普通定点数；对于 0 恰好得到 13、对于 2250 得到 2247，量级接近所以蒙混过关，最终被 `200,013` 这个显示值出卖。

### 1.3 Lua 证据（`work/luaact/extracted/LUA_Scripts_Src/LUA/GAMECOMMON.LUA`）

- `GenGemsMetricsInfo`（L811-828）：`GetGiveGems` 记为 `FreeGem`，`GetRechargeGems` 记为 `PaidGem`。
- `SmartSetCoins`（L837-847）：`GetNumCoins` → `SetCoins(newCoins)`。
- `SmartSetGems`（L849-884）：
  - 减少钻石：`local freeGems = oldFreeGems - gemsSub; if freeGems < 0 then freeGems = 0 end; playerInfo:SetGiveGems(freeGems); playerInfo:SetGems(newGems)`。**这正是本工具“只下调 g 且低于当前 gg 时把 gg 夹到新总数”的依据。**
  - 增加钻石：`onAddFreeGems` 为真调用 `AddGems(delta, false)`，否则 `AddGems(delta, true)`。
- `SmartSetGems_Free_Paid`（L886-902）：`SetGiveGems(newFreeGems)` + `SetGems(newFreeGems + newPaidGems)`。

### 1.4 `libSrc.so`（4.3.42）里的方法注册与实现

Lua 方法注册表位于 `0x5788fxx` 一带（`adrp/add` 到方法名后 `adr x2, 包装函数`，再 `bl 0x5da2a10` 注册）；包装函数再跳到 `PlayerInfo` 原生实现：

| Lua 方法 | 注册处 / 包装函数 | 原生实现 | 行为（反汇编归纳） |
|---|---|---|---|
| `GetNumGems` | `0x5811a0c` | `0x2553aa4` | 返回 `[this+0x338]` 经滚动 XOR 解码后的总数 |
| `GetGiveGems` | `0x5811bf8` | `0x2553ad4` | 直接返回 `[this+0x350]` |
| `GetRechargeGems` | `0x5811b1c` | `0x2553ab8` | 返回 `GetNumGems() − [this+0x350]` |
| `SetGiveGems` | `0x581235c` | `0x25543dc` | 写 `[this+0x350] = arg` |
| `SetRechargeGems` | `0x5812458` | `0x2555068` | 写 `[this+0x338] = [this+0x350] + arg`（即 g = 免费 + 付费） |
| `AddGems(delta, isPaid)` | `0x5811dd4` | `0x2554954` | 给 `[this+0x338]` 加 delta；第二个参数为 false 时同时给 `[this+0x350]` 加 delta（免费），为 true 时只加总数（付费） |
| `GetNumCoins` | `0x58118fc` | `0x254f434` | 读 `[this+0x2b8]`（滚动 XOR 键 `[this+0x2bc]`）；带 `ROL13 ^ 0x1A000` 的迁移/加密分支 |
| `SetCoins` | `0x58114a4` | `0x25557d8` | 写 `[this+0x2b8] = arg`（滚动 XOR 混淆），并做 `arg >= 0x1f5` 时的通知 |
| `SetGems` | `0x58115a0` | `0x2553adc` | 设置总数；少于旧值时先走 `0x2553d38`/`0x2553ee8` 处理免费钻与充值 |

由此语义闭环：**总数 = `g`，免费 = `gg`，付费 = `g − gg`，金币 = `c`**。`gg` 不加密（v19 样例 `save_1` 的 `gg=7`、`save_multi5` 槽2 的 `gg=2` 都是直接明文小整数；4.3.42 的空闲档 `gg` 用零值 tag 0x21 存 0）。

### 1.5 Pvz2Tool 交叉证据与 README 矛盾说明

- 从 GitHub 下载到 `tools/research_save/` 的 `Pvz2NumberCrypt.kt`、`dream.yml`、`save_*.pp.dat` 显示：
  - `dream.yml` 的“金币数量”脚本是 `datas.c.解密`，“钻石数量”脚本是 `datas.g.解密`；
  - `Pvz2Tool` 的 `save_1 / save_multi2 / save_multi5` 用上述算法解码后量级全部合理（见 1.1 表）；
  - 多个空槽 `g=c=106496` → 0，且 `encrypt(0)=106496` 与 4.3.42 工作档大量 106496 字段完全吻合。
- `Pvz2Tool` README 里有一处写法是“`gg` 是金币（明文）/ `c` 是拼图碎片”，与它自己的 `dream.yml`、1.7.5 真机事实（`c`=金币）以及本批快照的数值变化（`c` 随游玩 0→2250，`gg` 始终 0）冲突。综合判断：**README 该段是错误/版本混写，应相信 `dream.yml` + 旧事实 + 快照行为**。
- 另外 4.3.42 的 v21 存档与 Pvz2Tool 的 v19 样例字段数不同（411 vs 217），但 `g/gg/c` 三字段语义、加密算法一致；工具同时兼容二者。

### 1.6 写入时的 tag / 文件长度规则（工具实现）

- 给定真实值 `N`（0..2,147,483,647）：`stored_u = encrypt(N)`，`stored_s = to_signed32(stored_u)`。
- 目标 tag 选择：
  - 原 tag = `0x20` → 保持 `0x20`；
  - 原 tag = `0x24` 或零值 tag：若 `stored_u` 能用 3 字节 varint（< 2^21）表示则用 `0x24`，否则用 `0x20`；
  - 其它整数 tag 能装下则保留，否则退回 `0x20`。
  - 这与游戏自身写法一致：clean 档 `c=encrypt(2250)=18407424` 需要 4 字节 varint，游戏就写成 `0x20`；`g=encrypt(0)=106496` 只需 3 字节，写成 `0x24`。
- 文件长度：`pp.dat` 逻辑 RTON 明文后有 0..23 字节零填充（ZeroPadding 到 24 字节块）。工作档明文 4498 B，密文 4512 B（零填充 14 B）；clean 档 7192→7200（余量 8 B）。
  - 在现有存档上把 `g/c` 从 `0x24` 改成 `0x20` 每个只长 1 B，`gg` 从零值 tag 改成 `0x24` 长 2 B，均在填充余量内，**输出文件字节数不变**（4514→4514、7202→7202）。
  - 工具默认拒绝长度变化（`--allow-resize` 才放行）；长字符串等超余量编辑会报错并提示剩余填充量。

---

## 2. 世界进度 / 教学字段调研

### 2.1 三个 4.3.42 快照的实测差异

| 字段 | 类型/编码 | work（旧/未进图） | before（埃及1） | clean（埃及3） | 判断 |
|---|---|---|---|---|---|
| `n` | str_utf8 0x82 | 顽强的阳光豆 | 顽强的阳光豆 | 踏实的小喷菇 | 玩家名（实测显示一致） |
| `l` | str 0x81/0x82 | `""` | `egypt1` | `egypt3` | 当前/最后冒险关卡 key（与进度同步） |
| `disl` | str 0x81/0x82 | `""` | `egypt1` | `egypt3` | 显示/解锁用关卡名（与 l 同步） |
| `wmed` | array | `[]` | world 1: 5 个节点 | world 1: 5 节点 + world 2: 4 节点 | 世界地图节点进度（`{w, e:[{i,h}], r}`） |
| `kz` | array | `[]` | `[1,2,3,4]` | `[1,2,3,4,5,6,8,19]` | 随进度增长的关卡/节点 ID 列表 |
| `kzn` | int | 0 | 16 | 42 | 疑似进度计数（与 kz 同向增长） |
| `p` | array | `[1,2,3,13]` | `[]` | `[6]` | 植物/解锁列表（save-editor 称 ownership；Pvz2Tool 植物数量读 `p.length`） |
| `psla` | array of obj | 4 项 | 4 项 | 5 项 | 植物记录 `{icpi, icl}` |
| `pr` | array | `[]` | `[]` | `[{"n":"poweruptacticalcuke","i":0}]` | 道具/特权记录 |
| `s` | int（加密） | 106496→**0** | 106496→**0** | 122880→**2** | 疑似进度/评分计数（加密字段） |
| `etnpa` | array | `[]` | `[]` | `[19,20,21]` | **疑似“已完成教学/引导 ID”向量**（task-2 线索：`PlayerHasCompletedTutorial@0x25731cc` 查 19..89 的 vector；`SkipTutorials@0x4659df4` 会把 19..25 全部补完成） |
| `hter` | uint8 0x0A | 2 | 27 | 33 | **疑似教学/引导步骤 ID**（task-2 线索：`ActionEnterTutorial@0x470c758` 读 profile+0x60；`TutorialMgr@0x465bfcc` 按 24..30 分派，27 在范围内） |
| `td` | 0x25(-1) / 0x24 | −1 | 1270002 | 1270002 | 疑似教学/首次引导状态（进入过关卡后从 −1 变为 1270002；语义待证实） |
| `md` | 0x25(-1) / 0x24 | −1 | 12700 | 12700 | 同上（−1 → 12700） |
| `mcnobp` | 0x24 | 29794 | 29794 | 29588 | 未明内部计数/校验样值（随存档变化） |
| `ffc` | str | `""` | `4.3.42` | `4.3.42` | 客户端版本 |
| `v` | 0x24 | 21 | 21 | 21 | PlayerInfo schema 版本 |
| `dc` | 0x21/0x24 | 0 | 0 | 2 | 未明小计数 |
| `mlgic` | 0x24 | 1 | 3 | 3 | 未明（登录/礼包计数？） |
| `upk` | 0x24/0x21 | 1 | 0 | 0 | 未明布尔/计数 |
| `mcs` | 0x24 | 3 | 3 | 3 | 未明小计数 |
| `gf` | array | `[]` | `[0,2,7]` | `[0,2,7,6,62,34,13,1]` | 未明 ID 列表（随进度增长） |
| `unlockhs` | array | `[]` | `[0]` | `[0]` | 未明解锁列表 |
| `actop` | str | `""` | `""` | `2016SpringFestival` | 当前活动 id |
| `mnpgs` | array | `[]` | `[{"ntm":1798905600,"tix":"AccumLoginTask"}]` | 同 before | 任务/活动进度 |
| `mpfi` | array | `[]` | `[{"flg":true,"flgt":"UpdPvZ1Ach1"}]` | 同 before | 引导/活动标记 |
| `i` / `rs` | int32 / uint32 | 1798816862 / 同 | 1798824667 / 同 | 1798823940 / 同 | 秒级时间戳 |
| `ltfet` | varint64 | 1798816862978 | 1798824689619 | 1798824255482 | 毫秒时间戳 |

### 2.2 教学/引导字段的可靠性分级

- **强线索（团队 task-2，可复核）**：`etnpa` 很可能就是“已完成教学 ID 向量”：clean 档 `[19,20,21]`，未进图的 before/work 为 `[]`；`SkipTutorials`（`0x4659df4`）会把 19..25 补进向量（`profile+0x500`）。`hter` 疑似教学步骤 ID（`profile+0x60`，实测 2→27→33）；`SkipTutorials` 还会向 `profile+0x4c0` 加入 `4,3,16,8` 标记 egypt1..6 引导（`0x255e2c0`）。
- **实测相关但语义未坐实**：`td=-1 → 1270002`、`md=-1 → 12700`、`mcnobp=29794 → 29588`、`kzn=0→16→42`、`dc=0→2`、`mlgic=1→3`、`upk=1→0`。这些都在进入关卡后变化，但不能仅凭名字/数值断定是教学还是其它首次引导标记。
- **下一步最稳验证**（与 mapaccess 建议一致）：在真机触发一次“跳过新手/我有经验”或 `0x470c26c` patch 后导出 `pp.dat`，对比 before/clean 的 `etnpa / hter / td / md / kzn / mcnobp` 变化即可最终定案。本任务按约束未接触设备，因此不做真机实验。
- 已确认的进度锚点：`l` / `disl`（关卡 key）、`wmed`（世界节点进度）、`kz`（节点 ID 列表）、`p`/`psla`（植物列表）、`ffc`（版本）。世界解锁/章节进度优先看 `wmed` 与 `l`；`wm` 在三份快照里都是 `[]`，不是有效的解锁列表。

---

## 3. 签名校验调研

- 4.3.42 PlayerInfo 中有 18 个 MD5 外观的签名字段：`csign, gs, wkssign, ssign, rpsign, lsign, ks, prs, pprs, psls, ups, ugfs, wes, uas, aps, asps, ais, paws`（另有 `lprmd5` 对象、`lprmd5.rcp` 等）。
  - 工作档非空 2/18（`psls`、`ups`）；before 档 7/18；clean 档 8/18（`csign, gs, pprs, psls, ups, ugfs, asps, ais`）。
- **旧版 1.7.5 真机证据**（`work/refs/pvz2cthd-reverse/fact/v-pvz2-ppdat-save-crack.md`）：改 `g/c`、不动任何签名，装机后显示 200,013、重启仍保持，游戏自己回写存档；说明 1.7.5 本地读档不校验签名与货币一致性。该事实里用 1111 种 MD5 拼接也未命中签名算法。
- **4.3.42 风险信号**：`libSrc.so` 字符串里存在 `ErrorCode_FakeCoinSign`、`ErrorCode_FakeGemSign`、`ErrorCode_FakePlantPieceSign`、`ErrorCode_FakeAvatarPieceSign`、`ErrorCode_FakeAccessoryPieceSign`、`ErrorCode_FakeGemBetweenServer`。这些更像在线/服务端同步的校验错误码；离线读档是否调用校验**尚未验证**。
- **旁证**：Pvz2Tool 的 `dream.yml`/README 示例直接改 `g/c` 并调用 `saves.save()`，未更新任何签名；社区工具能这么用，说明至少离线本地读档大概率不拦截。
- **结论**：离线改档可以先按“签名可忽略”尝试，但 4.3.42 没有真机验证，不能把它当作已证实；在线登录/云同步可能触发 Fake*Sign 检查。工具**不修改签名**，也建议不要在未备份的情况下直接覆盖唯一档案；上线联机前先离线验证。

---

## 4. pp.dat 容器与 RTON 格式（实现细节）

### 4.1 容器

- 文件头：`10 00`；其后全部为密文，长度必须是 24 的整数倍。
- 密钥：`MD5("com_popcap_pvz2_magento_product_2013_05_05")` 的 hex 字符串（32 字节 ASCII）：`65bd1b2305f46eb2806b935aab7630bb`。
- IV：`key[4:28]`（24 字节）：`1b2305f46eb2806b935aab76`。
- 算法：Rijndael 192 位块（24 B）、256 位密钥、CBC、ZeroPadding(24)；`py3rijndael.RijndaelCbc(key, iv, ZeroPadding(24), 24)`。
- 明文是 RTON 逻辑字节 + 末尾若干 0 字节补齐到 24 的倍数（ZeroPadding 解密会去掉这些 0）。`work/pp.dat`：密文 4512 B = 188 块，逻辑 RTON 4498 B，零填充 14 B。

### 4.2 RTON v1

- 头：`"RTON"` + little-endian uint32 版本 `1`；尾：`"DONE"`。
- **顶层对象没有 `0x85` 前缀**：版本号后直接是键值对，最后 `0xFF` 结束（本次实现踩到的第一个坑；`rton_decode_full.py` 的 `r.obj()` 也是这样）。嵌套对象才有 `0x85`。
- 对象：`key_token value` 重复，`0xFF` 结束；键/值共享 `0x90/0x91`（ASCII/Latin-1 池）与 `0x92/0x93`（UTF-8 池）两套字符串池。三份 4.3.42 存档与四个 Pvz2Tool v19 样例里键全部是 `0x90/0x91`；值里出现了 `0x81/0x82/0x90/0x91`。
- 数组：`0x86 0xFD varint(capacity) [value...] 0xFE`。**capacity 可以大于实际元素数**（遇到 `0xFE` 提前结束）；工具保留 capacity/early 标志，合成 fixture 专门覆盖了该行为。
- 标量 tag：`0x00/0x01` false/true，`0x02` null，`0x08/0x0A/0x10/0x12/0x20/0x26/0x40/0x46` 定宽整数（各有 0 值 tag `0x09/0x0B/0x11/0x13/0x21/0x27/0x41/0x47`），`0x22/0x42` f32/f64（0 值 `0x23/0x43`），`0x24/0x44` 有符号 varint（二补码），`0x25/0x45` ZigZag，`0x28/0x48` 无符号 varint。
- 特殊值：`0x83` RTID（子类型 0/1/2/3 四种布局）、`0x84` RTID(0)、`0x87` Binary、`0xBC` 带 1 字节载荷的 bool；`0xB0..0xBB` 紧凑类型不支持（标准 v1 存档没有）。
- 字符串：`0x81` 字节长度+原始字节；`0x82` 字符数 + UTF-8 字节长度 + UTF-8；`0x90/0x92` 为池定义；`0x91/0x93` 为池索引引用。
- **4.3.42 存档的整数 tag 选择**：`i` 用 `0x20`（时间戳大）；`g/c/s` 等大量字段用 `0x24`（106496 只需 3 字节 varint）；clean 的 `c=18407424` 用 `0x20`。写工具不能假设固定 tag。

### 4.3 编解码器的无损设计（`tools/ppdat_edit.py`）

- 读入时把每个节点保存为 `Node(tag, kind, value, raw, token, props/items, capacity, early, start, end)`；未修改时编码器**直接回放原 tag + 原 payload**（字符串 token 也一样），因此浮点位模式、非规范 varint、RTID/Binary 原始载荷、字符串池索引、0xBC 载荷、数组容量与提前终止都能逐字节保留。
- 修改时只重算被编辑节点：
  - 整数：按目标 tag 规范编码；零值 tag 改为非零时自动提升到对应定宽 tag；g/c 用 Pvz2NumberCrypt 选择 tag；
  - 字符串：`0x81` 改非 ASCII 自动升 `0x82`；池引用 `0x91/0x93` 被改后写成直接串 `0x81/0x82`（不动原池）；`0x90` 池定义禁止改成非 ASCII（会破坏池索引，工具明确报错）；
  - 浮点/布尔同理重算载荷；不支持改对象/数组结构（只改标量/字符串）。
- 修改后校验链：编码 → 重新加密 → 解密 → 解码 →（1）逐条验证目标字段语义（g/c 验证 decrypt 与 encrypt 回环；字串/数值精确比对）；（2）逐节点对比原树与新树，除编辑路径外 tag+raw 必须完全一致；（3）再次编码结果与本次明文一致（稳定性）；（4）写盘后回读 SHA-256 校验。

---

## 5. 工具用法（`tools/ppdat_edit.py`）

```powershell
python tools/ppdat_edit.py info work/pp.dat
python tools/ppdat_edit.py list work/pp.dat --filter '^(g|gg|c|s|l|p)$'
python tools/ppdat_edit.py list work/pp.dat --nested --filter 'ainfo|psla'
python tools/ppdat_edit.py get work/pp.dat g
python tools/ppdat_edit.py get work/pp.dat ainfo.ytl
python tools/ppdat_edit.py selftest
```

修改（只对离线副本！）：

```powershell
# 写新文件（推荐先这样验证；输入不被修改）
python tools/ppdat_edit.py set work/pp_copy.dat --set-gems 200000 --set-coins 100000 --set-give-gems 500 --out work/pp_edit.dat
# 原地修改：默认先在同目录创建 pp_copy.dat.bak.YYYYMMDD-HHMMSS 再原子替换
python tools/ppdat_edit.py set work/pp_copy.dat --set-gems 200000 --set-coins 100000
# 只预览与校验，不写文件
python tools/ppdat_edit.py set work/pp_copy.dat --set-gems 200000 --dry-run
# 付费钻 = 免费钻 + 充值钻（SetRechargeGems 语义）
python tools/ppdat_edit.py set work/pp_copy.dat --set-give-gems 500 --set-recharge-gems 1500
# 其它加密字段按真实值改（s / wks / ainfo.ytl 等），普通字段按原始存储值改
python tools/ppdat_edit.py set work/pp_copy.dat --set-cipher-field s=10 --set-field mcnobp=12345
```

选项说明：

| 选项 | 说明 |
|---|---|
| `--set-gems N` | 钻石总数真实值；写 `g = encrypt(N)`；0..2,147,483,647 |
| `--set-coins N` | 金币真实值；写 `c = encrypt(N)` |
| `--set-give-gems N`（别名 `--set-free-gems`） | 免费/赠送钻；写明文 `gg = N`；必须 ≤ 钻石总数。只下调 `--set-gems` 且低于现有免费钻时，按 `SmartSetGems` 把免费钻夹到新总数并提示 |
| `--set-recharge-gems N` | 付费/充值钻；写 `g = encrypt(当前/指定免费钻 + N)`；不能与 `--set-gems` 同用 |
| `--set-field PATH=VALUE` | 按**原始存储值**改标量字段；`g/c` 要写密文（工具会提示改用 `--set-gems/--set-coins`）；`gg` 是明文 |
| `--set-cipher-field PATH=VALUE` | 按 `Pvz2NumberCrypt` 真实值改整数字段（如 `s=10`、`ainfo.ytl=8`） |
| `--out PATH` | 写新文件，输入保持不变；目标已存在需 `--force`（覆盖前会备份） |
| `--dry-run` | 完整计算 + 校验，不写任何文件 |
| `--allow-resize` | 允许输出文件字节数变化；默认要求与输入字节数完全一致 |
| `--no-backup` | 不创建备份（不推荐） |
| `--allow-protected-path` | 允许写入 `clean_install_profile_backup` / `device_backups` / `refs`（默认拒绝原地写这些目录；`--out` 从只读备份写到新路径可以） |
| `--object N` | 多存档槽时的 objects 下标（默认 0；v21 当前仅 1 个槽） |
| `--filter / --nested / --json` | `list` 的过滤、递归展开、JSON 输出；`info/get` 也支持 `--json` |

字段路径：默认相对当前 `objdata`，如 `g`、`gg`、`c`、`ainfo.ytl`、`psla[0].icl`；也可用绝对路径 `/objects[0]/objdata/g`。

安全设计：

- 不调用 adb、不访问 `/sdcard`、`/data` 等设备路径；默认拒绝原地写受保护的备份/参考目录；
- 原地修改：先写并校验备份 → 同目录临时文件 fsync → `os.replace` 原子替换 → 回读 SHA-256；任何一步失败尝试从备份恢复；
- 备份名 `pp.dat.bak.<时间戳>`，**不会覆盖游戏自己的 `pp.dat.bak`**；若将来要推回真机（本任务未做），记得游戏读档可能优先读 `pp.dat.bak`，需要同步处理；
- 默认要求输出文件长度不变；长度变化时明确报错并给出零填充余量（或显式 `--allow-resize`）。

一次实际编辑输出（工作档临时副本）：

```text
文件: tools\research_save\tmp_pp.dat
对象: objects[0] PlayerInfo uid=1.0.d1d62e48 玩家名='顽强的阳光豆'
修改 3 处:
  [1] 钻石总数 g: stored 106496 -> 1638506496; real 0 -> 200000; tag 0x24 -> 0x20
  [2] 免费/赠送钻 gg: 0 -> 500; tag 0x21 -> 0x24
  [3] 金币 c: stored 106496 -> 819306496; real 0 -> 100000; tag 0x24 -> 0x20
文件长度: 4514 -> 4514 bytes（保持不变）
校验: 目标字段语义 OK；非目标字段原始编码保持 OK（367 个未变叶子）；往返稳定 OK
已写入新文件: ...\tmp_pp_edit.dat  (4514 bytes, SHA-256 476a49ea...)
原文件未修改: ...\tmp_pp.dat
```

注意：写入 200000 钻石后游戏应显示 **200,000**；若按旧事实写 `200000<<13` 会显示 200,013。

---

## 6. 验证结果

### 6.1 自检（`python tools/ppdat_edit.py selftest`）

- **50 项 PASS，0 FAIL**（输出存 `tools/research_save/selftest_output.txt`）。
- 覆盖：Pvz2NumberCrypt 16 组 roundtrip + 7 个关键向量（含旧事实 200000<<13→200013、encrypt(200000)=1638506496）；6 个真实存档字节往返；合成 RTON fixture（430 B，覆盖全部标准 v1 标量/字符串/池/对象/数组/提前终止/RTID/Binary/0xBC）字节往返 + 全类型值断言 + 编辑稳定性；临时副本上的端到端 CLI 编辑/备份/dry-run/受保护目录/`--set-field`。

### 6.2 字节级往返（解密→编码→重加密）

| 文件 | 大小 | RTON 明文 | 零填充 | 结果 |
|---|---|---|---|---|
| `work/pp.dat` | 4514 B | 4498 B | 14 B | 完全一致 |
| `work/clean_install_profile_backup/No_Backup/pp.dat` | 7202 B | 7192 B | 8 B | 完全一致 |
| `work/device_backups/before_new_features/No_Backup/pp.dat` | 5858 B | 5849 B | 7 B | 完全一致 |
| `tools/research_save/save_1.pp.dat`（v19） | 14618 B | 14600 B | 16 B | 完全一致 |
| `tools/research_save/save_multi2.pp.dat`（v19，2 槽） | 46826 B | 46804 B | 20 B | 完全一致 |
| `tools/research_save/save_multi5.pp.dat`（v19，5 槽） | 13586 B | 13573 B | 11 B | 完全一致 |

### 6.3 编辑验证（全部在 `tools/research_save/` 临时副本上；原 `work/pp.dat` 未动）

- 工作档副本：`--set-gems 200000 --set-coins 100000 --set-give-gems 500 --out ...` → 4514→4514 B；回读真实值 200000 / 100000 / 500，付费钻 199500；367 个非目标叶子原始编码完全一致。
- 多槽样例 `save_multi2`（2 槽）：`--object 1 --set-gems 100 --set-coins 12345 --out ...` → 46826→46826 B；槽1 `g` 264→100、`c` 336180→12345，槽0（g=4830, c=1200540）不变，15234 个非目标叶子保持。
- 工作档副本原地：`--set-gems 200000 --set-give-gems 500 --set-cipher-field s=10 --set-field mcnobp=12345` → 4514→4514 B；生成 `*.bak.<时间戳>` 且与原件逐字节一致；回读 s=10、mcnobp=12345。
- clean 档副本：`--set-gems 200000 --set-coins 100000` → 7202→7202 B；g/c 真实值 200000/100000；其余字段不变。
- 字符串：`--set-field n=测试玩家名字`（同字节数）→ 4514→4514；`--set-field l=测试`（0x81→0x82，+7 B，由 14 B 填充余量吸收）→ 4514→4514；超长名字 → 默认拒绝（4514→4562），加 `--allow-resize` 后成功（4562 B）并生成备份。
- 语义边界：先 `--set-gems 1000 --set-give-gems 500`，再只 `--set-gems 100` → 免费钻被夹到 100、付费 0（SmartSetGems 语义）；`--set-give-gems 999999`（超过总数）→ 报错；`--set-gems + --set-recharge-gems` → 报错；`--set-gems + --set-field g=...` → 重复修改报错；`--out` 已存在 → 报错需 `--force`；`--dry-run` 不改文件；`device_backups` 下的副本原地写被拒绝，`--out` 正常。
- 原件校验：`work/pp.dat` 在全部测试前后 SHA-256 均为 `33ac176cff7abbec7c963b72572082190d211d885b436f38b60d8879981c018b`。

---

## 7. 限制与后续建议

- RTON 仅支持标准 v1（不支持 0xB0..0xBB 紧凑类型）；当前没有对象/数组增删、键改名、二进制/RTID 编辑；字符串池 `0x90` 定义不能改成非 ASCII（会报错）；`0x91/0x93` 池引用被编辑后会写成直接字符串。
- 币种真实值上限按有符号 int32 显示范围取 2,147,483,647；游戏 UI 自身可能还有更小上限/溢出逻辑，超大值需自行离线验证。
- 默认要求输出文件长度不变；若存档零填充余量为 0，即使只把 `0x24` 改成 `0x20` 也可能触发 `--allow-resize` 报错，这不代表数据损坏，只是需要显式允许长度变化。
- 4.3.42 的签名是否在离线读档时强制校验**未做真机验证**；`ErrorCode_Fake*Sign` 提示在线/服务端路径可能有检查。工具不改签名。
- 教学字段 `etnpa / hter / td / md / kzn / mcnobp` 的语义部分来自 task-2 的代码线索和快照相关性，最终的 `SkipTutorials` 对照实验（真机触发跳过教学后导出 `pp.dat` 做 diff）尚未做；建议由 lead 在获得设备许可后验证。
- 未来可做：多槽批量修改（`--object all`）、签名算法研究、按世界/关卡解锁字段的语义化编辑（目前可用 `--set-field` / `--set-cipher-field` 原始路径改）。

## 8. `tools/research_save/` 证据清单

- `probe_saves.py`、`diff_saves.py`、`types_dump.py`：解密/解码三份 4.3.42 快照与 Pvz2Tool 样例，输出 tag/字段差异。
- `verify_cipher.py` + `verify_cipher_output.txt`：Pvz2NumberCrypt 与 `Pvz2NumberCrypt.kt` 参考实现逐值对拍，并解释旧事实 200,013。
- `find_currency_ptrs.py`、`xref_strings.py`、`disasm_currency.py`、`disasm_wrappers_full.py`、`disasm_playerinfo_money.py`、`disasm_level_getters.py`：Lua→native 货币/关卡方法定位与反汇编。
- `Pvz2NumberCrypt.kt`、`dream.yml`、`JsPvz.kt`、`PpDatSaves.kt`、`PvzSaveFileManager.kt`、`pvz2tool_README.md`：Pvz2Tool 参考资料。
- `save_1.pp.dat`、`save_2.pp.dat`、`save_multi2.pp.dat`、`save_multi5.pp.dat`：Pvz2Tool 样例存档（仅用于字节往返与货币交叉验证）。
- `selftest_output.txt`、`info_work.txt`、`info_clean.txt`、`info_before.txt`：本次验证输出。

---

生成时间：2027-01-02（Asia/Shanghai）。作者：saveedit（PvZ2 4.3.42 逆向组，task-4）。