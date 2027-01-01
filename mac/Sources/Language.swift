import Foundation

/// Interface language. Russian is the source text; strings.json holds the rest in the order below.
/// A string without a full set of translations carries English only.
enum Language {
    static let names = [("en", "English"), ("ru", "Русский"), ("zh", "简体中文"), ("ja", "日本語"), ("ko", "한국어"),
                        ("de", "Deutsch"), ("fr", "Français"), ("es", "Español"), ("it", "Italiano"), ("pl", "Polski"), ("cs", "Čeština")]
    static let columns = ["en", "zh", "ja", "ko", "de", "fr", "es", "it", "pl", "cs"]
    private static let lock = NSLock()
    private static var value = initial()
    /// Read from the working thread as well as the window.
    static var code: String {
        get { lock.lock(); defer { lock.unlock() }; return value }
        set { lock.lock(); value = newValue; lock.unlock(); UserDefaults.standard.set(newValue, forKey: "language") }
    }
    private static func initial() -> String {
        let known = names.map { $0.0 }
        let wanted = [ProcessInfo.processInfo.environment["XREAL_LANG"], UserDefaults.standard.string(forKey: "language")].compactMap { $0 }
            + Locale.preferredLanguages.map { String($0.prefix(2)) }
        return wanted.first { known.contains($0) } ?? "en"
    }
    static let table: [String: [String]] = {
        let here = Bundle.main.url(forResource: "strings", withExtension: "json") ?? ProcessInfo.processInfo.environment["XREAL_CATALOG"]
            .map { URL(fileURLWithPath: $0).deletingLastPathComponent().appendingPathComponent("strings.json") }
        guard let url = here, let data = try? Data(contentsOf: url),
              let all = try? JSONDecoder().decode([String: [String]].self, from: data) else { fatalError("strings.json") }
        return all
    }()
}

/// The text in the chosen language, with %1, %2… replaced by the arguments.
func tr(_ key: String, _ args: String...) -> String {
    let code = Language.code
    var text = key
    if code != "ru", let row = Language.table[key] {
        let i = Language.columns.firstIndex(of: code) ?? 0
        text = row[i < row.count ? i : 0]
    }
    // Last first, so that an argument containing %1 is left alone.
    let parts = text.components(separatedBy: "%")
    if args.isEmpty || parts.count == 1 { return text }
    return parts.dropFirst().reduce(parts[0]) { out, part in
        if let n = part.first?.wholeNumberValue, n >= 1, n <= args.count { return out + args[n - 1] + part.dropFirst() }
        return out + "%" + part
    }
}
