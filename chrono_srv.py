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
TOKEN_TTL = int(os.environ.get("FF_TOKEN_TTL", "86400"))
# id akun ASLI di rekaman (GetLoginData f1) — beda dari ACCOUNT_ID default.
# Retag nangkep DUA-DUANYA: 12534902 (rekaman baru) & 12497454 (default lama).
REC_ACCOUNT = os.environ.get("FF_REC_ACCOUNT", "12534902")
OLD_ACCOUNTS = {int(ACCOUNT_ID), int(REC_ACCOUNT)}
# kalau 1, token tanpa tanda tangan sah / kadaluarsa DITOLAK (fallback ke ACCOUNT_ID)
STRICT_TOKEN = os.environ.get("FF_STRICT_TOKEN", "0") == "1"
# jangan bekukan waktu di module scope — pakai srv_now() per-request (lihat bawah)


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


def build_f2(suit, blob, f7, f9):
    o = bytearray()
    pb_int(o, 1, suit)
    pb_int(o, 2, 0)
    pb_bytes(o, 3, blob)
    pb_int(o, 5, 0)
    pb_int(o, 6, 0)
    pb_bytes(o, 7, f7)
    pb_bytes(o, 8, b"")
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


def backpack_template():
    global _BACKPACK_TPL
    if _BACKPACK_TPL is None:
        import glob as _g
        fs = _g.glob(BASE + "/resp-core_GetBackpack-*.bin")
        fs.sort(key=lambda x: __import__("os").path.getsize(x), reverse=True)
        _BACKPACK_TPL = open(fs[0], "rb").read()
    return _BACKPACK_TPL


def build_equipped_state(suit, blob):
    """Structure #2 (dipakai GetPlayerPersonalShow / LoginGetProfile / ack ChangeClothes):
    f1=suit, f2=8, f3=0, f4=blob, f5=slots, f6=1, f9=0."""
    o = bytearray()
    pb_int(o, 1, suit)
    pb_int(o, 2, 8)
    pb_int(o, 3, 0)
    pb_bytes(o, 4, blob)
    for slot, val in [(0, 806), (1, 0), (2, 0), (3, 0)]:
        e = bytearray()
        pb_int(e, 1, slot)
        pb_int(e, 2, val)
        pb_bytes(o, 5, bytes(e))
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


def rewrite_equipped(buf, suit, blob):
    """Rekursif re-serialize, ganti tiap equipped-state (structure #2) dgn state baru."""
    new_eq = build_equipped_state(suit, blob)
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
                out.append(k)
                lb = bytearray()
                pb_varint(lb, len(new_eq))
                out.extend(lb)
                out.extend(new_eq)
            elif looks_valid_msg(content):
                r = rewrite_equipped(content, suit, blob)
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


def seed_account(acct, d):
    """Akun baru dapet COPY template rekaman (loadout/nick), bukan lihat punya
    akun 12534902. Setelah ini tiap akun punya state sendiri yang bisa diverge."""
    changed = False
    if not d.get("loadout_ids"):
        blob = None
        ps = CORE_RESP.get("GetPlayerPersonalShow")
        if ps:
            f2 = _pb_nested(ps, 2)
            if f2:
                f4 = _pb_nested(f2, 4)
                if f4 and len(f4) >= 30:
                    blob = f4
        if blob:
            ids, i = [], 0
            try:
                while i < len(blob):
                    n, i = parse_varint(blob, i)
                    ids.append(n)
            except Exception:
                ids = []
            if ids:
                d["loadout_ids"] = ids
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
        out = rewrite_equipped(data, suit, blob)
        # nick + loadout blob per akun (kalau akun sudah punya state sendiri)
        nick = d.get("nickname")
        ids = d.get("loadout_ids") or []
        f1 = _pb_nested(out, 1)
        if f1 and nick:
            out = _patched_nested(out, 1, _patch_sub_nick(f1, nick))
        if ids:
            packed = bytearray()
            for n in ids:
                packed.extend(varint_bytes(int(n)))
            f2 = _pb_nested(out, 2)
            if f2:
                # substruktur f2 sendiri: f1=suit f2=? f3=? f4=blob65
                if name == "GetPlayerPersonalShow":
                    f2n = _patch_loadout_blob(f2, bytes(packed))
                    out = _patched_nested(out, 2, f2n)
                else:
                    f2n = _patch_login_profile_loadout(f2, bytes(packed))
                    out = _patched_nested(out, 2, f2n)
        return out
    return data


def _patch_loadout_blob(f2, packed):
    """GetPlayerPersonalShow f2.f4 = 65-byte loadout blob."""
    return pb_rewrite_bytes(f2, 4, packed)


def _patch_login_profile_loadout(f2, packed):
    """LoginGetProfile f2.g2 = 65-byte loadout blob."""
    return pb_rewrite_bytes(f2, 2, packed)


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
        blob = d.get("equipped_blob", "")
        if isinstance(blob, str):
            blob = bytes.fromhex(blob) if blob else b""
        o = bytearray()
        pb_int(o, 1, int(suit))
        pb_int(o, 2, 8)
        pb_int(o, 3, 0)
        if blob:
            pb_bytes(o, 4, blob)
        # pertahankan entry slot f5 dari template (nilai ref*100+6)
        for f, wt, v in fields:
            if f == 5 and wt == 2:
                pb_bytes(o, 5, v)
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
                body = bytearray()
                slots_done = set()
                for _, ewt, entry in iter_fields(v):
                    if ewt != 2:
                        continue          # entry varint: bukan slot {1:slot,2:emote}
                    sub = dict((a, c) for a, _, c in iter_fields(entry))
                    slot = sub.get(1)
                    em = emotes.get(slot, sub.get(2))
                    if slot is None:
                        continue
                    e = bytearray()
                    pb_int(e, 1, int(slot))
                    if em:
                        pb_int(e, 2, int(em))
                    pb_bytes(body, 1, bytes(e))
                    slots_done.add(int(slot))
                for slot in sorted(emotes):
                    if slot in slots_done:
                        continue
                    e = bytearray()
                    pb_int(e, 1, slot)
                    pb_int(e, 2, emotes[slot])
                    pb_bytes(body, 1, bytes(e))
                pb_bytes(o, 8, bytes(body))
            else:
                pb_int(o, 8, v)
        elif f == 9:                     # id terpilih
            p = pick_show()
            if p:
                if wt == 2:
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


def build_backpack(d):
    """Backpack dengan equipped state PERSISTEN: field 2 di-rebuild dari store.

    f2 sub-field: 1=suit, 2=0, 3=blob outfit, 5/6=0, 7=player-state (item id
    non-zero dari loadout), 9=id terpilih (show/emote), 12=0.
    Blob equipped panjangnya VARIABEL (4 byte per slot) — jangan di-truncate.
    """
    tpl = backpack_template()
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

    body = build_f2(suit, blob, bytes(f7), f9)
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
    """JWT HS256 asli: header.payload.signature, signature = HMAC-SHA256(FF_SECRET).

    `sub` = account_id sebagai string (client nggak pernah parse angka besar dari JSON
    float). TTL per-token biar sesi bisa di-expire tanpa restart service."""
    t = srv_now()
    sub = str(acct if acct is not None else ACCOUNT_ID)
    ttl = int(ttl if ttl is not None else TOKEN_TTL)
    h = b64(json.dumps({"alg": "HS256", "typ": "JWT"}, separators=(",", ":")).encode())
    p = b64(json.dumps({"sub": sub, "iat": t, "exp": t + ttl}, separators=(",", ":")).encode())
    sig = b64(hmac.new(FF_SECRET, (h + "." + p).encode(), hashlib.sha256).digest())
    return h + "." + p + "." + sig


def verify_token(tok):
    """Return payload dict kalau signature + exp valid, None kalau nggak."""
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
    if exp is not None and int(exp) < srv_now():     # kadaluarsa -> tolak
        return None
    return d


def acct_from_auth(headers):
    """account_id dari token: cuma percaya `sub` kalau signature + exp valid.

    Kalau token cacat: STRICT_TOKEN=1 -> jatuh ke ACCOUNT_ID (tameng default);
    STRICT_TOKEN=0 -> tetap ambil `sub` mentah (mode kompat lama) supaya
    client versi lama nggak langsung mati. Log sekali per proses biar keliatan."""
    global _TOKEN_WARNED
    a = headers.get("Authorization", "") if hasattr(headers, "get") else ""
    tok = a.split("Bearer", 1)[-1].strip()
    if not tok:
        return ACCOUNT_ID
    d = verify_token(tok)
    if d:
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


def session_payload(token=None, acct=None):
    """Payload /chrono/session + handoff — token & session_time dari token yang SAMA,
    biar nggak ada dua token beda isi dalam satu login."""
    t = srv_now()
    tok = token or mint_token(acct)
    exp = t + TOKEN_TTL
    try:
        d = verify_token(tok)
        if d and d.get("exp"):
            exp = int(d["exp"])
    except Exception:
        pass
    return {
        "account_id": str(acct or ACCOUNT_ID),
        "token": tok,
        "session_time": exp,
        "vip_time": 0,
        "server_time": t,
    }


def handoff(acct=None):
    """handoff = payload /chrono/session (satu token, satu account_id)."""
    return json.dumps(session_payload(acct=acct), separators=(",", ":"))


LOGIN_HTML_TMPL = """<!doctype html><meta charset=utf-8>
<title>CHRONO</title>
<style>body{background:#111;color:#ddd;font:16px system-ui;display:grid;place-items:center;height:100vh;margin:0}
b{color:#D4A548}</style>
<div>masuk sebagai <b>%s</b>...</div>
<script>
const h = %s;
location.replace("/chrono/complete?handoff=" + encodeURIComponent(h));
</script>
"""


def login_html(acct=None):
    acct = str(acct or ACCOUNT_ID)
    return LOGIN_HTML_TMPL % (acct, json.dumps(handoff(acct)))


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
            if base == "/chrono/session":
                acct = acct_from_auth(self.headers)
                return self.send(200, json.dumps(session_payload(acct=acct)))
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
                    data = build_backpack(d)
                    open(BASE + "/change.log", "a").write("%s BACKPACK acct=%s suit=%d\n" % (int(time.time()), acct, d.get("equipped_suit")))
                    sys.stderr.write("SELFCORE GetBackpack acct=%s -> %d byte\n" % (acct, len(data)))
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
                        ids = [x for x in (f1 if isinstance(f1, list) else []) if x]
                        if ids:
                            d["loadout_ids"] = ids
                            d["equipped_weapon"] = ids[0]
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
                    elif name in ("SelectProfile", "EquipSkill"):
                        cid = f1
                        if cid:
                            d["equipped_character"] = cid
                            d["equipped_suit"] = cid
                            b = char_blob(cid)
                            if b:
                                d["equipped_blob"] = b.hex()
                        m_id = cid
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
                                    "session_time": _t + 86400,
                                    "vip_time": 0, "server_time": _t}))

    def login_answer(self, body):
        open(BASE + "/last-login.bin", "wb").write(body)
        # --- multi-akun: akun diambil dari LoginReq itu sendiri -------------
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
        s_(6, "ID"); s_(7, "ID"); s_(8, mint_token(acct)); v(9, 86398)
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
