.class Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog$2;
.super Ljava/lang/Object;
.source "ChronoLogin.java"

# interfaces
.implements Landroid/view/View$OnClickListener;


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

    .line 475
    iput-object p1, p0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog$2;->this$0:Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public onClick(Landroid/view/View;)V
    .locals 0

    .line 476
    iget-object p1, p0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog$2;->this$0:Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;

    invoke-virtual {p1}, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->loadLogin()V

    return-void
.end method
