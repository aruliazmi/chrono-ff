#!/usr/bin/env python3
"""Harness: replay request mutasi asli ke server lokal, dump ack-nya.
Pakai: python3 replay.py <Endpoint> [hex_plaintext]
"""
import sys, os, json

# --- dir kerja: default = folder file ini, overridable via env FF_DIR ---
BASE = os.environ.get("FF_DIR") or os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, BASE)
os.chdir(BASE)
import urllib.request
from cryptography.hazmat.primitives.ciphers import Cipher, algorithms, modes

AES_KEY = bytes.fromhex("1860a234cf6f8b853df690344be791dd")
AES_IV = bytes.fromhex("02f5989ec026b2dfb24421ad1a9f908d")

def enc(b):
    c = Cipher(algorithms.AES(AES_KEY), modes.CBC(AES_IV)).encryptor()
    p = b + bytes(16 - len(b) % 16)
    return c.update(p) + c.finalize()

def post(name, plain, tok):
    req = urllib.request.Request("http://127.0.0.1/core/" + name, data=enc(bytes.fromhex(plain)),
                                headers={"Authorization": "Bearer " + tok,
                                         "Content-Type": "application/octet-stream"})
    return urllib.request.urlopen(req, timeout=10).read()

if __name__ == "__main__":
    import chrono_srv as C
    tok = C.mint_token()
    name = sys.argv[1]
    plain = sys.argv[2] if len(sys.argv) > 2 else None
    if plain is None:
        d = json.load(open(BASE + '/players/12497454.json'))
        plain = d['mutations'].get(name)
        if plain is None:
            print("no stored request for", name); sys.exit(1)
    print("REQ %s plain=%s" % (name, plain))
    r = post(name, plain, tok)
    print("RESP %d B" % len(r))
    open('/tmp/ack_%s.bin' % name, 'wb').write(r)
    from pbdump import pretty
    print("\n".join(pretty(r, maxdepth=4)))
