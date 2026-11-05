.class Lcom/kstudio/bootstrap/ObbBootstrapActivity$1$2;
.super Ljava/lang/Object;
.source "ObbBootstrapActivity.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/kstudio/bootstrap/ObbBootstrapActivity$1;->run()V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$1:Lcom/kstudio/bootstrap/ObbBootstrapActivity$1;

.field final synthetic val$error:Ljava/lang/Exception;


# direct methods
.method constructor <init>(Lcom/kstudio/bootstrap/ObbBootstrapActivity$1;Ljava/lang/Exception;)V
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

    .line 272
    iput-object p1, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity$1$2;->this$1:Lcom/kstudio/bootstrap/ObbBootstrapActivity$1;

    iput-object p2, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity$1$2;->val$error:Ljava/lang/Exception;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 2

    .line 274
    iget-object v0, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity$1$2;->this$1:Lcom/kstudio/bootstrap/ObbBootstrapActivity$1;

    iget-object v0, v0, Lcom/kstudio/bootstrap/ObbBootstrapActivity$1;->this$0:Lcom/kstudio/bootstrap/ObbBootstrapActivity;

    iget-object v1, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity$1$2;->this$1:Lcom/kstudio/bootstrap/ObbBootstrapActivity$1;

    iget v1, v1, Lcom/kstudio/bootstrap/ObbBootstrapActivity$1;->val$run:I

    invoke-static {v0, v1}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->access$400(Lcom/kstudio/bootstrap/ObbBootstrapActivity;I)Z

    move-result v0

    if-nez v0, :cond_0

    return-void

    .line 275
    :cond_0
    iget-object v0, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity$1$2;->this$1:Lcom/kstudio/bootstrap/ObbBootstrapActivity$1;

    iget-object v0, v0, Lcom/kstudio/bootstrap/ObbBootstrapActivity$1;->this$0:Lcom/kstudio/bootstrap/ObbBootstrapActivity;

    invoke-virtual {v0}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->getWindow()Landroid/view/Window;

    move-result-object v0

    const/16 v1, 0x80

    invoke-virtual {v0, v1}, Landroid/view/Window;->clearFlags(I)V

    .line 276
    iget-object v0, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity$1$2;->this$1:Lcom/kstudio/bootstrap/ObbBootstrapActivity$1;

    iget-object v0, v0, Lcom/kstudio/bootstrap/ObbBootstrapActivity$1;->this$0:Lcom/kstudio/bootstrap/ObbBootstrapActivity;

    iget-object v1, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity$1$2;->val$error:Ljava/lang/Exception;

    invoke-static {v0, v1}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->access$600(Lcom/kstudio/bootstrap/ObbBootstrapActivity;Ljava/lang/Exception;)V

    .line 277
    return-void
.end method
