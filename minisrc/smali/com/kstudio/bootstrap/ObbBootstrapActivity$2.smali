.class Lcom/kstudio/bootstrap/ObbBootstrapActivity$2;
.super Ljava/lang/Object;
.source "ObbBootstrapActivity.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/kstudio/bootstrap/ObbBootstrapActivity;->publishConfigProgress(I)V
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

    .line 298
    iput-object p1, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity$2;->this$0:Lcom/kstudio/bootstrap/ObbBootstrapActivity;

    iput p2, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity$2;->val$run:I

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 2

    .line 300
    iget-object v0, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity$2;->this$0:Lcom/kstudio/bootstrap/ObbBootstrapActivity;

    iget v1, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity$2;->val$run:I

    invoke-static {v0, v1}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->access$400(Lcom/kstudio/bootstrap/ObbBootstrapActivity;I)Z

    move-result v0

    if-nez v0, :cond_0

    return-void

    .line 301
    :cond_0
    iget-object v0, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity$2;->this$0:Lcom/kstudio/bootstrap/ObbBootstrapActivity;

    invoke-static {v0}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->access$700(Lcom/kstudio/bootstrap/ObbBootstrapActivity;)Landroid/widget/TextView;

    move-result-object v0

    const-string v1, "Connecting to CHRONO"

    invoke-virtual {v0, v1}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    .line 302
    iget-object v0, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity$2;->this$0:Lcom/kstudio/bootstrap/ObbBootstrapActivity;

    invoke-static {v0}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->access$800(Lcom/kstudio/bootstrap/ObbBootstrapActivity;)Landroid/widget/TextView;

    move-result-object v0

    const/16 v1, 0x8

    invoke-virtual {v0, v1}, Landroid/widget/TextView;->setVisibility(I)V

    .line 303
    iget-object v0, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity$2;->this$0:Lcom/kstudio/bootstrap/ObbBootstrapActivity;

    invoke-static {v0}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->access$900(Lcom/kstudio/bootstrap/ObbBootstrapActivity;)Landroid/widget/TextView;

    move-result-object v0

    invoke-virtual {v0, v1}, Landroid/widget/TextView;->setVisibility(I)V

    .line 304
    iget-object v0, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity$2;->this$0:Lcom/kstudio/bootstrap/ObbBootstrapActivity;

    invoke-static {v0}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->access$1000(Lcom/kstudio/bootstrap/ObbBootstrapActivity;)Landroid/widget/ProgressBar;

    move-result-object v0

    const/4 v1, 0x1

    invoke-virtual {v0, v1}, Landroid/widget/ProgressBar;->setIndeterminate(Z)V

    .line 305
    return-void
.end method
