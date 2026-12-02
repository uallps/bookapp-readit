import Foundation

/// Carpeta única donde ReadIt guarda todos sus ficheros de datos:
/// `Application Support/ReadIt/`.
/// - Linux:   ~/.local/share/ReadIt/
/// - macOS:   ~/Library/Application Support/ReadIt/
/// - Windows: la carpeta AppData del usuario + \ReadIt\
///
/// El núcleo (books.json) y cada plugin (book-<feature>.json) piden aquí su fichero,
/// así nadie construye rutas a mano y todos acaban en el mismo sitio.
enum AppDataDirectory {
    static let folderName = "ReadIt"

    /// La carpeta de datos de la app. Se crea si no existe.
    static var url: URL {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory
        let dir = base.appendingPathComponent(folderName, isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir
    }

    /// La ruta de un fichero de datos (por ejemplo, "book-progress.json").
    /// Si el fichero solo existe en la ubicación antigua (Documentos), lo mueve aquí
    /// la primera vez, para no perder los datos de versiones anteriores.
    static func fileURL(_ fileName: String) -> URL {
        let newURL = url.appendingPathComponent(fileName)
        migrateFromDocumentsIfNeeded(fileName, to: newURL)
        return newURL
    }

    private static func migrateFromDocumentsIfNeeded(_ fileName: String, to newURL: URL) {
        let fileManager = FileManager.default
        guard !fileManager.fileExists(atPath: newURL.path),
              let documents = fileManager.urls(for: .documentDirectory, in: .userDomainMask).first
        else { return }

        let oldURL = documents.appendingPathComponent(fileName)
        guard fileManager.fileExists(atPath: oldURL.path) else { return }

        do {
            try fileManager.moveItem(at: oldURL, to: newURL)
            print("Datos movidos: \(oldURL.path) -> \(newURL.path)")
        } catch {
            // Si no se puede mover (permisos, otro disco...), al menos se copia.
            try? fileManager.copyItem(at: oldURL, to: newURL)
            print("Datos copiados (no se pudo mover \(oldURL.path)): \(error)")
        }
    }
}
