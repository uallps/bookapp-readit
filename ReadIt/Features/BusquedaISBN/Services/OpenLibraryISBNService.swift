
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

        let book: OpenLibraryBook

        do {
            book = try JSONDecoder().decode(OpenLibraryBook.self, from: data)
        } catch {
            throw ISBNLookupError.invalidResponse
        }

        guard let title = book.title, !title.isEmpty else {
            throw ISBNLookupError.invalidResponse
        }

        var authors: [String] = []

        for author in book.authors ?? [] {
            let name = await getAuthorName(author.key)
            if let name {
                authors.append(name)
            }
        }

        let coverURL = book.covers?.first.flatMap {
            URL(string: "https://covers.openlibrary.org/b/id/\($0)-L.jpg")
        }

        return ISBNBookInfo(
            isbn: cleanISBN,
            title: title,
            authors: authors,
            pages: book.numberOfPages,
            publishDate: book.publishDate,
            publishers: book.publishers ?? [],
            coverURL: coverURL
        )
    }

    private func getAuthorName(_ key: String) async -> String? {
        let authorKey = key.hasPrefix("/") ? key : "/authors/\(key)"

        guard let url = URL(string: "https://openlibrary.org\(authorKey).json") else {
            return nil
        }

        do {
            let (data, statusCode) = try await client.get(url)

            guard statusCode == 200 else {
                return nil
            }

            let author = try JSONDecoder().decode(OpenLibraryAuthor.self, from: data)
            return author.name
        } catch {
            return nil
        }
    }
}

private struct OpenLibraryBook: Decodable {
    let title: String?
    let authors: [OpenLibraryAuthorReference]?
    let numberOfPages: Int?
    let publishDate: String?
    let publishers: [String]?
    let covers: [Int]?

    enum CodingKeys: String, CodingKey {
        case title
        case authors
        case numberOfPages = "number_of_pages"
        case publishDate = "publish_date"
        case publishers
        case covers
    }
}

private struct OpenLibraryAuthorReference: Decodable {
    let key: String
}

private struct OpenLibraryAuthor: Decodable {
    let name: String?
}
#endif
