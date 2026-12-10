import Foundation
import Observation

@Observable
final class BookListViewModel {
    /// Cada cambio en la lista (marcar, añadir, borrar o editar en el detalle) se guarda.
    var books: [Book] = BookListViewModel.sampleBooks {
        didSet { save() }
    }

    private static var sampleBooks: [Book] {
        [
            Book(title: "El nombre del viento", author: "Patrick Rothfuss", state: .reading),
            Book(title: "Dune", author: "Frank Herbert", state: .pending),
            Book(title: "1984", author: "George Orwell", state: .finished)
        ]
    }

    @ObservationIgnored private let storageProvider: StorageProvider
    @ObservationIgnored private let registry: PluginRegistry
    @ObservationIgnored private var loaded = false

    /// El último guardado lanzado, para que las pruebas puedan esperarlo con `await viewModel.lastSave?.value`.
    @ObservationIgnored private(set) var lastSave: _Concurrency.Task<Void, Never>?

    /// Usa el motor de persistencia configurado por traits (JSON, SwiftData o Mock en memoria).
    init(
        storageProvider: StorageProvider = StorageFactory.makeDefault(),
        registry: PluginRegistry = .shared
    ) {
        self.storageProvider = storageProvider
        self.registry = registry
        _Concurrency.Task { await loadBooks() }
    }

    /// Carga los libros guardados, solo la primera vez que se llama.
    func loadBooks() async {
        guard !loaded else { return }
        loaded = true
        do {
            books = try await storageProvider.loadBooks()
        } catch {
            print("No se han cargado libros: \(error)")
        }
    }

    func updateState(id: UUID, to newState: ReadingState) {
        guard let index = books.firstIndex(where: { $0.id == id }) else { return }
        books[index].state = newState
    }

    /// Añade un libro vacío y devuelve su id, para abrir su detalle y rellenarlo directamente.
    @discardableResult
    func addBook() -> UUID {
        let book = Book(title: "", state: .pending)
        books.append(book)
        return book.id
    }

    /// Borra un libro y avisa al registro de plugins antes y después (patrón observador).
    func removeBook(id: UUID) {
        guard let book = book(id: id) else { return }
        registry.notifyBookWillBeDeleted(book)
        books.removeAll { $0.id == id }
        registry.notifyBookDidDelete(id: id)
    }

    /// El libro con ese id, si sigue en la lista.
    func book(id: UUID) -> Book? {
        books.first { $0.id == id }
    }

    /// Sustituye el libro que tiene el mismo id (lo usa el detalle al editar).
    func updateBook(_ book: Book) {
        guard let index = books.firstIndex(where: { $0.id == book.id }) else { return }
        books[index] = book
    }

    /// Guarda la lista completa en disco.
    private func save() {
        let currentBooks = books
        lastSave = _Concurrency.Task {
            do {
                try await storageProvider.saveBooks(books: currentBooks)
            } catch {
                print("No se han guardado los libros: \(error)")
            }
        }
    }
}