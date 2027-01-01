import re
path = r'work/apktool_src/smali/com/popcap/pvz2cthddev/AndroidHttpTransaction.smali'
text = open(path, encoding='utf-8', newline='').read()
sig = 'public run()V'
body = """.method public run()V
    .locals 2

    const-wide/16 v0, 0x3a98

    :try_start_0
    invoke-static {v0, v1}, Ljava/lang/Thread;->sleep(J)V
    :try_end_0
    .catch Ljava/lang/InterruptedException; {:try_start_0 .. :try_end_0} :catch_0

    :goto_0
    const-string v0, "OFFLINE_STUB"

    iput-object v0, p0, Lcom/popcap/pvz2cthddev/AndroidHttpTransaction;->mErrorCode:Ljava/lang/String;

    invoke-direct {p0}, Lcom/popcap/pvz2cthddev/AndroidHttpTransaction;->FireTransactionError()V

    return-void

    :catch_0
    move-exception v0

    goto :goto_0
.end method
"""
pat = re.compile(r'(?ms)^\.method\s+public run\(\)V[ \t]*\r?\n.*?^\.end method[ \t]*(?:\r?\n|$)')
assert len(pat.findall(text)) == 1, len(pat.findall(text))
text = pat.sub(lambda m: body.replace('\n', '\r\n' if '\r\n' in text else '\n'), text, count=1)
open(path, 'w', encoding='utf-8', newline='').write(text)
print('patched AndroidHttpTransaction.run')
