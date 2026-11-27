# The texts

Almost no text on the two disks is stored in ASCII. Those of the disk 1 loader and those of KING.USR and EDIT.USR store each letter as its ASCII code minus 0x20, in text scripts with the screen address in front. Those of the disk 1 title and menu are drawings in the name table. This table lists the texts the disks put on screen or store, apart from those the games already had on their cartridges.

## Disk 1: the loader and the menu

| Text | Translation | Where it is | Who writes it |
|---|---|---|---|
| ©KONAMI 1988 | | title graphics (0xA04B, name table) | pinta_pantalla (0xA000) |
| Game Collection Vol.1 ™ | | title graphics | pinta_pantalla (0xA000) |
| -MENU- | | menu graphics (0xBA6D) | pinta_menu (0xC61C) |
| 魔城伝説 | The legend of the demon castle (Knightmare) | menu graphics | pinta_menu |
| けっきょく南極大冒険 | In the end, the great South Pole adventure (Antarctic Adventure) | menu graphics | pinta_menu |
| イー・アル・カンフー | Yie Ar Kung-Fu | menu graphics | pinta_menu |
| イーガー皇帝の逆襲 | The counterattack of emperor Yie-Gah (Yie Ar Kung-Fu II) | menu graphics | pinta_menu |
| 秘蔵版・王家の谷 | The Valley of the Kings, secret edition | menu graphics | pinta_menu |
| SET DISK B | INSERT DISK B | loader 0xC740 | disco_b (0xC72A), at 0x390A |
| PUSH SPACE KEY | | loader 0xC740, after the 0xFE | disco_b (0xC72A), at 0x3A08 |
| PUSH SPACE KEY | | loader 0xC7D7 | nobody: see [Curiosities](CURIOSITIES.html) |
| HPR-0006 | | sector 14, at its byte 0xF0; copy in the loader, 0xCE2C | not shown on screen: it is the protection's signature |

## Disk 2: KING.USR

| Text | Translation | Where it is | Who writes it |
|---|---|---|---|
| REST / SCORE / HI | LIVES / POINTS / RECORD | 0x89E8 | the score panel labels (0x85EF) |
| ©KONAMI 1985 / MODE SELECT / GAME / EDIT | | 0x89FF (MODE SELECT, 0x8A0E) | the title (0x85CC); tarea_3_texto_de_arranque (0x8411) repaints from 0x8A0E |
| PUSH SPACE KEY | | 0x8A2A | nothing points to it |
| PLAY START | | 0x8A3B | nothing points to it |
| GAME OVER | | 0x8A4C | 0x8384 |
| SOFTWARE | | 0x8A58 | tarea_0_logo_konami (0x81F4), under the Konami logo |
| ©KONAMI / PYRAMID | | 0x8A68 | pinta_la_fase (0x8523), with the stage number |
| PYRAMID'S MAP | | inside the script at 0xBEE0 (the apostrophe is character 0x1B) | pinta_el_mapa (0xBBFB), between stages |
| KEYWORD | | 0xC807 | paso_6 (0xC532), after stages 15, 30 and 45 |
| CRYSTAL BALL | | 0xC812 | paso_6, after stage 15 |
| NILE RIVER | | 0xC822 | paso_6, after stage 30 |
| KING SHIP | | 0xC831 | paso_6, after stage 45 |
| KEYWORD | | 0xCE74 | pinta_la_entrada (0xCD22), the Ctrl+K entry |
| CRYSTAL BALL / NILE RIVER / KING SHIP / YOSHITAKA ITOH | | 0xCE30, 16 bytes each | not shown: entrada_de_claves (0xCCD1) compares what is typed with them |
| CONGRATULATION / SPECIAL BONUS | | 0xC3F6 | only a piece of code that nothing points to (0xBCFC) |
| ACOPYRIGHT (C) KONAMI 1985 | | 0x8100 | nothing reads it |
| GAME USR / EDIT USR / DATA1 / DATA2 | | 0x9577 | the names of the files it opens |
| GAME01 DAT | | 0xBBF0 | nombre_gamenn (0xBBD1), with the two digits of the stage |

## Disk 2: EDIT.USR

| Text | Translation | Where it is | Who writes it |
|---|---|---|---|
| - CHARACTER MENU - | | 0xC1C9 | al_menu (0xBACD) |
| NULL / WALL / STEPS / STEPS / SWORD / PICK / ENEMY / ENEMY DELETE | | 0xC1C9 | al_menu |
| CRYSTAL 1 … CRYSTAL 6 / CLEAR DOOR / SAVE OR LOAD | | 0xC1C9 | al_menu |
| ARE YOU SURE TO CLEAR DATA < | | 0xC1A5 | a_borrar_todo (0xBA71), with F2 |
| SAVE OR LOAD / "S" / "L" | | 0xC29C | a_guardar_o_cargar_2 (0xBA7C) |
| CHANGE THE PYRAMID / [01] | | 0xC2B9 | a_cambiar_la_piramide (0xBA48), with F5 |
| DATA SAVE / FILE NAME 0 | | 0xC528 | guarda_o_carga (0xC3A9) |
| DATA SAVE START / END | | 0xC54C, 0xC55E | guarda_o_carga_ya (0xC3EF) |
| ALREADY EXIST / DELETE | | 0xC566 | paso_4_aviso (0xC459), when saving |
| LOAD | | 0xC57F, 0xC581 | guarda_o_carga, when loading |
| FILE NOT FOUND | | 0xC586 | no_esta (0xC468) |
| ALREADY CHANGED | | 0xC92E | ya_cambiada (0xC7E3) |
| EDATA0 / GAME01 DAT / WORK DAT | | 0xC397, 0xC918, 0xC923 | the names of the files it writes |
