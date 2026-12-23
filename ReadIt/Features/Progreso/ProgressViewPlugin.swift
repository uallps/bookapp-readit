#if Progreso
import Foundation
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
        if let progress, progress.hasValidTotal {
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
        let progress = BookProgress(bookId: id, currentPage: currentPage, totalPages: totalPages)
        let percent = progress.percentage

        DetailSection("Progreso de lectura") {
            VStack(alignment: .leading, spacing: 12) {
                ProgressView(value: percent)

                // Sin un total válido no hay porcentaje: se dice qué falta.
                if totalPages > 0 && currentPage > totalPages {
                    Text("Las páginas leídas no pueden ser más que el total")
                        .font(.caption)
                        .foregroundColor(.red)
                } else if totalPages == 0 {
                    Text("Escribe el total de páginas para ver el porcentaje")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                HStack {
                    Text(progress.hasValidTotal ? "\(Int(percent * 100))%" : "–")
                        .font(.subheadline)
                        .foregroundColor(.readingBlue)
                        .bold()
                    Spacer()
                    Text("\(currentPage) de \(totalPages) págs")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }

                let currentBinding = Binding(
                    get: { vm.getProgress(bookId: id)?.currentPage ?? 0 },
                    set: { vm.updateProgress(bookId: id, current: $0, total: vm.getProgress(bookId: id)?.totalPages ?? 0) }
                )
                let totalBinding = Binding(
                    get: { vm.getProgress(bookId: id)?.totalPages ?? 0 },
                    set: { vm.updateProgress(bookId: id, current: vm.getProgress(bookId: id)?.currentPage ?? 0, total: $0) }
                )
#if os(iOS)
                // iPhone: el Stepper solo tiene + y -; se añade un campo para escribir el número.
                ProgressViewModel.pagesRow("Páginas leídas", value: currentBinding, range: 0...max(totalPages, 10000))
                ProgressViewModel.pagesRow("Total de páginas", value: totalBinding, range: 0...10000)
#else
                // En Linux, Windows y Mac el Stepper ya trae un campo editable con el número.
                Stepper("Páginas leídas: \(currentPage)", value: currentBinding, in: 0...max(totalPages, 10000))

                Stepper("Total de páginas: \(totalPages)", value: totalBinding, in: 0...max(totalPages, 10000))
#endif
            }
            .padding(.vertical, 5)
        }
    }

#if os(iOS)
    /// Fila de páginas en iPhone: nombre, campo numérico y botones + y -.
    static func pagesRow(_ title: String, value: Binding<Int>, range: ClosedRange<Int>) -> some View {
        HStack {
            Text(title)
            Spacer()
            TextField("0", text: Binding(
                get: { String(value.wrappedValue) },
                set: { text in
                    let digits = text.filter(\.isNumber)
                    let number = Int(digits) ?? 0
                    value.wrappedValue = min(max(number, range.lowerBound), range.upperBound)
                }
            ))
            .keyboardType(.numberPad)
            .multilineTextAlignment(.trailing)
            .textFieldStyle(.roundedBorder)
            .frame(width: 70)
            Stepper("", value: value, in: range)
                .labelsHidden()
        }
    }
#endif
}

#Preview("En progreso") {
    ProgressRowView(progress: BookProgress(bookId: UUID(), currentPage: 120, totalPages: 300))
        .padding()
}

#Preview("Completado") {
    ProgressRowView(progress: BookProgress(bookId: UUID(), currentPage: 300, totalPages: 300))
        .padding()
}
#endif
