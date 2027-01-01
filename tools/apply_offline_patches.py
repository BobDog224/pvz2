import re, sys, os

ROOT = r'work/apktool_src'

def ret_void(sig, params=''):
    return f".method {sig}\n    .locals 0\n\n    return-void\n.end method\n"

def ret_null(sig, is_static=False):
    return f".method {sig}\n    .locals 1\n\n    const/4 v0, 0x0\n\n    return-object v0\n.end method\n"

def ret_zero(sig):
    return f".method {sig}\n    .locals 1\n\n    const/4 v0, 0x0\n\n    return v0\n.end method\n"

def ret_empty(sig):
    return f".method {sig}\n    .locals 1\n\n    const-string v0, \"\"\n\n    return-object v0\n.end method\n"

PATCHES = {}

def add(rel, sig, body):
    PATCHES.setdefault(rel, []).append((sig, body))

# ---- Core channel / pay config ----
add('smali/com/talkweb/twOfflineSdk/paycfg/TalkwebPayConfig.smali',
    'public static parsePayConfig(Landroid/content/Context;Lcom/talkweb/twOfflineSdk/callback/SyncTwpayCallback;)V',
    ".method public static parsePayConfig(Landroid/content/Context;Lcom/talkweb/twOfflineSdk/callback/SyncTwpayCallback;)V\n"
    "    .locals 0\n\n"
    "    if-eqz p1, :cond_0\n\n"
    "    invoke-interface {p1}, Lcom/talkweb/twOfflineSdk/callback/SyncTwpayCallback;->syncFinished()V\n\n"
    "    :cond_0\n"
    "    return-void\n.end method\n")

# ---- Hot update: never check/download remote SO; load bundled libSrc.so directly ----
add('smali/com/popcap/pvz2cthddev/SoHotUpdate.smali',
    'static declared-synchronized load(Landroid/app/Activity;)V',
    ".method static declared-synchronized load(Landroid/app/Activity;)V\n"
    "    .locals 1\n\n"
    "    const-string v0, \"Src\"\n\n"
    "    invoke-static {v0}, Ljava/lang/System;->loadLibrary(Ljava/lang/String;)V\n\n"
    "    const/4 v0, 0x1\n\n"
    "    sput-boolean v0, Lcom/popcap/pvz2cthddev/SoHotUpdate;->loaded:Z\n\n"
    "    return-void\n.end method\n")

# ---- Game HTTP bridge ----
add('smali/com/popcap/pvz2cthddev/AndroidHttpTransaction.smali',
    'public run()V',
    ".method public run()V\n"
    "    .locals 1\n\n"
    "    const-string v0, \"OFFLINE_STUB\"\n\n"
    "    iput-object v0, p0, Lcom/popcap/pvz2cthddev/AndroidHttpTransaction;->mErrorCode:Ljava/lang/String;\n\n"
    "    invoke-direct {p0}, Lcom/popcap/pvz2cthddev/AndroidHttpTransaction;->FireTransactionError()V\n\n"
    "    return-void\n.end method\n")

add('smali/com/popcap/pvz2cthddev/AndroidHttpProxy.smali',
    'public GetNetworkStatus()I', ret_zero('public GetNetworkStatus()I'))
add('smali/com/popcap/pvz2cthddev/AndroidHttpProxy.smali',
    'LogNetworkInfo()V', ret_void('LogNetworkInfo()V'))

add('smali/com/popcap/network/PCPNetWork.smali',
    'public static GetNetData(Ljava/util/Map;)Ljava/lang/String;',
    ret_empty('public static GetNetData(Ljava/util/Map;)Ljava/lang/String;'))

add('smali/com/popcap/util/NetWorkHttp.smali',
    'public static HttpReq(Ljava/lang/String;Ljava/util/Map;)Ljava/lang/String;',
    ret_empty('public static HttpReq(Ljava/lang/String;Ljava/util/Map;)Ljava/lang/String;'))

add('smali/com/popcap/pvz2cthddev/ErrorLogSender.smali',
    'public SendErroLog(Ljava/lang/String;)V',
    ret_void('public SendErroLog(Ljava/lang/String;)V'))

add('smali/com/popcap/pvz2cthddev/TWPurchase.smali',
    'public GetChannelUpdateUrl()Ljava/lang/String;',
    ret_empty('public GetChannelUpdateUrl()Ljava/lang/String;'))

# ---- Ad SDK: disable remote ad initialization ----
add('smali_classes2/com/talkweb/twgame/sdk/TwGameSDKImpl.smali',
    'public static initGame(Landroid/app/Activity;Ljava/lang/String;)V',
    ret_void('public static initGame(Landroid/app/Activity;Ljava/lang/String;)V'))

# ---- Talkweb offline SDK network layer ----
add('smali/com/talkweb/twOfflineSdk/net/HttpAsyncTask.smali',
    'protected varargs doInBackground([Ljava/lang/Integer;)Ljava/lang/String;',
    ret_null('protected varargs doInBackground([Ljava/lang/Integer;)Ljava/lang/String;'))
add('smali_classes2/com/talkweb/twgame/net/HttpAsyncTask.smali',
    'protected varargs doInBackground([Ljava/lang/Integer;)Ljava/lang/String;',
    ret_null('protected varargs doInBackground([Ljava/lang/Integer;)Ljava/lang/String;'))
add('smali/com/talkweb/twOfflineSdk/TWHttpAsyncTask.smali',
    'protected varargs doInBackground([Ljava/lang/Integer;)Ljava/lang/String;',
    ret_null('protected varargs doInBackground([Ljava/lang/Integer;)Ljava/lang/String;'))

for sig in [
    'public static sendGetRequest(Ljava/lang/String;)Ljava/lang/String;',
    'public static sendGetRequest(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;',
    'public static sendPostRequest(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;',
    'public static sendPostRequest(Ljava/lang/String;Ljava/util/Map;)Ljava/lang/String;',
]:
    add('smali/com/talkweb/twOfflineSdk/net/HttpUrlConnectionHelper.smali', sig, ret_null(sig))
for sig in [
    'public static sendGetRequest(Ljava/lang/String;)Ljava/lang/String;',
    'public static sendPostRequest(Ljava/lang/String;Ljava/util/Map;)Ljava/lang/String;',
]:
    add('smali_classes2/com/talkweb/twgame/net/HttpUrlConnectionHelper.smali', sig, ret_null(sig))

add('smali/com/talkweb/twOfflineSdk/TwOfflineSDK.smali',
    'public static uploadTracking(Landroid/app/Activity;Ljava/lang/String;)V',
    ret_void('public static uploadTracking(Landroid/app/Activity;Ljava/lang/String;)V'))
add('smali/com/talkweb/twOfflineSdk/sdk/TwOfflineSDKImpl.smali',
    'public uploadTracking(Landroid/app/Activity;Ljava/lang/String;)V',
    ret_void('public uploadTracking(Landroid/app/Activity;Ljava/lang/String;)V'))

add('smali/com/talkweb/twOfflineSdk/TwOfflineSDK.smali',
    'public static setAchievement(Ljava/lang/String;Lcom/talkweb/twOfflineSdk/callback/TwOfflineCallback;)V',
    ".method public static setAchievement(Ljava/lang/String;Lcom/talkweb/twOfflineSdk/callback/TwOfflineCallback;)V\n"
    "    .locals 2\n\n"
    "    if-nez p1, :cond_0\n\n"
    "    return-void\n\n"
    "    :cond_0\n"
    "    const/4 v0, 0x5\n\n"
    "    const-string v1, \"\"\n\n"
    "    invoke-interface {p1, v0, v1}, Lcom/talkweb/twOfflineSdk/callback/TwOfflineCallback;->onResponse(ILjava/lang/String;)V\n\n"
    "    return-void\n.end method\n")

# ---- Analytics stubs ----
for sig in [
    'public static BuryingPoin(Landroid/app/Activity;Ljava/lang/String;)V',
    'public static BuryingPoinexit(Landroid/app/Activity;Ljava/lang/String;Lcom/talkweb/twOfflineSdk/callback/HttpTaskCallback;)V',
    'public static UserInfoToTga(Landroid/app/Activity;)V',
    'public static payFlow(Landroid/content/Context;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V',
]:
    add('smali/com/talkweb/twOfflineSdk/tools/BuryingPointUtil.smali', sig, ret_void(sig))

for sig in [
    'public static BuryingPoin(Landroid/app/Activity;Ljava/lang/String;Lcom/talkweb/network/ApiCallback;)V',
    'public static UserInfoFormTga(Landroid/app/Activity;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V',
    'public static payFlow(Landroid/content/Context;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V',
    'public static secondLockFormTga(Landroid/app/Activity;ILjava/lang/String;)V',
    'public static reportBindPhone(Landroid/app/Activity;Ljava/lang/String;)V',
    'public static reportChangePhone(Landroid/app/Activity;Ljava/lang/String;)V',
    'public static reportLocked(Landroid/app/Activity;Ljava/lang/String;)V',
    'public static reportSetPassword(Landroid/app/Activity;Ljava/lang/String;)V',
    'public static reportSwitch(Landroid/app/Activity;Ljava/lang/String;)V',
    'public static reportVerifyResult(Landroid/app/Activity;Ljava/lang/String;)V',
]:
    add('smali/com/talkweb/twutil/TgaPointUtil.smali', sig, ret_void(sig))

# ---- Bugly CrashReport initializers ----
for sig in [
    'public static initCrashReport(Landroid/content/Context;)V',
    'public static initCrashReport(Landroid/content/Context;Lcom/tencent/bugly/crashreport/CrashReport$UserStrategy;)V',
    'public static initCrashReport(Landroid/content/Context;Ljava/lang/String;Z)V',
    'public static initCrashReport(Landroid/content/Context;Ljava/lang/String;ZLcom/tencent/bugly/crashreport/CrashReport$UserStrategy;)V',
]:
    add('smali_classes6/com/tencent/bugly/crashreport/CrashReport.smali', sig, ret_void(sig))

def main():
    failed = []
    for rel, items in PATCHES.items():
        path = os.path.join(ROOT, rel)
        if not os.path.exists(path):
            failed.append((rel, 'FILE_MISSING'))
            continue
        text = open(path, encoding='utf-8', newline='').read()
        for sig, body in items:
            # Match the exact .method declaration line and its block.
            pat = re.compile(r'(?ms)^\.method\s+' + re.escape(sig) + r'[ \t]*\r?\n.*?^\.end method[ \t]*(?:\r?\n|$)')
            matches = pat.findall(text)
            if len(matches) != 1:
                failed.append((rel, f'{sig} (matches={len(matches)})'))
                continue
            text = pat.sub(body.replace('\n', '\r\n' if '\r\n' in text else '\n'), text, count=1)
        open(path, 'w', encoding='utf-8', newline='').write(text)
        print(f'PATCHED {rel}: {len(items)} methods')
    if failed:
        print('FAILED:')
        for f in failed: print(' ', f)
        sys.exit(1)
    print('ALL PATCHES APPLIED')

if __name__ == '__main__':
    main()
