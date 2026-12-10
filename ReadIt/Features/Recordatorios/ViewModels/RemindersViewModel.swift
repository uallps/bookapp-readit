#if Recordatorios && FechaObjetivo
import Foundation
import Observation

/// Plugin de funcionalidad para O3 (Recordatorios).
@Observable
final class RemindersViewModel: FeaturePlugin {
    let name = "Recordatorios"
    var readToday: Bool = false

    @ObservationIgnored let config: AppConfig
    /// Las fechas objetivo (O2), de las que dependen los avisos. O3 ya exige O2 para compilar.
    @ObservationIgnored let dueDateVM: DueDateViewModel

    init(config: AppConfig, dueDateVM: DueDateViewModel) {
        self.config = config
        self.dueDateVM = dueDateVM
    }

    func urgentBooks(from books: [Book], dueDates: [UUID: Date]) -> [Book] {
        books.filter { book in
            guard book.state != .finished, let dueDate = dueDates[book.id] else { return false }
            return daysUntil(dueDate) <= 3
        }
    }

    func daysUntil(_ date: Date) -> Int {
        let startToday = Calendar.current.startOfDay(for: Date())
        let startTarget = Calendar.current.startOfDay(for: date)
        return Calendar.current.dateComponents([.day], from: startToday, to: startTarget).day ?? 0
    }

    func alertText(for date: Date) -> String {
        let days = daysUntil(date)
        if days < 0 {
            return "Vencido hace \(abs(days)) día(s)"
        } else if days == 0 {
            return "Vence hoy"
        } else {
            return "Vence en \(days) día(s)"
        }
    }
}
#endif