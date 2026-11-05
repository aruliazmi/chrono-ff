#!/usr/bin/env python3
"""ffsrv.py — kerangka server FF. Tujuan tahap ini cuma lihat apa yang client kirim.

Jalan: python3 ffsrv.py 7777
Semua koneksi di-log mentah ke logs/<waktu>-<ip>.bin, plus hexdump ke stdout.
Tiap frame dicoba di-parse sebagai protobuf generik biar keliatan field-nya.
"""
import socket, sys, os, time, threading, binascii

PORT = int(sys.argv[1]) if len(sys.argv) > 1 else 7777
OUT = "logs"
os.makedirs(OUT, exist_ok=True)


def read_varint(b, i):
    r = s = 0
    while True:
        if i >= len(b):
            raise IndexError
        c = b[i]; i += 1
        r |= (c & 0x7F) << s
        s += 7
        if not c & 0x80:
            return r, i


def try_proto(b):
    """Coba baca sebagai protobuf generik: field number + wire type."""
    out = []
    i = 0
    try:
        while i < len(b):
            key, i = read_varint(b, i)
            f, wt = key >> 3, key & 7
            if wt == 0:
                v, i = read_varint(b, i)
                out.append(f"  #{f} varint {v}")
            elif wt == 2:
                ln, i = read_varint(b, i)
                if ln > len(b) - i:
                    return out + [f"  #{f} len={ln} (kepotong)"]
                sub = b[i:i + ln]; i += ln
                txt = sub.decode('utf-8', 'replace')
                if all(32 <= ord(c) < 127 for c in txt) and txt:
                    out.append(f"  #{f} str {txt!r}")
                else:
                    out.append(f"  #{f} bytes {sub[:24].hex()}")
            elif wt == 5:
                out.append(f"  #{f} f32 {b[i:i+4].hex()}"); i += 4
            elif wt == 1:
                out.append(f"  #{f} f64 {b[i:i+8].hex()}"); i += 8
            else:
                return out + [f"  wiretype {wt} aneh"]
    except IndexError:
        out.append("  (varint kepotong)")
    return out


def handle(conn, addr):
    tag = f"{int(time.time())}-{addr[0]}-{addr[1]}"
    path = os.path.join(OUT, tag + ".bin")
    print(f"\n=== koneksi {addr[0]}:{addr[1]} -> {path}")
    total = 0
    with open(path, "wb") as f:
        while True:
            try:
                data = conn.recv(65536)
            except Exception as e:
                print("recv error", e)
                break
            if not data:
                break
            total += len(data)
            f.write(data)
            f.flush()
            print(f"[{addr[1]}] {len(data)} byte")
            print("  " + binascii.hexlify(data[:64]).decode())
            for line in try_proto(data[:512]):
                print(line)
    print(f"=== putus {addr[0]}:{addr[1]}, total {total} byte")
    conn.close()


def udp_loop():
    u = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
    u.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
    u.bind(("0.0.0.0", PORT))
    print(f"dengerin UDP :{PORT}")
    while True:
        data, a = u.recvfrom(65536)
        print(f"\n=== UDP {a[0]}:{a[1]} {len(data)} byte")
        print("  " + binascii.hexlify(data[:64]).decode())
        for line in try_proto(data[:512]):
            print(line)


def main():
    threading.Thread(target=udp_loop, daemon=True).start()
    s = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
    s.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
    s.bind(("0.0.0.0", PORT))
    s.listen(16)
    print(f"dengerin TCP :{PORT}, log ke {OUT}/")
    while True:
        c, a = s.accept()
        threading.Thread(target=handle, args=(c, a), daemon=True).start()


if __name__ == "__main__":
    main()
