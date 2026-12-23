
#if BusquedaISBN
import Foundation
import Testing
@testable import ReadIt

// MARK: - Dobles de prueba

final class SpyISBNLookupService: ISBNLookupService {
    var result: Result<ISBNBookInfo, ISBNLookupError>?
    private(set) var requestedISBNs: [String] = []

    func lookUp(isbn: String) async throws -> ISBNBookInfo {
        requestedISBNs.append(isbn)

        guard let result else {
            throw ISBNLookupError.network
        }

        return try result.get()
    }
}

final class SpyISBNStorageProvider: ISBNStorageProvider {
    var itemsToLoad: [BookISBNInfo]
    private(set) var savedSnapshots: [[BookISBNInfo]] = []

    init(itemsToLoad: [BookISBNInfo] = []) {
        self.itemsToLoad = itemsToLoad
    }

    func loadInfo() async throws -> [BookISBNInfo] {
        itemsToLoad
    }

    func saveInfo(_ items: [BookISBNInfo]) async throws {
        savedSnapshots.append(items)
    }
}

final class SpyBookLibrary: BookLibrary {
    var books: [UUID: Book] = [:]

    func book(id: UUID) -> Book? {
        books[id]
    }

    func updateBook(_ book: Book) {
        books[book.id] = book
    }
}

// MARK: - Pruebas del ViewModel

@Suite("Característica O11: Datos por ISBN")
@MainActor
struct ISBNLookupViewModelTests {

    private func makeInfo(isbn: String = "9780451524935") -> ISBNBookInfo {
        ISBNBookInfo(
            isbn: isbn,
            title: "1984",
            authors: ["George Orwell"],
            pages: 328,
            publishDate: "1949",
            publishers: ["Secker & Warburg"],
            coverURL: nil
        )
    }

    private func makeViewModel(
        service: SpyISBNLookupService,
        storage: SpyISBNStorageProvider? = nil,
        library: BookLibrary? = nil
    ) -> ISBNLookupViewModel {
        let config = makeTestConfig().config

        return ISBNLookupViewModel(
            config: config,
            service: service,
            storage: storage ?? SpyISBNStorageProvider(),
            library: library
        )
    }

    @Test("Una búsqueda correcta muestra los datos encontrados")
    func successfulLookup() async {
        let service = SpyISBNLookupService()
        let info = makeInfo()
        let bookId = UUID()
        service.result = .success(info)

        let viewModel = makeViewModel(service: service)

        await viewModel.lookUp(isbn: info.isbn, for: bookId)

        #expect(viewModel.state(for: bookId) == .found(info))
    }

    @Test("Una búsqueda con ISBN inválido muestra un error")
    func invalidISBN() async {
        let service = SpyISBNLookupService()
        service.result = .failure(.invalidISBN)

        let viewModel = makeViewModel(service: service)
        let bookId = UUID()

        await viewModel.lookUp(isbn: "123", for: bookId)

        #expect(viewModel.state(for: bookId) == .failed("Ese ISBN no es válido"))
    }

    @Test("Un ISBN no encontrado muestra el mensaje correspondiente")
    func notFoundISBN() async {
        let service = SpyISBNLookupService()
        service.result = .failure(.notFound)

        let viewModel = makeViewModel(service: service)
        let bookId = UUID()

        await viewModel.lookUp(isbn: "9780451524935", for: bookId)

        #expect(viewModel.state(for: bookId) == .failed("No hay ningún libro con ese ISBN"))
    }

    @Test("Un error de red muestra un mensaje de conexión")
    func networkError() async {
        let service = SpyISBNLookupService()
        service.result = .failure(.network)

        let viewModel = makeViewModel(service: service)
        let bookId = UUID()

        await viewModel.lookUp(isbn: "9780451524935", for: bookId)

        #expect(viewModel.state(for: bookId) == .failed("Sin conexión: inténtalo más tarde"))
    }

    @Test("La información cargada se recupera del almacenamiento")
    func loadsSavedInformation() async {
        let info = makeInfo()
        let bookId = UUID()
        let saved = BookISBNInfo(bookId: bookId, info: info)

        let service = SpyISBNLookupService()
        let storage = SpyISBNStorageProvider(itemsToLoad: [saved])
        let viewModel = makeViewModel(service: service, storage: storage)

        await viewModel.load()

        #expect(viewModel.savedInfo(for: bookId) == info)
        #expect(viewModel.savedItems.count == 1)
    }

    @Test("Una búsqueda repetida utiliza la información almacenada en caché")
    func cachedLookup() async {
        let info = makeInfo()
        let bookId = UUID()
        let saved = BookISBNInfo(bookId: bookId, info: info)

        let service = SpyISBNLookupService()
        let storage = SpyISBNStorageProvider(itemsToLoad: [saved])
        let viewModel = makeViewModel(service: service, storage: storage)

        await viewModel.load()
        await viewModel.lookUp(isbn: info.isbn, for: bookId)

        #expect(viewModel.state(for: bookId) == .found(info))
        #expect(service.requestedISBNs.isEmpty)
    }

    @Test("Aplicar los datos ISBN actualiza el título y el autor")
    func applyUpdatesBook() {
        let service = SpyISBNLookupService()
        let library = SpyBookLibrary()

        let book = Book(
            title: "Título anterior",
            author: "Autor anterior",
            state: .pending
        )

        library.books[book.id] = book

        let viewModel = makeViewModel(
            service: service,
            library: library
        )

        let info = ISBNBookInfo(
            isbn: "9780451524935",
            title: "1984",
            authors: ["George Orwell", "Otro autor"],
            pages: 328,
            publishDate: "1949",
            publishers: ["Secker & Warburg"],
            coverURL: nil
        )

        viewModel.apply(info, to: book.id)

        #expect(library.book(id: book.id)?.title == "1984")
        #expect(library.book(id: book.id)?.author == "George Orwell, Otro autor")
        #expect(viewModel.savedInfo(for: book.id) == info)
    }
}
#endif
