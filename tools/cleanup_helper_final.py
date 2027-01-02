import sys
sys.stdout.reconfigure(encoding='utf-8', errors='replace')
jp = r'tools/helper_java/com/popcap/pvz2cthddev/OfflineHttpStub.java'
s = open(jp, encoding='utf-8').read()
s = s.replace('import java.io.ByteArrayOutputStream;\nimport java.io.File;\nimport java.io.FileInputStream;\n', '')
s = s.replace('    private static final String OVERRIDE_DIR = "/storage/emulated/0/Android/data/com.popcap.pvz2cthdbk/files/stub_override";\n', '')
a = s.index('    private static String readOverride(String req) {')
b = s.index('    // 0 = pending / no response', a)
s = s[:a] + s[b:]
a = s.index('    private static String encryptEnvelopeWithR(String req, String plain, int r) {')
b = s.index('    public static byte[] bodyFor(String url, String req) {', a)
s = s[:a] + s[b:]
old = '''        if (k == 1) {
            String ov = readOverride(req);
            if (ov != null) {
                if (ov.startsWith("ERR:")) {
                    return encryptEnvelopeWithR(req, ov.substring(4), 1).getBytes(StandardCharsets.UTF_8);
                }
                return encryptEnvelope(req, ov).getBytes(StandardCharsets.UTF_8);
            }
'''
assert old in s
s = s.replace(old, '        if (k == 1) {\n', 1)
for bad in ['stub_override', 'readOverride', 'ERR:', 'encryptEnvelopeWithR', 'OVERRIDE_DIR']:
    assert bad not in s, bad
open(jp, 'w', encoding='utf-8', newline='\n').write(s)
print('cleanup ok, len', len(s))
