#if RegistroActividad
import SwiftUI

// MARK: - ViewPlugin: Registro de actividad aporta su sección en el detalle y su ajuste (Sesión 8)
// No añade nada a la fila: usa la implementación por defecto (EmptyView).
// Su pantalla global sigue en el menú de ReadItApp.

extension ActivityLogViewModel: ViewPlugin {
    /// El ajuste «Activar registro de actividad».
    var isEnabled: Bool { config.enableActivityLog }

    func bookDetailView(for book: Book) -> some View {
        activityDetailSection(bookId: book.id)
    }

    func settingsView() -> some View {
        // GTK4: capturar en una variable local antes de crear el Binding.
        let config = self.config
        PluginSettingToggle("Registro de actividad", isOn: Binding(
            get: { config.enableActivityLog },
            set: { config.enableActivityLog = $0 }
        ))
    }
}
#endif
