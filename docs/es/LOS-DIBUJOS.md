# Los dibujos

Todos los gráficos que los discos añaden a los juegos, con el sitio donde están y la rutina que los pone en pantalla. Los de dentro de cada juego que no cambian respecto a su cartucho están en el desensamblado de ese cartucho.

Las imágenes salen de **ejecutar el disco** (tools/kgc_run.py para el disco 1, tools/king_run.py para el disco 2) y pintar la memoria de vídeo resultante (tools/pantallas.py). Cada una se ha comparado byte a byte con la memoria de vídeo de openMSX en el mismo punto del programa (tools/omsx_pantallas.tcl y tools/omsx_vuelca.tcl). Son idénticas, salvo los atributos de los sprites de la flecha del menú del disco 1 (24 bytes, que el menú mueve de un cuadro a otro) y un byte de los menús del editor: el color del cursor, que parpadea.

## Las pantallas

| Pantalla | Imagen |
|---|---|
| Disco 1: la portada, el logotipo de Konami línea a línea | ![Portada](../imagenes/vol1_d1_portada.gif) |
| Disco 1: el título | ![Título](../imagenes/vol1_d1_titulo.png) |
| Disco 1: el menú | ![Menú](../imagenes/vol1_d1_menu.png) |
| Disco 1: la quinta entrada | ![SET DISK B](../imagenes/vol1_d1_disco_b.png) |
| Disco 2: el título de KING.USR | ![MODE SELECT](../imagenes/vol1_d2_titulo.png) |
| Disco 2: el menú del editor | ![Editor](../imagenes/vol1_d2_editor.png) |
| Disco 2: la sala vacía del editor | ![Sala vacía](../imagenes/vol1_d2_sala.png) |
| Disco 2: la fase de EDATA0, cargada con el editor | ![EDATA0](../imagenes/vol1_d2_edata0.png) |

## La fuente del cargador

Los caracteres 0x10 a 0x3B de los tres tercios: cada letra es su ASCII menos 0x20.

![Fuente](../imagenes/vol1_d1_fuente.png)

## La flecha del menú

Tres sprites de 16x16 en el mismo sitio, de colores 10, 9 y 8 (en el Vol. 2 eran 7, 5 y 4): cada uno por separado y los tres juntos.

![Flecha](../imagenes/vol1_d1_flecha.png)

## Disco 1, con quién los pone

| Dibujo | Dónde | Formato | Quién lo pone | Adónde |
|---|---|---|---|---|
| Logotipo de Konami: patrones | cargador 0xC8A6-0xCA08 | comprimido (rle_vram, con el destino 0x2A00 delante) | portada_pinta (0xC1CB) | caracteres del tercio 1 |
| Logotipo de Konami: colores | cargador 0xCA25-0xCA47 | comprimido por filas (tabla 0xC86E) | descubre_linea (0xC816), una línea cada dos cuadros | tabla de colores |
| Colores sueltos | cargador 0xCA08-0xCA25 (29 bytes) | comprimido (rle_ram) | **nadie**: ningún puntero llega; y medido, con sus 29 bytes cambiados la VRAM sale idéntica en los 421 cuadros de portada, título y menú | — |
| Título: nombres | gráficos 0xA04B-0xA34B | tal cual, 32x24 | pinta_pantalla (0xA000), desde portada_acaba (0xC1F5) | 0x3800 |
| Título: patrones y colores de los tres tercios | gráficos 0xA34B-0xB537 | comprimidos (rle_vram) | pinta_pantalla | 0x2000-0x37FF y 0x0000-0x17FF |
| Menú: patrones y colores | gráficos 0xB537-0xBA6D | comprimidos | pinta_menu (0xC61C) | desde el carácter 1 de los tres tercios |
| Menú: nombres | gráficos 0xBA6D-0xBD6D | tal cual | pinta_menu | 0x3800 |
| Fuente | cargador 0xCE6C-0xCF8E | comprimida (rle_vram) | pinta_fuente (0xCE34), desde disco_b | caracteres 0x10-0x3B de los tres tercios |
| SET DISK B / PUSH SPACE KEY | cargador 0xC740-0xC75E | letras de la fuente | disco_b (0xC72A) | 0x390A y 0x3A08 |
| Flecha: patrones | cargador 0xC66F-0xC6CF | 3 sprites de 16x16 | pinta_menu | patrones de sprite |
| Flecha: atributos | cargador 0xC663-0xC66F | Y 0x30, X 0x26, patrones 0, 4 y 8 | pinta_menu; pon_cursor cambia la Y (tabla 0xC79D: 0x30, 0x48, 0x60, 0x78, 0x90) | 0x3B00, por la interrupción |

Detrás de los gráficos del menú, en 0xBD6D, hay 147 bytes con forma de partitura que nada lee. El último sector del módulo de 0xA000 está sin escribir (0xE5, como lo deja el formateo).

## Disco 2, con quién los pone

KING.USR dibuja con guiones: cada orden repite un byte o copia unos cuantos a la VRAM, y casi todos se pintan tres veces, una por tercio (dibuja_guion_x3_tercios, 0x86E2).

| Dibujo | Dónde | Quién lo pone | Adónde |
|---|---|---|---|
| El nombre "King's Valley" | KING.USR 0x8B65-0x8DCE | 0x84A8 | 0x2480 de los tres tercios |
| Otro guion del título | KING.USR 0x8DCE-0x8DEE | 0x84B4 | 0x0480 de los tres tercios |
| El fondo del título | KING.USR 0x8DEE-0x8E3F | 0x84C1, 23 veces, una fila más abajo cada vez | desde 0x4580 |
| La pantalla entre fases | KING.USR 0xBD6A-0xC005 | pinta_el_mapa (0xBBFB) | 0x25F8, 0x05F8 y su dirección |
| Los cuatro grupos de fases (1-15, 16-30, 31-45, 46-60) | KING.USR 0xC005-0xC345, 13 filas de 16 | pinta_el_grupo (0xBD0E) | la pantalla entre fases |
| Los sprites de manos vacías, cuchillo y pico | KING.USR 0x9DC8-0xA0F0 (los del cartucho, corridos) | 0x9C18, por la tabla de 0x9C2F | patrones de sprite |
| El recuadro de la entrada de claves | KING.USR 0xCE7D-0xCED7, 18x5 | pinta_la_entrada (0xCD22) | 0x3947 |
| El marco del editor | EDIT.USR 0xC2D5 | pinta_el_editor (0xB94D) | su dirección (0x1D00) |
| El enemigo del menú del editor | EDIT.USR 0xC1C4 (Y 0x8C, X 0x0C, patrón 0xB0, color 4) | estado_1_menu (0xB9F8) | el sprite de 0xD8B4 |
| La flecha del menú del editor | EDIT.USR 0xC175, 16 posiciones | estado_1_menu | el sprite de 0xD8B0 |
| La sala vacía | EDIT.USR 0xC338, RLE | copia_rle (0xC0FF) | el mapa de 0xCA80 |
| Cursor, escaleras, puerta y enemigos del editor | patrones 0xA0, 0xB4, 0xB8, 0xA4-0xAC y 0xB0, de KING.USR | los estados 2 a 8 del editor | sprites de 0xD8B0-0xD92F |
