#if Recordatorios && !FechaObjetivo
#error("O3 (Recordatorios) requiere activar también el trait FechaObjetivo (O2)")
#endif

#if Recordatorios && FechaObjetivo
import SwiftUI

struct RemindersBannerView: View {
    let books: [Book]
    @Environment(DueDateViewModel.self) private var dueDateVM
    @Environment(RemindersViewModel.self) private var remindersVM

    var body: some View {
        let urgentBooks = remindersVM.urgentBooks(from: books, dueDates: dueDateVM.dueDates)

        VStack(alignment: .leading, spacing: 8) {
            // Aviso de hábito diario
            HStack {
                Text(remindersVM.readToday ? "Hábito diario completado" : "Recuerda leer un rato hoy")
                    .font(.subheadline)
                    .bold()
                    .foregroundColor(remindersVM.readToday ? .green : .primary)

                Spacer()

                Button(remindersVM.readToday ? "Hecho" : "Marcar") {
                    remindersVM.readToday.toggle()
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
                            Text(remindersVM.alertText(for: dueDate))
                                .font(.caption)
                                .foregroundColor(remindersVM.daysUntil(dueDate) < 0 ? .red : .orange)
                        }
                    }
                }
            }
        }
        .padding(.vertical, 4)
    }
}
#endif