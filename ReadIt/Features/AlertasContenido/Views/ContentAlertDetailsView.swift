#if AlertasContenido
import SwiftUI

/// Sección «Avisos de contenido» del detalle.
// Es una función del ViewModel y no un `struct View` aparte: en GTK, una vista con @State,
// @Environment o un ViewModel guardado va en su propio contenedor, que no se estira a todo el
// ancho y en el detalle no deja escribir en los campos. Así funciona como Valoración.
extension ContentAlertsViewModel {
    @ViewBuilder
    func contentAlertDetailSection(bookId: UUID) -> some View {
        let vm = self
        let id = bookId
        DetailSection("Avisos de contenido") {
            Toggle("Contenido sensible", isOn: Binding(
                get: { vm.hasSensitiveContent(for: id) },
                set: { vm.setSensitiveContent($0, for: id) }
            ))
        }
    }
}
#endif
