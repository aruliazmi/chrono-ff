.class Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog$3;
.super Ljava/lang/Object;
.source "ChronoLogin.java"

# interfaces
.implements Landroid/content/DialogInterface$OnKeyListener;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;-><init>(Landroid/app/Activity;Ljava/lang/String;Lcom/kstudio/bootstrap/ChronoLogin$Origin;)V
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

    .line 484
    iput-object p1, p0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog$3;->this$0:Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public onKey(Landroid/content/DialogInterface;ILandroid/view/KeyEvent;)Z
    .locals 0

    .line 486
    const/4 p1, 0x4

    if-eq p2, p1, :cond_0

    const/4 p1, 0x0

    return p1

    .line 487
    :cond_0
    invoke-virtual {p3}, Landroid/view/KeyEvent;->getAction()I

    move-result p1

    const/4 p2, 0x1

    if-ne p1, p2, :cond_2

    iget-object p1, p0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog$3;->this$0:Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;

    iget-boolean p1, p1, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->disposed:Z

    if-nez p1, :cond_2

    .line 488
    iget-object p1, p0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog$3;->this$0:Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;

    iget-object p1, p1, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->web:Landroid/webkit/WebView;

    if-eqz p1, :cond_1

    iget-object p1, p0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog$3;->this$0:Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;

    iget-object p1, p1, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->web:Landroid/webkit/WebView;

    invoke-virtual {p1}, Landroid/webkit/WebView;->canGoBack()Z

    move-result p1

    if-eqz p1, :cond_1

    iget-object p1, p0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog$3;->this$0:Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;

    iget-object p1, p1, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->web:Landroid/webkit/WebView;

    invoke-virtual {p1}, Landroid/webkit/WebView;->goBack()V

    goto :goto_0

    .line 489
    :cond_1
    iget-object p1, p0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog$3;->this$0:Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;

    invoke-virtual {p1}, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->close()V

    .line 491
    :cond_2
    :goto_0
    return p2
.end method
