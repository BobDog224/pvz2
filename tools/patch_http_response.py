import re
path = r'work/apktool_src/smali/com/popcap/pvz2cthddev/AndroidHttpTransaction.smali'
text = open(path, encoding='utf-8', newline='').read()
nl = '\r\n' if '\r\n' in text else '\n'

def body(s):
    return s.replace('\n', nl)

def repl(text, sig, new):
    pat = re.compile(r'(?ms)^\.method\s+' + re.escape(sig) + r'[ \t]*\r?\n.*?^\.end method[ \t]*(?:\r?\n|$)')
    found = pat.findall(text)
    if len(found) != 1:
        raise SystemExit(f'{sig}: matches={len(found)}')
    return pat.sub(lambda m: body(new), text, count=1)

# Add request-key field after mErrorCode.
field_line = '.field private volatile mErrorCode:Ljava/lang/String;'
if 'mReqKey' not in text:
    assert field_line in text
    text = text.replace(field_line, field_line + nl + '.field private mReqKey:Ljava/lang/String;', 1)

text = repl(text, 'public SetRequestHeader(Ljava/lang/String;Ljava/lang/String;)V', """.method public SetRequestHeader(Ljava/lang/String;Ljava/lang/String;)V
    .locals 2

    iget-object v0, p0, Lcom/popcap/pvz2cthddev/AndroidHttpTransaction;->mConnection:Ljava/net/HttpURLConnection;

    invoke-virtual {v0, p1, p2}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    if-eqz p1, :cond_0

    const-string v1, "req"

    invoke-virtual {v1, p1}, Ljava/lang/String;->equalsIgnoreCase(Ljava/lang/String;)Z

    move-result v1

    if-eqz v1, :cond_0

    iput-object p2, p0, Lcom/popcap/pvz2cthddev/AndroidHttpTransaction;->mReqKey:Ljava/lang/String;

    :cond_0
    return-void
.end method
""")

text = repl(text, 'public run()V', """.method public run()V
    .locals 3

    iget-object v0, p0, Lcom/popcap/pvz2cthddev/AndroidHttpTransaction;->mReqKey:Ljava/lang/String;

    invoke-static {v0}, Lcom/popcap/pvz2cthddev/OfflineHttpStub;->bodyFor(Ljava/lang/String;)[B

    move-result-object v0

    if-nez v0, :cond_0

    return-void

    :cond_0
    invoke-direct {p0}, Lcom/popcap/pvz2cthddev/AndroidHttpTransaction;->FireReceivedResponse()V

    const/4 v1, 0x0

    array-length v2, v0

    invoke-direct {p0, v0, v2}, Lcom/popcap/pvz2cthddev/AndroidHttpTransaction;->FireReceivedData([BI)V

    invoke-direct {p0}, Lcom/popcap/pvz2cthddev/AndroidHttpTransaction;->FireTransactionComplete()V

    return-void
.end method
""")

text = repl(text, 'public GetStatusCode()I', """.method public GetStatusCode()I
    .locals 1

    iget-object v0, p0, Lcom/popcap/pvz2cthddev/AndroidHttpTransaction;->mReqKey:Ljava/lang/String;

    invoke-static {v0}, Lcom/popcap/pvz2cthddev/OfflineHttpStub;->status(Ljava/lang/String;)I

    move-result v0

    return v0
.end method
""")

text = repl(text, 'public GetStatusLine()Ljava/lang/String;', """.method public GetStatusLine()Ljava/lang/String;
    .locals 1

    iget-object v0, p0, Lcom/popcap/pvz2cthddev/AndroidHttpTransaction;->mReqKey:Ljava/lang/String;

    invoke-static {v0}, Lcom/popcap/pvz2cthddev/OfflineHttpStub;->reason(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    return-object v0
.end method
""")

text = repl(text, 'public GetResponseLength()I', """.method public GetResponseLength()I
    .locals 1

    iget-object v0, p0, Lcom/popcap/pvz2cthddev/AndroidHttpTransaction;->mReqKey:Ljava/lang/String;

    invoke-static {v0}, Lcom/popcap/pvz2cthddev/OfflineHttpStub;->length(Ljava/lang/String;)I

    move-result v0

    return v0
.end method
""")

text = repl(text, 'public GetResponseHeader(Ljava/lang/String;)Ljava/lang/String;', """.method public GetResponseHeader(Ljava/lang/String;)Ljava/lang/String;
    .locals 1

    iget-object v0, p0, Lcom/popcap/pvz2cthddev/AndroidHttpTransaction;->mReqKey:Ljava/lang/String;

    invoke-static {v0}, Lcom/popcap/pvz2cthddev/OfflineHttpStub;->contentType(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    return-object v0
.end method
""")

open(path, 'w', encoding='utf-8', newline='').write(text)
print('patched AndroidHttpTransaction for canned I4/V245 responses')
