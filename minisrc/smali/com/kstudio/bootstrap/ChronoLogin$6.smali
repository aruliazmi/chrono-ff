.class Lcom/kstudio/bootstrap/ChronoLogin$6;
.super Ljava/lang/Object;
.source "ChronoLogin.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/kstudio/bootstrap/ChronoLogin;->forgetSession(Ljava/lang/String;)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# direct methods
.method constructor <init>()V
    .locals 0

    .line 330
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 1

    .line 330
    invoke-static {}, Lcom/kstudio/bootstrap/ChronoLogin;->access$400()Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;

    move-result-object v0

    if-eqz v0, :cond_0

    invoke-static {}, Lcom/kstudio/bootstrap/ChronoLogin;->access$400()Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;

    move-result-object v0

    invoke-virtual {v0}, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->close()V

    :cond_0
    return-void
.end method
