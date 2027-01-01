.class public Lcom/talkweb/twOfflineSdk/net/HttpAsyncTask;
.super Landroid/os/AsyncTask;
.source "HttpAsyncTask.java"


# annotations
.annotation system Ldalvik/annotation/Signature;
    value = {
        "Landroid/os/AsyncTask<",
        "Ljava/lang/Integer;",
        "Ljava/lang/Integer;",
        "Ljava/lang/String;",
        ">;"
    }
.end annotation


# instance fields
.field private callback:Lcom/talkweb/twOfflineSdk/callback/HttpTaskCallback;

.field private mapParam:Ljava/util/HashMap;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/HashMap<",
            "Ljava/lang/String;",
            "Ljava/lang/String;",
            ">;"
        }
    .end annotation
.end field

.field private stringParam:Ljava/lang/String;


# direct methods
.method public constructor <init>(Ljava/lang/String;Lcom/talkweb/twOfflineSdk/callback/HttpTaskCallback;)V
    .locals 0

    .line 37
    invoke-direct {p0}, Landroid/os/AsyncTask;-><init>()V

    .line 38
    iput-object p1, p0, Lcom/talkweb/twOfflineSdk/net/HttpAsyncTask;->stringParam:Ljava/lang/String;

    .line 39
    iput-object p2, p0, Lcom/talkweb/twOfflineSdk/net/HttpAsyncTask;->callback:Lcom/talkweb/twOfflineSdk/callback/HttpTaskCallback;

    return-void
.end method

.method public constructor <init>(Ljava/util/HashMap;Lcom/talkweb/twOfflineSdk/callback/HttpTaskCallback;)V
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/util/HashMap<",
            "Ljava/lang/String;",
            "Ljava/lang/String;",
            ">;",
            "Lcom/talkweb/twOfflineSdk/callback/HttpTaskCallback;",
            ")V"
        }
    .end annotation

    .line 44
    invoke-direct {p0}, Landroid/os/AsyncTask;-><init>()V

    .line 45
    iput-object p1, p0, Lcom/talkweb/twOfflineSdk/net/HttpAsyncTask;->mapParam:Ljava/util/HashMap;

    .line 46
    iput-object p2, p0, Lcom/talkweb/twOfflineSdk/net/HttpAsyncTask;->callback:Lcom/talkweb/twOfflineSdk/callback/HttpTaskCallback;

    return-void
.end method


# virtual methods
.method protected bridge synthetic doInBackground([Ljava/lang/Object;)Ljava/lang/Object;
    .locals 0

    .line 12
    check-cast p1, [Ljava/lang/Integer;

    invoke-virtual {p0, p1}, Lcom/talkweb/twOfflineSdk/net/HttpAsyncTask;->doInBackground([Ljava/lang/Integer;)Ljava/lang/String;

    move-result-object p1

    return-object p1
.end method

.method protected varargs doInBackground([Ljava/lang/Integer;)Ljava/lang/String;
    .locals 1

    const/4 v0, 0x0

    return-object v0
.end method

.method protected bridge synthetic onPostExecute(Ljava/lang/Object;)V
    .locals 0

    .line 12
    check-cast p1, Ljava/lang/String;

    invoke-virtual {p0, p1}, Lcom/talkweb/twOfflineSdk/net/HttpAsyncTask;->onPostExecute(Ljava/lang/String;)V

    return-void
.end method

.method protected onPostExecute(Ljava/lang/String;)V
    .locals 1

    .line 121
    iget-object v0, p0, Lcom/talkweb/twOfflineSdk/net/HttpAsyncTask;->callback:Lcom/talkweb/twOfflineSdk/callback/HttpTaskCallback;

    invoke-interface {v0, p1}, Lcom/talkweb/twOfflineSdk/callback/HttpTaskCallback;->responseData(Ljava/lang/String;)V

    return-void
.end method
