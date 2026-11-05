.class final Lcom/kstudio/bootstrap/ChronoRequestDeadline;
.super Ljava/lang/Object;
.source "ChronoRequestDeadline.java"

# interfaces
.implements Ljava/lang/AutoCloseable;


# static fields
.field static final SESSION_TIMEOUT_MS:J = 0x2710L

.field private static final WATCHDOG:Ljava/util/concurrent/ScheduledThreadPoolExecutor;


# instance fields
.field private final connection:Ljava/net/HttpURLConnection;

.field private final deadlineNanos:J

.field private final finished:Ljava/util/concurrent/atomic/AtomicBoolean;

.field private final watchdog:Ljava/util/concurrent/ScheduledFuture;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/concurrent/ScheduledFuture<",
            "*>;"
        }
    .end annotation
.end field


# direct methods
.method static constructor <clinit>()V
    .locals 1

    .line 20
    invoke-static {}, Lcom/kstudio/bootstrap/ChronoRequestDeadline;->createWatchdog()Ljava/util/concurrent/ScheduledThreadPoolExecutor;

    move-result-object v0

    sput-object v0, Lcom/kstudio/bootstrap/ChronoRequestDeadline;->WATCHDOG:Ljava/util/concurrent/ScheduledThreadPoolExecutor;

    return-void
.end method

.method constructor <init>(Ljava/net/HttpURLConnection;J)V
    .locals 4

    .line 39
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 23
    new-instance v0, Ljava/util/concurrent/atomic/AtomicBoolean;

    invoke-direct {v0}, Ljava/util/concurrent/atomic/AtomicBoolean;-><init>()V

    iput-object v0, p0, Lcom/kstudio/bootstrap/ChronoRequestDeadline;->finished:Ljava/util/concurrent/atomic/AtomicBoolean;

    .line 40
    if-eqz p1, :cond_0

    const-wide/16 v0, 0x0

    cmp-long v2, p2, v0

    if-lez v2, :cond_0

    const-wide/16 v0, 0x2710

    cmp-long v2, p2, v0

    if-gtz v2, :cond_0

    .line 42
    iput-object p1, p0, Lcom/kstudio/bootstrap/ChronoRequestDeadline;->connection:Ljava/net/HttpURLConnection;

    .line 43
    invoke-static {}, Ljava/lang/System;->nanoTime()J

    move-result-wide v0

    sget-object v2, Ljava/util/concurrent/TimeUnit;->MILLISECONDS:Ljava/util/concurrent/TimeUnit;

    invoke-virtual {v2, p2, p3}, Ljava/util/concurrent/TimeUnit;->toNanos(J)J

    move-result-wide v2

    add-long/2addr v0, v2

    iput-wide v0, p0, Lcom/kstudio/bootstrap/ChronoRequestDeadline;->deadlineNanos:J

    .line 44
    sget-object v0, Lcom/kstudio/bootstrap/ChronoRequestDeadline;->WATCHDOG:Ljava/util/concurrent/ScheduledThreadPoolExecutor;

    new-instance v1, Lcom/kstudio/bootstrap/ChronoRequestDeadline$2;

    invoke-direct {v1, p0, p1}, Lcom/kstudio/bootstrap/ChronoRequestDeadline$2;-><init>(Lcom/kstudio/bootstrap/ChronoRequestDeadline;Ljava/net/HttpURLConnection;)V

    sget-object p1, Ljava/util/concurrent/TimeUnit;->MILLISECONDS:Ljava/util/concurrent/TimeUnit;

    invoke-virtual {v0, v1, p2, p3, p1}, Ljava/util/concurrent/ScheduledThreadPoolExecutor;->schedule(Ljava/lang/Runnable;JLjava/util/concurrent/TimeUnit;)Ljava/util/concurrent/ScheduledFuture;

    move-result-object p1

    iput-object p1, p0, Lcom/kstudio/bootstrap/ChronoRequestDeadline;->watchdog:Ljava/util/concurrent/ScheduledFuture;

    .line 49
    return-void

    .line 41
    :cond_0
    new-instance p1, Ljava/lang/IllegalArgumentException;

    const-string p2, "Invalid request deadline"

    invoke-direct {p1, p2}, Ljava/lang/IllegalArgumentException;-><init>(Ljava/lang/String;)V

    throw p1
.end method

.method static synthetic access$000(Lcom/kstudio/bootstrap/ChronoRequestDeadline;)Ljava/util/concurrent/atomic/AtomicBoolean;
    .locals 0

    .line 18
    iget-object p0, p0, Lcom/kstudio/bootstrap/ChronoRequestDeadline;->finished:Ljava/util/concurrent/atomic/AtomicBoolean;

    return-object p0
.end method

.method private static createWatchdog()Ljava/util/concurrent/ScheduledThreadPoolExecutor;
    .locals 3

    .line 27
    new-instance v0, Ljava/util/concurrent/ScheduledThreadPoolExecutor;

    new-instance v1, Lcom/kstudio/bootstrap/ChronoRequestDeadline$1;

    invoke-direct {v1}, Lcom/kstudio/bootstrap/ChronoRequestDeadline$1;-><init>()V

    const/4 v2, 0x1

    invoke-direct {v0, v2, v1}, Ljava/util/concurrent/ScheduledThreadPoolExecutor;-><init>(ILjava/util/concurrent/ThreadFactory;)V

    .line 35
    invoke-virtual {v0, v2}, Ljava/util/concurrent/ScheduledThreadPoolExecutor;->setRemoveOnCancelPolicy(Z)V

    .line 36
    return-object v0
.end method

.method private remainingMillis(I)I
    .locals 4
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/net/SocketTimeoutException;
        }
    .end annotation

    .line 62
    invoke-virtual {p0}, Lcom/kstudio/bootstrap/ChronoRequestDeadline;->check()V

    .line 63
    iget-wide v0, p0, Lcom/kstudio/bootstrap/ChronoRequestDeadline;->deadlineNanos:J

    invoke-static {}, Ljava/lang/System;->nanoTime()J

    move-result-wide v2

    sub-long/2addr v0, v2

    .line 65
    int-to-long v2, p1

    sget-object p1, Ljava/util/concurrent/TimeUnit;->NANOSECONDS:Ljava/util/concurrent/TimeUnit;

    invoke-virtual {p1, v0, v1}, Ljava/util/concurrent/TimeUnit;->toMillis(J)J

    move-result-wide v0

    invoke-static {v2, v3, v0, v1}, Ljava/lang/Math;->min(JJ)J

    move-result-wide v0

    const-wide/16 v2, 0x1

    invoke-static {v2, v3, v0, v1}, Ljava/lang/Math;->max(JJ)J

    move-result-wide v0

    long-to-int p1, v0

    return p1
.end method


# virtual methods
.method check()V
    .locals 5
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/net/SocketTimeoutException;
        }
    .end annotation

    .line 52
    invoke-static {}, Ljava/lang/System;->nanoTime()J

    move-result-wide v0

    iget-wide v2, p0, Lcom/kstudio/bootstrap/ChronoRequestDeadline;->deadlineNanos:J

    sub-long/2addr v0, v2

    const-wide/16 v2, 0x0

    cmp-long v4, v0, v2

    if-gez v4, :cond_0

    .line 54
    return-void

    .line 53
    :cond_0
    new-instance v0, Ljava/net/SocketTimeoutException;

    const-string v1, "CHRONO request deadline exceeded"

    invoke-direct {v0, v1}, Ljava/net/SocketTimeoutException;-><init>(Ljava/lang/String;)V

    throw v0
.end method

.method public close()V
    .locals 2

    .line 82
    iget-object v0, p0, Lcom/kstudio/bootstrap/ChronoRequestDeadline;->finished:Ljava/util/concurrent/atomic/AtomicBoolean;

    const/4 v1, 0x1

    invoke-virtual {v0, v1}, Ljava/util/concurrent/atomic/AtomicBoolean;->set(Z)V

    .line 83
    iget-object v0, p0, Lcom/kstudio/bootstrap/ChronoRequestDeadline;->watchdog:Ljava/util/concurrent/ScheduledFuture;

    const/4 v1, 0x0

    invoke-interface {v0, v1}, Ljava/util/concurrent/ScheduledFuture;->cancel(Z)Z

    .line 84
    return-void
.end method

.method configureTimeouts()V
    .locals 2
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/net/SocketTimeoutException;
        }
    .end annotation

    .line 57
    iget-object v0, p0, Lcom/kstudio/bootstrap/ChronoRequestDeadline;->connection:Ljava/net/HttpURLConnection;

    const/16 v1, 0xfa0

    invoke-direct {p0, v1}, Lcom/kstudio/bootstrap/ChronoRequestDeadline;->remainingMillis(I)I

    move-result v1

    invoke-virtual {v0, v1}, Ljava/net/HttpURLConnection;->setConnectTimeout(I)V

    .line 58
    iget-object v0, p0, Lcom/kstudio/bootstrap/ChronoRequestDeadline;->connection:Ljava/net/HttpURLConnection;

    const/16 v1, 0x1770

    invoke-direct {p0, v1}, Lcom/kstudio/bootstrap/ChronoRequestDeadline;->remainingMillis(I)I

    move-result v1

    invoke-virtual {v0, v1}, Ljava/net/HttpURLConnection;->setReadTimeout(I)V

    .line 59
    return-void
.end method

.method readBounded(Ljava/io/InputStream;I)[B
    .locals 4
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    .line 69
    new-instance v0, Ljava/io/ByteArrayOutputStream;

    invoke-direct {v0}, Ljava/io/ByteArrayOutputStream;-><init>()V

    .line 70
    const/16 v1, 0x400

    new-array v1, v1, [B

    .line 72
    :goto_0
    iget-object v2, p0, Lcom/kstudio/bootstrap/ChronoRequestDeadline;->connection:Ljava/net/HttpURLConnection;

    const/16 v3, 0x1770

    invoke-direct {p0, v3}, Lcom/kstudio/bootstrap/ChronoRequestDeadline;->remainingMillis(I)I

    move-result v3

    invoke-virtual {v2, v3}, Ljava/net/HttpURLConnection;->setReadTimeout(I)V

    .line 73
    invoke-virtual {p1, v1}, Ljava/io/InputStream;->read([B)I

    move-result v2

    .line 74
    invoke-virtual {p0}, Lcom/kstudio/bootstrap/ChronoRequestDeadline;->check()V

    .line 75
    const/4 v3, -0x1

    if-ne v2, v3, :cond_0

    invoke-virtual {v0}, Ljava/io/ByteArrayOutputStream;->toByteArray()[B

    move-result-object p1

    return-object p1

    .line 76
    :cond_0
    invoke-virtual {v0}, Ljava/io/ByteArrayOutputStream;->size()I

    move-result v3

    sub-int v3, p2, v3

    if-gt v2, v3, :cond_1

    .line 77
    const/4 v3, 0x0

    invoke-virtual {v0, v1, v3, v2}, Ljava/io/ByteArrayOutputStream;->write([BII)V

    .line 78
    goto :goto_0

    .line 76
    :cond_1
    new-instance p1, Ljava/io/IOException;

    const-string p2, "CHRONO response too large"

    invoke-direct {p1, p2}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw p1
.end method
