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
#endif