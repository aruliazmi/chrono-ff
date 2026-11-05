.class final Lcom/kstudio/bootstrap/ChronoConfig$Snapshot;
.super Ljava/lang/Object;
.source "ChronoConfig.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/kstudio/bootstrap/ChronoConfig;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x18
    name = "Snapshot"
.end annotation


# instance fields
.field private final core:Ljava/net/URI;

.field final coreOrigin:Ljava/lang/String;

.field final resourceUrl:Ljava/lang/String;

.field final version:Ljava/lang/String;

.field final versionUrl:Ljava/lang/String;


# direct methods
.method constructor <init>(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V
    .locals 0

    .line 253
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 254
    iput-object p1, p0, Lcom/kstudio/bootstrap/ChronoConfig$Snapshot;->version:Ljava/lang/String;

    .line 255
    iput-object p2, p0, Lcom/kstudio/bootstrap/ChronoConfig$Snapshot;->coreOrigin:Ljava/lang/String;

    .line 256
    iput-object p3, p0, Lcom/kstudio/bootstrap/ChronoConfig$Snapshot;->versionUrl:Ljava/lang/String;

    .line 257
    iput-object p4, p0, Lcom/kstudio/bootstrap/ChronoConfig$Snapshot;->resourceUrl:Ljava/lang/String;

    .line 258
    invoke-static {p2}, Ljava/net/URI;->create(Ljava/lang/String;)Ljava/net/URI;

    move-result-object p1

    iput-object p1, p0, Lcom/kstudio/bootstrap/ChronoConfig$Snapshot;->core:Ljava/net/URI;

    .line 259
    return-void
.end method

.method private static effectivePort(Ljava/net/URI;)I
    .locals 2

    .line 275
    invoke-virtual {p0}, Ljava/net/URI;->getPort()I

    move-result v0

    const/4 v1, -0x1

    if-ne v0, v1, :cond_1

    const-string v0, "https"

    invoke-virtual {p0}, Ljava/net/URI;->getScheme()Ljava/lang/String;

    move-result-object p0

    invoke-virtual {v0, p0}, Ljava/lang/String;->equalsIgnoreCase(Ljava/lang/String;)Z

    move-result p0

    if-eqz p0, :cond_0

    const/16 p0, 0x1bb

    goto :goto_0

    :cond_0
    const/16 p0, 0x50

    goto :goto_0

    :cond_1
    invoke-virtual {p0}, Ljava/net/URI;->getPort()I

    move-result p0

    :goto_0
    return p0
.end method


# virtual methods
.method allowsCoreUrl(Ljava/lang/String;)Z
    .locals 3

    .line 263
    const/4 v0, 0x0

    :try_start_0
    new-instance v1, Ljava/net/URI;

    invoke-direct {v1, p1}, Ljava/net/URI;-><init>(Ljava/lang/String;)V

    .line 264
    invoke-virtual {v1}, Ljava/net/URI;->isOpaque()Z

    move-result p1

    if-nez p1, :cond_0

    invoke-virtual {v1}, Ljava/net/URI;->getRawUserInfo()Ljava/lang/String;

    move-result-object p1

    if-nez p1, :cond_0

    .line 265
    invoke-virtual {v1}, Ljava/net/URI;->getHost()Ljava/lang/String;

    move-result-object p1

    if-eqz p1, :cond_0

    iget-object p1, p0, Lcom/kstudio/bootstrap/ChronoConfig$Snapshot;->core:Ljava/net/URI;

    invoke-virtual {p1}, Ljava/net/URI;->getHost()Ljava/lang/String;

    move-result-object p1

    invoke-virtual {v1}, Ljava/net/URI;->getHost()Ljava/lang/String;

    move-result-object v2

    invoke-virtual {p1, v2}, Ljava/lang/String;->equalsIgnoreCase(Ljava/lang/String;)Z

    move-result p1

    if-eqz p1, :cond_0

    iget-object p1, p0, Lcom/kstudio/bootstrap/ChronoConfig$Snapshot;->core:Ljava/net/URI;

    .line 266
    invoke-virtual {p1}, Ljava/net/URI;->getScheme()Ljava/lang/String;

    move-result-object p1

    invoke-virtual {v1}, Ljava/net/URI;->getScheme()Ljava/lang/String;

    move-result-object v2

    invoke-virtual {p1, v2}, Ljava/lang/String;->equalsIgnoreCase(Ljava/lang/String;)Z

    move-result p1

    if-eqz p1, :cond_0

    iget-object p1, p0, Lcom/kstudio/bootstrap/ChronoConfig$Snapshot;->core:Ljava/net/URI;

    .line 267
    invoke-static {p1}, Lcom/kstudio/bootstrap/ChronoConfig$Snapshot;->effectivePort(Ljava/net/URI;)I

    move-result p1

    invoke-static {v1}, Lcom/kstudio/bootstrap/ChronoConfig$Snapshot;->effectivePort(Ljava/net/URI;)I

    move-result v2

    if-ne p1, v2, :cond_0

    .line 268
    invoke-virtual {v1}, Ljava/net/URI;->getRawAuthority()Ljava/lang/String;

    move-result-object p1

    if-eqz p1, :cond_0

    invoke-virtual {v1}, Ljava/net/URI;->getRawAuthority()Ljava/lang/String;

    move-result-object p1

    const-string v1, ":"

    invoke-virtual {p1, v1}, Ljava/lang/String;->endsWith(Ljava/lang/String;)Z

    move-result p1
    :try_end_0
    .catch Ljava/net/URISyntaxException; {:try_start_0 .. :try_end_0} :catch_1
    .catch Ljava/lang/NullPointerException; {:try_start_0 .. :try_end_0} :catch_0

    if-nez p1, :cond_0

    const/4 v0, 0x1

    goto :goto_0

    :cond_0
    nop

    .line 264
    :goto_0
    return v0

    .line 269
    :catch_0
    move-exception p1

    goto :goto_1

    :catch_1
    move-exception p1

    .line 270
    :goto_1
    return v0
.end method
