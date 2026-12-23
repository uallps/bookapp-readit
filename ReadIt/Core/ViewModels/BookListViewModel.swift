import Foundation
import Observation

@Observable
final class BookListViewModel: BookLibrary {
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

    /// Núcleo común: «título no vacío». Libros recién añadidos que aún no se han guardado con
    /// título, y el título que tenía cada libro al abrir su detalle (para recuperarlo).
    @ObservationIgnored private var newBookIDs: Set<UUID> = []
    @ObservationIgnored private var titlesBeforeEditing: [UUID: String] = [:]

    /// Título que se pone a un libro guardado sin título (p. ej., de una versión anterior).
    static let untitledTitle = "Sin título"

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
            // Ningún libro puede quedar con el título vacío, tampoco uno guardado antes.
            books = try await storageProvider.loadBooks().map { book in
                guard book.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return book }
                var fixed = book
                fixed.title = Self.untitledTitle
                return fixed
            }
        } catch {
            print("No se han cargado libros: \(error)")
        }
    }

    func updateState(id: UUID, to newState: ReadingState) {
        guard let index = books.firstIndex(where: { $0.id == id }) else { return }
        books[index].state = newState
    }

    /// Añade un libro vacío y devuelve su id, para abrir su detalle y rellenarlo directamente.
    /// Si se sale del detalle sin escribir un título, `finishEditing` lo descarta.
    @discardableResult
    func addBook() -> UUID {
        let book = Book(title: "", state: .pending)
        books.append(book)
        newBookIDs.insert(book.id)
        return book.id
    }

    /// Al abrir el detalle: se apunta el título actual para poder recuperarlo.
    func beginEditing(id: UUID) {
        // Sesión 11: los plugins del detalle (p. ej., O11 por ISBN) pueden cambiar este libro.
        // Se pone aquí y no en `init`: SwiftUI puede crear y tirar copias de este ViewModel,
        // y solo la que se está usando abre detalles.
        registry.library = self
        titlesBeforeEditing[id] = book(id: id)?.title
    }

    /// Al salir del detalle, el título no puede quedar vacío (núcleo común):
    /// - si es un libro recién añadido, se descarta;
    /// - si ya existía, recupera el título que tenía al abrir el detalle.
    /// Si tiene título, se le quitan los espacios del principio y del final.
    func finishEditing(id: UUID) {
        defer {
            newBookIDs.remove(id)
            titlesBeforeEditing[id] = nil
        }
        guard let index = books.firstIndex(where: { $0.id == id }) else { return }
        let trimmed = books[index].title.trimmingCharacters(in: .whitespacesAndNewlines)

        if !trimmed.isEmpty {
            if trimmed != books[index].title {
                books[index].title = trimmed
            }
        } else if newBookIDs.contains(id) {
            removeBook(id: id)
        } else {
            let previous = titlesBeforeEditing[id]?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            books[index].title = previous.isEmpty ? Self.untitledTitle : previous
        }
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