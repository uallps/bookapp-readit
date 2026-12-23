# Evidencias por sesión

Aquí está, sesión a sesión, la prueba de que cada entrega funciona: capturas sacadas de la app real, salidas de terminal y enlaces a GitHub. Cada carpeta tiene su propio `README.md`, con lo que se ve en cada imagen y los comandos para repetirlo.

| Sesión | De qué va | Estado | Carpeta |
|:---:|---|:---:|---|
| 4 | Un mismo código, dos productos (Base y Progreso) | ✅ | [sesion-04](sesion-04/) |
| 5 | Lista → detalle, edición y Git Flow | ✅ | [sesion-05](sesion-05/) |
| 6 | Ajustes que sobreviven a un reinicio | ✅ | [sesion-06](sesion-06/) |
| 7 | Persistencia (JSON o SwiftData) y datos de cada plugin | ✅ Linux · ⏳ macOS | [sesion-07](sesion-07/) |
| 8 | Plugins de vista: fila, detalle y Ajustes | ✅ | [sesion-08](sesion-08/) |
| 9 | Productos en CI, release y avisos en Discord | ✅ | [sesion-09](sesion-09/) |
| 10 | Pruebas automáticas y PR protegidas | ✅ · ⏳ Xcode | [sesion-10](sesion-10/) |
| 11 | Manifiesto, «requiere» y datos por ISBN | ⏳ | — |

⏳ = falta la parte que solo se puede sacar en un Mac (Xcode y SwiftData), o el trabajo de la sesión 11 que está en curso.

Otros documentos de esta carpeta:
- [`diagrama_caracteristicas.png`](diagrama_caracteristicas.png): modelo de características (fuente: `ModelosCaracteristicas.puml`).
- [`diagrama_clases_plugins.png`](diagrama_clases_plugins.png): clases del sistema de plugins (fuente: `DiagramaClasesPlugins.puml`).
- [`Informe ReadIT.pdf`](Informe%20ReadIT.pdf): informe inicial del equipo.

Todas las capturas de Linux se han hecho en WSL con `swift run --traits <producto> ReadIt`. Los datos de la app se guardan en `~/.local/share/ReadIt/`.
