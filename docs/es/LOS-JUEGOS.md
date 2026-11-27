# Los juegos

Cada juego del disco 1 se ha comparado con la ROM de su cartucho, el que ya está desensamblado en la serie. tools/diferencias.py busca cada tramo de la imagen del disco en cualquier sitio de la ROM, así que también encuentra el código que Konami cambió de sitio. Lo que no sale de la ROM es un **cambio**. Cada uno está explicado en el listado con una nota "DISCO:", y un test comprueba que no queda ninguno sin explicar (tests/test_cambios.py).

| Juego | Cartucho | Cambios | Bytes | Llamadas al gancho |
|---|---|---|---|---|
| Knightmare | Majyo Densetsu, RC-739 | 291 | 2.232 | 31 |
| Antarctic Adventure | 2.ª versión japonesa, RC-701 | 107 | 1.670 | 9 |
| Yie Ar Kung-Fu | versión difícil, RC-725 | 176 | 1.539 | 14 |
| Yie Ar Kung-Fu II | RC-737 | 277 | 2.572 | 19 |

A diferencia del Vol. 2, aquí los cuatro están **vueltos a ensamblar**: el código es el del cartucho, pero en otro orden y con trozos de más o de menos, así que casi todas las llamadas, saltos y punteros apuntan a otra dirección. La mayoría de los cambios son eso: la misma instrucción que en la ROM con el destino recolocado, comprobado instrucción a instrucción (tools/comenta_cambios.py). Lo demás es lo que el disco hace distinto:

- **El arranque**: la cabecera "AB" del cartucho ya no está, porque el cargador copia el juego a 0x4000 y salta a su entrada.
- **El sonido**: cada orden de sonido del juego va al gancho de 0xC800 en vez de a la rutina del cartucho. Con cartucho SCC, el gancho la manda a la imagen SCC; sin él, a la rutina de la ROM, que sigue dentro del juego.
- **El cartucho SCC**: al empezar, el juego llama al gancho para arrancar la imagen SCC (inicia_scc).

## Knightmare (sectores 0x040-0x07F)

Es el que más se mueve. Su repartidor de escenas (0x4046 en el disco, 0x406C en el cartucho) salta por tablas que van detrás de cada `call`, y la tabla de tablas de 0x756A apunta a dieciséis subtablas de enemigos. Todas están en el disco con sus punteros recolocados y el mismo número de entradas que en el cartucho.

- Las músicas van al gancho por dos puertas: suena (0xC828) y suena_2 (0xC86B).
- Los guiones de música del cartucho, los que suenan por el PSG sin cartucho SCC, cambian en 24 bytes, en cuatro tramos desde 0x4F82.
- 19 bytes en 0x432E que el cartucho no trae: una rutina que repite una copia a VRAM en los tres tercios de la pantalla. Nada la llama.
- Los 170 bytes del final (0xBF56-0xBFFF) son tiras de 0xFF y 0x00 que nada lee.

## Antarctic Adventure (sectores 0x080-0x09F)

Parte de la **segunda versión japonesa**. El tramo que más cambia son 105 bytes en 0x40A9, la rutina de cada cuadro, que llama el gancho. Dos llamadas al gancho ocupan el sitio de un `xor a` (0x5080) y de un `ret` (0x553B) del cartucho. Las tablas de obstáculos y de decorado y los flujos de sonido (528 bytes en 0x7DF0) cambian de sitio y traen bytes distintos.

## Yie Ar Kung-Fu (sectores 0x0A0-0x0BF)

Parte de la **versión difícil** del cartucho (RC-725). El arranque pone el `jp` de su interrupción en H.KEYI. Las músicas (0x88, la del combate, y 0x8A) van al gancho por 0xC829. La tabla de 0x6E8B, con los punteros a las dieciocho poses del oponente, y las dos tablas de despacho por escenario (0x6E25 y 0x6FBB) están recolocadas. Los 121 bytes del final (0x7F87-0x7FFF) tienen forma de código, pero nada los alcanza y saltan fuera de la imagen.

## Yie Ar Kung-Fu II (sectores 0x0C0-0x0FF)

Donde el cartucho lleva su cabecera, el disco pone el principio de su INIT: `di / im 1`. Lo que el cartucho hace luego, buscar su ranura con RSLREG, aquí ya no está. Diecinueve órdenes de sonido van al gancho. Las tablas de escenas y subescenas están recolocadas.

Los 173 bytes del final (0xBF44-0xBFF0) no salen del cartucho y nada los lee: son, **byte a byte, los de 0x7F44-0x7FF0 de la imagen de Knightmare** de este mismo disco. Ver [Curiosidades](CURIOSIDADES.html).
