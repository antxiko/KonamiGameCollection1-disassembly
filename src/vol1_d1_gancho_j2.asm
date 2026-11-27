; ==========================================================================
; Konami Game Collection - vol1_d1 - gancho_j2 (se ejecuta en 0xC800)
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x0c800


; ======================================================================
; CODIGO 0xc800..0xc8bf  (191 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; =====  El gancho de Konami's Boxing (sector 0x300 en 0xC800)  =====
; ----------------------------------------------------------------------
interrupcion:		; la interrupcion del juego: el motor de sonido (motor_scc), y si el juego no esta ya dentro, sus dos rutinas de cada cuadro (0x44C4 y 0x4041); vuelve con `ei` (0xC827)
	call 0013eh		;c800   ; BIOS RDVDP - Reads VDP status register | lee el estado del VDP
	ld hl,0d506h		;c803   ; 0xD506: 1 mientras se atiende
	ld a,(hl)			;c806
	and a			;c807
	ret nz			;c808   ; ya habia una a medias
	inc (hl)			;c809   ; marca: dentro
	call motor_scc		;c80a   ; el motor de sonido
	xor a			;c80d   ; fuera
	ld (0d506h),a		;c80e
	ld hl,0e006h		;c811   ; 0xE006: la marca del propio juego
	bit 0,(hl)		;c814
	jr nz,L_C824		;c816   ; el juego aun no acabo su paso
	inc (hl)			;c818   ; marca del juego
	ei			;c819   ; interrupciones abiertas
	call 044c4h		;c81a   ; rutina del juego (0x44C4)
	call 04041h		;c81d   ; rutina del juego (0x4041)
	xor a			;c820
	ld (0e006h),a		;c821   ; 0xE006 a cero
L_C824:
	call 0013eh		;c824   ; BIOS RDVDP - Reads VDP status register | lee el estado del VDP
	ei			;c827
	ret			;c828
suena:		; la orden de sonido de Yie Ar Kung-Fu, la unica (20 `call` y 1 `jp` a 0xC829): guarda todos los registros y va a suena_a
	push af			;c829   ; guarda AF, BC, HL y DE...
	push bc			;c82a   ; ...y los de recambio
	push hl			;c82b
	push de			;c82c
	exx			;c82d   ; ...y los de recambio
	push bc			;c82e
	push hl			;c82f
	push de			;c830
	call suena_a		;c831   ; el trabajo
	pop de			;c834   ; los saca en orden inverso
	pop hl			;c835
	pop bc			;c836
	exx			;c837   ; los normales
	pop de			;c838
	pop hl			;c839
	pop bc			;c83a
	pop af			;c83b
	ei			;c83c   ; interrupciones abiertas
	ret			;c83d
suena_a:		; con el cartucho, 0x4003 de la imagen SCC (A = el sonido); sin el, 0x7B63 de la ROM
	push af			;c83e
	ld a,(0d514h)		;c83f   ; el cartucho de sonido
	cp 0ffh		;c842
	jr z,suena_rom		;c844   ; no esta
	ld h,080h		;c846   ; el cartucho en la pagina 2...
	call 00024h		;c848   ; BIOS ENASLT - Switches to specified slot and page definitively
	ld a,(0d514h)		;c84b   ; ...y en la pagina 1
	ld h,040h		;c84e   ; ...en la pagina 1
	call 00024h		;c850   ; BIOS ENASLT - Switches to specified slot and page definitively
	pop af			;c853   ; A = el sonido
	call 04003h		;c854   ; imagen SCC: la orden de sonido (0x4003)
	ld a,(0f342h)		;c857   ; la RAM en la pagina 1
	ld h,040h		;c85a
	call 00024h		;c85c   ; BIOS ENASLT - Switches to specified slot and page definitively
	ld a,(0f343h)		;c85f   ; y en la pagina 2
	ld h,080h		;c862
	call 00024h		;c864   ; BIOS ENASLT - Switches to specified slot and page definitively
	ret			;c867
suena_rom:		; sin cartucho: la orden de la ROM
	pop af			;c868
	jp 07b63h		;c869   ; 0x7B63
motor_scc:		; una vez por cuadro: el motor de la imagen SCC (0x4006); sin cartucho, el de la ROM (0x7BF3)
	di			;c86c
	ld a,(0d514h)		;c86d   ; el cartucho de sonido
	cp 0ffh		;c870
	jp z,07bf3h		;c872   ; no esta: el de la ROM
	ld h,080h		;c875   ; el cartucho en la pagina 2...
	call 00024h		;c877   ; BIOS ENASLT - Switches to specified slot and page definitively
	ld a,(0d514h)		;c87a   ; ...y en la pagina 1
	ld h,040h		;c87d
	call 00024h		;c87f   ; BIOS ENASLT - Switches to specified slot and page definitively
	call 04006h		;c882   ; imagen SCC: el motor, un cuadro
	ld a,(0f342h)		;c885   ; la RAM en la pagina 1
	ld h,040h		;c888
	call 00024h		;c88a   ; BIOS ENASLT - Switches to specified slot and page definitively
	ld a,(0f343h)		;c88d   ; y en la pagina 2
	ld h,080h		;c890
	jp 00024h		;c892   ; BIOS ENASLT - Switches to specified slot and page definitively
inicia_scc:		; la llama Yie Ar Kung-Fu una vez: llama a 0x7BEA de la ROM con A = 0xB8; sin cartucho, el sonido 0x92 por suena; con el, CALSLT a 0x4000 de la imagen SCC (su arranque del sonido)# --- A MANO: inicia_scc ---
	ld a,0b8h		;c895   ; A = 0xB8...
	call 07beah		;c897   ; ...a 0x7BEA de la ROM
	ld a,(0d514h)		;c89a   ; el cartucho de sonido
	cp 0ffh		;c89d
	ld a,092h		;c89f   ; sin el, el sonido 0x92...
	jp z,suena		;c8a1   ; ...por suena
	ld a,(0d514h)		;c8a4
	ld h,080h		;c8a7   ; el cartucho en la pagina 2
	call 00024h		;c8a9   ; BIOS ENASLT - Switches to specified slot and page definitively
	ld iy,(0d513h)		;c8ac   ; IY alto = la ranura (0xD514)
	ld ix,04000h		;c8b0   ; 0x4000 de la imagen SCC
	call 0001ch		;c8b4   ; BIOS CALSLT - Executes inter-slot call | CALSLT
	ld a,(0f343h)		;c8b7   ; la RAM en la pagina 2
	ld h,080h		;c8ba
	jp 00024h		;c8bc   ; BIOS ENASLT - Switches to specified slot and page definitively

; ----------------------------------------------------------------------
; DATOS restos_de_codigo: 55 bytes de codigo sin principio: otra copia del
;   final de motor_scc y de una rutina como la de 0xC895 (ENASLT, CALSLT a
;   0x4000 de la imagen SCC); Yie Ar Kung-Fu solo llama a 0xC829 y 0xC895
;   0xc8bf..0xc8f6  (55 bytes)
DATA_restos_de_codigo:
	defb 0d5h,026h,040h,0cdh,024h,000h,0cdh,006h,040h,03ah,042h,0f3h,026h,040h,0cdh,024h	; c8bf  .&@.$...@:B.&@.$
	defb 000h,03ah,043h,0f3h,026h,080h,0c3h,024h,000h,03ah,014h,0d5h,0feh,0ffh,0c8h,026h	; c8cf  .:C.&..$.:.....&
	defb 080h,0cdh,024h,000h,0fdh,02ah,013h,0d5h,0ddh,021h,000h,040h,0cdh,01ch,000h,03ah	; c8df  ..$..*...!.@...:
	defb 043h,0f3h,026h,080h,0c3h,024h,000h	; c8ef

; ----------------------------------------------------------------------
; DATOS stubs: `ld a,0x25 / jp 0xC829` y `ld a,0x3D / jp 0xC828`, iguales en
;   los ganchos de Antarctic, Yie Ar Kung-Fu y Yie Ar Kung-Fu II, y seis
;   ceros: ningun byte del juego nombra 0xC8F6 ni 0xC8FB
;   0xc8f6..0xc900  (10 bytes)
DATA_stubs:
	defb 03eh,025h,0c3h,029h,0c8h,03eh,03dh,0c3h,028h,0c8h	; c8f6  >%.).>=.(.

; ----------------------------------------------------------------------
; DATOS relleno: bandas de dieciseis 0x00 y dieciseis 0xFF hasta el final del
;   sector
;   0xc900..0xca00  (256 bytes)
DATA_relleno:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c900  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; c910  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c920  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; c930  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; c940  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c950  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; c960  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c970  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c980  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; c990  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c9a0  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; c9b0  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; c9c0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c9d0  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; c9e0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c9f0  ................
