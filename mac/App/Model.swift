import AppKit
import SwiftUI
import UniformTypeIdentifiers

struct Device: Identifiable, Hashable {
    let id: String
    let pid: Int
    let name: String
    var label: String { [0x436: "XREAL One Pro", 0x438: "XREAL One", 0x43e: "XREAL 1S"][pid] ?? name }
}
struct InstalledCheck { let status: String, matched: Bool }

/// Set from the window, read by the working thread.
final class Flag {
    private let lock = NSLock()
    private var value = false
    var isSet: Bool { lock.lock(); defer { lock.unlock() }; return value }
    func set() { lock.lock(); value = true; lock.unlock() }
}

final class Model: ObservableObject {
    @Published var section = "Прошивка"
    @Published var language = Language.code {
        didSet { Language.code = language; status = ""; onLanguage?() }
    }
    var onLanguage: (() -> Void)?
    @Published var devices = [Device]()
    @Published var selected = "" { didSet { clearInstalledCheck() } }
    @Published private(set) var installedCheck: InstalledCheck?
    @Published var identity = [String: String]()
    @Published var known = false
    @Published var profile = ""         // 714, 714-restore, legacy
    @Published var group = ""           // pro, multi
    @Published var modelName = ""
    @Published var bin: URL?
    @Published var firmware = ""
    @Published var title = ""
    @Published var pilot = ""
    @Published var sha256 = ""
    @Published var installable = false
    @Published var activity = ""
    @Published var status = ""
    @Published var statusSection = ""
    @Published var failure = false
    @Published var percent: Double?
    @Published var report = ""
    @Published var folder: URL?
    @Published var canStop = false
    private var previousReport = ""
    private var reportIncludesInstalledCheck = false
    private var stopFlag = Flag()

    var current: Device? { devices.first { $0.id == selected } }
    var row: Catalog.Row? { Catalog.shared.packages.first { $0.key == firmware } }
    var stock: Bool { firmware == Catalog.shared.stock.key }
    var resources: Bool { firmware == "one-pro-21-resources" }
    var restoreOnly: Bool { profile == "714-restore" }
    /// Nobody has run the build on this model yet.
    var neverTried: Bool { row != nil && current?.pid == 0x43e }
    var installationLabel: String {
        if stock { return tr("Восстановить оригинал") }
        if let v = row?.version, !v.isEmpty { return tr("Установить ") + tr(v) }
        return tr("Установить прошивку")
    }
    var installationPrompt: String { stock ? tr("Восстановить оригинал XREAL?") : tr("Установить «%1»?", "\(tr(title))") }
    /// From which installed versions this file can be written, newest first.
    var hint: String {
        if stock { return restoreOnly ? tr("Возврат с тестовой версии 2.0 на заводскую 2.1.") : tr("Заводская прошивка без русского языка и Liquid Glass.") }
        if resources { return tr("В ZIP пять изменённых файлов. Доступно только сравнение без записи в очки.") }
        guard let row = row else { return "" }
        let c = Catalog.shared
        var from = c.packages.filter { row.bases.contains($0.manifest) }.map { $0.version.isEmpty ? $0.title : $0.version }
        from.sort { $0.compare($1, options: .numeric) == .orderedAscending }
        if row.bases.contains(c.stock.manifest) { from.insert(tr("оригинал XREAL 2.1"), at: 0) }
        return tr("Ставится поверх: ") + from.map { tr($0) }.joined(separator: ", ") + "."
    }
    var supportsInstalledCheck: Bool {
        known && (profile.hasPrefix("714") || (current?.pid == 0x436 && identity["pilot"]?.hasPrefix("2.0.") == true))
    }
    var compatible: Bool {
        guard known, let pid = current?.pid else { return false }
        if stock { return profile.hasPrefix("714") }
        if resources { return profile == "714" }
        if let row = row { return profile == "714" && row.models.contains(group) }
        guard profile == "legacy" else { return false }
        switch firmware {
        case "standard": return pid == 0x436 || pid == 0x438
        case "experimental": return pid == 0x436
        case "one-experimental": return pid == 0x438
        case "1s-standard": return pid == 0x43e
        default: return false
        }
    }
    var mismatch: String {
        if row != nil, profile == "714" {
            return tr("Этот файл не для %1. Откройте «%2».", modelName, group == "pro" ? "OnePro-2.1-Liquid-Glass-099.9.bin" : "XREAL-One-1S-Liquid-Glass-0.9.9.9.bin")
        }
        return tr("Пакет не подходит для выбранной модели или версии очков.")
    }
    var ready: Bool { activity.isEmpty && compatible && bin != nil && !sha256.isEmpty }
    var canInstall: Bool { ready && installable }
    var offersOTA: Bool { selected.isEmpty || profile.hasPrefix("714") }

    func run(_ op: String, extra: Object = [:], message: String, finish: @escaping (Object) -> Void = { _ in }) {
        guard activity.isEmpty else { return }
        var request: Object = ["op": op, "id": selected, "path": bin?.path ?? ""]
        if op == "verify-installed" {
            guard supportsInstalledCheck else { return }
            clearInstalledCheck()
        }
        if op == "update" || op == "verify" {
            guard op == "update" ? canInstall : ready else { return }
            request["sha256"] = sha256
        }
        request.merge(extra) { $1 }
        statusSection = section; activity = op; status = message; percent = nil; failure = false; canStop = false
        let flag = Flag()
        stopFlag = flag
        let thread = Thread { [weak self] in
            let worker = Updater(USB()) { event in DispatchQueue.main.async { self?.progress(event) } }
            worker.stopped = { flag.isSet }
            let result = Result { try worker.perform(request) }
            DispatchQueue.main.async { self?.complete(op, result, finish) }
        }
        thread.stackSize = 4 << 20
        thread.qualityOfService = .userInitiated
        thread.start()
    }
    private func complete(_ op: String, _ result: Result<Object, Error>, _ finish: (Object) -> Void) {
        activity = ""; percent = nil; canStop = false
        if ["update", "verify"].contains(op) { forget() }       // a restart gives the glasses a new address
        switch result {
        case .success(let r):
            status = r["status"] as? String ?? ""
            finish(r)
        case .failure(let e):
            failure = true; status = e.localizedDescription
            if !["update", "verify"].contains(op) {
                var r = Report.make(op, "request", ok: false, [:])
                Report.close(&r, "request", e)
                storeReport(Report.text(r), installed: op == "verify-installed")
            }
        }
    }
    private func forget() { selected = ""; identity = [:]; known = false; profile = ""; group = ""; modelName = "" }
    private func storeReport(_ text: String, installed: Bool) {
        report = text; previousReport = text; reportIncludesInstalledCheck = installed
    }
    private func clearInstalledCheck() {
        installedCheck = nil
        // Diagnostics can include the last check alongside a fresh USB report.
        if reportIncludesInstalledCheck { report = ""; previousReport = ""; reportIncludesInstalledCheck = false }
    }
    private func progress(_ e: Object) {
        if let s = e["status"] as? String { status = s }
        if let v = e["percent"] as? Double { percent = v }
        if let r = e["report"] as? String { storeReport(r, installed: false) }
        if e["canStop"] as? Bool == true { canStop = true }
    }
    func refresh() {
        forget(); devices = []
        run("list", message: tr("Поиск устройств…")) { r in
            self.devices = (r["devices"] as? [Object] ?? []).compactMap { d in
                guard let id = d["id"] as? String, let pid = d["pid"] as? Int else { return nil }
                return Device(id: id, pid: pid, name: d["name"] as? String ?? "XREAL")
            }
            if self.devices.count == 1 { self.select(self.devices[0]) }
        }
    }
    func select(_ d: Device) {
        forget(); selected = d.id
        run("identity", message: tr("Чтение идентификаторов…")) { r in
            self.identity = r["identity"] as? [String: String] ?? [:]
            self.profile = r["profile"] as? String ?? ""
            self.group = r["group"] as? String ?? ""
            self.modelName = r["model"] as? String ?? d.label
            self.known = r["known"] as? Bool ?? false
            if !self.known { self.status = tr("Для этих очков или версии системы нет сборки. Обновите очки на сайте XREAL или сохраните дамп.") }
        }
    }
    func choose() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [UTType(filenameExtension: "bin") ?? .data, .zip]
        if panel.runModal() == .OK, let url = panel.url { load(url) }
    }
    func load(_ url: URL) {
        guard activity.isEmpty else { return }
        clearPackage()
        run("bin", extra: ["path": url.path], message: tr("Проверка содержимого пакета…")) { self.loaded($0, url) }
    }
    func downloadOTA() {
        guard offersOTA, activity.isEmpty else { return }
        let panel = NSOpenPanel()
        panel.canChooseFiles = false; panel.canChooseDirectories = true; panel.canCreateDirectories = true
        panel.prompt = tr("Скачать сюда")
        panel.message = tr("Выберите папку для оригинала Pilot 2.1. Существующий файл с тем же именем останется без изменений.")
        guard panel.runModal() == .OK, let folder = panel.url else { return }
        clearPackage()
        run("ota", extra: ["folder": folder.path], message: tr("Загрузка оригинала XREAL…")) { r in
            if let path = r["path"] as? String { self.loaded(r, URL(fileURLWithPath: path)) }
        }
    }
    private func clearPackage() { bin = nil; firmware = ""; title = ""; pilot = ""; sha256 = ""; installable = false }
    private func loaded(_ r: Object, _ url: URL) {
        firmware = r["firmware"] as? String ?? ""; title = r["title"] as? String ?? ""; pilot = r["pilot"] as? String ?? ""
        sha256 = r["sha256"] as? String ?? ""; installable = r["installable"] as? Bool ?? false; bin = url
    }
    func verifyInstalled() {
        run("verify-installed", message: tr("Чтение файлов Pilot с очков…")) { r in
            self.storeReport(r["report"] as? String ?? "", installed: true)
            let ok = r["ok"] as? Bool ?? false
            self.installedCheck = InstalledCheck(status: r["status"] as? String ?? "", matched: ok)
            self.status = ""; self.failure = !ok
        }
    }
    func diagnostic() {
        run("diag", message: tr("Проверка USB и совместимости…")) { r in
            self.report = r["report"] as? String ?? ""
            self.failure = r["ok"] as? Bool != true
            func parse(_ s: String) -> Object? { (try? JSONSerialization.jsonObject(with: Data(s.utf8))) as? Object }
            if let now = parse(self.report), let previous = parse(self.previousReport) {
                self.report = Report.text(["last_operation": previous, "diagnostic": now])
            }
        }
    }
    func dump() {
        let panel = NSOpenPanel()
        panel.canChooseFiles = false; panel.canChooseDirectories = true; panel.canCreateDirectories = true
        panel.prompt = tr("Сохранить здесь")
        guard panel.runModal() == .OK, let url = panel.url else { return }
        folder = nil
        run("dump", extra: ["folder": url.path], message: tr("Подготовка папки…")) { r in
            let state = r["state"] as? String ?? ""
            if let path = r["folder"] as? String { self.folder = URL(fileURLWithPath: path) }
            let labels = ["cancelled": tr("Сбор остановлен."), "finished": tr("Сбор доступных файлов завершён."), "limit": tr("Достигнут лимит данных."), "interrupted": tr("Связь прервана.")]
            self.failure = state == "interrupted"
            self.status = (labels[state] ?? tr("Сбор завершён.")) + " " + (r["detail"] as? String ?? "")
        }
    }
    func stop() {
        guard activity == "dump", canStop else { return }
        stopFlag.set(); canStop = false; status = tr("Остановка после текущего чтения…")
    }
    func saveReport() {
        let panel = NSSavePanel(); panel.nameFieldStringValue = "XREAL-diagnostic.txt"
        guard panel.runModal() == .OK, let url = panel.url else { return }
        do { try report.write(to: url, atomically: true, encoding: .utf8) }
        catch { status = error.localizedDescription; failure = true }
    }
}
