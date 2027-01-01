import SwiftUI
import AppKit

enum Style {
    static let teal = Color(red:0.035,green:0.38,blue:0.42)
    static let mint = Color(red:0.32,green:0.81,blue:0.84)
    static func accent(_ scheme: ColorScheme) -> Color { scheme == .dark ? mint : teal }
    static func paper(_ scheme: ColorScheme) -> Color { scheme == .dark ? Color(white:0.128) : Color(red:0.982,green:0.979,blue:0.965) }
}
struct Primary: ButtonStyle {
    @Environment(\.colorScheme) var scheme
    @Environment(\.isEnabled) var enabled
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.font(.system(size:13,weight:.semibold)).padding(.horizontal,15).padding(.vertical,9)
            .foregroundColor(enabled ? (scheme == .dark ? .black : .white) : .secondary)
            .background(enabled ? Style.accent(scheme).opacity(configuration.isPressed ? 0.85 : 1) : Color.secondary.opacity(0.14))
            .cornerRadius(10)
    }
}

struct Workspace: View {
    @ObservedObject var m: Model
    @Environment(\.colorScheme) var scheme
    @Environment(\.accessibilityReduceTransparency) var solid
    @State private var confirm = false
    @State private var fullStatus = false
    let pages = ["Прошивка","Диагностика","Дамп устройства"]
    let icons = ["arrow.down.circle","waveform.path.ecg","externaldrive"]
    let version = Bundle.main.object(forInfoDictionaryKey:"CFBundleShortVersionString") as? String ?? ""
    var busy: Bool { !m.activity.isEmpty }
    var accent: Color { Style.accent(scheme) }
    var body: some View {
        GeometryReader { geo in
            HStack(spacing:0) {
                if geo.size.width >= 710 {
                    VStack(alignment:.leading,spacing:4) {
                        Text("XREAL Updater").font(.headline).padding(.leading,8).padding(.bottom,14)
                        ForEach(pages.indices,id:\.self) { i in
                            Button { m.section = pages[i] } label: {
                                HStack { Image(systemName:icons[i]).frame(width:21); Text(pages[i]).fixedSize(horizontal:true,vertical:false); Spacer(minLength:0) }.padding(8).contentShape(Rectangle())
                            }.buttonStyle(.plain).foregroundColor(m.section == pages[i] ? accent : .primary)
                                .background(m.section == pages[i] ? accent.opacity(0.12) : Color.clear).cornerRadius(8)
                                .accessibilityAddTraits(m.section == pages[i] ? .isSelected : [])
                        }
                        Spacer()
                        Text("Версия " + version).font(.caption).foregroundColor(.secondary).padding(.leading,8)
                    }.padding(12).frame(width:196).background { if solid { Color(nsColor:.windowBackgroundColor) } else { Rectangle().fill(.regularMaterial) } }
                    Divider()
                }
                VStack(alignment:.leading,spacing:0) {
                    if geo.size.width < 710 {
                        Picker("Раздел",selection:$m.section) { ForEach(pages,id:\.self){ Text($0).tag($0) } }.pickerStyle(.menu).padding(.horizontal,16).padding(.vertical,8)
                        Divider()
                    }
                    ScrollView {
                        VStack(alignment:.leading,spacing:16) {
                            VStack(alignment:.leading,spacing:4) {
                                Text(m.section == pages[0] ? "Прошивка Pilot" : m.section).font(.system(size:26,weight:.semibold))
                                Text(["Выберите очки для сверки или файл BIN для установки.","Проверьте подключение, версии и совместимость пакета.","Сохраните доступные файлы и идентификаторы очков."][pages.firstIndex(of:m.section) ?? 0]).foregroundColor(.secondary)
                            }
                            deviceRow
                            Divider()
                            if m.section == pages[0] { firmware }
                            else if m.section == pages[1] { diagnostic }
                            else { dump }
                        }.padding(geo.size.width < 710 ? 16 : 24).frame(maxWidth:.infinity,alignment:.leading)
                    }
                    Divider()
                    VStack(alignment:.leading,spacing:8) {
                        if !m.status.isEmpty && (busy || m.statusSection == m.section) {
                            HStack(alignment:.firstTextBaseline) {
                                Text(m.status).lineLimit(3).textSelection(.enabled)
                                    .foregroundColor(m.failure ? (scheme == .dark ? Color(red:1,green:0.65,blue:0.6) : Color(red:0.65,green:0.18,blue:0.14)) : .primary)
                                if m.status.count > 85 {
                                    Button("Подробнее"){fullStatus = true}
                                        .popover(isPresented:$fullStatus) {
                                            ScrollView { Text(m.status).textSelection(.enabled).padding() }.frame(width:320,height:180)
                                        }
                                }
                            }
                        }
                        if busy { if let value = m.percent { ProgressView(value:value,total:100) } else { ProgressView().progressViewStyle(.linear) } }
                        HStack { footer }
                    }.padding(.horizontal,16).padding(.vertical,12)
                }.background(Style.paper(scheme))
            }
        }.accentColor(accent)
        .alert(m.installationPrompt, isPresented:$confirm) {
            Button("Отмена",role:.cancel) {}
            if m.stock {
                Button("Восстановить оригинал",role:.destructive) { install() }
            } else {
                Button(m.installationLabel) { install() }
            }
        } message: {
            Text("\(m.modelName)\n\(m.bin?.lastPathComponent ?? "")\n\n" +
                 (m.stock ? "Оригинальная прошивка XREAL заменит текущую. Русский язык и Liquid Glass исчезнут.\n\n" : "") +
                 (m.row != nil ? "Это неофициальная сборка. " + (m.neverTried ? "На XREAL 1S её ещё никто не запускал, очки могут не включиться. " : "") + "Вернуть оригинал можно здесь же или на сайте XREAL.\n\n" : "") +
                 "Оставьте USB-кабель подключённым до завершения проверки.")
        }
    }
    private func install() {
        if m.canInstall { m.run("update",message:"Проверка перед записью…") }
    }
    var deviceRow: some View {
        VStack(alignment:.leading,spacing:8) {
            Text("Устройство").font(.headline)
            HStack {
                Image(systemName:"eyeglasses").font(.title2).foregroundColor(accent).accessibilityHidden(true)
                VStack(alignment:.leading,spacing:3) {
                    Text(m.current != nil && !m.modelName.isEmpty ? m.modelName : m.current?.label ?? (m.devices.isEmpty ? "Очки не найдены" : "Выберите очки")).fontWeight(.medium)
                    Text(m.current == nil ? "Подключите USB-кабель с передачей данных." : (m.identity["sku"].map{"SKU " + $0} ?? "USB HID")).font(.caption).foregroundColor(.secondary).textSelection(.enabled)
                }
                Spacer()
                if !m.devices.isEmpty {
                    Menu("Выбрать") { ForEach(Array(m.devices.enumerated()),id:\.element.id) { i,d in Button("\(d.label) · №\(i+1)"){m.select(d)} } }.fixedSize().disabled(busy)
                }
                Button { m.refresh() } label:{Image(systemName:"arrow.clockwise")}.help("Обновить список").accessibilityLabel("Обновить список").keyboardShortcut("r").disabled(busy)
            }
            if let soc = m.identity["soc"], let pilot = m.identity["pilot"] {
                Text("SoC \(soc)  ·  Pilot \(pilot)").font(.caption).foregroundColor(.secondary).textSelection(.enabled)
            }
            if let dsp = m.identity["dsp"] {
                Text("DSP " + dsp).font(.caption).foregroundColor(.secondary).textSelection(.enabled)
            }
            if m.supportsInstalledCheck && m.section != pages[2] {
                HStack(spacing:12) {
                    Button("Сверить файлы очков"){m.verifyInstalled()}.fixedSize().disabled(busy)
                    Text("Чтение без записи. Выбирать файл не нужно.")
                        .font(.caption).foregroundColor(.secondary).fixedSize(horizontal:false,vertical:true)
                }
                if let check = m.installedCheck {
                    Label(check.status,systemImage:check.matched ? "checkmark.circle" : "exclamationmark.triangle")
                        .font(.callout).foregroundColor(check.matched ? accent : .primary)
                        .textSelection(.enabled).fixedSize(horizontal:false,vertical:true)
                }
            }
            if m.current != nil && !m.known && !busy && m.section != pages[2] {
                Button("Перейти к сбору дампа"){m.section = pages[2]}
            }
        }
    }
    var firmware: some View {
        VStack(alignment:.leading,spacing:9) {
            Text("Пакет").font(.headline)
            HStack {
                Image(systemName:m.resources ? "doc.zipper" : "doc").font(.title2).foregroundColor(accent)
                VStack(alignment:.leading,spacing:3) {
                    Text(m.title.isEmpty ? "Файл не выбран" : m.title).fontWeight(.medium)
                    Text(m.bin?.lastPathComponent ?? "BIN для установки или ZIP для сравнения").font(.caption).foregroundColor(.secondary).lineLimit(2).truncationMode(.middle).textSelection(.enabled)
                }
                Spacer()
                Button("Выбрать файл…"){m.choose()}.fixedSize().disabled(busy).keyboardShortcut("o")
            }
            if m.bin != nil {
                Label("Содержимое пакета проверено",systemImage:"checkmark.circle").foregroundColor(accent).font(.caption)
                if !m.hint.isEmpty {
                    Label(m.hint,systemImage:"info.circle").font(.callout).foregroundColor(.secondary).fixedSize(horizontal:false,vertical:true)
                }
                if m.neverTried && m.compatible {
                    Label("На XREAL 1S эту сборку ещё не запускали.",systemImage:"exclamationmark.triangle").font(.callout)
                }
                if m.current != nil && m.known && !m.compatible {
                    Label(m.mismatch,systemImage:"exclamationmark.triangle").font(.callout).fixedSize(horizontal:false,vertical:true)
                }
            }
            if m.offersOTA {
                HStack(spacing:12) {
                    Button { m.downloadOTA() } label: {
                        Label("Скачать оригинал XREAL OTA",systemImage:"arrow.down.circle")
                    }.fixedSize().disabled(busy)
                    Text("Заводской Pilot 2.1 для One, One Pro и 1S. Только загрузка на Mac.")
                        .font(.caption).foregroundColor(.secondary).fixedSize(horizontal:false,vertical:true)
                }.padding(.top,4)
            }
            Label("Закройте страницу обновления XREAL. Не отключайте очки до конца проверки.",systemImage:"cable.connector").foregroundColor(.secondary).font(.callout).padding(.top,4)
        }
    }
    var diagnostic: some View {
        VStack(alignment:.leading,spacing:8) {
            Text("Отчёт").font(.headline)
            if m.report.isEmpty { Text("Нажмите «Проверить сейчас». Для проверки подключения файл не требуется.").foregroundColor(.secondary) }
            else { Text(m.report).font(.system(.caption,design:.monospaced)).textSelection(.enabled).frame(maxWidth:.infinity,alignment:.leading) }
        }
    }
    var dump: some View {
        VStack(alignment:.leading,spacing:8) {
            Text("Содержимое дампа").font(.headline)
            Text("Версии SoC, DSP и Pilot, исходные байты SKU и файлы, доступные через протокол экспорта XREAL.")
            Text("Можно выбрать новый PID или неизвестный SKU. В папке появятся report.json, архивы и извлечённые файлы. Полнота зависит от устройства. Дамп может содержать идентификаторы и настройки.").foregroundColor(.secondary)
            if let folder = m.folder { Button("Показать папку в Finder"){ NSWorkspace.shared.activateFileViewerSelecting([folder]) } }
        }
    }
    @ViewBuilder var footer: some View {
        if m.section == pages[0] {
            Button(m.resources ? "Сравнить с очками" : "Проверить без записи") {
                m.run("verify",message:m.resources ? "Сравнение файлов с очками…" : "Проверка установленных файлов…")
            }.disabled(!m.ready || m.restoreOnly)
            Spacer()
            Button(m.installationLabel){confirm=true}.buttonStyle(Primary()).disabled(!m.canInstall)
        } else if m.section == pages[1] {
            Menu("Отчёт") {
                Button("Скопировать"){let p = NSPasteboard.general;p.clearContents();p.setString(m.report,forType:.string)}
                Button("Сохранить TXT…"){m.saveReport()}
            }.fixedSize().disabled(m.report.isEmpty || busy)
            Spacer()
            Button("Проверить сейчас"){m.diagnostic()}.buttonStyle(Primary()).disabled(busy)
        } else {
            if m.activity == "dump" {Button("Остановить"){m.stop()}.disabled(!m.canStop)}
            Spacer()
            Button("Сохранить дамп…"){m.dump()}.buttonStyle(Primary()).disabled(busy || m.current == nil)
        }
    }
}
