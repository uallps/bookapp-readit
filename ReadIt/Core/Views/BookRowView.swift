import SwiftUI

/// Fila de un libro con insignias en formato pastilla (pill).
struct BookRowView: View {
    let book: Book
    let showDueDates: Bool

    @Environment(AppConfig.self) private var config

#if Categorias
    @Environment(CategoriesViewModel.self) private var categoriesVM
#endif
#if AlertasContenido
    @Environment(ContentAlertsViewModel.self) private var alertsVM
#endif
#if FechaObjetivo
    @Environment(DueDateViewModel.self) private var dueDateVM
#endif

    var body: some View {
        HStack(alignment: .center, spacing: 10) {
            // Columna izquierda: título, autor y lo que aporten los plugins
            VStack(alignment: .leading, spacing: 4) {
                Text(book.title)
                    .font(.headline)

                if let author = book.author {
                    Text(author)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }

#if Categorias
                let bookCategories = categoriesVM.categories(for: book.id)
                if config.enableCategories, !bookCategories.isEmpty {
                    Text("Categorías: \(bookCategories.joined(separator: ", "))")
                        .bookCaption()
                }
#endif

#if FechaObjetivo
                // Fecha objetivo (O2)
                if showDueDates, let dueDate = dueDateVM.dueDate(for: book.id) {
                    Text("Vence: \(dueDate.formatted(date: .abbreviated, time: .omitted))")
                        .bookCaption()
                }
#endif

                // Punto de extensión: lo que aporta cada plugin activo, en orden de registro.
                ForEach(PluginRegistry.shared.bookRowViews(for: book)) { pluginView in
                    pluginView.view
                }
            }

            Spacer()

            // Columna derecha: estado de lectura y aviso +18, centrados verticalmente.
            HStack(spacing: 8) {
                Text(book.state.rawValue)
                    .font(.caption)
                    .bold()
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(
                        Capsule()
                            .fill(colorForState(book.state))
                    )
                    .foregroundColor(.white)

#if AlertasContenido
                ContentAlertBadge(isSensitive: alertsVM.hasSensitiveContent(for: book.id))
#endif
            }
        }
        .padding(.vertical, 4)
    }

    private func colorForState(_ state: ReadingState) -> Color {
        switch state {
        case .pending: return .gray
        case .reading: return .blue
        case .finished: return .green
        }
    }
}