import sys, re
sys.stdout.reconfigure(encoding='utf-8', errors='replace')
lines = open(r'work/v316_handler.txt', encoding='utf-8').read().splitlines()
# parsed base = sp+0x160 ; p at +0x18 => sp+0x178 ; p.g +0x40 => sp+0x1a0 ; gc +0x338 => sp+0x498 ; addlc +0x330 => sp+0x490
pats = ['#0x1a0]', '#0x1a4]', '#0x1a8]', '#0x1ac]', '#0x174]', '#0x190]', '#0x198]', '#0x1b0]', '#0x1b4]', '#0x1b8]', '#0x498]', '#0x490]', '#0x360]', '#0x364]', '#0x368]']
for p in pats:
    hits = [(i,l) for i,l in enumerate(lines) if p in l]
    if hits:
        print('=====', p, 'count', len(hits))
        for i,l in hits[:5]:
            print(' ', l.strip())
