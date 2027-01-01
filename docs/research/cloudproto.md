# PvZ2 4.3.42 云同步与联网协议桩数据研究（task-3 / cloudproto）

> 目标：还原 V437→V205→V316→V303→V900→V206→V303 等云请求的含义与成功响应，给出 OfflineHttpStub 可用的响应 d 字段/明文候选，并定位“网络不稳定，云存档同步失败，请稍后再试。”弹窗的最小消除方案。
> 约束：本文件只做研究与候选生成；未修改 APK/smali/helper/libSrc/设备数据，未操作模拟器。所有候选需 lead 实测确认。
> 素材：work/xiaoy/repo/xiaoy-main（4.2.8 真机 pcap + 报告）、work/reqbodies_parsed.txt、work/log_after_dismiss_cloudfail.txt、work/log_shop_enter.txt、work/dbgseq.log、work/extracted_libs/libSrc.so（4.3.42）、work/dynamic_extracted/LawnStrings/PROPERTIES/LAWNSTRINGS.TXT。

## 0. 结论速览（TL;DR）

1. **弹窗真实文案**：网络故障 = [NETWORK_NOT_CONNECTED_TITLE]；网络不稳定，云存档同步失败，请稍后再试。= [NETWORK_CLOUD_SYNC_ERROR]。不是 [NETWORK_PROFILE_SYNC_FAILED_*]（那是“同步存档失败/无法同步存档”，位于 native 0x38f3968，与本次弹窗无关）。[NETWORK_CLOUD_FIRST_SYNC_ERROR] = “请先同步云存，再进行游戏。”。
2. **时间线更正（关键）**：work/dbgseq.log 最后一条设备 logcat 时间 01:50:09.107，而文件 mtime 是 host 01:50:04.968 → 设备时钟比 host 快约 4.1s。按此换算，dbgseq_02.png（host 01:49:07，已显示弹窗）= 设备约 01:49:11.1；而 V437 在设备 01:49:10.373（=host 06.2）就发出了。也就是说：**弹窗并非发生在 V437 之前**，而是紧跟在 V437(10.373)/V205(10.417)/V316(10.683) 之后、V303(11.136)/V900(11.143) 附近。建议 lead 先执行 adb shell date +%s 对比 host 时间确认（我无法操作模拟器）。
3. **首要嫌疑是 V316**：它是该时段响应体积唯一巨大的请求（4.2.8 真机 V316 响应密文 46,320B≈46KB；V437 48B、V205 320B、V206 80B），当前桩却回 d:{}。4.3.42 反射类已解出 V316 响应类 = S2C_ICloud_GetPlayerInfo（26 个顶层字段，含 p(S2C_PlayerInfo)、pif(S2C_UserInfo)、pcl/pl/...）。最小候选 {"p":{"pi":884521967,"n":"顽强的阳光豆","uk":true},"pif":{"n":"顽强的阳光豆"}}。
4. **V900 是第二嫌疑**：请求 pl:[{i:1002,q:1},...] 与 S2C_SyncCachedObjectsInfo{gem,g,nfc,bl,pl} 结构吻合，且它是弹窗时间点最后发出的请求之一。候选 {"gem":0,"g":0,"nfc":0,"bl":[],"pl":[]}。
5. **V437 = S2C_ICloud_GetProfileMD5**：d={"pr": S2C_ProfileMD5{m,s,lut,cv,auc,mwsc,fmwc}}；4.2.8 真机 V437 密文 48B，与候选 {"i":"V437","r":0,"d":{"pr":{"m":true}}}（40B→48B）或 {"pr":{"m":true,"s":""}}（47B→48B）长度吻合。**V437 不在 native handler map（192 项）里，应由 Lua/其它路径处理**（见 §8）。
6. **V205 = S2C_ICloud_GetProfileMD5（映射修正，来自 supervisor/lead 的 handler 核查）**：V205 的 native handler（thunk 0x239c000）初始化的是 **S2C_ICloud_GetProfileMD5**，即 d={"pr":{m,s,lut,cv,auc,mwsc,fmwc}}，不是 S2C_LoadPlayerProfile。4.2.8 真机 V205 响应 320B（比 V437 的 48B 大得多，可能 `s` 是长字符串或实际字段更多）。修正候选：V205_gpmd5_pr_m_true / gpmd5_pr_empty / gpmd5_pr_m_s_empty / gpmd5_pr_m_s_md5 / gpmd5_pr_full。
7. **V206 修正：parser 明确读 INetworkData 基类与 `cv`**；`{"cv":0,"m":true}` 不对（m 不是其期望字段/类型）。候选改为 V206_cv0（{"cv":0}）与 V206_empty（{}）；保留 uploadresult 仅作对照。
8. **V303 = S2C_ActActitityStates{ti,ss,ld,cd}**（请求为活动表 al）；当前 d:{} 大概率无害，可试 {"ti":0,"ss":{},"ld":{},"cd":{}}。
9. **实测结论（截至 02:50）**：单条/组合覆盖 V437、V205、V316、V900、V206（含 combo1 全 6 条），以及 patch 多个 native 弹窗函数后，弹窗仍然出现；且核心 Lua 热更新包不在本机/设备缓存中。**按 lead 指示停止弹窗与核心 Lua 的进一步排查，交付已完成的协议字段、候选与 native handler 映射**。详见 §8。

## 1. 协议与当前桩背景（已验证）

- 加密：默认 key=MD5(SALT+req).hexdigest()（32 ASCII → AES-256）、iv=MD5(key).hexdigest()[:16]、e=base64url(AES-256-CBC/PKCS7(JSON))，+→-、/→_、=→,；SALT=1geh6fvq4r20M02s。外层 {"i":"<req>","r":0,"e":"<密文>"}，内层 {"i":"<req>","r":0,"d":{...}}。
- 4.2.8 真机会话请求（V437/V205/V316/V206/V303…）使用会话密钥，SALT 解不开；tools/test_session_keys.py、tools/crack_session_key.py 已试 sk/s/ui 组合、MD5(sk+req) 等均失败。**因此 4.2.8 pcap 只用于取外层长度与请求顺序，响应 d 字段来自 4.3.42 libSrc.so 的反射类静态提取**。
- 当前离线 APK 已强制所有请求/响应用 SALT，且 V202 已回真实成功数据。已知可用的启动响应：I4（动态时间）、V245（真机 V245 响应，类 S2C_ICloud_Service_Status）、I7、V1270、V202（work/v202_success.json，类 S2C_ICloud_LoginResult）。
- V202 响应字段与 S2C_ICloud_LoginResult（init 0x23e0e90）完全对应：ui,st,sk,s,ok,nk,uk,upis,rt,i,in,day,bui,nab,stage,face；V245 真机响应字段与 S2C_ICloud_Service_Status（init 0x23e8454：re,iae,el,lp,cp,cr,...,adec,ides,diy1,diypar,isb,hmd,smfs,...）完全对应。这验证了“用 4.3.42 反射类反推字段名”的方法可靠。

## 2. 当前实测流程与时间线

### 2.1 启动阶段（点击开始前）

work/dbg_log_before_start.txt / work/log_after_dismiss_cloudfail.txt：

    I4(动态) → V245(2801B 真实响应) → (CDN/配置 GET) → I7 → V1270 → V202 → V210

- V210：请求明文见 work/reqbodies_parsed.txt {"ci":"-1","pi":"884521967","sk":"...","ui":"884521967"}；当前桩回 d:{}（69B 外层）。4.2.8 真机 V210 响应密文 672B。**目前尚未解出 V210 响应类**；但按时间线，弹窗更可能发生在点击开始后的请求上，V210 是次级嫌疑。
- 启动完成后能进标题（昵称“顽强的阳光豆”），说明 I4/V245/I7/V1270/V202/V210 足以到标题。

### 2.2 点击“开始游戏”后

当前 4.3.42 两轮日志请求体（work/reqbodies_parsed.txt、work/dbgseq.log 的 OFFLINEDBG）明文：

    V437  {"pi":"884521967","sk":"1e1ad0cca13b4fa183e6a2f5dc590c5a","ui":"884521967"}
    V205  {"pi":"884521967","sk":"1e1ad0cca13b4fa183e6a2f5dc590c5a","ui":"884521967"}
    V316  {"b":"0","n":"顽强的阳光豆","pi":"884521967","sk":"...","ui":"884521967"}
    V303  {"al":[{id:10608,abi:0,type:0,config_version:1}, ... 共31项 ...], "ci":"93","cs":"0","pack":"com.popcap.pvz2cthdbk","pi":"884521967","rv":"10","sk":"...","ui":"884521967","v":"4.3.42"}
    V900  {"pi":"884521967","pl":[{"i":1002,"q":1},{"i":1001,"q":1},{"i":1003,"q":1},{"i":1004,"q":1}],"sk":"...","ui":"884521967"}
    V303  {"al":[{"id":10912,"abi":0,"type":1,"config_version":1}], ...}
    V206  上传存档：外层 JSON 含 pi/sk/ui + pr=base64(gzip(base64(JSON存档)))；4.3.42 约 6.8–7.3KB 密文（4.2.8 真机约 38,960B 密文）；work/v206_pr_decompressed.bin 即其 pr 一层解码。

两轮顺序（logcat 设备时间）：
- 01:31 轮：V437 07.376 → V205 07.392 → V316 07.581 → V303 07.697 → V900 07.746 → V206 08.375 → V303 12.430；弹窗显示在进入埃及第1天后。
- 01:49 轮（work/dbgseq.log，logcat 刚清）：V437 10.373 → V205 10.417 → V316 10.683 → V303 10.918 → V900 11.002 → V303 14.593 → V206 31.357（首轮）→ V206 01:50:01.544（重试，30s 后）。

### 2.3 弹窗时间线修正（与 lead 之前判断不同，请先核对）

- work/dbgseq.log 最后设备时间戳 01:50:09.107；该文件 host mtime 01:50:04.968。脚本 tools/debug_sequence_capture.py 在读完 logcat 后立刻写文件，因此 **skew = device − host ≈ +4.1s**（可能 3.5–4.2s）。
- host 截图时间换算：dbgseq_01.png host 01:49:06（标题）→ 设备约 01:49:10.1；dbgseq_02.png host 01:49:07（已弹窗，绿色棋盘加载背景）→ 设备约 01:49:11.1；dbgseq_03.png host 01:49:09（埃及第1天+弹窗）→ 设备约 01:49:13.1。
- 设备请求时间：V437 10.373、V205 10.417、V316 10.683、V303 10.918/11.136、V900 11.002/11.143；game state 25→5 在 11.613/11.622。
- 因此：**弹窗约在设备 10.7–11.1 出现**，即 V437/V205/V316 响应处理期间（V303/V900 紧邻其后）。dbgseq_02 截的是加载背景，V303/V900 在 11.14 才 dispatch，dbgseq_02 保存于 host 07.0=设备 11.1，说明弹窗很可能由 **V316 响应** 触发（V316 dispatch 10.683 → 约 0.2–0.4s 后弹窗），V303/V900 可能只是并行/后续请求。
- 结论：**不要因为“dbgseq_02 比 V437 早”就排除云请求**。请用 adb shell date +%s 与 host Get-Date -UFormat %s 对比确认 skew；若偏差为 0，再回到“启动/缓存标志”路线。


### 2.4 lead 02:15/02:16 实测补充（V316min、V900 单独覆盖仍弹窗）

- lead 已在 tools/test_sync_override.py 中实现 stub_override 热替换（路径 /storage/emulated/0/Android/data/com.popcap.pvz2cthdbk/files/stub_override/<req>.txt，内容=完整 inner JSON）。02:15/02:16 两轮结果：
  - sync_v316min.log：V316 响应长度 197B（覆盖已生效：OnReceivedDataHook(197)，非默认 69B）；进入世界地图（game state=25→6），但 t=4s 截图 sync_v316min_04.png 仍在世界地图上显示“网络故障/网络不稳定，云存档同步失败”弹窗。
  - sync_v900.log：V900 覆盖后同样进入世界地图，t=4s 截图 sync_v900_04.png 仍显示同一弹窗。
  - 结论：**V316min 与 V900 单独覆盖都不足以消除弹窗**（或两者都非唯一原因）；需要继续覆盖 V437/V205/V206 及其它 {} 响应。
- 02:15/02:16 轮新增请求明文（tools/research_cloud/parse_req_log2.py 从 OFFLINEDBG 解出；除 V501 等少数外均为 {pi,sk,ui} 或活动查询）：
  - V501  {"f":"0","p":"com.popcap.pvz2cthdbk","pi","sk","ui"}（4.2.8 真机响应密文 304B；疑似资料/公告类）
  - V1280 {"pi","sk","ui"}（4.2.8 真机响应 48B，tiny）
  - V222  {"p":{},"pi","rv":"10","sk","t":"21","ui"}（V222 为 LuaGeneral 通道，按 t 分发）
  - V922  {"ci":"93","pi","sk","ui"}（4.2.8 真机响应 256B）
  - V914  {"pi","sk","ui"}（4.2.8 真机响应 48B）
  - V717/V603/V1035/V1083 {"pi","sk","ui"}
  - V1163 {"ai":"10902",...}、V1193 {"ai":"10903",...}（活动 ID 查询）
  - V1425 {"onlineSeconds":"0",...}（在线时长上报）
  - V303 多次（每次 al:[{id:...,type:1,...}]，活动状态查询）
- 弹窗在 t=4s 已出现；31 个请求在 2s 内完成随后截图，无法仅靠日志区分由哪条响应触发。**由于 V316/V900 已排除（单测），当前首要嫌疑变为 V437（仍 d:{}，S2C_ICloud_GetProfileMD5 缺 pr）与 V205；其次 V206、V501/V1280/V914/V222 等 {} 响应。** 建议优先测 V437（V437_min_pr_m_true、V437_pr_empty、V437_pr_m_true_s_true）→ V205（V205_loadprofile_wrap / V205_loadprofile_sd_empty）→ V206。若仍不行，需用 frida_diag.py 的 dialog hook + backtrace 或把截图 t 改为 1/2/3s 精确定位触发时刻。
- 额外候选已补入 tools/research_cloud/candidates/candidates.json：V205_getuserinfo、V501_loadprofile_sd_empty/loadprofile_wrap/getuserinfo、V1280_profilesync/getprofilemd5/getprofile、V914_getprofilemd5/profilesync、V922_consumegem/synccached_empty、V222_empty、V1425_empty、V1163_empty、V1193_empty。

## 3. 弹窗文案与调用点

- 本地化资源 work/dynamic_extracted/LawnStrings/PROPERTIES/LAWNSTRINGS.TXT：
  - 9476–9477：[NETWORK_NOT_CONNECTED_TITLE] = 网络故障
  - 9479–9480：[NETWORK_NOT_CONNECTED_TEXT] = 请检查你的网络状态或者下次再试。
  - 9488–9489：[NETWORK_CLOUD_SYNC_ERROR] = 网络不稳定，云存档同步失败，请稍后再试。
  - 9491–9492：[NETWORK_CLOUD_FIRST_SYNC_ERROR] = 请先同步云存，再进行游戏。
  - 57964–57968：[NETWORK_PROFILE_SYNC_FAILED_TITLE]=同步存档失败，_DESC=无法同步存档，请确保网络正确连接。
- [NETWORK_NOT_CONNECTED_TITLE]（0x1727ea9）在 libSrc 中仅 4 处代码引用：0x3630dc0、0x476d474、0x477248c（三者都用 [NETWORK_NOT_CONNECTED_TEXT]）与 0x4e46260（用 [NETWORK_NOT_CONNECTED_TEXT_INCUNSUMPTION_TAB]）。均**不是**本次弹窗文案。
- [NETWORK_CLOUD_SYNC_ERROR] / [NETWORK_CLOUD_FIRST_SYNC_ERROR] 在 libSrc、APK 全部 entry（含 assets/lib/dex，解压后读取）中均搜不到字面量，仅在 LawnStrings 内。可能由 Lua/动态拼串/未识别键表加载。**因此无法仅靠字符串 xref 静态定位弹窗函数**；需运行时 hook 或按 opcode 实测排除。
- lead 已实测：attach 后 hook 0x38f3968/0x38f3784/0x38f3b38/0x38f3bec/0x38f3948/0x38f394c/0x38f22fc 与 0x2462798 未触发；但这与“弹窗走 0x246298c 或 Lua/其它 dialog 封装”并不矛盾。建议用 tools/research_cloud/frida_diag.py 同时 hook 0x246298c/0x2462798/0x2462e10/0x24539a8 与 4 个 NETWORK_NOT_CONNECTED 函数，打印实参字符串 + backtrace。

## 4. 各 opcode → 响应类 → 字段/候选

> 字段名来自 4.3.42 libSrc.so 的反射类 StaticClassInit 静态解码（脚本 tools/research_cloud/decode_class_init2.py、decode_by_name.py）；结果汇总在 tools/research_cloud/s2c_fields.json。偏移为结构体内偏移，键名即线上 JSON 短名。类型推断：4B int32、1B bool、字符串=24B std::string、vector<T> 见类名。**除 V202/V245 外，opcode↔类的对应仍是推断，需实测。**

### 4.1 V437（推断：S2C_ICloud_GetProfileMD5）— 置信度 中高

- 类注册：S2C_ICloud_GetProfileMD5（init 0x23e2940）；字段 {"pr": S2C_ProfileMD5}。
- S2C_ProfileMD5（init 0x23e2544）字段：m(bool-ish,+0x0)、s(bool-ish,+0x18)、lut(int32,+0x30)、cv(int64,+0x38)、auc(int32,+0x40)、mwsc(int32,+0x44)、fmwc(int32,+0x48)。
- 4.2.8 真机 V437 响应密文 48B（明文 33–48B 或 32B 整块），与 {"i":"V437","r":0,"d":{"pr":{"m":true}}}（40B→48B ct）或 {"pr":{}}（32B→48B ct）吻合；pr_m_true_s_true 为 49B→64B，略超真机长度（若真机用 0/1 则 {"m":1,"s":1} 为 43B→48B）。
- 候选（tools/research_cloud/candidates/，均为完整 inner 明文）：
  - V437_min_pr_m_true.inner.json → {"i":"V437","r":0,"d":{"pr":{"m":true}}}（优先，长度最吻合）
  - V437_pr_empty.inner.json → {"i":"V437","r":0,"d":{"pr":{}}}
  - V437_pr_m_true_s_true.inner.json、V437_pr_m_false_s_false.inner.json、V437_pr_full.inner.json（含 lut/cv/auc/mwsc/fmwc）
- 语义猜测：m/s 可能为“是否一致/是否成功”类布尔；若 m:true 导致跳过同步或反而不对，请试 false/1/0 组合。lut≈last update time、cv≈版本号（数值），可填当前 st=1796024977/0。

### 4.2 V205（映射修正：S2C_ICloud_GetProfileMD5）— 置信度 中高

- 4.2.8 真机 V205 响应密文 320B（明文 305–320B），说明它返回的是一段中等大小的资料，而不是 V437 的 tiny 响应。
- **映射修正（supervisor/lead 核查）**：V205 的 native handler（tools/research_cloud/handler_registry.json 中 V205 → thunk 0x239c000）初始化的是 **S2C_ICloud_GetProfileMD5**（pr 下字段 m,s,lut,cv,auc,mwsc,fmwc），不是下面最初猜的 LoadPlayerProfile。以下 LoadPlayerProfile 系候选保留作对照，但优先用 §8 的 V205_gpmd5_* 候选。
- 已解出的相关类：
  - S2C_LoadPlayerProfile（init 0x23e004c）：ui(int32,+0x14)、lut(+0x18)、pr(+0x20，类型 S2C_LoadPlayerProfileData)
  - S2C_LoadPlayerProfileData（init 0x23dff40）：sd(+0x0，类型 DeltaPlayerProfileInfo)
  - DeltaPlayerProfileInfo（init 0x23df988）：v,rs,c,p,wm,l,tp,ne,wsk,ppr；含 vector<int>、vector<DeltaWorldMapEventInfo>、vector<WorldSpecificKeys>、vector<PlantPieceRecord>。
  - S2C_ICloud_GetProfile（init 0x23e2154）：{"pr": S2C_Profile}；S2C_Profile（init 0x23e1e48）：ui,p,m5,lut,cv（比 320B 小，次选）。
- 候选：
  - V205_loadprofile_sd_empty.inner.json → {"sd":{}}（S2C_LoadPlayerProfileData 最简）
  - V205_loadprofile_wrap.inner.json → {"ui":884521967,"lut":1796024977,"pr":{"sd":{}}}
  - V205_loadprofile_wrap_empty.inner.json → {"ui":884521967,"lut":1796024977,"pr":{}}
  - V205_getprofile.inner.json → {"pr":{"ui":884521967,"p":true,"m5":true,"lut":1796024977,"cv":0}}
  - V205_loadprofile_sd_defaults.inner.json → {"sd":{"v":0,"rs":0,"c":0,"p":{},"wm":[],"l":{},"tp":0,"ne":[],"wsk":[],"ppr":[]}}（字段类型部分推断；若解析失败先退回 {"sd":{}}）

### 4.3 V316（推断：S2C_ICloud_GetPlayerInfo）— 置信度 高（首要嫌疑）

- 4.2.8 真机 V316 响应密文 **46,320B**（明文约 46KB），与 S2C_ICloud_GetPlayerInfo 的 26 个顶层字段（玩家信息、植物列表、图鉴、基因、广告/分享/收藏等）体量吻合；请求 b/n 为绑定/昵称类字段；native 日志字符串 OnICloudRequestSinglePlayerInfo data.erro = %d（0x236395c，handler 0x23638f8）。
- 顶层字段：p, pif, pcl, pl, dcl, dl, ndcl, ndl, pecl, pel, fl, cl, ul, c, usy, il, al, dbg, advert, share, cbl, gene, genecl, genect, addlc, gc。
- 已知类型：p=S2C_PlayerInfo、pif=S2C_UserInfo、pcl=vector<S2C_BonusInfo>、pl=vector<S2C_PlantListInfo>、dcl=vector<int>；其余 vector 类型按顺序推断（s2c_fields.json 有记录）。
- S2C_PlayerInfo（init 0x23d7e54）：pi,n,uk,regt,g,g1,cg,l,fg,pg,ag。n 为 24B 字符串；pi int；uk bool；regt 8B；g,g1,cg,l,fg,pg int32。
- S2C_UserInfo（init 0x23d49a0）：fi,n,e,t,a,al,s,b,fn,dbi；n/e/t/a 为字符串（24B），fi 8B，al/s/b/fn/dbi ints。
- 候选（按风险从低到高）：
  1. V316_min_p_pif.inner.json → {"i":"V316","r":0,"d":{"p":{"pi":884521967,"n":"顽强的阳光豆","uk":true},"pif":{"n":"顽强的阳光豆"}}}（仅放最确定类型字段，其余依赖 parser 默认值；**首选**）
  2. V316_p_pif_full.inner.json → 加 p 的 regt,g,g1,cg,l,fg,pg 与 pif 的 fi,e,t,a,al,s,b,fn,dbi（空串/0）
  3. V316_p_pif_emptylists.inner.json → 再把猜测为列表的字段填 []、标量填 0（若解析异常退回 1/2）
- 若 V316 确实为弹窗根因：优先试 1；弹窗消失后再逐步加数据（观察等级/金币/植物是否正常）。

### 4.4 V303（推断：S2C_ActActitityStates）— 置信度 中

- 请求为活动表 al（31 项/1 项）；响应类 S2C_ActActitityStates（init 0x23ed074）字段：ti(+0x14)、ss(+0x18, SpringSalesStates)、ld(+0x68, LevelOfTheDayInfo)、cd(+0x78, ChildrenDayStates)。
- 4.2.8 真机 V303 响应大小不一（176B、464B、1280B、83648B 等，按活动内容变化）；空 d:{} 通常应被容忍（无活动），若实测它触发弹窗，可用 V303_actstates.inner.json → {"ti":0,"ss":{},"ld":{},"cd":{}}。

### 4.5 V900（推断：S2C_SyncCachedObjectsInfo）— 置信度 中（弹窗第二嫌疑）

- 请求 {"pi","pl":[{"i":1002,"q":1},{"i":1001,"q":1},{"i":1003,"q":1},{"i":1004,"q":1}],"sk","ui"}；pl 为 {i,q} 列表，与 S2C_SyncCachedObjectsInfo 的 pl:vector<S2C_PlantPendantInfo> 及 bl:vector<S2C_BonusInfo> 对应；类 init 0x23e694c 字段 gem@0x14,g@0x18,nfc@0x1c,bl@0x20,pl@0x38。
- 候选：V900_synccached_empty.inner.json → {"gem":0,"g":0,"nfc":0,"bl":[],"pl":[]}。
- 备选：若 V900 属 S2C_ICloud_GetConsumeGemInfo（init 0x24034bc：p,nrl,oi,o,times,addlc,is），用 V900_consumegem.inner.json → {"p":{},"nrl":0,"oi":0,"o":0,"times":0,"addlc":0,"is":0}。

### 4.6 V206（parser 读 INetworkData + cv；UploadProfileResult 候选已否定）— 置信度 中

- 请求是上传存档（4.3.42 约 6.8–7.3KB 密文；明文外层 {"pi","sk","ui","pr":base64(gzip(base64(存档JSON)))}；work/v206_pr_decompressed.bin 为其一层解码），响应是“上传结果”。
- **映射修正（supervisor/lead 核查）**：V206 parser 明确读取 **INetworkData 基类与 `cv`**；`{"cv":0,"m":true}` 不对。优先候选改为 V206_cv0（{"cv":0}）与 V206_empty（{}）。（下方 UploadProfileResult 系候选仅保留作对照。）
- S2C_ICloud_UploadProfileResult（init 0x23e2cf8）字段：cv(+0x18, int64)、m(+0x20, bool-ish)。
- 修正优先候选：`V206_cv0`（{"cv":0}）、`V206_empty`（{}）；旧候选 `V206_uploadresult`（{"cv":0,"m":true}）、`V206_uploadresult_false` 仅作对照。
- 备选：S2C_ProfileSync（init 0x2411a54：msml,macll）→ V206_profilesync.inner.json {"msml":0,"macll":0}。
- 真机 V206 响应密文 80B（明文 65–80B）大于最小 {cv,m} 明文 40B：可能响应还带 ns（服务端下发新会话密钥；离线强制 SALT 后应可省略）或另有字段/字符串长度差异；以实测为准。

### 4.7 签到/活动/商店等其他协议字段（opcode 多数待实测映射）

以下字段名均从 4.3.42 反射类解出，抓到对应 opcode 后可直接套用：

- S2C_ICloud_DailySignInfo（init 0x23e748c）：ds(=S2C_DailySign{mlc,lct})、dsc(vector<{i,q}>)、dbb(vector<NDLoginRewardBonus>)、gc(vector<int>)、nrl、gbd、dss、times、addlc、is。模板见 candidates.json:templates。
- S2C_ICloud_SignReward（init 0x23e34c4）：nrl、ds{mlc,lct}、gdl(vector<int>)、bl(vector<{i,q}>)。
- S2C_7DaysLoginReward（init 0x23eeb14）：bl、dk。
- S2C_ChristmasRebate（init 0x23eade8）：pl、dl、rb；S2C_ChristmasCheckRebate（init 0x23ea884）：rb。
- S2C_ICloud_GetGachaInfo（init 0x23e5d0c）：g。
- S2C_ICloud_GetConsumeGemInfo（init 0x24034bc）：p,nrl,oi,o,times,addlc,is。
- S2C_ICloud_GetChargeRewardInfo（init 0x240550c）：bl,p,t,c。
- S2C_ICloud_DisplayID（init 0x23e19d0）：di,ud。
- S2C_ICloud_PlantTrialInfo（init 0x23de684）：p,pl,pcl。
- S2C_ICloud_GetStatusThirdPart（init 0x23eb260）：w,wc,mq。
- S2C_ICloud_GetUserInfo（init 0x240459c）：p(=S2C_PlayerInfo)。
- 说明：work/luaact/extracted/LUA_Scripts_Src/LUA/NETWORK.LUA 显示 V232（S2C_ICloud_DailySignInfo）仅在 iOS 分支处理（Android 直接 return false）；Android 的云端签到/商店/活动 opcode 需在按钮点击时抓 network dispatch req= 再对照。V303 已是活动状态。

## 5. 建议的最小消除弹窗方案（给 lead 的实测顺序）

> **已被实测替代（见 §8）**：下列候选均已在 02:15–02:21 轮测试（V316/V900/V437/V437empty/V205wrap 单测 + combo1 全量），弹窗仍在；按 lead 指示停止弹窗排查。以下保留作为测试记录与候选说明。

1. 先确认时钟偏差（adb shell date +%s 对 host）。
2. 用热替换文件一次只改一条响应，顺序：
   - **A. V316 ← V316_min_p_pif**（最可能；V316 失败 → 云存档同步失败）
   - **B. V900 ← V900_synccached_empty**（若 A 无效）
   - **C. V437 ← V437_min_pr_m_true 或 V437_pr_empty**
   - **D. V205 ← V205_loadprofile_sd_empty / V205_loadprofile_wrap**
   - **E. V206 ← V206_uploadresult**
   - **F. V303 ← V303_actstates**
3. 若单条无效，两两组合 A+B、A+C 等；同时记录每次弹窗出现时间（注意 device−host skew）与哪些请求已返回。
4. 若全部候选无效，运行 python tools/research_cloud/frida_diag.py --mode all --opcodes V437,V205,V316,V206,V303,V900,V210,V202 --seconds 30（attach 后点开始），把输出发我：
   - event:dialog 给出 0x246298c/0x2462798/... 实参（真实 title/desc 字符串）与 backtrace → 直接定位弹窗函数；
   - event:native_handler 给出每个请求的 native handler 函数地址；event:handler_obj 给出 handler 对象/vtable；据此可把 opcode→handler→响应类钉死。
5. 若弹窗是 Lua/动态键且 hook 不到 dialog，退路是在 0x230c26c 网络分发处/各候选 handler 上做返回值卡点，或直接 patch CloudSync 失败分支（但需先由调用栈确认函数）。

## 6. 尚未解决 / 需实测确认

- opcode→响应类的映射尚未运行时证实（V202/V245 除外），以上为静态字段语义+真机响应长度推断。
- V210 响应类未解（4.2.8 真机 672B）；如确认弹窗早于点击后的云请求，需优先查 V210。
- 4.2.8 会话密钥未破解，无法直接解出真机 V437/V205/V316/V206/V303 明文；若后续能从设备抓 obj+0x40 会话串或成功登录拿到会话密钥，可进一步验证真实字段值/子结构。
- NETWORK_CLOUD_SYNC_ERROR 的静态调用点未找到；优先依赖运行时 hook + 候选实测。
- S2C_ICloud_GetPlayerInfo 的 26 个字段中部分 vector 类型与标量类型为推断（s2c_fields.json 已标注），V316 候选 1 故意只放类型确定的 p/pif 字段。

## 7. 工具与产物索引（本任务新增，均在 tools/research_cloud/ 与 work/research/）

- work/research/cloudproto.md：本文件。
- tools/research_cloud/candidates/candidates.json：各 opcode 候选（d、完整 inner 明文、SALT 外层、明文/密文长度）与签到/商店字段模板。
- tools/research_cloud/candidates/<op>_<label>.inner.json：可直接写入热替换文件的完整 inner 明文（ASCII \uXXXX 转义，避免设备/编码问题）；同名 .d.json 为 d 字段单独明文（若热替换机制只读 d）。
- tools/research_cloud/gen_candidates.py：生成器（可改 ST/NAME 等再生成）。
- tools/research_cloud/s2c_fields.json：已解出的 S2C 类字段表（类名、init 回调、字段@偏移）。
- tools/research_cloud/decode_class_init2.py、decode_by_name.py、decode_types.py：反射类字段解码器（支持 sp/x29 相对 SSO 字符串、rodata 类型串）。
- tools/research_cloud/fde_index.py、find_class_inits.py、map_proto_slots.py、find_slot_uses2.py：函数边界/类注册/原型槽映射工具。
- tools/research_cloud/find_strings.py、scan_refs.py、find_code_xrefs.py、find_opcode_consts.py：字符串/xref 扫描。
- tools/research_cloud/frida_diag.py：Frida 诊断脚本（dialog 实参+backtrace、native handler、handler map 对象）。
- 既有素材：work/reqbodies_parsed.txt（4.3.42 请求明文）、work/real_session_msgs.json + tools/msg_lens.py（4.2.8 响应密文长度）、work/v206_pr_decompressed.bin（V206 上传内容）、work/dbgseq.log/dbgseq_*.png（01:49 轮）、work/log_after_dismiss_cloudfail.txt（00:45 轮）、work/log_shop_enter.txt（01:31 轮）。

## 8. 收尾补充与最终结论（2027-01-02 02:50）

### 8.1 本轮实测矩阵（lead 02:15–02:21；均未消除弹窗）

- `sync_v316min.log`：V316 override 生效（响应 197B，默认 69B），进入世界地图，弹窗仍在。
- `sync_v900.log`：V900 override 生效，弹窗仍在。
- `sync_v437min.log`：V437_min_pr_m_true override 生效（响应 89B）；t=1.5s 截图（host 02:19:02，按 device−host≈5.5s 约=设备 02:19:07.5）已显示弹窗。设备日志 V437 02:19:06.416、V205 06.434、V316 06.643、V303 06.661、V900 06.691、game state=6 07.290 → 弹窗在首批 5 条响应返回后立即出现。
- `sync_v437empty.log`：V437_pr_empty override 生效（响应 89B），弹窗仍在。
- `sync_v205wrap.log`：V205_loadprofile_wrap override 生效（响应 133B），弹窗仍在。
- `sync_v206.log`：普通流程未发出 V206（仅上传存档时发出），该轮无 V206 override。
- `combo1`（emu1，02:21）：V437+V205+V316+V303+V900+V206 全量 override，仍弹窗。
- 另：lead/supervisor 对多个 native 弹窗函数做 patch 后弹窗仍在；设备 `/sdcard`、`/data/data` 等均确认无 `*.lua` / `project_lua.manifest`（只有 stub_override 与 sdcardid.dat）。
- **结论**：弹窗不是单条/少数响应字段缺失就能消除的；完整定位需核心 Lua/运行时调用栈，按 lead 指示停止投入。

### 8.2 native handler 注册表（静态反解）

- map 插入函数：`0x2393018`（std::map find_or_insert；196 个 BL 调用点 = 142+53+1 个 dispatch 内调用）。
- 注册函数：
  - `0x2313cf4`（142 条），调用者 `0x230a4a0`（INetworkMsgProcess 构造）；V245→thunk `0x2322900`、V303→`0x232b9a4`、V222→`0x231c9cc` 等。
  - `0x239ab7c`（53 条），位于 INetworkMsgProcess 虚表（`0x5da9568` 附近，条目 `0x5da9580`→0x239ab7c）；V202→`0x239ba14`、V205→`0x239c000`、V206→`0x239c164`、V210→`0x239c384`、V501→`0x23a2e24` 等。
- 解析产物：`tools/research_cloud/handler_registry.json`（195 条：opcode、field_off、thunk、ins；opcode 名由 `netmgr_names.json` 反推，非云消息名称部分需以 supervisor 结果为准；`parse_registrations.py` 可复现）。
- 观测到的云同步 opcode 中：**V205、V206、V303、V501、V222、V202、V210、V245 有 native handler；V437、V900、V1280、V922、V914、V717、V603、V1035、V1083、V1163、V1193、V1425 不在 native handler 表中**（V437/V900 最可能是 Lua 或其它路径）。
- **映射修正（来自 lead/supervisor）**：V205 handler（0x239c000）初始化的是 **S2C_ICloud_GetProfileMD5**（pr 下字段 m,s,lut,cv,auc,mwsc,fmwc）；V206（0x239c164）parser 明确读 **INetworkData 基类与 cv**，`{cv:0,m:true}` 不对；V437/V900 不在 native handler map。

### 8.3 弹窗相关 native 函数核对（排除法）

- `0x3630dc0` / `0x476d474` / `0x477248c` → `[NETWORK_NOT_CONNECTED_TITLE]` + `[NETWORK_NOT_CONNECTED_TEXT]`。
- `0x4e46260` → `[NETWORK_NOT_CONNECTED_TITLE]` + `[NETWORK_NOT_CONNECTED_TEXT_INCUNSUMPTION_TAB]`。
- `0x38f3968` → `[NETWORK_PROFILE_SYNC_FAILED_TITLE]` + `[NETWORK_PROFILE_SYNC_FAILED_DESC]`。
- 全 libSrc 无 `NETWORK_CLOUD_SYNC_ERROR` / `NETWORK_CLOUD_FIRST_SYNC_ERROR` 字面量；LuaAct 的 44 个 Lua 里也没有（仅 GAMECOMMON.CheckNetwork 用 NOT_CONNECTED_*）。
- libSrc 含核心 Lua 回调名字符串：PostSyncProfileFromServerFinish / PostSyncProfileToServerFinish / PostSyncProfileSummaryFinish / SyncProfileFromServer / setSyncProfileSuccess / LoginiCloudServer / LuaLoginiCloudServerFinish 等，说明云同步结果处理在核心 Lua；该 Lua 为热更新包（assets/LuaManifest.json：packageUrl="lua/"、remoteManifestUrl="lua/project_lua.manifest"、version="1.9.1"），设备上未找到缓存。

### 8.4 最终候选清单（修正后；`tools/research_cloud/candidates/`，45 组 roundtrip 全过；新候选已复制到 `work/sync_candidates/`）

- V205（修正，优先）：`V205_gpmd5_pr_m_true`、`V205_gpmd5_pr_empty`、`V205_gpmd5_pr_m_s_empty`、`V205_gpmd5_pr_m_s_md5`、`V205_gpmd5_pr_full`。
- V437（补充）：`V437_min_pr_m_true`、`V437_pr_m_true_s_empty`、`V437_pr_m_false_s_empty`、`V437_pr_m_true_s_md5`（及旧 `pr_empty`/`pr_full`）。
- V206（修正）：`V206_cv0`（{"cv":0}）、`V206_empty`（{}）。
- 其余：`V316_min_p_pif` / `p_pif_full` / `p_pif_emptylists`、`V900_synccached_empty`、`V303_actstates`、`V501_*`、`V1280_*`、`V914_*`、`V922_*`、`V222_empty`、`V1425_empty`、`V1163_empty`、`V1193_empty`。
- 每个候选均有 `.inner.json`（完整 inner 明文）与 `.d.json`（仅 d 明文），ASCII `\uXXXX` 转义。

### 8.5 最终交付物

- `work/research/cloudproto.md`（本文件）
- `tools/research_cloud/candidates/`（91 个候选文件 / 45 组）与 `candidates.json`
- `tools/research_cloud/s2c_fields.json`（S2C 类字段表）
- `tools/research_cloud/handler_registry.json`（native handler 195 条）
- `tools/research_cloud/gen_candidates.py`、`gen_d_only.py`、`verify_candidates.py`
- `tools/research_cloud/parse_registrations.py`、`parse_netmgr_names.py`、`netmgr_names.json`（handler 注册表/名称数组反解）
- `tools/research_cloud/frida_diag.py`（诊断脚本，未运行）及若干辅助分析脚本
- 未改动 APK/smali/helper/libSrc/设备数据（仅新增 research 文件与候选）。

### 8.6 未解决 / 后续

- 弹窗根因未最终定位（按 lead 指示停止排查）；可能为 V205/V437/V316/V900 语义组合、核心 Lua 回调或 native↔Lua 交互。
- 修正后的 V205/V437/V206 候选未及在设备上实测（本轮收尾）。
- V205 的 `s` 字段实际类型/长度、V316 全部字段类型、V437/V900 的处理路径仍待后续。
