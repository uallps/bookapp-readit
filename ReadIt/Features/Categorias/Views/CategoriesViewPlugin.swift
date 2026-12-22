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
        let vm = self
        let config = self.config
        VStack(alignment: .leading, spacing: 10) {
            PluginSettingToggle("Categorías", isOn: Binding(
                get: { config.enableCategories },
                set: { config.enableCategories = $0 }
            ))
            if config.enableCategories {
                vm.categorySettingsManagementSection()
            }
        }
    }

    @ViewBuilder
    private func categorySettingsManagementSection() -> some View {
        let vm = self
        let categories = vm.allCategories

        Divider()
        Text("Gestionar categorías")
            .font(.caption)
            .bold()
            .foregroundColor(.secondary)

        if categories.isEmpty {
            Text("No hay categorías creadas todavía.")
                .font(.caption)
                .foregroundColor(.secondary)
        } else {
            ForEach(categories, id: \.self) { category in
                if vm.editingCategory == category {
                    HStack(spacing: 8) {
                        PlainTextField("Nuevo nombre", text: Binding(
                            get: { vm.renameCategoryDraft },
                            set: { vm.renameCategoryDraft = $0 }
                        ))
                        Button("Guardar") {
                            let trimmed = vm.renameCategoryDraft.trimmingCharacters(in: .whitespacesAndNewlines)
                            guard !trimmed.isEmpty else { return }
                            vm.renameCategory(category, to: trimmed)
                        }
                        Button("Cancelar") {
                            vm.renameCategoryDraft = ""
                            vm.editingCategory = nil
                        }
                    }
                } else {
                    HStack(spacing: 8) {
                        Text(category)
                            .bookChip(.purple)
                        Spacer()
                        Button("Renombrar") {
                            vm.renameCategoryDraft = category
                            vm.editingCategory = category
                        }
                        Button("Borrar") {
                            vm.deleteCategoryGlobally(category)
                        }
                    }
                }
            }
        }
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

#Preview("Ajustes · Gestionar categorías") {
    let books = MockStorageProvider.exampleBooks
    let vm = makePreviewCategoriesViewModel(books: books)
    vm.settingsView()
        .bookCard(accent: .purple)
        .padding()
}
#endif
