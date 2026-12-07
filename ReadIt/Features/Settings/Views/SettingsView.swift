import SwiftUI

struct SettingsView: View {
    @Environment(AppConfig.self) private var config

    var body: some View {
        @Bindable var config = config
        CardPage("Ajustes", subtitle: "Activa o desactiva cada característica") {
            CardSection("Características") {
                // Punto de extensión: el ajuste de cada plugin (también de los apagados).
                let settings = PluginRegistry.shared.settingsViews()
                if settings.isEmpty {
                    Text("Este producto no tiene características opcionales.")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                ForEach(settings) { pluginView in
                    pluginView.view
                }
            }

#if canImport(SwiftData)
            CardSection("Almacenamiento") {
                Picker("Guardar los libros en", selection: $config.storageType) {
                    ForEach(StorageType.allCases) { type in
                        Text(type.rawValue).tag(type)
                    }
                }
            }
#endif
        }
        .navigationTitle("Ajustes")
    }
}