import Foundation
import IOKit
import IOKit.hid

/// Broken cable, restart, no answer. Only these may be retried, and only while reading.
struct LinkError: LocalizedError {
    let text: String
    init(_ text: String) { self.text = text }
    var errorDescription: String? { text }
}
struct Glasses: Equatable {
    let id: String          // changes with every connection
    let pid: Int
    let name: String
    let serial: String?
}
struct Reply { let status: Int, payload: [UInt8] }

enum Command: Int {
    case deviceID = 21, dsp = 24, soc = 38, sku = 204, exportStart = 207, exportPart = 208, exportEnd = 209, pilot = 4627
    case begin = 4628, chunk = 4629, finish = 4630
    var writes: Bool { rawValue >= Command.begin.rawValue }
}
/// XREAL's public OTA protocol: 512-byte report, CRC32 over the part after it.
enum Frame {
    static let chunk = 490
    static func encode(_ command: Int, _ payload: [UInt8]) -> [UInt8] {
        precondition(payload.count <= chunk)
        var f = [UInt8](repeating: 0, count: 512)
        f[0] = 0xfd
        let n = 17 + payload.count
        f[5] = UInt8(n & 255); f[6] = UInt8(n >> 8)
        f[15] = UInt8(command & 255); f[16] = UInt8(command >> 8)
        f.replaceSubrange(22..<22+payload.count, with: payload)
        let sum = f[5..<22+payload.count].withUnsafeBytes { crc($0) }
        for i in 0..<4 { f[1+i] = UInt8(sum >> (8*i) & 255) }
        return f
    }
    /// nil: a report of another kind, keep waiting.
    static func decode(_ raw: [UInt8], _ command: Int) throws -> Reply? {
        let d = raw.starts(with: [0, 0xfd]) ? Array(raw.dropFirst()) : raw
        guard d.count >= 23, d[0] == 0xfd, d.u16(15) == command else { return nil }
        let n = d.u16(5)
        guard n >= 18, n + 5 <= d.count else { throw Failure(tr("Неверная длина ответа очков.")) }
        guard Int(d[5..<5+n].withUnsafeBytes { crc($0) }) == d.u32(1) else { throw Failure(tr("Неверная контрольная сумма ответа очков.")) }
        return Reply(status: Int(d[22]), payload: Array(d[23..<5+n]))
    }
}

protocol Bus {
    func list() -> [Glasses]
    func open(_ g: Glasses, writing: Bool) throws -> Link
}
class Link {
    let glasses: Glasses
    let writing: Bool
    init(_ g: Glasses, writing: Bool) { glasses = g; self.writing = writing }
    func exchange(_ command: Int, _ payload: [UInt8], _ timeout: Double) throws -> Reply { fatalError() }
    func close() {}

    final func query(_ c: Command, _ payload: [UInt8] = [], timeout: Double = 16) throws -> Reply {
        guard writing || !c.writes else { throw Failure(tr("Команда записи запрещена при чтении.")) }
        return try exchange(c.rawValue, payload, timeout)
    }
    @discardableResult
    final func checked(_ c: Command, _ payload: [UInt8] = [], timeout: Double = 16) throws -> [UInt8] {
        let r = try query(c, payload, timeout: timeout)
        guard r.status == 0 else { throw Failure(tr("Очки отклонили команду %1: код %2.", "\(c.rawValue)", "\(r.status)")) }
        return r.payload
    }
    final func text(_ c: Command, _ payload: [UInt8] = []) throws -> String { Link.string(try checked(c, payload)) }
    static func string(_ raw: [UInt8]) -> String {
        String(decoding: raw.prefix(raw.lastIndex { $0 != 0 }.map { $0 + 1 } ?? 0), as: UTF8.self)
    }
    /// The SKU may come as ASCII or UTF-16. Anything that is not exactly X + 7 digits stays raw.
    static func sku(_ raw: [UInt8]) -> String {
        let bom = raw.starts(with: [0xff, 0xfe]) || raw.starts(with: [0xfe, 0xff])
        for e in bom ? [String.Encoding.utf16] : [.ascii, .utf16LittleEndian, .utf16BigEndian] {
            guard let s = String(bytes: raw, encoding: e) else { continue }
            let t = s.replacingOccurrences(of: "\0+$", with: "", options: .regularExpression)
            if t.range(of: "^X[0-9]{7}$", options: .regularExpression) != nil { return t }
        }
        return string(raw)
    }
    /// The glasses answer with a ZIP of the file or folder.
    final func export(_ path: String, limit: Int) throws -> (start: Int, finish: Int?, data: [UInt8]) {
        let start = try query(.exportStart, Array(path.utf8), timeout: 180)
        guard start.status == 0 else { return (start.status, nil, []) }
        var data = [UInt8](), problem: Error?
        do {
            if start.payload.count >= 8 {
                guard start.payload.u32(4) <= limit else { throw Failure(tr("Файл на очках больше допустимого.")) }
                data.reserveCapacity(start.payload.u32(4))
            }
            let deadline = Date(timeIntervalSinceNow: max(45, Double(limit) / 20000))
            while true {
                guard Date() < deadline else { throw LinkError(tr("Чтение файла с очков заняло слишком много времени.")) }
                let part = try query(.exportPart, timeout: 4)
                guard part.status == 0 || part.status == 250 else { throw LinkError(tr("Чтение файла прервано: код %1.", "\(part.status)")) }
                data += part.payload
                guard data.count <= limit else { throw Failure(tr("Файл на очках больше допустимого.")) }
                if part.status == 0 { break }
            }
        } catch { problem = error }
        do {
            let end = try query(.exportEnd, timeout: 4).status
            if let problem = problem { throw problem }
            return (0, end, data)
        } catch { throw problem ?? error }
    }
    /// One file, out of its ZIP.
    final func file(_ path: String, limit: Int = Limit.file) throws -> [UInt8] {
        let r = try export(path, limit: limit)
        guard r.start == 0, r.finish == 0 else { throw Failure(tr("Не удалось прочитать файл с очков: ") + path) }
        let archive = try Archive(r.data), name = String(path.split(separator: "/").last!)
        let found = archive.files.filter { $0.base == name }
        guard found.count == 1, found[0].size <= limit else { throw Failure(tr("Неожиданный ответ при чтении ") + path) }
        return try archive.read(found[0])
    }
}

struct USB: Bus {
    static let vendor = 0x3318
    func list() -> [Glasses] {
        let manager = IOHIDManagerCreate(kCFAllocatorDefault, IOOptionBits(kIOHIDOptionsTypeNone))
        IOHIDManagerSetDeviceMatching(manager, [kIOHIDVendorIDKey: USB.vendor] as CFDictionary)
        let found = IOHIDManagerCopyDevices(manager) as? Set<IOHIDDevice> ?? []
        return found.compactMap { d in
            func get(_ k: String) -> Any? { IOHIDDeviceGetProperty(d, k as CFString) }
            let service = IOHIDDeviceGetService(d)
            var entry: UInt64 = 0
            let pages = (get(kIOHIDDeviceUsagePairsKey) as? [Object])?.compactMap { $0[kIOHIDDeviceUsagePageKey] as? Int } ?? []
            let number = IORegistryEntrySearchCFProperty(service, kIOServicePlane, "bInterfaceNumber" as CFString, nil,
                                                         IOOptionBits(kIORegistryIterateRecursively | kIORegistryIterateParents)) as? Int
            guard number == 0, pages.contains(0xff00) || get(kIOHIDPrimaryUsagePageKey) as? Int == 0xff00,
                  let pid = get(kIOHIDProductIDKey) as? Int, IORegistryEntryGetRegistryEntryID(service, &entry) == KERN_SUCCESS else { return nil }
            let serial = get(kIOHIDSerialNumberKey) as? String
            return Glasses(id: String(entry, radix: 16), pid: pid, name: get(kIOHIDProductKey) as? String ?? "XREAL",
                           serial: serial?.isEmpty == false ? serial : nil)
        }.sorted { $0.id < $1.id }
    }
    func open(_ g: Glasses, writing: Bool) throws -> Link {
        guard let now = list().first(where: { $0.id == g.id }), let entry = UInt64(g.id, radix: 16) else { throw LinkError(tr("Выбранные очки отключены. Подключите их и обновите список.")) }
        guard now == g else { throw Failure(tr("Подключены другие очки. Выберите очки заново.")) }
        let service = IOServiceGetMatchingService(kIOMainPortDefault, IORegistryEntryIDMatching(entry))
        guard service != 0 else { throw LinkError(tr("Очки отключились.")) }
        defer { IOObjectRelease(service) }
        return try HIDLink(g, service, writing: writing)
    }
}

/// Used from the thread that opened it: reports arrive through its run loop.
final class HIDLink: Link {
    private let device: IOHIDDevice
    private let buffer: UnsafeMutablePointer<UInt8>
    private let size: Int
    private var queue = [[UInt8]]()
    private var gone = false, closed = false
    private let loop = CFRunLoopGetCurrent()!
    private static let mode = CFRunLoopMode("local.xreal.hid" as CFString)

    init(_ g: Glasses, _ service: io_service_t, writing: Bool) throws {
        guard let d = IOHIDDeviceCreate(kCFAllocatorDefault, service) else { throw LinkError(tr("Не удалось открыть очки.")) }
        device = d
        size = max(2048, IOHIDDeviceGetProperty(d, kIOHIDMaxInputReportSizeKey as CFString) as? Int ?? 0)
        buffer = .allocate(capacity: size)
        super.init(g, writing: writing)
        // Exclusive, so that XREAL's web page cannot talk over us.
        let code = IOHIDDeviceOpen(d, IOOptionBits(kIOHIDOptionsTypeSeizeDevice))
        guard code == kIOReturnSuccess else {
            closed = true; buffer.deallocate()
            throw LinkError(tr("Очки заняты другой программой. Закройте страницу обновления XREAL. Код %1.", "\(String(UInt32(bitPattern: code), radix: 16))"))
        }
        let me = Unmanaged.passUnretained(self).toOpaque()
        IOHIDDeviceRegisterInputReportCallback(d, buffer, size, { me, _, _, _, _, bytes, n in
            Unmanaged<HIDLink>.fromOpaque(me!).takeUnretainedValue().queue.append(Array(UnsafeBufferPointer(start: bytes, count: n)))
        }, me)
        IOHIDDeviceRegisterRemovalCallback(d, { me, _, _ in Unmanaged<HIDLink>.fromOpaque(me!).takeUnretainedValue().gone = true }, me)
        IOHIDDeviceScheduleWithRunLoop(d, loop, HIDLink.mode.rawValue)
    }
    override func exchange(_ command: Int, _ payload: [UInt8], _ timeout: Double) throws -> Reply {
        guard !closed, !gone else { throw LinkError(tr("Очки отключились.")) }
        queue.removeAll(keepingCapacity: true)
        let frame = Frame.encode(command, payload)
        let code = IOHIDDeviceSetReport(device, kIOHIDReportTypeOutput, 0, frame, frame.count)
        guard code == kIOReturnSuccess else { throw LinkError(tr("Очки не приняли команду %1. Код %2.", "\(command)", "\(String(UInt32(bitPattern: code), radix: 16))")) }
        let deadline = CFAbsoluteTimeGetCurrent() + timeout
        while true {
            while !queue.isEmpty { if let r = try Frame.decode(queue.removeFirst(), command) { return r } }
            let left = deadline - CFAbsoluteTimeGetCurrent()
            guard !gone else { throw LinkError(tr("Очки отключились.")) }
            guard left > 0 else { throw LinkError(tr("Очки не ответили на команду %1.", "\(command)")) }
            CFRunLoopRunInMode(HIDLink.mode, left, true)
        }
    }
    override func close() {
        guard !closed else { return }
        closed = true
        IOHIDDeviceRegisterInputReportCallback(device, buffer, size, nil, nil)
        IOHIDDeviceRegisterRemovalCallback(device, nil, nil)
        IOHIDDeviceUnscheduleFromRunLoop(device, loop, HIDLink.mode.rawValue)
        if !gone { IOHIDDeviceClose(device, IOOptionBits(kIOHIDOptionsTypeNone)) }
        buffer.deallocate()
    }
    deinit { close() }
}
