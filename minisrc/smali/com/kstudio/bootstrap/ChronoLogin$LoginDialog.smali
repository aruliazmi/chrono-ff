.class final Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;
.super Ljava/lang/Object;
.source "ChronoLogin.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/kstudio/bootstrap/ChronoLogin;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x1a
    name = "LoginDialog"
.end annotation

.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog$RendererClient;,
        Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog$LocalClient;
    }
.end annotation


# instance fields
.field final dialog:Landroid/app/Dialog;

.field disposed:Z

.field final errorBar:Landroid/widget/LinearLayout;

.field final errorText:Landroid/widget/TextView;

.field final initialUrl:Ljava/lang/String;

.field final layout:Landroid/widget/LinearLayout;

.field final origin:Lcom/kstudio/bootstrap/ChronoLogin$Origin;

.field final owner:Landroid/app/Activity;

.field pageFailed:Z

.field final previousOrientation:I

.field final progress:Landroid/widget/ProgressBar;

.field web:Landroid/webkit/WebView;


# direct methods
.method constructor <init>(Landroid/app/Activity;Ljava/lang/String;Lcom/kstudio/bootstrap/ChronoLogin$Origin;)V
    .locals 17

    .line 414
    move-object/from16 v0, p0

    move-object/from16 v1, p1

    invoke-direct {v0}, Ljava/lang/Object;-><init>()V

    .line 415
    iput-object v1, v0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->owner:Landroid/app/Activity;

    .line 416
    move-object/from16 v2, p2

    iput-object v2, v0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->initialUrl:Ljava/lang/String;

    .line 417
    move-object/from16 v2, p3

    iput-object v2, v0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->origin:Lcom/kstudio/bootstrap/ChronoLogin$Origin;

    .line 418
    invoke-virtual {v1}, Landroid/app/Activity;->getRequestedOrientation()I

    move-result v2

    iput v2, v0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->previousOrientation:I

    .line 419
    new-instance v2, Landroid/app/Dialog;

    const v3, 0x1030009

    invoke-direct {v2, v1, v3}, Landroid/app/Dialog;-><init>(Landroid/content/Context;I)V

    iput-object v2, v0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->dialog:Landroid/app/Dialog;

    .line 420
    iget-object v2, v0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->dialog:Landroid/app/Dialog;

    const/4 v3, 0x1

    invoke-virtual {v2, v3}, Landroid/app/Dialog;->requestWindowFeature(I)Z

    .line 421
    iget-object v2, v0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->dialog:Landroid/app/Dialog;

    invoke-virtual {v2, v3}, Landroid/app/Dialog;->setCancelable(Z)V

    .line 422
    iget-object v2, v0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->dialog:Landroid/app/Dialog;

    const/4 v4, 0x0

    invoke-virtual {v2, v4}, Landroid/app/Dialog;->setCanceledOnTouchOutside(Z)V

    .line 423
    new-instance v2, Landroid/widget/LinearLayout;

    invoke-direct {v2, v1}, Landroid/widget/LinearLayout;-><init>(Landroid/content/Context;)V

    iput-object v2, v0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->layout:Landroid/widget/LinearLayout;

    .line 424
    iget-object v2, v0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->layout:Landroid/widget/LinearLayout;

    invoke-virtual {v2, v3}, Landroid/widget/LinearLayout;->setOrientation(I)V

    .line 425
    iget-object v2, v0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->layout:Landroid/widget/LinearLayout;

    const/16 v5, 0xb

    const/16 v6, 0xe

    const/16 v7, 0x14

    invoke-static {v5, v6, v7}, Landroid/graphics/Color;->rgb(III)I

    move-result v8

    invoke-virtual {v2, v8}, Landroid/widget/LinearLayout;->setBackgroundColor(I)V

    .line 426
    new-instance v2, Landroid/widget/LinearLayout;

    invoke-direct {v2, v1}, Landroid/widget/LinearLayout;-><init>(Landroid/content/Context;)V

    .line 427
    const/16 v8, 0x10

    invoke-virtual {v2, v8}, Landroid/widget/LinearLayout;->setGravity(I)V

    .line 428
    const/16 v8, 0x18

    invoke-virtual {v0, v8}, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->dp(I)I

    move-result v9

    const/16 v10, 0xc

    invoke-virtual {v0, v10}, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->dp(I)I

    move-result v10

    invoke-virtual {v2, v9, v4, v10, v4}, Landroid/widget/LinearLayout;->setPadding(IIII)V

    .line 429
    new-instance v9, Landroid/widget/TextView;

    invoke-direct {v9, v1}, Landroid/widget/TextView;-><init>(Landroid/content/Context;)V

    .line 430
    const-string v10, "CHRONO"

    invoke-virtual {v9, v10}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    .line 431
    const/high16 v10, 0x41400000    # 12.0f

    invoke-virtual {v9, v10}, Landroid/widget/TextView;->setTextSize(F)V

    .line 432
    const v10, 0x3e23d70a    # 0.16f

    invoke-virtual {v9, v10}, Landroid/widget/TextView;->setLetterSpacing(F)V

    .line 433
    const-string v10, "sans-serif-medium"

    invoke-static {v10, v4}, Landroid/graphics/Typeface;->create(Ljava/lang/String;I)Landroid/graphics/Typeface;

    move-result-object v10

    invoke-virtual {v9, v10}, Landroid/widget/TextView;->setTypeface(Landroid/graphics/Typeface;)V

    .line 434
    const/16 v10, 0xa4

    const/16 v11, 0xaf

    const/16 v12, 0x9d

    invoke-static {v12, v10, v11}, Landroid/graphics/Color;->rgb(III)I

    move-result v10

    invoke-virtual {v9, v10}, Landroid/widget/TextView;->setTextColor(I)V

    .line 435
    new-instance v10, Landroid/widget/LinearLayout$LayoutParams;

    const/4 v11, -0x2

    const/high16 v12, 0x3f800000    # 1.0f

    invoke-direct {v10, v4, v11, v12}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    invoke-virtual {v2, v9, v10}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 436
    new-instance v9, Landroid/widget/TextView;

    invoke-direct {v9, v1}, Landroid/widget/TextView;-><init>(Landroid/content/Context;)V

    .line 437
    const-string v10, "\u00d7"

    invoke-virtual {v9, v10}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    .line 438
    const/high16 v10, 0x41e00000    # 28.0f

    invoke-virtual {v9, v10}, Landroid/widget/TextView;->setTextSize(F)V

    .line 439
    const/16 v10, 0x11

    invoke-virtual {v9, v10}, Landroid/widget/TextView;->setGravity(I)V

    .line 440
    const/16 v13, 0xf4

    const/16 v14, 0xf6

    const/16 v15, 0xfa

    invoke-static {v13, v14, v15}, Landroid/graphics/Color;->rgb(III)I

    move-result v12

    invoke-virtual {v9, v12}, Landroid/widget/TextView;->setTextColor(I)V

    .line 441
    const-string v12, "Close sign in"

    invoke-virtual {v9, v12}, Landroid/widget/TextView;->setContentDescription(Ljava/lang/CharSequence;)V

    .line 442
    invoke-virtual {v9, v3}, Landroid/widget/TextView;->setFocusable(Z)V

    .line 443
    new-instance v12, Landroid/util/TypedValue;

    invoke-direct {v12}, Landroid/util/TypedValue;-><init>()V

    .line 444
    invoke-virtual {v1}, Landroid/app/Activity;->getTheme()Landroid/content/res/Resources$Theme;

    move-result-object v5

    const v6, 0x101045c

    invoke-virtual {v5, v6, v12, v3}, Landroid/content/res/Resources$Theme;->resolveAttribute(ILandroid/util/TypedValue;Z)Z

    .line 445
    iget v5, v12, Landroid/util/TypedValue;->resourceId:I

    invoke-virtual {v9, v5}, Landroid/widget/TextView;->setBackgroundResource(I)V

    .line 446
    new-instance v5, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog$1;

    invoke-direct {v5, v0}, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog$1;-><init>(Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;)V

    invoke-virtual {v9, v5}, Landroid/widget/TextView;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    .line 449
    new-instance v5, Landroid/widget/LinearLayout$LayoutParams;

    const/16 v6, 0x30

    invoke-virtual {v0, v6}, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->dp(I)I

    move-result v12

    invoke-virtual {v0, v6}, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->dp(I)I

    move-result v7

    invoke-direct {v5, v12, v7}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    invoke-virtual {v2, v9, v5}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 450
    iget-object v5, v0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->layout:Landroid/widget/LinearLayout;

    new-instance v7, Landroid/widget/LinearLayout$LayoutParams;

    invoke-virtual {v0, v6}, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->dp(I)I

    move-result v9

    const/4 v12, -0x1

    invoke-direct {v7, v12, v9}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    invoke-virtual {v5, v2, v7}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 451
    new-instance v2, Landroid/widget/ProgressBar;

    const/4 v5, 0x0

    const v7, 0x1010078

    invoke-direct {v2, v1, v5, v7}, Landroid/widget/ProgressBar;-><init>(Landroid/content/Context;Landroid/util/AttributeSet;I)V

    iput-object v2, v0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->progress:Landroid/widget/ProgressBar;

    .line 452
    iget-object v2, v0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->progress:Landroid/widget/ProgressBar;

    const/16 v5, 0x64

    invoke-virtual {v2, v5}, Landroid/widget/ProgressBar;->setMax(I)V

    .line 453
    iget-object v2, v0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->progress:Landroid/widget/ProgressBar;

    const/16 v5, 0xf0

    const/16 v7, 0x5a

    const/16 v9, 0x1a

    invoke-static {v5, v7, v9}, Landroid/graphics/Color;->rgb(III)I

    move-result v16

    invoke-static/range {v16 .. v16}, Landroid/content/res/ColorStateList;->valueOf(I)Landroid/content/res/ColorStateList;

    move-result-object v6

    invoke-virtual {v2, v6}, Landroid/widget/ProgressBar;->setProgressTintList(Landroid/content/res/ColorStateList;)V

    .line 454
    iget-object v2, v0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->progress:Landroid/widget/ProgressBar;

    const/16 v6, 0x31

    const/16 v5, 0x39

    const/16 v7, 0x2c

    invoke-static {v7, v6, v5}, Landroid/graphics/Color;->rgb(III)I

    move-result v5

    invoke-static {v5}, Landroid/content/res/ColorStateList;->valueOf(I)Landroid/content/res/ColorStateList;

    move-result-object v5

    invoke-virtual {v2, v5}, Landroid/widget/ProgressBar;->setProgressBackgroundTintList(Landroid/content/res/ColorStateList;)V

    .line 455
    iget-object v2, v0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->layout:Landroid/widget/LinearLayout;

    iget-object v5, v0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->progress:Landroid/widget/ProgressBar;

    new-instance v6, Landroid/widget/LinearLayout$LayoutParams;

    const/4 v7, 0x2

    invoke-virtual {v0, v7}, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->dp(I)I

    move-result v7

    invoke-direct {v6, v12, v7}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    invoke-virtual {v2, v5, v6}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 456
    new-instance v2, Landroid/widget/LinearLayout;

    invoke-direct {v2, v1}, Landroid/widget/LinearLayout;-><init>(Landroid/content/Context;)V

    iput-object v2, v0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->errorBar:Landroid/widget/LinearLayout;

    .line 457
    iget-object v2, v0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->errorBar:Landroid/widget/LinearLayout;

    invoke-virtual {v2, v3}, Landroid/widget/LinearLayout;->setOrientation(I)V

    .line 458
    iget-object v2, v0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->errorBar:Landroid/widget/LinearLayout;

    invoke-virtual {v0, v8}, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->dp(I)I

    move-result v3

    invoke-virtual {v0, v8}, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->dp(I)I

    move-result v5

    invoke-virtual {v0, v8}, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->dp(I)I

    move-result v6

    invoke-virtual {v0, v8}, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->dp(I)I

    move-result v7

    invoke-virtual {v2, v3, v5, v6, v7}, Landroid/widget/LinearLayout;->setPadding(IIII)V

    .line 459
    iget-object v2, v0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->errorBar:Landroid/widget/LinearLayout;

    invoke-virtual {v2, v10}, Landroid/widget/LinearLayout;->setGravity(I)V

    .line 460
    new-instance v2, Landroid/widget/TextView;

    invoke-direct {v2, v1}, Landroid/widget/TextView;-><init>(Landroid/content/Context;)V

    iput-object v2, v0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->errorText:Landroid/widget/TextView;

    .line 461
    iget-object v2, v0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->errorText:Landroid/widget/TextView;

    invoke-static {v13, v14, v15}, Landroid/graphics/Color;->rgb(III)I

    move-result v3

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setTextColor(I)V

    .line 462
    iget-object v2, v0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->errorText:Landroid/widget/TextView;

    const/high16 v3, 0x41800000    # 16.0f

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setTextSize(F)V

    .line 463
    iget-object v2, v0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->errorText:Landroid/widget/TextView;

    invoke-virtual {v2, v10}, Landroid/widget/TextView;->setGravity(I)V

    .line 464
    iget-object v2, v0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->errorBar:Landroid/widget/LinearLayout;

    iget-object v3, v0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->errorText:Landroid/widget/TextView;

    new-instance v5, Landroid/widget/LinearLayout$LayoutParams;

    invoke-direct {v5, v12, v11}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    invoke-virtual {v2, v3, v5}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 465
    new-instance v2, Landroid/widget/Button;

    invoke-direct {v2, v1}, Landroid/widget/Button;-><init>(Landroid/content/Context;)V

    .line 466
    const-string v1, "Try again"

    invoke-virtual {v2, v1}, Landroid/widget/Button;->setText(Ljava/lang/CharSequence;)V

    .line 467
    invoke-virtual {v2, v4}, Landroid/widget/Button;->setAllCaps(Z)V

    .line 468
    const/high16 v1, 0x41600000    # 14.0f

    invoke-virtual {v2, v1}, Landroid/widget/Button;->setTextSize(F)V

    .line 469
    const/16 v1, 0xb

    const/16 v3, 0xe

    const/16 v5, 0x14

    invoke-static {v1, v3, v5}, Landroid/graphics/Color;->rgb(III)I

    move-result v1

    invoke-virtual {v2, v1}, Landroid/widget/Button;->setTextColor(I)V

    .line 470
    new-instance v1, Landroid/graphics/drawable/GradientDrawable;

    invoke-direct {v1}, Landroid/graphics/drawable/GradientDrawable;-><init>()V

    .line 471
    const/16 v3, 0xf0

    const/16 v5, 0x5a

    invoke-static {v3, v5, v9}, Landroid/graphics/Color;->rgb(III)I

    move-result v3

    invoke-virtual {v1, v3}, Landroid/graphics/drawable/GradientDrawable;->setColor(I)V

    .line 472
    const/4 v3, 0x6

    invoke-virtual {v0, v3}, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->dp(I)I

    move-result v3

    int-to-float v3, v3

    invoke-virtual {v1, v3}, Landroid/graphics/drawable/GradientDrawable;->setCornerRadius(F)V

    .line 473
    invoke-virtual {v2, v1}, Landroid/widget/Button;->setBackground(Landroid/graphics/drawable/Drawable;)V

    .line 474
    const/16 v1, 0x1c

    invoke-virtual {v0, v1}, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->dp(I)I

    move-result v3

    invoke-virtual {v0, v1}, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->dp(I)I

    move-result v1

    invoke-virtual {v2, v3, v4, v1, v4}, Landroid/widget/Button;->setPadding(IIII)V

    .line 475
    new-instance v1, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog$2;

    invoke-direct {v1, v0}, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog$2;-><init>(Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;)V

    invoke-virtual {v2, v1}, Landroid/widget/Button;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    .line 478
    new-instance v1, Landroid/widget/LinearLayout$LayoutParams;

    const/16 v3, 0x30

    invoke-virtual {v0, v3}, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->dp(I)I

    move-result v3

    invoke-direct {v1, v11, v3}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    .line 479
    invoke-virtual {v0, v8}, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->dp(I)I

    move-result v3

    iput v3, v1, Landroid/widget/LinearLayout$LayoutParams;->topMargin:I

    .line 480
    iget-object v3, v0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->errorBar:Landroid/widget/LinearLayout;

    invoke-virtual {v3, v2, v1}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 481
    iget-object v1, v0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->errorBar:Landroid/widget/LinearLayout;

    const/16 v2, 0x8

    invoke-virtual {v1, v2}, Landroid/widget/LinearLayout;->setVisibility(I)V

    .line 482
    iget-object v1, v0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->layout:Landroid/widget/LinearLayout;

    iget-object v2, v0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->errorBar:Landroid/widget/LinearLayout;

    new-instance v3, Landroid/widget/LinearLayout$LayoutParams;

    const/high16 v5, 0x3f800000    # 1.0f

    invoke-direct {v3, v12, v4, v5}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    invoke-virtual {v1, v2, v3}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 483
    iget-object v1, v0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->dialog:Landroid/app/Dialog;

    iget-object v2, v0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->layout:Landroid/widget/LinearLayout;

    invoke-virtual {v1, v2}, Landroid/app/Dialog;->setContentView(Landroid/view/View;)V

    .line 484
    iget-object v1, v0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->dialog:Landroid/app/Dialog;

    new-instance v2, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog$3;

    invoke-direct {v2, v0}, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog$3;-><init>(Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;)V

    invoke-virtual {v1, v2}, Landroid/app/Dialog;->setOnKeyListener(Landroid/content/DialogInterface$OnKeyListener;)V

    .line 494
    iget-object v1, v0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->dialog:Landroid/app/Dialog;

    new-instance v2, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog$4;

    invoke-direct {v2, v0}, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog$4;-><init>(Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;)V

    invoke-virtual {v1, v2}, Landroid/app/Dialog;->setOnDismissListener(Landroid/content/DialogInterface$OnDismissListener;)V

    .line 497
    return-void
.end method

.method static synthetic access$1600(Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;Z)V
    .locals 0

    .line 400
    invoke-direct {p0, p1}, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->releaseWebView(Z)V

    return-void
.end method

.method private createWebView()V
    .locals 6

    .line 539
    new-instance v0, Landroid/webkit/WebView;

    iget-object v1, p0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->owner:Landroid/app/Activity;

    invoke-direct {v0, v1}, Landroid/webkit/WebView;-><init>(Landroid/content/Context;)V

    iput-object v0, p0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->web:Landroid/webkit/WebView;

    .line 540
    iget-object v0, p0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->web:Landroid/webkit/WebView;

    const/16 v1, 0xe

    const/16 v2, 0x14

    const/16 v3, 0xb

    invoke-static {v3, v1, v2}, Landroid/graphics/Color;->rgb(III)I

    move-result v1

    invoke-virtual {v0, v1}, Landroid/webkit/WebView;->setBackgroundColor(I)V

    .line 541
    iget-object v0, p0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->web:Landroid/webkit/WebView;

    invoke-virtual {v0}, Landroid/webkit/WebView;->getSettings()Landroid/webkit/WebSettings;

    move-result-object v0

    .line 542
    const/4 v1, 0x1

    invoke-virtual {v0, v1}, Landroid/webkit/WebSettings;->setJavaScriptEnabled(Z)V

    .line 543
    invoke-virtual {v0, v1}, Landroid/webkit/WebSettings;->setDomStorageEnabled(Z)V

    .line 544
    const/4 v2, 0x0

    invoke-virtual {v0, v2}, Landroid/webkit/WebSettings;->setAllowFileAccess(Z)V

    .line 545
    invoke-virtual {v0, v2}, Landroid/webkit/WebSettings;->setAllowContentAccess(Z)V

    .line 546
    invoke-virtual {v0, v2}, Landroid/webkit/WebSettings;->setAllowFileAccessFromFileURLs(Z)V

    .line 547
    invoke-virtual {v0, v2}, Landroid/webkit/WebSettings;->setAllowUniversalAccessFromFileURLs(Z)V

    .line 548
    invoke-virtual {v0, v2}, Landroid/webkit/WebSettings;->setJavaScriptCanOpenWindowsAutomatically(Z)V

    .line 549
    invoke-virtual {v0, v2}, Landroid/webkit/WebSettings;->setSupportMultipleWindows(Z)V

    .line 550
    invoke-virtual {v0, v2}, Landroid/webkit/WebSettings;->setGeolocationEnabled(Z)V

    .line 551
    invoke-virtual {v0, v2}, Landroid/webkit/WebSettings;->setSavePassword(Z)V

    .line 552
    invoke-virtual {v0, v1}, Landroid/webkit/WebSettings;->setMixedContentMode(I)V

    .line 553
    const/4 v1, 0x2

    invoke-virtual {v0, v1}, Landroid/webkit/WebSettings;->setCacheMode(I)V

    .line 554
    invoke-static {}, Landroid/webkit/CookieManager;->getInstance()Landroid/webkit/CookieManager;

    move-result-object v0

    iget-object v1, p0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->web:Landroid/webkit/WebView;

    invoke-virtual {v0, v1, v2}, Landroid/webkit/CookieManager;->setAcceptThirdPartyCookies(Landroid/webkit/WebView;Z)V

    .line 556
    iget-object v0, p0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->web:Landroid/webkit/WebView;

    sget v1, Landroid/os/Build$VERSION;->SDK_INT:I

    const/16 v3, 0x1a

    if-lt v1, v3, :cond_0

    new-instance v1, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog$RendererClient;

    invoke-direct {v1, p0}, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog$RendererClient;-><init>(Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;)V

    goto :goto_0

    :cond_0
    new-instance v1, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog$LocalClient;

    invoke-direct {v1, p0}, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog$LocalClient;-><init>(Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;)V

    :goto_0
    invoke-virtual {v0, v1}, Landroid/webkit/WebView;->setWebViewClient(Landroid/webkit/WebViewClient;)V

    .line 557
    iget-object v0, p0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->web:Landroid/webkit/WebView;

    new-instance v1, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog$5;

    invoke-direct {v1, p0}, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog$5;-><init>(Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;)V

    invoke-virtual {v0, v1}, Landroid/webkit/WebView;->setWebChromeClient(Landroid/webkit/WebChromeClient;)V

    .line 563
    iget-object v0, p0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->layout:Landroid/widget/LinearLayout;

    iget-object v1, p0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->web:Landroid/webkit/WebView;

    new-instance v3, Landroid/widget/LinearLayout$LayoutParams;

    const/4 v4, -0x1

    const/high16 v5, 0x3f800000    # 1.0f

    invoke-direct {v3, v4, v2, v5}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    invoke-virtual {v0, v1, v3}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 564
    return-void
.end method

.method private releaseWebView(Z)V
    .locals 2

    .line 591
    iget-object v0, p0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->web:Landroid/webkit/WebView;

    .line 592
    const/4 v1, 0x0

    iput-object v1, p0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->web:Landroid/webkit/WebView;

    .line 593
    if-nez v0, :cond_0

    return-void

    .line 596
    :cond_0
    iget-object v1, p0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->layout:Landroid/widget/LinearLayout;

    invoke-virtual {v1, v0}, Landroid/widget/LinearLayout;->removeView(Landroid/view/View;)V

    .line 598
    if-nez p1, :cond_1

    :try_start_0
    invoke-virtual {v0}, Landroid/webkit/WebView;->stopLoading()V
    :try_end_0
    .catch Ljava/lang/RuntimeException; {:try_start_0 .. :try_end_0} :catch_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    goto :goto_1

    .line 602
    :catchall_0
    move-exception p1

    goto :goto_0

    .line 599
    :catch_0
    move-exception p1

    .line 600
    :try_start_1
    const-string p1, "ChronoLogin"

    const-string v1, "Sign-in page was already unavailable during cleanup"

    invoke-static {p1, v1}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    goto :goto_1

    .line 602
    :goto_0
    invoke-virtual {v0}, Landroid/webkit/WebView;->destroy()V

    .line 603
    throw p1

    .line 602
    :cond_1
    :goto_1
    invoke-virtual {v0}, Landroid/webkit/WebView;->destroy()V

    .line 603
    nop

    .line 604
    return-void
.end method


# virtual methods
.method close()V
    .locals 1

    .line 576
    iget-boolean v0, p0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->disposed:Z

    if-eqz v0, :cond_0

    return-void

    .line 577
    :cond_0
    :try_start_0
    iget-object v0, p0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->dialog:Landroid/app/Dialog;

    invoke-virtual {v0}, Landroid/app/Dialog;->dismiss()V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 578
    invoke-virtual {p0}, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->dispose()V

    .line 579
    return-void

    .line 578
    :catchall_0
    move-exception v0

    invoke-virtual {p0}, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->dispose()V

    throw v0
.end method

.method dispose()V
    .locals 2

    .line 582
    iget-boolean v0, p0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->disposed:Z

    if-eqz v0, :cond_0

    return-void

    .line 583
    :cond_0
    const/4 v0, 0x1

    iput-boolean v0, p0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->disposed:Z

    .line 584
    invoke-static {}, Lcom/kstudio/bootstrap/ChronoLogin;->access$400()Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;

    move-result-object v0

    if-ne v0, p0, :cond_1

    const/4 v0, 0x0

    invoke-static {v0}, Lcom/kstudio/bootstrap/ChronoLogin;->access$402(Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;)Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;

    .line 585
    :cond_1
    const/4 v0, 0x0

    invoke-direct {p0, v0}, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->releaseWebView(Z)V

    .line 586
    iget-object v0, p0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->owner:Landroid/app/Activity;

    invoke-static {v0}, Lcom/kstudio/bootstrap/ChronoLogin;->access$300(Landroid/app/Activity;)Z

    move-result v0

    if-eqz v0, :cond_2

    iget-object v0, p0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->owner:Landroid/app/Activity;

    iget v1, p0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->previousOrientation:I

    invoke-virtual {v0, v1}, Landroid/app/Activity;->setRequestedOrientation(I)V

    .line 587
    :cond_2
    const-string v0, "ChronoLogin"

    const-string v1, "Local login dialog closed"

    invoke-static {v0, v1}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 588
    return-void
.end method

.method dp(I)I
    .locals 1

    .line 499
    int-to-float p1, p1

    iget-object v0, p0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->owner:Landroid/app/Activity;

    invoke-virtual {v0}, Landroid/app/Activity;->getResources()Landroid/content/res/Resources;

    move-result-object v0

    invoke-virtual {v0}, Landroid/content/res/Resources;->getDisplayMetrics()Landroid/util/DisplayMetrics;

    move-result-object v0

    iget v0, v0, Landroid/util/DisplayMetrics;->density:F

    mul-float p1, p1, v0

    invoke-static {p1}, Ljava/lang/Math;->round(F)I

    move-result p1

    return p1
.end method

.method loadLogin()V
    .locals 3

    .line 520
    iget-boolean v0, p0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->disposed:Z

    if-eqz v0, :cond_0

    return-void

    .line 521
    :cond_0
    iget-object v0, p0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->web:Landroid/webkit/WebView;

    const/4 v1, 0x0

    if-nez v0, :cond_1

    .line 522
    :try_start_0
    invoke-direct {p0}, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->createWebView()V
    :try_end_0
    .catch Ljava/lang/RuntimeException; {:try_start_0 .. :try_end_0} :catch_1
    .catch Ljava/lang/LinkageError; {:try_start_0 .. :try_end_0} :catch_0

    .line 528
    goto :goto_1

    .line 523
    :catch_0
    move-exception v0

    goto :goto_0

    :catch_1
    move-exception v0

    .line 524
    :goto_0
    invoke-direct {p0, v1}, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->releaseWebView(Z)V

    .line 525
    const-string v0, "ChronoLogin"

    const-string v1, "Sign-in WebView is unavailable"

    invoke-static {v0, v1}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I

    .line 526
    const-string v0, "Sign in could not be opened. Please try again."

    invoke-virtual {p0, v0}, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->showError(Ljava/lang/String;)V

    .line 527
    return-void

    .line 530
    :cond_1
    :goto_1
    iput-boolean v1, p0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->pageFailed:Z

    .line 531
    iget-object v0, p0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->errorBar:Landroid/widget/LinearLayout;

    const/16 v2, 0x8

    invoke-virtual {v0, v2}, Landroid/widget/LinearLayout;->setVisibility(I)V

    .line 532
    iget-object v0, p0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->web:Landroid/webkit/WebView;

    invoke-virtual {v0, v1}, Landroid/webkit/WebView;->setVisibility(I)V

    .line 533
    iget-object v0, p0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->progress:Landroid/widget/ProgressBar;

    invoke-virtual {v0, v1}, Landroid/widget/ProgressBar;->setProgress(I)V

    .line 534
    iget-object v0, p0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->progress:Landroid/widget/ProgressBar;

    invoke-virtual {v0, v1}, Landroid/widget/ProgressBar;->setVisibility(I)V

    .line 535
    iget-object v0, p0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->web:Landroid/webkit/WebView;

    iget-object v1, p0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->initialUrl:Ljava/lang/String;

    invoke-virtual {v0, v1}, Landroid/webkit/WebView;->loadUrl(Ljava/lang/String;)V

    .line 536
    return-void
.end method

.method show()V
    .locals 5

    .line 502
    iget-object v0, p0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->owner:Landroid/app/Activity;

    const/4 v1, 0x6

    invoke-virtual {v0, v1}, Landroid/app/Activity;->setRequestedOrientation(I)V

    .line 503
    iget-object v0, p0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->dialog:Landroid/app/Dialog;

    invoke-virtual {v0}, Landroid/app/Dialog;->show()V

    .line 504
    iget-object v0, p0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->dialog:Landroid/app/Dialog;

    invoke-virtual {v0}, Landroid/app/Dialog;->getWindow()Landroid/view/Window;

    move-result-object v0

    .line 505
    if-eqz v0, :cond_0

    .line 506
    const/4 v1, -0x1

    invoke-virtual {v0, v1, v1}, Landroid/view/Window;->setLayout(II)V

    .line 509
    const/16 v1, 0x400

    invoke-virtual {v0, v1}, Landroid/view/Window;->clearFlags(I)V

    .line 510
    const/16 v1, 0xb

    const/16 v2, 0xe

    const/16 v3, 0x14

    invoke-static {v1, v2, v3}, Landroid/graphics/Color;->rgb(III)I

    move-result v4

    invoke-virtual {v0, v4}, Landroid/view/Window;->setStatusBarColor(I)V

    .line 511
    invoke-static {v1, v2, v3}, Landroid/graphics/Color;->rgb(III)I

    move-result v1

    invoke-virtual {v0, v1}, Landroid/view/Window;->setNavigationBarColor(I)V

    .line 512
    const/16 v1, 0x10

    invoke-virtual {v0, v1}, Landroid/view/Window;->setSoftInputMode(I)V

    .line 513
    invoke-virtual {v0}, Landroid/view/Window;->getDecorView()Landroid/view/View;

    move-result-object v0

    const/4 v1, 0x0

    invoke-virtual {v0, v1}, Landroid/view/View;->setSystemUiVisibility(I)V

    .line 515
    :cond_0
    invoke-virtual {p0}, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->loadLogin()V

    .line 516
    const-string v0, "ChronoLogin"

    const-string v1, "Local login dialog opened"

    invoke-static {v0, v1}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 517
    return-void
.end method

.method showError(Ljava/lang/String;)V
    .locals 2

    .line 567
    iget-boolean v0, p0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->disposed:Z

    if-eqz v0, :cond_0

    return-void

    .line 568
    :cond_0
    const/4 v0, 0x1

    iput-boolean v0, p0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->pageFailed:Z

    .line 569
    iget-object v0, p0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->progress:Landroid/widget/ProgressBar;

    const/16 v1, 0x8

    invoke-virtual {v0, v1}, Landroid/widget/ProgressBar;->setVisibility(I)V

    .line 570
    iget-object v0, p0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->web:Landroid/webkit/WebView;

    if-eqz v0, :cond_1

    iget-object v0, p0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->web:Landroid/webkit/WebView;

    invoke-virtual {v0, v1}, Landroid/webkit/WebView;->setVisibility(I)V

    .line 571
    :cond_1
    iget-object v0, p0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->errorText:Landroid/widget/TextView;

    invoke-virtual {v0, p1}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    .line 572
    iget-object p1, p0, Lcom/kstudio/bootstrap/ChronoLogin$LoginDialog;->errorBar:Landroid/widget/LinearLayout;

    const/4 v0, 0x0

    invoke-virtual {p1, v0}, Landroid/widget/LinearLayout;->setVisibility(I)V

    .line 573
    return-void
.end method
