#!/usr/bin/env python3
"""Los datos de cada disquete (lo que la maquinaria de tools/ lee; nada de esto va en el codigo).

Todo lo que hay aqui esta MEDIDO (2026-11-27):
- `tabla`: donde el cargador hace `ld a,(0xD540)` y salta por la tabla de los juegos
  (call al salto por tabla); `n` entradas.
- `juegos`: el nombre de cada entrada, por el cotejo con la ROM de cartucho (tools/juegos.py:
  trozos de 16 bytes en comun) o, donde no hay ROM, por la lista publicada de la coleccion.
- `rom`: la ROM de cartucho con la que se coteja (en comun/ROMS de DES_ASM), o None.
- `extra`: lecturas que hace el juego ya en marcha (no el cargador): Nemesis lee por fase.
- `restos`: sectores con datos que nada de lo cargado lee (barrido estatico de las llamadas a
  0xF37D); con lo que se ha visto que son.
"""

ROMS = "../../../comun/ROMS/"     # desde tools/

DISCOS = {
    "vol1_d1": dict(
        titulo="Konami Game Collection Vol. 1 (disco 1)",
        tabla=0xC71A, n=5,
        juegos=["Knightmare", "Antarctic Adventure", "Yie Ar Kung-Fu", "Yie Ar Kung-Fu II", None],
        rom=["Knightmare. Majyo Densetsu (1986)(Konami)(JP)[!][GoodMSX][RC-739].rom",
             "Antarctic Adventure - Japanese 2nd Version (1984)(Konami)(JP)[RC-701].rom",
             "Yie Ar Kung-Fu - Hard version (1985)(Konami)(JP)[RC-725].rom",
             "Yie Ar Kung-Fu II - The Emperor Yie-Gah (1985)(Konami)(JP)(en)[!][GoodMSX][RC-737].rom",
             None],
        # lo NUEVO del disco y los cuatro juegos (como en el Vol. 2; los cuatro con gancho e imagen SCC)
        modulos=[("arranque", 0x000, 1, 0xC000), ("cargador", 0x001, 8, 0xC100),
                 ("graficos", 0x020, 16, 0xA000),
                 ("gancho_j0", 0x300, 1, 0xC800), ("gancho_j1", 0x301, 1, 0xC800),
                 ("gancho_j2", 0x302, 1, 0xC800), ("gancho_j3", 0x303, 1, 0xC800),
                 ("scc_j0", 0x140, 64, 0x4000), ("scc_j1", 0x180, 64, 0x4000),
                 ("scc_j2", 0x1C0, 64, 0x4000), ("scc_j3", 0x200, 64, 0x4000),
                 ("juego_j0", 0x040, 64, 0x4000), ("juego_j1", 0x080, 32, 0x4000),
                 ("juego_j2", 0x0A0, 32, 0x4000), ("juego_j3", 0x0C0, 64, 0x4000)],
        restos={(0x0F, 0x1F): "restos de MSX-DOS 1.03 (MSXDOS.SYS y COMMAND.COM del disco de partida)"},
        # Antarctic: el desensamblado tiene una carpeta por version; el disco es la 2a japonesa (jap2)
        # las pantallas (tools/pantallas.py): pinta_menu, y sin texto que parpadee en el titulo
        pantallas=dict(pinta_menu=0xC61C, texto=None, fuente=(0xCE34, 0x10, 0x3B),   # la fuente la pinta la 5a entrada
                       otras=[("disco_b", 0xC72A)]),   # la 5a entrada: SET DISK B
        desam=["KNIGHTMARE_DISAM",
               dict(dir="ANTARCTIC_DISAM", sub="jap2", rom="antarctic-jap2.rom"),
               dict(dir="YIEARKUNGFU_DISAM", rom="yiear.rom"),
               "YIEARKUNGFU2_DISAM", None],
    ),
    "vol1_d2": dict(
        titulo="Konami Game Collection Vol. 1 (disco 2)",
        # un disco de Disk BASIC con FAT (tools/fat.py): AUTOEXEC.BAS hace BLOAD "king.usr",R. Los ficheros
        # de codigo, como modulos de sectores enteros: empiezan en su primer cluster (los clusters de cada
        # uno van seguidos) y el org es el de carga menos 7, asi la cabecera BLOAD (0xFE, inicio, fin,
        # ejecucion) sale como datos y el codigo cae en su sitio. El sector 0: el arranque de MSX-DOS.
        modulos=[("arranque", 0x000, 1, 0xC000),
                 ("king", 0x0A6, 40, 0x7FF9), ("game", 0x0CE, 12, 0xB926), ("edit", 0x0DA, 10, 0xB926)],
        despachadoras=True,   # traza.py: las tablas tras `call` a las despachadoras de Konami
        fat=True,             # mapa.py: los sectores, por sus ficheros
        restos={},
    ),
}


def cartucho(nombre, i):
    """El desensamblado del cartucho del juego i en la serie: {dir, asm, notes, rom, trace}.
    `desam` es el nombre de la carpeta, o dict(dir, sub, rom) si tiene una subcarpeta por version
    (src/<sub>, work/<sub>) o varias ROM (la que verifica su Makefile)."""
    import glob
    import os
    d = DISCOS[nombre]["desam"][i]
    if d is None:
        return None
    if isinstance(d, str):
        d = dict(dir=d)
    base = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", d["dir"])
    src = os.path.join(base, "src", d["sub"]) if d.get("sub") else os.path.join(base, "src")
    work = os.path.join(base, "work", d["sub"]) if d.get("sub") else os.path.join(base, "work")
    rom = os.path.join(base, d["rom"]) if d.get("rom") else (sorted(glob.glob(os.path.join(base, "*.rom"))) or [None])[0]
    primero = lambda pat: (sorted(glob.glob(pat)) or [None])[0]
    return dict(dir=base, asm=primero(os.path.join(src, "*.asm")), notes=primero(os.path.join(src, "*.notes")),
                rom=rom, trace=primero(os.path.join(work, "*.trace.json")))
