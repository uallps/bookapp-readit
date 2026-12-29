# Sesión 11 · Un producto solo es válido si lleva lo que necesita

Desde esta sesión, la app no crea los plugins a mano: los lee de un **manifiesto** (`PluginManifest`) y se los pide al registro. Cada plugin puede declarar qué otros **requiere**, y el registro los crea en el orden correcto o se niega a arrancar un producto mal montado. La característica nueva, **O11 Datos por ISBN**, es la primera que sale a internet: rellena un libro con los datos de Open Library.

## La restricción, en tres momentos

**O3 Recordatorios requiere O2 Fecha objetivo.** Lo comprobamos en los tres sitios donde puede fallar, y en el [diagrama de características](../diagrama_caracteristicas.png) es la flecha `<<requires>>`.

| Momento | Quién lo para | Qué pasa |
|---|---|---|
| Al configurar el paquete | `Package.swift` | El trait `Recordatorios` enciende `FechaObjetivo` solo (`enabledTraits`). |
| Al compilar | `#error` | Si alguien quita esa línea, o en Xcode pone `Recordatorios` sin `FechaObjetivo`, el producto no compila. |
| Al arrancar | `PluginRegistry.load` | Recordatorios declara `requires: [DueDateViewModel.self]`. Si el manifiesto no lo lleva, el registro lanza `missingRequirement` y no crea nada. |

**Compilar sin Fecha objetivo:** quitamos un momento `enabledTraits` de `Package.swift` y compilamos solo con Recordatorios.

![#error al compilar](capturas/6-error-recordatorios.png)

**Quitar un requerido del manifiesto:** comentamos la línea de `DueDateViewModel` en `PluginManifest.swift`. Falla una sola prueba, y el mensaje dice exactamente qué falta.

![Prueba que falla sin el requerido](capturas/7-test-falla-sin-requerido.png)

Las dos pruebas se deshicieron después: en el repositorio todo está como debe.

## O11 Datos por ISBN

Se escribe un ISBN en el detalle del libro, se pulsa **Buscar** y la app pregunta a Open Library (`/isbn/{isbn}.json`, y `/authors/…` para el nombre del autor). Con **Usar estos datos**, el título y el autor pasan al libro. Lo encontrado se guarda en `isbn-info.json`, así que no hace falta volver a buscarlo.

**Linux**

| Resultado de la búsqueda | Datos aplicados al libro |
|---|---|
| ![](capturas/2-isbn-linux-resultado.png) | ![](capturas/3-isbn-linux-aplicado.png) |

| La fila lleva la etiqueta ISBN | Un ISBN mal escrito no llega a salir a la red |
|---|---|
| ![](capturas/4-isbn-linux-fila.png) | ![](capturas/5-isbn-error.png) |

**Windows**, con el paquete de la PR #22 descargado y abierto en un PC normal:

| Resultado de la búsqueda | Sin wifi: el error se explica, la app no se cae |
|---|---|
| ![](capturas/8-isbn-windows.png) | ![](capturas/9-isbn-sin-red.png) |

**macOS**: ⏳ pendiente (máquina virtual con Xcode).

## Un fallo que solo salía fuera de GitHub

Al abrir en Windows el paquete descargado de Actions, la app se cerraba nada más arrancar: no encontraba la carpeta de recursos de SwiftOpenUI. En CI no se notaba, porque allí encontraba los recursos en la carpeta de compilación de la máquina de GitHub. La causa estaba en `productos.yml`, que no copiaba ninguna carpeta `*.resources` al zip. Ahora las copia desde la carpeta real de compilación, y el trabajo **falla en rojo** si falta alguna.

![La app ya arranca en Windows](capturas/8a-windows-arranca.png)

## La PR y las pruebas

PR #21 (restricción O3 → O2): <https://github.com/uallps/bookapp-readit/pull/21>, con los 9 trabajos en verde.

![Checks de la PR #21](capturas/1-pr-requiere-checks.png)

En local: **84 pruebas en 23 grupos**, todas en verde. Las nuevas de esta sesión son el manifiesto (`PluginRegistryTests`), el servicio de Open Library con un cliente HTTP falso (`OpenLibraryISBNServiceTests`), el plugin de ISBN (`ISBNTests`) y la restricción de Recordatorios.

![swift test](capturas/swift-test-84.png)

Salida completa: [`swift-test-premium.txt`](swift-test-premium.txt)

## Quién hizo qué

| | |
|---|---|
| Jesús | Esqueleto de O11 (trait, permiso de red y contrato), manifiesto y registro con `requires`, arreglo del paquete de Windows |
| Carmen | Plugin O11: ViewModel, almacenamiento, ajuste y pruebas |
| Sergio | Servicio de Open Library: validación del ISBN, cliente HTTP y pruebas sin red |
| Marian | Vista de O11: sección del detalle, etiqueta en la fila y `#Preview` |
| Adrián | Restricción O3 → O2: `requires`, `#error`, pruebas y diagrama |

## Pruébalo tú

```bash
swift run --traits Premium ReadIt          # Ajustes → Datos por ISBN → un libro → 9780140328721
swift test --traits Premium
```

## Dónde está en el código

- [`PluginManifest.swift`](../../ReadIt/Application/PluginManifest.swift): qué plugins lleva cada producto, y el `#error`.
- [`PluginRegistry.swift`](../../ReadIt/Infrastructure/Plugins/PluginRegistry.swift), [`FeaturePlugin.swift`](../../ReadIt/Infrastructure/Plugins/FeaturePlugin.swift), [`PluginContext.swift`](../../ReadIt/Infrastructure/Plugins/PluginContext.swift), [`PluginError.swift`](../../ReadIt/Infrastructure/Plugins/PluginError.swift)
- [`RemindersViewModel.swift`](../../ReadIt/Features/Recordatorios/ViewModels/RemindersViewModel.swift): `requires`.
- [`ReadIt/Features/BusquedaISBN/`](../../ReadIt/Features/BusquedaISBN/): O11 entera (modelo, servicio, almacenamiento, ViewModel y vistas).
- [`.github/workflows/productos.yml`](../../.github/workflows/productos.yml): el empaquetado de Windows.
