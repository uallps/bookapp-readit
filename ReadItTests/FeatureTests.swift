import Foundation
import SwiftUI
import Testing
@testable import ReadIt

// Pruebas específicas de cada característica opcional/común, condicionadas con su `#if`.
// En cada producto de la línea solo se compilan y ejecutan las pruebas de sus características.

#if Progreso
@Suite("Característica F1: Progreso")
struct ProgressFeatureTests {
    @Test("El porcentaje de progreso calcula bien 0, avance parcial y libro completado")
    func progressPercentageCalculation() {
        let bookId = UUID()
        let empty = BookProgress(bookId: bookId, currentPage: 0, totalPages: 0)
        let half = BookProgress(bookId: bookId, currentPage: 150, totalPages: 300)
        let full = BookProgress(bookId: bookId, currentPage: 300, totalPages: 300)

        #expect(empty.percentage == 0)
        #expect(half.percentage == 0.5)
        #expect(full.percentage == 1.0)
    }

    @Test("Sin un total válido no hay porcentaje: total 0 o más páginas leídas que el total")
    func progressPercentageNeedsValidTotal() {
        let bookId = UUID()
        let noTotal = BookProgress(bookId: bookId, currentPage: 120, totalPages: 0)
        let overTotal = BookProgress(bookId: bookId, currentPage: 662, totalPages: 331)

        #expect(!noTotal.hasValidTotal)
        #expect(!overTotal.hasValidTotal)
        #expect(overTotal.percentage == 0)
    }
}
#endif


#if Notas
@Suite("Característica F2: Notas y citas")
struct NotesFeatureTests {
    @Test("Guardar notas de un libro permite recuperarlas con su página")
    func setAndGetNotes() async {
        let (config, defaults, suite) = makeTestConfig()
        defer { defaults.removePersistentDomain(forName: suite) }

        let vm = NotesViewModel(config: config, storageProvider: SpyNotesStorageProvider())
        await vm.load()
        let bookId = UUID()
        let note = Note(text: "No temas al miedo", page: 42)
        vm.setNotes([note], for: bookId)

        let stored = vm.getNotes(bookId: bookId)
        #expect(stored.count == 1)
        #expect(stored.first?.text == "No temas al miedo")
        #expect(stored.first?.page == 42)
    }

    @Test("Borrar una nota elimina solo la nota seleccionada")
    func deleteNote() async {
        let (config, defaults, suite) = makeTestConfig()
        defer { defaults.removePersistentDomain(forName: suite) }

        let vm = NotesViewModel(config: config, storageProvider: SpyNotesStorageProvider())
        await vm.load()

        let bookId = UUID()
        let note1 = Note(text: "Primera nota", page: 10)
        let note2 = Note(text: "Segunda nota", page: 20)

        vm.setNotes([note1, note2], for: bookId)
        vm.deleteNote(id: note1.id, from: bookId)

        let remaining = vm.getNotes(bookId: bookId)

        #expect(remaining.count == 1)
        #expect(remaining.first?.id == note2.id)
        #expect(remaining.first?.text == "Segunda nota")
    }

    @Test("Editar una nota modifica su texto y página")
    func editNote() async {
        let (config, defaults, suite) = makeTestConfig()
        defer { defaults.removePersistentDomain(forName: suite) }

        let vm = NotesViewModel(config: config, storageProvider: SpyNotesStorageProvider())
        await vm.load()

        let bookId = UUID()
        let note = Note(text: "Texto original", page: 10)

        vm.setNotes([note], for: bookId)

        vm.editNote(
            id: note.id,
            in: bookId,
            text: "Texto modificado",
            page: 25
        )

        let updated = vm.getNotes(bookId: bookId)

        #expect(updated.count == 1)
        #expect(updated.first?.id == note.id)
        #expect(updated.first?.text == "Texto modificado")
        #expect(updated.first?.page == 25)
    }
}
#endif


#if Categorias
@Suite("Característica F3: Categorías")
struct CategoriesFeatureTests {
    @Test("Normalizar categorías recorta espacios y evita duplicados sin distinguir mayúsculas")
    func normalizedCategoriesDeduplicates() {
        let result = CategoriesViewModel.normalizedCategories([" Fantasía ", "fantasía", "", "  ", "Ciencia ficción"])
        #expect(result == ["Fantasía", "Ciencia ficción"])
    }

    @Test("Filtrar por categoría devuelve solo los libros etiquetados con ella")
    func filterByCategory() async {
        let (config, defaults, suite) = makeTestConfig()
        defer { defaults.removePersistentDomain(forName: suite) }

        let vm = CategoriesViewModel(config: config, storageProvider: SpyCategoryStorageProvider())
        await vm.loadCategories()
        let b1 = Book(title: "Dune")
        let b2 = Book(title: "1984")
        vm.addCategory("Sci-Fi", to: b1.id)
        vm.addCategory("Distopía", to: b2.id)

        let filtered = vm.filteredBooks([b1, b2], by: "Sci-Fi")
        #expect(filtered == [b1])
    }

    @Test("Renombrar una categoría la actualiza en todos los libros, evita duplicados y actualiza el filtro")
    func renameCategoryGlobally() async {
        let (config, defaults, suite) = makeTestConfig()
        defer { defaults.removePersistentDomain(forName: suite) }

        let vm = CategoriesViewModel(config: config, storageProvider: SpyCategoryStorageProvider())
        await vm.loadCategories()
        let b1 = Book(title: "El nombre del viento")
        let b2 = Book(title: "Dune")
        let b3 = Book(title: "La isla del tesoro")
        vm.updateCategories(bookId: b1.id, categories: ["Fantasía", "Épica"])
        vm.updateCategories(bookId: b2.id, categories: ["Fantasía", "Aventura"])
        vm.updateCategories(bookId: b3.id, categories: ["Aventura"])
        vm.selectedCategory = "Fantasía"

        vm.renameCategory("Fantasía", to: "Aventura")

        #expect(vm.categories(for: b1.id) == ["Aventura", "Épica"])
        #expect(vm.categories(for: b2.id) == ["Aventura"])
        #expect(vm.categories(for: b3.id) == ["Aventura"])
        #expect(vm.selectedCategory == "Aventura")
    }

    @Test("Borrar una categoría globalmente la elimina de todos los libros y limpia el filtro")
    func deleteCategoryGloballyRemovesFromAllBooks() async {
        let (config, defaults, suite) = makeTestConfig()
        defer { defaults.removePersistentDomain(forName: suite) }

        let vm = CategoriesViewModel(config: config, storageProvider: SpyCategoryStorageProvider())
        await vm.loadCategories()
        let b1 = Book(title: "El nombre del viento")
        let b2 = Book(title: "Dune")
        vm.updateCategories(bookId: b1.id, categories: ["Fantasía", "Épica"])
        vm.updateCategories(bookId: b2.id, categories: ["Fantasía"])
        vm.selectedCategory = "Fantasía"

        vm.deleteCategoryGlobally("Fantasía")

        #expect(vm.categories(for: b1.id) == ["Épica"])
        #expect(vm.categories(for: b2.id).isEmpty)
        #expect(vm.bookCategories[b2.id] == nil)
        #expect(vm.allCategories == ["Épica"])
        #expect(vm.selectedCategory == nil)
    }

    @Test("Añadir una categoría sin libro asociado la incluye en el catálogo y soporta renombrar y borrar")
    func addStandaloneCategory() async {
        let (config, defaults, suite) = makeTestConfig()
        defer { defaults.removePersistentDomain(forName: suite) }

        let vm = CategoriesViewModel(config: config, storageProvider: SpyCategoryStorageProvider())
        await vm.loadCategories()

        vm.addCategory("  Ensayo  ")
        vm.addCategory("ensayo")
        #expect(vm.allCategories == ["Ensayo"])

        vm.renameCategory("Ensayo", to: "Biografía")
        #expect(vm.allCategories == ["Biografía"])

        vm.deleteCategoryGlobally("Biografía")
        #expect(vm.allCategories.isEmpty)
    }
}
#endif

#if Valoraciones
@Suite("Característica F4: Valoraciones y reseñas")
struct RatingsFeatureTests {
    @Test("BookRating indica si tiene valoración y guarda estrellas y reseña")
    func ratingStoresStarsAndReview() async {
        let (config, defaults, suite) = makeTestConfig()
        defer { defaults.removePersistentDomain(forName: suite) }

        let vm = RatingsViewModel(config: config, storageProvider: SpyRatingsStorageProvider())
        await vm.loadRatings()
        let bookId = UUID()

        #expect(vm.rating(for: bookId).hasRating == false)
        vm.setRating(BookRating(stars: 4, review: "Muy entretenido"), for: bookId)
        #expect(vm.rating(for: bookId).hasRating == true)
        #expect(vm.rating(for: bookId).stars == 4)
        #expect(vm.rating(for: bookId).review == "Muy entretenido")
    }
}
#endif

#if Estadisticas
@Suite("Característica F5: Estadísticas")
struct StatsFeatureTests {
    @Test("buildSummary cuenta estados y porcentajes correctamente")
    func summaryCountsBooksAndPercentages() {
        let (config, defaults, suite) = makeTestConfig()
        defer { defaults.removePersistentDomain(forName: suite) }

        let vm = StatsViewModel(config: config)
        let books = [
            Book(title: "A", state: .finished),
            Book(title: "B", state: .finished),
            Book(title: "C", state: .reading),
            Book(title: "D", state: .pending)
        ]

#if Progreso
        let summary = vm.buildSummary(books: books, progresses: [:])
#else
        let summary = vm.buildSummary(books: books)
#endif
        #expect(summary.totalBooks == 4)
        #expect(summary.finishedBooks == 2)
        #expect(summary.readingBooks == 1)
        #expect(summary.pendingBooks == 1)
        #expect(summary.completionPercentage == 0.5)
    }
}
#endif

#if Prioridades
@Suite("Característica O1: Prioridades")
struct PrioritiesFeatureTests {
    @Test("Cada prioridad tiene su texto y su color", arguments: zip(
        [Priority.low, .medium, .high],
        [("Baja", Color.green), ("Media", Color.yellow), ("Alta", Color.red)]
    ))
    func priorityTextAndColor(priority: Priority, expected: (text: String, color: Color)) {
        #expect(priority.rawValue == expected.text)
        #expect(priority.color == expected.color)
    }
}
#endif

#if FechaObjetivo
@Suite("Característica O2: Fecha objetivo")
struct DueDateFeatureTests {
    @Test("Establecer y quitar fecha objetivo de un libro")
    func setAndClearDueDate() async {
        let (config, defaults, suite) = makeTestConfig()
        defer { defaults.removePersistentDomain(forName: suite) }

        let vm = DueDateViewModel(config: config, storageProvider: SpyDueDateStorageProvider())
        await vm.loadDueDates()
        let bookId = UUID()
        let due = Date(timeIntervalSinceNow: 3 * 86_400)

        vm.setDueDate(due, for: bookId)
        #expect(vm.dueDate(for: bookId) == due)

        vm.setDueDate(nil, for: bookId)
        #expect(vm.dueDate(for: bookId) == nil)
    }
}
#endif

#if Recordatorios && FechaObjetivo
@Suite("Característica O3: Recordatorios")
struct RemindersFeatureTests {
    @Test("urgentBooks detecta libros sin terminar con fecha próxima o vencida")
    func urgentBooksIncludesUpcomingUnfinished() async {
        let (config, defaults, suite) = makeTestConfig()
        defer { defaults.removePersistentDomain(forName: suite) }

        let dueDateVM = DueDateViewModel(config: config, storageProvider: SpyDueDateStorageProvider())
        await dueDateVM.loadDueDates()
        let remindersVM = RemindersViewModel(config: config, dueDateVM: dueDateVM)

        let soonBook = Book(title: "Pronto", state: .reading)
        let finishedBook = Book(title: "Ya leído", state: .finished)
        let farBook = Book(title: "Lejano", state: .pending)

        let tomorrow = Date(timeIntervalSinceNow: 86_400)
        let nextYear = Date(timeIntervalSinceNow: 365 * 86_400)
        let dates: [UUID: Date] = [
            soonBook.id: tomorrow,
            finishedBook.id: tomorrow,
            farBook.id: nextYear
        ]

        let urgent = remindersVM.urgentBooks(from: [soonBook, finishedBook, farBook], dueDates: dates)
        #expect(urgent == [soonBook])
    }
}
#endif

#if Temporizador
@Suite("Característica O4: Temporizador de lectura")
struct TimerFeatureTests {
    @Test("Guardar una sesión suma los segundos al total acumulado y reinicia el cronómetro")
    func saveSessionAccumulatesAndResets() {
        let (config, defaults, suite) = makeTestConfig()
        defer { defaults.removePersistentDomain(forName: suite) }

        let vm = ReadingTimerViewModel(config: config, defaults: defaults)
        vm.elapsedSeconds = 125
        vm.saveSession()

        #expect(vm.totalAccumulatedSeconds == 125)
        #expect(vm.elapsedSeconds == 0)
        #expect(vm.formattedTotal == "00:02:05")
    }
}
#endif

#if RetoAnual
@Suite("Característica O6: Reto anual")
struct AnnualChallengeFeatureTests {
    @Test("setTargetBooks limita el rango válido entre 1 y 500")
    func targetBooksClampsRange() async {
        let (config, defaults, suite) = makeTestConfig()
        defer { defaults.removePersistentDomain(forName: suite) }

        let vm = AnnualChallengeViewModel(config: config, storageProvider: SpyAnnualChallengeStorageProvider())
        await vm.load()

        vm.setTargetBooks(0)
        #expect(vm.challenge.targetBooks == 1)

        vm.setTargetBooks(999)
        #expect(vm.challenge.targetBooks == 500)

        vm.setTargetBooks(20)
        #expect(vm.challenge.targetBooks == 20)
    }
}
#endif

#if ListaDeseos
@Suite("Característica O7: Lista de deseos")
struct WishlistFeatureTests {
    @Test("Con showOnlyWishlist activo solo pasan los libros en la lista de deseos")
    func filterBooksRespectsWishlistToggle() async {
        let (config, defaults, suite) = makeTestConfig()
        defer { defaults.removePersistentDomain(forName: suite) }

        let vm = WishlistViewModel(config: config, storageProvider: SpyWishlistStorageProvider())
        await vm.load()
        let wanted = Book(title: "Deseado")
        let normal = Book(title: "Comprado")
        vm.setWishlist(true, for: wanted.id)

        vm.showOnlyWishlist = false
        #expect(vm.filterBooks([wanted, normal]) == [wanted, normal])

        vm.showOnlyWishlist = true
        #expect(vm.filterBooks([wanted, normal]) == [wanted])
    }
}
#endif

#if AlertasContenido
@Suite("Característica O8: Alertas de contenido")
struct ContentAlertsFeatureTests {
    @Test("Activar y desactivar alerta de contenido sensible")
    func toggleContentAlert() async {
        let (config, defaults, suite) = makeTestConfig()
        defer { defaults.removePersistentDomain(forName: suite) }

        let vm = ContentAlertsViewModel(config: config, storageProvider: SpyAlertStorageProvider())
        await vm.loadAlerts()
        let bookId = UUID()

        #expect(vm.hasSensitiveContent(for: bookId) == false)
        vm.setSensitiveContent(true, for: bookId)
        #expect(vm.hasSensitiveContent(for: bookId) == true)
        vm.setSensitiveContent(false, for: bookId)
        #expect(vm.hasSensitiveContent(for: bookId) == false)
    }
}
#endif

#if RegistroActividad
@Suite("Característica O9: Registro de actividad")
struct ActivityLogFeatureTests {
    @Test("Registrar lecturas en días consecutivos calcula la racha y los días activos")
    func streakCountsConsecutiveDays() async {
        let (config, defaults, suite) = makeTestConfig()
        defer { defaults.removePersistentDomain(forName: suite) }

        let vm = ActivityLogViewModel(config: config, storageProvider: SpyActivityLogStorageProvider())
        await vm.load()
        let bookId = UUID()
        let today = Date()
        let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: today)!

        vm.addEntry(for: bookId, note: "Ayer", date: yesterday)
        vm.addEntry(for: bookId, note: "Hoy", date: today)

        #expect(vm.activeDaysCount == 2)
        #expect(vm.currentStreakDays == 2)
    }
}
#endif

#if BusquedaOrden
@Suite("Característica O10: Búsqueda y ordenación")
struct SearchSortFeatureTests {
    @Test("Busca por título o autor y ordena alfabéticamente")
    func searchAndSortBooks() {
        let (config, defaults, suite) = makeTestConfig()
        defer { defaults.removePersistentDomain(forName: suite) }

        let vm = BookSearchSortViewModel(config: config)
        let dune = Book(title: "Dune", author: "Frank Herbert")
        let quijote = Book(title: "Don Quijote", author: "Cervantes")
        let hobbit = Book(title: "El Hobbit", author: "Tolkien")

        vm.sortOrder = .titleAscending
        #expect(vm.filteredAndSortedBooks([hobbit, dune, quijote]) == [quijote, dune, hobbit])

        vm.searchText = "herbert"
        #expect(vm.filteredAndSortedBooks([hobbit, dune, quijote]) == [dune])
    }
}
#endif
