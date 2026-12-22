
import SwiftUI

#if Notas
/// Sección «Notas y citas» del detalle del libro.
extension NotesViewModel {
    @ViewBuilder
    func notesSection(bookId: UUID) -> some View {
        let vm = self
        let id = bookId
        let notes = vm.getNotes(bookId: id)

        DetailSection("Notas y citas") {
            HStack(spacing: 8) {
                PlainTextField("Escribe una nota o cita...", text: Binding(
                    get: { vm.draftText },
                    set: { vm.draftText = $0 }
                ))

                PlainTextField("Pág.", text: Binding(
                    get: { vm.draftPage },
                    set: { vm.draftPage = $0 }
                ))
                .frame(width: 60)

                Button(vm.editingNoteId == nil ? "Añadir" : "Guardar cambios") {
                    if let noteId = vm.editingNoteId {
                        vm.editNote(
                            id: noteId,
                            in: id,
                            text: vm.draftText,
                            page: Int(vm.draftPage.trimmingCharacters(in: .whitespaces))
                        )
                        vm.cancelEditing()
                    } else {
                        vm.addDraftNote(to: id)
                    }
                }

                if vm.editingNoteId != nil {
                    Button("Cancelar") {
                        vm.cancelEditing()
                    }
                }
            }

            if notes.isEmpty {
                Text("No hay notas guardadas para este libro.")
                    .font(.caption)
                    .foregroundColor(.secondary)
            } else {
                ForEach(notes) { note in
                    HStack {
                        VStack(alignment: .leading) {
                            Text(note.text)
                                .font(.body)

                            if let page = note.page {
                                Text("Pág. \(page)")
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                            }
                        }

                        Spacer()

                        Button("Editar") {
                            vm.startEditing(note)
                        }

                        Button("Borrar") {
                            vm.deleteNote(id: note.id, from: id)
                        }
                    }
                    .padding(8)
                    .background(Color.gray.opacity(0.1))
                    .cornerRadius(8)
                }
            }
        }
    }

    /// Añade una nota nueva.
    func addDraftNote(to bookId: UUID) {
        let text = draftText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }

        let note = Note(
            text: text,
            page: Int(draftPage.trimmingCharacters(in: .whitespaces))
        )

        draftText = ""
        draftPage = ""
        setNotes(getNotes(bookId: bookId) + [note], for: bookId)
    }

    /// Empieza a editar una nota.
    func startEditing(_ note: Note) {
        editingNoteId = note.id
        draftText = note.text
        draftPage = note.page.map { String($0) } ?? ""
    }

    /// Cancela la edición y limpia los campos.
    func cancelEditing() {
        editingNoteId = nil
        draftText = ""
        draftPage = ""
    }
}
#endif
