#if Estadisticas
import SwiftUI

// MARK: - ViewPlugin: Estadísticas solo aporta su ajuste (Sesión 8)
// No añade nada a la fila ni al detalle: usa las implementaciones por defecto (EmptyView).
// Su pantalla sigue en el menú de ReadItApp.

extension StatsViewModel: ViewPlugin {
    /// El ajuste «Activar estadísticas».
    var isEnabled: Bool { config.enableStats }

    func settingsView() -> some View {
        // GTK4: capturar en una variable local antes de crear el Binding.
        let config = self.config
        PluginSettingToggle("Estadísticas", isOn: Binding(
            get: { config.enableStats },
            set: { config.enableStats = $0 }
        ))
    }
}
#endif
