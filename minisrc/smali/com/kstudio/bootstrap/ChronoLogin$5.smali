.class Lcom/kstudio/bootstrap/ChronoLogin$5;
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


# instance fields
.field final synthetic val$loginUrl:Ljava/lang/String;

.field final synthetic val$saved:Lorg/json/JSONObject;


# direct methods
.method constructor <init>(Ljava/lang/String;Lorg/json/JSONObject;)V
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 323
    iput-object p1, p0, Lcom/kstudio/bootstrap/ChronoLogin$5;->val$loginUrl:Ljava/lang/String;

    iput-object p2, p0, Lcom/kstudio/bootstrap/ChronoLogin$5;->val$saved:Lorg/json/JSONObject;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 5

    .line 325
    const-string v0, "ChronoLogin"

    :try_start_0
    iget-object v1, p0, Lcom/kstudio/bootstrap/ChronoLogin$5;->val$loginUrl:Ljava/lang/String;

    const-string v2, "/chrono/logout"

    iget-object v3, p0, Lcom/kstudio/bootstrap/ChronoLogin$5;->val$saved:Lorg/json/JSONObject;

    const-string v4, "token"

    invoke-virtual {v3, v4}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v3

    invoke-static {v1, v2, v3}, Lcom/kstudio/bootstrap/ChronoLogin;->access$1000(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Lorg/json/JSONObject;

    const-string v1, "CHRONO session revoked"

    invoke-static {v0, v1}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_0
    .catch Lcom/kstudio/bootstrap/ChronoLogin$SessionRejected; {:try_start_0 .. :try_end_0} :catch_1
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    goto :goto_0

    .line 327
    :catch_0
    move-exception v1

    const-string v1, "CHRONO remote logout unavailable; local session removed"

    invoke-static {v0, v1}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I

    goto :goto_1

    .line 326
    :catch_1
    move-exception v0

    .line 327
    :goto_0
    nop

    .line 328
    :goto_1
    return-void
.end method
