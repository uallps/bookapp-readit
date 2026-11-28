#if RegistroActividad
import Foundation

protocol ActivityLogStorageProvider {
    func loadEntries() async throws -> [ActivityEntry]
    func saveEntries(_ entries: [ActivityEntry]) async throws
}

final class JSONActivityLogStorageProvider: ActivityLogStorageProvider {
    private let fileURL: URL

    init(fileName: String = "book-activity.json") {
        let baseDir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory
        let appDir = baseDir.appendingPathComponent("ReadIt", isDirectory: true)
        try? FileManager.default.createDirectory(at: appDir, withIntermediateDirectories: true)
        self.fileURL = appDir.appendingPathComponent(fileName)
    }

    func loadEntries() async throws -> [ActivityEntry] {
        guard FileManager.default.fileExists(atPath: fileURL.path) else { return [] }
        let data = try Data(contentsOf: fileURL)
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return try decoder.decode([ActivityEntry].self, from: data)
    }

    func saveEntries(_ entries: [ActivityEntry]) async throws {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        let data = try encoder.encode(entries)
        try data.write(to: fileURL, options: .atomic)
    }
}
#endif
