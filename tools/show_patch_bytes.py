import sys, struct
sys.stdout.reconfigure(encoding='utf-8', errors='replace')
orig=open(r'work/extracted_libs/libSrc.so','rb').read(); pat=open(r'work/patched_libs/libSrc.so','rb').read()
for off in [0x230c968,0x23129a0,0x23130fc,0x23ad35c,0x239d078]:
    print(hex(off), 'orig', orig[off:off+4].hex(), hex(struct.unpack('<I',orig[off:off+4])[0]), 'pat', pat[off:off+4].hex(), hex(struct.unpack('<I',pat[off:off+4])[0]))
