
import Foundation
import Testing
@testable import ReadIt

/// Pruebas de integración entre BookListViewModel, PluginRegistry y cada DataPlugin compilado:
/// al borrar un libro en la biblioteca, el plugin elimina los datos vinculados a ese libro y conserva el resto.
@Suite("Integración: borrado en cascada por cada DataPlugin")
struct PluginIntegrationTests {

#if Progreso
    @Test("Progreso (F1): borrar un libro elimina su progreso")
    func deletingBookDeletesProgress() async {
        let (config, defaults, suite) = makeTestConfig()
        defer { defaults.removePersistentDomain(forName: suite) }

        let target = Book(title: "A borrar")
        let other = Book(title: "Se queda")
        let plugin = ProgressViewModel(config: config, storageProvider: SpyProgressStorageProvider())
        await plugin.loadProgresses()
        plugin.updateProgress(bookId: target.id, current: 80, total: 200)
        plugin.updateProgress(bookId: other.id, current: 40, total: 100)

        let registry = PluginRegistry()
        registry.register(plugin)
        let vm = await makeBookListViewModel(storage: SpyStorageProvider(booksToLoad: [target, other]), registry: registry)

        vm.removeBook(id: target.id)
        #expect(plugin.getProgress(bookId: target.id) == nil)
        #expect(plugin.getProgress(bookId: other.id)?.currentPage == 40)
    }
#endif

#if Notas
    @Test("Notas (F2): borrar un libro elimina sus notas")
    func deletingBookDeletesNotes() async {
        let (config, defaults, suite) = makeTestConfig()
        defer { defaults.removePersistentDomain(forName: suite) }

        let target = Book(title: "Con notas")
        let other = Book(title: "Conservado")
        let plugin = NotesViewModel(config: config, storageProvider: SpyNotesStorageProvider())
        await plugin.load()
        plugin.setNotes([Note(text: "Gran cita", page: 12)], for: target.id)
        plugin.setNotes([Note(text: "Otra cita", page: 5)], for: other.id)

        let registry = PluginRegistry()
        registry.register(plugin)
        let vm = await makeBookListViewModel(storage: SpyStorageProvider(booksToLoad: [target, other]), registry: registry)

        vm.removeBook(id: target.id)
        #expect(plugin.getNotes(bookId: target.id).isEmpty)
        #expect(plugin.getNotes(bookId: other.id).count == 1)
    }
#endif

#if Categorias
    @Test("Categorías (F3): borrar un libro elimina sus categorías")
    func deletingBookDeletesCategories() async {
        let (config, defaults, suite) = makeTestConfig()
        defer { defaults.removePersistentDomain(forName: suite) }

        let target = Book(title: "Categorizado")
        let other = Book(title: "Otro")
        let plugin = CategoriesViewModel(config: config, storageProvider: SpyCategoryStorageProvider())
        await plugin.loadCategories()
        plugin.addCategory("Fantasía", to: target.id)
        plugin.addCategory("Ensayo", to: other.id)

        let registry = PluginRegistry()
        registry.register(plugin)
        let vm = await makeBookListViewModel(storage: SpyStorageProvider(booksToLoad: [target, other]), registry: registry)

        vm.removeBook(id: target.id)
        #expect(plugin.categories(for: target.id).isEmpty)
        #expect(plugin.categories(for: other.id) == ["Ensayo"])
    }
#endif

#if Valoraciones
    @Test("Valoraciones (F4): borrar un libro elimina su valoración y reseña")
    func deletingBookDeletesRating() async {
        let (config, defaults, suite) = makeTestConfig()
        defer { defaults.removePersistentDomain(forName: suite) }

        let target = Book(title: "Valorado")
        let other = Book(title: "Otro")
        let plugin = RatingsViewModel(config: config, storageProvider: SpyRatingsStorageProvider())
        await plugin.loadRatings()
        plugin.setRating(BookRating(stars: 5, review: "Excelente"), for: target.id)
        plugin.setRating(BookRating(stars: 4, review: "Muy bueno"), for: other.id)

        let registry = PluginRegistry()
        registry.register(plugin)
        let vm = await makeBookListViewModel(storage: SpyStorageProvider(booksToLoad: [target, other]), registry: registry)

        vm.removeBook(id: target.id)
        #expect(plugin.rating(for: target.id).hasRating == false)
        #expect(plugin.rating(for: other.id).stars == 4)
    }
#endif

#if Estadisticas
    @Test("Estadísticas (F5): borrar un libro actualiza la caché de libros")
    func deletingBookUpdatesStatsCache() async {
        let (config, defaults, suite) = makeTestConfig()
        defer { defaults.removePersistentDomain(forName: suite) }

        let target = Book(title: "Terminado", state: .finished)
        let other = Book(title: "Leyendo", state: .reading)
        let plugin = StatsViewModel(config: config)
        await plugin.loadBooks(using: SpyStorageProvider(booksToLoad: [target, other]))

        let registry = PluginRegistry()
        registry.register(plugin)
        let vm = await makeBookListViewModel(storage: SpyStorageProvider(booksToLoad: [target, other]), registry: registry)

        vm.removeBook(id: target.id)
        #expect(plugin.books == [other])
    }
#endif

#if Prioridades
    @Test("Prioridades (O1): borrar un libro elimina su prioridad")
    func deletingBookDeletesPriority() async {
        let (config, defaults, suite) = makeTestConfig()
        defer { defaults.removePersistentDomain(forName: suite) }

        let target = Book(title: "Urgente")
        let other = Book(title: "Normal")
        let plugin = PriorityViewModel(config: config, storageProvider: SpyPriorityStorageProvider())
        await plugin.load()
        plugin.setPriority(.high, for: target.id)
        plugin.setPriority(.low, for: other.id)

        let registry = PluginRegistry()
        registry.register(plugin)
        let vm = await makeBookListViewModel(storage: SpyStorageProvider(booksToLoad: [target, other]), registry: registry)

        vm.removeBook(id: target.id)
        #expect(plugin.getPriority(bookId: target.id) == nil)
        #expect(plugin.getPriority(bookId: other.id) == .low)
    }
#endif

#if FechaObjetivo
    @Test("Fecha objetivo (O2): borrar un libro elimina su fecha límite")
    func deletingBookDeletesDueDate() async {
        let (config, defaults, suite) = makeTestConfig()
        defer { defaults.removePersistentDomain(forName: suite) }

        let target = Book(title: "Con fecha")
        let other = Book(title: "Otra fecha")
        let plugin = DueDateViewModel(config: config, storageProvider: SpyDueDateStorageProvider())
        await plugin.loadDueDates()
        let date = Date(timeIntervalSinceNow: 86_400)
        plugin.setDueDate(date, for: target.id)
        plugin.setDueDate(date, for: other.id)

        let registry = PluginRegistry()
        registry.register(plugin)
        let vm = await makeBookListViewModel(storage: SpyStorageProvider(booksToLoad: [target, other]), registry: registry)

        vm.removeBook(id: target.id)
        #expect(plugin.dueDate(for: target.id) == nil)
        #expect(plugin.dueDate(for: other.id) != nil)
    }
#endif

#if RetoAnual
    @Test("Reto anual (O6): borrar un libro actualiza el recuento de libros terminados")
    func deletingBookUpdatesAnnualChallenge() async {
        let (config, defaults, suite) = makeTestConfig()
        defer { defaults.removePersistentDomain(forName: suite) }

        let target = Book(title: "Leído 1", state: .finished)
        let other = Book(title: "Leído 2", state: .finished)
        let plugin = AnnualChallengeViewModel(
            config: config,
            storageProvider: SpyAnnualChallengeStorageProvider(challengeToLoad: AnnualChallenge(year: 2026, targetBooks: 10))
        )
        await plugin.load()
        // Cargamos libros vía storage espía y esperamos un instante a la recarga.
        let bookSpy = SpyStorageProvider(booksToLoad: [target, other])
        plugin.refreshBooks(using: bookSpy)
        try? await _Concurrency.Task.sleep(nanoseconds: 50_000_000)

        let registry = PluginRegistry()
        registry.register(plugin)
        let vm = await makeBookListViewModel(storage: bookSpy, registry: registry)

        vm.removeBook(id: target.id)
        #expect(plugin.finishedBooksCount == 1)
    }
#endif

#if ListaDeseos
    @Test("Lista de deseos (O7): borrar un libro lo quita de la lista de deseos")
    func deletingBookRemovesFromWishlist() async {
        let (config, defaults, suite) = makeTestConfig()
        defer { defaults.removePersistentDomain(forName: suite) }

        let target = Book(title: "Deseado")
        let other = Book(title: "También deseado")
        let plugin = WishlistViewModel(config: config, storageProvider: SpyWishlistStorageProvider())
        await plugin.load()
        plugin.setWishlist(true, for: target.id)
        plugin.setWishlist(true, for: other.id)

        let registry = PluginRegistry()
        registry.register(plugin)
        let vm = await makeBookListViewModel(storage: SpyStorageProvider(booksToLoad: [target, other]), registry: registry)

        vm.removeBook(id: target.id)
        #expect(plugin.isInWishlist(bookId: target.id) == false)
        #expect(plugin.isInWishlist(bookId: other.id) == true)
    }
#endif

#if AlertasContenido
    @Test("Alertas de contenido (O8): borrar un libro elimina su alerta")
    func deletingBookDeletesContentAlert() async {
        let (config, defaults, suite) = makeTestConfig()
        defer { defaults.removePersistentDomain(forName: suite) }

        let target = Book(title: "Sensible")
        let other = Book(title: "Otro sensible")
        let plugin = ContentAlertsViewModel(config: config, storageProvider: SpyAlertStorageProvider())
        await plugin.loadAlerts()
        plugin.setSensitiveContent(true, for: target.id)
        plugin.setSensitiveContent(true, for: other.id)

        let registry = PluginRegistry()
        registry.register(plugin)
        let vm = await makeBookListViewModel(storage: SpyStorageProvider(booksToLoad: [target, other]), registry: registry)

        vm.removeBook(id: target.id)
        #expect(plugin.hasSensitiveContent(for: target.id) == false)
        #expect(plugin.hasSensitiveContent(for: other.id) == true)
    }
#endif

#if RegistroActividad
    @Test("Registro de actividad (O9): borrar un libro elimina sus entradas de actividad")
    func deletingBookDeletesActivityEntries() async {
        let (config, defaults, suite) = makeTestConfig()
        defer { defaults.removePersistentDomain(forName: suite) }

        let target = Book(title: "Con actividad")
        let other = Book(title: "Otra actividad")
        let plugin = ActivityLogViewModel(config: config, storageProvider: SpyActivityLogStorageProvider())
        await plugin.load()
        plugin.addEntry(for: target.id, note: "Leí 20 páginas")
        plugin.addEntry(for: other.id, note: "Leí 10 páginas")

        let registry = PluginRegistry()
        registry.register(plugin)
        let vm = await makeBookListViewModel(storage: SpyStorageProvider(booksToLoad: [target, other]), registry: registry)

        vm.removeBook(id: target.id)
        #expect(plugin.entries(for: target.id).isEmpty)
        #expect(plugin.entries(for: other.id).count == 1)
    }
#endif

#if BusquedaISBN
    @Test("Datos por ISBN (O11): borrar un libro elimina su información ISBN")
    func deletingBookDeletesISBNInfo() async {
        let (config, defaults, suite) = makeTestConfig()
        defer { defaults.removePersistentDomain(forName: suite) }

        let target = Book(title: "A borrar")
        let other = Book(title: "Se conserva")

        let targetInfo = ISBNBookInfo(
            isbn: "9780451524935",
            title: "1984",
            authors: ["George Orwell"],
            pages: 328,
            publishDate: "1949",
            publishers: ["Secker & Warburg"],
            coverURL: nil
        )

        let otherInfo = ISBNBookInfo(
            isbn: "9780141439518",
            title: "Orgullo y prejuicio",
            authors: ["Jane Austen"],
            pages: 432,
            publishDate: "1813",
            publishers: ["T. Egerton"],
            coverURL: nil
        )

        let storage = SpyISBNStorageProvider(itemsToLoad: [
            BookISBNInfo(bookId: target.id, info: targetInfo),
            BookISBNInfo(bookId: other.id, info: otherInfo)
        ])

        let plugin = ISBNLookupViewModel(
            config: config,
            service: SpyISBNLookupService(),
            storage: storage,
            library: nil
        )

        await plugin.load()

        let registry = PluginRegistry()
        registry.register(plugin)

        let vm = await makeBookListViewModel(
            storage: SpyStorageProvider(booksToLoad: [target, other]),
            registry: registry
        )

        vm.removeBook(id: target.id)

        #expect(plugin.savedInfo(for: target.id) == nil)
        #expect(plugin.savedInfo(for: other.id) == otherInfo)
    }
#endif
}
