.class Lcom/kstudio/bootstrap/ObbBootstrapActivity$3;
.super Ljava/lang/Object;
.source "ObbBootstrapActivity.java"

# interfaces
.implements Landroid/view/View$OnClickListener;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/kstudio/bootstrap/ObbBootstrapActivity;->showFailure(Ljava/lang/Exception;)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$0:Lcom/kstudio/bootstrap/ObbBootstrapActivity;


# direct methods
.method constructor <init>(Lcom/kstudio/bootstrap/ObbBootstrapActivity;)V
    .locals 0
    .annotation system Ldalvik/annotation/MethodParameters;
        accessFlags = {
            0x8010
        }
        names = {
            null
        }
    .end annotation

    .line 467
    iput-object p1, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity$3;->this$0:Lcom/kstudio/bootstrap/ObbBootstrapActivity;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public onClick(Landroid/view/View;)V
    .locals 0

    .line 468
    iget-object p1, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity$3;->this$0:Lcom/kstudio/bootstrap/ObbBootstrapActivity;

    invoke-static {p1}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->access$1300(Lcom/kstudio/bootstrap/ObbBootstrapActivity;)V

    return-void
.end method
