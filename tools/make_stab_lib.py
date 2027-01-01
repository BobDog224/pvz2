import sys
sys.stdout.reconfigure(encoding='utf-8', errors='replace')
src=r'work/patched_libs/libSrc_payfix.so'; dst=r'work/patched_libs/libSrc_stab.so'
d=bytearray(open(src,'rb').read())
off=0x4cffdc0
print('before', d[off:off+8].hex())
d[off:off+4]=bytes.fromhex('c0035fd6')
open(dst,'wb').write(d)
print('patched', dst, d[off:off+8].hex())
