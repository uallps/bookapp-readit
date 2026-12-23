# Sesión 10 · Nada entra en main sin pasar las pruebas

`main` está protegida: hace falta una PR, una aprobación y los **9 trabajos** de productos en verde. Cada trabajo ejecuta las pruebas **antes** de compilar, así que una prueba rota para la PR.

## Una PR que sí entra: #15 (Release v1.1.0)

<https://github.com/uallps/bookapp-readit/pull/15>

El bot comenta la PR con el resultado por sistema y un enlace de descarga para cada paquete.

![Comentario de la PR #15](capturas/1-pr15-comentario.png)

Los 9 trabajos en verde. En cada uno, *Pruebas* va antes que *Compilar*:

![Checks de la PR #15](capturas/2-pr15-checks.png)

## Una PR que no entra: #11

<https://github.com/uallps/bookapp-readit/pull/11>: la hicimos a propósito con una prueba rota.

| El bot avisa: ✗ en los tres sistemas y ningún paquete | Las pruebas fallan en los 9 trabajos |
|---|---|
| ![](capturas/3-pr11-comentario-rojo.png) | ![](capturas/4-pr11-checks-rojos.png) |

GitHub no deja fusionarla, y la cerramos sin unirla.

## Las pruebas en local

**82 pruebas en 22 grupos**, todas en verde, con Swift Testing (`@Suite`, `@Test`, `#expect`) y el producto Premium:

![swift test](capturas/5-swift-test-premium.png)

Salida completa: [`swift-test-premium.txt`](swift-test-premium.txt)

| Fichero | Qué prueba |
|---|---|
| `BookTests.swift` | El modelo `Book`, los estados y la lectura de JSON antiguos |
| `BookListViewModelTests.swift` | Añadir, editar y borrar; carga y guardado con un almacenamiento falso |
| `PersistenceAndConfigTests.swift` | `JSONStorageProvider` en una carpeta temporal; `AppConfig` |
| `FeatureTests.swift` | La lógica de cada característica (F1–F5, O1–O10) |
| `PluginIntegrationTests.swift` | Que cada `DataPlugin` limpia lo suyo al borrar un libro |
| `PluginRegistryTests.swift` | El manifiesto de plugins (sesión 11) |
| `ISBNTests.swift`, `OpenLibraryISBNServiceTests.swift` | O11, sin salir a internet (cliente HTTP falso) |

## Xcode

⏳ Pendiente: el navegador de pruebas tras ⌘U y una vista previa (`#Preview`) de cada integrante (máquina virtual con Xcode).

## Pruébalo tú

```bash
swift test --traits Premium
swift test                 # solo lo que entra en Base
```

## Dónde está

- [`ReadItTests/`](../../ReadItTests/)
- [`.github/workflows/productos.yml`](../../.github/workflows/productos.yml): el paso *Pruebas* y el comentario de la PR.
