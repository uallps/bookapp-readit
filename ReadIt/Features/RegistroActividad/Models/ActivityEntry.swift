#if RegistroActividad
import Foundation

struct ActivityEntry: Identifiable, Codable, Equatable {
    let id: UUID
    let bookId: UUID
    let date: Date
    var note: String

    init(id: UUID = UUID(), bookId: UUID, date: Date = Date(), note: String) {
        self.id = id
        self.bookId = bookId
        self.date = date
        self.note = note
    }
}
#endif
