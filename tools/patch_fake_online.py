import re
path = r'work/apktool_src/smali/com/popcap/pvz2cthddev/AndroidHttpProxy.smali'
text = open(path, encoding='utf-8', newline='').read()
new = """.method public GetNetworkStatus()I
    .locals 1

    const/4 v0, 0x2

    return v0
.end method
"""
pat = re.compile(r'(?ms)^\.method\s+public GetNetworkStatus\(\)I[ \t]*\r?\n.*?^\.end method[ \t]*(?:\r?\n|$)')
assert len(pat.findall(text)) == 1
text = pat.sub(lambda m: new.replace('\n', '\r\n' if '\r\n' in text else '\n'), text, count=1)
open(path, 'w', encoding='utf-8', newline='').write(text)
print('patched GetNetworkStatus -> 2 (fake online)')
