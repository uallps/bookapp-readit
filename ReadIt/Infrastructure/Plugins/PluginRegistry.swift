import SwiftUI

/// Registro Singleton de plugins. El núcleo habla con él, nunca con un plugin concreto.
final class PluginRegistry {
    static let shared = PluginRegistry()

    private(set) var plugins: [FeaturePlugin] = []
    private var pluginCategories: [ObjectIdentifier: PluginCategory] = [:]

    /// No es privado: cada prueba crea su propio registro vacío y aislado sin compartirlo con la app.
    init() {}

    func register(_ plugin: FeaturePlugin, category: PluginCategory = .general) {
        guard !plugins.contains(where: { $0 === plugin }) else { return }
        pluginCategories[ObjectIdentifier(plugin)] = category
        plugins.append(plugin)
        print("Plugin registrado: \(plugin.name)")
    }

    // MARK: - Carga del manifiesto (Sesión 11)

    /// La biblioteca de libros que pueden usar los plugins (ver `BookLibrary`). La pone la lista
    /// de libros al abrir un detalle. `weak`: el registro no decide cuánto vive la lista.
    weak var library: BookLibrary?

    /// Crea y registra los plugins de un producto a partir de sus tipos (el manifiesto).
    /// Antes comprueba que el producto es válido: cada plugin tiene los que requiere.
    /// Los crea en orden: primero los requeridos, luego los que dependen de ellos.
    func load(_ manifest: [FeaturePlugin.Type], config: AppConfig) throws {
        // 1. Cada plugin requerido tiene que estar en el manifiesto. Se comprueba todo antes de
        //    crear nada: si falta uno, el registro se queda como estaba.
        for pluginType in manifest {
            for required in pluginType.requires where !manifest.contains(where: { $0 == required }) {
                throw PluginError.missingRequirement(plugin: "\(pluginType)", requires: "\(required)")
            }
        }

        // 2. En cada vuelta se crea el primer plugin pendiente que ya tiene creados todos los que
        //    requiere. Si ninguno requiere a otro, se crean en el orden del manifiesto.
        let context = PluginContext(config: config, registry: self)
        var pending = manifest
        while !pending.isEmpty {
            guard let index = pending.firstIndex(where: { $0.requires.allSatisfy(isLoaded) }) else {
                // Quedan plugins, pero todos esperan a otro: se requieren en círculo.
                throw PluginError.circularRequirement(plugins: pending.map { "\($0)" })
            }
            let pluginType = pending.remove(at: index)
            // Un tipo repetido en el manifiesto se crea una sola vez.
            if !isLoaded(pluginType) {
                register(pluginType.init(context: context), category: pluginType.category)
            }
        }
    }

    /// Si ya hay un plugin de ese tipo.
    private func isLoaded(_ pluginType: FeaturePlugin.Type) -> Bool {
        plugins.contains { type(of: $0) == pluginType }
    }

    /// El plugin registrado de un tipo, si lo hay. Así un plugin llega a otro del que depende,
    /// y la app a los ViewModels de las pantallas, sin crearlos ellos.
    func plugin<P: FeaturePlugin>(_ type: P.Type) -> P? {
        plugins.lazy.compactMap { $0 as? P }.first
    }

    private var dataPlugins: [DataPlugin] {
        plugins.compactMap { $0 as? DataPlugin }
    }

    func notifyBookWillBeDeleted(_ book: Book) {
        for plugin in dataPlugins {
            plugin.willDeleteBook(book)
        }
    }

    func notifyBookDidDelete(id: UUID) {
        for plugin in dataPlugins {
            plugin.didDeleteBook(id: id)
        }
    }

    // MARK: - Vistas de los plugins (Sesión 8)

    /// Los plugins que aportan vistas.
    private var viewPlugins: [any ViewPlugin] {
        plugins.compactMap { $0 as? any ViewPlugin }
    }

    /// Lo que añaden a la fila de un libro los plugins activos, en orden de registro.
    func bookRowViews(for book: Book) -> [PluginView] {
        viewPlugins.filter(\.isEnabled).compactMap { rowView(of: $0, for: book) }
    }

    /// Lo que añaden al detalle de un libro los plugins activos, en orden de registro.
    func bookDetailViews(for book: Book) -> [PluginView] {
        viewPlugins.filter(\.isEnabled).compactMap { detailView(of: $0, for: book) }
    }

    /// Los ajustes de todos los plugins, también de los apagados: así se pueden volver a encender.
    func settingsViews() -> [PluginView] {
        viewPlugins.map { plugin in
            PluginView(id: plugin.name, view: AnyView(plugin.settingsView()))
        }
    }

    /// Los ajustes de todos los plugins con su estado actual (activo o apagado).
    func settingsItems() -> [PluginSettingItem] {
        viewPlugins.map { plugin in
            PluginSettingItem(
                id: plugin.name,
                isEnabled: plugin.isEnabled,
                view: AnyView(plugin.settingsView())
            )
        }
    }

    /// Los ajustes agrupados por apartado en el orden de `PluginCategory`, conservando el orden de registro.
    func settingsSections() -> [PluginSettingsSection] {
        PluginCategory.allCases.compactMap { category in
            let items = viewPlugins.compactMap { plugin -> PluginSettingItem? in
                let assigned = pluginCategories[ObjectIdentifier(plugin)] ?? .general
                guard assigned == category else { return nil }
                return PluginSettingItem(
                    id: plugin.name,
                    isEnabled: plugin.isEnabled,
                    view: AnyView(plugin.settingsView())
                )
            }
            guard !items.isEmpty else { return nil }
            return PluginSettingsSection(category: category, items: items)
        }
    }

    // Funciones genéricas: dentro conocemos el tipo concreto P y podemos saltar
    // los plugins que no aportan nada en ese punto (su vista es EmptyView).
    private func rowView<P: ViewPlugin>(of plugin: P, for book: Book) -> PluginView? {
        guard P.RowContent.self != EmptyView.self else { return nil }
        return PluginView(id: plugin.name, view: AnyView(plugin.bookRowView(for: book)))
    }

    private func detailView<P: ViewPlugin>(of plugin: P, for book: Book) -> PluginView? {
        guard P.DetailContent.self != EmptyView.self else { return nil }
        return PluginView(id: plugin.name, view: AnyView(plugin.bookDetailView(for: book)))
    }

    // MARK: - Plugins de la lista (Sesión 8)

    /// Los plugins que actúan sobre la lista de libros.
    private var listPlugins: [any BookListPlugin] {
        plugins.compactMap { $0 as? any BookListPlugin }
    }

    /// Lo que ponen encima de la lista los plugins activos, en orden de registro.
    func bookListHeaderViews(books: [Book]) -> [PluginView] {
        listPlugins.filter(\.isEnabled).compactMap { headerView(of: $0, books: books) }
    }

    /// Pasa los libros por el filtro de cada plugin activo, en orden de registro
    /// (cadena de filtros: la salida de uno es la entrada del siguiente).
    func filterBooks(_ books: [Book]) -> [Book] {
        listPlugins.filter(\.isEnabled).reduce(books) { current, plugin in
            plugin.filterBooks(current)
        }
    }

    private func headerView<P: BookListPlugin>(of plugin: P, books: [Book]) -> PluginView? {
        guard P.ListHeaderContent.self != EmptyView.self else { return nil }
        return PluginView(id: plugin.name, view: AnyView(plugin.bookListHeaderView(books: books)))
    }
}

/// Una vista aportada por un plugin, lista para un `ForEach`.
struct PluginView: Identifiable {
    /// El nombre del plugin: no hay dos iguales.
    let id: String
    /// Vistas de tipos distintos guardadas con un tipo común (borrado de tipo).
    let view: AnyView
}

/// Ajuste de un plugin junto con su estado actual (activo/inactivo), para mostrar indicadores en Ajustes.
struct PluginSettingItem: Identifiable {
    let id: String
    let isEnabled: Bool
    let view: AnyView
}

/// Apartados de agrupación en la pantalla de Ajustes (sin acoplar el núcleo a plugins concretos).
enum PluginCategory: String, CaseIterable, Identifiable {
    case library
    case bookDetails
    case habitsAndMetrics
    case planning
    case general

    var id: String { rawValue }

    var title: String {
        switch self {
        case .library: return "Biblioteca y filtros"
        case .bookDetails: return "Ficha del libro"
        case .habitsAndMetrics: return "Hábito y métricas"
        case .planning: return "Planificación"
        case .general: return "Otras características"
        }
    }

    var accentColor: Color {
        switch self {
        case .library: return .readItOrange
        case .bookDetails: return .readingBlue
        case .habitsAndMetrics: return .finishedGreen
        case .planning: return .readItGold
        case .general: return .bookAccent
        }
    }
}

/// Bloque de ajustes correspondiente a una categoría con sus plugins.
struct PluginSettingsSection: Identifiable {
    let category: PluginCategory
    let items: [PluginSettingItem]
    var id: String { category.id }
}