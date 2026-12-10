#if BusquedaOrden
import SwiftUI

extension BookSearchSortViewModel: ViewPlugin, BookListPlugin {
    var isEnabled: Bool { config.enableSearchAndSort }

    func settingsView() -> some View {
        let config = self.config
        PluginSettingToggle("Búsqueda y ordenación", isOn: Binding(
            get: { config.enableSearchAndSort },
            set: { config.enableSearchAndSort = $0 }
        ))
    }

    func bookListHeaderView(books: [Book]) -> some View {
        BookSearchSortControls(viewModel: self)
    }

    func filterBooks(_ books: [Book]) -> [Book] {
        filteredAndSortedBooks(books)
    }
}
#endif
