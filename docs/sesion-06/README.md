# Sesión 6 · Lo que eliges se queda

Los libros y los interruptores de Ajustes se guardan en disco. Cerrar la app no borra nada, y una característica apagada sigue apagada al volver a abrirla. Todo con el producto **Común**.

## Lo que se ve, en orden

| Paso | Captura |
|---|---|
| 1 · Progreso encendido: la lista enseña el 50 % | ![](capturas/1-lista-con-progreso.png) |
| 2 · En Ajustes apagamos **solo** Progreso (4 de 5 activas) | ![](capturas/2-ajustes-progreso-apagado.png) |
| 3 · Cerramos y abrimos la app: los libros siguen y la barra no está | ![](capturas/3-lista-tras-reiniciar.png) |
| 4 · Ajustes sigue en 4 / 5 con Progreso apagado | ![](capturas/4-ajustes-tras-reiniciar.png) |

En el paso 3 aparece el filtro «Todas» encima de la lista: es de Categorías, que sigue encendida. Cada plugin se enciende y se apaga por separado.

## Cómo está hecho

- **Ajustes**: `AppConfig` guarda cada interruptor en `UserDefaults` en cuanto cambia (`didSet`). Al arrancar, los lee de vuelta.
- **Libros**: pasan por el protocolo `StorageProvider`. En Linux y Windows los guarda `JSONStorageProvider` en `~/.local/share/ReadIt/books.json`.
- **Sin disco, para pruebas y vistas previas**: `MockStorageProvider` cumple el mismo protocolo pero trabaja en memoria. Lo usan las `#Preview` de la lista y las pruebas del ViewModel.

## Pruébalo tú

```bash
swift run --traits Comun ReadIt
# Ajustes → apaga Progreso → cierra la ventana → vuelve a lanzar el mismo comando
```

## Dónde está en el código

- [`AppConfig.swift`](../../ReadIt/Application/AppConfig.swift)
- [`SettingsView.swift`](../../ReadIt/Features/Settings/Views/SettingsView.swift)
- [`StorageProvider.swift`](../../ReadIt/Infrastructure/Persistence/StorageProvider.swift), [`JSONStorageProvider.swift`](../../ReadIt/Infrastructure/Persistence/JSONStorageProvider.swift), [`MockStorageProvider.swift`](../../ReadIt/Infrastructure/Persistence/MockStorageProvider.swift)
