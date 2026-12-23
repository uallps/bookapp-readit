
#if BusquedaISBN
import Foundation
import Observation
import SwiftUI

@Observable
final class ISBNLookupViewModel: FeaturePlugin, ViewPlugin, DataPlugin {

    enum LookupState: Equatable {
        case idle
        case loading
        case found(ISBNBookInfo)
        case failed(String)
    }

    let name = "Datos por ISBN"

    static var category: PluginCategory { .bookDetails }

    @ObservationIgnored private let config: AppConfig
    @ObservationIgnored private let service: any ISBNLookupService
    @ObservationIgnored private let storage: any ISBNStorageProvider

    @ObservationIgnored private let context: PluginContext?
    @ObservationIgnored private let injectedLibrary: BookLibrary?

    private var library: BookLibrary? {
        context?.library ?? injectedLibrary
    }

    @ObservationIgnored var isbnDrafts: [UUID: String] = [:]

    private(set) var states: [UUID: LookupState] = [:]
    private(set) var savedItems: [BookISBNInfo] = []

    @ObservationIgnored private var cache: [String: ISBNBookInfo] = [:]
    @ObservationIgnored private var loaded = false

    // Inicializador utilizado por el registro de plugins.
    convenience init(context: PluginContext) {
        self.init(
            config: context.config,
            service: OpenLibraryISBNService(),
            storage: JSONISBNStorageProvider(),
            context: context,
            library: nil
        )
        // Se cargan ya los datos guardados: así, al abrir un libro que ya tenía datos por ISBN,
        // se ven sin tener que buscar otra vez.
        _Concurrency.Task { await load() }
    }

    // Inicializador utilizado por las pruebas.
    convenience init(
        config: AppConfig,
        service: any ISBNLookupService,
        storage: any ISBNStorageProvider,
        library: BookLibrary?
    ) {
        self.init(
            config: config,
            service: service,
            storage: storage,
            context: nil,
            library: library
        )
    }

    private init(
        config: AppConfig,
        service: any ISBNLookupService,
        storage: any ISBNStorageProvider,
        context: PluginContext?,
        library: BookLibrary?
    ) {
        self.config = config
        self.service = service
        self.storage = storage
        self.context = context
        self.injectedLibrary = library
    }

    var isEnabled: Bool {
        config.enableISBNLookup
    }

    func state(for bookId: UUID) -> LookupState {
        states[bookId] ?? .idle
    }

    func savedInfo(for bookId: UUID) -> ISBNBookInfo? {
        savedItems.first { $0.bookId == bookId }?.info
    }

    func load() async {
        guard !loaded else { return }

        do {
            let items = try await storage.loadInfo()
            savedItems = items

            for item in items {
                cache[item.info.isbn] = item.info
            }

            loaded = true
        } catch {
            print("No se han cargado los datos ISBN: \(error)")
        }
    }

    func lookUp(isbn: String, for bookId: UUID) async {
        await load()

        let cleanISBN = isbn
            .replacingOccurrences(of: "-", with: "")
            .replacingOccurrences(of: " ", with: "")

        states[bookId] = .loading

        if let cached = cache[cleanISBN] {
            states[bookId] = .found(cached)
            return
        }

        do {
            let info = try await service.lookUp(isbn: cleanISBN)

            cache[cleanISBN] = info
            states[bookId] = .found(info)

        } catch let error as ISBNLookupError {
            switch error {
            case .invalidISBN:
                states[bookId] = .failed("Ese ISBN no es válido")

            case .notFound:
                states[bookId] = .failed("No hay ningún libro con ese ISBN")

            case .network:
                states[bookId] = .failed("Sin conexión: inténtalo más tarde")

            case .badStatus:
                states[bookId] = .failed(
                    "No se han podido obtener los datos del libro"
                )

            case .invalidResponse:
                states[bookId] = .failed(
                    "La respuesta del servicio no es válida"
                )
            }
        } catch {
            states[bookId] = .failed(
                "Ha ocurrido un error al buscar el libro"
            )
        }
    }

    func apply(_ info: ISBNBookInfo, to bookId: UUID) {
        guard let library,
              var book = library.book(id: bookId) else {
            return
        }

        book.title = info.title

        let authors = info.authors.joined(separator: ", ")
        book.author = authors.isEmpty ? nil : authors

        library.updateBook(book)

        var updated = savedItems.filter {
            $0.bookId != bookId
        }

        updated.append(BookISBNInfo(bookId: bookId, info: info))
        savedItems = updated
        cache[info.isbn] = info

        _Concurrency.Task {
            do {
                try await storage.saveInfo(updated)
            } catch {
                print("No se han guardado los datos ISBN: \(error)")
            }
        }
    }

    func willDeleteBook(_ book: Book) {
        let updated = savedItems.filter {
            $0.bookId != book.id
        }

        savedItems = updated
        states.removeValue(forKey: book.id)
        isbnDrafts.removeValue(forKey: book.id)

        _Concurrency.Task {
            do {
                try await storage.saveInfo(updated)
            } catch {
                print("No se han borrado los datos ISBN: \(error)")
            }
        }
    }

    func didDeleteBook(id: UUID) {
        states.removeValue(forKey: id)
    }

    func bookDetailView(for book: Book) -> EmptyView {
        EmptyView()
    }

    func settingsView() -> some View {
        let config = self.config

        return PluginSettingToggle(
            "Datos por ISBN",
            isOn: Binding(
                get: { config.enableISBNLookup },
                set: { config.enableISBNLookup = $0 }
            )
        )
    }
}
#endif
