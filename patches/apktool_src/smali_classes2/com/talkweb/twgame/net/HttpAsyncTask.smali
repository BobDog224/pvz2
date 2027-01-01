.class public Lcom/talkweb/twgame/net/HttpAsyncTask;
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
.field private callback:Lcom/talkweb/twgame/net/HttpTaskCallback;

.field private mapParam:Ljava/util/Map;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/Map<",
            "Ljava/lang/String;",
            "Ljava/lang/String;",
            ">;"
        }
    .end annotation
.end field

.field private param:Ljava/lang/String;


# direct methods
.method public constructor <init>(Ljava/lang/String;Lcom/talkweb/twgame/net/HttpTaskCallback;)V
    .locals 0

    .line 33
    invoke-direct {p0}, Landroid/os/AsyncTask;-><init>()V

    .line 34
    iput-object p1, p0, Lcom/talkweb/twgame/net/HttpAsyncTask;->param:Ljava/lang/String;

    .line 35
    iput-object p2, p0, Lcom/talkweb/twgame/net/HttpAsyncTask;->callback:Lcom/talkweb/twgame/net/HttpTaskCallback;

    return-void
.end method

.method public constructor <init>(Ljava/util/Map;Lcom/talkweb/twgame/net/HttpTaskCallback;)V
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/util/Map<",
            "Ljava/lang/String;",
            "Ljava/lang/String;",
            ">;",
            "Lcom/talkweb/twgame/net/HttpTaskCallback;",
            ")V"
        }
    .end annotation

    .line 39
    invoke-direct {p0}, Landroid/os/AsyncTask;-><init>()V

    .line 40
    iput-object p1, p0, Lcom/talkweb/twgame/net/HttpAsyncTask;->mapParam:Ljava/util/Map;

    .line 41
    iput-object p2, p0, Lcom/talkweb/twgame/net/HttpAsyncTask;->callback:Lcom/talkweb/twgame/net/HttpTaskCallback;

    return-void
.end method


# virtual methods
.method protected bridge synthetic doInBackground([Ljava/lang/Object;)Ljava/lang/Object;
    .locals 0

    .line 11
    check-cast p1, [Ljava/lang/Integer;

    invoke-virtual {p0, p1}, Lcom/talkweb/twgame/net/HttpAsyncTask;->doInBackground([Ljava/lang/Integer;)Ljava/lang/String;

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

    .line 11
    check-cast p1, Ljava/lang/String;

    invoke-virtual {p0, p1}, Lcom/talkweb/twgame/net/HttpAsyncTask;->onPostExecute(Ljava/lang/String;)V

    return-void
.end method

.method protected onPostExecute(Ljava/lang/String;)V
    .locals 1

    .line 78
    iget-object v0, p0, Lcom/talkweb/twgame/net/HttpAsyncTask;->callback:Lcom/talkweb/twgame/net/HttpTaskCallback;

    invoke-interface {v0, p1}, Lcom/talkweb/twgame/net/HttpTaskCallback;->responseData(Ljava/lang/String;)V

    return-void
.end method
