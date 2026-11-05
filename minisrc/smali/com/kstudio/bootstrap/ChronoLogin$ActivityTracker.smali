.class final Lcom/kstudio/bootstrap/ChronoLogin$ActivityTracker;
.super Ljava/lang/Object;
.source "ChronoLogin.java"

# interfaces
.implements Landroid/app/Application$ActivityLifecycleCallbacks;


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/kstudio/bootstrap/ChronoLogin;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x1a
    name = "ActivityTracker"
.end annotation


# direct methods
.method private constructor <init>()V
    .locals 0

    .line 366
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method synthetic constructor <init>(Lcom/kstudio/bootstrap/ChronoLogin$1;)V
    .locals 0

    .line 366
    invoke-direct {p0}, Lcom/kstudio/bootstrap/ChronoLogin$ActivityTracker;-><init>()V

    return-void
.end method


# virtual methods
.method public onActivityCreated(Landroid/app/Activity;Landroid/os/Bundle;)V
    .locals 0

    .line 367
    return-void
.end method

.method public onActivityDestroyed(Landroid/app/Activity;)V
    .locals 1

    .line 379
    invoke-static {}, Lcom/kstudio/bootstrap/ChronoLogin;->access$400()Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;

    move-result-object v0

    if-eqz v0, :cond_0

    invoke-static {}, Lcom/kstudio/bootstrap/ChronoLogin;->access$400()Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;

    move-result-object v0

    iget-object v0, v0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->owner:Landroid/app/Activity;

    if-ne v0, p1, :cond_0

    invoke-static {}, Lcom/kstudio/bootstrap/ChronoLogin;->access$400()Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;

    move-result-object v0

    invoke-virtual {v0}, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->close()V

    .line 380
    :cond_0
    invoke-static {}, Lcom/kstudio/bootstrap/ChronoLogin;->access$000()Ljava/lang/ref/WeakReference;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/ref/WeakReference;->get()Ljava/lang/Object;

    move-result-object v0

    if-ne v0, p1, :cond_1

    invoke-static {}, Lcom/kstudio/bootstrap/ChronoLogin;->access$000()Ljava/lang/ref/WeakReference;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/ref/WeakReference;->clear()V

    .line 381
    :cond_1
    return-void
.end method

.method public onActivityPaused(Landroid/app/Activity;)V
    .locals 1

    .line 374
    invoke-static {}, Lcom/kstudio/bootstrap/ChronoLogin;->access$400()Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;

    move-result-object v0

    if-eqz v0, :cond_0

    invoke-static {}, Lcom/kstudio/bootstrap/ChronoLogin;->access$400()Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;

    move-result-object v0

    iget-object v0, v0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->owner:Landroid/app/Activity;

    if-ne v0, p1, :cond_0

    invoke-static {}, Lcom/kstudio/bootstrap/ChronoLogin;->access$400()Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;

    move-result-object p1

    iget-object p1, p1, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->web:Landroid/webkit/WebView;

    if-eqz p1, :cond_0

    invoke-static {}, Lcom/kstudio/bootstrap/ChronoLogin;->access$400()Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;

    move-result-object p1

    iget-object p1, p1, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->web:Landroid/webkit/WebView;

    invoke-virtual {p1}, Landroid/webkit/WebView;->onPause()V

    .line 375
    :cond_0
    return-void
.end method

.method public onActivityResumed(Landroid/app/Activity;)V
    .locals 1

    .line 370
    new-instance v0, Ljava/lang/ref/WeakReference;

    invoke-direct {v0, p1}, Ljava/lang/ref/WeakReference;-><init>(Ljava/lang/Object;)V

    invoke-static {v0}, Lcom/kstudio/bootstrap/ChronoLogin;->access$002(Ljava/lang/ref/WeakReference;)Ljava/lang/ref/WeakReference;

    .line 371
    invoke-static {}, Lcom/kstudio/bootstrap/ChronoLogin;->access$400()Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;

    move-result-object v0

    if-eqz v0, :cond_0

    invoke-static {}, Lcom/kstudio/bootstrap/ChronoLogin;->access$400()Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;

    move-result-object v0

    iget-object v0, v0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->owner:Landroid/app/Activity;

    if-ne v0, p1, :cond_0

    invoke-static {}, Lcom/kstudio/bootstrap/ChronoLogin;->access$400()Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;

    move-result-object p1

    iget-object p1, p1, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->web:Landroid/webkit/WebView;

    if-eqz p1, :cond_0

    invoke-static {}, Lcom/kstudio/bootstrap/ChronoLogin;->access$400()Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;

    move-result-object p1

    iget-object p1, p1, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->web:Landroid/webkit/WebView;

    invoke-virtual {p1}, Landroid/webkit/WebView;->onResume()V

    .line 372
    :cond_0
    return-void
.end method

.method public onActivitySaveInstanceState(Landroid/app/Activity;Landroid/os/Bundle;)V
    .locals 0

    .line 377
    return-void
.end method

.method public onActivityStarted(Landroid/app/Activity;)V
    .locals 0

    .line 368
    return-void
.end method

.method public onActivityStopped(Landroid/app/Activity;)V
    .locals 0

    .line 376
    return-void
.end method
