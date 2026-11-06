#!/usr/bin/env python3
"""chrono_srv.py — tiruan bootstrap CHRONO: config + halaman login + handoff.

Jalan: python3 chrono_srv.py
HTTPS di :443 pakai cert Let's Encrypt untuk 43-153-205-238.sslip.io.
"""
import ssl, json, time, base64, os, sys, glob, hmac, hashlib, urllib.error
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from urllib.parse import quote
import store

# --- dir kerja: default = folder file ini, overridable via env FF_DIR ---
BASE = os.environ.get("FF_DIR") or os.path.dirname(os.path.abspath(__file__))

HOST = "43-153-205-238.sslip.io"
PROXY = os.environ.get("PROXY","1")=="1"
SELF = os.environ.get("SELF","1")=="1"
REALLOGIN = os.environ.get("REALLOGIN","0")=="1"
UPSTREAM = os.environ.get("UPSTREAM","https://core.chronoprojects.com")
CERT = "/etc/letsencrypt/live/%s/fullchain.pem" % HOST
KEY = "/etc/letsencrypt/live/%s/privkey.pem" % HOST
PAD = os.environ.get("PAD", "")

ACCOUNT_ID = os.environ.get("ACCOUNT_ID", "12497454")
# --- token: HS256 asli (bukan "b64(b'chrono-local')" lagi) + umur sesi -----------
# Rahasia di-inject lewat env FF_SECRET (systemd Environment=). Fallback statis cuma
# biar dev lokal nggak ngamuk; JANGAN biarin ini kepakai di deploy publik.
_jf = os.path.join(os.path.dirname(os.path.abspath(__file__)), ".token_secret")
FF_SECRET = os.environ.get("FF_SECRET", "").encode()
if not FF_SECRET:
    try:
        FF_SECRET = open(_jf, "rb").read().strip()
    except OSError:
        FF_SECRET = b"chrono-dev-secret-jangan-dipakai-di-publik"
TOKEN_TTL = int(os.environ.get("FF_TOKEN_TTL", "2592000"))   # 30 hari — dulu 86400
# (24 jam) bikin client kena 'error occurred please relogin' tiap hari begitu
# token JWT-nya lewat & STRICT_TOKEN nolak -> fallback akun capture.
# id akun ASLI di rekaman (GetLoginData f1) — beda dari ACCOUNT_ID default.
# Retag nangkep DUA-DUANYA: 12534902 (rekaman baru) & 12497454 (default lama).
REC_ACCOUNT = os.environ.get("FF_REC_ACCOUNT", "12534902")
OLD_ACCOUNTS = {int(ACCOUNT_ID), int(REC_ACCOUNT)}
# kalau 1, token tanpa tanda tangan sah / kadaluarsa DITOLAK (fallback ke ACCOUNT_ID)
STRICT_TOKEN = os.environ.get("FF_STRICT_TOKEN", "0") == "1"
# jangan bekukan waktu di module scope — pakai srv_now() per-request (lihat bawah)


def _similar_accounts(aid):
    """Cari akun yang ID-nya MIRIP (beda leading zero / kurang-lebih digit)
    buat nolong user yang salah ketik ID pas login. Contoh: login "6666666"
    padahal akun aslinya "666666", atau "061003" vs "61003"."""
    try:
        pdir = os.path.join(BASE, "players")
        cands = []
        for f in os.listdir(pdir):
            if not f.endswith(".json"):
                continue
            other = f[:-5]
            if other == aid or not other.isdigit():
                continue
            if (other.lstrip("0") == aid.lstrip("0")
                    or other[:4] == aid[:4] or other[-4:] == aid[-4:]):
                cands.append(other)
        cands = sorted(set(cands))[:3]
        if cands:
            return "Mungkin maksudmu: %s ?" % ", ".join(cands)
    except Exception:
        pass
    return ""


def load_canned():
    import glob as _g
    d = {}
    for f in _g.glob(BASE + "/resp-core_*.bin"):
        name = f.split("resp-core_")[1].rsplit("-", 1)[0]
        if name not in d or f > d[name]:
            d[name] = f
    return {k: open(v, "rb").read() for k, v in d.items()}

CORE_RESP = load_canned()


def pb_varint(out, n):
    while True:
        b = n & 0x7F
        n >>= 7
        out.append(b | (0x80 if n else 0))
        if not n:
            return


def pb_key(out, field, wt):
    """Tulis key protobuf — field >31 butuh varint 2-byte, jadi JANGAN append 1 byte."""
    pb_varint(out, (field << 3) | wt)


def pb_bytes(out, field, b):
    pb_key(out, field, 2)
    pb_varint(out, len(b))
    out.extend(b)


def pb_str(out, field, s):
    pb_bytes(out, field, s.encode() if isinstance(s, str) else s)


def pb_int(out, field, n):
    pb_key(out, field, 0)
    pb_varint(out, n)


def pb_rewrite_bytes(buf, field, newval):
    """Ganti (atau sisipkan kalau belum ada) field bytes top-level; sisanya verbatim."""
    out = bytearray()
    i = 0
    done = False
    while i < len(buf):
        st = i
        try:
            key, i = parse_varint(buf, i)
        except ValueError:
            out.extend(buf[st:])
            break
        f, wt = key >> 3, key & 7
        if wt == 0:
            try:
                _, i = parse_varint(buf, i)
            except ValueError:
                out.extend(buf[st:])
                break
            if f == field:
                done = True
                pb_bytes(out, field, newval)
            else:
                out.extend(buf[st:i])
        elif wt == 2:
            try:
                ln, j = parse_varint(buf, i)
            except ValueError:
                out.extend(buf[st:])
                break
            if j + ln > len(buf):
                out.extend(buf[st:])
                break
            if f == field:
                done = True
                pb_bytes(out, field, newval)
            else:
                out.extend(buf[st:j + ln])
            i = j + ln
        elif wt == 1:
            out.extend(buf[st:st + 9]); i = st + 9
        elif wt == 5:
            out.extend(buf[st:st + 5]); i = st + 5
        else:
            out.extend(buf[st:])
            break
    if not done and field:
        pb_bytes(out, field, newval)
    return bytes(out)


AES_KEY = bytes.fromhex("1860a234cf6f8b853df690344be791dd")
AES_IV = bytes.fromhex("02f5989ec026b2dfb24421ad1a9f908d")


def aes_decrypt(b):
    from cryptography.hazmat.primitives.ciphers import Cipher, algorithms, modes
    c = Cipher(algorithms.AES(AES_KEY), modes.CBC(AES_IV))
    p = c.decryptor().update(b) + c.decryptor().finalize()
    pad = p[-1]
    if 0 < pad <= 16 and p[-pad:] == bytes([pad]) * pad:
        p = p[:-pad]
    return p


def parse_varint(b, i):
    v = 0; s = 0
    while i < len(b):
        c = b[i]; i += 1
        v |= (c & 0x7F) << s; s += 7
        if not c & 0x80:
            return v, i
        if s > 63:
            break
    raise ValueError("varint out of range")


def iter_fields(buf):
    """Generator (field, wiretype, value) untuk protobuf. value = int (wt0) atau bytes (wt2)."""
    i = 0
    while i < len(buf):
        try:
            k, i = parse_varint(buf, i)
        except (ValueError, IndexError):
            return
        f, wt = k >> 3, k & 7
        if f == 0:
            return
        if wt == 0:
            try:
                v, i = parse_varint(buf, i)
            except (ValueError, IndexError):
                return
            yield f, wt, v
        elif wt == 2:
            try:
                n, j = parse_varint(buf, i)
            except (ValueError, IndexError):
                return
            if j + n > len(buf):
                return
            i = j + n
            yield f, wt, buf[j:i]
        elif wt == 5:
            if i + 4 > len(buf):
                return
            i += 4
            yield f, wt, b""
        elif wt == 1:
            if i + 8 > len(buf):
                return
            i += 8
            yield f, wt, b""
        else:
            return


def parse_changeclothes(body):
    """Body terdekripsi. Kembali (suit_id, blob24)."""
    i = 0; suit = 0; blob = b""
    while i < len(body):
        k = body[i]; i += 1
        f, wt = k >> 3, k & 7
        if wt == 0:
            v, i = parse_varint(body, i)
            if f == 1:
                suit = v
        elif wt == 2:
            n, i = parse_varint(body, i)
            v = body[i:i + n]; i += n
            if f == 2:
                blob = v
        else:
            break
    return suit, blob


def split_backpack(tpl):
    """Pecah template backpack jadi (field1_raw, field2_content, items_raw)."""
    i = 0
    f1 = b""; f2 = b""
    items = b""
    while i < len(tpl):
        start = i
        k = tpl[i]; i += 1
        f, wt = k >> 3, k & 7
        _j = None; _n = None
        if wt == 0:
            _, i = parse_varint(tpl, i)
        elif wt == 2:
            _n, _j = parse_varint(tpl, i)
            i = _j + _n
        elif wt == 1:
            i += 8
        elif wt == 5:
            i += 4
        else:
            break
        if f == 1:
            f1 = tpl[start:i]
        elif f == 2:
            f2 = tpl[_j:_j + _n]
            items = tpl[i:]
            break
    return f1, f2, items


def parse_f2(f2):
    """Ambil sub-field 7 dan 9 (bytes) dari header backpack."""
    i = 0; f7 = f9 = b""
    while i < len(f2):
        k = f2[i]; i += 1
        f, wt = k >> 3, k & 7
        if wt == 0:
            _, i = parse_varint(f2, i)
        elif wt == 2:
            n, j = parse_varint(f2, i)
            v = f2[j:j + n]; i = j + n
            if f == 7:
                f7 = v
            elif f == 9:
                f9 = v
        elif wt == 1:
            i += 8
        elif wt == 5:
            i += 4
        else:
            break
    return f7, f9


def build_f2(suit, blob, f7, f9, emote_blob=b""):
    o = bytearray()
    pb_int(o, 1, suit)
    pb_int(o, 2, 0)
    pb_bytes(o, 3, blob)
    pb_int(o, 5, 0)
    pb_int(o, 6, 0)
    pb_bytes(o, 7, f7)
    pb_bytes(o, 8, emote_blob)     # f8 = emote slots {1:slot, 2:emote_id}
    pb_bytes(o, 9, f9)
    pb_int(o, 12, 0)
    return bytes(o)


def _decode_tok(tok):
    """Ambil payload JWT tanpa verifikasi (dipakai cuma buat fallback non-strict)."""
    for part in tok.split("."):
        try:
            pad = part + "=" * (-len(part) % 4)
            d = json.loads(base64.urlsafe_b64decode(pad.replace("-", "+").replace("_", "/")))
            if isinstance(d, dict) and "sub" in d:
                return d
        except Exception:
            continue
    return None


def acct_from_auth(headers):
    """Akun pemanggil = `sub` token, TAPI tanda tangan & exp diverifikasi dulu.

    STRICT_TOKEN=1  -> token cacat/kadaluarsa DITOLAK (jatuh ke ACCOUNT_ID).
    STRICT_TOKEN=0  -> tetap dipakai (mode dev), tapi dicap di log.
    """
    a = headers.get("Authorization", "")
    tok = a.split("Bearer", 1)[-1].strip()
    if not tok:
        return ACCOUNT_ID
    d = verify_token(tok)
    if d:
        return str(d["sub"])
    d = _decode_tok(tok)
    if d and not STRICT_TOKEN:
        global _TOKEN_WARNED
        if not _TOKEN_WARNED:
            _TOKEN_WARNED = True
            sys.stderr.write("TOKEN cacat/tanpa-tanda-tangan diterima (STRICT_TOKEN=0): sub=%s\n" % d["sub"])
        return str(d["sub"])
    if d:
        sys.stderr.write("TOKEN cacat DITOLAK (STRICT_TOKEN=1): sub=%s -> %s\n" % (d.get("sub"), ACCOUNT_ID))
    return ACCOUNT_ID


def build_login_data(d):
    """LoginData DIREBUILD per akun dari template rekaman terakhir.

    f1 (account_id), f4 (nickname), f23 (server_time) ditimpa sesuai akun.
    Sisanya verbatim — layout identitas harus persis seperti rekaman."""
    import glob as _g
    fs = sorted(_g.glob(BASE + "/resp-core_GetLoginData-*.bin"))
    base = open(fs[-1], "rb").read()
    acct = str(d.get("account_id") or ACCOUNT_ID)
    out = stamp(base, acct, "GetLoginData")
    out = out if out is not base else _stamp(base, acct, [(1,)])   # akun == ACCOUNT_ID tetap di-stamp
    nick = str(d.get("nickname") or ("Player" + acct[-5:]))
    out = pb_rewrite_bytes(out, 4, nick.encode())          # nickname
    out = pb_rewrite_int(out, 23, srv_now())               # server_time
    return out


def pb_rewrite_int(buf, field, newval):
    """Ganti field varint top-level; sisanya verbatim."""
    out = bytearray()
    i = 0
    while i < len(buf):
        st = i
        try:
            key, i = parse_varint(buf, i)
        except ValueError:
            out.extend(buf[st:]); break
        f, wt = key >> 3, key & 7
        if wt == 0:
            try:
                _, i = parse_varint(buf, i)
            except ValueError:
                out.extend(buf[st:]); break
            if f == field:
                pb_int(out, field, int(newval))
            else:
                out.extend(buf[st:i])
        elif wt == 2:
            try:
                ln, j = parse_varint(buf, i)
            except ValueError:
                out.extend(buf[st:]); break
            if j + ln > len(buf):
                out.extend(buf[st:]); break
            out.extend(buf[st:j + ln]); i = j + ln
        elif wt == 1:
            out.extend(buf[st:st + 9]); i = st + 9
        elif wt == 5:
            out.extend(buf[st:st + 5]); i = st + 5
        else:
            out.extend(buf[st:]); break
    return bytes(out)


_BACKPACK_TPL = None


def backpack_template(item_type=None):
    """Template GetBackpack. Client memanggil endpoint ini dengan `item_type`
    BERBEDA (f1 di proto_CSGetBackpackReq) dan server ASLI balas item BERBEDA:
      item_type absent/1 -> backpack utama (kategori 301/203/710/... ~355KB)
      item_type 9       -> kategori lain (907/902/901/903/... ~40KB)
    Dulu kita selalu balas template TERBESAR -> item_type 9 (skin backpack/tas)
    nggak ketemu -> skin yang di-equip nggak nampil di lobby/profil.
    Pilih template dengan kategori item yang cocok."""
    global _BACKPACK_TPL
    import glob as _g, os as _o
    fs = _g.glob(BASE + "/resp-core_GetBackpack-*.bin")
    if not fs:
        return b""
    if item_type:
        # cari template yang kategori item-nya cocok dengan item_type.
        # Item ID berpola <kategori><6 digit>, mis. item_type=9 -> 907192501,
        # 902000191 (awalan 9). Skor = jumlah item yang kategorinya == item_type.
        it = int(item_type)
        best, best_score = None, 0
        for f in fs:
            b = open(f, "rb").read()
            score = 0
            for fld, wt, v in iter_fields(b):
                if fld == 3 and wt == 2:
                    for g, gwt, gv in iter_fields(v):
                        if g == 1 and gwt == 0 and len(str(int(gv))) >= 9 and int(str(gv)[0]) == it:
                            score += 1
            if score > best_score:
                best, best_score = f, score
        if best and best_score > 0:
            return open(best, "rb").read()
    if _BACKPACK_TPL is None:
        fs.sort(key=lambda x: _o.path.getsize(x), reverse=True)
        _BACKPACK_TPL = open(fs[0], "rb").read()
    return _BACKPACK_TPL


def _skill_entries(skills, base=None):
    """f5 = equiped_skills (repeated AvatarSkillSlot {1=slot_id, 2=skill_id}).
    skills = {slot: skill_id} milik akun. None = belum punya state (ikut
    template); {} = eksplisit kosong (akun baru) -> TANPA skill, jangan
    warisi skill akun rekaman. Return: list bytes."""
    if skills is None:
        return [v for f, wt, v in (base or []) if wt == 2]
    out = []
    for slot in sorted({0, 1, 2, 3} | {int(k) for k in skills}):
        e = bytearray()
        pb_int(e, 1, slot)
        pb_int(e, 2, int(skills.get(str(slot), skills.get(slot, 0)) or 0))
        out.append(bytes(e))
    return out


def build_equipped_state(suit, blob, skills=None, base=None):
    """Structure #2 = proto_AvatarProfile (GetPlayerPersonalShow f2 / LoginGetProfile
    / ack SelectProfile|ChangeClothes|EquipSkill): f1=suit, f2=8, f3=0, f4=blob,
    f5=equiped_skills (repeated {1=slot,2=skill}), f6=1, f9=0."""
    o = bytearray()
    pb_int(o, 1, suit)
    pb_int(o, 2, 8)
    pb_int(o, 3, 0)
    pb_bytes(o, 4, blob)
    ents = _skill_entries(skills, base)
    if not ents:
        # belum ada skill (akun baru / semua slot kosong) -> 4 slot skill 0,
        # JANGAN warisi skill akun rekaman
        for slot in range(4):
            e = bytearray()
            pb_int(e, 1, slot)
            pb_int(e, 2, 0)
            ents.append(bytes(e))
    for e in ents:
        pb_bytes(o, 5, e)
    pb_int(o, 6, 1)
    pb_int(o, 9, 0)
    return bytes(o)


# Peta char_id -> blob24 outfit default-nya. Diekstrak dari LoginGetProfile f1
# (tiap entry = satu karakter + blob bawaannya). Dipakai buat ganti character.
CHAR_BLOB = {
    101000001: "fd95e660d998a361eb9ce06180a89763c0b5ce6480c38566",
    101000005: "fa91e660ad96a361dc9ae06180a89763c0b5ce6480c38566",
    101000006: "fb91e660ae96a361dd9ae06180a89763c0b5ce6480c38566",
    101000007: "9a92e660be96a361ee9ae06180a89763c0b5ce6480c38566",
    101000008: "bf92e660cb96a361f79ae06180a89763c0b5ce6480c38566",
    101000009: "b393e6608c97a361b49be06180a89763c0b5ce6480c38566",
    101000010: "fd95e660d998a361eb9ce06180a89763c0b5ce64e793e66080c38566",
    101000011: "b894e660d597a361f29be06180a89763c0b5ce6480c38566",
    101000012: "8795e6608798a3619d9ce06180a89763c0b5ce6480c38566",
    101000013: "f695e660d498a361e69ce06180a89763c0b5ce6480c38566",
    101000014: "9896e660ed98a361fd9ce06180a89763c0b5ce6480c38566",
    101000016: "cb96e6609199a361a19de06180a89763c0b5ce6480c38566",
    101000017: "9197e660cb99a361d79de06180a89763c0b5ce6480c38566",
    101000018: "a497e660d899a361e49de06180a89763c0b5ce6480c38566",
    101000019: "e897e6608d9aa361989ee061b3bace64c0b5ce6480c38566",
    101000020: "ba98e660c99aa361d09ee06180a89763c0b5ce648ac38566",
    102000004: "9293e660d998a361eb9ce06180a89763bfb8ce6480c38566",
    102000005: "f891e660ab96a361da9ae06180a89763c0b5ce6480c38566",
    102000006: "f991e660ac96a361db9ae06180a89763c0b5ce6480c38566",
    102000007: "e092e660e096a361889be06180a89763c0b5ce6480c38566",
    102000008: "f192e660eb96a3619c9be06180a89763c0b5ce6480c38566",
    102000009: "cc93e6609797a361b99be06180a89763c0b5ce6480c38566",
    102000010: "8d94e660bc97a361db9be06180a89763c0b5ce6480c38566",
    102000011: "a194e660c897a361e79be06180a89763c0b5ce6480c38566",
    102000012: "e294e660ed97a361869ce06180a89763c0b5ce6480c38566",
    102000013: "d095e660b698a361ca9ce06180a89763c0b5ce6480c38566",
    102000014: "fc95e660d898a361ea9ce06180a89763c0b5ce6480c38566",
    102000015: "b796e6608599a361959de061dfb8ce64c0b5ce6480c38566",
    102000016: "e396e660a999a361b79de0619ab9ce64c0b5ce6480c38566",
    102000017: "8d97e660c799a361d39de06180a89763c0b5ce6480c38566",
    102000018: "a597e660d999a361e59de06180a89763c0b5ce6480c38566",
    102000019: "d297e660ff99a3618a9ee06180a89763c0b5ce6480c38566",
    102000021: "8c98e660a59aa361ac9ee06180a89763c0b5ce6480c38566",
    102000022: "bd98e660cc9aa361d39ee06180a89763c0b5ce6480c38566",
    102000024: "8299e660859ba3618a9fe06180a89763c0b5ce6480c38566",
}


def parse_req_fields(plain):
    """Parse request protobuf -> {field: [(wt, value)]} (semua kejadian)."""
    out = {}
    for f, wt, v in iter_fields(plain):
        out.setdefault(f, []).append((wt, v))
    return out


def char_blob(char_id):
    try:
        h = CHAR_BLOB.get(int(char_id))
    except (TypeError, ValueError):
        return b""
    return bytes.fromhex(h) if h else b""


def is_equipped(content):
    """Deteksi sub-message = equipped-state (structure #2)."""
    try:
        f2 = f6 = None
        has4 = has5 = has1 = False
        i = 0
        while i < len(content):
            k = content[i]; i += 1
            f, wt = k >> 3, k & 7
            if wt == 0:
                v, i = parse_varint(content, i)
                if f == 2:
                    f2 = v
                if f == 6:
                    f6 = v
                if f == 1:
                    has1 = True
            elif wt == 2:
                n, j = parse_varint(content, i)
                i = j + n
                if f == 4:
                    has4 = True
                if f == 5:
                    has5 = True
            elif wt == 1:
                i += 8
            elif wt == 5:
                i += 4
            else:
                return False
        return f2 == 8 and f6 == 1 and has4 and has5 and has1
    except Exception:
        return False


def looks_valid_msg(buf):
    """True bila buf parse penuh sebagai protobuf (wt 0/1/2/5, tanpa sisa)."""
    i = 0
    while i < len(buf):
        wt = buf[i] & 7
        if wt == 0:
            i += 1
            while i < len(buf) and buf[i] & 0x80:
                i += 1
            i += 1
        elif wt == 2:
            i += 1
            n, j = parse_varint(buf, i)
            if j + n > len(buf):
                return False
            i = j + n
        elif wt == 1:
            if i + 9 > len(buf):
                return False
            i += 9
        elif wt == 5:
            if i + 5 > len(buf):
                return False
            i += 5
        else:
            return False
    return i == len(buf)


def rewrite_equipped(buf, suit, blob, skills=None):
    """Rekursif re-serialize, ganti tiap AvatarProfile (structure #2) dgn state baru.
    skills = {slot: skill_id} milik avatar terpilih (None = ikut template)."""
    out = bytearray()
    i = 0
    while i < len(buf):
        start = i
        k = buf[i]; i += 1
        f, wt = k >> 3, k & 7
        if wt == 0:
            while i < len(buf) and buf[i] & 0x80:
                i += 1
            i += 1
            out.extend(buf[start:i])
        elif wt == 2:
            n, j = parse_varint(buf, i)
            i = j + n
            content = buf[j:i]
            if is_equipped(content):
                # pertahankan entry skill template buat slot yang nggak di-set
                base = [(g, w2, x) for g, w2, x in iter_fields(content) if g == 5 and w2 == 2]
                new_eq = build_equipped_state(suit, blob, skills, base)
                out.append(k)
                lb = bytearray()
                pb_varint(lb, len(new_eq))
                out.extend(lb)
                out.extend(new_eq)
            elif looks_valid_msg(content):
                r = rewrite_equipped(content, suit, blob, skills)
                out.append(k)
                lb = bytearray()
                pb_varint(lb, len(r))
                out.extend(lb)
                out.extend(r)
            else:
                out.extend(buf[start:i])  # string/blob bukan protobuf -> verbatim
        elif wt == 1:
            i += 8
            out.extend(buf[start:i])
        elif wt == 5:
            i += 4
            out.extend(buf[start:i])
        elif wt == 3:
            depth = 1
            while i < len(buf):
                kk = buf[i]; i += 1
                ff, ww = kk >> 3, kk & 7
                if ww == 0:
                    while i < len(buf) and buf[i] & 0x80:
                        i += 1
                    i += 1
                elif ww == 2:
                    n2, j2 = parse_varint(buf, i)
                    i = j2 + n2
                elif ww == 1:
                    i += 8
                elif ww == 5:
                    i += 4
                elif ww == 4:
                    if ff == f:
                        depth -= 1
                        if depth == 0:
                            break
                elif ww == 3:
                    depth += 1
                else:
                    break
            out.extend(buf[start:i])
        elif wt == 4:
            out.append(k)
        else:
            break
    return bytes(out)


def build_changeclothes_ack(suit, blob):
    """Ack ChangeClothes yang nge-echo state BARU, bukan stale."""
    out = bytearray()
    pb_bytes(out, 1, build_equipped_state(suit, blob))
    return bytes(out)


_CS_TEMPLATE = None


def chooseslots_template():
    global _CS_TEMPLATE
    if _CS_TEMPLATE is None:
        tpl = CORE_RESP.get("ChooseSlots", b"")
        # parse field 1 sub-fields jadi dict
        def vlocal(b, i):
            r = 0; s = 0
            while True:
                c = b[i]; i += 1
                r |= (c & 0x7F) << s; s += 7
                if not c & 0x80:
                    return r, i
        i = 0; f1 = None
        while i < len(tpl):
            k = tpl[i]; i += 1
            f, wt = k >> 3, k & 7
            if wt == 0:
                _, i = vlocal(tpl, i)
            elif wt == 2:
                n, j = vlocal(tpl, i); v = tpl[j:j + n]; i = j + n
                if f == 1:
                    f1 = v
            elif wt == 1:
                i += 8
            elif wt == 5:
                i += 4
            else:
                break
        sub = {}
        i = 0
        while i < len(f1):
            k = f1[i]; i += 1
            f, wt = k >> 3, k & 7
            if wt == 0:
                v, i = vlocal(f1, i); sub[f] = ("v", v)
            elif wt == 2:
                n, j = vlocal(f1, i); v = f1[j:j + n]; i = j + n; sub[f] = ("b", v)
            elif wt == 1:
                i += 8; sub[f] = ("64", None)
            elif wt == 5:
                i += 4; sub[f] = ("32", None)
            else:
                break
        _CS_TEMPLATE = sub
    return _CS_TEMPLATE


def parse_mutation(name, plain):
    """Parse request mutasi sesuai endpointnya.

    Tiap endpoint beda skema:
      ChooseSlots   -> f1 = array 60 slot (item id / 0)
      ChooseEmote   -> f1 = slot, f2 = emote id
      ChooseShow    -> f1 = packed varint id show
      ChooseBanner  -> f1 = packed varint id banner
      ChooseHeadPic -> f1 = packed varint id headpic
      SelectProfile -> f1 = char id
      EquipSkill    -> f1 = char id, f2 = ?, f3 = skill id
      SelectPet     -> f1 = pet id, f2 = 1
    """
    info = {}
    for f, wt, v in iter_fields(plain):
        if wt == 0:
            info[f] = v
        elif wt == 2:
            vals = []
            ii = 0
            ok = True
            while ii < len(v):
                try:
                    x, ii = parse_varint(v, ii)
                except (ValueError, IndexError):
                    ok = False
                    break
                vals.append(x)
            if ok and vals:
                info[f] = vals if len(vals) > 1 else vals[0]
    return info


def parse_loadout_ids(plain):
    """ChooseSlots request -> list item ID non-zero (field 1 array slot)."""
    ids = []
    i = 0
    while i < len(plain):
        k = plain[i]; i += 1
        f, wt = k >> 3, k & 7
        if wt == 0:
            _, i = parse_varint(plain, i)
        elif wt == 2:
            n, j = parse_varint(plain, i)
            v = plain[j:j + n]; i = j + n
            if f == 1:
                ii = 0
                while ii < len(v):
                    val, ii = parse_varint(v, ii)
                    if val:
                        ids.append(val)
                break
        elif wt == 1:
            i += 8
        elif wt == 5:
            i += 4
        else:
            break
    return ids


def varint_bytes(n):
    o = bytearray()
    while True:
        b = n & 0x7F; n >>= 7
        o.append(b | (0x80 if n else 0))
        if not n:
            return bytes(o)


def rebuild_chooseslots_ack(ids):
    """Rebuild respons ChooseSlots: f7 = varint(non-zero IDs), f1 = id pertama."""
    sub = chooseslots_template()
    def bv(fnum, default):
        x = sub.get(fnum)
        if x is None:
            return default
        return x[1]
    f7 = bytearray()
    for n in ids:
        f7.extend(varint_bytes(n))
    inner = bytearray()
    pb_int(inner, 1, ids[0] if ids else 102000024)
    pb_int(inner, 2, 0)
    pb_bytes(inner, 3, bv(3, b""))
    pb_bytes(inner, 4, bv(4, b""))
    pb_int(inner, 5, bv(5, 901000174))
    pb_int(inner, 6, bv(6, 902000363))
    pb_bytes(inner, 7, bytes(f7))
    pb_bytes(inner, 8, bv(8, b""))
    pb_bytes(inner, 9, bv(9, b""))
    pb_int(inner, 12, 0)
    out = bytearray()
    pb_bytes(out, 1, bytes(inner))
    return bytes(out)


def splice_pet_list(tpl, pet_id):
    """SelectPet/GetPetList: tiap entry f1 punya f5 = 1 kalau pet terpilih.

    Struktur entry: f1=pet_id, f2=0, f3=0, f4=?, f5=selected(0/1), f6=1, f7=..
    """
    if not tpl or not pet_id:
        return tpl
    out = bytearray()
    for f, wt, v in iter_fields(tpl):
        if f == 1 and wt == 2:
            e = bytearray()
            own = None
            for g, gwt, gv in iter_fields(v):
                if g == 1 and gwt == 0:
                    own = gv
                    pb_int(e, 1, gv)
                elif g == 5 and gwt == 0:
                    pb_int(e, 5, 1 if own == int(pet_id) else 0)
                elif gwt == 0:
                    pb_int(e, g, gv)
                elif gwt == 2:
                    pb_bytes(e, g, gv)
            pb_bytes(out, 1, bytes(e))
        elif wt == 0:
            pb_int(out, f, v)
        elif wt == 2:
            pb_bytes(out, f, v)
    return bytes(out)


def _pb_nested(buf, field):
    """Ambil isi sub-message pertama pada field tertentu (top-level)."""
    for f, wt, v in iter_fields(buf):
        if f == field and wt == 2:
            return v
    return None


def _patched_nested(buf, field, newval):
    """Ganti field bytes top-level dgn newval; sisanya verbatim."""
    return pb_rewrite_bytes(buf, field, newval)


def _patch_sub_nick(sub, nick):
    """Ganti field g3 (nickname) di dalam sub-message player; sisanya verbatim."""
    return pb_rewrite_bytes(sub, 3, nick.encode())


def _patch_profile(sub, d):
    """Rewrite profil: nickname(f3) + banner(f11) + headpic(f12) di sub-message.
    GetPlayerPersonalShow punya profil di f1 DAN f7 — dua-duanya kena."""
    nick = d.get("nickname") or ("Player" + str(d.get("account_id", ""))[-5:])
    sub = pb_rewrite_bytes(sub, 3, nick.encode())
    b = d.get("equipped_banner")
    if "equipped_banner" in d:
        try:
            sub = pb_rewrite_int(sub, 11, int(b or 0))
        except (TypeError, ValueError):
            pass
    h = d.get("equipped_headpic")
    if "equipped_headpic" in d:
        try:
            sub = pb_rewrite_int(sub, 12, int(h or 0))
        except (TypeError, ValueError):
            pass
    # f32 = weapon_skin_shows (proto_AccountInfoBasic) — senjata yang DIPAJANG
    # di card profil. 5-byte varint item id skin (mis. b5d1cab003 = 907192501).
    # Dulu nggak pernah di-inject -> card profil selalu senjata canned (Titan)
    # walau loadout user sudah ganti.
    if "equipped_show" in d:
        try:
            sh = int(d.get("equipped_show") or 0)
            sub = pb_rewrite_bytes(sub, 32, varint_bytes(sh) if sh else b"")
        except (TypeError, ValueError):
            pass
    return sub


def seed_account(acct, d):
    """Akun baru = state AWAL game (Adam, tanpa banner/skill/emote/loadout).
    JANGAN copy loadout/state dari canned — itu state akun rekaman."""
    changed = False
    if not d.get("equipped_suit"):
        d["equipped_suit"] = 101000001
        d["equipped_character"] = 101000001
        b = char_blob(101000001)
        if b:
            d["equipped_blob"] = b.hex()
        changed = True
    if d.get("avatar_skills") is None:
        d["avatar_skills"] = {}
        changed = True
    if d.get("loadout_slots") is None:
        d["loadout_slots"] = []
        changed = True
    if not d.get("nickname"):
        d["nickname"] = "Player" + str(acct)[-5:]
        changed = True
    if changed:
        store.save(d)
    return d


def splice_vault(name, data, acct):
    """Nanam state akun (vault/outfit/pet/nick) ke respons GET sebelum dikirim.

    Multi-akun: tiap akun punya file store sendiri, jadi dua pemain dengan
    character/pet/emote berbeda HARUS lihat pilihannya masing-masing.
    Endpoint yang nggak nampung split aman -> dikembalikan verbatim."""
    if not data:
        return data
    try:
        d = store.load(acct)
    except Exception:
        return data
    if name == "GetPetList":
        return splice_pet_list(data, d.get("equipped_pet")) or data
    if name in ("GetPlayerPersonalShow", "LoginGetProfile"):
        d = seed_account(acct, d)           # tiap akun dapat copy-nya sendiri
        suit = d.get("equipped_suit") or 102000008
        blob = d.get("equipped_blob", "")
        blob = bytes.fromhex(blob) if blob else b""
        skills = d.get("avatar_skills", {}).get(str(suit)) or {}
        out = rewrite_equipped(data, suit, blob, skills)
        # blok clan canned ("OKEGASSS") -> clan milik akun (atau kosong kalau
        # belum ada clan) — jangan biarkan akun baru "masuk" guild rekaman.
        clan = store.clan_get(int(d["clan_id"])) if d.get("clan_id") else None
        out = stamp_clan(out, clan)
        # nick + loadout blob per akun (kalau akun sudah punya state sendiri)
        nick = d.get("nickname")
        ids = d.get("loadout_ids") or []
        if name == "GetPlayerPersonalShow":
            # profil nongol di f1 DAN f7 — inject nick+banner+headpic dua-duanya
            for pf in (1, 7):
                sub = _pb_nested(out, pf)
                if sub:
                    out = _patched_nested(out, pf, _patch_profile(sub, d))
        else:
            f1 = _pb_nested(out, 1)
            if f1:
                if nick:
                    f1 = _patch_profile(f1, d)   # nick + banner + headpic di lobby
                f1 = patch_char_entry_blob(f1, suit, blob, d.get("avatar_skills"))
                out = _patched_nested(out, 1, f1)
        if ids:
            # PITFALL: LoginGetProfile f2.g2 = daftar INDEKS SLOT (slot*100+6,
            # 106..3806), BUKAN item id — menimpanya dgn item id bikin profil
            # balik ke senjata lama (client gagap mapping). Canned verbatim aja:
            # client pasangkan slot dari sini + item id berurutan dari
            # GetBackpack f2.f7 (yang sudah di-rebuild dari loadout user).
            pass
        return out
    return data


def _patch_loadout_blob(f2, packed):
    """GetPlayerPersonalShow f2.f4 = 65-byte loadout blob."""
    return pb_rewrite_bytes(f2, 4, packed)


def _patch_login_profile_loadout(f2, packed):
    """LoginGetProfile f2.g2 = 65-byte loadout blob."""
    return pb_rewrite_bytes(f2, 2, packed)


# --- clan stamp: blok clan canned per akun --------------------------------------
# Semua profil canned bawa clan akun rekaman (nama "OKEGASSS", id 12534902) —
# akun baru jadi keliatan "masuk" guild itu. stamp_clan() timpa blok clan
# (sub-msg yang f2-nya nama clan rekaman) dengan clan milik akun; clanless ->
# nama kosong + id 0. Jalankan SETELAH stamp SELF_PATHS (nilai terakhir menang,
# jadi f3 yang sempat di-stamp jadi account_id ikut dibetulkan).
CANNED_CLAN_NAME = b"OKEGASSSS"   # clan akun rekaman (PENTING: 3 huruf S di akhir)

def _safe_fields(buf):
    """iter_fields anti-crash: bytes nggak valid protobuf -> None."""
    try:
        return list(iter_fields(buf))
    except Exception:
        return None

def _rewrite_clan_msg(sub, name_b, cid):
    """Sub-msg blok clan: f2 = nama, f3 = clan_id; sisanya verbatim."""
    o = bytearray()
    for f, wt, v in iter_fields(sub):
        if f == 2 and wt == 2:
            pb_bytes(o, 2, name_b)
        elif f == 3 and wt == 0:
            pb_int(o, 3, int(cid))
        elif wt == 0:
            pb_int(o, f, v)
        elif wt == 2:
            pb_bytes(o, f, v)
    return bytes(o)

def stamp_clan(buf, clan):
    """Timpa SEMUA blok clan canned (sub-msg yang f2-nya nama clan rekaman)
    dengan clan milik akun. clan=None -> nama kosong + id 0 (nggak punya clan).
    Jalankan SETELAH stamp SELF_PATHS (nilai terakhir menang, jadi f3 yang sempat di-stamp jadi account_id dibetulkan di sini)."""
    if clan:
        name_b = str(clan.get("clan_name") or "").encode()
        cid = int(clan.get("clan_id") or 0)
    else:
        name_b, cid = b"", 0

    def rec(buf):
        out = bytearray()
        changed = False
        for f, wt, v in iter_fields(buf):
            if wt == 2 and v == CANNED_CLAN_NAME:
                # nama clan canned bisa nongol di field mana pun
                # (f2 di blok f6, f13 di dalam profil copy) -> replace generik
                pb_bytes(out, f, name_b); changed = True
            elif wt == 2:
                inner, ch = rec(v)
                if f == 6 and CANNED_CLAN_NAME in v:
                    # blok clan top-level f6: f3 = clan_id -> id milik akun
                    try:
                        inner = pb_rewrite_int(inner, 3, int(cid)); ch = True
                    except Exception:
                        pass
                if ch:
                    pb_bytes(out, f, inner); changed = True
                else:
                    pb_bytes(out, f, v)
            elif wt == 0:
                pb_int(out, f, v)
        return bytes(out), changed

    out, _ = rec(buf)
    return out

def patch_char_entry_blob(f1, suit, blob, skills_map=None):
    """LoginGetProfile f1 = 35 entry AvatarProfile {1=avatar_id, 2=level, 3=skin,
    4=clothes, 5=equiped_skills, 6=is_selected, 9=end_time}.
    - Entry avatar terpilih (f1 == suit): f4 = blob store + f6 = 1; lainnya f6 = 0
    - f5 (skills) tiap entry diisi dari avatar_skills akun kalau ada
    f6=1 = karakter TERPILIH. Tanpa ini client relog balik ke karakter rekaman."""
    if not suit:
        return f1
    out = bytearray()
    changed = False
    for f, wt, v in iter_fields(f1):
        if wt == 2:
            fl = _safe_fields(v)
            is_sel = bool(fl) and any(g == 1 and w2 == 0 and v2 == suit for g, w2, v2 in fl)
            av = None
            for g, w2, v2 in (fl or []):
                if g == 1 and w2 == 0:
                    av = v2
                    break
            sk = ((skills_map or {}).get(str(av), {})
                  if (skills_map is not None and av is not None) else None)
            e = v
            if is_sel:
                if blob:
                    e = pb_rewrite_bytes(e, 4, blob)
                e = pb_rewrite_int(e, 6, 1)
                changed = True
            elif fl and any(g == 6 and w2 == 0 and v2 == 1 for g, w2, v2 in fl):
                e = pb_rewrite_int(e, 6, 0)      # cabut flag terpilih karakter lain
                changed = True
            if sk is not None:
                base = [(g, w2, x) for g, w2, x in iter_fields(e) if g == 5 and w2 == 2]
                oe = bytearray()
                for g, w2, x in iter_fields(e):
                    if g == 5:
                        continue                   # buang entry skill lama
                    if w2 == 0:
                        pb_int(oe, g, x)
                    else:
                        pb_bytes(oe, g, x)
                for ent in _skill_entries(sk, base):
                    pb_bytes(oe, 5, ent)
                e = bytes(oe)
                changed = True
            pb_bytes(out, f, e)
        elif wt == 0:
            pb_int(out, f, v)
    return bytes(out) if changed else f1


def _ack_ordered(name):
    """Template ack -> list (field, wt, value) TERURUT (repeated field dipertahankan).

    Cuma utk ack yang bentuknya SATU field 1 nested. Kalau template-nya repeated
    top-level (mis. SelectPet: ratusan field 1), balikin None -> fallback canned.
    """
    tpl = CORE_RESP.get(name, b"")
    if not tpl:
        return None
    top = list(iter_fields(tpl))
    if len(top) != 1:
        return None
    _, _, inner = top[0]
    return list(iter_fields(inner))


def build_mutation_ack(name, d, req):
    """Ack mutasi = template di-splice dengan state USER SENDIRI.

    Canned ack menyandang state akun rekaman; kalau dikirim verbatim client
    menampilkan item pemilik rekaman (efek "equip gagal").
    """
    fields = _ack_ordered(name)
    if fields is None:
        return CORE_RESP.get(name, b"")

    # struktur C (equipped-state #2) dipakai SelectProfile/EquipSkill/SelectPet-ish
    if name in ("SelectProfile", "EquipSkill", "ChangeClothes"):
        suit = d.get("equipped_suit", 102000015)
        if name == "EquipSkill":
            try:
                rq = parse_mutation("EquipSkill", req)
                if rq.get(1):
                    suit = int(rq[1])          # ack = profile avatar yang diedit
            except Exception:
                pass
        blob = d.get("equipped_blob", "")
        if isinstance(blob, str):
            blob = bytes.fromhex(blob) if blob else b""
        if name == "EquipSkill" and str(suit) != str(d.get("equipped_suit")):
            blob = char_blob(suit) or b""     # avatar lain: blob default-nya
        o = bytearray()
        pb_int(o, 1, int(suit))
        pb_int(o, 2, 8)
        pb_int(o, 3, 0)
        if blob:
            pb_bytes(o, 4, blob)
        # f5 = equiped_skills: skill tersimpan avatar ini; sisanya ikut template
        base = [(f, wt, v) for f, wt, v in fields if f == 5 and wt == 2]
        sk = d.get("avatar_skills", {}).get(str(suit)) or {}
        for ent in _skill_entries(sk, base):
            pb_bytes(o, 5, ent)
        pb_int(o, 6, 1)
        pb_int(o, 9, 0)
        out = bytearray()
        pb_bytes(out, 1, bytes(o))
        return bytes(out)

    # --- struktur A/B: walk template, override field tertentu ---
    suit = d.get("equipped_suit", 102000024)
    blob = d.get("equipped_blob", "")
    if isinstance(blob, str):
        blob = bytes.fromhex(blob) if blob else b""

    ids = d.get("loadout_ids") or []
    emotes = {int(k): int(v) for k, v in (d.get("emote_slots") or {}).items()}

    def pick_show():
        if name == "ChooseShow":
            return d.get("equipped_show")
        if name == "ChooseEmote":
            return d.get("equipped_emote")
        if name == "ChooseBanner":
            return d.get("equipped_banner")
        if name == "ChooseHeadPic":
            return d.get("equipped_headpic")
        return d.get("equipped_show") or d.get("equipped_emote")

    o = bytearray()
    seen = set()
    for f, wt, v in fields:
        if f == 1:                       # id karakter/item
            pb_int(o, 1, int(suit))
            seen.add(1)
        elif f == 3:                     # blob outfit
            if blob:
                pb_bytes(o, 3, blob)
                seen.add(3)
            else:
                (pb_int if wt == 0 else pb_bytes)(o, 3, v)
        elif f == 7:                     # player-state
            if wt == 2 and len(v) == 65 and ids:
                packed = bytearray()
                for n in ids:
                    packed.extend(varint_bytes(int(n)))
                pb_bytes(o, 7, bytes(packed))
            else:
                (pb_int if wt == 0 else pb_bytes)(o, 7, v)
        elif f == 8:                     # daftar emote {1:slot, 2:emote}
            if wt == 2:
                # HANYA dari emote_slots akun — jangan warisi slot emote
                # template (dulu entry canned ikut -> "equip 1 jadi banyak").
                body = bytearray()
                for slot in sorted(emotes, key=lambda s: int(s)):
                    e = bytearray()
                    pb_int(e, 1, int(slot))
                    pb_int(e, 2, int(emotes[slot]))
                    pb_bytes(body, 1, bytes(e))
                pb_bytes(o, 8, bytes(body))
            else:
                pb_int(o, 8, v)
        elif f == 5:                     # banner id — cuma ack ChooseBanner/ChooseHeadPic
            if name in ("ChooseBanner", "ChooseHeadPic"):
                b = d.get("equipped_banner")
                if b:
                    pb_int(o, 5, int(b))
                elif wt == 0:
                    pb_int(o, 5, 0)
                else:
                    pb_bytes(o, 5, b"")
            else:
                (pb_int if wt == 0 else pb_bytes)(o, 5, v)
        elif f == 6:                     # headpic id — pasangan f5 di Structure B
            if name in ("ChooseBanner", "ChooseHeadPic"):
                h = d.get("equipped_headpic")
                if h:
                    pb_int(o, 6, int(h))
                elif wt == 0:
                    pb_int(o, 6, 0)
                else:
                    pb_bytes(o, 6, b"")
            else:
                (pb_int if wt == 0 else pb_bytes)(o, 6, v)
        elif f == 9:                     # id show terpilih — CUMA ChooseShow (varint);
            p = pick_show() if name == "ChooseShow" else None   # Banner/HeadPic/Emote
            if p:                        # f9 canned = marker konstanta a399d1b003,
                if wt == 2:              # menimpanya = client apply state lama
                    pb_bytes(o, 9, varint_bytes(int(p)))
                else:
                    pb_int(o, 9, int(p))
            else:
                (pb_int if wt == 0 else pb_bytes)(o, 9, v)
        else:
            if wt == 0:
                pb_int(o, f, v)
            elif wt == 2:
                pb_bytes(o, f, v)
            # wt 1/5: template kita nggak pakai -> skip

    out = bytearray()
    pb_bytes(out, 1, bytes(o))
    return bytes(out)


def build_backpack(d, item_type=None):
    """Backpack dengan equipped state PERSISTEN: field 2 di-rebuild dari store.

    f2 sub-field: 1=suit, 2=0, 3=blob outfit, 5/6=0, 7=player-state (item id
    non-zero dari loadout), 9=id terpilih (show/emote), 12=0.
    Blob equipped panjangnya VARIABEL (4 byte per slot) — jangan di-truncate.

    item_type: kategori yang diminta client (f1 proto_CSGetBackpackReq).
    Kosong/1 = backpack utama; 9 = kategori lain (skin backpack/tas, emote,
    dll — lihat backpack_template()). Untuk kategori non-utama, template-nya
    sudah item kategori itu; state yang di-rebuild tetep apply kalau ada.
    """
    tpl = backpack_template(item_type)
    if not tpl:
        return b""
    f1, f2, items = split_backpack(tpl)
    suit = d.get("equipped_suit", 102000008)
    blob = d.get("equipped_blob", "")
    if isinstance(blob, str):
        blob = bytes.fromhex(blob) if blob else b""

    ids = d.get("loadout_ids") or []
    f7 = bytearray()
    for n in ids:
        f7.extend(varint_bytes(int(n)))

    pick = (d.get("equipped_show") or d.get("equipped_emote"))
    f9 = varint_bytes(int(pick)) if pick else b""

    # f8 = emote slots {1:slot, 2:emote_id} — dulu SELALU kosong, makanya emote
    # nggak nampak lagi di lobby setelah relog.
    emote_blob = bytearray()
    for slot in sorted((d.get("emote_slots") or {}).items(), key=lambda kv: int(kv[0])):
        e = bytearray()
        pb_int(e, 1, int(slot[0]))
        pb_int(e, 2, int(slot[1]))
        pb_bytes(emote_blob, 1, bytes(e))

    body = build_f2(suit, blob, bytes(f7), f9, bytes(emote_blob))
    out = bytearray(f1)         # currency verbatim
    out.append(0x12)            # field 2 tag
    pb_varint(out, len(body))
    out.extend(body)
    out.extend(items)           # field 3 items verbatim
    return bytes(out)


def b64(b):
    return base64.urlsafe_b64encode(b).decode().rstrip("=")


def srv_now():
    """Waktu server dihitung PER-REQUEST, bukan dibekukan saat import.
    Dulu `SERVER_TIME = int(time.time())` di module scope: setelah service jalan
    >24 jam, server_time yang dikirim udah basi dan client anggap sesi mati
    (nativeCompleteLogin -> false -> SessionRejected -> 'connection error + relogin')."""
    return int(time.time())


def _b64d(s):
    return base64.urlsafe_b64decode((s + "=" * (-len(s) % 4)).replace("-", "+").replace("_", "/"))


def mint_token(acct=None, ttl=None):
    """JWT HS256 asli: header.payload.signature.

    PENTING: payload WAJIB ikut skema token server asli — lib native
    (`nativeCompleteLogin` di libkipas.so) parse field-nya. Kalau cuma
    {sub,iat,exp}, sesi DITOLAK dan client dipaksa relogin tiap ~40 detik
    ("error occurred please relogin"). Skema asli (dari capture):
      account_id, player_id, sid, av, device_reported, is_emulator,
      emulator_score, parent_session_id, iss, aud, sub, jti, iat, nbf, exp
    """
    t = srv_now()
    sub = str(acct if acct is not None else ACCOUNT_ID)
    ttl = int(ttl if ttl is not None else TOKEN_TTL)
    sid = os.urandom(16).hex()
    # account_id/player_id WAJIB sama nilainya dengan `sub` — native lib
    # (ChronoLogin$4$1) banding account_id hasil parse vs saved account_id.
    # Kalau sub="061003" tapi account_id=61003 (leading zero ilang), handshake
    # restore gagal -> SessionRejected -> relogin tiap ~40 detik.
    aid = str(sub) if sub.isdigit() else "0"
    payload = {
        "account_id": aid,           # STRING — jaga leading zero ("061003")
        "player_id": int(aid),       # player_id tetap int (server asli begitu)
        "sid": sid,
        "av": 1,
        "device_reported": True,
        "is_emulator": False,
        "emulator_score": 0,
        "parent_session_id": sid,
        "iss": "chrono-core",
        "aud": "chrono-game",
        "sub": sub,
        "jti": sid,
        "iat": t,
        "nbf": t,
        "exp": t + ttl,
    }
    h = b64(json.dumps({"alg": "HS256", "typ": "JWT"}, separators=(",", ":")).encode())
    p = b64(json.dumps(payload, separators=(",", ":")).encode())
    sig = b64(hmac.new(FF_SECRET, (h + "." + p).encode(), hashlib.sha256).digest())
    return h + "." + p + "." + sig


def verify_token(tok, allow_expired=False):
    """Return payload dict kalau signature valid (dan belum kadaluarsa kecuali
    allow_expired). Signature = identitas; exp cuma buat /chrono/session."""
    parts = tok.split(".")
    if len(parts) != 3:
        return None
    h, p, s = parts
    want = b64(hmac.new(FF_SECRET, (h + "." + p).encode(), hashlib.sha256).digest())
    if not hmac.compare_digest(s, want):       # compare_digest: anti timing-leak
        return None
    try:
        d = json.loads(_b64d(p))
    except Exception:
        return None
    if not isinstance(d, dict) or "sub" not in d:
        return None
    exp = d.get("exp")
    if not allow_expired and exp is not None and int(exp) < srv_now():
        return None
    return d


def acct_from_auth(headers):
    """account_id dari token.

    Urutan: signature valid & belum exp > signature valid walau exp lewat >
    (STRICT_TOKEN=0) payload mentah > ACCOUNT_ID. Token yang tanda tangannya
    BENERAN dari server ini tetap dipercaya walau exp-nya lewat — kalau tidak,
    sesi yang udah jalan >TTL jatuh ke akun capture dan data ketuker (biang
    'error occurred please relogin' tiap hari)."""
    global _TOKEN_WARNED, _TOKEN_EXP_WARNED
    a = headers.get("Authorization", "") if hasattr(headers, "get") else ""
    tok = a.split("Bearer", 1)[-1].strip()
    if not tok:
        return ACCOUNT_ID
    d = verify_token(tok)
    if d:
        return str(d["sub"])
    d = verify_token(tok, allow_expired=True)
    if d:
        if not _TOKEN_EXP_WARNED:
            _TOKEN_EXP_WARNED = True
            sys.stderr.write("TOKEN exp lewat tapi signature valid -> sub=%s (diterima)\n" % d["sub"])
        return str(d["sub"])
    if not STRICT_TOKEN:
        for part in tok.split("."):
            try:
                dd = json.loads(_b64d(part))
                if isinstance(dd, dict) and "sub" in dd:
                    if not _TOKEN_WARNED:
                        _TOKEN_WARNED = True
                        sys.stderr.write("TOKEN cacat/tanpa-tanda-tangan diterima (STRICT_TOKEN=0): sub=%s\n" % dd["sub"])
                    return str(dd["sub"])
            except Exception:
                continue
    if not _TOKEN_WARNED:
        _TOKEN_WARNED = True
        sys.stderr.write("TOKEN invalid -> fallback ACCOUNT_ID=%s (set FF_STRICT_TOKEN=1 buat nolak)\n" % ACCOUNT_ID)
    return ACCOUNT_ID


_TOKEN_WARNED = False
_TOKEN_EXP_WARNED = False


# --- stamping account_id: PATH-BASED, bukan global replace ----------------------
# Cuma field yang MEMANG id-diri-sendiri yang ditimpa. ID pemain lain di daftar
# teman / clan / leaderboard dibiarkan UTUH — kalau semua varint yang kebetulan
# sama diganti, daftar teman tiap akun bakal korup.
# Path = rantai nomor field; elemen terakhir = field varint yang diganti.
SELF_PATHS = {
    "GetLoginData": [(1,), (35, 1)],
    "LoginGetProfile": [(2, 1)],
    "GetPlayerStats": [(1, 1), (2, 1), (3, 1)],
    "GetPlayerPersonalShow": [(1, 1), (6, 3), (7, 1)],
    "GetPlayerTCStats": [(1, 1)],
    "GetPlayerRankingInfo": [(1,)],
    "GetPlayerRankingSeasonStats": [(1,)],
    "GetPlayerCSRankingInfoByAccountID": [(1,)],
    "InitPlayerCSRankingInfo": [(1,)],
    "GetAccountLifeSeasonStats": [(1,)],
    "GetClanInfoByClanID": [(4,)],
    "GetClanMembers": [(1, 1, 1)],
    "GetAccountInfoByAccountID": [(1,)],
    "GetFriend": [(1, 1), (1, 45, 1)],
    "Leaderboard": [(2, 1), (2, 3, 1, 1), (2, 3, 2, 1)],
}


def _stamp(buf, acct, pats):
    out = bytearray()
    i = 0
    n = len(buf)
    while i < n:
        st = i
        try:
            key, i = parse_varint(buf, i)
        except ValueError:
            out.extend(buf[st:]); break
        f, wt = key >> 3, key & 7
        if wt == 0:
            try:
                v, i = parse_varint(buf, i)
            except ValueError:
                out.extend(buf[st:]); break
            if v in OLD_ACCOUNTS and any(len(p) == 1 and p[0] == f for p in pats):
                pb_varint(out, key)
                pb_varint(out, int(acct))
            else:
                out.extend(buf[st:i])
        elif wt == 2:
            try:
                ln, j = parse_varint(buf, i)
            except ValueError:
                out.extend(buf[st:]); break
            if j + ln > n:
                out.extend(buf[st:]); break
            sub = buf[j:j + ln]
            i = j + ln
            inner = [p[1:] for p in pats if len(p) > 1 and p[0] == f]
            if inner and _has_old_account_id(sub):
                sub = _stamp(sub, acct, inner)
            pb_varint(out, key)
            pb_varint(out, len(sub))
            out.extend(sub)
        elif wt == 1:
            out.extend(buf[st:st + 9]); i = st + 9
        elif wt == 5:
            out.extend(buf[st:st + 5]); i = st + 5
        else:
            out.extend(buf[st:]); break
    return bytes(out)


def stamp(buf, acct, name=None):
    """Timpa account_id milik-akun-ini sesuai endpoint. Endpoint yang nggak
    masuk tabel (friend/clan/leaderboard) -> verbatim, nggak disentuh."""
    if not buf:
        return buf
    pats = SELF_PATHS.get(name or "")
    if not pats:
        return buf
    try:
        if not _has_old_account_id(buf):
            return buf
        return _stamp(buf, acct, pats)
    except Exception as ex:
        sys.stderr.write("STAMP %s gagal (%s) -> verbatim\n" % (name, ex))
        return buf


def _has_old_account_id(buf, depth=8):
    """Cek cepat: ada varint == salah satu OLD_ACCOUNTS di dalam buf?"""
    if depth <= 0:
        return False
    i = 0
    while i < len(buf):
        st = i
        try:
            key, i = parse_varint(buf, i)
        except ValueError:
            return False
        wt = key & 7
        if wt == 0:
            try:
                v, i = parse_varint(buf, i)
            except ValueError:
                return False
            if v in OLD_ACCOUNTS:
                return True
        elif wt == 2:
            try:
                ln, i = parse_varint(buf, i)
            except ValueError:
                return False
            if i + ln > len(buf):
                return False
            if _has_old_account_id(buf[i:i + ln], depth - 1):
                return True
            i += ln
        elif wt == 1:
            i += 8
        elif wt == 5:
            i += 4
        else:
            return False
    return False


def stamp_old_removed():
    pass


def _tok_claims(tok):
    """Baca klaim token TANPA verifikasi signature (buat echo token client apa
    adanya walau ditandatangani server lain). Return dict atau {}."""
    try:
        p = tok.split(".")[1]
        return json.loads(_b64d(p))
    except Exception:
        return {}


def session_payload(token=None, acct=None):
    """Payload /chrono/session — SKEMA ASLI (dari capture resp JSON server asli):
      ok, account_id, token, session_time, vip_time, server_time, expires_at

    ATURAN PENTING (biang relogin yang lama ketemu):
    - `account_id` di TOKEN harus SAMA PERSIS dengan `sub` DAN dengan account_id
      di respons. Kalau beda (mis. sub="061003" tapi claim acc=61003 int),
      nativeCompleteLogin tolak -> SessionRejected -> relogin.
    - Token yang claim-nya INKONSISTEN (versi lama / dari secret lain) JANGAN
      di-echo — mint token BARU yang konsisten. Echo token rusak = client
      nyimpen ulang token rusak = loop selamanya.
    - Token yang klaimnya konsisten & ada signature kita = aman di-echo
      (server asli juga pertahankan sid lintas-poll).
    """
    t = srv_now()
    tok = (token or "").strip()
    c = _tok_claims(tok) if tok.count(".") == 2 else {}
    # konsisten = account_id == sub sebagai string
    acc_in = c.get("account_id")
    sub_in = c.get("sub")
    consistent = (acc_in is not None and sub_in is not None
                  and str(acc_in) == str(sub_in))
    if not tok or tok.count(".") != 2 or not consistent:
        # token nggak ada / rusak / klaim inkonsisten -> bikin yang bener
        identity = str(sub_in or acc_in or acct or ACCOUNT_ID)
        tok = mint_token(identity)
        c = _tok_claims(tok)
    exp = int(c.get("exp") or (t + TOKEN_TTL))
    sub = str(c.get("sub") or c.get("account_id") or acct or ACCOUNT_ID)
    return {
        "ok": True,
        "account_id": sub,
        "token": tok,
        "session_time": exp,
        "vip_time": 0,
        "server_time": t,
        "expires_at": exp,
    }


def handoff(acct=None):
    """handoff = payload /chrono/session (satu token, satu account_id)."""
    return json.dumps(session_payload(acct=acct), separators=(",", ":"))


LOGIN_HTML_TMPL = """<!doctype html><meta charset=utf-8>
<meta name=viewport content="width=device-width,initial-scale=1">
<title>CHRONO</title>
<style>
body{background:#0d0f14;color:#e6e6e6;font-family:system-ui;padding:24px;margin:0;display:flex;justify-content:center}
.wrap{width:100%;max-width:380px}
h1{color:#D4A548;font-size:22px;text-align:center;margin:0 0 4px}
.sub{color:#8a93a3;font-size:12px;text-align:center;margin-bottom:6px}
.tabs{display:flex;gap:8px;margin-top:12px}
.tabs button{flex:1;background:#262c39;color:#e6e6e6;border:0;border-radius:8px;padding:11px;font-size:14px;font-weight:600}
.tabs button.on{background:#D4A548;color:#111}
.card{background:#161a22;border:1px solid #262c39;border-radius:12px;padding:16px;margin-top:10px}
input{width:100%;box-sizing:border-box;background:#0d0f14;border:1px solid #2a3140;color:#e6e6e6;border-radius:8px;padding:11px;margin:6px 0;font-size:15px}
button.act{width:100%;background:#D4A548;color:#111;border:0;border-radius:8px;padding:12px;font-size:15px;font-weight:700;margin-top:6px}
.msg{color:#ff6b6b;font-size:13px;text-align:center;min-height:16px;margin-top:8px}
</style>
<div class=wrap>
<h1>CHRONO</h1>
<div class=sub>Free Fire private server</div>
<div class=tabs>
 <button id=tab-login class=on onclick="show('login')">Login</button>
 <button id=tab-reg onclick="show('reg')">Register</button>
</div>
<div id=login class=card>
 <input id=l-id inputmode=numeric placeholder="Account ID (angka)">
 <input id=l-pw type=password placeholder="Password">
 <button class=act onclick="doLogin()">Masuk</button>
</div>
<div id=reg class=card style="display:none">
 <input id=r-id inputmode=numeric placeholder="Account ID (angka, unik)">
 <input id=r-nick placeholder="Nickname">
 <input id=r-pw type=password placeholder="Password">
 <button class=act onclick="doReg()">Daftar</button>
</div>
<div class=msg id=msg></div>
</div>
<script>
function msg(t){document.getElementById("msg").textContent=t;}
function show(t){
 document.getElementById("login").style.display=(t==="login")?"":"none";
 document.getElementById("reg").style.display=(t==="reg")?"":"none";
 document.getElementById("tab-login").className=(t==="login")?"on":"";
 document.getElementById("tab-reg").className=(t==="reg")?"on":"";
}
async function done(resp){
 if(!resp.ok){ msg(await resp.text()); return; }
 const h=await resp.text();
 location.replace("/chrono/complete?handoff="+encodeURIComponent(h));
}
async function post(url,body){
 return await fetch(url,{method:"POST",headers:{"Content-Type":"application/json"},body:JSON.stringify(body)});
}
async function doLogin(){
 const id=document.getElementById("l-id").value.trim();
 const pw=document.getElementById("l-pw").value;
 if(!id||!pw){msg("isi ID & password");return;}
 msg("");
 try{ await done(await post("/chrono/login",{user_id:id,password:pw})); }catch(e){msg("gagal: "+e);}
}
async function doReg(){
 const id=document.getElementById("r-id").value.trim();
 const nick=document.getElementById("r-nick").value.trim();
 const pw=document.getElementById("r-pw").value;
 if(!id||!pw){msg("isi ID & password");return;}
 msg("");
 try{ await done(await post("/chrono/register",{user_id:id,nickname:nick,password:pw})); }catch(e){msg("gagal: "+e);}
}
</script>
"""


def login_html(acct=None):
    # Form login + register (multi-akun): sub-nya login/register di do_POST.
    return LOGIN_HTML_TMPL


# ============================================================================
# SOCIAL LAYER — friend / clan / mail, semua per-akun (multi-akun sejati).
# Donor entry diambil dari canned persis (struktur byte-clone), cuma field
# account_id + nickname yang ditimpa. ID pemain LAIN di daftar dibiarin utuh.
# ============================================================================

def _donor_social(endpoint):
    """Ambil sub-message pertama dari canned (template byte-for-byte)."""
    b = CORE_RESP.get(endpoint) or b""
    for f, wt, v in iter_fields(b):
        if f == 1 and wt == 2:
            return v
    return None


def _clone_account_entry(entry, acct, nick):
    """Clone satu entry account-info; timpa field 1 (id) + field 3 (nick),
    sisanya verbatim (banner/rank/stats/headpic/role tetep template)."""
    out = bytearray()
    for f, wt, v in iter_fields(entry):
        if f == 1 and wt == 0:
            pb_int(out, 1, int(acct))
        elif f == 3 and wt == 2:
            pb_str(out, 3, (nick or "Player" + str(acct)[-5:]))
        elif f == 45 and wt == 2:          # sub-stats: f1 = account_id
            sub = bytearray()
            for g, gwt, gv in iter_fields(v):
                if g == 1 and gwt == 0:
                    pb_int(sub, 1, int(acct))
                elif gwt == 0:
                    pb_int(sub, g, gv)
                elif gwt == 2:
                    pb_bytes(sub, g, gv)
            pb_bytes(out, 45, bytes(sub))
        elif wt == 0:
            pb_int(out, f, v)
        elif wt == 2:
            pb_bytes(out, f, v)
    return bytes(out)


def _packed_ids(ids):
    o = bytearray()
    for n in ids:
        o.extend(varint_bytes(int(n)))
    return bytes(o)


# --- friend ---------------------------------------------------------------

def build_get_friend(acct):
    """GetFriend: f1 = repeated friend entry (clone donor per teman)."""
    d = store.load(acct)
    donor = _donor_social("GetFriend")
    out = bytearray()
    if donor:
        for fid in d.get("friends") or []:
            e = _clone_account_entry(donor, fid, store.nick(fid))
            pb_bytes(out, 1, e)
    return bytes(out)


def build_get_friend_ids(acct):
    d = store.load(acct)
    ids = [int(x) for x in (d.get("friends") or [])]
    if not ids:
        return b""
    out = bytearray()
    pb_bytes(out, 1, _packed_ids(ids))
    return bytes(out)


def build_friend_request_list(acct):
    """GetFriendRequestList: f1 = repeated account_info entry peminta."""
    d = store.load(acct)
    donor = _donor_social("GetFriend")
    out = bytearray()
    if donor:
        for fid in d.get("friend_requests_in") or []:
            e = _clone_account_entry(donor, fid, store.nick(fid))
            pb_bytes(out, 1, e)
    return bytes(out)


def build_blocked(acct):
    d = store.load(acct)
    ids = [int(x) for x in (d.get("blocked") or [])]
    if not ids:
        return b""
    out = bytearray()
    pb_bytes(out, 1, _packed_ids(ids))
    return bytes(out)


def build_recommended(acct):
    # saran teman = global (bot); kembalikan canned verbatim — bukan state akun.
    return CORE_RESP.get("GetRecommendedFriend", b"")


def build_platform_profile(acct):
    d = store.load(acct)
    o = bytearray()
    pb_str(o, 1, "189263")
    pb_int(o, 2, 4)
    pb_str(o, 3, "CHRONO" + str(acct))
    pb_bytes(o, 4, b"")
    return bytes(o)


# --- mail -----------------------------------------------------------------

def _welcome_mail(acct):
    t = srv_now()
    return {
        "mail_id": 1,
        "type": "",
        "title": "Welcome to CHRONO Project",
        "content": "Selamat datang, player " + store.nick(acct),
        "sender_id": 0,
        "sender_nick": "CHRONO Project",
        "receive_time": t,
        "status": "",
        "action_type": 1,
    }


def _bval(v):
    """Normalisasi nilai bytes: str/None -> bytes (menerima bentuk hex lama)."""
    if v is None:
        return b""
    if isinstance(v, bytes):
        return v
    if isinstance(v, str):
        try:
            return bytes.fromhex(v) if v else b""
        except ValueError:
            return v.encode()
    return str(v).encode()


def _mail_template():
    """MailInfo template ASLI dari capture (f4 content 338 byte + f5 sender_info
    nested {1:sender_id, 2:sender_nick}). Kita dulu kirim f4 kosong + f9 int ->
    client gagal render mail (error)."""
    global _MAIL_TPL
    if _MAIL_TPL is None:
        import glob as _g
        fs = _g.glob(BASE + "/resp-core_GetMailList-*.bin")
        if fs:
            fs.sort(key=lambda x: __import__("os").path.getsize(x), reverse=True)
            b = open(fs[0], "rb").read()
            for f, wt, v in iter_fields(b):
                if f == 1 and wt == 2:
                    _MAIL_TPL = v
                    break
        if _MAIL_TPL is None:
            _MAIL_TPL = b""
    return _MAIL_TPL


_MAIL_TPL = None


def build_mail_list(acct):
    d = store.load(acct)
    mails = d.get("mail") or []
    if not mails:
        mails = [_welcome_mail(acct)]
        d["mail"] = mails
        store.save(d)
    tpl = _mail_template()
    out = bytearray()
    for m in mails:
        if tpl:
            # template asli (f4 content + f5 sender + status/source valid) ->
            # timpa cuma identitas mail
            e = bytearray()
            for g, gwt, gv in iter_fields(tpl):
                if g == 1 and gwt == 0:          # mail_id
                    pb_int(e, 1, int(m.get("mail_id", 1)))
                elif g == 3 and gwt == 2:        # title
                    pb_bytes(e, 3, (m.get("title") or "").encode())
                elif g == 7 and gwt == 0:        # receive_time
                    pb_int(e, 7, int(m.get("receive_time", srv_now())))
                elif g == 10 and gwt == 0:       # action_type
                    pb_int(e, 10, int(m.get("action_type", 1)))
                elif gwt == 0:
                    pb_int(e, g, gv)
                elif gwt == 2:
                    pb_bytes(e, g, gv)
            pb_bytes(out, 1, bytes(e))
        else:
            e = bytearray()
            pb_int(e, 1, int(m.get("mail_id", 0)))
            pb_str(e, 3, m.get("title") or "")
            pb_bytes(e, 4, b"")
            s = bytearray()
            pb_int(s, 1, int(m.get("sender_id", 0)))
            pb_str(s, 2, m.get("sender_nick") or "CHRONO Project")
            pb_bytes(e, 5, bytes(s))
            pb_int(e, 7, int(m.get("receive_time", srv_now())))
            pb_bytes(e, 8, _bval(m.get("status")))
            pb_bytes(e, 9, _bval("1"))
            pb_int(e, 10, int(m.get("action_type", 1)))
            pb_bytes(out, 1, bytes(e))
    return bytes(out)


def read_mail(acct, body):
    d = store.load(acct)
    try:
        plain = aes_decrypt(body) if body else b""
    except Exception:
        plain = body
    ids = []
    for f, wt, v in iter_fields(plain):
        if f == 1 and wt == 2:
            ii = 0
            while ii < len(v):
                try:
                    x, ii = parse_varint(v, ii)
                    ids.append(x)
                except Exception:
                    break
        elif f == 1 and wt == 0:
            ids.append(v)
    for m in d.get("mail") or []:
        if m.get("mail_id") in ids:
            m["status"] = "01"
    store.save(d)
    # ReadMailRes: f1 rewards, f2 exchangedAwards — kosong (no rewards).
    out = bytearray()
    pb_bytes(out, 1, b"")
    pb_bytes(out, 2, b"")
    return bytes(out)


# --- clan -----------------------------------------------------------------

def _clan_info_msg(clan):
    o = bytearray()
    pb_int(o, 1, int(clan["clan_id"]))
    pb_str(o, 2, clan.get("clan_name") or "")
    pb_int(o, 3, int(clan.get("create_at", srv_now())))
    pb_int(o, 4, int(clan.get("captain_id", 0)))
    pb_int(o, 5, int(clan.get("clan_level", 1)))
    pb_int(o, 6, int(clan.get("capacity", 20)))
    pb_int(o, 7, int(clan.get("member_num", len(clan.get("members") or []))))
    pb_int(o, 8, int(clan.get("entry_level", 1)))
    pb_int(o, 9, int(clan.get("entry_type", 0)))
    pb_bytes(o, 10, b"")
    pb_str(o, 11, clan.get("announcement") or "")
    pb_str(o, 12, clan.get("slogan") or "")
    pb_str(o, 13, clan.get("region") or "ID")
    pb_str(o, 14, json.dumps({"extended_times": 0}))
    pb_str(o, 15, "[]")
    pb_int(o, 16, 0)
    pb_int(o, 17, 0)
    pb_int(o, 18, 0)
    pb_int(o, 19, 0)
    pb_int(o, 20, 0)
    pb_int(o, 21, 3)
    pb_int(o, 22, 0)
    pb_int(o, 23, 0)
    return bytes(o)


def build_clan_info(clan):
    return _clan_info_msg(clan)


def build_clan_members(clan):
    """GetClanMembers: f1 = wrapper { f1=repeated member entry, f3=clan_id,
    f4=member_num, f5=ts, f6=region, f7/8/9=0 }."""
    # donor = member entry (f1 dalam wrapper), bukan wrapper-nya sendiri
    donor = None
    w = _donor_social("GetClanMembers")        # wrapper msg(142)
    if w:
        for f, wt, v in iter_fields(w):
            if f == 1 and wt == 2:
                donor = v
                break
    wrap = bytearray()
    for mid in clan.get("members") or []:
        if donor:
            e = _clone_account_entry(donor, mid, store.nick(mid))
        else:
            e = bytearray()
            pb_int(e, 1, int(mid))
            pb_str(e, 3, store.nick(mid))
        pb_bytes(wrap, 1, e)
    pb_int(wrap, 3, int(clan["clan_id"]))
    pb_int(wrap, 4, len(clan.get("members") or []))
    pb_int(wrap, 5, int(clan.get("create_at", srv_now())))
    pb_str(wrap, 6, clan.get("region") or "ID")
    pb_int(wrap, 7, 0); pb_int(wrap, 8, 0); pb_int(wrap, 9, 0)
    out = bytearray()
    pb_bytes(out, 1, bytes(wrap))
    return bytes(out)


def build_random_clans(acct):
    """RandomClanList: kembalikan canned (klan contoh) + klan buatan kita."""
    canned = CORE_RESP.get("GetRandomClanList", b"")
    clans = store.clan_load_all()
    out = bytearray(canned) if canned else bytearray()
    for cid in sorted(clans, key=int):
        c = clans[cid]
        pb_bytes(out, 1, _clan_info_msg(c))
    return bytes(out)


def build_platform_friends(acct):
    # tanpa linkage platform -> kosong valid
    return b""


def parse_clan_id_req(body):
    """Request clan: f1 bisa varint (clan_id) atau bytes (packed)."""
    try:
        plain = aes_decrypt(body) if body else b""
    except Exception:
        plain = body
    for f, wt, v in iter_fields(plain):
        if f == 1:
            if wt == 0:
                return int(v)
            if wt == 2:
                ii = 0
                while ii < len(v):
                    try:
                        x, ii = parse_varint(v, ii)
                        return int(x)
                    except Exception:
                        break
    return 0


def parse_create_clan(body):
    """CreateClanReq: f1=nama (str), f2=captain, f3=announcement, f4=slogan."""
    try:
        plain = aes_decrypt(body) if body else b""
    except Exception:
        plain = body
    req = {}
    for f, wt, v in iter_fields(plain):
        if wt == 2:
            try:
                req[f] = v.decode()
            except Exception:
                req[f] = v
        elif wt == 0:
            req[f] = v
    return req


def _safe_plain(body):
    """Dekripsi body kalau bisa, else balikin mentah (anti-crash)."""
    try:
        return aes_decrypt(body) if body else b""
    except Exception:
        return body


def _ok_json():
    return json.dumps({"ok": True, "code": 0}).encode()


def _friend_target(body, self_acct):
    """Target add/remove friend: f2 (addee) kalau != self, else f1."""
    plain = _safe_plain(body)
    f1 = f2 = None
    for f, wt, v in iter_fields(plain):
        if f == 1:
            f1 = v
        elif f == 2:
            f2 = v
    cand = f2 if f2 is not None and str(f2) != str(self_acct) else f1
    return cand


# --- isi endpoint yang rekaman-nya kosong (b"") -> respons protobuf valid -----
# Map: endpoint -> builder. Semua "Get*" balas struktur sesuai schema (field
# optional bytes kosong / bool false / int64 waktu), bukan b"" polos, biar
# client parse jadi "empty list" bukan "field absent / error".

def build_empty_res(name):
    o = bytearray()
    if name == "GetFestivalAttendanceInfo":
        pb_bytes(o, 1, b"")                    # attendance
        pb_int(o, 2, 0)                        # is_signed_today = false
        pb_bytes(o, 3, b""); pb_bytes(o, 4, b""); pb_bytes(o, 5, b"")
        pb_int(o, 6, srv_now())                # start_time
        pb_int(o, 7, srv_now() + 86400 * 7)    # end_time
        pb_int(o, 8, 0)                        # is_in_attendance_time = false
        pb_bytes(o, 9, b""); pb_bytes(o, 10, b"")
    elif name == "GetLinkageActivityInfo":
        pb_bytes(o, 1, b"")                    # day
        pb_int(o, 2, 0)                        # activity_id
        pb_int(o, 3, 0)                        # activity_type
        pb_bytes(o, 4, b""); pb_bytes(o, 5, b""); pb_bytes(o, 6, b"")
        pb_bytes(o, 7, b""); pb_bytes(o, 8, b"")
        pb_bytes(o, 9, b""); pb_bytes(o, 10, b"")
    elif name == "GetLimitedEventOpenInfo":
        pb_int(o, 1, 0)                        # open_infos = false
        pb_bytes(o, 2, b"")                    # cdns
    elif name == "GetPayBundleWindowDesc":
        pb_bytes(o, 1, b"")                    # pay_bundle_windows
        pb_int(o, 2, srv_now())                # next_refresh_time
    elif name == "GetBingoRewardsInfo":
        pb_bytes(o, 1, b"")                    # rewards
        pb_bytes(o, 2, b"")                    # init_awards
    elif name == "GetClanLuckyBagsInfo":
        pb_bytes(o, 1, b"")                    # lucky_bags
        pb_bytes(o, 2, b"")                    # draws
    elif name == "GetVeteranTaskDesc":
        pb_bytes(o, 1, b"")                    # task_descs
        pb_bytes(o, 2, b"")                    # big_prize
        pb_int(o, 3, 0)                        # veteran_expire_time
    elif name in ("ActivityTrigger", "SelectPetSkill", "SelectPetSkin"):
        return b""                             # request mutasi / trigger: no body
    else:
        # default: field 1 = bytes kosong (GetAccountSubscriptions, GetClanNews,
        # GetClanApplicantListByClanID, GetDiscountStore, GetExchangeStore,
        # GetInstallmentItems, GetInstallmentStore, GetManualAllMapRewardStates,
        # GetManualAllWeaponRewardStates, GetMatchStatsHistory,
        # GetNewPlayerLevelUpTaskInfo, GetSubscribeStore)
        pb_bytes(o, 1, b"")
    return bytes(o)


EMPTY_RES_ENDPOINTS = {
    "ActivityTrigger", "GetAccountSubscriptions", "GetBingoRewardsInfo",
    "GetClanApplicantListByClanID", "GetClanLuckyBagsInfo", "GetClanNews",
    "GetDiscountStore", "GetExchangeStore", "GetFestivalAttendanceInfo",
    "GetInstallmentItems", "GetInstallmentStore", "GetLimitedEventOpenInfo",
    "GetLinkageActivityInfo", "GetManualAllMapRewardStates",
    "GetManualAllWeaponRewardStates", "GetMatchStatsHistory",
    "GetNewPlayerLevelUpTaskInfo", "GetPayBundleWindowDesc", "GetSubscribeStore",
    "GetVeteranTaskDesc", "SelectPetSkill", "SelectPetSkin",
}


class H(BaseHTTPRequestHandler):
    def log_message(self, fmt, *a):
        sys.stderr.write("%s %s\n" % (self.address_string(), fmt % a))

    def dump(self, tag, body=b""):
        try:
            if os.path.exists(BASE + "/req.log") and os.path.getsize(BASE + "/req.log") > 4 * 1024 * 1024:
                with open(BASE + "/req.log", "rb") as r:
                    r.seek(-1024 * 1024, os.SEEK_END)
                    tail = r.read()
                with open(BASE + "/req.log", "wb") as w:
                    w.write(tail)
        except OSError:
            pass
        with open(BASE + "/req.log", "a") as f:
            f.write("\n=== %s %s %s\n" % (tag, self.command, self.path))
            for k, v in self.headers.items():
                f.write("  %s: %s\n" % (k, v))
            if body:
                f.write("  BODY %r\n" % body[:2000])

    def send(self, code, body, ctype="application/json"):
        b = body.encode() if isinstance(body, str) else body
        self.send_response(code)
        self.send_header("Content-Type", ctype)
        self.send_header("Content-Length", str(len(b)))
        self.send_header("Cache-Control", "no-store")
        self.end_headers()
        self.wfile.write(b)

    def do_HEAD(self):
        p = self.path.split("?")[0]
        if p == "/apk":
            n = os.path.getsize(BASE + "/chrono-signed.apk")
            self.send_response(200)
            self.send_header("Content-Type", "application/vnd.android.package-archive")
            self.send_header("Content-Length", str(n))
            self.end_headers()
        else:
            self.send_response(200)
            self.send_header("Content-Length", "0")
            self.end_headers()

    DUMP_MAX = 256 * 1024      # jangan pernah nulis body lebih gede dari ini
    DUMP_KEEP = 300            # simpen cuma 300 dump terakhir

    def do_POST(self):
        n = int(self.headers.get("Content-Length") or 0)
        if n > 8 * 1024 * 1024:                 # tolak body raksasa (DoS memori)
            self.send_response(413)
            self.send_header("Content-Length", "0")
            self.end_headers()
            return
        body = self.rfile.read(n) if n else b""
        sys.stderr.write("POST %s (%d byte) %r\n" % (self.path, n, body[:400]))
        self.dump("POST", body)
        if n and n <= self.DUMP_MAX:            # cap: skip body gede + pruning
            import time as _t
            fn = BASE + "/body-%s-%d.bin" % (self.path.strip("/").replace("/", "_"), int(_t.time()))
            try:
                open(fn, "wb").write(body)
                f = glob.glob(BASE + "/body-*.bin")
                if len(f) > self.DUMP_KEEP:
                    for old in sorted(f)[:-self.DUMP_KEEP]:
                        try:
                            os.unlink(old)
                        except OSError:
                            pass
            except OSError:
                pass

        # SELF: login + MajorLogin dijawab sendiri
        if SELF:
            base = self.path.split("?")[0]
            if base in ("/chrono/consent", "/chrono/logout"):
                return self.send(200, json.dumps({"ok": True, "code": 0}))
            if base == "/chrono/register":
                return self.webview_register(body)
            if base == "/chrono/login":
                return self.webview_login(body)
            if base == "/chrono/session":
                # client polling sesi — echo balik token yang client kirim (sid/jti
                # sama persis). Server ASLI juga begitu: token identik lintas-poll.
                # Mint baru tiap poll = sid ganti = restore handshake gagal = relogin.
                tok = (self.headers.get("Authorization", "") or "").split("Bearer", 1)[-1].strip()
                acct = acct_from_auth(self.headers)
                pl = session_payload(token=tok, acct=acct)
                # DIAG: catat token masuk vs keluar (tok dicari di log)
                try:
                    c_in = _tok_claims(tok)
                    sys.stderr.write("DIAG session acct=%s in{sub=%s,acc=%r,sid=%s} out{acc=%r} echo=%s len=%d\n" % (
                        acct, c_in.get("sub"), c_in.get("account_id"), str(c_in.get("sid"))[:8],
                        pl.get("account_id"), pl.get("token") == tok, len(pl.get("token", ""))))
                except Exception as _e:
                    sys.stderr.write("DIAG session err %s\n" % _e)
                return self.send(200, json.dumps(pl))
            if self.path == "/login/MajorModifyNickname":
                # client ganti nama lewat /login/, BUKAN /core/ModifyNickname —
                # dulu dijawab login_answer (MajorLoginRes) -> popup error.
                # Body AES = proto_CSModifyNicknameReq {f1=nickname, f2=use_card}.
                acct = acct_from_auth(self.headers)
                nick = ""
                try:
                    plain = aes_decrypt(body)
                    for f, wt, v in iter_fields(plain):
                        if f == 1 and wt == 2:
                            nick = v.decode()
                except Exception as ex:
                    sys.stderr.write("NICK body invalid acct=%s (%s)\n" % (acct, ex))
                nick = nick.strip()
                if nick:
                    d = store.load(acct)
                    d["nickname"] = nick
                    store.save(d)
                    sys.stderr.write("NICK acct=%s -> %r\n" % (acct, nick))
                o = bytearray(); pb_str(o, 1, nick)
                return self.send(200, bytes(o), "application/octet-stream")
            if self.path.startswith("/login/"):
                return self.login_answer(body)
            if self.path.startswith("/core/"):
                name = self.path.rsplit("/", 1)[-1]
                acct = acct_from_auth(self.headers)
                if name == "GetLoginData":
                    d = store.touch(acct)
                    d = seed_account(acct, d)
                    data = build_login_data(d)
                    sys.stderr.write("SELFCORE GetLoginData acct=%s nick=%s\n" % (acct, d["nickname"]))
                elif name == "GetBackpack":
                    d = store.touch(acct)
                    d = seed_account(acct, d)
                    # item_type (f1 proto_CSGetBackpackReq) nentuin kategori item.
                    # Client minta item_type=9 buat skin backpack/tas/emote —
                    # dulu kita selalu balas template terbesar (kategori 3xx)
                    # sehingga item kategori 9xx nggak ketemu -> skin yang
                    # di-equip nggak nampil di lobby/profil.
                    itype = None
                    try:
                        for _f, _wt, _v in iter_fields(aes_decrypt(body)):
                            if _f == 1 and _wt == 0:
                                itype = _v
                    except Exception:
                        pass
                    data = build_backpack(d, item_type=itype)
                    open(BASE + "/change.log", "a").write("%s BACKPACK acct=%s suit=%d type=%s\n" % (int(time.time()), acct, d.get("equipped_suit"), itype))
                    sys.stderr.write("SELFCORE GetBackpack acct=%s type=%s -> %d byte\n" % (acct, itype, len(data)))
                elif name == "GetPetList":
                    d = store.load(acct)
                    data = splice_pet_list(CORE_RESP.get("GetPetList", b""), d.get("equipped_pet"))
                    sys.stderr.write("SELFCORE GetPetList acct=%s pet=%s -> %dB\n"
                                     % (acct, d.get("equipped_pet"), len(data)))
                elif name in ("GetPlayerPersonalShow", "LoginGetProfile"):
                    d = store.load(acct)
                    canned = CORE_RESP.get(name, b"")
                    suit = d.get("equipped_suit", 102000008)
                    blob = d.get("equipped_blob", "")
                    blob = bytes.fromhex(blob) if blob else b""
                    data = rewrite_equipped(canned, suit, blob) if canned else canned
                    sys.stderr.write("SELFCORE %s -> %d byte (equipped injected)\n" % (name, len(data)))
                elif name == "ChangeClothes":
                    # GET tanpa body itu probe/scan — jangan crash-koneksi.
                    # Mutasi asli datang sebagai POST ber-body (lihat do_POST).
                    d = store.load(acct)
                    try:
                        plain = aes_decrypt(body) if body else b""
                        if plain:
                            suit, blob = parse_changeclothes(plain)
                            if suit:
                                d["equipped_suit"] = suit
                            if blob:
                                d["equipped_blob"] = blob.hex()
                            store.save(d)
                    except Exception as ex:
                        sys.stderr.write("ChangeClothes acct=%s body invalid (%s)\n" % (acct, ex))
                    blob_b = bytes.fromhex(d.get("equipped_blob") or "")
                    data = build_changeclothes_ack(d.get("equipped_suit", 102000008), blob_b)
                    open(BASE + "/change.log", "a").write("%s acct=%s suit=%d blob=%s\n" % (int(time.time()), acct, d["equipped_suit"], d["equipped_blob"][:16]))
                elif name in ("ChooseSlots", "ChooseEmote", "ChooseShow", "SelectProfile", "SelectPet",
                       "EquipSkill", "ChooseLoadout", "ChooseBanner", "ChooseHeadPic"):
                    # bungkus: request sampah dari scan/attacker JANGAN bikin 502.
                    # Exception apa pun -> balas 200 kosong (client treat sebagai no-op).
                    try:
                        d = store.load(acct)
                        plain = aes_decrypt(body)
                    except Exception as ex:
                        sys.stderr.write("MUT %s acct=%s: body invalid (%s)\n" % (name, acct, ex))
                        return self.send(200, b"", "application/octet-stream")
                    d.setdefault("mutations", {})[name] = plain.hex()
                    d["mutations"][name + "_t"] = int(time.time())

                    info = parse_mutation(name, plain)
                    f1 = info.get(1)
                    m_id = None          # id yang bakal ditulis ke change.log
                    data_override = None

                    if name == "ChooseSlots":
                        # parse_mutation balikin INT utk varint tunggal — bungkus
                        arr = f1 if isinstance(f1, list) else ([f1] if isinstance(f1, int) else [])
                        # request client bisa PARSIAL (1-2 entry, mis. [slot0]
                        # pas quick-equip) — entry ke-i = posisi slot i.
                        # Kalau cuma 1-2 entry: MERGE di posisinya, jangan
                        # replace seluruh loadout (bug lama: loadout tinggal
                        # 1 senjata). Request panjang (>=5) = full array.
                        d.setdefault("loadout_slots", [])
                        slots = d["loadout_slots"]
                        if len(arr) >= 5:
                            slots[:] = [int(x) for x in arr]
                        else:
                            for i, x in enumerate(arr):
                                while len(slots) <= i:
                                    slots.append(0)
                                slots[i] = int(x)
                        ids = [x for x in slots if x]
                        if ids:
                            d["loadout_ids"] = ids
                            d["equipped_weapon"] = ids[0]
                            # card profil (f32 weapon_skin_shows) ikut senjata
                            # utama yang baru di-equip — bukan state canned
                            d["equipped_show"] = ids[0]
                            m_id = ids[0]
                    elif name == "ChooseEmote":
                        slot = f1 if isinstance(f1, int) else 0
                        emote = info.get(2)
                        if emote:
                            d.setdefault("emote_slots", {})[str(slot)] = emote
                            d["equipped_emote"] = emote
                        m_id = emote
                    elif name in ("ChooseShow", "ChooseBanner", "ChooseHeadPic"):
                        pick = f1[0] if isinstance(f1, list) and f1 else f1
                        key = {"ChooseShow": "equipped_show",
                               "ChooseBanner": "equipped_banner",
                               "ChooseHeadPic": "equipped_headpic"}[name]
                        if pick:
                            d[key] = pick
                        m_id = pick
                    elif name == "SelectProfile":
                        cid = f1
                        if cid:
                            d["equipped_character"] = cid
                            d["equipped_suit"] = cid
                            b = char_blob(cid)
                            if b:
                                d["equipped_blob"] = b.hex()
                        m_id = cid
                    elif name == "EquipSkill":
                        # proto_CSEquipSkillReq: f1=avatar_id, f2=slot_id, f3=skill_id
                        av = f1
                        slot = info.get(2)
                        skill = info.get(3)
                        if av and isinstance(slot, int) and isinstance(skill, int):
                            d.setdefault("avatar_skills", {}) \
                             .setdefault(str(av), {})[str(slot)] = skill
                            sys.stderr.write("SKILL acct=%s avatar=%s slot=%s -> %s\n"
                                             % (acct, av, slot, skill))
                        m_id = skill
                    elif name == "SelectPet":
                        m_id = f1
                        if f1:
                            d["equipped_pet"] = f1
                            data_override = splice_pet_list(CORE_RESP.get("SelectPet", b""), f1)
                    elif name == "ChooseLoadout":
                        ids = [x for x in (f1 if isinstance(f1, list) else []) if x]
                        if ids:
                            d["loadout_ids"] = ids
                        m_id = ids[0] if ids else None

                    store.save(d)
                    # ack WAJIB dibangun dinamis — canned menyembunyikan state akun rekaman
                    try:
                        if data_override is not None:
                            data = data_override
                        else:
                            data = build_mutation_ack(name, d, plain)
                    except Exception as ex:
                        sys.stderr.write("ACK %s acct=%s gagal (%s) -> fallback canned\n" % (name, acct, ex))
                        data = CORE_RESP.get(name, b"")
                    if not data:
                        data = CORE_RESP.get(name, b"")
                    open(BASE + "/change.log", "a").write("%d %s acct=%s id=%s\n" % (int(time.time()), name, acct, m_id))
                    sys.stderr.write("SELFCORE %s acct=%s id=%s -> ack %dB body=%s\n" % (name, acct, m_id, len(data), plain.hex()[:40]))
                elif name == "GetFriend":
                    data = build_get_friend(acct)
                elif name == "GetFriendIDs":
                    data = build_get_friend_ids(acct)
                elif name == "GetFriendRequestList":
                    data = build_friend_request_list(acct)
                elif name in ("GetBlockList", "GetBlockedIDs"):
                    data = build_blocked(acct)
                elif name == "GetRecommendedFriend":
                    data = build_recommended(acct)
                elif name in ("GetPlatformFriends", "GetPlatformFriendIDs"):
                    data = build_platform_friends(acct)
                elif name == "GetPlatformProfile":
                    data = build_platform_profile(acct)
                elif name == "GetMailList":
                    data = build_mail_list(acct)
                elif name == "ReadMail":
                    data = read_mail(acct, body)
                elif name == "GetRandomClanList":
                    data = build_random_clans(acct)
                elif name in ("GetClanInfoByClanID", "GetClanMembers", "GetClanRaceInfo",
                              "GetClanSignInRewardsByLevel"):
                    cid = parse_clan_id_req(body) or int(store.load(acct).get("clan_id") or 0)
                    clan = store.clan_get(cid) if cid else None
                    if name == "GetClanMembers":
                        data = build_clan_members(clan) if clan else b""
                    elif name == "GetClanInfoByClanID":
                        # clan tak dikenal -> KOSONG, bukan canned (canned =
                        # guild akun rekaman, bikin akun baru "masuk" guild lama)
                        data = build_clan_info(clan) if clan else build_empty_res(name)
                    else:
                        data = build_empty_res(name)
                elif name in ("GetClanApplicantListByClanID", "GetClanNews", "GetClanLuckyBagsInfo"):
                    data = build_empty_res(name)
                elif name == "CreateClan":
                    req = parse_create_clan(body)
                    def _s(x):
                        return x.decode() if isinstance(x, bytes) else (str(x) if x is not None else "")
                    cname = _s(req.get(1) or req.get(0)).strip()
                    if not cname:
                        data = CORE_RESP.get("CreateClan", b"")
                    else:
                        try:
                            clan = store.clan_create(cname, acct, _s(req.get(3)), _s(req.get(4)))
                            data = bytearray(); pb_int(data, 1, int(clan["clan_id"]))
                            data = bytes(data)
                            sys.stderr.write("CLAN CREATE acct=%s -> id=%s %r\n" % (acct, clan["clan_id"], cname))
                        except Exception as ex:
                            sys.stderr.write("CLAN CREATE gagal (%s)\n" % ex)
                            data = CORE_RESP.get("CreateClan", b"")
                elif name == "JoinClan":
                    cid = parse_clan_id_req(body)
                    try:
                        if cid and store.clan_get(cid):
                            store.clan_add_member(cid, acct)
                        data = bytearray(); pb_int(data, 1, int(cid or 0))
                        data = bytes(data)
                    except Exception as ex:
                        sys.stderr.write("CLAN JOIN gagal (%s)\n" % ex)
                        data = CORE_RESP.get("JoinClan", b"")
                elif name in ("QuitClan", "RemoveClanMember"):
                    d = store.load(acct)
                    cid = parse_clan_id_req(body) or int(d.get("clan_id") or 0)
                    if cid:
                        store.clan_remove_member(cid, acct)
                    data = bytearray(); pb_int(data, 1, int(cid or 0))
                    data = bytes(data)
                elif name == "RequestAddingFriend":
                    target = _friend_target(body, acct)
                    if target:
                        d = store.load(acct)
                        t = store.load(target)
                        if str(target) not in d.get("friends"):
                            d.setdefault("friend_requests_out", [])
                            if str(target) not in d["friend_requests_out"]:
                                d["friend_requests_out"].append(str(target))
                            t.setdefault("friend_requests_in", [])
                            if str(acct) not in t["friend_requests_in"]:
                                t["friend_requests_in"].append(str(acct))
                            store.save(d); store.save(t)
                            sys.stderr.write("FRIEND REQ acct=%s -> %s\n" % (acct, target))
                    data = _ok_json()
                elif name == "AcceptFriend":       # terima permintaan -> jadi teman dua arah
                    other = _friend_target(body, acct)
                    if other:
                        for aid, fid in ((acct, other), (other, acct)):
                            dd = store.load(aid)
                            fr = dd.get("friends") or []
                            if str(fid) not in fr:
                                fr.append(str(fid))
                            dd["friends"] = fr
                            dd["friend_requests_in"] = [x for x in (dd.get("friend_requests_in") or []) if x != str(fid)]
                            dd["friend_requests_out"] = [x for x in (dd.get("friend_requests_out") or []) if x != str(fid)]
                            store.save(dd)
                    data = _ok_json()
                elif name == "RemoveFriend":
                    other = _friend_target(body, acct)
                    if other:
                        d = store.load(acct); o = store.load(other)
                        d["friends"] = [x for x in (d.get("friends") or []) if x != str(other)]
                        o["friends"] = [x for x in (o.get("friends") or []) if x != str(acct)]
                        store.save(d); store.save(o)
                    data = _ok_json()
                elif name == "BlockPlayer":
                    other = _friend_target(body, acct)
                    if other:
                        d = store.load(acct)
                        if str(other) not in (d.get("blocked") or []):
                            d.setdefault("blocked", []).append(str(other))
                        store.save(d)
                    data = _ok_json()
                elif name == "DeleteBlockPlayer":
                    other = _friend_target(body, acct)
                    if other:
                        d = store.load(acct)
                        d["blocked"] = [x for x in (d.get("blocked") or []) if x != str(other)]
                        store.save(d)
                    data = _ok_json()
                elif name == "ModifyNickname":
                    # ganti nama: f1 = nickname (string), f2 = use_card. Echo balik f1.
                    plain = _safe_plain(body)
                    newnick = ""
                    for f, wt, v in iter_fields(plain):
                        if f == 1 and wt == 2:
                            try:
                                newnick = v.decode()
                            except Exception:
                                pass
                    newnick = newnick.strip()
                    if newnick:
                        d = store.load(acct)
                        d["nickname"] = newnick
                        store.save(d)
                        sys.stderr.write("NICK acct=%s -> %r\n" % (acct, newnick))
                        o = bytearray(); pb_str(o, 1, newnick)
                        data = bytes(o)
                    else:
                        data = b""
                elif name in EMPTY_RES_ENDPOINTS:
                    data = build_empty_res(name)
                else:
                    data = CORE_RESP.get(name)
                    if data is None:
                        data = b""
                    sys.stderr.write("SELFCORE %s acct=%s -> %d byte\n" % (name, acct, len(data)))
                # --- multi-akun: ID di respons HARUS milik akun yang minta, dan
                # vault/outfit yang dibaca client harus nanam state akun ini,
                # bukan verbatim milik akun rekaman ---
                data = stamp(data, acct, name)
                data = splice_vault(name, data, acct)
                return self.send(200, data, "application/octet-stream")

        if PROXY and (self.path.startswith("/login/") or self.path.startswith("/core/") or self.path.startswith("/chrono/")):
            return self.proxy(body)

        _t = srv_now()
        self.send(200, json.dumps({"code": 0, "account_id": ACCOUNT_ID,
                                    "token": mint_token(),
                                    "session_time": _t + TOKEN_TTL,
                                    "vip_time": 0, "server_time": _t}))

    def webview_register(self, body):
        try:
            req = json.loads(body.decode() if isinstance(body, (bytes, bytearray)) else body)
        except Exception:
            return self.send(400, "bad request")
        aid = str(req.get("user_id", "")).strip()
        nick = str(req.get("nickname", "")).strip()
        pw = str(req.get("password", ""))
        if not aid.isdigit():
            return self.send(400, "Account ID harus angka")
        if not pw:
            return self.send(400, "Password wajib diisi")
        if store.account_exists(aid):
            d = store.load(aid)
            if d.get("password_hash"):
                return self.send(409, "Account ID sudah terdaftar")
        d = store.register(aid, nick or ("Player" + aid[-5:]), pw)
        sys.stderr.write("WEBVIEW REGISTER acct=%s nick=%s\n" % (aid, d["nickname"]))
        return self.send(200, json.dumps(session_payload(acct=aid)), "application/json")

    def webview_login(self, body):
        try:
            req = json.loads(body.decode() if isinstance(body, (bytes, bytearray)) else body)
        except Exception:
            return self.send(400, "bad request")
        aid = str(req.get("user_id", "")).strip()
        pw = str(req.get("password", ""))
        if not aid.isdigit() or not pw:
            return self.send(400, "isi ID & password")
        # PENTING: JANGAN pakai store.load() di sini — dia AUTO-CREATE akun
        # kosong kalau ID-nya nggak ada, jadi salah ketik ID (mis. "61003" bukan
        # "061003") malah bikin akun HANTU tanpa password yang langsung bisa
        # dimasuki, dan client nganggep itu sesi valid -> data beda -> relogin.
        if not store.account_exists(aid):
            sys.stderr.write("WEBVIEW LOGIN TOLAK acct=%s (akun nggak ada) hint=%s\n"
                             % (aid, _similar_accounts(aid)))
            return self.send(401, "Akun tidak terdaftar. %s" % (_similar_accounts(aid) or "Daftar dulu."))
        d = store.load(aid)
        # akun belum pernah set password (guest lama dari jalur login) -> login langsung
        if d.get("password_hash") and not store.check_password(d, pw):
            hint = _similar_accounts(aid)
            sys.stderr.write("WEBVIEW LOGIN GAGAL acct=%s (password salah) hint=%s\n" % (aid, hint))
            return self.send(401, "Password salah. %s" % (hint or "Cek lagi ID kamu."))
        sys.stderr.write("WEBVIEW LOGIN acct=%s\n" % aid)
        return self.send(200, json.dumps(session_payload(acct=aid)), "application/json")

    def login_answer(self, body):
        open(BASE + "/last-login.bin", "wb").write(body)
        # f22 = account_id (string) — identitas yang dipakai client saat login;
        # f1 = account_id (int64) cadangan. Kalau nggak kebaca -> ACCOUNT_ID.
        acct = ACCOUNT_ID
        try:
            plain = aes_decrypt(body)
            f22 = f1i = None
            for f, wt, v in iter_fields(plain):
                if f == 22 and wt == 2 and v.isdigit():
                    f22 = v.decode()
                elif f == 1 and wt == 0 and 100000 <= v < 10 ** 12:
                    f1i = str(v)
            acct = f22 or f1i or ACCOUNT_ID
        except Exception as ex:
            sys.stderr.write("LOGIN body nggak kebaca (%s) -> acct=%s\n" % (ex, acct))
        d = store.touch(acct)                        # file akun ini kebikin di sini
        if d.get("nickname", "").startswith("Player") or not d.get("nickname"):
            d["nickname"] = "Player" + str(acct)[-5:]
            store.save(d)
        out = bytearray()
        def v(f, n):
            out.append((f << 3) | 0)
            while True:
                b = n & 0x7F
                n >>= 7
                out.append(b | (0x80 if n else 0))
                if not n:
                    break
        def s_(f, val):
            b = val.encode()
            out.append((f << 3) | 2)
            v_len = len(b)
            while True:
                c = v_len & 0x7F
                v_len >>= 7
                out.append(c | (0x80 if v_len else 0))
                if not v_len:
                    break
            out.extend(b)
        v(1, int(acct)); s_(2, "ID"); s_(3, "ID"); s_(4, "ID"); s_(5, "")
        s_(6, "ID"); s_(7, "ID"); s_(8, mint_token(acct)); v(9, TOKEN_TTL)
        s_(10, "https://" + HOST + "/core"); v(11, 0); v(12, 0)
        sys.stderr.write("LOGIN acct=%s -> %d byte, token sub=%s\n" % (acct, len(out), acct))
        self.send(200, bytes(out), "application/octet-stream")

    def rewrite_core_url(self, data):
        new = ("https://" + HOST + "/core").encode()
        out = bytearray()
        i = 0
        while i < len(data):
            key = data[i]; i += 1
            f, wt = key >> 3, key & 7
            if wt == 2:
                ln = 0; s = 0
                while True:
                    c = data[i]; i += 1
                    ln |= (c & 0x7F) << s; s += 7
                    if not c & 0x80: break
                val = data[i:i + ln]; i += ln
                if f == 10:
                    val = new; ln = len(val)
                out.append(key)
                while True:
                    c = ln & 0x7F; ln >>= 7
                    out.append(c | (0x80 if ln else 0))
                    if not ln: break
                out.extend(val)
            else:
                out.append(key)
                if wt == 0:
                    while True:
                        c = data[i]; i += 1; out.append(c)
                        if not c & 0x80: break
                elif wt == 1:
                    out.extend(data[i:i + 8]); i += 8
                else:
                    break
        return bytes(out)

    def proxy_get(self):
        import urllib.request
        url = UPSTREAM + self.path
        rq = urllib.request.Request(url)
        rq.add_header("Origin", UPSTREAM)
        rq.add_header("Referer", UPSTREAM + "/chrono/login")
        rq.add_header("User-Agent", self.headers.get("User-Agent", "Mozilla/5.0"))
        if self.headers.get("Cookie"):
            rq.add_header("Cookie", self.headers["Cookie"])
        try:
            r = urllib.request.urlopen(rq, timeout=20)
            data = r.read()
            code = r.status
            ctype = r.headers.get("Content-Type", "text/html; charset=utf-8")
            self._up_hdrs = list(r.headers.items())
        except urllib.error.HTTPError as e:
            data = e.read(); code = e.code
            ctype = e.headers.get("Content-Type", "text/html; charset=utf-8")
            self._up_hdrs = list(e.headers.items())
        except Exception as e:
            return self.send(502, str(e), "text/plain")
        sys.stderr.write("PROXYGET %s -> %d, %d byte\n" % (self.path, code, len(data)))
        self.send_response(code)
        for k, v in getattr(self, "_up_hdrs", []):
            if k.lower() in ("content-length", "connection", "transfer-encoding"):
                continue
            self.send_header(k, v)
        self.send_header("Content-Type", ctype)
        self.send_header("Content-Length", str(len(data)))
        self.end_headers()
        self.wfile.write(data)

    def proxy(self, body):
        import urllib.request
        url = UPSTREAM + self.path
        req = urllib.request.Request(url, data=body, method="POST")
        for k, v in self.headers.items():
            if k.lower() in ("host", "content-length", "connection", "origin", "referer"):
                continue
            req.add_header(k, v)
        req.add_header("Origin", UPSTREAM)
        req.add_header("Referer", UPSTREAM + "/chrono/login")
        try:
            r = urllib.request.urlopen(req, timeout=20)
            data = r.read()
            code = r.status
            ctype = r.headers.get("Content-Type", "application/octet-stream")
            self._up_hdrs = list(r.headers.items())
        except urllib.error.HTTPError as e:
            data = e.read()
            code = e.code
            ctype = e.headers.get("Content-Type", "application/octet-stream")
            self._up_hdrs = list(e.headers.items())
        except Exception as e:
            sys.stderr.write("proxy gagal: %s\n" % e)
            return self.send(502, "{}")
        if self.path == "/login/MajorLogin" and code == 200:
            data = self.rewrite_core_url(data)
        fl = self.path.strip("/").replace("/", "_") or "root"
        open(BASE + "/resp-%s-%d.bin" % (fl, int(__import__("time").time())), "wb").write(data)
        sys.stderr.write("PROXY %s -> %d, %d byte\n" % (self.path, code, len(data)))
        self.send_response(code)
        for k, v in getattr(self, "_up_hdrs", []):
            if k.lower() in ("content-length", "connection", "transfer-encoding"):
                continue
            self.send_header(k, v)
        self.send_header("Content-Type", ctype)
        self.send_header("Content-Length", str(len(data)))
        self.end_headers()
        self.wfile.write(data)

    def do_GET(self):
        p = self.path.split("?")[0]
        if p.endswith("gameconfig.json"):
            cfg = [{
                "version": "1.56.1",
                "core_url": ("https://" + HOST) if SELF else "https://core.chronoprojects.com",
                "version_url": "https://" + HOST + "/live/",
                "resource_url": "https://" + HOST + "/assets/",
            }]
            self.send(200, json.dumps(cfg))
        elif p == "/healthz":
            self.send(200, "ok", "text/plain")
        elif p == "/" and REALLOGIN:
            return self.proxy_get()
        elif (p.startswith("/chrono/") or p.startswith("/core/")) and REALLOGIN:
            return self.proxy_get()
        elif p == "/chrono/login":
            self.send(200, login_html(), "text/html; charset=utf-8")
        elif p == "/chrono/complete":
            self.send(200, "<h1>ok</h1>", "text/html; charset=utf-8")
        elif p == "/apk":
            f = BASE + "/chrono-signed.apk"
            n = os.path.getsize(f)
            self.send_response(200)
            self.send_header("Content-Type", "application/vnd.android.package-archive")
            self.send_header("Content-Length", str(n))
            self.send_header("Content-Disposition", 'attachment; filename="chrono-patched.apk"')
            self.end_headers()
            with open(f, "rb") as fh:
                while True:
                    b = fh.read(1 << 20)
                    if not b:
                        break
                    self.wfile.write(b)
        else:
            sys.stderr.write("GET %s\n" % self.path)
            self.dump("GET")
            self.send(404, "{}")


def main():
    srv = ThreadingHTTPServer(("127.0.0.1", 8443), H)
    print("http://127.0.0.1:8443 siap (di-proxy nginx di 443)")
    srv.serve_forever()


if __name__ == "__main__":
    main()
