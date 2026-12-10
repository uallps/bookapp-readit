#if Temporizador
import SwiftUI

// MARK: - ViewPlugin: el Temporizador solo aporta su ajuste (Sesión 8)
// No añade nada a la fila ni al detalle: usa las implementaciones por defecto (EmptyView)
// y el registro lo salta en esos puntos. Su pantalla sigue en el menú de ReadItApp.

extension ReadingTimerViewModel: ViewPlugin {
    /// El ajuste «Activar temporizador de lectura».
    var isEnabled: Bool { config.enableTimer }

    func settingsView() -> some View {
        // GTK4: capturar en una variable local antes de crear el Binding.
        let config = self.config
        PluginSettingToggle("Temporizador de lectura", isOn: Binding(
            get: { config.enableTimer },
            set: { config.enableTimer = $0 }
        ))
    }
}
#endif
