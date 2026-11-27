; ==========================================================================
; Konami Game Collection - vol1_d1 - arranque (se ejecuta en 0xC000)
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x0c000


; ----------------------------------------------------------------------
; DATOS cabecera: la cabecera del sector 0: el codigo entra por 0xC01E; de
;   0x10 a 0x1D, la geometria de un disco de 720 KB (2 FAT, 112 entradas de
;   directorio, 1440 sectores, F9, 3 sectores de FAT, 9 por pista, 2 caras);
;   difiere de la del Vol. 2 en dos bytes (el 1, 0x06 en vez de 0x07, y el 3,
;   0x00 en vez de 0x10)
;   0xc000..0xc01e  (30 bytes)
DATA_cabecera:
	defb 0ebh,006h,000h,000h,001h,000h,001h,000h,000h,00bh,000h,002h,00eh,000h,00fh,000h	; c000  ................
	defb 002h,070h,000h,0a0h,005h,0f9h,003h,000h,009h,000h,002h,000h,000h,000h	; c010  .p............

; ======================================================================
; CODIGO 0xc01e..0xc02a  (12 bytes)
; ======================================================================


pon_gancho:		; lo llama el Disk BASIC al leer el sector 0: copia "jp arranque" al gancho H.STKE (0xFEDA) y vuelve; el arranque se hace luego, desde el gancho
	ld hl,0c02ah		;c01e   ; el "jp arranque" de 0xC02A
	ld de,0fedah		;c021   ; a H.STKE: el Disk BASIC lo llama cuando ya esta todo listo
	ld bc,00003h		;c024   ; 3 bytes
	ldir		;c027
	ret			;c029

; ----------------------------------------------------------------------
; DATOS salto_arranque: "jp 0xC02D": lo que pon_gancho copia a H.STKE
;   0xc02a..0xc02d  (3 bytes)
DATA_C02A:
	defb 0c3h,02dh,0c0h	; c02a

; ======================================================================
; CODIGO 0xc02d..0xc061  (52 bytes)
; ======================================================================


arranque:		; lee el cargador (sectores 1-8) en 0xC100 y el modulo de graficos del menu (sectores 0x20-0x2F) en 0xA000, y salta al cargador
	ld de,0c100h		;c02d   ; bufer de la BDOS = 0xC100
	ld c,01ah		;c030   ; BDOS 0x1A: los sectores se leeran en DE
	call 0f37dh		;c032
	ld l,000h		;c035   ; L = unidad 0 (A:)
	ld h,008h		;c037   ; H = 8 sectores
	ld de,00001h		;c039   ; desde el sector 1
	ld c,02fh		;c03c   ; BDOS 0x2F: leer sectores
	call 0f37dh		;c03e
	ld de,0a000h		;c041   ; bufer de la BDOS = 0xA000
	ld c,01ah		;c044
	call 0f37dh		;c046
	ld l,000h		;c049   ; unidad 0
	ld h,010h		;c04b   ; 16 sectores (8 KB)
	ld de,00020h		;c04d   ; desde el sector 0x20
	ld c,02fh		;c050
	call 0f37dh		;c052
	ld a,(0c100h)		;c055   ; el primer byte del cargador
	cp 0e5h		;c058   ; 0xE5: el sector esta sin escribir (disco formateado vacio)
	jr z,parado		;c05a   ; entonces se queda parado aqui
	jp 0c100h		;c05c   ; al cargador
parado:		; el cargador leido es un sector vacio: bucle sin fin
	jr parado		;c05f

; ----------------------------------------------------------------------
; DATOS relleno: a cero (de 0xC100 en adelante lo pisa el cargador al leerse)
;   0xc061..0xc1d8  (375 bytes)
DATA_relleno:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c061  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c071  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c081  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c091  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c0a1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c0b1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c0c1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c0d1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c0e1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c0f1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c101  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c111  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c121  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c131  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c141  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c151  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c161  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c171  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c181  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c191  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c1a1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c1b1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c1c1  ................
	defb 000h,000h,000h,000h,000h,000h,000h	; c1d1

; ----------------------------------------------------------------------
; DATOS restos: 38 bytes (36 distintos de cero) de otro contenido del sector:
;   el cargador (sectores 1-8 en 0xC100) se lee encima antes de que nada pueda
;   leerlos
;   0xc1d8..0xc1fe  (38 bytes)
DATA_restos:
	defb 0e5h,05fh,0b1h,05fh,026h,060h,09ch,09fh,092h,0f3h,01ah,012h,0aeh,00ch,002h,00dh	; c1d8  ._._&`..........
	defb 050h,060h,044h,001h,010h,004h,0f3h,004h,00ch,055h,010h,040h,06ah,000h,09ch,088h	; c1e8  P`D......U.@j...
	defb 0a8h,000h,036h,003h,008h,0d0h	; c1f8

; ----------------------------------------------------------------------
; DATOS ceros: a cero
;   0xc1fe..0xc200  (2 bytes)
DATA_ceros:
	defb 000h,000h	; c1fe
