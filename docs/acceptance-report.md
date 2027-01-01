# 独立验收报告 — PvZ2 4.3.42 离线改造版

- 验收人：lead（监督会话）
- 验收对象：`out/pvz2_4.3.42_offline.apk`
  - 大小：`2,509,235,106` 字节
  - SHA-256：`C21B974542B9EF5FFC9FE53276E6B180966C008FCB090891ABF6E3513E724447`
- 验收时间：2027-01-02 02:45–03:10（设备时钟比主机快约 5 秒，日志均为设备时间）
- 验收环境：
  - Windows 主机 + MuMu 模拟器**实例 1**（`127.0.0.1:16416`，Android 15，ARM64 转译），与目标会话使用的实例 0（`emulator-5554`）完全隔离；
  - 通过 `MuMuManager.exe sh -v 1` 的 root shell 读写 `/data/data/com.popcap.pvz2cthdbk/files/No_Backup/pp.dat`；
  - 使用 `tools/ppdat_edit.py info` 离线解密存档核对真实钻石数（不是只看界面）；
  - 抓取 `adb logcat -v time` 核对 `TWPurchase`、`PaymentHook`、`network dispatch req=V912/V913` 等关键日志。
- 验收方法：清数据全新安装测试 → 旧存档恢复测试 → 点击悬浮条购买（标题页与关卡内）→ 强杀重启 → 静态校验；截图与存档文件均保存在本地 `work/supervisor/build/`，关键截图见 `docs/evidence/`。

## 1. 静态校验

| 项目 | 结果 |
| --- | --- |
| 包名 / 版本 | `com.popcap.pvz2cthdbk` / `4.3.42`（versionCode 1935） |
| APK 签名 | `apksigner verify` 通过：v2=true、v3=true、v1=false；证书 SHA-256 `2083677438ff1192fa687dfc338c682fa9fb38878ceba17188f8fa43f17fb35b`（`CN=PVZ2 Offline`） |
| zipalign | `zipalign -c -p 4` 通过（无输出即通过） |
| 权限 | **无 `android.permission.INTERNET`**；仅有 WAKE_LOCK / VIBRATE / GET_TASKS / READ_PHONE_STATE / READ_EXTERNAL_STORAGE / WRITE_EXTERNAL_STORAGE / ACCESS_NETWORK_STATE / SYSTEM_ALERT_WINDOW |
| native ABI | `arm64-v8a` |
| 包内 helper | `classes7.dex` 长度 19,208，SHA-256 `a7892564bc9220c88282ba58…`，与 `work/helper_classes.dex` 一致 |
| 包内 libSrc | `lib/arm64-v8a/libSrc.so` SHA-256 `8c4031576ecfcc52993643fc4ef1ef227319fc00c5fac08e7ff78b062976eaeb`，与 `work/patched_libs/libSrc_payfix.so` 一致（含 `0x4ceae44` NOP 支付补丁） |
| 调试残留 | helper dex 中已无外部 override 读取逻辑（仅保留未使用的 `OVERRIDE_DIR` 常量字符串与 `FileInputStream` import；`getExternalStorageDirectory` 不存在），无请求体调试日志调用 |

## 2. 功能验收

### 2.1 清数据首次启动 + 标题页悬浮条（通过）

- `adb shell pm clear com.popcap.pvz2cthdbk` → 启动 → 欢迎昵称弹窗点确定 → 标题页；
- 日志 `I/System.out: OFFLINEPAY ui installed`；
- 标题页顶部出现 `离线钻石商店 | 20钻 | 105钻 | 215钻 | 330钻`，按钮可点击。

### 2.2 全新档购买 20 钻：到账并写盘（通过）

- 点击 `20钻`（约 902,47）；日志：
  - `V/TWPurchase: PaymentHook( 0 )`
  - `V/TWPurchase: PayOrderId: OFFLINE1798829705505, PayTypeId: unknown`
  - `I/System.out: OFFLINEPAY fired ptr=140181598466096 sku=com.popcap.ios.chs.PVZ2.diamonds3 order=OFFLINE1798829705505`
  - `I/AndroidHttpTransaction: SetRequestHeader( name:"req", value:"V912" )` → `D/Debug: network dispatch req=V912`
  - `SetRequestHeader( name:"req", value:"V913" )`
- `pp.dat` 由 `g=0`（4514 字节）→ **`g=20`**（4634 字节，SHA-256 `e9ae1048…`）；
- 首次测试时购买后界面出现“服务器通讯中…”遮罩（未自动消失）；后续旧档测试中购买 105 钻未再出现该遮罩（见 2.4）。

### 2.3 旧存档恢复（通过）

- 将 `work/device_backups/at_0204/` 的 `No_Backup` 文件推到实例 1，属主 `u0_a51`、权限 600、restorecon；
- 启动后标题页显示昵称 **「顽强的阳光豆」**、0 钻；`pp.dat` `info` 确认 `n='顽强的阳光豆'`、`g=0`（5858 字节，SHA-256 `c73f11e4…`）；
- 截图：`docs/evidence/title_old_save.png`。

### 2.4 点击「开始游戏」：弹窗与进入关卡（通过，弹窗为已知问题）

- 点击「开始游戏」（960,865）；日志依次发出 `V437`、`V205`、`V316`、`V303`、`V900`、`V206` 请求；
- 场景已加载为「神秘埃及-第 1 天」，同时弹出「网络故障 / 网络不稳定，云存档同步失败，请稍后再试。」（截图 `docs/evidence/start_popup_network.png`）；
- 点击「确定」（960,690）后弹窗关闭，出现埃及第 1 天引导对白（“欢迎来到我们本次旅行的第一站，神秘的古代埃及。”→“点击继续游戏”→ 博士对白），关卡场景与引导正常；
- 悬浮条在关卡内同样可见可用（截图 `docs/evidence/ingame_egypt1.png`）；
- 结论：弹窗**未消除**，但不阻塞进入游戏。

### 2.5 关卡内购买 105 钻（旧存档）：到账 + 重启持久化（通过）

- 在埃及第 1 天界面点击 `105钻`（约 1000,48）；设备时间 03:01:19 日志：
  - `PaymentHook( 0 )`、`OFFLINEPAY fired ptr=140181598485216 sku=com.popcap.ios.chs.PVZ2.diamonds4 order=OFFLINE1798830079205`
  - `network dispatch req=V912`、`offline observed sku=…diamonds4`、`network dispatch req=V913`；
- `pp.dat`：`n='顽强的阳光豆'`、`g` 由 0 → **105**（5954 字节，SHA-256 `137fe1ee44fc9d45c1b837b43cb75d5693acd126ff1a23bae4fc5c5bd4427b29`）；
- `am force-stop` 后重新启动（本次第 1 次即成功），标题页正常；`pp.dat` 仍为 `g=105`、昵称不变、SHA-256 完全一致 → **持久化确认**。

### 2.6 215 钻 / 330 钻（通过，监督补测）

- 在旧档 `g=105` 基础上，于标题页依次点击 `215钻`（约 1092,52）与 `330钻`（约 1180,52）；设备时间 03:11:32 / 03:11:42 日志均出现 `PaymentHook( 0 )`、`OFFLINEPAY fired ptr=140181598484416`、SKU `diamonds5` / `diamonds6`、`network dispatch req=V912`、`req=V913`；
- `pp.dat`：`g` 105 → **650**（+215+330，6026 字节，SHA-256 `c9d24a0c01f2d8ff925f2cbe0192f9e47597c4da42058155efcc60b1cad703e7`）；
- `am force-stop` 后重新启动（第 1 次即成功），`pp.dat` 仍为 `g=650`、昵称不变、SHA 一致 → 持久化确认。

## 3. 启动稳定性（重点问题）

### 3.1 交付包实测（独立实例 1，2027-01-02 02:55–03:12）

崩溃表现：`TWPurchase.Native_SDKInitEnd` 抛出 `Scudo ERROR: invalid chunk state when deallocating address ...`，Java 栈顶 `TWPurchase$1$1.onResponse(TWPurchase.java:169)`，随后 SIGABRT，进程退出；崩溃前最后一条业务日志为 `GetDeviceID called: thread=main isUI=true DEBUG=false mDebugDeviceID=null`。

| 时间 | 场景 | 结果 |
| --- | --- | --- |
| 02:55:33 | 购买 20 钻后 force-stop 重启 | 02:55:42 崩溃（Scudo） |
| 02:57:20 | 替换旧存档后启动 | 02:57:29 崩溃（Scudo） |
| 02:58:09 | 连续第 1 次重开 | 02:58:17 崩溃（Scudo） |
| 02:58:32 | 连续第 2 次重开 | 02:58:41 崩溃（Scudo） |
| 02:58:56 | 连续第 3 次重开 | 02:59:04 成功进入标题 |
| 03:02 | 购买 105 钻后 force-stop 重启 | 第 1 次成功 |
| 03:11 | 购买 215/330 钻后 force-stop 重启 | 第 1 次成功 |

- 交付包独立实测 **6 次启动 4 次崩溃（约 2/3）**；崩溃后重开 1–2 次可恢复进入标题；已写盘存档不受影响（各次崩溃后 `pp.dat` 仍分别为 g=20 / g=105 / g=650）；
- 数据库目录 `databases/` 为空（helper 启动时已 `deleteDatabase("TW_OFFLINE_RECORD")`）仍崩溃 → **删除该 DB 不能根治**；
- 目标会话在 emu0 还抓到另一种形态：GLThread 在 libhoudini 中 SIGSEGV（fault addr `0xdead1007`，tombstone_13）；
- 目标会话实验（均未采用）：
  1. `make_stab_lib.py`：把 `Native_SDKInitEnd`（0x4cffdc0）改为 ret → 6 次启动 1 次崩，崩溃点转移到 `SDKLoginStartHook` 之后，仅降低概率；
  2. `patch_initsdk_stub.py`：空实现 `TWPurchase.InitializeSDK` → 6/6 启动不崩，但购买 V912/V913 发出后 `g` 仍为 0 且界面卡加载页，支付链路失效；
  3. 最终保持 02:51 已验证可购买版本，`out/` 未被实验包覆盖（交付包 SHA 前后一致）；
- 结论：native 堆/对象损坏，根因未在限时内安全定位；使用时应预期偶发/高概率启动闪退，重开 1–2 次，勿卸载或清数据。


## 4. 结论

- **硬指标已满足**：联网请求全部本地打桩（无 INTERNET 权限）；四个档位 20/105/215/330 均实测直接成功并真实加钻（0→20、0→105、105→650），写入 `pp.dat`，强杀重启后钻石保持；旧存档「顽强的阳光豆」恢复并保留，可进入埃及第 1 天。
- **未解决/限制**：启动 Scudo 崩溃未根治（约 2/3 概率，重开 1–2 次可恢复）；云同步弹窗仍在（可点确定继续）；游戏内真实商店/HUD 未恢复，购买入口为自定义悬浮条；签到/“?”等联网入口为空应答；仅 MuMu Android 15 转译环境验证，未上真机。
- **结论**：可作为“离线单机 + 悬浮条买钻”的可用改造版交付，但必须连同上述稳定性、UI 与未验证项如实说明；不能宣称所有联网功能已完整恢复或启动稳定。

## 5. 未验证 / 限制

- 真机未验证，仅 MuMu 模拟器 Android 15 ARM64 转译环境；
- 长时间游玩、关卡战斗完整流程、退出重进关卡未做完整回归；
- 云同步弹窗来源未消除；真实游戏内商店入口未恢复（以自定义悬浮条替代）；
- 签到（V389）、「?」（V1391）等联网入口仍为本地空成功应答，功能不完整；
- 原始旧档备份 `work/pp.dat`（4514 字节，p=[1,2,3,13]）与 `at_0204` 备份（5858 字节）不同；本次恢复与验收使用 `at_0204`（目标会话确认其为用户旧档备份）。
