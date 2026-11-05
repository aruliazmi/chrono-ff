# CHRONO — enkripsi body ketemu

Tanggal: 31 Okt 2026. Semua dari runtime, bukan tebakan.

## Skema

- `POST /login/MajorLogin`, `Content-Type: application/x-www-form-urlencoded` (padahal isinya biner)
- Body: **AES-128-CBC**, PKCS7, seluruh body termasuk byte 0
- Key dan IV **berbeda tiap sesi**, dibuat saat aplikasi jalan (kemungkinan turunan `ANDROID_AES_PASSWORD` + device/openid)
- Diambil dari hook `System.Security.Cryptography.RijndaelManaged::CreateEncryptor` (ARM), titik `entry+4`

Key/IV sesi terakhir (31 Okt, 10:12):

```
KEY 1860a234cf6f8b853df690344be791dd
IV  02f5989ec026b2dfb24421ad1a9f908d
```

Key lain yang juga muncul di awal start (AES-256, dipakai untuk hal lain):

```
KEY 4101886d6295dcf9727466e4e016401dfeb7b957b6542159a31c846a4b9f3745
IV  d2a1a34df9d8b579c56f913b12608a70
```

## Isi MajorLogin (setelah didekripsi, 1008 byte)

```
3  str  '2026-10-31 10:12:29'
4  str  'free fire'
5  varint 1
7  str  '1.56.10'
8  str  'Android OS 9 / API-28 (PQ3A.190705.10211540/G9700FXXU1APFO)'
9  str  'Handheld'
10 str  'PSN'
11 str  'WIFI'
12 varint 1280
13 varint 720
14 str  '320'
15 str  'ARMv7 VFPv3 NEON VMH | 2865 | 4'
16 varint 1
17 group
```

Field 17 dst belum diparse (pakai start/end group). Sisanya kemungkinan data akun, openid, token, region.

## Cara reproduksi

1. gadget ARM di dalam APK (`System.loadLibrary("gadget")` di `ObbBootstrapActivity.onCreate`)
2. `adb forward tcp:27042 tcp:27042`
3. `frida -H 127.0.0.1:27042 Gadget -l aes2.js`
4. tunggu `total hook: 2`, tap "tap to begin"

## Catatan lingkungan

- Frida **wajib** ARM. Frida x86 bikin trampoline x86 → SIGILL di `libhoudini`.
- `Process.enumerateModules()` nggak mendaftar `libil2cpp.so` (houdini). Base dibaca dari `/proc/self/maps`, export pakai offset (nama export disamarkan Caesar +5).
- `Interceptor.attach` di entry gagal decode; pakai `entry+4`.
- `setprop wrap.*` memaksa proses jalan sebagai x86 → semua `.so` ARM ditolak. Hapus dengan reboot.
- Config gadget harus di `/data/data/com.kipas.studio/files/`, bukan di dalam APK (file `.json` nggak ikut diekstrak).

## Balasan MajorLoginRes (protobuf polos, TIDAK terenkripsi)

Diambil dari server asli lewat proxy. 629 byte:

```
1  varint  <account_id>
2  str     'ID'
3  str     'ID'
4  str     'ID'
5  str     ''
6  str     'ID'
7  str     'ID'
8  str     <JWT, 553 byte>
9  varint  86398
10 str     'https://core.chronoprojects.com/core'
11 varint  0
12 varint  0
```

Endpoint berikutnya setelah MajorLogin: `POST /core/GetLoginData` (body juga AES).

Error dari server berbentuk JSON biasa: `{"ok":false,"code":"INVALID_TOKEN","error":"..."}`.

## Gadget vs crash

Gadget ARM yang dimuat lewat `System.loadLibrary` di `onCreate` bikin `SIGSEGV 0xdead0000` di `libhoudini` tepat setelah `CHRONO game login accepted`. APK tanpa gadget lancar sampai lobby. Karena key AES-nya konstanta, gadget nggak diperlukan lagi untuk kerja normal.

## Proxy

`chrono_srv.py` bisa jadi perantara penuh ke server asli:
- `PROXY=1` → teruskan `/login/`, `/core/`, `/chrono/` ke `UPSTREAM`
- header `Origin`/`Referer` ditulis ulang ke domain asli
- `Set-Cookie` dan cookie klien diteruskan
- body request dan balasan direkam ke `body-*.bin` / `resp-*.bin`
