import sys, re
sys.stdout.reconfigure(encoding='utf-8', errors='replace')
lines = open(r'work/v316_handler.txt', encoding='utf-8').read().splitlines()
start = next(i for i,l in enumerate(lines) if l.startswith('0x02365240'))
pre = lines[:start]
for pat in [r'\[sp, #0x20\]', r'\[sp, #8\]', r'\[sp, #0x498\]', r'\[sp, #0x368\]']:
    hits = [l for l in pre if re.search(pat, l)]
    print('===', pat, 'count', len(hits))
    for h in hits[:8]: print('   ', h.strip())
