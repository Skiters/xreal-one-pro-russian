import AppKit
import SwiftUI
// Draws the window in several states to PNG, no screen access needed.
let app = NSApplication.shared; app.setActivationPolicy(.accessory)
func shot(_ name: String, _ dark: Bool = false, _ size: NSSize = NSSize(width: 850, height: 560), _ set: (Model) -> Void) {
    let m = Model(); set(m)
    let w = NSWindow(contentRect: NSRect(origin: NSPoint(x: -5000, y: -5000), size: size), styleMask: [.titled], backing: .buffered, defer: false)
    w.appearance = NSAppearance(named: dark ? .darkAqua : .aqua)
    let v = NSHostingView(rootView: Workspace(m: m)); w.contentView = v; w.orderBack(nil)
    RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.5))
    let rep = v.bitmapImageRepForCachingDisplay(in: v.bounds)!; v.cacheDisplay(in: v.bounds, to: rep)
    try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: CommandLine.arguments[1] + "/" + name + ".png")); w.close()
}
func connect(_ m: Model, _ pid: Int, _ name: String, _ group: String, _ sku: String, _ dsp: String) {
    m.devices = [Device(id: "1", pid: pid, name: "XREAL")]; m.selected = "1"; m.known = true; m.profile = "714"; m.group = group; m.modelName = name
    m.identity = ["sku": sku, "soc": Catalog.shared.soc, "pilot": Catalog.shared.pilot, "dsp": dsp]
}
func file(_ m: Model, _ key: String) {
    let r = Catalog.shared.packages.first { $0.key == key }!
    m.bin = URL(fileURLWithPath: "/x/" + r.file); m.firmware = key; m.title = r.title; m.sha256 = r.sha256; m.installable = true
}
for lang in CommandLine.arguments.dropFirst(2) {
Language.code = lang
shot(lang + "-one") { m in connect(m, 0x438, "XREAL One", "multi", "X1111010", "15.A.00.069_20241211"); file(m, "one-1s-21-lg999m") }
shot(lang + "-pro") { m in connect(m, 0x436, "XREAL One Pro X1112010", "pro", "X1112010", "15.A.01.103_20260710"); file(m, "one-pro-21-lg999") }
shot(lang + "-wrong", true) { m in connect(m, 0x43e, "XREAL 1S", "multi", "X1113010", "15.A.01.103_20260710"); file(m, "one-pro-21-lg999") }
shot(lang + "-empty") { _ in }
shot(lang + "-writing", true, NSSize(width: 460, height: 560)) { m in connect(m, 0x43e, "XREAL 1S", "multi", "X1113010", "15.A.01.103_20260710"); file(m, "one-1s-21-lg999m"); m.activity = "update"; m.status = tr("Передача прошивки. Не отключайте очки."); m.percent = 42 }
}
