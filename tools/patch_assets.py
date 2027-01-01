import re, os
src = r'work/assets/twOfflinePay.xml'
dst = r'work/patched_assets/twOfflinePay.xml'
os.makedirs(os.path.dirname(dst), exist_ok=True)
data = open(src, 'rb').read()
new, n = re.subn(rb'<channelClass>[^<]*</channelClass>', b'<channelClass>com.talkweb.twOfflineSdk.BaseProxy</channelClass>', data)
if n != 1:
    raise SystemExit(f'channelClass replace count={n}')
open(dst, 'wb').write(new)
print('patched asset bytes', len(new))
print(new.decode('utf-8', errors='replace')[:1200])