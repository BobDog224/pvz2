import sys
sys.stdout.reconfigure(encoding='utf-8', errors='replace')
src = r'work/patched_libs/libSrc_payfix.so'
dst = r'work/patched_libs/libSrc_cloudfix2.so'
d = bytearray(open(src, 'rb').read())
for off, name in [(0x2363cd8, 'SetGems_wrapper'), (0x2364b68, 'ApplyPlantList_0x25810dc')]:
    w = int.from_bytes(d[off:off+4], 'little')
    assert (w & 0xFC000000) == 0x94000000, 'not BL at '+hex(off)
    d[off:off+4] = bytes.fromhex('1f2003d5')
    print('NOP', hex(off), name)
open(dst, 'wb').write(d)
print('written', dst)
