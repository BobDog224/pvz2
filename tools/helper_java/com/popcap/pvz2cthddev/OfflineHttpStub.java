package com.popcap.pvz2cthddev;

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
    private static final String V245 = "{\"i\":\"V245\",\"r\":0,\"e\":\"bYXjCNAzVUOvtYT5CrDiOwXZC0qEe9yQFeOGXFKMn8bPnKCqT3QTkPnWRmz0qNUecv0m1tcoWVif3BNjzt5HuU0mCE0z3BGdZtX3aQDjipBaFYMuQSzEzXkggWcfZ9gb0-xvyoqyqCeCNMTYlh4-eq30bw9kEiKm26i83VbqOsK8ayXUqSKnzw9q35uSi7_ABDhGgQ6zsd2iKn1t9K7DC6B5ExzV8Faw6-k2FbABX69TqrNRi50yb-6dLNY8gqQAeXUuo63RhmbAx38xfrIZqjv7Sm7NER6I_R6un0kJqIRCnHkBXyXm0Q79uKaPN3MUSYVmmCLhLNmPTjtp_vyP2mtTCWVCmtMarkCjdIm_tKMkhckVCONrCA-viSXlt_3VPYLOS_RMVSrcdEuLmZaoieGn1njtjAcYhlTJFZK8nqNKhmn1kPKZd64FwkN6NlSIvuToEo7BEPsiKti9sd_7VcGfM0PO3en31i2JN83b8rkY7cWzVRCVG1eOjYfdj2MsTnmRogel6i45Ytd5b2poOlK9Z9RPQ31NOnASVKiCNfJJV53unjeHeygDccckTdWbIdwNwySsbghlGoNWgiRy45jrErfDL40y3Mpbttpxr4EBswHj1gM_0WJ6iznDp6PmIGQne8Y5bhxm7b1UGUVSCG8dW0kXV-9Eo6wUO3Y2FNNXE_gRCTIHaYjxb9RIOeJw_z2R_NeuCRp0xDI1JpJIAxZB-BstwkNPMYQqBmR-rDQ40WpgkIypsIWhMFaELF75TibIshmZVUv2E4EnHTxxNWj4wHnuCWP7YMG2w_NBwXLWVGOnnKWIVkdedK4KG6GG--RYfm7n3U3S7uJwfFIg6X2VdiuCRYlZuChGp_CaGUBYZ5ynCI2YyMQS-msC6zr1iNZaNh4M9qhEqAQjPad4-dqdVWntS7RejH6F5cbKSDYeAP1an7D4HexN3eATgxo5V92D5PQEow3UVA4ukmArD1_Cb2uh5whG4oIEz2QPVH9sTRWold7q3xTCkQboVmGG4vjvMYJWYOCNyK2CPKnV9UuvYZS4jvNlN4BAt23wwkCMimMu5MhiGPbVv4JMfvaRvHhIpq8W99Avkr03fYW65NCIDCm1nTPx_5Ex38x2ojgpN5QzJBEvgJNEdFcMS4nb0cKgiX9xF5fgHvc0nx0RehCSV0INqbdfuhf7iWBmHnxD3ByZg3xwqwRHExmSVsC9Ud2o7I2vC7QKsL_Zzip-nUt3wmf0_7tGQgaYuje_zonygd2iw8o57-n71rjvYJQ29yBuXYJvpKgIJUzmVhjBz5PjC91GlrNfrEmI-aCIbgUcbgAxU1Syt62zP6pgtX_MfQ5NYj-hBNXrgM5tAAAPufYmwCyi-OCVtpWAw6EOYi9D0YH5BH1gcLWQrgZ9nZR5eOubVNbVW_JyOMssXaPd3gyBEO59K3vcVoaG_IvsTqTbykUjbbFsOEwOWEkxIn3Il1AQDBhB_pAChXqv5PZ9eGWXGBvOevNxm6eHqi4NN7Q5VhUfEB3c9975W3DeDhnoA2RnuWV75SIOPp75euj8l91daLLCPrSuGckH7RJIHDp84MFLuN0djwDeKlWm5_d9Y9gL4SH84zwTJ6z3AQQAJJbKrVEh7YSIVy1LnsRb_m3rX9Xt8JdQUOkI3_x87mawrZwH54xnepQ5uYg9_mykyAsznYf2yWsUeB85YyZDNBFJGwB_cHoH3qHTCZIE4R5D1iShknBwnMFf4lad8Im5fsTmRugOf26cakr4TWNpnkmn4sc2RJYc8J6rAHNSlPfCdHJPbmx1v3fI_B4Qpwj1Bo7yu4WqGSJehZg-ahRwFdTvd468vhVweAwL4Q2MMgaTLZUXjMCAAOl_ond2RLpHFP6oUPmQrsMS9Dms4OC3wf9VHOKNaXQwEqpD1IGAi1B-7FKQbTjxtYN39xqXYpBUGDsMnSUULdXRTfRpVDiozeaMG9-pt-BdSbI435nQ5xxLmvanWPcdM6jedOA4F81t3Fyqv1WLORbsbFue-BeZAEMYYvZaHzzKWuPo4-CeELQWU82cQTnYYWwg0yZZPxNM7_cIwVgUrAKNlbOzDLptE-9nHpzC2aSX-oReijI0F4cPggsx8AbuQ0Y3U8oGZ1JnQ_z9Q50yUBU5usZNSO43XS_bOGpx5wTr1SKLX721cuKVxf1fWIV_RsI4wpB1V4kHorR-rz_lkKNKglUz-oOR4TbXtaRugLvybHTG2GXS0Wl_n5bJ-bGthVSMP-rGfEMvMziyJDxHS-gH_C3r68ASutY1HST53lNcSH8Ht9JBUubtV5YSr9Pr3Gk86DQ78_5AvxfN8AlvJn3Py2bzXvrPw8VapgSG37GrAA45_W1gx1aW1mHWvO3GQ2b2aTUG6cG5AKMElRC9NET_dpG5Jhn3DKwq1M10ToxsDmhCg4YkCoh36seMQmvCvg_5rDAUPOIswx98NqGb8Tjn190cYO16V_nHxjpF263M4VtpEmP3GwWWCn9poD8SgCXr6V7vFgFM-WHtatQsjtqh1A5xMFxpEvc2j_2tjjKektwp7SFmbEGiYRzQ6BNva93skODL2748twqUb0_Tnl1kifxll49lPcwFA0Hhbq-boNt5xjYf2Yl7silzB8soh3zTZ_haCZ6TDQYeXrhA237ZljG91JcWtl__GzQ4LU0QSjoTZtemdsZR4qSenhfdNvixuZ9CKLmfNdA1RnI0bu8fcZ4JjPBytCFaCHFq7UpQ7XvHyvzPPfTLO24GC1VzBF_6cgrCeKYC-Q,,\"}";
    private static final String I7 = "{\"i\":\"I7\",\"r\":0,\"e\":\"owf_TBO5jcmWRK0CTBMrX8HTXmdT0aJzd1iBjW3efu5KnUhnUNdpui0PTmkFkXEH8ZTZPFKfGWuQbhi4YMRlRNaK_SwV_KkMphNGQmKR80ADzbRn090I2i-P5tmvbtH5f8xjtEcQp8MzVV4o0nkIGA,,\"}";
    private static final String V1270 = "{\"i\":\"V1270\",\"r\":0,\"e\":\"5-eFzelwTyl-Xig5t39H8KqFy0C6xZlTtXQD4otIP_V4ue-Ai_C6KVASE47lOCaov9StjWFx8h1KDj2hUW8N0ghwJY0o-seZONd5OPM80wXunTxQC-rkk3dd06zq9d47JROiRItdXh6566sFlDtTYHGBZsJHlmOg5g1r14Hr9qtkp1XTV8yxs0A4nZ54hSLZ\"}";
    private static final String V202 = "{\"i\":\"V202\",\"r\":0,\"e\":\"sN9jKP5Qwo7TJWGj4E4czye3h6kqzC09sGcwx_l0eXHshf57KyXGftvZkjlpc8VYo9ureWeNFZ5fCDx2T_49jUS_fzhAuvS6Xz2lAsiexMrRrq89k9HleWMBjSOkUDecHPe1rt0UwHj6ZF808a4swwg9eOh0615MHylymXc0oKQnTbZvStR3CsMKTVP6x-w8BppQtPFWvH9XzKulRRgKvl2jQ82qf4sHVoQx-kKMgzntOt4FDgg2Ra_GF7W1gwwIj-MT3y-SdkFph0Lx3xpq7U-Y274eMcD1RtswQacQpzjpfkW0i2XACk1VQ8-5IXwadkiDzhGOCLXB412ANyGECIR2S6y_1Jx_2G6iqjeDyhb5YYEurBN5rQOHvz3u4pkj\"}";
    private static final String PVZ2_V = "EADMGraHFEbu3JmNwMLwAkde9pqcjn0/tE94dYFuTKcF7jcLTAC+9l2v2sCnGadmHEQT0R3HNIufgnPrP14QpaObbT7wbVxwj3ZVXBwmq5dHVl5vasRtznTD2xtp94kBmtkkjxjjrgUQ0FXqIzZoi8LV/ZUOvHnWv8qwQy5EoLNIh4WmsFGFZ6mkvyaAXaA7hUuXP1t3CqpmGb99lLgOfA2QKRVOreIUssCHGjfDqZmNQE61KyL7ugJsXICMPmq5kdNw28g5f1z24GN72HX7R4RazWjzLjI+esf5J6MXVxLckT/dIFqLkF+2mM04001swYu2w5zkNcg1oRwRasNqbfXjs0nU1nYDpMeMIXcBBgsXctmV1nO7lMNJ9xBNGXQoHA5cKDlcrfr0MAThkEcN3GLVM4cgSLwfagVAm2jdFS3tAYwnqb+dW6yOOAIzy3+0ySP+v9fTVr6kkXCwUAMj6MmnyzdNzlbbfGkP11a/Zeq4SfNWfnf9180xftUqeyxgw1uiDPxLCPbBbh2KVT852EH1YeY9Ohjhbx9u8n2AqVt3Rv0POBEffE6Ny/zSFxHfu9Xd8Lgu27jechrKN867LQeOHtRyn1fgpgdj58mQN6vuRwL6QDeDGWtgzCCXLE96lvikRYsIjhywvkexBgZfWccvWSrzWPwnJW8xPrCQO/MYRapmk+2KVIyackcZLqasdpljSOpDJtiNpCJdS3HDvgOICX8/bsrDTQhruvDCyJFXmzBRomqPPtDlt91McqF86OrL3TBi2LsfnjqSn7+6eOIaP5AJdZEC8gNYEbICBkGanh0X0R9Kk4/6ZjxbBfjHqWVUIlYHTcR4j+Qo0miOf2mICvZMNRUsQantnkrVH0n8STyXAsPMCCx4VZj3hqZXeOgVVgZv6Su5+RWj1qVctrM+qImkA4kD5o6KV2qJjfaHK12tws7oXh0XMAjN1YLdH9dAWLsWjfWx2ulGtxIptyHddpg1pJ8wqRK4CxQYH/TCAHVhSrsqX9Fgr+W7FJR0bYkuxRuYTPHrhe7M8rnk1pNK30IyExVuClGvxcAMvPx4D80UQTTyndFbVu1BBNHm6p0=";
    private static final String PVZ2_PC = "EABOPphjITzVVYGF2DbXyrelVhxjzefe0SUdy9oOhLxhKgj28hY200FCfYm0qs9uzyz6CX2Z/qNURsluSGxgODM1ZeV5PoqeQStZMvyTypIVOOBhdKJNstUrRfDuJEgDVCQeLVst5sKRparnc4Nh/OCvuP++XXxBS3rlHVKm4CFQKJPPiSc6TimvhMeahtpiSgkciOdu1N+dEHuL1IuZg1Q2rr0iH/pthi054rP5/xv5uertxSpMGlz9Bo+a4YffS0+Q84LTeIa9MU++S2dzByBKEf8hJ5fjuCS5uXKsfEOezOjIypvWTEDHhCcIAY5ImpQbXOvHcb7sFC0vv3BgJQ2lcZz7D2berLMNY3AmpCLa3yrrx2qt3EOtiUM7QfXHE9U=";
    private static final byte[] NOT_FOUND = "404 Not Found".getBytes(StandardCharsets.UTF_8);
    private static final String SALT = "1geh6fvq4r20M02s";
    private static final String OVERRIDE_DIR = "/storage/emulated/0/Android/data/com.popcap.pvz2cthdbk/files/stub_override";

    private OfflineHttpStub() {
    }

    public static boolean isCloud(String url) {
        return url != null && url.indexOf("cloudpvz2android.ditwan.cn") >= 0;
    }

    private static volatile String pendingSku = "com.popcap.ios.chs.PVZ2.diamonds3";
    private static volatile String pendingOrder = "OFFLINE_ORDER_1";
    private static boolean uiInstalled = false;

    // Observe request bodies (no logging, no external files): capture the last PVZ2 SKU
    // so the V912/V913 stubs can echo the right product when the in-game store calls V845.
    public static void observeBody(byte[] body) {
        if (body == null || body.length == 0) {
            return;
        }
        try {
            String s = new String(body, StandardCharsets.ISO_8859_1);
            int i = s.indexOf("PVZ2.");
            while (i >= 0) {
                int j = i;
                while (j < s.length()) {
                    char c = s.charAt(j);
                    if ((c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9') || c == '.' || c == '_') {
                        j++;
                    } else {
                        break;
                    }
                }
                String cand = s.substring(i, j);
                if (cand.length() > 6) {
                    pendingSku = "com.popcap.ios.chs." + cand;
                    System.out.println("OFFLINEPAY observed sku=" + pendingSku);
                    break;
                }
                i = s.indexOf("PVZ2.", i + 5);
            }
        } catch (Throwable t) {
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
            if ("I4".equals(req)) {
                String now = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss", Locale.US).format(new Date());
                return ("{\"i\":\"I4\",\"r\":0,\"d\":{\"t\":\"" + now + "\",\"stage\":\"\"}}").getBytes(StandardCharsets.UTF_8);
            }
            if ("V245".equals(req)) return V245.getBytes(StandardCharsets.UTF_8);
            if ("I7".equals(req)) return I7.getBytes(StandardCharsets.UTF_8);
            if ("V1270".equals(req)) return V1270.getBytes(StandardCharsets.UTF_8);
            if ("V202".equals(req)) return V202.getBytes(StandardCharsets.UTF_8);
            String plain = cloudPlain(req);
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

    private static String cloudPlain(String req) {
        if ("V437".equals(req)) {
            return "{\"i\":\"V437\",\"r\":0,\"d\":{\"pr\":{\"m\":true}}}";
        }
        if ("V900".equals(req)) {
            return "{\"i\":\"V900\",\"r\":0,\"d\":{\"gem\":0,\"g\":0,\"nfc\":0,\"bl\":[],\"pl\":[]}}";
        }
        if ("V845".equals(req)) {
            return "{\"i\":\"V845\",\"r\":0,\"d\":{\"oi\":\"" + pendingOrder + "\"}}";
        }
        if ("V912".equals(req)) {
            return "{\"i\":\"V912\",\"r\":0,\"d\":{\"pdi\":\"" + pendingSku + "\",\"s\":1,\"on\":\"" + pendingOrder + "\",\"ol\":[]}}";
        }
        if ("V913".equals(req)) {
            return "{\"i\":\"V913\",\"r\":0,\"d\":{\"on\":\"" + pendingOrder + "\",\"pdi\":\"" + pendingSku + "\",\"oi\":0,\"ntc\":0,\"bl\":[]}}";
        }
        return "{\"i\":\"" + req + "\",\"r\":0,\"d\":{}}";
    }

    // Injects a small floating "离线钻石商店" bar above the game. Pure reflection so no
    // android.jar is needed at compile time. Each button starts a real TWPurchase.RequestPay
    // flow; BaseProxy auto-approves it and the baked V912 stub credits the gems natively.
    public static void installUi(Object activity) {
        if (uiInstalled || activity == null) {
            return;
        }
        uiInstalled = true;
        try {
            Class<?> actCls = Class.forName("android.app.Activity");
            Class<?> ctxCls = Class.forName("android.content.Context");
            Class<?> viewCls = Class.forName("android.view.View");
            Class<?> vgCls = Class.forName("android.view.ViewGroup");
            Class<?> vpCls = Class.forName("android.view.ViewGroup$LayoutParams");
            Class<?> linCls = Class.forName("android.widget.LinearLayout");
            Class<?> txtCls = Class.forName("android.widget.TextView");
            Class<?> btnCls = Class.forName("android.widget.Button");
            Class<?> flpCls = Class.forName("android.widget.FrameLayout$LayoutParams");
            Class<?> llpCls = Class.forName("android.widget.LinearLayout$LayoutParams");
            Class<?> lsnCls = Class.forName("android.view.View$OnClickListener");
            Class<?> winCls = Class.forName("android.view.Window");

            Object bar = linCls.getConstructor(ctxCls).newInstance(activity);
            linCls.getMethod("setOrientation", int.class).invoke(bar, Integer.valueOf(0));
            linCls.getMethod("setGravity", int.class).invoke(bar, Integer.valueOf(16));
            viewCls.getMethod("setPadding", int.class, int.class, int.class, int.class).invoke(bar, 14, 6, 14, 6);
            viewCls.getMethod("setBackgroundColor", int.class).invoke(bar, 0xCC143311);

            Object label = txtCls.getConstructor(ctxCls).newInstance(activity);
            txtCls.getMethod("setText", CharSequence.class).invoke(label, "离线钻石商店");
            txtCls.getMethod("setTextColor", int.class).invoke(label, 0xFFFFF2A8);
            txtCls.getMethod("setTextSize", int.class, float.class).invoke(label, 2, 15.0f);
            viewCls.getMethod("setPadding", int.class, int.class, int.class, int.class).invoke(label, 10, 0, 10, 0);
            vgCls.getMethod("addView", viewCls).invoke(bar, label);

            addBuyButton(activity, bar, linCls, llpCls, btnCls, txtCls, viewCls, vgCls, vpCls, lsnCls, "20钻", "com.popcap.ios.chs.PVZ2.diamonds3");
            addBuyButton(activity, bar, linCls, llpCls, btnCls, txtCls, viewCls, vgCls, vpCls, lsnCls, "105钻", "com.popcap.ios.chs.PVZ2.diamonds4");
            addBuyButton(activity, bar, linCls, llpCls, btnCls, txtCls, viewCls, vgCls, vpCls, lsnCls, "215钻", "com.popcap.ios.chs.PVZ2.diamonds5");
            addBuyButton(activity, bar, linCls, llpCls, btnCls, txtCls, viewCls, vgCls, vpCls, lsnCls, "330钻", "com.popcap.ios.chs.PVZ2.diamonds6");

            Object lp = flpCls.getConstructor(int.class, int.class, int.class).newInstance(-2, -2, 49);
            Object win = actCls.getMethod("getWindow").invoke(activity);
            Object decor = winCls.getMethod("getDecorView").invoke(win);
            vgCls.getMethod("addView", viewCls, vpCls).invoke(decor, bar, lp);
            System.out.println("OFFLINEPAY ui installed");
        } catch (Throwable t) {
            System.out.println("OFFLINEPAY ui error " + t);
        }
    }

    private static void addBuyButton(final Object activity, Object bar, Class<?> linCls, Class<?> llpCls, Class<?> btnCls, Class<?> txtCls, Class<?> viewCls, Class<?> vgCls, Class<?> vpCls, Class<?> lsnCls, String text, final String sku) throws Exception {
        final Object btn = btnCls.getConstructor(Class.forName("android.content.Context")).newInstance(activity);
        txtCls.getMethod("setText", CharSequence.class).invoke(btn, text);
        txtCls.getMethod("setTextSize", int.class, float.class).invoke(btn, 2, 14.0f);
        btnCls.getMethod("setAllCaps", boolean.class).invoke(btn, Boolean.FALSE);
        btnCls.getMethod("setMinWidth", int.class).invoke(btn, 0);
        btnCls.getMethod("setMinimumWidth", int.class).invoke(btn, 0);
        btnCls.getMethod("setMinHeight", int.class).invoke(btn, 0);
        btnCls.getMethod("setMinimumHeight", int.class).invoke(btn, 0);
        viewCls.getMethod("setPadding", int.class, int.class, int.class, int.class).invoke(btn, 12, 2, 12, 2);
        Object listener = java.lang.reflect.Proxy.newProxyInstance(lsnCls.getClassLoader(), new Class<?>[]{lsnCls}, new java.lang.reflect.InvocationHandler() {
            public Object invoke(Object proxy, java.lang.reflect.Method method, Object[] args) {
                if ("onClick".equals(method.getName())) {
                    startPurchase(activity, sku);
                    return null;
                }
                if ("hashCode".equals(method.getName())) {
                    return Integer.valueOf(System.identityHashCode(proxy));
                }
                if ("equals".equals(method.getName())) {
                    return Boolean.valueOf(proxy == args[0]);
                }
                return "buy-" + sku;
            }
        });
        viewCls.getMethod("setOnClickListener", lsnCls).invoke(btn, listener);
        Object lp = llpCls.getConstructor(int.class, int.class).newInstance(-2, -2);
        vgCls.getMethod("addView", viewCls, vpCls).invoke(bar, btn, lp);
    }

    public static void prepare(Object activity) {
        try {
            Class<?> ctxCls = Class.forName("android.content.Context");
            ctxCls.getMethod("deleteDatabase", String.class).invoke(activity, "TW_OFFLINE_RECORD");
        } catch (Throwable t) {
        }
    }

    private static void startPurchase(Object activity, String sku) {
        try {
            String order = "OFFLINE" + System.currentTimeMillis();
            pendingSku = sku;
            pendingOrder = order;
            Class<?> tpCls = Class.forName("com.popcap.pvz2cthddev.TWPurchase");
            Object tp = tpCls.getMethod("instance").invoke(null);
            if (tp == null) {
                showToast(activity, "支付组件未初始化，请稍后重试");
                return;
            }
            long ptr = 0L;
            try {
                java.lang.reflect.Field f = tpCls.getField("mNativeDriverPtr");
                f.setAccessible(true);
                ptr = f.getLong(tp);
            } catch (Throwable t) {
            }
            try {
                tpCls.getMethod("FirePaymentComplete", long.class, int.class, String.class, String.class).invoke(tp, Long.valueOf(ptr), Integer.valueOf(0), order, "unknown");
                showToast(activity, "购买成功：" + sku + "（离线直通）");
                System.out.println("OFFLINEPAY fired ptr=" + ptr + " sku=" + sku + " order=" + order);
            } catch (Throwable t) {
                printStackTrace(t);
                try {
                    tpCls.getMethod("RequestPay", String.class, String.class).invoke(tp, sku, order);
                    System.out.println("OFFLINEPAY fallback RequestPay sku=" + sku);
                } catch (Throwable t2) {
                    printStackTrace(t2);
                    showToast(activity, "购买失败: " + t2);
                }
            }
        } catch (Throwable t) {
            printStackTrace(t);
            showToast(activity, "购买失败: " + t);
        }
    }

    private static void printStackTrace(Throwable t) {
        try {
            Throwable c = t;
            if (c instanceof java.lang.reflect.InvocationTargetException && ((java.lang.reflect.InvocationTargetException) c).getCause() != null) {
                c = ((java.lang.reflect.InvocationTargetException) c).getCause();
            }
            java.io.StringWriter sw = new java.io.StringWriter();
            c.printStackTrace(new java.io.PrintWriter(sw));
            System.out.println("OFFLINEPAY stack " + sw.toString());
        } catch (Throwable ignore) {
        }
    }

    private static void showToast(Object activity, String text) {
        try {
            Class<?> ctxCls = Class.forName("android.content.Context");
            Class<?> toastCls = Class.forName("android.widget.Toast");
            Object toast = toastCls.getMethod("makeText", ctxCls, CharSequence.class, int.class).invoke(null, activity, text, Integer.valueOf(0));
            toastCls.getMethod("show").invoke(toast);
        } catch (Throwable t) {
        }
    }
}
