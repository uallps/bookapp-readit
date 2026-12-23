import SwiftUI

struct BookListView: View {
    @State private var viewModel: BookListViewModel
    @State private var selectedBookID: UUID?

    init(storageProvider: StorageProvider = StorageFactory.makeDefault()) {
        _viewModel = State(wrappedValue: BookListViewModel(storageProvider: storageProvider))
    }

    var body: some View {
        NavigationStack {
            if let book = selectedBook {
                detailView(for: book)
                    .toolbar {
#if os(macOS)
                        ToolbarItem(placement: .navigation) {
                            backButton
                        }
#elseif os(iOS)
                        ToolbarItem(placement: .navigationBarLeading) {
                            backButton
                        }
#else
                        ToolbarItem(placement: .leading) {
                            backButton
                        }
#endif
                    }
            } else {
                bookListContent
                    .toolbar {
                        // Al añadir se abre directamente su detalle, para escribir título y autor.
                        Button("Añadir libro") {
                            openDetail(viewModel.addBook())
                        }
                    }
                    .appNavigationTitle("Libros")
            }
        }
    }

    /// La lista es una columna de tarjetas con scroll (no una List): sin líneas entre filas,
    /// con espacio entre tarjetas, como en el prototipo.
    private var bookListContent: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                // Cabecera: «Mi biblioteca» y cuántos libros hay.
                VStack(alignment: .leading, spacing: 2) {
                    Text("Mi biblioteca")
                        .font(.title2)
                        .bold()
                    Text(viewModel.books.count == 1 ? "1 libro" : "\(viewModel.books.count) libros")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }

                // Punto de extensión: lo que cada plugin de lista activo pone encima de los libros
                // (buscador, filtros, recordatorios), todo junto en una tarjeta.
                let headers = PluginRegistry.shared.bookListHeaderViews(books: viewModel.books)
                if !headers.isEmpty {
                    VStack(alignment: .leading, spacing: 10) {
                        ForEach(headers) { pluginView in
                            // Todo el ancho de la tarjeta: si no, en GTK el filtro con scroll horizontal
                            // se queda en su ancho mínimo y los Spacer no empujan a la derecha.
                            pluginView.view
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                    .bookCard()
                }

                if filteredBooks.isEmpty {
                    Text(viewModel.books.isEmpty
                         ? "Todavía no hay libros. Pulsa «Añadir libro» para empezar."
                         : "Ningún libro coincide con la búsqueda o los filtros.")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .padding(.vertical, 12)
                }

                ForEach(filteredBooks) { book in
                    bookRow(book: book)
                }
            }
            .padding(16)
        }
    }

    private var selectedBook: Book? {
        guard let selectedBookID else { return nil }
        return viewModel.book(id: selectedBookID)
    }

    private func detailView(for book: Book) -> some View {
        BookDetailView(book: binding(for: book))
    }

    private var filteredBooks: [Book] {
        // Punto de extensión: los plugins de lista activos filtran/ordenan en cadena.
        PluginRegistry.shared.filterBooks(viewModel.books)
    }

    /// Fila con control de estado, acceso al detalle y menú contextual, dentro de una tarjeta.
    private func bookRow(book: Book) -> some View {
        HStack(spacing: 10) {
            Button {
                let newState: ReadingState = book.state == .finished ? .pending : .finished
                viewModel.updateState(id: book.id, to: newState)
            } label: {
                Image(systemName: book.state == .finished ? "checkmark.circle.fill" : "circle")
                    .foregroundColor(book.state.color)
                    .frame(width: 28, height: 28)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(book.state == .finished ? "Marcar como pendiente" : "Marcar como terminado")

            openDetailButton(for: book)
        }
        .bookCard(accent: book.state.color)
    }

    /// La fila (título, autor, chips, estado): al pulsarla se abre el detalle.
    @ViewBuilder
    private func openDetailButton(for book: Book) -> some View {
        let row = BookRowView(book: book)
            .contextMenu {
                Button("Eliminar libro") {
                    viewModel.removeBook(id: book.id)
                }
            }
#if os(Linux)
        // En GTK un Button, aunque sea .plain, dibuja una línea fina debajo (la sombra del tema).
        // Con un toque sobre la fila se abre igual y la tarjeta queda limpia.
        row.onTapGesture { openDetail(book.id) }
#else
        // En Windows se mantiene el Button: el script de la CI pulsa sobre el título y lo necesita.
        Button(action: { openDetail(book.id) }) {
            row
        }
        .buttonStyle(.plain)
#endif
    }

    private var backButton: some View {
        Button("<- Back") {
            closeDetail()
        }
        .frame(height: 48)
    }

    /// Abre el detalle de un libro y apunta su título por si hay que recuperarlo al volver.
    private func openDetail(_ id: UUID) {
        viewModel.beginEditing(id: id)
        selectedBookID = id
    }

    /// Vuelve a la lista comprobando que el libro no se queda sin título.
    private func closeDetail() {
        if let selectedBookID {
            viewModel.finishEditing(id: selectedBookID)
        }
        selectedBookID = nil
    }

    /// Binding para que el detalle edite el libro a través del ViewModel.
    private func binding(for book: Book) -> Binding<Book> {
        Binding(
            get: { viewModel.book(id: book.id) ?? book },
            set: { viewModel.updateBook($0) }
        )
    }
}

#Preview("Con libros") {
    BookListView(storageProvider: MockStorageProvider())
}

#Preview("Vacía") {
    BookListView(storageProvider: MockStorageProvider(books: []))
}