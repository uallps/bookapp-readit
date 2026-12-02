#if AlertasContenido
import Foundation

struct BookContentAlert: Codable {
    let bookId: UUID
    var hasSensitiveContent: Bool
}

protocol AlertStorageProvider {
    func loadAlerts() async throws -> [BookContentAlert]
    func saveAlerts(_ alerts: [BookContentAlert]) async throws
}

final class JSONAlertStorageProvider: AlertStorageProvider {
    private let fileURL: URL

    init(filename: String = "book-alerts.json") {
        fileURL = AppDataDirectory.fileURL(filename)
    }

    func loadAlerts() async throws -> [BookContentAlert] {
        // Primera vez: aún no hay fichero, así que no hay datos (sin error).
        guard FileManager.default.fileExists(atPath: fileURL.path) else { return [] }
        let data = try Data(contentsOf: fileURL)
        return try JSONDecoder().decode([BookContentAlert].self, from: data)
    }

    func saveAlerts(_ alerts: [BookContentAlert]) async throws {
        let data = try JSONEncoder().encode(alerts)
        try FileManager.default.createDirectory(
            at: fileURL.deletingLastPathComponent(),
            withIntermediateDirectories: true
        )
        try data.write(to: fileURL)
    }
}
#endif
