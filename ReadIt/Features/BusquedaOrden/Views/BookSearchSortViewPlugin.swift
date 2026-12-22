#if BusquedaOrden
import Foundation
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

private func makePreviewSearchSortViewModel(
    searchText: String = "",
    sortOrder: BookSortOrder = .original
) -> BookSearchSortViewModel {
    let config = AppConfig(defaults: UserDefaults(suiteName: "ReadItPreview")!)
    let vm = BookSearchSortViewModel(config: config)
    vm.searchText = searchText
    vm.sortOrder = sortOrder
    return vm
}

#Preview("Búsqueda vacía") {
    let books = MockStorageProvider.exampleBooks
    let vm = makePreviewSearchSortViewModel()
    VStack(alignment: .leading, spacing: 12) {
        vm.bookListHeaderView(books: books)
    }
    .padding()
}

#Preview("Buscando y ordenando") {
    let books = MockStorageProvider.exampleBooks
    let vm = makePreviewSearchSortViewModel(searchText: "n", sortOrder: .titleAscending)
    let results = vm.filterBooks(books)
    VStack(alignment: .leading, spacing: 12) {
        vm.bookListHeaderView(books: books)
        Divider()
        ForEach(results) { book in
            Text(book.title)
        }
    }
    .padding()
}
#endif
