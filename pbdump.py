#!/usr/bin/env python3
"""Pretty-print protobuf tanpa schema (heuristik) buat bedah ack mutasi CHRONO."""
import sys, glob, os

def rd(b, i):
    r = 0; s = 0
    while i < len(b):
        x = b[i]; i += 1
        r |= (x & 0x7f) << s
        if not x & 0x80: return r, i
        s += 7
        if s > 63: break
    raise IndexError("varint out of range")

def looks_text(b):
    if len(b) < 3: return False
    try:
        s = b.decode('utf-8')
    except Exception:
        return False
    return all(32 <= ord(c) < 127 or c in '\n\r\t' for c in s)

def pretty(b, ind=0, maxdepth=6, path=""):
    i = 0; out = []
    pad = "  " * ind
    while i < len(b):
        try:
            k, i = rd(b, i)
        except IndexError:
            out.append(pad + "!trunc"); break
        f, wt = k >> 3, k & 7
        if f == 0:
            out.append(pad + "!field0"); break
        if wt == 0:
            try:
                v, i = rd(b, i)
            except IndexError:
                out.append(pad + "!trunc"); break
            out.append("%s%d: varint %d%s" % (pad, f, v, ("  (id?)" if v > 99999 else "")))
        elif wt == 2:
            n, i = rd(b, i)
            sub = b[i:i+n]; i += n
            if len(sub) != n:
                out.append(pad + "!short"); break
            tag = ""
            if len(sub) in (20, 24, 28, 32, 55, 64, 65) and not looks_text(sub):
                tag = "  <blob %d>" % len(sub)
            elif looks_text(sub):
                tag = "  \"%s\"" % sub.decode('utf-8', 'replace')[:50]
            if ind < maxdepth and not looks_text(sub) and sub:
                inner = pretty(sub, ind+1, maxdepth, path + str(f) + ".")
                head = "%s%d: msg(%d)%s" % (pad, f, n, tag)
                if inner:
                    out.append(head); out.extend(inner)
                else:
                    out.append(head)
            else:
                out.append("%s%d: len%d%s %s" % (pad, f, n, tag, sub[:28].hex()))
        elif wt == 5:
            v = int.from_bytes(b[i:i+4], 'little'); i += 4
            out.append("%s%d: fixed32 %d" % (pad, f, v))
        elif wt == 1:
            v = int.from_bytes(b[i:i+8], 'little'); i += 8
            out.append("%s%d: fixed64 %d" % (pad, f, v))
        else:
            out.append(pad + "!wt%d" % wt); break
    return out

if __name__ == "__main__":
    for pat in sys.argv[1:]:
        for fn in sorted(glob.glob(pat)):
            b = open(fn, 'rb').read()
            print("\n=== %s (%d B)" % (os.path.basename(fn), len(b)))
            print("\n".join(pretty(b, maxdepth=int(os.environ.get("MD", "6"))))) 
