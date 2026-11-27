#!/usr/bin/env python3
"""EL CONTENIDO de la web de estos discos: lo unico que es de la Konami Game Collection Vol. 1.

jekyll.py y make_web.py son la maquinaria y no llevan dentro el nombre de ningun juego: lo leen de aqui.

Cifras medidas sobre los listados (2026-11-27): MODULOS = los de tools/colecciones.py (vol1_d1: 15, vol1_d2:
4); CODIGO = bytes de codigo de los 19 listados (las cabeceras "CODIGO" de mkasm); BYTES = lo que rehacen
los listados (make verify, en los dos discos); INSTRUCCIONES y COMENTARIOS = tools/densidad.py sobre los 19.
"""

NOMBRE = "Konami Game Collection Vol. 1"
EDITOR = "Konami"
ANIO = 1988
REPOSITORIO = "https://github.com/antxiko/KonamiGameCollection1-disassembly"
DISCOS = ["vol1_d1", "vol1_d2"]
SHA1 = {"vol1_d1": "e4f74b4d895feaa0d4042fdc10415b5ff405c022",    # disk/SHA1SUMS
        "vol1_d2": "906f91a8e86dfaf2d2321c27b5b5565b4a67c090"}

SECTORES = 2 * 1440
MODULOS = 19
BYTES = 276480
CODIGO = 82966
INSTRUCCIONES = 42401
COMENTARIOS = 16948
JUEGOS = 5
MUSICAS = 16


def mil(n, idioma):
    return f"{n:,}".replace(",", "." if idioma == "es" else ",")


def densidad(idioma):
    d = "%.1f" % (100.0 * COMENTARIOS / INSTRUCCIONES)
    return d.replace(".", ",") if idioma == "es" else d


SOPORTE = {"es": ("Los discos", "de los discos"), "en": ("The disks", "disks")}

CIFRAS = {
    "es": [(str(JUEGOS), "juegos en dos discos de 720 KB, y un editor de fases"),
           (str(MODULOS), "m&oacute;dulos que rehacen los dos discos byte a byte"),
           (mil(BYTES, "es"), "bytes desensamblados"),
           (mil(CODIGO, "es"), "bytes de c&oacute;digo"),
           (str(MUSICAS), "m&uacute;sicas para el cartucho SCC, en MP3"),
           (densidad("es") + " %", "del listado comentado")],
    "en": [(str(JUEGOS), "games on two 720 KB disks, and a stage editor"),
           (str(MODULOS), "modules that rebuild both disks byte for byte"),
           (mil(BYTES, "en"), "bytes disassembled"),
           (mil(CODIGO, "en"), "bytes of code"),
           (str(MUSICAS), "tunes for the SCC cartridge, as MP3"),
           (densidad("en") + "%", "of the listing commented")],
}

PIE_LEGAL = {
    "es": "<em>Konami Game Collection Vol. 1</em> son dos discos de Konami para MSX, de 1988. Todos los derechos "
          "siguen siendo de sus titulares. Este trabajo es de preservaci&oacute;n, estudio y documentaci&oacute;n, "
          "y las im&aacute;genes de los discos no se distribuyen.",
    "en": "<em>Konami Game Collection Vol. 1</em> is a pair of 1988 Konami disks for the MSX. All rights remain "
          "with their holders. This is preservation, study and documentation work, and the disk images are not "
          "distributed.",
}

PORTADA = {
    "es": dict(
        titulo="Konami Game Collection Vol. 1 - desensamblado comentado",
        claim="Dos disquetes. En el primero, cuatro cartuchos de Konami: Knightmare, Antarctic Adventure, Yie Ar "
              "Kung-Fu y Yie Ar Kung-Fu II, montados de nuevo para correr en RAM y con m&uacute;sica nueva si hay "
              "un cartucho de sonido SCC con RAM. En el segundo, una edici&oacute;n secreta de King's Valley "
              "con 60 fases y un editor para hacer las tuyas y guardarlas en el disco.",
        ficha=["Konami - <b>(c) 1988</b> - RA006", "<b>2 discos</b> de 720 KB", "<b>MSX</b>",
               "Volcados <b>%s</b> y <b>%s</b>" % (SHA1["vol1_d1"][:8], SHA1["vol1_d2"][:8])],
        aviso="<b>Aqu&iacute; no hay capturas.</b> Las pantallas salen de <b>ejecutar el propio disco</b> en un Z80 "
              "escrito para esto (tools/kgc_run.py y tools/king_run.py) y pintar la memoria de v&iacute;deo con "
              "c&oacute;digo nuestro (tools/pantallas.py), y se han comparado byte a byte con la de openMSX. "
              "Las m&uacute;sicas salen de ejecutar el motor SCC del propio disco.",
    ),
    "en": dict(
        titulo="Konami Game Collection Vol. 1 - commented disassembly",
        claim="Two floppies. On the first, four Konami cartridges: Knightmare, Antarctic Adventure, Yie Ar Kung-Fu "
              "and Yie Ar Kung-Fu II, rebuilt to run in RAM and with new music if an SCC sound cartridge with RAM "
              "is plugged in. On the second, a secret edition of King's Valley with 60 stages and an editor to "
              "make your own and save them on the disk.",
        ficha=["Konami - <b>(c) 1988</b> - RA006", "<b>2 disks</b> of 720 KB", "<b>MSX</b>",
               "Dumps <b>%s</b> and <b>%s</b>" % (SHA1["vol1_d1"][:8], SHA1["vol1_d2"][:8])],
        aviso="<b>There are no screenshots here.</b> The screens come from <b>running the disk itself</b> on a Z80 "
              "written for this (tools/kgc_run.py and tools/king_run.py) and painting the video memory with our "
              "own code (tools/pantallas.py), and they have been compared byte for byte with openMSX's. The music "
              "comes from running the disk's own SCC sound driver.",
    ),
}

BLOQUES = {"es": ["El juego", "Curiosidades", "Por dentro"], "en": ["The game", "Curiosities", "Under the hood"]}

PAGINAS = [
    [("THE-DISK.html", "EL-DISCO.html", "The first disk", "El disco 1",
      "how it starts, the title, the menu, the sound cartridge and the jump to disk 2",
      "c&oacute;mo arranca, el t&iacute;tulo, el men&uacute;, el cartucho de sonido y el salto al disco 2"),
     ("THE-GAMES.html", "LOS-JUEGOS.html", "The games", "Los juegos",
      "the four games against their cartridges: every byte that changes and why",
      "los cuatro juegos contra sus cartuchos: cada byte que cambia y para qu&eacute;"),
     ("THE-EDITOR.html", "EL-EDITOR.html", "King's Valley and its editor", "King's Valley y su editor",
      "the second disk: a 60-stage King's Valley, its keywords and the stage editor",
      "el segundo disco: un King's Valley de 60 fases, sus claves y el editor de fases"),
     ("THE-MUSIC.html", "LA-MUSICA.html", "The music", "La m&uacute;sica",
      "the 16 SCC tunes of the four games, played by the disk's own driver",
      "las 16 m&uacute;sicas SCC de los cuatro juegos, tocadas por el motor del disco"),
     ("THE-TEXTS.html", "LOS-TEXTOS.html", "The texts", "Los textos",
      "every new text on the two disks, translated, with who writes it",
      "todos los textos nuevos de los dos discos, traducidos y con qui&eacute;n los escribe"),
     ("THE-PICTURES.html", "LOS-DIBUJOS.html", "The pictures", "Los dibujos",
      "every new graphic on the two disks with the routine that puts it on screen",
      "todos los gr&aacute;ficos nuevos de los dos discos con la rutina que los pone en pantalla")],
    [("CURIOSITIES.html", "CURIOSIDADES.html", "Curiosities", "Curiosidades",
      "a hidden fourth keyword, leftovers of Knightmare inside Yie Ar Kung-Fu II, an editor that leans on "
      "the game's own code and what is still not known",
      "una cuarta clave escondida, restos de Knightmare dentro de Yie Ar Kung-Fu II, un editor que se apoya "
      "en el c&oacute;digo del juego y lo que a&uacute;n no se sabe")],
    [("UNDER-THE-HOOD.html", "POR-DENTRO.html", "Under the hood", "Por dentro",
      "rebuilding both disks, the sector maps, the 19 modules and the tools",
      "rehacer los dos discos, los mapas de sectores, los 19 m&oacute;dulos y las herramientas")],
]

VIEJAS = {}

LOGOTIPO = "vol1_d1_titulo.png"
