#if FechaObjetivo
import Foundation

struct BookDueDate: Codable {
    let bookId: UUID
    var date: Date
}

protocol DueDateStorageProvider {
    func loadDueDates() async throws -> [BookDueDate]
    func saveDueDates(_ dueDates: [BookDueDate]) async throws
}

final class JSONDueDateStorageProvider: DueDateStorageProvider {
    private let fileURL: URL

    init(filename: String = "book-due-dates.json") {
        fileURL = AppDataDirectory.fileURL(filename)
    }

    func loadDueDates() async throws -> [BookDueDate] {
        // Primera vez: aún no hay fichero, así que no hay datos (sin error).
        guard FileManager.default.fileExists(atPath: fileURL.path) else { return [] }
        let data = try Data(contentsOf: fileURL)
        return try JSONDecoder().decode([BookDueDate].self, from: data)
    }

    func saveDueDates(_ dueDates: [BookDueDate]) async throws {
        let encoder = JSONEncoder()
        encoder.outputFormatting = .prettyPrinted
        let data = try encoder.encode(dueDates)
        try FileManager.default.createDirectory(
            at: fileURL.deletingLastPathComponent(),
            withIntermediateDirectories: true
        )
        try data.write(to: fileURL)
    }
}
#endif