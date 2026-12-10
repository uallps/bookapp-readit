#if Categorias
import SwiftUI

extension CategoriesViewModel: ViewPlugin, BookListPlugin {
    var isEnabled: Bool { config.enableCategories }

    func bookRowView(for book: Book) -> some View {
        let bookCategories = categories(for: book.id)
        if !bookCategories.isEmpty {
            Text(bookCategories.joined(separator: " · "))
                .bookChip(.purple)
        }
    }

    func bookDetailView(for book: Book) -> some View {
        categoryManagementSection(bookId: book.id)
    }

    func settingsView() -> some View {
        let config = self.config
        PluginSettingToggle("Categorías", isOn: Binding(
            get: { config.enableCategories },
            set: { config.enableCategories = $0 }
        ))
    }

    func bookListHeaderView(books: [Book]) -> some View {
        categoryFilterBar(categories: categories(in: books))
    }

    func filterBooks(_ books: [Book]) -> [Book] {
        filteredBooks(books, by: selectedCategory)
    }
}
#endif
