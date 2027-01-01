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
                                HStack { Image(systemName:icons[i]).frame(width:21); Text(tr(pages[i])).fixedSize(horizontal:true,vertical:false); Spacer(minLength:0) }.padding(8).contentShape(Rectangle())
                            }.buttonStyle(.plain).foregroundColor(m.section == pages[i] ? accent : .primary)
                                .background(m.section == pages[i] ? accent.opacity(0.12) : Color.clear).cornerRadius(8)
                                .accessibilityAddTraits(m.section == pages[i] ? .isSelected : [])
                        }
                        Spacer()
                        languagePicker.padding(.leading,8).padding(.bottom,6)
                        Text(tr("Версия ") + version).font(.caption).foregroundColor(.secondary).padding(.leading,8)
                    }.padding(12).frame(width:196).background { if solid { Color(nsColor:.windowBackgroundColor) } else { Rectangle().fill(.regularMaterial) } }
                    Divider()
                }
                VStack(alignment:.leading,spacing:0) {
                    if geo.size.width < 710 {
                        Picker(tr("Раздел"),selection:$m.section) { ForEach(pages,id:\.self){ Text(tr($0)).tag($0) } }.pickerStyle(.menu).padding(.horizontal,16).padding(.vertical,8)
                        languagePicker.padding(.horizontal,16).padding(.bottom,8)
                        Divider()
                    }
                    ScrollView {
                        VStack(alignment:.leading,spacing:16) {
                            VStack(alignment:.leading,spacing:4) {
                                Text(m.section == pages[0] ? tr("Прошивка Pilot") : tr(m.section)).font(.system(size:26,weight:.semibold))
                                Text([tr("Выберите очки для сверки или файл BIN для установки."),tr("Проверьте подключение, версии и совместимость пакета."),tr("Сохраните доступные файлы и идентификаторы очков.")][pages.firstIndex(of:m.section) ?? 0]).foregroundColor(.secondary)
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
                                    Button(tr("Подробнее")){fullStatus = true}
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
            Button(tr("Отмена"),role:.cancel) {}
            if m.stock {
                Button(tr("Восстановить оригинал"),role:.destructive) { install() }
            } else {
                Button(m.installationLabel) { install() }
            }
        } message: {
            Text("\(m.modelName)\n\(m.bin?.lastPathComponent ?? "")\n\n" +
                 (m.stock ? tr("Оригинальная прошивка XREAL заменит текущую. Русский язык и Liquid Glass исчезнут.\n\n") : "") +
                 (m.row != nil ? tr("Это неофициальная сборка. ") + (m.neverTried ? tr("На XREAL 1S её ещё никто не запускал, очки могут не включиться. ") : "") + tr("Вернуть оригинал можно здесь же или на сайте XREAL.\n\n") : "") +
                 tr("Оставьте USB-кабель подключённым до завершения проверки."))
        }
    }
    private func install() {
        if m.canInstall { m.run("update",message:tr("Проверка перед записью…")) }
    }
    var languagePicker: some View {
        Picker(selection:$m.language) { ForEach(Language.names,id:\.0){ Text($0.1).tag($0.0) } } label: { Image(systemName:"globe").accessibilityLabel(tr("Язык")) }
            .pickerStyle(.menu).fixedSize().help(tr("Язык")).disabled(busy)
    }
    var deviceRow: some View {
        VStack(alignment:.leading,spacing:8) {
            Text(tr("Устройство")).font(.headline)
            HStack {
                Image(systemName:"eyeglasses").font(.title2).foregroundColor(accent).accessibilityHidden(true)
                VStack(alignment:.leading,spacing:3) {
                    Text(m.current != nil && !m.modelName.isEmpty ? m.modelName : m.current?.label ?? (m.devices.isEmpty ? tr("Очки не найдены") : tr("Выберите очки"))).fontWeight(.medium)
                    Text(m.current == nil ? tr("Подключите USB-кабель с передачей данных.") : (m.identity["sku"].map{"SKU " + $0} ?? "USB HID")).font(.caption).foregroundColor(.secondary).textSelection(.enabled)
                }
                Spacer()
                if !m.devices.isEmpty {
                    Menu(tr("Выбрать")) { ForEach(Array(m.devices.enumerated()),id:\.element.id) { i,d in Button("\(d.label) · №\(i+1)"){m.select(d)} } }.fixedSize().disabled(busy)
                }
                Button { m.refresh() } label:{Image(systemName:"arrow.clockwise")}.help(tr("Обновить список")).accessibilityLabel(tr("Обновить список")).keyboardShortcut("r").disabled(busy)
            }
            if let soc = m.identity["soc"], let pilot = m.identity["pilot"] {
                Text("SoC \(soc)  ·  Pilot \(pilot)").font(.caption).foregroundColor(.secondary).textSelection(.enabled)
            }
            if let dsp = m.identity["dsp"] {
                Text("DSP " + dsp).font(.caption).foregroundColor(.secondary).textSelection(.enabled)
            }
            if m.supportsInstalledCheck && m.section != pages[2] {
                HStack(spacing:12) {
                    Button(tr("Сверить файлы очков")){m.verifyInstalled()}.fixedSize().disabled(busy)
                    Text(tr("Чтение без записи. Выбирать файл не нужно."))
                        .font(.caption).foregroundColor(.secondary).fixedSize(horizontal:false,vertical:true)
                }
                if let check = m.installedCheck {
                    Label(check.status,systemImage:check.matched ? "checkmark.circle" : "exclamationmark.triangle")
                        .font(.callout).foregroundColor(check.matched ? accent : .primary)
                        .textSelection(.enabled).fixedSize(horizontal:false,vertical:true)
                }
            }
            if m.current != nil && !m.known && !busy && m.section != pages[2] {
                Button(tr("Перейти к сбору дампа")){m.section = pages[2]}
            }
        }
    }
    var firmware: some View {
        VStack(alignment:.leading,spacing:9) {
            Text(tr("Пакет")).font(.headline)
            HStack {
                Image(systemName:m.resources ? "doc.zipper" : "doc").font(.title2).foregroundColor(accent)
                VStack(alignment:.leading,spacing:3) {
                    Text(m.title.isEmpty ? tr("Файл не выбран") : tr(m.title)).fontWeight(.medium)
                    Text(m.bin?.lastPathComponent ?? tr("BIN для установки или ZIP для сравнения")).font(.caption).foregroundColor(.secondary).lineLimit(2).truncationMode(.middle).textSelection(.enabled)
                }
                Spacer()
                Button(tr("Выбрать файл…")){m.choose()}.fixedSize().disabled(busy).keyboardShortcut("o")
            }
            if m.bin != nil {
                Label(tr("Содержимое пакета проверено"),systemImage:"checkmark.circle").foregroundColor(accent).font(.caption)
                if !m.hint.isEmpty {
                    Label(m.hint,systemImage:"info.circle").font(.callout).foregroundColor(.secondary).fixedSize(horizontal:false,vertical:true)
                }
                if m.neverTried && m.compatible {
                    Label(tr("На XREAL 1S эту сборку ещё не запускали."),systemImage:"exclamationmark.triangle").font(.callout)
                }
                if m.current != nil && m.known && !m.compatible {
                    Label(m.mismatch,systemImage:"exclamationmark.triangle").font(.callout).fixedSize(horizontal:false,vertical:true)
                }
            }
            if m.offersOTA {
                HStack(spacing:12) {
                    Button { m.downloadOTA() } label: {
                        Label(tr("Скачать оригинал XREAL OTA"),systemImage:"arrow.down.circle")
                    }.fixedSize().disabled(busy)
                    Text(tr("Заводской Pilot 2.1 для One, One Pro и 1S. Только загрузка на Mac."))
                        .font(.caption).foregroundColor(.secondary).fixedSize(horizontal:false,vertical:true)
                }.padding(.top,4)
            }
            Label(tr("Закройте страницу обновления XREAL. Не отключайте очки до конца проверки."),systemImage:"cable.connector").foregroundColor(.secondary).font(.callout).padding(.top,4)
        }
    }
    var diagnostic: some View {
        VStack(alignment:.leading,spacing:8) {
            Text(tr("Отчёт")).font(.headline)
            if m.report.isEmpty { Text(tr("Нажмите «Проверить сейчас». Для проверки подключения файл не требуется.")).foregroundColor(.secondary) }
            else { Text(m.report).font(.system(.caption,design:.monospaced)).textSelection(.enabled).frame(maxWidth:.infinity,alignment:.leading) }
        }
    }
    var dump: some View {
        VStack(alignment:.leading,spacing:8) {
            Text(tr("Содержимое дампа")).font(.headline)
            Text(tr("Версии SoC, DSP и Pilot, исходные байты SKU и файлы, доступные через протокол экспорта XREAL."))
            Text(tr("Можно выбрать новый PID или неизвестный SKU. В папке появятся report.json, архивы и извлечённые файлы. Полнота зависит от устройства. Дамп может содержать идентификаторы и настройки.")).foregroundColor(.secondary)
            if let folder = m.folder { Button(tr("Показать папку в Finder")){ NSWorkspace.shared.activateFileViewerSelecting([folder]) } }
        }
    }
    @ViewBuilder var footer: some View {
        if m.section == pages[0] {
            Button(m.resources ? tr("Сравнить с очками") : tr("Проверить без записи")) {
                m.run("verify",message:m.resources ? tr("Сравнение файлов с очками…") : tr("Проверка установленных файлов…"))
            }.disabled(!m.ready || m.restoreOnly)
            Spacer()
            Button(m.installationLabel){confirm=true}.buttonStyle(Primary()).disabled(!m.canInstall)
        } else if m.section == pages[1] {
            Menu(tr("Отчёт")) {
                Button(tr("Скопировать")){let p = NSPasteboard.general;p.clearContents();p.setString(m.report,forType:.string)}
                Button(tr("Сохранить TXT…")){m.saveReport()}
            }.fixedSize().disabled(m.report.isEmpty || busy)
            Spacer()
            Button(tr("Проверить сейчас")){m.diagnostic()}.buttonStyle(Primary()).disabled(busy)
        } else {
            if m.activity == "dump" {Button(tr("Остановить")){m.stop()}.disabled(!m.canStop)}
            Spacer()
            Button(tr("Сохранить дамп…")){m.dump()}.buttonStyle(Primary()).disabled(busy || m.current == nil)
        }
    }
}
