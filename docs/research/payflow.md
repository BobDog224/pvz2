# PvZ2 4.3.42 内购到账链路逆向（task-1，第二阶段修正版）

> 对象：com.popcap.pvz2cthdbk 4.3.42，work/extracted_libs/libSrc.so（104,758,848 B，AArch64 PIE，节 vaddr==file offset 直映射）。
> 方法：只读静态反汇编（capstone/pyelftools）+ 现有抓包/日志/dump（work/netmgr_obj.bin、work/luaact、tools/helper_java/.../OfflineHttpStub.java）。
> 所有地址为 libSrc.so 的文件内 vaddr（= 运行时 base+addr）。脚本在 tools/research_pay/。
> 重要：第二阶段修正了第一阶段（V1）中 V912/V913 响应类型与 lambda 归属看串一位的错误，见 §10；以本文件为准。

## 0. 给 lead 的直接结论（TL;DR，已按第二阶段修正）

1. BaseProxy 现有补丁链路是通的、不会让 native 崩：BaseProxy.channelPay/order → onPayCallBack(9999,"支付成功",orderNumber,orderNumber,realPrice)（BaseProxy.smali:242/247、:260/265）→ payCallBackImpl 直接走（只有 1000 才去 queryOrder(27)）→ Gson PayResultBean{code=9999,msg,orderId=orderNumber,tradeId=orderNumber,payType="unknown"(默认非空),channelId=208,isOnlinePay=true} → TWPurchase$4$1.onResponse：code==9999（0x270f，smali:87）→ FirePaymentComplete(mNativeDriverPtr, 0, orderId, payType)（TWPurchase$4$1.smali:120 处 const/4 v3, 0x0）。ReturnCode.PAY_MSG_SUCCESS=0x270f(9999)、PAY_MSG_FAILURE=0x3e8、PAY_MSG_CANCEL=0x7d0（callback/ReturnCode.smali:43/47/49）。映射：1000→code 1；2000→code 2；9999→code 0（成功）；其它→code 1。
2. 成功路径 = V845（下单）→ 支付 → V912（validatePayment，发奖）→ V913（syncPayment，同步/通知）：
   - 0x4ceae1c(onPaymentSuccess) → V912 0x4ce6f44，请求明文 {"r":"<orderId>"}；
   - V912 响应类型是 S2C_Payment_ValidateResult：{pdi(string), s(int), on(string), ol(vector<PaymentBundleInfo>)}（字段偏移 pdi@0x18、s@0x30、on@0x38、ol@0x50；PaymentBundleInfo{i@0,q@4}，size 8）。响应处理 0x4cec9b4；只有 s==1 才进 0x4ce9730 → 0x4ce39e0。
   - 0x4ce39e0 先按 pdi 发放商品奖励（0x256d048(PlayerInfo*, pdi, ol) → 0x256e178：道具类型 "gem" 分支在 0x256f280 调 AddGems(PlayerInfo*, amount, 1, &ret)，随后派发 Lua 事件 unlockPurchasedItem_gem，param=商品/pdi）；然后置 broker+0xa0=0 并在 0x4ce5724 调 0x4ce72ac 发 V913。
   - V913 请求明文 {"on":"<on>","oi":"<0或空>"}；V913 响应类型才是 S2C_Payment_SyncPaymentResult：{on(string), pdi(string), oi(int), ntc(int), bl(vector<S2C_BonusInfo>)}（on@0x18,pdi@0x30,oi@0x48,ntc@0x4c,bl@0x50；S2C_BonusInfo{i@0,q@4,Probability@8}，size 0xc）。响应处理 0x4cecc6c（不是 0x4cecc70 起始；函数起点 0x4cecc6c）→ 调用 0x4ce7b5c(broker,on,pdi,flag,&bl) → 派发事件 ValidateChargeFinish（0x1658178，0x23661d4）。
3. 只填 bl 不够/无效：V913 响应回调里 flag = lambda[+0x10]；正常 V912 成功路径调 0x4ce39e0(..., w4=0) → V913 请求带 w4=0 → 0x4ce7b5c 里 bl 处理分支被 tbz w22,#0,#0x4ce8068 跳过（bl 根本不读）。只有超时/补单路径 0x4ce9a18 调 0x4ce39e0(..., w4=1) 时才读 bl（且也不是直接加钻，见 §5/§7）。
4. 真正到账靠 V912 的 pdi + s=1：native 用 pdi 查商品奖励配置；钻石 SKU 走 gem 分支 AddGems。当前 stub 的 {"i":"V912","r":0,"d":{}} 不发奖（s 缺省/0，handler 直接 return；且无 pdi）。V912 桩必须返回 S2C_Payment_ValidateResult（含 pdi=com.popcap.ios.chs.PVZ2.diamondsXXX、s=1、on），而不是 SyncPaymentResult。
5. V845 也要桩：NetworkCreatePaymentInfo {oi(string)}；否则走不到支付 UI/BaseProxy。V845 请求 {"pdi": payCode, ["oi":"0"]}（pdi = Lua PurchaseBrokerRequestPayment(payCode) 的 payCode）。
6. V913 响应可最小桩（on/pdi/oi/ntc/bl 全部可宽松/空），不影响已发生的 AddGems；但不回包时会有重试/报错、ValidateChargeFinish 不触发、Lua 界面不刷新。V914 只在 V845 错误码 0x12997 时补发，与成功发钻无关。
7. 兜底（若 V912 桩改对仍不到账）：优先 Lua/存档（ProfileUtils.Profile():AddGems(N,true) / saveedit）；native 最小 patch 可在 V912 handler 0x4ceca14 前或 0x31be9e8（V913 成功固定调用点）注入 AddGems，方案见 §9。

## 1. Java → native 侧核对（第二阶段复核）

### 1.1 BaseProxy / CallbackManager / TWPurchase
- TwOfflineSDKImpl$8.smali:134：payWay.getOperators()==OPERATOR_THIRD → TwOfflineSDKImpl.channelPay(payWay, orderNumber, activity)；BaseProxy.smali:252 覆盖：channelPay 里 const/16 p3, 0x270f（:260）、"支付成功"、onPayCallBack(9999,"支付成功", orderNumber, orderNumber, realPrice)（:265）。
- ReturnCode.smali：PAY_MSG_SUCCESS=0x270f（9999）、PAY_MSG_FAILURE=0x3e8（1000）、PAY_MSG_CANCEL=0x7d0（2000）、PAY_MSG_CONSUME=0x22b8。
- TWPurchase$4$1.onResponse（smali）：code==1000→cond_2→FirePaymentComplete(...,1,...)（:156-158）；code==2000→cond_1→2（:138-140）；code==9999→cond_0→0（:120-122）；其它→1（:102-104）。orderId/payType 非空，native 安全。
- 结论：Java 侧无需再改；orderId=BaseProxy 传入的 orderNumber（原始业务订单号）。

### 1.2 TWPurchase JNI 表 & FirePaymentComplete（保留 V1 结论）
- JNI 表 0x624ac90：FirePaymentComplete (JILjava/lang/String;Ljava/lang/String;)V → 0x4cff128（另 FireValidationPaymentComplete→0x4cff6a8、Native_ExitGame→0x4cffcb8、Native_SDKInitStart→0x4cffcec、Native_SDKInitEnd→0x4cffdc0、Native_SDKLoginStart→0x4cfffc4、Native_SDKLoginEnd→0x4d001bc、Native_SDKQueryOrder→0x4d00430 等）。
- 0x4cff128：打 PaymentHook( %d )、PayOrderId: %s, PayTypeId: %s；写全局 PaymentResultInfo：[[0x63d1230]+0x3db8/+0x3dd0(orderId)/+0x3de8(payType)/+0x3e00]；按 code 跳表：0=成功（delegate 入队 0x5af6a8c，主线程 [adapter.vtable+0x98]）；1/2/3=失败/取消（[+0xa0]，int 0/1/2）。
- 成功转发：TWPurchaseAdapter vtable 0x624ab08（+0x98=0x5b2c47c）→ monitor([adapter+8]) → PurchaseBroker([monitor+8]) vtable 0x6249688：+0x10=0x4ceae1c(成功)、+0x08=0x4ceb09c(失败)。PurchaseBroker 对象在 *[0x63ea078]+0x28（单例 ctor 0x43fb95c，0x250B；0x4ce9f40 即 broker 上的 createPayment）。

## 2. V845 = createPayment（下单；阶段新增）

- 入口：Lua 全局 PurchaseBrokerRequestPayment(payCode)（绑定字符串 0x170bcb9，注册于 0x57922b0，Lua C 函数 0x5855efc）→ 0x34bff24 → 0x4ce9f40(broker, &payCode, w2=0)（FDE 0x4ce9f40..0x4cea648，函数体从 0x4ce9f44 开始；broker = *[0x63ea078]+0x28）。payCode 即商店 Lua 里的 SKU，如 com.popcap.ios.chs.PVZ2.diamonds3000（ANNIVERSARY.LUA:39-41）、com.popcap.ios.chs.PVZ2.MonthlyCard50（MONTHLYCARD.LUA:211）等。
- 请求 V845（0x4ce6950，0x4ce9f44 在 0x4cea4ac 调）：
  - pdi = MagentoProductProps+0x10 = payCode（Lua 绑定原样传入，没有 TW_RequestPay(...) 包装）。
  - 若商品类型串（props+0x98，与 "monthlycard"/"rechargeBundle"/"artifact_present" 比较）为 monthlycard → 追加 "oi":"0"；rechargeBundle/artifact_present → 追加 "oi": to_string(w2)（Lua 绑定传 w2=0 → "0"）；其他 SKU 只有 pdi。
  - 发送 0x56dc24c(mgr=*[0x63ec000+0xa08], name="V845", params, x3=字符串响应回调, x4=int 错误回调, 1,1, "[NET_CONNECTING]", 0)，30s 超时（0x4ce6cfc..0x4ce6d70）。
  - 回调：x3 = createPayment::$_0（vtable 0x6249760，operator()=0x4cec4b8，签名 void(string const&)）= 响应字符串处理；x4 = createPayment::$_1（vtable 0x62497e0，operator()=0x4cec704，void(int)）= 错误码处理。
- 响应类型 NetworkCreatePaymentInfo：descriptor 0x5dafe28（name 0x5dafeb8），注册 0x2416c38 区、反序列化 0x2416d9c；只有一个字段 oi（string，+0x18）。
- 成功路径：0x4cec4b8 解析成功 → 0x4cea70c(broker, capturedProductProps, &parsed+0x18/*oi*/)。0x4cea70c 做支付 UI/状态准备：broker+0x98=1、broker+0xc0 = oi、broker+0xa8 = props+0x10(pdi)、broker+0xa0=3（等用户支付），并弹出支付界面（0x4ed9424/0x44687cc 等）。解析失败时若 broker+0xd8 pending 与捕获串相等则清 pending，无其他动作。
- 错误路径：0x4cec704（int 错误码，读 [x1]）先清 pending、用模板名 "V845" 做一次事件派发（0x237b0f0），然后：若错误码 == 0x12997 → 调 0x4ce78f0（V914 requestLostPayment）；否则打 "Network error message: %d"（0x230e2c4）返回。
- 桩：V845 响应只需 {"i":"V845","r":0,"d":{"oi":"1"}}（可任意非空串/空串；之后 V913 的 on 取自 V912 响应，不取这里）。

## 3. V912 = validatePayment（发奖核心；阶段修正）

### 3.1 触发与请求
- 0x4ceae1c（onPaymentSuccess，PurchaseBroker.vtable+0x10）：检查 broker+0x118(PlayerInfo*)非空；broker+0xa0=5；复制全局 PaymentResultInfo 4 串；broker+0x178 = now+60s（FDE 校验用）、broker+0x17c = FLT_MAX；把该笔支付插入 pending 列表 broker+0x188（0x23d3494/0x2493a58）；然后 0x4ceaf30: mov x0,x20; mov x2,x21(&orderId 第2串 +0x3dd0); bl 0x4ce6f44 → V912。
- 0x4ce6f44：broker+0x180=1（in-flight）、broker+0x17c=now+5s；map {"r": orderId}（key "r" 构造于 0x4ce6fc4，value 于 0x4ce7068）；模板 offset 0x16e0 = "V912"；0x56dc24c(..., x3=validatePayment::$_0 字符串回调 @0x6249860, x4=空 std::function, ...)（0x4ce70b4..0x4ce7110）。V912 没有 int 错误回调（x4 为空）。
- 请求明文：{"r":"<orderId>"}（orderId = FirePaymentComplete 的 orderId = Java orderNumber）。
- 超时/重试：0x4cea984（broker update，状态 +0xa0）：state==5 时：
  - 若 +0x180==0 且 now > +0x17c（5s 无回包）→ 重新拷 PaymentResultInfo 调 0x4ce6f44 重发 V912（0x4ceaaf8）；
  - 若 now > +0x178（60s 仍失败/未成功结算）→ 跳到 0x4cea80 调 0x4ce9a18：遍历 pending 列表，对每笔调 0x4ce39e0(broker, on, pdi, ol, w4=1)（0x4ce9d7c）。
  - V912 成功后 0x4cec9b4 清 +0x180=0；0x4ce39e0 在 0x4ce56a4 置 broker+0xa0=0，退出重试循环。

### 3.2 响应类型与处理（V1 修正：不是 SyncPaymentResult）
- 回调 validatePayment::$_0：vtable 0x6249860（target()=0x4cecb10 比对 validatePayment::$_0 类型名；vtable slot +0x30 = 0x4cec9b4 才是 operator()；V1 曾误把 0x4cecc70 当 V912 回调）。
- 0x4cec9b4 逻辑：
  1. broker+0x180=0；
  2. 0x2406394 构造 S2C_Payment_ValidateResult 默认对象（字符串字段置空、+0x30=-1、+0x50 空 vector）；0x23d74b0 解析 d；类型名 S2C_Payment_ValidateResult（注册 0x240615c/0x2406248，字段序列化 0x2406600）。
  3. 解析失败 → 直接返回（无 UI/日志；等待重试）。
  4. ldr w1,[sp+0x30]（s）；仅当 s==1：以 x2=&on(+0x38)、x3=&pdi(+0x18)、x4=&ol(+0x50)、w1=s 调 0x4ce9730(broker, s, &on, &pdi, &ol)；否则直接返回（state 仍=5，重试/超时逻辑继续）。
- 字段表（key 精确取自序列化器 0x2406600 的短串构造）：
  | key | 类型 | 偏移 | 说明 |
  |---|---|---|---|
  | pdi | string | +0x18 | 商品/SKU，发奖路由的关键（必须与 V845 的 payCode 一致） |
  | s | int | +0x30 | 必须为 1 才进入发奖+发 V913 |
  | on | string | +0x38 | 订单号；用于 V913 的 "on" 与 UI/日志 |
  | ol | vector<PaymentBundleInfo> | +0x50 | 元素 {i:int@0, q:int@4}，size 8（序列化 0x240649c）；静态审计未发现被读取，可给 [] |
- 解析失败/s!=1 的后果：不发奖、不发 V913；5s 后重发 V912，60s 后进入 pending 列表补单路径（flag=1）。

### 3.3 发奖链（0x4ce9730 → 0x4ce39e0 → 0x256d048 → 0x256e178 → AddGems）
- 0x4ce9730：把 "8"、on、pdi 组装成记录（sp+0x50）→ 调 0x34b79c0(singleton 0x63ea068, &rec)（上报/记录，同 §5）→ 调 0x4ce39e0(broker, &on, &pdi, &ol, 0)（0x4ce988c）。
- 0x4ce39e0(broker, x1=on, x2=pdi, x3=ol, w4=flag) 主流程（FDE 0x4ce39e0..0x4ce610c）：
  1. 若 pdi=="zengarden_bundle" → 把 pdi 写入 broker+0xd8 pending（只有这个 SKU 会设 pending）；
  2. PlayerInfo* = broker+0x118，为空则 0x43fcfa0(*(uint64_t*)0x63ea078)；
  3. 0x257e4c8(PlayerInfo)；0x256d048(PlayerInfo, pdi, ol)（发商品奖励，见下）；0x25536a0(PlayerInfo, pdi)；
  4. 查商品配置（singleton 0x63ea050，map/vector 遍历）→ 针对特定 SKU 的硬编码奖励（如 Richman/Lottery 等，调 0x257c720 = 通用 AddItem(PlayerInfo*, itemId, count, 0,1,0)；例如 itemId=0xfad 等）；
  5. 0x4ce56a4: broker+0xa0=0；组装 V913 参数；0x4ce5724: bl 0x4ce72ac（发 V913，flag = [sp+0xc] = 0）。
- 0x256d048(PlayerInfo*, pdi, ol)（发奖分发，FDE 0x256d048..0x256d7ec）：
  - 0x256d7ec(pdi) 谓词：识别钻石 SKU：com.popcap.ios.chs.PVZ2.diamonds* 家族（含 diamonds1500/3000/6000/7500，以及短 SKU diamonds3/4/5/6 等；具体常量见 0x256d7ec..0x256da6c）；命中返回 1。
  - 命中 → 0x256da70(pdi) 把 SKU 映射到商店配置键（如 "iOS PvZ2 Store Extra" / "iOS PvZ2 Store"，见 0x256db14/0x256dbb4 等）；然后遍历配置项，对每项调 0x256e178(PlayerInfo, key, ol)，最后再以映射键调一次。
  - 未命中 → 遍历 singleton 0x63ea050 里的商品配置表，对匹配项/全部项调用 0x256e178。
  - ol 被原样传到 0x256e178 的 x2，但在该函数的发奖路径中未被读取（x2 存到 x21 后直到 0x256e8b0 被复用都无读操作；数量取自道具配置 [itemCfg+0xe0]）。即：是否发钻/发多少由 pdi 对应的商品配置决定，不依赖 ol。
  - 0x256e178(PlayerInfo*, itemKey, ol)（FDE 0x256e178..0x257082c）：解析 item 配置 → 按 item 类型名字符串派发："coin"→0x2550028(PlayerInfo,w1=amount)；"sun"→监听回调；"gem"（0x256e94c 分支）→ 读 w21=[itemCfg+0xe0]（数量）→ 0x256f280: bl 0x2554954 AddGems（x0=PlayerInfo(x20), w1=w21, w2=1, x3=sp+0x310 ret）；随后 0x256f294..0x256f2f8 派发事件 unlockPurchasedItem_gem（串 0x178056a，0x23661d4，param=pdi/item 标识）；另有监听回调 cb(w1=amount,w2=count)；"plant"→0x2570a6c；"gag..."→0x256e9e8 等。
  - AddGems 成功后还会更新 PlayerInfo+0x1600、派发若干事件/统计（0x256ee04..）。
- 结论：V912 桩里返回正确 pdi + s=1 即会自动加钻（数量由 native 商品配置决定）；ol 可选，不必依赖 bl/item 3008。

## 4. V913 = syncPayment（同步/通知；阶段修正）

### 4.1 请求
- 由 0x4ce5724 在 0x4ce39e0 末尾调用：0x4ce72ac(broker, x1=pdi, x2=on, x3=productTypeStr, w4=flag)（0x4ce72ac..0x4ce78f0）。
- 请求 map：key "on"（0x4ce7414 构造 "on"）值 = x2 = on（V912 响应里的 on）；key "oi"（0x4ce74d0）值 = x29-0x88：若 x3（商品类型串，来自商品配置）等于 monthlycard/rechargeBundle/artifact_present → to_string([broker+0x184])（broker+0x184 只在 ctor 清 0，实际值 "0"）；否则空串。x1=pdi 只被两个回调捕获，不进 payload。
- 发送：0x56dc24c(..., offset 0x16f8 = "V913", params, x3=syncPayment::$_0(字符串响应), x4=syncPayment::$_1(int 错误), ...)（0x4ce75d8..0x4ce7690）。
- 明文：{"on":"<on>","oi":"0"}（普通商品 oi 为 "" 或 "0"）。
- 回调：x3 = syncPayment::$_0（vtable 0x62498e0，operator() = 0x4cecc6c，void(string const&)）= 响应处理；x4 = syncPayment::$_1（vtable 0x6249960，operator() = 0x4ced294，void(int)）= 错误处理（清 pending、可能日志/事件；不参与发奖）。

### 4.2 响应类型：S2C_Payment_SyncPaymentResult
- descriptor [0x63d1d80] → 0x5dae790；注册 0x2407a78；序列化 0x2407b68；字段（精确 key）：
  | key | 类型 | 偏移 | 说明 |
  |---|---|---|---|
  | on | string | +0x18 | 订单号 |
  | pdi | string | +0x30 | 商品/SKU（仅与 broker+0xd8 pending 比较；不清空也不阻断） |
  | oi | int | +0x48 | ≥1 时触发监听回调 cb(oi) |
  | ntc | int | +0x4c | 触发另一组监听回调 cb(ntc) |
  | bl | vector<S2C_BonusInfo> | +0x50 | bonus 列表；元素 {i:int@0, q:int@4, Probability:int@8}，size 0xc，序列化 0x23d39f0 |
- 校验逻辑（Q1 结论）：0x4cecc6c 只做反序列化；对 on/pdi 无正确性校验（pdi 仅与 pending 比较）；oi/ntc 仅做事件监听回调；bl 原样拷贝传给 0x4ce7b5c；解析失败仅“若 pending == lambda 捕获串(pdi) 则清 pending”，然后返回，不报错、不派发 ValidateChargeFinish。成功解析后总是调用 0x4ce7b5c 并派发事件 ValidateChargeFinish（参数 = pdi，0x23661d4）。
- 正常 V912 成功路径中 flag=0（见 §3.1 步骤 5、§5），bl 不参与任何发奖；只填 bl 不够。

## 5. 0x4ce7b5c（bl 消费）与事件（Q2 详细）

0x4ce7b5c(broker, x1=&on, x2=&pdi, w3=flag, x4=&bl)（FDE 0x4ce7b5c..0x4ce93fc）：
1. 若 broker+0xd8 pending == pdi → 清 pending（只有 zengarden_bundle 会设置 pending）；
2. 若 pdi=="zengarden_bundle" → 调 singleton 0x63f3480（0x3018794 ctor / 0x301f8a8）；
3. 0x4ce6724(broker, pdi) 构建结构体，0x5b2beb4([broker+0x30], &struct+0x18, on) 通知 monitor（UI/状态）；
4. tbz w22,#0,#0x4ce8068：flag==0 时跳过整个 bl 处理段；
5. flag==1 时（仅 0x4ce9a18 补单路径传入）：
   - 构造记录 {"8", on, pdi, "i,q;i,q;..."}：遍历 bl（步长 0xc，仅读元素 +0/+4，格式 to_string(i) + "," + to_string(q) + ";"，0x4ce7ef0 循环；Probability 完全未读）；
   - 0x34b79c0(singleton 0x63ea068, &rec)：把 4 个字符串拷成 vector，连同 key 0x2af4（0x56cee2c/0x56d051c 构造）调 0x349fd7c（singleton 0x63ea068，ctor 0x349ea48；偏记录/上报服务，非发奖）；
   - 0x4ce93fc(pdi)：0x38ea538(pdi 查配置)→0x38e8468/0x58a0d9c/0x4cd6e6c → 0x246271c(singleton 0x6448cb8) → 0x4468458 绑回调 0x23968d0（UI/通知/奖励展示相关，不直接 AddGems）；
   - 特殊 SKU 分支：pdi 含 "DangerRoomSpecialOfferExtra"（0x4ce811c 子串搜索）或特定 com.popcap.ios.chs.PVZ2.DeluxeChest... 等前缀时，走 0x5339958 / 0x335fadc+0x3360098（把 bl 拷成 vector 调 0x3368578 分发监听回调 cb(w1=int, &bl)）/ 0x24b14ec / 0x233f26c（事件派发）等；
6. 与 flag 无关的公共尾段（0x4ce8068 起）：
   - 0x31be9e8()：构造 8B 载荷（event id）→ 0x2309dbc/0x230ab74/0x233f26c 派发事件（固定事件，非发奖）；
   - 依次调用 singleton：0x513104c(0x5130e7c)、0x513884c(0x5138708)、0x5326dc4(0x5326198)、0x5330208(0x532fde0)（刷新/检查管理器）；
   - 若 pdi 含 DangerRoomSpecialOfferExtra → 走 0x4ce8224 分支（0x5339958 + 0x335fadc/0x3360098/0x24b14ec/0x233f26c）；否则返回。
- 结论（Q2）：正常路径（flag=0）bl 完全不被消费；flag=1 时也只是拼串、上报记录、UI/事件/特殊 SKU 监听分发，没有 AddGems/AddItem 调用。真正发钻入口是 V912 成功路径 0x256e178 gem 分支（0x256f280 AddGems）。不是 item 3008；item 3008→AddGems 是另一套通用奖励器 0x31beaa0（0x31beec4），与本题链路无关。S2C_BonusInfo 的 i/q 在 flag=1 时用于拼串，Probability 未读（可填 0/100 均无影响）。

## 6. V914（requestLostPayment；Q3 附）

- 入口 0x4ce78f0（FDE 0x4ce78f0..0x4ce7b5c）：若 broker+0xf0 已置位则返回；置 broker+0xf0=1；用模板 offset 0x1710 = "V914"；请求 params 为空 map（x29-0x88 初始化为空，无字段）；x3 = requestLostPayment::$_0（vtable 0x62499e0，operator()=0x4ced59c，字符串响应）；x4 = requestLostPayment::$_1（vtable 0x6249a60，operator()=0x4ced760，int 错误）。
- 响应类型：[0x63d1d78]→0x5dae6f0，name S2C_Payment_LostPurchaseOrder（0x5dae780）；0x4ced59c 解析成功后调 0x4ce9cc8(broker, &parsed+0x18)（补单/提示流程）；解析失败清 broker+0xf0 / 通知。
- 触发点：V845 的 int 错误回调 0x4cec704 中错误码 == 0x12997 → 0x4cec7f0: bl 0x4ce78f0；另有 0x30708a8、0x4712a00 两处直接调用（其他业务场景）。V914 与成功发钻无关，只有支付下单失败特殊码才走。

## 7. V303/V206、ValidateChargeFinish、钻石覆盖风险（Q3）

- V912 成功 → 0x4ce39e0 里已发钻；V912 本身不直接发 V303/V206。
- V913 响应成功 → 0x4ce7b5c → ValidateChargeFinish（0x1658178，0x23661d4，param=pdi）。Lua 订阅者：MONTHLYCARD.LUA:70、ANNIVERSARY.LUA:63 → QueryInfo()（会发查询类请求，可能包含 profile/活动查询；若你的桩对后续 V 请求返回旧数据，可能覆盖/回滚刚加的钻或刷新 UI 异常，需保证 profile 查询能反映新余额）。
- gem 分支 AddGems 还会派发 unlockPurchasedItem_gem（param=pdi）→ ANNIVERSARY.LUA:75 等记录购买标记；这是本地即时发奖完成的标志之一。
- S2C_Payment_SyncPaymentResult 没有 gem/余额字段，V913 响应本身不会覆盖钻石；V303/V205/V206 等 profile 同步若在你环境里会运行，请确保服务端/存档返回的是“发奖后的余额”。AddGems 写 PlayerInfo+0x338（免费/总钻，加密）及 +0x350（仅 w2=0 时）；0x256f280 传 w2=1 → 不加 +0x350（RechargeGems）。若月卡等依赖 RechargeGems，请注意。
- 另有事件路径：V913 成功会触发 0x31be9e8 及 4 个管理器刷新、Lua ValidateChargeFinish 查询；这些是界面/状态刷新，不会撤销已加的钻。

## 8. 可执行桩数据（给 lead 的 V912 实测；含 V845/V913）

### 8.1 用 OfflineHttpStub 的 override 文件（推荐，零改代码）
- 机制：tools/helper_java/com/popcap/pvz2cthddev/OfflineHttpStub.java:24/50 → 读 /storage/emulated/0/Android/data/com.popcap.pvz2cthdbk/files/stub_override/<REQ>.txt，内容为内层明文 JSON（或 RAW:<外层完整body>）；helper 自动用 SALT+req 派生 key 做 AES 加密并包外层 {"i":"<req>","r":0,"e":"..."}（:131-154）。
- 需要放 3 个文件（按顺序）：
  1. V845.txt
     {"i":"V845","r":0,"d":{"oi":"1"}}
     oi 只需存在/可空；如不希望 V845 弹支付界面，可另想办法（正常测试就让它弹，然后在界面点支付触发 BaseProxy；或直接以已有方式触发 FirePaymentComplete）。
  2. V912.txt（核心）
     {"i":"V912","r":0,"d":{"pdi":"com.popcap.ios.chs.PVZ2.diamonds3000","s":1,"on":"<orderNumber>","ol":[]}}
     - pdi 必须等于客户端 V845 请求里的 pdi（= Lua PurchaseBrokerRequestPayment(payCode) 的 payCode；可从 V845 请求解密/logcat 取；如点商店“3000 钻”则通常是 com.popcap.ios.chs.PVZ2.diamonds3000，其它档位见 0x256d7ec/0x256da70 常量：...diamonds3/4/5/6、...diamonds1500、...diamonds3000、...diamonds6000、...diamonds7500 等）。
     - s 必须是数字 1（不是字符串）。
     - on = 订单号（FirePaymentComplete 的 orderId = Java orderNumber；也是 V912 请求里的 r；拿不到时可直接回填 V912 请求的 r；不要空，否则 V913/UI 参数为空但不会崩）。
     - ol 可 []，也可填 [{"i":3008,"q":3000}]（静态看未被发奖路径读取，填了无害；若想验证是否参与可做对比测试）。
     - 可用上述 V912 桩 JSON 替换 V1 中的 SyncPaymentResult 版本；不要在 V912 响应里放 bl/oi/ntc（那些属于 V913）。
  3. V913.txt
     {"i":"V913","r":0,"d":{"on":"<orderNumber>","pdi":"com.popcap.ios.chs.PVZ2.diamonds3000","oi":0,"ntc":0,"bl":[]}}
     - 字段均可宽松；on 与 V912 的 on 一致、pdi 与 V912 的 pdi 一致即可；oi/ntc 可 0（监听回调不触发）；bl 可空（正常 flag=0 不读）。如想验证事件/特殊 SKU，可在 bl 里放 [{"i":3008,"q":N,"Probability":100}]（仅 flag=1 路径/特殊分支可能用到）。
- （可选）V914.txt：{"i":"V914","r":0,"d":{}}；成功路径不应触发 V914，可不放。

### 8.2 判别/验收日志
- 触发支付后应看到：PaymentHook( 0 )、PayOrderId: <orderNumber>, PayTypeId: unknown；随后 logcat 有 V912 请求/响应；成功后 Lua/界面出现奖励提示，钻石数增加（GAMECOMMON.LUA SmartSetGems / GetNumGems 可见）。
- 如果 V912 后 5s 重复发 V912，说明 s 不是 1 / JSON 解析失败；60s 后走 pending 列表补单（0x4ce9a18，发 V913 flag=1，此时 bl 才会被处理但仍不直接发钻）。
- 如果 V912 成功但钻没加：检查 pdi 是否与 V845 一致且属于 native 能识别的 SKU；可对照 0x256d7ec 的判定；或走 §9 兜底。

## 9. 兜底方案（Q4）

### 9.1 首选（不改 native）：Lua / 存档
- Lua：ProfileUtils.Profile():AddGems(delta, true)（wrapper 0x5811dd4 → native 0x2554954），或 GAMECOMMON.LUA SmartSetGems（Lua 849/886 行，内部 SetGems/AddGems）。
- 存档：saveedit 的 tools/ppdat_edit.py 改 g（钻石，g<<13 INT32，上限 262143；可参考 work/research/saveedit.md）。适合先验证“加钻→界面/存档”链路。

### 9.2 native 侧最小 patch（若 V912 桩不可行/被配置挡住）
- 货币方法（x0=PlayerInfo*）：
  - AddGems = 0x2554954：(x0=PlayerInfo*, w1=delta(int>0), w2=bool, x3=ret*)。逻辑：[+0x338] 用 key [+0x33c] 解密 → 加 w1 → 重加密；w2==0 时同步加 [+0x350](RechargeGems)；w2=1 时跳过；随后调 0x254d280（通知/记录）、0x254cec0（→0x50eafc8/0x37037c4，存档/事件派发）、0x44001f8、0x2483440、0x453d914、singleton 0x63ea068→0x34a1d7c、指标 0x25aeaac 等。具备存档/通知副作用（仍建议重启复核）。
  - SetGems = 0x2553adc、GetNumGems = 0x2553aa4、GetRechargeGems = 0x2553ad4。
  - PlayerInfo*：[broker+0x118]（createPayment/onPaymentSuccess 后必非空；也是 0x4ceae1c 的入口检查）或 0x43fcfa0(*(uint64_t*)0x63ea078)（LazySingleton 0x63ea078 的 0x250B 单例，0x43fb95c 创建）。
- 推荐注入点 A：V912 响应 handler 的 0x4ceca14（bl 0x4ce9730）——此处仅当 V912 解析成功且 s==1 才执行；x19=broker、x0=broker、w1=s、x2=&on、x3=&pdi、x4=&ol。把该 BL 改成跳板/在 Frida 里 hook 后先 AddGems 再原调用即可。示意（必须保存/恢复 x0–x4 与 x1，因为 AddGems 会破坏调用者寄存器；x19 为 callee-saved 可保留）：
    ; 进入时：x0=broker, w1=s, x2=&on, x3=&pdi, x4=&ol
    sub  sp, sp, #0x50
    stp  x0, x1, [sp, #0x00]      ; broker, s
    stp  x2, x3, [sp, #0x10]
    str  x4, [sp, #0x20]
    ldr  x0, [x19, #0x118]        ; PlayerInfo*
    cbz  x0, restore
    mov  w1, #<N>                 ; 兜底钻数（如 3000）
    mov  w2, #1                   ; 1=不计入 RechargeGems(+0x350)
    add  x3, sp, #0x40            ; ret buffer（清 16B）
    stp  xzr, xzr, [sp, #0x40]
    bl   0x2554954                ; AddGems
    restore:
    ldp  x0, x1, [sp, #0x00]
    ldp  x2, x3, [sp, #0x10]
    ldr  x4, [sp, #0x20]
    add  sp, sp, #0x50
    bl   0x4ce9730                ; 原调用
    ; 返回地址 = 0x4ceca18
  - 跳板注意：0x4ceca14 处 4 字节 BL 可改 b cave（cave 需在 base±128MB 内；可用 libSrc 内空白 padding 或 helper mmap 近址），或 Frida 直接在 0x4ceca14/进入前 hook 用 NativeFunction(0x2554954) 调用（注意保存/恢复寄存器或只在 onEnter 里用 Frida 的 args/context 方式）；不要覆盖后续 0x4ceca18 的清理代码。
  - 若不想碰 V912 路径：注入点 B：0x31be9e8——每次 V913 成功在 0x4ce8088 无条件调用它；可把它整体替换成“AddGems + 原事件代码”（需 V913 桩）；或 Frida hook 0x31be9e8 在 onEnter 调用 AddGems。
- 持久化：AddGems 尾部会走 0x254cec0（→0x50eafc8→0x37037c4）及 0x44001f8/0x2483440/0x453d914，并有 0x254d280 通知，属于会触发保存/事件链的路径；建议测试后重启/重新登录验证钻石仍保留（若存档未写盘，用 Lua 触发保存或 saveedit 兜底）。
- 风险提示：直接 native patch 需处理代码洞/跳转与寄存器恢复；不如先试 §8 协议桩。若 V912 回包正确，native 本来就会自动 AddGems，无需 patch。

## 10. 修正记录（对 V1 报告）

1. V1 “V912 响应 = S2C_Payment_SyncPaymentResult、回调 0x4cecc70” 错：真实为 V912 → S2C_Payment_ValidateResult，回调 0x4cec9b4（validatePayment::$_0，vtable 0x6249860）；S2C_Payment_SyncPaymentResult 属于 V913，回调 0x4cecc6c（syncPayment::$_0，vtable 0x62498e0）。
2. V1 “0x4ced294/V913 由 V912 回调再发” 错：V913 由 0x4ce72ac 在 0x4ce39e0（V912 成功分支）里经 0x4ce5724 发出；0x4ced294 是 V913 的 int 错误回调。
3. V1 “V912 回调 0x4cecc70 先调 0x4ce7b5c 再发 ValidateChargeFinish” 错：0x4ce7b5c 和 ValidateChargeFinish 都在 V913 响应 handler 0x4cecc6c 内；V912 成功只做 0x4ce9730→0x4ce39e0 发奖并调 V913。
4. V1 “bl 消费→奖励” 错/修正：正常 V912→V913 路径 flag=0，bl 完全不读；flag=1 只在 60s 超时/pending 补单 0x4ce9a18 路径出现，且 bl 仅拼串/上报/UI/特殊 SKU 转发，不直接发奖。真正的钻石发放：0x4ce39e0→0x256d048→0x256e178 的 "gem" 分支 0x256f280→AddGems，由 V912 的 pdi + s=1 驱动。
5. V1 “V845 错误回调 0x4cea70c” 误：0x4cea70c 是 V845 响应成功 → 支付界面；V845 响应处理是 0x4cec4b8，int 错误处理是 0x4cec704（错误码 0x12997→V914）。
6. V1 “pdi 先试 TW_RequestPay(payCode)/数字产品 ID” 更新：V845 请求里 pdi 就是 Lua PurchaseBrokerRequestPayment(payCode) 的 payCode（如 com.popcap.ios.chs.PVZ2.diamonds3000）；V912 响应 pdi 应原样回显同一 SKU。

## 11. 关键地址速查（第二阶段更新版）
| 项 | 地址 |
|---|---|
| ReturnCode.PAY_MSG_SUCCESS / BaseProxy channelPay | 0x270f=9999；BaseProxy.smali:242/247/260/265；TWPurchase$4$1.smali:87/120/122 |
| FirePaymentComplete JNI fn / 绑定表 | 0x4cff128 / 0x624ac90 |
| PaymentResultInfo 全局 | [[0x63d1230]+0x3db8/+0x3dd0(orderId)/+0x3de8(payType)/+0x3e00] |
| PurchaseBroker vtable / onPaymentSuccess / 失败 | 0x6249688 / 0x4ceae1c / 0x4ceb09c |
| Lua PurchaseBrokerRequestPayment 绑定 | 0x5855efc → 0x34bff24 → 0x4ce9f40 |
| createPayment（V845） / V845 响应回调 / 错误回调 / 成功续接 | 0x4ce9f40(0x4ce9f44) / createPayment::$_0 0x4cec4b8(vtable 0x6249760) / createPayment::$_1 0x4cec704(vtable 0x62497e0) / 0x4cea70c |
| V845 响应类型 | NetworkCreatePaymentInfo（descriptor 0x5dafe28，字段 oi@+0x18，反序列化 0x2416d9c） |
| validatePayment（发 V912） / 响应回调 | 0x4ce6f44 / validatePayment::$_0 0x4cec9b4（vtable 0x6249860） |
| V912 响应类型 / 序列化 / 构造 | S2C_Payment_ValidateResult；0x2406600；0x2406394（字段 pdi@0x18,s@0x30,on@0x38,ol@0x50；PaymentBundleInfo{i,q} 序列化 0x240649c） |
| V912 成功处理 / 发奖入口 | 0x4ce9730 / 0x4ce39e0（w4=0） |
| 钻石 SKU 判定 / SKU→store 映射 | 0x256d7ec / 0x256da70（调用点在 0x256d048） |
| 商品奖励分发 / gem→AddGems / 事件 | 0x256d048 → 0x256e178；gem 分支 AddGems 调用点 0x256f280；事件 unlockPurchasedItem_gem（0x178056a）在 0x256f294+ |
| syncPayment（发 V913） / 调用点 | 0x4ce72ac / 0x4ce5724（在 0x4ce39e0 内） |
| V913 响应回调 / 错误回调 | syncPayment::$_0 0x4cecc6c（vtable 0x62498e0） / syncPayment::$_1 0x4ced294（vtable 0x6249960） |
| V913 响应类型 | S2C_Payment_SyncPaymentResult（[0x63d1d80]→0x5dae790；序列化 0x2407b68；on@0x18,pdi@0x30,oi@0x48,ntc@0x4c,bl@0x50） |
| S2C_BonusInfo | i@0,q@4,Probability@8；size 0xc；序列化 0x23d39f0 |
| ValidateChargeFinish 事件 | 0x1658178，0x23661d4（参数 pdi；由 0x4cecc6c 派发） |
| requestLostPayment（V914） / 响应回调 / 错误回调 | 0x4ce78f0 / 0x4ced59c（S2C_Payment_LostPurchaseOrder，[0x63d1d78]→0x5dae6f0，调 0x4ce9cc8）/ 0x4ced760 |
| V912 重试/状态机 / pending 补单 | 0x4cea984（state5，+0x178/+0x17c/+0x180）/ 0x4ce9a18（flag=1 调 0x4ce39e0，0x4ce9d7c） |
| PlayerInfo AddGems / SetGems / GetNumGems / GetRechargeGems | 0x2554954 / 0x2553adc / 0x2553aa4 / 0x2553ad4（PlayerInfo* = [broker+0x118] 或 0x43fcfa0(*[0x63ea078])） |
| AddGems 内部：gems 字段/存档/通知 | +0x338/key+0x33c；+0x350(Recharge)；0x254d280；0x254cec0→0x50eafc8→0x37037c4；0x44001f8/0x2483440/0x453d914；0x63ea068→0x34a1d7c |
| 通用奖励器（item 3008→AddGems，另一套） | 0x31beaa0（0x31beec4 调 0x2554954），caller 0x2329054 |
| Lua 全局 AddGems/SetGems/GetNumGems wrapper | 0x5811dd4 / 0x58115a0 / 0x5811a0c |

## 12. 复现/复核命令（tools/research_pay/）
- annotate_func.py <start> <end>：带 STR/调用目标的区间反汇编；callers.py <addr>：BL 调用者；batch_xref.py <str_addr>：字符串引用；resolve_data.py <addr>：读取带重定位的数据/vtable；dump_vtables.py / scan_lambda_refs.py / trace_ops.py：lambda vtable 归属；extract_fields.py / map_lambdas.py：字段名/lambda 映射；list_fdes.py：FDE 函数边界。
- 关键复核：
  - python tools/research_pay/annotate_func.py 0x4cff128 0x4cff6a8  （FirePaymentComplete）
  - python tools/research_pay/annotate_func.py 0x4ceae1c 0x4ceb098  （onPaymentSuccess → V912）
  - python tools/research_pay/annotate_func.py 0x4cec9b4 0x4cecb10  （V912 响应 handler）
  - python tools/research_pay/annotate_func.py 0x4cecc6c 0x4ced14c  （V913 响应 handler）
  - python tools/research_pay/annotate_func.py 0x4ce39e0 0x4ce610c  （发奖主流程，含 V913 调用 0x4ce5724）
  - python tools/research_pay/annotate_func.py 0x256d048 0x256d7ec  /  0x256e178 0x257082c  （商品奖励→gem→AddGems）
  - python tools/research_pay/annotate_func.py 0x2406600 0x2406900  /  0x2407b68 0x2407ea0  （V912/V913 字段名）
- 缓存/生成文件：_grant.txt、_synch.txt、_syncresp.txt、_v912.txt、_validsync.txt、_bundle.txt、_itembundle.txt、_startpay.txt、_createpay.txt 等在本目录，便于 grep。

## 13. 未决/需实测项
- V912 桩按 §8 返回后，实测 pdi 是否被商品配置命中（看钻石是否在 0x256f280 前有 AddGems 调用；可 Frida hook 0x2554954 确认参数 N）。
- 普通钻石 SKU（diamonds3/4/5/6 等）与 1500/3000/6000/7500 的具体配置数量/显示名（静态未展开游戏数据表；N 由配置决定，兜底 patch 才需手填）。
- ol 在未审计到的分支是否影响其它 SKU；目前普通路径可空。
- V912/V913 响应能否被现有 helper 的 override 正常加密返回（需确认 req 参数解析与 override 目录可写；若不行则加 bodyFor 分支）。
- AddGems 的存档是否立即落盘（已确认尾部会走 0x254cec0 等保存/通知链；仍需重启实测）。
- V303/V205/V206 等 profile 同步在你当前桩环境是否会在 ValidateChargeFinish 后触发并覆盖钻石；如会，需要让这些响应带上发奖后的余额（或临时返回空/不改变）。
