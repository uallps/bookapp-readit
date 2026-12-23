#if RetoAnual
import Foundation
import Observation

@Observable
final class AnnualChallengeViewModel: DataPlugin {
    let name = "Reto anual"

    private(set) var challenge: AnnualChallenge = .defaultChallenge {
        didSet {
            guard !isRestoring else { return }
            save()
        }
    }

    private(set) var books: [Book] = []

    @ObservationIgnored let config: AppConfig
    @ObservationIgnored private let storageProvider: AnnualChallengeStorageProvider
    @ObservationIgnored private var loaded = false
    @ObservationIgnored private var isRestoring = false

    // MARK: - Sesión 11: lo que usa el registro al cargar el manifiesto

    static var category: PluginCategory { .habitsAndMetrics }

    /// El registro crea el plugin a partir de su tipo: guarda sus datos donde siempre.
    convenience init(context: PluginContext) {
        self.init(config: context.config)
    }

    init(config: AppConfig, storageProvider: AnnualChallengeStorageProvider = JSONAnnualChallengeStorageProvider()) {
        self.config = config
        self.storageProvider = storageProvider
        _Concurrency.Task { await load() }
    }

    func load() async {
        guard !loaded else { return }
        loaded = true
        do {
            let stored = try await storageProvider.loadChallenge()
            isRestoring = true
            challenge = stored
            isRestoring = false
        } catch {
            isRestoring = false
            print("No se ha cargado el reto anual: \(error)")
        }
    }

    func refreshBooks(using storageProvider: StorageProvider) {
        _Concurrency.Task {
            do {
                books = try await storageProvider.loadBooks()
            } catch {
                print("\(name): no se han podido cargar los libros: \(error)")
            }
        }
    }

    var finishedBooksCount: Int {
        books.filter { $0.state == .finished }.count
    }

    var progress: Double {
        guard challenge.targetBooks > 0 else { return 0 }
        return min(Double(finishedBooksCount) / Double(challenge.targetBooks), 1.0)
    }

    var remainingBooks: Int {
        max(challenge.targetBooks - finishedBooksCount, 0)
    }

    var isGoalReached: Bool {
        challenge.targetBooks > 0 && finishedBooksCount >= challenge.targetBooks
    }

    func setTargetBooks(_ target: Int) {
        let clamped = max(1, min(target, 500))
        guard challenge.targetBooks != clamped else { return }
        challenge.targetBooks = clamped
    }

    func setYear(_ year: Int) {
        let clamped = max(2020, min(year, 2100))
        guard challenge.year != clamped else { return }
        challenge.year = clamped
    }

    // MARK: - DataPlugin

    func willDeleteBook(_ book: Book) {
        books.removeAll { $0.id == book.id }
        print("\(name): recalculando progreso del reto anual tras eliminar «\(book.title)»")
    }

    func didDeleteBook(id: UUID) {
        print("\(name): el libro \(id) ya no existe")
    }

    private func save() {
        let snapshot = challenge
        _Concurrency.Task {
            do {
                try await storageProvider.saveChallenge(snapshot)
            } catch {
                print("No se ha guardado el reto anual: \(error)")
            }
        }
    }
}
#endif
