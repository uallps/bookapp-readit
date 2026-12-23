# Sesión 9 · Tres productos, tres sistemas, un botón

Cada PR y cada versión pasan por `productos.yml`: **3 productos × 3 sistemas = 9 trabajos**. Cada trabajo prueba, compila, empaqueta y saca una captura de la app. Si se empuja un tag `v*`, además se publica una release con los 9 paquetes, y el resultado se avisa en Discord.

## Los productos

| Producto | Características | Cómo se compila |
|---|---|---|
| **Base** | Solo el núcleo: lista, detalle y persistencia | `swift build` |
| **Común** | F1 Progreso, F2 Notas, F3 Categorías, F4 Valoraciones, F5 Estadísticas | `--traits Comun` |
| **Premium** | Las 5 comunes, las 9 originales y O11 Datos por ISBN | `--traits Premium` |

## La ejecución del tag v1.1.0

Ejecución: <https://github.com/uallps/bookapp-readit/actions/runs/51328499246>

![9 trabajos en verde](capturas/1-ci-verde.png)

![Artefactos](capturas/2-artefactos.png)

## La release

<https://github.com/uallps/bookapp-readit/releases/tag/v1.1.0>: las notas se generan con las PR incluidas, y hay un paquete por producto y sistema.

| | |
|---|---|
| ![Release, notas](capturas/3-release-v1.1.0-1.png) | ![Release, paquetes](capturas/3-release-v1.1.0-2.png) |

## Discord

| Todo bien (release v1.1.0, con la captura de macOS) | Algo falló (PR #11) |
|---|---|
| ![](capturas/4-discord-verde.png) | ![](capturas/5-discord-rojo.png) |

El aviso sale en rojo si **cualquiera** de los trabajos no termina en verde, y eso incluye los cancelados y los abandonados por falta de máquinas de macOS. La URL del webhook está en un *secret* del repositorio, nunca en el código.

## Dónde está

- [`.github/workflows/productos.yml`](../../.github/workflows/productos.yml)
