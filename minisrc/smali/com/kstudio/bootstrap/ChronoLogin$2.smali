.class Lcom/kstudio/bootstrap/ChronoLogin$2;
.super Ljava/lang/Object;
.source "ChronoLogin.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/kstudio/bootstrap/ChronoLogin;->openLogin(Ljava/lang/String;)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic val$url:Ljava/lang/String;


# direct methods
.method constructor <init>(Ljava/lang/String;)V
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 94
    iput-object p1, p0, Lcom/kstudio/bootstrap/ChronoLogin$2;->val$url:Ljava/lang/String;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 5

    .line 96
    invoke-static {}, Lcom/kstudio/bootstrap/ChronoLogin;->access$000()Ljava/lang/ref/WeakReference;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/ref/WeakReference;->get()Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Landroid/app/Activity;

    .line 97
    invoke-static {v0}, Lcom/kstudio/bootstrap/ChronoLogin;->access$300(Landroid/app/Activity;)Z

    move-result v1

    const-string v2, "ChronoLogin"

    if-nez v1, :cond_0

    .line 98
    const-string v0, "No active Activity for login dialog"

    invoke-static {v2, v0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I

    .line 99
    return-void

    .line 101
    :cond_0
    iget-object v1, p0, Lcom/kstudio/bootstrap/ChronoLogin$2;->val$url:Ljava/lang/String;

    invoke-static {v1}, Lcom/kstudio/bootstrap/ChronoLogin$Origin;->fromLoginUrl(Ljava/lang/String;)Lcom/kstudio/bootstrap/ChronoLogin$Origin;

    move-result-object v1

    .line 102
    if-nez v1, :cond_1

    .line 103
    const-string v0, "Rejected login URL outside the configured core origin"

    invoke-static {v2, v0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I

    .line 104
    return-void

    .line 106
    :cond_1
    invoke-static {}, Lcom/kstudio/bootstrap/ChronoLogin;->access$400()Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;

    move-result-object v3

    if-eqz v3, :cond_2

    invoke-static {}, Lcom/kstudio/bootstrap/ChronoLogin;->access$400()Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;

    move-result-object v3

    iget-object v3, v3, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->owner:Landroid/app/Activity;

    if-ne v3, v0, :cond_2

    invoke-static {}, Lcom/kstudio/bootstrap/ChronoLogin;->access$400()Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;

    move-result-object v3

    iget-object v3, v3, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->initialUrl:Ljava/lang/String;

    iget-object v4, p0, Lcom/kstudio/bootstrap/ChronoLogin$2;->val$url:Ljava/lang/String;

    invoke-virtual {v3, v4}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-eqz v3, :cond_2

    return-void

    .line 107
    :cond_2
    invoke-static {}, Lcom/kstudio/bootstrap/ChronoLogin;->access$400()Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;

    move-result-object v3

    if-eqz v3, :cond_3

    invoke-static {}, Lcom/kstudio/bootstrap/ChronoLogin;->access$400()Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;

    move-result-object v3

    invoke-virtual {v3}, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->close()V

    .line 109
    :cond_3
    :try_start_0
    new-instance v3, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;

    iget-object v4, p0, Lcom/kstudio/bootstrap/ChronoLogin$2;->val$url:Ljava/lang/String;

    invoke-direct {v3, v0, v4, v1}, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;-><init>(Landroid/app/Activity;Ljava/lang/String;Lcom/kstudio/bootstrap/ChronoLogin$Origin;)V

    .line 110
    invoke-static {v3}, Lcom/kstudio/bootstrap/ChronoLogin;->access$402(Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;)Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;

    .line 111
    invoke-virtual {v3}, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->show()V
    :try_end_0
    .catch Ljava/lang/RuntimeException; {:try_start_0 .. :try_end_0} :catch_1
    .catch Ljava/lang/LinkageError; {:try_start_0 .. :try_end_0} :catch_0

    .line 116
    goto :goto_1

    .line 112
    :catch_0
    move-exception v1

    goto :goto_0

    :catch_1
    move-exception v1

    .line 113
    :goto_0
    invoke-static {}, Lcom/kstudio/bootstrap/ChronoLogin;->access$400()Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;

    move-result-object v3

    if-eqz v3, :cond_4

    invoke-static {}, Lcom/kstudio/bootstrap/ChronoLogin;->access$400()Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;

    move-result-object v3

    invoke-virtual {v3}, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->close()V

    .line 114
    :cond_4
    const-string v3, "Cannot show login WebView"

    invoke-static {v2, v3, v1}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    .line 115
    const-string v1, "Sign in could not be opened. Please try again."

    const/4 v2, 0x1

    invoke-static {v0, v1, v2}, Landroid/widget/Toast;->makeText(Landroid/content/Context;Ljava/lang/CharSequence;I)Landroid/widget/Toast;

    move-result-object v0

    invoke-virtual {v0}, Landroid/widget/Toast;->show()V

    .line 117
    :goto_1
    return-void
.end method
