.class public Lcom/talkweb/twutil/TgaPointUtil;
.super Ljava/lang/Object;
.source "TgaPointUtil.java"


# static fields
.field public static final BEHAVIOR_BIND_PHONE:I = 0x2

.field public static final BEHAVIOR_CHANGE_PHONE:I = 0x3

.field public static final BEHAVIOR_LOCKED:I = 0x7

.field public static final BEHAVIOR_SET_PASSWORD:I = 0x4

.field public static final BEHAVIOR_SWITCH:I = 0x1

.field public static final BEHAVIOR_VERIFY_RESULT:I = 0x6

.field private static final TAG:Ljava/lang/String; = "TgaPointUtil"

.field private static create_time:Ljava/lang/String; = null

.field private static current_time:Ljava/lang/String; = null

.field private static formattedTime:Ljava/lang/String; = null

.field private static mChanelId:Ljava/lang/String; = null

.field private static randomString:Ljava/lang/String; = null

.field private static volatile sApiClient:Lcom/talkweb/network/ApiClient; = null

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

    .line 39
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method public static BuryingPoin(Landroid/app/Activity;Ljava/lang/String;Lcom/talkweb/network/ApiCallback;)V
    .locals 0

    return-void
.end method

.method private static RandomString()V
    .locals 6

    .line 239
    sget-object v0, Lcom/talkweb/twutil/TgaPointUtil;->randomString:Ljava/lang/String;

    if-eqz v0, :cond_0

    const-string v1, ""

    invoke-virtual {v0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_2

    .line 241
    :cond_0
    new-instance v0, Ljava/security/SecureRandom;

    invoke-direct {v0}, Ljava/security/SecureRandom;-><init>()V

    const/16 v1, 0xa

    .line 243
    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2, v1}, Ljava/lang/StringBuilder;-><init>(I)V

    const/4 v3, 0x0

    :goto_0
    if-ge v3, v1, :cond_1

    const/16 v4, 0x3e

    .line 245
    invoke-virtual {v0, v4}, Ljava/security/SecureRandom;->nextInt(I)I

    move-result v4

    const-string v5, "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789"

    .line 246
    invoke-virtual {v5, v4}, Ljava/lang/String;->charAt(I)C

    move-result v4

    invoke-virtual {v2, v4}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;

    add-int/lit8 v3, v3, 0x1

    goto :goto_0

    .line 248
    :cond_1
    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    sput-object v0, Lcom/talkweb/twutil/TgaPointUtil;->randomString:Ljava/lang/String;

    :cond_2
    return-void
.end method

.method public static UserInfoFormTga(Landroid/app/Activity;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V
    .locals 0

    return-void
.end method

.method private static defaultTgaCallback()Lcom/talkweb/network/ApiCallback;
    .locals 1
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()",
            "Lcom/talkweb/network/ApiCallback<",
            "Ljava/lang/Object;",
            ">;"
        }
    .end annotation

    .line 85
    new-instance v0, Lcom/talkweb/twutil/TgaPointUtil$1;

    invoke-direct {v0}, Lcom/talkweb/twutil/TgaPointUtil$1;-><init>()V

    return-object v0
.end method

.method private static getApiClient()Lcom/talkweb/network/ApiClient;
    .locals 4

    .line 62
    sget-object v0, Lcom/talkweb/twutil/TgaPointUtil;->sApiClient:Lcom/talkweb/network/ApiClient;

    if-nez v0, :cond_1

    .line 64
    const-class v1, Lcom/talkweb/twutil/TgaPointUtil;

    monitor-enter v1

    .line 65
    :try_start_0
    sget-object v0, Lcom/talkweb/twutil/TgaPointUtil;->sApiClient:Lcom/talkweb/network/ApiClient;

    if-nez v0, :cond_0

    .line 67
    new-instance v0, Lcom/talkweb/network/config/NetworkConfig$Builder;

    invoke-direct {v0}, Lcom/talkweb/network/config/NetworkConfig$Builder;-><init>()V

    const-string v2, "https://pvz2androidtga.talkyun.com.cn/"

    .line 68
    invoke-virtual {v0, v2}, Lcom/talkweb/network/config/NetworkConfig$Builder;->baseUrl(Ljava/lang/String;)Lcom/talkweb/network/config/NetworkConfig$Builder;

    move-result-object v0

    const/4 v2, 0x0

    .line 69
    invoke-virtual {v0, v2}, Lcom/talkweb/network/config/NetworkConfig$Builder;->enableLogging(Z)Lcom/talkweb/network/config/NetworkConfig$Builder;

    move-result-object v0

    .line 70
    invoke-virtual {v0, v2}, Lcom/talkweb/network/config/NetworkConfig$Builder;->retryCount(I)Lcom/talkweb/network/config/NetworkConfig$Builder;

    move-result-object v0

    const-string v2, ""

    .line 71
    invoke-virtual {v0, v2}, Lcom/talkweb/network/config/NetworkConfig$Builder;->secret(Ljava/lang/String;)Lcom/talkweb/network/config/NetworkConfig$Builder;

    move-result-object v0

    .line 72
    invoke-virtual {v0}, Lcom/talkweb/network/config/NetworkConfig$Builder;->build()Lcom/talkweb/network/config/NetworkConfig;

    move-result-object v0

    .line 73
    new-instance v2, Lcom/talkweb/network/ApiClient;

    invoke-static {v0}, Lcom/talkweb/network/factory/OkHttpClientFactory;->create(Lcom/talkweb/network/config/NetworkConfig;)Lcom/talkweb/network/factory/NativeHttpEngine;

    move-result-object v3

    invoke-direct {v2, v3, v0}, Lcom/talkweb/network/ApiClient;-><init>(Lcom/talkweb/network/factory/NativeHttpEngine;Lcom/talkweb/network/config/NetworkConfig;)V

    .line 74
    sput-object v2, Lcom/talkweb/twutil/TgaPointUtil;->sApiClient:Lcom/talkweb/network/ApiClient;

    move-object v0, v2

    .line 76
    :cond_0
    monitor-exit v1

    goto :goto_0

    :catchall_0
    move-exception v0

    monitor-exit v1
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    throw v0

    :cond_1
    :goto_0
    return-object v0
.end method

.method private static getDataTime()V
    .locals 4

    .line 232
    new-instance v0, Ljava/text/SimpleDateFormat;

    const-string v1, "yyyy-MM-dd HH:mm:ss"

    invoke-direct {v0, v1}, Ljava/text/SimpleDateFormat;-><init>(Ljava/lang/String;)V

    .line 233
    new-instance v1, Ljava/util/Date;

    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v2

    invoke-direct {v1, v2, v3}, Ljava/util/Date;-><init>(J)V

    invoke-virtual {v0, v1}, Ljava/text/SimpleDateFormat;->format(Ljava/util/Date;)Ljava/lang/String;

    move-result-object v0

    sput-object v0, Lcom/talkweb/twutil/TgaPointUtil;->current_time:Ljava/lang/String;

    .line 234
    new-instance v0, Ljava/text/SimpleDateFormat;

    const-string v1, "yyyy-MM-dd"

    invoke-direct {v0, v1}, Ljava/text/SimpleDateFormat;-><init>(Ljava/lang/String;)V

    .line 235
    new-instance v1, Ljava/util/Date;

    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v2

    invoke-direct {v1, v2, v3}, Ljava/util/Date;-><init>(J)V

    invoke-virtual {v0, v1}, Ljava/text/SimpleDateFormat;->format(Ljava/util/Date;)Ljava/lang/String;

    move-result-object v0

    sput-object v0, Lcom/talkweb/twutil/TgaPointUtil;->create_time:Ljava/lang/String;

    return-void
.end method

.method public static payFlow(Landroid/content/Context;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V
    .locals 0

    return-void
.end method

.method public static reportBindPhone(Landroid/app/Activity;Ljava/lang/String;)V
    .locals 0

    return-void
.end method

.method public static reportChangePhone(Landroid/app/Activity;Ljava/lang/String;)V
    .locals 0

    return-void
.end method

.method public static reportLocked(Landroid/app/Activity;Ljava/lang/String;)V
    .locals 0

    return-void
.end method

.method public static reportSetPassword(Landroid/app/Activity;Ljava/lang/String;)V
    .locals 0

    return-void
.end method

.method public static reportSwitch(Landroid/app/Activity;Ljava/lang/String;)V
    .locals 0

    return-void
.end method

.method public static reportVerifyResult(Landroid/app/Activity;Ljava/lang/String;)V
    .locals 0

    return-void
.end method

.method public static secondLockFormTga(Landroid/app/Activity;ILjava/lang/String;)V
    .locals 0

    return-void
.end method

.method private static timeStamp()V
    .locals 6

    .line 217
    sget-object v0, Lcom/talkweb/twutil/TgaPointUtil;->timestamp:Ljava/lang/Long;

    const-string v1, "yyyy-MM-dd HH:mm:ss"

    const-wide/16 v2, 0x3e8

    if-eqz v0, :cond_1

    const-string v4, ""

    invoke-virtual {v0, v4}, Ljava/lang/Long;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_0

    goto :goto_0

    .line 222
    :cond_0
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v4

    div-long/2addr v4, v2

    invoke-static {v4, v5}, Ljava/lang/Long;->valueOf(J)Ljava/lang/Long;

    move-result-object v0

    .line 223
    new-instance v2, Ljava/text/SimpleDateFormat;

    invoke-direct {v2, v1}, Ljava/text/SimpleDateFormat;-><init>(Ljava/lang/String;)V

    .line 224
    new-instance v1, Ljava/util/Date;

    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v3

    invoke-direct {v1, v3, v4}, Ljava/util/Date;-><init>(J)V

    invoke-virtual {v2, v1}, Ljava/text/SimpleDateFormat;->format(Ljava/util/Date;)Ljava/lang/String;

    move-result-object v1

    sput-object v1, Lcom/talkweb/twutil/TgaPointUtil;->formattedTime:Ljava/lang/String;

    .line 225
    invoke-virtual {v0}, Ljava/lang/Long;->longValue()J

    move-result-wide v1

    sget-object v3, Lcom/talkweb/twutil/TgaPointUtil;->timestamp:Ljava/lang/Long;

    invoke-virtual {v3}, Ljava/lang/Long;->longValue()J

    move-result-wide v3

    sub-long/2addr v1, v3

    long-to-double v1, v1

    sput-wide v1, Lcom/talkweb/twutil/TgaPointUtil;->tiemSpace:D

    .line 226
    sput-object v0, Lcom/talkweb/twutil/TgaPointUtil;->timestamp:Ljava/lang/Long;

    goto :goto_1

    .line 218
    :cond_1
    :goto_0
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v4

    div-long/2addr v4, v2

    invoke-static {v4, v5}, Ljava/lang/Long;->valueOf(J)Ljava/lang/Long;

    move-result-object v0

    sput-object v0, Lcom/talkweb/twutil/TgaPointUtil;->timestamp:Ljava/lang/Long;

    .line 219
    new-instance v0, Ljava/text/SimpleDateFormat;

    invoke-direct {v0, v1}, Ljava/text/SimpleDateFormat;-><init>(Ljava/lang/String;)V

    .line 220
    new-instance v1, Ljava/util/Date;

    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v2

    invoke-direct {v1, v2, v3}, Ljava/util/Date;-><init>(J)V

    invoke-virtual {v0, v1}, Ljava/text/SimpleDateFormat;->format(Ljava/util/Date;)Ljava/lang/String;

    move-result-object v0

    sput-object v0, Lcom/talkweb/twutil/TgaPointUtil;->formattedTime:Ljava/lang/String;

    :goto_1
    return-void
.end method
