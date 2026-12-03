#if ListaDeseos
import SwiftUI

// MARK: - ViewPlugin: las vistas que aporta el plugin de Lista de deseos (Sesión 8)

extension WishlistViewModel: ViewPlugin {
    /// El ajuste «Activar lista de deseos».
    var isEnabled: Bool { config.enableWishlist }

    /// Sección «Lista de Deseos» del detalle. No aporta nada a la fila.
    func bookDetailView(for book: Book) -> some View {
        // GTK4: capturar en variables locales antes de los Binding.
        let vm = self
        let bookId = book.id
        Section(header: Text("Lista de Deseos")) {
            Toggle("En lista de deseos / Por comprar", isOn: Binding(
                get: { vm.isInWishlist(bookId: bookId) },
                set: { vm.setWishlist($0, for: bookId) }
            ))
        }
    }

    func settingsView() -> some View {
        // GTK4: capturar en una variable local antes de crear el Binding.
        let config = self.config
        Toggle("Activar lista de deseos", isOn: Binding(
            get: { config.enableWishlist },
            set: { config.enableWishlist = $0 }
        ))
    }
}

// MARK: - BookListPlugin: el chip «Wishlist» encima de la lista y su filtro

extension WishlistViewModel: BookListPlugin {
    // isEnabled ya está declarado arriba: vale para los dos protocolos.

    func bookListHeaderView(books: [Book]) -> some View {
        Section {
            WishlistFilterChip(viewModel: self)
        }
    }

    /// Con el chip activo, solo pasan los libros que están en la lista de deseos.
    func filterBooks(_ books: [Book]) -> [Book] {
        guard showOnlyWishlist else { return books }
        return books.filter { isInWishlist(bookId: $0.id) }
    }
}

/// Chip «Wishlist»: al pulsarlo se activa o desactiva el filtro.
struct WishlistFilterChip: View {
    let viewModel: WishlistViewModel

    var body: some View {
        let vm = viewModel
        let isSelected = vm.showOnlyWishlist
        Button(action: { vm.showOnlyWishlist.toggle() }) {
            Text("Wishlist")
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
