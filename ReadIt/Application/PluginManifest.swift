
import Foundation

/// El manifiesto del producto (Sesión 11): los plugins que lleva, uno por característica elegida.
/// Es el único sitio de la app que crea plugins. Aquí solo hay tipos: los crea el registro,
/// en el orden que piden sus dependencias.
///
/// El orden de esta lista es el orden en que salen sus vistas (cabecera, fila, detalle, Ajustes)
/// cuando ningún plugin requiere a otro. Añadir una característica a la línea es añadir un bloque `#if`.
enum PluginManifest {
    static var plugins: [FeaturePlugin.Type] {
        var plugins: [FeaturePlugin.Type] = []

#if Progreso
        plugins.append(ProgressViewModel.self)
#endif

        // Búsqueda y orden va justo después de Progreso: su buscador sale el primero en la cabecera.
#if BusquedaOrden
        plugins.append(BookSearchSortViewModel.self)
#endif

#if BusquedaISBN
        plugins.append(ISBNLookupViewModel.self)
#endif

#if Categorias
        plugins.append(CategoriesViewModel.self)
#endif

#if Temporizador
        plugins.append(ReadingTimerViewModel.self)
#endif

#if Notas
        plugins.append(NotesViewModel.self)
#endif

#if Prioridades
        plugins.append(PriorityViewModel.self)
#endif

#if ListaDeseos
        plugins.append(WishlistViewModel.self)
#endif

#if AlertasContenido
        plugins.append(ContentAlertsViewModel.self)
#endif

#if Estadisticas
        plugins.append(StatsViewModel.self)
#endif

#if RetoAnual
        plugins.append(AnnualChallengeViewModel.self)
#endif

#if RegistroActividad
        plugins.append(ActivityLogViewModel.self)
#endif

#if Valoraciones
        plugins.append(RatingsViewModel.self)
#endif

#if FechaObjetivo
        plugins.append(DueDateViewModel.self)
#endif

#if Recordatorios && !FechaObjetivo
#error("Producto no válido: Recordatorios requiere FechaObjetivo")
#endif

#if Recordatorios && FechaObjetivo
        plugins.append(RemindersViewModel.self)
#endif

        return plugins
    }
}
