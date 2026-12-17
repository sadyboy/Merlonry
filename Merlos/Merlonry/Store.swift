import SwiftUI

/// Everything the app remembers. It never leaves the device.
final class Store: ObservableObject {
    static let shared = Store()

    private struct Saved: Codable {
        var seals: [String: Int] = [:]
        var stones = 0
        var perfect = 0
        var lessons: Set<String> = []
        var name = ""
        var mark: [[Int]] = []
        var sound = true
        var introSeen = false
    }

    @Published private var saved: Saved {
        didSet {
            if let data = try? JSONEncoder().encode(saved) { UserDefaults.standard.set(data, forKey: "merlonry") }
        }
    }

    private init() {
        if let data = UserDefaults.standard.data(forKey: "merlonry"), let old = try? JSONDecoder().decode(Saved.self, from: data) {
            saved = old
        } else {
            saved = Saved()
        }
    }

    var name: String { get { saved.name } set { saved.name = String(newValue.prefix(18)) } }
    var mark: [[Int]] { get { saved.mark } set { saved.mark = newValue } }
    var sound: Bool { get { saved.sound } set { saved.sound = newValue } }
    var introSeen: Bool { get { saved.introSeen } set { saved.introSeen = newValue } }
    var stones: Int { saved.stones }
    var perfect: Int { saved.perfect }
    var lessonsDone: Int { saved.lessons.count }

    private func key(_ fort: Fort, _ fine: Bool) -> String { fort.id + (fine ? ".fine" : ".rough") }
    func seals(_ fort: Fort, fine: Bool) -> Int { saved.seals[key(fort, fine)] ?? 0 }
    func isBuilt(_ fort: Fort) -> Bool { seals(fort, fine: false) > 0 }
    func isOpen(_ index: Int) -> Bool { index == 0 || isBuilt(Fort.all[index - 1]) }
    var built: Int { Fort.all.filter { isBuilt($0) }.count }
    var totalSeals: Int { saved.seals.values.reduce(0, +) }

    func finishBuild(_ fort: Fort, fine: Bool, seals: Int, stones: Int) {
        var copy = saved
        copy.seals[key(fort, fine)] = max(seals, copy.seals[key(fort, fine)] ?? 0)
        copy.stones += stones
        if seals == 3 { copy.perfect += 1 }
        saved = copy
    }

    func isDone(_ lesson: Lesson) -> Bool { saved.lessons.contains(lesson.id) }
    func finish(_ lesson: Lesson) { saved.lessons.insert(lesson.id) }

    var rank: String {
        switch totalSeals {
        case ..<6: return "Apprentice"
        case ..<18: return "Journeyman"
        case ..<36: return "Stone setter"
        case ..<54: return "Master mason"
        default: return "Master of works"
        }
    }

    /// Clears progress but keeps the name, the mark and the sound setting.
    func reset() {
        var fresh = Saved()
        fresh.name = saved.name
        fresh.mark = saved.mark
        fresh.sound = saved.sound
        fresh.introSeen = true
        saved = fresh
    }
}

/// Paste your Cloudflare address here before release, for example "https://merlonry.pages.dev".
/// While it is empty, the Privacy and Support links in the profile stay hidden.
enum Links {
    static let site = ""
    static var privacy: URL? { site.isEmpty ? nil : URL(string: site + "/privacy") }
    static var support: URL? { site.isEmpty ? nil : URL(string: site + "/support") }
}
