import Foundation
import SwiftUI

struct SettingsView: View {
    @Environment(AppConfig.self) private var config

    var body: some View {
        @Bindable var config = config
        let sections = PluginRegistry.shared.settingsSections()
        let allItems = sections.flatMap(\.items)
        let activeCount = allItems.filter(\.isEnabled).count

        CardPage("Ajustes", subtitle: "Activa o desactiva cada característica") {
            if !allItems.isEmpty {
                HStack(spacing: 12) {
                    StatTile(
                        value: "\(activeCount) / \(allItems.count)",
                        label: "Características activas",
                        color: .readItOrange
                    )
                    StatTile(
                        value: "\(allItems.count - activeCount)",
                        label: "Desactivadas",
                        color: .gray
                    )
                }
            }

            if sections.isEmpty {
                CardSection("Características") {
                    Text("Este producto no tiene características opcionales.")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
            } else {
                VStack(alignment: .leading, spacing: 18) {
                    ForEach(sections) { section in
                        let sectionActive = section.items.filter(\.isEnabled).count
                        VStack(alignment: .leading, spacing: 10) {
                            HStack(spacing: 8) {
                                RoundedRectangle(cornerRadius: 2)
                                    .fill(section.category.accentColor)
                                    .frame(width: 4, height: 16)
                                Text(section.category.title)
                                    .font(.headline)
                                Spacer()
                                Text("\(sectionActive) / \(section.items.count)")
                                    .bookChip(section.category.accentColor)
                            }

#if os(iOS)
                            VStack(spacing: 10) {
                                ForEach(section.items) { item in
                                    settingCard(item, accent: section.category.accentColor)
                                }
                            }
#else
                            VStack(alignment: .leading, spacing: 12) {
                                ForEach(Array(stride(from: 0, to: section.items.count, by: 2)), id: \.self) { rowStart in
                                    HStack(alignment: .top, spacing: 12) {
                                        settingCard(section.items[rowStart], accent: section.category.accentColor)
                                        if rowStart + 1 < section.items.count {
                                            settingCard(section.items[rowStart + 1], accent: section.category.accentColor)
                                        } else {
                                            Text("")
                                                .frame(maxWidth: .infinity)
                                        }
                                    }
                                }
                            }
#endif
                        }
                    }
                }
                .toggleStyle(.switch)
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
        .appNavigationTitle("Ajustes")
    }

    private func settingCard(_ item: PluginSettingItem, accent: Color) -> some View {
        item.view
            .frame(maxWidth: .infinity, alignment: .leading)
            .bookCard(accent: item.isEnabled ? accent : Color.secondary.opacity(0.35))
    }
}

#Preview("Ajustes") {
    SettingsView()
        .environment(AppConfig(defaults: UserDefaults(suiteName: "ReadItPreview")!))
}
