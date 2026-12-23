#if BusquedaISBN
import Foundation

// Característica O11 «Datos por ISBN» (Sesión 11): el contrato que comparten el servicio de red
// (Sergio), el plugin (Carmen) y su vista (Marian). Los nombres no se cambian: así cada uno
// puede trabajar a la vez sin esperar a los demás.

/// Datos de un libro según Open Library, ya con nuestros nombres (no los del JSON del servidor).
struct ISBNBookInfo: Codable, Equatable {
    /// El ISBN normalizado: 10 o 13 caracteres, sin guiones.
    let isbn: String
    let title: String
    /// Los nombres de los autores (pueden ser varios, o ninguno si el servidor no los da).
    let authors: [String]
    let pages: Int?
    /// Como lo da el servidor: «1988», «October 1, 1988»…
    let publishDate: String?
    let publishers: [String]
    let coverURL: URL?
}

/// Por qué no se han podido obtener los datos de un ISBN.
enum ISBNLookupError: Error, Equatable {
    /// El texto no es un ISBN: no tiene 10 ni 13 caracteres válidos.
    case invalidISBN
    /// El servidor responde 404: no conoce ese ISBN.
    case notFound
    /// El servidor responde con otro código que no es 200.
    case badStatus(Int)
    /// La respuesta no se puede convertir (el JSON no es el esperado).
    case invalidResponse
    /// No se ha llegado al servidor: sin conexión, tiempo de espera…
    case network
}

/// La red detrás de un protocolo: la app usa la versión de verdad (Open Library) y las pruebas
/// un doble que responde lo que se le diga, sin salir a internet.
protocol ISBNLookupService {
    func lookUp(isbn: String) async throws -> ISBNBookInfo
}
#endif
