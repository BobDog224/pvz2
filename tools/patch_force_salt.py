import struct, sys
from capstone import Cs, CS_ARCH_ARM64, CS_MODE_ARM
sys.stdout.reconfigure(encoding='utf-8', errors='replace')
src=r'work/extracted_libs/libSrc.so'
dst=r'work/patched_libs/libSrc.so'
data=bytearray(open(src,'rb').read())
md=Cs(CS_ARCH_ARM64,CS_MODE_ARM)
# existing signature-validity patch
movz=0x52800000 | (8 << 0) | (0x7ec9 << 5)
movk=0x72a00000 | (8 << 0) | (0x6418 << 5) | (1 << 21)
data[0x5b20cf8:0x5b20cfc]=struct.pack('<I',movz)
data[0x5b20cfc:0x5b20d00]=struct.pack('<I',movk)
# force default SALT key selection: unconditional branches to the SALT fallback block
patches={
 0x230c968: (0x1400000C, 'response decryptor: force SALT'),
 0x23129a0: (0x1400000B, 'request builder 1: force SALT'),
 0x23130fc: (0x1400000B, 'request builder 2: force SALT'),
 0x23ad35c: (0x1400000B, 'request builder 3: force SALT'),
 0x239d078: (0x52800028, 'V202 login validation: force signature_valid=1'),
}
for addr,(word,desc) in patches.items():
    old=struct.unpack_from('<I', data, addr)[0]
    print(f'{addr:#x} {desc}: old={old:08x} new={word:08x}')
    data[addr:addr+4]=struct.pack('<I',word)
open(dst,'wb').write(data)
# verify disassembly
for addr in list(patches)+[0x5b20cf8,0x5b20cfc]:
    for ins in md.disasm(bytes(data[addr:addr+4]), addr):
        print(f'  {addr:#x}: {ins.mnemonic} {ins.op_str}')
print('written', dst, len(data))
