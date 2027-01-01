.class public Lcom/talkweb/twOfflineSdk/tools/BuryingPointUtil;
.super Ljava/lang/Object;
.source "BuryingPointUtil.java"


# static fields
.field private static UserInfo_key:Ljava/lang/String; = "10998"

.field private static create_time:Ljava/lang/String; = null

.field private static current_time:Ljava/lang/String; = null

.field private static formattedTime:Ljava/lang/String; = null

.field private static key:Ljava/lang/String; = "10999"

.field private static payKey:Ljava/lang/String; = "10996"

.field private static randomString:Ljava/lang/String; = null

.field private static secretKey:Ljava/lang/String; = "b065a09a9ac7854578b96615a609eb5f"

.field private static tiemSpace:D

.field private static timestamp:Ljava/lang/Long;


# direct methods
.method static constructor <clinit>()V
    .locals 0

    return-void
.end method

.method public constructor <init>()V
    .locals 0

    .line 25
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method public static BuryingPoin(Landroid/app/Activity;Ljava/lang/String;)V
    .locals 0

    return-void
.end method

.method public static BuryingPoinexit(Landroid/app/Activity;Ljava/lang/String;Lcom/talkweb/twOfflineSdk/callback/HttpTaskCallback;)V
    .locals 0

    return-void
.end method

.method private static RandomString()V
    .locals 6

    .line 120
    sget-object v0, Lcom/talkweb/twOfflineSdk/tools/BuryingPointUtil;->randomString:Ljava/lang/String;

    if-eqz v0, :cond_0

    const-string v1, ""

    invoke-virtual {v0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_2

    .line 122
    :cond_0
    new-instance v0, Ljava/security/SecureRandom;

    invoke-direct {v0}, Ljava/security/SecureRandom;-><init>()V

    const/16 v1, 0xa

    .line 124
    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2, v1}, Ljava/lang/StringBuilder;-><init>(I)V

    const/4 v3, 0x0

    :goto_0
    if-ge v3, v1, :cond_1

    const/16 v4, 0x3e

    .line 126
    invoke-virtual {v0, v4}, Ljava/security/SecureRandom;->nextInt(I)I

    move-result v4

    const-string v5, "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789"

    .line 127
    invoke-virtual {v5, v4}, Ljava/lang/String;->charAt(I)C

    move-result v4

    invoke-virtual {v2, v4}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;

    add-int/lit8 v3, v3, 0x1

    goto :goto_0

    .line 129
    :cond_1
    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    sput-object v0, Lcom/talkweb/twOfflineSdk/tools/BuryingPointUtil;->randomString:Ljava/lang/String;

    :cond_2
    return-void
.end method

.method public static UserInfoToTga(Landroid/app/Activity;)V
    .locals 0

    return-void
.end method

.method private static getDataTime()V
    .locals 4

    .line 114
    new-instance v0, Ljava/text/SimpleDateFormat;

    const-string v1, "yyyy-MM-dd HH:mm:ss"

    invoke-direct {v0, v1}, Ljava/text/SimpleDateFormat;-><init>(Ljava/lang/String;)V

    .line 115
    new-instance v1, Ljava/util/Date;

    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v2

    invoke-direct {v1, v2, v3}, Ljava/util/Date;-><init>(J)V

    invoke-virtual {v0, v1}, Ljava/text/SimpleDateFormat;->format(Ljava/util/Date;)Ljava/lang/String;

    move-result-object v0

    sput-object v0, Lcom/talkweb/twOfflineSdk/tools/BuryingPointUtil;->current_time:Ljava/lang/String;

    .line 116
    new-instance v0, Ljava/text/SimpleDateFormat;

    const-string v1, "yyyy-MM-dd"

    invoke-direct {v0, v1}, Ljava/text/SimpleDateFormat;-><init>(Ljava/lang/String;)V

    .line 117
    new-instance v1, Ljava/util/Date;

    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v2

    invoke-direct {v1, v2, v3}, Ljava/util/Date;-><init>(J)V

    invoke-virtual {v0, v1}, Ljava/text/SimpleDateFormat;->format(Ljava/util/Date;)Ljava/lang/String;

    move-result-object v0

    sput-object v0, Lcom/talkweb/twOfflineSdk/tools/BuryingPointUtil;->create_time:Ljava/lang/String;

    return-void
.end method

.method public static payFlow(Landroid/content/Context;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V
    .locals 0

    return-void
.end method

.method private static timeStamp()V
    .locals 6

    .line 100
    sget-object v0, Lcom/talkweb/twOfflineSdk/tools/BuryingPointUtil;->timestamp:Ljava/lang/Long;

    const-string v1, "yyyy-MM-dd HH:mm:ss"

    const-wide/16 v2, 0x3e8

    if-eqz v0, :cond_1

    const-string v4, ""

    invoke-virtual {v0, v4}, Ljava/lang/Long;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_0

    goto :goto_0

    .line 105
    :cond_0
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v4

    div-long/2addr v4, v2

    invoke-static {v4, v5}, Ljava/lang/Long;->valueOf(J)Ljava/lang/Long;

    move-result-object v0

    .line 106
    new-instance v2, Ljava/text/SimpleDateFormat;

    invoke-direct {v2, v1}, Ljava/text/SimpleDateFormat;-><init>(Ljava/lang/String;)V

    .line 107
    new-instance v1, Ljava/util/Date;

    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v3

    invoke-direct {v1, v3, v4}, Ljava/util/Date;-><init>(J)V

    invoke-virtual {v2, v1}, Ljava/text/SimpleDateFormat;->format(Ljava/util/Date;)Ljava/lang/String;

    move-result-object v1

    sput-object v1, Lcom/talkweb/twOfflineSdk/tools/BuryingPointUtil;->formattedTime:Ljava/lang/String;

    .line 108
    invoke-virtual {v0}, Ljava/lang/Long;->longValue()J

    move-result-wide v1

    sget-object v3, Lcom/talkweb/twOfflineSdk/tools/BuryingPointUtil;->timestamp:Ljava/lang/Long;

    invoke-virtual {v3}, Ljava/lang/Long;->longValue()J

    move-result-wide v3

    sub-long/2addr v1, v3

    long-to-double v1, v1

    sput-wide v1, Lcom/talkweb/twOfflineSdk/tools/BuryingPointUtil;->tiemSpace:D

    .line 109
    sput-object v0, Lcom/talkweb/twOfflineSdk/tools/BuryingPointUtil;->timestamp:Ljava/lang/Long;

    goto :goto_1

    .line 101
    :cond_1
    :goto_0
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v4

    div-long/2addr v4, v2

    invoke-static {v4, v5}, Ljava/lang/Long;->valueOf(J)Ljava/lang/Long;

    move-result-object v0

    sput-object v0, Lcom/talkweb/twOfflineSdk/tools/BuryingPointUtil;->timestamp:Ljava/lang/Long;

    .line 102
    new-instance v0, Ljava/text/SimpleDateFormat;

    invoke-direct {v0, v1}, Ljava/text/SimpleDateFormat;-><init>(Ljava/lang/String;)V

    .line 103
    new-instance v1, Ljava/util/Date;

    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v2

    invoke-direct {v1, v2, v3}, Ljava/util/Date;-><init>(J)V

    invoke-virtual {v0, v1}, Ljava/text/SimpleDateFormat;->format(Ljava/util/Date;)Ljava/lang/String;

    move-result-object v0

    sput-object v0, Lcom/talkweb/twOfflineSdk/tools/BuryingPointUtil;->formattedTime:Ljava/lang/String;

    :goto_1
    return-void
.end method
