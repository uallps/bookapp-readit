
import Foundation
import Observation

/// Feature flags en ejecución: qué características muestra la app y dónde guarda los libros.
@Observable
final class AppConfig {
    var showDueDates: Bool {
        didSet { store(showDueDates, forKey: "showDueDates") }
    }

    var showPriorities: Bool {
        didSet { store(showPriorities, forKey: "showPriorities") }
    }

    // F1: Progreso
    var enableProgress: Bool {
        didSet { store(enableProgress, forKey: "enableProgress") }
    }

#if Notas
    // F2: Notas
    var enableNotes: Bool {
        didSet { store(enableNotes, forKey: "enableNotes") }
    }
#endif

#if ListaDeseos
    // Lista de deseos
    var enableWishlist: Bool {
        didSet { store(enableWishlist, forKey: "enableWishlist") }
    }
#endif

#if Categorias
    var enableCategories: Bool {
        didSet { store(enableCategories, forKey: "enableCategories") }
    }
#endif

#if BusquedaOrden
    var enableSearchAndSort: Bool {
        didSet { store(enableSearchAndSort, forKey: "enableSearchAndSort") }
    }
#endif

#if BusquedaISBN
    // O11: Datos de un libro por ISBN
    var enableISBNLookup: Bool {
        didSet { store(enableISBNLookup, forKey: "enableISBNLookup") }
    }
#endif

#if AlertasContenido
    var enableContentAlerts: Bool {
        didSet { store(enableContentAlerts, forKey: "enableContentAlerts") }
    }
#endif

    // F4: Valoraciones
    var enableRatings: Bool {
        didSet { store(enableRatings, forKey: "enableRatings") }
    }

#if Estadisticas
    // F5: Estadísticas
    var enableStats: Bool {
        didSet { store(enableStats, forKey: "enableStats") }
    }
#endif

#if RetoAnual
    // O6: Reto anual de lectura
    var enableAnnualChallenge: Bool {
        didSet { store(enableAnnualChallenge, forKey: "enableAnnualChallenge") }
    }
#endif

#if RegistroActividad
    // O9: Registro de actividad de lectura
    var enableActivityLog: Bool {
        didSet { store(enableActivityLog, forKey: "enableActivityLog") }
    }
#endif

    // O4: Temporizador en vivo
    var enableTimer: Bool {
        didSet { store(enableTimer, forKey: "enableTimer") }
    }

#if Recordatorios
    // O3: Recordatorios
    var enableReminders: Bool {
        didSet { store(enableReminders, forKey: "enableReminders") }
    }
#endif

    // O5: Persistencia (JSON / SwiftData)
    var storageType: StorageType {
        didSet { store(storageType.rawValue, forKey: "storageType") }
    }

    @ObservationIgnored private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults

        showDueDates = defaults.object(forKey: "showDueDates") as? Bool ?? true
        showPriorities = defaults.object(forKey: "showPriorities") as? Bool ?? true

        // F1: Progreso
        enableProgress = defaults.object(forKey: "enableProgress") as? Bool ?? false

#if Notas
        enableNotes = defaults.object(forKey: "enableNotes") as? Bool ?? true
#endif

#if ListaDeseos
        enableWishlist = defaults.object(forKey: "enableWishlist") as? Bool ?? true
#endif

#if Categorias
        enableCategories = defaults.object(forKey: "enableCategories") as? Bool ?? false
#endif

#if BusquedaOrden
        enableSearchAndSort = defaults.object(forKey: "enableSearchAndSort") as? Bool ?? true
#endif

#if BusquedaISBN
        enableISBNLookup = defaults.object(forKey: "enableISBNLookup") as? Bool ?? true
#endif

#if AlertasContenido
        enableContentAlerts = defaults.object(forKey: "enableContentAlerts") as? Bool ?? true
#endif

        // F4: Valoraciones
        enableRatings = defaults.object(forKey: "enableRatings") as? Bool ?? false

#if Estadisticas
        enableStats = defaults.object(forKey: "enableStats") as? Bool ?? true
#endif

#if RetoAnual
        enableAnnualChallenge = defaults.object(forKey: "enableAnnualChallenge") as? Bool ?? true
#endif

#if RegistroActividad
        enableActivityLog = defaults.object(forKey: "enableActivityLog") as? Bool ?? true
#endif

        // O4: Temporizador en vivo
        enableTimer = defaults.object(forKey: "enableTimer") as? Bool ?? false

#if Recordatorios
        enableReminders = defaults.object(forKey: "enableReminders") as? Bool ?? true
#endif

        storageType = StorageType(
            rawValue: defaults.string(forKey: "storageType") ?? ""
        ) ?? .json
    }

    private func store(_ value: Any, forKey key: String) {
        defaults.set(value, forKey: key)
        defaults.synchronize()
    }
}
