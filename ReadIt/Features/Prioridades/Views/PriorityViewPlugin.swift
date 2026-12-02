#if Prioridades
import SwiftUI

/// Plugin que integra la gestión de prioridades en la interfaz de ReadIt.
public struct PriorityViewPlugin: AppPlugin {
    public let id = "PriorityViewPlugin"

    public init() {}

    public func register(in registry: PluginRegistry) {
        // Registro de los puntos de extensión del plugin si la arquitectura
        // requiere añadir elementos dinámicos a través del PluginRegistry.
    }
}
#endif