# 进入世界地图 / 商店（买钻石界面）的入口与方案 — PvZ2 4.3.42（com.popcap.pvz2cthdbk）

任务：task-2。只读分析（未改 APK/smali/libSrc/设备数据）。所有地址均基于 `work/extracted_libs/libSrc.so`（ARM64，文件偏移=VA 于 .text/.rodata；.data.rel.ro 有 -0x1000 偏移）。辅助脚本与解码结果在 `tools/research_map/`。

---

## 0. 结论速览（先看这里）

1. **不要走 CheatManager 路线**：4.3.42 里作弊开关被整体编译掉了——`GetCheatsEnabled()` 恒 false、`SetCheatsEnabled()` 是空 `ret`、`GetToggleValue()`（含 FreePurchase / PopUpDisabled / 任何 toggle）恒 false。Lua 绑定的 `gLawnApp:SetCheatsEnabled` 也只是调这两个空函数。**没有可用的 SkipTutorials / FreePurchase / PopUpDisabled 开关**。字符串 `SkipTutorials` 不是 toggle 名，而是 `TutorialMgr::SkipTutorials()` 里的埋点事件名（`event=tutorial_end_skipped ...`）。
2. **游戏内其实内建了「跳过全部教程」流程**：新手调查弹窗 `UITUTORIALSKIPDIALOG`（“您是否游玩过植物大战僵尸1或是植物大战僵尸2？”→ 右按钮 **我有经验** / 左按钮 **我是新手**）。选“我有经验”（button ID 0）→ `TutorialMgr::0x465a8c0` 把教学/引导 ID 0x13..0x59 全部标完成并存档。**若能触发这个弹窗，点右按钮即可无痛跳过**（不破坏旧档其他进度）。它与 `ActionEnterTutorialCheck::Execute @0x470c3e0` 绑定。
3. **一关解锁世界地图**：`LEVELS/EGYPT1.RTON` 明确写着 `GameFeaturesToUnlock = [feature_worldmap, feature_plantfood, feature_battle_array]`、`ForceToWorldMap = true`、胜利首奖 `cabbagepult`。也就是说 **只要打过“神秘埃及-第1天”就会强制回世界地图**（世界地图右上角就是商店入口）。这关是 5 波木乃伊 + PlantfoodTutorial 脚本教学，配置已在下面还原（预置植物、波次、提示文案），可用固定点击脚本快速通关。
4. **原生存档/APK 最直接的强制跳过方案（推荐实测）**：WorldMap 把教程当 WorldMapAction 排队执行。把三个 rule 函数（创建 `ActionEnterTutorialCheck` @0x470c26c、创建 `ActionEnterTutorial` @0x470c758、创建 `ActionRegularTutorial` @0x471357c）各改 8 字节为 `mov x0, xzr; ret`（`00 00 80 D2 C0 03 5F D6`），世界地图就不会排入任何教学 action，理论上直接停在地图；旧档不动。详见 §4。
5. **重大副产品：动态包（8158 个 RTON）已找到解密方法** — 与 `pp.dat` **同一把 Rijndael-192 密钥/IV/格式**！位置 `work/dynamic_packages/Packages/PACKAGES`，工具 `tools/research_map/dynpack.py`。关卡、UI 布局、世界地图、商店/活动配置现在都可读；已解码样本在 `tools/research_map/decoded/`。这对 cloudproto/saveedit 等任务也有用。

---

## 1. CheatManager 被编译掉（不要再试）

| 符号/地址 | 内容 | 证据 |
|---|---|---|
| `LawnApp` RTTI `7LawnApp` @0x1809790；vtable @0x5db1778 | slot 0x2b8 = `0x2488820` = `mov w0,wzr; ret`；slot 0x2c0 = `0x248881c` = `ret` | `GetCheatsEnabled`/`SetCheatsEnabled` 恒 false / no-op |
| tolua 绑定 `gLawnApp:GetCheatsEnabled` @0x57c4988、`SetCheatsEnabled` @0x57c4a6c | 分别调用 vtable+0x2b8 / +0x2c0 | 名字见 `tools/research_map/_lua_binding` 扫描；`LazySingleton_CheatManager_` @0x1772334 只是 tolua 类型名 |
| `CheatManager` RTTI `12CheatManager` @0x180654a、vtable @0x5da9068；单例 `[0x63ea060]` | `GetToggleValue` @0x35e4b50 = `mov w0,wzr; ret` | 调用于所有 PopUpDisabled 规则（如 0x4711b04、0x4712048、0x470e254）与 Lua `WORLDUNLOCKPACK.LUA:444`（FreePurchase） |
| 字符串 `SkipTutorials` @0x16c4a67 | 唯一 xref 0x465a02c → `TutorialMgr::0x465a7d4`；该函数拼 `event=tutorial_end_skipped source=%s currentType=%d queuedTutorial=%d reason=%s` | 它是 `SkipTutorials()` 的正常埋点，不是 toggle |

结论：要“开启作弊菜单/FreePurchase/SkipTutorials 开关”必须先改 native（而且改了也没有菜单 UI 数据），对本任务不划算。`FreePurchase` 是商城白嫖开关，与“进入商店”无关。

---

## 2. 教学/世界地图的真实流程（native 还原）

### 2.1 相关类与关键函数

- **TutorialMgr**：RTTI `11TutorialMgr` @0x187af70；单例 `[0x63ea118]`（构造 0x4658988）；vtable @0x6131f08（仅 ctor/dtor）。
  - `PlayerHasCompletedTutorial(PlayerInfo*, int id)` **@0x25731cc**：
    - id∈[0x13..0x59]（19..89）→ 在 vector `[obj+0x500..0x508]` 里查找；
    - 其它 id → 与 `[obj+0x4f8]` 比较 `>= id`。
    - 添加完成：`@0x2572db8`（→ 调 0x257324c/0x25731cc 同族逻辑并写 vector）。
    - 另一个 int 集合：`@0x255e2c0(profile,int)` 往 `[obj+0x4c0..0x4c8]` 去重加入。
  - `TutorialMgr::SkipTutorials()` **@0x4659df4**：
    - 对 id 0x13..0x19（19..25，对应埃及1..7）逐个补“已完成”；
    - `0x255e2c0(profile, 4/3/0x10/8)`；
    - `0x254cec0(profile)` 触发存档；
    - 循环 1..6：`"egypt%d"`、`"egypt_level_%d"` → `0x255c148(profile, "egypt%d", true)` 标记 Egypt 关卡引导；
    - 写世界地图 `[worldMap+0x474]=0x19`；
    - 埋点 0x465a7d4；
    - 返回。
  - `TutorialMgr` 里还有“全部标记完成”例程 **@0x465a8c0**：若 `PlayerHasCompletedTutorial(profile,0x3b)==0`，则把 0x13..0x59 中缺的全部补上（0x3a..0x56 有例外掩码 0x1e97f8ff），`0x255e2c0(profile,4)`，`0x254cec0` 存档。
  - 埋点函数 **0x465a7d4**：日志 `event=tutorial_end_skipped source=%s currentType=%d queuedTutorial=%d reason=%s`（`SkipTutorials` 里 source="SkipTutorials"）。
- **立即跳过包装** `0x470cda8`：取 TutorialMgr `[0x63ea118]` → 调 `0x4659df4`(SkipTutorials) → 取 `gLawnApp[0x6448cb8]+0x34d8`，post 事件 **`SKIPPED_TUTORIAL`**（字符串 @0x1680089，发送函数 0x361daa4）。它在 `ActionEnterTutorial::Start` 的跳过分支里被 0x470cd98 尾跳调用（唯一调用点）。
- **WorldMapAction 注册表**（0x4730f80..）：按顺序注册 `ActionCheckForAndSpawnYeti`、`ActionCheckForShowReturnWorldKey`、`ActionLoadCurrentWorldAssets`、**`ActionEnterTutorialCheck`**(@0x4731148)、**`ActionEnterTutorial`**(@0x47311c8)、`ActionLuaAct`、`ActionShowOfflineBundle`、…、**`ActionRegularTutorial`**(@0x4731f48)。
- **ActionEnterTutorialCheck**（新手调查）：RTTI @0x187c858，vtable **@0x6136fd0**。
  - 创建规则 **@0x470c26c**：若参数 bool 非 0 → 返回 null；取 profile；调 `0x2d9b65c`（判断当前是否不在教学/演示 Board：查 `[0x63eb6a0]`/`[gLawnApp+0x34c0]+0x2f8` 的若干标志 0x46c3bb4/0x46c3c00/0x46c3c4c/0x46c3c98/0x46c3ce4）→ 通过则 new ActionEnterTutorialCheck 返回。
  - `Execute` **@0x470c3e0**（vtable slot9）：先调 `TutorialMgr::0x4659a50`（读 profile+0x5b8/0x5bc 混淆计数 `0x2555f7c(profile,0)`，<15 时给 `0x4659ac8` 传 1），再以全局 `[0x63d4fd0]`（=0x4658244）为 UI 回调注册 0x470c51c、设 `[this+0x84]=now+8s` 超时；`Update @0x470c588` 超时后由 `0x470c620` 置 done；用户点按钮会先进 `0x470c51c`。
  - **回调 `0x470c51c`**：`w1 & 1 == 0` → 调 **`0x465a8c0`（全部教程标记完成）**；随后 `[this+0x79]=1`。`w1 & 1 == 1` → **不调** 0x465a8c0，只置 done。结合弹窗按钮 ID：**Btn_Agree（ID 0，文字“我有经验”）= 跳过全部教程**；Btn_Disagree（ID 1，“我是新手”）= 不跳过。
  - 弹窗布局见 §3（`LAYOUT/UITUTORIALSKIPDIALOG.RTON`）。
- **ActionEnterTutorial**（进入教学）：RTTI @0x187c76b，vtable **@0x61385a8**；`Start` **@0x470cc1c**（slot9，+0x48）。
  - 规则/创建 **@0x470c758**：检查 `[0x63ea0f8]+8`、profile；若 `profile+0x60 != 0` 则调 `TutorialMgr::0x465bfcc(id)`（按 id 24..30 分派检查）；随后用字符串 **"egypt"**（@0x16bed56）构造并创建 ActionEnterTutorial。
  - `Start @0x470cc1c`：取当前世界/关卡对象，`[level+0x100]` 检查；当关卡 id == **0x13（19 = egypt1）** 时，构造 UI 回调（0x37037c0）并挂 **0x470cd98 → 0x470cda8 → SkipTutorials**；另有回调 0x470cd9c 置 `[this+0x79]=1`。`Update` 等分支见 `tools/research_map/scratch/_skip_pre.txt`。
- **ActionRegularTutorial**：RTTI @0x187c803，vtable **@0x61371d0**；创建规则 **@0x471357c**（用 0x4713630 / 0x47137bc 判定，设置 action+0x84=0x32 或 0x36）；创建回调 0x47134f8。
- 其它相关：`0x2d9b65c`（not-in-board-tutorial 判定）、`0x255c000(profile,"egypt")` / `0x255c9a0`（world egypt 进度 >2 / >3）、`0x4421594`（按 bool 转发到两者之一）。

### 2.2 为什么旧档点“开始游戏”直接进 Egypt1

旧档 `p=[1,2,3,13]`、`hter=2` 属“还没答过/还没完成教学”的状态（见 §5 的三份存档对比）。世界地图加载后，WorldMapAction 依规则排入 `ActionEnterTutorialCheck`（新手调查）与 `ActionEnterTutorial`/`ActionRegularTutorial`（教学）。当前存档（`work/device_backups/before_new_features`：`hter=27, l="egypt1"`）已被视为“已进入教学”，所以不再弹“新手调查”，直接进 Egypt1。`ActionEnterTutorial::Start` 还会在 Egypt1 上走跳过/开场分支。

> 注：`ActionEnterTutorialCheck` 到底为什么没在旧档出现，尚未 100% 证明（规则 0x470c26c 会检查 `0x2d9b65c` 是否“当前不在 Board 教学”）。因此“改档触发问卷”需要实测；最稳的是 §4 的规则 patch。

---

## 3. 资源/UI 证据（用解密后的 dynamic 包解码）

### 3.1 新发现：dynamic 包解密 = pp.dat 同款 Rijndael

`work/dynamic_packages/Packages/PACKAGES/**` 共 8158 个文件全部是 `10 00` + Rijndael-192-CBC 密文；解密参数与 `pp.dat` 完全一致：

- key = `MD5("com_popcap_pvz2_magento_product_2013_05_05")` 的 hex（32 字节 ASCII）
- IV = key[4:28]；块大小 24；ZeroPadding；密文 = raw[2:]；明文 = `RTON` v1
- 工具：`tools/research_map/dynpack.py`（`python tools/research_map/dynpack.py 'LAYOUT/UITUTORIALSKIPDIALOG.RTON' ...`）；批解码：`decode_batch.py`；输出在 `tools/research_map/decoded/`。

### 3.2 新手调查弹窗 `UITUTORIALSKIPDIALOG`（关键）

`LAYOUT/UITUTORIALSKIPDIALOG.RTON` 解码结果（完整文件：`tools/research_map/decoded/LAYOUT_UITUTORIALSKIPDIALOG.RTON.json`）：

- Root `UILayoutDefinition`，`ResGroups=["UI_TutorialSkip"]`，`NeedDarkenBG=false`
- `UIImage_0`：[X=102, Y=77, W=600, H=360]
- 文本 `[SKIP_TUTORIAL_DIALOG_TEXT]` = **“您是否游玩过植物大战僵尸1或是植物大战僵尸2？我们会根据您的选择安排新手教程”**
- `Btn_Agree`：**ID 0**，相对弹窗 (369,282) 156×58，文字 **`[SKIP_TUTORIAL_DIALOG_OK]` = “我有经验”** ← 点它 = 跳过全部教程
- `Btn_Disagree`：**ID 1**，相对弹窗 (75,282) 156×58，文字 **`[SKIP_TUTORIAL_DIALOG_CANCEL]` = “我是新手”**

坐标换算：弹窗内按钮中心（布局坐标） Agree=(102+369+78, 77+282+29)=(549,388)；Disagree=(255,388)。UI 基准分辨率未直接确认（800×480 时两按钮都在居中位置；1920×1080 下 Agree 约 (1318,873)、Disagree 约 (612,873)；若 800×450 等比 2.4 则 y≈931）。**建议看到弹窗后直接按文字“我有经验”点，不必赌固定坐标。**

### 3.3 游戏内教程 HUD 的“跳过”按钮

`tools/research_map/decoded/UI_LAYOUT.RTON.json` 对象 #147：

```json
{"objclass":"UIWidgetSheet","aliases":["UISkipTutorialButton"],"objdata":{"Class":"TutorialSkipButton","Parent":"UITopBar","ParentAnchor":"TopRight","Anchor":"TopRight","VirtualWidth":120,"VirtualHeight":40,"InputPriority":1,"PositionOffset":{"x":-120,"y":100}}}
```

- native 类 `TutorialSkipButton` RTTI @0x18757a2，vtable @0x610b088；注册 0x43d1678 起；绘制/更新 0x43d1b28；类定义里 `0x43d1864` 是 `mov w0,wzr; ret`。
- 即：游戏内 HUD 顶栏右上角，向右 -120、向下 +100 处，120×40 的“跳过”按钮。**但在当前 Egypt1 截图里该按钮不可见**（顶栏右侧的 GemBank 等一并隐藏；已对 `clean_* / persist_* / dbgseq_*` 的右上角裁切核对，见 `tools/research_map/tr_sheet.png`）。它可能只在动态教学（Egypt2+ 或 pointer 教学）出现，不要指望在 Egypt1 点它。
- `HOTUI/CONVERSIONINFODIALOG.RTON`（已解码）使用 `ResGroups=UI_SkipTutorial`、`IMAGE_UI_SKIPTUTORIAL_CHALKBOARD`、`$TITLE/$DESCRIPTION/$OKBUTTON_LABEL`，推测是点 HUD 跳过后的确认弹窗（未在实机确认）。

### 3.4 世界地图/关卡配置

- `WORLDMAPLIST.RTON`：`tutorial`（Hidden=true，EntryPoint `tutorial_level_intro1`，LastLevel tutorial4）；`egypt`（MapName `egypt`，EntryPoint **`egypt_level_1`**，LastLevel `egypt15`，WorldId 2521）。
- `LEVELS/EGYPT1.RTON`（已解码 `tools/research_map/decoded/LEVELS_EGYPT1.RTON.json`）：
  - `"GameFeaturesToUnlock": ["feature_worldmap", "feature_plantfood", "feature_battle_array"]`
  - `"ForceToWorldMap": true`, `"RepeatPlayForceToWorldMap": false`, `"SuppressDynamicTutorial": true`
  - `"FirstRewardType": "unlock_plant"`, `"FirstRewardParam": "cabbagepult"`
  - `Modules`: `PlantfoodTutorial`, `SeedBank`, `NewWaves`, `EgyptMowers`, …
  - `WaveManagerProperties`: WaveCount=6, FlagWaveInterval=6, WaveSpendingPoints=100/step 30；5 个 SpawnZombiesJitteredWaveActionProps：W1/W2 各 1 mummy，W3 2 mummy，W4 3 mummy + PlantFood，W5 2 mummy + mummy_armor1。
  - `PlantfoodTutorialIntroProperties` 预置实体（与截图一致）：sunflower (0,0)(0,1)(0,3)(0,4)；peashooter (2,0)(1,1)(1,3)(2,4)；wallnut (4,2)；potatomine (5,0)(5,1)(5,3)(5,4)(5,2)；mummy (8,2) 带 PlantFood=1。
  - 教学文本（LAWNSTRINGS.TXT）：当前截图出现的“阳光是生产植物必须的资源，点击阳光将它增加到你的储备库里！”、“你需要更多的阳光才能种植它！”等；`[DIALOG_*]`/`[SKIP_TUTORIAL_DIALOG_*]` 见 §3.2。

---

## 4. 可执行方案（按推荐顺序）

### 方案 A（最快、无 APK 改动）：直接打过 Egypt1

1. 进游戏后按提示点掉 Dave 对话（点击屏幕继续）、收集掉落的阳光（引导会指位置）、把提示要求的植物种下、按引导使用能量豆/植物养料；
2. Egypt1 只有 5 波（最多 3 只 mummy + 1 只 armored），场上已有大量预置植物（见 §3.4），按固定节奏点阳光+种向日葵/豌豆即可过；
3. 通关后 `ForceToWorldMap:true` → 回世界地图，`feature_worldmap` 解锁；世界地图右上角是商店/钻石入口，可继续验证商店。
4. 若只求“进商店买钻石界面”，进入世界地图后点右上角商店，再点“钻石”页签。

优点：零风险、旧档只正常增加 Egypt1 通关记录。缺点：要花 1–3 分钟点教学（但这是官方唯一正常路径）。

### 方案 B（原生规则 patch，推荐实测）：让世界地图不排教学 Action

在 `work/patched_libs/libSrc.so`（lead 的补丁流程）上对以下 3 个函数入口各写 8 字节：`00 00 80 D2 C0 03 5F D6`（`mov x0, xzr; ret`，返回 null action）：

| 函数 | 作用 | 补丁后 |
|---|---|---|
| **0x470c26c** | `ActionEnterTutorialCheck` 的创建规则（新手调查） | 不创建调查 Action |
| **0x470c758** | `ActionEnterTutorial` 的创建规则（进入教学） | 不创建进入教学 Action |
| **0x471357c** | `ActionRegularTutorial` 的创建规则（常规教学） | 不创建常规教学 Action |

注意：这些 rule 函数的返回值是 action 对象（x0）；返回空后 WorldMapActionManager 应跳过该 action。`.text` 文件偏移=VA；可用现有 `tools/patch_native.py` 或直接二进制改 8 字节后 `assemble_apk.py` 重打包（无需 apktool 重建）。**这一步我无法实测，请 lead 验证**；若仍有行动触发，再检查 0x4711f7c（ActionLuaAct 规则）/ 0x471357c 的调用链。

备选（更保守、只针对本次 Egypt1）：只 patch 0x470c26c，强制弹出“新手调查”，然后实测点“我有经验”走 0x465a8c0 全量跳过——它本来就有存档逻辑，最接近官方设计。若调查弹窗不出现，再 patch 0x470c758 / 0x471357c。

### 方案 C（强制触发官方跳过）：让 `ActionEnterTutorialCheck` 一定执行

`ActionEnterTutorialCheck::Execute @0x470c3e0` 一旦被调用就会弹 `UITUTORIALSKIPDIALOG`（回调 0x470c51c）。它的创建规则 0x470c26c 只在 `0x2d9b65c` 返回 true（当前不在教学 Board）时创建。如果旧档已进教学导致规则不触发，可在世界地图加载后手动触发一次调查；或在 0x470c26c 里把 `0x2d9b65c` 的 `tbz w0,#0,...` 改掉/把整个规则改为无条件创建（仅返回对象部分），弹出后点 **“我有经验”**。

### 方案 D（存档修改，理论上最无侵入；字段映射待验证）

- 已确认 `PlayerHasCompletedTutorial` 的完成集合是 19..89 的 vector；`SkipTutorials` 会对 19..25 补完成 + 0x255e2c0 加 4/3/16/8 + 标记 Egypt 关卡，再存档。
- 从三份存档差异猜：`etnpa`（`[19,20,21]`@Egypt3、`[]`@Egypt1）非常像 19..25 的教程完成向量；`hter`（2→27→33）与教学状态强相关，**疑似** `profile+0x60`（0x470c758 规则用它）；但 `profile+0x4c0` 向量对应哪个存档字段未知。**不要只改 etnpa**，否则 `SkipTutorials` 的其它标记（0x4c0 集合、Egypt 关卡引导状态）可能缺失。
- 推荐做法：先让游戏自己走一次 skip（方案 B/C 或新档点“我有经验”），抓 `pp.dat` 作为“跳过状态”基准，再用 `tools/ppdat_edit.py`/saveedit 的工具把差异字段合入旧档。这比猜字段安全。

---

## 5. 存档字段线索（供 saveedit 交叉验证）

| 存档 | 昵称 | hter | l (last level) | etnpa | kz | wmed | p | 状态 |
|---|---|---|---|---|---|---|---|---|
| `work/pp.dat` | 顽强的阳光豆 | 2 | "" | [] | [] | [] | [1,2,3,13] | 初始/未进教学 |
| `work/device_backups/before_new_features/.../pp.dat` | 顽强的阳光豆 | 27 | "egypt1" | [] | [1,2,3,4] | w=1 | [] | 在 Egypt1 教学 |
| `work/clean_install_profile_backup/.../pp.dat` | 踏实的小喷菇 | 33 | "egypt3" | [19,20,21] | [1,2,3,4,5,6,8,19] | w=1,2 | [6] | 已过 Egypt1/2，在 Egypt3 |

- `etnpa` 与 19..25 的对应关系：Egypt3 档完成 3 个 Egypt 关卡 → `[19,20,21]`，正好对应 0x13..0x15；`ActionEnterTutorialCheck`/`SkipTutorials` 对 0x13..0x19 操作，强相关。
- `hter` = 2 (fresh) / 27 (egypt1) / 33 (egypt3)：疑似教学状态/进度计数；`profile+0x60` 是 `ActionEnterTutorial` 规则读的字段，也是 `TutorialMgr::0x465bfcc(id)` 的输入（对 id 24..30 分派）；`hter` 27 正好在 24..30 内（0x1b），**高度疑似 `hter ↔ profile+0x60`**，待验证。
- `psla` 是植物列表（Egypt3 多出 icpi=6），`p` 不是植物解锁列表（old wall 有 4 个初始植物，before 却是 []），勿混淆。
- `work/pp.dat` 的 `hter=2` 对应“从未回答新手调查”；理论上把 `hter` 改回 <15/2 可能重新触发调查（待 lead 用旧档副本验证）。

---

## 6. 其它有帮助的地址/结论（速查）

- `ActionEnterTutorial::Start` 跳过分支：0x470cc1c → 0x470cd98 → 0x470cda8 → `TutorialMgr::SkipTutorials @0x4659df4`；`SKIPPED_TUTORIAL` 字符串 0x1680089。
- 回调 0x470c51c（调查结果）：`w1=0`→`0x465a8c0` 全量跳过；`w1=1`→不跳过。
- `TutorialMgr::0x4659a50`：读 `0x2555f7c(profile,0)`（混淆 int 在 profile+0x5b8/+0x5bc，`return ror(w8,w9)^w9`）并与 15 比较，影响调查/教学路由（0x2555fa4 为其累加器）。
- `0x2d9b65c`：判断当前不在教学/演示 Board（ActionEnterTutorialCheck 规则门槛）。
- `WorldMapActionRules` RTTI @0x187c576，单例 `[0x63ea0f8]`（+8 是首次/批处理标志）；各 rule 函数开头普遍检查它。
- `ActionEnterTutorialCheck` 规则 0x470c26c / `ActionEnterTutorial` 规则 0x470c758 / `ActionRegularTutorial` 规则 0x471357c；三者 patch 入口见 §4B。
- Lua 侧 `WORLDMAPACTIONS.LUA` 的 `OnWorldMapActionLuaActCreate/Start/Update` 只是活动弹窗（月卡/解锁礼包/周年庆）用的 Lua 桥，不是教程；`OnWorldMapActionLuaActStart` 里读 `PopUpDisabled` 但该 toggle 恒 false。
- Lua 脚本 `WORLDUNLOCKPACK.LUA:444` 读 `FreePurchase` 同样恒 false（`GetToggleValue @0x35e4b50`）。

## 7. 工具与产物（均在 `tools/research_map/`）

- `dynpack.py`、`decode_batch.py`、`decoded/`：dynamic 包解密+RTON 解码（可复用）。
- `xref_batch.py`、`ann.py`、`find_calls.py`、`rtti_generic.py`、`rtti_vtable.py`、`xref64.py`：ARM64 交叉引用/RTTI/vtable/调用者索引工具（`adrp_index.pkl`/`bl_index.pkl` 缓存）。
- `scratch/`：关键函数反汇编/分析中间文件（`_tutorialmgr_dis.txt`、`_cheat_skipcaller.txt`、`_rules_tut.txt`、`_skipbtn.txt`、`_actcheck_methods.txt`、`_wma_table.txt` 等）。
- `crop_tr_*.png` / `tr_sheet.png`：右上角 HUD 是否有跳过按钮的截图核对。
- `save_inspect.py`：三份存档字段对比脚本（基于 `tools/research_save/probe_saves.py`）。

## 8. 待 lead 验证的问题

1. 方案 B 的 3 处 rule patch 是否让旧档直接停在世界地图（最值得先试）；若不行，试只 patch 0x470c26c 看“新手调查”弹窗是否出现。
2. 若弹窗出现，点“我有经验”（右按钮）后确认是否回世界地图、商店右上角是否可开、存档是否保留旧昵称/植物，并导出跳过后的 `pp.dat` 供 saveedit 做无 APK 改档方案。
3. 旧档 `hter` 改 2 是否重新弹调查（纯存档验证；仅副本，勿动设备原档）。
4. 实际 Egypt1 固定点击脚本（若走方案 A）：可按预置植物/波次与引导文案写点击序列。
