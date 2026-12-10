#if Recordatorios && !FechaObjetivo
#error("O3 (Recordatorios) requiere activar también el trait FechaObjetivo (O2)")
#endif

#if Recordatorios && FechaObjetivo
import SwiftUI

/// Aviso de hábito diario y libros que vencen pronto, encima de la lista.
// Función del ViewModel y no un `struct View` aparte: una vista con @Environment o con un
// ViewModel guardado va en su propio contenedor, y en Windows ese contenedor salía vacío dentro
// de la tarjeta de la cabecera (no se veía nada). Es la misma regla que en el detalle.
extension RemindersViewModel {
    @ViewBuilder
    func remindersBanner(books: [Book]) -> some View {
        let vm = self
        let dueDateVM = self.dueDateVM
        let urgentBooks = vm.urgentBooks(from: books, dueDates: dueDateVM.dueDates)

        VStack(alignment: .leading, spacing: 8) {
            // Aviso de hábito diario
            HStack {
                Text(vm.readToday ? "Hábito diario completado" : "Recuerda leer un rato hoy")
                    .font(.subheadline)
                    .bold()
                    .optionalForegroundColor(vm.readToday ? .green : nil)

                Spacer()

                Button(vm.readToday ? "Hecho" : "Marcar") {
                    vm.readToday.toggle()
                }
            }

            // Alertas para libros no terminados que vencen pronto o ya vencieron
            if urgentBooks.isEmpty {
                Text("No tienes libros próximos a vencer")
                    .font(.caption)
                    .foregroundColor(.secondary)
            } else {
                ForEach(urgentBooks) { book in
                    if let dueDate = dueDateVM.dueDate(for: book.id) {
                        HStack {
                            Text(book.title)
                                .font(.caption)
                                .bold()
                            Spacer()
                            Text(vm.alertText(for: dueDate))
                                .font(.caption)
                                .foregroundColor(vm.daysUntil(dueDate) < 0 ? .red : .orange)
                        }
                    }
                }
            }
        }
        .padding(.vertical, 4)
    }
}
#endif