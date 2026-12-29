#if BusquedaISBN
import Foundation
import SwiftUI

/// Integración visual del plugin O11 (Datos por ISBN) con los puntos de extensión de `ViewPlugin`.
extension ISBNLookupViewModel: ViewPlugin {
    var isEnabled: Bool { config.enableISBNLookup }

    func bookRowView(for book: Book) -> some View {
        ISBNRowBadge(hasSavedInfo: savedInfo(for: book.id) != nil)
    }

    func bookDetailView(for book: Book) -> some View {
        isbnDetailSection(for: book)
    }

    func settingsView() -> some View {
        let config = self.config
        PluginSettingToggle("Datos por ISBN (Open Library)", isOn: Binding(
            get: { config.enableISBNLookup },
            set: { config.enableISBNLookup = $0 }
        ))
    }
}

/// Etiqueta discreta en la fila de los libros que tienen datos de Open Library guardados.
struct ISBNRowBadge: View {
    let hasSavedInfo: Bool

    var body: some View {
        if hasSavedInfo {
            Text("ISBN")
                .bookChip(Color(red: 0.08, green: 0.56, blue: 0.62))
        }
    }
}

// MARK: - Dobles para vistas previas (sin red ni disco)

private final class PreviewISBNLookupService: ISBNLookupService {
    let result: Result<ISBNBookInfo, ISBNLookupError>

    init(result: Result<ISBNBookInfo, ISBNLookupError>) {
        self.result = result
    }

    func lookUp(isbn: String) async throws -> ISBNBookInfo {
        try result.get()
    }
}

private final class PreviewISBNStorageProvider: ISBNStorageProvider {
    private var stored: [BookISBNInfo]

    init(initial: [BookISBNInfo] = []) {
        stored = initial
    }

    func loadInfo() async throws -> [BookISBNInfo] {
        stored
    }

    func saveInfo(_ items: [BookISBNInfo]) async throws {
        stored = items
    }
}

private final class PreviewBookLibrary: BookLibrary {
    private var books: [UUID: Book]

    init(books: [Book]) {
        self.books = Dictionary(uniqueKeysWithValues: books.map { ($0.id, $0) })
    }

    func book(id: UUID) -> Book? {
        books[id]
    }

    func updateBook(_ book: Book) {
        books[book.id] = book
    }
}

private let previewISBNBookInfo = ISBNBookInfo(
    isbn: "9780140328721",
    title: "Fantastic Mr. Fox",
    authors: ["Roald Dahl"],
    pages: 96,
    publishDate: "October 1, 1988",
    publishers: ["Puffin Books"],
    coverURL: URL(string: "https://covers.openlibrary.org/b/id/8739161-M.jpg")
)

private func makePreviewISBNViewModel(
    book: Book,
    result: Result<ISBNBookInfo, ISBNLookupError> = .success(previewISBNBookInfo),
    initialSaved: [BookISBNInfo] = []
) -> ISBNLookupViewModel {
    let config = AppConfig(defaults: UserDefaults(suiteName: "ReadItPreview")!)
    return ISBNLookupViewModel(
        config: config,
        service: PreviewISBNLookupService(result: result),
        storage: PreviewISBNStorageProvider(initial: initialSaved),
        library: PreviewBookLibrary(books: [book])
    )
}

// MARK: - Previews

#Preview("ISBN · sin buscar") {
    let book = MockStorageProvider.exampleBooks[0]
    let vm = makePreviewISBNViewModel(book: book)

    Form {
        vm.bookDetailView(for: book)
    }
}

#Preview("ISBN · resultado encontrado") {
    let book = MockStorageProvider.exampleBooks[0]
    let vm = makePreviewISBNViewModel(book: book, result: .success(previewISBNBookInfo))

    Form {
        vm.bookDetailView(for: book)
    }
    .onAppear {
        vm.isbnDrafts[book.id] = previewISBNBookInfo.isbn
        _Concurrency.Task {
            await vm.lookUp(isbn: previewISBNBookInfo.isbn, for: book.id)
        }
    }
}

#Preview("ISBN · sin conexión") {
    let book = MockStorageProvider.exampleBooks[0]
    let vm = makePreviewISBNViewModel(book: book, result: .failure(.network))

    Form {
        vm.bookDetailView(for: book)
    }
    .onAppear {
        vm.isbnDrafts[book.id] = previewISBNBookInfo.isbn
        _Concurrency.Task {
            await vm.lookUp(isbn: previewISBNBookInfo.isbn, for: book.id)
        }
    }
}

#Preview("Fila con ISBN") {
    HStack(spacing: 8) {
        ISBNRowBadge(hasSavedInfo: true)
        ISBNRowBadge(hasSavedInfo: false)
    }
    .padding()
}
#endif
