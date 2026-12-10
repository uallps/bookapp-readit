#if Categorias
import SwiftUI

/// Filtro por categoría encima de la lista: «Todas» y un botón por categoría.
// Función del ViewModel y no un `struct View` aparte: una vista con @Environment o con un
// ViewModel guardado va en su propio contenedor, y en Windows ese contenedor salía vacío dentro
// de la tarjeta de la cabecera (no se veía nada). Es la misma regla que en el detalle.
extension CategoriesViewModel {
    @ViewBuilder
    func categoryFilterBar(categories: [String]) -> some View {
        let vm = self
        // Sin ScrollView(.horizontal): en GTK recortaba «Todas» y dejaba una barra de scroll.
        // Con pocas categorías cabe de sobra en una fila.
#if os(iOS)
        // iPhone: en un HStack los botones se encogían y partían el texto («To-das»).
        // Con ChipFlowLayout cada botón tiene su tamaño y pasan a otra línea si no caben.
        ChipFlowLayout(spacing: 8) {
            vm.categoryFilterButton("Todas", category: nil)

            ForEach(categories, id: \.self) { category in
                vm.categoryFilterButton(category, category: category)
            }
        }
#else
        HStack(spacing: 8) {
            vm.categoryFilterButton("Todas", category: nil)

            ForEach(categories, id: \.self) { category in
                vm.categoryFilterButton(category, category: category)
            }
        }
#endif
    }

    @ViewBuilder
    private func categoryFilterButton(_ title: String, category: String?) -> some View {
        let vm = self
        let isSelected = vm.selectedCategory == category
        Button {
            vm.selectedCategory = category
        } label: {
            Text(title)
                .font(.subheadline)
                .padding(.horizontal, 12)
                .padding(.vertical, 5)
                .background(isSelected ? Color.bookAccent : Color.secondary.opacity(0.15))
                .optionalForegroundColor(isSelected ? .white : nil)
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}
#endif
