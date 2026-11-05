// aes2.js — base dibaca ulang tiap percobaan (ASLR/houdini bikin base berubah).
// Pakai: frida -U -f com.kipas.studio -l C:\ff\aes2.js

var OFF = {
    domain_get: 0x02dc3240,
    domain_get_assemblies: 0x02dc324c,
    assembly_get_image: 0x02dc2d24,
    class_from_name: 0x02dc2d48,
    class_get_method_from_name: 0x02dc2d70
};

function findBase() {
    try {
        var m = File.readAllText("/proc/self/maps");
        var re = /^([0-9a-f]+)-([0-9a-f]+) r--p 00000000 .*libil2cpp\.so$/gm;
        var r, out = [];
        while ((r = re.exec(m)) !== null) {
            var b = ptr("0x" + r[1]);
            try { if (b.readU32() !== 0x464c457f) continue; } catch (e) { continue; }
            out.push(b);
        }
        return out.length ? out[out.length - 1] : null;
    } catch (e) {}
    return null;
}

function hex(ptr, len) {
    if (!ptr || len <= 0) return "(null)";
    try {
        var u = new Uint8Array(ptr.readByteArray(Math.min(len, 512)));
        var s = "";
        for (var i = 0; i < u.length; i++) s += ("0" + u[i].toString(16)).slice(-2);
        return s;
    } catch (e) { return "(err)"; }
}

function arrData(p) {
    if (p.isNull()) return null;
    try {
        var len = p.add(12).readS32();
        if (len < 0 || len > 8192) return null;
        return { len: len, ptr: p.add(16) };
    } catch (e) { return null; }
}

var tries = 0;
var curBase = null;
var fns = null;

function retry(msg) {
    tries++;
    if (msg && tries % 10 === 0) console.log("[*] " + msg + " (coba " + tries + ")");
    if (tries < 900) setTimeout(attempt, 500);
    else console.log("[!] nyerah");
}

function build(b) {
    return {
        domainGet: new NativeFunction(b.add(OFF.domain_get), "pointer", []),
        domAsm: new NativeFunction(b.add(OFF.domain_get_assemblies), "pointer", ["pointer", "pointer"]),
        asmImg: new NativeFunction(b.add(OFF.assembly_get_image), "pointer", ["pointer"]),
        clsFromName: new NativeFunction(b.add(OFF.class_from_name), "pointer", ["pointer", "pointer", "pointer"]),
        clsMethod: new NativeFunction(b.add(OFF.class_get_method_from_name), "pointer", ["pointer", "pointer", "int"])
    };
}

function attempt() {
    var b = findBase();
    if (!b) return retry("nunggu libil2cpp");

    if (!curBase || !b.equals(curBase)) {
        curBase = b;
        try { fns = build(b); } catch (e) { return retry("gagal siapkan fungsi"); }
        console.log("[+] base " + b);
    }
    if (!fns) return retry("fungsi belum siap");

    var cnt = Memory.alloc(4);
    var asms = null, n = 0, err = null;
    try {
        asms = fns.domAsm(fns.domainGet(), cnt);
        n = cnt.readUInt();
    } catch (e) { err = e.message; n = 0; }

    if (n === 0 || n > 20000) {
        tries++;
        if (tries % 10 === 0) console.log("[*] domain belum siap (coba " + tries + ")" + (err ? " err=" + err : ""));
        if (tries < 900) return setTimeout(attempt, 500);
        console.log("[!] nyerah");
        return;
    }

    console.log("[*] assembly: " + n);
    var names = ["RijndaelManaged", "AesManaged", "AesCryptoServiceProvider", "Rijndael", "Aes"];
    var ns = Memory.allocUtf8String("System.Security.Cryptography");
    var hooked = 0;

    for (var i = 0; i < n; i++) {
        var img = fns.asmImg(asms.add(i * 4).readPointer());
        if (img.isNull()) continue;
        for (var x = 0; x < names.length; x++) {
            var k = fns.clsFromName(img, ns, Memory.allocUtf8String(names[x]));
            if (k.isNull()) continue;
            var m = fns.clsMethod(k, Memory.allocUtf8String("CreateEncryptor"), 2);
            if (m.isNull()) continue;
            var fn = m.readPointer();
            if (fn.isNull()) continue;
            console.log("[+] hook " + names[x] + ".CreateEncryptor @ " + fn);
            var site = fn.add(4);
            try { Memory.protect(fn, 16, "rwx"); } catch (e) { }
            try {
            Interceptor.attach(site, {
                onEnter: function (a) {
                    var key = arrData(a[1]), iv = arrData(a[2]);
                    console.log("\n=== KEY " + (key ? hex(key.ptr, key.len) : "(null)"));
                    console.log("=== IV  " + (iv ? hex(iv.ptr, iv.len) : "(null)"));
                }
            });
            } catch (e) { console.log("    attach gagal: " + e.message); }
            hooked++;
        }
    }
    console.log("[*] total hook: " + hooked);
}

attempt();
