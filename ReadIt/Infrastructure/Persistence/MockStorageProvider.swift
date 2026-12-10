/// Almacenamiento en memoria, para pruebas y vistas previas (#Preview): no escribe nada en disco.
final class MockStorageProvider: StorageProvider {
    private var storedBooks: [Book]

    static let exampleBooks: [Book] = [
        Book(title: "El nombre del viento", author: "Patrick Rothfuss", state: .reading),
        Book(title: "Dune", author: "Frank Herbert", state: .pending),
        Book(title: "1984", author: "George Orwell", state: .finished),
        Book(title: "Sin autor todavía", state: .pending)
    ]

    init(books: [Book] = MockStorageProvider.exampleBooks) {
        storedBooks = books
    }

    func loadBooks() async throws -> [Book] {
        storedBooks
    }

    func saveBooks(books: [Book]) async throws {
        storedBooks = books
    }
}
