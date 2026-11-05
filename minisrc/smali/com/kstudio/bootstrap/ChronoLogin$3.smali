.class Lcom/kstudio/bootstrap/ChronoLogin$3;
.super Ljava/lang/Object;
.source "ChronoLogin.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/kstudio/bootstrap/ChronoLogin;->likeProfile(Ljava/lang/String;JJ)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic val$generation:J

.field final synthetic val$loginUrl:Ljava/lang/String;

.field final synthetic val$request:J

.field final synthetic val$saved:Lorg/json/JSONObject;

.field final synthetic val$target:J


# direct methods
.method constructor <init>(JLjava/lang/String;JLorg/json/JSONObject;J)V
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 215
    iput-wide p1, p0, Lcom/kstudio/bootstrap/ChronoLogin$3;->val$generation:J

    iput-object p3, p0, Lcom/kstudio/bootstrap/ChronoLogin$3;->val$loginUrl:Ljava/lang/String;

    iput-wide p4, p0, Lcom/kstudio/bootstrap/ChronoLogin$3;->val$target:J

    iput-object p6, p0, Lcom/kstudio/bootstrap/ChronoLogin$3;->val$saved:Lorg/json/JSONObject;

    iput-wide p7, p0, Lcom/kstudio/bootstrap/ChronoLogin$3;->val$request:J

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 15

    .line 217
    nop

    .line 218
    nop

    .line 219
    nop

    .line 221
    const-wide/16 v4, 0x0

    const/4 v6, 0x0

    const/4 v1, 0x0

    const/4 v2, 0x0

    :try_start_0
    invoke-static {}, Lcom/kstudio/bootstrap/ChronoLogin;->access$600()Ljava/lang/Object;

    move-result-object v3

    monitor-enter v3
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_3
    .catchall {:try_start_0 .. :try_end_0} :catchall_b

    .line 222
    :try_start_1
    iget-wide v7, p0, Lcom/kstudio/bootstrap/ChronoLogin$3;->val$generation:J

    invoke-static {}, Lcom/kstudio/bootstrap/ChronoLogin;->access$700()J

    move-result-wide v9

    cmp-long v0, v7, v9

    if-eqz v0, :cond_0

    monitor-exit v3
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_a

    .line 254
    nop

    .line 255
    iget-wide v0, p0, Lcom/kstudio/bootstrap/ChronoLogin$3;->val$request:J

    iget-wide v2, p0, Lcom/kstudio/bootstrap/ChronoLogin$3;->val$target:J

    invoke-static/range {v0 .. v6}, Lcom/kstudio/bootstrap/ChronoLogin;->access$800(JJJZ)V

    .line 222
    return-void

    .line 223
    :cond_0
    :try_start_2
    monitor-exit v3
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_a

    .line 224
    :try_start_3
    new-instance v0, Ljava/net/URI;

    iget-object v3, p0, Lcom/kstudio/bootstrap/ChronoLogin$3;->val$loginUrl:Ljava/lang/String;

    invoke-direct {v0, v3}, Ljava/net/URI;-><init>(Ljava/lang/String;)V

    .line 225
    new-instance v7, Ljava/net/URI;

    invoke-virtual {v0}, Ljava/net/URI;->getScheme()Ljava/lang/String;

    move-result-object v8

    invoke-virtual {v0}, Ljava/net/URI;->getHost()Ljava/lang/String;

    move-result-object v10

    invoke-virtual {v0}, Ljava/net/URI;->getPort()I

    move-result v11

    const-string v12, "/chrono/profile/like"

    const/4 v13, 0x0

    const/4 v14, 0x0

    const/4 v9, 0x0

    invoke-direct/range {v7 .. v14}, Ljava/net/URI;-><init>(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;ILjava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    invoke-virtual {v7}, Ljava/net/URI;->toURL()Ljava/net/URL;

    move-result-object v0

    .line 226
    new-instance v3, Lorg/json/JSONObject;

    invoke-direct {v3}, Lorg/json/JSONObject;-><init>()V

    const-string v7, "account_id"

    iget-wide v8, p0, Lcom/kstudio/bootstrap/ChronoLogin$3;->val$target:J

    invoke-static {v8, v9}, Ljava/lang/Long;->toString(J)Ljava/lang/String;

    move-result-object v8

    invoke-virtual {v3, v7, v8}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v3

    invoke-virtual {v3}, Lorg/json/JSONObject;->toString()Ljava/lang/String;

    move-result-object v3

    const-string v7, "UTF-8"

    invoke-virtual {v3, v7}, Ljava/lang/String;->getBytes(Ljava/lang/String;)[B

    move-result-object v3

    .line 227
    invoke-virtual {v0}, Ljava/net/URL;->openConnection()Ljava/net/URLConnection;

    move-result-object v0

    move-object v7, v0

    check-cast v7, Ljava/net/HttpURLConnection;
    :try_end_3
    .catch Ljava/lang/Exception; {:try_start_3 .. :try_end_3} :catch_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_b

    .line 228
    :try_start_4
    new-instance v2, Lcom/kstudio/bootstrap/ChronoRequestDeadline;

    const-wide/16 v8, 0x2710

    invoke-direct {v2, v7, v8, v9}, Lcom/kstudio/bootstrap/ChronoRequestDeadline;-><init>(Ljava/net/HttpURLConnection;J)V
    :try_end_4
    .catch Ljava/lang/Exception; {:try_start_4 .. :try_end_4} :catch_2
    .catchall {:try_start_4 .. :try_end_4} :catchall_9

    .line 229
    :try_start_5
    invoke-virtual {v7, v1}, Ljava/net/HttpURLConnection;->setInstanceFollowRedirects(Z)V

    .line 230
    invoke-virtual {v2}, Lcom/kstudio/bootstrap/ChronoRequestDeadline;->configureTimeouts()V

    .line 231
    const-string v0, "POST"

    invoke-virtual {v7, v0}, Ljava/net/HttpURLConnection;->setRequestMethod(Ljava/lang/String;)V

    invoke-virtual {v7, v1}, Ljava/net/HttpURLConnection;->setUseCaches(Z)V

    .line 232
    const-string v0, "Authorization"

    new-instance v8, Ljava/lang/StringBuilder;

    invoke-direct {v8}, Ljava/lang/StringBuilder;-><init>()V

    const-string v9, "Bearer "

    invoke-virtual {v8, v9}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v8

    iget-object v9, p0, Lcom/kstudio/bootstrap/ChronoLogin$3;->val$saved:Lorg/json/JSONObject;

    const-string v10, "token"

    invoke-virtual {v9, v10}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v9

    invoke-virtual {v8, v9}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v8

    invoke-virtual {v8}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v8

    invoke-virtual {v7, v0, v8}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    .line 233
    const-string v0, "Content-Type"

    const-string v8, "application/json"

    invoke-virtual {v7, v0, v8}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    .line 234
    const/4 v0, 0x1

    invoke-virtual {v7, v0}, Ljava/net/HttpURLConnection;->setDoOutput(Z)V

    array-length v0, v3

    invoke-virtual {v7, v0}, Ljava/net/HttpURLConnection;->setFixedLengthStreamingMode(I)V

    .line 235
    invoke-virtual {v7}, Ljava/net/HttpURLConnection;->getOutputStream()Ljava/io/OutputStream;

    move-result-object v8
    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_7

    :try_start_6
    invoke-virtual {v8, v3}, Ljava/io/OutputStream;->write([B)V
    :try_end_6
    .catchall {:try_start_6 .. :try_end_6} :catchall_5

    if-eqz v8, :cond_1

    :try_start_7
    invoke-virtual {v8}, Ljava/io/OutputStream;->close()V

    .line 236
    :cond_1
    invoke-virtual {v7}, Ljava/net/HttpURLConnection;->getResponseCode()I

    move-result v0

    .line 237
    invoke-virtual {v2}, Lcom/kstudio/bootstrap/ChronoRequestDeadline;->check()V

    .line 238
    const/16 v3, 0xc8

    if-ne v0, v3, :cond_6

    .line 240
    invoke-virtual {v7}, Ljava/net/HttpURLConnection;->getInputStream()Ljava/io/InputStream;

    move-result-object v3
    :try_end_7
    .catchall {:try_start_7 .. :try_end_7} :catchall_7

    .line 241
    :try_start_8
    new-instance v0, Lorg/json/JSONObject;

    new-instance v8, Ljava/lang/String;

    const/16 v9, 0x4000

    invoke-virtual {v2, v3, v9}, Lcom/kstudio/bootstrap/ChronoRequestDeadline;->readBounded(Ljava/io/InputStream;I)[B

    move-result-object v9

    const-string v10, "UTF-8"

    invoke-direct {v8, v9, v10}, Ljava/lang/String;-><init>([BLjava/lang/String;)V

    invoke-direct {v0, v8}, Lorg/json/JSONObject;-><init>(Ljava/lang/String;)V
    :try_end_8
    .catchall {:try_start_8 .. :try_end_8} :catchall_3

    .line 242
    if-eqz v3, :cond_2

    :try_start_9
    invoke-virtual {v3}, Ljava/io/InputStream;->close()V

    .line 243
    :cond_2
    const-string v3, "liked"

    invoke-virtual {v0, v3}, Lorg/json/JSONObject;->getLong(Ljava/lang/String;)J

    move-result-wide v12
    :try_end_9
    .catchall {:try_start_9 .. :try_end_9} :catchall_7

    .line 244
    :try_start_a
    const-string v3, "player_id"

    invoke-virtual {v0, v3}, Lorg/json/JSONObject;->getLong(Ljava/lang/String;)J

    move-result-wide v3

    iget-wide v8, p0, Lcom/kstudio/bootstrap/ChronoLogin$3;->val$target:J

    cmp-long v5, v3, v8

    if-nez v5, :cond_4

    const-wide/16 v3, 0x0

    cmp-long v5, v12, v3

    if-ltz v5, :cond_4

    const-wide v3, 0xffffffffL

    cmp-long v5, v12, v3

    if-gtz v5, :cond_4

    .line 246
    const-string v3, "added"

    invoke-virtual {v0, v3}, Lorg/json/JSONObject;->getBoolean(Ljava/lang/String;)Z

    move-result v1
    :try_end_a
    .catchall {:try_start_a .. :try_end_a} :catchall_2

    .line 247
    :try_start_b
    invoke-virtual {v2}, Lcom/kstudio/bootstrap/ChronoRequestDeadline;->check()V
    :try_end_b
    .catchall {:try_start_b .. :try_end_b} :catchall_1

    .line 248
    nop

    .line 249
    const/4 v14, 0x1

    :try_start_c
    invoke-virtual {v2}, Lcom/kstudio/bootstrap/ChronoRequestDeadline;->close()V
    :try_end_c
    .catch Ljava/lang/Exception; {:try_start_c .. :try_end_c} :catch_0
    .catchall {:try_start_c .. :try_end_c} :catchall_0

    .line 254
    if-eqz v7, :cond_3

    invoke-virtual {v7}, Ljava/net/HttpURLConnection;->disconnect()V

    .line 255
    :cond_3
    iget-wide v8, p0, Lcom/kstudio/bootstrap/ChronoLogin$3;->val$request:J

    iget-wide v10, p0, Lcom/kstudio/bootstrap/ChronoLogin$3;->val$target:J

    invoke-static/range {v8 .. v14}, Lcom/kstudio/bootstrap/ChronoLogin;->access$800(JJJZ)V

    .line 256
    goto/16 :goto_7

    .line 254
    :catchall_0
    move-exception v0

    move-object v2, v7

    move-wide v7, v12

    const/4 v9, 0x1

    goto/16 :goto_9

    .line 250
    :catch_0
    move-exception v0

    move-object v2, v7

    move-wide v7, v12

    const/4 v9, 0x1

    goto/16 :goto_6

    .line 228
    :catchall_1
    move-exception v0

    move v3, v1

    move-wide v4, v12

    move-object v1, v0

    goto :goto_3

    .line 245
    :cond_4
    :try_start_d
    new-instance v0, Ljava/io/IOException;

    const-string v3, "Invalid profile response"

    invoke-direct {v0, v3}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw v0
    :try_end_d
    .catchall {:try_start_d .. :try_end_d} :catchall_2

    .line 228
    :catchall_2
    move-exception v0

    move-object v1, v0

    move-wide v4, v12

    goto :goto_2

    .line 240
    :catchall_3
    move-exception v0

    move-object v8, v0

    if-eqz v3, :cond_5

    :try_start_e
    invoke-virtual {v3}, Ljava/io/InputStream;->close()V
    :try_end_e
    .catchall {:try_start_e .. :try_end_e} :catchall_4

    goto :goto_0

    :catchall_4
    move-exception v0

    :try_start_f
    invoke-virtual {v8, v0}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :cond_5
    :goto_0
    throw v8

    .line 238
    :cond_6
    new-instance v0, Ljava/io/IOException;

    const-string v3, "Profile like unavailable"

    invoke-direct {v0, v3}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw v0
    :try_end_f
    .catchall {:try_start_f .. :try_end_f} :catchall_7

    .line 235
    :catchall_5
    move-exception v0

    move-object v3, v0

    if-eqz v8, :cond_7

    :try_start_10
    invoke-virtual {v8}, Ljava/io/OutputStream;->close()V
    :try_end_10
    .catchall {:try_start_10 .. :try_end_10} :catchall_6

    goto :goto_1

    :catchall_6
    move-exception v0

    :try_start_11
    invoke-virtual {v3, v0}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :cond_7
    :goto_1
    throw v3
    :try_end_11
    .catchall {:try_start_11 .. :try_end_11} :catchall_7

    .line 228
    :catchall_7
    move-exception v0

    move-object v1, v0

    :goto_2
    const/4 v3, 0x0

    :goto_3
    :try_start_12
    invoke-virtual {v2}, Lcom/kstudio/bootstrap/ChronoRequestDeadline;->close()V
    :try_end_12
    .catchall {:try_start_12 .. :try_end_12} :catchall_8

    goto :goto_4

    :catchall_8
    move-exception v0

    :try_start_13
    invoke-virtual {v1, v0}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :goto_4
    throw v1
    :try_end_13
    .catch Ljava/lang/Exception; {:try_start_13 .. :try_end_13} :catch_1
    .catchall {:try_start_13 .. :try_end_13} :catchall_9

    .line 250
    :catch_1
    move-exception v0

    move v1, v3

    goto :goto_5

    .line 254
    :catchall_9
    move-exception v0

    move-object v2, v7

    const/4 v9, 0x0

    move-wide v7, v4

    goto :goto_9

    .line 250
    :catch_2
    move-exception v0

    :goto_5
    move-object v2, v7

    const/4 v9, 0x0

    move-wide v7, v4

    goto :goto_6

    .line 223
    :catchall_a
    move-exception v0

    :try_start_14
    monitor-exit v3
    :try_end_14
    .catchall {:try_start_14 .. :try_end_14} :catchall_a

    :try_start_15
    throw v0
    :try_end_15
    .catch Ljava/lang/Exception; {:try_start_15 .. :try_end_15} :catch_3
    .catchall {:try_start_15 .. :try_end_15} :catchall_b

    .line 254
    :catchall_b
    move-exception v0

    move-wide v7, v4

    const/4 v9, 0x0

    goto :goto_9

    .line 250
    :catch_3
    move-exception v0

    move-wide v7, v4

    const/4 v9, 0x0

    .line 252
    :goto_6
    :try_start_16
    const-string v0, "ChronoLogin"

    const-string v3, "Profile like could not be completed"

    invoke-static {v0, v3}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_16
    .catchall {:try_start_16 .. :try_end_16} :catchall_c

    .line 254
    if-eqz v2, :cond_8

    invoke-virtual {v2}, Ljava/net/HttpURLConnection;->disconnect()V

    .line 255
    :cond_8
    iget-wide v3, p0, Lcom/kstudio/bootstrap/ChronoLogin$3;->val$request:J

    iget-wide v5, p0, Lcom/kstudio/bootstrap/ChronoLogin$3;->val$target:J

    invoke-static/range {v3 .. v9}, Lcom/kstudio/bootstrap/ChronoLogin;->access$800(JJJZ)V

    .line 256
    move v14, v9

    .line 257
    :goto_7
    if-eqz v14, :cond_a

    if-eqz v1, :cond_9

    const-string v0, "Like sent!"

    goto :goto_8

    :cond_9
    const-string v0, "You already liked this player today."

    goto :goto_8

    :cond_a
    const-string v0, "Could not send like. Please try again."

    .line 258
    :goto_8
    new-instance v1, Lcom/kstudio/bootstrap/ChronoLogin$3$1;

    invoke-direct {v1, p0, v0}, Lcom/kstudio/bootstrap/ChronoLogin$3$1;-><init>(Lcom/kstudio/bootstrap/ChronoLogin$3;Ljava/lang/String;)V

    invoke-static {v1}, Lcom/kstudio/bootstrap/ChronoLogin;->access$900(Ljava/lang/Runnable;)V

    .line 265
    return-void

    .line 254
    :catchall_c
    move-exception v0

    :goto_9
    if-eqz v2, :cond_b

    invoke-virtual {v2}, Ljava/net/HttpURLConnection;->disconnect()V

    .line 255
    :cond_b
    iget-wide v3, p0, Lcom/kstudio/bootstrap/ChronoLogin$3;->val$request:J

    iget-wide v5, p0, Lcom/kstudio/bootstrap/ChronoLogin$3;->val$target:J

    invoke-static/range {v3 .. v9}, Lcom/kstudio/bootstrap/ChronoLogin;->access$800(JJJZ)V

    .line 256
    throw v0
.end method
