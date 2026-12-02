import SwiftUI

/// Plugin que actúa sobre la lista de libros: puede poner algo encima de la lista
/// (buscador, chips de filtro, avisos) y puede filtrar u ordenar los libros que se ven.
/// El núcleo (BookListView) lo usa sin saber de quién es. Los dos puntos son opcionales.
protocol BookListPlugin: FeaturePlugin {
    /// La cabecera que el plugin pone encima de la lista. Si no aporta, es `EmptyView`.
    associatedtype ListHeaderContent: View = EmptyView

    /// Si su cabecera y su filtro actúan ahora (normalmente, un ajuste de AppConfig).
    var isEnabled: Bool { get }

    /// Lo que el plugin pone encima de la lista. Recibe todos los libros, sin filtrar.
    @ViewBuilder func bookListHeaderView(books: [Book]) -> ListHeaderContent

    /// Filtra u ordena los libros. Recibe lo que han dejado los plugins anteriores
    /// (en orden de registro) y devuelve lo que se pasa al siguiente.
    func filterBooks(_ books: [Book]) -> [Book]
}

/// Por defecto un plugin de lista no pone cabecera y no filtra nada.
extension BookListPlugin {
    func bookListHeaderView(books: [Book]) -> EmptyView { EmptyView() }
    func filterBooks(_ books: [Book]) -> [Book] { books }
}
