
#if BusquedaISBN
import Foundation

struct BookISBNInfo: Codable, Equatable {
    let bookId: UUID
    var info: ISBNBookInfo
}

protocol ISBNStorageProvider {
    func loadInfo() async throws -> [BookISBNInfo]
    func saveInfo(_ items: [BookISBNInfo]) async throws
}

final class JSONISBNStorageProvider: ISBNStorageProvider {
    private let fileURL: URL

    init(fileName: String = "isbn-info.json") {
        self.fileURL = AppDataDirectory.fileURL(fileName)
    }

    func loadInfo() async throws -> [BookISBNInfo] {
        guard FileManager.default.fileExists(atPath: fileURL.path) else {
            return []
        }

        let data = try Data(contentsOf: fileURL)
        return try JSONDecoder().decode([BookISBNInfo].self, from: data)
    }

    func saveInfo(_ items: [BookISBNInfo]) async throws {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]

        let data = try encoder.encode(items)
        try data.write(to: fileURL, options: .atomic)
    }
}
#endif
