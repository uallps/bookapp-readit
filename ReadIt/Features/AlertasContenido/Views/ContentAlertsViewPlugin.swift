#if AlertasContenido
import Foundation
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
        PluginSettingToggle("Alertas de contenido", isOn: Binding(
            get: { config.enableContentAlerts },
            set: { config.enableContentAlerts = $0 }
        ))
    }
}

private final class PreviewAlertStorageProvider: AlertStorageProvider {
    private var stored: [BookContentAlert]

    init(initial: [BookContentAlert] = []) {
        stored = initial
    }

    func loadAlerts() async throws -> [BookContentAlert] {
        stored
    }

    func saveAlerts(_ alerts: [BookContentAlert]) async throws {
        stored = alerts
    }
}

private func makePreviewContentAlertsViewModel(sensitiveBookId: UUID? = nil) -> ContentAlertsViewModel {
    let config = AppConfig(defaults: UserDefaults(suiteName: "ReadItPreview")!)
    let initial: [BookContentAlert] = sensitiveBookId.map {
        [BookContentAlert(bookId: $0, hasSensitiveContent: true)]
    } ?? []
    let vm = ContentAlertsViewModel(
        config: config,
        storageProvider: PreviewAlertStorageProvider(initial: initial)
    )
    if let sensitiveBookId {
        vm.setSensitiveContent(true, for: sensitiveBookId)
    }
    return vm
}

#Preview("Fila sensible") {
    ContentAlertBadge(isSensitive: true)
        .padding()
}

#Preview("Fila no sensible") {
    ContentAlertBadge(isSensitive: false)
        .padding()
}

#Preview("Detalle sensible") {
    let book = MockStorageProvider.exampleBooks[0]
    let vm = makePreviewContentAlertsViewModel(sensitiveBookId: book.id)
    Form {
        vm.bookDetailView(for: book)
    }
}

#Preview("Detalle no sensible") {
    let book = MockStorageProvider.exampleBooks[1]
    let vm = makePreviewContentAlertsViewModel()
    Form {
        vm.bookDetailView(for: book)
    }
}
#endif
