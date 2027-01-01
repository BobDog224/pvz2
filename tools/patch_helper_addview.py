import sys
sys.stdout.reconfigure(encoding='utf-8', errors='replace')
jp = r'tools/helper_java/com/popcap/pvz2cthddev/OfflineHttpStub.java'
s = open(jp, encoding='utf-8').read()
s = s.replace('Class<?> vgCls = Class.forName("android.view.ViewGroup");', 'Class<?> vgCls = Class.forName("android.view.ViewGroup");\n            Class<?> vpCls = Class.forName("android.view.ViewGroup$LayoutParams");')
s = s.replace('linCls.getMethod("addView", viewCls).invoke(bar, label);', 'vgCls.getMethod("addView", viewCls, vpCls).invoke(bar, label, null);')
s = s.replace('linCls.getMethod("addView", viewCls, vgCls).invoke(bar, btn, lp);', 'vgCls.getMethod("addView", viewCls, vpCls).invoke(bar, btn, lp);')
s = s.replace('vgCls.getMethod("addView", viewCls, vgCls).invoke(decor, bar, lp);', 'vgCls.getMethod("addView", viewCls, vpCls).invoke(decor, bar, lp);')
# addBuyButton signature needs vpCls too
s = s.replace('private static void addBuyButton(final Object activity, Object bar, Class<?> linCls, Class<?> llpCls, Class<?> btnCls, Class<?> txtCls, Class<?> viewCls, Class<?> vgCls, Class<?> lsnCls, String text, final String sku) throws Exception {',
              'private static void addBuyButton(final Object activity, Object bar, Class<?> linCls, Class<?> llpCls, Class<?> btnCls, Class<?> txtCls, Class<?> viewCls, Class<?> vgCls, Class<?> vpCls, Class<?> lsnCls, String text, final String sku) throws Exception {')
s = s.replace('addBuyButton(activity, bar, linCls, llpCls, btnCls, txtCls, viewCls, vgCls, lsnCls, ', 'addBuyButton(activity, bar, linCls, llpCls, btnCls, txtCls, viewCls, vgCls, vpCls, lsnCls, ')
# addView for label: ViewGroup.addView(View, LayoutParams) with null might NPE; use addView(View) via ViewGroup? linear has addView(View). Use getMethod("addView", viewCls) on linCls
s = s.replace('vgCls.getMethod("addView", viewCls, vpCls).invoke(bar, label, null);', 'vgCls.getMethod("addView", viewCls).invoke(bar, label);')
# vgCls.getMethod("addView", viewCls) -> ViewGroup inherits? ViewGroup declares addView(View). yes
open(jp, 'w', encoding='utf-8', newline='\n').write(s)
print('patched addView')
