import SwiftUI

struct SettingsView: View {
    @Environment(AppConfig.self) private var config

    var body: some View {
        @Bindable var config = config
        Form {
            Section(header: Text("Características")) {
        // Punto de extensión: el ajuste de cada plugin (también de los apagados).
        ForEach(PluginRegistry.shared.settingsViews()) { pluginView in pluginView.view }
            }

#if canImport(SwiftData)
            Section(header: Text("Almacenamiento")) {
                Picker("Guardar los libros en", selection: $config.storageType) {
                    ForEach(StorageType.allCases) { type in
                        Text(type.rawValue).tag(type)
                    }
                }
            }
#endif
        }
#if os(macOS)
        // En Mac, el Form por defecto va en columnas y centrado; así se ve agrupado y a todo el ancho, como en iPhone y Linux.
        .formStyle(.grouped)
#endif
        .navigationTitle("Ajustes")
    }
}