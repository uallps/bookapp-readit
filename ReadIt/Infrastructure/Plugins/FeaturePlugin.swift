import Foundation

/// Protocolo base para cualquier plugin de ReadIt: una característica que se añade a la app
/// sin que el núcleo sepa cuál es.
protocol FeaturePlugin: AnyObject {
    /// Los plugins que este necesita para funcionar: la restricción «requiere» del modelo de
    /// características, escrita en el código (Sesión 11). Es `static`: se le pregunta al tipo,
    /// antes de crear ningún plugin. Por defecto, ninguno.
    static var requires: [FeaturePlugin.Type] { get }

    /// El apartado de Ajustes en el que sale el plugin. Por defecto, «Otras características».
    static var category: PluginCategory { get }

    /// Al plugin lo crea el registro a partir de su tipo, no la app: le pasa el contexto con lo
    /// que necesita (la configuración y los plugins de los que depende).
    init(context: PluginContext)

    /// Nombre del plugin, para los mensajes y para Ajustes.
    var name: String { get }
}

extension FeaturePlugin {
    /// Un plugin que no dice nada no requiere ningún otro.
    static var requires: [FeaturePlugin.Type] { [] }

    /// Un plugin que no dice nada sale en «Otras características».
    static var category: PluginCategory { .general }
}
