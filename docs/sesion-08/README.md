# Sesión 8 · Los plugins se dibujan solos

El núcleo no sabe qué plugins existen. La fila, el detalle y Ajustes piden al `PluginRegistry` lo que cada plugin quiera enseñar, y si un plugin está apagado, simplemente no aporta nada. Todo con el producto **Premium**.

## Con todo encendido (15 / 15)

![Ajustes 15 de 15](capturas/3-ajustes-todos.png)

En la **fila** caben a la vez la barra de progreso, la categoría, la prioridad, la alerta (+18), las estrellas y la fecha de vencimiento. Cada etiqueta es de un plugin distinto.

![Fila con todos los plugins](capturas/1-fila-todos.png)

En el **detalle**, cada plugin añade su propia sección debajo de la información del libro:

| | |
|---|---|
| ![Detalle 1](capturas/2-detalle-todos-1.png) | ![Detalle 2](capturas/2-detalle-todos-2.png) |

## Dos encendidos y uno apagado

Dejamos **Progreso** y **Valoraciones** encendidos y **Prioridad** apagada. Reto anual sigue encendido, pero no aporta nada ni a la fila ni al detalle.

![Ajustes con Prioridad apagada](capturas/4-ajustes-dos-on-uno-off.png)

| Fila: barra y estrellas, sin «Alta» | Detalle: solo Progreso y Valoración |
|---|---|
| ![](capturas/5-filas-dos-on.png) | ![](capturas/6-detalles-dos-on.png) |

Apagar un plugin no borra sus datos: al volver a encenderlo, la prioridad «Alta» sigue ahí.

## Diagrama de clases

![Clases del sistema de plugins](capturas/7-diagrama-clases.png)

`FeaturePlugin` es la base. `DataPlugin` (observa los borrados), `ViewPlugin` (aporta fila, detalle y ajustes) y `BookListPlugin` (cabecera y filtros de la lista) son las tres formas de engancharse. La versión editable es [`DiagramaClasesPlugins.puml`](../DiagramaClasesPlugins.puml).

## Pruébalo tú

```bash
swift run --traits Premium ReadIt
```

## Dónde está en el código

- [`ViewPlugin.swift`](../../ReadIt/Infrastructure/Plugins/ViewPlugin.swift), [`BookListPlugin.swift`](../../ReadIt/Infrastructure/Plugins/BookListPlugin.swift), [`PluginRegistry.swift`](../../ReadIt/Infrastructure/Plugins/PluginRegistry.swift)
- [`BookRowView.swift`](../../ReadIt/Core/Views/BookRowView.swift), [`BookDetailView.swift`](../../ReadIt/Core/Views/BookDetailView.swift): los huecos donde entran los plugins.
- Cada plugin, en [`ReadIt/Features/`](../../ReadIt/Features/) (una carpeta por característica).
