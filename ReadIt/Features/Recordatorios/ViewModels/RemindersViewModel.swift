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

    // Pendiente (Adrián): declarar `static var requires` con el plugin de Fecha objetivo, para que
    // el registro compruebe la restricción y lo cree antes. Mientras tanto funciona porque en el
    // manifiesto Fecha objetivo va antes que Recordatorios.
    // MARK: - Sesión 11: lo que usa el registro al cargar el manifiesto

    static var category: PluginCategory { .planning }
    static var requires: [FeaturePlugin.Type] { [DueDateViewModel.self] }

    /// Recordatorios necesita el plugin de Fecha objetivo: se lo pide al registro, no a la app.
    convenience init(context: PluginContext) {
        guard let dueDates = context.plugin(DueDateViewModel.self) else {
            fatalError("Recordatorios necesita el plugin de Fecha objetivo y no está creado")
        }
        self.init(config: context.config, dueDateVM: dueDates)
    }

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