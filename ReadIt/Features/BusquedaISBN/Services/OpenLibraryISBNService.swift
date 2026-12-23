
#if BusquedaISBN
import Foundation

final class OpenLibraryISBNService: ISBNLookupService {
    private let client: any HTTPClient

    init(client: any HTTPClient = URLSessionHTTPClient()) {
        self.client = client
    }

    func lookUp(isbn: String) async throws -> ISBNBookInfo {
        guard let cleanISBN = ISBN.normalize(isbn) else {
            throw ISBNLookupError.invalidISBN
        }

        guard let url = URL(string: "https://openlibrary.org/isbn/\(cleanISBN).json") else {
            throw ISBNLookupError.invalidISBN
        }

        let data: Data
        let statusCode: Int

        do {
            (data, statusCode) = try await client.get(url)
        } catch {
            throw ISBNLookupError.network
        }

        if statusCode == 404 {
            throw ISBNLookupError.notFound
        }

        guard statusCode == 200 else {
            throw ISBNLookupError.badStatus(statusCode)
        }

        let edition: OpenLibraryEdition

        do {
            edition = try JSONDecoder().decode(OpenLibraryEdition.self, from: data)
        } catch {
            throw ISBNLookupError.invalidResponse
        }

        guard let title = edition.title?.trimmingCharacters(in: .whitespacesAndNewlines),
              !title.isEmpty else {
            throw ISBNLookupError.invalidResponse
        }

        var authors: [String] = []

        for author in edition.authorKeys ?? [] {
            if let name = await getAuthorName(author.key) {
                authors.append(name)
            }
        }

        let coverURL = edition.covers?
            .first(where: { $0 > 0 })
            .flatMap { URL(string: "https://covers.openlibrary.org/b/id/\($0)-M.jpg") }

        return ISBNBookInfo(
            isbn: cleanISBN,
            title: title,
            authors: authors,
            pages: edition.pages,
            publishDate: edition.publishDate,
            publishers: edition.publishers ?? [],
            coverURL: coverURL
        )
    }

    private func getAuthorName(_ key: String) async -> String? {
        let trimmedKey = key.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedKey.isEmpty else {
            return nil
        }

        let authorKey = trimmedKey.hasPrefix("/") ? trimmedKey : "/authors/\(trimmedKey)"

        guard let url = URL(string: "https://openlibrary.org\(authorKey).json") else {
            return nil
        }

        do {
            let (data, statusCode) = try await client.get(url)

            guard statusCode == 200 else {
                return nil
            }

            let author = try JSONDecoder().decode(OpenLibraryAuthor.self, from: data)
            guard let name = author.name?.trimmingCharacters(in: .whitespacesAndNewlines),
                  !name.isEmpty else {
                return nil
            }

            return name
        } catch {
            return nil
        }
    }
}

private struct OpenLibraryEdition: Codable {
    let title: String?
    let pages: Int?
    let publishDate: String?
    let publishers: [String]?
    let authorKeys: [OpenLibraryAuthorReference]?
    let covers: [Int]?

    enum CodingKeys: String, CodingKey {
        case title
        case pages = "number_of_pages"
        case publishDate = "publish_date"
        case publishers
        case authorKeys = "authors"
        case covers
    }
}

private struct OpenLibraryAuthorReference: Codable {
    let key: String
}

private struct OpenLibraryAuthor: Codable {
    let name: String?
}
#endif
