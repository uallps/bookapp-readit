
#if BusquedaISBN
import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

final class OpenLibraryISBNService: ISBNLookupService {

    func lookUp(isbn: String) async throws -> ISBNBookInfo {
        let cleanISBN = isbn
            .replacingOccurrences(of: "-", with: "")
            .replacingOccurrences(of: " ", with: "")

        guard isValidISBN(cleanISBN) else {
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

    private func isValidISBN(_ isbn: String) -> Bool {
        let characters = Array(isbn.uppercased())

        // Validación ISBN-10
        if characters.count == 10 {
            let values = characters.enumerated().map { index, character -> Int? in
                if character == "X" && index == 9 {
                    return 10
                }
                return character.wholeNumberValue
            }

            guard values.allSatisfy({ $0 != nil }) else {
                return false
            }

            let sum = values.enumerated().reduce(0) {
                $0 + $1.element! * (10 - $1.offset)
            }

            return sum % 11 == 0
        }

        // Validación ISBN-13
        if characters.count == 13 {
            let optionalDigits = characters.map { $0.wholeNumberValue }

            guard optionalDigits.allSatisfy({ $0 != nil }) else {
                return false
            }

            let digits = optionalDigits.compactMap { $0 }

            let sum = digits.enumerated().reduce(0) {
                $0 + $1.element * ($1.offset.isMultiple(of: 2) ? 1 : 3)
            }

            return sum % 10 == 0
        }

        return false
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
