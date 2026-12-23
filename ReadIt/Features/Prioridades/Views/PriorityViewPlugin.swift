
#if Prioridades
import SwiftUI

extension PriorityViewModel: ViewPlugin {
    var isEnabled: Bool { config.showPriorities }

    func bookRowView(for book: Book) -> some View {
        PriorityPill(priority: getPriority(bookId: book.id))
    }

    func bookDetailView(for book: Book) -> some View {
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
        let config = self.config
        PluginSettingToggle("Prioridad de lectura", isOn: Binding(
            get: { config.showPriorities },
            set: { config.showPriorities = $0 }
        ))
    }
}

// MARK: - PriorityPill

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

// MARK: - Preview Storage

private final class PreviewPriorityStorageProvider: PriorityStorageProvider {
    func loadPriorities() async throws -> [BookPriority] {
        []
    }

    func savePriorities(_ items: [BookPriority]) async throws {}
}

// MARK: - Previews

#Preview("Pastillas de prioridad") {
    VStack(alignment: .leading, spacing: 12) {
        PriorityPill(priority: .high)
        PriorityPill(priority: .medium)
        PriorityPill(priority: .low)
        PriorityPill(priority: nil)
    }
    .padding()
}

#Preview("Libro con prioridad alta") {
    let book = MockStorageProvider.exampleBooks[0]

    let vm = {
        let model = PriorityViewModel(
            config: AppConfig(
                defaults: UserDefaults(suiteName: "ReadItPreview")!
            ),
            storageProvider: PreviewPriorityStorageProvider()
        )

        model.setPriority(.high, for: book.id)
        return model
    }()

    Form {
        vm.bookDetailView(for: book)
    }
}

#Preview("Libro sin prioridad") {
    let book = MockStorageProvider.exampleBooks[0]

    let vm = PriorityViewModel(
        config: AppConfig(
            defaults: UserDefaults(suiteName: "ReadItPreview")!
        ),
        storageProvider: PreviewPriorityStorageProvider()
    )

    Form {
        vm.bookDetailView(for: book)
    }
}
#endif
