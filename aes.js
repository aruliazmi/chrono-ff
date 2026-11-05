// aes.js — tangkap key + IV AES dari il2cpp.
// Pakai: frida -U -f com.kipas.studio -l C:\ff\aes.js
// Tunggu sampai muncul "total hook", lewat login, lalu tap "tap to begin".

var mod = null;

function waitMod(cb) {
    mod = Process.findModuleByName("libil2cpp.so");
    if (mod) return cb();
    console.log("[*] nunggu libil2cpp...");
    var t = setInterval(function () {
        mod = Process.findModuleByName("libil2cpp.so");
        if (mod) { clearInterval(t); cb(); }
    }, 500);
}

function ex(n, ret, args) {
    var p = mod.findExportByName(n);
    if (!p) { console.log("[!] export hilang: " + n); return null; }
    return new NativeFunction(p, ret, args);
}

function readStr(p) { try { return p.readCString(); } catch (e) { return ""; } }

function arrData(p) {
    if (p.isNull()) return null;
    try {
        var len = p.add(12).readS32();
        if (len < 0 || len > 8192) return null;
        return { len: len, ptr: p.add(16) };
    } catch (e) { return null; }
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

waitMod(function () {
    console.log("[+] libil2cpp @ " + mod.base);

    var domainGet = ex("il2cpp_domain_get", "pointer", []);
    var domAssemblies = ex("il2cpp_domain_get_assemblies", "pointer", ["pointer", "pointer"]);
    var asmImage = ex("il2cpp_assembly_get_image", "pointer", ["pointer"]);
    var imgClassCount = ex("il2cpp_image_get_class_count", "uint", ["pointer"]);
    var imgClass = ex("il2cpp_image_get_class", "pointer", ["pointer", "uint"]);
    var clsName = ex("il2cpp_class_get_name", "pointer", ["pointer"]);
    var clsMethod = ex("il2cpp_class_get_method_from_name", "pointer", ["pointer", "pointer", "int"]);

    if (!domainGet || !domAssemblies || !asmImage) { console.log("[!] API il2cpp nggak lengkap"); return; }

    var targets = ["RijndaelManaged", "AesManaged", "AesCryptoServiceProvider", "Rijndael", "Aes"];
    var hooked = 0;

    var cnt = Memory.alloc(4);
    var asms = domAssemblies(domainGet(), cnt);
    var n = cnt.readUInt();
    console.log("[*] assembly: " + n);

    for (var i = 0; i < n; i++) {
        var img = asmImage(asms.add(i * 4).readPointer());
        if (img.isNull()) continue;
        var cc = imgClassCount(img);
        for (var j = 0; j < cc; j++) {
            var k = imgClass(img, j);
            if (k.isNull()) continue;
            var nm = readStr(clsName(k));
            if (targets.indexOf(nm) < 0) continue;

            var m = clsMethod(k, Memory.allocUtf8String("CreateEncryptor"), 2);
            if (!m.isNull()) {
                var fn = m.readPointer();
                if (!fn.isNull()) {
                    console.log("[+] hook " + nm + ".CreateEncryptor @ " + fn);
                    Interceptor.attach(fn, {
                        onEnter: function (a) {
                            var key = arrData(a[1]), iv = arrData(a[2]);
                            console.log("\n=== KEY " + (key ? hex(key.ptr, key.len) : "(null)"));
                            console.log("=== IV  " + (iv ? hex(iv.ptr, iv.len) : "(null)"));
                        }
                    });
                    hooked++;
                }
            }

            var m2 = clsMethod(k, Memory.allocUtf8String("TransformFinalBlock"), 3);
            if (!m2.isNull()) {
                var fn2 = m2.readPointer();
                if (!fn2.isNull()) {
                    Interceptor.attach(fn2, {
                        onEnter: function (a) {
                            var arr = arrData(a[1]);
                            var off = a[2].toInt32(), len = a[3].toInt32();
                            if (arr && len > 0) console.log("=== PLAIN " + hex(arr.ptr.add(off), len));
                        }
                    });
                }
            }
        }
    }
    console.log("[*] total hook: " + hooked);
});
