import SwiftUI

#if Notas
/// Sección «Notas y citas» del detalle: el campo para añadir una nota (con su página) y la lista.
// Es una función del ViewModel y no un `struct View` aparte: en GTK, una vista con @State,
// @Environment o un ViewModel guardado va en su propio contenedor, que no se estira a todo el
// ancho y en el detalle no deja escribir en los campos. Así funciona como Valoración.
extension NotesViewModel {
    @ViewBuilder
    func notesSection(bookId: UUID) -> some View {
        // GTK4: capturar en variables locales antes de los Binding.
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

                // Sin .disabled: el borrador no redibuja la vista; addDraftNote ignora una nota vacía.
                Button("Añadir") {
                    vm.addDraftNote(to: id)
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
                    }
                    .padding(8)
                    .background(Color.gray.opacity(0.1))
                    .cornerRadius(8)
                }
            }
        }
    }

    /// Guarda la nota escrita en el detalle (con su página, si es un número) y vacía los campos.
    func addDraftNote(to bookId: UUID) {
        let text = draftText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        let note = Note(text: text, page: Int(draftPage.trimmingCharacters(in: .whitespaces)))
        draftText = ""
        draftPage = ""
        setNotes(getNotes(bookId: bookId) + [note], for: bookId)
    }
}
#endif
