#!/usr/bin/env python3
"""Verifikasi ack mutasi: setiap ack harus nge-echo pilihan USER, bukan state rekaman."""
import sys, os, json

# --- dir kerja: default = folder file ini, overridable via env FF_DIR ---
BASE = os.environ.get("FF_DIR") or os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, BASE)
os.chdir(BASE)
import urllib.request
from cryptography.hazmat.primitives.ciphers import Cipher, algorithms, modes
from pbdump import rd

AES_KEY = bytes.fromhex("1860a234cf6f8b853df690344be791dd")
AES_IV = bytes.fromhex("02f5989ec026b2dfb24421ad1a9f908d")

def enc(b):
    c = Cipher(algorithms.AES(AES_KEY), modes.CBC(AES_IV)).encryptor()
    p = b + bytes(16 - len(b) % 16)
    return c.update(p) + c.finalize()

def call(path, plain_hex, tok):
    req = urllib.request.Request("http://127.0.0.1" + path,
                                data=enc(bytes.fromhex(plain_hex)) if plain_hex else b"",
                                headers={"Authorization": "Bearer " + tok,
                                         "Content-Type": "application/octet-stream"})
    return urllib.request.urlopen(req, timeout=15).read()

def F(buf):
    out = []; i = 0
    while i < len(buf):
        try: k, i = rd(buf, i)
        except Exception: return out
        f, wt = k >> 3, k & 7
        if f == 0: return out
        if wt == 0:
            try: v, i = rd(buf, i)
            except Exception: return out
            out.append((f, wt, v))
        elif wt == 2:
            n, j = rd(buf, i)
            if j + n > len(buf): return out
            i = j + n; out.append((f, wt, buf[j:j + n]))
        elif wt == 5: i += 4; out.append((f, 5, b""))
        elif wt == 1: i += 8; out.append((f, 1, b""))
        else: return out
    return out

def vlist(b):
    o = []; i = 0
    while i < len(b):
        v, i = rd(b, i); o.append(v)
    return o

def inner1(buf):
    """Ambil isi field 1 nested."""
    for f, wt, v in F(buf):
        if f == 1 and wt == 2:
            return F(v)
    return []

if __name__ == "__main__":
    import chrono_srv as C
    tok = C.mint_token()
    acct = C.acct_from_auth({"Authorization": "Bearer " + tok})

    # snapshot store, dibalikin di akhir biar verifier nggak ngerusak state user
    p = BASE + '/players/%s.json' % acct
    snap = open(p).read()
    d = json.loads(snap)

    def rep(fn):
        o = bytearray(); fn(o); return o.hex()

    print("=" * 70)
    print("CEK 1: ChooseEmote slot 5 -> 909000012")
    ack = call("/core/ChooseEmote", rep(lambda o: (C.pb_int(o, 1, 5), C.pb_int(o, 2, 909000012))), tok)
    sub = dict((f, v) for f, _, v in inner1(ack))
    f8 = sub.get(8)
    entries = {}
    for _, ewt, e in F(f8):
        if ewt == 2:
            dd = dict((a, c) for a, _, c in F(e))
            entries[dd.get(1)] = dd.get(2)
    print("  ack %dB, f8 slots->emote: %s" % (len(ack), entries))
    print("  HARUS ada slot 5 -> 909000012:", entries.get(5) == 909000012)
    print("  f1 (suit) =", sub.get(1), "(store:", d.get('equipped_suit'), ")")

    print()
    print("=" * 70)
    print("CEK 2: ChooseSlots -> 907300099")
    slots = [907300099] + [0] * 59
    packed = bytearray()
    for n in slots: C.pb_varint(packed, n)
    r2 = bytearray(); C.pb_bytes(r2, 1, bytes(packed))
    ack = call("/core/ChooseSlots", r2.hex(), tok)
    sub = dict((f, v) for f, _, v in inner1(ack))
    print("  ack %dB, f7 (loadout) = %s" % (len(ack), vlist(sub.get(7, b'')) if sub.get(7) else None))

    print()
    print("=" * 70)
    print("CEK 3: SelectProfile -> 102000008 (blob harus ikut ganti)")
    ack = call("/core/SelectProfile", rep(lambda o: C.pb_int(o, 1, 102000008)), tok)
    sub = dict((f, v) for f, _, v in inner1(ack))
    print("  ack %dB, f1(suit)=%s f4(blob)=%s" % (len(ack), sub.get(1), (sub.get(4) or b'').hex()[:44]))
    print("  blob == CHAR_BLOB[102000008]:", (sub.get(4) or b'').hex() == C.CHAR_BLOB[102000008])

    print()
    print("=" * 70)
    print("CEK 4: SelectPet -> 1300000091")
    ack = call("/core/SelectPet", rep(lambda o: (C.pb_int(o, 1, 1300000091), C.pb_int(o, 2, 1))), tok)
    sel = []
    for f, wt, v in F(ack):
        if f == 1 and wt == 2:
            dd = dict((a, c) for a, _, c in F(v))
            if dd.get(5) == 1:
                sel.append(dd.get(1))
    print("  ack %dB, pet dengan f5=1 (terpilih): %s" % (len(ack), sel))
    print("  HARUS 1300000091:", 1300000091 in sel)

    print()
    print("=" * 70)
    print("CEK 5: GetPetList reflect pet terpilih?")
    pl = call("/core/GetPetList", "", tok)
    sel = []
    for f, wt, v in F(pl):
        if f == 1 and wt == 2:
            dd = dict((a, c) for a, _, c in F(v))
            if dd.get(5) == 1:
                sel.append(dd.get(1))
    print("  pet terpilih di GetPetList: %s" % sel)

    # balikin store ke snapshot
    open(p, 'w').write(snap)
    C.CORE_RESP.clear()
    C.CORE_RESP.update(C.load_canned())
    print()
    print("store dibalikin ke snapshot.")
