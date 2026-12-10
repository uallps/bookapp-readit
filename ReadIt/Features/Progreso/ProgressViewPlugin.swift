#if Progreso
import SwiftUI

// MARK: - ViewPlugin: las vistas que aporta el plugin de Progreso (Sesión 8)

extension ProgressViewModel: ViewPlugin {
    /// El ajuste «Activar progreso de lectura».
    var isEnabled: Bool { config.enableProgress }

    func bookRowView(for book: Book) -> some View {
        ProgressRowView(progress: getProgress(bookId: book.id))
    }

    func bookDetailView(for book: Book) -> some View {
        progressDetailSection(bookId: book.id)
    }

    func settingsView() -> some View {
        // GTK4: capturar en una variable local antes de crear el Binding.
        let config = self.config
        PluginSettingToggle("Progreso de lectura", isOn: Binding(
            get: { config.enableProgress },
            set: { config.enableProgress = $0 }
        ))
    }
}

/// Barra de progreso y «40% · 120 de 300 págs» en la tarjeta del libro.
struct ProgressRowView: View {
    let progress: BookProgress?

    var body: some View {
        if let progress, progress.totalPages > 0 {
            let percent = Int(progress.percentage * 100)
            HStack(spacing: 6) {
                ProgressView(value: progress.percentage)
                    .frame(width: 90)
                Text("\(percent)% · \(progress.currentPage) de \(progress.totalPages) págs")
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
        }
    }
}

/// Sección «Progreso de lectura» del detalle. Lee y escribe directamente en el plugin,
/// sin @State intermedio ni onAppear/onChange.
// Es una función del ViewModel y no un `struct View` aparte: en GTK, una vista con @State,
// @Environment o un ViewModel guardado va en su propio contenedor, que no se estira a todo el
// ancho y en el detalle no deja escribir en los campos. Así funciona como Valoración.
extension ProgressViewModel {
    @ViewBuilder
    func progressDetailSection(bookId: UUID) -> some View {
        // GTK4: capturar en variables locales antes de los Binding.
        let vm = self
        let id = bookId
        let currentPage = vm.getProgress(bookId: id)?.currentPage ?? 0
        let totalPages = vm.getProgress(bookId: id)?.totalPages ?? 0
        let percent = totalPages > 0 ? Double(currentPage) / Double(totalPages) : 0.0

        DetailSection("Progreso de lectura") {
            VStack(alignment: .leading, spacing: 12) {
                ProgressView(value: percent)

                HStack {
                    Text("\(Int(percent * 100))%")
                        .font(.subheadline)
                        .foregroundColor(.readingBlue)
                        .bold()
                    Spacer()
                    Text("\(currentPage) de \(totalPages) págs")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }

                Stepper("Páginas leídas: \(currentPage)", value: Binding(
                    get: { vm.getProgress(bookId: id)?.currentPage ?? 0 },
                    set: { vm.updateProgress(bookId: id, current: $0, total: vm.getProgress(bookId: id)?.totalPages ?? 0) }
                ), in: 0...max(totalPages, 10000))

                Stepper("Total de páginas: \(totalPages)", value: Binding(
                    get: { vm.getProgress(bookId: id)?.totalPages ?? 0 },
                    set: { vm.updateProgress(bookId: id, current: vm.getProgress(bookId: id)?.currentPage ?? 0, total: $0) }
                ), in: 0...max(totalPages, 10000))
            }
            .padding(.vertical, 5)
        }
    }
}
#endif
