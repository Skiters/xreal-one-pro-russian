import Foundation

/// Every known release: its exact files, and from which installed manifests it may be written.
struct Catalog: Decodable {
    struct Model: Decodable { let pid: Int, sku: String?, dsp, name, group: String }
    struct Stock: Decodable { let key, file, sha256, manifest: String, size: Int, files: [String: String] }
    struct Row: Decodable { let key, title, version, file, sha256, manifest: String, models, bases: [String], changes: [String: String] }
    struct Resources: Decodable { let sha256, manifest: String, size: Int, compare: [String] }
    struct Lab: Decodable { let pilot, manifest, build, sku, dsp: String }
    struct Old: Decodable { let key, pilot, title: String, xor: UInt8, files: [String] }
    struct Installed: Decodable { let title, manifest, soc: String, files: [String: String] }
    struct Legacy: Decodable {
        let soc, dl: String, pilots, skus: [String], packages: [Old], installed: [Installed], abi: [String: String], lab: Lab
    }
    let pilot, soc: String
    let models: [Model], stock: Stock, packages: [Row], resources: Resources, legacy: Legacy, dump: [String]

    static let shared: Catalog = {
        do {
            let here = Bundle.main.url(forResource: "catalog", withExtension: "json") ??
                URL(fileURLWithPath: ProcessInfo.processInfo.environment["XREAL_CATALOG"] ?? "/nonexistent")
            return try JSONDecoder().decode(Catalog.self, from: Data(contentsOf: here))
        } catch { fatalError("catalog.json: \(error)") }
    }()
    func files(_ row: Row) -> [String: String] {
        stock.files.merging(row.changes) { $1 }.merging([checksums: row.manifest]) { $1 }
    }
    var stockFiles: [String: String] { stock.files.merging([checksums: stock.manifest]) { $1 } }
    /// Exact match of product, system, DSP and Pilot, or nothing.
    func model(pid: Int, _ f: [String: String]) -> Model? {
        guard f["soc"] == soc, f["pilot"] == pilot else { return nil }
        return models.first { $0.pid == pid && ($0.sku == nil || $0.sku == f["sku"]) && $0.dsp == f["dsp"] }
    }
    func installed(pilot p: String, soc s: String, manifest: String) -> (String, [String: String])? {
        if p == pilot {
            if manifest == stock.manifest { return (tr("Заводской Pilot 2.1"), stockFiles) }
            return packages.first { $0.manifest == manifest }.map { ("Pilot 2.1 " + $0.title, files($0)) }
        }
        return legacy.installed.first { p == legacy.pilots[1] && $0.manifest == manifest && $0.soc == s }
            .map { ($0.title, $0.files.merging([checksums: manifest]) { $1 }) }
    }
}

/// A file chosen by the user after all checks.
struct Package {
    enum Kind { case stock, row(Catalog.Row), old(Catalog.Old), resources }
    let kind: Kind
    let data: [UInt8]
    let files: [String: String]
    let sha: String
    var build: Object?

    var key: String {
        switch kind {
        case .stock: return Catalog.shared.stock.key
        case .row(let r): return r.key
        case .old(let o): return o.key
        case .resources: return "one-pro-21-resources"
        }
    }
    var title: String {
        switch kind {
        case .stock: return "Оригинал XREAL"
        case .row(let r): return r.title
        case .old(let o): return o.title
        case .resources: return "Ресурсы RU"
        }
    }
    var pilot: String { if case .old(let o) = kind { return o.pilot } else { return Catalog.shared.pilot } }
    var installable: Bool { if case .resources = kind { return false } else { return true } }

    init(path: String) throws {
        let c = Catalog.shared, url = URL(fileURLWithPath: path)
        let size = (try url.resolvingSymlinksInPath().resourceValues(forKeys: [.fileSizeKey, .isRegularFileKey]))
        guard size.isRegularFile == true, let n = size.fileSize, n > 64, n <= Limit.container else { throw Failure(tr("Неверный размер файла.")) }
        data = [UInt8](try Data(contentsOf: url))
        let digest = sha256(data)
        sha = digest
        if data.starts(with: [0x50, 0x4b, 3, 4]) {
            guard sha == c.resources.sha256, let ru = c.packages.first(where: { $0.manifest == c.resources.manifest }) else {
                throw Failure(tr("ZIP содержит ресурсы. Для записи требуется установочный BIN."))
            }
            kind = .resources; files = c.files(ru)
            return
        }
        let version = String(bytes: data[16..<36], encoding: .ascii) ?? ""
        if version == c.pilot {
            if sha == c.stock.sha256 {
                try Container.checkHeader(data, c.pilot)
                kind = .stock; files = c.stockFiles
                return
            }
            let box = try Container(data, version: c.pilot, key: 0x66)
            // RU was built locally more than once: it is known by its files.
            guard box.target == nil, box.build == nil,
                  let row = c.packages.first(where: { $0.sha256 == digest || ($0.sha256.isEmpty && $0.manifest == box.files[checksums]) }),
                  box.files == c.files(row) else {
                throw Failure(tr("Этот BIN Pilot 2.1 не входит в список проверенных сборок. Запись запрещена."))
            }
            kind = .row(row); files = box.files
            return
        }
        guard let xor = c.legacy.packages.first(where: { $0.pilot == version })?.xor else { throw Failure(tr("Неподдерживаемая версия Pilot в BIN.")) }
        let box = try Container(data, version: version, key: xor)
        var want = version == c.legacy.pilots[0] ? "standard" : "experimental"
        if let t = box.target {
            func same(_ model: String, _ pid: Int, _ experimental: Bool) -> Bool {
                NSDictionary(dictionary: t).isEqual(to: ["schema": 1, "model": model, "usb_pid": pid, "soc": c.legacy.soc, "experimental": experimental])
            }
            if want == "experimental", same("one", 0x438, true) { want = "one-experimental" }
            else if want == "standard", same("1s", 0x43e, false) { want = "1s-standard" }
            else { throw Failure(tr("BIN предназначен для другой модели очков.")) }
        }
        let old = c.legacy.packages.first { $0.key == want }!
        guard Set(old.files).isSubset(of: box.files.keys) else { throw Failure(tr("Нет обязательных файлов прошивки.")) }
        if let b = box.build {
            if b["stage"] as? String == "offline-integration" { throw Failure(tr("Это стендовая сборка Pilot 2.0. Запись запрещена.")) }
            try Package.checkBuild(b, old)
        }
        kind = .old(old); files = box.files; build = box.build
    }
    static let memory = [0x33000000, 0x40000000]
    private static func checkBuild(_ b: Object, _ old: Catalog.Old) throws {
        let c = Catalog.shared.legacy, one = old.key == "one-experimental"
        guard b["schema"] as? Int == 2, b["profile"] as? String == (one ? "one-603" : "one-pro-603"), b["pilot"] as? String == old.pilot,
              b["soc"] as? String == c.soc, old.pilot != c.pilots[0], let id = b["build_id"] as? String, isHex(id, 64),
              b["abi_libraries"] as? [String: String] == c.abi, b["mmz"] as? [Int] == memory else {
            throw Failure(tr("Неподдерживаемый профиль или ABI в manifest BIN."))
        }
        var rest = b; rest["build_id"] = nil
        guard sha256(Array((pythonJSON(rest) + "\n").utf8)) == id else { throw Failure(tr("Build ID не совпадает с manifest BIN.")) }
        if let x = b["comparison"] as? Object, !x.isEmpty, one || x["libdl_sha256"] as? String != c.dl {
            throw Failure(tr("Неподдерживаемая библиотека сравнения Real3D."))
        }
    }
}
