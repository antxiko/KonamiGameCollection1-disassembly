# La música

Con el **cartucho de sonido SCC con RAM** de Konami enchufado, el disco 1 carga para cada uno de sus cuatro juegos una imagen de 32 KB en la RAM del cartucho. Lleva un motor de sonido para el chip SCC y las músicas nuevas del juego. Sin cartucho, los juegos suenan como en su ROM, por el PSG. El disco 2 (King's Valley) no usa el cartucho SCC.

## Cómo se han grabado

Cada MP3 sale de **ejecutar el motor de la imagen SCC del disco** (tools/musica.py, con tools/motor_musica.py): se le pide la música con el mismo número que pide el juego y se le deja correr cuadro a cuadro, a 60 por segundo. El SCC y el PSG se sintetizan a partir de lo que escribe en cada cuadro.

Ese motor se ha comparado con openMSX y su cartucho SCC+. Una sonda (tools/omsx_scc.tcl) elige el juego en el menú, lo deja correr y apunta cada orden de sonido y cada escritura en los registros del SCC. Al repetir aquí las mismas órdenes salen **362 de 362** escrituras iguales y en el mismo orden con Knightmare, **927 de 927** con Antarctic Adventure (0x8C), **2.677 de 2.677** con Yie Ar Kung-Fu (0x88) y **211 de 211** con Yie Ar Kung-Fu II (0x95). Lo comprueba tests/test_scc_openmsx.py.

Solo hay músicas; los efectos no se publican. El número es el que el juego pasa al gancho de sonido. Dos números que solo se piden sin cartucho (0x95 en Antarctic Adventure y 0x92 en Yie Ar Kung-Fu) no tienen MP3: con el cartucho nunca llegan al motor SCC.

## Knightmare

### 0xA5: un premio (0:02)

La pide 0x676B al sumar los puntos de un premio.

<audio controls preload="none" src="../audio/vol1_d1_knightmare_0xA5.mp3"></audio>

### 0xA8 (0:01)

La piden 0x569B y 0x56EF, al volver los patrones guardados a la VRAM.

<audio controls preload="none" src="../audio/vol1_d1_knightmare_0xA8.mp3"></audio>

### 0xAE: el muñeco muere (0:01)

La pide mata_al_muneco (0x82BC), con los 0x90 cuadros de agonía.

<audio controls preload="none" src="../audio/vol1_d1_knightmare_0xAE.mp3"></audio>

### 0xB1: salto de fase (0:02)

La pide 0x692C cuando avisa a la escena de que hay salto de fase (0xE00D).

<audio controls preload="none" src="../audio/vol1_d1_knightmare_0xB1.mp3"></audio>

### 0xB4: el final (0:13)

La pide escena_final_rotulos (0x5B53).

<audio controls preload="none" src="../audio/vol1_d1_knightmare_0xB4.mp3"></audio>

### 0xB7: un tramo nuevo (0:06)

La piden 0x4101 y 0x5D6C, el paso de tramo.

<audio controls preload="none" src="../audio/vol1_d1_knightmare_0xB7.mp3"></audio>

### 0xBA: GAME OVER (0:05)

La pide 0x416D cuando no quedan vidas.

<audio controls preload="none" src="../audio/vol1_d1_knightmare_0xBA.mp3"></audio>

## Antarctic Adventure

### 0x8C: se acaba el tiempo (0:05)

La pide TIME_OUT_SPRITES (0x4256).

<audio controls preload="none" src="../audio/vol1_d1_antarctic_0x8C.mp3"></audio>

### 0x8F: la llegada a la base (0:05)

La pide META_3_LLEGA (0x42FF).

<audio controls preload="none" src="../audio/vol1_d1_antarctic_0x8F.mp3"></audio>

## Yie Ar Kung-Fu

### 0x88: el combate (1:12)

La melodía del combate: la piden escena_3_arranca_la_musica, escena_4_el_combate, premio y apunta_el_enemigo.

<audio controls preload="none" src="../audio/vol1_d1_yiear_0x88.mp3"></audio>

### 0x8A (0:03)

La pide modo_3_la_caida_si_no_2 (0x47C2).

<audio controls preload="none" src="../audio/vol1_d1_yiear_0x8A.mp3"></audio>

## Yie Ar Kung-Fu II

### 0x93 (0:21)

La piden 0x4155, al montar el marcador, y 0x730E.

<audio controls preload="none" src="../audio/vol1_d1_yiear2_0x93.mp3"></audio>

### 0x95 (0:53)

La piden partida_nueva (0x45DF), 0x5036 y 0x7312.

<audio controls preload="none" src="../audio/vol1_d1_yiear2_0x95.mp3"></audio>

### 0x97: queda poca barra (1:55)

La pide pita_si_queda_poca_barra (0x65DF), una vez.

<audio controls preload="none" src="../audio/vol1_d1_yiear2_0x97.mp3"></audio>

### 0x9F: el título (0:03)

La piden 0x411D y 0x4199.

<audio controls preload="none" src="../audio/vol1_d1_yiear2_0x9F.mp3"></audio>

### 0xA2 (0:03)

La pide 0x41B8, después de mirar si a algún jugador le quedan vidas.

<audio controls preload="none" src="../audio/vol1_d1_yiear2_0xA2.mp3"></audio>
