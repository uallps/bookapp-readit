import SwiftUI

/// Detalle de un libro.
struct BookDetailView: View {
    @Binding var book: Book
#if Categorias
    let availableCategories: [String]
#endif
    @Environment(AppConfig.self) private var config

#if Valoraciones
    @Environment(RatingsViewModel.self) private var ratingsVM
#endif

#if FechaObjetivo
    @Environment(DueDateViewModel.self) private var dueDateVM
#endif

    var body: some View {
#if os(Linux)
        ScrollView {
            detailForm
        }
        .navigationTitle(book.title.isEmpty ? "Nuevo libro" : book.title)
#else
        detailForm
            .navigationTitle(book.title.isEmpty ? "Nuevo libro" : book.title)
#endif
    }

    private var detailForm: some View {
        Form {
            Section(header: Text("Información del libro")) {
                TextField("Título del libro", text: $book.title)

                TextField("Autor", text: Binding(
                    get: { book.author ?? "" },
                    set: { book.author = $0.isEmpty ? nil : $0 }
                ))
            }

            Section(header: Text("Estado")) {
                Picker("Estado de lectura", selection: $book.state) {
                    ForEach(ReadingState.allCases, id: \.self) { state in
                        Text(state.rawValue).tag(state)
                    }
                }
                .pickerStyle(.segmented)
            }

#if AlertasContenido
            ContentAlertDetailsView(bookId: book.id)
#endif

#if Categorias
            CategoryManagementView(book: $book, availableCategories: availableCategories)
#endif

            // Punto de extensión: las secciones que aporta cada plugin activo, en orden de registro.
            ForEach(PluginRegistry.shared.bookDetailViews(for: book)) { pluginView in
                pluginView.view
            }

#if RegistroActividad
            if config.enableActivityLog {
                BookActivitySectionView(bookId: book.id)
            }
#endif

#if Valoraciones
            if config.enableRatings {
                let vm = ratingsVM
                let bookId = book.id
                Section(header: Text("Valoración y reseña")) {
                    RatingView(rating: Binding(
                        get: { vm.rating(for: bookId) },
                        set: { vm.setRating($0, for: bookId) }
                    ))
                }
            }
#endif

#if FechaObjetivo
            // Fecha objetivo (O2)
            if config.showDueDates {
                let vm = dueDateVM
                let bookId = book.id
                Section(header: Text("Fecha objetivo")) {
                    DueDateView(dueDate: Binding(
                        get: { vm.dueDate(for: bookId) },
                        set: { vm.setDueDate($0, for: bookId) }
                    ))
                }
            }
#endif
        }
    }
}