#if FechaObjetivo
import Foundation
import Observation

/// Plugin de datos para O2 (Fecha objetivo).
@Observable
final class DueDateViewModel: DataPlugin {
    let name = "Fecha objetivo"

    var dueDates: [UUID: Date] = [:] {
        didSet { save() }
    }

    @ObservationIgnored private let storageProvider: DueDateStorageProvider
    @ObservationIgnored private var loaded = false
    @ObservationIgnored let config: AppConfig

    // MARK: - Sesión 11: lo que usa el registro al cargar el manifiesto

    static var category: PluginCategory { .planning }

    /// El registro crea el plugin a partir de su tipo: guarda sus datos donde siempre.
    convenience init(context: PluginContext) {
        self.init(config: context.config)
    }

    init(config: AppConfig, storageProvider: DueDateStorageProvider = JSONDueDateStorageProvider()) {
    self.config = config
    self.storageProvider = storageProvider
    _Concurrency.Task { await loadDueDates() }
}

    func loadDueDates() async {
        guard !loaded else { return }
        loaded = true
        do {
            let list = try await storageProvider.loadDueDates()
            dueDates = Dictionary(uniqueKeysWithValues: list.map { ($0.bookId, $0.date) })
        } catch {
            print("No se han cargado fechas objetivo: \(error)")
        }
    }

    func dueDate(for bookId: UUID) -> Date? {
        dueDates[bookId]
    }

    func setDueDate(_ date: Date?, for bookId: UUID) {
        dueDates[bookId] = date
    }

    // MARK: - DataPlugin

    func willDeleteBook(_ book: Book) {
        guard dueDates[book.id] != nil else { return }
        dueDates.removeValue(forKey: book.id)
        print("\(name): borrada la fecha objetivo de «\(book.title)»")
    }

    func didDeleteBook(id: UUID) {
        print("\(name): el libro \(id) ya no existe")
    }

    private func save() {
        let items = dueDates.map { BookDueDate(bookId: $0.key, date: $0.value) }
        _Concurrency.Task {
            do {
                try await storageProvider.saveDueDates(items)
            } catch {
                print("No se han guardado las fechas objetivo: \(error)")
            }
        }
    }
}
#endif