#if Prioridades
import SwiftUI

// MARK: - ViewPlugin: las vistas que aporta el plugin de Prioridades (Sesión 8)

extension PriorityViewModel: ViewPlugin {
    /// El ajuste «Mostrar prioridades».
    var isEnabled: Bool { config.showPriorities }

    /// Pastilla Alta / Media / Baja en la fila del libro.
    func bookRowView(for book: Book) -> some View {
        PriorityPill(priority: getPriority(bookId: book.id))
    }

    /// Sección «Prioridad de lectura» del detalle.
    func bookDetailView(for book: Book) -> some View {
        // GTK4: capturar en variables locales antes de los Binding.
        let vm = self
        let bookId = book.id
        DetailSection("Prioridad de lectura") {
            Picker("Prioridad", selection: Binding(
                get: { vm.getPriority(bookId: bookId) },
                set: { vm.setPriority($0, for: bookId) }
            )) {
                Text("Sin prioridad").tag(Priority?.none)
                ForEach(Priority.allCases, id: \.self) { priority in
                    Text(priority.rawValue).tag(Priority?.some(priority))
                }
            }
            .pickerStyle(.segmented)
        }
    }

    func settingsView() -> some View {
        // GTK4: capturar en una variable local antes de crear el Binding.
        let config = self.config
        PluginSettingToggle("Prioridad de lectura", isOn: Binding(
            get: { config.showPriorities },
            set: { config.showPriorities = $0 }
        ))
    }
}

/// Pastilla de color con la prioridad del libro. Si no tiene prioridad, no muestra nada.
struct PriorityPill: View {
    let priority: Priority?

    var body: some View {
        if let priority {
            Text(priority.rawValue)
                .font(.caption2)
                .bold()
                .padding(.horizontal, 8)
                .padding(.vertical, 3)
                .background(
                    Capsule()
                        .fill(backgroundColor(for: priority))
                )
                .foregroundColor(textColor(for: priority))
        }
    }

    private func backgroundColor(for priority: Priority) -> Color {
        switch priority {
        case .high: return Color.red.opacity(0.18)
        case .medium: return Color.orange.opacity(0.18)
        case .low: return Color.gray.opacity(0.18)
        }
    }

    private func textColor(for priority: Priority) -> Color {
        switch priority {
        case .high: return .red
        case .medium: return .orange
        case .low: return .secondary
        }
    }
}
#endif
