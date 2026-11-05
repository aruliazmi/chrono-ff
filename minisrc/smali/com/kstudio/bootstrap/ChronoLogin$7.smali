.class Lcom/kstudio/bootstrap/ChronoLogin$7;
.super Ljava/lang/Object;
.source "ChronoLogin.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/kstudio/bootstrap/ChronoLogin;->showSessionExpired()V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# direct methods
.method constructor <init>()V
    .locals 0

    .line 340
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 3

    .line 342
    invoke-static {}, Lcom/kstudio/bootstrap/ChronoLogin;->access$000()Ljava/lang/ref/WeakReference;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/ref/WeakReference;->get()Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Landroid/app/Activity;

    .line 343
    invoke-static {v0}, Lcom/kstudio/bootstrap/ChronoLogin;->access$300(Landroid/app/Activity;)Z

    move-result v1

    if-nez v1, :cond_0

    return-void

    .line 344
    :cond_0
    invoke-static {}, Lcom/kstudio/bootstrap/ChronoLogin;->access$400()Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;

    move-result-object v1

    if-eqz v1, :cond_1

    invoke-static {}, Lcom/kstudio/bootstrap/ChronoLogin;->access$400()Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;

    move-result-object v1

    invoke-virtual {v1}, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->close()V

    .line 345
    :cond_1
    new-instance v1, Landroid/app/AlertDialog$Builder;

    invoke-direct {v1, v0}, Landroid/app/AlertDialog$Builder;-><init>(Landroid/content/Context;)V

    const-string v0, "CHRONO"

    invoke-virtual {v1, v0}, Landroid/app/AlertDialog$Builder;->setTitle(Ljava/lang/CharSequence;)Landroid/app/AlertDialog$Builder;

    move-result-object v0

    .line 346
    const-string v1, "Please verify your userid on https://chronoprojects.com/verify\n"

    invoke-virtual {v0, v1}, Landroid/app/AlertDialog$Builder;->setMessage(Ljava/lang/CharSequence;)Landroid/app/AlertDialog$Builder;

    move-result-object v0

    const-string v1, "OK"

    const/4 v2, 0x0

    invoke-virtual {v0, v1, v2}, Landroid/app/AlertDialog$Builder;->setPositiveButton(Ljava/lang/CharSequence;Landroid/content/DialogInterface$OnClickListener;)Landroid/app/AlertDialog$Builder;

    move-result-object v0

    invoke-virtual {v0}, Landroid/app/AlertDialog$Builder;->show()Landroid/app/AlertDialog;

    .line 347
    return-void
.end method
