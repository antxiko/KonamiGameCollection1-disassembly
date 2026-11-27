; ==========================================================================
; Konami Game Collection - vol1_d1 - gancho_j0 (se ejecuta en 0xC800)
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x0c800


; ======================================================================
; CODIGO 0xc800..0xc900  (256 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; =====  El gancho de Konami's Boxing (sector 0x300 en 0xC800)  =====
; ----------------------------------------------------------------------
interrupcion:		; la interrupcion del juego: el motor de sonido (motor_scc), y si el juego no esta ya dentro, sus dos rutinas de cada cuadro (0x444C y 0x4058); vuelve sin `ei`
	call 0013eh		;c800   ; BIOS RDVDP - Reads VDP status register | lee el estado del VDP
	ld hl,0d506h		;c803   ; 0xD506: 1 mientras se atiende
	ld a,(hl)			;c806
	and a			;c807
	ret nz			;c808   ; ya habia una a medias
	inc (hl)			;c809   ; marca: dentro
	call motor_scc		;c80a   ; el motor de sonido
	xor a			;c80d   ; fuera
	ld (0d506h),a		;c80e
	ld hl,0e005h		;c811   ; 0xE005: la marca del propio juego
	bit 0,(hl)		;c814
	jr nz,L_C824		;c816   ; el juego aun no acabo su paso
	inc (hl)			;c818   ; marca del juego
	ei			;c819   ; interrupciones abiertas
	call 0444ch		;c81a   ; rutina del juego (0x444C)
	call 04058h		;c81d   ; rutina del juego (0x4058)
	xor a			;c820
	ld (0e005h),a		;c821   ; 0xE005 a cero
L_C824:
	call 0013eh		;c824   ; BIOS RDVDP - Reads VDP status register | lee el estado del VDP
	ret			;c827   ; sin `ei` (los ganchos de Antarctic y Yie Ar Kung-Fu lo llevan)
suena:		; la orden de sonido de Knightmare (19 `call` y 8 `jp` a 0xC828): guarda todos los registros y va a suena_a
	push af			;c828   ; guarda AF, BC, HL y DE...
	push bc			;c829   ; ...y los de recambio
	push hl			;c82a
	push de			;c82b
	exx			;c82c   ; ...y los de recambio
	push bc			;c82d
	push hl			;c82e
	push de			;c82f
	call suena_a		;c830   ; el trabajo
	pop de			;c833   ; los saca en orden inverso
	pop hl			;c834
	pop bc			;c835
	exx			;c836   ; los normales
	pop de			;c837
	pop hl			;c838
	pop bc			;c839
	pop af			;c83a
	ei			;c83b   ; interrupciones abiertas
	ret			;c83c
suena_a:		; con el cartucho de sonido, la orden de la imagen SCC (0x4003, A = el sonido); sin el, la de la ROM (0x4878)
	push af			;c83d
	ld a,(0d514h)		;c83e   ; el cartucho de sonido
	cp 0ffh		;c841
	jr z,suena_rom		;c843   ; no esta
	ld h,080h		;c845   ; el cartucho en la pagina 2...
	call 00024h		;c847   ; BIOS ENASLT - Switches to specified slot and page definitively
	ld a,(0d514h)		;c84a   ; ...y en la pagina 1
	ld h,040h		;c84d   ; ...en la pagina 1
	call 00024h		;c84f   ; BIOS ENASLT - Switches to specified slot and page definitively
	pop af			;c852   ; A = el sonido
	call 04003h		;c853   ; imagen SCC: la orden de sonido
	ld a,(0f342h)		;c856   ; la RAM en la pagina 1
	ld h,040h		;c859
	call 00024h		;c85b   ; BIOS ENASLT - Switches to specified slot and page definitively
	ld a,(0f343h)		;c85e   ; y en la pagina 2
	ld h,080h		;c861
	call 00024h		;c863   ; BIOS ENASLT - Switches to specified slot and page definitively
	ret			;c866
suena_rom:		; sin cartucho: la orden de la ROM
	pop af			;c867
	jp 04878h		;c868   ; 0x4878
suena_2:		; la otra orden de sonido de Knightmare (10 `call` y 7 `jp` a 0xC86B): como suena, con 0x4009 de la imagen SCC o 0x4883 de la ROM
	push af			;c86b   ; guarda AF, BC, HL y DE...
	push bc			;c86c
	push hl			;c86d
	push de			;c86e
	exx			;c86f   ; ...y los de recambio
	push bc			;c870
	push hl			;c871
	push de			;c872
	call suena_2_a		;c873   ; el trabajo
	pop de			;c876   ; los saca en orden inverso
	pop hl			;c877
	pop bc			;c878
	exx			;c879   ; los normales
	pop de			;c87a
	pop hl			;c87b
	pop bc			;c87c
	pop af			;c87d
	ei			;c87e   ; interrupciones abiertas
	ret			;c87f
suena_2_a:		; con el cartucho, 0x4009 de la imagen SCC; sin el, 0x4883
	push af			;c880
	ld a,(0d514h)		;c881   ; el cartucho de sonido
	cp 0ffh		;c884
	jr z,suena_2_rom		;c886   ; no esta
	ld h,080h		;c888   ; el cartucho en la pagina 2...
	call 00024h		;c88a   ; BIOS ENASLT - Switches to specified slot and page definitively
	ld a,(0d514h)		;c88d   ; ...y en la pagina 1
	ld h,040h		;c890
	call 00024h		;c892   ; BIOS ENASLT - Switches to specified slot and page definitively
	pop af			;c895   ; A = el sonido
	call 04009h		;c896   ; imagen SCC: la segunda orden
	ld a,(0f342h)		;c899   ; la RAM en la pagina 1
	ld h,040h		;c89c
	call 00024h		;c89e   ; BIOS ENASLT - Switches to specified slot and page definitively
	ld a,(0f343h)		;c8a1   ; y en la pagina 2
	ld h,080h		;c8a4
	call 00024h		;c8a6   ; BIOS ENASLT - Switches to specified slot and page definitively
	ret			;c8a9
suena_2_rom:		; sin cartucho: la orden de la ROM
	pop af			;c8aa
	jp 04883h		;c8ab   ; 0x4883
motor_scc:		; una vez por cuadro: el motor de la imagen SCC (0x4006); sin cartucho, el de la ROM (0x4937)
	di			;c8ae
	ld a,(0d514h)		;c8af   ; el cartucho de sonido
	cp 0ffh		;c8b2
	jp z,04937h		;c8b4   ; no esta: el de la ROM
	ld h,080h		;c8b7   ; el cartucho en la pagina 2...
	call 00024h		;c8b9   ; BIOS ENASLT - Switches to specified slot and page definitively
	ld a,(0d514h)		;c8bc   ; ...y en la pagina 1
	ld h,040h		;c8bf
	call 00024h		;c8c1   ; BIOS ENASLT - Switches to specified slot and page definitively
	call 04006h		;c8c4   ; imagen SCC: el motor, un cuadro
	ld a,(0f342h)		;c8c7   ; la RAM en la pagina 1
	ld h,040h		;c8ca
	call 00024h		;c8cc   ; BIOS ENASLT - Switches to specified slot and page definitively
	ld a,(0f343h)		;c8cf   ; y en la pagina 2
	ld h,080h		;c8d2
	jp 00024h		;c8d4   ; BIOS ENASLT - Switches to specified slot and page definitively
inicia_scc:		; la llama Knightmare una vez: llama a 0x492E de la ROM con A = 0xB8 y, con el cartucho, CALSLT a 0x4000 de la imagen SCC (su arranque del sonido)
	ld a,0b8h		;c8d7
	call 0492eh		;c8d9
	ld a,(0d514h)		;c8dc   ; el cartucho de sonido
	cp 0ffh		;c8df
	jr z,L_C8FB		;c8e1   ; no esta
	ld h,080h		;c8e3   ; el cartucho en la pagina 2
	call 00024h		;c8e5   ; BIOS ENASLT - Switches to specified slot and page definitively
	ld iy,(0d513h)		;c8e8   ; IY alto = la ranura (0xD514)
	ld ix,04000h		;c8ec   ; 0x4000 de la imagen SCC
	call 0001ch		;c8f0   ; BIOS CALSLT - Executes inter-slot call | CALSLT
	ld a,(0f343h)		;c8f3   ; la RAM en la pagina 2
	ld h,080h		;c8f6
	jp 00024h		;c8f8   ; BIOS ENASLT - Switches to specified slot and page definitively
L_C8FB:
	ld a,03dh		;c8fb
	jp suena		;c8fd

; ----------------------------------------------------------------------
; DATOS relleno: bandas de dieciseis 0x00 y dieciseis 0xFF hasta el final del
;   sector; Knightmare solo llama a 0xC828, 0xC86B y 0xC8D7, y el trazado no
;   llega aqui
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
