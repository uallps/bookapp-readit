#if RegistroActividad
import SwiftUI

/// Sección embebida dentro de BookDetailView para registrar y consultar la actividad de un libro (O9).
// Es una función del ViewModel y no un `struct View` aparte: en GTK, una vista con @State,
// @Environment o un ViewModel guardado va en su propio contenedor, que no se estira a todo el
// ancho y en el detalle no deja escribir en los campos. Así funciona como Valoración.
extension ActivityLogViewModel {
    @ViewBuilder
    func activityDetailSection(bookId: UUID) -> some View {
        // GTK4: capturar en variables locales antes de los Binding.
        let vm = self
        let currentBookId = bookId
        let bookEntries = vm.entries(for: currentBookId)

        DetailSection("Registro de actividad") {
            HStack(spacing: 8) {
                TextField("Ej. Leídos 2 capítulos hoy", text: Binding(
                    get: { vm.detailDraft },
                    set: { vm.detailDraft = $0 }
                ))
                // Sin .disabled: el borrador no redibuja la vista; si está vacío, no hace nada.
                Button("Añadir") {
                    let note = vm.detailDraft.trimmingCharacters(in: .whitespacesAndNewlines)
                    guard !note.isEmpty else { return }
                    vm.detailDraft = ""
                    vm.addEntry(for: currentBookId, note: note)
                }
            }

            if bookEntries.isEmpty {
                Text("Sin actividad registrada para este libro")
                    .font(.caption)
                    .foregroundColor(.secondary)
            } else {
                ForEach(bookEntries) { entry in
                    HStack(alignment: .top, spacing: 8) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(entry.note)
                                .font(.subheadline)
                            Text(ActivityLogViewModel.formatDate(entry.date))
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        Spacer()
                        Button("Eliminar") {
                            vm.removeEntry(id: entry.id)
                        }
                        .font(.caption)
                    }
                    .padding(.vertical, 2)
                }
            }
        }
    }

    static func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}

/// Vista global del historial de actividad de lectura (O9).
struct ActivityLogView: View {
    @Environment(AppConfig.self) private var config
    @Environment(ActivityLogViewModel.self) private var activityVM
    @State private var books: [Book] = []
    @State private var selectedBookId: UUID?
    @State private var newNote: String = ""

    var body: some View {
        let vm = activityVM
        let provider = config.storageType.makeProvider()
        let allEntries = vm.allEntries()

        CardPage("Actividad", subtitle: "Lo que vas leyendo cada día") {
            HStack(spacing: 12) {
                StatTile(value: "\(allEntries.count)", label: "Entradas registradas")
                StatTile(value: "\(vm.activeDaysCount)", label: "Días con actividad", color: .green)
            }

            CardSection("Registrar nueva actividad") {
                if books.isEmpty {
                    Text("Añade al menos un libro en la biblioteca para registrar actividad.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                } else {
                    Picker("Libro", selection: $selectedBookId) {
                        ForEach(books) { book in
                            Text(book.title.isEmpty ? "Sin título" : book.title)
                                .tag(UUID?.some(book.id))
                        }
                    }

                    TextField("¿Qué has leído hoy?", text: $newNote)

                    Button("Guardar entrada") {
                        guard let bookId = selectedBookId ?? books.first?.id else { return }
                        let noteToSave = newNote
                        vm.addEntry(for: bookId, note: noteToSave)
                        newNote = ""
                    }
                    .disabled(newNote.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }

            CardSection("Historial reciente") {
                if allEntries.isEmpty {
                    Text("Todavía no hay entradas de actividad.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                } else {
                    ForEach(allEntries) { entry in
                        HStack(alignment: .top, spacing: 8) {
                            VStack(alignment: .leading, spacing: 3) {
                                Text(bookTitle(for: entry.bookId))
                                    .font(.headline)
                                Text(entry.note)
                                    .font(.subheadline)
                                Text(ActivityLogViewModel.formatDate(entry.date))
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            Spacer()
                            Button("Eliminar") {
                                vm.removeEntry(id: entry.id)
                            }
                            .font(.caption)
                        }
                        .padding(.vertical, 2)
                    }
                }
            }
        }
        .navigationTitle("Actividad")
        .onAppear {
            loadBooks(using: provider)
        }
    }

    private func bookTitle(for bookId: UUID) -> String {
        if let book = books.first(where: { $0.id == bookId }) {
            return book.title.isEmpty ? "Libro sin título" : book.title
        }
        return "Libro (\(bookId.uuidString.prefix(8)))"
    }

    private func loadBooks(using provider: StorageProvider) {
        _Concurrency.Task {
            do {
                let loaded = try await provider.loadBooks()
                books = loaded
                if selectedBookId == nil || !loaded.contains(where: { $0.id == selectedBookId }) {
                    selectedBookId = loaded.first?.id
                }
            } catch {
                print("Registro de actividad: no se pudieron cargar los libros: \(error)")
            }
        }
    }
}
#endif
