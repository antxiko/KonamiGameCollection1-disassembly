# Konami Game Collection Vol. 1 - disassembly

*(También [en castellano](README.es.md).)*

The disassembly of **Konami Game Collection Vol. 1** (Konami, 1988; RA006) for the MSX: two 720 KB disks. The
first, with Konami's own loader and no MSX-DOS, holds four cartridges (Knightmare, Antarctic Adventure, Yie Ar
Kung-Fu and Yie Ar Kung-Fu II). The second, with files, holds a 60-stage King's Valley and a stage editor.

- The **19 modules** reassemble byte for byte and rebuild **both whole disks** (`make verify`, sha1).
- **42,401 instructions**, 40.0% commented; the new modules at 40% or more, with no weak routines and no
  unidentified data.
- Each disk 1 game compared with its cartridge: every byte that changes, explained.
- The title, the menu, the KING.USR title and the editor screens, drawn by running the disk itself and compared
  byte for byte with openMSX's video memory; the 16 SCC tunes, played by the disk's own driver, which writes
  the same as openMSX with the SCC+.

## The pages

- [The first disk](docs/THE-DISK.md) · [The games](docs/THE-GAMES.md) ·
  [King's Valley and its editor](docs/THE-EDITOR.md) · [The music](docs/THE-MUSIC.md) ·
  [The texts](docs/THE-TEXTS.md) · [The pictures](docs/THE-PICTURES.md)
- [Curiosities](docs/CURIOSITIES.md)
- [Under the hood](docs/UNDER-THE-HOOD.md)

## Reproducing it

The disk images are not distributed. Put yours at `disk/vol1_d1.dsk` and `disk/vol1_d2.dsk` (sha1 in
`disk/SHA1SUMS`) and run `make listado verify DISCO=vol1_d1` and `make listado verify DISCO=vol1_d2`. Details
in [Under the hood](docs/UNDER-THE-HOOD.md).

## Legal

The games belong to Konami and their rights holders. The `LICENSE` covers only the tools, comments, analysis
and documentation here.
