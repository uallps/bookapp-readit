#if Estadisticas
import Foundation
import Observation

/// Modelo con el resumen de métricas calculadas para F5 (Estadísticas).
struct ReadingStatisticsSummary: Equatable {
    let totalBooks: Int
    let pendingBooks: Int
    let readingBooks: Int
    let finishedBooks: Int

    let totalPagesRead: Int
    let totalPagesTracked: Int
    let trackedBooksCount: Int
    let averageBookProgress: Double

    var completionPercentage: Double {
        guard totalBooks > 0 else { return 0 }
        return Double(finishedBooks) / Double(totalBooks)
    }

    var readingPercentage: Double {
        guard totalBooks > 0 else { return 0 }
        return Double(readingBooks) / Double(totalBooks)
    }

    var pendingPercentage: Double {
        guard totalBooks > 0 else { return 0 }
        return Double(pendingBooks) / Double(totalBooks)
    }

    var pagesCompletionPercentage: Double {
        guard totalPagesTracked > 0 else { return 0 }
        return Double(totalPagesRead) / Double(totalPagesTracked)
    }
}

/// Plugin de datos para F5 (Estadísticas).
/// No exige F1 (Progreso): sin él cuenta libros por estado; si F1 está compilado (`#if Progreso`),
/// añade también las páginas leídas y el avance medio.
@Observable
final class StatsViewModel: DataPlugin {
    let name = "Estadísticas"

    private(set) var books: [Book] = []
    private(set) var lastUpdated = Date()

    @ObservationIgnored let config: AppConfig

    // MARK: - Sesión 11: lo que usa el registro al cargar el manifiesto

    static var category: PluginCategory { .habitsAndMetrics }

    /// El registro crea el plugin a partir de su tipo: guarda sus datos donde siempre.
    convenience init(context: PluginContext) {
        self.init(config: context.config)
    }

    init(config: AppConfig) {
        self.config = config
    }

    func refresh(using storageProvider: StorageProvider) {
        _Concurrency.Task {
            await loadBooks(using: storageProvider)
        }
    }

    func loadBooks(using storageProvider: StorageProvider) async {
        do {
            books = try await storageProvider.loadBooks()
            lastUpdated = Date()
        } catch {
            print("\(name): no se han podido cargar los libros: \(error)")
        }
    }

    func count(for state: ReadingState, in books: [Book]) -> Int {
        books.filter { $0.state == state }.count
    }

    func percentage(for state: ReadingState, in books: [Book]) -> Double {
        guard !books.isEmpty else { return 0 }
        return Double(count(for: state, in: books)) / Double(books.count)
    }

#if Progreso
    func buildSummary(books: [Book], progresses: [UUID: BookProgress]) -> ReadingStatisticsSummary {
        let total = books.count
        let pending = count(for: .pending, in: books)
        let reading = count(for: .reading, in: books)
        let finished = count(for: .finished, in: books)

        let trackedProgresses = books.compactMap { book -> BookProgress? in
            guard let progress = progresses[book.id], progress.totalPages > 0 else { return nil }
            return progress
        }

        let pagesRead = trackedProgresses.reduce(0) { $0 + min($1.currentPage, $1.totalPages) }
        let pagesTotal = trackedProgresses.reduce(0) { $0 + $1.totalPages }
        let avgProgress: Double = trackedProgresses.isEmpty
            ? 0
            : trackedProgresses.reduce(0.0) { $0 + min(max($1.percentage, 0), 1) } / Double(trackedProgresses.count)

        return ReadingStatisticsSummary(
            totalBooks: total,
            pendingBooks: pending,
            readingBooks: reading,
            finishedBooks: finished,
            totalPagesRead: pagesRead,
            totalPagesTracked: pagesTotal,
            trackedBooksCount: trackedProgresses.count,
            averageBookProgress: avgProgress
        )
    }
#else
    func buildSummary(books: [Book]) -> ReadingStatisticsSummary {
        ReadingStatisticsSummary(
            totalBooks: books.count,
            pendingBooks: count(for: .pending, in: books),
            readingBooks: count(for: .reading, in: books),
            finishedBooks: count(for: .finished, in: books),
            totalPagesRead: 0,
            totalPagesTracked: 0,
            trackedBooksCount: 0,
            averageBookProgress: 0
        )
    }
#endif

    // MARK: - DataPlugin

    func willDeleteBook(_ book: Book) {
        books.removeAll { $0.id == book.id }
        lastUpdated = Date()
        print("\(name): recalculando estadísticas tras eliminar «\(book.title)»")
    }

    func didDeleteBook(id: UUID) {
        print("\(name): el libro \(id) ya no existe")
    }
}
#endif
