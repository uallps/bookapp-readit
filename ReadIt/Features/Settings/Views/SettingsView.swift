import SwiftUI

struct SettingsView: View {
    @Environment(AppConfig.self) private var config

    var body: some View {
        @Bindable var config = config
        Form {
            Section(header: Text("Características")) {
                // Punto de extensión: el ajuste de cada plugin (también de los apagados).
                ForEach(PluginRegistry.shared.settingsViews()) { pluginView in
                    pluginView.view
                }
#if FechaObjetivo
                // Fecha objetivo (O2)
                Toggle("Mostrar fecha objetivo", isOn: $config.showDueDates)
#endif
#if Recordatorios
                // Recordatorios (O3)
                Toggle("Activar recordatorios", isOn: $config.enableReminders)
#endif
#if Valoraciones
                Toggle("Activar valoraciones y reseñas", isOn: $config.enableRatings)
#endif
#if Estadisticas
                Toggle("Activar estadísticas", isOn: $config.enableStats)
#endif
#if RetoAnual
                Toggle("Activar reto anual", isOn: $config.enableAnnualChallenge)
#endif
#if RegistroActividad
                Toggle("Activar registro de actividad", isOn: $config.enableActivityLog)
#endif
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