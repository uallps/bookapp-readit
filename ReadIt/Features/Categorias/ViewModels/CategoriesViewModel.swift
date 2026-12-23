#if Categorias
import Foundation
import Observation

struct BookCategories: Codable {
    let bookId: UUID
    var categories: [String]
}

@Observable
final class CategoriesViewModel: DataPlugin {
    let name = "Categorías"

    @ObservationIgnored let config: AppConfig
    var selectedCategory: String?
    /// Lo que se está escribiendo en «Nueva categoría» del detalle (no se guarda en disco).
    // @ObservationIgnored: escribir no redibuja el detalle. Si lo redibujara, en GTK el scroll
    // volvería arriba del todo con cada letra. Se redibuja al pulsar el botón (cambian los datos).
    @ObservationIgnored var newCategoryDraft = ""
    /// Categoría que se está renombrando desde Ajustes (observada para alternar el modo de edición).
    var editingCategory: String?
    /// Borrador para renombrar una categoría desde Ajustes (no redibuja en cada tecla).
    @ObservationIgnored var renameCategoryDraft = ""
    var bookCategories: [UUID: BookCategories] = [:] {
        didSet { save() }
    }

    @ObservationIgnored private let storageProvider: CategoryStorageProvider
    @ObservationIgnored private var loaded = false
    /// Identificador reservado para categorías creadas desde la pantalla «Categorías» sin estar asignadas a un libro.
    private static let catalogBookId = UUID(uuidString: "00000000-0000-0000-0000-000000000000")!

    // MARK: - Sesión 11: lo que usa el registro al cargar el manifiesto

    static var category: PluginCategory { .library }

    /// El registro crea el plugin a partir de su tipo: guarda sus datos donde siempre.
    convenience init(context: PluginContext) {
        self.init(config: context.config)
    }

    init(config: AppConfig, storageProvider: CategoryStorageProvider = JSONCategoryStorageProvider()) {
        self.config = config
        self.storageProvider = storageProvider
        _Concurrency.Task { await loadCategories() }
    }

    func loadCategories() async {
        guard !loaded else { return }
        loaded = true
        do {
            let items = try await storageProvider.loadCategories()
            bookCategories = Dictionary(uniqueKeysWithValues: items.map { ($0.bookId, $0) })
        } catch {
            print("No se han cargado categorías: \(error)")
        }
    }

    func categories(for bookId: UUID) -> [String] {
        bookCategories[bookId]?.categories ?? []
    }

    func updateCategories(bookId: UUID, categories: [String]) {
        let normalized = Self.normalizedCategories(categories)
        if normalized.isEmpty {
            bookCategories.removeValue(forKey: bookId)
        } else {
            bookCategories[bookId] = BookCategories(bookId: bookId, categories: normalized)
        }
    }

    func addCategory(_ category: String, to bookId: UUID) {
        var categories = categories(for: bookId)
        let normalized = category.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !normalized.isEmpty,
              !categories.contains(where: { $0.caseInsensitiveCompare(normalized) == .orderedSame })
        else { return }
        categories.append(normalized)
        updateCategories(bookId: bookId, categories: categories)
    }

    func addCategory(_ category: String) {
        let normalized = category.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !normalized.isEmpty,
              !allCategories.contains(where: { $0.caseInsensitiveCompare(normalized) == .orderedSame })
        else { return }
        addCategory(normalized, to: Self.catalogBookId)
    }

    func removeCategory(_ category: String, from bookId: UUID) {
        updateCategories(bookId: bookId, categories: categories(for: bookId).filter { $0 != category })
    }

    func renameCategory(_ oldName: String, to newName: String) {
        let trimmedNew = newName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedNew.isEmpty, oldName != trimmedNew else { return }

        var updated: [UUID: BookCategories] = [:]
        var changed = false

        for (bookId, entry) in bookCategories {
            let replaced = entry.categories.map { category -> String in
                if category.caseInsensitiveCompare(oldName) == .orderedSame {
                    changed = true
                    return trimmedNew
                }
                return category
            }
            let normalized = Self.normalizedCategories(replaced)
            if !normalized.isEmpty {
                updated[bookId] = BookCategories(bookId: bookId, categories: normalized)
            }
        }

        if changed {
            bookCategories = updated
        }
        if let selected = selectedCategory, selected.caseInsensitiveCompare(oldName) == .orderedSame {
            selectedCategory = trimmedNew
        }
        if let editing = editingCategory, editing.caseInsensitiveCompare(oldName) == .orderedSame {
            editingCategory = nil
            renameCategoryDraft = ""
        }
    }

    func deleteCategoryGlobally(_ category: String) {
        var updated: [UUID: BookCategories] = [:]
        var changed = false

        for (bookId, entry) in bookCategories {
            let filtered = entry.categories.filter {
                if $0.caseInsensitiveCompare(category) == .orderedSame {
                    changed = true
                    return false
                }
                return true
            }
            if !filtered.isEmpty {
                updated[bookId] = BookCategories(bookId: bookId, categories: filtered)
            }
        }

        if changed {
            bookCategories = updated
        }
        if let selected = selectedCategory, selected.caseInsensitiveCompare(category) == .orderedSame {
            selectedCategory = nil
        }
        if let editing = editingCategory, editing.caseInsensitiveCompare(category) == .orderedSame {
            editingCategory = nil
            renameCategoryDraft = ""
        }
    }

    func categories(in books: [Book]) -> [String] {
        var result: [String] = []
        let allCategories = books.flatMap { categories(for: $0.id) }
        for category in Set(allCategories).sorted()
        where !result.contains(where: { $0.caseInsensitiveCompare(category) == .orderedSame }) {
            result.append(category)
        }
        return result
    }

    var allCategories: [String] {
        var result: [String] = []
        for category in Set(bookCategories.values.flatMap(\.categories)).sorted()
        where !result.contains(where: { $0.caseInsensitiveCompare(category) == .orderedSame }) {
            result.append(category)
        }
        return result
    }

    func filteredBooks(_ books: [Book], by category: String?) -> [Book] {
        guard let category,
              categories(in: books).contains(where: { $0.caseInsensitiveCompare(category) == .orderedSame })
        else { return books }
        return books.filter { book in
            categories(for: book.id).contains { $0.caseInsensitiveCompare(category) == .orderedSame }
        }
    }

    // MARK: - DataPlugin

    func willDeleteBook(_ book: Book) {
        guard bookCategories[book.id] != nil else { return }
        bookCategories.removeValue(forKey: book.id)
        print("\(name): borradas las categorías de «\(book.title)»")
    }

    func didDeleteBook(id: UUID) {
        print("\(name): el libro \(id) ya no existe")
    }

    static func normalizedCategories(_ categories: [String]) -> [String] {
        var result: [String] = []
        for category in categories {
            let normalized = category.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !normalized.isEmpty,
                  !result.contains(where: { $0.caseInsensitiveCompare(normalized) == .orderedSame })
            else { continue }
            result.append(normalized)
        }
        return result
    }

    private func save() {
        let items = Array(bookCategories.values)
        _Concurrency.Task {
            do {
                try await storageProvider.saveCategories(items)
            } catch {
                print("No se han guardado las categorías: \(error)")
            }
        }
    }
}
#endif
