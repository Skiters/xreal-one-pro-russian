import Foundation

// Simulated glasses behind the same Link: real BIN files, real frames, no USB.
final class Fake: Bus {
    var pid = 0x436, sku = "X1112010", soc = "15.1.03.714_20261119", dsp = "15.A.01.103_20260710", pilot = "2.1.0.20261111160643"
    var serial: String?, unique: [UInt8] = Array("UNIT-0001".utf8), files = [String: [UInt8]](), generation = 1, connected = true
    var writes = 0, incoming = [UInt8](), finished = 0, comeBackAfter = 0, polls = 0
    var breakRead = 0, corrupt: String?, swapAfterWrite = false, failChunk = -1, utf16 = false, secondPair = false, again = true, reads = 0
    func list() -> [Glasses] {
        if comeBackAfter > 0 { comeBackAfter -= 1; return [] }
        guard connected else { return [] }
        let g = Glasses(id: String(generation), pid: pid, name: "XREAL", serial: serial)
        return secondPair ? [g, Glasses(id: "other", pid: pid, name: "XREAL", serial: serial)] : [g]
    }
    func open(_ g: Glasses, writing: Bool) throws -> Link {
        guard g.id == String(generation) else { throw LinkError("gone") }
        return FakeLink(self, g, writing)
    }
}
final class FakeLink: Link {
    let f: Fake, born: Int
    var out = [UInt8](), at = 0
    init(_ f: Fake, _ g: Glasses, _ w: Bool) { self.f = f; born = f.generation; super.init(g, writing: w) }
    override func exchange(_ command: Int, _ payload: [UInt8], _ timeout: Double) throws -> Reply {
        guard born == f.generation else { throw LinkError("restarted") }
        // through the real encoder, as the glasses would see it
        let frame = Frame.encode(command, payload), n = frame.u16(5) - 17
        let got = Array(frame[22..<22+n])
        precondition(got == payload && frame.u16(15) == command)
        let (status, answer) = try reply(command, got)
        var r = [UInt8](repeating: 0, count: 23) + answer
        r[0] = 0xfd; r[5] = UInt8((18 + answer.count) & 255); r[6] = UInt8((18 + answer.count) >> 8)
        r[15] = UInt8(command & 255); r[16] = UInt8(command >> 8); r[22] = UInt8(status)
        let sum = r[5...].withUnsafeBytes { crc($0) }
        for i in 0..<4 { r[1+i] = UInt8(sum >> (8*i) & 255) }
        return try Frame.decode((born % 2 == 0 ? [0] : []) + r + [0, 0, 0], command)!
    }
    func reply(_ c: Int, _ p: [UInt8]) throws -> (Int, [UInt8]) {
        func s(_ t: String) -> (Int, [UInt8]) { (0, Array(t.utf8) + [0, 0]) }
        switch c {
        case 21: return (0, f.unique + [0])
        case 24: return s(f.dsp)
        case 38: return s(f.soc)
        case 204: return f.utf16 ? (0, f.sku.utf16.flatMap { [UInt8($0 & 255), UInt8($0 >> 8)] } + [0, 0]) : s(f.sku)
        case 4627: precondition(p == [2]); return s(f.pilot)
        case 207:
            let path = String(decoding: p, as: UTF8.self)
            if f.finished > 0 { f.reads += 1 }
            guard var d = f.files[path] else { return (1, []) }
            if path == f.corrupt { d[d.count/2] ^= 1 }
            out = zip(path.split(separator: "/").last.map(String.init)!, d); at = 0
            let n = UInt32(out.count)
            return (0, [0, 0, 0, 0] + (0..<4).map { UInt8(n >> (8*$0) & 255) })
        case 208:
            if f.breakRead > 0 { f.breakRead -= 1; throw LinkError("cable") }
            let end = min(at + 490, out.count), part = Array(out[at..<end]); at = end
            return (end == out.count ? 0 : 250, part)
        case 209: out = []; return (0, [])
        case 4628: f.writes += 1; f.incoming = p; return (0, [])
        case 4629: f.writes += 1; if f.writes == f.failChunk { return (7, []) }; f.incoming += p; return (0, [])
        case 4630:
            f.writes += 1; f.finished += 1
            f.load(f.incoming); f.comeBackAfter = 3
            if f.swapAfterWrite { f.unique = Array("UNIT-9999".utf8) }
            DispatchQueue.main.async {}; f.restart = true
            return (0, [])
        default: preconditionFailure("command \(c)")
        }
    }
    override func close() { 
        if f.restart { f.restart = false; f.generation += 1 }
        // Real glasses drop off USB once more shortly after coming back.
        else if f.finished > 0 && f.again { f.again = false; f.generation += 1; f.comeBackAfter = 4 }
    }
}
private var restarts = [ObjectIdentifier: Bool]()
extension Fake {
    var restart: Bool { get { restarts[ObjectIdentifier(self)] ?? false } set { restarts[ObjectIdentifier(self)] = newValue } }
    /// What the glasses would hold after installing this container.
    func load(_ data: [UInt8]) {
        files = [:]
        for key in [UInt8(0x66), 0x69] {
            guard let a = try? Archive(data[64...].map({ $0 ^ key })) else { continue }
            for e in a.files { files["/usrdata/" + e.name] = try! a.read(e) }
        }
        pilot = String(decoding: data[16..<36], as: UTF8.self)
        if files.isEmpty { files = factory }        // the factory file has its own coding
    }
}
func zip(_ name: String, _ d: [UInt8]) -> [UInt8] {
    func le(_ v: Int, _ n: Int) -> [UInt8] { (0..<n).map { UInt8(v >> (8*$0) & 255) } }
    let sum = Int(d.withUnsafeBytes { crc($0) }), n = Array(name.utf8)
    // Same layout as a real export: sizes after the data, ZIP64 end records.
    let extra = le(1, 2) + le(0, 2)
    let local = le(0x04034b50, 4) + le(20, 2) + le(0x0808, 2) + le(0, 2) + le(0, 4) + le(0, 12) + le(n.count, 2) + le(4, 2) + n + extra
    let after = le(0x08074b50, 4) + le(sum, 4) + le(d.count, 8) + le(d.count, 8)
    let central = le(0x02014b50, 4) + le(0, 2) + le(20, 2) + le(0x0808, 2) + le(0, 2) + le(0, 4) + le(sum, 4) + le(d.count, 4) + le(d.count, 4)
        + le(n.count, 2) + le(4, 2) + le(0, 2) + le(0, 2) + le(0, 2) + le(0x81ff0000, 4) + le(0, 4) + n + extra
    let start = local.count + d.count + after.count, end = start + central.count
    let big = le(0x06064b50, 4) + le(44, 8) + le(798, 2) + le(45, 2) + le(0, 8) + le(1, 8) + le(1, 8) + le(central.count, 8) + le(start, 8)
    let small = le(0x07064b50, 4) + le(0, 4) + le(end, 8) + le(1, 4) + le(0x06054b50, 4) + le(0, 4) + le(1, 2) + le(1, 2) + le(central.count, 4) + le(start, 4) + le(0, 2)
    return local + d + after + central + big + small
}

let args = CommandLine.arguments
if args[1] == "describe" {          // one JSON line per file, compared with the Python engine
    for path in args.dropFirst(2) {
        var o: Object = ["path": path]
        do { let p = try Package(path: path); o["firmware"] = p.key; o["sha256"] = p.sha; o["pilot"] = p.pilot; o["files"] = p.files } catch { o["error"] = error.localizedDescription }
        print(String(decoding: try JSONSerialization.data(withJSONObject: o, options: [.sortedKeys]), as: UTF8.self))
    }
    exit(0)
}
if args[1] == "frames" {
    for (c, n) in [(38, 0), (4627, 1), (207, 33), (4628, 64), (4629, 490), (4630, 0)] {
        print(Frame.encode(c, (0..<n).map { UInt8($0 * 7 & 255) }).map { String(format: "%02x", $0) }.joined())
    }
    exit(0)
}
if args[1] == "unzip" {             // real USB exports
    for path in args.dropFirst(2) {
        let a = try Archive([UInt8](try Data(contentsOf: URL(fileURLWithPath: path))))
        for e in a.files { print(sha256(try a.read(e)), e.name) }
    }
    exit(0)
}
let c = Catalog.shared, O = args[1] + "/", W = args[2] + "/"
let pro9 = O + "Pilot-714-Liquid-Glass-099.9/OnePro-2.1-Liquid-Glass-099.9.bin", pro8 = O + "Pilot-714-Liquid-Glass-099.8/OnePro-2.1-Liquid-Glass-099.8.bin"
let pro98 = O + "Pilot-714-Liquid-Glass-098/OnePro-2.1-Liquid-Glass-098.bin", stockBin = O + "Original/pilot_2.1.0.20261111160643.bin"
let multi9 = W + "lg999m/XREAL-One-1S-Liquid-Glass-0.9.9.9.bin", multi8 = W + "lg998m/XREAL-One-1S-Liquid-Glass-0.9.9.8-UNTESTED.bin"
/// Factory files: unchanged ones come out of any build, changed ones from the extracted original.
let factory: [String: [UInt8]] = {
    var out = [String: [UInt8]]()
    for name in c.stockFiles.keys {
        let d = name == checksums ? try? Data(contentsOf: URL(fileURLWithPath: W + "lg999/src/installer/onepro21.sha256"))
                                  : try? Data(contentsOf: URL(fileURLWithPath: W + "device/" + name))
        precondition(d.map { sha256([UInt8]($0)) } == c.stockFiles[name], "factory file " + name)
        out["/usrdata/" + name] = [UInt8](d!)
    }
    return out
}()
var failures = 0, checks = 0
func expect(_ ok: Bool, _ what: String) { checks += 1; if !ok { failures += 1; print("FAIL", what) } else { print("ok  ", what) } }
func go(_ f: Fake, _ op: String, _ path: String = "", events: ((Object) -> Void)? = nil) -> (Object?, String) {
    let u = Updater(f, emit: { events?($0) }); u.sleep = { _ in }
    do {
        let sha = path.isEmpty ? "" : sha256([UInt8](try Data(contentsOf: URL(fileURLWithPath: path))))
        return (try u.perform(["op": op, "id": f.list().first?.id ?? "", "path": path, "sha256": sha]), "")
    } catch { return (nil, error.localizedDescription) }
}
func glasses(_ model: String = "pro", _ bin: String? = nil) -> Fake {
    let f = Fake()
    switch model {
    case "one": f.pid = 0x438; f.sku = "X1111010"; f.dsp = "15.A.00.069_20241211"
    case "1s": f.pid = 0x43e; f.sku = "X1113010"
    case "proL": f.sku = "X1112011"
    default: break
    }
    if let b = bin { f.load([UInt8](try! Data(contentsOf: URL(fileURLWithPath: b)))) } else { f.files = factory }
    return f
}
func holds(_ f: Fake, _ path: String) -> Bool {
    let want = try! Package(path: path).files
    return want.allSatisfy { f.files["/usrdata/" + $0.key].map { sha256($0) } == $0.value }
}
// the whole write, byte for byte
for (model, from, to) in [("pro", nil, pro9), ("pro", pro8, pro9), ("pro", pro98, pro9), ("pro", pro9, pro98), ("pro", pro9, stockBin),
                          ("one", nil, multi9), ("one", multi8, multi9), ("one", multi9, stockBin), ("1s", nil, multi9), ("1s", multi9, stockBin),
                          ("proL", multi8, multi9), ("proL", multi9, stockBin)] as [(String, String?, String)] {
    let f = glasses(model, from), (r, e) = go(f, "update", to)
    let sent = f.incoming == [UInt8](try! Data(contentsOf: URL(fileURLWithPath: to)))
    expect(r != nil && sent && f.finished == 1 && holds(f, to), "\(model): \(from.map { ($0 as NSString).lastPathComponent } ?? "factory") -> \((to as NSString).lastPathComponent) \(e)")
    expect(f.reads > 0 && f.reads <= 12, "  files read back after writing: \(f.reads)")
    let (v, e2) = go(f, "verify", to); expect(v != nil, "  verify after " + e2)
    let (i, e3) = go(f, "verify-installed"); expect(i?["ok"] as? Bool == true && i?["matched"] as? Int == 69, "  installed: \(i?["status"] ?? e3)")
}
// refusals: nothing may be written
func refuse(_ f: Fake, _ path: String, _ what: String) { let (r, e) = go(f, "update", path); expect(r == nil && f.writes == 0, "refused, \(what): \(e)") }
for m in ["one", "1s", "proL"] { refuse(glasses(m), pro9, "\(m) with the One Pro file") }
refuse(glasses(), multi9, "One Pro X1112010 with the One file")
refuse(glasses("pro", pro9), pro9, "already installed")
refuse(glasses("pro", pro9), pro8, "downgrade 0.9.9.9 -> 0.9.9.8")
refuse(glasses("one", multi9), multi8, "One downgrade")
for (k, v) in [("soc", "15.1.03.603_20260914"), ("dsp", "other"), ("pilot", "2.2.0.20270101000000"), ("sku", "X1112012")] {
    for file in [pro9, stockBin] {
        let f = glasses()
        switch k { case "soc": f.soc = v; case "dsp": f.dsp = v; case "pilot": f.pilot = v; default: f.sku = v }
        refuse(f, file, "foreign \(k)")
    }
}
var odd = glasses(); odd.files["/usrdata/" + checksums]! += [10]; refuse(odd, pro9, "unknown installed build")
let bad = NSTemporaryDirectory() + "bad.bin"
for (at, what) in [(40_000_000, "a flipped byte"), (20, "a changed version")] {
    var d = [UInt8](try Data(contentsOf: URL(fileURLWithPath: pro9))); d[at] ^= 1
    try Data(d).write(to: URL(fileURLWithPath: bad)); refuse(glasses(), bad, what)
}
// trouble on the way
var f = glasses(); f.failChunk = 500
var (r, e) = go(f, "update", pro9); expect(r == nil && f.finished == 0 && f.writes == 500 && e.contains("XR-UPDATE-TRANSFER"), "a rejected chunk stops at once, no retry: " + e)
f = glasses(); f.swapAfterWrite = true
(r, e) = go(f, "update", pro9); expect(r == nil && f.finished == 1, "other glasses after restart: " + e)
f = glasses("pro", pro9); f.breakRead = 2
(r, e) = go(f, "verify", pro9); expect(r != nil && f.writes == 0, "two broken reads are repeated " + e)
f.breakRead = 3; (r, e) = go(f, "verify", pro9); expect(r == nil && f.writes == 0, "three are not: " + e)
f = glasses("pro", pro9); f.corrupt = "/usrdata/pilot/bin/libnr_osd.so"
(r, e) = go(f, "verify", pro9); expect(r == nil, "a changed file is found: " + e)
(r, e) = go(f, "verify-installed"); expect(r?["ok"] as? Bool == false && r?["matched"] as? Int == 68, "and listed: \(r?["status"] ?? e)")
f = glasses(); f.corrupt = "/usrdata/pilot/bin/libnr_osd.so"
(r, e) = go(f, "update", pro9); expect(r == nil && f.finished == 1, "a damaged file of ours is found right after writing: " + e)
f = glasses(); f.utf16 = true; (r, e) = go(f, "identity"); expect(r?["group"] as? String == "pro", "UTF-16 SKU")
f = glasses("one"); f.serial = "S1"; (r, e) = go(f, "update", multi9); expect(r != nil, "One with a USB serial " + e)
do { let u = Updater(f, emit: { _ in }); _ = u; let l = try f.open(f.list()[0], writing: false); _ = try l.query(.begin, []); expect(false, "read link writes") } catch { expect(true, "a read link refuses write commands") }
(r, e) = go(glasses("1s"), "diag", multi9); expect(r?["ok"] as? Bool == true, "diagnostic on 1S")
(r, e) = go(glasses("1s"), "diag", pro9); expect(r?["ok"] as? Bool == false, "diagnostic, wrong file")
let folder = NSTemporaryDirectory() + "xr-dump-\(getpid())"; try FileManager.default.createDirectory(atPath: folder, withIntermediateDirectories: true)
let d = try Updater(glasses("pro", pro9), emit: { _ in }).perform(["op": "dump", "id": "1", "folder": folder])
expect(d["state"] as? String == "finished", "dump: \(d["detail"] ?? "")")
let n = (FileManager.default.enumerator(atPath: d["folder"] as! String)?.allObjects as? [String] ?? []).filter { $0.hasPrefix("files/") && $0.contains(".") }.count
expect(n >= 60, "dump holds \(n) files"); try FileManager.default.removeItem(atPath: folder)
print(failures == 0 ? "PASS \(checks) checks" : "FAILED \(failures) of \(checks)"); exit(failures == 0 ? 0 : 1)
