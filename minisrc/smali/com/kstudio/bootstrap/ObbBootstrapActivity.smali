.class public final Lcom/kstudio/bootstrap/ObbBootstrapActivity;
.super Landroid/app/Activity;
.source "ObbBootstrapActivity.java"


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lcom/kstudio/bootstrap/ObbBootstrapActivity$StorageFailure;,
        Lcom/kstudio/bootstrap/ObbBootstrapActivity$ProgressUpdates;
    }
.end annotation


# static fields
.field public static final ASSET_PATH:Ljava/lang/String; = "kstudio/main.2019113979.com.dts.freefireth.obb"

.field private static final BACKGROUND:I

.field private static final COPY_LOCK:Ljava/lang/Object;

.field private static final FOREGROUND:I

.field public static final OBB_LENGTH:J = 0x276f4691L

.field public static final OBB_SHA256:Ljava/lang/String; = "5b3d3c76a5d4fdab4a48d404e07f5cf5716bca0e4f9880adcd4081ff86dbbe06"

.field private static final ORANGE:I

.field private static final SECONDARY:I

.field private static final STORAGE_REQUEST:I = 0x1c97

.field private static final TAG:Ljava/lang/String; = "KStudioObb"

.field private static final WRITE_STORAGE:Ljava/lang/String; = "android.permission.WRITE_EXTERNAL_STORAGE"


# instance fields
.field private actions:Landroid/widget/LinearLayout;

.field private description:Landroid/widget/TextView;

.field private volatile destroyed:Z

.field private volatile generation:I

.field private heading:Landroid/widget/TextView;

.field private launchingGame:Z

.field private message:Landroid/widget/TextView;

.field private percentage:Landroid/widget/TextView;

.field private permissionRequested:Z

.field private progress:Landroid/widget/ProgressBar;

.field private transferDetails:Landroid/widget/TextView;

.field private volatile worker:Ljava/lang/Thread;


# direct methods
.method static constructor <clinit>()V
    .locals 3

    .line 44
    new-instance v0, Ljava/lang/Object;

    invoke-direct {v0}, Ljava/lang/Object;-><init>()V

    sput-object v0, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->COPY_LOCK:Ljava/lang/Object;

    .line 45
    const/16 v0, 0xe

    const/16 v1, 0x14

    const/16 v2, 0xb

    invoke-static {v2, v0, v1}, Landroid/graphics/Color;->rgb(III)I

    move-result v0

    sput v0, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->BACKGROUND:I

    .line 46
    const/16 v0, 0xf6

    const/16 v1, 0xfa

    const/16 v2, 0xf4

    invoke-static {v2, v0, v1}, Landroid/graphics/Color;->rgb(III)I

    move-result v0

    sput v0, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->FOREGROUND:I

    .line 47
    const/16 v0, 0xa4

    const/16 v1, 0xaf

    const/16 v2, 0x9d

    invoke-static {v2, v0, v1}, Landroid/graphics/Color;->rgb(III)I

    move-result v0

    sput v0, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->SECONDARY:I

    .line 48
    const/16 v0, 0x5a

    const/16 v1, 0x1a

    const/16 v2, 0xf0

    invoke-static {v2, v0, v1}, Landroid/graphics/Color;->rgb(III)I

    move-result v0

    sput v0, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->ORANGE:I

    return-void
.end method

.method public constructor <init>()V
    .locals 0

    .line 37
    invoke-direct {p0}, Landroid/app/Activity;-><init>()V

    return-void
.end method

.method static synthetic access$000()Ljava/lang/Object;
    .locals 1

    .line 37
    sget-object v0, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->COPY_LOCK:Ljava/lang/Object;

    return-object v0
.end method

.method static synthetic access$100(Lcom/kstudio/bootstrap/ObbBootstrapActivity;I)V
    .locals 0
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 37
    invoke-direct {p0, p1}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->prepareArchive(I)V

    return-void
.end method

.method static synthetic access$1000(Lcom/kstudio/bootstrap/ObbBootstrapActivity;)Landroid/widget/ProgressBar;
    .locals 0

    .line 37
    iget-object p0, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->progress:Landroid/widget/ProgressBar;

    return-object p0
.end method

.method static synthetic access$1200(J)J
    .locals 0

    .line 37
    invoke-static {p0, p1}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->megabytes(J)J

    move-result-wide p0

    return-wide p0
.end method

.method static synthetic access$1300(Lcom/kstudio/bootstrap/ObbBootstrapActivity;)V
    .locals 0

    .line 37
    invoke-direct {p0}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->startPreparation()V

    return-void
.end method

.method static synthetic access$200()V
    .locals 0
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/InterruptedIOException;
        }
    .end annotation

    .line 37
    invoke-static {}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->checkCancelled()V

    return-void
.end method

.method static synthetic access$300(Lcom/kstudio/bootstrap/ObbBootstrapActivity;I)V
    .locals 0

    .line 37
    invoke-direct {p0, p1}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->publishConfigProgress(I)V

    return-void
.end method

.method static synthetic access$400(Lcom/kstudio/bootstrap/ObbBootstrapActivity;I)Z
    .locals 0

    .line 37
    invoke-direct {p0, p1}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->current(I)Z

    move-result p0

    return p0
.end method

.method static synthetic access$500(Lcom/kstudio/bootstrap/ObbBootstrapActivity;)V
    .locals 0

    .line 37
    invoke-direct {p0}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->launchGame()V

    return-void
.end method

.method static synthetic access$600(Lcom/kstudio/bootstrap/ObbBootstrapActivity;Ljava/lang/Exception;)V
    .locals 0

    .line 37
    invoke-direct {p0, p1}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->showFailure(Ljava/lang/Exception;)V

    return-void
.end method

.method static synthetic access$700(Lcom/kstudio/bootstrap/ObbBootstrapActivity;)Landroid/widget/TextView;
    .locals 0

    .line 37
    iget-object p0, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->message:Landroid/widget/TextView;

    return-object p0
.end method

.method static synthetic access$800(Lcom/kstudio/bootstrap/ObbBootstrapActivity;)Landroid/widget/TextView;
    .locals 0

    .line 37
    iget-object p0, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->percentage:Landroid/widget/TextView;

    return-object p0
.end method

.method static synthetic access$900(Lcom/kstudio/bootstrap/ObbBootstrapActivity;)Landroid/widget/TextView;
    .locals 0

    .line 37
    iget-object p0, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->transferDetails:Landroid/widget/TextView;

    return-object p0
.end method

.method private actionButton(Ljava/lang/String;Z)Landroid/widget/Button;
    .locals 3

    .line 198
    new-instance v0, Landroid/widget/Button;

    invoke-direct {v0, p0}, Landroid/widget/Button;-><init>(Landroid/content/Context;)V

    .line 199
    invoke-virtual {v0, p1}, Landroid/widget/Button;->setText(Ljava/lang/CharSequence;)V

    .line 200
    const/4 p1, 0x0

    invoke-virtual {v0, p1}, Landroid/widget/Button;->setAllCaps(Z)V

    .line 201
    const/high16 v1, 0x41600000    # 14.0f

    invoke-virtual {v0, v1}, Landroid/widget/Button;->setTextSize(F)V

    .line 202
    const-string v1, "sans-serif-medium"

    invoke-static {v1, p1}, Landroid/graphics/Typeface;->create(Ljava/lang/String;I)Landroid/graphics/Typeface;

    move-result-object v1

    invoke-virtual {v0, v1}, Landroid/widget/Button;->setTypeface(Landroid/graphics/Typeface;)V

    .line 203
    if-eqz p2, :cond_0

    sget v1, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->BACKGROUND:I

    goto :goto_0

    :cond_0
    sget v1, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->FOREGROUND:I

    :goto_0
    invoke-virtual {v0, v1}, Landroid/widget/Button;->setTextColor(I)V

    .line 204
    if-eqz p2, :cond_1

    sget p2, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->ORANGE:I

    goto :goto_1

    :cond_1
    const/16 p2, 0x26

    const/16 v1, 0x2e

    const/16 v2, 0x21

    invoke-static {v2, p2, v1}, Landroid/graphics/Color;->rgb(III)I

    move-result p2

    :goto_1
    const/4 v1, 0x6

    invoke-direct {p0, p2, v1}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->solid(II)Landroid/graphics/drawable/GradientDrawable;

    move-result-object p2

    invoke-virtual {v0, p2}, Landroid/widget/Button;->setBackground(Landroid/graphics/drawable/Drawable;)V

    .line 205
    const/16 p2, 0x18

    invoke-direct {p0, p2}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->dp(I)I

    move-result v1

    invoke-direct {p0, p2}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->dp(I)I

    move-result p2

    invoke-virtual {v0, v1, p1, p2, p1}, Landroid/widget/Button;->setPadding(IIII)V

    .line 206
    const/16 p2, 0x30

    invoke-direct {p0, p2}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->dp(I)I

    move-result v1

    invoke-virtual {v0, v1}, Landroid/widget/Button;->setMinHeight(I)V

    .line 207
    invoke-direct {p0, p2}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->dp(I)I

    move-result p2

    invoke-virtual {v0, p2}, Landroid/widget/Button;->setMinimumHeight(I)V

    .line 208
    invoke-virtual {v0, p1}, Landroid/widget/Button;->setMinWidth(I)V

    .line 209
    invoke-virtual {v0, p1}, Landroid/widget/Button;->setMinimumWidth(I)V

    .line 210
    return-object v0
.end method

.method private cancelWorker()V
    .locals 2

    .line 287
    iget v0, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->generation:I

    add-int/lit8 v0, v0, 0x1

    iput v0, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->generation:I

    .line 288
    iget-object v0, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->worker:Ljava/lang/Thread;

    .line 289
    const/4 v1, 0x0

    iput-object v1, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->worker:Ljava/lang/Thread;

    .line 290
    if-eqz v0, :cond_0

    invoke-virtual {v0}, Ljava/lang/Thread;->interrupt()V

    .line 291
    :cond_0
    return-void
.end method

.method private static checkCancelled()V
    .locals 2
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/InterruptedIOException;
        }
    .end annotation

    .line 530
    invoke-static {}, Ljava/lang/Thread;->currentThread()Ljava/lang/Thread;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/Thread;->isInterrupted()Z

    move-result v0

    if-nez v0, :cond_0

    .line 531
    return-void

    .line 530
    :cond_0
    new-instance v0, Ljava/io/InterruptedIOException;

    const-string v1, "Setup was cancelled."

    invoke-direct {v0, v1}, Ljava/io/InterruptedIOException;-><init>(Ljava/lang/String;)V

    throw v0
.end method

.method private createView()V
    .locals 15

    .line 83
    invoke-virtual {p0}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->getWindow()Landroid/view/Window;

    move-result-object v0

    sget v1, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->BACKGROUND:I

    const/4 v2, 0x0

    invoke-direct {p0, v1, v2}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->solid(II)Landroid/graphics/drawable/GradientDrawable;

    move-result-object v1

    invoke-virtual {v0, v1}, Landroid/view/Window;->setBackgroundDrawable(Landroid/graphics/drawable/Drawable;)V

    .line 84
    nop

    .line 85
    invoke-virtual {p0}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->getWindow()Landroid/view/Window;

    move-result-object v0

    sget v1, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->BACKGROUND:I

    invoke-virtual {v0, v1}, Landroid/view/Window;->setStatusBarColor(I)V

    .line 86
    invoke-virtual {p0}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->getWindow()Landroid/view/Window;

    move-result-object v0

    sget v1, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->BACKGROUND:I

    invoke-virtual {v0, v1}, Landroid/view/Window;->setNavigationBarColor(I)V

    .line 88
    new-instance v0, Landroid/widget/ScrollView;

    invoke-direct {v0, p0}, Landroid/widget/ScrollView;-><init>(Landroid/content/Context;)V

    .line 89
    sget v1, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->BACKGROUND:I

    invoke-virtual {v0, v1}, Landroid/widget/ScrollView;->setBackgroundColor(I)V

    .line 90
    const/4 v1, 0x1

    invoke-virtual {v0, v1}, Landroid/widget/ScrollView;->setFillViewport(Z)V

    .line 91
    invoke-virtual {v0, v2}, Landroid/widget/ScrollView;->setVerticalScrollBarEnabled(Z)V

    .line 92
    const/4 v3, 0x2

    invoke-virtual {v0, v3}, Landroid/widget/ScrollView;->setOverScrollMode(I)V

    .line 93
    new-instance v4, Landroid/widget/FrameLayout;

    invoke-direct {v4, p0}, Landroid/widget/FrameLayout;-><init>(Landroid/content/Context;)V

    .line 94
    const/16 v5, 0x18

    invoke-direct {p0, v5}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->dp(I)I

    move-result v6

    invoke-direct {p0, v5}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->dp(I)I

    move-result v7

    invoke-direct {p0, v5}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->dp(I)I

    move-result v8

    invoke-direct {p0, v5}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->dp(I)I

    move-result v5

    invoke-virtual {v4, v6, v7, v8, v5}, Landroid/widget/FrameLayout;->setPadding(IIII)V

    .line 95
    new-instance v5, Landroid/widget/FrameLayout$LayoutParams;

    const/4 v6, -0x1

    invoke-direct {v5, v6, v6}, Landroid/widget/FrameLayout$LayoutParams;-><init>(II)V

    invoke-virtual {v0, v4, v5}, Landroid/widget/ScrollView;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 97
    new-instance v5, Landroid/widget/LinearLayout;

    invoke-direct {v5, p0}, Landroid/widget/LinearLayout;-><init>(Landroid/content/Context;)V

    .line 98
    invoke-virtual {v5, v1}, Landroid/widget/LinearLayout;->setOrientation(I)V

    .line 99
    const/16 v7, 0x1cc

    invoke-direct {p0, v7}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->dp(I)I

    move-result v7

    invoke-virtual {p0}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->getResources()Landroid/content/res/Resources;

    move-result-object v8

    invoke-virtual {v8}, Landroid/content/res/Resources;->getDisplayMetrics()Landroid/util/DisplayMetrics;

    move-result-object v8

    iget v8, v8, Landroid/util/DisplayMetrics;->widthPixels:I

    const/16 v9, 0x30

    invoke-direct {p0, v9}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->dp(I)I

    move-result v10

    sub-int/2addr v8, v10

    invoke-static {v7, v8}, Ljava/lang/Math;->min(II)I

    move-result v7

    .line 100
    new-instance v8, Landroid/widget/FrameLayout$LayoutParams;

    const/16 v10, 0x11

    const/4 v11, -0x2

    invoke-direct {v8, v7, v11, v10}, Landroid/widget/FrameLayout$LayoutParams;-><init>(III)V

    .line 101
    invoke-virtual {v4, v5, v8}, Landroid/widget/FrameLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 103
    new-instance v4, Landroid/widget/LinearLayout;

    invoke-direct {v4, p0}, Landroid/widget/LinearLayout;-><init>(Landroid/content/Context;)V

    .line 104
    const/16 v7, 0x10

    invoke-virtual {v4, v7}, Landroid/widget/LinearLayout;->setGravity(I)V

    .line 105
    new-instance v7, Landroid/widget/ImageView;

    invoke-direct {v7, p0}, Landroid/widget/ImageView;-><init>(Landroid/content/Context;)V

    .line 106
    invoke-direct {p0}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->preparationIcon()Landroid/graphics/drawable/Drawable;

    move-result-object v8

    invoke-virtual {v7, v8}, Landroid/widget/ImageView;->setImageDrawable(Landroid/graphics/drawable/Drawable;)V

    .line 107
    const/4 v8, 0x0

    invoke-virtual {v7, v8}, Landroid/widget/ImageView;->setContentDescription(Ljava/lang/CharSequence;)V

    .line 108
    invoke-virtual {v7, v3}, Landroid/widget/ImageView;->setImportantForAccessibility(I)V

    .line 109
    sget-object v10, Landroid/widget/ImageView$ScaleType;->FIT_CENTER:Landroid/widget/ImageView$ScaleType;

    invoke-virtual {v7, v10}, Landroid/widget/ImageView;->setScaleType(Landroid/widget/ImageView$ScaleType;)V

    .line 111
    new-instance v10, Landroid/widget/LinearLayout$LayoutParams;

    const/16 v12, 0x46

    invoke-direct {p0, v12}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->dp(I)I

    move-result v13

    invoke-direct {p0, v12}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->dp(I)I

    move-result v12

    invoke-direct {v10, v13, v12}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    invoke-virtual {v4, v7, v10}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 112
    const-string v7, "CHRONO"

    sget v10, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->FOREGROUND:I

    const/16 v12, 0x1a

    invoke-direct {p0, v7, v12, v10}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->label(Ljava/lang/String;II)Landroid/widget/TextView;

    move-result-object v7

    .line 113
    const-string v10, "sans-serif-medium"

    invoke-static {v10, v2}, Landroid/graphics/Typeface;->create(Ljava/lang/String;I)Landroid/graphics/Typeface;

    move-result-object v13

    invoke-virtual {v7, v13}, Landroid/widget/TextView;->setTypeface(Landroid/graphics/Typeface;)V

    .line 114
    const v13, 0x3df5c28f    # 0.12f

    invoke-virtual {v7, v13}, Landroid/widget/TextView;->setLetterSpacing(F)V

    .line 115
    new-instance v13, Landroid/widget/LinearLayout$LayoutParams;

    invoke-direct {v13, v11, v11}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    .line 116
    const/4 v14, 0x6

    invoke-direct {p0, v14}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->dp(I)I

    move-result v14

    iput v14, v13, Landroid/widget/LinearLayout$LayoutParams;->leftMargin:I

    .line 117
    invoke-virtual {v4, v7, v13}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 118
    new-instance v7, Landroid/widget/LinearLayout$LayoutParams;

    invoke-direct {v7, v6, v11}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    invoke-virtual {v5, v4, v7}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 120
    const/16 v4, 0x1c

    sget v7, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->FOREGROUND:I

    const-string v13, "Preparing your game"

    invoke-direct {p0, v13, v4, v7}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->label(Ljava/lang/String;II)Landroid/widget/TextView;

    move-result-object v4

    iput-object v4, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->heading:Landroid/widget/TextView;

    .line 121
    iget-object v4, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->heading:Landroid/widget/TextView;

    invoke-static {v10, v2}, Landroid/graphics/Typeface;->create(Ljava/lang/String;I)Landroid/graphics/Typeface;

    move-result-object v7

    invoke-virtual {v4, v7}, Landroid/widget/TextView;->setTypeface(Landroid/graphics/Typeface;)V

    .line 122
    new-instance v4, Landroid/widget/LinearLayout$LayoutParams;

    invoke-direct {v4, v6, v11}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    .line 123
    invoke-direct {p0, v12}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->dp(I)I

    move-result v7

    iput v7, v4, Landroid/widget/LinearLayout$LayoutParams;->topMargin:I

    .line 124
    iget-object v7, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->heading:Landroid/widget/TextView;

    invoke-virtual {v5, v7, v4}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 126
    const/16 v4, 0xf

    sget v7, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->SECONDARY:I

    const-string v10, "Keep CHRONO open while your game files are prepared."

    invoke-direct {p0, v10, v4, v7}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->label(Ljava/lang/String;II)Landroid/widget/TextView;

    move-result-object v4

    iput-object v4, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->description:Landroid/widget/TextView;

    .line 127
    iget-object v4, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->description:Landroid/widget/TextView;

    const/4 v7, 0x3

    invoke-direct {p0, v7}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->dp(I)I

    move-result v10

    int-to-float v10, v10

    const/high16 v12, 0x3f800000    # 1.0f

    invoke-virtual {v4, v10, v12}, Landroid/widget/TextView;->setLineSpacing(FF)V

    .line 128
    new-instance v4, Landroid/widget/LinearLayout$LayoutParams;

    invoke-direct {v4, v6, v11}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    .line 129
    const/16 v10, 0x9

    invoke-direct {p0, v10}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->dp(I)I

    move-result v10

    iput v10, v4, Landroid/widget/LinearLayout$LayoutParams;->topMargin:I

    .line 130
    iget-object v10, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->description:Landroid/widget/TextView;

    invoke-virtual {v5, v10, v4}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 132
    new-instance v4, Landroid/widget/LinearLayout;

    invoke-direct {v4, p0}, Landroid/widget/LinearLayout;-><init>(Landroid/content/Context;)V

    .line 133
    invoke-virtual {v4, v9}, Landroid/widget/LinearLayout;->setGravity(I)V

    .line 134
    new-instance v9, Landroid/widget/LinearLayout$LayoutParams;

    invoke-direct {v9, v6, v11}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    .line 135
    const/16 v10, 0x22

    invoke-direct {p0, v10}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->dp(I)I

    move-result v10

    iput v10, v9, Landroid/widget/LinearLayout$LayoutParams;->topMargin:I

    .line 136
    invoke-virtual {v5, v4, v9}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 137
    const-string v9, "Checking files"

    sget v10, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->FOREGROUND:I

    const/16 v13, 0xd

    invoke-direct {p0, v9, v13, v10}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->label(Ljava/lang/String;II)Landroid/widget/TextView;

    move-result-object v9

    iput-object v9, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->message:Landroid/widget/TextView;

    .line 138
    iget-object v9, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->message:Landroid/widget/TextView;

    invoke-direct {p0, v7}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->dp(I)I

    move-result v10

    int-to-float v10, v10

    invoke-virtual {v9, v10, v12}, Landroid/widget/TextView;->setLineSpacing(FF)V

    .line 139
    iget-object v9, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->message:Landroid/widget/TextView;

    invoke-virtual {v9, v1}, Landroid/widget/TextView;->setAccessibilityLiveRegion(I)V

    .line 140
    iget-object v9, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->message:Landroid/widget/TextView;

    new-instance v10, Landroid/widget/LinearLayout$LayoutParams;

    invoke-direct {v10, v2, v11, v12}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    invoke-virtual {v4, v9, v10}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 141
    const-string v9, "0%"

    sget v10, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->FOREGROUND:I

    invoke-direct {p0, v9, v13, v10}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->label(Ljava/lang/String;II)Landroid/widget/TextView;

    move-result-object v9

    iput-object v9, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->percentage:Landroid/widget/TextView;

    .line 142
    iget-object v9, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->percentage:Landroid/widget/TextView;

    const/4 v10, 0x5

    invoke-virtual {v9, v10}, Landroid/widget/TextView;->setGravity(I)V

    .line 143
    iget-object v9, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->percentage:Landroid/widget/TextView;

    const/16 v10, 0x32

    invoke-direct {p0, v10}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->dp(I)I

    move-result v10

    invoke-virtual {v9, v10}, Landroid/widget/TextView;->setMinWidth(I)V

    .line 144
    iget-object v9, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->percentage:Landroid/widget/TextView;

    new-instance v10, Landroid/widget/LinearLayout$LayoutParams;

    invoke-direct {v10, v11, v11}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    invoke-virtual {v4, v9, v10}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 146
    new-instance v4, Landroid/widget/ProgressBar;

    const v9, 0x1010078

    invoke-direct {v4, p0, v8, v9}, Landroid/widget/ProgressBar;-><init>(Landroid/content/Context;Landroid/util/AttributeSet;I)V

    iput-object v4, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->progress:Landroid/widget/ProgressBar;

    .line 147
    iget-object v4, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->progress:Landroid/widget/ProgressBar;

    const/16 v8, 0x3e8

    invoke-virtual {v4, v8}, Landroid/widget/ProgressBar;->setMax(I)V

    .line 148
    iget-object v4, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->progress:Landroid/widget/ProgressBar;

    invoke-virtual {v4, v2}, Landroid/widget/ProgressBar;->setIndeterminate(Z)V

    .line 149
    new-instance v4, Landroid/graphics/drawable/LayerDrawable;

    new-array v8, v3, [Landroid/graphics/drawable/Drawable;

    .line 150
    const/16 v9, 0x2c

    const/16 v10, 0x31

    const/16 v12, 0x39

    invoke-static {v9, v10, v12}, Landroid/graphics/Color;->rgb(III)I

    move-result v9

    invoke-direct {p0, v9, v3}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->solid(II)Landroid/graphics/drawable/GradientDrawable;

    move-result-object v9

    aput-object v9, v8, v2

    new-instance v9, Landroid/graphics/drawable/ClipDrawable;

    sget v10, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->ORANGE:I

    .line 151
    invoke-direct {p0, v10, v3}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->solid(II)Landroid/graphics/drawable/GradientDrawable;

    move-result-object v10

    invoke-direct {v9, v10, v7, v1}, Landroid/graphics/drawable/ClipDrawable;-><init>(Landroid/graphics/drawable/Drawable;II)V

    aput-object v9, v8, v1

    invoke-direct {v4, v8}, Landroid/graphics/drawable/LayerDrawable;-><init>([Landroid/graphics/drawable/Drawable;)V

    .line 153
    const/high16 v8, 0x1020000

    invoke-virtual {v4, v2, v8}, Landroid/graphics/drawable/LayerDrawable;->setId(II)V

    .line 154
    const v8, 0x102000d

    invoke-virtual {v4, v1, v8}, Landroid/graphics/drawable/LayerDrawable;->setId(II)V

    .line 155
    iget-object v1, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->progress:Landroid/widget/ProgressBar;

    invoke-virtual {v1, v4}, Landroid/widget/ProgressBar;->setProgressDrawable(Landroid/graphics/drawable/Drawable;)V

    .line 156
    iget-object v1, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->progress:Landroid/widget/ProgressBar;

    invoke-virtual {v1, v2, v2, v2, v2}, Landroid/widget/ProgressBar;->setPadding(IIII)V

    .line 157
    iget-object v1, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->progress:Landroid/widget/ProgressBar;

    invoke-virtual {v1, v3}, Landroid/widget/ProgressBar;->setImportantForAccessibility(I)V

    .line 158
    new-instance v1, Landroid/widget/LinearLayout$LayoutParams;

    invoke-direct {p0, v7}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->dp(I)I

    move-result v2

    invoke-direct {v1, v6, v2}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    .line 159
    invoke-direct {p0, v13}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->dp(I)I

    move-result v2

    iput v2, v1, Landroid/widget/LinearLayout$LayoutParams;->topMargin:I

    .line 160
    iget-object v2, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->progress:Landroid/widget/ProgressBar;

    invoke-virtual {v5, v2, v1}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 162
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "0 / "

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    const-wide/32 v2, 0x276f4691

    invoke-static {v2, v3}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->megabytes(J)J

    move-result-wide v2

    invoke-virtual {v1, v2, v3}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v2, " MB"

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    sget v2, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->SECONDARY:I

    const/16 v3, 0xc

    invoke-direct {p0, v1, v3, v2}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->label(Ljava/lang/String;II)Landroid/widget/TextView;

    move-result-object v1

    iput-object v1, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->transferDetails:Landroid/widget/TextView;

    .line 163
    new-instance v1, Landroid/widget/LinearLayout$LayoutParams;

    invoke-direct {v1, v6, v11}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    .line 164
    invoke-direct {p0, v3}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->dp(I)I

    move-result v2

    iput v2, v1, Landroid/widget/LinearLayout$LayoutParams;->topMargin:I

    .line 165
    iget-object v2, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->transferDetails:Landroid/widget/TextView;

    invoke-virtual {v5, v2, v1}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 167
    new-instance v1, Landroid/widget/LinearLayout;

    invoke-direct {v1, p0}, Landroid/widget/LinearLayout;-><init>(Landroid/content/Context;)V

    iput-object v1, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->actions:Landroid/widget/LinearLayout;

    .line 168
    iget-object v1, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->actions:Landroid/widget/LinearLayout;

    invoke-virtual {v1, v7}, Landroid/widget/LinearLayout;->setGravity(I)V

    .line 169
    iget-object v1, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->actions:Landroid/widget/LinearLayout;

    const/16 v2, 0x8

    invoke-virtual {v1, v2}, Landroid/widget/LinearLayout;->setVisibility(I)V

    .line 170
    new-instance v1, Landroid/widget/LinearLayout$LayoutParams;

    invoke-direct {v1, v6, v11}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    .line 171
    const/16 v2, 0x16

    invoke-direct {p0, v2}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->dp(I)I

    move-result v2

    iput v2, v1, Landroid/widget/LinearLayout$LayoutParams;->topMargin:I

    .line 172
    iget-object v2, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->actions:Landroid/widget/LinearLayout;

    invoke-virtual {v5, v2, v1}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 173
    invoke-virtual {p0, v0}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->setContentView(Landroid/view/View;)V

    .line 174
    return-void
.end method

.method private current(I)Z
    .locals 1

    .line 294
    iget v0, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->generation:I

    if-ne p1, v0, :cond_0

    iget-boolean p1, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->destroyed:Z

    if-nez p1, :cond_0

    invoke-virtual {p0}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->isFinishing()Z

    move-result p1

    if-nez p1, :cond_0

    iget-boolean p1, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->launchingGame:Z

    if-nez p1, :cond_0

    const/4 p1, 0x1

    goto :goto_0

    :cond_0
    const/4 p1, 0x0

    :goto_0
    return p1
.end method

.method private dp(I)I
    .locals 1

    .line 214
    int-to-float p1, p1

    invoke-virtual {p0}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->getResources()Landroid/content/res/Resources;

    move-result-object v0

    invoke-virtual {v0}, Landroid/content/res/Resources;->getDisplayMetrics()Landroid/util/DisplayMetrics;

    move-result-object v0

    iget v0, v0, Landroid/util/DisplayMetrics;->density:F

    mul-float p1, p1, v0

    const/high16 v0, 0x3f000000    # 0.5f

    add-float/2addr p1, v0

    float-to-int p1, p1

    return p1
.end method

.method private hashFile(Ljava/io/File;Lcom/kstudio/bootstrap/ObbBootstrapActivity$ProgressUpdates;)Ljava/lang/String;
    .locals 7
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 415
    const-string v0, "SHA-256"

    invoke-static {v0}, Ljava/security/MessageDigest;->getInstance(Ljava/lang/String;)Ljava/security/MessageDigest;

    move-result-object v0

    .line 416
    const/high16 v1, 0x100000

    new-array v1, v1, [B

    .line 417
    new-instance v2, Ljava/io/FileInputStream;

    invoke-direct {v2, p1}, Ljava/io/FileInputStream;-><init>(Ljava/io/File;)V

    .line 418
    const-wide/16 v3, 0x0

    .line 421
    :goto_0
    :try_start_0
    invoke-virtual {v2, v1}, Ljava/io/FileInputStream;->read([B)I

    move-result p1

    const/4 v5, -0x1

    if-eq p1, v5, :cond_0

    .line 422
    invoke-static {}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->checkCancelled()V

    .line 423
    int-to-long v5, p1

    add-long/2addr v3, v5

    .line 424
    const/4 v5, 0x0

    invoke-virtual {v0, v1, v5, p1}, Ljava/security/MessageDigest;->update([BII)V

    .line 425
    const-string p1, "Checking files"

    invoke-virtual {p2, p1, v3, v4, v5}, Lcom/kstudio/bootstrap/ObbBootstrapActivity$ProgressUpdates;->publish(Ljava/lang/String;JZ)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    goto :goto_0

    .line 427
    :cond_0
    invoke-virtual {v2}, Ljava/io/FileInputStream;->close()V

    .line 428
    const-wide/32 p1, 0x276f4691

    cmp-long v1, v3, p1

    if-nez v1, :cond_1

    invoke-virtual {v0}, Ljava/security/MessageDigest;->digest()[B

    move-result-object p1

    invoke-static {p1}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->hex([B)Ljava/lang/String;

    move-result-object p1

    goto :goto_1

    :cond_1
    const-string p1, ""

    :goto_1
    return-object p1

    .line 427
    :catchall_0
    move-exception p1

    invoke-virtual {v2}, Ljava/io/FileInputStream;->close()V

    throw p1
.end method

.method private static hex([B)Ljava/lang/String;
    .locals 5

    .line 534
    const-string v0, "0123456789abcdef"

    invoke-virtual {v0}, Ljava/lang/String;->toCharArray()[C

    move-result-object v0

    .line 535
    array-length v1, p0

    mul-int/lit8 v1, v1, 0x2

    new-array v1, v1, [C

    .line 536
    const/4 v2, 0x0

    :goto_0
    array-length v3, p0

    if-ge v2, v3, :cond_0

    .line 537
    mul-int/lit8 v3, v2, 0x2

    aget-byte v4, p0, v2

    ushr-int/lit8 v4, v4, 0x4

    and-int/lit8 v4, v4, 0xf

    aget-char v4, v0, v4

    aput-char v4, v1, v3

    .line 538
    add-int/lit8 v3, v3, 0x1

    aget-byte v4, p0, v2

    and-int/lit8 v4, v4, 0xf

    aget-char v4, v0, v4

    aput-char v4, v1, v3

    .line 536
    add-int/lit8 v2, v2, 0x1

    goto :goto_0

    .line 540
    :cond_0
    new-instance p0, Ljava/lang/String;

    invoke-direct {p0, v1}, Ljava/lang/String;-><init>([C)V

    return-object p0
.end method

.method private label(Ljava/lang/String;II)Landroid/widget/TextView;
    .locals 1

    .line 177
    new-instance v0, Landroid/widget/TextView;

    invoke-direct {v0, p0}, Landroid/widget/TextView;-><init>(Landroid/content/Context;)V

    .line 178
    invoke-virtual {v0, p1}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    .line 179
    int-to-float p1, p2

    invoke-virtual {v0, p1}, Landroid/widget/TextView;->setTextSize(F)V

    .line 180
    invoke-virtual {v0, p3}, Landroid/widget/TextView;->setTextColor(I)V

    .line 181
    const-string p1, "tnum"

    invoke-virtual {v0, p1}, Landroid/widget/TextView;->setFontFeatureSettings(Ljava/lang/String;)V

    .line 182
    const/4 p1, 0x0

    invoke-virtual {v0, p1}, Landroid/widget/TextView;->setIncludeFontPadding(Z)V

    .line 183
    return-object v0
.end method

.method private launchGame()V
    .locals 5

    .line 509
    const-string v0, "KStudioObb"

    new-instance v1, Landroid/content/Intent;

    invoke-virtual {p0}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->getIntent()Landroid/content/Intent;

    move-result-object v2

    invoke-direct {v1, v2}, Landroid/content/Intent;-><init>(Landroid/content/Intent;)V

    .line 510
    new-instance v2, Landroid/content/ComponentName;

    invoke-virtual {p0}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->getPackageName()Ljava/lang/String;

    move-result-object v3

    const-string v4, "com.dts.freefireth.FFMainActivity"

    invoke-direct {v2, v3, v4}, Landroid/content/ComponentName;-><init>(Ljava/lang/String;Ljava/lang/String;)V

    invoke-virtual {v1, v2}, Landroid/content/Intent;->setComponent(Landroid/content/ComponentName;)Landroid/content/Intent;

    .line 512
    invoke-virtual {v1}, Landroid/content/Intent;->getFlags()I

    move-result v2

    const v3, -0x10008001

    and-int/2addr v2, v3

    invoke-virtual {v1, v2}, Landroid/content/Intent;->setFlags(I)Landroid/content/Intent;

    .line 514
    const/4 v2, 0x1

    :try_start_0
    iput-boolean v2, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->launchingGame:Z

    .line 515
    const-string v2, "launching original game"

    invoke-static {v0, v2}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 516
    invoke-static {p0}, Lcom/kstudio/bootstrap/ChronoLogin;->initialize(Landroid/app/Activity;)V

    const-string v2, "kipas"

    invoke-static {v2}, Ljava/lang/System;->loadLibrary(Ljava/lang/String;)V

    invoke-virtual {p0, v1}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->startActivity(Landroid/content/Intent;)V

    .line 517
    invoke-virtual {p0}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->finish()V
    :try_end_0
    .catch Ljava/lang/RuntimeException; {:try_start_0 .. :try_end_0} :catch_1
    .catch Ljava/lang/LinkageError; {:try_start_0 .. :try_end_0} :catch_0

    .line 522
    goto :goto_1

    .line 518
    :catch_0
    move-exception v1

    goto :goto_0

    :catch_1
    move-exception v1

    .line 519
    :goto_0
    const/4 v2, 0x0

    iput-boolean v2, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->launchingGame:Z

    .line 520
    const-string v2, "Game activity unavailable"

    invoke-static {v0, v2, v1}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    .line 521
    new-instance v0, Ljava/io/IOException;

    const-string v2, "The game could not be opened. Reinstall the complete app."

    invoke-direct {v0, v2, v1}, Ljava/io/IOException;-><init>(Ljava/lang/String;Ljava/lang/Throwable;)V

    invoke-direct {p0, v0}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->showFailure(Ljava/lang/Exception;)V

    .line 523
    :goto_1
    return-void
.end method

.method private static megabytes(J)J
    .locals 2

    .line 194
    const-wide/32 v0, 0x80000

    add-long/2addr p0, v0

    const-wide/32 v0, 0x100000

    div-long/2addr p0, v0

    return-wide p0
.end method

.method private preparationIcon()Landroid/graphics/drawable/Drawable;
    .locals 7

    .line 218
    const-string v0, "Could not close preparation icon stream"

    const-string v1, "KStudioObb"

    .line 219
    nop

    .line 221
    const/4 v2, 0x0

    :try_start_0
    invoke-virtual {p0}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->getAssets()Landroid/content/res/AssetManager;

    move-result-object v3

    const-string v4, "kstudio/game_icon.png"

    invoke-virtual {v3, v4}, Landroid/content/res/AssetManager;->open(Ljava/lang/String;)Ljava/io/InputStream;

    move-result-object v3
    :try_end_0
    .catch Ljava/io/IOException; {:try_start_0 .. :try_end_0} :catch_2
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 222
    :try_start_1
    const-string v4, "game_icon"

    invoke-static {v3, v4}, Landroid/graphics/drawable/Drawable;->createFromStream(Ljava/io/InputStream;Ljava/lang/String;)Landroid/graphics/drawable/Drawable;

    move-result-object v2
    :try_end_1
    .catch Ljava/io/IOException; {:try_start_1 .. :try_end_1} :catch_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_1

    .line 226
    if-eqz v3, :cond_0

    .line 227
    :try_start_2
    invoke-virtual {v3}, Ljava/io/InputStream;->close()V
    :try_end_2
    .catch Ljava/io/IOException; {:try_start_2 .. :try_end_2} :catch_0

    .line 228
    :goto_0
    goto :goto_2

    :catch_0
    move-exception v3

    invoke-static {v1, v0, v3}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    goto :goto_2

    .line 223
    :catch_1
    move-exception v4

    goto :goto_1

    .line 226
    :catchall_0
    move-exception v3

    move-object v6, v3

    move-object v3, v2

    move-object v2, v6

    goto :goto_4

    .line 223
    :catch_2
    move-exception v4

    move-object v3, v2

    .line 224
    :goto_1
    :try_start_3
    const-string v5, "Preparation icon asset unavailable; using application icon"

    invoke-static {v1, v5, v4}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_1

    .line 226
    if-eqz v3, :cond_0

    .line 227
    :try_start_4
    invoke-virtual {v3}, Ljava/io/InputStream;->close()V
    :try_end_4
    .catch Ljava/io/IOException; {:try_start_4 .. :try_end_4} :catch_0

    goto :goto_0

    .line 231
    :cond_0
    :goto_2
    if-eqz v2, :cond_1

    goto :goto_3

    :cond_1
    invoke-virtual {p0}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->getApplicationInfo()Landroid/content/pm/ApplicationInfo;

    move-result-object v0

    invoke-virtual {p0}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->getPackageManager()Landroid/content/pm/PackageManager;

    move-result-object v1

    invoke-virtual {v0, v1}, Landroid/content/pm/ApplicationInfo;->loadIcon(Landroid/content/pm/PackageManager;)Landroid/graphics/drawable/Drawable;

    move-result-object v2

    :goto_3
    return-object v2

    .line 226
    :catchall_1
    move-exception v2

    :goto_4
    if-eqz v3, :cond_2

    .line 227
    :try_start_5
    invoke-virtual {v3}, Ljava/io/InputStream;->close()V
    :try_end_5
    .catch Ljava/io/IOException; {:try_start_5 .. :try_end_5} :catch_3

    .line 228
    goto :goto_5

    :catch_3
    move-exception v3

    invoke-static {v1, v0, v3}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    .line 230
    :cond_2
    :goto_5
    throw v2
.end method

.method private prepareArchive(I)V
    .locals 20
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 310
    move-object/from16 v1, p0

    invoke-static {}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->checkCancelled()V

    .line 311
    const-string v0, "checking existing OBB"

    const-string v2, "KStudioObb"

    invoke-static {v2, v0}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 313
    nop

    .line 317
    invoke-virtual {v1}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->getObbDir()Ljava/io/File;

    move-result-object v0

    .line 318
    if-eqz v0, :cond_b

    invoke-virtual {v0}, Ljava/io/File;->isDirectory()Z

    move-result v3

    if-nez v3, :cond_0

    invoke-virtual {v0}, Ljava/io/File;->mkdirs()Z

    move-result v3

    if-eqz v3, :cond_b

    .line 324
    :cond_0
    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    const-string v4, "main."

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v1}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->getPackageManager()Landroid/content/pm/PackageManager;

    move-result-object v4

    invoke-virtual {v1}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->getPackageName()Ljava/lang/String;

    move-result-object v5

    const/4 v6, 0x0

    invoke-virtual {v4, v5, v6}, Landroid/content/pm/PackageManager;->getPackageInfo(Ljava/lang/String;I)Landroid/content/pm/PackageInfo;

    move-result-object v4

    iget v4, v4, Landroid/content/pm/PackageInfo;->versionCode:I

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v3

    const-string v4, "."

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    .line 325
    invoke-virtual {v1}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->getPackageName()Ljava/lang/String;

    move-result-object v4

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    const-string v4, ".obb"

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    .line 326
    new-instance v4, Ljava/io/File;

    invoke-direct {v4, v0, v3}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    .line 327
    new-instance v5, Lcom/kstudio/bootstrap/ObbBootstrapActivity$ProgressUpdates;

    move/from16 v7, p1

    invoke-direct {v5, v1, v7}, Lcom/kstudio/bootstrap/ObbBootstrapActivity$ProgressUpdates;-><init>(Lcom/kstudio/bootstrap/ObbBootstrapActivity;I)V

    .line 328
    invoke-virtual {v4}, Ljava/io/File;->isFile()Z

    move-result v7

    const-string v8, "Ready to play"

    const-string v9, "5b3d3c76a5d4fdab4a48d404e07f5cf5716bca0e4f9880adcd4081ff86dbbe06"

    const-wide/16 v10, 0x0

    const-wide/32 v12, 0x276f4691

    const/4 v14, 0x1

    if-eqz v7, :cond_2

    invoke-virtual {v4}, Ljava/io/File;->length()J

    move-result-wide v15

    cmp-long v7, v15, v12

    if-nez v7, :cond_2

    .line 329
    const-string v7, "Checking files"

    invoke-virtual {v5, v7, v10, v11, v14}, Lcom/kstudio/bootstrap/ObbBootstrapActivity$ProgressUpdates;->publish(Ljava/lang/String;JZ)V

    .line 331
    :try_start_0
    invoke-direct {v1, v4, v5}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->hashFile(Ljava/io/File;Lcom/kstudio/bootstrap/ObbBootstrapActivity$ProgressUpdates;)Ljava/lang/String;

    move-result-object v7

    invoke-virtual {v9, v7}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v7

    if-eqz v7, :cond_1

    .line 332
    const-string v0, "existing OBB verified"

    invoke-static {v2, v0}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 333
    invoke-virtual {v5, v8, v12, v13, v14}, Lcom/kstudio/bootstrap/ObbBootstrapActivity$ProgressUpdates;->publish(Ljava/lang/String;JZ)V
    :try_end_0
    .catch Ljava/io/InterruptedIOException; {:try_start_0 .. :try_end_0} :catch_1
    .catch Ljava/io/IOException; {:try_start_0 .. :try_end_0} :catch_0

    .line 334
    return-void

    .line 340
    :cond_1
    goto :goto_0

    .line 338
    :catch_0
    move-exception v0

    .line 339
    new-instance v2, Lcom/kstudio/bootstrap/ObbBootstrapActivity$StorageFailure;

    const-string v3, "Your game files could not be read. Check storage access and try again."

    invoke-direct {v2, v3, v0}, Lcom/kstudio/bootstrap/ObbBootstrapActivity$StorageFailure;-><init>(Ljava/lang/String;Ljava/lang/Throwable;)V

    throw v2

    .line 336
    :catch_1
    move-exception v0

    .line 337
    throw v0

    .line 342
    :cond_2
    :goto_0
    invoke-static {}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->checkCancelled()V

    .line 343
    invoke-virtual {v0}, Ljava/io/File;->listFiles()[Ljava/io/File;

    move-result-object v7

    .line 344
    const-string v15, ".tmp"

    move-wide/from16 v16, v12

    const-string v12, ".kstudio-"

    if-eqz v7, :cond_4

    array-length v13, v7

    :goto_1
    if-ge v6, v13, :cond_4

    aget-object v18, v7, v6

    .line 345
    invoke-virtual/range {v18 .. v18}, Ljava/io/File;->getName()Ljava/lang/String;

    move-result-object v10

    .line 346
    invoke-virtual/range {v18 .. v18}, Ljava/io/File;->isFile()Z

    move-result v11

    if-eqz v11, :cond_3

    new-instance v11, Ljava/lang/StringBuilder;

    invoke-direct {v11}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v11, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v11

    invoke-virtual {v11, v12}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v11

    invoke-virtual {v11}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v11

    invoke-virtual {v10, v11}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v11

    if-eqz v11, :cond_3

    invoke-virtual {v10, v15}, Ljava/lang/String;->endsWith(Ljava/lang/String;)Z

    move-result v10

    if-eqz v10, :cond_3

    .line 347
    invoke-virtual/range {v18 .. v18}, Ljava/io/File;->delete()Z

    move-result v10

    if-nez v10, :cond_3

    const-string v10, "Could not remove an interrupted temporary archive"

    invoke-static {v2, v10}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I

    .line 344
    :cond_3
    add-int/lit8 v6, v6, 0x1

    const-wide/16 v10, 0x0

    goto :goto_1

    .line 351
    :cond_4
    :try_start_1
    new-instance v6, Landroid/os/StatFs;

    invoke-virtual {v0}, Ljava/io/File;->getAbsolutePath()Ljava/lang/String;

    move-result-object v7

    invoke-direct {v6, v7}, Landroid/os/StatFs;-><init>(Ljava/lang/String;)V
    :try_end_1
    .catch Ljava/lang/IllegalArgumentException; {:try_start_1 .. :try_end_1} :catch_5

    .line 354
    nop

    .line 355
    invoke-virtual {v6}, Landroid/os/StatFs;->getAvailableBytes()J

    move-result-wide v6

    .line 357
    const-wide/32 v10, 0x280f4691

    cmp-long v13, v6, v10

    if-ltz v13, :cond_a

    .line 361
    const-string v6, "installing embedded OBB"

    invoke-static {v2, v6}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 362
    const-string v6, "Installing game files"

    const-wide/16 v10, 0x0

    invoke-virtual {v5, v6, v10, v11, v14}, Lcom/kstudio/bootstrap/ObbBootstrapActivity$ProgressUpdates;->publish(Ljava/lang/String;JZ)V

    .line 364
    :try_start_2
    new-instance v7, Ljava/lang/StringBuilder;

    invoke-direct {v7}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v7, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3, v12}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    invoke-static {v3, v15, v0}, Ljava/io/File;->createTempFile(Ljava/lang/String;Ljava/lang/String;Ljava/io/File;)Ljava/io/File;

    move-result-object v3
    :try_end_2
    .catch Ljava/io/IOException; {:try_start_2 .. :try_end_2} :catch_4

    .line 367
    nop

    .line 368
    nop

    .line 370
    :try_start_3
    const-string v0, "SHA-256"

    invoke-static {v0}, Ljava/security/MessageDigest;->getInstance(Ljava/lang/String;)Ljava/security/MessageDigest;

    move-result-object v0

    .line 371
    const/high16 v7, 0x100000

    new-array v7, v7, [B
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_7

    .line 372
    nop

    .line 374
    :try_start_4
    invoke-virtual {v1}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->getAssets()Landroid/content/res/AssetManager;

    move-result-object v12

    const-string v13, "kstudio/main.2019113979.com.dts.freefireth.obb"

    const/4 v15, 0x2

    invoke-virtual {v12, v13, v15}, Landroid/content/res/AssetManager;->open(Ljava/lang/String;I)Ljava/io/InputStream;

    move-result-object v12
    :try_end_4
    .catch Ljava/io/IOException; {:try_start_4 .. :try_end_4} :catch_3
    .catchall {:try_start_4 .. :try_end_4} :catchall_7

    .line 377
    nop

    .line 380
    :try_start_5
    new-instance v13, Ljava/io/FileOutputStream;

    invoke-direct {v13, v3}, Ljava/io/FileOutputStream;-><init>(Ljava/io/File;)V
    :try_end_5
    .catch Ljava/io/IOException; {:try_start_5 .. :try_end_5} :catch_2
    .catchall {:try_start_5 .. :try_end_5} :catchall_4

    .line 383
    nop

    .line 386
    :goto_2
    :try_start_6
    invoke-virtual {v12, v7}, Ljava/io/InputStream;->read([B)I

    move-result v15

    const/4 v14, -0x1

    if-eq v15, v14, :cond_6

    .line 387
    invoke-static {}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->checkCancelled()V
    :try_end_6
    .catchall {:try_start_6 .. :try_end_6} :catchall_3

    .line 388
    move-wide/from16 v18, v10

    int-to-long v10, v15

    add-long v10, v18, v10

    .line 389
    cmp-long v14, v10, v16

    if-gtz v14, :cond_5

    .line 390
    const/4 v14, 0x0

    :try_start_7
    invoke-virtual {v13, v7, v14, v15}, Ljava/io/FileOutputStream;->write([BII)V

    .line 391
    invoke-virtual {v0, v7, v14, v15}, Ljava/security/MessageDigest;->update([BII)V

    .line 392
    invoke-virtual {v5, v6, v10, v11, v14}, Lcom/kstudio/bootstrap/ObbBootstrapActivity$ProgressUpdates;->publish(Ljava/lang/String;JZ)V

    const/4 v14, 0x1

    goto :goto_2

    .line 389
    :cond_5
    const/4 v14, 0x0

    invoke-static {}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->verificationFailure()Ljava/io/IOException;

    move-result-object v0

    throw v0

    .line 394
    :cond_6
    move-wide/from16 v18, v10

    const/4 v14, 0x0

    invoke-virtual {v13}, Ljava/io/FileOutputStream;->flush()V

    .line 395
    invoke-virtual {v13}, Ljava/io/FileOutputStream;->getFD()Ljava/io/FileDescriptor;

    move-result-object v6

    invoke-virtual {v6}, Ljava/io/FileDescriptor;->sync()V
    :try_end_7
    .catchall {:try_start_7 .. :try_end_7} :catchall_2

    .line 396
    :try_start_8
    invoke-virtual {v13}, Ljava/io/FileOutputStream;->close()V
    :try_end_8
    .catchall {:try_start_8 .. :try_end_8} :catchall_5

    .line 397
    :try_start_9
    invoke-virtual {v12}, Ljava/io/InputStream;->close()V

    .line 398
    cmp-long v6, v18, v16

    if-nez v6, :cond_8

    invoke-virtual {v0}, Ljava/security/MessageDigest;->digest()[B

    move-result-object v0

    invoke-static {v0}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->hex([B)Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v9, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_8

    .line 399
    invoke-static {}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->checkCancelled()V

    .line 401
    invoke-virtual {v3, v4}, Ljava/io/File;->renameTo(Ljava/io/File;)Z

    move-result v0
    :try_end_9
    .catchall {:try_start_9 .. :try_end_9} :catchall_6

    if-eqz v0, :cond_7

    .line 404
    nop

    .line 405
    :try_start_a
    const-string v0, "embedded OBB verified and installed"

    invoke-static {v2, v0}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_a
    .catchall {:try_start_a .. :try_end_a} :catchall_1

    .line 406
    move-wide/from16 v6, v16

    const/4 v4, 0x1

    :try_start_b
    invoke-virtual {v5, v8, v6, v7, v4}, Lcom/kstudio/bootstrap/ObbBootstrapActivity$ProgressUpdates;->publish(Ljava/lang/String;JZ)V
    :try_end_b
    .catchall {:try_start_b .. :try_end_b} :catchall_0

    .line 408
    nop

    .line 412
    return-void

    .line 408
    :catchall_0
    move-exception v0

    goto :goto_3

    :catchall_1
    move-exception v0

    const/4 v4, 0x1

    :goto_3
    const/4 v6, 0x1

    goto :goto_7

    .line 402
    :cond_7
    :try_start_c
    new-instance v0, Lcom/kstudio/bootstrap/ObbBootstrapActivity$StorageFailure;

    const-string v4, "Your game files could not be saved. Check your storage and try again."

    invoke-direct {v0, v4}, Lcom/kstudio/bootstrap/ObbBootstrapActivity$StorageFailure;-><init>(Ljava/lang/String;)V

    throw v0

    .line 398
    :cond_8
    invoke-static {}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->verificationFailure()Ljava/io/IOException;

    move-result-object v0

    throw v0
    :try_end_c
    .catchall {:try_start_c .. :try_end_c} :catchall_6

    .line 396
    :catchall_2
    move-exception v0

    goto :goto_4

    :catchall_3
    move-exception v0

    const/4 v14, 0x0

    :goto_4
    :try_start_d
    invoke-virtual {v13}, Ljava/io/FileOutputStream;->close()V

    throw v0

    .line 397
    :catchall_4
    move-exception v0

    const/4 v14, 0x0

    goto :goto_5

    .line 381
    :catch_2
    move-exception v0

    const/4 v14, 0x0

    .line 382
    new-instance v4, Lcom/kstudio/bootstrap/ObbBootstrapActivity$StorageFailure;

    const-string v5, "Your game files could not be written. Check storage access and try again."

    invoke-direct {v4, v5, v0}, Lcom/kstudio/bootstrap/ObbBootstrapActivity$StorageFailure;-><init>(Ljava/lang/String;Ljava/lang/Throwable;)V

    throw v4
    :try_end_d
    .catchall {:try_start_d .. :try_end_d} :catchall_5

    .line 397
    :catchall_5
    move-exception v0

    :goto_5
    :try_start_e
    invoke-virtual {v12}, Ljava/io/InputStream;->close()V

    throw v0

    .line 375
    :catch_3
    move-exception v0

    const/4 v14, 0x0

    .line 376
    new-instance v4, Ljava/io/IOException;

    const-string v5, "The game files are missing from this installation. Reinstall the complete app."

    invoke-direct {v4, v5, v0}, Ljava/io/IOException;-><init>(Ljava/lang/String;Ljava/lang/Throwable;)V

    throw v4
    :try_end_e
    .catchall {:try_start_e .. :try_end_e} :catchall_6

    .line 408
    :catchall_6
    move-exception v0

    goto :goto_6

    :catchall_7
    move-exception v0

    const/4 v14, 0x0

    :goto_6
    const/4 v6, 0x0

    :goto_7
    if-nez v6, :cond_9

    invoke-virtual {v3}, Ljava/io/File;->exists()Z

    move-result v4

    if-eqz v4, :cond_9

    invoke-virtual {v3}, Ljava/io/File;->delete()Z

    move-result v3

    if-nez v3, :cond_9

    .line 409
    const-string v3, "Could not remove incomplete temporary data"

    invoke-static {v2, v3}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I

    .line 411
    :cond_9
    throw v0

    .line 365
    :catch_4
    move-exception v0

    .line 366
    new-instance v2, Lcom/kstudio/bootstrap/ObbBootstrapActivity$StorageFailure;

    const-string v3, "Your game files could not be saved. Check storage access and try again."

    invoke-direct {v2, v3, v0}, Lcom/kstudio/bootstrap/ObbBootstrapActivity$StorageFailure;-><init>(Ljava/lang/String;Ljava/lang/Throwable;)V

    throw v2

    .line 358
    :cond_a
    new-instance v0, Ljava/io/IOException;

    const-string v2, "There is not enough space. Free up at least 700 MB and try again."

    invoke-direct {v0, v2}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw v0

    .line 352
    :catch_5
    move-exception v0

    .line 353
    new-instance v2, Lcom/kstudio/bootstrap/ObbBootstrapActivity$StorageFailure;

    const-string v3, "Your device storage is not ready. Check your storage and try again."

    invoke-direct {v2, v3, v0}, Lcom/kstudio/bootstrap/ObbBootstrapActivity$StorageFailure;-><init>(Ljava/lang/String;Ljava/lang/Throwable;)V

    throw v2

    .line 319
    :cond_b
    new-instance v0, Lcom/kstudio/bootstrap/ObbBootstrapActivity$StorageFailure;

    const-string v2, "Your device storage is unavailable. Check your storage and try again."

    invoke-direct {v0, v2}, Lcom/kstudio/bootstrap/ObbBootstrapActivity$StorageFailure;-><init>(Ljava/lang/String;)V

    throw v0
.end method

.method private publishConfigProgress(I)V
    .locals 1

    .line 298
    new-instance v0, Lcom/kstudio/bootstrap/ObbBootstrapActivity$2;

    invoke-direct {v0, p0, p1}, Lcom/kstudio/bootstrap/ObbBootstrapActivity$2;-><init>(Lcom/kstudio/bootstrap/ObbBootstrapActivity;I)V

    invoke-virtual {p0, v0}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->runOnUiThread(Ljava/lang/Runnable;)V

    .line 307
    return-void
.end method

.method private requestOptionalStoragePermission()Z
    .locals 5

    .line 482
    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I

    const/16 v1, 0x17

    const/4 v2, 0x0

    if-lt v0, v1, :cond_2

    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I

    const/16 v1, 0x1d

    if-gt v0, v1, :cond_2

    iget-boolean v0, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->permissionRequested:Z

    if-eqz v0, :cond_0

    goto :goto_0

    .line 483
    :cond_0
    const-string v0, "android.permission.WRITE_EXTERNAL_STORAGE"

    invoke-virtual {p0, v0}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->checkSelfPermission(Ljava/lang/String;)I

    move-result v1

    if-nez v1, :cond_1

    return v2

    .line 484
    :cond_1
    const/4 v1, 0x1

    iput-boolean v1, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->permissionRequested:Z

    .line 485
    iget-object v3, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->progress:Landroid/widget/ProgressBar;

    const/16 v4, 0x8

    invoke-virtual {v3, v4}, Landroid/widget/ProgressBar;->setVisibility(I)V

    .line 486
    iget-object v3, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->percentage:Landroid/widget/TextView;

    invoke-virtual {v3, v4}, Landroid/widget/TextView;->setVisibility(I)V

    .line 487
    iget-object v3, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->transferDetails:Landroid/widget/TextView;

    invoke-virtual {v3, v4}, Landroid/widget/TextView;->setVisibility(I)V

    .line 488
    iget-object v3, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->heading:Landroid/widget/TextView;

    const-string v4, "Allow storage access"

    invoke-virtual {v3, v4}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    .line 489
    iget-object v3, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->description:Landroid/widget/TextView;

    const-string v4, "Your game files need a place on this device."

    invoke-virtual {v3, v4}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    .line 490
    iget-object v3, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->message:Landroid/widget/TextView;

    const-string v4, "Allow storage access to finish setting up your game."

    invoke-virtual {v3, v4}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    .line 491
    :try_start_0
    filled-new-array {v0}, [Ljava/lang/String;

    move-result-object v0

    const/16 v3, 0x1c97

    invoke-virtual {p0, v0, v3}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->requestPermissions([Ljava/lang/String;I)V
    :try_end_0
    .catch Ljava/lang/RuntimeException; {:try_start_0 .. :try_end_0} :catch_0

    .line 492
    nop

    .line 493
    return v1

    .line 492
    :catch_0
    move-exception v0

    const-string v1, "KStudioObb"

    const-string v3, "Storage permission request unavailable"

    invoke-static {v1, v3, v0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    return v2

    .line 482
    :cond_2
    :goto_0
    return v2
.end method

.method private showFailure(Ljava/lang/Exception;)V
    .locals 6

    .line 455
    instance-of v0, p1, Lcom/kstudio/bootstrap/ObbBootstrapActivity$StorageFailure;

    if-eqz v0, :cond_0

    invoke-direct {p0}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->requestOptionalStoragePermission()Z

    move-result v0

    if-eqz v0, :cond_0

    return-void

    .line 456
    :cond_0
    iget-object v0, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->progress:Landroid/widget/ProgressBar;

    const/16 v1, 0x8

    invoke-virtual {v0, v1}, Landroid/widget/ProgressBar;->setVisibility(I)V

    .line 457
    iget-object v0, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->percentage:Landroid/widget/TextView;

    invoke-virtual {v0, v1}, Landroid/widget/TextView;->setVisibility(I)V

    .line 458
    iget-object v0, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->transferDetails:Landroid/widget/TextView;

    invoke-virtual {v0, v1}, Landroid/widget/TextView;->setVisibility(I)V

    .line 459
    iget-object v0, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->heading:Landroid/widget/TextView;

    const-string v1, "Setup needs attention"

    invoke-virtual {v0, v1}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    .line 460
    iget-object v0, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->description:Landroid/widget/TextView;

    const-string v1, "Resolve the issue below to continue."

    invoke-virtual {v0, v1}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    .line 461
    iget-object v0, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->message:Landroid/widget/TextView;

    const/high16 v1, 0x41600000    # 14.0f

    invoke-virtual {v0, v1}, Landroid/widget/TextView;->setTextSize(F)V

    .line 462
    iget-object v0, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->message:Landroid/widget/TextView;

    instance-of v1, p1, Ljava/io/IOException;

    if-eqz v1, :cond_1

    invoke-virtual {p1}, Ljava/lang/Exception;->getMessage()Ljava/lang/String;

    move-result-object p1

    goto :goto_0

    .line 463
    :cond_1
    const-string p1, "Your game could not be prepared. Check your storage and try again."

    .line 462
    :goto_0
    invoke-virtual {v0, p1}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    .line 464
    iget-object p1, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->actions:Landroid/widget/LinearLayout;

    invoke-virtual {p1}, Landroid/widget/LinearLayout;->removeAllViews()V

    .line 465
    iget-object p1, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->actions:Landroid/widget/LinearLayout;

    const/4 v0, 0x0

    invoke-virtual {p1, v0}, Landroid/widget/LinearLayout;->setVisibility(I)V

    .line 466
    const-string p1, "Try again"

    const/4 v1, 0x1

    invoke-direct {p0, p1, v1}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->actionButton(Ljava/lang/String;Z)Landroid/widget/Button;

    move-result-object p1

    .line 467
    new-instance v1, Lcom/kstudio/bootstrap/ObbBootstrapActivity$3;

    invoke-direct {v1, p0}, Lcom/kstudio/bootstrap/ObbBootstrapActivity$3;-><init>(Lcom/kstudio/bootstrap/ObbBootstrapActivity;)V

    invoke-virtual {p1, v1}, Landroid/widget/Button;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    .line 470
    iget-object v1, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->actions:Landroid/widget/LinearLayout;

    new-instance v2, Landroid/widget/LinearLayout$LayoutParams;

    const/16 v3, 0x30

    invoke-direct {p0, v3}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->dp(I)I

    move-result v4

    const/4 v5, -0x2

    invoke-direct {v2, v5, v4}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    invoke-virtual {v1, p1, v2}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 471
    const-string p1, "Close"

    invoke-direct {p0, p1, v0}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->actionButton(Ljava/lang/String;Z)Landroid/widget/Button;

    move-result-object p1

    .line 472
    new-instance v0, Lcom/kstudio/bootstrap/ObbBootstrapActivity$4;

    invoke-direct {v0, p0}, Lcom/kstudio/bootstrap/ObbBootstrapActivity$4;-><init>(Lcom/kstudio/bootstrap/ObbBootstrapActivity;)V

    invoke-virtual {p1, v0}, Landroid/widget/Button;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    .line 475
    new-instance v0, Landroid/widget/LinearLayout$LayoutParams;

    invoke-direct {p0, v3}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->dp(I)I

    move-result v1

    invoke-direct {v0, v5, v1}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    .line 476
    const/16 v1, 0xc

    invoke-direct {p0, v1}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->dp(I)I

    move-result v1

    iput v1, v0, Landroid/widget/LinearLayout$LayoutParams;->leftMargin:I

    .line 477
    iget-object v1, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->actions:Landroid/widget/LinearLayout;

    invoke-virtual {v1, p1, v0}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 478
    return-void
.end method

.method private solid(II)Landroid/graphics/drawable/GradientDrawable;
    .locals 1

    .line 187
    new-instance v0, Landroid/graphics/drawable/GradientDrawable;

    invoke-direct {v0}, Landroid/graphics/drawable/GradientDrawable;-><init>()V

    .line 188
    invoke-virtual {v0, p1}, Landroid/graphics/drawable/GradientDrawable;->setColor(I)V

    .line 189
    invoke-direct {p0, p2}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->dp(I)I

    move-result p1

    int-to-float p1, p1

    invoke-virtual {v0, p1}, Landroid/graphics/drawable/GradientDrawable;->setCornerRadius(F)V

    .line 190
    return-object v0
.end method

.method private startPreparation()V
    .locals 5

    .line 235
    invoke-direct {p0}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->cancelWorker()V

    .line 236
    iget v0, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->generation:I

    .line 237
    iget-boolean v1, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->destroyed:Z

    if-nez v1, :cond_1

    invoke-virtual {p0}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->isFinishing()Z

    move-result v1

    if-nez v1, :cond_1

    iget-boolean v1, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->launchingGame:Z

    if-eqz v1, :cond_0

    goto/16 :goto_0

    .line 238
    :cond_0
    iget-object v1, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->actions:Landroid/widget/LinearLayout;

    invoke-virtual {v1}, Landroid/widget/LinearLayout;->removeAllViews()V

    .line 239
    iget-object v1, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->actions:Landroid/widget/LinearLayout;

    const/16 v2, 0x8

    invoke-virtual {v1, v2}, Landroid/widget/LinearLayout;->setVisibility(I)V

    .line 240
    iget-object v1, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->heading:Landroid/widget/TextView;

    const-string v2, "Preparing your game"

    invoke-virtual {v1, v2}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    .line 241
    iget-object v1, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->description:Landroid/widget/TextView;

    const-string v2, "Keep CHRONO open while your game files are prepared."

    invoke-virtual {v1, v2}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    .line 242
    iget-object v1, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->message:Landroid/widget/TextView;

    const/high16 v2, 0x41500000    # 13.0f

    invoke-virtual {v1, v2}, Landroid/widget/TextView;->setTextSize(F)V

    .line 243
    iget-object v1, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->progress:Landroid/widget/ProgressBar;

    const/4 v2, 0x0

    invoke-virtual {v1, v2}, Landroid/widget/ProgressBar;->setVisibility(I)V

    .line 244
    iget-object v1, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->percentage:Landroid/widget/TextView;

    invoke-virtual {v1, v2}, Landroid/widget/TextView;->setVisibility(I)V

    .line 245
    iget-object v1, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->transferDetails:Landroid/widget/TextView;

    invoke-virtual {v1, v2}, Landroid/widget/TextView;->setVisibility(I)V

    .line 246
    iget-object v1, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->progress:Landroid/widget/ProgressBar;

    invoke-virtual {v1, v2}, Landroid/widget/ProgressBar;->setIndeterminate(Z)V

    .line 247
    iget-object v1, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->progress:Landroid/widget/ProgressBar;

    invoke-virtual {v1, v2}, Landroid/widget/ProgressBar;->setProgress(I)V

    .line 248
    iget-object v1, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->percentage:Landroid/widget/TextView;

    const-string v2, "0%"

    invoke-virtual {v1, v2}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    .line 249
    iget-object v1, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->transferDetails:Landroid/widget/TextView;

    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v3, "0 / "

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    const-wide/32 v3, 0x276f4691

    invoke-static {v3, v4}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->megabytes(J)J

    move-result-wide v3

    invoke-virtual {v2, v3, v4}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v2

    const-string v3, " MB"

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v1, v2}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    .line 250
    iget-object v1, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->message:Landroid/widget/TextView;

    const-string v2, "Checking files"

    invoke-virtual {v1, v2}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    .line 251
    invoke-virtual {p0}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->getWindow()Landroid/view/Window;

    move-result-object v1

    const/16 v2, 0x80

    invoke-virtual {v1, v2}, Landroid/view/Window;->addFlags(I)V

    .line 253
    new-instance v1, Ljava/lang/Thread;

    new-instance v2, Lcom/kstudio/bootstrap/ObbBootstrapActivity$1;

    invoke-direct {v2, p0, v0}, Lcom/kstudio/bootstrap/ObbBootstrapActivity$1;-><init>(Lcom/kstudio/bootstrap/ObbBootstrapActivity;I)V

    const-string v0, "KStudioObbPrepare"

    invoke-direct {v1, v2, v0}, Ljava/lang/Thread;-><init>(Ljava/lang/Runnable;Ljava/lang/String;)V

    .line 282
    iput-object v1, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->worker:Ljava/lang/Thread;

    .line 283
    invoke-virtual {v1}, Ljava/lang/Thread;->start()V

    .line 284
    return-void

    .line 237
    :cond_1
    :goto_0
    return-void
.end method

.method private static verificationFailure()Ljava/io/IOException;
    .locals 2

    .line 526
    new-instance v0, Ljava/io/IOException;

    const-string v1, "The game files could not be verified. Reinstall the complete app."

    invoke-direct {v0, v1}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    return-object v0
.end method


# virtual methods
.method protected onCreate(Landroid/os/Bundle;)V
    .locals 2

    .line 64
    const/4 v0, 0x1

    invoke-virtual {p0, v0}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->requestWindowFeature(I)Z

    .line 65
    invoke-super {p0, p1}, Landroid/app/Activity;->onCreate(Landroid/os/Bundle;)V

    .line 66
    if-eqz p1, :cond_0

    const-string v0, "storageAsked"

    const/4 v1, 0x0

    invoke-virtual {p1, v0, v1}, Landroid/os/Bundle;->getBoolean(Ljava/lang/String;Z)Z

    move-result p1

    iput-boolean p1, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->permissionRequested:Z

    .line 67
    :cond_0
    invoke-direct {p0}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->createView()V

    .line 68
    invoke-direct {p0}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->startPreparation()V

    .line 69
    return-void
.end method

.method protected onDestroy()V
    .locals 1

    .line 77
    const/4 v0, 0x1

    iput-boolean v0, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->destroyed:Z

    .line 78
    invoke-direct {p0}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->cancelWorker()V

    .line 79
    invoke-super {p0}, Landroid/app/Activity;->onDestroy()V

    .line 80
    return-void
.end method

.method public onRequestPermissionsResult(I[Ljava/lang/String;[I)V
    .locals 2

    .line 497
    const/16 v0, 0x1c97

    if-eq p1, v0, :cond_1

    .line 498
    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I

    const/16 v1, 0x17

    if-lt v0, v1, :cond_0

    invoke-super {p0, p1, p2, p3}, Landroid/app/Activity;->onRequestPermissionsResult(I[Ljava/lang/String;[I)V

    .line 499
    :cond_0
    return-void

    .line 501
    :cond_1
    array-length p1, p3

    if-lez p1, :cond_2

    const/4 p1, 0x0

    aget p1, p3, p1

    if-nez p1, :cond_2

    .line 502
    invoke-direct {p0}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->startPreparation()V

    goto :goto_0

    .line 504
    :cond_2
    new-instance p1, Ljava/io/IOException;

    const-string p2, "Storage access is turned off. Enable it in your app settings and try again."

    invoke-direct {p1, p2}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    invoke-direct {p0, p1}, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->showFailure(Ljava/lang/Exception;)V

    .line 506
    :goto_0
    return-void
.end method

.method protected onSaveInstanceState(Landroid/os/Bundle;)V
    .locals 2

    .line 72
    const-string v0, "storageAsked"

    iget-boolean v1, p0, Lcom/kstudio/bootstrap/ObbBootstrapActivity;->permissionRequested:Z

    invoke-virtual {p1, v0, v1}, Landroid/os/Bundle;->putBoolean(Ljava/lang/String;Z)V

    .line 73
    invoke-super {p0, p1}, Landroid/app/Activity;->onSaveInstanceState(Landroid/os/Bundle;)V

    .line 74
    return-void
.end method
