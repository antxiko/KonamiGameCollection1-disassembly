# The pictures

Every graphic the disks add to the games, with the place where it is and the routine that puts it on screen. Those inside each game that do not change from its cartridge are in that cartridge's disassembly.

The pictures come from **running the disk** (tools/kgc_run.py for disk 1, tools/king_run.py for disk 2) and painting the resulting video memory (tools/pantallas.py). Each one has been compared byte for byte with openMSX's video memory at the same point of the program (tools/omsx_pantallas.tcl and tools/omsx_vuelca.tcl). They are identical, except for the sprite attributes of the disk 1 menu arrow (24 bytes, which the menu moves from one frame to the next) and one byte of the editor screens: the colour of the blinking cursor.

## The screens

| Screen | Picture |
|---|---|
| Disk 1: the opening, the Konami logo line by line | ![Opening](imagenes/vol1_d1_portada.gif) |
| Disk 1: the title | ![Title](imagenes/vol1_d1_titulo.png) |
| Disk 1: the menu | ![Menu](imagenes/vol1_d1_menu.png) |
| Disk 1: the fifth entry | ![SET DISK B](imagenes/vol1_d1_disco_b.png) |
| Disk 2: the KING.USR title | ![MODE SELECT](imagenes/vol1_d2_titulo.png) |
| Disk 2: the editor menu | ![Editor](imagenes/vol1_d2_editor.png) |
| Disk 2: the editor's empty room | ![Empty room](imagenes/vol1_d2_sala.png) |
| Disk 2: the EDATA0 stage, loaded with the editor | ![EDATA0](imagenes/vol1_d2_edata0.png) |

## The loader's font

Characters 0x10 to 0x3B of the three thirds: each letter is its ASCII code minus 0x20.

![Font](imagenes/vol1_d1_fuente.png)

## The menu arrow

Three 16x16 sprites in the same place, in colours 10, 9 and 8 (in Vol. 2 they were 7, 5 and 4): each one on its own and the three together.

![Arrow](imagenes/vol1_d1_flecha.png)

## Disk 1, with who puts them

| Graphic | Where | Format | Who puts it | Where to |
|---|---|---|---|---|
| Konami logo: patterns | loader 0xC8A6-0xCA08 | compressed (rle_vram, with the 0x2A00 target in front) | portada_pinta (0xC1CB) | characters of third 1 |
| Konami logo: colours | loader 0xCA25-0xCA47 | compressed by rows (table 0xC86E) | descubre_linea (0xC816), one line every two frames | colour table |
| Loose colours | loader 0xCA08-0xCA25 (29 bytes) | compressed (rle_ram) | **nobody**: no pointer reaches them; and measured, with their 29 bytes changed the VRAM is identical in the 421 frames of opening, title and menu | — |
| Title: names | graphics 0xA04B-0xA34B | as is, 32x24 | pinta_pantalla (0xA000), from portada_acaba (0xC1F5) | 0x3800 |
| Title: patterns and colours of the three thirds | graphics 0xA34B-0xB537 | compressed (rle_vram) | pinta_pantalla | 0x2000-0x37FF and 0x0000-0x17FF |
| Menu: patterns and colours | graphics 0xB537-0xBA6D | compressed | pinta_menu (0xC61C) | from character 1 of the three thirds |
| Menu: names | graphics 0xBA6D-0xBD6D | as is | pinta_menu | 0x3800 |
| Font | loader 0xCE6C-0xCF8E | compressed (rle_vram) | pinta_fuente (0xCE34), from disco_b | characters 0x10-0x3B of the three thirds |
| SET DISK B / PUSH SPACE KEY | loader 0xC740-0xC75E | font letters | disco_b (0xC72A) | 0x390A and 0x3A08 |
| Arrow: patterns | loader 0xC66F-0xC6CF | 3 sprites of 16x16 | pinta_menu | sprite patterns |
| Arrow: attributes | loader 0xC663-0xC66F | Y 0x30, X 0x26, patterns 0, 4 and 8 | pinta_menu; pon_cursor changes the Y (table 0xC79D: 0x30, 0x48, 0x60, 0x78, 0x90) | 0x3B00, by the interrupt |

After the menu graphics, at 0xBD6D, there are 147 bytes shaped like a music score that nothing reads. The last sector of the 0xA000 module is unwritten (0xE5, as formatting leaves it).

## Disk 2, with who puts them

KING.USR draws with scripts: each order repeats a byte or copies a few to VRAM, and almost all are painted three times, once per third (dibuja_guion_x3_tercios, 0x86E2).

| Graphic | Where | Who puts it | Where to |
|---|---|---|---|
| The name "King's Valley" | KING.USR 0x8B65-0x8DCE | 0x84A8 | 0x2480 of the three thirds |
| Another title script | KING.USR 0x8DCE-0x8DEE | 0x84B4 | 0x0480 of the three thirds |
| The title background | KING.USR 0x8DEE-0x8E3F | 0x84C1, 23 times, one row lower each time | from 0x4580 |
| The screen between stages | KING.USR 0xBD6A-0xC005 | pinta_el_mapa (0xBBFB) | 0x25F8, 0x05F8 and its own address |
| The four groups of stages (1-15, 16-30, 31-45, 46-60) | KING.USR 0xC005-0xC345, 13 rows of 16 | pinta_el_grupo (0xBD0E) | the screen between stages |
| The empty-handed, knife and pick sprites | KING.USR 0x9DC8-0xA0F0 (the cartridge's, moved) | 0x9C18, through the table at 0x9C2F | sprite patterns |
| The keyword entry box | KING.USR 0xCE7D-0xCED7, 18x5 | pinta_la_entrada (0xCD22) | 0x3947 |
| The editor frame | EDIT.USR 0xC2D5 | pinta_el_editor (0xB94D) | its own address (0x1D00) |
| The enemy in the editor menu | EDIT.USR 0xC1C4 (Y 0x8C, X 0x0C, pattern 0xB0, colour 4) | estado_1_menu (0xB9F8) | the sprite at 0xD8B4 |
| The editor menu arrow | EDIT.USR 0xC175, 16 positions | estado_1_menu | the sprite at 0xD8B0 |
| The empty room | EDIT.USR 0xC338, RLE | copia_rle (0xC0FF) | the map at 0xCA80 |
| Editor cursor, staircases, door and enemies | patterns 0xA0, 0xB4, 0xB8, 0xA4-0xAC and 0xB0, from KING.USR | editor states 2 to 8 | sprites at 0xD8B0-0xD92F |
