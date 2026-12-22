
#if ListaDeseos
import SwiftUI

// MARK: - ViewPlugin

extension WishlistViewModel: ViewPlugin {
    var isEnabled: Bool { config.enableWishlist }

    func bookDetailView(for book: Book) -> some View {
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
        let config = self.config
        PluginSettingToggle("Lista de deseos", isOn: Binding(
            get: { config.enableWishlist },
            set: { config.enableWishlist = $0 }
        ))
    }
}

// MARK: - BookListPlugin

extension WishlistViewModel: BookListPlugin {
    func bookListHeaderView(books: [Book]) -> some View {
        wishlistFilterChip()
    }

    func filterBooks(_ books: [Book]) -> [Book] {
        guard showOnlyWishlist else { return books }
        return books.filter { isInWishlist(bookId: $0.id) }
    }
}

// MARK: - Wishlist Filter Chip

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

// MARK: - Preview Storage

private final class PreviewWishlistStorageProvider: WishlistStorageProvider {
    func loadWishlist() async throws -> [WishlistEntry] {
        []
    }

    func saveWishlist(_ items: [WishlistEntry]) async throws {}
}

// MARK: - Previews

#Preview("Wishlist activa") {
    let vm = WishlistViewModel(
        config: AppConfig(
            defaults: UserDefaults(suiteName: "ReadItPreview")!
        ),
        storageProvider: PreviewWishlistStorageProvider()
    )

    vm.showOnlyWishlist = true

    return vm.wishlistFilterChip()
        .padding()
}

#Preview("Wishlist inactiva") {
    let vm = WishlistViewModel(
        config: AppConfig(
            defaults: UserDefaults(suiteName: "ReadItPreview")!
        ),
        storageProvider: PreviewWishlistStorageProvider()
    )

    vm.showOnlyWishlist = false

    return vm.wishlistFilterChip()
        .padding()
}

#Preview("Libro en Wishlist") {
    let book = MockStorageProvider.exampleBooks[0]

    let vm = {
        let model = WishlistViewModel(
            config: AppConfig(
                defaults: UserDefaults(suiteName: "ReadItPreview")!
            ),
            storageProvider: PreviewWishlistStorageProvider()
        )

        model.setWishlist(true, for: book.id)
        return model
    }()

    Form {
        vm.bookDetailView(for: book)
    }
}

#Preview("Libro fuera de Wishlist") {
    let book = MockStorageProvider.exampleBooks[0]

    let vm = WishlistViewModel(
        config: AppConfig(
            defaults: UserDefaults(suiteName: "ReadItPreview")!
        ),
        storageProvider: PreviewWishlistStorageProvider()
    )

    Form {
        vm.bookDetailView(for: book)
    }
}
#endif
