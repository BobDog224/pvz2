import sys, re
sys.stdout.reconfigure(encoding='utf-8', errors='replace')
lines = open(r'work/v316_handler.txt', encoding='utf-8').read().splitlines()
start = next(i for i,l in enumerate(lines) if l.startswith('0x02365240'))
cont = lines[start:]
print('continuation lines', len(cont))
for reg in ['x28', 'x24', 'x25', 'x26', 'x27', 'x21', 'x20', 'x22', 'x23', 'x19']:
    uses = [(i,l) for i,l in enumerate(cont) if re.search(r'\b'+reg+r'\b', l)]
    print('---', reg, 'count', len(uses), 'first:', uses[0][1].strip() if uses else '')
    if uses:
        print('    last:', uses[-1][1].strip())
# where is x28 set before 0x2365240?
pre = lines[:start]
hits = [(i,l) for i,l in enumerate(pre) if re.search(r'\bx28\b', l)]
print('--- x28 refs in apply block:', len(hits))
for i,l in hits[-8:]:
    print('   ', l.strip())
