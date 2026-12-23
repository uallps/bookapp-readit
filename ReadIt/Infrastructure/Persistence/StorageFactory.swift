import Foundation

/// Crea el almacenamiento por defecto de los libros: JSON, disponible en Linux, Windows y Apple.
/// La alternativa SwiftData (solo Apple) se elige en Ajustes a través de StorageType.
enum StorageFactory {
    static func makeDefault() -> StorageProvider {
        if ProcessInfo.processInfo.environment["XCODE_RUNNING_FOR_PREVIEWS"] == "1" {
            return MockStorageProvider()
        }
        return JSONStorageProvider()
    }
}
