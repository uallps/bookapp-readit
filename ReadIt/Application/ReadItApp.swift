import SwiftUI

@main
struct ReadItApp: App {
    /// Una sola configuración para toda la app: la comparten Libros y Ajustes.
    @State private var config: AppConfig
    @State private var selection: String? = "libros"
    @State private var showSplash = true

    // Los ViewModels de las características que tienen pantalla propia en la barra lateral
    // (o que esas pantallas leen del entorno). No los crea la app: se los pide al registro.
#if Progreso
    @State private var progressVM: ProgressViewModel
#endif
#if Categorias
    @State private var categoriesVM: CategoriesViewModel
#endif
#if Temporizador
    @State private var timerVM: ReadingTimerViewModel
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

    init() {
        // La configuración se crea aquí: los plugins la reciben al crearse, en su contexto.
        let config = AppConfig()
        _config = State(wrappedValue: config)

        // Sesión 11: la app no crea ni registra plugins. Le pasa al registro el manifiesto del
        // producto y el registro los crea en orden. Un producto mal configurado (un plugin sin
        // los que requiere) no arranca: es un error nuestro, y cuanto antes se vea, mejor.
        do {
            try PluginRegistry.shared.load(PluginManifest.plugins, config: config)
        } catch {
            fatalError("Producto no válido: \(error)")
        }

#if Progreso
        _progressVM = State(wrappedValue: Self.loadedPlugin(ProgressViewModel.self))
#endif
#if Categorias
        _categoriesVM = State(wrappedValue: Self.loadedPlugin(CategoriesViewModel.self))
#endif
#if Temporizador
        _timerVM = State(wrappedValue: Self.loadedPlugin(ReadingTimerViewModel.self))
#endif
#if Estadisticas
        _statsVM = State(wrappedValue: Self.loadedPlugin(StatsViewModel.self))
#endif
#if RetoAnual
        _challengeVM = State(wrappedValue: Self.loadedPlugin(AnnualChallengeViewModel.self))
#endif
#if RegistroActividad
        _activityVM = State(wrappedValue: Self.loadedPlugin(ActivityLogViewModel.self))
#endif
    }

    /// Un plugin que ya ha creado el registro. Si no está, el manifiesto no cuadra con las
    /// condiciones del producto: se para al arrancar diciendo cuál falta.
    private static func loadedPlugin<P: FeaturePlugin>(_ type: P.Type) -> P {
        guard let plugin = PluginRegistry.shared.plugin(type) else {
            fatalError("El manifiesto del producto no incluye \(type)")
        }
        return plugin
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
#if Estadisticas
            .environment(statsVM)
#endif
#if RetoAnual
            .environment(challengeVM)
#endif
#if RegistroActividad
            .environment(activityVM)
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
#if Estadisticas
            .environment(statsVM)
#endif
#if RetoAnual
            .environment(challengeVM)
#endif
#if RegistroActividad
            .environment(activityVM)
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