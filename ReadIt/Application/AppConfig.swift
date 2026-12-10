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
    // F2: Notas (activado por defecto bajo el flag de compilación #if Notas)
    var enableNotes: Bool {
        didSet { store(enableNotes, forKey: "enableNotes") }
    }
#endif

#if ListaDeseos
    // Feature opcional: Lista de Deseos (activada por defecto bajo #if ListaDeseos)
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
    // F5: Estadísticas (activado por defecto bajo el flag de compilación #if Estadisticas)
    var enableStats: Bool {
        didSet { store(enableStats, forKey: "enableStats") }
    }
#endif

#if RetoAnual
    // O6: Reto anual de lectura (activado por defecto bajo #if RetoAnual)
    var enableAnnualChallenge: Bool {
        didSet { store(enableAnnualChallenge, forKey: "enableAnnualChallenge") }
    }
#endif

#if RegistroActividad
    // O9: Registro de actividad de lectura (activado por defecto bajo #if RegistroActividad)
    var enableActivityLog: Bool {
        didSet { store(enableActivityLog, forKey: "enableActivityLog") }
    }
#endif

    // O4: Temporizador en vivo (desactivado por defecto)
    var enableTimer: Bool {
        didSet { store(enableTimer, forKey: "enableTimer") }
    }

#if Recordatorios
    // O3: Recordatorios
    var enableReminders: Bool {
        didSet { store(enableReminders, forKey: "enableReminders") }
    }
#endif

    // O5: Persistencia (JSON / SwiftData)  <--- NUEVO (1)
    var storageType: StorageType {
        didSet { store(storageType.rawValue, forKey: "storageType") }
    }

    @ObservationIgnored private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        showDueDates = defaults.object(forKey: "showDueDates") as? Bool ?? true
        showPriorities = defaults.object(forKey: "showPriorities") as? Bool ?? true

        // F1-F5 leen de UserDefaults
        enableProgress = defaults.object(forKey: "enableProgress") as? Bool ?? false
        
#if Notas
        // Se inicializa a true por defecto cuando el módulo Notas está compilado
        enableNotes = defaults.object(forKey: "enableNotes") as? Bool ?? true
#endif

#if ListaDeseos
        // Se inicializa a true por defecto cuando el módulo ListaDeseos está compilado
        enableWishlist = defaults.object(forKey: "enableWishlist") as? Bool ?? true
#endif

#if Categorias
        enableCategories = defaults.object(forKey: "enableCategories") as? Bool ?? false
#endif
#if BusquedaOrden
        enableSearchAndSort = defaults.object(forKey: "enableSearchAndSort") as? Bool ?? true
#endif
#if AlertasContenido
        enableContentAlerts = defaults.object(forKey: "enableContentAlerts") as? Bool ?? true
#endif
        enableRatings = defaults.object(forKey: "enableRatings") as? Bool ?? false
#if Estadisticas
        // Se inicializa a true por defecto cuando el módulo Estadisticas está compilado
        enableStats = defaults.object(forKey: "enableStats") as? Bool ?? true
#endif
#if RetoAnual
        // Se inicializa a true por defecto cuando el módulo RetoAnual está compilado
        enableAnnualChallenge = defaults.object(forKey: "enableAnnualChallenge") as? Bool ?? true
#endif
#if RegistroActividad
        // Se inicializa a true por defecto cuando el módulo RegistroActividad está compilado
        enableActivityLog = defaults.object(forKey: "enableActivityLog") as? Bool ?? true
#endif

        // O4: Temporizador en vivo
        enableTimer = defaults.object(forKey: "enableTimer") as? Bool ?? false

#if Recordatorios
        // Se activa por defecto cuando Recordatorios está compilado
        enableReminders = defaults.object(forKey: "enableReminders") as? Bool ?? true
#endif

        // <--- NUEVO (2)
        storageType = StorageType(rawValue: defaults.string(forKey: "storageType") ?? "") ?? .json
    }

    // <--- CAMBIADO (3): de Bool a Any
    private func store(_ value: Any, forKey key: String) {
        defaults.set(value, forKey: key)
        defaults.synchronize()
    }
}