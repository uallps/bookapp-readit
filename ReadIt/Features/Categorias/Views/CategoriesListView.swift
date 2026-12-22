#if Categorias
import Foundation
import SwiftUI

struct CategoriesListView: View {
    @Environment(CategoriesViewModel.self) private var categoriesVM
    @State private var searchText = ""

    var body: some View {
        let vm = categoriesVM
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        let all = vm.allCategories
        let visibleCategories = query.isEmpty
            ? all
            : all.filter { $0.localizedStandardContains(query) }

        CardPage("Categorías", subtitle: "Organiza las categorías de tu biblioteca") {
            CardSection {
                HStack(spacing: 8) {
                    TextField("Filtrar o añadir categoría", text: $searchText)
                    Button("+ Añadir") {
                        let trimmed = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
                        guard !trimmed.isEmpty else { return }
                        vm.addCategory(trimmed)
                        searchText = ""
                    }
                }

                if visibleCategories.isEmpty {
                    Text(all.isEmpty
                         ? "No hay categorías todavía. Escribe una arriba y pulsa «+ Añadir»."
                         : "Ninguna categoría coincide con «\(query)». Pulsa «+ Añadir» para crearla.")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .padding(.vertical, 4)
                } else {
                    ForEach(visibleCategories, id: \.self) { category in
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
                                Button("Editar") {
                                    vm.renameCategoryDraft = category
                                    vm.editingCategory = category
                                }
                                Button("Eliminar") {
                                    vm.deleteCategoryGlobally(category)
                                }
                            }
                        }
                    }
                }
            }
        }
        .appNavigationTitle("Categorías")
    }
}

private final class PreviewCategoriesListStorageProvider: CategoryStorageProvider {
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

#Preview("Categorías") {
    let config = AppConfig(defaults: UserDefaults(suiteName: "ReadItPreview")!)
    let books = MockStorageProvider.exampleBooks
    let initial: [BookCategories] = [
        BookCategories(bookId: books[0].id, categories: ["Fantasía", "Épica"]),
        BookCategories(bookId: books[1].id, categories: ["Ciencia ficción"])
    ]
    let vm = {
        let vm = CategoriesViewModel(
            config: config,
            storageProvider: PreviewCategoriesListStorageProvider(initial: initial)
        )
        vm.addCategory("Fantasía", to: books[0].id)
        vm.addCategory("Épica", to: books[0].id)
        vm.addCategory("Ciencia ficción", to: books[1].id)
        return vm
    }()
    CategoriesListView()
        .environment(vm)
}
#endif
