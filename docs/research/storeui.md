# PvZ2 4.3.42 商店/充值 UI、钻石档位、购买链路与「世界地图无商店按钮」调研（task-2 续）

> 范围：只读离线分析（未改 APK/smali/libSrc/设备）。产物：本文件 + `tools/research_map/` 脚本/decoded/scratch。
> 与 `work/research/payflow.md`（支付链路，task-1）、`work/research/saveedit.md`（存档字段/工具）配套阅读。
> 地址均为 `work/extracted_libs/libSrc.so` 的文件内 vaddr（本包 .text/.rodata 文件偏移==VA）。

## 0. 给 lead 的优先结论（世界地图商店入口问题）

### 0.1 界面判定：这是 Egypt 世界地图（关卡 1–5，当前第 3 关），不是「Universe 世界选择」
- 截图里 1~5 号浮岛各有 3 颗星、3 号发光，与 clean 档 `l='egypt3'`、`wmed` 世界 1 有 5 个节点完全吻合：是**埃及世界地图的关卡节点**。
- native 世界地图由两组类协同：`UniverseMap`（0x187b82b，主 vtable 0x61335c0 很大，管 HUD/世界门/星系视图 `UI_Universe`/`Universe_Gate`/`ShowBanner(BANNER_AD_WORLD_SELECT)`）与 `WorldMap`（0x187c452，vtable 0x6136818，管关卡触摸 `handleTouchEnded`、`SetupTutorial`、`WorldMapAction`）。
- 真正的「Universe 世界选择/星系视图」用 `IMAGE_UI_UNIVERSE_WORLDS_<WORLD>`（如 EGYPT 353×710）和 `UniverseWorldButton`，且 `UIWorldMapUniverseViewButton`（`IMAGE_UI_HUD_WORLDMAP_WORLDNAV_BUTTON_GALAXY`）带 `UnlockFrom: egypt15`；clean 档 Egypt3 不可能进入该视图。
- 结论：画面是正常 4.x 世界地图（星系风格关卡图），不是跨世界选择界面；不要按“Universe 地图无商店”来处理。

### 0.2 为什么右下角 HUD/商店按钮不显示：最可能是**新手/教程状态**把 HUD 关掉了（不是 UnlockFrom，不是 ShowButtonInFullStore）
- clean 档明显是**教学/引导过程中的新档**：`etnpa=[19,20,21]`（已完成教学 ID 仅 19/20/21；`SkipTutorials@0x4659df4` 会把 19..89 全补完）、`hter=33`（0x21，疑似当前教学步骤）、`td=1270002/md=12700`、`kzn=42`、`dc=2`、`mlgic=3`；before 档 `hter=27`、at_0204 档 `hter=42`，与 `etnpa` 同向变化。
- `WorldMap` 有一整套**世界地图教程状态机**：`WorldMap::SetupTutorial(state)` @ **0x46f4018**（日志 `WorldMap::SetupTutorial called with tutorial state %d` @0x1735f00；当前状态存 `[WorldMap+0x474]`；`EndTutorial`=0x46e47e0 清 0）。状态 0x13..0x56 经跳表 0x187c364 分派到 `0x465c098(this,state)`，后者再按跳表 0x187aeb4 分派，逐状态 show/hide 世界地图 HUD 控件。
- **`UIWorldMapShopButton` 只在 `0x465c098` 的 6 个教程状态分支里被操作**：state **0x16**(22) @0x465c7c8、**0x17**(23) @0x465d29c、**0x1c**(28) @0x465cb04、**0x20**(32) @0x465cc6c（`bl 0x4784994`，教程里带出商店按钮）、**0x25**(37) @0x465d444、**0x52**(82) @0x465dab8；都是 `0x467734c(name)` 找 widget → setter/播动画 → `0x46554b8(actionMgr, actionId)`。
- 其它状态的字串线索：state 0x21(33)=`TUTORIAL_PLANT_FAMILY_INTRO` + `UIWorldMapDailyActivityButton`；0x1b(27)=`egypt_level_8`；0x2a(42)=`UIWorldMapChallengeButton`；0x1d(29)=`UIWorldMapPlantLevelUpButton`+`[ADVICE_PLANT_LEVEL_UP]`；0x27= `UIWorldMapDailyActivityButton`。即 state 与教学步骤一一对应。clean 的 `hter=33`(0x21) 恰好是“植物家族引导”那一步。
- 因此**正常状态（state=0）下 HUD 控件默认可见**；clean 档进入世界地图时有未完成的新手/世界地图教学步骤，HUD 被教程状态机隐藏到只剩左上 3 个按钮（返回/签到/用户）。`UIWorldMapShopButton` 在 UI_LAYOUT 里**没有 UnlockFrom**，本身在 Egypt3 就应显示；被隐藏是教程状态所致。
- 另一条辅助证据：`WorldMapTransitionDecider::PickTutorialOrWorldMap()`（日志 0x1728163；实现 0x46fce80，调用链 0x37202a8 → 0x46fce80）按 profile 关卡/教学完成度（键 `intro1`,`tutorial1..4`,`egypt1`，统一走 `0x255c000(profile,key)`，判 >2 为完成）决定先跑教程还是进世界地图动作；说明该版本世界地图确实有独立的引导/动作调度。
- 待实测验证 A：① 用上一轮 skip-tutorial 方案（`0x470c26c`/`0x470c758`/`0x471357c` 或 `TutorialMgr::0x465a8c0`）把教程清完后再进世界地图，看右下 HUD 是否出现；② 直接 patch `WorldMap::SetupTutorial` 入口 `0x46f4018` 为 `ret`（4 字节 `c0 03 5f d6`，小端；文件偏移==VA），让教程状态机不再改 HUD；③ 若仍不显示，再查 `UniverseMap` 的 HUD 刷新（0x4684xxx 系列，0x4678440=SetVisible(widget,bool)）。

### 0.3 `ShowButtonInFullStore` 与 `UnlockFrom` 的真实含义
- **`ShowButtonInFullStore`**：来自 `dynamic_packages/.../EASQUARED_CONFIG.RTON` → `EASquaredPropertySheet`(alias `EASquaredConfig`) 的字段，值为 **true**；同对象还有 `MonetizerType`, `MinimumDaysSinceInstall`, `EnableSuperSonic`, `AdColony/Vungle/UnityAds` 配置。native 仅在 EASquared 广告商店 UI 构造处引用（0x50cd614，ad coin store / Quick Coin Store 的按钮显示开关）。**与 `WorldMap_ShopButton` 无关**，不是世界地图商店按钮的可见性条件。
- **`UnlockFrom`**：`UI_LAYOUT.RTON` UIWidgetSheet 的通用属性（如 `UnlockFrom: egypt5`）。属性名在通用 sheet 属性读写/反射函数里构造（`UnlockFrom` 字符串 @0x16ae2d7，xref 0x467dd78）。其判定数值未完全反汇编，但语义与 Lua 侧 `playerInfo:GetLevelCompleted('egypt5')` 一致（`WORLDMAPBTNS.LUA:180,207`）。`GetLevelCompleted` 的 Lua 绑定（0x58127b4）→ **`0x255c000(profile, key)`** → `0x255c01c`：`0x46c00dc` 取世界地图单例，`0x46d57cc` 找关卡条目（+0x178 结构，+0x6c 完成/星数字节），再结合 profile `+0x490` 向量（疑似 `wmed` 节点数据）判定，返回 0..4，`>2` 才算完成。
- `UI_LAYOUT` 中带 `UnlockFrom` 的 HUD 项：`UIWorldMapLoginRewardButton: egypt2`、`UIWorldMapAlmanacButton: egypt4`、`UIWorldMapTWLoginRewardButton: egypt4`、`UIWorldMapCoinBank/UIWorldMapGemBank: egypt5`、`UIWorldMapPlatformGiftButton: egypt5`、`UIWorldMapAuthenticationButton: egypt5`、`UIWorldMapPlantLevelUpButton: egypt5`、`UIWorldMapUniverseViewButton: egypt15`、`UIWorldMapWelfareButtonExtra: egypt6`、`UIWorldMapStarConvertButton: egypt3`、`UIWorldMapActivityHomeButton: egypt4`、`UIWorldMapActivityHomeButtonExtra: egypt5`、`UIWorldMapMonthVIPButton: egypt5`、`UIWorldMapRechargeRewardButton`(FirstRecharge) `: egypt5`、`UIWorldMapRechargeBundleButton: egypt5` 等。
- clean 档 Egypt3 截图只显示 左上的 返回(?)+签到+用户，未显示 egypt4 的图鉴/中秋/年礼、egypt5 的金币/钻石栏与首充/礼包，**与 UnlockFrom 语义吻合**；但 Shop/Newer/PVP/Treasure 等无 UnlockFrom 的按钮也不显示 → 进一步指向教程状态，而非 UnlockFrom。

### 0.4 左上「? / 签到 / 用户」三个按钮：**是游戏 UI，不是 Talkweb SDK 覆盖层**，不建议关
- **?**：对应 `UIWorldMapBackButton`（`IMAGE_UI_HUD_WORLDMAP_MENU`，119×106，父 `UIWorldMapTopBar`，TopLeft offset(10,8)）一类的游戏菜单/返回入口；点击触发游戏协议 **V1391**（原生日志 `[PI_WORLDS] V1391 ...` @0x164d27a / `[PI_PVP] V1391 ...` @0x1780eef；`log_wm_clean.txt` 02:07:04 可见 `req=V1391` → `PersonalInfoWorlds/Pvp`）→ 失败弹 `LAWNSTRINGS [FRIEND_SYSTEM_REQUEST_FAILED] = '操作失败，请稍后重试'`（TXT 94149-94150）。
- **签到**：`UIWorldMapLoginRewardButton`/`WorldMap_LoginRewardButton`（`IMAGE_UI_HUD_WORLDMAP_DAILY_SIGN_REWARD` 124×113，UnlockFrom egypt2，Egypt3 已满足）；对应 `DAILYSIGNREWARD.LUA`；点击发 **V389**，`native_handler_map.json` 里存在 `V389` handler；离线 stub 无正确响应所以无界面。
- **用户**：`UIWorldMapPersonalSettingsButton`/`WorldMap_PersonalSettingsButton`（`IMAGE_UI_HUD_WORLDMAP_PERSONAL_INFO` 124×113，无 UnlockFrom）；`LAWNSTRINGS [USERINFO_8]='保存并领取        30'`；实测点击后 clean 档 `mnpgs` 增加 `UUIDBindTip`、`mlgic 3→4`（存档变化）→ 是游戏个人信息/实名/隐私表单，不是 SDK。
- 真正的 SDK 覆盖层：主菜单右下「投诉点我/设置」、顶栏备案号链接、以及可能的首启隐私弹窗等（`TalkwebOfflineSDK`/`twOfflineSdk`）；世界地图这 3 个按钮可以放心保留，甚至可作为打开商店的 patch 载体。

### 0.5 其它可直达商店/钻石商店的入口（B）
- **Native 入口**（x0=LawnApp*）：`LawnApp::ShowStoreUINow(std::string const&)` **0x2455d9c**；`LawnApp::ShowStoreUI` **0x2455ed4**；`KillStoreUI` **0x2455f34**；`ShowRechargeRewardDisplayer(int)` **0x2455bf8**、`(bool,int)` **0x2455c98**；`IsRechargeRewardDisplayerValid` **0x2455d40**；`KillRechargeRewardDisplayer` **0x2455d50**。StoreUI 指针在 `LawnApp+0x30f8`，RechargeRewardDisplayer 在 `+0x3100`；StoreUI 大小 0x1f0，ctor 0x25cb214。
- **Lua 绑定**（tolua，0x577d4e4 起的 gLawnApp 方法表，均以 `gLawnApp` userdata 为 self）：`ShowRechargeRewardDisplayer`(0x57affbc→0x2455bf8；0x57b00d4→0x2455c98)、`IsRechargeRewardDisplayerValid`(0x57b0200)、`KillRechargeRewardDisplayer`(0x57b02dc)、`ShowStoreUI`(0x57b03a8→0x2455ed4；0x57b04b8 带参数)、`ShowStoreUINow`(0x57b069c→0x2455d9c；0x57b07ac 带字符串)、`KillStoreUI`(0x57b0990→0x2455f34)。若 lead 已能注入/执行 Lua，**`gLawnApp:ShowStoreUINow('')`（或 `ShowStoreUI(...)`）即直接开商店**，无需世界地图按钮。
- **世界地图按钮正常化**：`WorldMap_ShopButton` 点击处理在 `WorldMap::SetupTutorial` 状态机（见 0.2）；正常 HUD 下会显示右下大图标（`IMAGE_UI_HUD_WORLDMAP_BIG_ICON_SHOP` 179×182，BottomRight offset(-530,0)，1920×1080 估算可点区约 x≈1282..1443 / y≈916..1080，中心≈(1363,998)；注意 HUD 位置在运行时会被 native 重新布局，左上按钮实测位置与 layout 偏移并不完全一致，故坐标为估算、以截图实测为准）。
- **隐藏/未解锁入口**：`WorldMapShopChooseDialog`（RTTI 0x1881638；vtable 0x614a110，次 vtable 0x614a4a0：ctor 0x47ac898、0x47ad0ac 等）、`WorldMapChooseDialog`（0x187f6bc，vtable 0x6142a28）、`WorldMapChallengeChooseDialog`(0x18812b1)、`WorldMapDailyActivityChooseDialog`(0x18813fd)、`WorldMapWelfareChooseDialog`(0x18817a4) 均为 native 弹窗选择器；世界地图另有 `UIWorldMapRechargeRewardButton`(FirstRecharge, egypt5)、`UIWorldMapRechargeBundleButton`(egypt5)、`UIWorldMapLuckyChestShopButton`、`UIWorldMapRiftStoreButton` 等商店/礼包入口。没有追到直接 switch 到 `WorldMapShopChooseDialog` 的按钮（只在 RTTI/弹窗类里），建议走 `ShowStoreUINow` 或正常 HUD 的 Shop 按钮。
- **最小 patch 建议（按代价排序）**：
  1. **不改 apk**：先让 clean 档走完/跳过教学（上一轮 `0x470c26c` 等 patch），再进世界地图，看 HUD 是否恢复；或用存档工具把 `hter` 改大/补教学完成标记（`etnpa` 是数组，`tools/ppdat_edit.py` 目前只改标量/字符串，需另写数组编辑或真机跳过教学导出存档）。
  2. **patch `WorldMap::SetupTutorial` 入口 0x46f4018 → `ret`**（`c0 03 5f d6`）：保留地图/关卡，仅让教程不再改 HUD，最可能直接让 Shop/其它 HUD 恢复默认可见。副作用：教程引导失效。
  3. **在可见按钮上重定向**：把左上「用户/签到/返回」的点击处理（或 `WorldMap` 的某个每帧/进入回调，如 `0x46f4018` 被调用处）改成调 `0x2455d9c(gLawnApp, emptyString)`；需要 gLawnApp 指针与构造空 `std::string`（0x18 字节栈对象，SSO 首字节 0）。
  4. 直接 Lua：`gLawnApp:ShowStoreUINow('')`（若可执行 Lua）。

### 0.6 若要走「推进到 egypt5」路线（C）
- clean 档（`work/clean_install_profile_backup/No_Backup/pp.dat`，`l='egypt3'`）可改字段：`l`→`'egypt5'`、`disl`→`'egypt5'`（都是普通字符串，`tools/ppdat_edit.py set --set-field l=egypt5 --set-field disl=egypt5` 可改；注意先 `--out` 到副本，`--allow-protected-path` 不要用于备份目录）。
- 但 `UnlockFrom: egypt5` 的判定走 `GetLevelCompleted('egypt5')` → `0x255c000` → 世界地图运行时关卡状态 + `profile+0x490` 向量（疑似 `wmed`/通关节点数据），**不是单改 `l` 就能解锁**；干净档 `wmed` 世界 1 只有 5 个节点 `[{i:6},{i:1},{i:2},{i:3},{i:4}]`、`kz=[1,2,3,4,5,6,8,19]`，世界 2 已有 4 个节点；`l`/`disl` 只是“当前/最后关卡”。
- 因此若要真到 egypt5 并让 egypt5 判定为已完成：优先**真机打/跳过教学后正常推进**，或改 `wmed` 给世界 1 加节点（需扩展 RTON 数组结构，`tools/ppdat_edit.py` 不支持数组改动，需另写编码脚本）并同步 `kz`/`l`/`disl`/`kzn`；`etnpa`/`hter` 同理（`hter` 是标量可改，`etnpa` 数组）。
- 签名：clean 档 8/18 签名字段非空（`csign,gs,pprs,psls,ups,ugfs,asps,ais`），`tools/ppdat_edit.py` 不改签名；4.3.42 离线是否拦截未真机验证（在线可能触发 Fake*Sign）。以上改动仅在副本验证。

---

## 1. 数据源与解密（沿用 task-2 首轮）
- 动态包 `work/dynamic_packages/Packages/PACKAGES`（8158 文件）为 `10 00` + Rijndael-192-CBC；key=`MD5('com_popcap_pvz2_magento_product_2013_05_05')` 的 hex ASCII（32B），IV=key[4:28]（24B），ZeroPadding(24)，明文 RTON v1。工具：`tools/research_map/dynpack.py`（`decode(path)`、`BASE`）、`decode_batch.py`、`search_dyn.py`（仅扫 HOTUI/LAYOUT/WORLDS+根）。
- 本轮新解码：`MAGENTO.RTON`（1.47MB，1543 objects）、`WORLDMAPLIST.RTON`、`EASQUARED_CONFIG.RTON`、`HOTUI/PAUSEMENU.RTON`、`OFFERBUNDLECONFIGDATA.RTON`、`RECHARGEREWARD…` 等 → `tools/research_map/decoded/*.json`。
- UI 图集 manifest 用 `mini_rton` 解码：`tools/research_map/ui_extract/*.RTON`（含 UI_WorldMap 资源组 415 项、UI_Universe 23 项、UI_UniverseWorldInfo 44 项）；脚本 `manifest_*.py`。

## 2. 商店 UI 结构与打开/关闭 API
- **StoreUI**（RTTI 0x180d348，vtable 0x5db5e98 + 次 0x5db61d8）：商店主界面容器（0x1f0 字节，ctor 0x25cb214）。ctor 读 `AppStore` 配置（0x244f7e8），比较 `com.popcap.android.chs.PVZ2`（长度 25）设置 `[this+0x1e8]`；检查 `UI_Store_Pvp` 等；调 0x25cc508 / 0x25cd4b8。`LawnApp+0x30f8` 保存当前 StoreUI*。
- **StorePanelUI**（0x180d31b）、**CoinStore**（0x180d351）、**StoreGiftPanelUI**（0x180d376）、**StorePlantGiftPanelUI**（0x180d389）：商店子面板/金币页/礼包页/植物礼包页。
- **RechargeRewardDisplayer**（0x180d35c，vtable 0x5db6630）：充值/累充/首充奖励展示页（继承 `UI_AwardDialog`），`Show` 0x25d9800；onPrepareChargedAnimDone 字符串 0x1635ce4 的 xref 0x2651d78/0x2657f38；`LawnApp+0x3100` 保存实例。
- **打开/关闭**：
  - `LawnApp::ShowStoreUINow(std::string const&)` **0x2455d9c**：已有 `[+0x30f8]` 则 `0x25d08cc(store, str)`；否则播 `Play_UI_Menu_Store_Open`、`new 0x1f0`、`StoreUI ctor 0x25cb214`、挂 `[+0x30f8]`、经 UI manager 显示、`0x2451a30` + 虚调用。
  - `LawnApp::ShowStoreUI` **0x2455ed4**（由 0x371c144 及 Lua 绑定调用）；`KillStoreUI` **0x2455f34**（播 `Play_UI_Menu_Store_Close`、移除并释放、清 `[+0x30f8]`）。
  - `LawnApp::ShowRechargeRewardDisplayer(int)` **0x2455bf8** / `(bool,int)` **0x2455c98**；`IsRechargeRewardDisplayerValid` 0x2455d40（读 +0x3100）；`KillRechargeRewardDisplayer` 0x2455d50。
- **Lua 绑定**（0x577d4e4..0x577d5c0，tolua 注册 `gLawnApp` 方法）：见 0.5。
- **世界地图「商店」按钮**：`UIWorldMapShopButton` → `Class: WorldMap_ShopButton`，Parent=UIScreen，BottomRight offset(-530,0)，`SizeFromImage: IMAGE_UI_HUD_WORLDMAP_BIG_ICON_SHOP`（179×182）。RTTI 0x1880b57，vtable 0x6144d08（0x4783830/0x47839a4/0x478484c/0x47848e8、次 0x6144eb0：0x4784898/0x478493c/0x4784b28）；音效 `Play_UI_Map_Select_Universe_Press/Release`。点击流在 `WorldMap::SetupTutorial` 状态机（0x465c7c8 等）→ `0x4784994`；`WorldMapShopChooseDialog` RTTI 0x1881638/vtable 0x614a110。
- **坐标**：UI 设计坐标高度 1200；`LawnApp::SetWidthHeight`（0x244e1e4，ctor 0x244d978 以 w1=1200 调用）按屏幕比算 content 宽高；1920×1080 时 UI_S≈0.9（待截图实测校准）。Shop 估算矩形见 0.5。
- **商店内文本**（`LAWNSTRINGS.TXT`，`tools/research_map/lawn_store_keys.py`）：`PURCHASE_DIALOG_HEADER`=购买物品、`PURCHASE_DIALOG_HEADER_EXTRA`=付费购买、`PURCHASE_CONFIRMED`=购买确认！、`PURCHASE_CONFIRMED_HEADER`=应用商店购买、`PURCHASE_DIALOG_CONFIRMED_HEADER`=购买成功！、`PURCHASE_COMPLETE`=感谢购买 {PRODUCT_NAME}！、`PURCHASE_DOUBLE_COMPLETE`=感谢购买 %s，并获得首次充值双倍返还的钻石奖励！、`PURCHASE_ERROR_HEADER`=充值失败、`PURCHASE_ERROR_BODY`=无法完成购买。请重试。、`PURCHASE_ERROR_VALIDATE_BODY`=服务器繁忙，请稍后重试。、`PURCHASE_CHEAT_VALIDATE_BODY`=验证失败。、`PURCHASE_ERROR_NOT_AUTHORIZED_BODY`=在此设备上无权购买、`PURCHASE_ERROR_SERVICE_UNAVAILABLE_BODY`=未连接网络或应用商店暂时故障、`PURCHASE_ERROR_PRODUCT_NOT_FOUND_BODY`=此商品暂时无法购买，请稍后重试。、`PURCHASE_DIALOG_BODY_CONNECT`=正在连接服务器、`PURCHASE_RESTORE_DIALOG_*`=忘记领取的宝物、`PURCHASE_MAX_BODY`=今日还可充值%d元。、`PURCHASE_KEY_GATE`、`PURCHASE_PLANTFOOD_WITH_COINS`、`PURCHASE_COINS_IN_APP_STORE`、`PURCHASE_PLANTTRIAL_DIALOG_HEADER`、`GEM_NOT_ENOUGH_DIALOG_TITLE/TEXT/YES`、`GEM_STORE`=钻石、`GEM_STORE_TEXT`=如果需要更多的钻石，点击购买、`GEM_BUY_RMB`=元、`GEM_RETURN_BUY_BTN`=购买、`STORE_NO_PRICE`=购买、`STORE_BEST_DEAL`=成交、`STORE_PURCHASE`=%0.2f、`STORE_CATEGORY_NAME_GEMS`=钻石、`STORE_CATEGORY_NAME_COINS`=金币、`STORE_CATEGORY_NAME_BUNDLES`=礼包、`STORE_CATEGORY_NAME_AVATARS`=装扮、`STORE_SALE_ALL_GIFT`、`RECHARGE_CAN_GOT`=充值获得、`RECHARGE_REWARD_TITLE`=充值{X}元奖励、`RECHARGE_PACKAGE_FIRST_RECHARGE_TITLE`=首充礼包、`MONTHLY_CARD_FREE_GET`=领取成功、`USERINFO_8`=保存并领取 30。
- **主确认/错误弹窗没有独立 RTON layout**：`search_dyn.py` 扫 HOTUI/LAYOUT/WORLDS/根，未发现同时含 `PURCHASE_DIALOG_HEADER`/`PURCHASE_CONFIRMED` 的布局（`PURCHASECONFIG.RTON` 有 `ShowPurchaseConfirm: true`；`STORE...` 文案在 native 代码中作为字符串键使用）。推测由 native `ShowPVZ2Dialog`/`ShowPVZ2MessageDialog`/HotUI 动态构造（Lua 绑定 `gLawnApp:ShowPVZ2Dialog` 等在同一 0x577d4xx 块），未逐条追到调用点。

## 3. 钻石/商品档位（`MAGENTO.RTON` 实测）
- 类别：`MagentoCategory_gems` Products = `MagentoProduct_gem_ad`, `_gem_20`, `_gem_100`, `_gem_200`, `_gem_300`；`Defaults=[MagentoProduct_gem_780]`（目录中**无** `MagentoProduct_gem_780` 对象，疑似旧 alias）。上层类别：`MagentoCategory_3`（iOS PvZ2 Store）children 含 `MagentoCategory_gems`；`MagentoCategory_Store_Gem` children = gems, gemsAddition, gems_for_360, gems_extra, gems_for_360_extra, gems_bundles。

| alias | Name | SKU | Count(实得钻) | Price(元) | desc key | short desc |
|---|---|---|---|---|---|---|
| `MagentoProduct_gem_ad` | Gem Pack Ad | `com.popcap.ios.chs.PVZ2.diamonds_ad` | 10 | 0（ad） | `[PRODUCT_GEM_AD_DESC_IOS]`=观看视频广告 / 领取免费10钻石 | — |
| `MagentoProduct_gem_20` | Gem Pack 20 | `com.popcap.ios.chs.PVZ2.diamonds3` | 20 | 2 | `[PRODUCT_GEM_20_DESC_ANDROID]`=20颗钻石 | `[PRODUCT_GEM_20_SHORT_DESC]`=小袋钻石 |
| `MagentoProduct_gem_100` | Gem Pack 100 | `...diamonds4` | 105 | 10 | `[PRODUCT_GEM_100_DESC_ANDROID]`=100颗钻石 赠送 5 个 | 大袋钻石 |
| `MagentoProduct_gem_200` | Gem Pack 200 | `...diamonds5` | 215 | 20 | `[PRODUCT_GEM_200_DESC_ANDROID]`=200颗钻石 赠送 15 个 | 小箱钻石 |
| `MagentoProduct_gem_300` | Gem Pack 300 | `...diamonds6` | 330 | 30 | `[PRODUCT_GEM_300_DESC_ANDROID]`=300颗钻石 赠送 30 个 | 大箱钻石 |

- 其它：`gem_20/100/200/300_extra` 为同 SKU 的 extra 副本；`gem_60` SKU `diamonds7` Count 63 Price 6；`gempackagelv1..`/MonthlyCard*/TreasureBowl*/Bank*/coin_10000/20000/40000 等见 `magento_gems.py`/`magento_inspect.py`；`OFFERBUNDLECONFIGDATA.RTON` 有 `gempackagelv6 Gems=200`、`gempackagelv7 Gems=700`。
- Native `GeneralTaskStateManager` 的 SKU→钻石映射（0x33b0a80 区，`scratch/_sku_map.txt`）：diamonds3→20、diamonds4→105、diamonds5→215、diamonds6→330、diamonds700→800、diamonds1500→1700、diamonds3000→3450、diamonds6000→7000、diamonds7500→9100；SpecialBundle=480、diamonds.newer.present=50、NewcomerBundle06=100、EndlessBundle12/30/45/68/128/348=10/150/350/500/700/1000 等。
- Lua：`ANNIVERSARY.LUA:39-41` 用 `diamonds3000/6000/7500`；`ANNIVERSARY.LUA:677` 有 `PurchaseBrokerRequestPayment(sku)`；`GAMECOMMON.LUA` 有 `MetricsRechargeSend`/`GetRechargeGems`。

## 4. 购买链路（与 payflow.md 交叉）
- Java `TWPurchase.RequestPay(String,String)`（`smali/com/popcap/pvz2cthddev/TWPurchase.smali`）：日志 `TW_RequestPay( <p1> )`；`getOrderType(p1)` 恒返空串 → `RequestPaySub(p1,p2)` → `runOnUiThread(TWPurchase$4)` → 渠道 SDK。另有 `FirePaymentComplete(JILjava/lang/String;Ljava/lang/String;)V` 等 native 回调。
- Native 调用点：函数区 `0x4cd9e..`/`0x4cda..`，`0x4cdabbc` 取 `0x649d0b60`（缓存 methodID：`TWPurchase.RequestPay(String,String)`）→ `x1=JNIEnv*`, `x2=[self+0x30]`, `x3=NewStringUTF([self vtable+0x68](self, arg))` → `bl 0x260c604`（JNI CallVoidMethod 变参 wrapper）。`0x649db38` = `TWPurchase.InitializeSDK(String,String)`；JNI 注册函数 0x4cd9884/0x4cd98e0。**payCode 即 SKU**（如 `com.popcap.ios.chs.PVZ2.diamonds3`）；x2/x3 两参数角色与 `RequestPaySub`/`TWPurchase$4` 细节交给 payflow。
- 支付成功：`FirePaymentComplete` native 实现 **0x4cff128**（JNI 绑定表 0x624ac90）→ code 0 入队 delegate → `IPurchaseAdapter` vtable+0x98（成功）；1/2/3 → +0xa0 错误。`TWPurchaseAdapter`(vtable 0x624ab08) → `PurchaseBroker`(vtable 0x6249688) onPaymentSuccess 0x4ceae1c → validatePayment 0x4ce6f44 **发 V912**（`{r: orderId}`）→ V912 响应 `S2C_Payment_SyncPaymentResult` 回调 0x4cecc70 → 0x4ce7b5c → 发 V913 → 派发 `ValidateChargeFinish`。4.3.42 **成功路径不直接 AddGems**；奖励物品（item 3008=钻石）经通用发奖循环 0x31beaa0 → `PlayerInfo::AddGems` 0x2554954；离线 stub 目前对 V912 回空 d，需按 payflow.md §4 伪造 `bl:[{i:3008,q:N}]`。
- **UI 侧刷新**：支付成功后商店/余额刷新主要走 profile 同步与 Lua 事件（`ValidateChargeFinish` 后 `MONTHLYCARD/ANNIVERSARY:QueryInfo()`）；`RechargeRewardDisplayer` 负责首充/累充奖励展示（`ShowRechargeRewardDisplayer` 0x2455bf8/0x2455c98）；未发现 UI 层独立加钻函数（与 payflow 结论一致）。`PURCHASE_COMPLETE`/`PURCHASE_DOUBLE_COMPLETE` 文案即成功弹窗/首充双倍提示。

## 5. 任务 3：新手调查/跳过教程 & Egypt1 退出按钮
- 跳过教程弹窗资源只有 `LAYOUT/UITUTORIALSKIPDIALOG.RTON`（+ `LAWNSTRINGS SKIP_TUTORIAL_DIALOG_*`）；不在 `UI_LAYOUT` 世界地图 HUD 初始按钮里；由 native `ActionEnterTutorialCheck`（规则 0x470c26c、Execute 0x470c3e0、8s 超时 0x470c588/0x470c620、回调 0x470c51c；选“我有经验”→`TutorialMgr::0x465a8c0` 标 0x13..0x59 全完成并存档）触发；`UITopBar` 的 `UISkipTutorialButton` 在 Egypt1 截图不显示（已核对 `tr_sheet.png`）。世界地图初始界面不会主动弹“新手调查”。
- `WorldMap_NewPlayerButton`/`UIWorldMapNewPlayerButton` 是新手礼包按钮，不是调查。
- **Egypt1/关卡内退出到地图**：Egypt1 截图无顶栏/暂停/退出按钮（只有阳光、种子包、关卡名、教学条）。`HOTUI/PAUSEMENU.RTON` 存在（`PauseScreen`/资源 `UI_PauseMenu`）：通用 HotUI 模板，含 `$DIALOG_TITLE`、`$OBJECTIVE_TEXT`、`$LABEL1_TEXT/$LABEL2_TEXT`（音量/音乐滑条 SoundSlider/MusicSlider）、3 个按钮 `$BUTTON_1_LABEL/$BUTTON_2_LABEL/$BUTTON_3_LABEL`，事件 `DialogButton1Tapped/2/3`；native `UI_PauseMenu` 引用在 0x2a7a67c、0x375a038、0x375a1d4、0x3a043b0、0x3a06f40（关卡内暂停/返回流程，未完全反汇编按钮文案映射）。系统返回键在关卡内会走暂停/确认退出（lead 的 `work/shop_step4_back.png`），相关文案：`EXIT_GAME_HEADER`=退出游戏？、`EXIT_GAME_INFO`、`LEAVE_GAME_HEADER`=退出关卡？、`LEAVE_GAME_BUTTON`=退出关卡、`BACK_TO_MAP`=返回地图、`LOD_BACK_TO_MAP`=返回地图。未找到 Egypt1 内直接“返回地图”的可点按钮；通关 Egypt1 自动回世界地图（首轮结论 ForceToWorldMap=true）。

## 6. 不确定项 / 建议 lead 实测
1. **世界地图 HUD 隐藏根因**：最强假设是新手/世界地图教程状态（`hter=33`/`etnpa` 未完成）。实测：跳过教程或 patch 0x46f4018→ret 后再进世界地图，确认右下 HUD 与 Shop 是否出现。
2. 三个左上按钮已证实是游戏 UI（V1391/V389/存档变化）；“?”具体映射（BackButton 还是菜单位）未 100% 锁定，但点击确实发游戏 V1391 并弹游戏文案。
3. `UnlockFrom` 判定代码未完全反汇编；0.3 的 `GetLevelCompleted` 路径已定位到 0x255c000/0x255c01c。
4. 1920×1080 下 Shop/HUD 坐标为 layout 推算（运行时会被 native 重排），请以截图实测校准。
5. 主购买确认弹窗的最终构造点未定位（可能由 native 动态弹窗生成）；文案键已备齐。
6. `RequestPay` 两参数角色、V912 发奖细节见 `work/research/payflow.md`（task-1 结论已很完整，本报告不重复）。

## 7. 本轮新增脚本/产物（均在 `tools/research_map/`）
- 解码/清单：`decode_magento.py`、`magento_inspect.py`、`magento_gems.py`、`worldlist.py`、`pausemenu.py`、`pause_btns.py`、`layout_full.py`、`manifest_groups*.py`、`manifest_sizes.py`、`manifest_egypt.py`、`easq_inspect.py`、`pausemenu.RTON.json` 等（`decoded/`）。
- 商店/入口：`lawn_store_keys.py`、`store_*.py`、`lua_store_handlers.py`、`recharge_handlers.py`、`shop_button_rtti.py`、`wm_*.py`、`rtti_scan_names.py`、`universe_*.py`、`unlock_egypt5.py`、`worldmap_layout_dump.py`。
- 存档/教学：`save_fields.py`、`save_keys_native.py`、`level_completed.py`、`flag_lookup.py`、`tut_states.py`、`tut_states_map.py`、`state_strings.py`、`state_blocks.py`、`shop_state_map.py`、`wm_tut474.py`、`wm_tutorial_sys.py`、`pick_tut.py`。
- 购买：`purchase_trace.py`、`reqpay_trace.py`、`pay_callsite*.py`、`recharge_tail.py`、`sku_*.py`。
