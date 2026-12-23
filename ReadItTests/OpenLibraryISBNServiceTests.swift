#if BusquedaISBN
import Foundation
import Testing
@testable import ReadIt

// MARK: - Doble de red

private struct FakeNetworkError: Error {}

final class FakeHTTPClient: HTTPClient {
    enum StubResponse {
        case response(Data, Int)
        case failure(Error)
    }

    var responsesByURL: [String: StubResponse]
    var defaultResponse: StubResponse
    private(set) var requestedURLs: [URL] = []

    init(
        responsesByURL: [String: StubResponse] = [:],
        defaultResponse: StubResponse = .failure(FakeNetworkError())
    ) {
        self.responsesByURL = responsesByURL
        self.defaultResponse = defaultResponse
    }

    func get(_ url: URL) async throws -> (data: Data, statusCode: Int) {
        requestedURLs.append(url)
        let stub = responsesByURL[url.absoluteString] ?? defaultResponse

        switch stub {
        case .response(let data, let statusCode):
            return (data: data, statusCode: statusCode)
        case .failure(let error):
            throw error
        }
    }
}

private func jsonData(_ text: String) -> Data {
    Data(text.utf8)
}

// MARK: - Pruebas del servicio de Open Library

@Suite("Característica O11: servicio de Open Library")
@MainActor
struct OpenLibraryISBNServiceTests {

    @Test("normalize acepta ISBN-13 con guiones y espacios")
    func normalizeAcceptsISBN13WithHyphensAndSpaces() {
        #expect(ISBN.normalize("978-0-14-032872-1") == "9780140328721")
        #expect(ISBN.normalize(" 978 0 14 032872 1\n") == "9780140328721")
        #expect(ISBN.normalize("9780140328721") == "9780140328721")
    }

    @Test("normalize acepta ISBN-10 válido con dígito de control y X")
    func normalizeAcceptsISBN10WithCheckDigitAndX() {
        #expect(ISBN.normalize("0-8044-2957-X") == "080442957X")
        #expect(ISBN.normalize("0-8044-2957-x") == "080442957X")
        #expect(ISBN.normalize("0140328726") == "0140328726")
    }

    @Test("normalize rechaza formatos y dígitos de control inválidos")
    func normalizeRejectsInvalidFormatsAndChecksums() {
        #expect(ISBN.normalize("123") == nil)
        #expect(ISBN.normalize("") == nil)
        #expect(ISBN.normalize("   ") == nil)
        #expect(ISBN.normalize("978-0-14-032872-0") == nil)
        #expect(ISBN.normalize("014032872X") == nil)
        #expect(ISBN.normalize("X140328726") == nil)
        #expect(ISBN.normalize("978014032872X") == nil)
        #expect(ISBN.normalize("97801403287219") == nil)
    }

    @Test("Una respuesta 200 válida decodifica libro, autor y portada")
    func lookUpDecodesValidResponseWithAuthorAndCover() async throws {
        let editionURL = "https://openlibrary.org/isbn/9780140328721.json"
        let authorURL = "https://openlibrary.org/authors/OL34184A.json"

        let editionJSON = """
        {
          "title": "Fantastic Mr. Fox",
          "number_of_pages": 96,
          "publish_date": "1988",
          "publishers": ["Puffin Books"],
          "authors": [{"key": "/authors/OL34184A"}],
          "covers": [8231990]
        }
        """

        let authorJSON = """
        {
          "name": "Roald Dahl"
        }
        """

        let client = FakeHTTPClient(responsesByURL: [
            editionURL: .response(jsonData(editionJSON), 200),
            authorURL: .response(jsonData(authorJSON), 200),
        ])

        let service = OpenLibraryISBNService(client: client)
        let info = try await service.lookUp(isbn: "978-0-14-032872-1")

        #expect(info == ISBNBookInfo(
            isbn: "9780140328721",
            title: "Fantastic Mr. Fox",
            authors: ["Roald Dahl"],
            pages: 96,
            publishDate: "1988",
            publishers: ["Puffin Books"],
            coverURL: URL(string: "https://covers.openlibrary.org/b/id/8231990-M.jpg")
        ))
        #expect(client.requestedURLs.map(\.absoluteString) == [editionURL, authorURL])
    }

    @Test("Las portadas con identificadores no positivos se ignoran")
    func lookUpIgnoresNonPositiveCoverIDs() async throws {
        let editionURL = "https://openlibrary.org/isbn/9780140328721.json"

        let withPositiveCover = """
        {
          "title": "Fantastic Mr. Fox",
          "covers": [-1, 0, 8231990, 9999999]
        }
        """
        let clientWithPositive = FakeHTTPClient(responsesByURL: [
            editionURL: .response(jsonData(withPositiveCover), 200),
        ])
        let infoWithPositive = try await OpenLibraryISBNService(client: clientWithPositive)
            .lookUp(isbn: "9780140328721")

        #expect(infoWithPositive.coverURL == URL(string: "https://covers.openlibrary.org/b/id/8231990-M.jpg"))

        let onlyNonPositiveCovers = """
        {
          "title": "Fantastic Mr. Fox",
          "covers": [-1, 0]
        }
        """
        let clientWithoutPositive = FakeHTTPClient(responsesByURL: [
            editionURL: .response(jsonData(onlyNonPositiveCovers), 200),
        ])
        let infoWithoutPositive = try await OpenLibraryISBNService(client: clientWithoutPositive)
            .lookUp(isbn: "9780140328721")

        #expect(infoWithoutPositive.coverURL == nil)
    }

    @Test("Un ISBN inválido lanza invalidISBN sin llamar a la red")
    func lookUpInvalidISBNThrowsWithoutNetworkCall() async {
        let client = FakeHTTPClient()
        let service = OpenLibraryISBNService(client: client)

        await #expect(throws: ISBNLookupError.invalidISBN) {
            try await service.lookUp(isbn: "123")
        }
        #expect(client.requestedURLs.isEmpty)
    }

    @Test("Un código 404 lanza notFound")
    func lookUp404ThrowsNotFound() async {
        let client = FakeHTTPClient(defaultResponse: .response(Data(), 404))
        let service = OpenLibraryISBNService(client: client)

        await #expect(throws: ISBNLookupError.notFound) {
            try await service.lookUp(isbn: "9780140328721")
        }
    }

    @Test("Un código 500 lanza badStatus(500)")
    func lookUp500ThrowsBadStatus() async {
        let client = FakeHTTPClient(defaultResponse: .response(Data(), 500))
        let service = OpenLibraryISBNService(client: client)

        await #expect(throws: ISBNLookupError.badStatus(500)) {
            try await service.lookUp(isbn: "9780140328721")
        }
    }

    @Test("Un error del cliente HTTP lanza network")
    func lookUpClientErrorThrowsNetwork() async {
        let client = FakeHTTPClient(defaultResponse: .failure(FakeNetworkError()))
        let service = OpenLibraryISBNService(client: client)

        await #expect(throws: ISBNLookupError.network) {
            try await service.lookUp(isbn: "9780140328721")
        }
    }

    @Test("Un JSON inválido o un título vacío lanzan invalidResponse")
    func lookUpInvalidJSONOrEmptyTitleThrowsInvalidResponse() async {
        let invalidJSONClient = FakeHTTPClient(defaultResponse: .response(jsonData("{ invalid"), 200))
        let invalidJSONService = OpenLibraryISBNService(client: invalidJSONClient)

        await #expect(throws: ISBNLookupError.invalidResponse) {
            try await invalidJSONService.lookUp(isbn: "9780140328721")
        }

        let emptyTitleClient = FakeHTTPClient(
            defaultResponse: .response(jsonData(#"{"title": "   "}"#), 200)
        )
        let emptyTitleService = OpenLibraryISBNService(client: emptyTitleClient)

        await #expect(throws: ISBNLookupError.invalidResponse) {
            try await emptyTitleService.lookUp(isbn: "9780140328721")
        }
    }

    @Test("Si falla la petición de un autor, el libro se devuelve igualmente")
    func lookUpSucceedsWhenAuthorRequestFails() async throws {
        let editionURL = "https://openlibrary.org/isbn/9780140328721.json"
        let failingAuthorURL = "https://openlibrary.org/authors/OL1A.json"
        let validAuthorURL = "https://openlibrary.org/authors/OL34184A.json"

        // Caso 1: único autor falla por error de red.
        let singleAuthorJSON = """
        {
          "title": "Fantastic Mr. Fox",
          "authors": [{"key": "/authors/OL1A"}]
        }
        """
        let singleFailClient = FakeHTTPClient(responsesByURL: [
            editionURL: .response(jsonData(singleAuthorJSON), 200),
            failingAuthorURL: .failure(FakeNetworkError()),
        ])
        let singleFailInfo = try await OpenLibraryISBNService(client: singleFailClient)
            .lookUp(isbn: "9780140328721")

        #expect(singleFailInfo.title == "Fantastic Mr. Fox")
        #expect(singleFailInfo.authors.isEmpty)

        // Caso 2: dos autores; el primero devuelve 500 y el segundo responde correctamente.
        let twoAuthorsJSON = """
        {
          "title": "Fantastic Mr. Fox",
          "authors": [{"key": "/authors/OL1A"}, {"key": "/authors/OL34184A"}]
        }
        """
        let partialFailClient = FakeHTTPClient(responsesByURL: [
            editionURL: .response(jsonData(twoAuthorsJSON), 200),
            failingAuthorURL: .response(Data(), 500),
            validAuthorURL: .response(jsonData(#"{"name": "Roald Dahl"}"#), 200),
        ])
        let partialFailInfo = try await OpenLibraryISBNService(client: partialFailClient)
            .lookUp(isbn: "9780140328721")

        #expect(partialFailInfo.title == "Fantastic Mr. Fox")
        #expect(partialFailInfo.authors == ["Roald Dahl"])
    }
}
#endif
