import re, sys
sys.stdout.reconfigure(encoding='utf-8', errors='replace')
d = open(r'work/extracted_libs/libSrc.so', 'rb').read()
names = set()
for m in re.finditer(rb'[A-Za-z0-9_]{4,60}', d):
    s = m.group().decode('latin1')
    if ('Plant' in s) and ('List' in s or 'Info' in s) and ('S2C' in s or 'PlantList' in s):
        names.add(s)
print('plant-list-ish names:', sorted(names)[:80])
# find any symbols containing PlantList
pl = sorted(set(m.group().decode() for m in re.finditer(rb'[A-Za-z0-9_]*PlantList[A-Za-z0-9_]*', d)))
print('PlantList*:', pl[:80])
