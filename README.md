# bookapp-readit

## ReadIt (LPS 2026/27)

| Nombre | Email | GitHub |
| --- | --- | --- |
| Marian Ionut Monda | mm849@inlumine.ual.es | [ualmm849](https://github.com/ualmm849) |
| Sergio Garcia Padial | sgp294@inlumine.ual.es | [sgp294](https://github.com/sgp294) |
| Jesús Montoya Ripoll | jmr007@inlumine.ual.es | [jmr0077](https://github.com/jmr0077) |
| Carmen Maria Peña Sevilla | cps071@inlumine.ual.es | [ualcps071](https://github.com/ualcps071) |
| Adrían Ureña Arróniz | aua441@inlumine.ual.es | [F3rgus](https://github.com/F3rgus) |

![ReadIt icon](docs/ReadIt_icon.png)

## Catálogo de funcionalidades

| Tipo | Características |
| --- | --- |
| Obligatorio: Core | Libro con identificador, título no vacío, autor (opcional) y estado de lectura; gestión de la biblioteca (alta, consulta, edición, cambio de estado y eliminación) y persistencia local. |
| F1: Progreso | Total de páginas, página actual y porcentaje leído. |
| F2: Notas y citas | Anotaciones personales vinculadas a un libro. |
| F3: Categorías | Asignación de varias categorías, reutilización de las existentes y filtrado horizontal de la biblioteca. |
| F4: Valoraciones y reseñas | Puntuación de 1 a 5 estrellas y reseña personal. |
| F5: Estadísticas | Número total de libros y recuento por estado de lectura. |
| Originales | Diez originales y dos características diferentes por cada integrante del equipo. |

## Productos de la línea (Sesión 9)

Un producto es una **selección de plugins**: cada uno registra solo los de sus características. El producto Base compila sin ninguno.

| Característica | Base | Común | Premium |
| --- | :-: | :-: | :-: |
| Core (libros, detalle, Ajustes) | ✓ | ✓ | ✓ |
| O5 Persistencia: JSON (todos los sistemas) XOR SwiftData (solo Apple) | ✓ | ✓ | ✓ |
| F1 Progreso | | ✓ | ✓ |
| F2 Notas y citas | | ✓ | ✓ |
| F3 Categorías | | ✓ | ✓ |
| F4 Valoraciones y reseñas | | ✓ | ✓ |
| F5 Estadísticas | | ✓ | ✓ |
| O1 Prioridades | | | ✓ |
| O2 Fecha objetivo | | | ✓ |
| O3 Recordatorios | | | ✓ |
| O4 Temporizador | | | ✓ |
| O6 Reto anual | | | ✓ |
| O7 Lista de deseos | | | ✓ |
| O8 Alertas de contenido | | | ✓ |
| O9 Registro de actividad | | | ✓ |
| O10 Búsqueda y orden | | | ✓ |

Cómo se elige cada producto:

| Producto | Xcode (macOS / iOS) | Swift Package (Linux / Windows) | Matriz del workflow |
| --- | --- | --- | --- |
| Base | esquema `ReadIt` | `swift run ReadIt` | `Base` |
| Común | esquema `ReadIt Comun` | `swift run --traits Comun ReadIt` | `Comun` |
| Premium | esquema `ReadIt Premium` | `swift run --traits Premium ReadIt` | `Premium` |

El workflow [`productos.yml`](.github/workflows/productos.yml) pasa las pruebas y compila los tres productos en macOS, Linux y Windows (9 jobs), guarda un paquete y una captura de cada uno, publica una release al etiquetar `v*` y avisa en Discord. (`ReadIt Prioridades` es el producto de la sesión 4; se mantiene para el workflow `ci.yml`.)

### Dependencias entre características

Cada característica es un *trait* de `Package.swift` (y una condición `#if` del mismo nombre en Xcode). Solo hay una restricción:

- **O3 Recordatorios requiere O2 Fecha objetivo**: activar `Recordatorios` activa también `FechaObjetivo`.
- **F5 Estadísticas no exige F1 Progreso**: sin Progreso muestra el recuento por estado; si Progreso está compilado (`#if Progreso`), añade las páginas leídas y el avance medio. Se puede comprobar con `swift run --traits Estadisticas ReadIt`.

## Diagrama de características

Fuente: [`docs/ModelosCaracteristicas.puml`](docs/ModelosCaracteristicas.puml)

![Diagrama](docs/diagrama_caracteristicas.png)

## Pantallas de la aplicación

| Pantalla | Aparece con | Qué muestra |
| --- | --- | --- |
| Libros | Siempre (núcleo) | Biblioteca, detalle de cada libro y las secciones que añaden los plugins. El título es obligatorio: un libro nuevo que se deja sin título se descarta y uno que ya existía recupera su título anterior. |
| Categorías | F3 | Crear, renombrar y borrar categorías de toda la biblioteca. |
| Temporizador | O4 | Cronómetro de la sesión de lectura. |
| Estadísticas / Reto y métricas | F5 y/o O6 | `StatsView` (F5), el reto anual (O6) o los dos juntos (`ReadingInsightsView`). Con F3, desglose por categoría (`CategoryStatsSection`). |
| Actividad | O9 | Calendario de días con lectura y racha. |
| Ajustes | Siempre (núcleo) | Persistencia (JSON o SwiftData) y el interruptor de cada plugin, agrupados por apartado (`PluginCategory`). |

Al arrancar se muestra `SplashScreenView` (el búho de ReadIt) durante un par de segundos; se puede saltar con un clic. Las pantallas que componen dos características (`ReadingInsightsView`, `CategoryStatsSection`) están en `Application/`, para que ningún plugin dependa de otro.

## Diagrama de clases del sistema de plugins

Arquitectura de plugins de las sesiones 7 y 8. Las vistas del núcleo solo dependen de `PluginRegistry`; `ReadItApp` es el único sitio que nombra cada plugin.

Fuente: [`docs/DiagramaClasesPlugins.puml`](docs/DiagramaClasesPlugins.puml)

![Diagrama de clases de plugins](docs/diagrama_clases_plugins.png)

| Protocolo | Patrón | Para qué |
|---|---|---|
| `FeaturePlugin` | — | Base de todos: el nombre del plugin |
| `DataPlugin` | Observer | Datos propios por libro; el registro le avisa al borrar un libro |
| `ViewPlugin` | Strategy | Vistas en la fila, el detalle y Ajustes |
| `BookListPlugin` | Strategy | Cabecera de la lista y filtros/ordenación de libros |
| `PluginRegistry` | Singleton + Registry | Guarda los plugins y responde a cada punto de extensión |
| `PluginCategory` | — | Apartado de Ajustes en el que sale cada plugin (se indica al registrarlo) |

### Los 14 plugins

| Plugin (clase) | Feature | Responsable | Data | View | List | Apartado en Ajustes |
|---|---|---|:-:|:-:|:-:|---|
| `ProgressViewModel` | F1 Progreso | Jesús | ✓ | ✓ | | Ficha del libro |
| `NotesViewModel` | F2 Notas y citas | Carmen | ✓ | ✓ | | Ficha del libro |
| `CategoriesViewModel` | F3 Categorías | Sergio | ✓ | ✓ | ✓ | Biblioteca y filtros |
| `RatingsViewModel` | F4 Valoraciones | Adrián | ✓ | ✓ | | Ficha del libro |
| `StatsViewModel` | F5 Estadísticas | Marian | ✓ | ✓ | | Hábito y métricas |
| `PriorityViewModel` | O1 Prioridades | Carmen | ✓ | ✓ | | Biblioteca y filtros |
| `DueDateViewModel` | O2 Fecha objetivo | Adrián | ✓ | ✓ | | Planificación |
| `RemindersViewModel` | O3 Recordatorios | Adrián | | ✓ | ✓ | Planificación |
| `ReadingTimerViewModel` | O4 Temporizador | Jesús | | ✓ | | Hábito y métricas |
| `AnnualChallengeViewModel` | O6 Reto anual | Marian | ✓ | ✓ | | Hábito y métricas |
| `WishlistViewModel` | O7 Lista de deseos | Carmen | ✓ | ✓ | ✓ | Biblioteca y filtros |
| `ContentAlertsViewModel` | O8 Alertas de contenido | Sergio | ✓ | ✓ | | Ficha del libro |
| `ActivityLogViewModel` | O9 Registro de actividad | Marian | ✓ | ✓ | | Hábito y métricas |
| `BookSearchSortViewModel` | O10 Búsqueda y orden | Sergio | | ✓ | ✓ | Biblioteca y filtros |

O5 (Persistencia JSON XOR SwiftData) no es un plugin: es el `StorageProvider` del núcleo. Todos los datos se guardan en `Application Support/ReadIt/` (`AppDataDirectory`).

## Pruebas automáticas y vistas previas (Sesión 10)

Las pruebas usan **Swift Testing** (`import Testing`, `@Suite`, `@Test`, `#expect`) y están en el target `ReadItTests`, el mismo en Xcode y en `Package.swift`. Las pruebas de cada característica van dentro de su `#if`, así que cada producto pasa solo las suyas.

| Fichero | Qué prueba |
| --- | --- |
| `BookTests.swift` | Modelo `Book` y `ReadingState`, también la lectura de JSON antiguos |
| `BookListViewModelTests.swift` | Alta, edición, borrado, cambio de estado, carga, guardado y título obligatorio |
| `PersistenceAndConfigTests.swift` | `JSONStorageProvider` en una carpeta temporal y `AppConfig` |
| `PluginIntegrationTests.swift` | Borrado en cascada: cada `DataPlugin` limpia sus datos al borrar un libro |
| `FeatureTests.swift` | Lógica propia de cada característica (una suite por característica) |
| `TestDoubles.swift` | Dobles de prueba: `SpyStorageProvider` y un plugin espía |

Cómo ejecutarlas:

| Dónde | Comando |
| --- | --- |
| Xcode (macOS) | Esquema `ReadIt Premium` y **⌘U** |
| Linux / Windows, producto Base | `swift test` (23 pruebas) |
| Linux / Windows, producto Premium | `swift test --traits Premium` (54 pruebas en 19 suites) |

Cada característica tiene **vistas previas** (`#Preview`) con datos de ejemplo en memoria (`MockStorageProvider.exampleBooks`), sin tocar los ficheros de la app. En Xcode se ven en el canvas (**⌥⌘↩**). En Linux y Windows, `#Preview` no muestra nada, pero se compila igual, así que el CI comprueba que las vistas previas no se rompen.

El workflow `productos.yml` pasa las pruebas antes de compilar cada producto: si alguna falla, ese job se pone en rojo y la PR no se puede fusionar en `main`. En cada PR deja un comentario con el resultado y los paquetes, y avisa en Discord (en rojo si algún job falla, se cancela o GitHub lo abandona).

## Flujo de trabajo con Git

- Cada cambio se hace en una rama `feature/...` que sale de `develop` y vuelve a `develop` con una PR y un merge `--no-ff`.
- `main` está protegida: solo se fusiona `develop` mediante una PR con una aprobación y los checks en verde.
- Cada versión se etiqueta en `main` (`v1.0.0`, `v1.1.0`...) y el workflow publica la release con los 9 paquetes. Después, `main` se fusiona de vuelta en `develop`.

## Limitaciones conocidas

- **Linux (GTK 4):** al cambiar un dato que la vista observa, SwiftOpenUI reconstruye la pantalla entera y el scroll vuelve arriba. Es una limitación de la librería, no de ReadIt; en macOS, iOS y Windows no pasa.
- **Linux y Windows:** las vistas de plugin que se muestran dentro de tarjetas se escriben como funciones del ViewModel que devuelven una `DetailSection` (no como `struct View` con `@State`), porque SwiftOpenUI les daría un contenedor propio demasiado estrecho.
