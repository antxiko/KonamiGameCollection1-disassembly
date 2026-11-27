# Por dentro

## Rehacer los discos

Los discos no se distribuyen. Con las imágenes propias en disk/vol1_d1.dsk (sha1 e4f74b4d895feaa0d4042fdc10415b5ff405c022) y disk/vol1_d2.dsk (sha1 906f91a8e86dfaf2d2321c27b5b5565b4a67c090):

    make listado DISCO=vol1_d1    # los 15 listados del disco 1, desde las notas
    make verify DISCO=vol1_d1     # reensambla cada módulo y rehace vol1_d1.dsk entero: sha1 OK
    make listado DISCO=vol1_d2    # los 4 del disco 2
    make verify DISCO=vol1_d2     # y vol1_d2.dsk: sha1 OK
    make test                     # los tests

`make verify` rehace los **244.224 bytes** del disco 1 y los **32.256** del disco 2 desde los listados, y el resto de sectores tal como están, hasta dar el sha1 de cada disco.

## Los mapas de sectores

El cargador del disco 1 se ha ejecutado (tools/kgc_run.py): el arranque, el menú y la carga de cada juego, con cartucho SCC y sin él. Así se sabe quién lee cada sector (tools/mapa.py). En el disco 2, cada sector es del arranque, de la FAT, del directorio o del fichero que lo ocupa (tools/fat.py). En ninguno de los dos queda un sector con datos sin dueño.

| Disco | Sectores | Qué es | Dónde se carga |
|---|---|---|---|
| 1 | 0x000 | arranque | 0xC000 |
| 1 | 0x001-0x008 | cargador: menú, protección, cargas, sonido del menú | 0xC100 |
| 1 | 0x00E | la protección ("HPR-0006") | 0x8000 |
| 1 | 0x00F-0x01F | restos de MSX-DOS 1.03; no los lee nadie | — |
| 1 | 0x020-0x02F | gráficos del título y del menú | 0xA000 |
| 1 | 0x040-0x07F | Knightmare | 0x4000 |
| 1 | 0x080-0x09F | Antarctic Adventure | 0x4000 |
| 1 | 0x0A0-0x0BF | Yie Ar Kung-Fu | 0x4000 |
| 1 | 0x0C0-0x0FF | Yie Ar Kung-Fu II | 0x4000 |
| 1 | 0x140-0x23F | las cuatro imágenes SCC, 64 sectores cada una | RAM del cartucho SCC |
| 1 | 0x300-0x303 | los cuatro ganchos | 0xC800 |
| 2 | 0x000 | arranque de MSX-DOS | 0xC000 |
| 2 | 0x001-0x006 | las dos FAT | — |
| 2 | 0x007-0x00D | el directorio | — |
| 2 | 0x00E-0x059 | DATA1 | por registros |
| 2 | 0x05A-0x0A5 | DATA2 | por registros |
| 2 | 0x0A6-0x0CD | KING.USR | 0x8000 |
| 2 | 0x0CE-0x0D9 | GAME.USR | 0xB92D |
| 2 | 0x0DA-0x0E3 | EDIT.USR | 0xB92D |
| 2 | 0x0E4-0x0E9 | AUTOEXEC.BAS, WORK.DAT y EDATA0 | — |

## Los 19 módulos

Los ficheros del disco 2 son módulos de sectores enteros: empiezan en su primer cluster y su origen es el de carga menos 7, así que la cabecera de BLOAD sale como datos y el código cae en su sitio. Lo que queda detrás del final de cada fichero, en su último sector, también está descrito.

| Disco | Módulo | Sectores | Bytes | Código | Instrucciones | Comentadas |
|---|---|---|---|---|---|---|
| disco 1 | arranque | 0x000 | 512 | 64 | 26 | 65,4 % |
| disco 1 | cargador | 0x001-0x008 | 4.096 | 2.505 | 1.290 | 60,0 % |
| disco 1 | graficos | 0x020-0x02F | 8.192 | 75 | 26 | 92,3 % |
| disco 1 | gancho_j0 (Knightmare) | 0x300 | 512 | 256 | 129 | 47,3 % |
| disco 1 | gancho_j1 (Antarctic) | 0x301 | 512 | 224 | 107 | 57,0 % |
| disco 1 | gancho_j2 (Yie Ar) | 0x302 | 512 | 191 | 91 | 52,7 % |
| disco 1 | gancho_j3 (Yie Ar II) | 0x303 | 512 | 246 | 125 | 48,8 % |
| disco 1 | scc_j0 | 0x140-0x17F | 32.768 | 4.899 | 2.364 | 49,3 % |
| disco 1 | scc_j1 | 0x180-0x1BF | 32.768 | 4.678 | 2.246 | 48,3 % |
| disco 1 | scc_j2 | 0x1C0-0x1FF | 32.768 | 4.800 | 2.309 | 48,4 % |
| disco 1 | scc_j3 | 0x200-0x23F | 32.768 | 5.010 | 2.422 | 48,5 % |
| disco 1 | juego_j0 (Knightmare) | 0x040-0x07F | 32.768 | 15.114 | 7.452 | 24,3 % |
| disco 1 | juego_j1 (Antarctic Adventure) | 0x080-0x09F | 16.384 | 5.809 | 3.069 | 24,6 % |
| disco 1 | juego_j2 (Yie Ar Kung-Fu) | 0x0A0-0x0BF | 16.384 | 7.452 | 3.919 | 43,3 % |
| disco 1 | juego_j3 (Yie Ar Kung-Fu II) | 0x0C0-0x0FF | 32.768 | 13.502 | 7.050 | 41,6 % |
| disco 2 | arranque | 0x000 | 512 | 78 | 31 | 74,2 % |
| disco 2 | king | 0x0A6-0x0CD | 20.480 | 12.052 | 6.521 | 42,2 % |
| disco 2 | game | 0x0CE-0x0D9 | 6.144 | 2.644 | 1.358 | 40,5 % |
| disco 2 | edit | 0x0DA-0x0E3 | 5.120 | 3.367 | 1.866 | 44,8 % |
| **total** | | | **276.480** | **82.966** | **42.401** | **40,0 %** |

Los módulos nuevos (arranque, cargador, gráficos, ganchos, imágenes SCC y los tres ficheros de código del disco 2) llegan al 40 % o más, sin rutinas flojas, y no queda ningún tramo de datos sin identificar. Cada juego del disco 1 hereda los comentarios del desensamblado de su cartucho, que ya es de la serie, y su densidad no baja de la del cartucho menos un punto (tests/test_cambios.py).

## Cómo se hizo

- **Ejecutar para saber qué es código**: tools/cobertura.py ejecuta el cargador del disco 1 y deja las direcciones por las que pasa. tools/traza.py traza desde ahí, desde las entradas que dan los ganchos y, en los juegos, desde el trazado del cartucho llevado al disco. Las tablas que van detrás de cada `call` a una despachadora se toman con el número de entradas que tienen en el cartucho.
- **Los juegos contra su cartucho**: tools/diferencias.py empareja la imagen con la ROM buscando cada tramo en cualquier sitio; tools/clasifica_cambios.py y tools/comenta_cambios.py ponen a cada cambio su "DISCO:"; tools/hereda_juego.py, tools/hereda_datos.py y tools/hereda_tramos.py llevan los comentarios y los bloques de datos del cartucho; tools/tablas_de_saltos.py describe las tablas de saltos que quedan.
- **King's Valley**: tools/hereda_por_desplazamiento.py lleva los comentarios del desensamblado del cartucho a KING.USR, bloque a bloque; tools/game_de_king.py copia a GAME.USR las notas de la cola de KING.USR, después de comprobar que los bytes son los mismos.
- **Ejecutar el disco 2**: tools/king_run.py carga KING.USR como lo deja BLOAD, con una BDOS de ficheros mínima sobre el disco (tools/fat.py) y la interrupción de cada cuadro como la hace la BIOS (guardando todos los registros). tools/king_pantallas.py lo lleva por las mismas teclas que openMSX.
- **Cotejos con openMSX**: tools/omsx_pantallas.tcl y tools/omsx_disco_b.tcl (disco 1) y tools/omsx_vuelca.tcl (disco 2) vuelcan la memoria de vídeo por puntos de ruptura del programa, con las teclas sincronizadas con el programa y no con el reloj; tools/omsx_scc.tcl con tools/coteja_scc.py comparan cada escritura en el SCC.
