#if Categorias
import Foundation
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

private final class PreviewCategoryStorageProvider: CategoryStorageProvider {
    private var stored: [BookCategories]

    init(initial: [BookCategories] = []) {
        stored = initial
    }

    func loadCategories() async throws -> [BookCategories] {
        stored
    }

    func saveCategories(_ categories: [BookCategories]) async throws {
        stored = categories
    }
}

private func makePreviewCategoriesViewModel(
    books: [Book],
    selectedCategory: String? = nil
) -> CategoriesViewModel {
    let config = AppConfig(defaults: UserDefaults(suiteName: "ReadItPreview")!)
    let initial: [BookCategories] = [
        BookCategories(bookId: books[0].id, categories: ["Fantasía", "Épica"]),
        BookCategories(bookId: books[1].id, categories: ["Ciencia ficción"])
    ]
    let vm = CategoriesViewModel(
        config: config,
        storageProvider: PreviewCategoryStorageProvider(initial: initial)
    )
    vm.addCategory("Fantasía", to: books[0].id)
    vm.addCategory("Épica", to: books[0].id)
    vm.addCategory("Ciencia ficción", to: books[1].id)
    vm.selectedCategory = selectedCategory
    return vm
}

#Preview("Fila con categorías") {
    let books = MockStorageProvider.exampleBooks
    let vm = makePreviewCategoriesViewModel(books: books)
    vm.bookRowView(for: books[0])
        .padding()
}

#Preview("Filtro de lista") {
    let books = MockStorageProvider.exampleBooks
    let vm = makePreviewCategoriesViewModel(books: books, selectedCategory: "Fantasía")
    vm.bookListHeaderView(books: books)
        .padding()
}

#Preview("Detalle con categorías") {
    let books = MockStorageProvider.exampleBooks
    let vm = makePreviewCategoriesViewModel(books: books)
    Form {
        vm.bookDetailView(for: books[0])
    }
}

#Preview("Detalle sin categorías") {
    let books = MockStorageProvider.exampleBooks
    let vm = makePreviewCategoriesViewModel(books: books)
    Form {
        vm.bookDetailView(for: books[2])
    }
}
#endif
