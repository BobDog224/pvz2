.class public Lcom/popcap/pvz2cthddev/AndroidHttpTransaction;
.super Ljava/lang/Object;
.source "AndroidHttpTransaction.java"

# interfaces
.implements Ljava/lang/Runnable;


# instance fields
.field private mConnection:Ljava/net/HttpURLConnection;

.field private volatile mErrorCode:Ljava/lang/String;
.field private mReqKey:Ljava/lang/String;
.field private mUrl:Ljava/lang/String;

.field private mNativeTransaction:J

.field private mRequestBody:[B

.field private mThread:Ljava/lang/Thread;


# direct methods
.method public constructor <init>(JLjava/lang/String;Ljava/lang/String;)V
    .locals 2
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;,
            Ljava/net/MalformedURLException;
        }
    .end annotation

    .line 24
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p4, p0, Lcom/popcap/pvz2cthddev/AndroidHttpTransaction;->mUrl:Ljava/lang/String;

    .line 20
    const-string v0, ""

    iput-object v0, p0, Lcom/popcap/pvz2cthddev/AndroidHttpTransaction;->mErrorCode:Ljava/lang/String;

    .line 25
    const-string v0, "AndroidHttpTransaction( \"%s\", \"%s\" )\n"

    filled-new-array {p3, p4}, [Ljava/lang/Object;

    move-result-object v1

    invoke-static {v0, v1}, Ljava/lang/String;->format(Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v0

    const-string v1, "AndroidHttpTransaction.java"

    invoke-static {v1, v0}, Landroid/util/Log;->v(Ljava/lang/String;Ljava/lang/String;)I

    .line 26
    iput-wide p1, p0, Lcom/popcap/pvz2cthddev/AndroidHttpTransaction;->mNativeTransaction:J

    .line 27
    new-instance p1, Ljava/net/URL;

    invoke-direct {p1, p4}, Ljava/net/URL;-><init>(Ljava/lang/String;)V

    invoke-virtual {p1}, Ljava/net/URL;->openConnection()Ljava/net/URLConnection;

    move-result-object p1

    check-cast p1, Ljava/net/HttpURLConnection;

    iput-object p1, p0, Lcom/popcap/pvz2cthddev/AndroidHttpTransaction;->mConnection:Ljava/net/HttpURLConnection;

    .line 29
    invoke-static {}, Ljava/lang/System;->getProperties()Ljava/util/Properties;

    move-result-object p1

    const-string p2, "http.agent"

    invoke-virtual {p1, p2}, Ljava/util/Properties;->getProperty(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    .line 30
    iget-object p2, p0, Lcom/popcap/pvz2cthddev/AndroidHttpTransaction;->mConnection:Ljava/net/HttpURLConnection;

    const-string p4, "User-Agent"

    invoke-virtual {p2, p4, p1}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    .line 31
    iget-object p1, p0, Lcom/popcap/pvz2cthddev/AndroidHttpTransaction;->mConnection:Ljava/net/HttpURLConnection;

    invoke-virtual {p1, p3}, Ljava/net/HttpURLConnection;->setRequestMethod(Ljava/lang/String;)V

    .line 32
    iget-object p1, p0, Lcom/popcap/pvz2cthddev/AndroidHttpTransaction;->mConnection:Ljava/net/HttpURLConnection;

    const/4 p2, 0x1

    invoke-virtual {p1, p2}, Ljava/net/HttpURLConnection;->setDoInput(Z)V

    return-void
.end method

.method private declared-synchronized FireReceivedData([BI)V
    .locals 4

    const-string v0, "FireReceivedData():"

    monitor-enter p0

    .line 153
    :try_start_0
    const-string v1, "AndroidHttpTransaction.java"

    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2, v0}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v2, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v2, ":"

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-static {}, Ljava/lang/Thread;->currentThread()Ljava/lang/Thread;

    move-result-object v2

    invoke-virtual {v2}, Ljava/lang/Thread;->getName()Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v2, ", nativePtr:"

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    iget-wide v2, p0, Lcom/popcap/pvz2cthddev/AndroidHttpTransaction;->mNativeTransaction:J

    invoke-virtual {v0, v2, v3}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-static {v1, v0}, Landroid/util/Log;->v(Ljava/lang/String;Ljava/lang/String;)I

    .line 154
    iget-wide v0, p0, Lcom/popcap/pvz2cthddev/AndroidHttpTransaction;->mNativeTransaction:J

    const-wide/16 v2, 0x0

    cmp-long v2, v2, v0

    if-eqz v2, :cond_0

    .line 156
    invoke-virtual {p0, v0, v1, p1, p2}, Lcom/popcap/pvz2cthddev/AndroidHttpTransaction;->HttpReceivedData(J[BI)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 158
    :cond_0
    monitor-exit p0

    return-void

    :catchall_0
    move-exception p1

    monitor-exit p0

    throw p1
.end method

.method private declared-synchronized FireReceivedResponse()V
    .locals 4

    const-string v0, "FireReceivedResponse():"

    monitor-enter p0

    .line 144
    :try_start_0
    const-string v1, "AndroidHttpTransaction.java"

    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2, v0}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v2, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v2, ":"

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-static {}, Ljava/lang/Thread;->currentThread()Ljava/lang/Thread;

    move-result-object v2

    invoke-virtual {v2}, Ljava/lang/Thread;->getName()Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v2, ", nativePtr:"

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    iget-wide v2, p0, Lcom/popcap/pvz2cthddev/AndroidHttpTransaction;->mNativeTransaction:J

    invoke-virtual {v0, v2, v3}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-static {v1, v0}, Landroid/util/Log;->v(Ljava/lang/String;Ljava/lang/String;)I

    .line 145
    iget-wide v0, p0, Lcom/popcap/pvz2cthddev/AndroidHttpTransaction;->mNativeTransaction:J

    const-wide/16 v2, 0x0

    cmp-long v2, v2, v0

    if-eqz v2, :cond_0

    .line 147
    invoke-virtual {p0, v0, v1}, Lcom/popcap/pvz2cthddev/AndroidHttpTransaction;->HttpReceivedResponse(J)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 149
    :cond_0
    monitor-exit p0

    return-void

    :catchall_0
    move-exception v0

    monitor-exit p0

    throw v0
.end method

.method private declared-synchronized FireTransactionComplete()V
    .locals 4

    const-string v0, "FireTransactionComplete():"

    monitor-enter p0

    .line 162
    :try_start_0
    const-string v1, "AndroidHttpTransaction.java"

    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2, v0}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v2, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v2, ":"

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-static {}, Ljava/lang/Thread;->currentThread()Ljava/lang/Thread;

    move-result-object v2

    invoke-virtual {v2}, Ljava/lang/Thread;->getName()Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v2, ", nativePtr:"

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    iget-wide v2, p0, Lcom/popcap/pvz2cthddev/AndroidHttpTransaction;->mNativeTransaction:J

    invoke-virtual {v0, v2, v3}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-static {v1, v0}, Landroid/util/Log;->v(Ljava/lang/String;Ljava/lang/String;)I

    .line 163
    iget-wide v0, p0, Lcom/popcap/pvz2cthddev/AndroidHttpTransaction;->mNativeTransaction:J

    const-wide/16 v2, 0x0

    cmp-long v2, v2, v0

    if-eqz v2, :cond_0

    .line 165
    invoke-virtual {p0, v0, v1}, Lcom/popcap/pvz2cthddev/AndroidHttpTransaction;->HttpTransactionComplete(J)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 167
    :cond_0
    monitor-exit p0

    return-void

    :catchall_0
    move-exception v0

    monitor-exit p0

    throw v0
.end method

.method private declared-synchronized FireTransactionError()V
    .locals 4

    const-string v0, "FireTransactionError():"

    monitor-enter p0

    .line 171
    :try_start_0
    const-string v1, "AndroidHttpTransaction.java"

    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2, v0}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v2, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v2, ":"

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-static {}, Ljava/lang/Thread;->currentThread()Ljava/lang/Thread;

    move-result-object v2

    invoke-virtual {v2}, Ljava/lang/Thread;->getName()Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v2, ", nativePtr:"

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    iget-wide v2, p0, Lcom/popcap/pvz2cthddev/AndroidHttpTransaction;->mNativeTransaction:J

    invoke-virtual {v0, v2, v3}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-static {v1, v0}, Landroid/util/Log;->v(Ljava/lang/String;Ljava/lang/String;)I

    .line 172
    iget-wide v0, p0, Lcom/popcap/pvz2cthddev/AndroidHttpTransaction;->mNativeTransaction:J

    const-wide/16 v2, 0x0

    cmp-long v2, v2, v0

    if-eqz v2, :cond_0

    .line 174
    invoke-virtual {p0, v0, v1}, Lcom/popcap/pvz2cthddev/AndroidHttpTransaction;->HttpTransactionError(J)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 176
    :cond_0
    monitor-exit p0

    return-void

    :catchall_0
    move-exception v0

    monitor-exit p0

    throw v0
.end method

.method private static requestErrorCode(Ljava/lang/Throwable;)Ljava/lang/String;
    .locals 2

    const/4 v0, 0x0

    :goto_0
    if-eqz p0, :cond_1

    const/16 v1, 0x10

    if-ge v0, v1, :cond_1

    .line 121
    instance-of v1, p0, Ljava/net/SocketTimeoutException;

    if-eqz v1, :cond_0

    const-string p0, "REQUEST_TIMEOUT"

    return-object p0

    .line 122
    :cond_0
    invoke-virtual {p0}, Ljava/lang/Throwable;->getCause()Ljava/lang/Throwable;

    move-result-object p0

    add-int/lit8 v0, v0, 0x1

    goto :goto_0

    .line 124
    :cond_1
    const-string p0, "REQUEST_ERROR"

    return-object p0
.end method


# virtual methods
.method public GetErrorMessage()Ljava/lang/String;
    .locals 1

    .line 129
    iget-object v0, p0, Lcom/popcap/pvz2cthddev/AndroidHttpTransaction;->mErrorCode:Ljava/lang/String;

    return-object v0
.end method

.method public GetResponseHeader(Ljava/lang/String;)Ljava/lang/String;
    .locals 2

    iget-object v0, p0, Lcom/popcap/pvz2cthddev/AndroidHttpTransaction;->mUrl:Ljava/lang/String;

    iget-object v1, p0, Lcom/popcap/pvz2cthddev/AndroidHttpTransaction;->mReqKey:Ljava/lang/String;

    invoke-static {v0, v1}, Lcom/popcap/pvz2cthddev/OfflineHttpStub;->contentType(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    return-object v0
.end method

.method public GetResponseLength()I
    .locals 2

    iget-object v0, p0, Lcom/popcap/pvz2cthddev/AndroidHttpTransaction;->mUrl:Ljava/lang/String;

    iget-object v1, p0, Lcom/popcap/pvz2cthddev/AndroidHttpTransaction;->mReqKey:Ljava/lang/String;

    invoke-static {v0, v1}, Lcom/popcap/pvz2cthddev/OfflineHttpStub;->length(Ljava/lang/String;Ljava/lang/String;)I

    move-result v0

    return v0
.end method

.method public GetStatusCode()I
    .locals 2

    iget-object v0, p0, Lcom/popcap/pvz2cthddev/AndroidHttpTransaction;->mUrl:Ljava/lang/String;

    iget-object v1, p0, Lcom/popcap/pvz2cthddev/AndroidHttpTransaction;->mReqKey:Ljava/lang/String;

    invoke-static {v0, v1}, Lcom/popcap/pvz2cthddev/OfflineHttpStub;->status(Ljava/lang/String;Ljava/lang/String;)I

    move-result v0

    return v0
.end method

.method public GetStatusLine()Ljava/lang/String;
    .locals 2

    iget-object v0, p0, Lcom/popcap/pvz2cthddev/AndroidHttpTransaction;->mUrl:Ljava/lang/String;

    iget-object v1, p0, Lcom/popcap/pvz2cthddev/AndroidHttpTransaction;->mReqKey:Ljava/lang/String;

    invoke-static {v0, v1}, Lcom/popcap/pvz2cthddev/OfflineHttpStub;->reason(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    return-object v0
.end method

.method native HttpReceivedData(J[BI)V
.end method

.method native HttpReceivedResponse(J)V
.end method

.method native HttpTransactionCleanup(J)V
.end method

.method native HttpTransactionComplete(J)V
.end method

.method native HttpTransactionError(J)V
.end method

.method public Release()V
    .locals 4

    const-string v0, "Release():"

    .line 134
    monitor-enter p0

    .line 136
    :try_start_0
    const-string v1, "AndroidHttpTransaction.java"

    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2, v0}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v2, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v2, ":"

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-static {}, Ljava/lang/Thread;->currentThread()Ljava/lang/Thread;

    move-result-object v2

    invoke-virtual {v2}, Ljava/lang/Thread;->getName()Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v2, ", nativePtr:"

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    iget-wide v2, p0, Lcom/popcap/pvz2cthddev/AndroidHttpTransaction;->mNativeTransaction:J

    invoke-virtual {v0, v2, v3}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-static {v1, v0}, Landroid/util/Log;->v(Ljava/lang/String;Ljava/lang/String;)I

    .line 137
    iget-wide v0, p0, Lcom/popcap/pvz2cthddev/AndroidHttpTransaction;->mNativeTransaction:J

    invoke-virtual {p0, v0, v1}, Lcom/popcap/pvz2cthddev/AndroidHttpTransaction;->HttpTransactionCleanup(J)V

    const-wide/16 v0, 0x0

    .line 138
    iput-wide v0, p0, Lcom/popcap/pvz2cthddev/AndroidHttpTransaction;->mNativeTransaction:J

    .line 139
    monitor-exit p0

    return-void

    :catchall_0
    move-exception v0

    monitor-exit p0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    throw v0
.end method

.method public SetRequestBody([B)V
    .locals 1

    .line 42
    iput-object p1, p0, Lcom/popcap/pvz2cthddev/AndroidHttpTransaction;->mRequestBody:[B

    invoke-static {p1}, Lcom/popcap/pvz2cthddev/OfflineHttpStub;->observeBody([B)V

    .line 43
    iget-object p1, p0, Lcom/popcap/pvz2cthddev/AndroidHttpTransaction;->mConnection:Ljava/net/HttpURLConnection;

    const/4 v0, 0x1

    invoke-virtual {p1, v0}, Ljava/net/HttpURLConnection;->setDoOutput(Z)V

    return-void
.end method

.method public SetRequestHeader(Ljava/lang/String;Ljava/lang/String;)V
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

.method public SetTimeout(I)V
    .locals 1

    .line 49
    iget-object v0, p0, Lcom/popcap/pvz2cthddev/AndroidHttpTransaction;->mConnection:Ljava/net/HttpURLConnection;

    mul-int/lit16 p1, p1, 0x3e8

    div-int/lit8 p1, p1, 0x2

    invoke-virtual {v0, p1}, Ljava/net/HttpURLConnection;->setReadTimeout(I)V

    .line 50
    iget-object v0, p0, Lcom/popcap/pvz2cthddev/AndroidHttpTransaction;->mConnection:Ljava/net/HttpURLConnection;

    invoke-virtual {v0, p1}, Ljava/net/HttpURLConnection;->setConnectTimeout(I)V

    .line 52
    new-instance p1, Ljava/lang/StringBuilder;

    const-string v0, "SetTimeout():"

    invoke-direct {p1, v0}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {p1, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object p1

    const-string v0, ":"

    invoke-virtual {p1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-static {}, Ljava/lang/Thread;->currentThread()Ljava/lang/Thread;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/Thread;->getName()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {p1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    const-string v0, " connectTimeout = "

    invoke-virtual {p1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    iget-object v0, p0, Lcom/popcap/pvz2cthddev/AndroidHttpTransaction;->mConnection:Ljava/net/HttpURLConnection;

    invoke-virtual {v0}, Ljava/net/HttpURLConnection;->getConnectTimeout()I

    move-result v0

    invoke-virtual {p1, v0}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object p1

    const-string v0, ", readTimeout"

    invoke-virtual {p1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    iget-object v0, p0, Lcom/popcap/pvz2cthddev/AndroidHttpTransaction;->mConnection:Ljava/net/HttpURLConnection;

    invoke-virtual {v0}, Ljava/net/HttpURLConnection;->getReadTimeout()I

    move-result v0

    invoke-virtual {p1, v0}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    const-string v0, "AndroidHttpTransaction.java"

    invoke-static {v0, p1}, Landroid/util/Log;->v(Ljava/lang/String;Ljava/lang/String;)I

    return-void
.end method

.method public Start()V
    .locals 2

    .line 57
    new-instance v0, Ljava/lang/StringBuilder;

    const-string v1, "Start():"

    invoke-direct {v0, v1}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v0, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v1, ":"

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-static {}, Ljava/lang/Thread;->currentThread()Ljava/lang/Thread;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/Thread;->getName()Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    const-string v1, "AndroidHttpTransaction.java"

    invoke-static {v1, v0}, Landroid/util/Log;->v(Ljava/lang/String;Ljava/lang/String;)I

    .line 58
    new-instance v0, Ljava/lang/Thread;

    invoke-direct {v0, p0}, Ljava/lang/Thread;-><init>(Ljava/lang/Runnable;)V

    iput-object v0, p0, Lcom/popcap/pvz2cthddev/AndroidHttpTransaction;->mThread:Ljava/lang/Thread;

    .line 59
    invoke-virtual {v0}, Ljava/lang/Thread;->start()V

    return-void
.end method

.method public run()V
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
