# Konami Game Collection Vol. 1 - desensamblado

*(Also [in English](README.md).)*

El desensamblado de **Konami Game Collection Vol. 1** (Konami, 1988; RA006) para MSX: dos discos de 720 KB.
El primero, con un cargador propio de Konami y sin MSX-DOS, trae cuatro cartuchos (Knightmare, Antarctic
Adventure, Yie Ar Kung-Fu y Yie Ar Kung-Fu II). El segundo, con ficheros, un King's Valley de 60 fases y un
editor de fases.

- Los **19 módulos** se reensamblan byte a byte y con ellos salen **los dos discos enteros** (`make verify`, sha1).
- **42.401 instrucciones**, el 40,0 % comentadas; los módulos nuevos, al 40 % o más, sin rutinas flojas y sin
  datos sin identificar.
- Cada juego del disco 1 comparado con su cartucho: cada byte que cambia, explicado.
- El título, el menú, el título de KING.USR y las pantallas del editor, dibujados ejecutando el propio disco y
  comparados byte a byte con la memoria de vídeo de openMSX; las 16 músicas SCC, tocadas por el motor del
  propio disco, que escribe lo mismo que en openMSX con el SCC+.

## Las páginas

- [El disco 1](docs/es/EL-DISCO.md) · [Los juegos](docs/es/LOS-JUEGOS.md) ·
  [King's Valley y su editor](docs/es/EL-EDITOR.md) · [La música](docs/es/LA-MUSICA.md) ·
  [Los textos](docs/es/LOS-TEXTOS.md) · [Los dibujos](docs/es/LOS-DIBUJOS.md)
- [Curiosidades](docs/es/CURIOSIDADES.md)
- [Por dentro](docs/es/POR-DENTRO.md)

## Reproducirlo

Las imágenes de los discos no se distribuyen. Pon las tuyas en `disk/vol1_d1.dsk` y `disk/vol1_d2.dsk` (sha1 en
`disk/SHA1SUMS`) y ejecuta `make listado verify DISCO=vol1_d1` y `make listado verify DISCO=vol1_d2`. El
detalle, en [Por dentro](docs/es/POR-DENTRO.md).

## Legal

Los juegos son de Konami y de sus titulares. La licencia de `LICENSE` cubre solo las herramientas, los
comentarios, el análisis y la documentación de aquí.
