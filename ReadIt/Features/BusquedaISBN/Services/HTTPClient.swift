#if BusquedaISBN
import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

/// Cliente HTTP detrás de un protocolo para poder probar el servicio de red
/// con un doble, sin salir a internet.
protocol HTTPClient {
    func get(_ url: URL) async throws -> (data: Data, statusCode: Int)
}

/// Implementación real sobre `URLSession`.
struct URLSessionHTTPClient: HTTPClient {
    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    func get(_ url: URL) async throws -> (data: Data, statusCode: Int) {
        let (data, response) = try await session.data(from: url)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw URLError(.badServerResponse)
        }

        return (data: data, statusCode: httpResponse.statusCode)
    }
}
#endif
