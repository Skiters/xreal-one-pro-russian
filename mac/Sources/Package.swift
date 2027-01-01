import Foundation

enum Limit {
    static let container = 160 << 20, file = 128 << 20, unpacked = 384 << 20, entries = 1024
}
let checksums = "pilot/checksums.sha256"

func isHex(_ s: String, _ n: Int) -> Bool {
    s.utf8.count == n && s.utf8.allSatisfy { (48...57).contains($0) || (97...102).contains($0) }
}
func cleanPath(_ name: String) throws -> String {
    let clean = name.hasSuffix("/") ? String(name.dropLast()) : name
    let parts = clean.split(separator: "/", omittingEmptySubsequences: false)
    guard !clean.isEmpty, !name.contains("\\"), !name.contains(":"), !name.unicodeScalars.contains(where: { $0.value < 32 }),
          !parts.contains(where: { $0.isEmpty || $0 == "." || $0 == ".." }) else {
        throw Failure(tr("Недопустимый путь: ") + name)
    }
    return clean
}
func pilotPath(_ name: String) throws -> String {
    let clean = try cleanPath(name)
    guard clean == "pilot" || clean.hasPrefix("pilot/") else { throw Failure(tr("Недопустимый путь внутри BIN: ") + name) }
    return clean
}
/// "<sha256>  ./name" lines of Pilot's own manifest.
func manifestFiles(_ bytes: [UInt8]) throws -> [String: String] {
    guard let text = String(bytes: bytes, encoding: .ascii) else { throw Failure(tr("Неверный список файлов.")) }
    var out = [String: String]()
    for line in text.split(whereSeparator: \.isNewline) {
        let parts = line.split(maxSplits: 1, whereSeparator: { $0 == " " || $0 == "\t" })
        guard parts.count == 2 else { throw Failure(tr("Неверная строка checksums.sha256.")) }
        var name = parts[1].drop { $0 == " " || $0 == "\t" }
        if name.hasPrefix("./") { name = name.dropFirst(2) }
        let full = try pilotPath("pilot/" + name), digest = String(parts[0])
        guard isHex(digest, 64), out[full] == nil else { throw Failure(tr("Неверная строка checksums.sha256.")) }
        out[full] = digest
    }
    return out
}

/// Pilot container: 64-byte header, then a ZIP xor-ed with one byte.
struct Container {
    let sha: String
    let files: [String: String]     // every file with its hash, manifest included
    let build: Object?
    let target: Object?

    static let table: [UInt32] = (0..<256).map { i in
        (0..<8).reduce(UInt32(i) << 24) { v, _ in v << 1 ^ (v & 0x80000000 != 0 ? 0xf4acfb13 : 0) }
    }
    static func crc(_ data: [UInt8]) -> UInt32 {
        data.withUnsafeBufferPointer { d in table.withUnsafeBufferPointer { t in
            var v: UInt32 = 0
            for i in 8..<d.count { v = v << 8 ^ t[Int((v >> 24 ^ UInt32(d[i])) & 255)] }
            return v
        } }
    }
    static func checkHeader(_ data: [UInt8], _ version: String) throws {
        guard data.count > 64, data.count <= Limit.container, data.u32(4) == data.count - 8, data.u32(8) == 0x1500,
              data.u32(12) == 4, Array(data[16..<36]) == Array(version.utf8) else { throw Failure(tr("Неверный заголовок прошивки.")) }
    }
    static func unpack(_ data: [UInt8], _ key: UInt8) throws -> Archive {
        let archive = try Archive(data[64...].map { $0 ^ key })
        let items = archive.entries
        guard items.count <= Limit.entries, items.reduce(0, { $0 + $1.size }) <= Limit.unpacked else { throw Failure(tr("Слишком большой архив внутри BIN.")) }
        var files = Set<String>(), all = Set<String>()
        for e in items {
            let name = try pilotPath(e.name), kind = e.mode & 0o170000
            guard all.insert(name).inserted else { throw Failure(tr("Повторяющийся путь внутри BIN.")) }
            guard kind == 0 || kind == (e.isDirectory ? 0o040000 : 0o100000), e.flags & 1 == 0 else {
                throw Failure(tr("Ссылки, специальные и зашифрованные файлы в BIN запрещены."))
            }
            guard e.method == 0 || e.method == 8 else { throw Failure(tr("Неподдерживаемый метод сжатия BIN.")) }
            guard e.size <= Limit.file, !e.isDirectory || e.size == 0 else { throw Failure(tr("Превышен допустимый размер файла внутри BIN.")) }
            if !e.isDirectory { files.insert(name) }
        }
        for name in all {
            var parts = name.split(separator: "/").dropLast()
            while !parts.isEmpty {
                if files.contains(parts.joined(separator: "/")) { throw Failure(tr("Файл используется как каталог внутри BIN.")) }
                parts = parts.dropLast()
            }
        }
        return archive
    }
    init(_ data: [UInt8], version: String, key: UInt8) throws {
        try Container.checkHeader(data, version)
        guard Int(Container.crc(data)) == data.u32(0) else { throw Failure(tr("Неверная контрольная сумма контейнера BIN.")) }
        let archive = try Container.unpack(data, key)
        let list = try archive.read(checksums)
        var expected = try manifestFiles(list)
        let names = Set(archive.files.map(\.name))
        guard Set(expected.keys) == names.subtracting([checksums]) else { throw Failure(tr("Не все файлы BIN перечислены в checksums.sha256.")) }
        let configs = Set(["", "_gf", "_gina", "_hebe"].map { "pilot/conf/pilot_default_config\($0).json" })
        for (name, digest) in expected {
            let bytes = try archive.read(name)
            guard sha256(bytes) == digest else { throw Failure(tr("Внутренняя контрольная сумма BIN не совпадает: ") + name) }
            if name == "pilot/bin/pilot" || (name.hasPrefix("pilot/bin/") && name.hasSuffix(".so")) { try Container.checkELF(bytes, name) }
            if configs.contains(name) { try Container.checkConfig(bytes, name) }
        }
        func json(_ name: String) throws -> Object? {
            guard names.contains(name) else { return nil }
            guard let value = try JSONSerialization.jsonObject(with: Data(archive.read(name))) as? Object else { throw Failure(tr("Неверный файл ") + name) }
            return value
        }
        build = try json("pilot/xreal-build.json"); target = try json("pilot/xreal-target.json")
        expected[checksums] = sha256(list)
        files = expected; sha = sha256(data)
    }
    /// Target and segment bounds. Not a judgement about the code itself.
    static func checkELF(_ d: [UInt8], _ name: String) throws {
        guard d.count >= 64, Array(d[0..<7]) == [0x7f, 0x45, 0x4c, 0x46, 2, 1, 1], [2, 3].contains(d.u16(16)), d.u16(18) == 183 else {
            throw Failure(tr("Требуется Linux AArch64 ELF64: ") + name)
        }
        let offset = d.u64(32), size = d.u16(54), count = d.u16(56), total = UInt64(d.count)
        guard size == 56, count > 0, offset >= 64, offset <= total, UInt64(size * count) <= total - offset else { throw Failure(tr("Повреждены заголовки ELF: ") + name) }
        var loads = 0
        for i in 0..<count {
            let at = Int(offset) + i * size, kind = d.u32(at), start = d.u64(at+8), file = d.u64(at+32), memory = d.u64(at+40)
            guard start <= total, file <= total - start, kind != 1 || file <= memory else { throw Failure(tr("Сегмент ELF выходит за границы файла: ") + name) }
            if kind == 1 { loads += 1 }
        }
        guard loads > 0 else { throw Failure(tr("Нет загружаемых сегментов ELF: ") + name) }
    }
    static func checkConfig(_ d: [UInt8], _ name: String) throws {
        var out = [UInt8](), i = 0, quoted = false
        while i < d.count {                     // drop // comments outside strings
            if quoted {
                if d[i] == 0x5c, i + 1 < d.count { out.append(d[i]); i += 1 } else if d[i] == 0x22 { quoted = false }
            } else if d[i] == 0x22 { quoted = true
            } else if d[i] == 0x2f, i + 1 < d.count, d[i+1] == 0x2f {
                while i < d.count, d[i] != 10 { i += 1 }
                continue
            }
            out.append(d[i]); i += 1
        }
        guard let config = try JSONSerialization.jsonObject(with: Data(out)) as? Object,
              config["display"] == nil ? !name.hasSuffix("/pilot_default_config.json") : config["display"] is Object else {
            throw Failure(tr("Нет секции display в конфигурации: ") + name)
        }
    }
}

/// json.dumps(value, ensure_ascii=False, sort_keys=True, indent=2): the build
/// id of the 0.7 packages is a hash of exactly this text.
func pythonJSON(_ value: Any, _ indent: Int = 0) -> String {
    let pad = String(repeating: " ", count: indent + 2), end = "\n" + String(repeating: " ", count: indent)
    switch value {
    case let d as Object:
        if d.isEmpty { return "{}" }
        let keys = d.keys.sorted { $0.unicodeScalars.lexicographicallyPrecedes($1.unicodeScalars) }
        return "{\n" + keys.map { pad + quote($0) + ": " + pythonJSON(d[$0]!, indent + 2) }.joined(separator: ",\n") + end + "}"
    case let a as [Any]:
        return a.isEmpty ? "[]" : "[\n" + a.map { pad + pythonJSON($0, indent + 2) }.joined(separator: ",\n") + end + "]"
    case let n as NSNumber:
        if CFGetTypeID(n) == CFBooleanGetTypeID() { return n.boolValue ? "true" : "false" }
        return CFNumberIsFloatType(n) ? "\(n.doubleValue)" : n.stringValue
    case let s as String: return quote(s)
    default: return "null"
    }
}
private func quote(_ s: String) -> String {
    var out = "\""
    for c in s.unicodeScalars {
        switch c {
        case "\"": out += "\\\""
        case "\\": out += "\\\\"
        case "\n": out += "\\n"
        case "\r": out += "\\r"
        case "\t": out += "\\t"
        case "\u{8}": out += "\\b"
        case "\u{c}": out += "\\f"
        default: if c.value < 32 { out += String(format: "\\u%04x", c.value) } else { out.unicodeScalars.append(c) }
        }
    }
    return out + "\""
}
