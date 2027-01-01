import json, os, re, sys

def read(p):
    return open(p, 'r', encoding='utf-8').read()

V245 = read(r'work/http_objects/index(3).php')
I7 = read(r'work/http_objects2/index(1).php')
V1270 = read(r'work/http_objects3/index(1).php')
V202_ERR = read(r'work/http_objects3/index(3).php')
PVZ2_V = read(r'work/http_objects/pvz2_v.txt')
PVZ2_PC = read(r'work/http_objects/pvz2_pc.txt')

assert V245.startswith('{"i":"V245"'), V245[:40]
assert I7.startswith('{"i":"I7"'), I7[:40]
assert V1270.startswith('{"i":"V1270"'), V1270[:40]
assert V202_ERR.startswith('{"i":"V202"'), V202_ERR[:40]
V202_OK = r'work/v202_success.json'
if os.path.exists(V202_OK):
    V202 = read(V202_OK).strip()
else:
    V202, n = re.subn(r'"r":\d+', '"r":0', V202_ERR, count=1)
    assert n == 1
assert V202.startswith('{"i":"V202"')

def lit(s):
    return json.dumps(s, ensure_ascii=True)

TEMPLATE = r'''package com.popcap.pvz2cthddev;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.Locale;
import javax.crypto.Cipher;
import javax.crypto.spec.IvParameterSpec;
import javax.crypto.spec.SecretKeySpec;
import java.io.ByteArrayOutputStream;
import java.io.File;
import java.io.FileInputStream;

public final class OfflineHttpStub {
    private static final String V245 = __V245__;
    private static final String I7 = __I7__;
    private static final String V1270 = __V1270__;
    private static final String V202 = __V202__;
    private static final String PVZ2_V = __PVZ2_V__;
    private static final String PVZ2_PC = __PVZ2_PC__;
    private static final byte[] NOT_FOUND = "404 Not Found".getBytes(StandardCharsets.UTF_8);
    private static final String SALT = "1geh6fvq4r20M02s";
    private static final String OVERRIDE_DIR = "/storage/emulated/0/Android/data/com.popcap.pvz2cthdbk/files/stub_override";

    private OfflineHttpStub() {
    }

    public static boolean isCloud(String url) {
        return url != null && url.indexOf("cloudpvz2android.ditwan.cn") >= 0;
    }

    // Debug-only helper: logs request bodies (base64url, chunked) to logcat via System.out.
    public static void debugBody(byte[] body) {
        if (body == null || body.length == 0) {
            return;
        }
        try {
            String enc = b64url(body);
            int chunk = 2800;
            for (int i = 0; i < enc.length(); i += chunk) {
                System.out.println("OFFLINEDBG " + (i / chunk) + " " + enc.substring(i, Math.min(enc.length(), i + chunk)));
            }
        } catch (Throwable t) {
        }
    }

    // Debug-only override: put a file named <req>.txt in OVERRIDE_DIR containing the inner JSON
    // plaintext (or RAW:<outer body>) to replace the default response for that request.
    private static String readOverride(String req) {
        if (req == null || req.length() == 0) {
            return null;
        }
        String clean = req.replaceAll("[^A-Za-z0-9_]", "_");
        File f = new File(OVERRIDE_DIR, clean + ".txt");
        if (!f.isFile()) {
            return null;
        }
        try {
            FileInputStream in = new FileInputStream(f);
            ByteArrayOutputStream out = new ByteArrayOutputStream();
            byte[] buf = new byte[8192];
            int n;
            while ((n = in.read(buf)) > 0) {
                out.write(buf, 0, n);
            }
            in.close();
            String s = new String(out.toByteArray(), StandardCharsets.UTF_8);
            while (s.length() > 0 && (s.charAt(0) == '\ufeff' || s.charAt(0) == '\n' || s.charAt(0) == '\r' || s.charAt(0) == ' ')) {
                s = s.substring(1);
            }
            while (s.length() > 0 && (s.charAt(s.length() - 1) == '\n' || s.charAt(s.length() - 1) == '\r' || s.charAt(s.length() - 1) == ' ')) {
                s = s.substring(0, s.length() - 1);
            }
            return s.length() == 0 ? null : s;
        } catch (Throwable t) {
            return null;
        }
    }

    // 0 = pending / no response, 1 = JSON cloud reply, 2 = text profile reply, 3 = 404, 4 = empty CDN 200
    private static int kind(String url, String req) {
        if (req != null && req.length() > 0 && isCloud(url)) {
            return 1;
        }
        if (url != null) {
            if (url.indexOf("pvz2cdn.ditwan.cn") >= 0 || url.indexOf("pvz2adcdn.ditwan.cn") >= 0) {
                return 4;
            }
            if (url.indexOf("profileintelligent.ditwan.cn") >= 0) {
                if (url.endsWith("/pvz2_v.txt") || url.endsWith("/pvz2_pc.txt")) {
                    return 2;
                }
                return 3;
            }
        }
        return 0;
    }

    private static String md5hex(String s) {
        try {
            MessageDigest md = MessageDigest.getInstance("MD5");
            byte[] d = md.digest(s.getBytes(StandardCharsets.UTF_8));
            StringBuilder sb = new StringBuilder();
            for (int i = 0; i < d.length; i++) {
                sb.append(String.format(Locale.US, "%02x", d[i] & 0xff));
            }
            return sb.toString();
        } catch (Exception e) {
            return "";
        }
    }

    private static String b64url(byte[] data) {
        String alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_";
        StringBuilder sb = new StringBuilder();
        int n = data.length;
        for (int i = 0; i < n; i += 3) {
            int b0 = data[i] & 0xff;
            int b1 = (i + 1 < n) ? (data[i + 1] & 0xff) : 0;
            int b2 = (i + 2 < n) ? (data[i + 2] & 0xff) : 0;
            int triple = (b0 << 16) | (b1 << 8) | b2;
            sb.append(alphabet.charAt((triple >> 18) & 63));
            sb.append(alphabet.charAt((triple >> 12) & 63));
            sb.append((i + 1 < n) ? alphabet.charAt((triple >> 6) & 63) : ',');
            sb.append((i + 2 < n) ? alphabet.charAt(triple & 63) : ',');
        }
        return sb.toString();
    }

    private static String encryptEnvelope(String req, String plain) {
        try {
            byte[] key = md5hex(SALT + req).getBytes(StandardCharsets.US_ASCII);
            String keyAscii = new String(key, StandardCharsets.US_ASCII);
            byte[] iv = md5hex(keyAscii).substring(0, 16).getBytes(StandardCharsets.US_ASCII);
            Cipher c = Cipher.getInstance("AES/CBC/PKCS5Padding");
            c.init(Cipher.ENCRYPT_MODE, new SecretKeySpec(key, "AES"), new IvParameterSpec(iv));
            byte[] enc = c.doFinal(plain.getBytes(StandardCharsets.UTF_8));
            return "{\"i\":\"" + req + "\",\"r\":0,\"e\":\"" + b64url(enc) + "\"}";
        } catch (Exception e) {
            return "{\"i\":\"" + req + "\",\"r\":0,\"e\":\"\"}";
        }
    }

    public static byte[] bodyFor(String url, String req) {
        int k = kind(url, req);
        if (k == 1) {
            String ov = readOverride(req);
            if (ov != null) {
                if (ov.startsWith("RAW:")) {
                    return ov.substring(4).getBytes(StandardCharsets.UTF_8);
                }
                return encryptEnvelope(req, ov).getBytes(StandardCharsets.UTF_8);
            }
            if ("I4".equals(req)) {
                String now = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss", Locale.US).format(new Date());
                return ("{\"i\":\"I4\",\"r\":0,\"d\":{\"t\":\"" + now + "\",\"stage\":\"\"}}").getBytes(StandardCharsets.UTF_8);
            }
            if ("V245".equals(req)) return V245.getBytes(StandardCharsets.UTF_8);
            if ("I7".equals(req)) return I7.getBytes(StandardCharsets.UTF_8);
            if ("V1270".equals(req)) return V1270.getBytes(StandardCharsets.UTF_8);
            if ("V202".equals(req)) return V202.getBytes(StandardCharsets.UTF_8);
            String plain = "{\"i\":\"" + req + "\",\"r\":0,\"d\":{}}";
            return encryptEnvelope(req, plain).getBytes(StandardCharsets.UTF_8);
        }
        if (k == 2) {
            return (url.endsWith("/pvz2_pc.txt") ? PVZ2_PC : PVZ2_V).getBytes(StandardCharsets.UTF_8);
        }
        if (k == 3) return NOT_FOUND;
        if (k == 4) return new byte[0];
        return null;
    }

    public static int status(String url, String req) {
        int k = kind(url, req);
        if (k == 0) return 0;
        return k == 3 ? 404 : 200;
    }

    public static String reason(String url, String req) {
        int k = kind(url, req);
        if (k == 0) return null;
        return k == 3 ? "Not Found" : "OK";
    }

    public static String contentType(String url, String req) {
        int k = kind(url, req);
        if (k == 0) return null;
        if (k == 1) return "application/json";
        if (k == 2 || k == 4) return "text/plain";
        return "text/html";
    }

    public static int length(String url, String req) {
        byte[] b = bodyFor(url, req);
        return b == null ? -1 : b.length;
    }
}
'''

out = TEMPLATE
for key, val in [('__V245__', V245), ('__I7__', I7), ('__V1270__', V1270), ('__V202__', V202), ('__PVZ2_V__', PVZ2_V), ('__PVZ2_PC__', PVZ2_PC)]:
    out = out.replace(key, lit(val))

dst = r'tools/helper_java/com/popcap/pvz2cthddev/OfflineHttpStub.java'
open(dst, 'w', encoding='utf-8', newline='\n').write(out)
sys.stdout.reconfigure(encoding='utf-8', errors='replace')
print('helper regenerated (clean final):')
print('  lengths:', {'V245': len(V245), 'I7': len(I7), 'V1270': len(V1270), 'V202': len(V202), 'PVZ2_V': len(PVZ2_V), 'PVZ2_PC': len(PVZ2_PC)})
print('  cloud fallback:', 'generic' if 'req + "\",\"r\":0' in out else 'MISSING')
print('  CDN mode:', 'empty 200' if 'if (k == 4) return new byte[0];' in out else 'NOT EMPTY')
