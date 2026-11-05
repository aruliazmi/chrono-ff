package com.kstudio.bootstrap;

import android.R;
import android.app.Activity;
import android.app.AlertDialog;
import android.app.Application;
import android.app.Dialog;
import android.content.DialogInterface;
import android.content.res.ColorStateList;
import android.graphics.Bitmap;
import android.graphics.Color;
import android.graphics.Typeface;
import android.graphics.drawable.GradientDrawable;
import android.net.http.SslError;
import android.os.Build;
import android.os.Bundle;
import android.os.Handler;
import android.os.Looper;
import android.util.AtomicFile;
import android.util.Log;
import android.util.TypedValue;
import android.view.KeyEvent;
import android.view.View;
import android.view.Window;
import android.webkit.CookieManager;
import android.webkit.PermissionRequest;
import android.webkit.RenderProcessGoneDetail;
import android.webkit.SslErrorHandler;
import android.webkit.WebChromeClient;
import android.webkit.WebResourceRequest;
import android.webkit.WebResourceResponse;
import android.webkit.WebSettings;
import android.webkit.WebView;
import android.webkit.WebViewClient;
import android.widget.Button;
import android.widget.LinearLayout;
import android.widget.ProgressBar;
import android.widget.TextView;
import android.widget.Toast;
import java.io.ByteArrayInputStream;
import java.io.ByteArrayOutputStream;
import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.lang.ref.WeakReference;
import java.net.HttpURLConnection;
import java.net.URI;
import java.net.URISyntaxException;
import java.net.URLDecoder;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import org.json.JSONObject;

/* loaded from: /root/ff/ck/classes2.dex */
public final class ChronoLogin {
    private static final String EXPIRED = "Please verify your userid on https://chronoprojects.com/verify\n";
    private static final String TAG = "ChronoLogin";
    private static LoginDialog active;
    private static Application registeredApplication;
    private static boolean restoring;
    private static long sessionGeneration;
    private static final Handler MAIN = new Handler(Looper.getMainLooper());
    private static WeakReference<Activity> current = new WeakReference<>(null);
    private static final Object SESSION_LOCK = new Object();
    private static final ExecutorService SESSION_IO = Executors.newSingleThreadExecutor();

    /* JADX INFO: Access modifiers changed from: private */
    public static native boolean nativeCompleteLogin(String str, String str2, long j, long j2, long j3);

    /* JADX INFO: Access modifiers changed from: private */
    public static native void nativeProfileLikeResult(long j, long j2, long j3, boolean z);

    static /* synthetic */ AtomicFile access$1500() {
        return sessionFile();
    }

    static /* synthetic */ long access$708() {
        long j = sessionGeneration;
        sessionGeneration = 1 + j;
        return j;
    }

    private ChronoLogin() {
    }

    public static void initialize(final Activity activity) {
        if (activity == null) {
            return;
        }
        ChronoLanguage.initialize(activity);
        runOnMain(new Runnable() { // from class: com.kstudio.bootstrap.ChronoLogin.1
            @Override // java.lang.Runnable
            public void run() {
                WeakReference unused = ChronoLogin.current = new WeakReference(activity);
                if (ChronoLogin.registeredApplication != null) {
                    return;
                }
                Application unused2 = ChronoLogin.registeredApplication = activity.getApplication();
                ChronoLogin.registeredApplication.registerActivityLifecycleCallbacks(new ActivityTracker());
                Log.i(ChronoLogin.TAG, "Activity tracking initialized");
            }
        });
    }

    public static void openLogin(final String str) {
        synchronized (SESSION_LOCK) {
            sessionGeneration++;
            restoring = false;
        }
        runOnMain(new Runnable() { // from class: com.kstudio.bootstrap.ChronoLogin.2
            @Override // java.lang.Runnable
            public void run() {
                Activity activity = (Activity) ChronoLogin.current.get();
                if (!ChronoLogin.usable(activity)) {
                    Log.w(ChronoLogin.TAG, "No active Activity for login dialog");
                    return;
                }
                Origin fromLoginUrl = Origin.fromLoginUrl(str);
                if (fromLoginUrl != null) {
                    if (ChronoLogin.active != null && ChronoLogin.active.owner == activity && ChronoLogin.active.initialUrl.equals(str)) {
                        return;
                    }
                    if (ChronoLogin.active != null) {
                        ChronoLogin.active.close();
                    }
                    try {
                        LoginDialog loginDialog = new LoginDialog(activity, str, fromLoginUrl);
                        LoginDialog unused = ChronoLogin.active = loginDialog;
                        loginDialog.show();
                        return;
                    } catch (LinkageError | RuntimeException e) {
                        if (ChronoLogin.active != null) {
                            ChronoLogin.active.close();
                        }
                        Log.e(ChronoLogin.TAG, "Cannot show login WebView", e);
                        Toast.makeText(activity, "Sign in could not be opened. Please try again.", 1).show();
                        return;
                    }
                }
                Log.w(ChronoLogin.TAG, "Rejected login URL outside the configured core origin");
            }
        });
    }

    private static AtomicFile sessionFile() {
        Application application = registeredApplication;
        if (application == null) {
            throw new IllegalStateException("Application unavailable");
        }
        return new AtomicFile(new File(application.getFilesDir(), "chrono.dat"));
    }

    private static byte[] readBounded(InputStream inputStream) throws Exception {
        ByteArrayOutputStream byteArrayOutputStream = new ByteArrayOutputStream();
        byte[] bArr = new byte[1024];
        while (true) {
            int read = inputStream.read(bArr);
            if (read != -1) {
                if (byteArrayOutputStream.size() + read > 16384) {
                    throw new IllegalArgumentException("Session too large");
                }
                byteArrayOutputStream.write(bArr, 0, read);
            } else {
                return byteArrayOutputStream.toByteArray();
            }
        }
    }

    private static JSONObject savedSession() {
        try {
            FileInputStream openRead = sessionFile().openRead();
            try {
                JSONObject jSONObject = new JSONObject(new String(readBounded(openRead), "UTF-8"));
                if (openRead != null) {
                    openRead.close();
                }
                return jSONObject;
            } finally {
            }
        } catch (Exception e) {
            return null;
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static void validateSession(JSONObject jSONObject) throws Exception {
        String string = jSONObject.getString("account_id");
        String string2 = jSONObject.getString("token");
        if (!string.matches("[0-9]{1,20}") || string2.length() > 4096 || !string2.matches("[A-Za-z0-9_-]+\\.[A-Za-z0-9_-]+\\.[A-Za-z0-9_-]+") || jSONObject.getLong("session_time") < 0 || jSONObject.getLong("vip_time") < 0 || jSONObject.getLong("server_time") <= 0) {
            throw new IllegalArgumentException("Invalid session");
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static void saveSession(JSONObject jSONObject, String str) throws Exception {
        FileOutputStream fileOutputStream;
        validateSession(jSONObject);
        JSONObject jSONObject2 = new JSONObject();
        jSONObject2.put("format", 1);
        jSONObject2.put("login_url", str);
        jSONObject2.put("account_id", jSONObject.getString("account_id"));
        jSONObject2.put("token", jSONObject.getString("token"));
        AtomicFile sessionFile = sessionFile();
        try {
            fileOutputStream = sessionFile.startWrite();
            try {
                fileOutputStream.write(jSONObject2.toString().getBytes("UTF-8"));
                sessionFile.finishWrite(fileOutputStream);
            } catch (Exception e) {
                e = e;
                if (fileOutputStream != null) {
                    sessionFile.failWrite(fileOutputStream);
                }
                throw e;
            }
        } catch (Exception e2) {
            e = e2;
            fileOutputStream = null;
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static JSONObject sessionRequest(String str, String str2, String str3) throws Exception {
        if (Origin.fromLoginUrl(str) == null) {
            throw new IllegalArgumentException("Invalid origin");
        }
        URI uri = new URI(str);
        HttpURLConnection httpURLConnection = (HttpURLConnection) new URI(uri.getScheme(), null, uri.getHost(), uri.getPort(), str2, null, null).toURL().openConnection();
        try {
            ChronoRequestDeadline chronoRequestDeadline = new ChronoRequestDeadline(httpURLConnection, 10000L);
            try {
                httpURLConnection.setInstanceFollowRedirects(false);
                chronoRequestDeadline.configureTimeouts();
                httpURLConnection.setRequestMethod("POST");
                httpURLConnection.setRequestProperty("Authorization", "Bearer " + str3);
                httpURLConnection.setRequestProperty("Content-Type", "application/json");
                httpURLConnection.setUseCaches(false);
                httpURLConnection.setDoOutput(true);
                httpURLConnection.setFixedLengthStreamingMode(0);
                httpURLConnection.getOutputStream().close();
                int responseCode = httpURLConnection.getResponseCode();
                chronoRequestDeadline.check();
                if (responseCode == 400) {
                    InputStream errorStream = httpURLConnection.getErrorStream();
                    if (errorStream != null) {
                        try {
                            JSONObject jSONObject = new JSONObject(new String(chronoRequestDeadline.readBounded(errorStream, 16384), "UTF-8"));
                            chronoRequestDeadline.check();
                            if ("SESSION_EXPIRED".equals(jSONObject.optString("code"))) {
                                throw new SessionRejected();
                            }
                        } finally {
                        }
                    }
                    if (errorStream != null) {
                        errorStream.close();
                    }
                }
                chronoRequestDeadline.check();
                if (responseCode == 401 || responseCode == 403) {
                    throw new SessionRejected();
                }
                if (responseCode != 200) {
                    throw new IOException("Session unavailable");
                }
                InputStream inputStream = httpURLConnection.getInputStream();
                try {
                    JSONObject jSONObject2 = new JSONObject(new String(chronoRequestDeadline.readBounded(inputStream, 16384), "UTF-8"));
                    chronoRequestDeadline.check();
                    if (inputStream != null) {
                        inputStream.close();
                    }
                    chronoRequestDeadline.close();
                    return jSONObject2;
                } finally {
                }
            } finally {
            }
        } finally {
            httpURLConnection.disconnect();
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    /* loaded from: /root/ff/ck/classes2.dex */
    public static final class SessionRejected extends Exception {
        private SessionRejected() {
        }
    }

    public static void likeProfile(final String str, final long j, final long j2) {
        final JSONObject savedSession;
        final long j3;
        long j4;
        long j5;
        synchronized (SESSION_LOCK) {
            savedSession = savedSession();
            j3 = sessionGeneration;
        }
        if (j < 1 || j > 4294967295L || Origin.fromLoginUrl(str) == null || savedSession == null) {
            j4 = j;
            j5 = j2;
        } else if (str.equals(savedSession.optString("login_url"))) {
            SESSION_IO.execute(new Runnable() { // from class: com.kstudio.bootstrap.ChronoLogin.3
                /* JADX WARN: Removed duplicated region for block: B:48:0x0190  */
                /* JADX WARN: Removed duplicated region for block: B:53:0x0198  */
                /* JADX WARN: Removed duplicated region for block: B:60:0x0183  */
                /* JADX WARN: Removed duplicated region for block: B:65:0x01a6  */
                @Override // java.lang.Runnable
                /*
                    Code decompiled incorrectly, please refer to instructions dump.
                    To view partially-correct add '--show-bad-code' argument
                */
                public void run() {
                    /*
                        Method dump skipped, instructions count: 433
                        To view this dump add '--comments-level debug' option
                    */
                    throw new UnsupportedOperationException("Method not decompiled: com.kstudio.bootstrap.ChronoLogin.AnonymousClass3.run():void");
                }
            });
            return;
        } else {
            j4 = j;
            j5 = j2;
        }
        nativeProfileLikeResult(j5, j4, 0L, false);
    }

    public static void restoreSession(final String str) {
        synchronized (SESSION_LOCK) {
            if (!restoring && Origin.fromLoginUrl(str) != null) {
                final JSONObject savedSession = savedSession();
                if (savedSession == null) {
                    return;
                }
                if (!str.equals(savedSession.optString("login_url"))) {
                    sessionFile().delete();
                    return;
                }
                restoring = true;
                final long j = sessionGeneration + 1;
                sessionGeneration = j;
                SESSION_IO.execute(new Runnable() { // from class: com.kstudio.bootstrap.ChronoLogin.4
                    @Override // java.lang.Runnable
                    public void run() {
                        try {
                            final JSONObject sessionRequest = ChronoLogin.sessionRequest(str, "/chrono/session", savedSession.getString("token"));
                            ChronoLogin.validateSession(sessionRequest);
                            ChronoLogin.runOnMain(new Runnable() { // from class: com.kstudio.bootstrap.ChronoLogin.4.1
                                @Override // java.lang.Runnable
                                public void run() {
                                    synchronized (ChronoLogin.SESSION_LOCK) {
                                        if (j != ChronoLogin.sessionGeneration) {
                                            return;
                                        }
                                        boolean unused = ChronoLogin.restoring = false;
                                        try {
                                        } catch (Exception | LinkageError e) {
                                            Log.w(ChronoLogin.TAG, "Saved session handoff unavailable");
                                        }
                                        if (savedSession.getString("account_id").equals(sessionRequest.getString("account_id"))) {
                                            if (ChronoLogin.nativeCompleteLogin(sessionRequest.getString("account_id"), sessionRequest.getString("token"), sessionRequest.getLong("session_time"), sessionRequest.getLong("vip_time"), sessionRequest.getLong("server_time"))) {
                                                ChronoLogin.saveSession(sessionRequest, str);
                                                Log.i(ChronoLogin.TAG, "Saved CHRONO session restored to Tap to Login");
                                                return;
                                            }
                                            return;
                                        }
                                        throw new SessionRejected();
                                    }
                                }
                            });
                        } catch (Exception e) {
                            synchronized (ChronoLogin.SESSION_LOCK) {
                                if (j != ChronoLogin.sessionGeneration) {
                                    return;
                                }
                                boolean unused = ChronoLogin.restoring = false;
                                if (e instanceof SessionRejected) {
                                    ChronoLogin.access$1500().delete();
                                }
                                Log.i(ChronoLogin.TAG, "Saved session could not be restored");
                            }
                        }
                    }
                });
            }
        }
    }

    public static void forgetSession(final String str) {
        final JSONObject savedSession;
        synchronized (SESSION_LOCK) {
            sessionGeneration++;
            restoring = false;
            savedSession = savedSession();
            sessionFile().delete();
        }
        if (savedSession != null && str.equals(savedSession.optString("login_url"))) {
            SESSION_IO.execute(new Runnable() { // from class: com.kstudio.bootstrap.ChronoLogin.5
                @Override // java.lang.Runnable
                public void run() {
                    try {
                        ChronoLogin.sessionRequest(str, "/chrono/logout", savedSession.getString("token"));
                        Log.i(ChronoLogin.TAG, "CHRONO session revoked");
                    } catch (SessionRejected e) {
                    } catch (Exception e2) {
                        Log.w(ChronoLogin.TAG, "CHRONO remote logout unavailable; local session removed");
                    }
                }
            });
        }
        runOnMain(new Runnable() { // from class: com.kstudio.bootstrap.ChronoLogin.6
            @Override // java.lang.Runnable
            public void run() {
                if (ChronoLogin.active != null) {
                    ChronoLogin.active.close();
                }
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static void runOnMain(Runnable runnable) {
        if (Looper.myLooper() != Looper.getMainLooper()) {
            MAIN.post(runnable);
        } else {
            runnable.run();
        }
    }

    public static void showSessionExpired() {
        runOnMain(new Runnable() { // from class: com.kstudio.bootstrap.ChronoLogin.7
            @Override // java.lang.Runnable
            public void run() {
                Activity activity = (Activity) ChronoLogin.current.get();
                if (ChronoLogin.usable(activity)) {
                    if (ChronoLogin.active != null) {
                        ChronoLogin.active.close();
                    }
                    new AlertDialog.Builder(activity).setTitle("CHRONO").setMessage(ChronoLogin.EXPIRED).setPositiveButton("OK", (DialogInterface.OnClickListener) null).show();
                }
            }
        });
    }

    public static void showLoginError() {
        runOnMain(new Runnable() { // from class: com.kstudio.bootstrap.ChronoLogin.8
            @Override // java.lang.Runnable
            public void run() {
                Activity activity = (Activity) ChronoLogin.current.get();
                if (ChronoLogin.usable(activity)) {
                    Toast.makeText(activity, "Sign in could not be completed. Please try again.", 1).show();
                }
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static boolean usable(Activity activity) {
        return (activity == null || activity.isFinishing() || activity.isDestroyed()) ? false : true;
    }

    /* loaded from: /root/ff/ck/classes2.dex */
    private static final class ActivityTracker implements Application.ActivityLifecycleCallbacks {
        private ActivityTracker() {
        }

        @Override // android.app.Application.ActivityLifecycleCallbacks
        public void onActivityCreated(Activity activity, Bundle bundle) {
        }

        @Override // android.app.Application.ActivityLifecycleCallbacks
        public void onActivityStarted(Activity activity) {
        }

        @Override // android.app.Application.ActivityLifecycleCallbacks
        public void onActivityResumed(Activity activity) {
            WeakReference unused = ChronoLogin.current = new WeakReference(activity);
            if (ChronoLogin.active != null && ChronoLogin.active.owner == activity && ChronoLogin.active.web != null) {
                ChronoLogin.active.web.onResume();
            }
        }

        @Override // android.app.Application.ActivityLifecycleCallbacks
        public void onActivityPaused(Activity activity) {
            if (ChronoLogin.active != null && ChronoLogin.active.owner == activity && ChronoLogin.active.web != null) {
                ChronoLogin.active.web.onPause();
            }
        }

        @Override // android.app.Application.ActivityLifecycleCallbacks
        public void onActivityStopped(Activity activity) {
        }

        @Override // android.app.Application.ActivityLifecycleCallbacks
        public void onActivitySaveInstanceState(Activity activity, Bundle bundle) {
        }

        @Override // android.app.Application.ActivityLifecycleCallbacks
        public void onActivityDestroyed(Activity activity) {
            if (ChronoLogin.active != null && ChronoLogin.active.owner == activity) {
                ChronoLogin.active.close();
            }
            if (ChronoLogin.current.get() == activity) {
                ChronoLogin.current.clear();
            }
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    /* loaded from: /root/ff/ck/classes2.dex */
    public static final class Origin {
        private Origin() {
        }

        static Origin fromLoginUrl(String str) {
            try {
                URI uri = new URI(str);
                if ("/chrono/login".equals(uri.getRawPath()) && uri.getRawFragment() == null && uri.getRawQuery() == null && ChronoConfig.allowsCoreUrl(str)) {
                    return new Origin();
                }
                return null;
            } catch (NullPointerException | URISyntaxException e) {
                return null;
            }
        }

        boolean allows(String str) {
            return ChronoConfig.allowsCoreUrl(str);
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    /* loaded from: /root/ff/ck/classes2.dex */
    public static final class LoginDialog {
        final Dialog dialog;
        boolean disposed;
        final LinearLayout errorBar;
        final TextView errorText;
        final String initialUrl;
        final LinearLayout layout;
        final Origin origin;
        final Activity owner;
        boolean pageFailed;
        final int previousOrientation;
        final ProgressBar progress;
        WebView web;

        LoginDialog(Activity activity, String str, Origin origin) {
            this.owner = activity;
            this.initialUrl = str;
            this.origin = origin;
            this.previousOrientation = activity.getRequestedOrientation();
            this.dialog = new Dialog(activity, R.style.Theme.Black.NoTitleBar);
            this.dialog.requestWindowFeature(1);
            this.dialog.setCancelable(true);
            this.dialog.setCanceledOnTouchOutside(false);
            this.layout = new LinearLayout(activity);
            this.layout.setOrientation(1);
            this.layout.setBackgroundColor(Color.rgb(11, 14, 20));
            LinearLayout linearLayout = new LinearLayout(activity);
            linearLayout.setGravity(16);
            linearLayout.setPadding(dp(24), 0, dp(12), 0);
            TextView textView = new TextView(activity);
            textView.setText("CHRONO");
            textView.setTextSize(12.0f);
            textView.setLetterSpacing(0.16f);
            textView.setTypeface(Typeface.create("sans-serif-medium", 0));
            textView.setTextColor(Color.rgb(157, 164, 175));
            linearLayout.addView(textView, new LinearLayout.LayoutParams(0, -2, 1.0f));
            TextView textView2 = new TextView(activity);
            textView2.setText("×");
            textView2.setTextSize(28.0f);
            textView2.setGravity(17);
            textView2.setTextColor(Color.rgb(244, 246, 250));
            textView2.setContentDescription("Close sign in");
            textView2.setFocusable(true);
            TypedValue typedValue = new TypedValue();
            activity.getTheme().resolveAttribute(R.attr.selectableItemBackgroundBorderless, typedValue, true);
            textView2.setBackgroundResource(typedValue.resourceId);
            textView2.setOnClickListener(new View.OnClickListener() { // from class: com.kstudio.bootstrap.ChronoLogin.LoginDialog.1
                @Override // android.view.View.OnClickListener
                public void onClick(View view) {
                    LoginDialog.this.close();
                }
            });
            linearLayout.addView(textView2, new LinearLayout.LayoutParams(dp(48), dp(48)));
            this.layout.addView(linearLayout, new LinearLayout.LayoutParams(-1, dp(48)));
            this.progress = new ProgressBar(activity, null, R.attr.progressBarStyleHorizontal);
            this.progress.setMax(100);
            this.progress.setProgressTintList(ColorStateList.valueOf(Color.rgb(240, 90, 26)));
            this.progress.setProgressBackgroundTintList(ColorStateList.valueOf(Color.rgb(44, 49, 57)));
            this.layout.addView(this.progress, new LinearLayout.LayoutParams(-1, dp(2)));
            this.errorBar = new LinearLayout(activity);
            this.errorBar.setOrientation(1);
            this.errorBar.setPadding(dp(24), dp(24), dp(24), dp(24));
            this.errorBar.setGravity(17);
            this.errorText = new TextView(activity);
            this.errorText.setTextColor(Color.rgb(244, 246, 250));
            this.errorText.setTextSize(16.0f);
            this.errorText.setGravity(17);
            this.errorBar.addView(this.errorText, new LinearLayout.LayoutParams(-1, -2));
            Button button = new Button(activity);
            button.setText("Try again");
            button.setAllCaps(false);
            button.setTextSize(14.0f);
            button.setTextColor(Color.rgb(11, 14, 20));
            GradientDrawable gradientDrawable = new GradientDrawable();
            gradientDrawable.setColor(Color.rgb(240, 90, 26));
            gradientDrawable.setCornerRadius(dp(6));
            button.setBackground(gradientDrawable);
            button.setPadding(dp(28), 0, dp(28), 0);
            button.setOnClickListener(new View.OnClickListener() { // from class: com.kstudio.bootstrap.ChronoLogin.LoginDialog.2
                @Override // android.view.View.OnClickListener
                public void onClick(View view) {
                    LoginDialog.this.loadLogin();
                }
            });
            LinearLayout.LayoutParams layoutParams = new LinearLayout.LayoutParams(-2, dp(48));
            layoutParams.topMargin = dp(24);
            this.errorBar.addView(button, layoutParams);
            this.errorBar.setVisibility(8);
            this.layout.addView(this.errorBar, new LinearLayout.LayoutParams(-1, 0, 1.0f));
            this.dialog.setContentView(this.layout);
            this.dialog.setOnKeyListener(new DialogInterface.OnKeyListener() { // from class: com.kstudio.bootstrap.ChronoLogin.LoginDialog.3
                @Override // android.content.DialogInterface.OnKeyListener
                public boolean onKey(DialogInterface dialogInterface, int i, KeyEvent keyEvent) {
                    if (i != 4) {
                        return false;
                    }
                    if (keyEvent.getAction() == 1 && !LoginDialog.this.disposed) {
                        if (LoginDialog.this.web == null || !LoginDialog.this.web.canGoBack()) {
                            LoginDialog.this.close();
                        } else {
                            LoginDialog.this.web.goBack();
                        }
                    }
                    return true;
                }
            });
            this.dialog.setOnDismissListener(new DialogInterface.OnDismissListener() { // from class: com.kstudio.bootstrap.ChronoLogin.LoginDialog.4
                @Override // android.content.DialogInterface.OnDismissListener
                public void onDismiss(DialogInterface dialogInterface) {
                    LoginDialog.this.dispose();
                }
            });
        }

        int dp(int i) {
            return Math.round(i * this.owner.getResources().getDisplayMetrics().density);
        }

        void show() {
            this.owner.setRequestedOrientation(6);
            this.dialog.show();
            Window window = this.dialog.getWindow();
            if (window != null) {
                window.setLayout(-1, -1);
                window.clearFlags(1024);
                window.setStatusBarColor(Color.rgb(11, 14, 20));
                window.setNavigationBarColor(Color.rgb(11, 14, 20));
                window.setSoftInputMode(16);
                window.getDecorView().setSystemUiVisibility(0);
            }
            loadLogin();
            Log.i(ChronoLogin.TAG, "Local login dialog opened");
        }

        void loadLogin() {
            if (this.disposed) {
                return;
            }
            if (this.web == null) {
                try {
                    createWebView();
                } catch (LinkageError | RuntimeException e) {
                    releaseWebView(false);
                    Log.w(ChronoLogin.TAG, "Sign-in WebView is unavailable");
                    showError("Sign in could not be opened. Please try again.");
                    return;
                }
            }
            this.pageFailed = false;
            this.errorBar.setVisibility(8);
            this.web.setVisibility(0);
            this.progress.setProgress(0);
            this.progress.setVisibility(0);
            this.web.loadUrl(this.initialUrl);
        }

        private void createWebView() {
            this.web = new WebView(this.owner);
            this.web.setBackgroundColor(Color.rgb(11, 14, 20));
            WebSettings settings = this.web.getSettings();
            settings.setJavaScriptEnabled(true);
            settings.setDomStorageEnabled(true);
            settings.setAllowFileAccess(false);
            settings.setAllowContentAccess(false);
            settings.setAllowFileAccessFromFileURLs(false);
            settings.setAllowUniversalAccessFromFileURLs(false);
            settings.setJavaScriptCanOpenWindowsAutomatically(false);
            settings.setSupportMultipleWindows(false);
            settings.setGeolocationEnabled(false);
            settings.setSavePassword(false);
            settings.setMixedContentMode(1);
            settings.setCacheMode(2);
            CookieManager.getInstance().setAcceptThirdPartyCookies(this.web, false);
            this.web.setWebViewClient(Build.VERSION.SDK_INT >= 26 ? new RendererClient() : new LocalClient());
            this.web.setWebChromeClient(new WebChromeClient() { // from class: com.kstudio.bootstrap.ChronoLogin.LoginDialog.5
                @Override // android.webkit.WebChromeClient
                public void onProgressChanged(WebView webView, int i) {
                    if (LoginDialog.this.disposed || webView != LoginDialog.this.web) {
                        return;
                    }
                    LoginDialog.this.progress.setProgress(i);
                }

                @Override // android.webkit.WebChromeClient
                public void onPermissionRequest(PermissionRequest permissionRequest) {
                    permissionRequest.deny();
                }
            });
            this.layout.addView(this.web, new LinearLayout.LayoutParams(-1, 0, 1.0f));
        }

        void showError(String str) {
            if (this.disposed) {
                return;
            }
            this.pageFailed = true;
            this.progress.setVisibility(8);
            if (this.web != null) {
                this.web.setVisibility(8);
            }
            this.errorText.setText(str);
            this.errorBar.setVisibility(0);
        }

        void close() {
            if (this.disposed) {
                return;
            }
            try {
                this.dialog.dismiss();
            } finally {
                dispose();
            }
        }

        void dispose() {
            if (this.disposed) {
                return;
            }
            this.disposed = true;
            if (ChronoLogin.active == this) {
                LoginDialog unused = ChronoLogin.active = null;
            }
            releaseWebView(false);
            if (ChronoLogin.usable(this.owner)) {
                this.owner.setRequestedOrientation(this.previousOrientation);
            }
            Log.i(ChronoLogin.TAG, "Local login dialog closed");
        }

        /* JADX INFO: Access modifiers changed from: private */
        public void releaseWebView(boolean z) {
            WebView webView = this.web;
            this.web = null;
            if (webView == null) {
                return;
            }
            this.layout.removeView(webView);
            if (!z) {
                try {
                    try {
                        webView.stopLoading();
                    } catch (RuntimeException e) {
                        Log.w(ChronoLogin.TAG, "Sign-in page was already unavailable during cleanup");
                    }
                } finally {
                    webView.destroy();
                }
            }
        }

        /* JADX INFO: Access modifiers changed from: package-private */
        /* loaded from: /root/ff/ck/classes2.dex */
        public final class RendererClient extends LocalClient {
            RendererClient() {
                super();
            }

            @Override // android.webkit.WebViewClient
            public boolean onRenderProcessGone(WebView webView, RenderProcessGoneDetail renderProcessGoneDetail) {
                if (webView == LoginDialog.this.web) {
                    LoginDialog.this.releaseWebView(true);
                    LoginDialog.this.showError("Sign in was interrupted. Please try again.");
                    Log.w(ChronoLogin.TAG, "Sign-in renderer exited; the game remains available");
                }
                return true;
            }
        }

        /* JADX INFO: Access modifiers changed from: package-private */
        /* loaded from: /root/ff/ck/classes2.dex */
        public class LocalClient extends WebViewClient {
            LocalClient() {
            }

            private boolean handleNavigation(String str) {
                URI uri;
                if (!LoginDialog.this.origin.allows(str)) {
                    return true;
                }
                try {
                    uri = new URI(str);
                } catch (Exception | LinkageError e) {
                    Log.w(ChronoLogin.TAG, "Local login handoff rejected");
                    LoginDialog.this.showError("Sign in could not be completed. Please try again.");
                }
                if ("/chrono/expired".equals(uri.getPath())) {
                    ChronoLogin.showSessionExpired();
                    return true;
                }
                if (!"/chrono/complete".equals(uri.getPath())) {
                    return false;
                }
                String rawQuery = uri.getRawQuery();
                if (LoginDialog.this.disposed || rawQuery == null || !rawQuery.startsWith("handoff=") || rawQuery.length() > 16000) {
                    throw new IllegalArgumentException("Invalid handoff");
                }
                JSONObject jSONObject = new JSONObject(URLDecoder.decode(rawQuery.substring(8), "UTF-8"));
                ChronoLogin.validateSession(jSONObject);
                String string = jSONObject.getString("account_id");
                String string2 = jSONObject.getString("token");
                if (!string.matches("[0-9]{1,20}") || string2.length() > 8192 || !string2.matches("[A-Za-z0-9_-]+\\.[A-Za-z0-9_-]+\\.[A-Za-z0-9_-]+")) {
                    throw new IllegalArgumentException("Invalid handoff fields");
                }
                long j = jSONObject.getLong("session_time");
                long j2 = jSONObject.getLong("vip_time");
                long j3 = jSONObject.getLong("server_time");
                synchronized (ChronoLogin.SESSION_LOCK) {
                    ChronoLogin.access$708();
                    boolean unused = ChronoLogin.restoring = false;
                    ChronoLogin.saveSession(jSONObject, LoginDialog.this.initialUrl);
                    if (!ChronoLogin.nativeCompleteLogin(string, string2, j, j2, j3)) {
                        ChronoLogin.access$1500().delete();
                        throw new IllegalArgumentException("Login not ready");
                    }
                }
                LoginDialog.this.close();
                return true;
            }

            @Override // android.webkit.WebViewClient
            public boolean shouldOverrideUrlLoading(WebView webView, String str) {
                return LoginDialog.this.disposed || webView != LoginDialog.this.web || handleNavigation(str);
            }

            @Override // android.webkit.WebViewClient
            public boolean shouldOverrideUrlLoading(WebView webView, WebResourceRequest webResourceRequest) {
                return LoginDialog.this.disposed || webView != LoginDialog.this.web || (!webResourceRequest.isForMainFrame() ? LoginDialog.this.origin.allows(webResourceRequest.getUrl().toString()) : !handleNavigation(webResourceRequest.getUrl().toString()));
            }

            @Override // android.webkit.WebViewClient
            public WebResourceResponse shouldInterceptRequest(WebView webView, String str) {
                if (LoginDialog.this.origin.allows(str)) {
                    return null;
                }
                return blocked();
            }

            @Override // android.webkit.WebViewClient
            public WebResourceResponse shouldInterceptRequest(WebView webView, WebResourceRequest webResourceRequest) {
                if (LoginDialog.this.origin.allows(webResourceRequest.getUrl().toString())) {
                    return null;
                }
                return blocked();
            }

            private WebResourceResponse blocked() {
                return new WebResourceResponse("text/plain", "UTF-8", 403, "Blocked", null, new ByteArrayInputStream(new byte[0]));
            }

            @Override // android.webkit.WebViewClient
            public void onPageStarted(WebView webView, String str, Bitmap bitmap) {
                if (LoginDialog.this.disposed || webView != LoginDialog.this.web) {
                    return;
                }
                if (!LoginDialog.this.origin.allows(str)) {
                    webView.stopLoading();
                } else if (!LoginDialog.this.pageFailed) {
                    LoginDialog.this.progress.setVisibility(0);
                }
            }

            @Override // android.webkit.WebViewClient
            public void onPageFinished(WebView webView, String str) {
                if (LoginDialog.this.disposed || webView != LoginDialog.this.web) {
                    return;
                }
                LoginDialog.this.progress.setVisibility(8);
            }

            @Override // android.webkit.WebViewClient
            public void onReceivedSslError(WebView webView, SslErrorHandler sslErrorHandler, SslError sslError) {
                sslErrorHandler.cancel();
                if (webView == LoginDialog.this.web) {
                    LoginDialog.this.showError("A secure connection could not be established. Please try again later.");
                }
            }

            @Override // android.webkit.WebViewClient
            public void onReceivedHttpError(WebView webView, WebResourceRequest webResourceRequest, WebResourceResponse webResourceResponse) {
                if (webView == LoginDialog.this.web && webResourceRequest.isForMainFrame()) {
                    Log.i(ChronoLogin.TAG, "Sign-in page unavailable (HTTP " + webResourceResponse.getStatusCode() + ")");
                    LoginDialog.this.showError("CHRONO is unavailable. Please try again shortly.");
                }
            }

            @Override // android.webkit.WebViewClient
            public void onReceivedError(WebView webView, int i, String str, String str2) {
                if (webView == LoginDialog.this.web) {
                    LoginDialog.this.showError("Sign in could not be loaded. Check your connection and try again.");
                }
            }
        }
    }
}
