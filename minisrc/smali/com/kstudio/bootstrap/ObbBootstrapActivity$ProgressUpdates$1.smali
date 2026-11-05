.class Lcom/kstudio/bootstrap/ObbBootstrapActivity$ProgressUpdates$1;
.super Ljava/lang/Object;
.source "ObbBootstrapActivity.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/kstudio/bootstrap/ObbBootstrapActivity$ProgressUpdates;->publish(Ljava/lang/String;JZ)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$1:Lcom/kstudio/bootstrap/ObbBootstrapActivity$ProgressUpdates;

.field final synthetic val$done:J

.field final synthetic val$text:Ljava/lang/String;


# direct methods
.method constructor <init>(Lcom/kstudio/bootstrap/ObbBootstrapActivity$ProgressUpdates;Ljava/lang/String;J)V
    .locals 0
    .annotation system Ldalvik/annotation/MethodParameters;
        accessFlags = {
            0x8010,
            0x1010,
            0x1010
        }
        names = {
            null,
            null,
            null
        }
    .end annotation

    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 440
    iput-object p1, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity$ProgressUpdates$1;->this$1:Lcom/kstudio/bootstrap/ObbBootstrapActivity$ProgressUpdates;

    iput-object p2, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity$ProgressUpdates$1;->val$text:Ljava/lang/String;

    iput-wide p3, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity$ProgressUpdates$1;->val$done:J

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 6

    .line 442
    iget-object v0, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity$ProgressUpdates$1;->this$1:Lcom/kstudio/bootstrap/ObbBootstrapActivity$ProgressUpdates;

    iget-object v0, v0, Lcom/kstudio/bootstrap/ObbBootstrapActivity$ProgressUpdates;->this$0:Lcom/kstudio/bootstrap/ObbBootstrapActivity;

    iget-object v1, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity$ProgressUpdates$1;->this$1:Lcom/kstudio/bootstrap/ObbBootstrapActivity$ProgressUpdates;

    invoke-static {v1}, Lcom/kstudio/bootstrap/ObbBootstrapActivity$ProgressUpdates;->access$1100(Lcom/kstudio/bootstrap/ObbBootstrapActivity$ProgressUpdates;)I

    move-result v1

    invoke-static {v0, v1}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->access$400(Lcom/kstudio/bootstrap/ObbBootstrapActivity;I)Z

    move-result v0

    if-nez v0, :cond_0

    return-void

    .line 443
    :cond_0
    iget-object v0, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity$ProgressUpdates$1;->this$1:Lcom/kstudio/bootstrap/ObbBootstrapActivity$ProgressUpdates;

    iget-object v0, v0, Lcom/kstudio/bootstrap/ObbBootstrapActivity$ProgressUpdates;->this$0:Lcom/kstudio/bootstrap/ObbBootstrapActivity;

    invoke-static {v0}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->access$700(Lcom/kstudio/bootstrap/ObbBootstrapActivity;)Landroid/widget/TextView;

    move-result-object v0

    iget-object v1, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity$ProgressUpdates$1;->val$text:Ljava/lang/String;

    invoke-virtual {v0, v1}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    .line 444
    iget-wide v0, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity$ProgressUpdates$1;->val$done:J

    const-wide/16 v2, 0x3e8

    mul-long v0, v0, v2

    const-wide/32 v4, 0x276f4691

    div-long/2addr v0, v4

    invoke-static {v2, v3, v0, v1}, Ljava/lang/Math;->min(JJ)J

    move-result-wide v0

    long-to-int v1, v0

    .line 445
    iget-object v0, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity$ProgressUpdates$1;->this$1:Lcom/kstudio/bootstrap/ObbBootstrapActivity$ProgressUpdates;

    iget-object v0, v0, Lcom/kstudio/bootstrap/ObbBootstrapActivity$ProgressUpdates;->this$0:Lcom/kstudio/bootstrap/ObbBootstrapActivity;

    invoke-static {v0}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->access$1000(Lcom/kstudio/bootstrap/ObbBootstrapActivity;)Landroid/widget/ProgressBar;

    move-result-object v0

    invoke-virtual {v0, v1}, Landroid/widget/ProgressBar;->setProgress(I)V

    .line 446
    iget-object v0, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity$ProgressUpdates$1;->this$1:Lcom/kstudio/bootstrap/ObbBootstrapActivity$ProgressUpdates;

    iget-object v0, v0, Lcom/kstudio/bootstrap/ObbBootstrapActivity$ProgressUpdates;->this$0:Lcom/kstudio/bootstrap/ObbBootstrapActivity;

    invoke-static {v0}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->access$800(Lcom/kstudio/bootstrap/ObbBootstrapActivity;)Landroid/widget/TextView;

    move-result-object v0

    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    div-int/lit8 v1, v1, 0xa

    invoke-virtual {v2, v1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v2, "%"

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v0, v1}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    .line 447
    iget-object v0, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity$ProgressUpdates$1;->this$1:Lcom/kstudio/bootstrap/ObbBootstrapActivity$ProgressUpdates;

    iget-object v0, v0, Lcom/kstudio/bootstrap/ObbBootstrapActivity$ProgressUpdates;->this$0:Lcom/kstudio/bootstrap/ObbBootstrapActivity;

    invoke-static {v0}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->access$900(Lcom/kstudio/bootstrap/ObbBootstrapActivity;)Landroid/widget/TextView;

    move-result-object v0

    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    iget-wide v2, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity$ProgressUpdates$1;->val$done:J

    invoke-static {v2, v3, v4, v5}, Ljava/lang/Math;->min(JJ)J

    move-result-wide v2

    invoke-static {v2, v3}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->access$1200(J)J

    move-result-wide v2

    invoke-virtual {v1, v2, v3}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v2, " / "

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    .line 448
    invoke-static {v4, v5}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->access$1200(J)J

    move-result-wide v2

    invoke-virtual {v1, v2, v3}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v2, " MB"

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    .line 447
    invoke-virtual {v0, v1}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    .line 449
    return-void
.end method
