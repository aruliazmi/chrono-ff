.class final Lcom/kstudio/bootstrap/ChronoLogin$Origin;
.super Ljava/lang/Object;
.source "ChronoLogin.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/kstudio/bootstrap/ChronoLogin;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x1a
    name = "Origin"
.end annotation


# direct methods
.method private constructor <init>()V
    .locals 0

    .line 384
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method static fromLoginUrl(Ljava/lang/String;)Lcom/kstudio/bootstrap/ChronoLogin$Origin;
    .locals 4

    .line 387
    const/4 v0, 0x0

    :try_start_0
    new-instance v1, Ljava/net/URI;

    invoke-direct {v1, p0}, Ljava/net/URI;-><init>(Ljava/lang/String;)V

    .line 388
    const-string v2, "/chrono/login"

    invoke-virtual {v1}, Ljava/net/URI;->getRawPath()Ljava/lang/String;

    move-result-object v3

    invoke-virtual {v2, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_1

    invoke-virtual {v1}, Ljava/net/URI;->getRawFragment()Ljava/lang/String;

    move-result-object v2

    if-nez v2, :cond_1

    .line 389
    invoke-virtual {v1}, Ljava/net/URI;->getRawQuery()Ljava/lang/String;

    move-result-object v1

    if-nez v1, :cond_1

    invoke-static {p0}, Lcom/kstudio/bootstrap/ChronoConfig;->allowsCoreUrl(Ljava/lang/String;)Z

    move-result p0

    if-nez p0, :cond_0

    goto :goto_0

    .line 390
    :cond_0
    new-instance p0, Lcom/kstudio/bootstrap/ChronoLogin$Origin;

    invoke-direct {p0}, Lcom/kstudio/bootstrap/ChronoLogin$Origin;-><init>()V
    :try_end_0
    .catch Ljava/net/URISyntaxException; {:try_start_0 .. :try_end_0} :catch_1
    .catch Ljava/lang/NullPointerException; {:try_start_0 .. :try_end_0} :catch_0

    return-object p0

    .line 389
    :cond_1
    :goto_0
    return-object v0

    .line 391
    :catch_0
    move-exception p0

    goto :goto_1

    :catch_1
    move-exception p0

    .line 392
    :goto_1
    return-object v0
.end method


# virtual methods
.method allows(Ljava/lang/String;)Z
    .locals 0

    .line 396
    invoke-static {p1}, Lcom/kstudio/bootstrap/ChronoConfig;->allowsCoreUrl(Ljava/lang/String;)Z

    move-result p1

    return p1
.end method
