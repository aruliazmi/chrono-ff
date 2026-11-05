.class Lcom/kstudio/bootstrap/ObbBootstrapActivity$1;
.super Ljava/lang/Object;
.source "ObbBootstrapActivity.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/kstudio/bootstrap/ObbBootstrapActivity;->startPreparation()V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$0:Lcom/kstudio/bootstrap/ObbBootstrapActivity;

.field final synthetic val$run:I


# direct methods
.method constructor <init>(Lcom/kstudio/bootstrap/ObbBootstrapActivity;I)V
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

    .line 253
    iput-object p1, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity$1;->this$0:Lcom/kstudio/bootstrap/ObbBootstrapActivity;

    iput p2, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity$1;->val$run:I

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 3

    .line 256
    :try_start_0
    invoke-static {}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->access$000()Ljava/lang/Object;

    move-result-object v0

    monitor-enter v0
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    :try_start_1
    iget-object v1, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity$1;->this$0:Lcom/kstudio/bootstrap/ObbBootstrapActivity;

    iget v2, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity$1;->val$run:I

    invoke-static {v1, v2}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->access$100(Lcom/kstudio/bootstrap/ObbBootstrapActivity;I)V

    monitor-exit v0
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    .line 257
    :try_start_2
    invoke-static {}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->access$200()V

    .line 258
    iget-object v0, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity$1;->this$0:Lcom/kstudio/bootstrap/ObbBootstrapActivity;

    iget v1, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity$1;->val$run:I

    invoke-static {v0, v1}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->access$300(Lcom/kstudio/bootstrap/ObbBootstrapActivity;I)V

    .line 259
    iget-object v0, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity$1;->this$0:Lcom/kstudio/bootstrap/ObbBootstrapActivity;

    invoke-virtual {v0}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->getPackageManager()Landroid/content/pm/PackageManager;

    move-result-object v0

    iget-object v1, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity$1;->this$0:Lcom/kstudio/bootstrap/ObbBootstrapActivity;

    invoke-virtual {v1}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->getPackageName()Ljava/lang/String;

    move-result-object v1

    const/4 v2, 0x0

    invoke-virtual {v0, v1, v2}, Landroid/content/pm/PackageManager;->getPackageInfo(Ljava/lang/String;I)Landroid/content/pm/PackageInfo;

    move-result-object v0

    iget-object v0, v0, Landroid/content/pm/PackageInfo;->versionName:Ljava/lang/String;

    .line 260
    invoke-static {v0}, Lcom/kstudio/bootstrap/ChronoConfig;->load(Ljava/lang/String;)V

    .line 261
    invoke-static {}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->access$200()V

    .line 262
    iget-object v0, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity$1;->this$0:Lcom/kstudio/bootstrap/ObbBootstrapActivity;

    new-instance v1, Lcom/kstudio/bootstrap/ObbBootstrapActivity$1$1;

    invoke-direct {v1, p0}, Lcom/kstudio/bootstrap/ObbBootstrapActivity$1$1;-><init>(Lcom/kstudio/bootstrap/ObbBootstrapActivity$1;)V

    invoke-virtual {v0, v1}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->runOnUiThread(Ljava/lang/Runnable;)V
    :try_end_2
    .catch Ljava/lang/Exception; {:try_start_2 .. :try_end_2} :catch_0

    .line 279
    goto :goto_0

    .line 256
    :catchall_0
    move-exception v1

    :try_start_3
    monitor-exit v0
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_0

    :try_start_4
    throw v1
    :try_end_4
    .catch Ljava/lang/Exception; {:try_start_4 .. :try_end_4} :catch_0

    .line 269
    :catch_0
    move-exception v0

    .line 270
    invoke-static {}, Ljava/lang/Thread;->currentThread()Ljava/lang/Thread;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/Thread;->isInterrupted()Z

    move-result v1

    if-nez v1, :cond_1

    instance-of v1, v0, Ljava/io/InterruptedIOException;

    if-eqz v1, :cond_0

    goto :goto_1

    .line 271
    :cond_0
    const-string v1, "KStudioObb"

    const-string v2, "Game preparation failed"

    invoke-static {v1, v2, v0}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    .line 272
    iget-object v1, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity$1;->this$0:Lcom/kstudio/bootstrap/ObbBootstrapActivity;

    new-instance v2, Lcom/kstudio/bootstrap/ObbBootstrapActivity$1$2;

    invoke-direct {v2, p0, v0}, Lcom/kstudio/bootstrap/ObbBootstrapActivity$1$2;-><init>(Lcom/kstudio/bootstrap/ObbBootstrapActivity$1;Ljava/lang/Exception;)V

    invoke-virtual {v1, v2}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->runOnUiThread(Ljava/lang/Runnable;)V

    .line 280
    :goto_0
    return-void

    .line 270
    :cond_1
    :goto_1
    return-void
.end method
