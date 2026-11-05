# CHRONO FF — self-host backend + reversing

Reverse-engineering & drop-in replacement backend buat **CHRONO Project 1.56.1**
(FREE FIRE private server, package `com.kipas.studio`).

Semua hasil di repo ini datang dari runtime / file APK — bukan tebakan.
`chrono_srv.py` sekarang benar-benar dipakai jadi backend server yang jalan.

> Repo ini buat server sendiri. APK klien & binary besar nggak diikutkan — lihat
> [Yang tidak di-commit](#yang-tidak-di-commit).

---

## Cara kerja (rantai bootstrap)

1. `ChronoConfig.CONFIG_URL` → JSON konfigurasi (ditambal ke domain kita sendiri).
   Isinya: `version`, `core_url`, `version_url`, `resource_url`.
2. WebView dibuka ke `<core_url>/chrono/login`.
3. Sukses → redirect ke `/chrono/complete?handoff=<JSON urlencoded>`, berisi
   `account_id`, `token`, `session_time`, `vip_time`, `server_time`.
4. Validasi di Java: `account_id` cocok `[0-9]{1,20}`, `token` cocok pola JWT
   `x.y.z`, panjang ≤ 8192. **Tanda tangan JWT nggak diverifikasi.**
5. `nativeCompleteLogin(account_id, token, session_time, vip_time, server_time)`
   di `libkipas.so` (`0x30fb0`) → resolve API il2cpp → tulis token ke field statis.
6. Semua request game lewat `POST /core/<Endpoint>`, body **AES-128-CBC** (PKCS7).

Konsekuensinya: seluruh lapisan auth bisa diambil alih. `core_url` kita yang
tentukan, `/chrono/login` kita yang serve, JWT boleh karangan.

## Enkripsi body

- `POST /login/MajorLogin` — `application/x-www-form-urlencoded` (padahal biner)
- Body: **AES-128-CBC**, PKCS7, dari byte 0
- Key & IV konstan di runtime (detail lengkap di [`CRYPTO.md`](CRYPTO.md))
- Balasan protobuf **tidak** terenkripsi

Skema protobuf lengkap (2.070 message) ada di `ff.proto` / `schema.txt`.

---

## Jalanin sendiri

Butuh: Python 3.10+, `pip install cryptography`, cert TLS (Let's Encrypt atau
self-signed; `ca/` ada contoh script bikin CA + server cert).

```bash
pip install cryptography

# self-host penuh (default): jawab semua endpoint sendiri, tanpa server asli
SELF=1 python3 chrono_srv.py

# mode proxy: teruskan ke server asli sambil merekam body/resp buat analisa
PROXY=1 UPSTREAM=https://core.chronoprojects.com python3 chrono_srv.py
```

Start otomatis pakai systemd (contoh unit di `chrono.service`; `cp` ke
`/etc/systemd/system/`, jangan ditulis langsung dari editor).

Semua path default ke folder repo (`FF_DIR` buat override), jadi bisa di-clone
di mana aja.

### Verifikasi

```bash
python3 verify_ack.py     # 5 cek: ack mutasi harus echo state user, bukan rekaman
python3 e2e_equip.py      # equip tiap kategori lalu cek GET endpoint nge-reflect
python3 replay.py <Endpoint> [hex]   # replay request mutasi, dump ack-nya
python3 pbdump.py         # pretty-print protobuf tanpa schema
```

---

## Yang sudah dikerjakan

**Reversing / pembongkaran**
- [x] Rantai bootstrap + WebView login dipetakan (`CHRONO-MAP.md`)
- [x] Format request/balasan `MajorLogin` dibongkar, skema AES-128-CBC ketemu (`CRYPTO.md`)
- [x] `libkipas.so` dianalisa: export JNI, `nativeCompleteLogin` di `0x30fb0` → `0x30be8`
- [x] Metadata il2cpp di-dump: **2.070 message**, jadi `ff.proto` + `schema.txt` + `types.json`
- [x] Smali bootstrap (38 file) + decompile Java (`jk/sources`) — logika login bisa dibaca
- [x] Endpoint API + URL server asli terpetakan (`urls.json`, 14 entri)
- [x] Rekaman balasan asli **97 endpoint** (`/core/*`)

**Server self-host (`chrono_srv.py`, 1.250 baris)**
- [x] Serve config + `/chrono/login` + `/chrono/complete` + handoff
- [x] `/chrono/session`, `/chrono/consent`, `/chrono/logout` dijawab sendiri
- [x] Dekripsi body AES-128-CBC + parse protobuf generik
- [x] **89 endpoint** `/core/*` dijawab dari canned response hasil rekaman
- [x] Mode `PROXY=1` ke server asli — rewrite header Origin/Referer, teruskan cookie, rekam body/resp
- [x] `/apk` + `/healthz` (buat tes & distribusi)
- [x] Anti-garbage: body rusak → 200 kosong, **nggak pernah 502**
- [x] Log request + pruning otomatis (`req.log`, `change.log`)

**Equip / mutasi (state akun beneran)**
- [x] `store.py` — state per akun di `players/<id>.json`, bertahan setelah relog
- [x] Handler khusus 11 endpoint: `GetLoginData`, `GetBackpack`, `GetPetList`,
      `ChangeClothes`, `ChooseSlots`, `ChooseEmote`, `ChooseShow`, `ChooseBanner`,
      `ChooseHeadPic`, `SelectPet`, `ChooseLoadout`
- [x] Ack dibangun **dinamis dari state user** (canned bikin equip "gagal" — client
      baca isi ack sebagai state final)
- [x] Equip character ikut ganti blob model (`CHAR_BLOB`, 35 karakter)
- [x] `verify_ack.py` snapshot + restore store, jadi verifikasi nggak bisa ngerusak akun
- [x] Fuzz 72 request → 72 lolos, 0 crash

**Bug yang ketemu & difix**
- [x] 502 crash pas body sampah → `char_blob` defensif + handler try/except → 200 kosong
- [x] Ack canned = akar "equip gagal" → dibangun dinamis dari store
- [x] `ChooseEmote` salah simpan (ke-simpan slot, bukan item id) → parse benar (f1=slot, f2=emote)
- [x] **"Connection error + disuruh relogin" saat main** → `SERVER_TIME` dibekukan
      sekali saat import, jadi setelah service hidup >24 jam `server_time`/`exp`
      udah basi → `nativeCompleteLogin` balikin false → `SessionRejected`.
      Fix: `srv_now()` per-request. Lihat [`PITFALLS.md`](PITFALLS.md).

**Tooling**
- [x] `pbdump.py` — protobuf tanpa schema
- [x] `replay.py` — replay request mutasi & dump ack
- [x] `ffsrv.py` — kerangka listener game port, log frame mentah
- [x] `gen_proto.py` — generate `.proto` dari `types.json` il2cpp

---

## Yang belum

**Blocker hardware**
- [ ] **APK nggak bisa install di device 64-bit-only.** APK-nya `armeabi-v7a`
      doang (32-bit ARM); device `abilist = x86_64,arm64-v8a,x86` nolak dengan
      error `-16` = `INSTALL_FAILED_CPU_ABI_INCOMPATIBLE`. APK asli dari K Studio
      juga 32-bit. **Nggak ada build arm64 dari game ini.** Jalan keluarnya:
      emulator/device yang masih punya bridge arm32 (LDPlayer Android 9, BlueStacks N32).
- [ ] Submit ke Google Play — nggak relevan (private server), skip.

**Fungsional**
- [ ] **28 dari 89 endpoint canned isinya 0 byte** → client dapet balasan kosong
      (`GetInstallmentItems`, `GetBlockList`, `GetManualAllMapRewardStates`,
      `SelectPetSkill`, `SelectPetSkin`, dll). Butuh rekaman ulang atau body sintetis.
- [ ] **8 endpoint belum ada canned-nya**: `ChoosePin`, `Database`, `ReadMail`,
      `app`, `archives`, `conf`, `lang`, `paragraph`
- [ ] Handler khusus baru 11 dari 97 endpoint — sisanya masih canned statis,
      jadi item/clan/friend activity **nggak nyimpen state per akun**
- [ ] **Auth token nggak divalidasi.** Server nerima Bearer apa aja dan ambil `sub`
      dari token; nggak cek tanda tangan atau `exp`. Cukup buat single-player
      self-host, tapi bukan buat publik.
- [ ] In-game connection error pas matchmaking / open world — belum dipetakan
- [ ] Emote/skin per item varian (cuma `equipped_emote` tunggal) belum dipisah per slot

**Gameplay jaringan**
- [ ] Il2CPP `.text` masih terenkripsi — dump dari memory gagal karena app berhenti
      di dialog login sebelum Unity jalan
- [ ] Protokol game (R UDP/TCP) belum dipetakan — `ffsrv.py` masih cuma logger
- [ ] Peta/matchmaking server belum ada
- [ ] Anti-cheat (`libanogs.so`) belum dilewati

---

## Yang tidak di-commit

Binary yang sengaja di luar git (ukuran + lisensi):

- **APK klien** (~710 MB + `.obb`) — nggak ikut, dan nggak bisa dishare
- **canned response mentah non-core** (`resp-<ts>-*.bin`) — bisa direkam sendiri
  dengan jalankan `PROXY=1` sekali
- **`ca/*.key`, `chrono.keystore`** — rahasia, di-`.gitignore`
- `libil2cpp-1.56.1-armv7.zip`, `classes.dex`, output tool il2cpp — turunan, bisa di-regenerate
- **tool pihak ketiga** (`Il2CppDumper` dari Perfare — `.exe`/`.dll` + script
  Ghidra/IDA) — bukan kode proyek ini, download sendiri dari repo Perfare

Canned response `/core/*` yang bikin server jalan **DI-commit** (5 MB) — kalau
nggak ada, self-host cuma balikin body kosong.

---

## Peta file

```
chrono_srv.py    server: TLS, /core/*, /chrono/*, /login/*, /apk, /healthz
store.py         state akun per-user (players/<id>.json)
verify_ack.py    5 cek ack mutasi (snapshot/restore store)
e2e_equip.py     end-to-end equip tiap kategori
replay.py        replay request mutasi + dump ack
pbdump.py        pretty-print protobuf tanpa schema
ffsrv.py         listener game port (log frame mentah)
gen_proto.py     types.json il2cpp -> .proto
aes.js/aes2.js   Frida: tangkap key + IV AES dari il2cpp
dump-*.js        Frida: dump libil2cpp.so / global-metadata.dat dari memory
ff.proto         skema protobuf (2.070 message)
schema.txt       dump schema il2cpp
types.json       dump tipe il2cpp (input gen_proto.py)
urls.json        endpoint API + server asli
CHRONO-MAP.md    peta bootstrap & auth
CRYPTO.md        skema enkripsi body + detail MajorLogin
PITFALLS.md      jebakan yang sudah kena (baca sebelum ngedit)
ca/              contoh CA + server cert (key di-.gitignore)
jk/sources/      decompile Java bootstrap
minisrc/smali/   38 smali com/kstudio/bootstrap
resp-core_*.bin  268 canned response /core/*
chrono.service   contoh unit systemd
```

## Kredit

Hasil bongkar `chrono.apk` + server K Studio. Dump il2cpp pakai
[Il2CppDumper](https://github.com/Perfare/Il2CppDumper) (Perfare).
