import SwiftUI

/// Detalle de un libro.
struct BookDetailView: View {
    @Binding var book: Book

    var body: some View {
        detailContent
            .navigationTitle(book.title.isEmpty ? "Nuevo libro" : book.title)
    }

    /// En Mac e iPhone, un Form nativo. En Linux y Windows, una columna de tarjetas con scroll,
    /// como «Mi biblioteca»: cada bloque (y el de cada plugin) es un DetailSection.
    @ViewBuilder
    private var detailContent: some View {
#if os(macOS) || os(iOS)
        Form {
            detailSections
        }
#if os(macOS)
        // En Mac, el Form por defecto va en columnas y centrado; así se ve agrupado y a todo el ancho.
        .formStyle(.grouped)
#endif
#else
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                detailSections
            }
            .padding(16)
        }
#endif
    }

    @ViewBuilder
    private var detailSections: some View {
        // Cabecera: el libro de un vistazo (se actualiza al editar los campos de abajo).
        DetailSection(accent: book.state.color) {
            HStack(alignment: .center, spacing: 12) {
                Image(systemName: "books.vertical.fill")
                    .font(.title2)
                    .foregroundColor(book.state.color)
                VStack(alignment: .leading, spacing: 2) {
                    Text(book.title.isEmpty ? "Nuevo libro" : book.title)
                        .font(.title2)
                        .bold()
                    if let author = book.author, !author.isEmpty {
                        Text(author)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                }
                Spacer()
                Text(book.state.label)
                    .bookBadge(book.state.color)
            }
            .padding(.vertical, 6)
        }

        DetailSection("Información del libro") {
            labeledField("Título") {
                TextField("Título del libro", text: $book.title)
            }

            // Núcleo común: el título no puede quedar vacío. Al volver a la lista, un libro nuevo
            // sin título se descarta y uno que ya existía recupera su título anterior.
            if book.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                Text("El título no puede estar vacío")
                    .font(.caption)
                    .foregroundColor(.red)
            }

            labeledField("Autor") {
                TextField("Autor", text: Binding(
                    get: { book.author ?? "" },
                    set: { book.author = $0.isEmpty ? nil : $0 }
                ))
            }
        }

        DetailSection("Estado") {
            Picker("Estado de lectura", selection: $book.state) {
                ForEach(ReadingState.allCases, id: \.self) { state in
                    Text(state.label).tag(state)
                }
            }
            .pickerStyle(.segmented)
        }

        // Punto de extensión: las secciones que aporta cada plugin activo, en orden de registro.
        ForEach(PluginRegistry.shared.bookDetailViews(for: book)) { pluginView in
            pluginView.view
        }
    }

    /// Campo con su nombre delante («Título», «Autor»). En Linux y Windows el TextField solo
    /// muestra el texto gris mientras está vacío, así que sin esto no se sabe qué es cada campo.
    /// En Mac e iPhone el propio Form ya pone el nombre, así que ahí se deja el campo tal cual.
    @ViewBuilder
    private func labeledField<Field: View>(_ label: String, @ViewBuilder field: () -> Field) -> some View {
#if os(macOS) || os(iOS)
        field()
#else
        HStack(spacing: 12) {
            Text(label)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .frame(width: 60, alignment: .leading)
            field()
        }
#endif
    }
}

#Preview("Libro en lectura") {
    NavigationStack {
        BookDetailView(book: .constant(Book(title: "El nombre del viento", author: "Patrick Rothfuss", state: .reading)))
    }
}

#Preview("Nuevo libro") {
    NavigationStack {
        BookDetailView(book: .constant(Book(title: "", state: .pending)))
    }
}