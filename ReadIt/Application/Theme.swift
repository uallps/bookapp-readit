import Foundation
import SwiftUI

// El tema de la app: colores y estilos en un solo sitio, añadidos con extensiones.
extension Color {
    /// Naranja oficial de la marca ReadIT (logo del búho).
    static let readItOrange = Color(red: 1.0, green: 0.271, blue: 0.0)
    /// Marrón terracota del birrete y del subrayado «IT» del logotipo.
    static let readItTerracotta = Color(red: 0.722, green: 0.196, blue: 0.0)
    /// Dorado de la borla y el pico del búho.
    static let readItGold = Color(red: 1.0, green: 0.690, blue: 0.0)

    /// Color principal de ReadIT (naranja de marca).
    static let bookAccent = readItOrange
    /// Azul índigo para el estado «Leyendo» y barras de progreso de lectura.
    static let readingBlue = Color(red: 0.29, green: 0.50, blue: 0.92)
    /// Verde esmeralda para el estado «Leído» y metas completadas.
    static let finishedGreen = Color(red: 0.13, green: 0.72, blue: 0.45)
    /// Azul legible para porcentajes de progreso (a juego con la barra de progreso).
    static let progressBlue = readingBlue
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
            .background(color.opacity(0.15))
            .clipShape(Capsule())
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
            .background(color)
            .clipShape(Capsule())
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
                .fill(Color.secondary.opacity(0.09))
        )
#else
        content
            .padding(.leading, accent == nil ? 12 : 18)
            .padding(.trailing, 14)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.secondary.opacity(0.09))
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .strokeBorder(Color.secondary.opacity(0.18), lineWidth: 1)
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

    /// Aplica un color de texto solo si no es `nil`.
    /// En SwiftOpenUI (Linux/Windows), `Color.primary` está fijado a negro (`#000000`) y no se
    /// adapta al modo oscuro; omitir el modificador deja que el tema del sistema elija el color.
    @ViewBuilder
    func optionalForegroundColor(_ color: Color?) -> some View {
        if let color {
            self.foregroundColor(color)
        } else {
            self
        }
    }

    /// En escritorio muestra «ReadIT» fijo en la barra de ventana (evita repetir el título de CardPage);
    /// en iOS conserva el título de cada sección en la barra de navegación móvil.
    @ViewBuilder
    func appNavigationTitle(_ sectionTitle: String) -> some View {
#if os(iOS)
        self.navigationTitle(sectionTitle)
#else
        self.navigationTitle("ReadIT")
#endif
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
        case .reading: return .readingBlue
        case .finished: return .finishedGreen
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
#if os(iOS)
        // iPhone: en un Form, si una fila tiene varios botones, tocar la fila los pulsa TODOS a
        // la vez (por eso «-1 día» y «+1 día» se anulaban y no se podía añadir otra categoría).
        // Con .borderless cada botón se pulsa por separado.
        Group {
            if let title {
                Section(header: Text(title)) { content }
            } else {
                Section { content }
            }
        }
        .buttonStyle(.borderless)
#elseif os(macOS)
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

/// Fila estándar de un ajuste de plugin: nombre en el extremo izquierdo e interruptor en el extremo derecho.
struct PluginSettingToggle: View {
    let title: String
    let isOn: Binding<Bool>

    init(_ title: String, isOn: Binding<Bool>) {
        self.title = title
        self.isOn = isOn
    }

    var body: some View {
#if os(Windows)
        // En Windows, Toggle es un checkbox nativo con su etiqueta integrada.
        Toggle(title, isOn: isOn)
#else
        HStack(spacing: 12) {
            Text(title)
                .font(.subheadline)
                .bold()
                .lineLimit(1)
            Spacer()
            Toggle("", isOn: isOn)
                .labelsHidden()
                .toggleStyle(.switch)
        }
#endif
    }
}

#if os(iOS)
/// iPhone: coloca los chips de una fila uno detrás de otro y pasa a la línea siguiente cuando
/// no caben (en vertical, una sola línea de chips se salía de la tarjeta).
struct ChipFlowLayout: Layout {
    var spacing: CGFloat = 6

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxWidth = proposal.width ?? .infinity
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0
        var widest: CGFloat = 0
        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x > 0, x + size.width > maxWidth {
                y += rowHeight + spacing
                x = 0
                rowHeight = 0
            }
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
            widest = max(widest, x - spacing)
        }
        return CGSize(width: proposal.width ?? widest, height: y + rowHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX
        var y = bounds.minY
        var rowHeight: CGFloat = 0
        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x > bounds.minX, x + size.width > bounds.maxX {
                y += rowHeight + spacing
                x = bounds.minX
                rowHeight = 0
            }
            subview.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(size))
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
    }
}
#endif

/// Campo de texto para escribir dentro de una sección del detalle (notas, categorías, actividad,
/// reseña). En Mac, dentro de un Form, un TextField normal pone su texto como etiqueta a la
/// izquierda y el cuadro queda estrecho a la derecha (se escribía «al lado» y mal). Aquí el texto
/// es solo el gris de ayuda y el cuadro ocupa todo el ancho. En los demás sistemas es un
/// TextField normal. No guarda estado, así que en GTK no crea contenedor propio.
struct PlainTextField: View {
    let placeholder: String
    let text: Binding<String>

    init(_ placeholder: String, text: Binding<String>) {
        self.placeholder = placeholder
        self.text = text
    }

    var body: some View {
#if os(macOS)
        TextField(placeholder, text: text, prompt: Text(placeholder))
            .labelsHidden()
            .textFieldStyle(.roundedBorder)
            .multilineTextAlignment(.leading)
#else
        TextField(placeholder, text: text)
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

// MARK: - Identidad visual ReadIT y métricas

/// Icono cuadrado redondeado del búho de ReadIT (carga el PNG del recurso en SwiftPM o Assets en Xcode).
struct ReadItOwlMark: View {
    var size: CGFloat = 34

    var body: some View {
#if SWIFT_PACKAGE
        if let path = Bundle.module.path(forResource: "ReadItOwl", ofType: "png") {
            Image(filePath: path)
                .resizable()
                .frame(width: size, height: size)
                .clipShape(RoundedRectangle(cornerRadius: size * 0.22))
        } else {
            fallbackMark
        }
#else
        Image("ReadItLogo")
            .resizable()
            .frame(width: size, height: size)
            .clipShape(RoundedRectangle(cornerRadius: size * 0.22))
#endif
    }

    private var fallbackMark: some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.22)
                .fill(Color.readItOrange)
            Image(systemName: "books.vertical.fill")
                .foregroundColor(.white)
        }
        .frame(width: size, height: size)
    }
}

/// Cabecera de marca en la barra lateral con el búho y el logotipo «ReadIT» con «IT» subrayado.
struct ReadItBrandHeader: View {
    var body: some View {
        HStack(alignment: .center, spacing: 10) {
            ReadItOwlMark(size: 40)

            HStack(alignment: .top, spacing: 0) {
                Text("Read")
                    .font(.title)
                    .bold()
                    .foregroundColor(.readItOrange)
                VStack(spacing: 1) {
                    Text("IT")
                        .font(.title)
                        .bold()
                        .foregroundColor(.readItTerracotta)
                    RoundedRectangle(cornerRadius: 2)
                        .fill(Color.readItTerracotta)
                        .frame(width: 26, height: 3.5)
                }
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Cifra grande para tarjetas destacadas (estilo Prototipo 2: «12 / 20» y «75%»).
struct HeroMetric: View {
    let value: String
    let label: String
    var color: Color = .bookAccent

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(value)
                .font(.largeTitle)
                .bold()
                .foregroundColor(color)
            Text(label)
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }
}

private struct FractionalCapsule: Shape {
    var fraction: Double

#if SWIFT_PACKAGE
    typealias Body = Never
    var body: Never { fatalError() }
#endif

    func path(in rect: CGRect) -> Path {
        let clamped = min(max(fraction, 0), 1)
        guard clamped > 0, rect.size.width > 0, rect.size.height > 0 else { return Path() }
        let fillWidth = min(rect.size.width, max(rect.size.height, rect.size.width * CGFloat(clamped)))
        let fillRect = CGRect(
            x: rect.origin.x,
            y: rect.origin.y,
            width: fillWidth,
            height: rect.size.height
        )
        return Capsule().path(in: fillRect)
    }
}

/// Barra de progreso con el color de marca (sin GeometryReader para evitar parpadeo en GTK4).
struct BrandProgressBar: View {
    let value: Double
    var color: Color = .bookAccent
    var trackColor: Color = Color.secondary.opacity(0.16)
    var height: CGFloat = 10

    var body: some View {
        let progress = min(max(value, 0), 1)
#if os(Windows)
        ProgressView(value: progress)
#else
        ZStack(alignment: .leading) {
            Capsule()
                .fill(trackColor)
            FractionalCapsule(fraction: progress)
                .fill(color)
        }
        .frame(maxWidth: .infinity)
        .frame(height: height)
#endif
    }
}

/// Fila de gráfico de barras horizontal (estilo Prototipo 2), consistente en todos los backends.
struct HorizontalBarRow: View {
    let label: String
    let count: Int
    let maxCount: Int
    var color: Color = .bookAccent

    var body: some View {
        let ratio = maxCount > 0 ? Double(count) / Double(maxCount) : 0
        let trackWidth: CGFloat = 160

        HStack(spacing: 10) {
            Text(label)
                .font(.subheadline)
                .lineLimit(1)
                .frame(width: 100, alignment: .leading)

            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.secondary.opacity(0.15))
                    .frame(width: trackWidth, height: 8)
                RoundedRectangle(cornerRadius: 4)
                    .fill(color)
                    .frame(width: count > 0 ? max(8, trackWidth * ratio) : 0, height: 8)
            }

            Spacer()

            Text("\(count)")
                .font(.subheadline)
                .bold()
                .foregroundColor(color)
        }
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