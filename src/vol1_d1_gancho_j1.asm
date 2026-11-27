; ==========================================================================
; Konami Game Collection - vol1_d1 - gancho_j1 (se ejecuta en 0xC800)
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x0c800


; ======================================================================
; CODIGO 0xc800..0xc8e0  (224 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; =====  El gancho de Konami's Boxing (sector 0x300 en 0xC800)  =====
; ----------------------------------------------------------------------
interrupcion:		; la interrupcion de Antarctic Adventure: el motor de sonido (motor_scc) si 0xE000 no es cero, y si el juego no esta ya dentro, sus dos rutinas de cada cuadro (0x4046 y 0x40A9)
	call 0013eh		;c800   ; BIOS RDVDP - Reads VDP status register | lee el estado del VDP
	ld hl,0d506h		;c803   ; 0xD506: 1 mientras se atiende
	ld a,(hl)			;c806
	and a			;c807
	ret nz			;c808   ; ya habia una a medias
	inc (hl)			;c809   ; marca: dentro
	ld a,(0e000h)		;c80a   ; 0xE000: el estado del juego
	or a			;c80d   ; con 0 no suena nada
	call nz,motor_scc		;c80e   ; el motor de sonido
	xor a			;c811   ; fuera
	ld (0d506h),a		;c812
	ld hl,0e005h		;c815   ; 0xE005: la marca del propio juego
	ld a,(hl)			;c818
	and a			;c819   ; a medias?
	jr nz,L_C84B		;c81a   ; el juego aun no acabo su paso
	inc (hl)			;c81c   ; marca del juego
	ld a,(0e000h)		;c81d   ; el estado otra vez
	cp 00ch		;c820   ; del 0x0C en adelante...
	jr nc,L_C840		;c822   ; ...solo las dos rutinas de cada cuadro
	ld a,(0e140h)		;c824   ; 0xE140 + 0xE142
	ld hl,0e142h		;c827
	add a,(hl)			;c82a
	jr nz,L_C830		;c82b   ; si no da cero, sin 0x4C26
	call 04c26h		;c82d   ; rutina del juego (0x4C26)
L_C830:
	call 045d4h		;c830   ; rutina del juego (0x45D4)
	ld a,(0e081h)		;c833   ; 0xE081, bit 7...
	bit 7,a		;c836
	ld a,000h		;c838   ; ...pasa a 0xE0FC como 0 o 1
	jr z,L_C83D		;c83a
	inc a			;c83c
L_C83D:
	ld (0e0fch),a		;c83d   ; 0xE0FC
L_C840:
	ei			;c840   ; interrupciones abiertas
	call 04046h		;c841   ; rutina del juego (0x4046)
	call 040a9h		;c844   ; rutina del juego (0x40A9)
	xor a			;c847
	ld (0e005h),a		;c848   ; 0xE005 a cero
L_C84B:
	call 0013eh		;c84b   ; BIOS RDVDP - Reads VDP status register | lee el estado del VDP (la ROM, si tenia el bit 7, volvia a llamar a 0x7993)
	ei			;c84e   ; interrupciones abiertas
	ret			;c84f
suena:		; la orden de sonido de Antarctic Adventure, la unica (13 `call` a 0xC850): guarda todos los registros y va a suena_a
	push af			;c850   ; guarda AF, BC, HL y DE...
	push bc			;c851   ; ...y los de recambio
	push hl			;c852
	push de			;c853
	exx			;c854   ; ...y los de recambio
	push bc			;c855
	push hl			;c856
	push de			;c857
	call suena_a		;c858   ; el trabajo
	pop de			;c85b   ; los saca en orden inverso
	pop hl			;c85c
	pop bc			;c85d
	exx			;c85e   ; los normales
	pop de			;c85f
	pop hl			;c860
	pop bc			;c861
	pop af			;c862
	ei			;c863   ; interrupciones abiertas
	ret			;c864
suena_a:		; con el cartucho, 0x4003 de la imagen SCC (A = el sonido); sin el, 0x792C de la ROM
	push af			;c865
	ld a,(0d514h)		;c866   ; el cartucho de sonido
	cp 0ffh		;c869
	jr z,suena_rom		;c86b   ; no esta
	ld h,080h		;c86d   ; el cartucho en la pagina 2...
	call 00024h		;c86f   ; BIOS ENASLT - Switches to specified slot and page definitively
	ld a,(0d514h)		;c872   ; ...y en la pagina 1
	ld h,040h		;c875   ; ...en la pagina 1
	call 00024h		;c877   ; BIOS ENASLT - Switches to specified slot and page definitively
	pop af			;c87a   ; A = el sonido
	call 04003h		;c87b   ; imagen SCC: la orden de sonido (0x4003)
	ld a,(0f342h)		;c87e   ; la RAM en la pagina 1
	ld h,040h		;c881
	call 00024h		;c883   ; BIOS ENASLT - Switches to specified slot and page definitively
	ld a,(0f343h)		;c886   ; y en la pagina 2
	ld h,080h		;c889
	call 00024h		;c88b   ; BIOS ENASLT - Switches to specified slot and page definitively
	ret			;c88e
suena_rom:		; sin cartucho: la orden de la ROM
	pop af			;c88f
	jp 0792ch		;c890   ; 0x792C
motor_scc:		; una vez por cuadro: el motor de la imagen SCC (0x4006); sin cartucho, el de la ROM (0x7993)
	di			;c893
	ld a,(0d514h)		;c894   ; el cartucho de sonido
	cp 0ffh		;c897
	jp z,07993h		;c899   ; no esta: el de la ROM
	ld h,080h		;c89c   ; el cartucho en la pagina 2...
	call 00024h		;c89e   ; BIOS ENASLT - Switches to specified slot and page definitively
	ld a,(0d514h)		;c8a1   ; ...y en la pagina 1
	ld h,040h		;c8a4
	call 00024h		;c8a6   ; BIOS ENASLT - Switches to specified slot and page definitively
	call 04006h		;c8a9   ; imagen SCC: el motor, un cuadro
	ld a,(0f342h)		;c8ac   ; la RAM en la pagina 1
	ld h,040h		;c8af
	call 00024h		;c8b1   ; BIOS ENASLT - Switches to specified slot and page definitively
	ld a,(0f343h)		;c8b4   ; y en la pagina 2
	ld h,080h		;c8b7
	jp 00024h		;c8b9   ; BIOS ENASLT - Switches to specified slot and page definitively
inicia_scc:		; la llama Antarctic Adventure una vez: con el cartucho, CALSLT a 0x4000 de la imagen SCC (su arranque del sonido); sin el, el sonido 0x95 por suena# --- A MANO: lo propio de la interrupcion de Antarctic Adventure ---
	ld a,(0d514h)		;c8bc   ; el cartucho de sonido
	cp 0ffh		;c8bf
	jr z,L_C8DB		;c8c1   ; no esta
	ld h,080h		;c8c3   ; el cartucho en la pagina 2
	call 00024h		;c8c5   ; BIOS ENASLT - Switches to specified slot and page definitively
	ld iy,(0d513h)		;c8c8   ; IY alto = la ranura (0xD514)
	ld ix,04000h		;c8cc   ; 0x4000 de la imagen SCC
	call 0001ch		;c8d0   ; BIOS CALSLT - Executes inter-slot call | CALSLT
	ld a,(0f343h)		;c8d3   ; la RAM en la pagina 2
	ld h,080h		;c8d6
	jp 00024h		;c8d8   ; BIOS ENASLT - Switches to specified slot and page definitively
L_C8DB:
	ld a,095h		;c8db   ; sin cartucho: el sonido 0x95...
	jp suena		;c8dd   ; ...por suena

; ----------------------------------------------------------------------
; DATOS restos_de_codigo: 22 bytes de codigo sin principio: el final de una
;   rutina como la de 0xC895 del gancho de Yie Ar Kung-Fu (ENASLT, CALSLT a
;   0x4000 de la imagen SCC, la RAM otra vez); Antarctic solo llama a 0xC850 y
;   0xC8BC
;   0xc8e0..0xc8f6  (22 bytes)
DATA_restos_de_codigo:
	defb 0cdh,024h,000h,0fdh,02ah,013h,0d5h,0ddh,021h,000h,040h,0cdh,01ch,000h,03ah,043h	; c8e0  .$..*...!.@...:C
	defb 0f3h,026h,080h,0c3h,024h,000h	; c8f0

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
