#if Valoraciones
import Foundation
import Observation

/// Plugin de datos para F4 (Valoraciones y reseñas).
@Observable
final class RatingsViewModel: DataPlugin {
    let name = "Valoraciones y reseñas"

    var ratings: [UUID: BookRating] = [:] {
        didSet { save() }
    }

    @ObservationIgnored let config: AppConfig
    @ObservationIgnored private let storageProvider: RatingsStorageProvider
    @ObservationIgnored private var loaded = false

    // MARK: - Sesión 11: lo que usa el registro al cargar el manifiesto

    static var category: PluginCategory { .bookDetails }

    /// El registro crea el plugin a partir de su tipo: guarda sus datos donde siempre.
    convenience init(context: PluginContext) {
        self.init(config: context.config)
    }

    init(config: AppConfig, storageProvider: RatingsStorageProvider = JSONRatingsStorageProvider()) {
        self.config = config
        self.storageProvider = storageProvider
        _Concurrency.Task { await loadRatings() }
    }

    func loadRatings() async {
        guard !loaded else { return }
        loaded = true
        do {
            let list = try await storageProvider.loadRatings()
            ratings = Dictionary(uniqueKeysWithValues: list.map { ($0.bookId, $0.rating) })
        } catch {
            print("No se han cargado valoraciones: \(error)")
        }
    }

    func rating(for bookId: UUID) -> BookRating {
        ratings[bookId] ?? BookRating()
    }

    func setRating(_ rating: BookRating, for bookId: UUID) {
        ratings[bookId] = rating
    }

    // MARK: - DataPlugin

    func willDeleteBook(_ book: Book) {
        guard ratings[book.id] != nil else { return }
        ratings.removeValue(forKey: book.id)
        print("\(name): borrada la valoración de «\(book.title)»")
    }

    func didDeleteBook(id: UUID) {
        print("\(name): el libro \(id) ya no existe")
    }

    private func save() {
        let items = ratings.map { BookRatingEntry(bookId: $0.key, rating: $0.value) }
        _Concurrency.Task {
            do {
                try await storageProvider.saveRatings(items)
            } catch {
                print("No se han guardado las valoraciones: \(error)")
            }
        }
    }
}
#endif