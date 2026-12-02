import SwiftUI

/// Plugin que aporta vistas en puntos fijos de la app: la fila de un libro,
/// su detalle y la pantalla de Ajustes. El núcleo las muestra sin saber de quién son.
protocol ViewPlugin: FeaturePlugin {
    /// Cada plugin elige el tipo de sus vistas (en un protocolo no vale `some View`).
    /// Si un plugin no aporta nada en un punto, el tipo es `EmptyView` y el registro lo salta.
    associatedtype RowContent: View = EmptyView
    associatedtype DetailContent: View = EmptyView
    associatedtype SettingsContent: View

    /// Si sus vistas de fila y de detalle se muestran ahora (normalmente, un ajuste de AppConfig).
    var isEnabled: Bool { get }

    /// Lo que el plugin añade a la fila de un libro.
    @ViewBuilder func bookRowView(for book: Book) -> RowContent
    /// Lo que el plugin añade al detalle de un libro.
    @ViewBuilder func bookDetailView(for book: Book) -> DetailContent
    /// Sus ajustes, en la pantalla de Ajustes.
    @ViewBuilder func settingsView() -> SettingsContent
}

/// Por defecto un plugin no aporta nada a la fila ni al detalle
/// (por ejemplo, el Temporizador solo tiene su ajuste y su pantalla).
extension ViewPlugin {
    func bookRowView(for book: Book) -> EmptyView { EmptyView() }
    func bookDetailView(for book: Book) -> EmptyView { EmptyView() }
}
