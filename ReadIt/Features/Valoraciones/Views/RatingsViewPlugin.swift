#if Valoraciones
import SwiftUI

extension RatingsViewModel: ViewPlugin {
    var isEnabled: Bool { config.enableRatings }

    /// Estrellas en la tarjeta del libro (solo si tiene valoración), como en el prototipo.
    func bookRowView(for book: Book) -> some View {
        let stars = rating(for: book.id).stars
        if stars > 0 {
            Text(String(repeating: "★", count: stars) + String(repeating: "☆", count: 5 - stars))
                .bookChip(Color(red: 0.80, green: 0.55, blue: 0.0))
        }
    }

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