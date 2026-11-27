# Curiosidades

## Una cuarta clave que no sale en ninguna pantalla

En el King's Valley del disco 2, después de las fases 15, 30 y 45 sale una palabra clave: CRYSTAL BALL, NILE RIVER y KING SHIP. Con Ctrl+K se abre una entrada de texto, y entrada_de_claves (0xCCD1) compara lo tecleado con **cuatro** claves de 16 bytes (0xCE30). Las tres primeras llevan a las fases 16, 31 y 46. La cuarta no sale en ningún sitio del juego: **YOSHITAKA ITOH**, y lleva a la **fase 60**, la última.

## Restos de Knightmare dentro de Yie Ar Kung-Fu II

Los 173 bytes del final de la imagen de Yie Ar Kung-Fu II (0xBF44-0xBFF0) no salen de su cartucho y nada los lee. Son, **byte a byte, los de 0x7F44-0x7FF0 de la imagen de Knightmare** del mismo disco: tablas de enemigos y código de Knightmare en la última parte del último sector de otro juego.

## Un editor que se apoya en el juego

EDIT.USR apenas trae rutinas de disco propias: abre, lee y cierra con las de KING.USR (a la BDOS solo le pide directamente la zona de transferencia y borrar un fichero). Para escribir usa dos que **KING.USR tiene y nunca llama**: crea_fichero (0x9648, BDOS 0x16) y escribe_bloque (0x9672, BDOS 0x26). El juego solo lee; esas dos rutinas solo las usa el editor.

GAME.USR, a su vez, es la cola de KING.USR byte a byte: cargarlo es restaurar lo que el editor pisó.

## Diez entradas, cinco de ellas a ninguna parte

GAME.USR y EDIT.USR empiezan con la misma tabla de saltos en 0xB92D, y KING.USR llama por ella sin saber cuál de los dos hay cargado. En EDIT.USR, cinco de las entradas (la 0, 2, 3, 4 y 5) conservan la dirección de GAME.USR y caen en medio de una instrucción del editor: no llevan a ninguna rutina.

## Un final al que nada apunta

KING.USR tiene un guion de texto con **CONGRATULATION** y **SPECIAL BONUS** (0xC3F6). Solo lo apunta un trozo de código (0xBCFC) al que no llega ningún `call`, ningún salto ni ningún puntero de todo el fichero.

## La misma firma en los dos volúmenes

El sector 14 del disco 1 lleva "HPR-0006" en su byte 0xF0, como el del Vol. 2. El cargador lo lee con su propia rutina de error, puesta en el gancho DISKVE: si la lectura da error de datos o "sector no encontrado", mira lo leído y busca la firma. Si no la encuentra, la pantalla se queda apagada. Una vez pasada, el cargador se cambia a sí mismo para no volver a leer el disco: pon_firma (0xCD7C) escribe la firma en memoria y salta a firma_ok.

## Un texto que nadie escribe

El cargador del disco 1 lleva dos veces PUSH SPACE KEY. Uno lo escribe la quinta entrada del menú. El otro (0xC7D7) es el que el Vol. 2 hacía parpadear en su título (allí, en 0xC7D4). Aquí ninguna instrucción lo nombra, y medido: con sus 17 bytes cambiados, la memoria de vídeo sale idéntica en los 420 cuadros de portada y título.

## Lo que aún no se sabe

- **Sesenta parejas en KING.USR** (0xC35D-0xC3D5): 120 bytes, con valores de 0x3F a 0x87 y de 0x62 a 0xD2, justo antes de las tablas de las marcas del mapa. Ninguna instrucción trazada apunta a ellos.
- **Datos sin lector** en KING.USR: 180 bytes en 0xCAEB, 170 en 0xCBAB, 8 en 0xBB6F y los 118 de 0x8E3F (a los que apunta 0xD880, sin que se haya visto quién la lee).
- **Código que el trazado no alcanza** en KING.USR: 0x8022 (lee el sector 0 y salta a 0x8100), 0xAA9D, 0xAB3F, 0xB21B y unos cuantos trozos más cortos. Ningún `call`, salto ni puntero del fichero llega a ellos; no se ha comprobado ejecutando que nunca corran.
- **Una partitura en los gráficos** del disco 1 (0xBD6D, 147 bytes): parece música (órdenes 0xFD 0x5B, notas, 0xFF de fin) y nada la lee.
