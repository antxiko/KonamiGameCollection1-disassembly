; ==========================================================================
; Konami Game Collection - vol1_d1 - cargador (se ejecuta en 0xC100)
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x0c100


; ----------------------------------------------------------------------
; Direcciones que solo aparecen como VALOR -en un `ld`, no en
; un salto-: son punteros que el codigo se pasa o numeros que
; casualmente coinciden con una direccion. No hay nada que
; trazar en ellas; el equ existe para que el listado ensamble.
; ----------------------------------------------------------------------
lcd7bh:	equ 0x0cd7b

; ======================================================================
; CODIGO 0xc100..0xc1b9  (185 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; =====  El cargador (sectores 1-8 en 0xC100): menu, proteccion y carga de los juegos  =====
; ----------------------------------------------------------------------
cargador:		; lo salta el arranque: prepara la RAM y el VDP, busca el cartucho de sonido, mira la proteccion y deja el menu andando por el gancho de interrupcion
	di			;c100
	im 1		;c101
	ld sp,0d7f0h		;c103   ; pila bajo 0xD7F0
	ld hl,0fd9fh		;c106   ; copia los 5 bytes de H.TIMI (0xFD9F) a 0xD7F0: el gancho del disco, para llamarlo luego
	ld de,0d7f0h		;c109   ; a 0xD7F0
	ld bc,00005h		;c10c   ; 5 bytes (un salto y un ret)
	ldir		;c10f   ; copia
	ld hl,0d300h		;c111
	ld de,0d301h		;c114   ; de uno al siguiente
	ld bc,003ffh		;c117   ; 0x400 bytes
	ld (hl),000h		;c11a   ; el primero a cero
	ldir		;c11c   ; y se arrastra
	ld hl,0d000h		;c11e
	ld de,0d001h		;c121
	ld bc,002ffh		;c124
	ld (hl),000h		;c127   ; el primero a cero
	ldir		;c129   ; y se arrastra
	ld hl,0d553h		;c12b   ; DISKVE (0xF323) apunta a 0xD553...
	ld (0f323h),hl		;c12e
	ld hl,L_C1AA		;c131   ; ...y 0xD553 a error_disco: si una lectura falla, se reintenta
	ld (0d553h),hl		;c134   ; la direccion de la rutina, en 0xD553
	ld a,0c9h		;c137
	ld (0fd9ah),a		;c139
	ld (0fd9fh),a		;c13c
	call inicio_vdp_psg		;c13f
	call busca_scc		;c142
	call proteccion		;c145
	xor a			;c148
	ld (0d550h),a		;c149
	call 0013eh		;c14c   ; BIOS RDVDP - Reads VDP status register
	di			;c14f
	ld b,000h		;c150
L_C152:
	push bc			;c152
	call 0d7f0h		;c153
	pop bc			;c156
	dec b			;c157
	jr nz,L_C152		;c158
	ld a,0c3h		;c15a
	ld (0fd9ah),a		;c15c
	ld hl,interrupcion		;c15f
	ld (0fd9bh),hl		;c162
	ei			;c165   ; y las interrupciones abiertas
espera:		; el cargador se queda aqui: todo lo demas lo hace la interrupcion
	jr espera		;c166   ; para siempre
interrupcion:		; H.KEYI, una vez por cuadro: el sonido y, si no se esta ya dentro, las teclas y el paso del menu
	call 0013eh		;c168   ; BIOS RDVDP - Reads VDP status register | lee el estado del VDP
	di			;c16b   ; sin interrupciones mientras se mira
	ld hl,0d506h		;c16c   ; 0xD506: 1 mientras se atiende una interrupcion
	ld a,(hl)			;c16f   ; la de antes
	and a			;c170   ; cero: no habia otra
	ld (hl),001h		;c171   ; marca: dentro
	jp nz,sal_interrupcion		;c173   ; si ya habia una a medias, se sale
	call motor_sonido		;c176   ; el motor de sonido del menu
	xor a			;c179   ; fuera
	ld (0d506h),a		;c17a   ; 0xD506 = 0
	di			;c17d   ; sin interrupciones
	ld hl,0d505h		;c17e   ; 0xD505: 1 mientras corre el paso del menu
	ld a,(hl)			;c181   ; el de antes
	and a			;c182   ; cero: no habia otro paso a medias
	jr nz,sal_interrupcion		;c183   ; el paso anterior aun no acabo: solo sonido
	inc (hl)			;c185   ; marca: dentro
	ei			;c186   ; se deja entrar la siguiente interrupcion (para el sonido)
	call L_C347		;c187   ; lee mando y teclado
	call paso_menu		;c18a   ; un paso de la maquina de estados del menu
	xor a			;c18d   ; fuera
	ld (0d505h),a		;c18e   ; 0xD505 = 0
sal_interrupcion:		; lee el estado del VDP y vuelve con las interrupciones abiertas
	call 0013eh		;c191   ; BIOS RDVDP - Reads VDP status register
	ei			;c194   ; interrupciones abiertas
	ret			;c195   ; vuelta
suma_hl:		; HL += A
	add a,l			;c196
	ld l,a			;c197   ; a L
	ret nc			;c198   ; sin acarreo, ya esta
	inc h			;c199   ; con acarreo, H + 1
	ret			;c19a
suma_de:		; DE += A
	add a,e			;c19b
	ld e,a			;c19c   ; a E
	ret nc			;c19d   ; sin acarreo, ya esta
	inc d			;c19e   ; con acarreo, D + 1
	ret			;c19f
salta_tabla:		; salta a la entrada A de la tabla de direcciones que va justo detras del call
	pop hl			;c1a0   ; HL = la tabla (la vuelta del call)
	add a,a			;c1a1   ; 2 bytes por entrada
	call suma_hl		;c1a2   ; HL = tabla + 2A
	ld a,(hl)			;c1a5   ; la palabra: el byte bajo...
	inc hl			;c1a6
	ld h,(hl)			;c1a7   ; ...y el alto
	ld l,a			;c1a8   ; HL = el destino
	jp (hl)			;c1a9   ; a la entrada A
L_C1AA:
	ld c,001h		;c1aa
	ret			;c1ac

; ----------------------------------------------------------------------
; -----  El menu: maquina de estados (0xD500 estado, 0xD501 subestado)  -----
; ----------------------------------------------------------------------
paso_menu:		; un paso del menu por cuadro: cuenta el cuadro y salta por el estado
	ld hl,0d503h		;c1ad   ; 0xD503: cuadros desde que empezo
	inc (hl)			;c1b0   ; un cuadro mas
	ld bc,(0d500h)		;c1b1   ; C = estado, B = subestado
	ld a,c			;c1b5   ; A = el estado
	call salta_tabla		;c1b6   ; por el estado: 0 portada, 1 "push space key", 2 prepara el menu, 3 el menu

; ----------------------------------------------------------------------
; DATOS tabla_estados: las rutinas de los 4 estados del menu, que salta_tabla
;   toma tras el `call`: 0 portada 0xC1C1, 1 espera el espacio 0xC205, 2
;   prepara el menu 0xC20D, 3 el menu 0xC221
;   0xc1b9..0xc1c1  (8 bytes)
DATA_tabla_estados:
	defw 0c1c1h,0c205h,0c20dh,0c221h	; c1b9  -> portada espera_espacio prepara_menu menu

; ======================================================================
; CODIGO 0xc1c1..0xc1c5  (4 bytes)
; ======================================================================


portada:		; estado 0, por el subestado: 0 pinta, 1 descubre el logotipo, 2 espera
	ld a,b			;c1c1   ; A = el subestado
	call salta_tabla		;c1c2   ; por el subestado

; ----------------------------------------------------------------------
; DATOS tabla_subestados_portada: las rutinas de los 3 subestados de la
;   portada (0xC1CB, 0xC1D6, 0xC1E9), tras el `call salta_tabla`
;   0xc1c5..0xc1cb  (6 bytes)
DATA_tabla_subestados_portada:
	defw 0c1cbh,0c1d6h,0c1e9h	; c1c5  -> portada_pinta portada_descubre portada_espera

; ======================================================================
; CODIGO 0xc1cb..0xc1fb  (48 bytes)
; ======================================================================


portada_pinta:		; subestado 0: VDP, pantalla en blanco y el logotipo sin colores
	call pon_vdp		;c1cb   ; los registros del VDP
	call borra_pantalla		;c1ce   ; borra sprites y tabla de nombres
	call L_C7E8		;c1d1   ; el logotipo y sus nombres
	jr $+44		;c1d4
portada_descubre:		; subestado 1: cada dos cuadros, una linea mas de color del logotipo; con espacio o disparo se salta al final
	ld a,(0d508h)		;c1d6   ; bits 4-5: espacio o disparo, recien pulsado
	and 030h		;c1d9   ; 0x30: bits 4 y 5
	jr nz,portada_acaba		;c1db   ; pulsado: se acaba la portada
	ld a,(0d503h)		;c1dd   ; solo los cuadros impares
	rra			;c1e0   ; el bit 0 al acarreo
	ret nc			;c1e1   ; cuadro par: nada
	call descubre_linea		;c1e2   ; una linea mas de color
	ret nz			;c1e5   ; aun faltan lineas
	xor a			;c1e6   ; el logotipo esta entero: espera 256 cuadros
	jr $+22		;c1e7
portada_espera:		; subestado 2: espera 0xD504 cuadros o espacio o disparo
	ld a,(0d508h)		;c1e9
	and 030h		;c1ec   ; bits 4 y 5
	jr nz,portada_acaba		;c1ee   ; pulsado: se acaba
	ld hl,0d504h		;c1f0   ; la cuenta
	dec (hl)			;c1f3   ; una menos
	ret nz			;c1f4   ; aun no
portada_acaba:		; la pantalla del titulo (pinta_pantalla, 0xA000, del modulo de graficos) y al estado 1; la fuente no: solo la pinta disco_b
	call 0a000h		;c1f5
	jp estado_mas		;c1f8

; ----------------------------------------------------------------------
; DATOS ld_a_20: un `ld a,0x20` suelto (en el Vol. 2, en 0xC3E2): ni el
;   trazado ni la ejecucion (menu, teclas y las cargas) pasan por aqui, y nada
;   lo apunta
;   0xc1fb..0xc1fd  (2 bytes)
DATA_ld_a_20:
	defb 03eh,020h	; c1fb

; ======================================================================
; CODIGO 0xc1fd..0xc25a  (93 bytes)
; ======================================================================


L_C1FD:
	ld (0d504h),a		;c1fd
L_C200:
	ld hl,0d501h		;c200
	inc (hl)			;c203
	ret			;c204
espera_espacio:		; estado 1: espera el espacio o el disparo (bits 4 y 5 de 0xD508) y pasa al estado 2. A diferencia del Vol. 2, no parpadea ningun texto: el "PUSH SPACE KEY" ya va dibujado en el titulo
	ld a,(0d508h)		;c205   ; espacio o disparo
	and 030h		;c208   ; bits 4 y 5
	ret z			;c20a   ; nada pulsado
	jr estado_mas		;c20b   ; al estado 2
prepara_menu:		; estado 2: borra, pinta la lista de juegos y el cursor
	call borra_pantalla		;c20d   ; borra sprites y nombres
	call pinta_menu		;c210   ; pinta el menu
	ld a,020h		;c213   ; 32 cuadros
	ld (0d504h),a		;c215   ; 0xD504
estado_mas:		; al estado siguiente, subestado 0
	ld hl,0d500h		;c218
	inc (hl)			;c21b   ; estado + 1
	xor a			;c21c
	ld (0d501h),a		;c21d   ; subestado 0
	ret			;c220
menu:		; estado 3
	jp menu_paso		;c221   ; el menu, por su paso
esconde_sprites:		; los 128 bytes de atributos de sprite (0x3B00) a 0xC3: los 32 fuera de la pantalla
	ld hl,03b00h		;c224   ; la tabla de atributos de sprite
	ld bc,00080h		;c227   ; 128 bytes (32 sprites x 4)
	ld a,0c3h		;c22a   ; Y = 0xC3: por debajo de la pantalla
	call 00056h		;c22c   ; BIOS FILVRM - Fills VRAM with value | FILVRM
	xor a			;c22f   ; A = 0
	ret			;c230
lee_tabla:		; HL = la palabra A de la tabla HL
	add a,a			;c231   ; 2 bytes por entrada
	add a,l			;c232   ; + L
	ld l,a			;c233
	jr nc,L_C237		;c234   ; sin acarreo
	inc h			;c236   ; con acarreo, H + 1
L_C237:
	ld a,(hl)			;c237   ; la palabra: el byte bajo...
	inc hl			;c238
	ld h,(hl)			;c239   ; ...y el alto
	ld l,a			;c23a
	ret			;c23b
lee_byte:		; A = el byte A de la tabla HL
	call suma_hl		;c23c   ; HL + A
	ld a,(hl)			;c23f   ; A = el byte
	ret			;c240
borra_pantalla:		; sprites fuera y la tabla de nombres (0x3800, 0x300 bytes) a cero
	call esconde_sprites		;c241
	ld hl,03800h		;c244   ; la tabla de nombres
	ld bc,00300h		;c247   ; 0x300 bytes (32 x 24)
	xor a			;c24a   ; a cero
	jp 00056h		;c24b   ; BIOS FILVRM - Fills VRAM with value | FILVRM y vuelve
L_C24E:
	ex af,af'			;c24e
	call 00053h		;c24f   ; BIOS SETWRT - Enables VDP to write | SETWRT: la VRAM a escribir desde HL
	exx			;c252
	ld a,(00007h)		;c253
	ld c,a			;c256   ; en C'
	exx			;c257
	ex af,af'			;c258
	ret			;c259

; ----------------------------------------------------------------------
; DATOS rutinas_vram_sueltas: las tres rutinas de VRAM del Vol. 2 (0xC451):
;   SETRD y puerto de lectura; LDIRVM con DE y HL cambiados; ese LDIRVM en los
;   tres tercios. Ni el trazado ni la ejecucion pasan por aqui, y nada las
;   apunta
;   0xc25a..0xc27b  (33 bytes)
DATA_rutinas_vram_sueltas:
	defb 0cdh,050h,000h,0d9h,03ah,006h,000h,04fh,0d9h,0c9h,0ebh,0c3h,05ch,000h,0d9h,006h	; c25a  .P..:..O....\...
	defb 003h,0d9h,0c5h,0d5h,0cdh,064h,0c2h,011h,000h,008h,019h,0d1h,0c1h,0d9h,010h,0f1h	; c26a  .....d..........
	defb 0c9h	; c27a

; ======================================================================
; CODIGO 0xc27b..0xc2b3  (56 bytes)
; ======================================================================


L_C27B:
	ld d,003h		;c27b   ; tres tercios
L_C27D:
	push bc			;c27d
	push de			;c27e
	call 00056h		;c27f   ; BIOS FILVRM - Fills VRAM with value | FILVRM
	ld de,00800h		;c282   ; el tercio siguiente: + 0x800
	add hl,de			;c285
	pop de			;c286
	pop bc			;c287
	dec d			;c288   ; uno menos
	jr nz,L_C27D		;c289
	ret			;c28b
L_C28C:
	ld b,003h		;c28c   ; tres tercios
L_C28E:
	push bc			;c28e
	push de			;c28f
	call rle_vram		;c290   ; descomprime DE en HL
	ld de,00800h		;c293   ; el tercio siguiente: + 0x800
	add hl,de			;c296
	pop de			;c297   ; DE otra vez al principio de los datos
	pop bc			;c298
	djnz L_C28E		;c299   ; uno menos
	ret			;c29b
texto:		; escribe en VRAM la lista de textos DE (palabra = direccion, bytes, 0xFE otra direccion, 0xFF fin)
	ld c,0ffh		;c29c   ; C = 0xFF: el texto se ve
texto_dir:		; la direccion VRAM de la palabra DE
	ex de,hl			;c29e
	ld e,(hl)			;c29f   ; la direccion VRAM (palabra en DE)
	inc hl			;c2a0
	ld d,(hl)			;c2a1
	ex de,hl			;c2a2
	inc de			;c2a3   ; DE = el primer byte del texto
texto_byte:		; cada byte AND C a la VRAM (C = 0xFF se ve, C = 0 se borra)
	ld a,(de)			;c2a4   ; el byte
	inc de			;c2a5
	ld b,a			;c2a6
	inc b			;c2a7
	ret z			;c2a8
	inc b			;c2a9
	jr z,texto_dir		;c2aa
	and c			;c2ac   ; AND C: el byte o cero
	call 0004dh		;c2ad   ; BIOS WRTVRM - Writes data in VRAM | a la VRAM
	inc hl			;c2b0   ; la posicion siguiente
	jr texto_byte		;c2b1

; ----------------------------------------------------------------------
; DATOS suelto: `ld c,0 / jr 0xC29E`: cuatro bytes de codigo a los que no
;   llega nada (ni el trazado ni la ejecucion, ni ningun puntero)
;   0xc2b3..0xc2b7  (4 bytes)
DATA_suelto:
	defb 00eh,000h,018h,0e7h	; c2b3

; ======================================================================
; CODIGO 0xc2b7..0xc2e2  (43 bytes)
; ======================================================================


rle_vram_dir:		; rle_vram con la direccion VRAM delante, en la palabra DE
	ex de,hl			;c2b7
	ld e,(hl)			;c2b8   ; la direccion VRAM, palabra en DE
	inc hl			;c2b9
	ld d,(hl)			;c2ba
	ex de,hl			;c2bb
	inc de			;c2bc   ; DE = el primer byte comprimido
rle_vram:		; descomprime DE a la VRAM (HL): n = 1-0x7F repite el byte siguiente n veces; 0x81-0xFF copia n - 0x80 bytes; 0x80 cambia de direccion (palabra detras); 0 fin
	call L_C24E		;c2bd   ; SETWRT en HL; C' el puerto
L_C2C0:
	ld a,(de)			;c2c0   ; 0: fin
	and a			;c2c1
	ret z			;c2c2   ; 0: fin
	inc de			;c2c3
	ld b,a			;c2c4   ; B = el byte entero
	and 07fh		;c2c5   ; bit 7 a cero: repeticion
	cp b			;c2c7   ; igual que antes: bit 7 a cero
	jr z,rle_repite		;c2c8
	and a			;c2ca
	jr z,rle_vram_dir		;c2cb
	ld b,a			;c2cd
rle_copia:		; n bytes tal cual
	ld a,(de)			;c2ce   ; el byte siguiente
	inc de			;c2cf
	exx			;c2d0
	out (c),a		;c2d1   ; a la VRAM (C' = el puerto)
	exx			;c2d3
	djnz rle_copia		;c2d4   ; n veces
	jr L_C2C0		;c2d6   ; al byte de control siguiente
rle_repite:		; el byte siguiente, n veces
	ld a,(de)			;c2d8   ; el byte a repetir
	inc de			;c2d9
L_C2DA:
	exx			;c2da
	out (c),a		;c2db   ; a la VRAM
	exx			;c2dd
	djnz L_C2DA		;c2de   ; n veces
	jr L_C2C0		;c2e0   ; al byte de control siguiente

; ----------------------------------------------------------------------
; DATOS espejo_suelto: las dos rutinas que copian patrones dandoles la vuelta
;   (bit 0 por bit 7), las del Vol. 2 en 0xC4D9 con sus direcciones
;   recolocadas: ni el trazado ni la ejecucion pasan por aqui, y nada las
;   apunta
;   0xc2e2..0xc315  (51 bytes)
DATA_espejo_suelto:
	defb 0cdh,0eeh,0c2h,03eh,020h,0cdh,09bh,0c1h,00dh,020h,0f5h,0c9h,0d5h,006h,010h,0cdh	; c2e2  ...> .... ......
	defb 04ah,000h,0cdh,00ah,0c3h,0ebh,0cdh,04dh,000h,0ebh,01ch,023h,010h,0f1h,07bh,0d6h	; c2f2  J......M...#..{.
	defb 020h,05fh,0cbh,063h,028h,0e7h,0d1h,0c9h,0c5h,04fh,006h,008h,0cbh,019h,017h,010h	; c302   _.c(....O......
	defb 0fbh,0c1h,0c9h	; c312

; ======================================================================
; CODIGO 0xc315..0xc33a  (37 bytes)
; ======================================================================


inicio_vdp_psg:		; mezclador del PSG (0xB8), sonido 0xD5 (callar), VRAM a cero y los registros del VDP
	ld a,0b8h		;c315   ; registro 7 del PSG = 0xB8: tonos de los canales A, B y C, sin ruido
	call pon_mezclador		;c317
	ld a,0d5h		;c31a   ; sonido 0xD5: todo callado
	call suena		;c31c
	ld hl,00000h		;c31f   ; los 16 KB de VRAM a cero
	ld bc,04000h		;c322   ; 16 KB
	xor a			;c325   ; a cero
	call 00056h		;c326   ; BIOS FILVRM - Fills VRAM with value | FILVRM
pon_vdp:		; los registros 0-7 del VDP desde 0xC33A
	ld hl,0c33ah		;c329   ; los valores de los registros
	ld d,008h		;c32c   ; 8 registros
	ld c,000h		;c32e   ; desde el 0
L_C330:
	ld b,(hl)			;c330   ; B = el valor
	call 00047h		;c331   ; BIOS WRTVDP - Writes data in the VDP-register | WRTVDP: registro C = B
	inc hl			;c334
	inc c			;c335   ; registro siguiente
	dec d			;c336   ; uno menos
	jr nz,L_C330		;c337
	ret			;c339

; ----------------------------------------------------------------------
; DATOS registros_vdp: 0x02 0xE2 0x0E 0x7F 0x07 0x76 0x03 (0xEF: el 7 lo pone
;   pon_borde): SCREEN 2, sprites 16x16; nombres en 0x3800, colores en 0x0000,
;   patrones en 0x2000, atributos de sprite en 0x3B00, patrones de sprite en
;   0x1800
;   0xc33a..0xc342  (8 bytes)
DATA_registros_vdp:
	defb 002h,0e2h,00eh,07fh,007h,076h,003h,0efh	; c33a  .....v..

; ======================================================================
; CODIGO 0xc342..0xc663  (801 bytes)
; ======================================================================


pon_borde:		; registro 7 del VDP = B
	ld c,007h		;c342   ; registro 7: color del borde y del texto
	jp 00047h		;c344   ; BIOS WRTVDP - Writes data in the VDP-register | WRTVDP
L_C347:
	call lee_mando		;c347   ; A = mando y teclado
	call guarda_controles		;c34a   ; a 0xD509/0xD508
	call lee_funciones		;c34d   ; A = las teclas de funcion
	ld hl,0d511h		;c350
	jr guarda_pulsado		;c353
guarda_controles:		; 0xD509 = A; 0xD508 = lo que esta en A y no estaba antes
	ld hl,0d509h		;c355
guarda_pulsado:		; (HL) = A, (HL-1) = lo recien pulsado
	ld c,(hl)			;c358   ; C = lo de antes
	ld (hl),a			;c359   ; lo de ahora
	xor c			;c35a   ; lo que cambio...
	and (hl)			;c35b   ; ...y esta pulsado ahora
	dec hl			;c35c
	ld (hl),a			;c35d   ; a la casilla de antes (HL - 1)
	ret			;c35e
lee_mando:		; A = mando 1 (RDPSG 14) OR teclado (filas 4 y 8): bit 0 arriba, 1 abajo, 2 izquierda, 3 derecha, 4 espacio o disparo A, 5 disparo B o la M
	ld e,08fh		;c35f   ; registro 15 del PSG = 0x8F: lee el puerto del mando 1
	ld a,00fh		;c361   ; registro 15
	call 00093h		;c363   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG
	ld a,00eh		;c366   ; registro 14: el mando, bits a 0 los pulsados
	di			;c368   ; sin interrupciones mientras se lee
	call 00096h		;c369   ; BIOS RDPSG - Reads value from PSG-register | RDPSG: el mando
	ei			;c36c
	cpl			;c36d   ; a 1 los pulsados, 6 bits
	and 03fh		;c36e
	push af			;c370   ; guarda el mando
	ld a,004h		;c371   ; fila 4 del teclado
	call 00141h		;c373   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix | SNSMAT
	cpl			;c376   ; a 1 las pulsadas
	rlca			;c377   ; el bit 2 (M) al bit 5
	rlca			;c378
	rlca			;c379
	and 020h		;c37a   ; solo ese bit
	ld e,a			;c37c
	ld a,008h		;c37d   ; fila 8: cursores y espacio
	call 00141h		;c37f   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix | SNSMAT
	cpl			;c382   ; a 1 las pulsadas
	rrca			;c383   ; dos a la derecha: espacio al bit 6, izquierda al 2, arriba al 3, abajo al 4, derecha al 5
	rrca			;c384
	ld b,a			;c385
	and 004h		;c386   ; la izquierda, bit 2
	or e			;c388   ; con la M
	ld c,a			;c389
	ld a,b			;c38a
	rrca			;c38b   ; dos mas: arriba al 1, abajo al 2, derecha al 3, espacio al 4
	rrca			;c38c
	ld b,a			;c38d
	and 018h		;c38e   ; derecha (bit 3) y espacio (bit 4)
	or c			;c390
	ld c,a			;c391
	ld a,b			;c392
	rrca			;c393   ; uno mas: arriba al bit 0, abajo al 1
	and 003h		;c394   ; arriba y abajo
	or c			;c396
	pop bc			;c397   ; B = el mando
	or b			;c398   ; mando OR teclado
	ret			;c399
lee_funciones:		; A = teclas de las filas 6 y 7 (F1-F5 y las de al lado), a 1 las pulsadas
	ld a,006h		;c39a   ; fila 6
	call 00141h		;c39c   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix | SNSMAT
	cpl			;c39f   ; a 1 las pulsadas
	and 0e0h		;c3a0   ; los bits 5-7 (F1, F2, F3)
	ld e,a			;c3a2
	ld a,007h		;c3a3   ; fila 7
	call 00141h		;c3a5   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix | SNSMAT
	cpl			;c3a8   ; a 1 las pulsadas
	and 003h		;c3a9   ; bits 0-1 (F4, F5)
	or e			;c3ab   ; juntas
	rlca			;c3ac   ; a los bits 0-4
	rlca			;c3ad
	rlca			;c3ae
	and 01fh		;c3af
	ret			;c3b1

; ----------------------------------------------------------------------
; -----  El cartucho de sonido con RAM  -----
; ----------------------------------------------------------------------
busca_scc:		; recorre las 4 ranuras (y sus 4 subranuras si estan expandidas) buscando un cartucho de sonido con RAM; deja la ranura en 0xD514, o 0xFF
	ld bc,00400h		;c3b2   ; 4 ranuras (B), desde la 0 (C)
	ld hl,0fcc1h		;c3b5   ; EXPTBL: bit 7, ranura expandida
L_C3B8:
	push bc			;c3b8   ; guarda cuenta y puntero
	push hl			;c3b9
	ld a,(hl)			;c3ba   ; EXPTBL de la ranura C
	bit 7,a		;c3bb
	jr nz,L_C3C5		;c3bd   ; expandida: las 4 subranuras
	ld a,c			;c3bf   ; sin expandir: la ranura C
	call prueba_ranura		;c3c0   ; la prueba
	jr L_C3C8		;c3c3
L_C3C5:
	call prueba_subranuras		;c3c5
L_C3C8:
	pop hl			;c3c8
	pop bc			;c3c9
	ret c			;c3ca   ; encontrado (acarreo)
	inc hl			;c3cb   ; la entrada de EXPTBL siguiente
	inc c			;c3cc   ; la ranura siguiente
	djnz L_C3B8		;c3cd   ; las 4
	ld a,0ffh		;c3cf   ; en ninguna: 0xFF
	ld (0d514h),a		;c3d1   ; 0xD514 = 0xFF: no hay cartucho
	ret			;c3d4
prueba_subranuras:		; las 4 subranuras de la ranura C
	and 080h		;c3d5   ; el bit 7 (expandida)...
	or c			;c3d7   ; ...y la ranura: subranura 0
	ld b,004h		;c3d8   ; 4 subranuras
L_C3DA:
	push bc			;c3da
	call prueba_ranura		;c3db   ; la prueba
	pop bc			;c3de
	ret c			;c3df   ; encontrado
	add a,004h		;c3e0   ; la subranura siguiente (bits 2-3)
	djnz L_C3DA		;c3e2
	ret			;c3e4
prueba_ranura:		; prueba la ranura A; vuelve con acarreo si tiene el cartucho, y la pagina 2 otra vez con la RAM
	ld (0d514h),a		;c3e5   ; la ranura que se prueba
	call prueba_ram		;c3e8   ; la prueba (acarreo: si)
	push af			;c3eb   ; guarda el acarreo
	ld a,(0f342h)		;c3ec   ; la RAM otra vez en la pagina 2 (0xF342)
	ld h,080h		;c3ef   ; pagina 2
	call 00024h		;c3f1   ; BIOS ENASLT - Switches to specified slot and page definitively | ENASLT
	pop af			;c3f4
	jr nc,L_C3FC		;c3f5   ; sin acarreo: no esta
	ld a,(0d514h)		;c3f7   ; A = la ranura...
	scf			;c3fa   ; ...y acarreo: encontrado
	ret			;c3fb
L_C3FC:
	ld a,(0d514h)		;c3fc   ; A = la ranura...
	and a			;c3ff   ; ...sin acarreo
	ret			;c400
prueba_ram:		; la ranura A en la pagina 2, escribe sus 8 bancos y los relee
	ld h,080h		;c401   ; pagina 2
	call 00024h		;c403   ; BIOS ENASLT - Switches to specified slot and page definitively | ENASLT: la ranura A en 0x8000
	call L_C438		;c406   ; escribe los 8 bancos
	call L_C40D		;c409   ; y los relee
	ret			;c40c
L_C40D:
	ld a,020h		;c40d   ; 0x20
	ld (0bffeh),a		;c40f   ; en 0xBFFE
	ld c,000h		;c412   ; banco 0
	ld b,008h		;c414   ; 8 bancos
L_C416:
	ld a,c			;c416   ; el banco C...
	ld (09000h),a		;c417
	call L_C423		;c41a   ; tiene su numero?
	ret nc			;c41d   ; no: sin acarreo
	inc c			;c41e   ; el siguiente
	djnz L_C416		;c41f
	scf			;c421   ; los 8: acarreo
	ret			;c422
L_C423:
	ld hl,(09000h)		;c423   ; las dos primeras palabras
	call mira_palabra		;c426   ; la primera
	ret nc			;c429   ; no
	ld hl,(09002h)		;c42a   ; la segunda
mira_palabra:		; L = H = C: acarreo
	ld a,l			;c42d   ; el byte bajo...
	cp h			;c42e   ; ...igual que el alto
	jr nz,L_C436		;c42f
	cp c			;c431   ; y que el banco
	jr nz,L_C436		;c432
	scf			;c434   ; si: acarreo
	ret			;c435
L_C436:
	and a			;c436   ; no: sin acarreo
	ret			;c437
L_C438:
	ld c,000h		;c438   ; banco 0
	ld b,008h		;c43a   ; 8 bancos
L_C43C:
	push bc			;c43c
	call elige_banco		;c43d   ; el banco C en 0x8000, escribible
	ld l,c			;c440   ; HL = el banco, dos veces
	ld h,c			;c441
	ld (09000h),hl		;c442
	ld (09002h),hl		;c445
	pop bc			;c448
	inc c			;c449   ; el siguiente
	djnz L_C43C		;c44a
	ld a,020h		;c44c   ; al acabar, 0xBFFE = 0x20
	ld (0bffeh),a		;c44e
	ret			;c451
elige_banco:		; 0xBFFE = 0x20, 0x9000 = banco C, 0xBFFE = 0x3F
	ld a,020h		;c452
	ld (0bffeh),a		;c454   ; en 0xBFFE
	ld a,c			;c457
	ld (09000h),a		;c458
	ld a,03fh		;c45b
	ld (0bffeh),a		;c45d   ; en 0xBFFE
	ret			;c460
carga_j0:		; Knightmare: la imagen SCC (sector 0x140) y el gancho (0x300), como las cargas del Vol. 2
	ld de,00140h		;c461   ; la imagen SCC desde el sector 0x140
	call carga_scc		;c464   ; si hay cartucho de sonido
	ld de,00300h		;c467   ; el gancho, sector 0x300
	call lee_gancho		;c46a   ; a 0xC800
	ld a,(0f341h)		;c46d   ; la RAM (la ranura de 0xF341)
	ld h,040h		;c470   ; en la pagina 1, 0x4000
	call 00024h		;c472   ; BIOS ENASLT - Switches to specified slot and page definitively
	ld de,08000h		;c475   ; el destino de las lecturas: 0x8000
	ld c,01ah		;c478   ; BDOS 0x1A: fija la direccion de transferencia
	call 0f37dh		;c47a
	ld l,000h		;c47d   ; L = 0 (unidad A)
	ld h,020h		;c47f   ; H = 0x20 sectores (16 KB)
	ld de,00040h		;c481   ; desde el sector 0x40: la primera mitad del juego
	ld c,02fh		;c484   ; BDOS 0x2F: lee sectores
	call 0f37dh		;c486
	ld hl,08000h		;c489   ; la mitad de 0x8000...
	ld de,04000h		;c48c   ; ...a 0x4000
	ld bc,04000h		;c48f   ; 16 KB
	ldir		;c492
	ld l,000h		;c494   ; y otros 0x20 sectores
	ld h,020h		;c496
	ld de,00060h		;c498   ; desde el 0x60: la segunda mitad, que se queda en 0x8000
	ld c,02fh		;c49b
	call 0f37dh		;c49d
	call espera_256		;c4a0   ; espera 256 interrupciones con las interrupciones cerradas
	jp 04000h		;c4a3   ; al juego
carga_j3:		; Yie Ar Kung-Fu II: imagen SCC 0x200, gancho 0x303
	ld de,00200h		;c4a6   ; la imagen SCC desde el sector 0x200
	call carga_scc		;c4a9   ; si hay cartucho de sonido
	ld de,00303h		;c4ac   ; el gancho, sector 0x303
	call lee_gancho		;c4af   ; a 0xC800
	ld a,(0f341h)		;c4b2   ; la RAM (la ranura de 0xF341)
	ld h,040h		;c4b5   ; en la pagina 1, 0x4000
	call 00024h		;c4b7   ; BIOS ENASLT - Switches to specified slot and page definitively
	ld de,08000h		;c4ba   ; el destino de las lecturas: 0x8000
	ld c,01ah		;c4bd   ; BDOS 0x1A: fija la direccion de transferencia
	call 0f37dh		;c4bf
	ld l,000h		;c4c2
	ld h,020h		;c4c4   ; H = 0x20 sectores (16 KB)
	ld de,000c0h		;c4c6   ; desde el sector 0xC0: el juego
	ld c,02fh		;c4c9   ; BDOS 0x2F: lee sectores
	call 0f37dh		;c4cb
	ld hl,08000h		;c4ce   ; de 0x8000...
	ld de,04000h		;c4d1   ; ...a 0x4000
	ld bc,04000h		;c4d4
	ldir		;c4d7
	ld l,000h		;c4d9
	ld h,020h		;c4db   ; H = 0x20 sectores (16 KB)
	ld de,000e0h		;c4dd   ; desde el 0xE0: la segunda mitad, que se queda en 0x8000
	ld c,02fh		;c4e0   ; BDOS 0x2F: lee sectores
	call 0f37dh		;c4e2
	call espera_256		;c4e5   ; espera 256 interrupciones con las interrupciones cerradas
	jp 04000h		;c4e8   ; al juego
carga_j1:		; Antarctic Adventure: imagen SCC 0x180, gancho 0x301
	ld de,00180h		;c4eb   ; la imagen SCC desde el sector 0x180
	call carga_scc		;c4ee   ; si hay cartucho de sonido
	ld de,00301h		;c4f1   ; el gancho, sector 0x301
	call lee_gancho		;c4f4   ; a 0xC800
	ld a,(0f341h)		;c4f7   ; la RAM (la ranura de 0xF341)
	ld h,040h		;c4fa   ; en la pagina 1, 0x4000
	call 00024h		;c4fc   ; BIOS ENASLT - Switches to specified slot and page definitively
	ld de,08000h		;c4ff   ; el destino de las lecturas: 0x8000
	ld c,01ah		;c502   ; BDOS 0x1A: fija la direccion de transferencia
	call 0f37dh		;c504
	ld l,000h		;c507
	ld h,020h		;c509   ; H = 0x20 sectores (16 KB)
	ld de,00080h		;c50b   ; desde el sector 0x80: el juego
	ld c,02fh		;c50e   ; BDOS 0x2F: lee sectores
	call 0f37dh		;c510
	ld hl,08000h		;c513   ; de 0x8000...
	ld de,04000h		;c516   ; ...a 0x4000
	ld bc,04000h		;c519
	ldir		;c51c
	call espera_256		;c51e   ; espera 256 interrupciones con las interrupciones cerradas
	jp 04000h		;c521   ; al juego
carga_j2:		; Yie Ar Kung-Fu: imagen SCC 0x1C0, gancho 0x302
	ld de,001c0h		;c524   ; la imagen SCC desde el sector 0x1C0
	call carga_scc		;c527   ; si hay cartucho de sonido
	ld de,00302h		;c52a   ; el gancho, sector 0x302
	call lee_gancho		;c52d   ; a 0xC800
	ld a,(0f341h)		;c530   ; la RAM (la ranura de 0xF341)
	ld h,040h		;c533   ; en la pagina 1, 0x4000
	call 00024h		;c535   ; BIOS ENASLT - Switches to specified slot and page definitively
	ld de,08000h		;c538   ; el destino de las lecturas: 0x8000
	ld c,01ah		;c53b   ; BDOS 0x1A: fija la direccion de transferencia
	call 0f37dh		;c53d
	ld l,000h		;c540
	ld h,020h		;c542   ; H = 0x20 sectores (16 KB)
	ld de,000a0h		;c544   ; desde el sector 0xA0: el juego
	ld c,02fh		;c547   ; BDOS 0x2F: lee sectores
	call 0f37dh		;c549
	ld hl,08000h		;c54c   ; de 0x8000...
	ld de,04000h		;c54f   ; ...a 0x4000
	ld bc,04000h		;c552
	ldir		;c555
	call espera_256		;c557   ; espera 256 interrupciones con las interrupciones cerradas
	jp 04000h		;c55a   ; al juego
espera_256:		; 256 llamadas a la interrupcion de la BIOS (0xD7F0), con las interrupciones cerradas
	di			;c55d
	ld b,000h		;c55e   ; B = 0: 256 vueltas
L_C560:
	push bc			;c560
	call 0d7f0h		;c561   ; la copia de H.TIMI que dejo el cargador
	pop bc			;c564
	dec b			;c565
	jr nz,L_C560		;c566
	ret			;c568
lee_gancho:		; lee el sector DE en 0xC800 (el gancho de interrupcion del juego), como el del Vol. 2
	push de			;c569
	ld de,0c800h		;c56a   ; destino 0xC800
	ld c,01ah		;c56d   ; BDOS 0x1A
	call 0f37dh		;c56f
	pop de			;c572   ; el sector, otra vez en DE
	ld hl,00100h		;c573   ; H = 1 sector, L = unidad A
	ld c,02fh		;c576   ; BDOS 0x2F
	call 0f37dh		;c578
	ret			;c57b
carga_scc:		; si hay cartucho de sonido: lee 64 sectores desde DE en dos mitades, los escribe en el cartucho (bancos 0-1 y 2-3) y lo deja como una MegaROM de Konami (bancos 0-3 en 0x5000, 0x7000, 0x9000 y 0xB000), como el del Vol. 2
	ld a,(0d514h)		;c57c   ; la ranura del cartucho de sonido
	inc a			;c57f   ; 0xFF + 1 = 0: no hay
	ret z			;c580
	push de			;c581
	call cartucho_bancos_0_1		;c582   ; el cartucho en la pagina 1, con sus bancos 0 y 1
	ld de,08000h		;c585   ; las lecturas a 0x8000
	ld c,01ah		;c588
	call 0f37dh		;c58a
	pop de			;c58d
	push de			;c58e
	ld hl,02000h		;c58f   ; 0x20 sectores
	ld c,02fh		;c592
	call 0f37dh		;c594
	ld hl,08000h		;c597   ; y de 0x8000 al cartucho, en 0x4000
	ld de,04000h		;c59a
	ld bc,04000h		;c59d
	ldir		;c5a0
	call cartucho_bancos_2_3		;c5a2   ; ahora sus bancos 2 y 3
	ld de,08000h		;c5a5
	ld c,01ah		;c5a8
	call 0f37dh		;c5aa
	pop de			;c5ad
	ld hl,00020h		;c5ae   ; los 0x20 sectores siguientes
	add hl,de			;c5b1
	ex de,hl			;c5b2
	ld hl,02000h		;c5b3
	ld c,02fh		;c5b6
	call 0f37dh		;c5b8
	ld hl,08000h		;c5bb   ; otra vez a 0x4000 del cartucho
	ld de,04000h		;c5be
	ld bc,04000h		;c5c1
	ldir		;c5c4
	ld e,020h		;c5c6   ; 0x20 en 0xBFFE: el modo del cartucho
	ld hl,0bffeh		;c5c8
	call escribe_cartucho		;c5cb
	ld e,000h		;c5ce   ; y los bancos 0, 1, 2 y 3 en sus registros
	ld hl,05000h		;c5d0   ; 0x5000: banco 0
	call escribe_cartucho		;c5d3
	ld hl,07000h		;c5d6   ; 0x7000: banco 1
	call escribe_cartucho		;c5d9
	ld hl,09000h		;c5dc   ; 0x9000: banco 2
	call escribe_cartucho		;c5df
	ld hl,0b000h		;c5e2   ; 0xB000: banco 3
escribe_cartucho:		; escribe E en HL del cartucho de sonido (WRSLT) y deja E + 1
	push de			;c5e5
	ld a,(0d514h)		;c5e6   ; la ranura del cartucho
	call 00014h		;c5e9   ; BIOS WRSLT - Writes a value to an address in another slot
	pop de			;c5ec
	inc e			;c5ed   ; el banco siguiente
	ret			;c5ee
cartucho_bancos_2_3:		; el cartucho en la pagina 1 con los bancos 2 y 3 a la vista
	ld a,002h		;c5ef
	jr L_C5F4		;c5f1
cartucho_bancos_0_1:		; lo mismo con los bancos 0 y 1
	xor a			;c5f3
L_C5F4:
	push af			;c5f4   ; el primer banco
	ld a,(0d514h)		;c5f5   ; el cartucho de sonido...
	ld h,040h		;c5f8   ; ...en la pagina 1
	call 00024h		;c5fa   ; BIOS ENASLT - Switches to specified slot and page definitively
	ld hl,0bffeh		;c5fd   ; y sus registros de modo y bancos
	ld e,020h		;c600
	ld a,(0d514h)		;c602
	call 00014h		;c605   ; BIOS WRSLT - Writes a value to an address in another slot
	pop af			;c608
	ld (05000h),a		;c609
	inc a			;c60c
	ld (07000h),a		;c60d
	ld hl,0bffeh		;c610
	ld e,03fh		;c613
	ld a,(0d514h)		;c615
	call 00014h		;c618   ; BIOS WRSLT - Writes a value to an address in another slot
	ret			;c61b

; ----------------------------------------------------------------------
; -----  El menu de los juegos  -----
; ----------------------------------------------------------------------
pinta_menu:		; borra; la lista de juegos (patrones de 0xB537, colores de 0xB99F y nombres de 0xBA6D, del modulo de graficos); el cursor (3 sprites) en el primer juego
	call borra_pantalla		;c61c
	ld hl,0d680h		;c61f   ; los 32 sprites fuera (Y = 0xE0)
	ld b,080h		;c622   ; 128 bytes: 32 sprites
L_C624:
	ld (hl),0e0h		;c624   ; Y = 0xE0: fuera de la pantalla
	inc hl			;c626
	djnz L_C624		;c627   ; los 128
	ld hl,02008h		;c629   ; patrones a partir del 1 (0x2008)
	ld de,0b537h		;c62c   ; los patrones comprimidos (modulo de graficos)
	call L_C28C		;c62f   ; en los tres tercios
	ld hl,00008h		;c632
	ld de,0b99fh		;c635   ; los colores comprimidos
	call L_C28C		;c638   ; en los tres tercios
	ld de,03800h		;c63b   ; la tabla de nombres entera
	ld hl,0ba6dh		;c63e   ; la tabla de nombres del menu (modulo de graficos)
	ld bc,00300h		;c641   ; 0x300 bytes
	call 0005ch		;c644   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	xor a			;c647   ; el juego 0
	ld (0d540h),a		;c648   ; 0xD540 = 0: el primer juego
	ld hl,0c663h		;c64b   ; los 3 sprites del cursor
	ld de,0d680h		;c64e   ; a los 3 primeros sprites
	ld bc,0000ch		;c651   ; 12 bytes
	ldir		;c654
	ld de,01800h		;c656   ; sus patrones de sprite, 3 de 16x16 (0x60 bytes)
	ld hl,0c66fh		;c659   ; a la tabla de patrones de sprite
	ld bc,00060h		;c65c   ; 0x60 bytes
	call 0005ch		;c65f   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	ret			;c662

; ----------------------------------------------------------------------
; DATOS sprites_cursor: los 3 sprites del cursor: Y 0x30, X 0x26, patrones 0,
;   4 y 8, colores 10, 9 y 8 (en el Vol. 2, 7, 5 y 4)
;   0xc663..0xc66f  (12 bytes)
DATA_sprites_cursor:
	defb 030h,026h,000h,00ah,030h,026h,004h,009h,030h,026h,008h,008h	; c663  0&..0&..0&..

; ----------------------------------------------------------------------
; DATOS patrones_cursor: los patrones de sprite del cursor (3 de 16x16)
;   0xc66f..0xc6cf  (96 bytes)
DATA_patrones_cursor:
	defb 000h,000h,000h,000h,001h,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c66f  ................
	defb 000h,000h,000h,000h,000h,0c0h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c67f  ................
	defb 000h,000h,000h,000h,000h,000h,001h,01fh,000h,000h,000h,000h,000h,000h,000h,000h	; c68f  ................
	defb 000h,000h,000h,000h,000h,000h,0f0h,0fch,000h,000h,000h,000h,000h,000h,000h,000h	; c69f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,01fh,001h,001h,001h,000h,000h,000h,000h	; c6af  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0fch,0f0h,0c0h,000h,000h,000h,000h,000h	; c6bf  ................

; ======================================================================
; CODIGO 0xc6cf..0xc6d5  (6 bytes)
; ======================================================================


menu_paso:		; estado 3, por 0xD541: 0 elige, 1 espera, 2 carga
	ld a,(0d541h)		;c6cf   ; el paso del menu
	call salta_tabla		;c6d2   ; por el paso

; ----------------------------------------------------------------------
; DATOS tabla_menu: los 4 pasos del menu (0xD541): menu_elige 0xC6DD,
;   menu_espera 0xC709, menu_carga 0xC715 y espera_disco_b 0xC75E; el Vol. 2
;   solo tiene los tres primeros
;   0xc6d5..0xc6dd  (8 bytes)
DATA_tabla_menu:
	defw 0c6ddh,0c709h,0c715h,0c75eh	; c6d5  -> menu_elige menu_espera menu_carga espera_disco_b

; ======================================================================
; CODIGO 0xc6dd..0xc720  (67 bytes)
; ======================================================================


menu_elige:		; arriba y abajo mueven el cursor; con espacio o disparo, otra vez la proteccion: si no la pasa, pantalla apagada; si la pasa, musica 2 y a esperar 64 cuadros
	call mueve_cursor		;c6dd   ; arriba y abajo
	call sprites_a_vram		;c6e0   ; los sprites a la VRAM
	ld a,(0d508h)		;c6e3   ; espacio o disparo
	and 030h		;c6e6   ; bits 4 y 5
	ret z			;c6e8   ; nada pulsado
	call proteccion		;c6e9   ; la proteccion otra vez
	ld a,(0d550h)		;c6ec   ; 0xD550: la proteccion
	and a			;c6ef   ; cero: no se paso
	jr nz,elegido		;c6f0   ; la pasa
	ld c,001h		;c6f2   ; no: registro 1 del VDP = 0, pantalla apagada (y el menu se queda ahi)
	ld b,000h		;c6f4   ; valor 0
	call 00047h		;c6f6   ; BIOS WRTVDP - Writes data in the VDP-register | WRTVDP
	ret			;c6f9
elegido:		; sonido 2 y 64 cuadros de espera
	ld a,002h		;c6fa   ; sonido 2: el juego elegido
	call suena		;c6fc
	ld a,040h		;c6ff   ; 64 cuadros
	ld (0d504h),a		;c701   ; a 0xD504
menu_mas:		; al paso siguiente del menu
	ld hl,0d541h		;c704
	inc (hl)			;c707   ; paso + 1
	ret			;c708
menu_espera:		; 64 cuadros y sonido 0xD5 (callar)
	ld hl,0d504h		;c709   ; la cuenta
	dec (hl)			;c70c   ; una menos
	ret nz			;c70d   ; aun no
	ld a,0d5h		;c70e   ; 0xD5: callar
	call suena		;c710
	jr menu_mas		;c713   ; al paso siguiente
menu_carga:		; H.KEYI otra vez con ret y a la carga del juego 0xD540
	ld a,0c9h		;c715   ; 0xC9 = ret
	ld (0fd9ah),a		;c717   ; H.KEYI: se acaba el menu por interrupciones
	ld a,(0d540h)		;c71a   ; el juego elegido
	call salta_tabla		;c71d   ; a su carga

; ----------------------------------------------------------------------
; DATOS tabla_juegos: la carga de cada entrada: Knightmare 0xC461, Antarctic
;   Adventure 0xC4EB, Yie Ar Kung-Fu 0xC524, Yie Ar Kung-Fu II 0xC4A6 y el
;   disco B 0xC72A
;   0xc720..0xc72a  (10 bytes)
DATA_tabla_juegos:
	defw 0c461h,0c4ebh,0c524h,0c4a6h,0c72ah	; c720

; ======================================================================
; CODIGO 0xc72a..0xc740  (22 bytes)
; ======================================================================


disco_b:		; la 5a entrada del menu: borra, pinta la fuente, escribe "SET DISK B" y "PUSH SPACE KEY" (0xC740) y pasa al paso 4 del menu
	call borra_pantalla		;c72a   ; borra sprites y nombres
	call pinta_fuente		;c72d   ; la fuente
	ld de,0c740h		;c730   ; "SET DISK B" y "PUSH SPACE KEY"
	call texto		;c733
	ld a,0c3h		;c736   ; 0xC3 (`jp`) en H.KEYI: la interrupcion del menu sigue
	ld (0fd9ah),a		;c738
	ld hl,0d541h		;c73b   ; al paso siguiente del menu
	inc (hl)			;c73e   ; el 4: espera_disco_b
	ret			;c73f

; ----------------------------------------------------------------------
; DATOS texto_disco_b: dos textos para texto(): "SET DISK B" en 0x390A y, tras
;   el 0xFE, "PUSH SPACE KEY" en 0x3A08; cada letra es su ASCII menos 0x20 (la
;   fuente va desde el caracter 0x10)
;   0xc740..0xc75e  (30 bytes)
DATA_texto_disco_b:
	defb 00ah,039h,033h,025h,034h,000h,024h,029h,033h,02bh,000h,022h,0feh,008h,03ah,030h	; c740  .93%4.$)3+."..:0
	defb 035h,033h,028h,000h,033h,030h,021h,023h,025h,000h,02bh,025h,039h,0ffh	; c750  53(.30!#%.+%9.

; ======================================================================
; CODIGO 0xc75e..0xc79d  (63 bytes)
; ======================================================================


espera_disco_b:		; paso 4 del menu: con el espacio (bit 4 de 0xD508), `jp 0x0000`: el MSX vuelve a arrancar, ya desde el disco B
	ld a,(0d508h)		;c75e
	and 010h		;c761
	ret z			;c763
	jp 00000h		;c764   ; BIOS CHKRAM - Tests RAM and sets RAM slot for the system  [alias: STARTUP, RESET, BOOT]
mueve_cursor:		; arriba: juego anterior (del 0 pasa al 4); abajo: siguiente (del 4 vuelve al 0); pone la Y del cursor y suena el 1
	ld hl,0d540h		;c767   ; el juego elegido
	ld a,(0d508h)		;c76a   ; bit 0 arriba, bit 1 abajo
	rra			;c76d   ; bit 0 (arriba) al acarreo
	jr c,L_C774		;c76e   ; arriba
	rra			;c770   ; bit 1 (abajo)
	jr c,L_C780		;c771   ; abajo
	ret			;c773   ; ni uno ni otro
L_C774:
	ld a,(hl)			;c774   ; el juego
	dec a			;c775   ; el anterior
	cp 004h		;c776
	jr c,L_C77C		;c778   ; 0-3: vale
	ld a,004h		;c77a   ; si no, el 4
L_C77C:
	ld (hl),a			;c77c   ; guardado
	jp pon_cursor		;c77d   ; pon el cursor
L_C780:
	ld a,(hl)			;c780   ; el juego
	inc a			;c781   ; el siguiente
	cp 005h		;c782   ; 5 juegos
	jr c,L_C787		;c784   ; 0-4: vale
	xor a			;c786   ; si no, el 0
L_C787:
	ld (hl),a			;c787   ; guardado
pon_cursor:		; la Y del cursor (0xC79D) en los 3 sprites y sonido 1
	ld hl,0c79dh		;c788   ; la Y de cada juego
	call lee_byte		;c78b   ; A = la del juego A
	ld (0d680h),a		;c78e   ; la Y del sprite 0...
	ld (0d684h),a		;c791   ; ...del 1...
	ld (0d688h),a		;c794   ; ...y del 2
	ld a,001h		;c797   ; sonido 1: el cursor
	call suena		;c799
	ret			;c79c

; ----------------------------------------------------------------------
; DATOS y_cursor: la Y del cursor en cada juego: 0x30 0x48 0x60 0x78 0x90
;   0xc79d..0xc7a2  (5 bytes)
DATA_y_cursor:
	defb 030h,048h,060h,078h,090h	; c79d

; ======================================================================
; CODIGO 0xc7a2..0xc7cc  (42 bytes)
; ======================================================================


sprites_a_vram:		; los 32 sprites de 0xD680 a la tabla de atributos (0x3B00), empezando cada cuadro 7 mas alla (0xD507): si coinciden mas de 4 en una linea, parpadean en vez de desaparecer
	ld hl,03b00h		;c7a2   ; la tabla de atributos de sprite
	call L_C24E		;c7a5   ; SETWRT; C' el puerto
	exx			;c7a8
	ld hl,0d507h		;c7a9   ; 0xD507: por que sprite se empieza
	ld a,(hl)			;c7ac
	add a,01ch		;c7ad   ; 7 sprites mas alla (7 x 4 bytes)...
	and 07ch		;c7af   ; ...de los 32
	ld (hl),a			;c7b1
	ld e,a			;c7b2   ; E = el desplazamiento del sprite
	ld d,020h		;c7b3   ; 32 sprites
L_C7B5:
	ld a,e			;c7b5
	ld hl,0d680h		;c7b6   ; la copia de los atributos en RAM
	add a,l			;c7b9   ; + el desplazamiento
	ld l,a			;c7ba
	ld b,004h		;c7bb   ; 4 bytes: Y, X, patron, color
L_C7BD:
	outi		;c7bd   ; al VDP
	jp nz,L_C7BD		;c7bf   ; los 4
	ld a,e			;c7c2
	add a,00ch		;c7c3   ; 3 sprites mas alla (3 x 4 bytes)...
	and 07ch		;c7c5   ; ...de los 32
	ld e,a			;c7c7
	dec d			;c7c8   ; uno menos
	jr nz,L_C7B5		;c7c9   ; los 32
	ret			;c7cb

; ----------------------------------------------------------------------
; DATOS sprites_seguidos: copia los 128 bytes de 0xD680 a la VRAM seguidos (la
;   del Vol. 2, 0xC7C9): ni el trazado ni la ejecucion pasan por aqui, y nada
;   lo apunta
;   0xc7cc..0xc7d7  (11 bytes)
DATA_sprites_seguidos:
	defb 021h,080h,0d6h,006h,080h,0edh,0a3h,0c2h,0d1h,0c7h,0c9h	; c7cc  !..........

; ----------------------------------------------------------------------
; DATOS texto_pulsa: "PUSH SPACE KEY" en 0x3A29, en la fuente del cargador,
;   que NADIE usa: ninguna instruccion lo nombra, y medido: con sus 17 bytes
;   cambiados, la VRAM sale identica en los 420 cuadros de portada y titulo,
;   los 60 del menu y la entrada del disco B, y la RAM tambien
;   0xc7d7..0xc7e8  (17 bytes)
DATA_texto_pulsa:
	defb 029h,03ah,030h,035h,033h,028h,000h,033h,030h,021h,023h,025h,000h,02bh,025h,039h	; c7d7  ):053(.30!#%.+%9
	defb 0ffh	; c7e7

; ======================================================================
; CODIGO 0xc7e8..0xc86e  (134 bytes)
; ======================================================================


L_C7E8:
	ld hl,00000h		;c7e8   ; 0xD50E y 0xD50F a cero: linea 0, fila 0
	ld (0d50eh),hl		;c7eb
	ld de,0c8a6h		;c7ee   ; los patrones del logotipo
	call rle_vram_dir		;c7f1
	ld hl,00a00h		;c7f4
	ld bc,003f0h		;c7f7   ; 0x3F0 bytes
	xor a			;c7fa   ; ...a cero: el logotipo no se ve
	call 00056h		;c7fb   ; BIOS FILVRM - Fills VRAM with value | FILVRM
	ld hl,03907h		;c7fe   ; fila 8, columna 7 de la tabla de nombres
	ld a,040h		;c801   ; desde el caracter 0x40
	ld c,006h		;c803   ; 6 filas
	ld de,0000bh		;c805   ; 32 - 21 de una fila a la siguiente
L_C808:
	ld b,015h		;c808   ; 21 columnas
L_C80A:
	call 0004dh		;c80a   ; BIOS WRTVRM - Writes data in VRAM | a la VRAM
	inc hl			;c80d   ; la columna siguiente
	inc a			;c80e   ; el caracter siguiente
	djnz L_C80A		;c80f   ; las 21
	add hl,de			;c811   ; la fila siguiente
	dec c			;c812   ; una menos
	jr nz,L_C808		;c813
	ret			;c815

; ----------------------------------------------------------------------
; -----  El logotipo, linea a linea  -----
; ----------------------------------------------------------------------
descubre_linea:		; una linea de pixeles mas del color del logotipo; Z cuando ya estan las 6 filas
	ld a,(0d50fh)		;c816   ; 0xD50F: la fila de caracteres (0-5)
	cp 006h		;c819   ; las 6 hechas...
	ld c,a			;c81b
	ret z			;c81c   ; ...Z: acabado
	ld a,(0d50eh)		;c81d   ; 0xD50E: la linea dentro de la fila (0-7)
	and 007h		;c820   ; linea 0: fila nueva
	ld a,c			;c822   ; A = la fila
	push af			;c823
	call z,colores_fila		;c824   ; al empezar fila: sus colores, a 0x8000
	pop af			;c827   ; A = la fila
	ld hl,0c87ah		;c828   ; la direccion de color de la fila (0xC87A)
	call lee_tabla		;c82b   ; HL = la direccion de color de la fila
	ex de,hl			;c82e   ; a DE
	ld hl,0d50eh		;c82f
	ld a,(hl)			;c832   ; la linea
	and 007h		;c833
	ld c,a			;c835   ; C = la linea
	cp 007h		;c836   ; la 7: la ultima de la fila
	jr nz,L_C83C		;c838
	inc hl			;c83a   ; la fila...
	inc (hl)			;c83b   ; ...siguiente
L_C83C:
	inc a			;c83c   ; la linea siguiente...
	and 007h		;c83d   ; ...de 8
	ld (0d50eh),a		;c83f
	ld a,c			;c842   ; DE = color de la fila + la linea
	call suma_de		;c843
	ld a,c			;c846   ; y HL = 0x8000 + la linea
	ld hl,08000h		;c847
	call suma_hl		;c84a
	ex de,hl			;c84d   ; HL = la VRAM, DE = los colores
	ld b,015h		;c84e   ; 21 caracteres
L_C850:
	ld a,(de)			;c850   ; el color de esa linea del caracter
	call 0004dh		;c851   ; BIOS WRTVRM - Writes data in VRAM | WRTVRM
	ld a,008h		;c854   ; el caracter siguiente en VRAM (8 bytes)
	call suma_de		;c856
	ld a,008h		;c859   ; y en los colores leidos
	call suma_hl		;c85b
	djnz L_C850		;c85e   ; los 21
	inc b			;c860   ; B = 1: NZ, aun no se acabo
	ret			;c861
colores_fila:		; descomprime los colores de la fila A (tabla 0xC86E) en 0x8000
	ld hl,0c86eh		;c862
	call lee_tabla		;c865   ; HL = los colores de la fila A
	ld de,08000h		;c868   ; a 0x8000
	jp rle_ram		;c86b   ; descomprime

; ----------------------------------------------------------------------
; DATOS tabla_colores: los colores de cada una de las 6 filas del logotipo,
;   comprimidos (rle_ram)
;   0xc86e..0xc87a  (12 bytes)
DATA_tabla_colores:
	defb 025h,0cah,02ah,0cah,02fh,0cah,036h,0cah,03dh,0cah,042h,0cah	; c86e  %.*./.6.=.B.

; ----------------------------------------------------------------------
; DATOS tabla_filas: la direccion de color de cada fila: 0x0A00, 0x0AA8,
;   0x0B50, 0x0BF8, 0x0CA0, 0x0D48
;   0xc87a..0xc886  (12 bytes)
DATA_tabla_filas:
	defb 000h,00ah,0a8h,00ah,050h,00bh,0f8h,00bh,0a0h,00ch,048h,00dh	; c87a  ....P.....H.

; ======================================================================
; CODIGO 0xc886..0xc8a6  (32 bytes)
; ======================================================================


rle_ram_dir:		; cambia de destino: la palabra en HL
	ld e,(hl)			;c886   ; el destino nuevo, la palabra en HL
	inc hl			;c887
	ld d,(hl)			;c888
	inc hl			;c889
rle_ram:		; como rle_vram, pero a la RAM (DE)
	ld a,(hl)			;c88a   ; el byte de control
	and a			;c88b
	ret z			;c88c   ; 0: fin
	inc hl			;c88d
	ld b,a			;c88e   ; B = el byte entero
	and 07fh		;c88f   ; sin el bit 7
	cp b			;c891   ; igual: bit 7 a cero, repeticion
	jr z,rle_ram_repite		;c892
	and a			;c894
	jr z,rle_ram_dir		;c895
	ld c,a			;c897
	ld b,000h		;c898
	ldir		;c89a   ; copia los n bytes
	jr rle_ram		;c89c   ; al byte de control siguiente
rle_ram_repite:		; el byte siguiente, n veces
	ld a,(hl)			;c89e   ; el byte a repetir
	inc hl			;c89f
L_C8A0:
	ld (de),a			;c8a0   ; n veces
	inc de			;c8a1
	djnz L_C8A0		;c8a2
	jr rle_ram		;c8a4   ; al byte de control siguiente

; ----------------------------------------------------------------------
; DATOS logotipo: los patrones del logotipo, comprimidos (rle_vram, con la
;   direccion 0x2A00 delante)
;   0xc8a6..0xca08  (354 bytes)
DATA_logotipo:
	defb 000h,02ah,018h,000h,002h,007h,003h,00fh,002h,01fh,081h,03fh,008h,0ffh,002h,0f8h	; c8a6  .*.........?....
	defb 003h,0f0h,003h,0e0h,07fh,000h,00dh,000h,087h,001h,003h,00fh,07fh,03fh,07fh,07fh	; c8b6  .............?..
	defb 00ah,0ffh,082h,0fch,0f0h,003h,0c0h,002h,080h,07fh,000h,083h,001h,003h,007h,003h	; c8c6  ................
	defb 00fh,081h,03fh,009h,0ffh,087h,0feh,0fch,0f8h,0f8h,0f0h,0f8h,0c0h,00bh,000h,002h	; c8d6  ..?.............
	defb 001h,083h,003h,07fh,07fh,00bh,0ffh,002h,0feh,083h,0fch,080h,080h,006h,000h,002h	; c8e6  ................
	defb 03ch,002h,078h,092h,079h,0f3h,0f7h,0ffh,01fh,03eh,07ch,0f9h,0f3h,0e3h,0c3h,087h	; c8f6  <.x.y....>|.....
	defb 01fh,07fh,0f8h,0f0h,0e0h,0e0h,003h,0c0h,084h,0f0h,0f8h,078h,078h,003h,079h,002h	; c906  ...........xx.y.
	defb 07fh,083h,0ffh,0f7h,0f7h,003h,0e7h,002h,00fh,003h,01eh,003h,03ch,088h,003h,007h	; c916  ............<...
	defb 00fh,00eh,01eh,03ch,038h,078h,005h,0e0h,003h,0e1h,002h,07eh,083h,0feh,0f6h,0f6h	; c926  ...<8x.....~....
	defb 003h,0eeh,002h,00fh,088h,01fh,01dh,03dh,03bh,07bh,073h,0f1h,0f1h,003h,0e3h,003h	; c936  .......=.{s.....
	defb 0c7h,002h,0e0h,003h,0c0h,003h,080h,008h,000h,003h,01fh,003h,03fh,002h,07fh,008h	; c946  ............?...
	defb 0ffh,083h,0f0h,0e0h,0e0h,003h,0c0h,002h,080h,007h,000h,087h,007h,003h,007h,007h	; c956  ................
	defb 00fh,01fh,03fh,009h,0ffh,089h,0f8h,0fch,0f8h,0f8h,0f0h,0e0h,0c0h,000h,000h,003h	; c966  ..?.............
	defb 001h,003h,003h,002h,007h,088h,0efh,0e7h,0e7h,0c7h,0c7h,0c3h,083h,083h,003h,087h	; c976  ................
	defb 003h,0c7h,092h,0e3h,0e0h,080h,080h,081h,081h,083h,0c7h,0ffh,0feh,0fbh,0f3h,0f3h	; c986  ................
	defb 0f7h,0e7h,0c7h,08fh,00fh,003h,0c7h,003h,087h,002h,007h,002h,078h,088h,079h,0f1h	; c996  ............x.y.
	defb 0f3h,0f7h,0e7h,0efh,070h,0f0h,003h,0ffh,002h,081h,081h,001h,003h,0e3h,003h,0e7h	; c9a6  ....p...........
	defb 002h,0efh,002h,0ceh,081h,0cfh,003h,08fh,002h,00fh,088h,0f7h,0e7h,0c7h,0cfh,08fh	; c9b6  ................
	defb 08fh,01eh,01eh,003h,08fh,003h,01eh,002h,03ch,090h,007h,008h,017h,014h,017h,014h	; c9c6  ........<.......
	defb 008h,007h,080h,040h,020h,0a0h,020h,0a0h,040h,080h,011h,000h,085h,003h,00fh,01fh	; c9d6  ...@ . .@.......
	defb 03fh,07fh,00bh,0ffh,086h,0fch,0f0h,0e0h,0c0h,080h,080h,07fh,000h,00ah,000h,003h	; c9e6  ?...............
	defb 001h,003h,003h,002h,007h,009h,0ffh,002h,0feh,003h,0fch,002h,0f8h,07fh,000h,009h	; c9f6  ................
	defb 000h,000h	; ca06

; ----------------------------------------------------------------------
; DATOS colores_sueltos: un bloque mas de colores comprimidos (rle_ram, 29
;   bytes): ni tabla_colores ni nada apunta aqui; y medido: con sus 29 bytes
;   cambiados por 0x5A, la VRAM sale identica en los 421 cuadros de portada,
;   titulo y menu
;   0xca08..0xca25  (29 bytes)
DATA_colores_sueltos:
	defb 07fh,090h,029h,090h,07fh,090h,029h,090h,020h,090h,020h,060h,068h,0e0h,018h,090h	; ca08  ..)...). . `h...
	defb 020h,060h,070h,0e0h,07fh,060h,029h,060h,07fh,060h,029h,060h,000h	; ca18   `p..`)`.`)`.

; ----------------------------------------------------------------------
; DATOS colores_logotipo: los colores de las 6 filas (tabla_colores)
;   0xca25..0xca47  (34 bytes)
DATA_colores_logotipo:
	defb 07fh,090h,029h,090h,000h,07fh,090h,029h,090h,000h,020h,090h,020h,060h,068h,0e0h	; ca25  ..)....).. . `h.
	defb 000h,018h,090h,020h,060h,070h,0e0h,000h,07fh,060h,029h,060h,000h,07fh,060h,029h	; ca35  ... `p...`)`..`)
	defb 060h,000h	; ca45

; ======================================================================
; CODIGO 0xca47..0xccbb  (628 bytes)
; ======================================================================


suena:		; hace sonar el sonido A, guardando los registros
	di			;ca47   ; sin interrupciones (el motor corre en ellas)
	push hl			;ca48
	push de			;ca49
	push bc			;ca4a
	push af			;ca4b
	call suena_a		;ca4c   ; el trabajo
	pop af			;ca4f
	pop bc			;ca50
	pop de			;ca51
	pop hl			;ca52
	ei			;ca53   ; interrupciones abiertas
	ret			;ca54
suena_a:		; bits 6-7 de A, el canal en que empieza; bits 0-5, el numero (tabla 0xCCC5): del 9 en adelante usa 2 o 3 canales; si el canal ya tiene uno de numero mayor, no suena
	ld c,a			;ca55   ; C = el sonido entero
	and 0c0h		;ca56   ; bits 6-7
	ld hl,0d302h		;ca58   ; 0 (o 0xC0): desde el canal A (0xD302)
	jr z,L_CA69		;ca5b
	cp 0c0h		;ca5d
	jr z,L_CA69		;ca5f
	bit 6,a		;ca61
	ld l,011h		;ca63
	jr nz,L_CA69		;ca65
	ld l,020h		;ca67
L_CA69:
	ld b,002h		;ca69   ; B = 2 canales
	ld a,c			;ca6b
	and 03fh		;ca6c   ; el numero
	cp 009h		;ca6e   ; del 0 al 8: 1 canal
	jr c,L_CA79		;ca70
	cp 00bh		;ca72   ; 9 y 10: 2 canales
	jr c,L_CA7A		;ca74
	inc b			;ca76   ; del 11 en adelante: 3 canales
	jr L_CA7A		;ca77
L_CA79:
	dec b			;ca79   ; 1 canal
L_CA7A:
	ld a,(hl)			;ca7a   ; el sonido que ya suena en el canal
	and 03fh		;ca7b   ; su numero
	ld e,a			;ca7d
	ld a,c			;ca7e
	and 03fh		;ca7f   ; el nuevo
	cp e			;ca81   ; no suena encima de uno de numero mayor
	ret c			;ca82   ; menor que el que suena: no
	add a,a			;ca83   ; 2 bytes por canal
	ld de,0ccc5h		;ca84   ; la tabla de sonidos
	call suma_de		;ca87   ; DE = la entrada del sonido
	dec l			;ca8a   ; HL = la duracion del canal (+0)
	dec l			;ca8b
suena_canal:		; por canal: duracion 1, numero, y la direccion de sus notas
	ld (hl),001h		;ca8c   ; +0: cuenta 1 (empieza ya)
	inc l			;ca8e
	ld (hl),001h		;ca8f   ; +1: duracion 1
	inc l			;ca91
	ld (hl),c			;ca92   ; +2: el sonido
	inc l			;ca93
	ld a,(de)			;ca94   ; +3 y +4: la direccion de las notas
	ld (hl),a			;ca95
	inc l			;ca96
	inc de			;ca97
	ld a,(de)			;ca98
	ld (hl),a			;ca99
	ld a,006h		;ca9a   ; +10...
	add a,l			;ca9c
	ld l,a			;ca9d
	xor a			;ca9e   ; ...a cero: las vueltas
	ld (hl),a			;ca9f
	ld a,005h		;caa0   ; al canal siguiente (15 bytes)
	add a,l			;caa2
	ld l,a			;caa3
	inc de			;caa4   ; la entrada siguiente
	djnz suena_canal		;caa5   ; los canales del sonido
	ret			;caa7
repite:		; 0xFE: repite el tramo (ix+10 cuenta las vueltas)
	inc hl			;caa8   ; el numero de vueltas
	ld a,(ix+00ah)		;caa9   ; las dadas
	inc a			;caac   ; una mas
	cp (hl)			;caad   ; ya estan todas
	jr z,L_CAC3		;caae
	jp m,L_CAB4		;cab0   ; con 0: para siempre
	dec a			;cab3
L_CAB4:
	ld (ix+00ah),a		;cab4   ; guardada
	inc hl			;cab7   ; la direccion a la que se vuelve
	ld a,(hl)			;cab8
	ld (ix+003h),a		;cab9   ; +3
	inc hl			;cabc
	ld a,(hl)			;cabd
	ld (ix+004h),a		;cabe   ; +4
	jr L_CACC		;cac1
L_CAC3:
	inc hl			;cac3   ; se salta la direccion
	inc hl			;cac4
	xor a			;cac5   ; las vueltas a cero
	ld (ix+00ah),a		;cac6
	call avanza		;cac9   ; y se sigue detras
L_CACC:
	inc (ix+000h)		;cacc   ; cuenta + 1, para que canal la baje y lea ya
	jr canal		;cacf   ; a leer
mezclador:		; pone tono o ruido del canal en el registro 7 del PSG (copia en 0xD32D)
	ld a,(0d32dh)		;cad1   ; el registro 7 como esta
	ld e,a			;cad4
	ld a,(ix+005h)		;cad5   ; bits 0-1 del instrumento: tono y ruido
	and 003h		;cad8
	ld d,a			;cada
	ld a,c			;cadb   ; C = el registro de tono del canal (1, 3 o 5)
	cp 001h		;cadc
	jr z,L_CAE1		;cade
	dec a			;cae0   ; el numero del canal (0, 2, 4)...
L_CAE1:
	ld b,a			;cae1   ; ...en B
	bit 1,d		;cae2   ; bit 1 a 0: el tono, apagado
	call z,L_CB07		;cae4
	bit 1,d		;cae7   ; bit 1 a 1: encendido
	call nz,L_CB03		;cae9
	ld a,b			;caec   ; el bit del canal...
	rlca			;caed   ; ...tres mas alla: el del ruido
	rlca			;caee
	rlca			;caef
	bit 0,d		;caf0   ; bit 0 a 0: el ruido, apagado
	call z,L_CB07		;caf2
	bit 0,d		;caf5   ; bit 0 a 1: encendido
	call nz,L_CB03		;caf7
pon_mezclador:		; registro 7 del PSG = A (y su copia 0xD32D)
	ld (0d32dh),a		;cafa   ; la copia
	ld e,a			;cafd
	ld a,007h		;cafe   ; registro 7
	jp 00093h		;cb00   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG
L_CB03:
	cpl			;cb03   ; el bit a cero (encendido)
	and e			;cb04
	ld e,a			;cb05
	ret			;cb06
L_CB07:
	or e			;cb07   ; el bit a uno (apagado)
	ld e,a			;cb08
	ret			;cb09
motor_sonido:		; una vez por cuadro: los tres canales
	ld a,(0d32dh)		;cb0a   ; el registro 7, otra vez
	call pon_mezclador		;cb0d
	ld c,001h		;cb10   ; C = 1: el registro de tono alto del canal A
	ld ix,0d300h		;cb12   ; el canal A
	exx			;cb16   ; los registros de recambio: B y DE
	ld b,003h		;cb17   ; tres canales de 15 bytes
	ld de,0000fh		;cb19   ; 15 bytes por canal
L_CB1C:
	exx			;cb1c   ; el canal
	ld a,(ix+002h)		;cb1d   ; +2: el sonido
	or a			;cb20   ; 0: nada
	jr nz,L_CB28		;cb21
	call calla_canal		;cb23   ; calla
	jr L_CB2B		;cb26
L_CB28:
	call canal		;cb28   ; lo hace sonar
L_CB2B:
	inc c			;cb2b   ; el registro del canal siguiente
	inc c			;cb2c
	exx			;cb2d
	add ix,de		;cb2e   ; IX + 15
	djnz L_CB1C		;cb30   ; los 3
	ret			;cb32
canal:		; un canal: si acabo la nota, lee la siguiente
	ld a,(ix+002h)		;cb33   ; el sonido
	and 0c0h		;cb36   ; bits 6-7
	cp 0c0h		;cb38   ; 0xC0: una musica
	jp z,caida		;cb3a
	dec (ix+000h)		;cb3d   ; los efectos: la cuenta
	ret nz			;cb40   ; aun suena la nota
lee_nota:		; lee las ordenes del canal: 0xFE repite, 0xFF fin, 0x2x instrumento y duracion, 0x1x ruido, el resto nota
	ld l,(ix+003h)		;cb41   ; la posicion
	ld h,(ix+004h)		;cb44
	ld a,(hl)			;cb47   ; la orden
	cp 0feh		;cb48   ; 0xFE: repetir
	jp z,repite		;cb4a
	jp nc,calla_canal		;cb4d
	ld a,(ix+002h)		;cb50   ; musica?
	and 0c0h		;cb53
	cp 0c0h		;cb55
	ld a,(hl)			;cb57
	jp z,nota_musica		;cb58
	and 0f0h		;cb5b   ; el nibble alto
	cp 020h		;cb5d   ; 0x2x: instrumento y duracion
	jr nz,L_CB8B		;cb5f
	ld a,(hl)			;cb61   ; +5: el instrumento
	ld (ix+005h),a		;cb62
	inc hl			;cb65
	ld a,(hl)			;cb66   ; +1: la duracion
	ld (ix+001h),a		;cb67
	inc hl			;cb6a
	ld a,(ix+005h)		;cb6b   ; el instrumento
	cp 020h		;cb6e   ; 0x20 justo: silencio
	jr nz,L_CB77		;cb70
	dec hl			;cb72   ; la siguiente orden es la que se acaba de leer
	xor a			;cb73   ; volumen 0
	ld b,a			;cb74
	jr L_CBA5		;cb75
L_CB77:
	bit 3,a		;cb77   ; bit 3: con envolvente
	jr z,L_CB8B		;cb79
	ld a,(hl)			;cb7b   ; el periodo de la envolvente
	ld e,a			;cb7c
	ld a,00ch		;cb7d   ; registro 12
	call 00093h		;cb7f   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG
	inc hl			;cb82
	ld a,(hl)			;cb83   ; el byte bajo
	ld e,a			;cb84
	ld a,00bh		;cb85   ; registro 11
	call 00093h		;cb87   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG
	inc hl			;cb8a
L_CB8B:
	ld a,(hl)			;cb8b   ; la orden siguiente
	and 0f0h		;cb8c
	cp 010h		;cb8e   ; 0x1x: ruido
	jr nz,L_CB9D		;cb90
	ld a,(hl)			;cb92   ; el periodo del ruido...
	and 00fh		;cb93
	add a,a			;cb95   ; ...por 2
	ld e,a			;cb96
	ld a,006h		;cb97   ; registro 6
	call 00093h		;cb99   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG
	inc hl			;cb9c
L_CB9D:
	ld a,(hl)			;cb9d   ; la nota: nibble alto el volumen...
	and 0f0h		;cb9e
	ld b,a			;cba0
	xor (hl)			;cba1   ; ...nibble bajo, el periodo alto
	ld d,a			;cba2
	inc hl			;cba3
	ld e,(hl)			;cba4   ; y el periodo bajo
L_CBA5:
	call avanza		;cba5   ; guarda la posicion
	ex de,hl			;cba8   ; HL = el periodo
	call pon_tono		;cba9   ; al PSG
	ld a,b			;cbac   ; el volumen...
	rrca			;cbad
	rrca			;cbae
	rrca			;cbaf
	rrca			;cbb0
	ld h,a			;cbb1   ; ...a H
	ld a,(ix+001h)		;cbb2   ; la duracion...
	ld (ix+000h),a		;cbb5   ; ...a la cuenta
	jr volumen		;cbb8   ; y el volumen al PSG
calla_canal:		; el canal sin sonido
	xor a			;cbba   ; nada
	ld (ix+002h),a		;cbbb   ; +2: sin sonido
	ld h,a			;cbbe   ; volumen 0
	ld (ix+005h),a		;cbbf   ; +5: sin instrumento
	ld (ix+00ch),a		;cbc2   ; +12
	jr volumen		;cbc5
L_CBC7:
	dec (ix+009h)		;cbc7   ; la cuenta de la caida
L_CBCA:
	ld a,(ix+008h)		;cbca   ; el volumen de ahora
	dec a			;cbcd   ; uno menos
	ret m			;cbce   ; por debajo de 0: nada
	ld (ix+008h),a		;cbcf   ; guardado
	ld h,a			;cbd2   ; en H
volumen:		; pone el volumen del canal (registro 8-10, o la envolvente)
	call mezclador		;cbd3   ; el mezclador del canal
	ld a,c			;cbd6   ; el registro de volumen: 8 + canal
	rrca			;cbd7
	add a,088h		;cbd8
	ld d,a			;cbda
	bit 3,(ix+005h)		;cbdb   ; bit 3: envolvente
	jr z,L_CBEA		;cbdf
	ld e,h			;cbe1   ; la forma de la envolvente (H)
	ld a,00dh		;cbe2   ; registro 13
	call 00093h		;cbe4   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG
	ld a,010h		;cbe7   ; volumen 16: por envolvente
	ld h,a			;cbe9
L_CBEA:
	ld a,d			;cbea   ; el registro de volumen
	ld e,h			;cbeb   ; el volumen
	jp 00093h		;cbec   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG
caida:		; la caida de volumen de la nota
	dec (ix+000h)		;cbef   ; musica: la cuenta
	jp z,lee_nota		;cbf2   ; acabo la nota: la siguiente
	dec (ix+009h)		;cbf5   ; la cuenta de la caida
	ld a,(ix+009h)		;cbf8
	cp (ix+000h)		;cbfb   ; llega a la cuenta de la nota?
	jr nz,L_CBC7		;cbfe   ; no: baja el volumen
	ld e,a			;cc00
	ld a,(ix+00eh)		;cc01   ; el volumen minimo
	cp e			;cc04   ; comparado con el de ahora
	ld a,e			;cc05
	jr nc,L_CBCA		;cc06   ; aun queda: baja
	ret			;cc08
nota_musica:		; la nota de una musica (canales con los bits 6-7 a 1)
	ld a,(hl)			;cc09   ; la orden de musica
	and 0f0h		;cc0a
	cp 0d0h		;cc0c   ; 0xDx: la unidad de duracion
	ld a,(hl)			;cc0e
	jr nz,L_CC18		;cc0f
	and 00fh		;cc11   ; x
	ld (ix+00bh),a		;cc13   ; +11
	inc hl			;cc16
	ld a,(hl)			;cc17
L_CC18:
	cp 0f0h		;cc18   ; 0xFx: volumen y caida
	jr c,L_CC34		;cc1a
	and 00fh		;cc1c   ; x
	ld (ix+007h),a		;cc1e   ; +7: el volumen
	inc hl			;cc21
	ld a,(hl)			;cc22   ; el byte siguiente
	and 0f0h		;cc23
	rrca			;cc25
	rrca			;cc26
	rrca			;cc27
	rrca			;cc28
	ld (ix+00dh),a		;cc29   ; nibble alto: +13, cuando empieza la caida
	ld a,(hl)			;cc2c
	and 00fh		;cc2d
	ld (ix+00eh),a		;cc2f   ; nibble bajo: +14, el volumen minimo
	inc hl			;cc32
	ld a,(hl)			;cc33
L_CC34:
	cp 0e0h		;cc34   ; 0xEx: octava o desafinado
	jr c,L_CC49		;cc36
	and 00fh		;cc38
	bit 3,a		;cc3a   ; bit 3 a uno...
	jr z,L_CC44		;cc3c
	ld (ix+00ch),a		;cc3e   ; ...+12: desafina (periodo + 1)
	inc hl			;cc41
	jr nota_musica		;cc42   ; otra orden
L_CC44:
	ld (ix+006h),a		;cc44   ; +6: la octava
	inc hl			;cc47
	ld a,(hl)			;cc48
L_CC49:
	and 00fh		;cc49   ; la nota: nibble bajo, cuantas unidades dura
	ld b,a			;cc4b
	ld a,(ix+00bh)		;cc4c   ; la unidad
	jr z,L_CC56		;cc4f   ; 0: una unidad
L_CC51:
	add a,(ix+00bh)		;cc51   ; por n
	djnz L_CC51		;cc54
L_CC56:
	ld (ix+001h),a		;cc56   ; +1: la duracion
	ld a,(hl)			;cc59
	call avanza		;cc5a   ; guarda la posicion
	and 0f0h		;cc5d   ; nibble alto: la nota (0-11; 12 silencio)
	rrca			;cc5f
	rrca			;cc60
	rrca			;cc61
	rrca			;cc62
	ld b,a			;cc63
	sub 00ch		;cc64   ; 12: silencio (volumen 0)
	jr z,L_CC6B		;cc66
	ld a,(ix+007h)		;cc68   ; si no, el volumen
L_CC6B:
	ld (ix+008h),a		;cc6b   ; +8: el de ahora
	ld d,a			;cc6e
	ld e,(ix+001h)		;cc6f   ; la duracion...
	ld (ix+000h),e		;cc72   ; ...a la cuenta
	ld a,(ix+00dh)		;cc75   ; + cuando empieza la caida
	add a,e			;cc78
	ld (ix+009h),a		;cc79   ; +9
	ld a,b			;cc7c
	ld hl,0ccbbh		;cc7d   ; el periodo de la nota...
	call suma_hl		;cc80
	ld l,(hl)			;cc83   ; ...a HL
	ld h,000h		;cc84
	ld a,(ix+006h)		;cc86   ; la octava
	or a			;cc89   ; 0: la mas alta
	jr z,pon_tono		;cc8a
	ld b,a			;cc8c
L_CC8D:
	add hl,hl			;cc8d   ; el periodo por 2, una vez por octava
	djnz L_CC8D		;cc8e
pon_tono:		; el periodo HL al tono del canal (registros 0-5 del PSG)
	ld a,(ix+00ch)		;cc90   ; desafinado?
	or a			;cc93
	jr z,L_CC97		;cc94
	inc hl			;cc96   ; periodo + 1
L_CC97:
	ld a,c			;cc97   ; el registro alto del tono
	ld e,h			;cc98   ; H
	call 00093h		;cc99   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG
	ld a,c			;cc9c   ; el registro bajo
	dec a			;cc9d
	ld e,l			;cc9e   ; L
	call 00093h		;cc9f   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG
	ld a,(ix+002h)		;cca2   ; musica?
	and 0c0h		;cca5
	cp 0c0h		;cca7
	ret nz			;cca9   ; no: ya esta
	ld h,d			;ccaa   ; el volumen
	ld a,002h		;ccab   ; instrumento 2: tono
	ld (ix+005h),a		;ccad
	jp volumen		;ccb0   ; el volumen al PSG
avanza:		; guarda HL + 1 como la posicion del canal
	inc hl			;ccb3
	ld (ix+003h),l		;ccb4   ; +3 y +4: la posicion
	ld (ix+004h),h		;ccb7
	ret			;ccba

; ----------------------------------------------------------------------
; DATOS notas: el periodo de las 12 notas de la octava mas alta (se dobla una
;   vez por octava)
;   0xccbb..0xccc5  (10 bytes)
DATA_notas:
	defb 06bh,065h,05fh,05ah,055h,050h,04ch,047h,043h,040h	; ccbb  ke_ZUPLGC@

; ----------------------------------------------------------------------
; DATOS sonidos: la tabla de los sonidos del menu y sus notas (la del Vol. 2,
;   0xCCC2)
;   0xccc5..0xcd60  (155 bytes)
DATA_sonidos:
	defb 03ch,039h,0f5h,0cch,02ah,0cdh,05fh,0cdh,05fh,0cdh,05fh,0cdh,05fh,0cdh,05fh,0cdh	; ccc5  <9..*._._._._._.
	defb 05fh,0cdh,05fh,0cdh,05fh,0cdh,05fh,0cdh,05fh,0cdh,05fh,0cdh,05fh,0cdh,05fh,0cdh	; ccd5  _._._._._._._._.
	defb 05fh,0cdh,05fh,0cdh,05fh,0cdh,05fh,0cdh,05fh,0cdh,05fh,0cdh,05fh,0cdh,05fh,0cdh	; cce5  _._._._._._._._.
	defb 022h,001h,0b0h,030h,0b0h,037h,0b0h,033h,0c0h,02fh,0c0h,029h,0b0h,025h,0a0h,021h	; ccf5  "..0.7.3./.).%.!
	defb 090h,024h,080h,021h,060h,030h,060h,037h,060h,033h,060h,02fh,060h,029h,050h,025h	; cd05  .$.!`0`7`3`/`)P%
	defb 050h,021h,050h,024h,040h,030h,030h,037h,040h,02fh,030h,029h,030h,025h,030h,021h	; cd15  P!P$@007@/0)0%0!
	defb 030h,024h,030h,021h,0ffh,022h,001h,040h,0d8h,0a0h,0cfh,0c0h,0b0h,0c0h,094h,0c0h	; cd25  0$0!.".@........
	defb 06fh,0c0h,053h,0c0h,03eh,0c0h,02eh,0b0h,023h,080h,01ah,060h,0b0h,070h,094h,080h	; cd35  o.S.>...#..`.p..
	defb 06fh,090h,053h,080h,03eh,070h,02eh,060h,023h,060h,01ah,050h,094h,050h,06fh,050h	; cd45  o.S.>p.`#`.P.PoP
	defb 053h,050h,03eh,040h,02eh,040h,023h,030h,01ah,0ffh,0ffh	; cd55  SP>@.@#0...

; ======================================================================
; CODIGO 0xcd60..0xcd7c  (28 bytes)
; ======================================================================


proteccion_ok:		; la proteccion pasada: ya no se vuelve a leer el disco
	call quita_lectura		;cd60   ; lee y quita la lectura
	ret			;cd63
proteccion_mal:		; la proteccion no pasada: pantalla apagada
	call quita_lectura		;cd64   ; lee y quita la lectura
	ld c,001h		;cd67
	ld b,000h		;cd69   ; registro 1 del VDP = 0: pantalla apagada
	call 00047h		;cd6b   ; BIOS WRTVDP - Writes data in the VDP-register | WRTVDP
	ret			;cd6e
quita_lectura:		; cambia las dos llamadas a la BDOS de lee_proteccion: la primera por un `ret` (0xCD7B) y la lectura por pon_firma (0xCD7C)
	ld hl,lcd7bh		;cd6f   ; un ret
	ld (0cd9dh),hl		;cd72
	ld hl,0cd7ch		;cd75   ; pon_firma
	ld (0cdbch),hl		;cd78
L_CD7B:
	ret			;cd7b   ; el ret que se usa en vez de la BDOS

; ----------------------------------------------------------------------
; DATOS pon_firma: codigo que se usa cuando ya se paso la proteccion (lo pone
;   quita_lectura): copia "HPR-0006" a 0x80F0 y va a firma_ok
;   0xcd7c..0xcd8c  (16 bytes)

; ----------------------------------------------------------------------
; -----  La proteccion: el sector 14  -----
; ----------------------------------------------------------------------
DATA_pon_firma:
	defb 011h,0f0h,080h,021h,02ch,0ceh,00eh,008h,0edh,0b0h,021h,000h,080h,0c3h,00ch,0ceh	; cd7c  ...!,.....!.....

; ======================================================================
; CODIGO 0xcd8c..0xce2c  (160 bytes)
; ======================================================================


proteccion:		; lee el sector 14; si no la pasa, pantalla apagada; y deja de leer el disco las veces siguientes
	call lee_proteccion		;cd8c   ; la lectura
	ld a,(0d550h)		;cd8f   ; 0xD550: 0 si no se paso
	or a			;cd92   ; cero: no
	jr z,$-47		;cd93   ; proteccion_mal
	jr $-53		;cd95   ; proteccion_ok
lee_proteccion:		; lee el sector 14 en 0x8000 con su propia rutina de error; 0xD550 empieza en 0xC0 (distinto de cero), asi que si la lectura no da error, se pasa
	ld de,08000h		;cd97   ; bufer de la BDOS = 0x8000
	ld c,01ah		;cd9a   ; BDOS 0x1A
	call 0f37dh		;cd9c   ; (esta llamada la cambia quita_lectura por un ret)
	ld hl,(0f323h)		;cd9f   ; guarda DISKVE
	push hl			;cda2
	ld hl,0d551h		;cda3   ; DISKVE -> 0xD551 -> error_proteccion
	ld (0f323h),hl		;cda6
	ld hl,error_proteccion		;cda9   ; la rutina de error
	ld (0d551h),hl		;cdac   ; en 0xD551
	ld a,l			;cdaf
	ld (0d550h),a		;cdb0
	ld de,0000eh		;cdb3   ; el sector 14
	ld hl,00100h		;cdb6   ; H = 1 sector, unidad 0
	ld c,02fh		;cdb9   ; BDOS 0x2F
	call 0f37dh		;cdbb   ; (esta llamada la cambia quita_lectura por pon_firma)
	pop hl			;cdbe   ; DISKVE como estaba
	ld (0f323h),hl		;cdbf
	ret			;cdc2
error_proteccion:		; DISKVE durante la lectura del sector 14 (C = el error): con error de datos (4) o sector no encontrado (8) mira lo leido; con cualquier otro, no se pasa
	ld a,c			;cdc3   ; C = el error
	cp 004h		;cdc4
	jr z,L_CDCC		;cdc6   ; 4: error de datos
	cp 008h		;cdc8   ; 8: sector no encontrado
	jr nz,firma_mal		;cdca
L_CDCC:
	ld hl,08000h		;cdcc   ; lo leido
	push hl			;cdcf
	call suma_512		;cdd0   ; su suma
	cp 00ah		;cdd3   ; 0x0A?
	pop hl			;cdd5
	jr z,firma_ok		;cdd6   ; si: mira la firma
	ld hl,0d000h		;cdd8
	ld bc,03000h		;cddb   ; 12 KB
L_CDDE:
	ld a,0e5h		;cdde   ; 0xE5...
	cp (hl)			;cde0   ; ...aqui?
	call z,mira_tramo		;cde1   ; si: mira el tramo
	inc hl			;cde4   ; el byte siguiente
	dec bc			;cde5
	ld a,b			;cde6
	or c			;cde7
	jr nz,L_CDDE		;cde8   ; los 12 KB
	jr firma_mal		;cdea   ; nada: no se pasa
mira_tramo:		; el tramo de 512 bytes en HL suma 0x0A: a firma_ok (quitando la vuelta)
	push bc			;cdec
	push hl			;cded
	call suma_512		;cdee   ; la suma del tramo
	cp 00ah		;cdf1   ; 0x0A?
	jr nz,L_CDFB		;cdf3   ; no
	pop hl			;cdf5
	pop bc			;cdf6
	inc sp			;cdf7   ; fuera la vuelta del call: a firma_ok
	inc sp			;cdf8
	jr firma_ok		;cdf9
L_CDFB:
	pop hl			;cdfb
	pop bc			;cdfc
	ret			;cdfd
suma_512:		; A = la suma de los 512 bytes desde HL
	ld bc,00200h		;cdfe   ; 512 bytes
	sub a			;ce01   ; A = 0
L_CE02:
	add a,(hl)			;ce02   ; suma
	inc hl			;ce03
	dec bc			;ce04
	ld e,a			;ce05   ; guarda la suma
	ld a,b			;ce06
	or c			;ce07
	ld a,e			;ce08   ; la suma otra vez
	jr nz,L_CE02		;ce09   ; los 512
	ret			;ce0b
firma_ok:		; en HL + 0xF0 tiene que estar "HPR-0006": 0xD550 = 0xFF; si no, 0
	ld bc,000f0h		;ce0c   ; HL + 0xF0
	add hl,bc			;ce0f
	ld de,0ce2ch		;ce10   ; la firma
	ld b,008h		;ce13   ; 8 bytes
L_CE15:
	ld a,(de)			;ce15   ; el de la firma...
	cp (hl)			;ce16   ; ...igual al leido?
	jr nz,firma_mal		;ce17   ; no: no se pasa
	inc hl			;ce19
	inc de			;ce1a
	djnz L_CE15		;ce1b   ; los 8
	ld a,0ffh		;ce1d   ; 0xFF: pasada
	ld (0d550h),a		;ce1f
	ld c,000h		;ce22   ; C = 0: ignorar el error
	ret			;ce24
firma_mal:		; 0xD550 = 0 y C = 0 (ignorar el error)
	sub a			;ce25   ; A = 0
	ld (0d550h),a		;ce26   ; 0xD550 = 0: no pasada
	ld c,000h		;ce29   ; C = 0: ignorar el error
	ret			;ce2b

; ----------------------------------------------------------------------
; DATOS firma: "HPR-0006": los 8 bytes que lleva el sector 14 en su 0xF0
;   0xce2c..0xce34  (8 bytes)
DATA_firma:
	defb 048h,050h,052h,02dh,030h,030h,030h,036h	; ce2c  HPR-0006

; ======================================================================
; CODIGO 0xce34..0xce6c  (56 bytes)
; ======================================================================


pinta_fuente:		; la fuente (0xCE6C) en los patrones desde el 0x2080 (caracter 0x10) de los tres tercios
	call prepara_vram		;ce34   ; patrones a cero y los colores de 0 a 15
	ld de,0ce6ch		;ce37   ; la fuente comprimida
	ld hl,02080h		;ce3a   ; desde el caracter 0x10
	call L_C28C		;ce3d   ; en los tres tercios
	ld a,0f0h		;ce40   ; y sus colores a 0xF0 (blanco)...
	ld hl,00080h		;ce42   ; ...desde el color del caracter 0x10
	ld bc,00158h		;ce45   ; 0x158 bytes: 43 caracteres
	jp L_C27B		;ce48
prepara_vram:		; borra los patrones 0x2000-0x207F y escribe dieciseis grupos de colores 0, 1, 2... 15 desde 0x0000 (lo mismo que la rutina 0x4782 del Billiards del Vol. 2)
	ld hl,02000h		;ce4b   ; los patrones de los caracteres 0-15
	ld bc,00080h		;ce4e   ; 0x80 bytes
	xor a			;ce51   ; a cero
	call L_C27B		;ce52
	ld hl,00000h		;ce55   ; y los colores desde 0x0000
	ld de,00008h		;ce58   ; de 8 en 8
	ld b,010h		;ce5b   ; dieciseis grupos
L_CE5D:
	push bc			;ce5d
	ld bc,00008h		;ce5e   ; un caracter
	push hl			;ce61
	call L_C27B		;ce62   ; del color A
	pop hl			;ce65
	add hl,de			;ce66
	inc a			;ce67   ; el color siguiente
	pop bc			;ce68
	djnz L_CE5D		;ce69   ; los dieciseis
	ret			;ce6b

; ----------------------------------------------------------------------
; DATOS fuente: la fuente del menu, comprimida (rle_vram)
;   0xce6c..0xcf8e  (290 bytes)
DATA_fuente:
	defb 08bh,000h,01ch,022h,063h,063h,063h,022h,01ch,000h,018h,038h,004h,018h,0c9h,07eh	; ce6c  ..."ccc"...8...~
	defb 000h,03eh,063h,003h,00eh,03ch,070h,07fh,000h,03eh,063h,003h,00eh,003h,063h,03eh	; ce7c  .>c..<p..>c...c>
	defb 000h,00eh,01eh,036h,066h,066h,07fh,006h,000h,07fh,060h,07eh,063h,003h,063h,03eh	; ce8c  ...6ff....`~c.c>
	defb 000h,03eh,063h,060h,07eh,063h,063h,03eh,000h,07fh,063h,006h,00ch,018h,018h,018h	; ce9c  .>c`~cc>..c.....
	defb 000h,03eh,063h,063h,03eh,063h,063h,03eh,000h,03eh,063h,063h,03fh,003h,063h,03eh	; ceac  .>cc>cc>.>cc?.c>
	defb 03ch,042h,099h,0a1h,0a1h,099h,042h,03ch,028h,000h,004h,000h,001h,07eh,004h,000h	; cebc  <B....B<(....~..
	defb 0c1h,01ch,036h,063h,063h,07fh,063h,063h,000h,07eh,063h,063h,07eh,063h,063h,07eh	; cecc  ..6cc.cc.~cc~cc~
	defb 000h,03eh,063h,060h,060h,060h,063h,03eh,000h,07ch,066h,063h,063h,063h,066h,07ch	; cedc  .>c```c>.|fcccf|
	defb 000h,07fh,060h,060h,07eh,060h,060h,07fh,000h,07fh,060h,060h,07eh,060h,060h,060h	; ceec  ..``~``...``~```
	defb 000h,03eh,063h,060h,067h,063h,063h,03fh,000h,063h,063h,063h,07fh,063h,063h,063h	; cefc  .>c`gcc?.ccc.ccc
	defb 000h,03ch,005h,018h,083h,03ch,000h,01fh,004h,006h,08bh,066h,03ch,000h,063h,066h	; cf0c  .<...<.....f<.cf
	defb 06ch,078h,07ch,06eh,067h,000h,006h,060h,093h,07fh,000h,063h,077h,07fh,07fh,06bh	; cf1c  lx|ng..`...cw..k
	defb 063h,063h,000h,063h,073h,07bh,07fh,06fh,067h,063h,000h,03eh,005h,063h,0a3h,03eh	; cf2c  cc.cs{.ogc.>.c.>
	defb 000h,07eh,063h,063h,063h,07eh,060h,060h,000h,03eh,063h,063h,063h,06fh,066h,03dh	; cf3c  .~ccc~``.>cccof=
	defb 000h,07eh,063h,063h,062h,07ch,066h,063h,000h,03eh,063h,060h,03eh,003h,063h,03eh	; cf4c  .~ccb|fc.>c`>.c>
	defb 000h,07eh,006h,018h,001h,000h,006h,063h,082h,03eh,000h,004h,063h,0a3h,036h,01ch	; cf5c  .~.....c.>..c.6.
	defb 008h,000h,063h,063h,06bh,06bh,07fh,077h,022h,000h,063h,076h,03ch,01ch,01eh,037h	; cf6c  ..cckk.w".cv<..7
	defb 063h,000h,066h,066h,07eh,03ch,018h,018h,018h,000h,07fh,007h,00eh,01ch,038h,070h	; cf7c  c.ff~<........8p
	defb 07fh,000h	; cf8c

; ----------------------------------------------------------------------
; DATOS restos: 370 bytes tras el final de la fuente (su 0 de fin esta en
;   0xCF8D) que nada lee: ningun puntero llega, y medido: con los 370 bytes
;   cambiados por 0x5A, la VRAM sale identica en los 520 cuadros de portada,
;   titulo y menu, y la RAM igual tras las diez cargas (las cinco entradas,
;   con y sin cartucho SCC)
;   0xcf8e..0xd100  (370 bytes)
DATA_restos:
	defb 078h,020h,078h,040h,068h,060h,000h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; cf8e  x x@h`..........
	defb 0ffh,0ffh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; cf9e  ................
	defb 000h,000h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; cfae  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; cfbe  ................
	defb 0ffh,0ffh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; cfce  ................
	defb 000h,000h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; cfde  ................
	defb 0ffh,0ffh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; cfee  ................
	defb 000h,000h,03ah,042h,0f3h,026h,040h,0cdh,024h,000h,0c9h,000h,000h,000h,000h,000h	; cffe  ..:B.&@.$.......
	defb 000h,000h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; d00e  ................
	defb 0ffh,0ffh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d01e  ................
	defb 000h,000h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; d02e  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; d03e  ................
	defb 0ffh,0ffh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d04e  ................
	defb 000h,000h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; d05e  ................
	defb 0ffh,0ffh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d06e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d07e  ................
	defb 000h,000h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; d08e  ................
	defb 0ffh,0ffh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d09e  ................
	defb 000h,000h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; d0ae  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; d0be  ................
	defb 0ffh,0ffh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d0ce  ................
	defb 000h,000h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; d0de  ................
	defb 0ffh,0ffh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d0ee  ................
	defb 000h,000h	; d0fe
