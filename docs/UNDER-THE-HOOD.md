# Under the hood

## Rebuilding the disks

The disks are not distributed. With your own images at disk/vol1_d1.dsk (sha1 e4f74b4d895feaa0d4042fdc10415b5ff405c022) and disk/vol1_d2.dsk (sha1 906f91a8e86dfaf2d2321c27b5b5565b4a67c090):

    make listado DISCO=vol1_d1    # the 15 listings of disk 1, from the notes
    make verify DISCO=vol1_d1     # reassembles each module and rebuilds the whole vol1_d1.dsk: sha1 OK
    make listado DISCO=vol1_d2    # the 4 of disk 2
    make verify DISCO=vol1_d2     # and vol1_d2.dsk: sha1 OK
    make test                     # the tests

`make verify` rebuilds the **244,224 bytes** of disk 1 and the **32,256** of disk 2 from the listings, and the other sectors as they are, until it gets each disk's sha1.

## The sector maps

The disk 1 loader has been run (tools/kgc_run.py): the boot, the menu and the loading of each game, with and without an SCC cartridge. That tells who reads each sector (tools/mapa.py). On disk 2, each sector belongs to the boot, the FAT, the directory or the file that occupies it (tools/fat.py). On neither disk is a sector with data left without an owner.

| Disk | Sectors | What it is | Where it is loaded |
|---|---|---|---|
| 1 | 0x000 | boot | 0xC000 |
| 1 | 0x001-0x008 | loader: menu, protection, loading, menu sound | 0xC100 |
| 1 | 0x00E | the protection ("HPR-0006") | 0x8000 |
| 1 | 0x00F-0x01F | leftovers of MSX-DOS 1.03; nobody reads them | — |
| 1 | 0x020-0x02F | title and menu graphics | 0xA000 |
| 1 | 0x040-0x07F | Knightmare | 0x4000 |
| 1 | 0x080-0x09F | Antarctic Adventure | 0x4000 |
| 1 | 0x0A0-0x0BF | Yie Ar Kung-Fu | 0x4000 |
| 1 | 0x0C0-0x0FF | Yie Ar Kung-Fu II | 0x4000 |
| 1 | 0x140-0x23F | the four SCC images, 64 sectors each | SCC cartridge RAM |
| 1 | 0x300-0x303 | the four hooks | 0xC800 |
| 2 | 0x000 | MSX-DOS boot | 0xC000 |
| 2 | 0x001-0x006 | the two FATs | — |
| 2 | 0x007-0x00D | the directory | — |
| 2 | 0x00E-0x059 | DATA1 | by records |
| 2 | 0x05A-0x0A5 | DATA2 | by records |
| 2 | 0x0A6-0x0CD | KING.USR | 0x8000 |
| 2 | 0x0CE-0x0D9 | GAME.USR | 0xB92D |
| 2 | 0x0DA-0x0E3 | EDIT.USR | 0xB92D |
| 2 | 0x0E4-0x0E9 | AUTOEXEC.BAS, WORK.DAT and EDATA0 | — |

## The 19 modules

The disk 2 files are modules of whole sectors: they start at their first cluster and their origin is the load address minus 7, so the BLOAD header comes out as data and the code falls in its place. What is left after the end of each file, in its last sector, is also described.

| Disk | Module | Sectors | Bytes | Code | Instructions | Commented |
|---|---|---|---|---|---|---|
| disk 1 | arranque | 0x000 | 512 | 64 | 26 | 65.4% |
| disk 1 | cargador | 0x001-0x008 | 4,096 | 2,505 | 1,290 | 60.0% |
| disk 1 | graficos | 0x020-0x02F | 8,192 | 75 | 26 | 92.3% |
| disk 1 | gancho_j0 (Knightmare) | 0x300 | 512 | 256 | 129 | 47.3% |
| disk 1 | gancho_j1 (Antarctic) | 0x301 | 512 | 224 | 107 | 57.0% |
| disk 1 | gancho_j2 (Yie Ar) | 0x302 | 512 | 191 | 91 | 52.7% |
| disk 1 | gancho_j3 (Yie Ar II) | 0x303 | 512 | 246 | 125 | 48.8% |
| disk 1 | scc_j0 | 0x140-0x17F | 32,768 | 4,899 | 2,364 | 49.3% |
| disk 1 | scc_j1 | 0x180-0x1BF | 32,768 | 4,678 | 2,246 | 48.3% |
| disk 1 | scc_j2 | 0x1C0-0x1FF | 32,768 | 4,800 | 2,309 | 48.4% |
| disk 1 | scc_j3 | 0x200-0x23F | 32,768 | 5,010 | 2,422 | 48.5% |
| disk 1 | juego_j0 (Knightmare) | 0x040-0x07F | 32,768 | 15,114 | 7,452 | 24.3% |
| disk 1 | juego_j1 (Antarctic Adventure) | 0x080-0x09F | 16,384 | 5,809 | 3,069 | 24.6% |
| disk 1 | juego_j2 (Yie Ar Kung-Fu) | 0x0A0-0x0BF | 16,384 | 7,452 | 3,919 | 43.3% |
| disk 1 | juego_j3 (Yie Ar Kung-Fu II) | 0x0C0-0x0FF | 32,768 | 13,502 | 7,050 | 41.6% |
| disk 2 | arranque | 0x000 | 512 | 78 | 31 | 74.2% |
| disk 2 | king | 0x0A6-0x0CD | 20,480 | 12,052 | 6,521 | 42.2% |
| disk 2 | game | 0x0CE-0x0D9 | 6,144 | 2,644 | 1,358 | 40.5% |
| disk 2 | edit | 0x0DA-0x0E3 | 5,120 | 3,367 | 1,866 | 44.8% |
| **total** | | | **276,480** | **82,966** | **42,401** | **40.0%** |

The new modules (boot, loader, graphics, hooks, SCC images and the three code files of disk 2) reach 40% or more, with no weak routines, and no data stretch is left unidentified. Each disk 1 game inherits the comments of its cartridge's disassembly, already part of the series, and its density does not fall below the cartridge's minus one point (tests/test_cambios.py).

## How it was done

- **Running to know what is code**: tools/cobertura.py runs the disk 1 loader and logs the addresses it goes through. tools/traza.py traces from there, from the entry points given by the hooks and, in the games, from the cartridge's trace carried over to the disk. The tables placed after each `call` to a dispatcher are taken with the number of entries they have on the cartridge.
- **The games against their cartridge**: tools/diferencias.py pairs the image with the ROM by looking for each stretch anywhere; tools/clasifica_cambios.py and tools/comenta_cambios.py give each change its "DISCO:" note; tools/hereda_juego.py, tools/hereda_datos.py and tools/hereda_tramos.py carry over the cartridge's comments and data blocks; tools/tablas_de_saltos.py describes the remaining jump tables.
- **King's Valley**: tools/hereda_por_desplazamiento.py carries the comments of the cartridge's disassembly over to KING.USR, block by block; tools/game_de_king.py copies the notes of the KING.USR tail to GAME.USR, after checking that the bytes are the same.
- **Running disk 2**: tools/king_run.py loads KING.USR as BLOAD leaves it, with a minimal file BDOS over the disk (tools/fat.py) and the per-frame interrupt as the BIOS does it (saving every register). tools/king_pantallas.py drives it through the same keys as openMSX.
- **Comparisons with openMSX**: tools/omsx_pantallas.tcl and tools/omsx_disco_b.tcl (disk 1) and tools/omsx_vuelca.tcl (disk 2) dump the video memory at breakpoints in the program, with the keys synchronised with the program and not with the clock; tools/omsx_scc.tcl with tools/coteja_scc.py compare every write to the SCC.
