import Compression
import CryptoKit
import Foundation
import zlib

typealias Object = [String: Any]

/// A refusal or a failed check, with text for the window.
struct Failure: LocalizedError {
    let text: String
    init(_ text: String) { self.text = text }
    var errorDescription: String? { text }
}

func sha256(_ bytes: [UInt8]) -> String {
    bytes.withUnsafeBytes { SHA256.hash(data: $0) }.map { String(format: "%02x", $0) }.joined()
}

func crc(_ bytes: UnsafeRawBufferPointer) -> UInt32 {
    var value = crc32(0, nil, 0), offset = 0
    while offset < bytes.count {
        let n = min(bytes.count - offset, 1 << 30)
        value = crc32(value, bytes.baseAddress!.advanced(by: offset).assumingMemoryBound(to: UInt8.self), uInt(n))
        offset += n
    }
    return UInt32(truncatingIfNeeded: value)
}

extension Array where Element == UInt8 {
    func u16(_ i: Int) -> Int { Int(self[i]) | Int(self[i+1]) << 8 }
    func u32(_ i: Int) -> Int { u16(i) | u16(i+2) << 16 }
    func u64(_ i: Int) -> UInt64 { UInt64(u32(i)) | UInt64(u32(i+4)) << 32 }
    func text(_ range: Range<Int>) -> String? { String(bytes: self[range], encoding: .utf8) }
}

/// Small ZIP reader: stored and deflated entries under 4 GB, no encryption.
/// Names, limits and entry types are checked by the caller before unpacking.
final class Archive {
    struct Entry {
        let name: String
        let size: Int, packed: Int
        let crc: UInt32
        let method: Int, flags: Int, mode: Int, offset: Int
        var isDirectory: Bool { name.hasSuffix("/") }
        var base: String { String(name.split(separator: "/", omittingEmptySubsequences: false).last ?? "") }
    }
    let bytes: [UInt8]
    private(set) var entries = [Entry]()
    private static var broken: Failure { Failure(tr("Архив повреждён.")) }

    init(_ bytes: [UInt8]) throws {
        self.bytes = bytes
        guard bytes.count >= 22 else { throw Archive.broken }
        var end = bytes.count - 22
        let last = max(0, bytes.count - 22 - 65535)
        while !(bytes.u32(end) == 0x06054b50 && end + 22 + bytes.u16(end+20) == bytes.count) {
            end -= 1
            if end < last { throw Archive.broken }
        }
        let count = bytes.u16(end+10), size = bytes.u32(end+12), start = bytes.u32(end+16)
        // The glasses add ZIP64 end records (56 + 20 bytes) even to small files;
        // the ordinary fields still hold the real values.
        let gap = end - start - size
        guard bytes.u16(end+4) == 0, bytes.u16(end+8) == count,
              gap == 0 || (gap == 76 && bytes.u32(start+size) == 0x06064b50 && bytes.u32(start+size+56) == 0x07064b50) else { throw Archive.broken }
        end = start + size
        var at = start
        for _ in 0..<count {
            guard at + 46 <= end, bytes.u32(at) == 0x02014b50 else { throw Archive.broken }
            let n = bytes.u16(at+28), next = at + 46 + n + bytes.u16(at+30) + bytes.u16(at+32)
            guard next <= end, let name = bytes.text(at+46..<at+46+n), !name.contains("\0") else { throw Archive.broken }
            entries.append(Entry(name: name, size: bytes.u32(at+24), packed: bytes.u32(at+20), crc: UInt32(bytes.u32(at+16)),
                                 method: bytes.u16(at+10), flags: bytes.u16(at+8), mode: bytes.u32(at+38) >> 16, offset: bytes.u32(at+42)))
            at = next
        }
        guard at == end else { throw Archive.broken }
    }
    var files: [Entry] { entries.filter { !$0.isDirectory } }

    func read(_ name: String) throws -> [UInt8] {
        let found = files.filter { $0.name == name }
        guard found.count == 1 else { throw Failure(tr("В архиве нет файла ") + name) }
        return try read(found[0])
    }
    func read(_ e: Entry) throws -> [UInt8] {
        guard e.flags & 1 == 0, e.offset + 30 <= bytes.count, bytes.u32(e.offset) == 0x04034b50 else { throw Archive.broken }
        let n = bytes.u16(e.offset+26), start = e.offset + 30 + n + bytes.u16(e.offset+28)
        guard start + e.packed <= bytes.count, bytes.text(e.offset+30..<e.offset+30+n) == e.name else { throw Archive.broken }
        let out: [UInt8]
        switch e.method {
        case 0:
            guard e.size == e.packed else { throw Archive.broken }
            out = Array(bytes[start..<start+e.packed])
        case 8:
            // One spare byte shows a stream longer than it claims.
            out = bytes.withUnsafeBufferPointer { source in
                [UInt8](unsafeUninitializedCapacity: e.size + 1) { target, made in
                    made = compression_decode_buffer(target.baseAddress!, e.size + 1, source.baseAddress! + start, e.packed, nil, COMPRESSION_ZLIB)
                }
            }
        default: throw Failure(tr("Неподдерживаемый метод сжатия в архиве."))
        }
        guard out.count == e.size, out.withUnsafeBytes({ crc($0) }) == e.crc else { throw Archive.broken }
        return out
    }
}
