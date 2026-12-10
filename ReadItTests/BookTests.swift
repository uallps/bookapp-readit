import Foundation
import Testing
@testable import ReadIt

@Suite("Modelo: Book y ReadingState")
struct BookTests {
    @Test("Un libro nuevo está pendiente y sin autor por defecto")
    func newBookDefaults() {
        let book = Book(title: "El Hobbit")
        #expect(book.title == "El Hobbit")
        #expect(book.author == nil)
        #expect(book.state == .pending)
    }

    @Test("Dos libros creados por separado tienen identificadores distintos")
    func newBooksHaveDistinctIDs() {
        let first = Book(title: "Dune")
        let second = Book(title: "Dune")
        #expect(first.id != second.id)
    }

    @Test("Un libro completo se codifica y decodifica en JSON sin perder datos")
    func bookWithAuthorSurvivesJSON() throws {
        let original = Book(title: "1984", author: "George Orwell", state: .finished)
        let data = try JSONEncoder().encode(original)
        let decoded = try JSONDecoder().decode(Book.self, from: data)
        #expect(decoded == original)
    }

    @Test("Un libro sin autor también se guarda y lee igual en JSON")
    func bookWithoutAuthorSurvivesJSON() throws {
        let original = Book(title: "Anónimo", author: nil, state: .reading)
        let data = try JSONEncoder().encode(original)
        let decoded = try JSONDecoder().decode(Book.self, from: data)
        #expect(decoded.author == nil)
        #expect(decoded == original)
    }

    @Test("Un JSON antiguo sin estado ni id se decodifica con estado pendiente")
    func minimalJSONDecodesWithDefaults() throws {
        let json = Data(#"{"title":"Fundación"}"#.utf8)
        let decoded = try JSONDecoder().decode(Book.self, from: json)
        #expect(decoded.title == "Fundación")
        #expect(decoded.author == nil)
        #expect(decoded.state == .pending)
    }

    @Test("Texto guardado y etiqueta visible de cada estado", arguments: zip(
        [ReadingState.pending, .reading, .finished],
        [("Pendiente", "Pendiente"), ("Leyendo", "Leyendo"), ("Terminado", "Leído")]
    ))
    func readingStateRawAndLabel(state: ReadingState, expected: (raw: String, label: String)) {
        #expect(state.rawValue == expected.raw)
        #expect(state.label == expected.label)
    }
}
