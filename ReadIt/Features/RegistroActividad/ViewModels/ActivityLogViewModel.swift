#if RegistroActividad
import Foundation
import Observation

struct ActivityCalendarWeek: Identifiable {
    let id: Int
    /// 7 posiciones (Lunes..Domingo); `nil` para huecos fuera del mes.
    let days: [Int?]
}

@Observable
final class ActivityLogViewModel: DataPlugin {
    let name = "Registro de actividad"

    private(set) var entries: [ActivityEntry] = [] {
        didSet {
            guard !isRestoring else { return }
            save()
        }
    }

    /// Lo que se está escribiendo en «Registro de actividad» del detalle (no se guarda en disco).
    // @ObservationIgnored: escribir no redibuja el detalle. Si lo redibujara, en GTK el scroll
    // volvería arriba del todo con cada letra. Se redibuja al pulsar el botón (cambian los datos).
    @ObservationIgnored var detailDraft = ""

    @ObservationIgnored let config: AppConfig
    @ObservationIgnored private let storageProvider: ActivityLogStorageProvider
    @ObservationIgnored private var loaded = false
    @ObservationIgnored private var isRestoring = false

    // MARK: - Sesión 11: lo que usa el registro al cargar el manifiesto

    static var category: PluginCategory { .habitsAndMetrics }

    /// El registro crea el plugin a partir de su tipo: guarda sus datos donde siempre.
    convenience init(context: PluginContext) {
        self.init(config: context.config)
    }

    init(config: AppConfig, storageProvider: ActivityLogStorageProvider = JSONActivityLogStorageProvider()) {
        self.config = config
        self.storageProvider = storageProvider
        _Concurrency.Task { await load() }
    }

    func load() async {
        guard !loaded else { return }
        loaded = true
        do {
            let stored = try await storageProvider.loadEntries()
            isRestoring = true
            entries = stored.sorted { $0.date > $1.date }
            isRestoring = false
        } catch {
            isRestoring = false
            print("No se ha cargado el registro de actividad: \(error)")
        }
    }

    func allEntries() -> [ActivityEntry] {
        entries.sorted { $0.date > $1.date }
    }

    func entries(for bookId: UUID) -> [ActivityEntry] {
        entries
            .filter { $0.bookId == bookId }
            .sorted { $0.date > $1.date }
    }

    func addEntry(for bookId: UUID, note: String, date: Date = Date()) {
        let trimmed = note.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        var updated = entries
        updated.insert(ActivityEntry(bookId: bookId, date: date, note: trimmed), at: 0)
        entries = updated
    }

    func removeEntry(id: UUID) {
        entries = entries.filter { $0.id != id }
    }

    var activeDaysCount: Int {
        let calendar = Calendar.current
        let uniqueDays = Set(entries.map { calendar.startOfDay(for: $0.date) })
        return uniqueDays.count
    }

    var currentStreakDays: Int {
        let calendar = Calendar.current
        let activeDays = Set(entries.map { calendar.startOfDay(for: $0.date) })
        let today = calendar.startOfDay(for: Date())
        guard let yesterday = calendar.date(byAdding: .day, value: -1, to: today) else {
            return activeDays.contains(today) ? 1 : 0
        }

        var cursor: Date
        if activeDays.contains(today) {
            cursor = today
        } else if activeDays.contains(yesterday) {
            cursor = yesterday
        } else {
            return 0
        }

        var streak = 0
        while activeDays.contains(cursor) {
            streak += 1
            guard let previous = calendar.date(byAdding: .day, value: -1, to: cursor) else { break }
            cursor = previous
        }
        return streak
    }

    func activeDaysInMonth(for referenceDate: Date = Date()) -> Set<Int> {
        let calendar = Calendar.current
        let target = calendar.dateComponents([.year, .month], from: referenceDate)
        var result: Set<Int> = []
        for entry in entries {
            let comps = calendar.dateComponents([.year, .month, .day], from: entry.date)
            if comps.year == target.year && comps.month == target.month, let day = comps.day {
                result.insert(day)
            }
        }
        return result
    }

    func monthTitle(for referenceDate: Date = Date()) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "es_ES")
        formatter.dateFormat = "LLLL yyyy"
        let raw = formatter.string(from: referenceDate)
        guard let first = raw.first else { return raw }
        return first.uppercased() + raw.dropFirst()
    }

    func monthWeeks(for referenceDate: Date = Date()) -> [ActivityCalendarWeek] {
        let calendar = Calendar.current
        let comps = calendar.dateComponents([.year, .month], from: referenceDate)
        guard let firstOfMonth = calendar.date(from: comps),
              let dayRange = calendar.range(of: .day, in: .month, for: firstOfMonth)
        else { return [] }

        let weekday = calendar.component(.weekday, from: firstOfMonth)
        let leadingEmpty = (weekday + 5) % 7
        var cells: [Int?] = Array(repeating: nil, count: leadingEmpty)
        cells.append(contentsOf: dayRange.map { Optional($0) })
        while cells.count % 7 != 0 {
            cells.append(nil)
        }

        return stride(from: 0, to: cells.count, by: 7).enumerated().map { index, start in
            ActivityCalendarWeek(id: index, days: Array(cells[start..<start + 7]))
        }
    }

    func dayNumber(for referenceDate: Date = Date()) -> Int {
        Calendar.current.component(.day, from: referenceDate)
    }

    func monthName(for referenceDate: Date = Date()) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "es_ES")
        formatter.dateFormat = "LLLL"
        return formatter.string(from: referenceDate).lowercased()
    }

    func entries(onDay day: Int, in referenceDate: Date = Date()) -> [ActivityEntry] {
        let calendar = Calendar.current
        let target = calendar.dateComponents([.year, .month], from: referenceDate)
        return entries
            .filter { entry in
                let comps = calendar.dateComponents([.year, .month, .day], from: entry.date)
                return comps.year == target.year && comps.month == target.month && comps.day == day
            }
            .sorted { $0.date > $1.date }
    }

    // MARK: - DataPlugin

    func willDeleteBook(_ book: Book) {
        let hadEntries = entries.contains { $0.bookId == book.id }
        if hadEntries {
            entries = entries.filter { $0.bookId != book.id }
        }
        print("\(name): eliminada actividad de «\(book.title)»")
    }

    func didDeleteBook(id: UUID) {
        print("\(name): el libro \(id) ya no existe")
    }

    private func save() {
        let snapshot = entries
        _Concurrency.Task {
            do {
                try await storageProvider.saveEntries(snapshot)
            } catch {
                print("No se ha guardado el registro de actividad: \(error)")
            }
        }
    }
}
#endif
