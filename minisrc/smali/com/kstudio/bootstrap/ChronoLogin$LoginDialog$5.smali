.class Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog$5;
.super Landroid/webkit/WebChromeClient;
.source "ChronoLogin.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->createWebView()V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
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

    .line 557
    iput-object p1, p0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog$5;->this$0:Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;

    invoke-direct {p0}, Landroid/webkit/WebChromeClient;-><init>()V

    return-void
.end method


# virtual methods
.method public onPermissionRequest(Landroid/webkit/PermissionRequest;)V
    .locals 0

    .line 561
    invoke-virtual {p1}, Landroid/webkit/PermissionRequest;->deny()V

    return-void
.end method

.method public onProgressChanged(Landroid/webkit/WebView;I)V
    .locals 1

    .line 559
    iget-object v0, p0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog$5;->this$0:Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;

    iget-boolean v0, v0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->disposed:Z

    if-nez v0, :cond_0

    iget-object v0, p0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog$5;->this$0:Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;

    iget-object v0, v0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->web:Landroid/webkit/WebView;

    if-ne p1, v0, :cond_0

    iget-object p1, p0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog$5;->this$0:Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;

    iget-object p1, p1, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->progress:Landroid/widget/ProgressBar;

    invoke-virtual {p1, p2}, Landroid/widget/ProgressBar;->setProgress(I)V

    .line 560
    :cond_0
    return-void
.end method
