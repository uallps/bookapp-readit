# Sesión 4 · Dos productos, un solo código

ReadIT se compila en varias versiones a partir del mismo código. La diferencia la ponen los *traits* del paquete. Aquí comparamos el producto sin extras con el que lleva **Progreso de lectura (F1)**.

## Lo que se ve

**Producto Base**: solo la lista de libros con su estado. No hay nada de progreso, porque ese código ni siquiera se compila.

![Producto Base](capturas/base.png)

**Producto con Progreso**: el mismo libro muestra ahora la barra y «331 de 662 págs». El núcleo (`Book`, la lista y el detalle) no ha cambiado. Lo que aparece lo añade el plugin.

![Producto con Progreso](capturas/progreso.png)

**Extra: progreso con un total que no tiene sentido.** Si se escriben más páginas leídas que el total, la app no inventa un porcentaje: avisa en rojo y muestra «–». Lo añadimos después de ver un «200 %» en una prueba.

![Total no válido](capturas/progreso-total-invalido.png)

## En pocas palabras

El código de Progreso está entre `#if Progreso … #endif`. Con `swift run ReadIt` se compila sin él y con `--traits Progreso` se compila con él. No hay dos copias del proyecto ni ramas distintas por producto: el mismo `git clone` da los dos programas, y en Xcode cada producto es un *target* con sus *Active Compilation Conditions*.

## Pruébalo tú

```bash
swift run ReadIt                     # Base
swift run --traits Progreso ReadIt   # Base + F1
```
Progreso viene apagado por defecto: actívalo en **Ajustes**.

## Dónde está en el código

- [`Package.swift`](../../Package.swift): declaración de los traits.
- [`ReadIt/Features/Progreso/`](../../ReadIt/Features/Progreso/): modelo, almacenamiento y vistas de F1.
- [`ReadIt/Core/Models/Book.swift`](../../ReadIt/Core/Models/Book.swift): el modelo del núcleo, que no sabe nada de progreso.
