import Foundation
import Testing
@testable import ReadIt

@Suite("Almacenamiento: JSONStorageProvider")
struct JSONStorageProviderTests {
    @Test("Los libros guardados en una carpeta temporal se leen idénticos")
    func savedBooksCanBeLoadedBack() async throws {
        let dir = try makeTemporaryDirectory()
        defer { try? FileManager.default.removeItem(at: dir) }

        let books = [
            Book(title: "El Quijote", author: "Miguel de Cervantes", state: .finished),
            Book(title: "Rayuela", author: nil, state: .reading)
        ]

        try await JSONStorageProvider(directory: dir).saveBooks(books: books)
        let loaded = try await JSONStorageProvider(directory: dir).loadBooks()
        #expect(loaded == books)
    }

    @Test("Cargar cuando todavía no existe el fichero lanza un error")
    func loadingMissingFileThrows() async throws {
        let dir = try makeTemporaryDirectory()
        defer { try? FileManager.default.removeItem(at: dir) }

        await #expect(throws: (any Error).self) {
            _ = try await JSONStorageProvider(directory: dir).loadBooks()
        }
    }
}

@Suite("Ajustes: AppConfig")
struct AppConfigTests {
    @Test("Los ajustes se conservan al crear un nuevo AppConfig sobre los mismos UserDefaults")
    func configPersistsValuesInIsolatedDefaults() {
        let (defaults, suiteName) = makeIsolatedDefaults()
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let config = AppConfig(defaults: defaults)
        config.enableProgress = true
        config.showPriorities = false
        config.enableTimer = true

        let reloaded = AppConfig(defaults: defaults)
        #expect(reloaded.enableProgress == true)
        #expect(reloaded.showPriorities == false)
        #expect(reloaded.enableTimer == true)
        #expect(reloaded.storageType == .json)
    }
}
