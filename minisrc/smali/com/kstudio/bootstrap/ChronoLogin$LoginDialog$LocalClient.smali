.class Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog$LocalClient;
.super Landroid/webkit/WebViewClient;
.source "ChronoLogin.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = "LocalClient"
.end annotation


# instance fields
.field final synthetic this$0:Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;


# direct methods
.method constructor <init>(Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;)V
    .locals 0
    .annotation system Ldalvik/annotation/MethodParameters;
        accessFlags = {
            0x8010
        }
        names = {
            null
        }
    .end annotation

    .line 617
    iput-object p1, p0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog$LocalClient;->this$0:Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;

    invoke-direct {p0}, Landroid/webkit/WebViewClient;-><init>()V

    return-void
.end method

.method private blocked()Landroid/webkit/WebResourceResponse;
    .locals 7

    .line 671
    new-instance v0, Landroid/webkit/WebResourceResponse;

    new-instance v6, Ljava/io/ByteArrayInputStream;

    const/4 v1, 0x0

    new-array v1, v1, [B

    invoke-direct {v6, v1}, Ljava/io/ByteArrayInputStream;-><init>([B)V

    const-string v1, "text/plain"

    const-string v2, "UTF-8"

    const/16 v3, 0x193

    const-string v4, "Blocked"

    const/4 v5, 0x0

    invoke-direct/range {v0 .. v6}, Landroid/webkit/WebResourceResponse;-><init>(Ljava/lang/String;Ljava/lang/String;ILjava/lang/String;Ljava/util/Map;Ljava/io/InputStream;)V

    return-object v0
.end method

.method private handleNavigation(Ljava/lang/String;)Z
    .locals 11

    .line 619
    iget-object v0, p0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog$LocalClient;->this$0:Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;

    iget-object v0, v0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->origin:Lcom/kstudio/bootstrap/ChronoLogin$Origin;

    invoke-virtual {v0, p1}, Lcom/kstudio/bootstrap/ChronoLogin$Origin;->allows(Ljava/lang/String;)Z

    move-result v0

    const/4 v1, 0x1

    if-nez v0, :cond_0

    return v1

    .line 621
    :cond_0
    :try_start_0
    new-instance v0, Ljava/net/URI;

    invoke-direct {v0, p1}, Ljava/net/URI;-><init>(Ljava/lang/String;)V

    .line 622
    const-string p1, "/chrono/expired"

    invoke-virtual {v0}, Ljava/net/URI;->getPath()Ljava/lang/String;

    move-result-object v2

    invoke-virtual {p1, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p1

    if-eqz p1, :cond_1

    .line 623
    invoke-static {}, Lcom/kstudio/bootstrap/ChronoLogin;->showSessionExpired()V

    .line 624
    return v1

    .line 626
    :cond_1
    const-string p1, "/chrono/complete"

    invoke-virtual {v0}, Ljava/net/URI;->getPath()Ljava/lang/String;

    move-result-object v2

    invoke-virtual {p1, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p1

    const/4 v2, 0x0

    if-nez p1, :cond_2

    return v2

    .line 627
    :cond_2
    invoke-virtual {v0}, Ljava/net/URI;->getRawQuery()Ljava/lang/String;

    move-result-object p1

    .line 630
    iget-object v0, p0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog$LocalClient;->this$0:Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;

    iget-boolean v0, v0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->disposed:Z

    if-nez v0, :cond_5

    if-eqz p1, :cond_5

    const-string v0, "handoff="

    invoke-virtual {p1, v0}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_5

    invoke-virtual {p1}, Ljava/lang/String;->length()I

    move-result v0

    const/16 v3, 0x3e80

    if-gt v0, v3, :cond_5

    .line 632
    new-instance v0, Lorg/json/JSONObject;

    const/16 v3, 0x8

    invoke-virtual {p1, v3}, Ljava/lang/String;->substring(I)Ljava/lang/String;

    move-result-object p1

    const-string v3, "UTF-8"

    invoke-static {p1, v3}, Ljava/net/URLDecoder;->decode(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    invoke-direct {v0, p1}, Lorg/json/JSONObject;-><init>(Ljava/lang/String;)V

    .line 633
    invoke-static {v0}, Lcom/kstudio/bootstrap/ChronoLogin;->access$1100(Lorg/json/JSONObject;)V

    .line 634
    const-string p1, "account_id"

    invoke-virtual {v0, p1}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v3

    .line 635
    const-string p1, "token"

    invoke-virtual {v0, p1}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v4

    .line 636
    const-string p1, "[0-9]{1,20}"

    invoke-virtual {v3, p1}, Ljava/lang/String;->matches(Ljava/lang/String;)Z

    move-result p1

    if-eqz p1, :cond_4

    invoke-virtual {v4}, Ljava/lang/String;->length()I

    move-result p1

    const/16 v5, 0x2000

    if-gt p1, v5, :cond_4

    const-string p1, "[A-Za-z0-9_-]+\\.[A-Za-z0-9_-]+\\.[A-Za-z0-9_-]+"

    .line 637
    invoke-virtual {v4, p1}, Ljava/lang/String;->matches(Ljava/lang/String;)Z

    move-result p1

    if-eqz p1, :cond_4

    .line 639
    const-string p1, "session_time"

    invoke-virtual {v0, p1}, Lorg/json/JSONObject;->getLong(Ljava/lang/String;)J

    move-result-wide v5

    .line 640
    const-string p1, "vip_time"

    invoke-virtual {v0, p1}, Lorg/json/JSONObject;->getLong(Ljava/lang/String;)J

    move-result-wide v7

    .line 641
    const-string p1, "server_time"

    invoke-virtual {v0, p1}, Lorg/json/JSONObject;->getLong(Ljava/lang/String;)J

    move-result-wide v9

    .line 642
    invoke-static {}, Lcom/kstudio/bootstrap/ChronoLogin;->access$600()Ljava/lang/Object;

    move-result-object p1

    monitor-enter p1
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_1
    .catch Ljava/lang/LinkageError; {:try_start_0 .. :try_end_0} :catch_0

    .line 643
    :try_start_1
    invoke-static {}, Lcom/kstudio/bootstrap/ChronoLogin;->access$708()J

    invoke-static {v2}, Lcom/kstudio/bootstrap/ChronoLogin;->access$1202(Z)Z

    .line 644
    iget-object v2, p0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog$LocalClient;->this$0:Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;

    iget-object v2, v2, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->initialUrl:Ljava/lang/String;

    invoke-static {v0, v2}, Lcom/kstudio/bootstrap/ChronoLogin;->access$1400(Lorg/json/JSONObject;Ljava/lang/String;)V

    .line 645
    invoke-static/range {v3 .. v10}, Lcom/kstudio/bootstrap/ChronoLogin;->access$1300(Ljava/lang/String;Ljava/lang/String;JJJ)Z

    move-result v0

    if-eqz v0, :cond_3

    .line 648
    monitor-exit p1
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    .line 649
    :try_start_2
    iget-object p1, p0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog$LocalClient;->this$0:Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;

    invoke-virtual {p1}, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->close()V
    :try_end_2
    .catch Ljava/lang/Exception; {:try_start_2 .. :try_end_2} :catch_1
    .catch Ljava/lang/LinkageError; {:try_start_2 .. :try_end_2} :catch_0

    .line 654
    goto :goto_1

    .line 646
    :cond_3
    :try_start_3
    invoke-static {}, Lcom/kstudio/bootstrap/ChronoLogin;->access$1500()Landroid/util/AtomicFile;

    move-result-object v0

    invoke-virtual {v0}, Landroid/util/AtomicFile;->delete()V

    new-instance v0, Ljava/lang/IllegalArgumentException;

    const-string v2, "Login not ready"

    invoke-direct {v0, v2}, Ljava/lang/IllegalArgumentException;-><init>(Ljava/lang/String;)V

    throw v0

    .line 648
    :catchall_0
    move-exception v0

    monitor-exit p1
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_0

    :try_start_4
    throw v0

    .line 638
    :cond_4
    new-instance p1, Ljava/lang/IllegalArgumentException;

    const-string v0, "Invalid handoff fields"

    invoke-direct {p1, v0}, Ljava/lang/IllegalArgumentException;-><init>(Ljava/lang/String;)V

    throw p1

    .line 631
    :cond_5
    new-instance p1, Ljava/lang/IllegalArgumentException;

    const-string v0, "Invalid handoff"

    invoke-direct {p1, v0}, Ljava/lang/IllegalArgumentException;-><init>(Ljava/lang/String;)V

    throw p1
    :try_end_4
    .catch Ljava/lang/Exception; {:try_start_4 .. :try_end_4} :catch_1
    .catch Ljava/lang/LinkageError; {:try_start_4 .. :try_end_4} :catch_0

    .line 650
    :catch_0
    move-exception v0

    goto :goto_0

    :catch_1
    move-exception v0

    .line 652
    :goto_0
    const-string p1, "ChronoLogin"

    const-string v0, "Local login handoff rejected"

    invoke-static {p1, v0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I

    .line 653
    iget-object p1, p0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog$LocalClient;->this$0:Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;

    const-string v0, "Sign in could not be completed. Please try again."

    invoke-virtual {p1, v0}, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->showError(Ljava/lang/String;)V

    .line 655
    :goto_1
    return v1
.end method


# virtual methods
.method public onPageFinished(Landroid/webkit/WebView;Ljava/lang/String;)V
    .locals 0

    .line 682
    iget-object p2, p0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog$LocalClient;->this$0:Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;

    iget-boolean p2, p2, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->disposed:Z

    if-nez p2, :cond_0

    iget-object p2, p0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog$LocalClient;->this$0:Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;

    iget-object p2, p2, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->web:Landroid/webkit/WebView;

    if-ne p1, p2, :cond_0

    iget-object p1, p0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog$LocalClient;->this$0:Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;

    iget-object p1, p1, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->progress:Landroid/widget/ProgressBar;

    const/16 p2, 0x8

    invoke-virtual {p1, p2}, Landroid/widget/ProgressBar;->setVisibility(I)V

    .line 683
    :cond_0
    return-void
.end method

.method public onPageStarted(Landroid/webkit/WebView;Ljava/lang/String;Landroid/graphics/Bitmap;)V
    .locals 0

    .line 675
    iget-object p3, p0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog$LocalClient;->this$0:Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;

    iget-boolean p3, p3, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->disposed:Z

    if-nez p3, :cond_3

    iget-object p3, p0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog$LocalClient;->this$0:Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;

    iget-object p3, p3, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->web:Landroid/webkit/WebView;

    if-eq p1, p3, :cond_0

    goto :goto_0

    .line 676
    :cond_0
    iget-object p3, p0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog$LocalClient;->this$0:Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;

    iget-object p3, p3, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->origin:Lcom/kstudio/bootstrap/ChronoLogin$Origin;

    invoke-virtual {p3, p2}, Lcom/kstudio/bootstrap/ChronoLogin$Origin;->allows(Ljava/lang/String;)Z

    move-result p2

    if-nez p2, :cond_1

    invoke-virtual {p1}, Landroid/webkit/WebView;->stopLoading()V

    return-void

    .line 679
    :cond_1
    iget-object p1, p0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog$LocalClient;->this$0:Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;

    iget-boolean p1, p1, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->pageFailed:Z

    if-nez p1, :cond_2

    iget-object p1, p0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog$LocalClient;->this$0:Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;

    iget-object p1, p1, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->progress:Landroid/widget/ProgressBar;

    const/4 p2, 0x0

    invoke-virtual {p1, p2}, Landroid/widget/ProgressBar;->setVisibility(I)V

    .line 680
    :cond_2
    return-void

    .line 675
    :cond_3
    :goto_0
    return-void
.end method

.method public onReceivedError(Landroid/webkit/WebView;ILjava/lang/String;Ljava/lang/String;)V
    .locals 0

    .line 695
    iget-object p2, p0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog$LocalClient;->this$0:Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;

    iget-object p2, p2, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->web:Landroid/webkit/WebView;

    if-ne p1, p2, :cond_0

    iget-object p1, p0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog$LocalClient;->this$0:Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;

    const-string p2, "Sign in could not be loaded. Check your connection and try again."

    invoke-virtual {p1, p2}, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->showError(Ljava/lang/String;)V

    .line 696
    :cond_0
    return-void
.end method

.method public onReceivedHttpError(Landroid/webkit/WebView;Landroid/webkit/WebResourceRequest;Landroid/webkit/WebResourceResponse;)V
    .locals 1

    .line 689
    iget-object v0, p0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog$LocalClient;->this$0:Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;

    iget-object v0, v0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->web:Landroid/webkit/WebView;

    if-ne p1, v0, :cond_0

    invoke-interface {p2}, Landroid/webkit/WebResourceRequest;->isForMainFrame()Z

    move-result p1

    if-eqz p1, :cond_0

    .line 690
    new-instance p1, Ljava/lang/StringBuilder;

    invoke-direct {p1}, Ljava/lang/StringBuilder;-><init>()V

    const-string p2, "Sign-in page unavailable (HTTP "

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p3}, Landroid/webkit/WebResourceResponse;->getStatusCode()I

    move-result p2

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object p1

    const-string p2, ")"

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    const-string p2, "ChronoLogin"

    invoke-static {p2, p1}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 691
    iget-object p1, p0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog$LocalClient;->this$0:Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;

    const-string p2, "CHRONO is unavailable. Please try again shortly."

    invoke-virtual {p1, p2}, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->showError(Ljava/lang/String;)V

    .line 693
    :cond_0
    return-void
.end method

.method public onReceivedSslError(Landroid/webkit/WebView;Landroid/webkit/SslErrorHandler;Landroid/net/http/SslError;)V
    .locals 0

    .line 685
    invoke-virtual {p2}, Landroid/webkit/SslErrorHandler;->cancel()V

    .line 686
    iget-object p2, p0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog$LocalClient;->this$0:Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;

    iget-object p2, p2, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->web:Landroid/webkit/WebView;

    if-ne p1, p2, :cond_0

    iget-object p1, p0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog$LocalClient;->this$0:Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;

    const-string p2, "A secure connection could not be established. Please try again later."

    invoke-virtual {p1, p2}, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->showError(Ljava/lang/String;)V

    .line 687
    :cond_0
    return-void
.end method

.method public shouldInterceptRequest(Landroid/webkit/WebView;Landroid/webkit/WebResourceRequest;)Landroid/webkit/WebResourceResponse;
    .locals 0

    .line 668
    iget-object p1, p0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog$LocalClient;->this$0:Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;

    iget-object p1, p1, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->origin:Lcom/kstudio/bootstrap/ChronoLogin$Origin;

    invoke-interface {p2}, Landroid/webkit/WebResourceRequest;->getUrl()Landroid/net/Uri;

    move-result-object p2

    invoke-virtual {p2}, Landroid/net/Uri;->toString()Ljava/lang/String;

    move-result-object p2

    invoke-virtual {p1, p2}, Lcom/kstudio/bootstrap/ChronoLogin$Origin;->allows(Ljava/lang/String;)Z

    move-result p1

    if-eqz p1, :cond_0

    const/4 p1, 0x0

    goto :goto_0

    :cond_0
    invoke-direct {p0}, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog$LocalClient;->blocked()Landroid/webkit/WebResourceResponse;

    move-result-object p1

    :goto_0
    return-object p1
.end method

.method public shouldInterceptRequest(Landroid/webkit/WebView;Ljava/lang/String;)Landroid/webkit/WebResourceResponse;
    .locals 0

    .line 665
    iget-object p1, p0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog$LocalClient;->this$0:Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;

    iget-object p1, p1, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->origin:Lcom/kstudio/bootstrap/ChronoLogin$Origin;

    invoke-virtual {p1, p2}, Lcom/kstudio/bootstrap/ChronoLogin$Origin;->allows(Ljava/lang/String;)Z

    move-result p1

    if-eqz p1, :cond_0

    const/4 p1, 0x0

    goto :goto_0

    :cond_0
    invoke-direct {p0}, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog$LocalClient;->blocked()Landroid/webkit/WebResourceResponse;

    move-result-object p1

    :goto_0
    return-object p1
.end method

.method public shouldOverrideUrlLoading(Landroid/webkit/WebView;Landroid/webkit/WebResourceRequest;)Z
    .locals 1

    .line 661
    iget-object v0, p0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog$LocalClient;->this$0:Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;

    iget-boolean v0, v0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->disposed:Z

    if-nez v0, :cond_2

    iget-object v0, p0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog$LocalClient;->this$0:Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;

    iget-object v0, v0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->web:Landroid/webkit/WebView;

    if-ne p1, v0, :cond_2

    invoke-interface {p2}, Landroid/webkit/WebResourceRequest;->isForMainFrame()Z

    move-result p1

    if-eqz p1, :cond_0

    .line 662
    invoke-interface {p2}, Landroid/webkit/WebResourceRequest;->getUrl()Landroid/net/Uri;

    move-result-object p1

    invoke-virtual {p1}, Landroid/net/Uri;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-direct {p0, p1}, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog$LocalClient;->handleNavigation(Ljava/lang/String;)Z

    move-result p1

    if-eqz p1, :cond_1

    goto :goto_0

    :cond_0
    iget-object p1, p0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog$LocalClient;->this$0:Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;

    iget-object p1, p1, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->origin:Lcom/kstudio/bootstrap/ChronoLogin$Origin;

    invoke-interface {p2}, Landroid/webkit/WebResourceRequest;->getUrl()Landroid/net/Uri;

    move-result-object p2

    invoke-virtual {p2}, Landroid/net/Uri;->toString()Ljava/lang/String;

    move-result-object p2

    invoke-virtual {p1, p2}, Lcom/kstudio/bootstrap/ChronoLogin$Origin;->allows(Ljava/lang/String;)Z

    move-result p1

    if-nez p1, :cond_1

    :goto_0
    goto :goto_1

    :cond_1
    const/4 p1, 0x0

    goto :goto_2

    :cond_2
    :goto_1
    const/4 p1, 0x1

    .line 661
    :goto_2
    return p1
.end method

.method public shouldOverrideUrlLoading(Landroid/webkit/WebView;Ljava/lang/String;)Z
    .locals 1

    .line 658
    iget-object v0, p0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog$LocalClient;->this$0:Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;

    iget-boolean v0, v0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->disposed:Z

    if-nez v0, :cond_1

    iget-object v0, p0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog$LocalClient;->this$0:Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;

    iget-object v0, v0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->web:Landroid/webkit/WebView;

    if-ne p1, v0, :cond_1

    invoke-direct {p0, p2}, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog$LocalClient;->handleNavigation(Ljava/lang/String;)Z

    move-result p1

    if-eqz p1, :cond_0

    goto :goto_0

    :cond_0
    const/4 p1, 0x0

    goto :goto_1

    :cond_1
    :goto_0
    const/4 p1, 0x1

    :goto_1
    return p1
.end method
