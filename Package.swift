// swift-tools-version: 6.2
// Paquete para Linux y Windows. Compila la MISMA carpeta ReadIt/ que usa Xcode
// (en Mac se abre ReadIt.xcodeproj y se usa el SwiftUI de Apple).
import PackageDescription

#if os(Linux)
let backend: Target.Dependency = .product(name: "BackendGTK4", package: "SwiftOpenUI")
#elseif os(Windows)
let backend: Target.Dependency = .product(name: "BackendWin32", package: "SwiftOpenUI")
#else
let backend: Target.Dependency? = nil
#endif

/// Mismos ajustes de Swift para la app y para el target de pruebas.
let swiftSettings: [SwiftSetting] = [
    .swiftLanguageMode(.v5),
    .defaultIsolation(MainActor.self),
    .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
    .enableUpcomingFeature("InferIsolatedConformances"),
    .enableUpcomingFeature("MemberImportVisibility"),
]

let package = Package(
    name: "ReadIt",
    // Productos de la línea: cada trait activo es una variable de compilación (#if Prioridades).
    // En Xcode, el mismo papel lo cumple el target «ReadIt Prioridades».
    // O5 Persistencia no es un trait: es obligatoria, JSON en todos los sistemas y
    // SwiftData como alternativa (XOR) solo en Apple, elegida en Ajustes (ver StorageType).
    traits: [
        .trait(name: "Prioridades", description: "Característica opcional: prioridad del libro"),
        .trait(name: "Progreso", description: "Característica opcional F1: Progreso de lectura"),
        .trait(name: "Temporizador", description: "Característica opcional O4: Temporizador de lectura en vivo"),
        .trait(name: "Notas", description: "Característica opcional F2: Notas y citas"),
        .trait(name: "Categorias", description: "Característica opcional F3: Categorías"),
        .trait(name: "AlertasContenido", description: "Característica opcional O8: Alertas de contenido sensible"),
        .trait(name: "ListaDeseos", description: "Característica opcional: Lista de deseos"),
        .trait(name: "BusquedaOrden", description: "Característica opcional O10: Búsqueda y ordenación"),
        .trait(name: "Valoraciones", description: "Característica opcional F4: Valoraciones y reseñas"),
        .trait(name: "FechaObjetivo", description: "Característica opcional O2: Fecha objetivo de lectura"),
        .trait(name: "Recordatorios", description: "Característica opcional O3: Recordatorios y avisos de vencimiento (requiere FechaObjetivo)", enabledTraits: ["FechaObjetivo"]),
        // F5 no exige F1: sin Progreso muestra el recuento por estado; con Progreso añade las páginas.
        .trait(name: "Estadisticas", description: "Característica común F5: Estadísticas de lectura (usa Progreso si está activo)"),
        .trait(name: "RetoAnual", description: "Característica opcional O6: Reto anual de lectura"),
        .trait(name: "RegistroActividad", description: "Característica opcional O9: Registro de actividad de lectura"),
        // Sesión 11: la primera característica que sale a internet (API de Open Library).
        .trait(name: "BusquedaISBN", description: "Característica opcional O11: Datos de un libro por su ISBN (Open Library)"),
        // Un producto es una selección de características (tabla de productos en el README).
        // Base: ningún trait. En Xcode, cada producto es un target con las mismas condiciones.
        .trait(name: "Comun", description: "Producto Común: las cinco características comunes (F1-F5)",
               enabledTraits: ["Progreso", "Notas", "Categorias", "Valoraciones", "Estadisticas"]),
        .trait(name: "Premium", description: "Producto Premium: todas las características (las cinco comunes, las nueve originales opcionales y O11)",
               enabledTraits: ["Progreso", "Notas", "Categorias", "Valoraciones", "Estadisticas",
                               "Prioridades", "FechaObjetivo", "Recordatorios", "Temporizador", "RetoAnual",
                               "ListaDeseos", "AlertasContenido", "RegistroActividad", "BusquedaOrden",
                               "BusquedaISBN"]),
    ],
    dependencies: [
        .package(url: "https://github.com/uallps/SwiftOpenUI.git", branch: "uallps"),
    ],
    targets: [
        // Sustituye al SwiftUI de Apple: `import SwiftUI` trae SwiftOpenUI y su backend.
        .target(
            name: "SwiftUI",
            dependencies: [.product(name: "SwiftOpenUI", package: "SwiftOpenUI")] + [backend].compactMap { $0 },
            path: "Compat/SwiftUI"
        ),
        // Mismos ajustes de Swift que el proyecto de Xcode.
        .executableTarget(
            name: "ReadIt",
            dependencies: ["SwiftUI"],
            path: "ReadIt",
            exclude: ["Assets.xcassets"],
            resources: [
                .copy("Resources/ReadItOwl.png"),
                .copy("Resources/ReadItOwlHalf.png"),
                .copy("Resources/ReadItOwlClosed.png"),
            ],
            swiftSettings: swiftSettings
        ),
        // Pruebas automáticas (Swift Testing): `swift test` o `swift test --traits Premium`.
        .testTarget(
            name: "ReadItTests",
            dependencies: ["ReadIt", "SwiftUI"],
            path: "ReadItTests",
            swiftSettings: swiftSettings
        ),
    ]
)