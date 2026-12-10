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

El workflow [`productos.yml`](.github/workflows/productos.yml) compila los tres productos en macOS, Linux y Windows (9 jobs), guarda un paquete y una captura de cada uno, publica una release al etiquetar `v*` y avisa en Discord. (`ReadIt Prioridades` es el producto de la sesión 4; se mantiene para el workflow `ci.yml`.)

## Diagrama de caracterisiticas

![Diagrama](docs/diagrama_caracteristicas.png)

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

### Los 14 plugins

| Plugin (clase) | Feature | Responsable | Data | View | List |
|---|---|---|:-:|:-:|:-:|
| `ProgressViewModel` | F1 Progreso | Jesús | ✓ | ✓ | |
| `NotesViewModel` | F2 Notas y citas | Carmen | ✓ | ✓ | |
| `CategoriesViewModel` | F3 Categorías | Sergio | ✓ | ✓ | ✓ |
| `RatingsViewModel` | F4 Valoraciones | Adrián | ✓ | ✓ | |
| `StatsViewModel` | F5 Estadísticas | Marian | ✓ | ✓ | |
| `PriorityViewModel` | O1 Prioridades | Carmen | ✓ | ✓ | |
| `DueDateViewModel` | O2 Fecha objetivo | Adrián | ✓ | ✓ | |
| `RemindersViewModel` | O3 Recordatorios | Adrián | | ✓ | ✓ |
| `ReadingTimerViewModel` | O4 Temporizador | Jesús | | ✓ | |
| `AnnualChallengeViewModel` | O6 Reto anual | Marian | ✓ | ✓ | |
| `WishlistViewModel` | O7 Lista de deseos | Carmen | ✓ | ✓ | ✓ |
| `ContentAlertsViewModel` | O8 Alertas de contenido | Sergio | ✓ | ✓ | |
| `ActivityLogViewModel` | O9 Registro de actividad | Marian | ✓ | ✓ | |
| `BookSearchSortViewModel` | O10 Búsqueda y orden | Sergio | | ✓ | ✓ |

O5 (Persistencia JSON XOR SwiftData) no es un plugin: es el `StorageProvider` del núcleo. Todos los datos se guardan en `Application Support/ReadIt/` (`AppDataDirectory`).
