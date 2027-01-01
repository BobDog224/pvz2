.class public Lcom/popcap/pvz2cthddev/SexyAppActivity;
.super Lcom/popcap/pvz2cthddev/SexyAppFrameworkActivity;
.source "SexyAppActivity.java"


# instance fields
.field private pvpPerfDiagnostics:Lcom/popcap/pvz2cthddev/PVPPerfDiagnostics;


# direct methods
.method static constructor <clinit>()V
    .locals 16

    .line 30
    sget v0, Lcom/popcap/pvz2cthddev/R$drawable;->splash_hvga:I

    const/16 v1, 0x140

    const/16 v2, 0x1e0

    invoke-static {v0, v1, v2}, Lcom/popcap/pvz2cthddev/SexyAppActivity;->AddSplashScreenImage(III)V

    .line 31
    sget v0, Lcom/popcap/pvz2cthddev/R$drawable;->splash_wvga:I

    const/16 v3, 0x320

    invoke-static {v0, v2, v3}, Lcom/popcap/pvz2cthddev/SexyAppActivity;->AddSplashScreenImage(III)V

    .line 32
    sget v0, Lcom/popcap/pvz2cthddev/R$drawable;->splash_fwvga:I

    const/16 v4, 0x356

    invoke-static {v0, v2, v4}, Lcom/popcap/pvz2cthddev/SexyAppActivity;->AddSplashScreenImage(III)V

    .line 33
    sget v0, Lcom/popcap/pvz2cthddev/R$drawable;->splash_qhd:I

    const/16 v5, 0x21c

    const/16 v6, 0x3c0

    invoke-static {v0, v5, v6}, Lcom/popcap/pvz2cthddev/SexyAppActivity;->AddSplashScreenImage(III)V

    .line 34
    sget v0, Lcom/popcap/pvz2cthddev/R$drawable;->splash_wsvga:I

    const/16 v7, 0x258

    const/16 v8, 0x400

    invoke-static {v0, v7, v8}, Lcom/popcap/pvz2cthddev/SexyAppActivity;->AddSplashScreenImage(III)V

    .line 35
    sget v0, Lcom/popcap/pvz2cthddev/R$drawable;->splash_wxga:I

    const/16 v9, 0x300

    const/16 v10, 0x500

    invoke-static {v0, v9, v10}, Lcom/popcap/pvz2cthddev/SexyAppActivity;->AddSplashScreenImage(III)V

    .line 36
    sget v0, Lcom/popcap/pvz2cthddev/R$drawable;->splash_10in:I

    const/16 v11, 0x4b0

    invoke-static {v0, v3, v11}, Lcom/popcap/pvz2cthddev/SexyAppActivity;->AddSplashScreenImage(III)V

    .line 37
    sget v0, Lcom/popcap/pvz2cthddev/R$drawable;->splash_1080p:I

    const/16 v12, 0x438

    const/16 v13, 0x780

    invoke-static {v0, v12, v13}, Lcom/popcap/pvz2cthddev/SexyAppActivity;->AddSplashScreenImage(III)V

    .line 38
    sget v0, Lcom/popcap/pvz2cthddev/R$drawable;->splash_wqxga:I

    const/16 v14, 0x640

    const/16 v15, 0xa00

    invoke-static {v0, v14, v15}, Lcom/popcap/pvz2cthddev/SexyAppActivity;->AddSplashScreenImage(III)V

    .line 39
    sget v0, Lcom/popcap/pvz2cthddev/R$drawable;->splash_wqxga:I

    invoke-static {v0, v15, v14}, Lcom/popcap/pvz2cthddev/SexyAppActivity;->AddSplashScreenImage(III)V

    .line 40
    sget v0, Lcom/popcap/pvz2cthddev/R$drawable;->splash_wqxga:I

    const/16 v14, 0xa5c

    invoke-static {v0, v14, v11}, Lcom/popcap/pvz2cthddev/SexyAppActivity;->AddSplashScreenImage(III)V

    .line 42
    sget v0, Lcom/popcap/pvz2cthddev/R$drawable;->splash_hvga_1:I

    invoke-static {v0, v1, v2}, Lcom/popcap/pvz2cthddev/SexyAppActivity;->AddFirstSplashScreenImage(III)V

    .line 43
    sget v0, Lcom/popcap/pvz2cthddev/R$drawable;->splash_wvga_1:I

    invoke-static {v0, v2, v3}, Lcom/popcap/pvz2cthddev/SexyAppActivity;->AddFirstSplashScreenImage(III)V

    .line 44
    sget v0, Lcom/popcap/pvz2cthddev/R$drawable;->splash_fwvga_1:I

    invoke-static {v0, v2, v4}, Lcom/popcap/pvz2cthddev/SexyAppActivity;->AddFirstSplashScreenImage(III)V

    .line 45
    sget v0, Lcom/popcap/pvz2cthddev/R$drawable;->splash_qhd_1:I

    invoke-static {v0, v5, v6}, Lcom/popcap/pvz2cthddev/SexyAppActivity;->AddFirstSplashScreenImage(III)V

    .line 46
    sget v0, Lcom/popcap/pvz2cthddev/R$drawable;->splash_wsvga_1:I

    invoke-static {v0, v7, v8}, Lcom/popcap/pvz2cthddev/SexyAppActivity;->AddFirstSplashScreenImage(III)V

    .line 47
    sget v0, Lcom/popcap/pvz2cthddev/R$drawable;->splash_wxga_1:I

    invoke-static {v0, v9, v10}, Lcom/popcap/pvz2cthddev/SexyAppActivity;->AddFirstSplashScreenImage(III)V

    .line 48
    sget v0, Lcom/popcap/pvz2cthddev/R$drawable;->splash_10in_1:I

    invoke-static {v0, v3, v11}, Lcom/popcap/pvz2cthddev/SexyAppActivity;->AddFirstSplashScreenImage(III)V

    .line 49
    sget v0, Lcom/popcap/pvz2cthddev/R$drawable;->splash_1080p_1:I

    invoke-static {v0, v12, v13}, Lcom/popcap/pvz2cthddev/SexyAppActivity;->AddFirstSplashScreenImage(III)V

    .line 50
    sget v0, Lcom/popcap/pvz2cthddev/R$drawable;->splash_wqxga_1:I

    const/16 v1, 0x640

    invoke-static {v0, v1, v15}, Lcom/popcap/pvz2cthddev/SexyAppActivity;->AddFirstSplashScreenImage(III)V

    .line 51
    sget v0, Lcom/popcap/pvz2cthddev/R$drawable;->splash_wqxga_1:I

    invoke-static {v0, v15, v1}, Lcom/popcap/pvz2cthddev/SexyAppActivity;->AddFirstSplashScreenImage(III)V

    .line 52
    sget v0, Lcom/popcap/pvz2cthddev/R$drawable;->splash_wqxga_1:I

    invoke-static {v0, v14, v11}, Lcom/popcap/pvz2cthddev/SexyAppActivity;->AddFirstSplashScreenImage(III)V

    .line 54
    sget v0, Lcom/popcap/pvz2cthddev/R$drawable;->progress_bar:I

    const/16 v1, 0x80d

    const/16 v2, 0x3e

    invoke-static {v0, v1, v2}, Lcom/popcap/pvz2cthddev/SexyAppActivity;->AddProgressBarImage(III)V

    .line 55
    sget v0, Lcom/popcap/pvz2cthddev/R$drawable;->progress_bar_bg:I

    const/16 v1, 0x825

    const/16 v2, 0x54

    invoke-static {v0, v1, v2}, Lcom/popcap/pvz2cthddev/SexyAppActivity;->AddProgressBarBgImage(III)V

    return-void
.end method

.method public constructor <init>()V
    .locals 0

    .line 13
    invoke-direct {p0}, Lcom/popcap/pvz2cthddev/SexyAppFrameworkActivity;-><init>()V

    return-void
.end method

.method private synthetic lambda$onCreate$0()V
    .locals 1

    .line 83
    iget-object v0, p0, Lcom/popcap/pvz2cthddev/SexyAppActivity;->pvpPerfDiagnostics:Lcom/popcap/pvz2cthddev/PVPPerfDiagnostics;

    invoke-virtual {v0}, Lcom/popcap/pvz2cthddev/PVPPerfDiagnostics;->startDebugSyncCapture()V

    return-void
.end method


# virtual methods
.method public dispatchKeyEvent(Landroid/view/KeyEvent;)Z
    .locals 0

    .line 23
    invoke-super {p0, p1}, Lcom/popcap/pvz2cthddev/SexyAppFrameworkActivity;->dispatchKeyEvent(Landroid/view/KeyEvent;)Z

    move-result p1

    return p1
.end method

.method public dispatchTouchEvent(Landroid/view/MotionEvent;)Z
    .locals 1

    .line 94
    sget-boolean v0, Lcom/popcap/pvz2cthddev/TWPurchase;->m_initSuccess:Z

    if-eqz v0, :cond_0

    .line 96
    invoke-static {p1}, Lcom/talkweb/twOfflineSdk/TwOfflineSDK;->dispatchTouchEvent(Landroid/view/MotionEvent;)V

    .line 99
    :cond_0
    invoke-super {p0, p1}, Lcom/popcap/pvz2cthddev/SexyAppFrameworkActivity;->dispatchTouchEvent(Landroid/view/MotionEvent;)Z

    move-result p1

    return p1
.end method

.method public handleNativeCrash(Ljava/lang/String;)V
    .locals 0

    .line 105
    invoke-super {p0, p1}, Lcom/popcap/pvz2cthddev/SexyAppFrameworkActivity;->handleNativeCrash(Ljava/lang/String;)V

    return-void
.end method

.method public onActivityResult(IILandroid/content/Intent;)V
    .locals 1

    .line 169
    iget-object v0, p0, Lcom/popcap/pvz2cthddev/SexyAppActivity;->pvpPerfDiagnostics:Lcom/popcap/pvz2cthddev/PVPPerfDiagnostics;

    if-eqz v0, :cond_0

    invoke-virtual {v0, p1, p2, p3}, Lcom/popcap/pvz2cthddev/PVPPerfDiagnostics;->result(IILandroid/content/Intent;)Z

    move-result v0

    if-eqz v0, :cond_0

    return-void

    .line 170
    :cond_0
    sget-boolean v0, Lcom/popcap/pvz2cthddev/TWPurchase;->m_initSuccess:Z

    if-eqz v0, :cond_1

    .line 172
    invoke-static {p1, p2, p3}, Lcom/talkweb/twOfflineSdk/TwOfflineSDK;->onActivityResult(IILandroid/content/Intent;)V

    .line 175
    :cond_1
    invoke-super {p0, p1, p2, p3}, Lcom/popcap/pvz2cthddev/SexyAppFrameworkActivity;->onActivityResult(IILandroid/content/Intent;)V

    return-void
.end method

.method public onBackPressed()V
    .locals 1

    .line 190
    invoke-static {}, Lcom/popcap/pvz2cthddev/AndroidViewContainerManager;->instance()Lcom/popcap/pvz2cthddev/AndroidViewContainerManager;

    move-result-object v0

    if-eqz v0, :cond_0

    .line 191
    invoke-virtual {v0}, Lcom/popcap/pvz2cthddev/AndroidViewContainerManager;->HandleBackPressed()Z

    move-result v0

    if-eqz v0, :cond_0

    return-void

    .line 196
    :cond_0
    sget-boolean v0, Lcom/popcap/pvz2cthddev/TWPurchase;->m_initSuccess:Z

    if-eqz v0, :cond_1

    .line 198
    invoke-static {}, Lcom/talkweb/twgame/sdk/TwGameSDKImpl;->onBackPressed()V

    .line 201
    :cond_1
    invoke-static {}, Lcom/popcap/pvz2cthddev/TWPurchase;->instance()Lcom/popcap/pvz2cthddev/TWPurchase;

    move-result-object v0

    if-eqz v0, :cond_2

    .line 203
    invoke-static {}, Lcom/popcap/pvz2cthddev/TWPurchase;->instance()Lcom/popcap/pvz2cthddev/TWPurchase;

    move-result-object v0

    invoke-virtual {v0}, Lcom/popcap/pvz2cthddev/TWPurchase;->OnExit()V

    :cond_2
    return-void
.end method

.method public onCreate(Landroid/os/Bundle;)V
    .locals 0

    invoke-static {p0}, Lcom/popcap/pvz2cthddev/OfflineHttpStub;->prepare(Ljava/lang/Object;)V

    .line 78
    invoke-static {p0}, Lcom/talkweb/twOfflineSdk/TwOfflineSDK;->onCreate(Landroid/app/Activity;)V

    .line 80
    invoke-super {p0, p1}, Lcom/popcap/pvz2cthddev/SexyAppFrameworkActivity;->onCreate(Landroid/os/Bundle;)V

    invoke-static {p0}, Lcom/popcap/pvz2cthddev/OfflineHttpStub;->installUi(Ljava/lang/Object;)V

    return-void
.end method

.method public onDestroy()V
    .locals 1

    .line 180
    sget-boolean v0, Lcom/popcap/pvz2cthddev/TWPurchase;->m_initSuccess:Z

    if-eqz v0, :cond_0

    .line 182
    invoke-static {p0}, Lcom/talkweb/twOfflineSdk/TwOfflineSDK;->onDestroy(Landroid/app/Activity;)V

    .line 185
    :cond_0
    invoke-super {p0}, Lcom/popcap/pvz2cthddev/SexyAppFrameworkActivity;->onDestroy()V

    return-void
.end method

.method public onNewIntent(Landroid/content/Intent;)V
    .locals 1

    .line 159
    sget-boolean v0, Lcom/popcap/pvz2cthddev/TWPurchase;->m_initSuccess:Z

    if-eqz v0, :cond_0

    .line 161
    invoke-static {p1}, Lcom/talkweb/twOfflineSdk/TwOfflineSDK;->onNewIntent(Landroid/content/Intent;)V

    .line 164
    :cond_0
    invoke-super {p0, p1}, Lcom/popcap/pvz2cthddev/SexyAppFrameworkActivity;->onNewIntent(Landroid/content/Intent;)V

    return-void
.end method

.method public onPause()V
    .locals 1

    .line 126
    iget-object v0, p0, Lcom/popcap/pvz2cthddev/SexyAppActivity;->pvpPerfDiagnostics:Lcom/popcap/pvz2cthddev/PVPPerfDiagnostics;

    if-eqz v0, :cond_0

    invoke-virtual {v0}, Lcom/popcap/pvz2cthddev/PVPPerfDiagnostics;->resetKeys()V

    .line 128
    :cond_0
    invoke-super {p0}, Lcom/popcap/pvz2cthddev/SexyAppFrameworkActivity;->onPause()V

    .line 129
    sget-boolean v0, Lcom/popcap/pvz2cthddev/TWPurchase;->m_initSuccess:Z

    if-eqz v0, :cond_1

    .line 131
    invoke-static {p0}, Lcom/talkweb/twOfflineSdk/TwOfflineSDK;->onPause(Landroid/app/Activity;)V

    .line 132
    invoke-static {p0}, Lcom/talkweb/twgame/sdk/TwGameSDKImpl;->onPause(Landroid/app/Activity;)V

    :cond_1
    return-void
.end method

.method public onRestart()V
    .locals 1

    .line 149
    sget-boolean v0, Lcom/popcap/pvz2cthddev/TWPurchase;->m_initSuccess:Z

    if-eqz v0, :cond_0

    .line 151
    invoke-static {p0}, Lcom/talkweb/twOfflineSdk/TwOfflineSDK;->onRestart(Landroid/app/Activity;)V

    .line 153
    :cond_0
    invoke-super {p0}, Lcom/popcap/pvz2cthddev/SexyAppFrameworkActivity;->onRestart()V

    return-void
.end method

.method public onResume()V
    .locals 1

    .line 111
    invoke-super {p0}, Lcom/popcap/pvz2cthddev/SexyAppFrameworkActivity;->onResume()V

    .line 112
    sget-boolean v0, Lcom/popcap/pvz2cthddev/TWPurchase;->m_initSuccess:Z

    if-eqz v0, :cond_0

    .line 114
    invoke-static {p0}, Lcom/talkweb/twOfflineSdk/TwOfflineSDK;->onResume(Landroid/app/Activity;)V

    .line 115
    invoke-static {p0}, Lcom/talkweb/twgame/sdk/TwGameSDKImpl;->onResume(Landroid/app/Activity;)V

    :cond_0
    return-void
.end method

.method public onStart()V
    .locals 1

    .line 209
    sget-boolean v0, Lcom/popcap/pvz2cthddev/TWPurchase;->m_initSuccess:Z

    if-eqz v0, :cond_0

    .line 211
    invoke-static {p0}, Lcom/talkweb/twOfflineSdk/TwOfflineSDK;->onStart(Landroid/app/Activity;)V

    .line 213
    :cond_0
    invoke-super {p0}, Lcom/popcap/pvz2cthddev/SexyAppFrameworkActivity;->onStart()V

    return-void
.end method

.method public onStop()V
    .locals 1

    .line 139
    sget-boolean v0, Lcom/popcap/pvz2cthddev/TWPurchase;->m_initSuccess:Z

    if-eqz v0, :cond_0

    .line 141
    invoke-static {p0}, Lcom/talkweb/twOfflineSdk/TwOfflineSDK;->onStop(Landroid/app/Activity;)V

    .line 143
    :cond_0
    invoke-super {p0}, Lcom/popcap/pvz2cthddev/SexyAppFrameworkActivity;->onStop()V

    return-void
.end method
