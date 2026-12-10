#if Categorias
import SwiftUI

/// Sección «Categorías» del detalle: las que tiene el libro, las que se pueden añadir con un
/// clic y el campo para crear una nueva, todo en un solo bloque.
// Es una función del ViewModel y no un `struct View` aparte: en GTK, una vista con @State,
// @Environment o un ViewModel guardado va en su propio contenedor, que no se estira a todo el
// ancho y en el detalle no deja escribir en los campos. Así funciona como Valoración.
extension CategoriesViewModel {
    @ViewBuilder
    func categoryManagementSection(bookId: UUID) -> some View {
        // GTK4: capturar en variables locales antes de los Binding.
        let vm = self
        let id = bookId
        let bookCategories = vm.categories(for: id)
        let available = vm.availableCategories(for: id)

        DetailSection("Categorías") {
            if bookCategories.isEmpty {
                Text("Este libro no tiene categorías")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }

            ForEach(bookCategories, id: \.self) { category in
                HStack {
                    Text(category)
                        .bookChip(.purple)
                    Spacer()
                    Button("Quitar") {
                        vm.removeCategory(category, from: id)
                    }
                }
            }

            if !available.isEmpty {
                Text("Añadir una que ya existe")
                    .font(.subheadline)
                    .foregroundColor(.secondary)

                // Sin ScrollView(.horizontal): en GTK recortaba los botones.
#if os(iOS)
                // iPhone: que los botones pasen a otra línea en vez de partir el texto.
                ChipFlowLayout(spacing: 8) {
                    ForEach(available, id: \.self) { category in
                        Button("+ \(category)") {
                            vm.addCategory(category, to: id)
                        }
                        .fixedSize(horizontal: true, vertical: false)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Capsule().fill(Color.secondary.opacity(0.15)))
                        .buttonStyle(.plain)
                    }
                }
#else
                HStack(spacing: 8) {
                    ForEach(available, id: \.self) { category in
                        Button("+ \(category)") {
                            vm.addCategory(category, to: id)
                        }
                        .fixedSize(horizontal: true, vertical: false)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Capsule().fill(Color.secondary.opacity(0.15)))
                        .buttonStyle(.plain)
                    }
                }
#endif
            }

            HStack(spacing: 8) {
                PlainTextField("Nueva categoría", text: Binding(
                    get: { vm.newCategoryDraft },
                    set: { vm.newCategoryDraft = $0 }
                ))
                // Sin .disabled: el borrador no redibuja la vista, así que el botón no se enteraría.
                // Si el campo está vacío, simplemente no hace nada.
                Button("Crear") {
                    let name = vm.newCategoryDraft.trimmingCharacters(in: .whitespacesAndNewlines)
                    guard !name.isEmpty else { return }
                    vm.newCategoryDraft = ""
                    vm.addCategory(name, to: id)
                }
            }
        }
    }

    /// Categorías de la biblioteca que este libro todavía no tiene.
    func availableCategories(for bookId: UUID) -> [String] {
        allCategories.filter { category in
            !categories(for: bookId).contains {
                $0.caseInsensitiveCompare(category) == .orderedSame
            }
        }
    }
}
#endif
