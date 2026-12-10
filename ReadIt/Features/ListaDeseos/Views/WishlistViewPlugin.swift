#if ListaDeseos
import SwiftUI

// MARK: - ViewPlugin: las vistas que aporta el plugin de Lista de deseos (Sesión 8)

extension WishlistViewModel: ViewPlugin {
    /// El ajuste «Activar lista de deseos».
    var isEnabled: Bool { config.enableWishlist }

    /// Sección «Lista de deseos» del detalle. No aporta nada a la fila.
    func bookDetailView(for book: Book) -> some View {
        // GTK4: capturar en variables locales antes de los Binding.
        let vm = self
        let bookId = book.id
        DetailSection("Lista de deseos") {
            Toggle("En lista de deseos / Por comprar", isOn: Binding(
                get: { vm.isInWishlist(bookId: bookId) },
                set: { vm.setWishlist($0, for: bookId) }
            ))
        }
    }

    func settingsView() -> some View {
        // GTK4: capturar en una variable local antes de crear el Binding.
        let config = self.config
        PluginSettingToggle("Lista de deseos", isOn: Binding(
            get: { config.enableWishlist },
            set: { config.enableWishlist = $0 }
        ))
    }
}

// MARK: - BookListPlugin: el chip «Lista de deseos» encima de la lista y su filtro

extension WishlistViewModel: BookListPlugin {
    // isEnabled ya está declarado arriba: vale para los dos protocolos.

    func bookListHeaderView(books: [Book]) -> some View {
        wishlistFilterChip()
    }

    /// Con el chip activo, solo pasan los libros que están en la lista de deseos.
    func filterBooks(_ books: [Book]) -> [Book] {
        guard showOnlyWishlist else { return books }
        return books.filter { isInWishlist(bookId: $0.id) }
    }
}

/// Chip «Lista de deseos»: al pulsarlo se activa o desactiva el filtro.
// Función del ViewModel y no un `struct View` aparte: una vista con @Environment o con un
// ViewModel guardado va en su propio contenedor, y en Windows ese contenedor salía vacío dentro
// de la tarjeta de la cabecera (no se veía nada). Es la misma regla que en el detalle.
extension WishlistViewModel {
    @ViewBuilder
    func wishlistFilterChip() -> some View {
        let vm = self
        let isSelected = vm.showOnlyWishlist
        Button(action: { vm.showOnlyWishlist.toggle() }) {
            Text("Lista de deseos")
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
