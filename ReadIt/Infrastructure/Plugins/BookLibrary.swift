import Foundation

/// La biblioteca de libros vista desde un plugin (Sesión 11): lo justo para leer y cambiar un
/// libro sin conocer el núcleo. La cumple `BookListViewModel`; el plugin la pide al contexto.
protocol BookLibrary: AnyObject {
    func book(id: UUID) -> Book?
    func updateBook(_ book: Book)
}
