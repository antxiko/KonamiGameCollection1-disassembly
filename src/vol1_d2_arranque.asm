; ==========================================================================
; Konami Game Collection - vol1_d2 - arranque (se ejecuta en 0xC000)
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x0c000


; ----------------------------------------------------------------------
; DATOS cabecera: `EB FE 90`, el nombre "MELCOFD2" y la geometria de un disco
;   de 720 KB: 512 bytes por sector, 2 por cluster, 1 reservado, 2 FAT de 3
;   sectores, 112 entradas de directorio, 1440 sectores, F9, 9 por pista, 2
;   caras
;   0xc000..0xc01e  (30 bytes)

; ----------------------------------------------------------------------
; =====  El sector de arranque del disco 2: el de MSX-DOS 1, tal cual lo deja el formateo (nombre MELCOFD2)  =====
; ----------------------------------------------------------------------
DATA_cabecera:
	defb 0ebh,0feh,090h,04dh,045h,04ch,043h,04fh,046h,044h,032h,000h,002h,002h,001h,000h	; c000  ...MELCOFD2.....
	defb 002h,070h,000h,0a0h,005h,0f9h,003h,000h,009h,000h,002h,000h,000h,000h	; c010  .p............

; ======================================================================
; CODIGO 0xc01e..0xc056  (56 bytes)
; ======================================================================


arranque:		; la entrada que llama el Disk BASIC (con el acarreo a cero la primera vez: vuelve sin hacer nada); guarda DE y A, y pone en HL la direccion de 0xC056
	ret nc			;c01e   ; la primera llamada: nada
	ld (0c059h),de		;c01f   ; DE: la direccion de la rutina que da el Disk BASIC
	ld (0c0c4h),a		;c023   ; A: distinto de cero si se pidio arrancar MSX-DOS
	ld (hl),056h		;c026   ; 0xC056 en (HL): el Disk BASIC lo usa al volver
	inc hl			;c028
	ld (hl),0c0h		;c029
busca_msxdos:		; abre MSXDOS.SYS (FCB en 0xC09F) y, si esta, lo lee entero en 0x0100 y salta alli
	ld sp,0f51fh		;c02b   ; la pila
	ld de,0c09fh		;c02e   ; el FCB de MSXDOS.SYS
	ld c,00fh		;c031   ; BDOS 0x0F: abrir
	call 0f37dh		;c033
	inc a			;c036   ; 0xFF + 1 = 0: no esta
	jp z,sin_msxdos		;c037   ; sin MSX-DOS
	ld de,00100h		;c03a   ; la zona de transferencia...
	ld c,01ah		;c03d   ; ...BDOS 0x1A, en 0x0100
	call 0f37dh		;c03f
	ld hl,00001h		;c042   ; registros de un byte
	ld (0c0adh),hl		;c045   ; en el FCB
	ld hl,03f00h		;c048   ; hasta 0x3F00 bytes
	ld de,0c09fh		;c04b   ; el FCB
	ld c,027h		;c04e   ; BDOS 0x27: lectura aleatoria de bloque
	call 0f37dh		;c050
	jp 00100h		;c053   ; a MSX-DOS

; ----------------------------------------------------------------------
; DATOS rutina_basic: la direccion 0xC058 y un trozo de codigo que la usa
;   (`call 0` -parcheado con DE-, `ld a,c / and 0xFE / cp 2 / jp nz,0xC06A`):
;   lo que el Disk BASIC llama por el puntero de 0xC026
;   0xc056..0xc063  (13 bytes)
DATA_rutina_basic:
	defb 058h,0c0h,0cdh,000h,000h,079h,0e6h,0feh,0feh,002h,0c2h,06ah,0c0h	; c056  X....y.....j.

; ======================================================================
; CODIGO 0xc063..0xc079  (22 bytes)
; ======================================================================


sin_msxdos:		; sin MSXDOS.SYS: si no se pidio MSX-DOS, al BASIC (0x4022); si se pidio, "Boot error" y a esperar una tecla para reintentar
	ld a,(0c0c4h)		;c063   ; se pidio MSX-DOS?
	and a			;c066
	jp z,04022h		;c067   ; no: al BASIC, que ejecutara AUTOEXEC.BAS
	ld de,0c079h		;c06a   ; el texto de error
	ld c,009h		;c06d   ; BDOS 0x09: escribe hasta el `$`
	call 0f37dh		;c06f
	ld c,007h		;c072   ; BDOS 0x07: espera una tecla
	call 0f37dh		;c074
	jr $-76		;c077   ; y otra vez a buscar MSXDOS.SYS

; ----------------------------------------------------------------------
; DATOS texto_error: "Boot error", CR LF, "Press any key for retry", CR LF y
;   el `$` de fin
;   0xc079..0xc09f  (38 bytes)
DATA_texto_error:
	defb 042h,06fh,06fh,074h,020h,065h,072h,072h,06fh,072h,00dh,00ah,050h,072h,065h,073h	; c079  Boot error..Pres
	defb 073h,020h,061h,06eh,079h,020h,06bh,065h,079h,020h,066h,06fh,072h,020h,072h,065h	; c089  s any key for re
	defb 074h,072h,079h,00dh,00ah,024h	; c099

; ----------------------------------------------------------------------
; DATOS fcb: el FCB de MSXDOS.SYS (unidad 0, "MSXDOS  SYS") y ceros hasta el
;   final del sector
;   0xc09f..0xc200  (353 bytes)
DATA_fcb:
	defb 000h,04dh,053h,058h,044h,04fh,053h,020h,020h,053h,059h,053h,000h,000h,000h,000h	; c09f  .MSXDOS  SYS....
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c0af  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c0bf  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c0cf  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c0df  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c0ef  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c0ff  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c10f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c11f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c12f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c13f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c14f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c15f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c16f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c17f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c18f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c19f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c1af  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c1bf  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c1cf  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c1df  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c1ef  ................
	defb 000h	; c1ff
