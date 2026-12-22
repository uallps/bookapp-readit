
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

// MARK: - Preview Storage

private final class PreviewNotesStorageProvider: NotesStorageProvider {
    func loadNotes() async throws -> [BookNotes] {
        []
    }

    func saveNotes(_ items: [BookNotes]) async throws {}
}

// MARK: - Previews

#Preview("Notas con contenido") {
    let book = MockStorageProvider.exampleBooks[0]

    let vm = {
        let model = NotesViewModel(
            config: AppConfig(
                defaults: UserDefaults(suiteName: "ReadItPreview")!
            ),
            storageProvider: PreviewNotesStorageProvider()
        )

        model.setNotes([
            Note(text: "Una reflexión importante del libro.", page: 12),
            Note(text: "Este personaje me ha llamado la atención."),
            Note(text: "Releer este fragmento.", page: 45)
        ], for: book.id)

        return model
    }()

    Form {
        vm.bookDetailView(for: book)
    }
}

#Preview("Notas sin contenido") {
    let book = MockStorageProvider.exampleBooks[0]

    let vm = NotesViewModel(
        config: AppConfig(
            defaults: UserDefaults(suiteName: "ReadItPreview")!
        ),
        storageProvider: PreviewNotesStorageProvider()
    )

    Form {
        vm.bookDetailView(for: book)
    }
}
#endif
