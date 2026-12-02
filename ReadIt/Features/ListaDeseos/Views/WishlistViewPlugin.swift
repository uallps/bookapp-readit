#if ListaDeseos
import SwiftUI

/// Plugin que integra la gestión de la lista de deseos en la interfaz de ReadIt.
public struct WishlistViewPlugin: AppPlugin {
    public let id = "WishlistViewPlugin"

    public init() {}

    public func register(in registry: PluginRegistry) {
        // Puntos de extensión si la arquitectura requiere registrar vistas en el PluginRegistry
    }
}
#endif