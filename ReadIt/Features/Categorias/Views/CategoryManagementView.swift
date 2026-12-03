#if Categorias
import SwiftUI

struct CategoryManagementView: View {
    let bookId: UUID

    @Environment(CategoriesViewModel.self) private var categoriesVM
    @State private var newCategory = ""

    var body: some View {
        Section(header: Text("Crear categoría")) {
            TextField("Nombre de la categoría", text: $newCategory)
            Button("Añadir categoría") {
                categoriesVM.addCategory(newCategory, to: bookId)
                newCategory = ""
            }
            .disabled(newCategory.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        }

        Section(header: Text("Añadir categoría existente")) {
            if categoriesVM.allCategories.isEmpty {
                Text("Todavía no hay categorías en la biblioteca")
                    .foregroundColor(.secondary)
            } else if availableCategoriesToAdd.isEmpty {
                Text("Este libro ya tiene todas las categorías existentes")
                    .foregroundColor(.secondary)
            } else {
                ScrollView(.horizontal) {
                    HStack(spacing: 8) {
                        ForEach(availableCategoriesToAdd, id: \.self) { category in
                            categoryButton(category)
                        }
                    }
                    .padding(.vertical, 2)
                }
            }
        }

        Section(header: Text("Categorías asignadas")) {
            let bookCategories = categoriesVM.categories(for: bookId)
            if bookCategories.isEmpty {
                Text("Sin categorías")
                    .foregroundColor(.secondary)
            }

            ForEach(bookCategories, id: \.self) { category in
                HStack {
                    Text(category)
                    Spacer()
                    Button("Quitar") {
                        categoriesVM.removeCategory(category, from: bookId)
                    }
                }
            }
        }
    }

    private var availableCategoriesToAdd: [String] {
        categoriesVM.allCategories.filter { category in
            !categoriesVM.categories(for: bookId).contains {
                $0.caseInsensitiveCompare(category) == .orderedSame
            }
        }
    }

    private func categoryButton(_ category: String) -> some View {
        Button(category) {
            categoriesVM.addCategory(category, to: bookId)
        }
        .fixedSize(horizontal: true, vertical: false)
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(Capsule().fill(Color.secondary.opacity(0.15)))
        .buttonStyle(.plain)
    }
}
#endif
