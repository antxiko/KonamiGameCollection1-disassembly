; ==========================================================================
; Konami Game Collection - vol1_d1 - gancho_j3 (se ejecuta en 0xC800)
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x0c800


; ======================================================================
; CODIGO 0xc800..0xc8f6  (246 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; =====  El gancho de Konami's Boxing (sector 0x300 en 0xC800)  =====
; ----------------------------------------------------------------------
interrupcion:		; la interrupcion del juego: el motor de sonido (motor_scc), y si el juego no esta ya dentro, sus dos rutinas de cada cuadro (0x48D5 y 0x4044); vuelve sin `ei`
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
	jr nz,L_C825		;c816   ; el juego aun no acabo su paso
	inc (hl)			;c818   ; marca del juego
	ei			;c819   ; interrupciones abiertas
	call 048d5h		;c81a   ; rutina del juego (0x48D5)
	call 04044h		;c81d   ; rutina del juego (0x4044)
	ld a,000h		;c820
	ld (0e005h),a		;c822   ; 0xE005 a cero
L_C825:
	call 0013eh		;c825   ; BIOS RDVDP - Reads VDP status register | lee el estado del VDP
	ret			;c828   ; sin `ei` (los ganchos de Antarctic y Yie Ar Kung-Fu lo llevan)
suena:		; la orden de sonido de Yie Ar Kung-Fu II (12 `call` y 2 `jp` a 0xC829): guarda todos los registros y va a suena_a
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
suena_a:		; con el cartucho de sonido, la orden de la imagen SCC (0x4003, A = el sonido); sin el, la de la ROM (0xB83A)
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
	call 04003h		;c854   ; imagen SCC: la orden de sonido
	ld a,(0f342h)		;c857   ; la RAM en la pagina 1
	ld h,040h		;c85a
	call 00024h		;c85c   ; BIOS ENASLT - Switches to specified slot and page definitively
	ld a,(0f343h)		;c85f   ; y en la pagina 2
	ld h,080h		;c862
	call 00024h		;c864   ; BIOS ENASLT - Switches to specified slot and page definitively
	ret			;c867
suena_rom:		; sin cartucho: la orden de la ROM
	pop af			;c868
	jp 0b83ah		;c869   ; 0xB83A
suena_2:		; la otra orden de sonido de Yie Ar Kung-Fu II (14 `call` y 9 `jp` a 0xC86C): como suena, con 0x4009 de la imagen SCC o 0xB845 de la ROM
	push af			;c86c   ; guarda AF, BC, HL y DE...
	push bc			;c86d
	push hl			;c86e
	push de			;c86f
	exx			;c870   ; ...y los de recambio
	push bc			;c871
	push hl			;c872
	push de			;c873
	call suena_2_a		;c874   ; el trabajo
	pop de			;c877   ; los saca en orden inverso
	pop hl			;c878
	pop bc			;c879
	exx			;c87a   ; los normales
	pop de			;c87b
	pop hl			;c87c
	pop bc			;c87d
	pop af			;c87e
	ei			;c87f   ; interrupciones abiertas
	ret			;c880
suena_2_a:		; con el cartucho, 0x4009 de la imagen SCC; sin el, 0xB845
	push af			;c881
	ld a,(0d514h)		;c882   ; el cartucho de sonido
	cp 0ffh		;c885
	jr z,suena_2_rom		;c887   ; no esta
	ld h,080h		;c889   ; el cartucho en la pagina 2...
	call 00024h		;c88b   ; BIOS ENASLT - Switches to specified slot and page definitively
	ld a,(0d514h)		;c88e   ; ...y en la pagina 1
	ld h,040h		;c891
	call 00024h		;c893   ; BIOS ENASLT - Switches to specified slot and page definitively
	pop af			;c896   ; A = el sonido
	call 04009h		;c897   ; imagen SCC: la segunda orden
	ld a,(0f342h)		;c89a   ; la RAM en la pagina 1
	ld h,040h		;c89d
	call 00024h		;c89f   ; BIOS ENASLT - Switches to specified slot and page definitively
	ld a,(0f343h)		;c8a2   ; y en la pagina 2
	ld h,080h		;c8a5
	call 00024h		;c8a7   ; BIOS ENASLT - Switches to specified slot and page definitively
	ret			;c8aa
suena_2_rom:		; sin cartucho: la orden de la ROM
	pop af			;c8ab
	jp 0b845h		;c8ac   ; 0xB845
motor_scc:		; una vez por cuadro: el motor de la imagen SCC (0x4006); sin cartucho, el de la ROM (0xB8F9)
	di			;c8af
	ld a,(0d514h)		;c8b0   ; el cartucho de sonido
	cp 0ffh		;c8b3
	jp z,0b8f9h		;c8b5   ; no esta: el de la ROM
	ld h,080h		;c8b8   ; el cartucho en la pagina 2...
	call 00024h		;c8ba   ; BIOS ENASLT - Switches to specified slot and page definitively
	ld a,(0d514h)		;c8bd   ; ...y en la pagina 1
	ld h,040h		;c8c0
	call 00024h		;c8c2   ; BIOS ENASLT - Switches to specified slot and page definitively
	call 04006h		;c8c5   ; imagen SCC: el motor, un cuadro
	ld a,(0f342h)		;c8c8   ; la RAM en la pagina 1
	ld h,040h		;c8cb
	call 00024h		;c8cd   ; BIOS ENASLT - Switches to specified slot and page definitively
	ld a,(0f343h)		;c8d0   ; y en la pagina 2
	ld h,080h		;c8d3
	jp 00024h		;c8d5   ; BIOS ENASLT - Switches to specified slot and page definitively
inicia_scc:		; la llama Yie Ar Kung-Fu II una vez: con el cartucho, CALSLT a 0x4000 de la imagen SCC (su arranque del sonido)
	ld a,(0d514h)		;c8d8   ; el cartucho de sonido
	cp 0ffh		;c8db
	ret z			;c8dd   ; no esta: nada
	ld h,080h		;c8de   ; el cartucho en la pagina 2
	call 00024h		;c8e0   ; BIOS ENASLT - Switches to specified slot and page definitively
	ld iy,(0d513h)		;c8e3   ; IY alto = la ranura (0xD514)
	ld ix,04000h		;c8e7   ; 0x4000 de la imagen SCC
	call 0001ch		;c8eb   ; BIOS CALSLT - Executes inter-slot call | CALSLT
	ld a,(0f343h)		;c8ee   ; la RAM en la pagina 2
	ld h,080h		;c8f1
	jp 00024h		;c8f3   ; BIOS ENASLT - Switches to specified slot and page definitively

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
