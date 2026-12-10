import Foundation

/// Guarda los libros en un fichero JSON en la carpeta de datos de la app (AppDataDirectory).
final class JSONStorageProvider: StorageProvider {
    private let fileURL: URL

    /// Sin carpeta, usa `AppDataDirectory`. Las pruebas pasan una carpeta temporal para no tocar datos reales.
    init(filename: String = "books.json", directory: URL? = nil) {
        if let directory {
            fileURL = directory.appendingPathComponent(filename)
        } else {
            fileURL = AppDataDirectory.fileURL(filename)
        }
    }

    func loadBooks() async throws -> [Book] {
        let data = try Data(contentsOf: fileURL)
        return try JSONDecoder().decode([Book].self, from: data)
    }

    func saveBooks(books: [Book]) async throws {
        let data = try JSONEncoder().encode(books)
        try FileManager.default.createDirectory(
            at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        try data.write(to: fileURL)
    }
}
