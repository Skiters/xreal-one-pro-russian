import SwiftUI
import AppKit

final class WindowDelegate: NSObject, NSApplicationDelegate, NSWindowDelegate {
    let model = Model()
    var window: NSWindow!
    func applicationDidFinishLaunching(_ notification: Notification) {
        window = NSWindow(contentRect:NSRect(x:0,y:0,width:850,height:510),styleMask:[.titled,.closable,.miniaturizable,.resizable],backing:.buffered,defer:false)
        window.title = "XREAL Updater"
        window.contentMinSize = NSSize(width:440,height:350)
        window.contentView = NSHostingView(rootView:Workspace(m:model))
        window.delegate = self
        model.onLanguage = { [weak self] in self?.buildMenu() }
        buildMenu()
        window.center(); window.makeKeyAndOrderFront(nil); NSApp.activate(ignoringOtherApps:true)
        model.refresh()
    }
    func buildMenu() {
        let menu = NSMenu()
        let appItem = NSMenuItem()
        menu.addItem(appItem)
        let actions = NSMenu()
        actions.addItem(withTitle:tr("Завершить XREAL Updater"),action:#selector(NSApplication.terminate(_:)),keyEquivalent:"q")
        appItem.submenu = actions
        let editItem = NSMenuItem()
        menu.addItem(editItem)
        let edit = NSMenu(title:tr("Правка"))
        for (name,sel,key) in [(tr("Копировать"),"copy:","c"),(tr("Вставить"),"paste:","v"),(tr("Выбрать всё"),"selectAll:","a")] {
            edit.addItem(withTitle:name,action:Selector(sel),keyEquivalent:key)
        }
        editItem.submenu = edit
        let windowItem = NSMenuItem()
        menu.addItem(windowItem)
        let wm = NSMenu(title:tr("Окно"))
        wm.addItem(withTitle:tr("Свернуть"),action:#selector(NSWindow.performMiniaturize(_:)),keyEquivalent:"m")
        wm.addItem(withTitle:tr("Закрыть"),action:#selector(NSWindow.performClose(_:)),keyEquivalent:"w")
        windowItem.submenu = wm
        NSApp.mainMenu = menu
    }
    func mayClose()->Bool {
        if model.activity.isEmpty {return true}
        NSSound.beep()
        model.status = model.activity == "dump" ? tr("Остановите сбор в разделе «Дамп устройства» и дождитесь завершения чтения.") : tr("Дождитесь завершения текущей операции.")
        return false
    }
    func windowShouldClose(_ sender:NSWindow)->Bool { mayClose() }
    func applicationShouldTerminate(_ sender:NSApplication)->NSApplication.TerminateReply { mayClose() ? .terminateNow : .terminateCancel }
    func applicationShouldTerminateAfterLastWindowClosed(_ sender:NSApplication)->Bool { true }
}
/// For checks from a terminal: one JSON request on stdin, JSON lines on stdout.
/// Same operations as the window; writing is left to the window.
if CommandLine.arguments.contains("--json") {
    setvbuf(stdout, nil, _IOLBF, 0)
    func line(_ o: Object) { print(String(decoding: try! JSONSerialization.data(withJSONObject: o, options: [.sortedKeys, .withoutEscapingSlashes]), as: UTF8.self)) }
    do {
        guard let r = try JSONSerialization.jsonObject(with: FileHandle.standardInput.readDataToEndOfFile()) as? Object, r["op"] as? String != "update" else {
            throw Failure(tr("Запись доступна только из окна программы."))
        }
        line(try Updater(USB(), emit: line).perform(r).merging(["done": true]) { $1 })
        exit(0)
    } catch { line(["done": true, "error": error.localizedDescription]); exit(1) }
}
let app = NSApplication.shared
let delegate = WindowDelegate()
app.setActivationPolicy(.regular)
app.delegate = delegate
app.run()
