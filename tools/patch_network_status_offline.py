import sys
sys.stdout.reconfigure(encoding='utf-8', errors='replace')
sp = r'work/apktool_src/smali/com/popcap/pvz2cthddev/AndroidHttpProxy.smali'
s = open(sp, encoding='utf-8').read()
old = '''.method public GetNetworkStatus()I
    .locals 1

    const/4 v0, 0x2

    return v0
.end method'''
new = '''.method public GetNetworkStatus()I
    .locals 1

    const/4 v0, 0x0

    return v0
.end method'''
assert old in s, 'GetNetworkStatus pattern not found'
s = s.replace(old, new, 1)
open(sp, 'w', encoding='utf-8', newline='\n').write(s)
print('GetNetworkStatus -> 0')
