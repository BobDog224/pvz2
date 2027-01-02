# PvZ2 4.3.42 离线改造版 v3（云同步清档修复 + 向日葵/钻石恢复）

> 适用包：`com.popcap.pvz2cthdbk` 4.3.42 (versionCode 1935)，`arm64-v8a`。仅用于个人离线单机游玩与逆向学习，请勿传播/商用。

## v3 修复（重要，v2 请勿使用）

- **修复“进地图后钻石和植物被清空”**：v2 的云同步 V316(GetPlayerInfo) 成功回调会用空云端数据覆盖本地（`0x25543a0` 按 `p.g1` 调 SetGems 清钻石；`0x25810dc` 用空 `pl` 覆盖植物列表）。
- v3 在 `libSrc.so` 将两处调用改为 NOP（`0x2363cd8` 跳过云端钻石写回、`0x2364b68` 跳过云端植物列表写回），保留 V316 成功流程，仍可正常进地图；钻石、金币、植物全部使用本地值。
- helper 恢复为无 override/无外部文件读取；`GetNetworkStatus` 保持 2（离线分支会无法开始游戏）。
- 用户存档已恢复：`g=7920`、`c=650`、`p=[1,2,3,13,6]`（1=向日葵、2=豌豆、3=坚果、13=土豆雷、6=卷心菜投手）、昵称「顽强的阳光豆」、进度 Egypt2；进地图后不再被清。
- 已在「选择你的植物」确认向日葵第一格解锁可选（50 阳光、Lv1）。

## 回归验证

- 实例1：`pp_plantfix`（g=7920,c=650,p=[1,2,3,13,6],l=egypt2）启动→开始→弹窗确定→进地图：**g=7920、p=[1,2,3,13,6]、c=650 全部保留**；
- 实例1：买 105 钻 → **g=8025**，p 不变；强杀重启→开始→确定→进地图 → **g 仍 8025、p 仍完整**；
- 实例1：Egypt3 关卡内按返回键→「选择你的植物」：**向日葵已解锁可选**；
- 用户设备 emu0：安装 v3 + 恢复存档后启动→开始→确定→地图：**g=7920、p=[1,2,3,13,6]、c=650、7250 字节保持不变**。

## 下载与合并（APK 2.5 GB，拆为 4 卷，每卷约 598 MB）

1. 下载 `pvz2_4.3.42_offline.apk.part1` … `pvz2_4.3.42_offline.apk.part4`（以及 `SHA256SUMS.txt`、`pvz2_4.3.42_offline_README_zh.txt`）；
2. 按顺序合并：
   - Windows：`copy /b pvz2_4.3.42_offline.apk.part1 + pvz2_4.3.42_offline.apk.part2 + pvz2_4.3.42_offline.apk.part3 + pvz2_4.3.42_offline.apk.part4 pvz2_4.3.42_offline.apk`
   - Linux/macOS：`cat pvz2_4.3.42_offline.apk.part* > pvz2_4.3.42_offline.apk`
3. 校验完整 APK SHA-256：`f9cbf6590056fb9008dd255d8fd8c525473cf5f7a8896e33591783b9b9aa5fff`（大小 2,509,235,106 字节）；各分卷哈希见 `SHA256SUMS.txt`。

- 分卷 SHA-256：
  - part1 `a93fff8aeadd192a20ecf102fad5e17269e00622e2ab675522d21266f187ff27`
  - part2 `9d20e3530d7f9fc76330a021e233d4951719a94ec91763465d8037ccdfd7c469`
  - part3 `be0ce4b00f2f7e69aaba58aacc7382b8a3b8ab7859c4bd0d222eb9d018d0c049`
  - part4 `154ae664bd786bd24aa976c475a6e2245e7594509723f813e675862ec56995cc`

## 安装

`adb install -r -t --bypass-low-target-sdk-block pvz2_4.3.42_offline.apk`（覆盖安装，不要卸载，卸载会丢存档）。

## 已知问题（仍未解决，务必阅读）

- **启动偶发/高概率 Scudo 崩溃**（`Native_SDKInitEnd`，约 2/3）：重开 1–2 次可恢复；不影响已写盘存档；勿卸载/清数据。
- 云同步弹窗仍在（“网络故障 / 云存档同步失败”）：点「确定」可正常进地图，现在不会再清档。
- 游戏内真实商店/HUD 未恢复；买钻入口是顶部「离线钻石商店」悬浮条；当前进度下看不到钻石余额属正常。
- 埃及第 2 关是固定植物的卷心菜投手教学关（无选卡）；普通关卡/卡组界面已有向日葵。
- 签到/“?”等联网入口仍为空成功应答；仅 MuMu Android 15 转译环境验证，未上真机。

详细说明见仓库 `README.md`、`docs/acceptance-report.md` 与附件 `pvz2_4.3.42_offline_README_zh.txt`。
