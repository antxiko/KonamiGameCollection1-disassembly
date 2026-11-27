# The games

Each game on disk 1 has been compared with the ROM of its cartridge, the one already disassembled in the series. tools/diferencias.py looks for every stretch of the disk image anywhere in the ROM, so it also finds the code Konami moved elsewhere. Whatever does not come from the ROM is a **change**. Each one is explained in the listing with a "DISCO:" note, and a test checks that none is left unexplained (tests/test_cambios.py).

| Game | Cartridge | Changes | Bytes | Calls to the hook |
|---|---|---|---|---|
| Knightmare | Majyo Densetsu, RC-739 | 291 | 2,232 | 31 |
| Antarctic Adventure | 2nd Japanese version, RC-701 | 107 | 1,670 | 9 |
| Yie Ar Kung-Fu | hard version, RC-725 | 176 | 1,539 | 14 |
| Yie Ar Kung-Fu II | RC-737 | 277 | 2,572 | 19 |

Unlike Vol. 2, here all four are **reassembled**: the code is the cartridge's, but in another order and with pieces added or removed, so almost every call, jump and pointer points to another address. Most changes are just that: the same instruction as in the ROM with the target relocated, checked instruction by instruction (tools/comenta_cambios.py). The rest is what the disk does differently:

- **The start**: the cartridge's "AB" header is gone, because the loader copies the game to 0x4000 and jumps to its entry point.
- **The sound**: every sound order of the game goes to the hook at 0xC800 instead of the cartridge's routine. With an SCC cartridge, the hook sends it to the SCC image; without one, to the ROM's routine, which is still inside the game.
- **The SCC cartridge**: at start-up, the game calls the hook to start the SCC image (inicia_scc).

## Knightmare (sectors 0x040-0x07F)

It is the one that moves the most. Its scene dispatcher (0x4046 on the disk, 0x406C on the cartridge) jumps through tables placed after each `call`, and the table of tables at 0x756A points to sixteen enemy subtables. All of them are on the disk with their pointers relocated and the same number of entries as on the cartridge.

- The music goes to the hook through two doors: suena (0xC828) and suena_2 (0xC86B).
- The cartridge's music scripts, the ones that play on the PSG without an SCC cartridge, change in 24 bytes, in four stretches from 0x4F82.
- 19 bytes at 0x432E that the cartridge does not have: a routine that repeats a copy to VRAM in the three thirds of the screen. Nothing calls it.
- The last 170 bytes (0xBF56-0xBFFF) are strips of 0xFF and 0x00 that nothing reads.

## Antarctic Adventure (sectors 0x080-0x09F)

It is based on the **second Japanese version**. The stretch that changes the most is 105 bytes at 0x40A9, the per-frame routine called by the hook. Two calls to the hook take the place of an `xor a` (0x5080) and a `ret` (0x553B) of the cartridge. The obstacle and scenery tables and the sound streams (528 bytes at 0x7DF0) move and carry different bytes.

## Yie Ar Kung-Fu (sectors 0x0A0-0x0BF)

It is based on the **hard version** of the cartridge (RC-725). The start puts the `jp` of its interrupt in H.KEYI. The tunes (0x88, the fight one, and 0x8A) go to the hook through 0xC829. The table at 0x6E8B, with the pointers to the opponent's eighteen poses, and the two per-stage dispatch tables (0x6E25 and 0x6FBB) are relocated. The last 121 bytes (0x7F87-0x7FFF) look like code, but nothing reaches them and they jump outside the image.

## Yie Ar Kung-Fu II (sectors 0x0C0-0x0FF)

Where the cartridge has its header, the disk puts the beginning of its INIT: `di / im 1`. What the cartridge does next, looking for its own slot with RSLREG, is no longer there. Nineteen sound orders go to the hook. The scene and sub-scene tables are relocated.

The last 173 bytes (0xBF44-0xBFF0) do not come from the cartridge and nothing reads them: they are, **byte for byte, those at 0x7F44-0x7FF0 of the Knightmare image** on the same disk. See [Curiosities](CURIOSITIES.html).
