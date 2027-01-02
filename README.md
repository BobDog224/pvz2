# 植物大战僵尸2 4.3.42 离线改造版（v3：云同步清档修复 + 购买直通 + 联网桩）

> 仅用于个人离线单机游玩、逆向学习与 Android 改造研究；请勿传播或商用。原版 APK 与游戏资源版权归拓维信息 / PopCap / EA 所有。

本仓库记录对《植物大战僵尸2（奇妙时空之旅）》4.3.42（包名 `com.popcap.pvz2cthdbk`，versionCode 1935，目标包 `baokai_4.3.42_1935_3_dj2.0-4.0.1-1.apk`）的离线改造：

- 所有联网请求在本地用桩应答，APK **不申请 INTERNET 权限**；
- 标题页/关卡内「离线钻石商店」悬浮条：点击档位走游戏原生支付成功链路并**真实加钻、写盘持久化**；
- **v3 修复**：进入世界地图时云同步 V316 成功回调会用空云端数据覆盖本地（清空钻石与植物列表）——v2 的“向日葵消失 / 买到的钻石重启进图后清零”根因；v3 跳过这两处写回，本地钻石/金币/植物全部保留；
- 旧存档「顽强的阳光豆」已恢复并补回植物拥有列表 `p=[1,2,3,13,6]`（向日葵、豌豆、坚果、土豆雷、卷心菜投手）。

## 版本提示

- **请使用 v3**：`v4.3.42-offline-v3`（最终 APK SHA-256 `f9cbf6590056fb9008dd255d8fd8c525473cf5f7a8896e33591783b9b9aa5fff`）。
- `v4.3.42-offline-v2`（旧 SHA `C21B9745…`）存在**进地图清空钻石/植物**的严重 bug，已废弃，仅留作历史记录。

## 交付物

| 文件 | 说明 |
| --- | --- |
| `out/pvz2_4.3.42_offline.apk`（本地工作区，v3） | 最终改造 APK，大小 2,509,235,106 字节（2.5 GB） |
| `docs/交付说明.txt` | 面向使用者的安装、功能、v3 修复、已知问题与存档恢复说明 |
| `docs/acceptance-report.md` | 监督方独立验收报告（含 v2 验收、清档 bug 发现与 v3 修复回归） |
| `docs/research/*.md` | 支付链路、云同步协议、存档格式、商店 HUD 等逆向研究笔记 |
| `patches/` | 相对原版反编译工程的 22 个改动文件、完整 diff、helper 与 native 补丁脚本 |

**最终 APK 校验（v3）**

- 大小：`2,509,235,106` 字节
- SHA-256：`f9cbf6590056fb9008dd255d8fd8c525473cf5f7a8896e33591783b9b9aa5fff`
- 签名：APK Signature Scheme v2 + v3 验证通过；证书 SHA-256 `2083677438ff1192fa687dfc338c682fa9fb38878ceba17188f8fa43f17fb35b`（`CN=PVZ2 Offline`）
- 权限：无 `android.permission.INTERNET`（另有 WAKE_LOCK / VIBRATE / GET_TASKS / READ_PHONE_STATE / 存储 / ACCESS_NETWORK_STATE / SYSTEM_ALERT_WINDOW）
- 包名/版本：`com.popcap.pvz2cthdbk` / `4.3.42`（1935），`arm64-v8a`
- 包内 `classes7.dex` 为 v3 helper（SHA-256 `569aee85…`，已无 override/外部文件读取）；`libSrc.so` SHA-256 `f655faf8…`（含支付 NOP `0x4ceae44` 与云同步 NOP `0x2363cd8`/`0x2364b68`）

### 下载

- **Release v3**：<https://github.com/BobDog224/pvz2/releases/tag/v4.3.42-offline-v3>
  - 因 GitHub 普通仓库单文件 100 MB、Release 单资产 2 GB 限制，2.5 GB APK 拆为 4 卷（各约 598 MB）：`pvz2_4.3.42_offline.apk.part1` … `.part4`；
  - 合并：Windows `copy /b pvz2_4.3.42_offline.apk.part1 + pvz2_4.3.42_offline.apk.part2 + pvz2_4.3.42_offline.apk.part3 + pvz2_4.3.42_offline.apk.part4 pvz2_4.3.42_offline.apk`；Linux/macOS `cat pvz2_4.3.42_offline.apk.part* > pvz2_4.3.42_offline.apk`；
  - 合并后必须校验完整 SHA-256 等于 `f9cbf6590056fb9008dd255d8fd8c525473cf5f7a8896e33591783b9b9aa5fff`（大小 2,509,235,106 字节）；各分卷哈希见 `docs/SHA256SUMS.txt`。
  - 分卷哈希：part1 `a93fff8a…`、part2 `9d20e353…`、part3 `be0ce4b0…`、part4 `154ae664…`（完整值见 `docs/SHA256SUMS.txt`）。
- 若 Release 资产不可用或下载受限，请在本地工作区 `out/` 获取。

## v3 修复了什么（云同步清档 bug）

**现象（v2 实测）**：未修改任何存档，仅 `启动 → 点开始游戏 → 点云同步弹窗“确定” → 进入世界地图`，`pp.dat` 中钻石 `g` 便从 7920 变 0、植物拥有列表 `p` 从 `[6]` 变 `[]`（金币 650 与关卡进度保留）。这就是“向日葵消失”和“买到的钻石重启后清零”的真正原因；此前以为是改档/签名问题，实测对照证明与改档无关。

**根因**：云同步 `V316`（`S2C_ICloud_GetPlayerInfo`）成功回调把空响应当作云端玩家数据写回本地：

- `0x2363cd8` 调用 `0x25543a0(player, cloud+0x18)` → 内部按响应 `p.g1` 调 `SetGems`，空响应默认 0 → 清钻石；
- `0x2364b68` 调用 `0x25810dc(player, cloud+0xf8=pl)` → 用空植物列表 `pl` 覆盖本地植物拥有列表。

**修复（`tools/make_cloudfix2_lib.py`）**：在 `libSrc.so` 将两处调用改为 NOP（`1f2003d5`），保留 V316 成功流程（云同步流程不中断，仍能正常进图），但不再用云端数据覆盖本地钻石与植物。helper 保持正常成功响应，且已移除 override/外部文件读取；`GetNetworkStatus` 保持 `2`（实测改 0 会无法开始游戏，弃用）。

**验证**：进地图后 `g=7920`、`c=650`、`p=[1,2,3,13,6]` 全部保留；买 105 钻 → `g=8025`；强杀重启再进地图 → 仍 8025 且植物不变。详见验收报告。

## 已实现功能

### 1. 联网请求本地打桩

HTTP 层（`AndroidHttpTransaction`）在本机拦截请求并交给 `OfflineHttpStub` 生成应答，不发起真实网络请求：

- 原有离线桩：`I4` / `V245` / `I7` / `V1270` / `V202` / `PVZ2_V` / `PVZ2_PC`；
- 支付与云同步桩：`V437`（`{pr:{m:true}}`）、`V900`（空缓存）、`V845`（订单号 `oi`）、`V912`（`{pdi,s:1,on,ol:[]}`，发奖核心）、`V913`（同步成功）；其余云端请求返回 SALT 加密空成功 `{}`；
- 不再读取外部 `stub_override` 目录；
- 云同步弹窗仍在，但不影响本地数据（v3 已修复清档）。

### 2. 离线钻石商店与支付直通

标题页/关卡内顶部悬浮条：`离线钻石商店 | 20钻 | 105钻 | 215钻 | 330钻`。点击后 helper 调 `TWPurchase.FirePaymentComplete(mNativeDriverPtr, 0, order, "unknown")` → 原生 `V912` 校验（本地桩 `s=1`）→ 原生 `AddGems` → 保存 → `V913` 同步。SKU：`diamonds3/4/5/6`。

关键支付 native 补丁（`tools/make_payfix_lib.py`）：`libSrc.so` 的 `0x4ceae44`（`onPaymentSuccess` 对 `broker+0x118` 的空指针检查）改为 NOP；发奖路径走既有的全局 `PlayerInfo` 回退。

### 3. 旧存档与植物恢复

用户旧档原本拥有 `p=[1,2,3,13]`（1=向日葵、2=豌豆射手、3=坚果、13=土豆雷）；v2 恢复的备份 `at_0204` 因云同步清档已变成 `p=[]`。v3 按原档补回并保留第 1 关奖励 6=卷心菜投手 → `p=[1,2,3,13,6]`，同时保留昵称「顽强的阳光豆」、g=7920、c=650、关卡进度 Egypt2。

## 独立验收结果（摘要）

完整证据见 [`docs/acceptance-report.md`](docs/acceptance-report.md) 与 `docs/evidence/`。

| 验收项 | 结果 |
| --- | --- |
| 静态校验（v3）：v2+v3 签名、zipalign、无 INTERNET、包名/版本、dex/lib 哈希 | 通过 |
| 清数据首次启动、标题页、悬浮条显示 | 通过（v2 验收，v3 未改 UI） |
| 点击 20/105/215/330 钻：V912/V913、`pp.dat` 加钻并写盘 | 通过（v2：20→20、105→105、旧档 215+330 到 650；v3 回归 105：7920→8025） |
| **v3：启动→开始→确定→进地图后 `g/p/c` 保留** | **通过：g=7920、p=[1,2,3,13,6]、c=650（7250 字节）** |
| **v3：买 105 后强杀重启再进地图** | **通过：g=8025、p 不变、c=650** |
| **v3：选卡界面向日葵可用** | **通过：Egypt3 关卡内返回键→「选择你的植物」，向日葵第一格已解锁（50 阳光 Lv1）** |
| 用户设备 emu0：装 v3 + 恢复存档后进地图 | 通过：g=7920、p=[1,2,3,13,6]、c=650、7250 字节不变 |
| 旧存档恢复 / 点击开始弹窗可点确定继续 / 关卡内悬浮条 | 通过（v2 验收） |
| 启动稳定性：6 次启动 4 次 `Native_SDKInitEnd` Scudo→SIGABRT；重开可恢复 | **未修复**（如实声明） |
| 真机验证 | 未做（仅 MuMu Android 15 ARM64 转译环境） |

## 已知问题与风险（如实声明）

1. **启动稳定性未根治**：交付包独立实测 6 次启动 4 次在 `TWPurchase.Native_SDKInitEnd` 报 `Scudo ERROR: invalid chunk state` → SIGABRT（另一轮 5 次中 3 次）；另见 GLThread 在 libhoudini 中 SIGSEGV（`0xdead1007`，tombstone_13）。清理 `TW_OFFLINE_RECORD` 无效；跳过 `Native_SDKInitEnd`（约 1/6 崩）与空实现 `InitializeSDK`（6/6 不崩但购买失效）均弃用。**遇到闪退请重开 1–2 次；不要卸载或清数据。**
2. **云同步弹窗未消除**：点击开始仍弹「网络故障 / 云同步失败」，点「确定」可正常进地图；v3 起不会再清空钻石/植物。
3. **真实游戏内商店/HUD 未恢复**：购买入口是顶部自定义悬浮条，不是原生商店 UI。
4. 埃及第 2 关为固定植物的“卷心菜投手+能量豆”教学关（无选卡，属关卡设计）；普通关卡/卡组界面（关卡内返回键）已有向日葵。
5. 签到（V389）、「?」（V1391）等联网入口为空成功应答；仅 MuMu Android 15（ARM64 转译）验证，未上真机。
6. 卸载会清空本地存档，请覆盖安装。

## 仓库结构

```
README.md
BUILD.md                         复现构建步骤（含 v3 云同步 native 补丁）
docs/
  acceptance-report.md           独立验收报告（v2 验收 + 清档 bug + v3 回归）
  交付说明.txt                   v3 使用说明
  SHA256SUMS.txt                 v3 分卷与完整 APK 哈希
  evidence/                      截图与 pp.dat 校验记录
  research/                      逆向研究笔记（payflow / cloudproto / saveedit / mapaccess / storeui）
tools/                           构建、打补丁与存档编辑脚本 + helper Java 源码
  helper_java/.../OfflineHttpStub.java
  patch_final_helper*.py / patch_helper_addview.py / patch_ptr_field.py
  make_payfix_lib.py / make_cloudfix_lib.py / make_cloudfix2_lib.py / make_stab_lib.py
  patch_initsdk_stub.py / cleanup_helper_final.py / assemble_apk.py / ppdat_edit.py ...
patches/
  apktool_src/                   相对原版反编译工程改动/新增的 22 个文件
  apktool_src.diff               上述文件相对原版的统一 diff
  twOfflinePay.xml               离线支付渠道配置（channelClass=BaseProxy）
```

## 技术要点

- 入口注入：`SexyAppActivity.onCreate` 调 `OfflineHttpStub.prepare/installUi`；`AndroidHttpTransaction` 响应前交给 `OfflineHttpStub`；
- helper：纯 Java 反射实现（无需 android.jar 编译期）→ javac → d8 → `classes7.dex`（须包含全部 class，如 `OfflineHttpStub$1`）；
- 打包：`tools/assemble_apk.py` 以原版 APK 为底替换 `classes7.dex`、`libSrc.so`、`twOfflinePay.xml`；zipalign + apksigner v2/v3；
- native 补丁：`patch_force_salt.py` → `make_payfix_lib.py`（支付空指针 NOP）→ `make_cloudfix2_lib.py`（v3：`0x2363cd8`、`0x2364b68` NOP）；
- 存档：`/data/data/com.popcap.pvz2cthdbk/files/No_Backup/pp.dat`；`tools/ppdat_edit.py info` 校验真实钻石/植物；
- 详见 `BUILD.md` 与 `docs/research/`。

## 免责声明

本项目仅用于学习、研究与个人离线使用；不得用于商业用途或二次分发。请在下载/使用后 24 小时内删除相关文件，并支持正版。
