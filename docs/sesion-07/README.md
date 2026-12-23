# Sesión 7 · Dónde guarda cada uno sus datos

La persistencia es **obligatoria y excluyente**: JSON *o* SwiftData, nunca las dos a la vez. SwiftData solo existe en plataformas de Apple, así que en Linux y Windows la app usa JSON sin preguntar. Además, cada plugin guarda **sus propios** datos en su propio fichero, unidos al libro por su `bookId`, y los limpia cuando ese libro se borra.

El XOR de persistencia está en el [diagrama de características](../diagrama_caracteristicas.png).

## Linux: la app guardando en JSON

![Ficheros JSON en Linux](capturas/linux-json.png)

`books.json` lo escribe el núcleo. Cada `book-*.json` es de un plugin distinto.

## Borrar un libro limpia los datos de todos los plugins

Le dimos a *El nombre del viento* datos en todos los plugins (nota, categoría, estrellas, prioridad, fecha objetivo, deseos y alerta), volcamos los ficheros, borramos el libro y los volvimos a volcar.

| Antes de borrar | |
|---|---|
| ![antes 1](capturas/plugins-antes-1.png) | ![antes 2](capturas/plugins-antes-2.png) |

| Diferencias (`diff antes despues`) | |
|---|---|
| ![diff 1](capturas/plugins-diff-1.png) | ![diff 2](capturas/plugins-diff-2.png) |

En el `diff` solo desaparecen las entradas con el id de ese libro (`2DD31FD6…`). Las del resto de libros se quedan como estaban.

En texto, para leerlo con calma: [`plugins-antes.txt`](plugins-antes.txt) · [`plugins-despues.txt`](plugins-despues.txt) · [`plugins-diff.txt`](plugins-diff.txt)

| Quién | Su fichero |
|---|---|
| Jesús | `book-progress.json` |
| Carmen | `book-notes.json`, `book-priorities.json`, `book-wishlist.json` |
| Sergio | `book-categories.json`, `book-alerts.json` |
| Marian | `book-activity.json`, `annual-challenge.json` |
| Adrián | `book-ratings.json`, `book-due-dates.json` |

El aviso de borrado lo da el núcleo: `PluginRegistry` llama a `willDeleteBook` y `didDeleteBook` de cada `DataPlugin`. La prueba de integración `PluginIntegrationTests.swift` lo comprueba plugin a plugin.

## macOS con SwiftData

⏳ Pendiente: Ajustes con SwiftData elegido, y la lista tras cerrar y abrir la app (máquina virtual con Xcode).

## Pruébalo tú

```bash
swift run --traits Premium ReadIt
# en otra terminal:
cd ~/.local/share/ReadIt && ls -l
```

## Dónde está en el código

- [`StorageFactory.swift`](../../ReadIt/Infrastructure/Persistence/StorageFactory.swift), [`StorageType.swift`](../../ReadIt/Infrastructure/Persistence/StorageType.swift), [`SwiftDataBookStorageProvider.swift`](../../ReadIt/Infrastructure/Persistence/SwiftDataBookStorageProvider.swift)
- [`AppDataDirectory.swift`](../../ReadIt/Infrastructure/Persistence/AppDataDirectory.swift): la carpeta de datos en cada sistema.
- [`DataPlugin.swift`](../../ReadIt/Infrastructure/Plugins/DataPlugin.swift), [`PluginRegistry.swift`](../../ReadIt/Infrastructure/Plugins/PluginRegistry.swift)
