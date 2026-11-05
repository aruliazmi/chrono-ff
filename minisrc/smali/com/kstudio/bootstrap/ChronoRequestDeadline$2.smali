.class Lcom/kstudio/bootstrap/ChronoRequestDeadline$2;
.super Ljava/lang/Object;
.source "ChronoRequestDeadline.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/kstudio/bootstrap/ChronoRequestDeadline;-><init>(Ljava/net/HttpURLConnection;J)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$0:Lcom/kstudio/bootstrap/ChronoRequestDeadline;

.field final synthetic val$connection:Ljava/net/HttpURLConnection;


# direct methods
.method constructor <init>(Lcom/kstudio/bootstrap/ChronoRequestDeadline;Ljava/net/HttpURLConnection;)V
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

    .line 44
    iput-object p1, p0, Lcom/kstudio/bootstrap/ChronoRequestDeadline$2;->this$0:Lcom/kstudio/bootstrap/ChronoRequestDeadline;

    iput-object p2, p0, Lcom/kstudio/bootstrap/ChronoRequestDeadline$2;->val$connection:Ljava/net/HttpURLConnection;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 3

    .line 46
    iget-object v0, p0, Lcom/kstudio/bootstrap/ChronoRequestDeadline$2;->this$0:Lcom/kstudio/bootstrap/ChronoRequestDeadline;

    invoke-static {v0}, Lcom/kstudio/bootstrap/ChronoRequestDeadline;->access$000(Lcom/kstudio/bootstrap/ChronoRequestDeadline;)Ljava/util/concurrent/atomic/AtomicBoolean;

    move-result-object v0

    const/4 v1, 0x0

    const/4 v2, 0x1

    invoke-virtual {v0, v1, v2}, Ljava/util/concurrent/atomic/AtomicBoolean;->compareAndSet(ZZ)Z

    move-result v0

    if-eqz v0, :cond_0

    iget-object v0, p0, Lcom/kstudio/bootstrap/ChronoRequestDeadline$2;->val$connection:Ljava/net/HttpURLConnection;

    invoke-virtual {v0}, Ljava/net/HttpURLConnection;->disconnect()V

    .line 47
    :cond_0
    return-void
.end method
