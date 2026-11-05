package com.kstudio.bootstrap;

import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.InterruptedIOException;
import java.net.HttpURLConnection;
import java.net.URI;
import java.net.URISyntaxException;
import java.net.URL;
import java.nio.ByteBuffer;
import java.nio.charset.CharacterCodingException;
import java.nio.charset.Charset;
import java.nio.charset.CodingErrorAction;
import java.util.Locale;
import javax.net.ssl.HttpsURLConnection;
import org.json.JSONArray;
import org.json.JSONException;
import org.json.JSONObject;
import org.json.JSONTokener;

/* loaded from: /root/ff/ck/classes2.dex */
public final class ChronoConfig {
    public static final String CONFIG_URL = "https://raw.githubusercontent.com/KIPASGTS/kipasgts.github.io/refs/heads/main/gameconfig.json";
    private static final int CONNECT_TIMEOUT_MS = 6000;
    private static final int MAX_BYTES = 65536;
    private static final int READ_TIMEOUT_MS = 8000;
    private static final long REQUEST_TIMEOUT_NS = 20000000000L;
    private static volatile Snapshot current;

    private ChronoConfig() {
    }

    public static synchronized void load(String str) throws IOException {
        synchronized (ChronoConfig.class) {
            checkCancelled();
            if (str == null || str.length() == 0) {
                throw new IOException("Your game version could not be checked. Reinstall the complete app.");
            }
            if (current != null) {
                if (!current.version.equals(str)) {
                    throw new IOException("The game version has changed. Restart CHRONO.");
                }
                return;
            }
            try {
                try {
                    Snapshot parse = parse(download(), str);
                    checkCancelled();
                    current = parse;
                } catch (IllegalArgumentException e) {
                    throw new IOException("Server settings are unavailable for game version " + str + ". Please try again later.", e);
                }
            } catch (InterruptedIOException e2) {
                if (!Thread.currentThread().isInterrupted()) {
                    throw new IOException("Server settings could not be downloaded. Check your connection and try again.", e2);
                }
                throw e2;
            } catch (IOException e3) {
                throw new IOException("Server settings could not be downloaded. Check your connection and try again.", e3);
            }
        }
    }

    public static String versionUrl() {
        return requireCurrent().versionUrl;
    }

    public static String coreOrigin() {
        return requireCurrent().coreOrigin;
    }

    public static String resourceUrl() {
        return requireCurrent().resourceUrl;
    }

    /* JADX INFO: Access modifiers changed from: package-private */
    public static boolean allowsCoreUrl(String str) {
        Snapshot snapshot = current;
        return snapshot != null && snapshot.allowsCoreUrl(str);
    }

    private static Snapshot requireCurrent() {
        Snapshot snapshot = current;
        if (snapshot == null) {
            throw new IllegalStateException("Server settings have not been loaded");
        }
        return snapshot;
    }

    private static String download() throws IOException {
        HttpsURLConnection httpsURLConnection = (HttpsURLConnection) new URL(CONFIG_URL).openConnection();
        long nanoTime = System.nanoTime() + REQUEST_TIMEOUT_NS;
        try {
            httpsURLConnection.setInstanceFollowRedirects(false);
            httpsURLConnection.setConnectTimeout(CONNECT_TIMEOUT_MS);
            httpsURLConnection.setReadTimeout(READ_TIMEOUT_MS);
            httpsURLConnection.setUseCaches(false);
            httpsURLConnection.setRequestProperty("Accept", "application/json");
            httpsURLConnection.setRequestProperty("Accept-Encoding", "identity");
            httpsURLConnection.setRequestProperty("Cache-Control", "no-cache");
            if (httpsURLConnection.getResponseCode() != 200) {
                throw new IOException("Configuration request failed");
            }
            if (httpsURLConnection.getContentLength() > MAX_BYTES) {
                throw new IOException("Configuration response is too large");
            }
            InputStream inputStream = httpsURLConnection.getInputStream();
            try {
                String readConfig = readConfig(inputStream, httpsURLConnection, nanoTime);
                if (inputStream != null) {
                    inputStream.close();
                }
                return readConfig;
            } finally {
            }
        } finally {
            httpsURLConnection.disconnect();
        }
    }

    private static String readConfig(InputStream inputStream, HttpURLConnection httpURLConnection, long j) throws IOException {
        ByteArrayOutputStream byteArrayOutputStream = new ByteArrayOutputStream();
        byte[] bArr = new byte[4096];
        while (true) {
            checkCancelled();
            long nanoTime = j - System.nanoTime();
            if (nanoTime <= 0) {
                throw new IOException("Configuration request timed out");
            }
            httpURLConnection.setReadTimeout((int) Math.max(1L, Math.min(8000L, nanoTime / 1000000)));
            int read = inputStream.read(bArr);
            if (read != -1) {
                if (byteArrayOutputStream.size() + read > MAX_BYTES) {
                    throw new IOException("Configuration response is too large");
                }
                byteArrayOutputStream.write(bArr, 0, read);
            } else {
                try {
                    return Charset.forName("UTF-8").newDecoder().onMalformedInput(CodingErrorAction.REPORT).onUnmappableCharacter(CodingErrorAction.REPORT).decode(ByteBuffer.wrap(byteArrayOutputStream.toByteArray())).toString();
                } catch (CharacterCodingException e) {
                    throw new IOException("Configuration is not UTF-8", e);
                }
            }
        }
    }

    static Snapshot parse(String str, String str2) {
        String str3;
        if (str == null || str.length() > MAX_BYTES || str2 == null || str2.length() == 0) {
            throw new IllegalArgumentException("Invalid configuration");
        }
        try {
            JSONTokener jSONTokener = new JSONTokener(str);
            Object nextValue = jSONTokener.nextValue();
            if (!(nextValue instanceof JSONArray) || jSONTokener.nextClean() != 0) {
                throw new IllegalArgumentException("Expected one configuration array");
            }
            JSONArray jSONArray = (JSONArray) nextValue;
            JSONObject jSONObject = null;
            for (int i = 0; i < jSONArray.length(); i++) {
                Object obj = jSONArray.get(i);
                if (!(obj instanceof JSONObject)) {
                    throw new IllegalArgumentException("Invalid configuration entry");
                }
                JSONObject jSONObject2 = (JSONObject) obj;
                if (str2.equals(requiredString(jSONObject2, "version"))) {
                    if (jSONObject != null) {
                        throw new IllegalArgumentException("Duplicate game version");
                    }
                    jSONObject = jSONObject2;
                }
            }
            if (jSONObject != null) {
                String canonicalOrigin = canonicalOrigin(requiredString(jSONObject, "core_url"), false);
                String canonicalVersionUrl = canonicalVersionUrl(requiredString(jSONObject, "version_url"));
                if (jSONObject.has("resource_url")) {
                    str3 = canonicalDirectoryUrl(requiredString(jSONObject, "resource_url"));
                } else {
                    if (!"/live/".equals(URI.create(canonicalVersionUrl).getRawPath())) {
                        throw new IllegalArgumentException("A version URL with a repository path requires resource_url");
                    }
                    str3 = canonicalOrigin(canonicalVersionUrl, true) + "/cdn/";
                }
                return new Snapshot(str2, canonicalOrigin, canonicalVersionUrl, str3);
            }
            throw new IllegalArgumentException("No settings for this game version");
        } catch (JSONException e) {
            throw new IllegalArgumentException("Invalid configuration JSON", e);
        }
    }

    private static String requiredString(JSONObject jSONObject, String str) throws JSONException {
        Object obj = jSONObject.get(str);
        if (obj instanceof String) {
            String str2 = (String) obj;
            if (str2.length() != 0) {
                return str2;
            }
        }
        throw new IllegalArgumentException("Missing configuration field");
    }

    static String canonicalOrigin(String str, boolean z) {
        URI endpointUri = endpointUri(str);
        String rawPath = endpointUri.getRawPath();
        if (rawPath != null && rawPath.length() != 0 && !"/".equals(rawPath) && (!z || (!"/live".equals(rawPath) && !"/live/".equals(rawPath)))) {
            throw new IllegalArgumentException("Expected a server origin without a path");
        }
        return normalizedOrigin(endpointUri);
    }

    static String canonicalVersionUrl(String str) {
        URI endpointUri = endpointUri(str);
        String rawPath = endpointUri.getRawPath();
        validatePath(rawPath);
        if (rawPath.length() == 0 || "/".equals(rawPath)) {
            rawPath = "/live/";
        } else if (rawPath.endsWith("/live")) {
            rawPath = rawPath + "/";
        } else if (rawPath.endsWith("/live/ver.php")) {
            rawPath = rawPath.substring(0, rawPath.length() - "ver.php".length());
        } else if (!rawPath.endsWith("/live/")) {
            throw new IllegalArgumentException("Version URL must end with /live/ or /live/ver.php");
        }
        return normalizedOrigin(endpointUri) + rawPath;
    }

    static String canonicalDirectoryUrl(String str) {
        URI endpointUri = endpointUri(str);
        String rawPath = endpointUri.getRawPath();
        validatePath(rawPath);
        if (!rawPath.endsWith("/")) {
            rawPath = rawPath + "/";
        }
        return normalizedOrigin(endpointUri) + rawPath;
    }

    private static void validatePath(String str) {
        if (str == null || !str.matches("[A-Za-z0-9/._~-]*") || str.contains("//")) {
            throw new IllegalArgumentException("Invalid endpoint path");
        }
        for (String str2 : str.split("/")) {
            if (".".equals(str2) || "..".equals(str2)) {
                throw new IllegalArgumentException("Invalid endpoint path segment");
            }
        }
    }

    private static URI endpointUri(String str) {
        if (str == null || str.length() == 0 || str.length() > 2048 || !str.equals(str.trim()) || str.indexOf(92) >= 0) {
            throw new IllegalArgumentException("Invalid server origin");
        }
        if (!str.contains("://")) {
            str = "https://" + str;
        }
        try {
            URI uri = new URI(str);
            String lowerCase = uri.getScheme() == null ? "" : uri.getScheme().toLowerCase(Locale.US);
            String host = uri.getHost();
            int port = uri.getPort();
            if ((!"https".equals(lowerCase) && !"http".equals(lowerCase)) || uri.isOpaque() || host == null || host.length() == 0 || uri.getRawUserInfo() != null || uri.getRawQuery() != null || uri.getRawFragment() != null || port == 0 || port > 65535 || uri.getRawAuthority().endsWith(":")) {
                throw new IllegalArgumentException("Expected an HTTP or HTTPS endpoint without credentials or query");
            }
            return uri;
        } catch (URISyntaxException e) {
            throw new IllegalArgumentException("Invalid server origin", e);
        }
    }

    private static String normalizedOrigin(URI uri) {
        String lowerCase = uri.getScheme().toLowerCase(Locale.US);
        int port = uri.getPort();
        try {
            return new URI(lowerCase, null, uri.getHost().toLowerCase(Locale.US), port == ("https".equals(lowerCase) ? 443 : 80) ? -1 : port, null, null, null).toASCIIString();
        } catch (URISyntaxException e) {
            throw new IllegalArgumentException("Invalid server origin", e);
        }
    }

    private static void checkCancelled() throws InterruptedIOException {
        if (Thread.currentThread().isInterrupted()) {
            throw new InterruptedIOException("Setup was cancelled.");
        }
    }

    /* JADX INFO: Access modifiers changed from: package-private */
    /* loaded from: /root/ff/ck/classes2.dex */
    public static final class Snapshot {
        private final URI core;
        final String coreOrigin;
        final String resourceUrl;
        final String version;
        final String versionUrl;

        Snapshot(String str, String str2, String str3, String str4) {
            this.version = str;
            this.coreOrigin = str2;
            this.versionUrl = str3;
            this.resourceUrl = str4;
            this.core = URI.create(str2);
        }

        boolean allowsCoreUrl(String str) {
            try {
                URI uri = new URI(str);
                if (!uri.isOpaque() && uri.getRawUserInfo() == null && uri.getHost() != null && this.core.getHost().equalsIgnoreCase(uri.getHost()) && this.core.getScheme().equalsIgnoreCase(uri.getScheme()) && effectivePort(this.core) == effectivePort(uri) && uri.getRawAuthority() != null) {
                    return !uri.getRawAuthority().endsWith(":");
                }
                return false;
            } catch (NullPointerException | URISyntaxException e) {
                return false;
            }
        }

        private static int effectivePort(URI uri) {
            return uri.getPort() == -1 ? "https".equalsIgnoreCase(uri.getScheme()) ? 443 : 80 : uri.getPort();
        }
    }
}
