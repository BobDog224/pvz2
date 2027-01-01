import sys
sys.stdout.reconfigure(encoding='utf-8', errors='replace')
sp = r'work/apktool_src/smali/com/popcap/pvz2cthddev/TWPurchase.smali'
s = open(sp, encoding='utf-8').read()
old = '''.method public InitializeSDK(Ljava/lang/String;)V
    .locals 2

    const/4 v0, 0x1'''
new = '''.method public InitializeSDK(Ljava/lang/String;)V
    .locals 2

    # Offline stability: skip TwOfflineSDK init/login callback chain (source of random
    # native Scudo aborts). The TWPurchase object, mNativeDriverPtr and
    # FirePaymentComplete stay fully functional; purchases use the direct path.
    return-void

    const/4 v0, 0x1'''
assert old in s
s = s.replace(old, new, 1)
open(sp, 'w', encoding='utf-8', newline='\n').write(s)
print('InitializeSDK stubbed')
