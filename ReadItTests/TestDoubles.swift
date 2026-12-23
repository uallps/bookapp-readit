import Foundation
@testable import ReadIt

// MARK: - Utilidades comunes para pruebas aisladas

/// Error simulado para probar cómo responde el código cuando falla la carga o el guardado.
struct SimulatedError: Error {}

/// Crea una carpeta temporal única que cada prueba elimina con `defer`.
func makeTemporaryDirectory() throws -> URL {
    let dir = FileManager.default.temporaryDirectory
        .appendingPathComponent("ReadItTests-\(UUID().uuidString)", isDirectory: true)
    try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
    return dir
}

/// Crea unos `UserDefaults` propios para no tocar `UserDefaults.standard`.
func makeIsolatedDefaults() -> (defaults: UserDefaults, suiteName: String) {
    let suiteName = "es.ual.ReadItTests.\(UUID().uuidString)"
    let defaults = UserDefaults(suiteName: suiteName)!
    defaults.removePersistentDomain(forName: suiteName)
    return (defaults, suiteName)
}

/// Crea un `AppConfig` respaldado por `UserDefaults` aislados.
func makeTestConfig() -> (config: AppConfig, defaults: UserDefaults, suiteName: String) {
    let (defaults, suiteName) = makeIsolatedDefaults()
    return (AppConfig(defaults: defaults), defaults, suiteName)
}

// MARK: - Dobles del núcleo

/// Espía de almacenamiento de libros: controla qué se carga, simula errores y registra cada guardado.
final class SpyStorageProvider: StorageProvider {
    var booksToLoad: [Book]
    var failsOnLoad = false
    private(set) var savedLists: [[Book]] = []

    init(booksToLoad: [Book] = []) {
        self.booksToLoad = booksToLoad
    }

    func loadBooks() async throws -> [Book] {
        if failsOnLoad { throw SimulatedError() }
        return booksToLoad
    }

    func saveBooks(books: [Book]) async throws {
        savedLists.append(books)
    }
}

/// Espía de plugin de datos: anota el orden exacto de los avisos al borrar un libro.
final class SpyDataPlugin: DataPlugin {
    let name = "Plugin Espía"
    private(set) var events: [String] = []

    init() {}
    /// Lo exige `FeaturePlugin` (Sesión 11); las pruebas lo crean con `init()`.
    init(context: PluginContext) {}

    func willDeleteBook(_ book: Book) {
        events.append("antes de borrar «\(book.title)»")
    }

    func didDeleteBook(id: UUID) {
        events.append("después de borrar")
    }
}

/// Crea un `BookListViewModel` con un espía y un registro propio, esperando a que termine su carga inicial.
func makeBookListViewModel(
    storage: SpyStorageProvider,
    registry: PluginRegistry? = nil
) async -> BookListViewModel {
    let viewModel = BookListViewModel(storageProvider: storage, registry: registry ?? PluginRegistry())
    await viewModel.loadBooks()
    return viewModel
}

// MARK: - Dobles de almacenamiento para plugins opcionales

#if Progreso
final class SpyProgressStorageProvider: ProgressStorageProvider {
    var itemsToLoad: [BookProgress]
    private(set) var savedSnapshots: [[BookProgress]] = []

    init(itemsToLoad: [BookProgress] = []) {
        self.itemsToLoad = itemsToLoad
    }

    func loadProgresses() async throws -> [BookProgress] { itemsToLoad }
    func saveProgresses(_ progresses: [BookProgress]) async throws { savedSnapshots.append(progresses) }
}
#endif

#if Notas
final class SpyNotesStorageProvider: NotesStorageProvider {
    var itemsToLoad: [BookNotes]
    private(set) var savedSnapshots: [[BookNotes]] = []

    init(itemsToLoad: [BookNotes] = []) {
        self.itemsToLoad = itemsToLoad
    }

    func loadNotes() async throws -> [BookNotes] { itemsToLoad }
    func saveNotes(_ items: [BookNotes]) async throws { savedSnapshots.append(items) }
}
#endif

#if Categorias
final class SpyCategoryStorageProvider: CategoryStorageProvider {
    var itemsToLoad: [BookCategories]
    private(set) var savedSnapshots: [[BookCategories]] = []

    init(itemsToLoad: [BookCategories] = []) {
        self.itemsToLoad = itemsToLoad
    }

    func loadCategories() async throws -> [BookCategories] { itemsToLoad }
    func saveCategories(_ categories: [BookCategories]) async throws { savedSnapshots.append(categories) }
}
#endif

#if Valoraciones
final class SpyRatingsStorageProvider: RatingsStorageProvider {
    var itemsToLoad: [BookRatingEntry]
    private(set) var savedSnapshots: [[BookRatingEntry]] = []

    init(itemsToLoad: [BookRatingEntry] = []) {
        self.itemsToLoad = itemsToLoad
    }

    func loadRatings() async throws -> [BookRatingEntry] { itemsToLoad }
    func saveRatings(_ ratings: [BookRatingEntry]) async throws { savedSnapshots.append(ratings) }
}
#endif

#if Prioridades
final class SpyPriorityStorageProvider: PriorityStorageProvider {
    var itemsToLoad: [BookPriority]
    private(set) var savedSnapshots: [[BookPriority]] = []

    init(itemsToLoad: [BookPriority] = []) {
        self.itemsToLoad = itemsToLoad
    }

    func loadPriorities() async throws -> [BookPriority] { itemsToLoad }
    func savePriorities(_ items: [BookPriority]) async throws { savedSnapshots.append(items) }
}
#endif

#if FechaObjetivo
final class SpyDueDateStorageProvider: DueDateStorageProvider {
    var itemsToLoad: [BookDueDate]
    private(set) var savedSnapshots: [[BookDueDate]] = []

    init(itemsToLoad: [BookDueDate] = []) {
        self.itemsToLoad = itemsToLoad
    }

    func loadDueDates() async throws -> [BookDueDate] { itemsToLoad }
    func saveDueDates(_ dueDates: [BookDueDate]) async throws { savedSnapshots.append(dueDates) }
}
#endif

#if RetoAnual
final class SpyAnnualChallengeStorageProvider: AnnualChallengeStorageProvider {
    var challengeToLoad: AnnualChallenge
    private(set) var savedChallenges: [AnnualChallenge] = []

    init(challengeToLoad: AnnualChallenge = AnnualChallenge(year: 2026, targetBooks: 12)) {
        self.challengeToLoad = challengeToLoad
    }

    func loadChallenge() async throws -> AnnualChallenge { challengeToLoad }
    func saveChallenge(_ challenge: AnnualChallenge) async throws { savedChallenges.append(challenge) }
}
#endif

#if ListaDeseos
final class SpyWishlistStorageProvider: WishlistStorageProvider {
    var itemsToLoad: [WishlistEntry]
    private(set) var savedSnapshots: [[WishlistEntry]] = []

    init(itemsToLoad: [WishlistEntry] = []) {
        self.itemsToLoad = itemsToLoad
    }

    func loadWishlist() async throws -> [WishlistEntry] { itemsToLoad }
    func saveWishlist(_ items: [WishlistEntry]) async throws { savedSnapshots.append(items) }
}
#endif

#if AlertasContenido
final class SpyAlertStorageProvider: AlertStorageProvider {
    var itemsToLoad: [BookContentAlert]
    private(set) var savedSnapshots: [[BookContentAlert]] = []

    init(itemsToLoad: [BookContentAlert] = []) {
        self.itemsToLoad = itemsToLoad
    }

    func loadAlerts() async throws -> [BookContentAlert] { itemsToLoad }
    func saveAlerts(_ alerts: [BookContentAlert]) async throws { savedSnapshots.append(alerts) }
}
#endif

#if RegistroActividad
final class SpyActivityLogStorageProvider: ActivityLogStorageProvider {
    var itemsToLoad: [ActivityEntry]
    private(set) var savedSnapshots: [[ActivityEntry]] = []

    init(itemsToLoad: [ActivityEntry] = []) {
        self.itemsToLoad = itemsToLoad
    }

    func loadEntries() async throws -> [ActivityEntry] { itemsToLoad }
    func saveEntries(_ entries: [ActivityEntry]) async throws { savedSnapshots.append(entries) }
}
#endif
