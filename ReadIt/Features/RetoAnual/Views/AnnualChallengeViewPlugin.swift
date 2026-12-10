#if RetoAnual
import SwiftUI

// MARK: - ViewPlugin: Reto anual solo aporta su ajuste (Sesión 8)
// No añade nada a la fila ni al detalle: usa las implementaciones por defecto (EmptyView).
// Su pantalla sigue en el menú de ReadItApp.

extension AnnualChallengeViewModel: ViewPlugin {
    /// El ajuste «Activar reto anual».
    var isEnabled: Bool { config.enableAnnualChallenge }

    func settingsView() -> some View {
        // GTK4: capturar en una variable local antes de crear el Binding.
        let config = self.config
        PluginSettingToggle("Reto anual", isOn: Binding(
            get: { config.enableAnnualChallenge },
            set: { config.enableAnnualChallenge = $0 }
        ))
    }
}
#endif
