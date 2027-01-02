import sys
sys.stdout.reconfigure(encoding='utf-8', errors='replace')
src = r'work/patched_libs/libSrc_payfix.so'
dst = r'work/patched_libs/libSrc_cloudfix.so'
d = bytearray(open(src, 'rb').read())
for off, name in [(0x2363cc8, 'plant_apply?'), (0x2363cd8, 'SetGems_wrapper')]:
    w = int.from_bytes(d[off:off+4], 'little')
    print(hex(off), name, 'word', hex(w), 'isBL', (w & 0xFC000000) == 0x94000000)
    assert (w & 0xFC000000) == 0x94000000, 'not BL at '+hex(off)
    d[off:off+4] = bytes.fromhex('1f2003d5')
open(dst, 'wb').write(d)
print('written', dst)
