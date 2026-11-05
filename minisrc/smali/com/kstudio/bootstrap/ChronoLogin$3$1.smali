.class Lcom/kstudio/bootstrap/ChronoLogin$3$1;
.super Ljava/lang/Object;
.source "ChronoLogin.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/kstudio/bootstrap/ChronoLogin$3;->run()V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$0:Lcom/kstudio/bootstrap/ChronoLogin$3;

.field final synthetic val$message:Ljava/lang/String;


# direct methods
.method constructor <init>(Lcom/kstudio/bootstrap/ChronoLogin$3;Ljava/lang/String;)V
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

    .line 258
    iput-object p1, p0, Lcom/kstudio/bootstrap/ChronoLogin$3$1;->this$0:Lcom/kstudio/bootstrap/ChronoLogin$3;

    iput-object p2, p0, Lcom/kstudio/bootstrap/ChronoLogin$3$1;->val$message:Ljava/lang/String;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 6

    .line 260
    invoke-static {}, Lcom/kstudio/bootstrap/ChronoLogin;->access$600()Ljava/lang/Object;

    move-result-object v0

    monitor-enter v0

    :try_start_0
    iget-object v1, p0, Lcom/kstudio/bootstrap/ChronoLogin$3$1;->this$0:Lcom/kstudio/bootstrap/ChronoLogin$3;

    iget-wide v1, v1, Lcom/kstudio/bootstrap/ChronoLogin$3;->val$generation:J

    invoke-static {}, Lcom/kstudio/bootstrap/ChronoLogin;->access$700()J

    move-result-wide v3

    cmp-long v5, v1, v3

    if-eqz v5, :cond_0

    monitor-exit v0

    return-void

    :cond_0
    monitor-exit v0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 261
    invoke-static {}, Lcom/kstudio/bootstrap/ChronoLogin;->access$000()Ljava/lang/ref/WeakReference;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/ref/WeakReference;->get()Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Landroid/app/Activity;

    .line 262
    invoke-static {v0}, Lcom/kstudio/bootstrap/ChronoLogin;->access$300(Landroid/app/Activity;)Z

    move-result v1

    if-eqz v1, :cond_1

    iget-object v1, p0, Lcom/kstudio/bootstrap/ChronoLogin$3$1;->val$message:Ljava/lang/String;

    const/4 v2, 0x0

    invoke-static {v0, v1, v2}, Landroid/widget/Toast;->makeText(Landroid/content/Context;Ljava/lang/CharSequence;I)Landroid/widget/Toast;

    move-result-object v0

    invoke-virtual {v0}, Landroid/widget/Toast;->show()V

    .line 263
    :cond_1
    return-void

    .line 260
    :catchall_0
    move-exception v1

    :try_start_1
    monitor-exit v0
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    throw v1
.end method
