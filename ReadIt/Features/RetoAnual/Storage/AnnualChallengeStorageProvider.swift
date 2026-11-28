#if RetoAnual
import Foundation

struct AnnualChallenge: Codable, Equatable {
    var year: Int
    var targetBooks: Int

    static var defaultChallenge: AnnualChallenge {
        let currentYear = Calendar.current.component(.year, from: Date())
        return AnnualChallenge(year: currentYear, targetBooks: 12)
    }
}

protocol AnnualChallengeStorageProvider {
    func loadChallenge() async throws -> AnnualChallenge
    func saveChallenge(_ challenge: AnnualChallenge) async throws
}

final class JSONAnnualChallengeStorageProvider: AnnualChallengeStorageProvider {
    private let fileURL: URL

    init(fileName: String = "annual-challenge.json") {
        let baseDir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory
        let appDir = baseDir.appendingPathComponent("ReadIt", isDirectory: true)
        try? FileManager.default.createDirectory(at: appDir, withIntermediateDirectories: true)
        self.fileURL = appDir.appendingPathComponent(fileName)
    }

    func loadChallenge() async throws -> AnnualChallenge {
        guard FileManager.default.fileExists(atPath: fileURL.path) else {
            return .defaultChallenge
        }
        let data = try Data(contentsOf: fileURL)
        return try JSONDecoder().decode(AnnualChallenge.self, from: data)
    }

    func saveChallenge(_ challenge: AnnualChallenge) async throws {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        let data = try encoder.encode(challenge)
        try data.write(to: fileURL, options: .atomic)
    }
}
#endif
