# -*- coding: utf-8 -*-
import sys
sys.stdout.reconfigure(encoding='utf-8', errors='replace')
jp = r'tools/helper_java/com/popcap/pvz2cthddev/OfflineHttpStub.java'
s = open(jp, encoding='utf-8').read()
old_start = s.index('    private static void startPurchase(Object activity, String sku) {')
old_end = s.index('    private static void showToast(Object activity, String text) {')
new_fn = r'''    public static void prepare(Object activity) {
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
                java.lang.reflect.Field f = tpCls.getDeclaredField("mNativeDriverPtr");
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

'''
s = s[:old_start] + new_fn + s[old_end:]
open(jp, 'w', encoding='utf-8', newline='\n').write(s)
print('helper startPurchase patched')

sp = r'work/apktool_src/smali/com/popcap/pvz2cthddev/SexyAppActivity.smali'
x = open(sp, encoding='utf-8').read()
if 'OfflineHttpStub;->prepare' not in x:
    old = '''    .line 78
    invoke-static {p0}, Lcom/talkweb/twOfflineSdk/TwOfflineSDK;->onCreate(Landroid/app/Activity;)V'''
    new = '''    invoke-static {p0}, Lcom/popcap/pvz2cthddev/OfflineHttpStub;->prepare(Ljava/lang/Object;)V

    .line 78
    invoke-static {p0}, Lcom/talkweb/twOfflineSdk/TwOfflineSDK;->onCreate(Landroid/app/Activity;)V'''
    assert old in x
    x = x.replace(old, new, 1)
    open(sp, 'w', encoding='utf-8', newline='\n').write(x)
    print('prepare hook added')
else:
    print('prepare hook already present')
