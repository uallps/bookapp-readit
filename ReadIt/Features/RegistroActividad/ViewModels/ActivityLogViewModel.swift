#if RegistroActividad
import Foundation
import Observation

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
