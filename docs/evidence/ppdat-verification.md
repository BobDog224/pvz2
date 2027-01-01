# 独立验收 — 存档（pp.dat）校验记录

验收实例：MuMu 实例 1（127.0.0.1:16416）；验收人：lead（监督会话）。
设备：`/data/data/com.popcap.pvz2cthdbk/files/No_Backup/pp.dat`；每次用 root 复制到 /data/local/tmp 后 adb pull，再执行 `python tools/ppdat_edit.py info <file>`。

| 阶段 | 文件大小 | 玩家名 | 钻石 g | SHA-256 |
| --- | --- | --- | --- | --- |
| 清数据全新档（购买前） | 4514 | （随机新昵称） | 0 | — |
| 点击 20 钻后 | 4634 | （随机新昵称） | **20** | `e9ae10486dc3fe126af193efc25de41101000d6d5da5f04d471e76418268382d` |
| 旧档恢复（at_0204）后 | 5858 | 顽强的阳光豆 | 0 | `c73f11e42fdf3d2abf29c580d2458455b59203890bdd497253fbb1d964bf51fb` |
| 关卡内点击 105 钻后 | 5954 | 顽强的阳光豆 | **105** | `137fe1ee44fc9d45c1b837b43cb75d5693acd126ff1a23bae4fc5c5bd4427b29` |
| force-stop 重启后 | 5954 | 顽强的阳光豆 | **105** | `137fe1ee44fc9d45c1b837b43cb75d5693acd126ff1a23bae4fc5c5bd4427b29` |
| 点击 215 钻 + 330 钻后 | 6026 | 顽强的阳光豆 | **650** | `c9d24a0c01f2d8ff925f2cbe0192f9e47597c4da42058155efcc60b1cad703e7` |
| force-stop 重启后 | 6026 | 顽强的阳光豆 | **650** | `c9d24a0c01f2d8ff925f2cbe0192f9e47597c4da42058155efcc60b1cad703e7` |

说明：
- 20 钻档购买时，V912/V913 均发出（日志 `PaymentHook( 0 )`、`OFFLINEPAY fired ptr=140181598466096`、`network dispatch req=V912`、`req=V913`）；
- 105 钻档购买日志 `PaymentHook( 0 )`、`OFFLINEPAY fired ptr=140181598485216`，SKU `diamonds4`；
- 215/330 档日志 `OFFLINEPAY fired ptr=140181598484416`，SKU `diamonds5`/`diamonds6`；四档均由 native `AddGems` 入账；
- 重启后文件 SHA 与购买后完全一致，且昵称未变，证明写盘持久化；
- 启动崩溃（Scudo）发生在支付 SDK 初始化阶段，不影响已写盘存档（多次崩溃后重新进入标题，g 仍为 20/105/650）。
