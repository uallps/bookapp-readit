#if RegistroActividad
import SwiftUI

/// Sección embebida dentro de BookDetailView para registrar y consultar la actividad de un libro (O9).
struct BookActivitySectionView: View {
    let bookId: UUID
    @Environment(ActivityLogViewModel.self) private var activityVM
    @State private var newNote: String = ""

    var body: some View {
        let vm = activityVM
        let currentBookId = bookId
        let entries = vm.entries(for: currentBookId)

        Section(header: Text("Registro de actividad")) {
            HStack(spacing: 8) {
                TextField("Ej. Leídos 2 capítulos hoy", text: $newNote)
                Button("Añadir") {
                    let noteToSave = newNote
                    vm.addEntry(for: currentBookId, note: noteToSave)
                    newNote = ""
                }
                .disabled(newNote.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }

            if entries.isEmpty {
                Text("Sin actividad registrada para este libro")
                    .font(.caption)
                    .foregroundColor(.secondary)
            } else {
                ForEach(entries) { entry in
                    HStack(alignment: .top, spacing: 8) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(entry.note)
                                .font(.subheadline)
                            Text(Self.formatDate(entry.date))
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

        Form {
            Section(header: Text("Resumen de actividad")) {
                HStack {
                    Text("Total de entradas")
                        .font(.subheadline)
                    Spacer()
                    Text("\(allEntries.count)")
                        .font(.subheadline)
                        .bold()
                }

                HStack {
                    Text("Días con actividad")
                        .font(.subheadline)
                    Spacer()
                    Text("\(vm.activeDaysCount)")
                        .font(.subheadline)
                        .bold()
                }
            }

            Section(header: Text("Registrar nueva actividad")) {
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

            Section(header: Text("Historial reciente")) {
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
                                Text(BookActivitySectionView.formatDate(entry.date))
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
#if os(macOS)
        // En Mac, el Form por defecto va en columnas y centrado; así se ve agrupado y a todo el ancho, como en iPhone y Linux.
        .formStyle(.grouped)
#endif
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
