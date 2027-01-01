# -*- coding: utf-8 -*-
import io, sys
sys.stdout.reconfigure(encoding='utf-8', errors='replace')
jp = r'tools/helper_java/com/popcap/pvz2cthddev/OfflineHttpStub.java'
src = open(jp, encoding='utf-8').read()

# 1) replace debugBody + readOverride block with observeBody + pending fields helper
start = src.index('    // Debug-only helper: logs request bodies')
end = src.index('    // 0 = pending / no response')
new_block = '''    private static volatile String pendingSku = "com.popcap.ios.chs.PVZ2.diamonds3";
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

'''
src = src[:start] + new_block + src[end:]

# 2) remove override read in bodyFor
old = '''        if (k == 1) {
            String ov = readOverride(req);
            if (ov != null) {
                if (ov.startsWith("RAW:")) {
                    return ov.substring(4).getBytes(StandardCharsets.UTF_8);
                }
                return encryptEnvelope(req, ov).getBytes(StandardCharsets.UTF_8);
            }
            if ("I4".equals(req)) {'''
new = '''        if (k == 1) {
            if ("I4".equals(req)) {'''
assert old in src
src = src.replace(old, new)

old2 = '''            String plain = "{\\"i\\":\\"" + req + "\\",\\"r\\":0,\\"d\\":{}}";
            return encryptEnvelope(req, plain).getBytes(StandardCharsets.UTF_8);'''
new2 = '''            String plain = cloudPlain(req);
            return encryptEnvelope(req, plain).getBytes(StandardCharsets.UTF_8);'''
assert old2 in src, 'default plain not found'
src = src.replace(old2, new2)

# 3) append cloudPlain + UI + purchase methods before final closing brace
assert src.rstrip().endswith('}')
idx = src.rstrip().rfind('}')
add = r'''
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
            linCls.getMethod("addView", viewCls).invoke(bar, label);

            addBuyButton(activity, bar, linCls, llpCls, btnCls, txtCls, viewCls, vgCls, lsnCls, "20钻", "com.popcap.ios.chs.PVZ2.diamonds3");
            addBuyButton(activity, bar, linCls, llpCls, btnCls, txtCls, viewCls, vgCls, lsnCls, "105钻", "com.popcap.ios.chs.PVZ2.diamonds4");
            addBuyButton(activity, bar, linCls, llpCls, btnCls, txtCls, viewCls, vgCls, lsnCls, "215钻", "com.popcap.ios.chs.PVZ2.diamonds5");
            addBuyButton(activity, bar, linCls, llpCls, btnCls, txtCls, viewCls, vgCls, lsnCls, "330钻", "com.popcap.ios.chs.PVZ2.diamonds6");

            Object lp = flpCls.getConstructor(int.class, int.class, int.class).newInstance(-2, -2, 49);
            Object win = actCls.getMethod("getWindow").invoke(activity);
            Object decor = winCls.getMethod("getDecorView").invoke(win);
            vgCls.getMethod("addView", viewCls, vgCls).invoke(decor, bar, lp);
            System.out.println("OFFLINEPAY ui installed");
        } catch (Throwable t) {
            System.out.println("OFFLINEPAY ui error " + t);
        }
    }

    private static void addBuyButton(final Object activity, Object bar, Class<?> linCls, Class<?> llpCls, Class<?> btnCls, Class<?> txtCls, Class<?> viewCls, Class<?> vgCls, Class<?> lsnCls, String text, final String sku) throws Exception {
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
        linCls.getMethod("addView", viewCls, vgCls).invoke(bar, btn, lp);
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
            tpCls.getMethod("RequestPay", String.class, String.class).invoke(tp, sku, order);
            showToast(activity, "正在购买 " + sku + "（离线秒到账）");
            System.out.println("OFFLINEPAY request sku=" + sku + " order=" + order);
        } catch (Throwable t) {
            System.out.println("OFFLINEPAY error " + t);
            showToast(activity, "购买失败: " + t);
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
'''
src = src[:idx] + add + src[idx:]
open(jp, 'w', encoding='utf-8', newline='\n').write(src)
print('java patched, length', len(src))

# smali patches
sp = r'work/apktool_src/smali/com/popcap/pvz2cthddev/SexyAppActivity.smali'
s = open(sp, encoding='utf-8').read()
if 'OfflineHttpStub;->installUi' not in s:
    old = '''    invoke-super {p0, p1}, Lcom/popcap/pvz2cthddev/SexyAppFrameworkActivity;->onCreate(Landroid/os/Bundle;)V

    return-void'''
    new = '''    invoke-super {p0, p1}, Lcom/popcap/pvz2cthddev/SexyAppFrameworkActivity;->onCreate(Landroid/os/Bundle;)V

    invoke-static {p0}, Lcom/popcap/pvz2cthddev/OfflineHttpStub;->installUi(Ljava/lang/Object;)V

    return-void'''
    assert old in s, 'onCreate anchor not found'
    s = s.replace(old, new, 1)
    open(sp, 'w', encoding='utf-8', newline='\n').write(s)
    print('SexyAppActivity patched')

tp = r'work/apktool_src/smali/com/popcap/pvz2cthddev/AndroidHttpTransaction.smali'
t = open(tp, encoding='utf-8').read()
if 'OfflineHttpStub;->debugBody' in t:
    t = t.replace('''    # DEBUG_BODY_LOG (temporary; remove in final build)
    invoke-static {p1}, Lcom/popcap/pvz2cthddev/OfflineHttpStub;->debugBody([B)V''', '''    invoke-static {p1}, Lcom/popcap/pvz2cthddev/OfflineHttpStub;->observeBody([B)V''')
    open(tp, 'w', encoding='utf-8', newline='\n').write(t)
    print('AndroidHttpTransaction patched')
elif 'OfflineHttpStub;->observeBody' in t:
    print('AndroidHttpTransaction already patched')
else:
    print('WARN: debugBody call not found')
