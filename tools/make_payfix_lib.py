import sys, shutil
sys.stdout.reconfigure(encoding='utf-8', errors='replace')
src=r'work/patched_libs/libSrc.so'; dst=r'work/patched_libs/libSrc_payfix.so'
d=bytearray(open(src,'rb').read())
off=0x4ceae44
print('before bytes', d[off:off+4].hex(), 'at 0x4ceae40:', d[0x4ceae40:0x4ceae48].hex())
d[off:off+4]=bytes.fromhex('1f2003d5')
open(dst,'wb').write(d)
print('patched', dst, 'after', d[off:off+4].hex())
