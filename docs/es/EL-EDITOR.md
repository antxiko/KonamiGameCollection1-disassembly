# King's Valley y su editor

La quinta entrada del menú del disco 1, 秘蔵版・王家の谷 (*Hizōban Ōke no Tani*, "El valle de los reyes, edición secreta"), pide el disco 2. Ese disco es de otra clase: tiene **sistema de ficheros** (FAT de MSX-DOS) y arranca con el Disk BASIC.

| Fichero | Bytes | Qué es |
|---|---|---|
| AUTOEXEC.BAS | 21 | una línea: `10 BLOAD "king.usr",R` |
| KING.USR | 20.192 | el juego: se carga en 0x8000-0xCED7 y arranca en 0x801F |
| GAME.USR | 5.554 | la parte del juego que va en 0xB92D-0xCED7 |
| EDIT.USR | 4.123 | el editor, que se carga en el mismo sitio, 0xB92D-0xC940 |
| DATA1 | 38.474 | las fases 1 a 29 |
| DATA2 | 38.161 | las fases 30 a 60 |
| WORK.DAT | 71 | la lista de las fases cambiadas con el editor (vacía) |
| EDATA0 | 816 | una fase guardada con el editor |

Todos los ficheros de código empiezan con la cabecera de BLOAD (0xFE, inicio, fin, ejecución), y los tres se han desensamblado enteros. Rehechos desde los listados, dan el disco byte a byte.

## KING.USR: el motor de King's Valley

KING.USR es **el motor del cartucho de King's Valley**, en bloques corridos a otras direcciones y con la memoria de trabajo en otro sitio. Se ha comentado heredando del desensamblado del cartucho, bloque a bloque, con las instrucciones casadas una a una (tools/hereda_por_desplazamiento.py), y lo nuevo a mano. Al arrancar abre DATA1 y DATA2, pone su propia interrupción en H.KEYI (0x8160) y ya todo lo hace la interrupción.

![MODE SELECT](../imagenes/vol1_d2_titulo.png)

*(Ejecutado aquí con tools/king_run.py, que añade al Z80 una BDOS de ficheros mínima, y pintado con tools/pantallas.py. La memoria de vídeo es idéntica byte a byte a la de openMSX en el mismo punto del programa.)*

En el título se elige **GAME** o **EDIT** con arriba y abajo, y se empieza con el espacio. KING.USR carga entonces GAME.USR o EDIT.USR en 0xB92D, encima de su propia cola. Los dos empiezan con la misma tabla de saltos: siete entradas en GAME.USR y diez en EDIT.USR. KING.USR siempre llama por esa tabla, sea cual sea el fichero que hay cargado.

**GAME.USR es la cola de KING.USR byte a byte**: de 0xB92D a 0xCED7 los dos ficheros son iguales (lo comprueba tools/game_de_king.py antes de copiar las notas de uno al otro). Volver del editor al juego es volver a cargar ese trozo.

## Las fases

Cada fase se lee de DATA1 (de la 1 a la 29) o de DATA2 (de la 30 a la 60, restando 29): en la cabecera del fichero, la entrada (fase − 1) × 4 + 2 da dónde empieza. Antes de mirar ahí, carga_la_fase (0xB94B) busca el número de la fase en la lista de WORK.DAT. Si está, la fase sale de su fichero **GAMEnn.DAT**, el que hace el editor.

Después de las fases 15, 30 y 45 sale la pantalla **KEYWORD** con una palabra clave: CRYSTAL BALL, NILE RIVER y KING SHIP. Con Ctrl+K se abre una entrada de texto. Esas claves llevan a las fases 16, 31 y 46, y hay una cuarta que no sale en ninguna pantalla (ver [Curiosidades](CURIOSIDADES.html)).

## El editor

![El menú del editor](../imagenes/vol1_d2_editor.png)

EDIT.USR funciona por estados (0xDC80), un paso por cuadro:

| Tecla | Qué hace |
|---|---|
| F1 | vuelve al menú de caracteres |
| arriba, abajo | eligen en el menú |
| F3 | coge lo elegido y pasa a ponerlo en la sala |
| cursores y espacio | mueven el cursor por la sala y ponen el carácter |
| F2 | ARE YOU SURE TO CLEAR DATA: con el espacio, la sala vacía |
| F4 | monta la fase y la prueba en el juego (tarea 3 de KING.USR) |
| F5 | CHANGE THE PYRAMID: guarda la sala como una de las 60 fases |
| Q | sale del editor |

Lo que se pone en la sala: NULL (borra), WALL, dos escaleras (STEPS, una hacia cada lado, que se dibujan con sprites peldaño a peldaño hasta dar con el suelo), SWORD, PICK, hasta tres enemigos (ENEMY, y ENEMY DELETE para quitarlos), seis cristales y la puerta de salida (CLEAR DOOR).

![La sala vacía](../imagenes/vol1_d2_sala.png)

La sala vacía es el mapa de 0xC338, en RLE: paredes en los dos bordes y el suelo. Con F4, el estado 9 (0xBEEC) recorre el mapa y monta la fase en el mismo formato que los ficheros de fases: las cuatro entradas con la puerta, los enemigos, los cristales (hasta 10), las espadas (hasta 6) y los picos (hasta 15).

## Guardar

Hay dos maneras:

- **SAVE OR LOAD** (la última elección del menú): S guarda y L carga, en los ficheros EDATA0 a EDATA9 (la cifra se teclea). Cada uno lleva 0x30 bytes del estado del editor y los 0x300 del mapa: 816 bytes, como el EDATA0 del disco.
- **CHANGE THE PYRAMID** (F5): se elige un número de 01 a 60 y con RETURN la sala se guarda como GAMEnn.DAT (0x900 bytes del mapa de juego y 0x100 de elementos) y el número se apunta en WORK.DAT. Si ya estaba, sale ALREADY CHANGED; con F3 se borra la fase cambiada y se quita de la lista.

Para escribir, EDIT.USR usa dos rutinas de KING.USR que el propio KING.USR nunca llama: crea_fichero (0x9648) y escribe_bloque (0x9672).

El disco trae guardado un EDATA0. Cargado con el propio editor (SAVE OR LOAD, L, RETURN):

![La fase de EDATA0](../imagenes/vol1_d2_edata0.png)

Las dos paredes y el suelo, un cristal (el 5), una espada y un pico. La memoria de vídeo es idéntica a la de openMSX después de las mismas teclas.
