
#if BusquedaISBN
import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

final class OpenLibraryISBNService: ISBNLookupService {

    func lookUp(isbn: String) async throws -> ISBNBookInfo {
        guard let cleanISBN = ISBN.normalize(isbn) else {
            throw ISBNLookupError.invalidISBN
        }

        guard let url = URL(string: "https://openlibrary.org/isbn/\(cleanISBN).json") else {
            throw ISBNLookupError.invalidISBN
        }

        let data: Data
        let response: URLResponse

        do {
            (data, response) = try await URLSession.shared.data(from: url)
        } catch {
            throw ISBNLookupError.network
        }

        guard let httpResponse = response as? HTTPURLResponse else {
            throw ISBNLookupError.invalidResponse
        }

        if httpResponse.statusCode == 404 {
            throw ISBNLookupError.notFound
        }

        guard httpResponse.statusCode == 200 else {
            throw ISBNLookupError.badStatus(httpResponse.statusCode)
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
            let name = try? await getAuthorName(author.key)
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

    private func getAuthorName(_ key: String) async throws -> String? {
        let authorKey = key.hasPrefix("/") ? key : "/authors/\(key)"

        guard let url = URL(string: "https://openlibrary.org\(authorKey).json") else {
            return nil
        }

        do {
            let (data, response) = try await URLSession.shared.data(from: url)

            guard let httpResponse = response as? HTTPURLResponse,
                  httpResponse.statusCode == 200 else {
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
