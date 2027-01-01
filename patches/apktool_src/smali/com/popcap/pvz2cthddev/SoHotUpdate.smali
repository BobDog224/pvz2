.class final Lcom/popcap/pvz2cthddev/SoHotUpdate;
.super Ljava/lang/Object;
.source "SoHotUpdate.java"


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lcom/popcap/pvz2cthddev/SoHotUpdate$Patch;
    }
.end annotation


# static fields
.field private static final ACCEPT:I = 0x1

.field static final BACKGROUND:J = 0x0L

.field private static final CHECKING:J = -0x3L

.field private static final INSTALLED:J = -0x2L

.field private static final INSTALLING:J = -0x4L

.field private static final LIMIT:J = 0x10000000L

.field static final OCCUPIED:J = 0x1L

.field private static final PROGRESS:I = 0x5

.field static final READY:J = 0x2L

.field private static final RESTART:I = 0x3

.field private static final RESTARTING:J = -0x1L

.field private static final SKIP:I = 0x2

.field private static final STARTUP_COMPLETE:I = 0x4

.field private static final TAG:Ljava/lang/String; = "SoHotUpdate"

.field static final UI_STATE:I = 0x6

.field private static final ZIP:Ljava/lang/String; = "libSrc.so.zip"

.field private static instance:Lcom/popcap/pvz2cthddev/SoHotUpdate;

.field private static loaded:Z

.field private static volatile status:J


# instance fields
.field private final abi:Ljava/lang/String;

.field private final app:Landroid/content/Context;

.field private checkDeadline:J

.field private final code:J

.field private final dir:Ljava/io/File;

.field private final environment:Ljava/lang/String;

.field private installDeadline:J

.field private final key:Ljava/security/PublicKey;

.field private offer:Lcom/popcap/pvz2cthddev/SoHotUpdate$Patch;

.field private final prefs:Landroid/content/SharedPreferences;

.field private volatile progress:I

.field private restartDeadline:J

.field private runningHash:Ljava/lang/String;

.field private final url:Ljava/lang/String;

.field private final version:Ljava/lang/String;


# direct methods
.method public static synthetic $r8$lambda$A7ZQUeyrE7dZoZbDNNi23D0PndQ(Lcom/popcap/pvz2cthddev/SoHotUpdate;)V
    .locals 0

    invoke-direct {p0}, Lcom/popcap/pvz2cthddev/SoHotUpdate;->install()V

    return-void
.end method

.method public static synthetic $r8$lambda$cNSxEwAaTQbpLyCIC83sOj-NRo4(Lcom/popcap/pvz2cthddev/SoHotUpdate;Ljava/lang/String;)Lcom/popcap/pvz2cthddev/SoPatchDescriptor;
    .locals 0

    invoke-direct {p0, p1}, Lcom/popcap/pvz2cthddev/SoHotUpdate;->requestDescriptor(Ljava/lang/String;)Lcom/popcap/pvz2cthddev/SoPatchDescriptor;

    move-result-object p0

    return-object p0
.end method

.method public static synthetic $r8$lambda$r1ZEr9J4x9tz9T9O7GoAV0uenR4(Lcom/popcap/pvz2cthddev/SoHotUpdate;Ljava/lang/String;)Lcom/popcap/pvz2cthddev/SoHotUpdate$Patch;
    .locals 0

    invoke-direct {p0, p1}, Lcom/popcap/pvz2cthddev/SoHotUpdate;->verify(Ljava/lang/String;)Lcom/popcap/pvz2cthddev/SoHotUpdate$Patch;

    move-result-object p0

    return-object p0
.end method

.method public static synthetic $r8$lambda$vWjCC-93TYSZFRtQeiXVfMkfCQg(Lcom/popcap/pvz2cthddev/SoHotUpdate;Ljava/lang/String;Ljava/lang/String;)V
    .locals 0

    invoke-direct {p0, p1, p2}, Lcom/popcap/pvz2cthddev/SoHotUpdate;->saveDescriptor(Ljava/lang/String;Ljava/lang/String;)V

    return-void
.end method

.method public static synthetic $r8$lambda$yH3QknNTePLWDbPbGnWDgGnmOP4(Lcom/popcap/pvz2cthddev/SoHotUpdate;)V
    .locals 0

    invoke-direct {p0}, Lcom/popcap/pvz2cthddev/SoHotUpdate;->check()V

    return-void
.end method

.method private constructor <init>(Landroid/app/Activity;Ljava/lang/String;)V
    .locals 8
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 50
    const-string v0, "SoHotUpdate"

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 44
    const-string v1, ""

    iput-object v1, p0, Lcom/popcap/pvz2cthddev/SoHotUpdate;->runningHash:Ljava/lang/String;

    .line 51
    invoke-virtual {p1}, Landroid/app/Activity;->getApplicationContext()Landroid/content/Context;

    move-result-object p1

    iput-object p1, p0, Lcom/popcap/pvz2cthddev/SoHotUpdate;->app:Landroid/content/Context;

    .line 52
    iput-object p2, p0, Lcom/popcap/pvz2cthddev/SoHotUpdate;->abi:Ljava/lang/String;

    .line 53
    const-string v1, "shipping"

    iput-object v1, p0, Lcom/popcap/pvz2cthddev/SoHotUpdate;->environment:Ljava/lang/String;

    .line 55
    invoke-virtual {p1}, Landroid/content/Context;->getAssets()Landroid/content/res/AssetManager;

    move-result-object v2

    new-instance v3, Ljava/lang/StringBuilder;

    const-string v4, "so_patch/"

    invoke-direct {v3, v4}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v3, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    const-string v4, ".der"

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    invoke-virtual {v2, v3}, Landroid/content/res/AssetManager;->open(Ljava/lang/String;)Ljava/io/InputStream;

    move-result-object v2

    .line 56
    :try_start_0
    const-string v3, "RSA"

    invoke-static {v3}, Ljava/security/KeyFactory;->getInstance(Ljava/lang/String;)Ljava/security/KeyFactory;

    move-result-object v3

    new-instance v4, Ljava/security/spec/X509EncodedKeySpec;

    const/16 v5, 0x2000

    invoke-static {v2, v5}, Lcom/popcap/pvz2cthddev/SoHotUpdate;->readSmall(Ljava/io/InputStream;I)[B

    move-result-object v5

    invoke-direct {v4, v5}, Ljava/security/spec/X509EncodedKeySpec;-><init>([B)V

    invoke-virtual {v3, v4}, Ljava/security/KeyFactory;->generatePublic(Ljava/security/spec/KeySpec;)Ljava/security/PublicKey;

    move-result-object v3

    iput-object v3, p0, Lcom/popcap/pvz2cthddev/SoHotUpdate;->key:Ljava/security/PublicKey;
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    if-eqz v2, :cond_0

    .line 57
    invoke-virtual {v2}, Ljava/io/InputStream;->close()V

    .line 58
    :cond_0
    invoke-virtual {p1}, Landroid/content/Context;->getPackageManager()Landroid/content/pm/PackageManager;

    move-result-object v2

    invoke-virtual {p1}, Landroid/content/Context;->getPackageName()Ljava/lang/String;

    move-result-object v3

    const/4 v4, 0x0

    invoke-virtual {v2, v3, v4}, Landroid/content/pm/PackageManager;->getPackageInfo(Ljava/lang/String;I)Landroid/content/pm/PackageInfo;

    move-result-object v2

    .line 59
    iget-object v3, v2, Landroid/content/pm/PackageInfo;->versionName:Ljava/lang/String;

    iput-object v3, p0, Lcom/popcap/pvz2cthddev/SoHotUpdate;->version:Ljava/lang/String;

    if-eqz v3, :cond_7

    .line 60
    const-string v5, "[0-9]+([.][0-9]+){2}"

    invoke-virtual {v3, v5}, Ljava/lang/String;->matches(Ljava/lang/String;)Z

    move-result v5

    if-eqz v5, :cond_7

    .line 61
    sget v5, Landroid/os/Build$VERSION;->SDK_INT:I

    const/16 v6, 0x1c

    if-lt v5, v6, :cond_1

    invoke-virtual {v2}, Landroid/content/pm/PackageInfo;->getLongVersionCode()J

    move-result-wide v5

    goto :goto_0

    :cond_1
    iget v5, v2, Landroid/content/pm/PackageInfo;->versionCode:I

    int-to-long v5, v5

    :goto_0
    iput-wide v5, p0, Lcom/popcap/pvz2cthddev/SoHotUpdate;->code:J

    .line 62
    invoke-static {v1, p2, v3}, Lcom/popcap/pvz2cthddev/SoPatchArchive;->downloadRoot(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v7

    iput-object v7, p0, Lcom/popcap/pvz2cthddev/SoHotUpdate;->url:Ljava/lang/String;

    .line 64
    new-instance v7, Ljava/lang/StringBuilder;

    invoke-direct {v7}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v7, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v7, "x86_64"

    invoke-virtual {v7, p2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p2

    const-string v7, "-"

    if-eqz p2, :cond_2

    const-string p2, "-x86_64-"

    goto :goto_1

    :cond_2
    move-object p2, v7

    :goto_1
    invoke-virtual {v1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p2, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p2, v5, v6}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p2, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    iget-wide v1, v2, Landroid/content/pm/PackageInfo;->lastUpdateTime:J

    invoke-virtual {p2, v1, v2}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p2

    .line 66
    new-instance v1, Ljava/io/File;

    invoke-virtual {p1}, Landroid/content/Context;->getNoBackupFilesDir()Ljava/io/File;

    move-result-object v2

    new-instance v3, Ljava/lang/StringBuilder;

    const-string v5, "so-patches/"

    invoke-direct {v3, v5}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v3, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    invoke-direct {v1, v2, v3}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    iput-object v1, p0, Lcom/popcap/pvz2cthddev/SoHotUpdate;->dir:Ljava/io/File;

    .line 67
    invoke-virtual {v1}, Ljava/io/File;->isDirectory()Z

    move-result v2

    if-nez v2, :cond_4

    invoke-virtual {v1}, Ljava/io/File;->mkdirs()Z

    move-result v1

    if-eqz v1, :cond_3

    goto :goto_2

    :cond_3
    new-instance p1, Ljava/io/IOException;

    const-string p2, "private directory"

    invoke-direct {p1, p2}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw p1

    .line 68
    :cond_4
    :goto_2
    new-instance v1, Ljava/lang/StringBuilder;

    const-string v2, "so-patch-"

    invoke-direct {v1, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p2

    .line 69
    invoke-virtual {p1, p2, v4}, Landroid/content/Context;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object v1

    iput-object v1, p0, Lcom/popcap/pvz2cthddev/SoHotUpdate;->prefs:Landroid/content/SharedPreferences;

    .line 71
    :try_start_1
    new-instance v1, Ljava/io/File;

    invoke-virtual {p1}, Landroid/content/Context;->getDataDir()Ljava/io/File;

    move-result-object p1

    const-string v2, "shared_prefs"

    invoke-direct {v1, p1, v2}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    .line 72
    invoke-static {v1, p2}, Lcom/popcap/pvz2cthddev/SoPatchCleanup;->oldPreferenceNames(Ljava/io/File;Ljava/lang/String;)Ljava/util/Set;

    move-result-object p1

    invoke-interface {p1}, Ljava/util/Set;->iterator()Ljava/util/Iterator;

    move-result-object p1

    :cond_5
    :goto_3
    invoke-interface {p1}, Ljava/util/Iterator;->hasNext()Z

    move-result p2

    if-eqz p2, :cond_6

    invoke-interface {p1}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object p2

    check-cast p2, Ljava/lang/String;

    .line 73
    iget-object v1, p0, Lcom/popcap/pvz2cthddev/SoHotUpdate;->app:Landroid/content/Context;

    invoke-virtual {v1, p2}, Landroid/content/Context;->deleteSharedPreferences(Ljava/lang/String;)Z

    move-result v1

    if-nez v1, :cond_5

    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "could not delete "

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p2

    invoke-static {v0, p2}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_1
    .catch Ljava/lang/SecurityException; {:try_start_1 .. :try_end_1} :catch_0

    goto :goto_3

    :catch_0
    move-exception p1

    .line 76
    const-string p2, "old patch preferences cleanup skipped"

    invoke-static {v0, p2, p1}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    :cond_6
    return-void

    .line 60
    :cond_7
    new-instance p1, Ljava/io/IOException;

    const-string p2, "versionName"

    invoke-direct {p1, p2}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw p1

    :catchall_0
    move-exception p1

    if-eqz v2, :cond_8

    .line 55
    :try_start_2
    invoke-virtual {v2}, Ljava/io/InputStream;->close()V
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_1

    goto :goto_4

    :catchall_1
    move-exception p2

    invoke-virtual {p1, p2}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :cond_8
    :goto_4
    throw p1
.end method

.method private activeDigest()Ljava/lang/String;
    .locals 4
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 223
    iget-object v0, p0, Lcom/popcap/pvz2cthddev/SoHotUpdate;->runningHash:Ljava/lang/String;

    invoke-virtual {v0}, Ljava/lang/String;->isEmpty()Z

    move-result v0

    if-nez v0, :cond_0

    iget-object v0, p0, Lcom/popcap/pvz2cthddev/SoHotUpdate;->runningHash:Ljava/lang/String;

    return-object v0

    .line 224
    :cond_0
    iget-object v0, p0, Lcom/popcap/pvz2cthddev/SoHotUpdate;->prefs:Landroid/content/SharedPreferences;

    const-string v1, ""

    const-string v2, "apkSha256"

    invoke-interface {v0, v2, v1}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    .line 225
    invoke-virtual {v0}, Ljava/lang/String;->isEmpty()Z

    move-result v1

    if-nez v1, :cond_1

    return-object v0

    .line 227
    :cond_1
    new-instance v0, Ljava/io/File;

    iget-object v1, p0, Lcom/popcap/pvz2cthddev/SoHotUpdate;->app:Landroid/content/Context;

    invoke-virtual {v1}, Landroid/content/Context;->getApplicationInfo()Landroid/content/pm/ApplicationInfo;

    move-result-object v1

    iget-object v1, v1, Landroid/content/pm/ApplicationInfo;->nativeLibraryDir:Ljava/lang/String;

    const-string v3, "libSrc.so"

    invoke-direct {v0, v1, v3}, Ljava/io/File;-><init>(Ljava/lang/String;Ljava/lang/String;)V

    invoke-static {v0}, Lcom/popcap/pvz2cthddev/SoPatchArchive;->digest(Ljava/io/File;)Ljava/lang/String;

    move-result-object v0

    .line 228
    iget-object v1, p0, Lcom/popcap/pvz2cthddev/SoHotUpdate;->prefs:Landroid/content/SharedPreferences;

    invoke-interface {v1}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object v1

    invoke-interface {v1, v2, v0}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    move-result-object v1

    invoke-interface {v1}, Landroid/content/SharedPreferences$Editor;->apply()V

    return-object v0
.end method

.method private check()V
    .locals 11

    .line 258
    const-string v0, "SoHotUpdate"

    .line 0
    const-string v1, "available SO "

    const-string v2, "active SO matches "

    const-string v3, "bad-"

    const-string v4, "skipping check: "

    const/4 v5, 0x0

    .line 260
    :try_start_0
    iget-object v6, p0, Lcom/popcap/pvz2cthddev/SoHotUpdate;->prefs:Landroid/content/SharedPreferences;

    const-string v7, "descriptorETag"

    invoke-interface {v6, v7, v5}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v6

    iget-object v7, p0, Lcom/popcap/pvz2cthddev/SoHotUpdate;->prefs:Landroid/content/SharedPreferences;

    const-string v8, "descriptorBody"

    .line 261
    invoke-interface {v7, v8, v5}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v7

    new-instance v8, Lcom/popcap/pvz2cthddev/SoHotUpdate$$ExternalSyntheticLambda2;

    invoke-direct {v8, p0}, Lcom/popcap/pvz2cthddev/SoHotUpdate$$ExternalSyntheticLambda2;-><init>(Lcom/popcap/pvz2cthddev/SoHotUpdate;)V

    new-instance v9, Lcom/popcap/pvz2cthddev/SoHotUpdate$$ExternalSyntheticLambda3;

    invoke-direct {v9, p0}, Lcom/popcap/pvz2cthddev/SoHotUpdate$$ExternalSyntheticLambda3;-><init>(Lcom/popcap/pvz2cthddev/SoHotUpdate;)V

    new-instance v10, Lcom/popcap/pvz2cthddev/SoHotUpdate$$ExternalSyntheticLambda4;

    invoke-direct {v10, p0}, Lcom/popcap/pvz2cthddev/SoHotUpdate$$ExternalSyntheticLambda4;-><init>(Lcom/popcap/pvz2cthddev/SoHotUpdate;)V

    .line 260
    invoke-static {v6, v7, v8, v9, v10}, Lcom/popcap/pvz2cthddev/SoPatchDescriptor;->fetch(Ljava/lang/String;Ljava/lang/String;Lcom/popcap/pvz2cthddev/SoPatchDescriptor$Request;Lcom/popcap/pvz2cthddev/SoPatchDescriptor$Verifier;Ljava/util/function/BiConsumer;)Ljava/lang/Object;

    move-result-object v6

    check-cast v6, Lcom/popcap/pvz2cthddev/SoHotUpdate$Patch;

    if-nez v6, :cond_0

    .line 262
    const-string v1, "no patch for this APK (404)"

    invoke-static {v0, v1}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_1
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 273
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    invoke-static {v5}, Lcom/popcap/pvz2cthddev/SoHotUpdate;->finishCheck(Lcom/popcap/pvz2cthddev/SoHotUpdate$Patch;)V

    return-void

    .line 263
    :cond_0
    :try_start_1
    iget-object v7, p0, Lcom/popcap/pvz2cthddev/SoHotUpdate;->prefs:Landroid/content/SharedPreferences;

    new-instance v8, Ljava/lang/StringBuilder;

    invoke-direct {v8, v3}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    iget-object v3, v6, Lcom/popcap/pvz2cthddev/SoHotUpdate$Patch;->sha:Ljava/lang/String;

    invoke-virtual {v8, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    const/4 v8, 0x0

    invoke-interface {v7, v3, v8}, Landroid/content/SharedPreferences;->getBoolean(Ljava/lang/String;Z)Z

    move-result v3
    :try_end_1
    .catch Ljava/lang/Exception; {:try_start_1 .. :try_end_1} :catch_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    if-eqz v3, :cond_1

    .line 273
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    invoke-static {v5}, Lcom/popcap/pvz2cthddev/SoHotUpdate;->finishCheck(Lcom/popcap/pvz2cthddev/SoHotUpdate$Patch;)V

    return-void

    .line 264
    :cond_1
    :try_start_2
    iget-object v3, v6, Lcom/popcap/pvz2cthddev/SoHotUpdate$Patch;->sha:Ljava/lang/String;

    invoke-direct {p0}, Lcom/popcap/pvz2cthddev/SoHotUpdate;->activeDigest()Ljava/lang/String;

    move-result-object v7

    invoke-virtual {v3, v7}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3
    :try_end_2
    .catch Ljava/lang/Exception; {:try_start_2 .. :try_end_2} :catch_1
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    if-nez v3, :cond_2

    .line 266
    :try_start_3
    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2, v1}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    iget-object v1, v6, Lcom/popcap/pvz2cthddev/SoHotUpdate$Patch;->sha:Ljava/lang/String;

    invoke-virtual {v2, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-static {v0, v1}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_3
    .catch Ljava/lang/Exception; {:try_start_3 .. :try_end_3} :catch_0
    .catchall {:try_start_3 .. :try_end_3} :catchall_1

    goto :goto_0

    :catch_0
    move-exception v1

    goto :goto_1

    .line 268
    :cond_2
    :try_start_4
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    iget-object v2, v6, Lcom/popcap/pvz2cthddev/SoHotUpdate$Patch;->sha:Ljava/lang/String;

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-static {v0, v1}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_4
    .catch Ljava/lang/Exception; {:try_start_4 .. :try_end_4} :catch_1
    .catchall {:try_start_4 .. :try_end_4} :catchall_0

    move-object v6, v5

    .line 273
    :goto_0
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v0

    iget-wide v2, p0, Lcom/popcap/pvz2cthddev/SoHotUpdate;->checkDeadline:J

    cmp-long v0, v0, v2

    if-gtz v0, :cond_3

    goto :goto_2

    :catchall_0
    move-exception v0

    move-object v6, v5

    goto :goto_3

    :catch_1
    move-exception v1

    move-object v6, v5

    .line 271
    :goto_1
    :try_start_5
    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2, v4}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v2, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-static {v0, v1}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_1

    .line 273
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v0

    iget-wide v2, p0, Lcom/popcap/pvz2cthddev/SoHotUpdate;->checkDeadline:J

    cmp-long v0, v0, v2

    if-gtz v0, :cond_3

    :goto_2
    move-object v5, v6

    :cond_3
    invoke-static {v5}, Lcom/popcap/pvz2cthddev/SoHotUpdate;->finishCheck(Lcom/popcap/pvz2cthddev/SoHotUpdate$Patch;)V

    return-void

    :catchall_1
    move-exception v0

    :goto_3
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v1

    iget-wide v3, p0, Lcom/popcap/pvz2cthddev/SoHotUpdate;->checkDeadline:J

    cmp-long v1, v1, v3

    if-gtz v1, :cond_4

    move-object v5, v6

    :cond_4
    invoke-static {v5}, Lcom/popcap/pvz2cthddev/SoHotUpdate;->finishCheck(Lcom/popcap/pvz2cthddev/SoHotUpdate$Patch;)V

    .line 274
    throw v0
.end method

.method static declared-synchronized command(Lcom/popcap/pvz2cthddev/SexyAppFrameworkActivity;I)J
    .locals 12

    const-class v0, Lcom/popcap/pvz2cthddev/SoHotUpdate;

    monitor-enter v0

    .line 326
    :try_start_0
    sget-object v1, Lcom/popcap/pvz2cthddev/SoHotUpdate;->instance:Lcom/popcap/pvz2cthddev/SoHotUpdate;
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    const-wide/16 v2, 0x0

    if-nez v1, :cond_0

    monitor-exit v0

    return-wide v2

    .line 327
    :cond_0
    :try_start_1
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v4

    .line 328
    sget-wide v6, Lcom/popcap/pvz2cthddev/SoHotUpdate;->status:J

    const-wide/16 v8, -0x3

    cmp-long v1, v6, v8

    const-wide/16 v6, -0x1

    const-wide/16 v8, -0x4

    if-nez v1, :cond_1

    sget-object v1, Lcom/popcap/pvz2cthddev/SoHotUpdate;->instance:Lcom/popcap/pvz2cthddev/SoHotUpdate;

    iget-wide v10, v1, Lcom/popcap/pvz2cthddev/SoHotUpdate;->checkDeadline:J

    cmp-long v1, v4, v10

    if-gez v1, :cond_3

    :cond_1
    sget-wide v10, Lcom/popcap/pvz2cthddev/SoHotUpdate;->status:J

    cmp-long v1, v10, v8

    if-nez v1, :cond_2

    sget-object v1, Lcom/popcap/pvz2cthddev/SoHotUpdate;->instance:Lcom/popcap/pvz2cthddev/SoHotUpdate;

    iget-wide v10, v1, Lcom/popcap/pvz2cthddev/SoHotUpdate;->installDeadline:J

    cmp-long v1, v4, v10

    if-gez v1, :cond_3

    :cond_2
    sget-wide v10, Lcom/popcap/pvz2cthddev/SoHotUpdate;->status:J

    cmp-long v1, v10, v6

    if-nez v1, :cond_4

    sget-object v1, Lcom/popcap/pvz2cthddev/SoHotUpdate;->instance:Lcom/popcap/pvz2cthddev/SoHotUpdate;

    iget-wide v10, v1, Lcom/popcap/pvz2cthddev/SoHotUpdate;->restartDeadline:J

    cmp-long v1, v4, v10

    if-ltz v1, :cond_4

    .line 330
    :cond_3
    sput-wide v2, Lcom/popcap/pvz2cthddev/SoHotUpdate;->status:J

    :cond_4
    const/4 v1, 0x5

    if-ne p1, v1, :cond_5

    .line 331
    sget-object p0, Lcom/popcap/pvz2cthddev/SoHotUpdate;->instance:Lcom/popcap/pvz2cthddev/SoHotUpdate;

    iget p0, p0, Lcom/popcap/pvz2cthddev/SoHotUpdate;->progress:I
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    int-to-long p0, p0

    monitor-exit v0

    return-wide p0

    :cond_5
    const/4 v1, 0x1

    if-ne p1, v1, :cond_6

    .line 332
    :try_start_2
    sget-wide v10, Lcom/popcap/pvz2cthddev/SoHotUpdate;->status:J

    cmp-long v1, v10, v2

    if-lez v1, :cond_6

    .line 333
    sget-object p0, Lcom/popcap/pvz2cthddev/SoHotUpdate;->instance:Lcom/popcap/pvz2cthddev/SoHotUpdate;

    const-wide/32 v1, 0x2bf20

    add-long/2addr v4, v1

    iput-wide v4, p0, Lcom/popcap/pvz2cthddev/SoHotUpdate;->installDeadline:J

    .line 334
    sput-wide v8, Lcom/popcap/pvz2cthddev/SoHotUpdate;->status:J

    .line 335
    new-instance p0, Ljava/lang/Thread;

    sget-object p1, Lcom/popcap/pvz2cthddev/SoHotUpdate;->instance:Lcom/popcap/pvz2cthddev/SoHotUpdate;

    invoke-static {p1}, Ljava/util/Objects;->requireNonNull(Ljava/lang/Object;)Ljava/lang/Object;

    new-instance v1, Lcom/popcap/pvz2cthddev/SoHotUpdate$$ExternalSyntheticLambda0;

    invoke-direct {v1, p1}, Lcom/popcap/pvz2cthddev/SoHotUpdate$$ExternalSyntheticLambda0;-><init>(Lcom/popcap/pvz2cthddev/SoHotUpdate;)V

    const-string p1, "so-patch-install"

    invoke-direct {p0, v1, p1}, Ljava/lang/Thread;-><init>(Ljava/lang/Runnable;Ljava/lang/String;)V

    invoke-virtual {p0}, Ljava/lang/Thread;->start()V

    goto/16 :goto_1

    :cond_6
    const/4 v1, 0x2

    if-ne p1, v1, :cond_7

    .line 336
    sget-wide v8, Lcom/popcap/pvz2cthddev/SoHotUpdate;->status:J

    cmp-long v1, v8, v2

    if-lez v1, :cond_7

    .line 337
    sput-wide v2, Lcom/popcap/pvz2cthddev/SoHotUpdate;->status:J

    goto/16 :goto_1

    :cond_7
    const/4 v1, 0x3

    if-ne p1, v1, :cond_8

    .line 338
    sget-wide v1, Lcom/popcap/pvz2cthddev/SoHotUpdate;->status:J

    const-wide/16 v8, -0x2

    cmp-long v1, v1, v8

    if-nez v1, :cond_8

    .line 339
    sget-object p1, Lcom/popcap/pvz2cthddev/SoHotUpdate;->instance:Lcom/popcap/pvz2cthddev/SoHotUpdate;

    const-wide/16 v1, 0x3a98

    add-long/2addr v4, v1

    iput-wide v4, p1, Lcom/popcap/pvz2cthddev/SoHotUpdate;->restartDeadline:J

    .line 340
    sput-wide v6, Lcom/popcap/pvz2cthddev/SoHotUpdate;->status:J

    .line 341
    new-instance p1, Lcom/popcap/pvz2cthddev/SoHotUpdate$$ExternalSyntheticLambda1;

    invoke-direct {p1, p0}, Lcom/popcap/pvz2cthddev/SoHotUpdate$$ExternalSyntheticLambda1;-><init>(Lcom/popcap/pvz2cthddev/SexyAppFrameworkActivity;)V

    invoke-virtual {p0, p1}, Lcom/popcap/pvz2cthddev/SexyAppFrameworkActivity;->runOnUiThread(Ljava/lang/Runnable;)V

    goto/16 :goto_1

    :cond_8
    const/4 p0, 0x4

    if-ne p1, p0, :cond_b

    .line 353
    sget-object p0, Lcom/popcap/pvz2cthddev/SoHotUpdate;->instance:Lcom/popcap/pvz2cthddev/SoHotUpdate;

    iget-object p0, p0, Lcom/popcap/pvz2cthddev/SoHotUpdate;->runningHash:Ljava/lang/String;

    invoke-virtual {p0}, Ljava/lang/String;->isEmpty()Z

    move-result p0

    if-nez p0, :cond_b

    sget-object p0, Lcom/popcap/pvz2cthddev/SoHotUpdate;->instance:Lcom/popcap/pvz2cthddev/SoHotUpdate;

    iget-object p1, p0, Lcom/popcap/pvz2cthddev/SoHotUpdate;->runningHash:Ljava/lang/String;

    iget-object p0, p0, Lcom/popcap/pvz2cthddev/SoHotUpdate;->prefs:Landroid/content/SharedPreferences;

    const-string v1, "trial"

    const-string v2, ""

    .line 354
    invoke-interface {p0, v1, v2}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p0

    invoke-virtual {p1, p0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p0

    if-eqz p0, :cond_b

    .line 356
    sget-object p0, Lcom/popcap/pvz2cthddev/SoHotUpdate;->instance:Lcom/popcap/pvz2cthddev/SoHotUpdate;

    iget-object p0, p0, Lcom/popcap/pvz2cthddev/SoHotUpdate;->prefs:Landroid/content/SharedPreferences;

    .line 357
    invoke-interface {p0}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object p1

    const-string v1, "good"

    sget-object v2, Lcom/popcap/pvz2cthddev/SoHotUpdate;->instance:Lcom/popcap/pvz2cthddev/SoHotUpdate;

    iget-object v2, v2, Lcom/popcap/pvz2cthddev/SoHotUpdate;->runningHash:Ljava/lang/String;

    invoke-interface {p1, v1, v2}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    move-result-object p1

    const-string v1, "trial"

    invoke-interface {p1, v1}, Landroid/content/SharedPreferences$Editor;->remove(Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    move-result-object p1

    .line 358
    invoke-interface {p0}, Landroid/content/SharedPreferences;->getAll()Ljava/util/Map;

    move-result-object v1

    invoke-interface {v1}, Ljava/util/Map;->keySet()Ljava/util/Set;

    move-result-object v1

    sget-object v2, Lcom/popcap/pvz2cthddev/SoHotUpdate;->instance:Lcom/popcap/pvz2cthddev/SoHotUpdate;

    iget-object v2, v2, Lcom/popcap/pvz2cthddev/SoHotUpdate;->runningHash:Ljava/lang/String;

    const-string v3, "pending"

    const-string v4, ""

    .line 359
    invoke-interface {p0, v3, v4}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p0

    .line 358
    invoke-static {v1, v2, p0}, Lcom/popcap/pvz2cthddev/SoPatchCleanup;->staleProofs(Ljava/util/Set;Ljava/lang/String;Ljava/lang/String;)Ljava/util/Set;

    move-result-object p0

    invoke-interface {p0}, Ljava/util/Set;->iterator()Ljava/util/Iterator;

    move-result-object p0

    :goto_0
    invoke-interface {p0}, Ljava/util/Iterator;->hasNext()Z

    move-result v1

    if-eqz v1, :cond_9

    invoke-interface {p0}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Ljava/lang/String;

    .line 359
    invoke-interface {p1, v1}, Landroid/content/SharedPreferences$Editor;->remove(Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    goto :goto_0

    .line 360
    :cond_9
    invoke-interface {p1}, Landroid/content/SharedPreferences$Editor;->commit()Z

    move-result p0

    if-eqz p0, :cond_a

    .line 361
    const-string p0, "SoHotUpdate"

    new-instance p1, Ljava/lang/StringBuilder;

    invoke-direct {p1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "startup complete "

    invoke-virtual {p1, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    sget-object v1, Lcom/popcap/pvz2cthddev/SoHotUpdate;->instance:Lcom/popcap/pvz2cthddev/SoHotUpdate;

    iget-object v1, v1, Lcom/popcap/pvz2cthddev/SoHotUpdate;->runningHash:Ljava/lang/String;

    invoke-virtual {p1, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-static {p0, p1}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    goto :goto_1

    .line 363
    :cond_a
    const-string p0, "SoHotUpdate"

    const-string p1, "could not persist successful trial"

    invoke-static {p0, p1}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I

    .line 365
    :cond_b
    :goto_1
    sget-wide p0, Lcom/popcap/pvz2cthddev/SoHotUpdate;->status:J
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    monitor-exit v0

    return-wide p0

    :catchall_0
    move-exception p0

    monitor-exit v0

    throw p0
.end method

.method private connect(Ljava/lang/String;I)Ljavax/net/ssl/HttpsURLConnection;
    .locals 3
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    .line 206
    new-instance v0, Ljava/net/URL;

    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    iget-object v2, p0, Lcom/popcap/pvz2cthddev/SoHotUpdate;->url:Ljava/lang/String;

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-direct {v0, p1}, Ljava/net/URL;-><init>(Ljava/lang/String;)V

    invoke-virtual {v0}, Ljava/net/URL;->openConnection()Ljava/net/URLConnection;

    move-result-object p1

    check-cast p1, Ljavax/net/ssl/HttpsURLConnection;

    const/4 v0, 0x0

    .line 207
    invoke-virtual {p1, v0}, Ljavax/net/ssl/HttpsURLConnection;->setInstanceFollowRedirects(Z)V

    .line 208
    invoke-virtual {p1, v0}, Ljavax/net/ssl/HttpsURLConnection;->setUseCaches(Z)V

    .line 209
    invoke-virtual {p1, p2}, Ljavax/net/ssl/HttpsURLConnection;->setConnectTimeout(I)V

    .line 210
    invoke-virtual {p1, p2}, Ljavax/net/ssl/HttpsURLConnection;->setReadTimeout(I)V

    .line 211
    const-string p2, "Accept-Encoding"

    const-string v0, "identity"

    invoke-virtual {p1, p2, v0}, Ljavax/net/ssl/HttpsURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    return-object p1
.end method

.method private static copy(Ljava/io/InputStream;Ljava/io/OutputStream;JJLcom/popcap/pvz2cthddev/SoHotUpdate;)J
    .locals 6
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    const/high16 v0, 0x10000

    .line 193
    new-array v0, v0, [B

    const-wide/16 v1, 0x0

    .line 196
    :cond_0
    :goto_0
    invoke-virtual {p0, v0}, Ljava/io/InputStream;->read([B)I

    move-result v3

    const/4 v4, -0x1

    if-eq v3, v4, :cond_2

    int-to-long v4, v3

    add-long/2addr v1, v4

    cmp-long v4, v1, p2

    if-gtz v4, :cond_1

    .line 198
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v4

    cmp-long v4, v4, p4

    if-gtz v4, :cond_1

    const/4 v4, 0x0

    .line 199
    invoke-virtual {p1, v0, v4, v3}, Ljava/io/OutputStream;->write([BII)V

    if-eqz p6, :cond_0

    const-wide/16 v3, 0x64

    mul-long/2addr v3, v1

    .line 200
    div-long/2addr v3, p2

    long-to-int v3, v3

    iput v3, p6, Lcom/popcap/pvz2cthddev/SoHotUpdate;->progress:I

    goto :goto_0

    .line 198
    :cond_1
    new-instance p0, Ljava/io/IOException;

    const-string p1, "size/time limit"

    invoke-direct {p0, p1}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw p0

    :cond_2
    return-wide v1
.end method

.method private discardCached(Ljava/lang/String;Z)V
    .locals 3
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    .line 132
    iget-object v0, p0, Lcom/popcap/pvz2cthddev/SoHotUpdate;->prefs:Landroid/content/SharedPreferences;

    invoke-interface {v0}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    new-instance v1, Ljava/lang/StringBuilder;

    const-string v2, "proof-"

    invoke-direct {v1, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v1, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-interface {v0, v1}, Landroid/content/SharedPreferences$Editor;->remove(Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    if-eqz p2, :cond_0

    .line 133
    new-instance p2, Ljava/lang/StringBuilder;

    const-string v1, "bad-"

    invoke-direct {p2, v1}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {p2, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p2

    const/4 v1, 0x1

    invoke-interface {v0, p2, v1}, Landroid/content/SharedPreferences$Editor;->putBoolean(Ljava/lang/String;Z)Landroid/content/SharedPreferences$Editor;

    .line 134
    :cond_0
    iget-object p2, p0, Lcom/popcap/pvz2cthddev/SoHotUpdate;->prefs:Landroid/content/SharedPreferences;

    const-string v1, "trial"

    const-string v2, ""

    invoke-interface {p2, v1, v2}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p2

    invoke-virtual {p1, p2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p2

    if-eqz p2, :cond_1

    invoke-interface {v0, v1}, Landroid/content/SharedPreferences$Editor;->remove(Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    .line 135
    :cond_1
    iget-object p2, p0, Lcom/popcap/pvz2cthddev/SoHotUpdate;->prefs:Landroid/content/SharedPreferences;

    const-string v1, "pending"

    invoke-interface {p2, v1, v2}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p2

    invoke-virtual {p1, p2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p2

    if-eqz p2, :cond_2

    invoke-interface {v0, v1}, Landroid/content/SharedPreferences$Editor;->remove(Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    .line 136
    :cond_2
    iget-object p2, p0, Lcom/popcap/pvz2cthddev/SoHotUpdate;->prefs:Landroid/content/SharedPreferences;

    const-string v1, "good"

    invoke-interface {p2, v1, v2}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p2

    invoke-virtual {p1, p2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p1

    if-eqz p1, :cond_3

    invoke-interface {v0, v1}, Landroid/content/SharedPreferences$Editor;->remove(Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    .line 137
    :cond_3
    invoke-interface {v0}, Landroid/content/SharedPreferences$Editor;->commit()Z

    move-result p1

    if-eqz p1, :cond_4

    return-void

    :cond_4
    new-instance p1, Ljava/io/IOException;

    const-string p2, "persist rejection"

    invoke-direct {p1, p2}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw p1
.end method

.method private static declared-synchronized finishCheck(Lcom/popcap/pvz2cthddev/SoHotUpdate$Patch;)V
    .locals 5

    const-class v0, Lcom/popcap/pvz2cthddev/SoHotUpdate;

    monitor-enter v0

    .line 217
    :try_start_0
    sget-wide v1, Lcom/popcap/pvz2cthddev/SoHotUpdate;->status:J
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    const-wide/16 v3, -0x3

    cmp-long v1, v1, v3

    if-eqz v1, :cond_0

    monitor-exit v0

    return-void

    .line 218
    :cond_0
    :try_start_1
    sget-object v1, Lcom/popcap/pvz2cthddev/SoHotUpdate;->instance:Lcom/popcap/pvz2cthddev/SoHotUpdate;

    iput-object p0, v1, Lcom/popcap/pvz2cthddev/SoHotUpdate;->offer:Lcom/popcap/pvz2cthddev/SoHotUpdate$Patch;

    if-nez p0, :cond_1

    const-wide/16 v1, 0x0

    goto :goto_0

    .line 219
    :cond_1
    iget-wide v1, p0, Lcom/popcap/pvz2cthddev/SoHotUpdate$Patch;->bytes:J

    :goto_0
    sput-wide v1, Lcom/popcap/pvz2cthddev/SoHotUpdate;->status:J
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    .line 220
    monitor-exit v0

    return-void

    :catchall_0
    move-exception p0

    monitor-exit v0

    throw p0
.end method

.method private install()V
    .locals 14

    const-string v0, "installed candidate "

    const-string v1, "proof-"

    const/4 v2, 0x0

    .line 281
    :try_start_0
    const-string v3, "download-"

    const-string v4, ".tmp"

    iget-object v5, p0, Lcom/popcap/pvz2cthddev/SoHotUpdate;->dir:Ljava/io/File;

    invoke-static {v3, v4, v5}, Ljava/io/File;->createTempFile(Ljava/lang/String;Ljava/lang/String;Ljava/io/File;)Ljava/io/File;

    move-result-object v3
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_2
    .catchall {:try_start_0 .. :try_end_0} :catchall_6

    .line 282
    :try_start_1
    const-string v4, "unpack-"

    const-string v5, ".tmp"

    iget-object v6, p0, Lcom/popcap/pvz2cthddev/SoHotUpdate;->dir:Ljava/io/File;

    invoke-static {v4, v5, v6}, Ljava/io/File;->createTempFile(Ljava/lang/String;Ljava/lang/String;Ljava/io/File;)Ljava/io/File;

    move-result-object v4
    :try_end_1
    .catch Ljava/lang/Exception; {:try_start_1 .. :try_end_1} :catch_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_5

    .line 283
    :try_start_2
    const-string v5, "libSrc.so.zip"

    const/16 v6, 0x2710

    invoke-direct {p0, v5, v6}, Lcom/popcap/pvz2cthddev/SoHotUpdate;->connect(Ljava/lang/String;I)Ljavax/net/ssl/HttpsURLConnection;

    move-result-object v2

    .line 284
    invoke-virtual {v2}, Ljavax/net/ssl/HttpsURLConnection;->getResponseCode()I

    move-result v5

    const/16 v6, 0xc8

    if-ne v5, v6, :cond_8

    .line 285
    invoke-virtual {v2}, Ljavax/net/ssl/HttpsURLConnection;->getInputStream()Ljava/io/InputStream;

    move-result-object v5
    :try_end_2
    .catch Ljava/lang/Exception; {:try_start_2 .. :try_end_2} :catch_0
    .catchall {:try_start_2 .. :try_end_2} :catchall_7

    :try_start_3
    new-instance v6, Ljava/io/FileOutputStream;

    invoke-direct {v6, v3}, Ljava/io/FileOutputStream;-><init>(Ljava/io/File;)V
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_3

    .line 286
    :try_start_4
    iget-object v7, p0, Lcom/popcap/pvz2cthddev/SoHotUpdate;->offer:Lcom/popcap/pvz2cthddev/SoHotUpdate$Patch;

    iget-wide v9, v7, Lcom/popcap/pvz2cthddev/SoHotUpdate$Patch;->bytes:J

    iget-wide v11, p0, Lcom/popcap/pvz2cthddev/SoHotUpdate;->installDeadline:J

    move-object v7, v5

    move-object v8, v6

    move-object v13, p0

    invoke-static/range {v7 .. v13}, Lcom/popcap/pvz2cthddev/SoHotUpdate;->copy(Ljava/io/InputStream;Ljava/io/OutputStream;JJLcom/popcap/pvz2cthddev/SoHotUpdate;)J

    move-result-wide v7

    iget-object v9, p0, Lcom/popcap/pvz2cthddev/SoHotUpdate;->offer:Lcom/popcap/pvz2cthddev/SoHotUpdate$Patch;

    iget-wide v9, v9, Lcom/popcap/pvz2cthddev/SoHotUpdate$Patch;->bytes:J
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_1

    cmp-long v7, v7, v9

    if-nez v7, :cond_6

    .line 287
    :try_start_5
    invoke-virtual {v6}, Ljava/io/OutputStream;->close()V
    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_3

    if-eqz v5, :cond_0

    :try_start_6
    invoke-virtual {v5}, Ljava/io/InputStream;->close()V

    .line 288
    :cond_0
    iget-object v5, p0, Lcom/popcap/pvz2cthddev/SoHotUpdate;->offer:Lcom/popcap/pvz2cthddev/SoHotUpdate$Patch;

    iget-wide v5, v5, Lcom/popcap/pvz2cthddev/SoHotUpdate$Patch;->rawBytes:J

    iget-object v7, p0, Lcom/popcap/pvz2cthddev/SoHotUpdate;->offer:Lcom/popcap/pvz2cthddev/SoHotUpdate$Patch;

    iget-object v7, v7, Lcom/popcap/pvz2cthddev/SoHotUpdate$Patch;->sha:Ljava/lang/String;

    invoke-static {v3, v4, v5, v6, v7}, Lcom/popcap/pvz2cthddev/SoPatchArchive;->unpackVerified(Ljava/io/File;Ljava/io/File;JLjava/lang/String;)V

    .line 289
    invoke-virtual {v4}, Ljava/io/File;->setReadOnly()Z

    move-result v5

    if-eqz v5, :cond_5

    .line 290
    const-class v5, Lcom/popcap/pvz2cthddev/SoHotUpdate;

    monitor-enter v5
    :try_end_6
    .catch Ljava/lang/Exception; {:try_start_6 .. :try_end_6} :catch_0
    .catchall {:try_start_6 .. :try_end_6} :catchall_7

    .line 291
    :try_start_7
    sget-wide v6, Lcom/popcap/pvz2cthddev/SoHotUpdate;->status:J

    const-wide/16 v8, -0x4

    cmp-long v6, v6, v8

    if-nez v6, :cond_4

    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v6

    iget-wide v8, p0, Lcom/popcap/pvz2cthddev/SoHotUpdate;->installDeadline:J

    cmp-long v6, v6, v8

    if-gez v6, :cond_4

    .line 293
    invoke-virtual {v4}, Ljava/io/File;->getPath()Ljava/lang/String;

    move-result-object v6

    new-instance v7, Ljava/io/File;

    iget-object v8, p0, Lcom/popcap/pvz2cthddev/SoHotUpdate;->dir:Ljava/io/File;

    new-instance v9, Ljava/lang/StringBuilder;

    invoke-direct {v9}, Ljava/lang/StringBuilder;-><init>()V

    iget-object v10, p0, Lcom/popcap/pvz2cthddev/SoHotUpdate;->offer:Lcom/popcap/pvz2cthddev/SoHotUpdate$Patch;

    iget-object v10, v10, Lcom/popcap/pvz2cthddev/SoHotUpdate$Patch;->sha:Ljava/lang/String;

    invoke-virtual {v9, v10}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v9

    const-string v10, ".so"

    invoke-virtual {v9, v10}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v9

    invoke-virtual {v9}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v9

    invoke-direct {v7, v8, v9}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    invoke-virtual {v7}, Ljava/io/File;->getPath()Ljava/lang/String;

    move-result-object v7

    invoke-static {v6, v7}, Landroid/system/Os;->rename(Ljava/lang/String;Ljava/lang/String;)V

    .line 294
    iget-object v6, p0, Lcom/popcap/pvz2cthddev/SoHotUpdate;->prefs:Landroid/content/SharedPreferences;

    invoke-interface {v6}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object v6

    new-instance v7, Ljava/lang/StringBuilder;

    invoke-direct {v7, v1}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    iget-object v1, p0, Lcom/popcap/pvz2cthddev/SoHotUpdate;->offer:Lcom/popcap/pvz2cthddev/SoHotUpdate$Patch;

    iget-object v1, v1, Lcom/popcap/pvz2cthddev/SoHotUpdate$Patch;->sha:Ljava/lang/String;

    invoke-virtual {v7, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    iget-object v7, p0, Lcom/popcap/pvz2cthddev/SoHotUpdate;->offer:Lcom/popcap/pvz2cthddev/SoHotUpdate$Patch;

    iget-object v7, v7, Lcom/popcap/pvz2cthddev/SoHotUpdate$Patch;->envelope:Ljava/lang/String;

    invoke-interface {v6, v1, v7}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    move-result-object v1

    const-string v6, "pending"

    iget-object v7, p0, Lcom/popcap/pvz2cthddev/SoHotUpdate;->offer:Lcom/popcap/pvz2cthddev/SoHotUpdate$Patch;

    iget-object v7, v7, Lcom/popcap/pvz2cthddev/SoHotUpdate$Patch;->sha:Ljava/lang/String;

    invoke-interface {v1, v6, v7}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    move-result-object v1

    invoke-interface {v1}, Landroid/content/SharedPreferences$Editor;->commit()Z

    move-result v1

    if-eqz v1, :cond_3

    .line 296
    const-string v1, "SoHotUpdate"

    new-instance v6, Ljava/lang/StringBuilder;

    invoke-direct {v6, v0}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    iget-object v0, p0, Lcom/popcap/pvz2cthddev/SoHotUpdate;->offer:Lcom/popcap/pvz2cthddev/SoHotUpdate$Patch;

    iget-object v0, v0, Lcom/popcap/pvz2cthddev/SoHotUpdate$Patch;->sha:Ljava/lang/String;

    invoke-virtual {v6, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-static {v1, v0}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    const-wide/16 v0, -0x2

    .line 297
    sput-wide v0, Lcom/popcap/pvz2cthddev/SoHotUpdate;->status:J

    .line 298
    monitor-exit v5
    :try_end_7
    .catchall {:try_start_7 .. :try_end_7} :catchall_0

    if-eqz v2, :cond_1

    .line 303
    invoke-virtual {v2}, Ljavax/net/ssl/HttpsURLConnection;->disconnect()V

    :cond_1
    if-eqz v3, :cond_2

    .line 304
    invoke-virtual {v3}, Ljava/io/File;->delete()Z

    :cond_2
    if-eqz v4, :cond_b

    goto/16 :goto_3

    .line 295
    :cond_3
    :try_start_8
    new-instance v0, Ljava/io/IOException;

    const-string v1, "persist candidate"

    invoke-direct {v0, v1}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw v0

    .line 292
    :cond_4
    new-instance v0, Ljava/io/IOException;

    const-string v1, "installation timed out"

    invoke-direct {v0, v1}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw v0

    :catchall_0
    move-exception v0

    .line 298
    monitor-exit v5
    :try_end_8
    .catchall {:try_start_8 .. :try_end_8} :catchall_0

    :try_start_9
    throw v0

    .line 289
    :cond_5
    new-instance v0, Ljava/io/IOException;

    const-string v1, "SO permissions"

    invoke-direct {v0, v1}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw v0
    :try_end_9
    .catch Ljava/lang/Exception; {:try_start_9 .. :try_end_9} :catch_0
    .catchall {:try_start_9 .. :try_end_9} :catchall_7

    .line 286
    :cond_6
    :try_start_a
    new-instance v0, Ljava/io/IOException;

    const-string v1, "short download"

    invoke-direct {v0, v1}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw v0
    :try_end_a
    .catchall {:try_start_a .. :try_end_a} :catchall_1

    :catchall_1
    move-exception v0

    .line 285
    :try_start_b
    invoke-virtual {v6}, Ljava/io/OutputStream;->close()V
    :try_end_b
    .catchall {:try_start_b .. :try_end_b} :catchall_2

    goto :goto_0

    :catchall_2
    move-exception v1

    :try_start_c
    invoke-virtual {v0, v1}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :goto_0
    throw v0
    :try_end_c
    .catchall {:try_start_c .. :try_end_c} :catchall_3

    :catchall_3
    move-exception v0

    if-eqz v5, :cond_7

    :try_start_d
    invoke-virtual {v5}, Ljava/io/InputStream;->close()V
    :try_end_d
    .catchall {:try_start_d .. :try_end_d} :catchall_4

    goto :goto_1

    :catchall_4
    move-exception v1

    :try_start_e
    invoke-virtual {v0, v1}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :cond_7
    :goto_1
    throw v0

    .line 284
    :cond_8
    new-instance v0, Ljava/io/IOException;

    const-string v1, "download response"

    invoke-direct {v0, v1}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw v0
    :try_end_e
    .catch Ljava/lang/Exception; {:try_start_e .. :try_end_e} :catch_0
    .catchall {:try_start_e .. :try_end_e} :catchall_7

    :catch_0
    move-exception v0

    goto :goto_2

    :catchall_5
    move-exception v0

    move-object v4, v2

    goto :goto_4

    :catch_1
    move-exception v0

    move-object v4, v2

    goto :goto_2

    :catchall_6
    move-exception v0

    move-object v3, v2

    move-object v4, v3

    goto :goto_4

    :catch_2
    move-exception v0

    move-object v3, v2

    move-object v4, v3

    .line 300
    :goto_2
    :try_start_f
    const-string v1, "SoHotUpdate"

    const-string v5, "installation skipped"

    invoke-static {v1, v5, v0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    const-wide/16 v0, 0x0

    .line 301
    sput-wide v0, Lcom/popcap/pvz2cthddev/SoHotUpdate;->status:J
    :try_end_f
    .catchall {:try_start_f .. :try_end_f} :catchall_7

    if-eqz v2, :cond_9

    .line 303
    invoke-virtual {v2}, Ljavax/net/ssl/HttpsURLConnection;->disconnect()V

    :cond_9
    if-eqz v3, :cond_a

    .line 304
    invoke-virtual {v3}, Ljava/io/File;->delete()Z

    :cond_a
    if-eqz v4, :cond_b

    .line 305
    :goto_3
    invoke-virtual {v4}, Ljava/io/File;->delete()Z

    :cond_b
    return-void

    :catchall_7
    move-exception v0

    :goto_4
    if-eqz v2, :cond_c

    .line 303
    invoke-virtual {v2}, Ljavax/net/ssl/HttpsURLConnection;->disconnect()V

    :cond_c
    if-eqz v3, :cond_d

    .line 304
    invoke-virtual {v3}, Ljava/io/File;->delete()Z

    :cond_d
    if-eqz v4, :cond_e

    .line 305
    invoke-virtual {v4}, Ljava/io/File;->delete()Z

    .line 306
    :cond_e
    throw v0
.end method

.method static synthetic lambda$command$0(Lcom/popcap/pvz2cthddev/SexyAppFrameworkActivity;)V
    .locals 5

    .line 342
    const-class v0, Lcom/popcap/pvz2cthddev/SoHotUpdate;

    monitor-enter v0

    .line 343
    :try_start_0
    sget-wide v1, Lcom/popcap/pvz2cthddev/SoHotUpdate;->status:J

    const-wide/16 v3, -0x1

    cmp-long v1, v1, v3

    if-eqz v1, :cond_0

    monitor-exit v0

    return-void

    .line 344
    :cond_0
    invoke-virtual {p0}, Lcom/popcap/pvz2cthddev/SexyAppFrameworkActivity;->getGameApp()Lcom/popcap/pvz2cthddev/AndroidGameApp;

    move-result-object v1

    if-eqz v1, :cond_2

    .line 345
    invoke-virtual {v1}, Lcom/popcap/pvz2cthddev/AndroidGameApp;->soPatchUiState()J

    move-result-wide v1

    const-wide/16 v3, 0x2

    cmp-long v1, v1, v3

    if-eqz v1, :cond_1

    goto :goto_1

    .line 349
    :cond_1
    monitor-exit v0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 350
    :try_start_1
    invoke-static {p0}, Lcom/popcap/pvz2cthddev/SoRestartActivity;->launch(Landroid/app/Activity;)V
    :try_end_1
    .catch Ljava/lang/RuntimeException; {:try_start_1 .. :try_end_1} :catch_0

    goto :goto_0

    :catch_0
    move-exception p0

    .line 351
    const-string v0, "SoHotUpdate"

    const-string v1, "restart deferred to next launch"

    invoke-static {v0, v1, p0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    const-wide/16 v0, 0x0

    sput-wide v0, Lcom/popcap/pvz2cthddev/SoHotUpdate;->status:J

    :goto_0
    return-void

    :cond_2
    :goto_1
    const-wide/16 v1, -0x2

    .line 346
    :try_start_2
    sput-wide v1, Lcom/popcap/pvz2cthddev/SoHotUpdate;->status:J

    .line 347
    monitor-exit v0

    return-void

    :catchall_0
    move-exception p0

    .line 349
    monitor-exit v0
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    throw p0
.end method

.method static declared-synchronized load(Landroid/app/Activity;)V
    .locals 1

    const-string v0, "Src"

    invoke-static {v0}, Ljava/lang/System;->loadLibrary(Ljava/lang/String;)V

    const/4 v0, 0x1

    sput-boolean v0, Lcom/popcap/pvz2cthddev/SoHotUpdate;->loaded:Z

    return-void
.end method

.method private loadCached()V
    .locals 6
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 108
    iget-object v0, p0, Lcom/popcap/pvz2cthddev/SoHotUpdate;->prefs:Landroid/content/SharedPreferences;

    const-string v1, "trial"

    const-string v2, ""

    invoke-interface {v0, v1, v2}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    .line 109
    iget-object v3, p0, Lcom/popcap/pvz2cthddev/SoHotUpdate;->prefs:Landroid/content/SharedPreferences;

    const-string v4, "pending"

    invoke-interface {v3, v4, v2}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v3

    .line 110
    iget-object v4, p0, Lcom/popcap/pvz2cthddev/SoHotUpdate;->prefs:Landroid/content/SharedPreferences;

    const-string v5, "good"

    invoke-interface {v4, v5, v2}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    .line 111
    invoke-static {v3, v0}, Lcom/popcap/pvz2cthddev/SoPatchCleanup;->startupCandidate(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v3

    .line 112
    invoke-virtual {v0}, Ljava/lang/String;->isEmpty()Z

    move-result v4

    if-nez v4, :cond_2

    .line 113
    invoke-virtual {v0, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v4

    if-eqz v4, :cond_0

    .line 114
    new-instance v1, Ljava/lang/StringBuilder;

    const-string v4, "retrying interrupted trial "

    invoke-direct {v1, v4}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    const-string v1, "SoHotUpdate"

    invoke-static {v1, v0}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    goto :goto_0

    .line 117
    :cond_0
    iget-object v0, p0, Lcom/popcap/pvz2cthddev/SoHotUpdate;->prefs:Landroid/content/SharedPreferences;

    invoke-interface {v0}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    invoke-interface {v0, v1}, Landroid/content/SharedPreferences$Editor;->remove(Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    invoke-interface {v0}, Landroid/content/SharedPreferences$Editor;->commit()Z

    move-result v0

    if-eqz v0, :cond_1

    goto :goto_0

    :cond_1
    new-instance v0, Ljava/io/IOException;

    const-string v1, "clear superseded trial"

    invoke-direct {v0, v1}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw v0

    .line 120
    :cond_2
    :goto_0
    iget-object v0, p0, Lcom/popcap/pvz2cthddev/SoHotUpdate;->dir:Ljava/io/File;

    invoke-static {v0, v2, v3}, Lcom/popcap/pvz2cthddev/SoPatchCleanup;->cleanUnusedFiles(Ljava/io/File;Ljava/lang/String;Ljava/lang/String;)V

    .line 121
    iget-object v0, p0, Lcom/popcap/pvz2cthddev/SoHotUpdate;->prefs:Landroid/content/SharedPreferences;

    invoke-interface {v0}, Landroid/content/SharedPreferences;->getAll()Ljava/util/Map;

    move-result-object v0

    invoke-interface {v0}, Ljava/util/Map;->keySet()Ljava/util/Set;

    move-result-object v0

    invoke-static {v0, v2, v3}, Lcom/popcap/pvz2cthddev/SoPatchCleanup;->staleProofs(Ljava/util/Set;Ljava/lang/String;Ljava/lang/String;)Ljava/util/Set;

    move-result-object v0

    .line 122
    invoke-interface {v0}, Ljava/util/Set;->isEmpty()Z

    move-result v1

    if-nez v1, :cond_4

    .line 123
    iget-object v1, p0, Lcom/popcap/pvz2cthddev/SoHotUpdate;->prefs:Landroid/content/SharedPreferences;

    invoke-interface {v1}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object v1

    .line 124
    invoke-interface {v0}, Ljava/util/Set;->iterator()Ljava/util/Iterator;

    move-result-object v0

    :goto_1
    invoke-interface {v0}, Ljava/util/Iterator;->hasNext()Z

    move-result v4

    if-eqz v4, :cond_3

    invoke-interface {v0}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v4

    check-cast v4, Ljava/lang/String;

    invoke-interface {v1, v4}, Landroid/content/SharedPreferences$Editor;->remove(Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    goto :goto_1

    .line 125
    :cond_3
    invoke-interface {v1}, Landroid/content/SharedPreferences$Editor;->apply()V

    .line 127
    :cond_4
    invoke-virtual {v3}, Ljava/lang/String;->isEmpty()Z

    move-result v0

    if-nez v0, :cond_5

    const/4 v0, 0x1

    invoke-direct {p0, v3, v0}, Lcom/popcap/pvz2cthddev/SoHotUpdate;->loadVerified(Ljava/lang/String;Z)Z

    move-result v0

    if-eqz v0, :cond_5

    return-void

    .line 128
    :cond_5
    invoke-virtual {v2}, Ljava/lang/String;->isEmpty()Z

    move-result v0

    if-nez v0, :cond_6

    const/4 v0, 0x0

    invoke-direct {p0, v2, v0}, Lcom/popcap/pvz2cthddev/SoHotUpdate;->loadVerified(Ljava/lang/String;Z)Z

    :cond_6
    return-void
.end method

.method private loadVerified(Ljava/lang/String;Z)Z
    .locals 7
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    .line 141
    const-string v0, "SoHotUpdate"

    .line 0
    const-string v1, "proof-"

    .line 141
    const-string v2, "[0-9a-f]{64}"

    invoke-virtual {p1, v2}, Ljava/lang/String;->matches(Ljava/lang/String;)Z

    move-result v2

    const/4 v3, 0x0

    if-eqz v2, :cond_5

    iget-object v2, p0, Lcom/popcap/pvz2cthddev/SoHotUpdate;->prefs:Landroid/content/SharedPreferences;

    new-instance v4, Ljava/lang/StringBuilder;

    const-string v5, "bad-"

    invoke-direct {v4, v5}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v4, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v4

    invoke-virtual {v4}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v4

    invoke-interface {v2, v4, v3}, Landroid/content/SharedPreferences;->getBoolean(Ljava/lang/String;Z)Z

    move-result v2

    if-eqz v2, :cond_0

    goto/16 :goto_4

    .line 144
    :cond_0
    :try_start_0
    iget-object v2, p0, Lcom/popcap/pvz2cthddev/SoHotUpdate;->prefs:Landroid/content/SharedPreferences;

    new-instance v4, Ljava/lang/StringBuilder;

    invoke-direct {v4, v1}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v4, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    const-string v4, ""

    invoke-interface {v2, v1, v4}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    invoke-direct {p0, v1}, Lcom/popcap/pvz2cthddev/SoHotUpdate;->verify(Ljava/lang/String;)Lcom/popcap/pvz2cthddev/SoHotUpdate$Patch;

    move-result-object v1

    .line 145
    new-instance v2, Ljava/io/File;

    iget-object v4, p0, Lcom/popcap/pvz2cthddev/SoHotUpdate;->dir:Ljava/io/File;

    new-instance v5, Ljava/lang/StringBuilder;

    invoke-direct {v5}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v5, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    const-string v6, ".so"

    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    invoke-virtual {v5}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v5

    invoke-direct {v2, v4, v5}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    .line 146
    iget-object v1, v1, Lcom/popcap/pvz2cthddev/SoHotUpdate$Patch;->sha:Ljava/lang/String;

    invoke-virtual {p1, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_4

    invoke-static {v2}, Lcom/popcap/pvz2cthddev/SoPatchArchive;->digest(Ljava/io/File;)Ljava/lang/String;

    move-result-object v1

    invoke-virtual {p1, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_4

    if-eqz p2, :cond_2

    .line 147
    iget-object v1, p0, Lcom/popcap/pvz2cthddev/SoHotUpdate;->prefs:Landroid/content/SharedPreferences;

    invoke-interface {v1}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object v1

    const-string v4, "trial"

    invoke-interface {v1, v4, p1}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    move-result-object v1

    const-string v4, "pending"

    invoke-interface {v1, v4}, Landroid/content/SharedPreferences$Editor;->remove(Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    move-result-object v1

    invoke-interface {v1}, Landroid/content/SharedPreferences$Editor;->commit()Z

    move-result v1

    if-eqz v1, :cond_1

    goto :goto_0

    .line 148
    :cond_1
    new-instance p2, Ljava/io/IOException;

    const-string v1, "persist trial"

    invoke-direct {p2, v1}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw p2
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_3
    .catch Ljava/lang/UnsatisfiedLinkError; {:try_start_0 .. :try_end_0} :catch_2

    :cond_2
    :goto_0
    const/4 v1, 0x1

    .line 150
    :try_start_1
    invoke-virtual {v2}, Ljava/io/File;->getAbsolutePath()Ljava/lang/String;

    move-result-object v4

    invoke-static {v4}, Ljava/lang/System;->load(Ljava/lang/String;)V

    .line 151
    iput-object p1, p0, Lcom/popcap/pvz2cthddev/SoHotUpdate;->runningHash:Ljava/lang/String;

    .line 152
    new-instance v4, Ljava/lang/StringBuilder;

    invoke-direct {v4}, Ljava/lang/StringBuilder;-><init>()V

    if-eqz p2, :cond_3

    const-string p2, "trial "

    goto :goto_1

    :cond_3
    const-string p2, "verified "

    :goto_1
    invoke-virtual {v4, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {v2}, Ljava/io/File;->getAbsolutePath()Ljava/lang/String;

    move-result-object v2

    invoke-virtual {p2, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p2

    invoke-static {v0, p2}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_1
    .catch Ljava/lang/Exception; {:try_start_1 .. :try_end_1} :catch_1
    .catch Ljava/lang/UnsatisfiedLinkError; {:try_start_1 .. :try_end_1} :catch_0

    return v1

    :catch_0
    move-exception p2

    goto :goto_3

    :catch_1
    move-exception p2

    goto :goto_3

    .line 146
    :cond_4
    :try_start_2
    new-instance p2, Ljava/io/IOException;

    const-string v1, "cached SO digest"

    invoke-direct {p2, v1}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw p2
    :try_end_2
    .catch Ljava/lang/Exception; {:try_start_2 .. :try_end_2} :catch_3
    .catch Ljava/lang/UnsatisfiedLinkError; {:try_start_2 .. :try_end_2} :catch_2

    :catch_2
    move-exception p2

    goto :goto_2

    :catch_3
    move-exception p2

    :goto_2
    move v1, v3

    .line 155
    :goto_3
    const-string v2, "rejecting cached SO"

    invoke-static {v0, v2, p2}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    .line 157
    invoke-direct {p0, p1, v1}, Lcom/popcap/pvz2cthddev/SoHotUpdate;->discardCached(Ljava/lang/String;Z)V

    :cond_5
    :goto_4
    return v3
.end method

.method static declared-synchronized prepareForRestart()Z
    .locals 7

    const-class v0, Lcom/popcap/pvz2cthddev/SoHotUpdate;

    monitor-enter v0

    .line 310
    :try_start_0
    sget-object v1, Lcom/popcap/pvz2cthddev/SoHotUpdate;->instance:Lcom/popcap/pvz2cthddev/SoHotUpdate;

    const/4 v2, 0x0

    if-eqz v1, :cond_2

    sget-wide v3, Lcom/popcap/pvz2cthddev/SoHotUpdate;->status:J

    const-wide/16 v5, -0x1

    cmp-long v1, v3, v5

    if-nez v1, :cond_2

    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v3

    sget-object v1, Lcom/popcap/pvz2cthddev/SoHotUpdate;->instance:Lcom/popcap/pvz2cthddev/SoHotUpdate;

    iget-wide v5, v1, Lcom/popcap/pvz2cthddev/SoHotUpdate;->restartDeadline:J

    cmp-long v3, v3, v5

    if-ltz v3, :cond_0

    goto :goto_0

    .line 314
    :cond_0
    iget-object v1, v1, Lcom/popcap/pvz2cthddev/SoHotUpdate;->runningHash:Ljava/lang/String;

    invoke-virtual {v1}, Ljava/lang/String;->isEmpty()Z

    move-result v1

    if-nez v1, :cond_1

    sget-object v1, Lcom/popcap/pvz2cthddev/SoHotUpdate;->instance:Lcom/popcap/pvz2cthddev/SoHotUpdate;

    iget-object v3, v1, Lcom/popcap/pvz2cthddev/SoHotUpdate;->runningHash:Ljava/lang/String;

    iget-object v1, v1, Lcom/popcap/pvz2cthddev/SoHotUpdate;->prefs:Landroid/content/SharedPreferences;

    const-string v4, "trial"

    const-string v5, ""

    invoke-interface {v1, v4, v5}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v3, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_1

    .line 315
    sget-object v1, Lcom/popcap/pvz2cthddev/SoHotUpdate;->instance:Lcom/popcap/pvz2cthddev/SoHotUpdate;

    iget-object v1, v1, Lcom/popcap/pvz2cthddev/SoHotUpdate;->prefs:Landroid/content/SharedPreferences;

    invoke-interface {v1}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object v1

    const-string v3, "trial"

    invoke-interface {v1, v3}, Landroid/content/SharedPreferences$Editor;->remove(Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    move-result-object v1

    invoke-interface {v1}, Landroid/content/SharedPreferences$Editor;->commit()Z

    move-result v1

    if-nez v1, :cond_1

    .line 316
    const-string v1, "SoHotUpdate"

    const-string v3, "could not record orderly restart"

    invoke-static {v1, v3}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I

    const-wide/16 v3, 0x0

    .line 317
    sput-wide v3, Lcom/popcap/pvz2cthddev/SoHotUpdate;->status:J
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 318
    monitor-exit v0

    return v2

    .line 321
    :cond_1
    monitor-exit v0

    const/4 v0, 0x1

    return v0

    .line 311
    :cond_2
    :goto_0
    monitor-exit v0

    return v2

    :catchall_0
    move-exception v1

    monitor-exit v0

    throw v1
.end method

.method private static readSmall(Ljava/io/InputStream;I)[B
    .locals 8
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    .line 187
    new-instance v7, Ljava/io/ByteArrayOutputStream;

    invoke-direct {v7}, Ljava/io/ByteArrayOutputStream;-><init>()V

    int-to-long v2, p1

    .line 188
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v0

    const-wide/16 v4, 0x1770

    add-long/2addr v4, v0

    const/4 v6, 0x0

    move-object v0, p0

    move-object v1, v7

    invoke-static/range {v0 .. v6}, Lcom/popcap/pvz2cthddev/SoHotUpdate;->copy(Ljava/io/InputStream;Ljava/io/OutputStream;JJLcom/popcap/pvz2cthddev/SoHotUpdate;)J

    .line 189
    invoke-virtual {v7}, Ljava/io/ByteArrayOutputStream;->toByteArray()[B

    move-result-object p0

    return-object p0
.end method

.method private requestDescriptor(Ljava/lang/String;)Lcom/popcap/pvz2cthddev/SoPatchDescriptor;
    .locals 5
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    const-string v0, "descriptor HTTP "

    .line 233
    iget-wide v1, p0, Lcom/popcap/pvz2cthddev/SoHotUpdate;->checkDeadline:J

    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v3

    sub-long/2addr v1, v3

    const-wide/16 v3, 0x0

    cmp-long v3, v1, v3

    if-lez v3, :cond_5

    const-wide/16 v3, 0xbb8

    .line 235
    invoke-static {v3, v4, v1, v2}, Ljava/lang/Math;->min(JJ)J

    move-result-wide v1

    long-to-int v1, v1

    const-string v2, "so-patch.json"

    invoke-direct {p0, v2, v1}, Lcom/popcap/pvz2cthddev/SoHotUpdate;->connect(Ljava/lang/String;I)Ljavax/net/ssl/HttpsURLConnection;

    move-result-object v1

    if-eqz p1, :cond_0

    .line 237
    :try_start_0
    const-string v2, "If-None-Match"

    invoke-virtual {v1, v2, p1}, Ljavax/net/ssl/HttpsURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    .line 238
    :cond_0
    invoke-virtual {v1}, Ljavax/net/ssl/HttpsURLConnection;->getResponseCode()I

    move-result v2

    .line 239
    const-string v3, "SoHotUpdate"

    new-instance v4, Ljava/lang/StringBuilder;

    invoke-direct {v4, v0}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v4, v2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v4, ", conditional="

    invoke-virtual {v0, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    if-eqz p1, :cond_1

    const/4 p1, 0x1

    goto :goto_0

    :cond_1
    const/4 p1, 0x0

    :goto_0
    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-static {v3, p1}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    const/16 p1, 0xc8

    if-ne v2, p1, :cond_3

    .line 242
    invoke-virtual {v1}, Ljavax/net/ssl/HttpsURLConnection;->getInputStream()Ljava/io/InputStream;

    move-result-object p1
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_2

    .line 243
    :try_start_1
    new-instance v0, Ljava/lang/String;

    const v3, 0x8000

    invoke-static {p1, v3}, Lcom/popcap/pvz2cthddev/SoHotUpdate;->readSmall(Ljava/io/InputStream;I)[B

    move-result-object v3

    sget-object v4, Ljava/nio/charset/StandardCharsets;->UTF_8:Ljava/nio/charset/Charset;

    invoke-direct {v0, v3, v4}, Ljava/lang/String;-><init>([BLjava/nio/charset/Charset;)V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    if-eqz p1, :cond_4

    .line 244
    :try_start_2
    invoke-virtual {p1}, Ljava/io/InputStream;->close()V
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_2

    goto :goto_2

    :catchall_0
    move-exception v0

    if-eqz p1, :cond_2

    .line 242
    :try_start_3
    invoke-virtual {p1}, Ljava/io/InputStream;->close()V
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_1

    goto :goto_1

    :catchall_1
    move-exception p1

    :try_start_4
    invoke-virtual {v0, p1}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :cond_2
    :goto_1
    throw v0

    :cond_3
    const/4 v0, 0x0

    .line 246
    :cond_4
    :goto_2
    new-instance p1, Lcom/popcap/pvz2cthddev/SoPatchDescriptor;

    const-string v3, "ETag"

    invoke-virtual {v1, v3}, Ljavax/net/ssl/HttpsURLConnection;->getHeaderField(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v3

    invoke-direct {p1, v2, v3, v0}, Lcom/popcap/pvz2cthddev/SoPatchDescriptor;-><init>(ILjava/lang/String;Ljava/lang/String;)V
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_2

    .line 248
    invoke-virtual {v1}, Ljavax/net/ssl/HttpsURLConnection;->disconnect()V

    return-object p1

    :catchall_2
    move-exception p1

    invoke-virtual {v1}, Ljavax/net/ssl/HttpsURLConnection;->disconnect()V

    .line 249
    throw p1

    .line 234
    :cond_5
    new-instance p1, Ljava/io/IOException;

    const-string v0, "descriptor check timed out"

    invoke-direct {p1, v0}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw p1
.end method

.method private saveDescriptor(Ljava/lang/String;Ljava/lang/String;)V
    .locals 2

    .line 254
    iget-object v0, p0, Lcom/popcap/pvz2cthddev/SoHotUpdate;->prefs:Landroid/content/SharedPreferences;

    invoke-interface {v0}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    const-string v1, "descriptorETag"

    invoke-interface {v0, v1, p1}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    move-result-object p1

    const-string v0, "descriptorBody"

    invoke-interface {p1, v0, p2}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    move-result-object p1

    invoke-interface {p1}, Landroid/content/SharedPreferences$Editor;->apply()V

    return-void
.end method

.method private verify(Ljava/lang/String;)Lcom/popcap/pvz2cthddev/SoHotUpdate$Patch;
    .locals 9
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 171
    new-instance v0, Lorg/json/JSONObject;

    invoke-direct {v0, p1}, Lorg/json/JSONObject;-><init>(Ljava/lang/String;)V

    .line 172
    const-string v1, "payload"

    invoke-virtual {v0, v1}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    const/4 v2, 0x0

    invoke-static {v1, v2}, Landroid/util/Base64;->decode(Ljava/lang/String;I)[B

    move-result-object v1

    .line 173
    iget-object v3, p0, Lcom/popcap/pvz2cthddev/SoHotUpdate;->key:Ljava/security/PublicKey;

    const-string v4, "signature"

    invoke-virtual {v0, v4}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    invoke-static {v0, v2}, Landroid/util/Base64;->decode(Ljava/lang/String;I)[B

    move-result-object v0

    invoke-static {v3, v1, v0}, Lcom/popcap/pvz2cthddev/SoPatchArchive;->verifySignature(Ljava/security/PublicKey;[B[B)V

    .line 174
    new-instance v0, Lorg/json/JSONObject;

    new-instance v2, Ljava/lang/String;

    sget-object v3, Ljava/nio/charset/StandardCharsets;->UTF_8:Ljava/nio/charset/Charset;

    invoke-direct {v2, v1, v3}, Ljava/lang/String;-><init>([BLjava/nio/charset/Charset;)V

    invoke-direct {v0, v2}, Lorg/json/JSONObject;-><init>(Ljava/lang/String;)V

    .line 176
    const-string v1, "schema"

    invoke-virtual {v0, v1}, Lorg/json/JSONObject;->getInt(Ljava/lang/String;)I

    move-result v1

    const/4 v2, 0x1

    if-ne v1, v2, :cond_1

    iget-object v1, p0, Lcom/popcap/pvz2cthddev/SoHotUpdate;->environment:Ljava/lang/String;

    const-string v2, "environment"

    invoke-virtual {v0, v2}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v1, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_1

    iget-object v1, p0, Lcom/popcap/pvz2cthddev/SoHotUpdate;->version:Ljava/lang/String;

    const-string v2, "versionName"

    .line 177
    invoke-virtual {v0, v2}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v1, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_1

    iget-wide v1, p0, Lcom/popcap/pvz2cthddev/SoHotUpdate;->code:J

    const-string v3, "versionCode"

    invoke-virtual {v0, v3}, Lorg/json/JSONObject;->getLong(Ljava/lang/String;)J

    move-result-wide v3

    cmp-long v1, v1, v3

    if-nez v1, :cond_1

    iget-object v1, p0, Lcom/popcap/pvz2cthddev/SoHotUpdate;->abi:Ljava/lang/String;

    const-string v2, "abi"

    .line 178
    invoke-virtual {v0, v2}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v1, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_1

    const-string v1, "file"

    invoke-virtual {v0, v1}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    const-string v2, "libSrc.so.zip"

    invoke-virtual {v2, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_1

    .line 180
    new-instance v1, Lcom/popcap/pvz2cthddev/SoHotUpdate$Patch;

    const-string v2, "soSha256"

    invoke-virtual {v0, v2}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v3

    const-string v2, "zipBytes"

    invoke-virtual {v0, v2}, Lorg/json/JSONObject;->getLong(Ljava/lang/String;)J

    move-result-wide v4

    const-string v2, "soBytes"

    invoke-virtual {v0, v2}, Lorg/json/JSONObject;->getLong(Ljava/lang/String;)J

    move-result-wide v6

    move-object v2, v1

    move-object v8, p1

    invoke-direct/range {v2 .. v8}, Lcom/popcap/pvz2cthddev/SoHotUpdate$Patch;-><init>(Ljava/lang/String;JJLjava/lang/String;)V

    .line 181
    iget-object p1, v1, Lcom/popcap/pvz2cthddev/SoHotUpdate$Patch;->sha:Ljava/lang/String;

    const-string v0, "[0-9a-f]{64}"

    invoke-virtual {p1, v0}, Ljava/lang/String;->matches(Ljava/lang/String;)Z

    move-result p1

    if-eqz p1, :cond_0

    iget-wide v2, v1, Lcom/popcap/pvz2cthddev/SoHotUpdate$Patch;->bytes:J

    const-wide/16 v4, 0x0

    cmp-long p1, v2, v4

    if-lez p1, :cond_0

    iget-wide v2, v1, Lcom/popcap/pvz2cthddev/SoHotUpdate$Patch;->bytes:J

    const-wide/32 v4, 0x10000000

    cmp-long p1, v2, v4

    if-gtz p1, :cond_0

    iget-wide v2, v1, Lcom/popcap/pvz2cthddev/SoHotUpdate$Patch;->rawBytes:J

    const-wide/16 v6, 0x40

    cmp-long p1, v2, v6

    if-ltz p1, :cond_0

    iget-wide v2, v1, Lcom/popcap/pvz2cthddev/SoHotUpdate$Patch;->rawBytes:J

    cmp-long p1, v2, v4

    if-gtz p1, :cond_0

    return-object v1

    .line 182
    :cond_0
    new-instance p1, Ljava/io/IOException;

    const-string v0, "invalid patch metadata"

    invoke-direct {p1, v0}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw p1

    .line 179
    :cond_1
    new-instance p1, Ljava/io/IOException;

    const-string v0, "incompatible patch"

    invoke-direct {p1, v0}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw p1
.end method
