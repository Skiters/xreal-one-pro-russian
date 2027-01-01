import CryptoKit
import Foundation

/// All operations of the window. Runs on one background thread, one operation at a time.
final class Updater {
    let bus: Bus
    let emit: (Object) -> Void
    var stopped: () -> Bool = { false }
    var sleep: (Double) -> Void = { Thread.sleep(forTimeInterval: $0) }
    private let c = Catalog.shared
    private var stage = "", percent = 0.0
    static let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "dev"

    init(_ bus: Bus, emit: @escaping (Object) -> Void) { self.bus = bus; self.emit = emit }
    private func say(_ text: String, _ value: Double? = nil) {
        stage = text
        var e: Object = ["status": text]
        if let v = value { percent = v; e["percent"] = v }
        emit(e)
    }
    private func with<T>(_ g: Glasses, writing: Bool = false, _ body: (Link) throws -> T) throws -> T {
        let link = try bus.open(g, writing: writing)
        defer { link.close() }
        return try body(link)
    }

    // MARK: requests
    func perform(_ r: Object) throws -> Object {
        let op = r["op"] as? String ?? "", path = r["path"] as? String ?? ""
        switch op {
        case "ota": return try download(r["folder"] as? String ?? "")
        case "bin": return describe(try Package(path: path))
        case "list": return ["devices": bus.list().map { ["id": $0.id, "pid": $0.pid, "name": $0.name] as Object }]
        default: break
        }
        var selected: Glasses?
        if let id = r["id"] as? String, !id.isEmpty {
            guard let g = bus.list().first(where: { $0.id == id }) else { throw Failure(tr("Очки отключены или заменены. Обновите список.")) }
            selected = g
        }
        if op == "diag" { return diagnose(selected, path) }
        guard let g = selected else { throw Failure(tr("Выберите устройство.")) }
        switch op {
        case "identity": return try identity(g)
        case "verify-installed": return try verifyInstalled(g)
        case "dump": return try dump(g, r["folder"] as? String ?? "")
        case "verify", "update":
            return try awake { try reported(g, path, r["sha256"] as? String ?? "", update: op == "update") }
        default: throw Failure(tr("Неизвестная операция."))
        }
    }
    func describe(_ p: Package) -> Object {
        ["firmware": p.key, "title": p.title, "pilot": p.pilot, "sha256": p.sha, "installable": p.installable, "files": p.files.count]
    }
    private func awake<T>(_ body: () throws -> T) rethrows -> T {
        let token = ProcessInfo.processInfo.beginActivity(options: [.userInitiated, .idleSystemSleepDisabled, .suddenTerminationDisabled, .automaticTerminationDisabled],
                                                          reason: tr("XREAL: запись и проверка"))
        defer { ProcessInfo.processInfo.endActivity(token) }
        return try body()
    }

    // MARK: who is connected
    func fields(_ l: Link) throws -> [String: String] {
        var f = ["soc": try l.text(.soc), "pilot": try l.text(.pilot, [2]), "sku": Link.sku(try l.checked(.sku))]
        if f["pilot"] == c.pilot || f["soc"] == c.soc { f["dsp"] = try l.text(.dsp) }
        return f
    }
    /// Our own test build of Pilot 2.0 on system 714: only the way back is offered.
    private func isLab(_ l: Link, _ f: [String: String]) -> Bool {
        let lab = c.legacy.lab
        return l.glasses.pid == 0x436 && f == ["sku": lab.sku, "soc": c.soc, "dsp": lab.dsp, "pilot": lab.pilot]
    }
    private func checkLab(_ l: Link) throws {
        for (name, want) in [(checksums, c.legacy.lab.manifest), ("pilot/xreal-build.json", c.legacy.lab.build)] {
            guard sha256(try l.file("/usrdata/" + name, limit: 128 << 10)) == want else { throw Failure(tr("На очках неизвестная сборка Pilot 2.0. Восстановление не начато.")) }
        }
    }
    /// Refuses unless this package belongs on exactly these glasses.
    @discardableResult
    func accept(_ l: Link, _ kind: Package.Kind, returning: Bool = false) throws -> [String: String] {
        let f = try fields(l), pid = l.glasses.pid
        let seen = tr("Обнаружены: USB %1, SKU %2, SoC %3, Pilot %4%5. Запись не начата.", "\(String(format: "%04x", pid))", "\(f["sku"]!)", "\(f["soc"]!)", "\(f["pilot"]!)", "\(f["dsp"].map { ", DSP " + $0 } ?? "")")
        switch kind {
        case .stock, .resources:
            if returning, case .stock = kind, isLab(l, f) { try checkLab(l); return f }
            guard c.model(pid: pid, f) != nil else { throw Failure(tr("Нужны XREAL One, One Pro или 1S с системой %1 и Pilot %2. ", "\(c.soc)", "\(c.pilot)") + seen) }
        case .row(let row):
            guard let m = c.model(pid: pid, f) else { throw Failure(tr("Нужны система %1 и Pilot %2. ", "\(c.soc)", "\(c.pilot)") + seen) }
            guard row.models.contains(m.group) else { throw Failure(tr("Этот BIN собран не для %1. ", "\(m.name)") + (m.group == "pro" ? tr("Нужен OnePro-2.1-Liquid-Glass-099.9.bin. ") : tr("Нужен XREAL-One-1S-Liquid-Glass-0.9.9.9.bin. ")) + tr("Запись не начата.")) }
        case .old(let old):
            let L = c.legacy, sku = L.skus.contains(f["sku"]!)
            guard f["soc"] != c.soc, f["pilot"] != c.pilot else { throw Failure(tr("Пакет для старой системы 603 несовместим с системой 714. Запись не начата.")) }
            let current = f["soc"] == L.soc && (f["pilot"] == L.pilots[0] || (f["pilot"] == L.pilots[1] && (pid == 0x438 || (pid == 0x436 && sku))))
            let fits: Bool
            switch old.key {
            case "1s-standard": fits = pid == 0x43e
            case "one-experimental": fits = pid == 0x438
            case "standard": fits = pid == 0x438 || (pid == 0x436 && sku)
            default: fits = pid == 0x436 && sku
            }
            guard current, fits else { throw Failure(tr("Эта сборка не подходит к версии или модели очков. ") + seen) }
        }
        return f
    }
    private func identity(_ g: Glasses) throws -> Object {
        try with(g) { l in
            let f = try fields(l), L = c.legacy
            if let m = c.model(pid: g.pid, f) { return ["identity": f, "known": true, "profile": "714", "group": m.group, "model": m.name] }
            if isLab(l, f) { try checkLab(l); return ["identity": f, "known": true, "profile": "714-restore"] }
            let model = [0x438, 0x43e].contains(g.pid) || (g.pid == 0x436 && L.skus.contains(f["sku"]!))
            let known = model && f["soc"] == L.soc && (g.pid == 0x43e ? f["pilot"] == L.pilots[0] : L.pilots.contains(f["pilot"]!))
            return ["identity": f, "known": known, "profile": known ? "legacy" : ""]
        }
    }

    // MARK: reading back
    private func verify(_ l: Link, _ files: [String: String]) throws {
        for (i, name) in files.keys.sorted().enumerated() {
            say(tr("Проверка установленных файлов: %1 из %2", "\(i+1)", "\(files.count)"), 90 + Double(i) * 9 / Double(max(1, files.count - 1)))
            guard sha256(try l.file("/usrdata/" + name)) == files[name] else { throw Failure(tr("Проверка установленного файла не пройдена: ") + name) }
        }
    }
    /// Reading may be repeated on a fresh connection. Writing never is.
    /// The glasses leave USB more than once after an update, each time with a new address.
    private func verifyPatiently(_ g: Glasses, _ p: Package, _ files: [String: String], id: [UInt8]? = nil) throws {
        var id = id
        for attempt in 1...3 {
            do {
                return try with(attempt == 1 ? g : awaited(g)) { l in
                    let seen = try deviceID(l)
                    guard id == nil || id == seen else { throw Failure(tr("После перезапуска обнаружены другие очки.")) }
                    id = seen
                    guard try accept(l, p.kind)["pilot"] == p.pilot else { throw Failure(tr("На очках другая версия Pilot. Выберите соответствующую прошивку.")) }
                    try verify(l, files)
                }
            } catch let e as LinkError {
                if attempt == 3 { throw e }
                say(tr("Очки переподключаются. Проверка продолжится сама…"), 89); sleep(3)
            }
        }
    }
    private func awaited(_ g: Glasses) throws -> Glasses {
        for _ in 1..<20 { if let now = try? returned(g) { return now }; sleep(2) }
        return try returned(g)
    }
    /// After writing, only what differs from the build that was there before, and our own files.
    /// Everything else was the same before and after; the full check has its own button.
    private func toCheck(_ p: Package, before: [String: String]?) -> [String: String] {
        guard let before = before else { return p.files }
        var ours = Set<String>()
        if case .row(let row) = p.kind { ours = Set(row.changes.keys) }
        return p.files.filter { $0.key == checksums || ours.contains($0.key) || before[$0.key] != $0.value }
    }
    private func verifyInstalled(_ g: Glasses) throws -> Object {
        try with(g) { l in
            let before = try fields(l)
            guard let pilot = before["pilot"], pilot == c.pilot ? c.model(pid: g.pid, before) != nil
                    : pilot == c.legacy.pilots[1] && g.pid == 0x436 && (isLab(l, before) || (before["soc"] == c.legacy.soc && c.legacy.skus.contains(before["sku"]!))) else {
                throw Failure(tr("Для этих очков сверка не поддерживается."))
            }
            let list = try l.file("/usrdata/" + checksums, limit: 128 << 10)
            guard let (title, files) = c.installed(pilot: pilot, soc: before["soc"]!, manifest: sha256(list)) else {
                throw Failure(tr("Установленный список файлов неизвестен. Сверка остановлена без записи."))
            }
            var changed = [String]()
            for (i, name) in files.keys.sorted().enumerated() where name != checksums {
                say(tr("Сверка файлов · %1 из %2", "\(i+1)", "\(files.count)"), 98 * Double(i) / Double(files.count))
                if sha256(try l.file("/usrdata/" + name)) != files[name] { changed.append(name) }
            }
            guard try l.file("/usrdata/" + checksums, limit: 128 << 10) == list, try fields(l) == before else {
                throw Failure(tr("Состав Pilot изменился во время сверки. Результат недействителен."))
            }
            let matched = files.count - changed.count
            let text = tr("%1. Совпало %2 из %3 файлов.", "\(tr(title))", "\(matched)", "\(files.count)") + (changed.isEmpty ? "" : tr(" Отличия перечислены в отчёте."))
            var r = Report.make("verify-installed", "complete", ok: changed.isEmpty, before)
            r["usb_pid"] = String(format: "%04x", g.pid); r["firmware"] = title; r["firmware_writes"] = 0
            r["checks"] = ["total": files.count, "matched": matched, "changed": changed, "manifest_sha256": sha256(list)] as Object
            return ["status": text, "ok": changed.isEmpty, "matched": matched, "total": files.count, "firmware_writes": 0, "report": Report.text(r)]
        }
    }

    // MARK: writing
    private func deviceID(_ l: Link) throws -> [UInt8] {
        var v = try l.checked(.deviceID)
        while v.last == 0 { v.removeLast() }
        guard v.count >= 6, Set(v).count >= 2 else { throw Failure(tr("Не удалось определить идентификатор очков.")) }
        return v
    }
    private func checkBase(_ l: Link, _ row: Catalog.Row) throws {
        let now = sha256(try l.file("/usrdata/" + checksums))
        guard now != row.manifest else { throw Failure(tr("На очках уже стоит эта сборка. Выполните проверку без записи.")) }
        guard row.bases.contains(now) else {
            let have = c.installed(pilot: c.pilot, soc: c.soc, manifest: now)?.0 ?? tr("неизвестная сборка")
            throw Failure(tr("На очках сейчас: %1. Прямой переход на «%2» не предусмотрен. Сначала восстановите оригинал XREAL. Запись не начата.", "\(tr(have))", "\(tr(row.title))"))
        }
    }
    /// Old packages with their own CPU adapter: same system libraries and memory map.
    private func checkABI(_ l: Link, _ build: Object) throws {
        var libraries = c.legacy.abi
        if let x = build["comparison"] as? Object, !x.isEmpty { libraries["/lib/libdl-2.25.so"] = c.legacy.dl }
        for (i, path) in libraries.keys.sorted().enumerated() {
            say(tr("Проверка системных библиотек: %1 из %2", "\(i+1)", "\(libraries.count)"), 0)
            guard sha256(try l.file(path, limit: 8 << 20)) == libraries[path] else { throw Failure(tr("Системная библиотека отличается от проверенной: %1. Запись не начата.", "\(path)")) }
        }
        let map = String(decoding: try l.file("/proc/media-mem", limit: 1 << 20), as: UTF8.self)
        let zone = String(format: "ZONE:\\s*PHYS\\(0x0*%x,\\s*0x0*%x\\)", Package.memory[0], Package.memory[1] - 1)
        guard map.range(of: zone, options: [.regularExpression, .caseInsensitive]) != nil else { throw Failure(tr("Карта видеопамяти отличается от проверенного профиля. Запись не начата.")) }
    }
    private func transmit(_ l: Link, _ data: [UInt8]) throws {
        try l.checked(.begin, Array(data[0..<64]))
        var last = Date.distantPast
        for at in stride(from: 64, to: data.count, by: Frame.chunk) {
            let end = min(at + Frame.chunk, data.count)
            try l.checked(.chunk, Array(data[at..<end]))
            if Date().timeIntervalSince(last) >= 0.15 || end == data.count {
                say(tr("Передача прошивки. Не отключайте очки."), 1 + Double(end) / Double(data.count) * 84); last = Date()
            }
        }
        say(tr("Применение прошивки. Не отключайте очки."), 86)
        // Never repeated: the protocol has no chunk offsets.
        try l.checked(.finish, timeout: 55)
    }
    /// The same glasses after the restart: by serial, or the only one of its kind.
    private func returned(_ g: Glasses) throws -> Glasses {
        let found = bus.list().filter { $0.pid == g.pid && (g.serial == nil || $0.serial == g.serial) }
        guard found.count == 1 else { throw LinkError(tr("Нет однозначного совпадения очков после перезапуска.")) }
        return found[0]
    }
    func update(_ g: Glasses, _ p: Package) throws -> Object {
        guard p.installable else { throw Failure(tr("Этот файл доступен только для сравнения. Запись не начата.")) }
        var before = [String: String](), token = [UInt8](), old: [String: String]?
        try with(g, writing: true) { l in
            say(tr("Проверка модели и версии очков…"), 0)
            before = try accept(l, p.kind, returning: true)
            token = try deviceID(l)
            if let b = p.build { try checkABI(l, b) }
            if case .row(let row) = p.kind { try checkBase(l, row) }
            if before["pilot"] == c.pilot, let list = try? l.file("/usrdata/" + checksums, limit: 128 << 10) {
                old = c.installed(pilot: c.pilot, soc: c.soc, manifest: sha256(list))?.1
            }
            say(tr("Начинается запись. Не отключайте очки."), 1)
            try transmit(l, p.data)
        }
        say(tr("Ожидание перезапуска очков…"), 89)
        sleep(5)            // the old process may still answer right after accepting
        var after: Glasses?
        for attempt in 1...30 {
            do {
                let now = try returned(g)
                try with(now) { l in
                    guard try deviceID(l) == token else { throw Failure(tr("После перезапуска обнаружены другие очки.")) }
                    guard try accept(l, p.kind)["pilot"] == p.pilot else { throw Failure(tr("Очки ещё не запустили выбранную версию Pilot.")) }
                }
                after = now
                break
            } catch {
                if attempt == 30 {
                    throw Failure(tr("Пакет передан, но очки не вернулись для проверки. Успех установки не подтверждён. Переподключите очки и проверьте меню. Причина: ") + error.localizedDescription)
                }
                sleep(2)
            }
        }
        let files = toCheck(p, before: old)
        do { try verifyPatiently(after!, p, files, id: token) } catch {
            throw Failure(tr("Очки приняли пакет, но проверка файлов не завершена. Переподключите очки и нажмите «Проверить без записи». Повторная прошивка пока не нужна. Причина: ") + error.localizedDescription)
        }
        let done: String
        if case .stock = p.kind { done = tr("Оригинал XREAL восстановлен и проверен.") } else { done = tr("Установлено: %1. Файлы проверены.", "\(tr(p.title))") }
        say(done, 100)
        return ["before": before, "verified_files": files.count, "status": done]
    }
    private func compareResources(_ g: Glasses, _ p: Package) throws -> Object {
        try with(g) { l in
            try accept(l, p.kind)
            var n = [0, 0, 0]
            for (i, name) in c.resources.compare.enumerated() {
                say(tr("Сравнение с очками · %1 из %2", "\(i+1)", "\(c.resources.compare.count)"), Double(i * 100 / c.resources.compare.count))
                let now = sha256(try l.file("/usrdata/" + name))
                n[now == p.files[name] ? 1 : now == c.stock.files[name] ? 0 : 2] += 1
            }
            return ["status": tr("Сравнено 5 файлов. Заводских — %1, из русского архива — %2, других — %3. Записи не было.", "\(n[0])", "\(n[1])", "\(n[2])")]
        }
    }
    private func reported(_ g: Glasses, _ path: String, _ approved: String, update: Bool) throws -> Object {
        var support = Report.make(update ? "update" : "verify", "preflight", ok: false, [:])
        support["usb_pid"] = String(format: "%04x", g.pid)
        stage = ""; percent = 0
        func finish(_ error: Error?) {
            let at = percent >= 90 ? "readback" : percent >= 89 ? "restart" : percent >= 86 ? "apply" : percent >= 1 ? "transfer" : "preflight"
            Report.close(&support, error == nil ? "complete" : at, error)
            support["last_stage"] = stage; support["progress"] = percent
            Report.save(support)
            emit(["report": Report.text(support)])
        }
        do {
            say(tr("Проверка выбранного пакета…"), 0)
            let p = try Package(path: path)
            guard isHex(approved, 64), p.sha == approved else { throw Failure(tr("Файл изменился после выбора. Повторно выберите BIN.")) }
            support["firmware"] = p.key; support["package_sha256"] = p.sha
            let result: Object
            if update { result = try self.update(g, p) }
            else if case .resources = p.kind { result = try compareResources(g, p) }
            else {
                try verifyPatiently(g, p, p.files)
                result = ["status": tr("Готово. Все проверяемые файлы совпадают с прошивкой."), "firmware_writes": 0]
            }
            finish(nil)
            return result
        } catch {
            finish(error)
            throw Failure((support["code"] as? String ?? "") + ": " + error.localizedDescription)
        }
    }

    // MARK: diagnostics
    private func diagnose(_ g: Glasses?, _ path: String) -> Object {
        var at = "usb", f = [String: String](), extra: Object = [:], r: Object
        do {
            let found = bus.list()
            extra["device_count"] = found.count
            guard let g = g else {
                at = found.isEmpty ? "no-device" : "select-device"
                throw Failure(found.isEmpty ? tr("Очки не найдены по USB.") : tr("Выберите очки в списке."))
            }
            extra["usb_pid"] = String(format: "%04x", g.pid)
            at = "identity"
            f = try with(g) { try fields($0) }
            extra["checks"] = tr("USB и версии. Файл не выбран.")
            if !path.isEmpty {
                at = "bin"
                let p = try Package(path: path)
                extra["firmware"] = p.key; extra["package_sha256"] = p.sha
                at = "compatibility"
                try with(g) { l in
                    try accept(l, p.kind, returning: true)
                    if let b = p.build { at = "abi"; try checkABI(l, b) }
                }
                extra["checks"] = tr("Файл, модель и версии.")
            }
            r = Report.make("diagnostic", "complete", ok: true, f)
        } catch {
            r = Report.make("diagnostic", at, ok: false, f)
            Report.close(&r, at, error)
        }
        r.merge(extra) { $1 }
        let ok = r["ok"] as? Bool == true
        return ["report": Report.text(r), "ok": ok, "status": ok ? tr("Проверка завершена.") : r["error"] as? String ?? ""]
    }
    private func dump(_ g: Glasses, _ parent: String) throws -> Object {
        let format = DateFormatter(); format.locale = Locale(identifier: "en_US_POSIX"); format.dateFormat = "yyyyMMdd-HHmmss-SSS"
        let folder = URL(fileURLWithPath: parent).appendingPathComponent("XREAL-dump-" + format.string(from: Date()))
        let files = FileManager.default, one = 64 << 20, all = 1 << 30
        try files.createDirectory(at: folder, withIntermediateDirectories: false)
        emit(["canStop": true])
        var requests = [Object](), who: Object = [:], total = 0, state = "finished", problem: String?, hashes = [String: String]()
        func save() throws {
            var r: Object = ["format": "XREAL-DUMP-1", "app": Updater.version, "usb_pid": g.pid, "full_dump": false, "firmware_writes": 0, "identity": who,
                             "requests": requests, "bytes_received": total, "state": state,
                             "limitations": "File export only; not a raw flash image."]
            if let p = problem { r["error"] = p }
            try Data(Report.text(r).utf8).write(to: folder.appendingPathComponent("report.json"))
        }
        func unpack(_ blob: [UInt8], _ to: URL) throws -> [Object] {
            let a = try Archive(blob)
            guard a.entries.count <= 5000, a.entries.reduce(0, { $0 + $1.size }) <= 256 << 20 else { throw Failure(tr("Распакованный ответ превышает лимит")) }
            var seen = Set<String>()
            for e in a.entries {
                guard seen.insert(try cleanPath(e.name).lowercased()).inserted, [0, 0o100000, 0o040000].contains(e.mode & 0o170000) else { throw Failure(tr("Недопустимое имя или ссылка в ответе очков")) }
            }
            return try a.files.map { e in
                let bytes = try a.read(e), target = to.appendingPathComponent(e.name)
                try files.createDirectory(at: target.deletingLastPathComponent(), withIntermediateDirectories: true)
                try Data(bytes).write(to: target)
                return ["name": e.name, "bytes": bytes.count, "sha256": sha256(bytes)]
            }
        }
        do {
            try with(g) { l in
                for (label, command, payload) in [("soc", Command.soc, []), ("dsp", .dsp, []), ("sku", .sku, []), ("pilot", .pilot, [UInt8(2)])] {
                    let r = try l.query(command, payload, timeout: 8)
                    who[label] = ["status": r.status, "raw_hex": r.payload.map { String(format: "%02x", $0) }.joined(), "value": Link.string(r.payload)] as Object
                }
                var queue = c.dump, i = 0
                while i < queue.count {
                    if stopped() { state = "cancelled"; break }
                    if total >= all { state = "limit"; break }
                    let path = queue[i]; i += 1
                    say(tr("Чтение %1 (%2/%3)", "\(path)", "\(i)", "\(queue.count)"))
                    var entry: Object = ["remote": path]
                    do {
                        let r = try l.export(path, limit: min(one, all - total))
                        entry["start_status"] = r.start; entry["finish_status"] = r.finish
                        if r.start == 0, r.finish == 0 {
                            total += r.data.count
                            let stem = String(format: "%04d", i)
                            try Data(r.data).write(to: folder.appendingPathComponent(stem + ".zip"))
                            entry["archive"] = stem + ".zip"
                            let list = try unpack(r.data, folder.appendingPathComponent("files/" + stem))
                            entry["files"] = list
                            if list.count == 1, let h = list[0]["sha256"] as? String { hashes[path] = h }
                            if path == "/usrdata/" + checksums {
                                let a = try Archive(r.data)
                                if let e = a.files.first(where: { $0.base == "checksums.sha256" }) {
                                    for name in try manifestFiles(a.read(e)).keys.sorted() where !queue.contains("/usrdata/" + name) && queue.count < 1000 { queue.append("/usrdata/" + name) }
                                }
                            }
                        }
                    } catch let e as LinkError { entry["error"] = e.text; requests.append(entry); throw e
                    } catch { entry["error"] = error.localizedDescription }
                    requests.append(entry)
                    try save()
                }
            }
        } catch { state = "interrupted"; problem = error.localizedDescription }
        try save()
        let abi = c.legacy.abi, same = abi.filter { hashes[$0.key] == $0.value }.count, none = abi.filter { hashes[$0.key] == nil }.count
        return ["folder": folder.path, "state": state, "detail": problem ?? tr("Библиотеки профиля 603: совпали %1, отличаются %2, нет данных %3.", "\(same)", "\(abi.count - same - none)", "\(none)")]
    }

    // MARK: factory file
    private func download(_ parent: String) throws -> Object {
        let files = FileManager.default, folder = URL(fileURLWithPath: parent), target = folder.appendingPathComponent(c.stock.file)
        var isFolder: ObjCBool = false
        guard parent.hasPrefix("/"), files.fileExists(atPath: parent, isDirectory: &isFolder), isFolder.boolValue else { throw Failure(tr("Выберите папку для загрузки.")) }
        func result(_ text: String) throws -> Object {
            let p = try Package(path: target.path)
            guard case .stock = p.kind else { throw Failure(tr("Это имя уже занято другим файлом. Выберите другую папку.")) }
            return describe(p).merging(["path": target.path, "status": text]) { $1 }
        }
        if (try? files.attributesOfItem(atPath: target.path)) != nil {
            return try result(tr("В этой папке уже есть проверенный оригинал XREAL. Файл сохранён без изменений."))
        }
        say(tr("Проверка версий в XREAL OTA…"))
        let api = "https://app-api.xreal.com/api/nebula/v1/isc/device/package?packageName=ai.nreal.web&hardwareCode=6&versionCode=1"
        let answer = try JSONSerialization.jsonObject(with: Fetch.get(api, 256 << 10) { _ in }) as? Object
        guard answer?["success"] as? Bool == true, answer?["code"] as? Int == 200, let data = answer?["data"] as? Object, "\(data["hardwareCode"] ?? "")" == "6",
              let items = data["files"] as? [Object] else { throw Failure(tr("Ответ сервера не соответствует обновлению One Pro.")) }
        func part(_ kind: String, _ version: String) throws -> Object {
            let found = items.filter { $0["fileType"] as? String == kind }
            guard found.count == 1 else { throw Failure(tr("Ответ сервера не соответствует обновлению One Pro.")) }
            guard found[0]["version"] as? String == version else { throw Failure(tr("XREAL изменил версию OTA. Для нового выпуска требуется проверка совместимости.")) }
            return found[0]
        }
        _ = try part("mcu", c.soc); _ = try part("dsp", c.models[0].dsp)
        let pilot = try part("pilot", c.pilot)
        guard pilot["fileName"] as? String == c.stock.file, let url = pilot["filePath"] as? String, let md5 = (pilot["checksum"] as? String)?.lowercased(),
              url.range(of: "^https://media\\.xreal\\.com/nebula-prod/web/hardware_up/[a-fA-F0-9-]{36}\\.bin$", options: .regularExpression) != nil, isHex(md5, 32) else {
            throw Failure(tr("Ответ сервера не соответствует обновлению One Pro."))
        }
        let raw = [UInt8](try Fetch.get(url, c.stock.size) { self.say(tr("Загрузка заводского Pilot 2.1 с сервера XREAL…"), Double($0) * 100 / Double(self.c.stock.size)) })
        guard raw.count == c.stock.size, sha256(raw) == c.stock.sha256,
              Insecure.MD5.hash(data: raw).map({ String(format: "%02x", $0) }).joined() == md5 else {
            throw Failure(tr("Полученный BIN не совпал с проверенным оригиналом. Файл не сохранён."))
        }
        // A finished file appears under its name, and never over an existing one.
        let draft = folder.appendingPathComponent(".xreal-" + UUID().uuidString)
        defer { try? files.removeItem(at: draft) }
        try Data(raw).write(to: draft)
        guard link(draft.path, target.path) == 0 else { throw Failure(tr("Не удалось сохранить BIN. Выберите локальную папку на Mac.")) }
        return try result(tr("Оригинал XREAL загружен и проверен. Записи в очки не было."))
    }
}

/// Plain HTTPS GET without redirects, cookies or cache.
final class Fetch: NSObject, URLSessionDataDelegate {
    private var body = Data(), failed: String?
    private let limit: Int, done = DispatchSemaphore(value: 0), progress: (Int) -> Void
    private init(_ limit: Int, _ progress: @escaping (Int) -> Void) { self.limit = limit; self.progress = progress }
    static func get(_ url: String, _ limit: Int, progress: @escaping (Int) -> Void) throws -> Data {
        let f = Fetch(limit, progress), setup = URLSessionConfiguration.ephemeral
        setup.timeoutIntervalForRequest = 20; setup.timeoutIntervalForResource = 900
        let session = URLSession(configuration: setup, delegate: f, delegateQueue: nil)
        defer { session.invalidateAndCancel() }
        session.dataTask(with: URL(string: url)!).resume()
        f.done.wait()
        if let e = f.failed { throw Failure(tr("Не удалось получить файл с сервера XREAL. ") + e) }
        return f.body
    }
    func urlSession(_ s: URLSession, task: URLSessionTask, willPerformHTTPRedirection r: HTTPURLResponse, newRequest: URLRequest, completionHandler: @escaping (URLRequest?) -> Void) { completionHandler(nil) }
    func urlSession(_ s: URLSession, dataTask: URLSessionDataTask, didReceive r: URLResponse, completionHandler: @escaping (URLSession.ResponseDisposition) -> Void) {
        let code = (r as? HTTPURLResponse)?.statusCode ?? 0
        if code != 200 || r.expectedContentLength > Int64(limit) { failed = tr("Ответ %1.", "\(code)"); completionHandler(.cancel) } else { completionHandler(.allow) }
    }
    private var shown = Date.distantPast
    func urlSession(_ s: URLSession, dataTask: URLSessionDataTask, didReceive data: Data) {
        body.append(data)
        if body.count > limit { failed = tr("Недопустимый размер ответа."); dataTask.cancel(); return }
        if Date().timeIntervalSince(shown) > 0.2 { shown = Date(); progress(body.count) }
    }
    func urlSession(_ s: URLSession, task: URLSessionTask, didCompleteWithError error: Error?) {
        if let e = error, failed == nil { failed = e.localizedDescription }
        done.signal()
    }
}

/// Support reports: no serial numbers, no local paths.
enum Report {
    static func clean(_ s: String) -> String {
        String(s.replacingOccurrences(of: "/(?:Users|Volumes|private|var|tmp)/[^'\"\\r\\n]*", with: "<local path omitted>", options: .regularExpression).prefix(1200))
    }
    static func make(_ operation: String, _ stage: String, ok: Bool, _ fields: [String: String]) -> Object {
        var r: Object = ["format": "XREAL-DIAG-1", "app": Updater.version, "utc": ISO8601DateFormatter().string(from: Date()), "operation": operation]
        let v = ProcessInfo.processInfo.operatingSystemVersion
        r["macos"] = "\(v.majorVersion).\(v.minorVersion).\(v.patchVersion)"
        fields.forEach { r[$0.key] = clean($0.value) }
        close(&r, stage, nil); r["ok"] = ok
        if !ok { r["code"] = code(operation, stage) }
        return r
    }
    private static func code(_ operation: String, _ stage: String) -> String { "XR-\(operation.uppercased())-\(stage.uppercased())" }
    static func close(_ r: inout Object, _ stage: String, _ error: Error?) {
        r["stage"] = stage; r["ok"] = error == nil
        r["code"] = error == nil ? "XR-OK" : code(r["operation"] as? String ?? "", stage)
        if let e = error { r["error"] = clean(e.localizedDescription) }
    }
    static func text(_ r: Object) -> String {
        (try? JSONSerialization.data(withJSONObject: r, options: [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes])).map { String(decoding: $0, as: UTF8.self) } ?? "{}"
    }
    static func save(_ r: Object) {
        let folder = FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Library/Logs/XREAL Updater")
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let stamp = ISO8601DateFormatter().string(from: Date()).replacingOccurrences(of: ":", with: "")
        try? Data(text(r).utf8).write(to: folder.appendingPathComponent("report-\(stamp).json"))
    }
}
