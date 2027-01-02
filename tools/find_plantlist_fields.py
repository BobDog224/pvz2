import struct, sys, re
sys.stdout.reconfigure(encoding='utf-8', errors='replace')
p = r'work/extracted_libs/libSrc.so'
d = open(p, 'rb').read()
target = 0x16f7ad4
# raw qword pointers
b = struct.pack('<Q', target)
locs = []
s = 0
while True:
    j = d.find(b, s)
    if j < 0: break
    locs.append(j); s = j + 1
print('raw qword refs:', [hex(x) for x in locs[:20]])
# relocations with addend == target
try:
    from elftools.elf.elffile import ELFFile
    with open(p, 'rb') as f:
        ef = ELFFile(f)
        for secname in ['.rela.dyn', '.rela.plt']:
            sec = ef.get_section_by_name(secname)
            if not sec: continue
            e = sec.data(); n = len(e)//24
            for i in range(n):
                ro, ri, ra = struct.unpack_from('<QQq', e, i*24)
                if ra == target:
                    print('reloc', secname, 'at', hex(ro), '->', hex(ra))
except Exception as ex:
    print('elf err', ex)
# strings near off of first raw ref or the string itself
for loc in [target] + [l for l in locs[:3]]:
    seg = d[max(0, loc-0x120):loc+0x180]
    print('--- strings near', hex(loc))
    for m in re.finditer(rb'[A-Za-z0-9_ .:/]{3,60}', seg):
        try:
            t = m.group().decode('ascii')
            if len(t) >= 3:
                print('   ', hex(max(0, loc-0x120)+m.start()), t[:80])
        except Exception:
            pass
