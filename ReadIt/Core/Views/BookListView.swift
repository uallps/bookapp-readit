import SwiftUI

struct BookListView: View {
    @State private var viewModel: BookListViewModel
    @State private var selectedBookID: UUID?
#if Categorias
    @Environment(CategoriesViewModel.self) private var categoriesViewModel
    @State private var selectedCategory: String?
#endif
#if BusquedaOrden
    @Environment(BookSearchSortViewModel.self) private var searchSortViewModel
#endif
    /// La configuración la crea la app y llega por el entorno: es la misma que edita Ajustes.
    @Environment(AppConfig.self) private var config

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
#if os(Linux)
                ScrollView {
                    bookListContent
                }
                .toolbar {
                    Button("Añadir libro") {
                        viewModel.addBook()
                    }
                }
                .navigationTitle("Libros")
#else
                bookListContent
                    .toolbar {
                        Button("Añadir libro") {
                            viewModel.addBook()
                        }
                    }
                    .navigationTitle("Libros")
#endif
            }
        }
    }

    private var bookListContent: some View {
        List {
#if BusquedaOrden
                    if config.enableSearchAndSort {
                        Section {
                            BookSearchSortControls(viewModel: searchSortViewModel)
                        }
                    }
#endif
#if Recordatorios && FechaObjetivo
                    // Panel de recordatorios y avisos de vencimiento (O3)
                    if config.enableReminders {
                        Section(header: Text("Recordatorios")) {
                            RemindersBannerView(books: viewModel.books)
                        }
                    }
#endif
                    if shouldShowFilterSection {
                        Section {
#if Categorias
                            CategoryFilterView(
                                categories: categories,
                                selectedCategory: $selectedCategory,
                                isAllSelected: isAllCategorySelected
                            ) { }
#endif
                        }
                    }

                    // Punto de extensión: lo que cada plugin de lista activo pone encima de los libros
                    // (en orden de registro), justo debajo de los filtros que aún no son plugins.
                    ForEach(PluginRegistry.shared.bookListHeaderViews(books: viewModel.books)) { pluginView in
                        pluginView.view
                    }

                    ForEach(filteredBooks) { book in
                        bookRow(book: book)
                    }
                }
    }

    private var selectedBook: Book? {
        guard let selectedBookID else { return nil }
        return viewModel.book(id: selectedBookID)
    }

    private func detailView(for book: Book) -> some View {
#if Categorias
        BookDetailView(book: binding(for: book), availableCategories: categories)
#else
        BookDetailView(book: binding(for: book))
#endif
    }

#if Categorias
    private var categories: [String] {
        categoriesViewModel.categories(in: viewModel.books)
    }

    private var isAllCategorySelected: Bool {
        selectedCategory == nil
    }
#endif

    private var filteredBooks: [Book] {
        // Punto de extensión: los plugins de lista activos filtran/ordenan en cadena.
        var books = PluginRegistry.shared.filterBooks(viewModel.books)
#if Categorias
        if config.enableCategories, selectedCategory != nil {
            books = categoriesViewModel.filteredBooks(books, by: selectedCategory)
        }
#endif
#if BusquedaOrden
        if config.enableSearchAndSort {
            books = searchSortViewModel.filteredAndSortedBooks(books)
        }
#endif
        return books
    }

    private var shouldShowFilterSection: Bool {
#if Categorias
        if config.enableCategories { return true }
#endif
        return false
    }

    /// Fila con control de estado, acceso al detalle y menú contextual.
    private func bookRow(book: Book) -> some View {
        HStack(spacing: 8) {
            Button {
                let newState: ReadingState = book.state == .finished ? .pending : .finished
                viewModel.updateState(id: book.id, to: newState)
            } label: {
                Image(systemName: book.state == .finished ? "checkmark.circle.fill" : "circle")
                    .frame(width: 24, height: 24)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(book.state == .finished ? "Marcar como pendiente" : "Marcar como terminado")

            Button(action: { selectedBookID = book.id }) {
                BookRowView(
                    book: book,
                    showDueDates: config.showDueDates
                )
                .contextMenu {
                    Button("Eliminar libro") {
                        viewModel.removeBook(id: book.id)
                    }
                }
            }
            .buttonStyle(.plain)
        }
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