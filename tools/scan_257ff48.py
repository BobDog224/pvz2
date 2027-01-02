import subprocess, sys, re
sys.stdout.reconfigure(encoding='utf-8', errors='replace')
out = subprocess.run([sys.executable, r'tools/research_pay/annotate_func.py', '0x257ff48', '0x2580900'], capture_output=True, text=True, encoding='utf-8', errors='replace')
lines = out.stdout.splitlines()
print('total lines', len(lines))
keys = ['#0x17d0]', '#0x17d8]', '#0x338]', '#0x17c8]', '0x257d434', '0x258', '0x254cec0']
for l in lines:
    if any(k in l for k in keys):
        print(l)
