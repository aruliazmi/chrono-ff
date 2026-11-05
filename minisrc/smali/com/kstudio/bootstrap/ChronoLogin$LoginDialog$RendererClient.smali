.class final Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog$RendererClient;
.super Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog$LocalClient;
.source "ChronoLogin.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x10
    name = "RendererClient"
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

    .line 606
    iput-object p1, p0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog$RendererClient;->this$0:Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;

    invoke-direct {p0, p1}, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog$LocalClient;-><init>(Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;)V

    return-void
.end method


# virtual methods
.method public onRenderProcessGone(Landroid/webkit/WebView;Landroid/webkit/RenderProcessGoneDetail;)Z
    .locals 1

    .line 608
    iget-object p2, p0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog$RendererClient;->this$0:Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;

    iget-object p2, p2, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->web:Landroid/webkit/WebView;

    const/4 v0, 0x1

    if-ne p1, p2, :cond_0

    .line 609
    iget-object p1, p0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog$RendererClient;->this$0:Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;

    invoke-static {p1, v0}, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->access$1600(Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;Z)V

    .line 610
    iget-object p1, p0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog$RendererClient;->this$0:Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;

    const-string p2, "Sign in was interrupted. Please try again."

    invoke-virtual {p1, p2}, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->showError(Ljava/lang/String;)V

    .line 611
    const-string p1, "ChronoLogin"

    const-string p2, "Sign-in renderer exited; the game remains available"

    invoke-static {p1, p2}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I

    .line 613
    :cond_0
    return v0
.end method
