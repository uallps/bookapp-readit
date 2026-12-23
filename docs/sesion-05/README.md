# Sesión 5 · De la lista al detalle (y vuelta)

Desde la lista se entra a la ficha de un libro, se cambia lo que haga falta y, al volver, la lista ya lo refleja. No hace falta recargar nada: la lista y el detalle comparten el mismo `BookListViewModel`.

## Lo que se ve

**Detalle tras editar**: se ha cambiado el título y el estado de lectura de un libro.

![Detalle editado](capturas/detalle-editado.png)

**La lista al volver**: el libro aparece con el título y el estado nuevos.

![Lista tras editar](capturas/lista-tras-editar.png)

**Borrar también funciona**: el libro desaparece de la lista.

![Lista tras borrar](capturas/lista-tras-borrar.png)

## Ramas

Trabajamos con Git Flow: `main` solo recibe versiones, `develop` integra, y cada tarea va en su `feature/…`, que se une a `develop` con `merge --no-ff` para que quede la burbuja en el historial. Las ramas no se borran, así se ve quién hizo qué.

| | |
|---|---|
| ![git log 1](capturas/git-log-graph-1.png) | ![git log 2](capturas/git-log-graph-2.png) |
| ![git log 3](capturas/git-log-graph-3.png) | Salida completa en texto: [`git-log-graph.txt`](git-log-graph.txt) |

El [`.gitignore`](../../.gitignore) deja fuera lo que se genera al compilar (`.build/`, `DerivedData/`, `xcuserdata/`, `.swiftpm/`), así que en el repositorio solo hay código y recursos.

## Pruébalo tú

```bash
swift run ReadIt
```
```powershell
git log --oneline --graph --all
```

## Dónde está en el código

- [`BookListView.swift`](../../ReadIt/Core/Views/BookListView.swift): lista y navegación al detalle.
- [`BookDetailView.swift`](../../ReadIt/Core/Views/BookDetailView.swift): edición del título, autor y estado.
- [`BookListViewModel.swift`](../../ReadIt/Core/ViewModels/BookListViewModel.swift): añadir, editar y borrar. Si al salir un libro se queda sin título, recupera el anterior.
