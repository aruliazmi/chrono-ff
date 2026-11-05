// dump-il2cpp.js — tulis libil2cpp.so yang udah ke-decrypt dari memory ke /data/local/tmp
// pakai: frida -U -f com.kipas.studio -l dump-il2cpp.js
//
// Ditulis per 4 MB biar nggak sekali tarik 59 MB.

const MODULE = 'libil2cpp.so';
const OUT = '/data/local/tmp/libil2cpp-dumped.so';
const CHUNK = 4 * 1024 * 1024;

function dump() {
  const m = Process.findModuleByName(MODULE);
  if (!m) {
    console.log('[-] modul ' + MODULE + ' belum ke-load, coba lagi...');
    setTimeout(dump, 500);
    return;
  }

  console.log('[+] modul di ' + m.base + '  size=' + m.size);

  let off = 0;
  const f = new File(OUT, 'wb');

  function step() {
    if (off >= m.size) {
      f.flush();
      f.close();
      console.log('[+] OK  ' + m.size + ' byte -> ' + OUT);
      console.log('[+] tarik pakai: adb pull ' + OUT);
      return;
    }
    const n = Math.min(CHUNK, m.size - off);
    try {
      const buf = Memory.readByteArray(m.base.add(off), n);
      f.write(buf);
      off += n;
      console.log('[*] ' + off + '/' + m.size);
    } catch (e) {
      console.log('[-] gagal di offset ' + off + ': ' + e);
      f.flush();
      f.close();
      return;
    }
    setTimeout(step, 50);
  }

  step();
}

console.log('[*] nunggu modul...');
setTimeout(dump, 2500);
