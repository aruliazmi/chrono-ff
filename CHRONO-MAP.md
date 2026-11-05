# CHRONO PROJECT 1.56.1 — peta bootstrap & auth

Hasil bedah `chrono.apk` (sha256 `c000e73f…db104d2`). Semua di bawah ini dari file, bukan tebakan.

## Kenapa client nyangkut

Log menunjukkan dia berhenti di dialog login WebView:

```
I ChronoLogin: Local login dialog opened
  at com.kstudio.bootstrap.ChronoLogin$LoginDialog.loadLogin() (ChronoLogin.java:535)
```

Dia nunggu user login lewat WebView ke server K Studio. Karena itu nggak ada koneksi ke server game sama sekali (`/proc/net/tcp` cuma berisi Google dan Cloudflare).

## Rantai bootstrap

1. `ChronoConfig.CONFIG_URL` (konstanta Java, `ChronoConfig.java:24`):
   `https://raw.githubusercontent.com/KIPASGTS/kipasgts.github.io/refs/heads/main/gameconfig.json`

2. Isi JSON itu sekarang:
   ```json
   [{"version":"1.56.1",
     "core_url":"https://core.chronoprojects.com",
     "version_url":"https://raw.githubusercontent.com/zeynsetiawan260/gameassets-/refs/heads/main/live/",
     "resource_url":"https://core.chronoprojects.com/cdn/"}]
   ```

3. WebView dibuka ke `<core_url>/chrono/login`.

4. Sukses → redirect ke `/chrono/complete?handoff=<JSON urlencoded>`.
   JSON berisi `account_id`, `token`, `session_time`, `vip_time`, `server_time`.

5. Validasi di Java (`ChronoLogin.java:838-845`):
   - `account_id` harus cocok `[0-9]{1,20}`
   - `token` harus cocok `[A-Za-z0-9_-]+\.[A-Za-z0-9_-]+\.[A-Za-z0-9_-]+` (bentuk JWT, **tanda tangan nggak diverifikasi di sini**)
   - `token` maksimal 8192 byte, query maksimal 16000 byte

6. `nativeCompleteLogin(account_id, token, session_time, vip_time, server_time)` —
   `libkipas.so` `0x30fb0` → `0x30be8`. Resolve API il2cpp lewat nama
   (`il2cpp_class_from_name`, `il2cpp_field_static_get_value`, dst) lalu menulis token ke field statis.

## Yang bisa diganti

Semua lapisan auth bisa diambil alih:

- `CONFIG_URL` cuma string di dex → bisa ditambal ke JSON kita sendiri.
- `core_url` kita yang tentukan.
- Halaman `/chrono/login` kita yang serve; cukup langsung redirect ke `/chrono/complete`.
- JWT boleh karangan, asal tiga bagian dipisah titik dan base64url.

## Catatan teknis

- `libkipas.so` **tidak terenkripsi** (beda dengan `libil2cpp.so`). 335 KB, ARM (bukan Thumb), export JNI jelas.
- Package `com.kipas.studio`, ditandatangani "K Studio", armeabi-v7a saja.
- Server game asli: `csoversea.castle.freefiremobile.com` → `101.32.143.x`.
- Metadata plain, skema protokol sudah diambil (2.070 message).
- `.text` `libil2cpp.so` terenkripsi; dump dari memory belum berhasil karena aplikasi berhenti di dialog login sebelum Unity jalan.
