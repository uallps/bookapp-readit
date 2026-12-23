import Foundation

/// Lo que el registro entrega a cada plugin al crearlo (Sesión 11): la configuración de la app
/// y la forma de llegar a los plugins de los que depende, sin pasar por el núcleo.
struct PluginContext {
    /// Los ajustes de la app.
    let config: AppConfig
    /// El registro que está creando el plugin.
    let registry: PluginRegistry

    /// Un plugin ya creado, por su tipo. El registro crea antes los plugins requeridos,
    /// así que un plugin siempre encuentra aquí los que ha declarado en `requires`.
    func plugin<P: FeaturePlugin>(_ type: P.Type) -> P? {
        registry.plugin(type)
    }

    /// La biblioteca de libros, para el plugin que necesite cambiar un libro (O11 rellena el
    /// título y el autor). Al crear los plugins todavía no existe (la lista se crea después),
    /// así que el plugin la pide cada vez que la necesita, no al crearse.
    var library: BookLibrary? {
        registry.library
    }
}
