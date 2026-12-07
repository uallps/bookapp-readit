#if Categorias
import SwiftUI

struct CategoryFilterView: View {
    @Environment(CategoriesViewModel.self) private var categoriesVM

    let categories: [String]

    var body: some View {
        // Sin ScrollView(.horizontal): en GTK recortaba «Todas» y dejaba una barra de scroll.
        // Con pocas categorías cabe de sobra en una fila.
        HStack(spacing: 8) {
            categoryButton("Todas", category: nil, isSelected: categoriesVM.selectedCategory == nil)

            ForEach(categories, id: \.self) { category in
                categoryButton(
                    category,
                    category: category,
                    isSelected: categoriesVM.selectedCategory == category
                )
            }
        }
    }

    private func categoryButton(_ title: String, category: String?, isSelected: Bool) -> some View {
        Button {
            categoriesVM.selectedCategory = category
        } label: {
            Text(title)
                .font(.subheadline)
                .padding(.horizontal, 12)
                .padding(.vertical, 5)
                .background(isSelected ? Color.bookAccent : Color.secondary.opacity(0.15))
                .foregroundColor(isSelected ? .white : .primary)
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}
#endif
