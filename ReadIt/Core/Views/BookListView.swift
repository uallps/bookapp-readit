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
                        Button("Añadir libro") {
                            viewModel.addBook()
                        }
                    }
                    .navigationTitle("Libros")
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
                    .frame(width: 24, height: 24)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(book.state == .finished ? "Marcar como pendiente" : "Marcar como terminado")

            Button(action: { selectedBookID = book.id }) {
                BookRowView(book: book)
                    .contextMenu {
                        Button("Eliminar libro") {
                            viewModel.removeBook(id: book.id)
                        }
                    }
            }
            .buttonStyle(.plain)
        }
        .bookCard(accent: book.state.color)
    }

    private var backButton: some View {
        Button("<- Back") {
            selectedBookID = nil
        }
        .frame(height: 48)
    }

    /// Binding para que el detalle edite el libro a través del ViewModel.
    private func binding(for book: Book) -> Binding<Book> {
        Binding(
            get: { viewModel.book(id: book.id) ?? book },
            set: { viewModel.updateBook($0) }
        )
    }
}