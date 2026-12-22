#if Recordatorios && FechaObjetivo
import SwiftUI

extension RemindersViewModel: ViewPlugin, BookListPlugin {
    var isEnabled: Bool { config.enableReminders }

    func settingsView() -> some View {
        let config = self.config
        PluginSettingToggle("Recordatorios", isOn: Binding(
            get: { config.enableReminders },
            set: { config.enableReminders = $0 }
        ))
    }

    func bookListHeaderView(books: [Book]) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Recordatorios")
                .font(.subheadline)
                .bold()
            remindersBanner(books: books)
        }
    }
}

// MARK: - Vistas previas (Sesión 10)
// Usan un almacenamiento en memoria que no guarda nada en disco, para que la vista previa
// no sobrescriba los datos reales del usuario.

private final class PreviewDueDateStorage: DueDateStorageProvider {
    func loadDueDates() async throws -> [BookDueDate] { [] }
    func saveDueDates(_ dueDates: [BookDueDate]) async throws {}
}

#Preview("Recordatorios · con libros a punto de vencer") {
    let config = AppConfig(defaults: UserDefaults(suiteName: "ReadItPreview")!)
    let books = MockStorageProvider.exampleBooks
    let dueDates = {
        let vm = DueDateViewModel(config: config, storageProvider: PreviewDueDateStorage())
        vm.setDueDate(Date(timeIntervalSinceNow: 2 * 86_400), for: books[0].id)
        vm.setDueDate(Date(timeIntervalSinceNow: -86_400), for: books[1].id)
        return vm
    }()
    let vm = RemindersViewModel(config: config, dueDateVM: dueDates)
    vm.bookListHeaderView(books: books)
        .padding()
}

#Preview("Recordatorios · hábito hecho y nada urgente") {
    let config = AppConfig(defaults: UserDefaults(suiteName: "ReadItPreview")!)
    let dueDates = DueDateViewModel(config: config, storageProvider: PreviewDueDateStorage())
    let vm = {
        let vm = RemindersViewModel(config: config, dueDateVM: dueDates)
        vm.readToday = true
        return vm
    }()
    vm.bookListHeaderView(books: MockStorageProvider.exampleBooks)
        .padding()
}
#endif