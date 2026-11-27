# El disco 1

*Konami Game Collection Vol. 1* son dos disquetes de 720 KB para MSX, de 1988. El primero trae cuatro juegos que Konami había sacado antes en cartucho: **Knightmare**, **Antarctic Adventure**, **Yie Ar Kung-Fu** y **Yie Ar Kung-Fu II**. El segundo es otra cosa: un King's Valley con fases nuevas y un editor (ver [King's Valley y su editor](EL-EDITOR.html)).

El disco 1 no tiene sistema de ficheros: el sector 0 arranca un cargador propio de Konami, que lee los juegos por números de sector. Es el mismo esquema que el del Vol. 2.

## Cómo arranca

1. El Disk BASIC carga el **sector 0** en 0xC000 y lo ejecuta. Lee los sectores 1 a 8 en 0xC100: el **cargador** (4 KB).
2. El cargador prepara la memoria y el VDP y **busca un cartucho de sonido SCC con RAM** en las cuatro ranuras y sus subranuras. Si lo encuentra, apunta su ranura en 0xD514.
3. Lee el **sector 14** y mira si da error: es la protección del disco. Si no la pasa, la pantalla se queda apagada.
4. Lee los sectores 0x20 a 0x2F en 0xA000: los **gráficos** del título y del menú (8 KB). Desde ahí, todo funciona por la interrupción de cada cuadro.

Los sectores 0x0F a 0x1F guardan restos de MSX-DOS 1.03 (MSXDOS.SYS y COMMAND.COM) del disco del que se partió. Nada los lee.

## La portada y el título

Primero aparece el logotipo de Konami, una línea de color cada dos cuadros. Con el espacio o el disparo se salta al final. El GIF son los cuadros del cargador ejecutado:

![Portada](../imagenes/vol1_d1_portada.gif)

![Título](../imagenes/vol1_d1_titulo.png)

La memoria de vídeo del título, volcada de openMSX en el mismo punto del programa, es **idéntica byte a byte** a la de esta imagen. A diferencia del Vol. 2, el título no tiene ningún texto que parpadee.

## El menú

![Menú](../imagenes/vol1_d1_menu.png)

Patrones, colores y nombres son idénticos a los de openMSX. Solo cambian 24 bytes de los atributos de los sprites de la flecha, que el menú mueve de un cuadro a otro. Arriba y abajo mueven la flecha (del último pasa al primero). Con el espacio, el cargador vuelve a mirar la protección, suena el efecto 2 y, tras 64 cuadros, lee el juego.

Los nombres van en japonés:

| En pantalla | Lectura | El juego |
|---|---|---|
| 魔城伝説 | Majō Densetsu | Knightmare (1986) |
| けっきょく南極大冒険 | Kekkyoku Nankyoku Daibōken | Antarctic Adventure (1984) |
| イー・アル・カンフー | Ī Aru Kanfū | Yie Ar Kung-Fu (1985) |
| イーガー皇帝の逆襲 | Īgā Kōtei no Gyakushū | Yie Ar Kung-Fu II (1985) |
| 秘蔵版・王家の谷 | Hizōban Ōke no Tani | King's Valley, edición secreta (el disco 2) |

## La quinta entrada: el disco 2

La quinta entrada no carga nada. Borra la pantalla, sube la fuente del cargador y escribe dos textos (0xC72A):

![SET DISK B](../imagenes/vol1_d1_disco_b.png)

Con el espacio, el cargador salta a 0x0000: el MSX vuelve a arrancar, y lo hace ya desde el disco que se haya metido. Esta pantalla, sacada siguiendo el mismo camino que en el disco, también es idéntica a la de openMSX.

## Cada juego, en dos versiones

Cada juego está en el disco como **imagen de memoria**: 32 KB (Knightmare y Yie Ar Kung-Fu II) o 16 KB (los otros dos). El cargador la copia en 0x4000, pone un **gancho** de interrupción propio de un sector en 0xC800 y salta al juego.

Si hay cartucho SCC, lee además otra imagen de 32 KB, que escribe en la RAM del cartucho. Esa imagen trae el **motor de sonido SCC con las músicas nuevas**. El juego pide los sonidos al gancho y el gancho los manda al cartucho SCC. Sin cartucho, al motor de la ROM, por el PSG. En este volumen, los cuatro juegos tienen gancho e imagen SCC.

| Juego | Sectores del juego | Gancho | Imagen SCC |
|---|---|---|---|
| Knightmare | 0x040-0x07F (32 KB) | 0x300 | 0x140-0x17F |
| Antarctic Adventure | 0x080-0x09F (16 KB) | 0x301 | 0x180-0x1BF |
| Yie Ar Kung-Fu | 0x0A0-0x0BF (16 KB) | 0x302 | 0x1C0-0x1FF |
| Yie Ar Kung-Fu II | 0x0C0-0x0FF (32 KB) | 0x303 | 0x200-0x23F |

El mapa de sectores sale de ejecutar el disco (tools/mapa.py): cada sector con datos tiene dueño.

Qué cambia en cada juego respecto a su cartucho está en [Los juegos](LOS-JUEGOS.html); las músicas, en [La música](LA-MUSICA.html).
