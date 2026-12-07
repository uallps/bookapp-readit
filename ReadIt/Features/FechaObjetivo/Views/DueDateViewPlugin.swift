#if FechaObjetivo
import SwiftUI

extension DueDateViewModel: ViewPlugin {
    var isEnabled: Bool { config.showDueDates }

    func bookRowView(for book: Book) -> some View {
        DueDateRowView(dueDate: dueDate(for: book.id))
    }

    func bookDetailView(for book: Book) -> some View {
        let vm = self
        let bookId = book.id
        Section(header: Text("Fecha objetivo")) {
            DueDateView(dueDate: Binding(
                get: { vm.dueDate(for: bookId) },
                set: { vm.setDueDate($0, for: bookId) }
            ))
        }
    }

    func settingsView() -> some View {
        let config = self.config
        Toggle("Mostrar fecha objetivo", isOn: Binding(
            get: { config.showDueDates },
            set: { config.showDueDates = $0 }
        ))
    }
}

struct DueDateRowView: View {
    let dueDate: Date?

    var body: some View {
        if let dueDate {
            Text("Vence: \(dueDate.formatted(date: .abbreviated, time: .omitted))")
                .bookCaption()
        }
    }
}
#endif