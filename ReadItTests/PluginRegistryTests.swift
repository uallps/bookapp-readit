import Foundation
import Testing
@testable import ReadIt

// Plugins de mentira para probar el registro (Sesión 11): al registro, de un plugin,
// solo le importa qué requiere y cómo se crea.

/// No requiere a nadie.
final class FakeBasePlugin: FeaturePlugin {
    let name = "Base"
    init(context: PluginContext) {}
}

/// Tampoco requiere a nadie.
final class FakeOtherPlugin: FeaturePlugin {
    let name = "Otro"
    init(context: PluginContext) {}
}

/// Requiere `FakeBasePlugin` y, al crearse, lo busca en el contexto.
final class FakeExtraPlugin: FeaturePlugin {
    static var requires: [FeaturePlugin.Type] { [FakeBasePlugin.self] }
    static var category: PluginCategory { .planning }
    let name = "Extra"
    /// El plugin requerido que encontró al crearse (nil, si aún no existía).
    let foundBase: FakeBasePlugin?

    init(context: PluginContext) {
        foundBase = context.plugin(FakeBasePlugin.self)
    }
}

/// Dos plugins que se requieren el uno al otro.
final class FakeChickenPlugin: FeaturePlugin {
    static var requires: [FeaturePlugin.Type] { [FakeEggPlugin.self] }
    let name = "Gallina"
    init(context: PluginContext) {}
}

final class FakeEggPlugin: FeaturePlugin {
    static var requires: [FeaturePlugin.Type] { [FakeChickenPlugin.self] }
    let name = "Huevo"
    init(context: PluginContext) {}
}

/// Pruebas del registro: cómo convierte un manifiesto (una lista de tipos) en los plugins
/// de un producto y cómo rechaza los productos que no son válidos.
@Suite("Registro: manifiesto de plugins (Sesión 11)")
struct PluginRegistryTests {
    @Test("Un manifiesto vacío no crea ningún plugin")
    func emptyManifest() throws {
        let (config, defaults, suite) = makeTestConfig()
        defer { defaults.removePersistentDomain(forName: suite) }
        let registry = PluginRegistry()

        try registry.load([], config: config)

        #expect(registry.plugins.isEmpty)
    }

    @Test("Los requeridos se crean antes, aunque el manifiesto los nombre después")
    func requiredPluginsAreCreatedFirst() throws {
        let (config, defaults, suite) = makeTestConfig()
        defer { defaults.removePersistentDomain(forName: suite) }
        let registry = PluginRegistry()

        try registry.load([FakeExtraPlugin.self, FakeBasePlugin.self], config: config)

        #expect(registry.plugins.map(\.name) == ["Base", "Extra"])
        // Extra encontró a Base en su contexto al crearse.
        #expect(registry.plugin(FakeExtraPlugin.self)?.foundBase != nil)
    }

    @Test("Si ningún plugin requiere a otro, se crean en el orden del manifiesto")
    func independentPluginsKeepManifestOrder() throws {
        let (config, defaults, suite) = makeTestConfig()
        defer { defaults.removePersistentDomain(forName: suite) }
        let registry = PluginRegistry()

        try registry.load([FakeOtherPlugin.self, FakeBasePlugin.self], config: config)

        #expect(registry.plugins.map(\.name) == ["Otro", "Base"])
    }

    @Test("Un plugin sin el que requiere hace que el producto no sea válido, y no se crea nada")
    func missingRequirementThrows() {
        let (config, defaults, suite) = makeTestConfig()
        defer { defaults.removePersistentDomain(forName: suite) }
        let registry = PluginRegistry()

        #expect(throws: PluginError.missingRequirement(plugin: "FakeExtraPlugin", requires: "FakeBasePlugin")) {
            try registry.load([FakeExtraPlugin.self], config: config)
        }
        #expect(registry.plugins.isEmpty)
    }

    @Test("Dos plugins que se requieren entre sí no se pueden crear")
    func circularRequirementThrows() {
        let (config, defaults, suite) = makeTestConfig()
        defer { defaults.removePersistentDomain(forName: suite) }
        let registry = PluginRegistry()

        #expect(throws: PluginError.circularRequirement(plugins: ["FakeChickenPlugin", "FakeEggPlugin"])) {
            try registry.load([FakeChickenPlugin.self, FakeEggPlugin.self], config: config)
        }
    }

    @Test("Un tipo repetido en el manifiesto se crea una sola vez")
    func repeatedTypeIsCreatedOnce() throws {
        let (config, defaults, suite) = makeTestConfig()
        defer { defaults.removePersistentDomain(forName: suite) }
        let registry = PluginRegistry()

        try registry.load([FakeBasePlugin.self, FakeBasePlugin.self], config: config)

        #expect(registry.plugins.count == 1)
    }

    @Test("El mensaje del error dice qué plugin falta")
    func errorDescriptionNamesTheMissingPlugin() {
        let error = PluginError.missingRequirement(plugin: "RemindersViewModel", requires: "DueDateViewModel")
        #expect(error.description == "RemindersViewModel requiere DueDateViewModel, que no está en el manifiesto del producto")
    }

    /// Se ejecuta con cada producto (Base, Común y Premium) en el pipeline: si alguien borra del
    /// manifiesto un plugin que otro requiere, falla aquí y no al abrir la app.
    @Test("El manifiesto de este producto es válido y crea un plugin por característica")
    func productManifestLoads() throws {
        let (config, defaults, suite) = makeTestConfig()
        defer { defaults.removePersistentDomain(forName: suite) }
        let registry = PluginRegistry()

        try registry.load(PluginManifest.plugins, config: config)

        #expect(registry.plugins.count == PluginManifest.plugins.count)
    }

    #if Recordatorios && FechaObjetivo
@Suite("Característica O3: restricción requiere")
struct RemindersRequirementTests {
    @Test("Cargar Recordatorios sin Fecha objetivo lanza missingRequirement")
    func remindersWithoutDueDateThrows() {
        let (config, defaults, suite) = makeTestConfig()
        defer { defaults.removePersistentDomain(forName: suite) }
        let registry = PluginRegistry()

        #expect(throws: PluginError.missingRequirement(
            plugin: "RemindersViewModel",
            requires: "DueDateViewModel"
        )) {
            try registry.load([RemindersViewModel.self], config: config)
        }
        #expect(registry.plugins.isEmpty)
    }

    @Test("Cargar Recordatorios antes que Fecha objetivo crea primero Fecha objetivo y lo inyecta")
    func remindersCreatesDueDateFirst() throws {
        let (config, defaults, suite) = makeTestConfig()
        defer { defaults.removePersistentDomain(forName: suite) }
        let registry = PluginRegistry()

        try registry.load([RemindersViewModel.self, DueDateViewModel.self], config: config)

        let dueDates = try #require(registry.plugin(DueDateViewModel.self))
        let reminders = try #require(registry.plugin(RemindersViewModel.self))

        #expect(registry.plugins.count == 2)
        #expect(registry.plugins.first === dueDates)
        #expect(registry.plugins.last === reminders)
        #expect(reminders.dueDateVM === dueDates)
    }
}
#endif
}
