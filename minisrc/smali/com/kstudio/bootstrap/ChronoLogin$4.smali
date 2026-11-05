.class Lcom/kstudio/bootstrap/ChronoLogin$4;
.super Ljava/lang/Object;
.source "ChronoLogin.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/kstudio/bootstrap/ChronoLogin;->restoreSession(Ljava/lang/String;)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic val$generation:J

.field final synthetic val$loginUrl:Ljava/lang/String;

.field final synthetic val$saved:Lorg/json/JSONObject;


# direct methods
.method constructor <init>(Ljava/lang/String;Lorg/json/JSONObject;J)V
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 285
    iput-object p1, p0, Lcom/kstudio/bootstrap/ChronoLogin$4;->val$loginUrl:Ljava/lang/String;

    iput-object p2, p0, Lcom/kstudio/bootstrap/ChronoLogin$4;->val$saved:Lorg/json/JSONObject;

    iput-wide p3, p0, Lcom/kstudio/bootstrap/ChronoLogin$4;->val$generation:J

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 7

    .line 288
    :try_start_0
    iget-object v0, p0, Lcom/kstudio/bootstrap/ChronoLogin$4;->val$loginUrl:Ljava/lang/String;

    const-string v1, "/chrono/session"

    iget-object v2, p0, Lcom/kstudio/bootstrap/ChronoLogin$4;->val$saved:Lorg/json/JSONObject;

    const-string v3, "token"

    invoke-virtual {v2, v3}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    invoke-static {v0, v1, v2}, Lcom/kstudio/bootstrap/ChronoLogin;->access$1000(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Lorg/json/JSONObject;

    move-result-object v0

    .line 289
    invoke-static {v0}, Lcom/kstudio/bootstrap/ChronoLogin;->access$1100(Lorg/json/JSONObject;)V

    .line 290
    new-instance v1, Lcom/kstudio/bootstrap/ChronoLogin$4$1;

    invoke-direct {v1, p0, v0}, Lcom/kstudio/bootstrap/ChronoLogin$4$1;-><init>(Lcom/kstudio/bootstrap/ChronoLogin$4;Lorg/json/JSONObject;)V

    invoke-static {v1}, Lcom/kstudio/bootstrap/ChronoLogin;->access$900(Ljava/lang/Runnable;)V
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    .line 312
    goto :goto_0

    .line 305
    :catch_0
    move-exception v0

    .line 306
    invoke-static {}, Lcom/kstudio/bootstrap/ChronoLogin;->access$600()Ljava/lang/Object;

    move-result-object v1

    monitor-enter v1

    .line 307
    :try_start_1
    iget-wide v2, p0, Lcom/kstudio/bootstrap/ChronoLogin$4;->val$generation:J

    invoke-static {}, Lcom/kstudio/bootstrap/ChronoLogin;->access$700()J

    move-result-wide v4

    cmp-long v6, v2, v4

    if-eqz v6, :cond_0

    monitor-exit v1

    return-void

    .line 308
    :cond_0
    const/4 v2, 0x0

    invoke-static {v2}, Lcom/kstudio/bootstrap/ChronoLogin;->access$1202(Z)Z

    .line 309
    instance-of v0, v0, Lcom/kstudio/bootstrap/ChronoLogin$SessionRejected;

    if-eqz v0, :cond_1

    invoke-static {}, Lcom/kstudio/bootstrap/ChronoLogin;->access$1500()Landroid/util/AtomicFile;

    move-result-object v0

    invoke-virtual {v0}, Landroid/util/AtomicFile;->delete()V

    .line 310
    :cond_1
    monitor-exit v1
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    .line 311
    const-string v0, "ChronoLogin"

    const-string v1, "Saved session could not be restored"

    invoke-static {v0, v1}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 313
    :goto_0
    return-void

    .line 310
    :catchall_0
    move-exception v0

    :try_start_2
    monitor-exit v1
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    throw v0
.end method
