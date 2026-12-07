import SwiftUI

// El tema de la app: colores y estilos en un solo sitio, añadidos con extensiones.
extension Color {
    /// Color principal de ReadIt.
    static let bookAccent = Color(red: 0.19, green: 0.38, blue: 0.58)
}

/// Estilo del texto secundario de las filas (fecha, prioridad).
struct CaptionStyle: ViewModifier {
    var color: Color = .secondary

    func body(content: Content) -> some View {
        content
            .font(.caption)
            .foregroundColor(color)
    }
}

/// Chip: texto pequeño sobre una cápsula suave del mismo color (estado, progreso, fecha…).
struct ChipStyle: ViewModifier {
    var color: Color

    func body(content: Content) -> some View {
        content
            .font(.caption2)
            .bold()
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
#if os(Windows)
            // En Windows, SwiftOpenUI solo pinta como fondo «de verdad» un Color o un
            // RoundedRectangle/Rectangle relleno. Una Capsule se dibuja detrás y el texto la tapa
            // (se veía como un aro con el texto en blanco encima).
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(color.opacity(0.15))
            )
#else
            .background(
                Capsule()
                    .fill(color.opacity(0.15))
            )
#endif
            .foregroundColor(color)
    }
}

/// Insignia: texto blanco sobre una cápsula de color sólido (el estado de lectura, que se ve de lejos).
struct BadgeStyle: ViewModifier {
    var color: Color

    func body(content: Content) -> some View {
        content
            .font(.caption)
            .bold()
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
#if os(Windows)
            // Mismo motivo que en ChipStyle: en Windows, RoundedRectangle en vez de Capsule.
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(color)
            )
#else
            .background(
                Capsule()
                    .fill(color)
            )
#endif
            .foregroundColor(.white)
    }
}

/// Tarjeta: bloque con relleno, fondo suave y esquinas redondeadas (cada libro de la lista).
/// Con `accent`, lleva una barra de ese color en el borde izquierdo (como en el prototipo).
struct CardStyle: ViewModifier {
    var accent: Color? = nil

    func body(content: Content) -> some View {
#if os(Windows)
        // En Windows: sin sombra (su contenedor tiene tamaño fijo y la tarjeta no se estiraba a
        // todo el ancho) y la barra de color en un HStack (el overlay la ponía a la derecha).
        HStack(spacing: 10) {
            if let accent {
                Rectangle()
                    .fill(accent)
                    .frame(width: 4)
            }
            content
        }
        .padding(.leading, accent == nil ? 12 : 6)
        .padding(.trailing, 14)
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.secondary.opacity(0.08))
        )
#else
        content
            .padding(.leading, accent == nil ? 12 : 18)
            .padding(.trailing, 14)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.secondary.opacity(0.08))
            )
            .shadow(color: Color.black.opacity(0.06), radius: 3, x: 0, y: 1)
            .overlay(alignment: .leading) {
                if let accent {
                    RoundedRectangle(cornerRadius: 2)
                        .fill(accent)
                        .frame(width: 4)
                        .padding(.vertical, 8)
                        .padding(.leading, 6)
                }
            }
#endif
    }
}

extension View {
    /// Aplica el estilo de texto secundario: `Text("…").bookCaption()`
    func bookCaption(color: Color = .secondary) -> some View {
        modifier(CaptionStyle(color: color))
    }

    /// Chip de color: `Text("Leyendo").bookChip(.blue)`
    func bookChip(_ color: Color) -> some View {
        modifier(ChipStyle(color: color))
    }

    /// Insignia sólida: `Text("Leído").bookBadge(.green)`
    func bookBadge(_ color: Color) -> some View {
        modifier(BadgeStyle(color: color))
    }

    /// Tarjeta de la lista: `HStack { … }.bookCard()`, o con barra de color: `.bookCard(accent: .green)`
    func bookCard(accent: Color? = nil) -> some View {
        modifier(CardStyle(accent: accent))
    }
}

extension ReadingState {
    /// Texto que se muestra. El valor guardado en el JSON (rawValue) no cambia: «Terminado» se ve como «Leído».
    var label: String {
        switch self {
        case .pending: return "Pendiente"
        case .reading: return "Leyendo"
        case .finished: return "Leído"
        }
    }

    /// Color de cada estado, el mismo en la fila, el detalle y el botón de marcar.
    var color: Color {
        switch self {
        case .pending: return .gray
        case .reading: return .bookAccent
        case .finished: return .green
        }
    }
}

// MARK: - Páginas de tarjetas (Estadísticas, Reto anual, Actividad, Ajustes, Temporizador)

/// Pantalla con scroll: título grande arriba y debajo tarjetas, como «Mi biblioteca».
/// Sustituye al `Form`, que en Linux y Windows se estira de lado a lado y deja los números
/// pegados al borde derecho, lejos de su texto.
struct CardPage<Content: View>: View {
    let title: String
    let subtitle: String?
    let content: Content

    init(_ title: String, subtitle: String? = nil, @ViewBuilder content: () -> Content) {
        self.title = title
        self.subtitle = subtitle
        self.content = content()
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.title2)
                        .bold()
                    if let subtitle {
                        Text(subtitle)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                }

                content
            }
            .padding(16)
        }
    }
}

/// Tarjeta con título: hace el papel de un `Section(header:)` dentro de una `CardPage`.
struct CardSection<Content: View>: View {
    let title: String?
    let content: Content

    init(_ title: String? = nil, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            if let title {
                Text(title)
                    .font(.headline)
            }
            content
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .bookCard()
    }
}

/// Bloque del detalle de un libro. En Mac e iPhone es un `Section` del `Form` (como siempre);
/// en Linux y Windows es una tarjeta, porque allí cada `Section` se ve como texto suelto con una
/// línea debajo. Los plugins lo usan en su `bookDetailView(for:)` en lugar de `Section(header:)`.
struct DetailSection<Content: View>: View {
    let title: String?
    var accent: Color? = nil
    let content: Content

    init(_ title: String? = nil, accent: Color? = nil, @ViewBuilder content: () -> Content) {
        self.title = title
        self.accent = accent
        self.content = content()
    }

    var body: some View {
#if os(macOS) || os(iOS)
        if let title {
            Section(header: Text(title)) { content }
        } else {
            Section { content }
        }
#else
        VStack(alignment: .leading, spacing: 10) {
            if let title {
                Text(title)
                    .font(.headline)
            }
            content
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .bookCard(accent: accent)
#endif
    }
}

/// Cifra destacada: el número grande y debajo qué es. Se ponen varias en un `HStack`.
struct StatTile: View {
    let value: String
    let label: String
    var color: Color = .bookAccent

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(value)
                .font(.title2)
                .bold()
                .foregroundColor(color)
            Text(label)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .bookCard(accent: color)
    }
}

/// Fechas en español y en formato corto («21 dic 2026»), igual en todos los sistemas.
enum BookDate {
    private static let formatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "es_ES")
        formatter.dateFormat = "d MMM yyyy"
        return formatter
    }()

    static func short(_ date: Date) -> String {
        formatter.string(from: date)
    }
}

#if Prioridades
extension Priority {
    /// Color de cada prioridad. Solo existe en el producto con prioridades.
    var color: Color {
        switch self {
        case .low: return .green
        case .medium: return .yellow
        case .high: return .red
        }
    }
}
#endif