#if AlertasContenido
import SwiftUI

extension ContentAlertsViewModel: ViewPlugin {
    var isEnabled: Bool { config.enableContentAlerts }

    func bookRowView(for book: Book) -> some View {
        ContentAlertBadge(isSensitive: hasSensitiveContent(for: book.id))
    }

    func bookDetailView(for book: Book) -> some View {
        contentAlertDetailSection(bookId: book.id)
    }

    func settingsView() -> some View {
        let config = self.config
        Toggle("Mostrar alertas de contenido sensible", isOn: Binding(
            get: { config.enableContentAlerts },
            set: { config.enableContentAlerts = $0 }
        ))
    }
}
#endif
