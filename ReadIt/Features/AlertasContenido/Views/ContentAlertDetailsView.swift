#if AlertasContenido
import SwiftUI

struct ContentAlertDetailsView: View {
    let bookId: UUID
    @Environment(ContentAlertsViewModel.self) private var alertsVM

    var body: some View {
        let vm = alertsVM
        let id = bookId
        Section(header: Text("Avisos de contenido")) {
            Toggle("Contenido sensible", isOn: Binding(
                get: { vm.hasSensitiveContent(for: id) },
                set: { vm.setSensitiveContent($0, for: id) }
            ))
        }
    }
}
#endif
