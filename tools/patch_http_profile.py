import re
path = r'work/apktool_src/smali/com/popcap/pvz2cthddev/AndroidHttpTransaction.smali'
text = open(path, encoding='utf-8', newline='').read()
nl = '\r\n' if '\r\n' in text else '\n'
def body(s): return s.replace('\n', nl)
def repl(text, sig, new):
    pat = re.compile(r'(?ms)^\.method\s+' + re.escape(sig) + r'[ \t]*\r?\n.*?^\.end method[ \t]*(?:\r?\n|$)')
    n = len(pat.findall(text))
    if n != 1: raise SystemExit(f'{sig}: {n}')
    return pat.sub(lambda m: body(new), text, count=1)
if 'mUrl' not in text:
    anchor = '.field private mReqKey:Ljava/lang/String;'
    text = text.replace(anchor, anchor + nl + '.field private mUrl:Ljava/lang/String;', 1)
# store p4 (url) early in constructor, before p4 gets reused for header names
anchor = '    invoke-direct {p0}, Ljava/lang/Object;-><init>()V'
if 'iput-object p4, p0, Lcom/popcap/pvz2cthddev/AndroidHttpTransaction;->mUrl:Ljava/lang/String;' not in text:
    assert anchor in text
    text = text.replace(anchor, anchor + nl + nl + '    iput-object p4, p0, Lcom/popcap/pvz2cthddev/AndroidHttpTransaction;->mUrl:Ljava/lang/String;', 1)
text = repl(text, 'public run()V', """.method public run()V
    .locals 3

    iget-object v0, p0, Lcom/popcap/pvz2cthddev/AndroidHttpTransaction;->mUrl:Ljava/lang/String;

    iget-object v1, p0, Lcom/popcap/pvz2cthddev/AndroidHttpTransaction;->mReqKey:Ljava/lang/String;

    invoke-static {v0, v1}, Lcom/popcap/pvz2cthddev/OfflineHttpStub;->bodyFor(Ljava/lang/String;Ljava/lang/String;)[B

    move-result-object v2

    if-nez v2, :cond_0

    return-void

    :cond_0
    invoke-direct {p0}, Lcom/popcap/pvz2cthddev/AndroidHttpTransaction;->FireReceivedResponse()V

    const/4 v0, 0x0

    array-length v1, v2

    invoke-direct {p0, v2, v1}, Lcom/popcap/pvz2cthddev/AndroidHttpTransaction;->FireReceivedData([BI)V

    invoke-direct {p0}, Lcom/popcap/pvz2cthddev/AndroidHttpTransaction;->FireTransactionComplete()V

    return-void
.end method
""")
for sig, hname, ret, rtype in [
    ('public GetStatusCode()I', 'status', 'return v0', 'I'),
    ('public GetStatusLine()Ljava/lang/String;', 'reason', 'return-object v0', 'Ljava/lang/String;'),
    ('public GetResponseLength()I', 'length', 'return v0', 'I'),
    ('public GetResponseHeader(Ljava/lang/String;)Ljava/lang/String;', 'contentType', 'return-object v0', 'Ljava/lang/String;'),
]:
    text = repl(text, sig, f""".method {sig}
    .locals 2

    iget-object v0, p0, Lcom/popcap/pvz2cthddev/AndroidHttpTransaction;->mUrl:Ljava/lang/String;

    iget-object v1, p0, Lcom/popcap/pvz2cthddev/AndroidHttpTransaction;->mReqKey:Ljava/lang/String;

    invoke-static {{v0, v1}}, Lcom/popcap/pvz2cthddev/OfflineHttpStub;->{hname}(Ljava/lang/String;Ljava/lang/String;){rtype}

    move-result-object v0

    {ret}
.end method
""")
# Fix non-object returns for int methods.
text = text.replace("""    invoke-static {v0, v1}, Lcom/popcap/pvz2cthddev/OfflineHttpStub;->status(Ljava/lang/String;Ljava/lang/String;)I

    move-result-object v0

    return v0""", """    invoke-static {v0, v1}, Lcom/popcap/pvz2cthddev/OfflineHttpStub;->status(Ljava/lang/String;Ljava/lang/String;)I

    move-result v0

    return v0""")
text = text.replace("""    invoke-static {v0, v1}, Lcom/popcap/pvz2cthddev/OfflineHttpStub;->length(Ljava/lang/String;Ljava/lang/String;)I

    move-result-object v0

    return v0""", """    invoke-static {v0, v1}, Lcom/popcap/pvz2cthddev/OfflineHttpStub;->length(Ljava/lang/String;Ljava/lang/String;)I

    move-result v0

    return v0""")
open(path, 'w', encoding='utf-8', newline='').write(text)
print('patched HTTP bridge to pass URL and handle profile responses')
