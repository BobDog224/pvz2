.class public Lcom/popcap/pvz2cthddev/AndroidHttpProxy;
.super Ljava/lang/Object;
.source "AndroidHttpProxy.java"


# instance fields
.field private final NET_NOT_REACHABLE:I

.field private final NET_REACHABILITY_UNKNOWN:I

.field private final NET_REACHABLE_ETHERNET:I

.field private final NET_REACHABLE_WIFI:I

.field private final NET_REACHABLE_WWAN:I

.field private mConnectivityManager:Landroid/net/ConnectivityManager;


# direct methods
.method public constructor <init>(Landroid/content/Context;)V
    .locals 1

    .line 13
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    const/4 v0, 0x0

    .line 56
    iput v0, p0, Lcom/popcap/pvz2cthddev/AndroidHttpProxy;->NET_NOT_REACHABLE:I

    const/4 v0, 0x1

    .line 57
    iput v0, p0, Lcom/popcap/pvz2cthddev/AndroidHttpProxy;->NET_REACHABLE_WWAN:I

    const/4 v0, 0x2

    .line 58
    iput v0, p0, Lcom/popcap/pvz2cthddev/AndroidHttpProxy;->NET_REACHABLE_WIFI:I

    const/4 v0, 0x3

    .line 59
    iput v0, p0, Lcom/popcap/pvz2cthddev/AndroidHttpProxy;->NET_REACHABILITY_UNKNOWN:I

    const/4 v0, 0x4

    .line 60
    iput v0, p0, Lcom/popcap/pvz2cthddev/AndroidHttpProxy;->NET_REACHABLE_ETHERNET:I

    .line 14
    const-string v0, "connectivity"

    invoke-virtual {p1, v0}, Landroid/content/Context;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;

    move-result-object p1

    check-cast p1, Landroid/net/ConnectivityManager;

    iput-object p1, p0, Lcom/popcap/pvz2cthddev/AndroidHttpProxy;->mConnectivityManager:Landroid/net/ConnectivityManager;

    .line 15
    invoke-virtual {p0}, Lcom/popcap/pvz2cthddev/AndroidHttpProxy;->LogNetworkInfo()V

    return-void
.end method


# virtual methods
.method public GetNetworkStatus()I
    .locals 1

    const/4 v0, 0x2

    return v0
.end method

.method LogNetworkInfo()V
    .locals 0

    return-void
.end method

.method public Shutdown()V
    .locals 0

    return-void
.end method

.method public Startup()Z
    .locals 1

    const/4 v0, 0x1

    return v0
.end method
