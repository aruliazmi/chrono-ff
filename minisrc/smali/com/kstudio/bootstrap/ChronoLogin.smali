.class public final Lcom/kstudio/bootstrap/ChronoLogin;
.super Ljava/lang/Object;
.source "ChronoLogin.java"


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;,
        Lcom/kstudio/bootstrap/ChronoLogin$Origin;,
        Lcom/kstudio/bootstrap/ChronoLogin$SessionRejected;,
        Lcom/kstudio/bootstrap/ChronoLogin$ActivityTracker;
    }
.end annotation


# static fields
.field private static final EXPIRED:Ljava/lang/String; = "Please verify your userid on https://chronoprojects.com/verify\n"

.field private static final MAIN:Landroid/os/Handler;

.field private static final SESSION_IO:Ljava/util/concurrent/ExecutorService;

.field private static final SESSION_LOCK:Ljava/lang/Object;

.field private static final TAG:Ljava/lang/String; = "ChronoLogin"

.field private static active:Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;

.field private static current:Ljava/lang/ref/WeakReference;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/lang/ref/WeakReference<",
            "Landroid/app/Activity;",
            ">;"
        }
    .end annotation
.end field

.field private static registeredApplication:Landroid/app/Application;

.field private static restoring:Z

.field private static sessionGeneration:J


# direct methods
.method static constructor <clinit>()V
    .locals 2

    .line 61
    new-instance v0, Landroid/os/Handler;

    invoke-static {}, Landroid/os/Looper;->getMainLooper()Landroid/os/Looper;

    move-result-object v1

    invoke-direct {v0, v1}, Landroid/os/Handler;-><init>(Landroid/os/Looper;)V

    sput-object v0, Lcom/kstudio/bootstrap/ChronoLogin;->MAIN:Landroid/os/Handler;

    .line 62
    new-instance v0, Ljava/lang/ref/WeakReference;

    const/4 v1, 0x0

    invoke-direct {v0, v1}, Ljava/lang/ref/WeakReference;-><init>(Ljava/lang/Object;)V

    sput-object v0, Lcom/kstudio/bootstrap/ChronoLogin;->current:Ljava/lang/ref/WeakReference;

    .line 66
    new-instance v0, Ljava/lang/Object;

    invoke-direct {v0}, Ljava/lang/Object;-><init>()V

    sput-object v0, Lcom/kstudio/bootstrap/ChronoLogin;->SESSION_LOCK:Ljava/lang/Object;

    .line 67
    invoke-static {}, Ljava/util/concurrent/Executors;->newSingleThreadExecutor()Ljava/util/concurrent/ExecutorService;

    move-result-object v0

    sput-object v0, Lcom/kstudio/bootstrap/ChronoLogin;->SESSION_IO:Ljava/util/concurrent/ExecutorService;

    return-void
.end method

.method private constructor <init>()V
    .locals 0

    .line 74
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method static synthetic access$000()Ljava/lang/ref/WeakReference;
    .locals 1

    .line 59
    sget-object v0, Lcom/kstudio/bootstrap/ChronoLogin;->current:Ljava/lang/ref/WeakReference;

    return-object v0
.end method

.method static synthetic access$002(Ljava/lang/ref/WeakReference;)Ljava/lang/ref/WeakReference;
    .locals 0

    .line 59
    sput-object p0, Lcom/kstudio/bootstrap/ChronoLogin;->current:Ljava/lang/ref/WeakReference;

    return-object p0
.end method

.method static synthetic access$100()Landroid/app/Application;
    .locals 1

    .line 59
    sget-object v0, Lcom/kstudio/bootstrap/ChronoLogin;->registeredApplication:Landroid/app/Application;

    return-object v0
.end method

.method static synthetic access$1000(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Lorg/json/JSONObject;
    .locals 0
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 59
    invoke-static {p0, p1, p2}, Lcom/kstudio/bootstrap/ChronoLogin;->sessionRequest(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Lorg/json/JSONObject;

    move-result-object p0

    return-object p0
.end method

.method static synthetic access$102(Landroid/app/Application;)Landroid/app/Application;
    .locals 0

    .line 59
    sput-object p0, Lcom/kstudio/bootstrap/ChronoLogin;->registeredApplication:Landroid/app/Application;

    return-object p0
.end method

.method static synthetic access$1100(Lorg/json/JSONObject;)V
    .locals 0
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 59
    invoke-static {p0}, Lcom/kstudio/bootstrap/ChronoLogin;->validateSession(Lorg/json/JSONObject;)V

    return-void
.end method

.method static synthetic access$1202(Z)Z
    .locals 0

    .line 59
    sput-boolean p0, Lcom/kstudio/bootstrap/ChronoLogin;->restoring:Z

    return p0
.end method

.method static synthetic access$1300(Ljava/lang/String;Ljava/lang/String;JJJ)Z
    .locals 0

    .line 59
    invoke-static/range {p0 .. p7}, Lcom/kstudio/bootstrap/ChronoLogin;->nativeCompleteLogin(Ljava/lang/String;Ljava/lang/String;JJJ)Z

    move-result p0

    return p0
.end method

.method static synthetic access$1400(Lorg/json/JSONObject;Ljava/lang/String;)V
    .locals 0
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 59
    invoke-static {p0, p1}, Lcom/kstudio/bootstrap/ChronoLogin;->saveSession(Lorg/json/JSONObject;Ljava/lang/String;)V

    return-void
.end method

.method static synthetic access$1500()Landroid/util/AtomicFile;
    .locals 1

    .line 59
    invoke-static {}, Lcom/kstudio/bootstrap/ChronoLogin;->sessionFile()Landroid/util/AtomicFile;

    move-result-object v0

    return-object v0
.end method

.method static synthetic access$300(Landroid/app/Activity;)Z
    .locals 0

    .line 59
    invoke-static {p0}, Lcom/kstudio/bootstrap/ChronoLogin;->usable(Landroid/app/Activity;)Z

    move-result p0

    return p0
.end method

.method static synthetic access$400()Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;
    .locals 1

    .line 59
    sget-object v0, Lcom/kstudio/bootstrap/ChronoLogin;->active:Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;

    return-object v0
.end method

.method static synthetic access$402(Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;)Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;
    .locals 0

    .line 59
    sput-object p0, Lcom/kstudio/bootstrap/ChronoLogin;->active:Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;

    return-object p0
.end method

.method static synthetic access$600()Ljava/lang/Object;
    .locals 1

    .line 59
    sget-object v0, Lcom/kstudio/bootstrap/ChronoLogin;->SESSION_LOCK:Ljava/lang/Object;

    return-object v0
.end method

.method static synthetic access$700()J
    .locals 2

    .line 59
    sget-wide v0, Lcom/kstudio/bootstrap/ChronoLogin;->sessionGeneration:J

    return-wide v0
.end method

.method static synthetic access$708()J
    .locals 4

    .line 59
    sget-wide v0, Lcom/kstudio/bootstrap/ChronoLogin;->sessionGeneration:J

    const-wide/16 v2, 0x1

    add-long/2addr v2, v0

    sput-wide v2, Lcom/kstudio/bootstrap/ChronoLogin;->sessionGeneration:J

    return-wide v0
.end method

.method static synthetic access$800(JJJZ)V
    .locals 0

    .line 59
    invoke-static/range {p0 .. p6}, Lcom/kstudio/bootstrap/ChronoLogin;->nativeProfileLikeResult(JJJZ)V

    return-void
.end method

.method static synthetic access$900(Ljava/lang/Runnable;)V
    .locals 0

    .line 59
    invoke-static {p0}, Lcom/kstudio/bootstrap/ChronoLogin;->runOnMain(Ljava/lang/Runnable;)V

    return-void
.end method

.method public static forgetSession(Ljava/lang/String;)V
    .locals 5

    .line 320
    sget-object v0, Lcom/kstudio/bootstrap/ChronoLogin;->SESSION_LOCK:Ljava/lang/Object;

    monitor-enter v0

    .line 321
    :try_start_0
    sget-wide v1, Lcom/kstudio/bootstrap/ChronoLogin;->sessionGeneration:J

    const-wide/16 v3, 0x1

    add-long/2addr v1, v3

    sput-wide v1, Lcom/kstudio/bootstrap/ChronoLogin;->sessionGeneration:J

    const/4 v1, 0x0

    sput-boolean v1, Lcom/kstudio/bootstrap/ChronoLogin;->restoring:Z

    invoke-static {}, Lcom/kstudio/bootstrap/ChronoLogin;->savedSession()Lorg/json/JSONObject;

    move-result-object v1

    invoke-static {}, Lcom/kstudio/bootstrap/ChronoLogin;->sessionFile()Landroid/util/AtomicFile;

    move-result-object v2

    invoke-virtual {v2}, Landroid/util/AtomicFile;->delete()V

    .line 322
    monitor-exit v0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 323
    if-eqz v1, :cond_0

    const-string v0, "login_url"

    invoke-virtual {v1, v0}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    invoke-virtual {p0, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_0

    sget-object v0, Lcom/kstudio/bootstrap/ChronoLogin;->SESSION_IO:Ljava/util/concurrent/ExecutorService;

    new-instance v2, Lcom/kstudio/bootstrap/ChronoLogin$5;

    invoke-direct {v2, p0, v1}, Lcom/kstudio/bootstrap/ChronoLogin$5;-><init>(Ljava/lang/String;Lorg/json/JSONObject;)V

    invoke-interface {v0, v2}, Ljava/util/concurrent/ExecutorService;->execute(Ljava/lang/Runnable;)V

    .line 330
    :cond_0
    new-instance p0, Lcom/kstudio/bootstrap/ChronoLogin$6;

    invoke-direct {p0}, Lcom/kstudio/bootstrap/ChronoLogin$6;-><init>()V

    invoke-static {p0}, Lcom/kstudio/bootstrap/ChronoLogin;->runOnMain(Ljava/lang/Runnable;)V

    .line 331
    return-void

    .line 322
    :catchall_0
    move-exception p0

    :try_start_1
    monitor-exit v0
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    throw p0
.end method

.method public static initialize(Landroid/app/Activity;)V
    .locals 1

    .line 78
    if-nez p0, :cond_0

    return-void

    .line 79
    :cond_0
    invoke-static {p0}, Lcom/kstudio/bootstrap/ChronoLanguage;->initialize(Landroid/app/Activity;)V

    .line 80
    new-instance v0, Lcom/kstudio/bootstrap/ChronoLogin$1;

    invoke-direct {v0, p0}, Lcom/kstudio/bootstrap/ChronoLogin$1;-><init>(Landroid/app/Activity;)V

    invoke-static {v0}, Lcom/kstudio/bootstrap/ChronoLogin;->runOnMain(Ljava/lang/Runnable;)V

    .line 89
    return-void
.end method

.method public static likeProfile(Ljava/lang/String;JJ)V
    .locals 11

    .line 207
    sget-object v1, Lcom/kstudio/bootstrap/ChronoLogin;->SESSION_LOCK:Ljava/lang/Object;

    monitor-enter v1

    .line 208
    :try_start_0
    invoke-static {}, Lcom/kstudio/bootstrap/ChronoLogin;->savedSession()Lorg/json/JSONObject;

    move-result-object v8

    sget-wide v3, Lcom/kstudio/bootstrap/ChronoLogin;->sessionGeneration:J

    .line 209
    monitor-exit v1
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 210
    const-wide/16 v0, 0x1

    cmp-long v2, p1, v0

    if-ltz v2, :cond_1

    const-wide v0, 0xffffffffL

    cmp-long v2, p1, v0

    if-gtz v2, :cond_1

    invoke-static {p0}, Lcom/kstudio/bootstrap/ChronoLogin$Origin;->fromLoginUrl(Ljava/lang/String;)Lcom/kstudio/bootstrap/ChronoLogin$Origin;

    move-result-object v0

    if-eqz v0, :cond_1

    if-eqz v8, :cond_1

    const-string v0, "login_url"

    .line 211
    invoke-virtual {v8, v0}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    invoke-virtual {p0, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-nez v0, :cond_0

    move-wide v5, p1

    move-wide v3, p3

    goto :goto_0

    .line 215
    :cond_0
    sget-object v0, Lcom/kstudio/bootstrap/ChronoLogin;->SESSION_IO:Ljava/util/concurrent/ExecutorService;

    new-instance v2, Lcom/kstudio/bootstrap/ChronoLogin$3;

    move-object v5, p0

    move-wide v6, p1

    move-wide v9, p3

    invoke-direct/range {v2 .. v10}, Lcom/kstudio/bootstrap/ChronoLogin$3;-><init>(JLjava/lang/String;JLorg/json/JSONObject;J)V

    invoke-interface {v0, v2}, Ljava/util/concurrent/ExecutorService;->execute(Ljava/lang/Runnable;)V

    .line 267
    return-void

    .line 210
    :cond_1
    move-wide v5, p1

    move-wide v3, p3

    .line 212
    :goto_0
    const-wide/16 v7, 0x0

    const/4 v9, 0x0

    invoke-static/range {v3 .. v9}, Lcom/kstudio/bootstrap/ChronoLogin;->nativeProfileLikeResult(JJJZ)V

    .line 213
    return-void

    .line 209
    :catchall_0
    move-exception v0

    move-object p0, v0

    :try_start_1
    monitor-exit v1
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    throw p0
.end method

.method private static native nativeCompleteLogin(Ljava/lang/String;Ljava/lang/String;JJJ)Z
.end method

.method private static native nativeProfileLikeResult(JJJZ)V
.end method

.method public static openLogin(Ljava/lang/String;)V
    .locals 5

    .line 93
    sget-object v0, Lcom/kstudio/bootstrap/ChronoLogin;->SESSION_LOCK:Ljava/lang/Object;

    monitor-enter v0

    :try_start_0
    sget-wide v1, Lcom/kstudio/bootstrap/ChronoLogin;->sessionGeneration:J

    const-wide/16 v3, 0x1

    add-long/2addr v1, v3

    sput-wide v1, Lcom/kstudio/bootstrap/ChronoLogin;->sessionGeneration:J

    const/4 v1, 0x0

    sput-boolean v1, Lcom/kstudio/bootstrap/ChronoLogin;->restoring:Z

    monitor-exit v0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 94
    new-instance v0, Lcom/kstudio/bootstrap/ChronoLogin$2;

    invoke-direct {v0, p0}, Lcom/kstudio/bootstrap/ChronoLogin$2;-><init>(Ljava/lang/String;)V

    invoke-static {v0}, Lcom/kstudio/bootstrap/ChronoLogin;->runOnMain(Ljava/lang/Runnable;)V

    .line 119
    return-void

    .line 93
    :catchall_0
    move-exception p0

    :try_start_1
    monitor-exit v0
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    throw p0
.end method

.method private static readBounded(Ljava/io/InputStream;)[B
    .locals 5
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 129
    new-instance v0, Ljava/io/ByteArrayOutputStream;

    invoke-direct {v0}, Ljava/io/ByteArrayOutputStream;-><init>()V

    .line 130
    const/16 v1, 0x400

    new-array v1, v1, [B

    .line 132
    :goto_0
    invoke-virtual {p0, v1}, Ljava/io/InputStream;->read([B)I

    move-result v2

    const/4 v3, -0x1

    if-eq v2, v3, :cond_1

    .line 133
    invoke-virtual {v0}, Ljava/io/ByteArrayOutputStream;->size()I

    move-result v3

    add-int/2addr v3, v2

    const/16 v4, 0x4000

    if-gt v3, v4, :cond_0

    .line 134
    const/4 v3, 0x0

    invoke-virtual {v0, v1, v3, v2}, Ljava/io/ByteArrayOutputStream;->write([BII)V

    goto :goto_0

    .line 133
    :cond_0
    new-instance p0, Ljava/lang/IllegalArgumentException;

    const-string v0, "Session too large"

    invoke-direct {p0, v0}, Ljava/lang/IllegalArgumentException;-><init>(Ljava/lang/String;)V

    throw p0

    .line 136
    :cond_1
    invoke-virtual {v0}, Ljava/io/ByteArrayOutputStream;->toByteArray()[B

    move-result-object p0

    return-object p0
.end method

.method public static restoreSession(Ljava/lang/String;)V
    .locals 6

    .line 273
    sget-object v0, Lcom/kstudio/bootstrap/ChronoLogin;->SESSION_LOCK:Ljava/lang/Object;

    monitor-enter v0

    .line 274
    :try_start_0
    sget-boolean v1, Lcom/kstudio/bootstrap/ChronoLogin;->restoring:Z

    if-nez v1, :cond_3

    invoke-static {p0}, Lcom/kstudio/bootstrap/ChronoLogin$Origin;->fromLoginUrl(Ljava/lang/String;)Lcom/kstudio/bootstrap/ChronoLogin$Origin;

    move-result-object v1

    if-nez v1, :cond_0

    goto :goto_0

    .line 275
    :cond_0
    invoke-static {}, Lcom/kstudio/bootstrap/ChronoLogin;->savedSession()Lorg/json/JSONObject;

    move-result-object v1

    .line 276
    if-nez v1, :cond_1

    monitor-exit v0

    return-void

    .line 277
    :cond_1
    const-string v2, "login_url"

    invoke-virtual {v1, v2}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    invoke-virtual {p0, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-nez v2, :cond_2

    .line 280
    invoke-static {}, Lcom/kstudio/bootstrap/ChronoLogin;->sessionFile()Landroid/util/AtomicFile;

    move-result-object p0

    invoke-virtual {p0}, Landroid/util/AtomicFile;->delete()V

    .line 281
    monitor-exit v0

    return-void

    .line 283
    :cond_2
    const/4 v2, 0x1

    sput-boolean v2, Lcom/kstudio/bootstrap/ChronoLogin;->restoring:Z

    sget-wide v2, Lcom/kstudio/bootstrap/ChronoLogin;->sessionGeneration:J

    const-wide/16 v4, 0x1

    add-long/2addr v2, v4

    sput-wide v2, Lcom/kstudio/bootstrap/ChronoLogin;->sessionGeneration:J

    .line 284
    monitor-exit v0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 285
    sget-object v0, Lcom/kstudio/bootstrap/ChronoLogin;->SESSION_IO:Ljava/util/concurrent/ExecutorService;

    new-instance v4, Lcom/kstudio/bootstrap/ChronoLogin$4;

    invoke-direct {v4, p0, v1, v2, v3}, Lcom/kstudio/bootstrap/ChronoLogin$4;-><init>(Ljava/lang/String;Lorg/json/JSONObject;J)V

    invoke-interface {v0, v4}, Ljava/util/concurrent/ExecutorService;->execute(Ljava/lang/Runnable;)V

    .line 315
    return-void

    .line 274
    :cond_3
    :goto_0
    :try_start_1
    monitor-exit v0

    return-void

    .line 284
    :catchall_0
    move-exception p0

    monitor-exit v0
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    throw p0
.end method

.method private static runOnMain(Ljava/lang/Runnable;)V
    .locals 2

    .line 334
    invoke-static {}, Landroid/os/Looper;->myLooper()Landroid/os/Looper;

    move-result-object v0

    invoke-static {}, Landroid/os/Looper;->getMainLooper()Landroid/os/Looper;

    move-result-object v1

    if-ne v0, v1, :cond_0

    invoke-interface {p0}, Ljava/lang/Runnable;->run()V

    goto :goto_0

    .line 335
    :cond_0
    sget-object v0, Lcom/kstudio/bootstrap/ChronoLogin;->MAIN:Landroid/os/Handler;

    invoke-virtual {v0, p0}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    .line 336
    :goto_0
    return-void
.end method

.method private static saveSession(Lorg/json/JSONObject;Ljava/lang/String;)V
    .locals 3
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 154
    invoke-static {p0}, Lcom/kstudio/bootstrap/ChronoLogin;->validateSession(Lorg/json/JSONObject;)V

    .line 155
    new-instance v0, Lorg/json/JSONObject;

    invoke-direct {v0}, Lorg/json/JSONObject;-><init>()V

    .line 156
    const-string v1, "format"

    const/4 v2, 0x1

    invoke-virtual {v0, v1, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    const-string v1, "login_url"

    invoke-virtual {v0, v1, p1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 157
    const-string p1, "account_id"

    invoke-virtual {p0, p1}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v0, p1, v1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string p1, "token"

    invoke-virtual {p0, p1}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p0

    invoke-virtual {v0, p1, p0}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 158
    invoke-static {}, Lcom/kstudio/bootstrap/ChronoLogin;->sessionFile()Landroid/util/AtomicFile;

    move-result-object p0

    .line 159
    nop

    .line 161
    :try_start_0
    invoke-virtual {p0}, Landroid/util/AtomicFile;->startWrite()Ljava/io/FileOutputStream;

    move-result-object p1
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_1

    :try_start_1
    invoke-virtual {v0}, Lorg/json/JSONObject;->toString()Ljava/lang/String;

    move-result-object v0

    const-string v1, "UTF-8"

    invoke-virtual {v0, v1}, Ljava/lang/String;->getBytes(Ljava/lang/String;)[B

    move-result-object v0

    invoke-virtual {p1, v0}, Ljava/io/FileOutputStream;->write([B)V

    invoke-virtual {p0, p1}, Landroid/util/AtomicFile;->finishWrite(Ljava/io/FileOutputStream;)V
    :try_end_1
    .catch Ljava/lang/Exception; {:try_start_1 .. :try_end_1} :catch_0

    .line 162
    nop

    .line 163
    return-void

    .line 162
    :catch_0
    move-exception v0

    goto :goto_0

    :catch_1
    move-exception v0

    const/4 p1, 0x0

    :goto_0
    if-eqz p1, :cond_0

    invoke-virtual {p0, p1}, Landroid/util/AtomicFile;->failWrite(Ljava/io/FileOutputStream;)V

    :cond_0
    throw v0
.end method

.method private static savedSession()Lorg/json/JSONObject;
    .locals 5

    .line 140
    :try_start_0
    invoke-static {}, Lcom/kstudio/bootstrap/ChronoLogin;->sessionFile()Landroid/util/AtomicFile;

    move-result-object v0

    invoke-virtual {v0}, Landroid/util/AtomicFile;->openRead()Ljava/io/FileInputStream;

    move-result-object v0
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    .line 141
    :try_start_1
    new-instance v1, Lorg/json/JSONObject;

    new-instance v2, Ljava/lang/String;

    invoke-static {v0}, Lcom/kstudio/bootstrap/ChronoLogin;->readBounded(Ljava/io/InputStream;)[B

    move-result-object v3

    const-string v4, "UTF-8"

    invoke-direct {v2, v3, v4}, Ljava/lang/String;-><init>([BLjava/lang/String;)V

    invoke-direct {v1, v2}, Lorg/json/JSONObject;-><init>(Ljava/lang/String;)V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    .line 142
    if-eqz v0, :cond_0

    :try_start_2
    invoke-virtual {v0}, Ljava/io/FileInputStream;->close()V
    :try_end_2
    .catch Ljava/lang/Exception; {:try_start_2 .. :try_end_2} :catch_0

    .line 141
    :cond_0
    return-object v1

    .line 140
    :catchall_0
    move-exception v1

    if-eqz v0, :cond_1

    :try_start_3
    invoke-virtual {v0}, Ljava/io/FileInputStream;->close()V
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_1

    goto :goto_0

    :catchall_1
    move-exception v0

    :try_start_4
    invoke-virtual {v1, v0}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :cond_1
    :goto_0
    throw v1
    :try_end_4
    .catch Ljava/lang/Exception; {:try_start_4 .. :try_end_4} :catch_0

    .line 142
    :catch_0
    move-exception v0

    const/4 v0, 0x0

    return-object v0
.end method

.method private static sessionFile()Landroid/util/AtomicFile;
    .locals 4

    .line 122
    sget-object v0, Lcom/kstudio/bootstrap/ChronoLogin;->registeredApplication:Landroid/app/Application;

    .line 123
    if-eqz v0, :cond_0

    .line 125
    new-instance v1, Landroid/util/AtomicFile;

    new-instance v2, Ljava/io/File;

    invoke-virtual {v0}, Landroid/app/Application;->getFilesDir()Ljava/io/File;

    move-result-object v0

    const-string v3, "chrono.dat"

    invoke-direct {v2, v0, v3}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    invoke-direct {v1, v2}, Landroid/util/AtomicFile;-><init>(Ljava/io/File;)V

    return-object v1

    .line 123
    :cond_0
    new-instance v0, Ljava/lang/IllegalStateException;

    const-string v1, "Application unavailable"

    invoke-direct {v0, v1}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw v0
.end method

.method private static sessionRequest(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Lorg/json/JSONObject;
    .locals 9
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 166
    invoke-static {p0}, Lcom/kstudio/bootstrap/ChronoLogin$Origin;->fromLoginUrl(Ljava/lang/String;)Lcom/kstudio/bootstrap/ChronoLogin$Origin;

    move-result-object v0

    if-eqz v0, :cond_8

    .line 167
    new-instance v0, Ljava/net/URI;

    invoke-direct {v0, p0}, Ljava/net/URI;-><init>(Ljava/lang/String;)V

    .line 168
    new-instance v1, Ljava/net/URI;

    invoke-virtual {v0}, Ljava/net/URI;->getScheme()Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v0}, Ljava/net/URI;->getHost()Ljava/lang/String;

    move-result-object v4

    invoke-virtual {v0}, Ljava/net/URI;->getPort()I

    move-result v5

    const/4 v7, 0x0

    const/4 v8, 0x0

    const/4 v3, 0x0

    move-object v6, p1

    invoke-direct/range {v1 .. v8}, Ljava/net/URI;-><init>(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;ILjava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    invoke-virtual {v1}, Ljava/net/URI;->toURL()Ljava/net/URL;

    move-result-object p0

    .line 169
    invoke-virtual {p0}, Ljava/net/URL;->openConnection()Ljava/net/URLConnection;

    move-result-object p0

    check-cast p0, Ljava/net/HttpURLConnection;

    .line 170
    :try_start_0
    new-instance p1, Lcom/kstudio/bootstrap/ChronoRequestDeadline;

    const-wide/16 v0, 0x2710

    invoke-direct {p1, p0, v0, v1}, Lcom/kstudio/bootstrap/ChronoRequestDeadline;-><init>(Ljava/net/HttpURLConnection;J)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_6

    .line 171
    const/4 v0, 0x0

    :try_start_1
    invoke-virtual {p0, v0}, Ljava/net/HttpURLConnection;->setInstanceFollowRedirects(Z)V

    invoke-virtual {p1}, Lcom/kstudio/bootstrap/ChronoRequestDeadline;->configureTimeouts()V

    .line 172
    const-string v1, "POST"

    invoke-virtual {p0, v1}, Ljava/net/HttpURLConnection;->setRequestMethod(Ljava/lang/String;)V

    const-string v1, "Authorization"

    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v3, "Bearer "

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p2

    invoke-virtual {p0, v1, p2}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    .line 173
    const-string p2, "Content-Type"

    const-string v1, "application/json"

    invoke-virtual {p0, p2, v1}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    invoke-virtual {p0, v0}, Ljava/net/HttpURLConnection;->setUseCaches(Z)V

    .line 174
    const/4 p2, 0x1

    invoke-virtual {p0, p2}, Ljava/net/HttpURLConnection;->setDoOutput(Z)V

    invoke-virtual {p0, v0}, Ljava/net/HttpURLConnection;->setFixedLengthStreamingMode(I)V

    .line 175
    invoke-virtual {p0}, Ljava/net/HttpURLConnection;->getOutputStream()Ljava/io/OutputStream;

    move-result-object p2

    invoke-virtual {p2}, Ljava/io/OutputStream;->close()V

    .line 176
    invoke-virtual {p0}, Ljava/net/HttpURLConnection;->getResponseCode()I

    move-result p2

    .line 177
    invoke-virtual {p1}, Lcom/kstudio/bootstrap/ChronoRequestDeadline;->check()V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_4

    .line 178
    const/16 v0, 0x190

    const-string v1, "UTF-8"

    const/16 v2, 0x4000

    const/4 v3, 0x0

    if-ne p2, v0, :cond_3

    .line 179
    :try_start_2
    invoke-virtual {p0}, Ljava/net/HttpURLConnection;->getErrorStream()Ljava/io/InputStream;

    move-result-object v4
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_4

    .line 180
    if-eqz v4, :cond_2

    .line 181
    :try_start_3
    new-instance v0, Lorg/json/JSONObject;

    new-instance v5, Ljava/lang/String;

    invoke-virtual {p1, v4, v2}, Lcom/kstudio/bootstrap/ChronoRequestDeadline;->readBounded(Ljava/io/InputStream;I)[B

    move-result-object v6

    invoke-direct {v5, v6, v1}, Ljava/lang/String;-><init>([BLjava/lang/String;)V

    invoke-direct {v0, v5}, Lorg/json/JSONObject;-><init>(Ljava/lang/String;)V

    .line 182
    invoke-virtual {p1}, Lcom/kstudio/bootstrap/ChronoRequestDeadline;->check()V

    .line 183
    const-string v5, "SESSION_EXPIRED"

    const-string v6, "code"

    invoke-virtual {v0, v6}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v5, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-nez v0, :cond_0

    goto :goto_1

    :cond_0
    new-instance p2, Lcom/kstudio/bootstrap/ChronoLogin$SessionRejected;

    invoke-direct {p2, v3}, Lcom/kstudio/bootstrap/ChronoLogin$SessionRejected;-><init>(Lcom/kstudio/bootstrap/ChronoLogin$1;)V

    throw p2
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_0

    .line 179
    :catchall_0
    move-exception v0

    move-object p2, v0

    if-eqz v4, :cond_1

    :try_start_4
    invoke-virtual {v4}, Ljava/io/InputStream;->close()V
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_1

    goto :goto_0

    :catchall_1
    move-exception v0

    :try_start_5
    invoke-virtual {p2, v0}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :cond_1
    :goto_0
    throw p2

    .line 185
    :cond_2
    :goto_1
    if-eqz v4, :cond_3

    invoke-virtual {v4}, Ljava/io/InputStream;->close()V

    .line 188
    :cond_3
    invoke-virtual {p1}, Lcom/kstudio/bootstrap/ChronoRequestDeadline;->check()V

    .line 189
    const/16 v0, 0x191

    if-eq p2, v0, :cond_7

    const/16 v0, 0x193

    if-eq p2, v0, :cond_7

    .line 190
    const/16 v0, 0xc8

    if-ne p2, v0, :cond_6

    .line 191
    invoke-virtual {p0}, Ljava/net/HttpURLConnection;->getInputStream()Ljava/io/InputStream;

    move-result-object p2
    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_4

    .line 192
    :try_start_6
    new-instance v0, Lorg/json/JSONObject;

    new-instance v3, Ljava/lang/String;

    invoke-virtual {p1, p2, v2}, Lcom/kstudio/bootstrap/ChronoRequestDeadline;->readBounded(Ljava/io/InputStream;I)[B

    move-result-object v2

    invoke-direct {v3, v2, v1}, Ljava/lang/String;-><init>([BLjava/lang/String;)V

    invoke-direct {v0, v3}, Lorg/json/JSONObject;-><init>(Ljava/lang/String;)V

    .line 193
    invoke-virtual {p1}, Lcom/kstudio/bootstrap/ChronoRequestDeadline;->check()V
    :try_end_6
    .catchall {:try_start_6 .. :try_end_6} :catchall_2

    .line 194
    nop

    .line 195
    if-eqz p2, :cond_4

    :try_start_7
    invoke-virtual {p2}, Ljava/io/InputStream;->close()V
    :try_end_7
    .catchall {:try_start_7 .. :try_end_7} :catchall_4

    .line 196
    :cond_4
    :try_start_8
    invoke-virtual {p1}, Lcom/kstudio/bootstrap/ChronoRequestDeadline;->close()V
    :try_end_8
    .catchall {:try_start_8 .. :try_end_8} :catchall_6

    invoke-virtual {p0}, Ljava/net/HttpURLConnection;->disconnect()V

    .line 194
    return-object v0

    .line 191
    :catchall_2
    move-exception v0

    move-object v1, v0

    if-eqz p2, :cond_5

    :try_start_9
    invoke-virtual {p2}, Ljava/io/InputStream;->close()V
    :try_end_9
    .catchall {:try_start_9 .. :try_end_9} :catchall_3

    goto :goto_2

    :catchall_3
    move-exception v0

    move-object p2, v0

    :try_start_a
    invoke-virtual {v1, p2}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :cond_5
    :goto_2
    throw v1

    .line 190
    :cond_6
    new-instance p2, Ljava/io/IOException;

    const-string v0, "Session unavailable"

    invoke-direct {p2, v0}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw p2

    .line 189
    :cond_7
    new-instance p2, Lcom/kstudio/bootstrap/ChronoLogin$SessionRejected;

    invoke-direct {p2, v3}, Lcom/kstudio/bootstrap/ChronoLogin$SessionRejected;-><init>(Lcom/kstudio/bootstrap/ChronoLogin$1;)V

    throw p2
    :try_end_a
    .catchall {:try_start_a .. :try_end_a} :catchall_4

    .line 170
    :catchall_4
    move-exception v0

    move-object p2, v0

    :try_start_b
    invoke-virtual {p1}, Lcom/kstudio/bootstrap/ChronoRequestDeadline;->close()V
    :try_end_b
    .catchall {:try_start_b .. :try_end_b} :catchall_5

    goto :goto_3

    :catchall_5
    move-exception v0

    move-object p1, v0

    :try_start_c
    invoke-virtual {p2, p1}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :goto_3
    throw p2
    :try_end_c
    .catchall {:try_start_c .. :try_end_c} :catchall_6

    .line 196
    :catchall_6
    move-exception v0

    move-object p1, v0

    invoke-virtual {p0}, Ljava/net/HttpURLConnection;->disconnect()V

    throw p1

    .line 166
    :cond_8
    new-instance p0, Ljava/lang/IllegalArgumentException;

    const-string p1, "Invalid origin"

    invoke-direct {p0, p1}, Ljava/lang/IllegalArgumentException;-><init>(Ljava/lang/String;)V

    throw p0
.end method

.method public static showLoginError()V
    .locals 1

    .line 352
    new-instance v0, Lcom/kstudio/bootstrap/ChronoLogin$8;

    invoke-direct {v0}, Lcom/kstudio/bootstrap/ChronoLogin$8;-><init>()V

    invoke-static {v0}, Lcom/kstudio/bootstrap/ChronoLogin;->runOnMain(Ljava/lang/Runnable;)V

    .line 358
    return-void
.end method

.method public static showSessionExpired()V
    .locals 1

    .line 340
    new-instance v0, Lcom/kstudio/bootstrap/ChronoLogin$7;

    invoke-direct {v0}, Lcom/kstudio/bootstrap/ChronoLogin$7;-><init>()V

    invoke-static {v0}, Lcom/kstudio/bootstrap/ChronoLogin;->runOnMain(Ljava/lang/Runnable;)V

    .line 349
    return-void
.end method

.method private static usable(Landroid/app/Activity;)Z
    .locals 1

    .line 361
    if-eqz p0, :cond_0

    invoke-virtual {p0}, Landroid/app/Activity;->isFinishing()Z

    move-result v0

    if-nez v0, :cond_0

    invoke-virtual {p0}, Landroid/app/Activity;->isDestroyed()Z

    move-result p0

    if-nez p0, :cond_0

    const/4 p0, 0x1

    goto :goto_0

    :cond_0
    const/4 p0, 0x0

    :goto_0
    return p0
.end method

.method private static validateSession(Lorg/json/JSONObject;)V
    .locals 5
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 146
    const-string v0, "account_id"

    invoke-virtual {p0, v0}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    const-string v1, "token"

    invoke-virtual {p0, v1}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    .line 147
    const-string v2, "[0-9]{1,20}"

    invoke-virtual {v0, v2}, Ljava/lang/String;->matches(Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_0

    invoke-virtual {v1}, Ljava/lang/String;->length()I

    move-result v0

    const/16 v2, 0x1000

    if-gt v0, v2, :cond_0

    .line 148
    const-string v0, "[A-Za-z0-9_-]+\\.[A-Za-z0-9_-]+\\.[A-Za-z0-9_-]+"

    invoke-virtual {v1, v0}, Ljava/lang/String;->matches(Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_0

    .line 149
    const-string v0, "session_time"

    invoke-virtual {p0, v0}, Lorg/json/JSONObject;->getLong(Ljava/lang/String;)J

    move-result-wide v0

    const-wide/16 v2, 0x0

    cmp-long v4, v0, v2

    if-ltz v4, :cond_0

    const-string v0, "vip_time"

    invoke-virtual {p0, v0}, Lorg/json/JSONObject;->getLong(Ljava/lang/String;)J

    move-result-wide v0

    cmp-long v4, v0, v2

    if-ltz v4, :cond_0

    .line 150
    const-string v0, "server_time"

    invoke-virtual {p0, v0}, Lorg/json/JSONObject;->getLong(Ljava/lang/String;)J

    move-result-wide v0

    cmp-long p0, v0, v2

    if-lez p0, :cond_0

    .line 151
    return-void

    .line 150
    :cond_0
    new-instance p0, Ljava/lang/IllegalArgumentException;

    const-string v0, "Invalid session"

    invoke-direct {p0, v0}, Ljava/lang/IllegalArgumentException;-><init>(Ljava/lang/String;)V

    throw p0
.end method
