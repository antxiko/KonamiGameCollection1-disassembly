# The first disk

*Konami Game Collection Vol. 1* is a pair of 720 KB floppies for the MSX, from 1988. The first one holds four games Konami had released on cartridge before: **Knightmare**, **Antarctic Adventure**, **Yie Ar Kung-Fu** and **Yie Ar Kung-Fu II**. The second one is something else: a King's Valley with new stages and an editor (see [King's Valley and its editor](THE-EDITOR.html)).

Disk 1 has no file system: sector 0 starts Konami's own loader, which reads the games by sector number. It is the same scheme as Vol. 2's.

## How it starts

1. Disk BASIC loads **sector 0** at 0xC000 and runs it. It reads sectors 1 to 8 at 0xC100: the **loader** (4 KB).
2. The loader sets up memory and the VDP and **looks for an SCC sound cartridge with RAM** in the four slots and their subslots. If it finds one, it stores its slot at 0xD514.
3. It reads **sector 14** and checks whether it fails: this is the disk's protection. If it does not pass, the screen stays off.
4. It reads sectors 0x20 to 0x2F at 0xA000: the **graphics** of the title and the menu (8 KB). From there on, everything runs from the interrupt of each frame.

Sectors 0x0F to 0x1F keep leftovers of MSX-DOS 1.03 (MSXDOS.SYS and COMMAND.COM) from the disk it was made from. Nothing reads them.

## The opening and the title

First the Konami logo appears, one line of colour every two frames. Space or the trigger skips to the end. The GIF is the frames of the loader as it runs:

![Opening](imagenes/vol1_d1_portada.gif)

![Title](imagenes/vol1_d1_titulo.png)

The video memory of the title, dumped from openMSX at the same point of the program, is **identical byte for byte** to the one in this picture. Unlike Vol. 2, the title has no blinking text.

## The menu

![Menu](imagenes/vol1_d1_menu.png)

Patterns, colours and names are identical to openMSX's. Only 24 bytes of the arrow's sprite attributes differ, as the menu moves them from one frame to the next. Up and down move the arrow (from the last entry it goes back to the first). With space, the loader checks the protection again, sound effect 2 plays and, after 64 frames, it reads the game.

The names are in Japanese:

| On screen | Reading | The game |
|---|---|---|
| 魔城伝説 | Majō Densetsu | Knightmare (1986) |
| けっきょく南極大冒険 | Kekkyoku Nankyoku Daibōken | Antarctic Adventure (1984) |
| イー・アル・カンフー | Ī Aru Kanfū | Yie Ar Kung-Fu (1985) |
| イーガー皇帝の逆襲 | Īgā Kōtei no Gyakushū | Yie Ar Kung-Fu II (1985) |
| 秘蔵版・王家の谷 | Hizōban Ōke no Tani | King's Valley, secret edition (disk 2) |

## The fifth entry: disk 2

The fifth entry loads nothing. It clears the screen, uploads the loader's font and writes two texts (0xC72A):

![SET DISK B](imagenes/vol1_d1_disco_b.png)

With space, the loader jumps to 0x0000: the MSX reboots, this time from whatever disk is in the drive. This screen, obtained by following the same path as on the disk, is also identical to openMSX's.

## Each game, in two versions

Each game is on the disk as a **memory image**: 32 KB (Knightmare and Yie Ar Kung-Fu II) or 16 KB (the other two). The loader copies it to 0x4000, puts its own one-sector interrupt **hook** at 0xC800 and jumps into the game.

If there is an SCC cartridge, it also reads another 32 KB image, which it writes into the cartridge's RAM. That image carries the **SCC sound driver with the new music**. The game asks the hook for its sounds and the hook sends them to the SCC cartridge. Without the cartridge, to the ROM's own driver, through the PSG. In this volume, all four games have a hook and an SCC image.

| Game | Game sectors | Hook | SCC image |
|---|---|---|---|
| Knightmare | 0x040-0x07F (32 KB) | 0x300 | 0x140-0x17F |
| Antarctic Adventure | 0x080-0x09F (16 KB) | 0x301 | 0x180-0x1BF |
| Yie Ar Kung-Fu | 0x0A0-0x0BF (16 KB) | 0x302 | 0x1C0-0x1FF |
| Yie Ar Kung-Fu II | 0x0C0-0x0FF (32 KB) | 0x303 | 0x200-0x23F |

The sector map comes from running the disk (tools/mapa.py): every sector with data has an owner.

What changes in each game compared with its cartridge is in [The games](THE-GAMES.html); the music, in [The music](THE-MUSIC.html).
