import Foundation

/// O5 Persistencia (obligatoria) con dos alternativas excluyentes (XOR): JSON o SwiftData.
/// JSON existe en todos los sistemas y es la opción por defecto; SwiftData solo en Apple.
/// El XOR lo garantiza este enum: AppConfig guarda un único valor y se elige en Ajustes.
enum StorageType: String, CaseIterable, Identifiable {
    case json = "JSON"
#if canImport(SwiftData)
    case swiftData = "SwiftData"
#endif

    var id: String { rawValue }

    func makeProvider() -> StorageProvider {
        switch self {
        case .json:
            return StorageFactory.makeDefault()
#if canImport(SwiftData)
        case .swiftData:
            return SwiftDataBookStorageProvider.shared
#endif
        }
    }
}