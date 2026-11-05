.class Lcom/kstudio/bootstrap/ChronoLogin$1;
.super Ljava/lang/Object;
.source "ChronoLogin.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/kstudio/bootstrap/ChronoLogin;->initialize(Landroid/app/Activity;)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic val$activity:Landroid/app/Activity;


# direct methods
.method constructor <init>(Landroid/app/Activity;)V
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 80
    iput-object p1, p0, Lcom/kstudio/bootstrap/ChronoLogin$1;->val$activity:Landroid/app/Activity;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 3

    .line 82
    new-instance v0, Ljava/lang/ref/WeakReference;

    iget-object v1, p0, Lcom/kstudio/bootstrap/ChronoLogin$1;->val$activity:Landroid/app/Activity;

    invoke-direct {v0, v1}, Ljava/lang/ref/WeakReference;-><init>(Ljava/lang/Object;)V

    invoke-static {v0}, Lcom/kstudio/bootstrap/ChronoLogin;->access$002(Ljava/lang/ref/WeakReference;)Ljava/lang/ref/WeakReference;

    .line 83
    invoke-static {}, Lcom/kstudio/bootstrap/ChronoLogin;->access$100()Landroid/app/Application;

    move-result-object v0

    if-eqz v0, :cond_0

    return-void

    .line 84
    :cond_0
    iget-object v0, p0, Lcom/kstudio/bootstrap/ChronoLogin$1;->val$activity:Landroid/app/Activity;

    invoke-virtual {v0}, Landroid/app/Activity;->getApplication()Landroid/app/Application;

    move-result-object v0

    invoke-static {v0}, Lcom/kstudio/bootstrap/ChronoLogin;->access$102(Landroid/app/Application;)Landroid/app/Application;

    .line 85
    invoke-static {}, Lcom/kstudio/bootstrap/ChronoLogin;->access$100()Landroid/app/Application;

    move-result-object v0

    new-instance v1, Lcom/kstudio/bootstrap/ChronoLogin$ActivityTracker;

    const/4 v2, 0x0

    invoke-direct {v1, v2}, Lcom/kstudio/bootstrap/ChronoLogin$ActivityTracker;-><init>(Lcom/kstudio/bootstrap/ChronoLogin$1;)V

    invoke-virtual {v0, v1}, Landroid/app/Application;->registerActivityLifecycleCallbacks(Landroid/app/Application$ActivityLifecycleCallbacks;)V

    .line 86
    const-string v0, "ChronoLogin"

    const-string v1, "Activity tracking initialized"

    invoke-static {v0, v1}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 87
    return-void
.end method
