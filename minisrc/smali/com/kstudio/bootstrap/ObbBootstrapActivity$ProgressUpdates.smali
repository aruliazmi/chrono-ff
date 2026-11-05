.class final Lcom/kstudio/bootstrap/ObbBootstrapActivity$ProgressUpdates;
.super Ljava/lang/Object;
.source "ObbBootstrapActivity.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/kstudio/bootstrap/ObbBootstrapActivity;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x12
    name = "ProgressUpdates"
.end annotation


# instance fields
.field private lastUpdate:J

.field private final run:I

.field final synthetic this$0:Lcom/kstudio/bootstrap/ObbBootstrapActivity;


# direct methods
.method constructor <init>(Lcom/kstudio/bootstrap/ObbBootstrapActivity;I)V
    .locals 0
    .annotation system Ldalvik/annotation/MethodParameters;
        accessFlags = {
            0x1010,
            0x0
        }
        names = {
            null,
            null
        }
    .end annotation

    .line 434
    iput-object p1, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity$ProgressUpdates;->this$0:Lcom/kstudio/bootstrap/ObbBootstrapActivity;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput p2, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity$ProgressUpdates;->run:I

    return-void
.end method

.method static synthetic access$1100(Lcom/kstudio/bootstrap/ObbBootstrapActivity$ProgressUpdates;)I
    .locals 0

    .line 431
    iget p0, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity$ProgressUpdates;->run:I

    return p0
.end method


# virtual methods
.method publish(Ljava/lang/String;JZ)V
    .locals 6
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    .line 436
    invoke-static {}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->access$200()V

    .line 437
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v0

    .line 438
    if-nez p4, :cond_0

    iget-wide v2, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity$ProgressUpdates;->lastUpdate:J

    sub-long v2, v0, v2

    const-wide/16 v4, 0xc8

    cmp-long p4, v2, v4

    if-gez p4, :cond_0

    return-void

    .line 439
    :cond_0
    iput-wide v0, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity$ProgressUpdates;->lastUpdate:J

    .line 440
    iget-object p4, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity$ProgressUpdates;->this$0:Lcom/kstudio/bootstrap/ObbBootstrapActivity;

    new-instance v0, Lcom/kstudio/bootstrap/ObbBootstrapActivity$ProgressUpdates$1;

    invoke-direct {v0, p0, p1, p2, p3}, Lcom/kstudio/bootstrap/ObbBootstrapActivity$ProgressUpdates$1;-><init>(Lcom/kstudio/bootstrap/ObbBootstrapActivity$ProgressUpdates;Ljava/lang/String;J)V

    invoke-virtual {p4, v0}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->runOnUiThread(Ljava/lang/Runnable;)V

    .line 451
    return-void
.end method
