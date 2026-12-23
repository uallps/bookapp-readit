#if Notas
import Foundation
import Observation

@Observable
final class NotesViewModel: DataPlugin {
    let name = "Notas y citas"

    private(set) var items: [BookNotes] = [] {
        didSet { save() }
    }

    /// Lo que se está escribiendo en el detalle antes de pulsar «Añadir» (no se guarda en disco).
    // @ObservationIgnored: escribir no redibuja el detalle. Si lo redibujara, en GTK el scroll
    // volvería arriba del todo con cada letra. Se redibuja al pulsar el botón (cambian los datos).
    @ObservationIgnored var draftText = ""
    @ObservationIgnored var draftPage = ""
    var editingNoteId: UUID? = nil
    @ObservationIgnored let config: AppConfig
    @ObservationIgnored private let storageProvider: NotesStorageProvider
    @ObservationIgnored private var loaded = false

    // MARK: - Sesión 11: lo que usa el registro al cargar el manifiesto

    static var category: PluginCategory { .bookDetails }

    /// El registro crea el plugin a partir de su tipo: guarda sus datos donde siempre.
    convenience init(context: PluginContext) {
        self.init(config: context.config)
    }

    init(config: AppConfig, storageProvider: NotesStorageProvider = JSONNotesStorageProvider()) {
        self.config = config
        self.storageProvider = storageProvider
        _Concurrency.Task { await load() }
    }

    func load() async {
        guard !loaded else { return }
        loaded = true
        do {
            items = try await storageProvider.loadNotes()
        } catch {
            print("No se han cargado las notas: \(error)")
        }
    }

    func getNotes(bookId: UUID) -> [Note] {
        items.first { $0.bookId == bookId }?.notes ?? []
    }

    func setNotes(_ notes: [Note], for bookId: UUID) {
        var updated = items.filter { $0.bookId != bookId }
        if !notes.isEmpty {
            updated.append(BookNotes(bookId: bookId, notes: notes))
        }
        items = updated
    }


    /// Borra una nota concreta de un libro utilizando su identificador.
    func deleteNote(id noteId: UUID, from bookId: UUID) {
        let updatedNotes = getNotes(bookId: bookId).filter {
            $0.id != noteId
        }

        setNotes(updatedNotes, for: bookId)
    }

    /// Modifica el texto y la página de una nota sin cambiar su identificador ni su fecha.
    func editNote(id noteId: UUID, in bookId: UUID, text: String, page: Int?) {
        let cleanText = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanText.isEmpty else { return }

        var updatedNotes = getNotes(bookId: bookId)

        guard let index = updatedNotes.firstIndex(where: { $0.id == noteId }) else {
            return
        }

        updatedNotes[index].text = cleanText
        updatedNotes[index].page = page

        setNotes(updatedNotes, for: bookId)
    }

    // MARK: - DataPlugin

    func willDeleteBook(_ book: Book) {
        guard !getNotes(bookId: book.id).isEmpty else { return }
        setNotes([], for: book.id)
        print("\(name): borradas las notas de «\(book.title)»")
    }

    func didDeleteBook(id: UUID) {
        print("\(name): el libro \(id) ya no existe")
    }

    private func save() {
        let snapshot = items
        _Concurrency.Task {
            do {
                try await storageProvider.saveNotes(snapshot)
            } catch {
                print("No se han guardado las notas: \(error)")
            }
        }
    }
}
#endif