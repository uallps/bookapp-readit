#if Notas
import SwiftUI

extension NotesViewModel: ViewPlugin {
    var isEnabled: Bool { config.enableNotes }

    func bookDetailView(for book: Book) -> some View {
        notesSection(bookId: book.id)
    }

    func settingsView() -> some View {
        let config = self.config
        return PluginSettingToggle("Notas y citas", isOn: Binding(
            get: { config.enableNotes },
            set: { config.enableNotes = $0 }
        ))
    }
}
#endif