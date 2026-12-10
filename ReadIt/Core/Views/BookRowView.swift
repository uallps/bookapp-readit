import SwiftUI

/// Fila de un libro: título y autor, debajo los chips que aporten los plugins,
/// y a la derecha el estado de lectura.
struct BookRowView: View {
    let book: Book

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(book.title.isEmpty ? "Sin título" : book.title)
                    .font(.headline)
                    .lineLimit(1)

                if let author = book.author, !author.isEmpty {
                    Text(author)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                }

                // Punto de extensión: lo que aporta cada plugin activo (progreso, prioridad, fecha…),
                // en una línea de chips y en orden de registro.
                // Sin lineLimit: en GTK los chips se quedaban en «…» aunque hubiera sitio.
#if os(iOS)
                // iPhone: los chips saltan de línea si no caben.
                ChipFlowLayout(spacing: 6) {
                    ForEach(PluginRegistry.shared.bookRowViews(for: book)) { pluginView in
                        pluginView.view
                    }
                }
#else
                HStack(spacing: 6) {
                    ForEach(PluginRegistry.shared.bookRowViews(for: book)) { pluginView in
                        pluginView.view
                    }
                }
#endif
            }

            Spacer()

            // Estado de lectura, centrado verticalmente.
            Text(book.state.label)
                .bookBadge(book.state.color)
        }
    }
}
