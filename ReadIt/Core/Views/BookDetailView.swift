import SwiftUI

/// Detalle de un libro.
struct BookDetailView: View {
    @Binding var book: Book
#if Categorias
    let availableCategories: [String]
#endif
    @Environment(AppConfig.self) private var config

#if Notas
    @Environment(NotesViewModel.self) private var notesVM
#endif

#if Prioridades
    @Environment(PriorityViewModel.self) private var priorityVM
#endif

#if ListaDeseos
    @Environment(WishlistViewModel.self) private var wishlistVM
#endif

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

#if Prioridades
            if config.showPriorities {
                let vm = priorityVM
                let bookId = book.id
                Section(header: Text("Prioridad de lectura")) {
                    Picker("Prioridad", selection: Binding(
                        get: { vm.getPriority(bookId: bookId) },
                        set: { vm.setPriority($0, for: bookId) }
                    )) {
                        Text("Sin prioridad").tag(Priority?.none)
                        ForEach(Priority.allCases, id: \.self) { priority in
                            Text(priority.rawValue).tag(Priority?.some(priority))
                        }
                    }
                    .pickerStyle(.segmented)
                }
            }
#endif

#if ListaDeseos
            if config.enableWishlist {
                let vm = wishlistVM
                let bookId = book.id
                Section(header: Text("Lista de Deseos")) {
                    Toggle("En lista de deseos / Por comprar", isOn: Binding(
                        get: { vm.isInWishlist(bookId: bookId) },
                        set: { vm.setWishlist($0, for: bookId) }
                    ))
                }
            }
#endif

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

#if Notas
            if config.enableNotes {
                let vm = notesVM
                let bookId = book.id
                Section {
                    NotesListView(notes: Binding(
                        get: { vm.getNotes(bookId: bookId) },
                        set: { vm.setNotes($0, for: bookId) }
                    ))
                }
            }
#endif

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