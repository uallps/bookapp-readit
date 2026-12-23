#if Progreso
import Foundation
import Observation

/// Modelo de datos independiente para F1 (Progreso)
struct BookProgress: Codable {
    let bookId: UUID
    var currentPage: Int
    var totalPages: Int

    /// El porcentaje solo tiene sentido con un total válido: mayor que cero y no menor que la
    /// página actual. Si no, no se muestra (la guía de la presentación lo pide así).
    var hasValidTotal: Bool {
        totalPages > 0 && currentPage >= 0 && currentPage <= totalPages
    }

    var percentage: Double {
        guard hasValidTotal else { return 0 }
        return Double(currentPage) / Double(totalPages)
    }
}

/// Plugin de progreso de lectura. Como plugin de datos (S7) guarda y limpia su JSON;
/// como plugin de vista (S8, ver ProgressViewPlugin.swift) aporta fila, detalle y ajuste.
@Observable
final class ProgressViewModel: DataPlugin {
    let name = "Progreso de lectura"

    /// Cada cambio en los progresos se guarda automáticamente en book-progress.json
    var progresses: [UUID: BookProgress] = [:] {
        didSet { save() }
    }

    /// La configuración: dice si el plugin está activo y la edita su interruptor de Ajustes.
    @ObservationIgnored let config: AppConfig
    @ObservationIgnored private let storageProvider: ProgressStorageProvider
    @ObservationIgnored private var loaded = false

    // MARK: - Sesión 11: lo que usa el registro al cargar el manifiesto

    static var category: PluginCategory { .bookDetails }

    /// El registro crea el plugin a partir de su tipo: guarda sus datos donde siempre.
    convenience init(context: PluginContext) {
        self.init(config: context.config)
    }

    init(config: AppConfig, storageProvider: ProgressStorageProvider = JSONProgressStorageProvider()) {
        self.config = config
        self.storageProvider = storageProvider
        _Concurrency.Task { await loadProgresses() }
    }

    func loadProgresses() async {
        guard !loaded else { return }
        loaded = true
        do {
            let list = try await storageProvider.loadProgresses()
            progresses = Dictionary(uniqueKeysWithValues: list.map { ($0.bookId, $0) })
        } catch {
            print("No se han cargado progresos: \(error)")
        }
    }

    func updateProgress(bookId: UUID, current: Int, total: Int) {
        progresses[bookId] = BookProgress(bookId: bookId, currentPage: current, totalPages: total)
    }

    func getProgress(bookId: UUID) -> BookProgress? {
        return progresses[bookId]
    }

    // MARK: - DataPlugin

    func willDeleteBook(_ book: Book) {
        guard progresses[book.id] != nil else { return }
        progresses.removeValue(forKey: book.id)
        print("\(name): borrado el progreso de «\(book.title)»")
    }

    func didDeleteBook(id: UUID) {
        print("\(name): el libro \(id) ya no existe")
    }

    private func save() {
        let items = Array(progresses.values)
        _Concurrency.Task {
            do {
                try await storageProvider.saveProgresses(items)
            } catch {
                print("No se han guardado los progresos: \(error)")
            }
        }
    }
}
#endif