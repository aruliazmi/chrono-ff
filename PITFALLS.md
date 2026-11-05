# PITFALLS — jebakan yang sudah kena

Baca ini sebelum ngedit `chrono_srv.py`. Semua ini bikin bug yang susah dilacak
dari sisi client.

---

## 1. `SERVER_TIME` dibekukan sekali saat import → "connection error + relogin"

**Gejala:** main normal di lobby sebentar, terus muncul notif *connection error*
dan dipaksa relogin.

**Akar masalah:** dulu ada `SERVER_TIME = int(time.time())` di scope module.
Nilainya dihitung **sekali** pas proses start, lalu dipakai selamanya. Setelah
service hidup lebih dari ~24 jam:

- `server_time` yang dikirim ke client udah basi (ketauan drift 2 jam 2 menit)
- `session_time` dan `exp` token juga basi
- client (`libkipas.so`: `nativeCompleteLogin`) balikin `false`
- → `SessionRejected` → session dibersihin → dipaksa login ulang

**Bukti:** `/chrono/session` balikin `server_time` 10:24:33 padahal jam asli
12:27:04. Semua 40 token client yang ketangkep lewat `req.log` udah lewat
67–92 jam.

**Fix:** hitung waktu **per-request**. `srv_now()` balikin `int(time.time())`
saat dipanggil; `mint_token()`, `handoff()`, handler `/chrono/session`, dan
`login_answer` semuanya pakai itu. Jangan pernah simpan waktu di scope module.

**Cek:** drift harus ~0 detik.

```bash
curl -s -XPOST http://127.0.0.1:8443/chrono/session \
  -H 'Content-Type: application/json' -d '{}' \
| python3 -c "import sys,json,time; d=json.load(sys.stdin); print('drift', int(time.time())-d['server_time'])"
```

---

## 2. Ack mutasi tidak boleh canned — harus dibangun dari state user

Body mutasi (`ChangeClothes`, `ChooseSlots`, ...) itu **echo balik state akun
lengkap**. Client baca isi ack sebagai keadaan final, jadi ack hasil rekaman
bakal nunjukin item milik orang yang direkam, bukan user yang request →
equip kelihatan "gagal" (padahal store-nya udah bener).

**Aturan:** tiap ack mutasi dibangun `build_mutation_ack(name, store, req)`
dari store user yang request. Jangan pernah balikin byte hasil rekaman buat mutasi.

Dua kasus yang sempat salah:
- Equip character juga harus ganti blob model (`CHAR_BLOB`, 35 karakter) di
  dalam ack — kalau nggak, baju ganti tapi model tetap yang lama.
- `ChooseEmote` nyimpen field yang salah (slot ke-simpen, bukan emote id).
  Skema aslinya: `f1 = slot`, `f2 = emote_id`.

**Cek:** `python3 verify_ack.py` — snapshot + restore store, jadi nggak bisa
ngerusak akun. Keluar `3x True` = aman.

---

## 3. Body sampah tidak boleh bikin 502

Scanner internet / fuzz ngirim body random ke `/core/*`. Dulu ini nge-crash
handler (39× 502). Sekarang: semua exception ditangkep → balas **200 body kosong**.
Client tetap jalan, scanner dapet apa-apa.

Kalau nambah endpoint baru, bungkus parsing-nya di try/except yang sama. Jangan
biarin exception naik ke level HTTP.

Cek: `python3 replay.py ChangeClothes 00` harus balas 200, bukan 502.

---

## 4. `char_blob(None)` TypeError

Ada path yang panggil `char_blob` dengan `None` (akun baru / field kosong).
Bikin `char_blob` defensif: `None`/kosong → blob default, bukan exception.

---

## 5. Timer/defer saat init

Kalau tambah timer atau kode yang butuh state runtime, jangan jalanin saat
import module. Defer ke request pertama, atau `srv_now()`-nya bakal salah lagi.

---

## 6. APK cuma 32-bit → error `-16` di device 64-bit

**Gejala:** install gagal, `Installation failed! (Error code: -16)`, atau
`INSTALL_FAILED_CPU_ABI_INCOMPATIBLE`.

**Sebab:** APK-nya cuma punya `lib/armeabi-v7a` (32-bit ARM). Device modern
(`abilist = x86_64,arm64-v8a,x86`) nggak punya bridge arm32, jadi nolak.
APK asli dari K Studio juga 32-bit — nggak ada build arm64.

**Cek ABI device:**
```bash
adb shell getprop ro.product.cpu.abilist
adb shell getprop ro.product.cpu.abilist32
```

**Jalan keluar:** emulator/device yang masih support arm32 — LDPlayer Android 9,
BlueStacks 5 N32, MuMu 12. AVD Google Android 14 x86_64 nggak bisa.

Patch kita nggak ngubah `AndroidManifest.xml` atau `.so` — kalau md5 sama dengan
APK asli, berarti bukan patch-nya.

---

## 7. Jangan tulis unit systemd langsung dari editor

Tulis/`cp` dari folder repo ke `/etc/systemd/system/`. Nulis langsung ke path
itu diblokir.

## 8. Restart pakai `systemctl restart chrono.service`

Sesudah edit `chrono_srv.py`, `py_compile` dulu, baru restart. Service lama
tetap pakai kode lama sampai di-restart.
