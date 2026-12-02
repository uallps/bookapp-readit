#if Valoraciones
import Foundation

struct BookRatingEntry: Codable {
    let bookId: UUID
    var rating: BookRating
}

protocol RatingsStorageProvider {
    func loadRatings() async throws -> [BookRatingEntry]
    func saveRatings(_ ratings: [BookRatingEntry]) async throws
}

final class JSONRatingsStorageProvider: RatingsStorageProvider {
    private let fileURL: URL

    init(filename: String = "book-ratings.json") {
        fileURL = AppDataDirectory.fileURL(filename)
    }

    func loadRatings() async throws -> [BookRatingEntry] {
        // Primera vez: aún no hay fichero, así que no hay datos (sin error).
        guard FileManager.default.fileExists(atPath: fileURL.path) else { return [] }
        let data = try Data(contentsOf: fileURL)
        return try JSONDecoder().decode([BookRatingEntry].self, from: data)
    }

    func saveRatings(_ ratings: [BookRatingEntry]) async throws {
        let encoder = JSONEncoder()
        encoder.outputFormatting = .prettyPrinted
        let data = try encoder.encode(ratings)
        try FileManager.default.createDirectory(
            at: fileURL.deletingLastPathComponent(),
            withIntermediateDirectories: true
        )
        try data.write(to: fileURL)
    }
}
#endif