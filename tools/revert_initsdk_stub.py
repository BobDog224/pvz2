import sys
sys.stdout.reconfigure(encoding='utf-8', errors='replace')
sp = r'work/apktool_src/smali/com/popcap/pvz2cthddev/TWPurchase.smali'
s = open(sp, encoding='utf-8').read()
stub = '''    # Offline stability: skip TwOfflineSDK init/login callback chain (source of random
    # native Scudo aborts). The TWPurchase object, mNativeDriverPtr and
    # FirePaymentComplete stay fully functional; purchases use the direct path.
    return-void

'''
if stub in s:
    s = s.replace(stub, '', 1)
    open(sp, 'w', encoding='utf-8', newline='\n').write(s)
    print('reverted InitializeSDK stub')
else:
    print('stub not present')
