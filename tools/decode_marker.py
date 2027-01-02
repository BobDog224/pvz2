import sys
sys.stdout.reconfigure(encoding='utf-8')
def enc(v):
    v &= 0xffffffff
    r = ((v << 13) | (v >> 19)) & 0xffffffff
    return r ^ 0x1A000
target = 18112512
for name, v in [('g',1111),('g1',2222),('cg',3333),('fg',5555),('pg',6666),('ag',7777),('gc',8888)]:
    e = enc(v)
    print(name, v, e, 'MATCH' if e==target else '')
