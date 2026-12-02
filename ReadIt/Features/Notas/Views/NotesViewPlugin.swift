#if Notas
import SwiftUI

extension NotesViewModel: ViewPlugin {
    var isEnabled: Bool { config.enableNotes }

    func bookDetailView(for book: Book) -> some View {
        let vm = self
        let bookId = book.id
        return Section(header: Text("Notas y citas")) {
            NotesListView(notes: Binding(
                get: { vm.getNotes(bookId: bookId) },
                set: { vm.setNotes($0, for: bookId) }
            ))
        }
    }

    func settingsView() -> some View {
        let config = self.config
        return Toggle("Activar notas y citas", isOn: Binding(
            get: { config.enableNotes },
            set: { config.enableNotes = $0 }
        ))
    }
}
#endif