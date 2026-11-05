.class Lcom/kstudio/bootstrap/ChronoLogin$4$1;
.super Ljava/lang/Object;
.source "ChronoLogin.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/kstudio/bootstrap/ChronoLogin$4;->run()V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$0:Lcom/kstudio/bootstrap/ChronoLogin$4;

.field final synthetic val$result:Lorg/json/JSONObject;


# direct methods
.method constructor <init>(Lcom/kstudio/bootstrap/ChronoLogin$4;Lorg/json/JSONObject;)V
    .locals 0
    .annotation system Ldalvik/annotation/MethodParameters;
        accessFlags = {
            0x8010,
            0x1010
        }
        names = {
            null,
            null
        }
    .end annotation

    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 290
    iput-object p1, p0, Lcom/kstudio/bootstrap/ChronoLogin$4$1;->this$0:Lcom/kstudio/bootstrap/ChronoLogin$4;

    iput-object p2, p0, Lcom/kstudio/bootstrap/ChronoLogin$4$1;->val$result:Lorg/json/JSONObject;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 11

    .line 292
    invoke-static {}, Lcom/kstudio/bootstrap/ChronoLogin;->access$600()Ljava/lang/Object;

    move-result-object v1

    monitor-enter v1

    .line 293
    :try_start_0
    iget-object v0, p0, Lcom/kstudio/bootstrap/ChronoLogin$4$1;->this$0:Lcom/kstudio/bootstrap/ChronoLogin$4;

    iget-wide v2, v0, Lcom/kstudio/bootstrap/ChronoLogin$4;->val$generation:J

    invoke-static {}, Lcom/kstudio/bootstrap/ChronoLogin;->access$700()J

    move-result-wide v4

    cmp-long v0, v2, v4

    if-eqz v0, :cond_0

    monitor-exit v1

    return-void

    .line 294
    :cond_0
    const/4 v0, 0x0

    invoke-static {v0}, Lcom/kstudio/bootstrap/ChronoLogin;->access$1202(Z)Z
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 296
    :try_start_1
    iget-object v0, p0, Lcom/kstudio/bootstrap/ChronoLogin$4$1;->this$0:Lcom/kstudio/bootstrap/ChronoLogin$4;

    iget-object v0, v0, Lcom/kstudio/bootstrap/ChronoLogin$4;->val$saved:Lorg/json/JSONObject;

    const-string v2, "account_id"

    invoke-virtual {v0, v2}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    iget-object v2, p0, Lcom/kstudio/bootstrap/ChronoLogin$4$1;->val$result:Lorg/json/JSONObject;

    const-string v3, "account_id"

    invoke-virtual {v2, v3}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v0, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_2

    .line 297
    iget-object v0, p0, Lcom/kstudio/bootstrap/ChronoLogin$4$1;->val$result:Lorg/json/JSONObject;

    const-string v2, "account_id"

    invoke-virtual {v0, v2}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v3

    iget-object v0, p0, Lcom/kstudio/bootstrap/ChronoLogin$4$1;->val$result:Lorg/json/JSONObject;

    const-string v2, "token"

    invoke-virtual {v0, v2}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v4

    iget-object v0, p0, Lcom/kstudio/bootstrap/ChronoLogin$4$1;->val$result:Lorg/json/JSONObject;

    const-string v2, "session_time"

    .line 298
    invoke-virtual {v0, v2}, Lorg/json/JSONObject;->getLong(Ljava/lang/String;)J

    move-result-wide v5

    iget-object v0, p0, Lcom/kstudio/bootstrap/ChronoLogin$4$1;->val$result:Lorg/json/JSONObject;

    const-string v2, "vip_time"

    invoke-virtual {v0, v2}, Lorg/json/JSONObject;->getLong(Ljava/lang/String;)J

    move-result-wide v7

    iget-object v0, p0, Lcom/kstudio/bootstrap/ChronoLogin$4$1;->val$result:Lorg/json/JSONObject;

    const-string v2, "server_time"

    invoke-virtual {v0, v2}, Lorg/json/JSONObject;->getLong(Ljava/lang/String;)J

    move-result-wide v9

    .line 297
    invoke-static/range {v3 .. v10}, Lcom/kstudio/bootstrap/ChronoLogin;->access$1300(Ljava/lang/String;Ljava/lang/String;JJJ)Z

    move-result v0
    :try_end_1
    .catch Ljava/lang/Exception; {:try_start_1 .. :try_end_1} :catch_1
    .catch Ljava/lang/LinkageError; {:try_start_1 .. :try_end_1} :catch_0
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    if-nez v0, :cond_1

    .line 298
    :try_start_2
    monitor-exit v1
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    return-void

    .line 299
    :cond_1
    :try_start_3
    iget-object v0, p0, Lcom/kstudio/bootstrap/ChronoLogin$4$1;->val$result:Lorg/json/JSONObject;

    iget-object v2, p0, Lcom/kstudio/bootstrap/ChronoLogin$4$1;->this$0:Lcom/kstudio/bootstrap/ChronoLogin$4;

    iget-object v2, v2, Lcom/kstudio/bootstrap/ChronoLogin$4;->val$loginUrl:Ljava/lang/String;

    invoke-static {v0, v2}, Lcom/kstudio/bootstrap/ChronoLogin;->access$1400(Lorg/json/JSONObject;Ljava/lang/String;)V

    .line 300
    const-string v0, "ChronoLogin"

    const-string v2, "Saved CHRONO session restored to Tap to Login"

    invoke-static {v0, v2}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    goto :goto_1

    .line 296
    :cond_2
    new-instance v0, Lcom/kstudio/bootstrap/ChronoLogin$SessionRejected;

    const/4 v2, 0x0

    invoke-direct {v0, v2}, Lcom/kstudio/bootstrap/ChronoLogin$SessionRejected;-><init>(Lcom/kstudio/bootstrap/ChronoLogin$1;)V

    throw v0
    :try_end_3
    .catch Ljava/lang/Exception; {:try_start_3 .. :try_end_3} :catch_1
    .catch Ljava/lang/LinkageError; {:try_start_3 .. :try_end_3} :catch_0
    .catchall {:try_start_3 .. :try_end_3} :catchall_0

    .line 301
    :catch_0
    move-exception v0

    goto :goto_0

    :catch_1
    move-exception v0

    :goto_0
    :try_start_4
    const-string v0, "ChronoLogin"

    const-string v2, "Saved session handoff unavailable"

    invoke-static {v0, v2}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I

    :goto_1
    nop

    .line 302
    monitor-exit v1

    .line 303
    return-void

    .line 302
    :catchall_0
    move-exception v0

    monitor-exit v1
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_0

    throw v0
.end method
