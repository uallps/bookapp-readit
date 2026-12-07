#if Valoraciones
import SwiftUI

extension RatingsViewModel: ViewPlugin {
    var isEnabled: Bool { config.enableRatings }

    func bookDetailView(for book: Book) -> some View {
        let vm = self
        let bookId = book.id
        Section(header: Text("Valoración y reseña")) {
            RatingView(rating: Binding(
                get: { vm.rating(for: bookId) },
                set: { vm.setRating($0, for: bookId) }
            ))
        }
    }

    func settingsView() -> some View {
        let config = self.config
        Toggle("Activar valoraciones y reseñas", isOn: Binding(
            get: { config.enableRatings },
            set: { config.enableRatings = $0 }
        ))
    }
}
#endif