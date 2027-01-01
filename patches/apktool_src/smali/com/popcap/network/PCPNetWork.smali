.class public Lcom/popcap/network/PCPNetWork;
.super Ljava/lang/Object;
.source "PCPNetWork.java"


# static fields
.field public static sUrl:Ljava/lang/String;


# direct methods
.method static constructor <clinit>()V
    .locals 0

    return-void
.end method

.method public constructor <init>()V
    .locals 0

    .line 9
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method public static GetNetData(Ljava/util/Map;)Ljava/lang/String;
    .locals 1

    const-string v0, ""

    return-object v0
.end method

.method public static SetURl(Ljava/lang/String;)V
    .locals 0

    .line 23
    sput-object p0, Lcom/popcap/network/PCPNetWork;->sUrl:Ljava/lang/String;

    return-void
.end method
