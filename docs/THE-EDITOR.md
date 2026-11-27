# King's Valley and its editor

The fifth entry of the disk 1 menu, 秘蔵版・王家の谷 (*Hizōban Ōke no Tani*, "The Valley of the Kings, secret edition"), asks for disk 2. That disk is of another kind: it has a **file system** (an MSX-DOS FAT) and starts from Disk BASIC.

| File | Bytes | What it is |
|---|---|---|
| AUTOEXEC.BAS | 21 | one line: `10 BLOAD "king.usr",R` |
| KING.USR | 20,192 | the game: loaded at 0x8000-0xCED7, starts at 0x801F |
| GAME.USR | 5,554 | the part of the game that goes at 0xB92D-0xCED7 |
| EDIT.USR | 4,123 | the editor, loaded at the same place, 0xB92D-0xC940 |
| DATA1 | 38,474 | stages 1 to 29 |
| DATA2 | 38,161 | stages 30 to 60 |
| WORK.DAT | 71 | the list of stages changed with the editor (empty) |
| EDATA0 | 816 | a stage saved with the editor |

Every code file starts with a BLOAD header (0xFE, start, end, run), and all three have been fully disassembled. Rebuilt from the listings, they give the disk back byte for byte.

## KING.USR: the King's Valley engine

KING.USR is **the King's Valley cartridge engine**, in blocks moved to other addresses and with its work memory elsewhere. It has been commented by inheriting from the cartridge's disassembly, block by block, with the instructions matched one by one (tools/hereda_por_desplazamiento.py), and the new parts by hand. At start-up it opens DATA1 and DATA2, puts its own interrupt in H.KEYI (0x8160) and from then on the interrupt does everything.

![MODE SELECT](imagenes/vol1_d2_titulo.png)

*(Run here with tools/king_run.py, which adds a minimal file BDOS to the Z80, and painted with tools/pantallas.py. The video memory is identical byte for byte to openMSX's at the same point of the program.)*

On the title, up and down choose **GAME** or **EDIT**, and space starts. KING.USR then loads GAME.USR or EDIT.USR at 0xB92D, over its own tail. Both start with the same jump table: seven entries in GAME.USR and ten in EDIT.USR. KING.USR always calls through that table, whichever file is loaded.

**GAME.USR is the tail of KING.USR byte for byte**: from 0xB92D to 0xCED7 both files are the same (tools/game_de_king.py checks it before copying the notes from one to the other). Going back from the editor to the game means loading that piece again.

## The stages

Each stage is read from DATA1 (1 to 29) or DATA2 (30 to 60, minus 29): in the file's header, entry (stage − 1) × 4 + 2 says where it starts. Before looking there, carga_la_fase (0xB94B) looks for the stage number in the WORK.DAT list. If it is there, the stage comes from its own **GAMEnn.DAT** file, the one the editor makes.

After stages 15, 30 and 45 the **KEYWORD** screen shows a keyword: CRYSTAL BALL, NILE RIVER and KING SHIP. Ctrl+K opens a text entry. Those keywords take you to stages 16, 31 and 46, and there is a fourth one that appears on no screen (see [Curiosities](CURIOSITIES.html)).

## The editor

![The editor menu](imagenes/vol1_d2_editor.png)

EDIT.USR works by states (0xDC80), one step per frame:

| Key | What it does |
|---|---|
| F1 | back to the character menu |
| up, down | choose in the menu |
| F3 | takes the choice and goes on to place it in the room |
| cursors and space | move the cursor around the room and place the character |
| F2 | ARE YOU SURE TO CLEAR DATA: with space, an empty room |
| F4 | builds the stage and plays it in the game (task 3 of KING.USR) |
| F5 | CHANGE THE PYRAMID: saves the room as one of the 60 stages |
| Q | leaves the editor |

What can be placed in the room: NULL (erases), WALL, two staircases (STEPS, one towards each side, drawn with sprites step by step until they meet the floor), SWORD, PICK, up to three enemies (ENEMY, and ENEMY DELETE to remove them), six crystals and the exit door (CLEAR DOOR).

![The empty room](imagenes/vol1_d2_sala.png)

The empty room is the map at 0xC338, in RLE: walls on both edges and the floor. With F4, state 9 (0xBEEC) walks the map and builds the stage in the same format as the stage files: the four entries with the door, the enemies, the crystals (up to 10), the swords (up to 6) and the picks (up to 15).

## Saving

There are two ways:

- **SAVE OR LOAD** (the last menu choice): S saves and L loads, in files EDATA0 to EDATA9 (the digit is typed). Each holds 0x30 bytes of the editor's state and the 0x300 of the map: 816 bytes, like the EDATA0 on the disk.
- **CHANGE THE PYRAMID** (F5): a number from 01 to 60 is chosen and RETURN saves the room as GAMEnn.DAT (0x900 bytes of game map and 0x100 of elements) and writes the number into WORK.DAT. If it was already there, ALREADY CHANGED appears; F3 deletes the changed stage and removes it from the list.

To write, EDIT.USR uses two KING.USR routines that KING.USR itself never calls: crea_fichero (0x9648) and escribe_bloque (0x9672).

The disk comes with an EDATA0 saved. Loaded with the editor itself (SAVE OR LOAD, L, RETURN):

![The EDATA0 stage](imagenes/vol1_d2_edata0.png)

The two walls and the floor, a crystal (number 5), a sword and a pick. The video memory is identical to openMSX's after the same keys.
