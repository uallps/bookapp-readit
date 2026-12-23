import SwiftUI

@main
struct ReadItApp: App {
    /// Una sola configuración para toda la app: la comparten Libros y Ajustes.
    @State private var config: AppConfig
    @State private var selection: String? = "libros"
    @State private var showSplash = true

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
        PluginRegistry.shared.register(progress, category: .bookDetails)
        _progressVM = State(wrappedValue: progress)
#endif
        // Búsqueda y orden va justo después de Progreso: su buscador sale el primero en la cabecera
        // de la lista. (Ordenar antes o después de filtrar da lo mismo: los filtros no cambian el orden.)
#if BusquedaOrden
        let searchSort = BookSearchSortViewModel(config: config)
        PluginRegistry.shared.register(searchSort, category: .library)
        _searchSortVM = State(wrappedValue: searchSort)
#endif
#if Categorias
        let categories = CategoriesViewModel(config: config)
        PluginRegistry.shared.register(categories, category: .library)
        _categoriesVM = State(wrappedValue: categories)
#endif
#if Temporizador
        let timer = ReadingTimerViewModel(config: config)
        PluginRegistry.shared.register(timer, category: .habitsAndMetrics)
        _timerVM = State(wrappedValue: timer)
#endif
#if Notas
        let notes = NotesViewModel(config: config)
        PluginRegistry.shared.register(notes, category: .bookDetails)
        _notesVM = State(wrappedValue: notes)
#endif
#if Prioridades
        let priorities = PriorityViewModel(config: config)
        PluginRegistry.shared.register(priorities, category: .library)
        _priorityVM = State(wrappedValue: priorities)
#endif
#if ListaDeseos
        let wishlist = WishlistViewModel(config: config)
        PluginRegistry.shared.register(wishlist, category: .library)
        _wishlistVM = State(wrappedValue: wishlist)
#endif
#if AlertasContenido
        let contentAlerts = ContentAlertsViewModel(config: config)
        PluginRegistry.shared.register(contentAlerts, category: .bookDetails)
        _contentAlertsVM = State(wrappedValue: contentAlerts)
#endif
#if Estadisticas
        let stats = StatsViewModel(config: config)
        PluginRegistry.shared.register(stats, category: .habitsAndMetrics)
        _statsVM = State(wrappedValue: stats)
#endif
#if RetoAnual
        let challenge = AnnualChallengeViewModel(config: config)
        PluginRegistry.shared.register(challenge, category: .habitsAndMetrics)
        _challengeVM = State(wrappedValue: challenge)
#endif
#if RegistroActividad
        let activity = ActivityLogViewModel(config: config)
        PluginRegistry.shared.register(activity, category: .habitsAndMetrics)
        _activityVM = State(wrappedValue: activity)
#endif
#if Valoraciones
        let ratings = RatingsViewModel(config: config)
        PluginRegistry.shared.register(ratings, category: .bookDetails)
        _ratingsVM = State(wrappedValue: ratings)
#endif
#if FechaObjetivo
        let dueDates = DueDateViewModel(config: config)
        PluginRegistry.shared.register(dueDates, category: .planning)
        _dueDateVM = State(wrappedValue: dueDates)
#endif
#if Recordatorios && FechaObjetivo
        let reminders = RemindersViewModel(config: config, dueDateVM: dueDates)
        PluginRegistry.shared.register(reminders, category: .planning)
        _remindersVM = State(wrappedValue: reminders)
#endif
    }

    var body: some Scene {
        WindowGroup("ReadIT") {
            if showSplash {
                SplashScreenView {
#if os(macOS) || os(iOS)
                    withAnimation(.easeOut(duration: 0.25)) {
                        showSplash = false
                    }
#else
                    showSplash = false
#endif
                }
            } else {
#if os(iOS)
            TabView {
                BookListView(storageProvider: config.storageType.makeProvider())
                    .id(config.storageType)
                    .tabItem { Label("Libros", systemImage: "books.vertical") }
#if Categorias
                if config.enableCategories {
                    CategoriesListView()
                        .tabItem { Label("Categorías", systemImage: "tag") }
                }
#endif
#if Temporizador
                if config.enableTimer {
                    ReadingTimerView()
                        .tabItem { Label("Temporizador", systemImage: "clock") }
                }
#endif
#if Estadisticas || RetoAnual
                if showInsightsTab {
                    insightsDestinationView
                        .tabItem { Label(insightsTabTitle, systemImage: insightsTabIcon) }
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
                VStack(alignment: .leading, spacing: 0) {
                    ReadItBrandHeader()
                    Divider()
#if os(macOS)
                    List(selection: $selection) {
                        NavigationLink(value: "libros") {
                            Label("Libros", systemImage: "books.vertical")
                        }
#if Categorias
                        if config.enableCategories {
                            NavigationLink(value: "categorias") {
                                Label("Categorías", systemImage: "tag")
                            }
                        }
#endif
#if Temporizador
                        if config.enableTimer {
                            NavigationLink(value: "temporizador") {
                                Label("Temporizador", systemImage: "clock")
                            }
                        }
#endif
#if Estadisticas || RetoAnual
                        if showInsightsTab {
                            NavigationLink(value: "insights") {
                                Label(insightsTabTitle, systemImage: insightsTabIcon)
                            }
                        }
#endif
#if RegistroActividad
                        if config.enableActivityLog {
                            NavigationLink(value: "actividad") {
                                Label("Actividad", systemImage: "calendar")
                            }
                        }
#endif
                    }
                    .listStyle(.sidebar)
#else
                    ScrollView {
                        VStack(alignment: .leading, spacing: 4) {
                            sidebarItem("Libros", systemImage: "books.vertical", value: "libros")
#if Categorias
                            if config.enableCategories {
                                sidebarItem("Categorías", systemImage: "tag", value: "categorias")
                            }
#endif
#if Temporizador
                            if config.enableTimer {
                                sidebarItem("Temporizador", systemImage: "clock", value: "temporizador")
                            }
#endif
#if Estadisticas || RetoAnual
                            if showInsightsTab {
                                sidebarItem(insightsTabTitle, systemImage: insightsTabIcon, value: "insights")
                            }
#endif
#if RegistroActividad
                            if config.enableActivityLog {
                                sidebarItem("Actividad", systemImage: "calendar", value: "actividad")
                            }
#endif
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 8)
                    }
#endif
                    Divider()
                    sidebarItem("Ajustes", systemImage: "gearshape", value: "ajustes")
                        .padding(.horizontal, 10)
                        .padding(.vertical, 8)
                }
                // Ancho de la barra lateral: empieza en 220, nunca baja de 170 (para que se lean
                // «Reto y métricas» o «Temporizador») y se puede arrastrar hasta 320.
                .navigationSplitViewColumnWidth(min: 170, ideal: 220, max: 320)
            } detail: {
                switch selection {
                case "libros":
                    BookListView(storageProvider: config.storageType.makeProvider())
#if Categorias
                case "categorias":
                    if config.enableCategories {
                        CategoriesListView()
                    } else {
                        Text("Activa las categorías en Ajustes")
                    }
#endif
#if Temporizador
                case "temporizador":
                    if config.enableTimer {
                        ReadingTimerView()
                    } else {
                        Text("Activa el temporizador en Ajustes")
                    }
#endif
#if Estadisticas || RetoAnual
                case "insights":
                    insightsDestinationView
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
    }

#if Estadisticas || RetoAnual
    private var showStatsEnabled: Bool {
#if Estadisticas
        config.enableStats
#else
        false
#endif
    }

    private var showChallengeEnabled: Bool {
#if RetoAnual
        config.enableAnnualChallenge
#else
        false
#endif
    }

    private var showInsightsTab: Bool {
        showStatsEnabled || showChallengeEnabled
    }

    private var insightsTabTitle: String {
        if showStatsEnabled && showChallengeEnabled {
            return "Reto y métricas"
        }
        if showStatsEnabled {
            return "Estadísticas"
        }
        return "Reto anual"
    }

    private var insightsTabIcon: String {
        showChallengeEnabled ? "star.fill" : "checklist"
    }

    @ViewBuilder
    private var insightsDestinationView: some View {
#if Estadisticas && RetoAnual
        if showStatsEnabled && showChallengeEnabled {
            ReadingInsightsView()
        } else if showStatsEnabled {
            statsDestinationView
        } else if showChallengeEnabled {
            AnnualChallengeView()
        } else {
            Text("Activa las estadísticas o el reto anual en Ajustes")
        }
#elseif Estadisticas
        if showStatsEnabled {
            statsDestinationView
        } else {
            Text("Activa las estadísticas en Ajustes")
        }
#elseif RetoAnual
        if showChallengeEnabled {
            AnnualChallengeView()
        } else {
            Text("Activa el reto anual en Ajustes")
        }
#endif
    }
#endif

#if Estadisticas
    @ViewBuilder
    private var statsDestinationView: some View {
#if Categorias
        StatsView {
            CategoryStatsSection.view(
                books: statsVM.books,
                categoriesVM: categoriesVM,
                isEnabled: config.enableCategories
            )
        }
#else
        StatsView()
#endif
    }
#endif

#if !os(iOS)
    /// Botón de navegación de la barra lateral con el mismo formato limpio en todas las secciones.
    @ViewBuilder
    private func sidebarItem(_ title: String, systemImage: String, value: String) -> some View {
        let isSelected = selection == value
        let content = Label(title, systemImage: systemImage)
            .optionalForegroundColor(isSelected ? .bookAccent : nil)
            .padding(.horizontal, 8)
            .padding(.vertical, 6)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(isSelected ? Color.bookAccent.opacity(0.14) : Color.clear)
            .clipShape(RoundedRectangle(cornerRadius: 6))
#if os(Linux)
        // En GTK un Button aunque sea .plain dibuja una línea inferior del tema;
        // con onTapGesture queda limpio e idéntico en toda la barra lateral.
        content.onTapGesture { selection = value }
#elseif os(macOS)
        Button { selection = value } label: {
            content.contentShape(Rectangle())
        }
        .buttonStyle(.plain)
#else
        // En Windows se mantiene Button: el script windows-ui.ps1 pulsa «Libros» y «Ajustes» por texto.
        Button { selection = value } label: {
            content
        }
        .buttonStyle(.plain)
#endif
    }
#endif
}