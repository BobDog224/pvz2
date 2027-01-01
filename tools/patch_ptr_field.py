import sys
sys.stdout.reconfigure(encoding='utf-8', errors='replace')
jp = r'tools/helper_java/com/popcap/pvz2cthddev/OfflineHttpStub.java'
s = open(jp, encoding='utf-8').read()
s = s.replace('tpCls.getDeclaredField("mNativeDriverPtr")', 'tpCls.getField("mNativeDriverPtr")')
open(jp, 'w', encoding='utf-8', newline='\n').write(s)
print('field lookup fixed')
