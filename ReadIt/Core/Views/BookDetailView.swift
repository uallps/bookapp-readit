import SwiftUI

/// Detalle de un libro.
struct BookDetailView: View {
    @Binding var book: Book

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
            // Cabecera: el libro de un vistazo (se actualiza al editar los campos de abajo).
            Section {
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

            Section(header: Text("Información del libro")) {
                labeledField("Título") {
                    TextField("Título del libro", text: $book.title)
                }

                labeledField("Autor") {
                    TextField("Autor", text: Binding(
                        get: { book.author ?? "" },
                        set: { book.author = $0.isEmpty ? nil : $0 }
                    ))
                }
            }

            Section(header: Text("Estado")) {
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
#if os(macOS)
        // En Mac, el Form por defecto va en columnas y centrado; así se ve agrupado y a todo el ancho, como en iPhone y Linux.
        .formStyle(.grouped)
#endif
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