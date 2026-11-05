// dump-metadata.js — cari global-metadata.dat yang udah didekripsi di memory, tulis ke /data/local/tmp
// pakai: frida -U -f com.kipas.studio -l dump-metadata.js
//
// Nggak butuh nama symbol. Metadata dicari dari magic-nya, terus versinya
// divalidasi (harus 0x17 = 23) biar nggak salah tangkap.
//
// Yang discan cuma range rw- (heap / anon). File .dat aslinya ke-mmap r--,
// isinya masih terenkripsi, jadi nggak perlu ikut discan.

const MAGIC = 'af 1b b1 fa';
const SIZE = 15592256;          // ukuran asli global-metadata.dat di APK
const OUT = '/data/local/tmp/global-metadata-dumped.dat';
const DEADLINE = Date.now() + 90000;

let done = false;
let scanning = false;

function validAt(addr) {
  try {
    return Memory.readU32(addr.add(4)) === 23;
  } catch (e) {
    return false;
  }
}

function dumpAt(addr) {
  if (done) return;
  done = true;
  try {
    const buf = Memory.readByteArray(addr, SIZE);
    const f = new File(OUT, 'wb');
    f.write(buf);
    f.flush();
    f.close();
    console.log('[+] OK  base=' + addr + '  size=' + SIZE);
    console.log('[+] file: ' + OUT);
    console.log('[+] tarik pakai: adb pull ' + OUT);
  } catch (e) {
    console.log('[-] gagal nulis: ' + e);
    done = false;
  }
}

function tick() {
  if (done) return;
  if (Date.now() > DEADLINE) {
    console.log('[-] 90 detik nggak ketemu. Aplikasi mungkin belum lewat il2cpp init.');
    return;
  }
  if (scanning) {
    setTimeout(tick, 300);
    return;
  }
  scanning = true;

  let ranges;
  try {
    ranges = Process.enumerateRanges('rw-').filter(r => r.size >= SIZE);
  } catch (e) {
    ranges = [];
  }

  let left = ranges.length;
  if (left === 0) {
    scanning = false;
    setTimeout(tick, 500);
    return;
  }

  for (const r of ranges) {
    try {
      Memory.scan(r.base, r.size, MAGIC, {
        onMatch(addr) {
          if (done) return;
          if (validAt(addr)) {
            console.log('[+] ketemu di ' + addr);
            dumpAt(addr);
          }
        },
        onComplete() {
          if (--left === 0) {
            scanning = false;
            if (!done) setTimeout(tick, 500);
          }
        }
      });
    } catch (e) {
      if (--left === 0) {
        scanning = false;
        if (!done) setTimeout(tick, 500);
      }
    }
  }
}

console.log('[*] nunggu il2cpp init...');
setTimeout(tick, 2500);
