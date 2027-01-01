# 植物大战僵尸2 4.3.42 离线改造版（购买直通 + 联网桩）

> 仅用于个人离线单机游玩、逆向学习与 Android 改造研究；请勿传播或商用。原版 APK 与游戏资源版权归拓维信息 / PopCap / EA 所有。

本仓库记录对《植物大战僵尸2（奇妙时空之旅）》4.3.42（包名 `com.popcap.pvz2cthdbk`，versionCode 1935，目标包 `baokai_4.3.42_1935_3_dj2.0-4.0.1-1.apk`）的离线改造：

- 所有联网请求在本地用桩应答，APK **不申请 INTERNET 权限**；
- 标题页/关卡内新增「离线钻石商店」悬浮条，点击档位即走游戏原生支付成功链路并**真实加钻、写盘持久化**；
- 保留用户旧存档（昵称「顽强的阳光豆」），旧档可正常进入埃及第 1 天并购买钻石。

## 交付物

| 文件 | 说明 |
| --- | --- |
| `out/pvz2_4.3.42_offline.apk`（本地工作区） | 最终改造 APK，大小 2,509,235,106 字节（2.5 GB） |
| `docs/交付说明.txt` | 面向使用者的安装、功能、已知问题与存档恢复说明 |
| `docs/acceptance-report.md` | 监督方独立验收报告（测试环境、用例、日志/存档证据、未验证项） |
| `docs/research/*.md` | 支付链路、云同步协议、存档格式、商店 HUD 等逆向研究笔记 |
| `patches/` | 相对原版反编译工程的 22 个改动文件、完整 diff、helper 与支付/稳定性 native 补丁脚本 |

**最终 APK 校验**

- 大小：`2,509,235,106` 字节
- SHA-256：`C21B974542B9EF5FFC9FE53276E6B180966C008FCB090891ABF6E3513E724447`
- 签名：APK Signature Scheme v2 + v3 验证通过；证书 SHA-256 `2083677438ff1192fa687dfc338c682fa9fb38878ceba17188f8fa43f17fb35b`（`CN=PVZ2 Offline`）
- 权限：无 `android.permission.INTERNET`（另有 WAKE_LOCK / VIBRATE / GET_TASKS / READ_PHONE_STATE / 存储 / ACCESS_NETWORK_STATE / SYSTEM_ALERT_WINDOW）
- 包名/版本：`com.popcap.pvz2cthdbk` / `4.3.42`（1935），`arm64-v8a`
- 包内 `classes7.dex` 为本版 helper（SHA-256 `a7892564…`），`lib/arm64-v8a/libSrc.so` 为含支付补丁的版本（SHA-256 `8c403157…`）

### 下载

GitHub 普通仓库单文件限制 100 MB、Release 单资产限制 2 GB，2.5 GB 的 APK 无法作为单文件上传，因此：

- Release 页面：<https://github.com/BobDog224/pvz2/releases/tag/v4.3.42-offline-v2>

- Release **v4.3.42-offline-v2** 中提供分卷与校验文件（GitHub 上传长连接偶发停滞，故 2.5 GB 拆为 1 个大卷 + 8 个小卷；单卷均 <2 GB）：
  - `pvz2_4.3.42_offline.apk.part1`（1,254,617,553 字节）— SHA-256 `d039f24fc1f0722f0eb1184444e6c20016263bad52eaa7db404c58218d160684`
  - `pvz2_4.3.42_offline.apk.part2.001` … `pvz2_4.3.42_offline.apk.part2.008`（各 156,827,194 字节，末卷 156,827,195 字节）— 各卷 SHA-256 见 `docs/SHA256SUMS.txt`（Release 同名附件）
  - `SHA256SUMS.txt`、`pvz2_4.3.42_offline_README_zh.txt`（同 `docs/交付说明.txt`）
- 下载全部分卷后合并（顺序：`part1` → `part2.001` → … → `part2.008`）：
  - Windows：`copy /b pvz2_4.3.42_offline.apk.part1 + pvz2_4.3.42_offline.apk.part2.001 + pvz2_4.3.42_offline.apk.part2.002 + pvz2_4.3.42_offline.apk.part2.003 + pvz2_4.3.42_offline.apk.part2.004 + pvz2_4.3.42_offline.apk.part2.005 + pvz2_4.3.42_offline.apk.part2.006 + pvz2_4.3.42_offline.apk.part2.007 + pvz2_4.3.42_offline.apk.part2.008 pvz2_4.3.42_offline.apk`
  - Linux/macOS：`cat pvz2_4.3.42_offline.apk.part1 pvz2_4.3.42_offline.apk.part2.00* > pvz2_4.3.42_offline.apk`
  - 合并后必须校验完整 APK SHA-256 `C21B974542B9EF5FFC9FE53276E6B180966C008FCB090891ABF6E3513E724447`（大小 2,509,235,106 字节）；各分卷可先用 `docs/SHA256SUMS.txt` 核对；
- 若 Release 资产不可用或下载受限，请在本地按 `docs/交付说明.txt` 从工作区 `out/` 获取。

## 已实现功能

### 1. 联网请求本地打桩

HTTP 层（`AndroidHttpTransaction`）在本机拦截请求并交给 `OfflineHttpStub` 生成应答，不发起真实网络请求。

- 原有离线版桩：`I4` / `V245` / `I7` / `V1270` / `V202` / `PVZ2_V` / `PVZ2_PC`；
- 新增支付与云同步相关桩：
  - `V437` → `{"i":"V437","r":0,"d":{"pr":{"m":true}}}`
  - `V900` → `{"i":"V900","r":0,"d":{"gem":0,"g":0,"nfc":0,"bl":[],"pl":[]}}`
  - `V845`（createPayment）→ 返回订单号 `oi`；
  - `V912`（validatePayment，发奖核心）→ `{"i":"V912","r":0,"d":{"pdi":"<SKU>","s":1,"on":"<order>","ol":[]}}`；
  - `V913`（syncPayment）→ `{"i":"V913","r":0,"d":{"on":"<order>","pdi":"<SKU>","oi":0,"ntc":0,"bl":[]}}`；
- 其余云端请求返回 SALT 加密的空成功 `{}`；
- **不再读取外部 `stub_override` 目录**（helper 中仅残留未使用的常量字符串与 import，无任何文件读取代码）；
- 原 APK 的联网入口（更新、统计、登录 SDK 的真实网络）均被离线桩/空实现替代。

### 2. 离线钻石商店与支付直通

标题页与关卡内顶部显示悬浮条：`离线钻石商店 | 20钻 | 105钻 | 215钻 | 330钻`。

点击档位后：

1. helper 调用 `TWPurchase.FirePaymentComplete(mNativeDriverPtr, 0, order, "unknown")`（原生支付成功回调，等价于渠道支付成功）；
2. 原生 `onPaymentSuccess` 发起 `V912` 校验请求 → 本地桩返回 `s=1` 与对应 SKU；
3. 原生奖励发放逻辑 `0x256e178` 按 `gem` 分支调用 `AddGems(PlayerInfo, 20/105/215/330)` 写入存档并触发保存；
4. 原生再发 `V913` 同步请求 → 本地桩返回成功。

关键 native 补丁（`tools/make_payfix_lib.py`）：`libSrc.so` 的 `0x4ceae44` 处 `cbz x8, ...`（`onPaymentSuccess` 对 `broker+0x118` 的玩家信息空指针检查）改为 NOP。该检查仅在完整 `createPayment(V845)` 流程中才会被赋值；NOP 后发奖路径使用既有的全局 `PlayerInfo` 回退（`0x43fcfa0(*(uint64_t*)0x63ea078)`），不影响加钻。

档位与 SKU：20钻=`com.popcap.ios.chs.PVZ2.diamonds3`，105钻=`diamonds4`，215钻=`diamonds5`，330钻=`diamonds6`；数量来自游戏 native 商品配置，helper 不伪造余额。

### 3. 旧存档兼容

- 旧档备份来自 `work/device_backups/at_0204/`（`No_Backup` 全部文件），恢复后标题显示「顽强的阳光豆」，0 钻。
- 独立实例上恢复旧档后成功进入埃及第 1 天，并在关卡内购买 105 钻：`g 0→105`，强杀重启后仍为 `105`。

## 独立验收结果（摘要）

完整证据见 [`docs/acceptance-report.md`](docs/acceptance-report.md)。

| 验收项 | 结果 |
| --- | --- |
| APK 静态校验：v2+v3 签名、zipalign、无 INTERNET 权限、包名/版本 | 通过 |
| 清数据首次启动、标题页、悬浮条显示 | 通过 |
| 点击 20 钻：V912/V913 发出、`pp.dat` 由 `g=0` 变 `g=20`、写盘 | 通过 |
| 重启后 20 钻仍在（即使重启进程崩溃，存档仍为 20） | 通过 |
| 旧存档恢复：昵称「顽强的阳光豆」、0 钻、悬浮条 | 通过 |
| 点击「开始游戏」：进入埃及第 1 天；云同步弹窗点「确定」后可正常继续 | 通过（弹窗仍在，已知问题） |
| 关卡内购买 105 钻：`g 0→105`、V912/V913 正常 | 通过 |
| 购买后强杀重启：`g=105`、昵称不变、文件 SHA 一致 | 通过 |
| 215 钻 / 330 钻档位（旧档 g=105 基础上） | 通过：`g 105→650`（+215+330），重启后仍 650（首次成功） |
| 真机验证 | 未做（仅 MuMu Android 15 ARM64 翻译环境） |
| 启动稳定性：独立实例 6 次启动 4 次在 `Native_SDKInitEnd` 报 Scudo→SIGABRT；重开 1–2 次可恢复；存档不受影响 | **未修复**（如实声明） |

## 已知问题与风险（如实声明）

1. **云同步弹窗未消除**：点击「开始游戏」后仍弹「网络故障 / 网络不稳定，云存档同步失败，请稍后再试。」，点「确定」可正常进入游戏。来源不在 APK 内可见的旧 Lua/对话框路径（详见 `docs/research/cloudproto.md`）；未解决。
2. **不是游戏内真实商店入口**：世界地图 HUD / 商店按钮仍不显示，购买入口是 Java 悬浮条（`OfflineHttpStub.installUi`），不是原生商店 UI，也不是 `ShowCoinStore` 调起的商店。
3. **启动稳定性**：**未根治**：交付包独立实测 6 次启动中 4 次崩溃（`TWPurchase.Native_SDKInitEnd` 报 `Scudo ERROR: invalid chunk state when deallocating address …` → SIGABRT；另一轮 5 次中 3 次）；目标会话还抓到 GLThread 在 libhoudini 中 SIGSEGV（fault addr `0xdead1007`，tombstone_13）。清理 `TW_OFFLINE_RECORD` 数据库无效（数据库为空仍崩）。目标会话尝试过两种绕过：跳过 `Native_SDKInitEnd`（降到约 1/6，崩溃转移到 `SDKLoginStartHook` 之后）与空实现 `TWPurchase.InitializeSDK`（6/6 不崩但购买不到账、卡加载页），均未采用；交付包保持 02:51 已验证可购买版本。**遇到启动闪退请重开 1–2 次；不要卸载或清数据。**
4. **其他联网入口**：签到（V389）、「?」（V1391）等仍返回空成功数据：签到可能无界面、「?」仍提示「操作失败，请稍后重试」。
5. **未验证**：真机、长时间游玩、真实账号渠道支付流程；仅 MuMu 模拟器 Android 15（ARM64 转译）验证。
6. **存档**：卸载会清空本地存档；请覆盖安装。旧档恢复方法见 `docs/交付说明.txt`。

## 仓库结构

```
README.md
BUILD.md                         复现构建步骤
docs/
  acceptance-report.md           独立验收报告
  交付说明.txt                   面向使用者的说明
  evidence/                      关键截图证据
  research/                      逆向研究笔记（payflow / cloudproto / saveedit / mapaccess / storeui）
tools/                           构建、打补丁与存档编辑脚本 + helper Java 源码
  helper_java/.../OfflineHttpStub.java
  patch_final_helper.py / patch_final_helper2.py / patch_helper_addview.py / patch_ptr_field.py
  make_payfix_lib.py / make_stab_lib.py / patch_initsdk_stub.py / assemble_apk.py / ppdat_edit.py ...
patches/
  apktool_src/                   相对原版反编译工程改动/新增的 22 个文件
  apktool_src.diff               上述文件相对原版的统一 diff
  twOfflinePay.xml               离线支付渠道配置（channelClass=BaseProxy）
```

## 技术要点

- 入口注入：`SexyAppActivity.onCreate` 调用 `OfflineHttpStub.prepare/installUi`；`AndroidHttpTransaction` 响应前交给 `OfflineHttpStub.respond`；
- helper 编译：纯 Java（反射调用 Android API，无需 android.jar 编译期依赖）→ d8 → `classes7.dex`（APK 原有 `classes7.dex` 被替换）；
- 打包：`tools/assemble_apk.py` 以原版 APK 为底，替换 `classes7.dex`、`lib/arm64-v8a/libSrc.so` 与 `assets` 中的 `twOfflinePay.xml`，保留原 ZIP 条目属性；`zipalign` + `apksigner` v2/v3；
- 存档：`/data/data/com.popcap.pvz2cthdbk/files/No_Backup/pp.dat`（RTON + 自定义数字加密）；`tools/ppdat_edit.py info` 可离线校验真实钻石数；
- 逆向文档索引见 `docs/research/`。

## 免责声明

本项目仅用于学习、研究与个人离线使用；不得用于商业用途或二次分发。请在下载/使用后 24 小时内删除相关文件，并支持正版。
