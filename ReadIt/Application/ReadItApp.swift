import SwiftUI

@main
struct ReadItApp: App {
    /// Una sola configuración para toda la app: la comparten Libros y Ajustes.
    @State private var config: AppConfig
    @State private var selection: String? = "libros"

#if Progreso
    @State private var progressVM: ProgressViewModel
#endif
#if Categorias
    @State private var categoriesVM: CategoriesViewModel
#endif

#if Temporizador
    /// ViewModel independiente para O4, solo existe si se compila el producto con Temporizador.
    @State private var timerVM: ReadingTimerViewModel
#endif

#if Notas
    @State private var notesVM: NotesViewModel
#endif

#if Prioridades
    @State private var priorityVM: PriorityViewModel
#endif

#if ListaDeseos
    @State private var wishlistVM: WishlistViewModel
#endif
#if AlertasContenido
    @State private var contentAlertsVM: ContentAlertsViewModel
#endif
#if BusquedaOrden
    @State private var searchSortVM: BookSearchSortViewModel
#endif
#if Estadisticas
    @State private var statsVM: StatsViewModel
#endif
#if RetoAnual
    @State private var challengeVM: AnnualChallengeViewModel
#endif
#if RegistroActividad
    @State private var activityVM: ActivityLogViewModel
#endif
#if Valoraciones
    @State private var ratingsVM: RatingsViewModel
#endif
#if FechaObjetivo
    @State private var dueDateVM: DueDateViewModel
#endif
#if Recordatorios && FechaObjetivo
    @State private var remindersVM: RemindersViewModel
#endif

    init() {
        // La configuración se crea aquí: los plugins de vista la necesitan al crearse.
        let config = AppConfig()
        _config = State(wrappedValue: config)

#if Progreso
        let progress = ProgressViewModel(config: config)
        PluginRegistry.shared.register(progress)
        _progressVM = State(wrappedValue: progress)
#endif
        // Búsqueda y orden va justo después de Progreso: su buscador sale el primero en la cabecera
        // de la lista. (Ordenar antes o después de filtrar da lo mismo: los filtros no cambian el orden.)
#if BusquedaOrden
        let searchSort = BookSearchSortViewModel(config: config)
        PluginRegistry.shared.register(searchSort)
        _searchSortVM = State(wrappedValue: searchSort)
#endif
#if Categorias
        let categories = CategoriesViewModel(config: config)
        PluginRegistry.shared.register(categories)
        _categoriesVM = State(wrappedValue: categories)
#endif
#if Temporizador
        let timer = ReadingTimerViewModel(config: config)
        PluginRegistry.shared.register(timer)
        _timerVM = State(wrappedValue: timer)
#endif
#if Notas
        let notes = NotesViewModel(config: config)
        PluginRegistry.shared.register(notes)
        _notesVM = State(wrappedValue: notes)
#endif
#if Prioridades
        let priorities = PriorityViewModel(config: config)
        PluginRegistry.shared.register(priorities)
        _priorityVM = State(wrappedValue: priorities)
#endif
#if ListaDeseos
        let wishlist = WishlistViewModel(config: config)
        PluginRegistry.shared.register(wishlist)
        _wishlistVM = State(wrappedValue: wishlist)
#endif
#if AlertasContenido
        let contentAlerts = ContentAlertsViewModel(config: config)
        PluginRegistry.shared.register(contentAlerts)
        _contentAlertsVM = State(wrappedValue: contentAlerts)
#endif
#if Estadisticas
        let stats = StatsViewModel(config: config)
        PluginRegistry.shared.register(stats)
        _statsVM = State(wrappedValue: stats)
#endif
#if RetoAnual
        let challenge = AnnualChallengeViewModel(config: config)
        PluginRegistry.shared.register(challenge)
        _challengeVM = State(wrappedValue: challenge)
#endif
#if RegistroActividad
        let activity = ActivityLogViewModel(config: config)
        PluginRegistry.shared.register(activity)
        _activityVM = State(wrappedValue: activity)
#endif
#if Valoraciones
        let ratings = RatingsViewModel(config: config)
        PluginRegistry.shared.register(ratings)
        _ratingsVM = State(wrappedValue: ratings)
#endif
#if FechaObjetivo
        let dueDates = DueDateViewModel(config: config)
        PluginRegistry.shared.register(dueDates)
        _dueDateVM = State(wrappedValue: dueDates)
#endif
#if Recordatorios && FechaObjetivo
        let reminders = RemindersViewModel(config: config, dueDateVM: dueDates)
        PluginRegistry.shared.register(reminders)
        _remindersVM = State(wrappedValue: reminders)
#endif
    }

    var body: some Scene {
        WindowGroup {
#if os(iOS)
            TabView {
                BookListView(storageProvider: config.storageType.makeProvider())
                    .id(config.storageType)
                    .tabItem { Label("Libros", systemImage: "books.vertical") }
#if Temporizador
                if config.enableTimer {
                    ReadingTimerView()
                        .tabItem { Label("Temporizador", systemImage: "clock") }
                }
#endif
#if Estadisticas
                if config.enableStats {
                    StatsView()
                        .tabItem { Label("Estadísticas", systemImage: "checklist") }
                }
#endif
#if RetoAnual
                if config.enableAnnualChallenge {
                    AnnualChallengeView()
                        .tabItem { Label("Reto Anual", systemImage: "star.fill") }
                }
#endif
#if RegistroActividad
                if config.enableActivityLog {
                    ActivityLogView()
                        .tabItem { Label("Actividad", systemImage: "calendar") }
                }
#endif
                SettingsView()
                    .tabItem { Label("Ajustes", systemImage: "gearshape") }
            }
            .environment(config)
#if Progreso
            .environment(progressVM)
#endif
#if Categorias
            .environment(categoriesVM)
#endif
#if Temporizador
            .environment(timerVM)
#endif
#if Notas
            .environment(notesVM)
#endif
#if Prioridades
            .environment(priorityVM)
#endif
#if ListaDeseos
            .environment(wishlistVM)
#endif
#if AlertasContenido
            .environment(contentAlertsVM)
#endif
#if BusquedaOrden
            .environment(searchSortVM)
#endif
#if Estadisticas
            .environment(statsVM)
#endif
#if RetoAnual
            .environment(challengeVM)
#endif
#if RegistroActividad
            .environment(activityVM)
#endif
#if Valoraciones
            .environment(ratingsVM)
#endif
#if FechaObjetivo
            .environment(dueDateVM)
#endif
#if Recordatorios && FechaObjetivo
            .environment(remindersVM)
#endif

#else
            NavigationSplitView {
                List(selection: $selection) {
                    NavigationLink(value: "libros") {
                        sidebarLabel("Libros", systemImage: "books.vertical", value: "libros")
                    }
#if Temporizador
                    if config.enableTimer {
                        NavigationLink(value: "temporizador") {
                            sidebarLabel("Temporizador", systemImage: "clock", value: "temporizador")
                        }
                    }
#endif
#if Estadisticas
                    if config.enableStats {
                        NavigationLink(value: "estadisticas") {
                            sidebarLabel("Estadísticas", systemImage: "checklist", value: "estadisticas")
                        }
                    }
#endif
#if RetoAnual
                    if config.enableAnnualChallenge {
                        NavigationLink(value: "retoAnual") {
                            sidebarLabel("Reto Anual", systemImage: "star.fill", value: "retoAnual")
                        }
                    }
#endif
#if RegistroActividad
                    if config.enableActivityLog {
                        NavigationLink(value: "actividad") {
                            sidebarLabel("Actividad", systemImage: "calendar", value: "actividad")
                        }
                    }
#endif
                    NavigationLink(value: "ajustes") {
                        sidebarLabel("Ajustes", systemImage: "gearshape", value: "ajustes")
                    }
                }
                // Ancho de la barra lateral: empieza en 220, nunca baja de 170 (para que se lean
                // «Estadísticas» o «Temporizador») y se puede arrastrar hasta 320.
                .navigationSplitViewColumnWidth(min: 170, ideal: 220, max: 320)
            } detail: {
                switch selection {
                case "libros":
                    BookListView(storageProvider: config.storageType.makeProvider())
#if Temporizador
                case "temporizador":
                    if config.enableTimer {
                        ReadingTimerView()
                    } else {
                        Text("Activa el temporizador en Ajustes")
                    }
#endif
#if Estadisticas
                case "estadisticas":
                    if config.enableStats {
                        StatsView()
                    } else {
                        Text("Activa las estadísticas en Ajustes")
                    }
#endif
#if RetoAnual
                case "retoAnual":
                    if config.enableAnnualChallenge {
                        AnnualChallengeView()
                    } else {
                        Text("Activa el reto anual en Ajustes")
                    }
#endif
#if RegistroActividad
                case "actividad":
                    if config.enableActivityLog {
                        ActivityLogView()
                    } else {
                        Text("Activa el registro de actividad en Ajustes")
                    }
#endif
                case "ajustes":
                    SettingsView()
                default:
                    Text("Elige una opción")
                }
            }
            .environment(config)
#if Progreso
            .environment(progressVM)
#endif
#if Categorias
            .environment(categoriesVM)
#endif
#if Temporizador
            .environment(timerVM)
#endif
#if Notas
            .environment(notesVM)
#endif
#if Prioridades
            .environment(priorityVM)
#endif
#if ListaDeseos
            .environment(wishlistVM)
#endif
#if AlertasContenido
            .environment(contentAlertsVM)
#endif
#if BusquedaOrden
            .environment(searchSortVM)
#endif
#if Estadisticas
            .environment(statsVM)
#endif
#if RetoAnual
            .environment(challengeVM)
#endif
#if RegistroActividad
            .environment(activityVM)
#endif
#if Valoraciones
            .environment(ratingsVM)
#endif
#if FechaObjetivo
            .environment(dueDateVM)
#endif
#if Recordatorios && FechaObjetivo
            .environment(remindersVM)
#endif

#endif
        }
    }

    /// Opción de la barra lateral. En Mac la List ya resalta la opción elegida; en Linux y Windows
    /// no, así que se marca a mano con fondo y color de acento para saber en qué pantalla estás.
    @ViewBuilder
    private func sidebarLabel(_ title: String, systemImage: String, value: String) -> some View {
#if os(macOS)
        Label(title, systemImage: systemImage)
#else
        let isSelected = selection == value
        Label(title, systemImage: systemImage)
            .foregroundColor(isSelected ? .bookAccent : .primary)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 6)
                    .fill(isSelected ? Color.bookAccent.opacity(0.15) : Color.clear)
            )
#endif
    }
}