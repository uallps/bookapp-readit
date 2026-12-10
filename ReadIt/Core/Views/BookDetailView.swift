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
#elseif os(Linux)
        // Las secciones van dentro de un ObservationBoundary: al cambiar un dato de un plugin
        // (días de la fecha objetivo, prioridad, estrellas, contenido sensible…) GTK solo vuelve
        // a dibujar lo de dentro, y el ScrollView de fuera conserva la posición. Sin esto, cada
        // cambio redibujaba la pantalla entera y el scroll volvía arriba del todo.
        ScrollView {
            ObservationBoundary {
                VStack(alignment: .leading, spacing: 12) {
                    detailSections
                }
                .padding(16)
            }
        }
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

#if os(Linux)
/// Linux (GTK): una vista con `@Environment` de un objeto va en su propio contenedor, que se
/// vuelve a dibujar él solo cuando cambia algo que ha leído. Se usa para que, en el detalle, los
/// cambios de los plugins no redibujen también el ScrollView (y no se pierda la posición).
private struct ObservationBoundary<Content: View>: View {
    // No se usa: su presencia es lo que hace que SwiftOpenUI cree el contenedor propio.
    @Environment(AppConfig.self) private var config
    let content: () -> Content

    init(@ViewBuilder content: @escaping () -> Content) {
        self.content = content
    }

    var body: some View {
        content()
    }
}
#endif
