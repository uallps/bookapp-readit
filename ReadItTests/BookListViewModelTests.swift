import Foundation
import Testing
@testable import ReadIt

@Suite("ViewModel: BookListViewModel")
struct BookListViewModelTests {
    // MARK: - Carga

    @Test("Al cargar, los libros guardados sustituyen a los de ejemplo")
    func loadReplacesSampleBooks() async {
        let saved = [
            Book(title: "Solaris", author: "Stanisław Lem", state: .reading),
            Book(title: "Neuromante", author: "William Gibson", state: .finished)
        ]
        let viewModel = await makeBookListViewModel(storage: SpyStorageProvider(booksToLoad: saved))
        #expect(viewModel.books == saved)
    }

    @Test("Si la carga falla, se conservan los libros de ejemplo sin cerrarse")
    func failedLoadKeepsSampleBooks() async {
        let storage = SpyStorageProvider()
        storage.failsOnLoad = true

        let viewModel = await makeBookListViewModel(storage: storage)
        #expect(viewModel.books.map(\.title) == ["El nombre del viento", "Dune", "1984"])
    }

    @Test("Solo carga del almacenamiento la primera vez")
    func loadsOnlyOnce() async {
        let storage = SpyStorageProvider(booksToLoad: [Book(title: "Primera carga")])
        let viewModel = await makeBookListViewModel(storage: storage)

        storage.booksToLoad = [Book(title: "Segunda carga")]
        await viewModel.loadBooks()

        #expect(viewModel.books.map(\.title) == ["Primera carga"])
    }

    // MARK: - Alta, edición, estado y borrado

    @Test("Añadir añade un libro pendiente al final y devuelve su id")
    func addBookAppendsAndReturnsID() async {
        let viewModel = await makeBookListViewModel(storage: SpyStorageProvider())
        let createdID = viewModel.addBook()

        #expect(viewModel.books.count == 1)
        #expect(viewModel.books.last?.id == createdID)
        #expect(viewModel.books.last?.state == .pending)
    }

    // MARK: - Título obligatorio (núcleo común: «título no vacío»)

    @Test("Al salir del detalle, un libro recién añadido sin título se descarta")
    func newBookWithoutTitleIsDiscarded() async {
        let viewModel = await makeBookListViewModel(storage: SpyStorageProvider())
        let id = viewModel.addBook()
        viewModel.beginEditing(id: id)

        viewModel.finishEditing(id: id)

        #expect(viewModel.book(id: id) == nil)
        #expect(viewModel.books.isEmpty)
    }

    @Test("Al salir del detalle, un libro recién añadido con título se queda, sin espacios sobrantes")
    func newBookWithTitleIsKeptAndTrimmed() async {
        let viewModel = await makeBookListViewModel(storage: SpyStorageProvider())
        let id = viewModel.addBook()
        viewModel.beginEditing(id: id)
        var edited = viewModel.book(id: id)!
        edited.title = "  Solaris  "
        viewModel.updateBook(edited)

        viewModel.finishEditing(id: id)

        #expect(viewModel.book(id: id)?.title == "Solaris (fallo a propósito para la PR roja)")
    }

    @Test("Al salir del detalle, un libro que ya existía y se queda sin título recupera el anterior")
    func existingBookRecoversPreviousTitle() async {
        let book = Book(title: "Dune", author: "Frank Herbert", state: .reading)
        let viewModel = await makeBookListViewModel(storage: SpyStorageProvider(booksToLoad: [book]))
        viewModel.beginEditing(id: book.id)
        var edited = book
        edited.title = "   "
        viewModel.updateBook(edited)

        viewModel.finishEditing(id: book.id)

        #expect(viewModel.book(id: book.id)?.title == "Dune")
    }

    @Test("Al cargar, un libro guardado sin título pasa a llamarse «Sin título»")
    func loadedBookWithoutTitleGetsDefault() async {
        let saved = [Book(title: "", state: .pending), Book(title: "1984", state: .finished)]
        let viewModel = await makeBookListViewModel(storage: SpyStorageProvider(booksToLoad: saved))

        #expect(viewModel.books.map(\.title) == [BookListViewModel.untitledTitle, "1984"])
    }

    @Test("Cambiar estado actualiza el libro al estado indicado", arguments: ReadingState.allCases)
    func updateStateChangesBookState(targetState: ReadingState) async {
        let book = Book(title: "El marciano", state: .pending)
        let viewModel = await makeBookListViewModel(storage: SpyStorageProvider(booksToLoad: [book]))

        viewModel.updateState(id: book.id, to: targetState)
        #expect(viewModel.book(id: book.id)?.state == targetState)
    }

    @Test("Editar un libro modifica solo ese libro y deja intactos los demás")
    func updateBookChangesOnlyTarget() async {
        let first = Book(title: "Primero", author: "Autor A", state: .pending)
        let second = Book(title: "Segundo", author: "Autor B", state: .reading)
        let viewModel = await makeBookListViewModel(storage: SpyStorageProvider(booksToLoad: [first, second]))

        var edited = first
        edited.title = "Primero editado"
        edited.state = .finished
        viewModel.updateBook(edited)

        #expect(viewModel.books == [edited, second])
    }

    @Test("Borrar elimina el libro de la lista")
    func removeBookDeletesTarget() async {
        let keep = Book(title: "Se queda")
        let drop = Book(title: "Se borra")
        let viewModel = await makeBookListViewModel(storage: SpyStorageProvider(booksToLoad: [keep, drop]))

        viewModel.removeBook(id: drop.id)

        #expect(viewModel.books == [keep])
        #expect(viewModel.book(id: drop.id) == nil)
    }

    @Test("Operar con un id inexistente no cambia la lista")
    func unknownIDChangesNothing() async {
        let initial = [Book(title: "Único")]
        let viewModel = await makeBookListViewModel(storage: SpyStorageProvider(booksToLoad: initial))
        let unknownID = UUID()

        viewModel.updateState(id: unknownID, to: .finished)
        viewModel.updateBook(Book(id: unknownID, title: "Fantasma"))
        viewModel.removeBook(id: unknownID)

        #expect(viewModel.books == initial)
    }

    // MARK: - Guardado

    @Test("Cada cambio en el ViewModel se guarda en el proveedor de almacenamiento")
    func everyMutationIsSaved() async {
        let storage = SpyStorageProvider()
        let viewModel = await makeBookListViewModel(storage: storage)

        let id = viewModel.addBook()
        await viewModel.lastSave?.value
        #expect(storage.savedLists.last == viewModel.books)

        var edited = viewModel.book(id: id)!
        edited.title = "Libro guardado"
        viewModel.updateBook(edited)
        await viewModel.lastSave?.value
        #expect(storage.savedLists.last?.first?.title == "Libro guardado")

        viewModel.removeBook(id: id)
        await viewModel.lastSave?.value
        #expect(storage.savedLists.last == [])
    }

    // MARK: - Patrón Observer con plugins

    @Test("Al borrar un libro se avisa a los DataPlugin antes y después en orden")
    func removeNotifiesDataPluginsInOrder() async {
        let book = Book(title: "Con aviso")
        let registry = PluginRegistry()
        let spyPlugin = SpyDataPlugin()
        registry.register(spyPlugin)

        let viewModel = await makeBookListViewModel(
            storage: SpyStorageProvider(booksToLoad: [book]),
            registry: registry
        )

        viewModel.removeBook(id: book.id)
        #expect(spyPlugin.events == ["antes de borrar «Con aviso»", "después de borrar"])
    }
}
