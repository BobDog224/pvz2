# 独立验收报告 — PvZ2 4.3.42 离线改造版（v3 定稿）

- 验收人：lead（监督会话）
- 验收对象（最终）：`out/pvz2_4.3.42_offline.apk`（v3）
  - 大小：`2,509,235,106` 字节
  - SHA-256：`f9cbf6590056fb9008dd255d8fd8c525473cf5f7a8896e33591783b9b9aa5fff`
- 历史版本：v2 `C21B974542B9EF5FFC9FE53276E6B180966C008FCB090891ABF6E3513E724447`（存在“进地图清空钻石/植物”严重 bug，已废弃；见 §3）
- 验收时间：2027-01-02 02:45–03:15（v2 验收）、09:09–10:03（清档 bug 发现与 v3 修复回归）
- 验收环境：Windows 主机 + MuMu 模拟器；目标会话使用**实例 0**（`emulator-5554`，用户游玩设备），监督独立验证使用**实例 1**（`127.0.0.1:16416`，Android 15，ARM64 转译）；通过 root shell 读写 `/data/data/com.popcap.pvz2cthdbk/files/No_Backup/pp.dat`；用 `tools/ppdat_edit.py` 离线解密核对真实钻石与植物列表；抓取 `adb logcat -v time` 核对 `TWPurchase`、`PaymentHook`、`network dispatch req=V912/V913` 等。

## 1. 静态校验（v3）

| 项目 | 结果 |
| --- | --- |
| 包名 / 版本 | `com.popcap.pvz2cthdbk` / `4.3.42`（versionCode 1935），`arm64-v8a` |
| APK 签名 | `apksigner verify` 通过：v2=true、v3=true、v1=false；证书 SHA-256 `2083677438ff1192fa687dfc338c682fa9fb38878ceba17188f8fa43f17fb35b`（`CN=PVZ2 Offline`） |
| zipalign | 通过 |
| 权限 | **无 `android.permission.INTERNET`**；仅 WAKE_LOCK / VIBRATE / GET_TASKS / READ_PHONE_STATE / READ_EXTERNAL_STORAGE / WRITE_EXTERNAL_STORAGE / ACCESS_NETWORK_STATE / SYSTEM_ALERT_WINDOW |
| 包内 helper | `classes7.dex` 19,096 字节，SHA-256 `569aee85a3981af5…`，与 `work/helper_classes.dex` 一致；helper 源码/ dex 中**无** `readOverride`/`OVERRIDE_DIR`/`stub_override`/`FileInputStream`；`GetNetworkStatus` 保持 `2` |
| 包内 libSrc | SHA-256 `f655faf8d9daa150ec3a108fca33c48ca22bd35b6c28ea1d95dd077dd12cb46e`，与 `work/patched_libs/libSrc_cloudfix2.so` 一致；已核对 NOP 字节：`0x2363cd8`=`1f2003d5`、`0x2364b68`=`1f2003d5`（另含 v2 支付补丁 `0x4ceae44`） |

## 2. 功能验收（v2 阶段，v3 保留）

### 2.1 清数据首次启动 + 悬浮条

- `pm clear` → 启动 → 欢迎昵称弹窗点确定 → 标题页；日志 `OFFLINEPAY ui installed`；标题页顶部显示 `离线钻石商店 | 20钻 | 105钻 | 215钻 | 330钻`。

### 2.2 四档购买均到账并写盘

- 全新档 20 钻：点击 `20钻` → `PaymentHook( 0 )`、`OFFLINEPAY fired ptr=…`、`network dispatch req=V912`、`req=V913`；`pp.dat` `g 0→20`（4514→4634 字节，SHA `e9ae1048…`）。
- 旧档（顽强的阳光豆，g=0）关卡内 105 钻：`PaymentHook( 0 )`、`V912/V913`；`g 0→105`（5954 字节，SHA `137fe1ee…`）；`force-stop` 重启后仍 105（SHA 一致）。
- 旧档 215 钻 + 330 钻：`V912/V913` 正常；`g 105→650`（6026 字节，SHA `c9d24a0c…`）；重启后仍 650（首次即成功）。
- 购买链路：`FirePaymentComplete` → 原生 `V912` 校验（本地桩 `s=1`）→ 原生 `AddGems` → 保存 → `V913` 同步。

### 2.3 旧档与向日葵（v3 最终恢复）

- 用户旧档 `work/pp.dat` 的 `p=[1,2,3,13]`（1=向日葵、2=豌豆、3=坚果、13=土豆雷）；恢复用的 `at_0204` 备份因云同步清档 `p=[]`，导致向日葵消失。
- v3 在 `pp_plantfix.dat` 中补回：`p=[1,2,3,13,6]`（6=卷心菜投手，第 1 关奖励），保留 `g=7920、c=650、昵称=顽强的阳光豆、l=egypt2`；其余 410 个字段与备份完全一致。
- 已在实例 1 的 Egypt3 关卡内按返回键打开「选择你的植物」：**向日葵位于第一格，已解锁可选（50 阳光、Lv1）**，同时豌豆、坚果、土豆雷、卷心菜投手、冰冻生菜可选（截图 `docs/evidence/seed_chooser_sunflower.png`）。
- 说明：埃及第 2 关是固定植物的“卷心菜投手+能量豆”教学关，无选卡（关卡设计）；普通关卡/卡组界面已恢复向日葵。

### 2.4 点击开始游戏与弹窗

- 点击开始后弹「网络故障 / 网络不稳定，云存档同步失败，请稍后再试。」→ 点「确定」可正常进入世界地图/关卡（弹窗未消除，见 §5）。

## 3. v2 严重 bug：进地图清空钻石与植物（已由 v3 修复）

### 3.1 发现过程

用户反馈“打完第一关后没有向日葵”。检查 emu0 存档发现：`p=[]`（原 `[6]`）、`g=0`（原 7920）、`c=650` 保留、`l=egypt2`；文件从 7250 字节变 7274。进一步对照实验：

- 把用户 09:09 的**未修改备份**（g=7920、c=650、p=[6]）推到独立实例 1；启动后标题页 g=7920/p=[6] 正常；
- 点「开始游戏」→ 点云同步弹窗「确定」→ 进入世界地图；
- 拉取 `pp.dat`：**g=0、p=[]、c=650**；日志依次发出 `V437 → V205 → V316 → V303 → V900 → V206 → V303`。
- 结论：与改档/签名无关，是交付包自身的云同步流程所致；`at_0204` 的 `p=[]` 也是同一原因（之前就发生过）。

### 3.2 根因定位（目标会话静态分析 + 监督对照）

- `V316` = `S2C_ICloud_GetPlayerInfo`；成功回调一次性应用云端玩家数据：
  - `0x2363cd8` 调用 `0x25543a0(player, cloud+0x18)`，内部按 `p.g1` 调 `SetGems` → 空响应默认 0 → 清钻石（标记测试：`g1=2222` → 存档 g=2222，确认字段）；
  - `0x2364b68` 调用 `0x25810dc(player, cloud+0xf8=pl)` → 用空植物列表覆盖本地植物拥有列表；
- 被排除的方案：
  - `V316` 外层 `r=1`（错误分支）：保住 g/p，但点确定后退回标题、无法进图 → 不可用；
  - `V205 pr.m=true,s=true`：弹“本地和云端进度不同”对比框；选择本地进度后仍会发 V316 → 仍清档；
  - `V205` 外层错误：仍无法进图；
  - `GetNetworkStatus=0` 离线分支：启动弹离线提示，但点开始被网络错误拦回标题 → 无法游戏；
  - V316 成功响应变体：`p.g`=7920、顶层 `gc`、`p.g1`、带/不带 `pl` 等——空/缺省仍清档；`pl` 条目可改植物但字段结构复杂且会覆盖后续解锁，不适合。

### 3.3 v3 修复

- native 两处 `BL → NOP`（`libSrc_cloudfix2.so`）：`0x2363cd8`（跳过云端钻石写回）、`0x2364b68`（跳过云端植物列表写回）；
- 保留 V316 成功流程，云同步不中断，可正常进图；helper 保持正常成功响应；不再读取 override；`GetNetworkStatus` 保持 2。
- 云同步弹窗仍在（已知问题），但不再清空本地钻石/植物。

## 4. v3 回归验证

### 4.1 独立实例 1（无 override 最终包）

| 步骤 | 结果 |
| --- | --- |
| a. `pp_plantfix`（g=7920、c=650、p=[1,2,3,13,6]、l=egypt2）启动→开始→确定→进地图 | **g=7920、p=[1,2,3,13,6]、c=650 全部保留**（7250 字节；`cf_final_stepA.dat`） |
| b. 点悬浮条买 105 钻 | **g=8025**、p=[1,2,3,13,6] 不变（`cf_final_stepB.dat`） |
| c. 强杀重启→开始→确定→进地图 | **g=8025、p=[1,2,3,13,6]、c=650 仍保留**（`cf_final_stepC.dat`） |
| d. Egypt3 测试档进图 | p=[1,2,3,13,6] 保留；关卡加载正常；关卡内返回键打开「选择你的植物」：**向日葵已解锁可选**（`cf_final_seedchooser_sunflower.png`） |

### 4.2 用户设备 emu0

- 安装 v3（`adb install -r -t`），写回 `pp_plantfix.dat`（属主 u0_a59、600、restorecon）；
- 启动（首试成功）→ 标题页：g=7920、p=[1,2,3,13,6]、c=650（7250 字节）；
- 点「开始游戏」→ 弹窗「确定」→ 世界地图：`pp.dat` 仍为 **g=7920、p=[1,2,3,13,6]、c=650、7250 字节**（v2 同流程会变 g=0/p=[]/7274 字节）；截图 `docs/evidence/emu0_after_v3_map.png`；
- 设备当前状态：v3 已安装，上述存档已恢复，停在世界地图（第 2 关已解锁）。

## 5. 未解决 / 限制

1. **启动 Scudo 崩溃未根治**：交付包独立实测 6 次启动 4 次在 `TWPurchase.Native_SDKInitEnd` 报 `Scudo ERROR: invalid chunk state` → SIGABRT（另一轮 5 次中 3 次）；另见 GLThread 在 libhoudini 中 SIGSEGV（`0xdead1007`，tombstone_13）。重开 1–2 次可恢复；已写盘存档不受影响；`TW_OFFLINE_RECORD` 清理无效。目标会话验证过跳过 `Native_SDKInitEnd`（约 1/6 崩，转移）与空实现 `TWPurchase.InitializeSDK`（6/6 不崩但购买失效）均弃用。
2. **云同步弹窗未消除**：每次开始仍弹「网络故障/云同步失败」，点确定可进图；v3 起不影响本地数据。
3. **真实游戏内商店/HUD 未恢复**：购买入口为顶部自定义悬浮条，不是原生商店 UI。
4. 埃及第 2 关为固定植物教学关（无选卡）；后续普通关卡/关内卡组界面已有向日葵。
5. 签到（V389）、「?」（V1391）等联网入口为空成功应答，功能不完整。
6. 仅 MuMu 模拟器 Android 15（ARM64 转译）验证，未上真机；v3 回归重点测了 105 档，215/330 档在 v2 阶段已实测到账（v3 未改支付链路）。
7. 卸载会清空本地存档；请覆盖安装。旧档/修复档备份在 `work/supervisor/build/`（见 `docs/evidence/ppdat-verification.md`）。

## 6. 结论

- **硬指标满足**：联网请求全部本地打桩（无 INTERNET 权限）；四档 20/105/215/330 均实测直接成功并真实加钻、写盘；v3 修复后重启→开始→进图不再清空钻石与植物，105 钻买入（7920→8025）重启再进图保持；旧档「顽强的阳光豆」的 7920 钻、650 金币与向日葵/豌豆/坚果/土豆雷/卷心菜投手已恢复，选卡界面确认向日葵可选。
- **仍未解决**：启动 Scudo 崩溃未根治（重开 1–2 次）；云同步弹窗仍在（可确定继续、不再清档）；真实商店/HUD 未恢复（悬浮条替代）；签到/“?” 空应答；仅模拟器验证。
- **结论**：v3 可作为“离线单机 + 悬浮条买钻 + 存档/植物持久化”的可用改造版交付；上述稳定性、弹窗与 UI 限制需如实告知使用者。
