# Curiosities

## A fourth keyword that appears on no screen

In the King's Valley on disk 2, a keyword appears after stages 15, 30 and 45: CRYSTAL BALL, NILE RIVER and KING SHIP. Ctrl+K opens a text entry, and entrada_de_claves (0xCCD1) compares what is typed with **four** 16-byte keywords (0xCE30). The first three take you to stages 16, 31 and 46. The fourth appears nowhere in the game: **YOSHITAKA ITOH**, and it takes you to **stage 60**, the last one.

## Leftovers of Knightmare inside Yie Ar Kung-Fu II

The last 173 bytes of the Yie Ar Kung-Fu II image (0xBF44-0xBFF0) do not come from its cartridge and nothing reads them. They are, **byte for byte, those at 0x7F44-0x7FF0 of the Knightmare image** on the same disk: Knightmare enemy tables and code in the last part of another game's last sector.

## An editor that leans on the game

EDIT.USR brings hardly any disk routines of its own: it opens, reads and closes with KING.USR's (it only asks the BDOS directly for the transfer area and for deleting a file). To write it uses two that **KING.USR has and never calls**: crea_fichero (0x9648, BDOS 0x16) and escribe_bloque (0x9672, BDOS 0x26). The game only reads; only the editor uses those two routines.

GAME.USR, in turn, is the tail of KING.USR byte for byte: loading it restores what the editor overwrote.

## Ten entries, five of them going nowhere

GAME.USR and EDIT.USR start with the same jump table at 0xB92D, and KING.USR calls through it without knowing which of the two is loaded. In EDIT.USR, five of the entries (0, 2, 3, 4 and 5) keep GAME.USR's address and land in the middle of an editor instruction: they lead to no routine.

## An ending nothing points to

KING.USR has a text script with **CONGRATULATION** and **SPECIAL BONUS** (0xC3F6). It is only pointed to by a piece of code (0xBCFC) that no `call`, no jump and no pointer in the whole file reaches.

## The same signature in both volumes

Sector 14 of disk 1 carries "HPR-0006" at its byte 0xF0, like Vol. 2's. The loader reads it with its own error routine, set in the DISKVE hook: if the read gives a data error or "sector not found", it looks at what was read and searches for the signature. If it does not find it, the screen stays off. Once passed, the loader patches itself so as not to read the disk again: pon_firma (0xCD7C) writes the signature into memory and jumps to firma_ok.

## A text nobody writes

The disk 1 loader carries PUSH SPACE KEY twice. One is written by the fifth menu entry. The other (0xC7D7) is the one Vol. 2 blinked on its title (there, at 0xC7D4). Here no instruction names it, and measured: with its 17 bytes changed, the video memory is identical in the 420 frames of opening and title.

## What is still not known

- **Sixty pairs in KING.USR** (0xC35D-0xC3D5): 120 bytes, with values from 0x3F to 0x87 and from 0x62 to 0xD2, just before the tables of the map marks. No traced instruction points to them.
- **Data with no reader** in KING.USR: 180 bytes at 0xCAEB, 170 at 0xCBAB, 8 at 0xBB6F and the 118 at 0x8E3F (pointed to by 0xD880, with no reader of it found).
- **Code the trace does not reach** in KING.USR: 0x8022 (reads sector 0 and jumps to 0x8100), 0xAA9D, 0xAB3F, 0xB21B and a few shorter pieces. No `call`, jump or pointer in the file reaches them; it has not been checked by running that they never run.
- **A score in the graphics** of disk 1 (0xBD6D, 147 bytes): it looks like music (orders 0xFD 0x5B, notes, an 0xFF end) and nothing reads it.
