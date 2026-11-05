#!/usr/bin/env python3
"""E2E: equip tiap kategori, lalu cek GET endpoint nge-reflect state user."""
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
                                data=enc(bytes.fromhex(plain_hex)),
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

if __name__ == "__main__":
    import chrono_srv as C
    tok = C.mint_token()
    acct = C.acct_from_auth({"Authorization": "Bearer " + tok})
    print("akun:", acct)
    print("=" * 60)

    def build(fn):
        o = bytearray(); fn(o); return o.hex()

    # 1. equip emote slot 5 -> 909000012
    print("1) equip emote slot5 = 909000012")
    call("/core/ChooseEmote", build(lambda o: (C.pb_int(o, 1, 5), C.pb_int(o, 2, 909000012))), tok)

    # 2. equip senjata (ChooseSlots) — slot0 = 907300099, sisanya 0 (60 slot)
    print("2) ChooseSlots slot0=907300099")
    slots = [907300099] + [0] * 59
    packed = bytearray()
    for n in slots:
        C.pb_varint(packed, n)
    req2 = bytearray(); C.pb_bytes(req2, 1, bytes(packed))
    call("/core/ChooseSlots", req2.hex(), tok)

    # 3. ganti karakter -> 102000008
    print("3) SelectProfile -> 102000008")
    call("/core/SelectProfile", build(lambda o: C.pb_int(o, 1, 102000008)), tok)

    # 4. pet -> 1300000091
    print("4) SelectPet -> 1300000091")
    call("/core/SelectPet", build(lambda o: (C.pb_int(o, 1, 1300000091), C.pb_int(o, 2, 1))), tok)

    # 5. show -> b5d1cab003 (907...)
    print("5) ChooseShow -> 903000041")
    call("/core/ChooseShow", build(lambda o: C.pb_bytes(o, 1, C.varint_bytes(903000041))), tok)

    print()
    print("=" * 60)
    print("STORE sekarang:")
    d = json.load(open(BASE + '/players/%s.json' % acct))
    for k in ("equipped_suit", "equipped_character", "equipped_emote",
              "equipped_weapon", "equipped_pet", "emote_slots", "loadout_ids"):
        print("  %-20s %s" % (k, d.get(k)))
    print()
    print("=" * 60)
    print("GET endpoint nge-reflect?")
    # GetBackpack
    bp = call("/core/GetBackpack", "", tok)
    print("  GetBackpack %dB" % len(bp))
    # cari blob equipped di f2
    top = F(bp)
    for f, wt, v in top:
        if f == 2:
            sub = dict((a, c) for a, _, c in F(v))
            print("   f2.1 suit=%s" % sub.get(1))
            print("   f2.3 blob=%s" % (sub.get(3) or b'').hex()[:40])
    # GetPlayerPersonalShow
    pp = call("/core/GetPlayerPersonalShow", "", tok)
    print("  GetPlayerPersonalShow %dB" % len(pp))
    for f, wt, v in F(pp):
        if f == 2:
            sub = dict((a, c) for a, _, c in F(v))
            print("   f2.1 suit=%s  f2.4 blob=%s" % (sub.get(1), (sub.get(4) or b'').hex()[:32]))
    # LoginGetProfile
    lp = call("/core/LoginGetProfile", "", tok)
    print("  LoginGetProfile %dB" % len(lp))
    t2 = F(lp)
    for f, wt, v in t2:
        if f == 2 and wt == 2:
            sub = dict((a, c) for a, _, c in F(v))
            st = sub.get(2)
            if st and len(st) == 65:
                print("   f2.2 player-state: %s" % vlist(st)[:6])
