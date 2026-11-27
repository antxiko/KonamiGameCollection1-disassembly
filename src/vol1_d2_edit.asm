; ==========================================================================
; Konami Game Collection - vol1_d2 - edit (se ejecuta en 0xB926)
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x0b926


; ----------------------------------------------------------------------
; Etiquetas que no caen en ninguna posicion emitida del listado
; (destinos fuera del binario o dentro de una instruccion).
; ----------------------------------------------------------------------
L_BBFB:	equ 0x0bbfb
L_BC6C:	equ 0x0bc6c
L_C41D:	equ 0x0c41d

; ----------------------------------------------------------------------
; DATOS cabecera_bload: La cabecera de BLOAD: 0xFE, inicio 0xB92D, fin 0xC940,
;   ejecucion 0xB92D.
;   0xb926..0xb92d  (7 bytes)
DATA_cabecera_bload:
	defb 0feh,02dh,0b9h,040h,0c9h,02dh,0b9h	; b926

; ======================================================================
; CODIGO 0xb92d..0xb9b6  (137 bytes)
; ======================================================================


tabla_del_editor:		; Diez saltos que llama KING.USR: las siete de GAME.USR en el mismo orden (0-6) y tres solo del editor (7-9: cada cuadro del editor, su pantalla y el paso a la tarea 1)
	jp L_BD5B		;b92d   ; 0: copia_filas, la misma de GAME.USR (0xBD5B)
L_B930:
	jp carga_la_fase_del_editor		;b930   ; 1: la carga de la fase del editor (0xC597)
L_B933:
	jp L_BBFB		;b933   ; 2: el mapa entre fases (0xBBFB)
L_B936:
	jp L_BC6C		;b936   ; 3: lo que KING.USR hace cada cuadro con el bit 0 de 0xD851 a cero (0xBC6C)
L_B939:
	jp L_C83F		;b939   ; 4: la secuencia de 0xC83F
L_B93C:
	jp L_C41D		;b93c   ; 5: la de 0xC41D
L_B93F:
	jp sin_claves		;b93f   ; 6: en GAME.USR, las claves; aqui 0xB94B, que vuelve sin acarreo
L_B942:
	jp cada_cuadro_del_editor		;b942   ; 7: cada cuadro del editor (KING.USR 0x8472)
L_B945:
	jp pinta_el_editor		;b945   ; 8: dibuja la pantalla del editor (KING.USR 0x8479)
L_B948:
	jp al_menu		;b948   ; 9: pone el editor en el estado 1, el menu (KING.USR 0x8485)
sin_claves:		; La entrada 6: `or a / ret`, sin acarreo; KING.USR (0x96E7) sigue con el bucle de juego
	or a			;b94b   ; NC: KING.USR sigue con el bucle de juego
	ret			;b94c
pinta_el_editor:		; La pantalla del editor: el marco (0xC2D5), los guiones de KING.USR del fondo del juego, y los valores de partida de 0xDC82-0xDCA1
	ld de,0c2d5h		;b94d   ; el guion con direccion de 0xC2D5
	call 08705h		;b950   ; dibuja_guion_con_direccion de KING.USR
	ld hl,02200h		;b953   ; el guion de 0xA1F2 de KING.USR en los tres tercios (VRAM 0x2200)
	ld de,0a1f2h		;b956   ; el guion de 0xA1F2 de KING.USR...
	call 086e2h		;b959   ; ...en los tres tercios
	call 0aa55h		;b95c   ; la columna decorativa de KING.USR
	ld hl,00228h		;b95f   ; el guion 0xA333 en VRAM 0x0228
	ld de,0a333h		;b962   ; el guion 0xA333
	call 086e2h		;b965   ; en los tres tercios
	ld hl,02340h		;b968   ; voltea 15 patrones de 0x2340 a 0x23B8 (voltea_patrones de KING.USR)
	ld de,023b8h		;b96b   ; hasta 0x23B8
	ld c,00fh		;b96e   ; 15 patrones
	call 08759h		;b970   ; voltea_patrones de KING.USR
	ld de,0a397h		;b973   ; el guion 0xA397 en VRAM 0x03B8
	ld hl,003b8h		;b976   ; en VRAM 0x03B8
	call 086e2h		;b979
	ld b,006h		;b97c   ; seis repeticiones del mismo guion, una cada 8 filas
	ld hl,02430h		;b97e   ; desde VRAM 0x2430
repite_franja_seis_veces:		; Bucle que dibuja el guion 0xA329 seis veces, bajando 8 filas de VRAM en cada vuelta
	ld de,0a329h		;b981   ; DE = el guion 0xA329
	push hl			;b984   ; guarda la posicion y la cuenta
	push bc			;b985
	call 086e2h		;b986   ; lo dibuja en los tres tercios
	pop bc			;b989
	pop hl			;b98a
	ld de,00008h		;b98b   ; la vuelta siguiente, 8 filas mas abajo
	add hl,de			;b98e
	djnz repite_franja_seis_veces		;b98f   ; seis veces
	ld de,0a3ach		;b991   ; rematado el bucle, el guion 0xA3AC en VRAM 0x0430
	ld hl,00430h		;b994   ; en VRAM 0x0430
	call 086e2h		;b997
	ld hl,0b9b6h		;b99a   ; once bytes de 0xB9B6...
	ld de,0dc82h		;b99d   ; ...a 0xDC82: el cursor y lo demas al empezar
	ld bc,00011h		;b9a0   ; 0x11 bytes
	ldir		;b9a3
	ld hl,0dc92h		;b9a5   ; 0xDC92 = 0x13...
	ld (hl),013h		;b9a8
	inc hl			;b9aa
	ld (hl),00ch		;b9ab   ; ...y 0xDC93 = 0x0C
	ld hl,0dca0h		;b9ad   ; 0xDCA0 y 0xDCA1 = 2
	ld (hl),002h		;b9b0   ; el cursor de escalera en la fila 2...
	inc hl			;b9b2
	ld (hl),002h		;b9b3   ; ...columna 2
	ret			;b9b5

; ----------------------------------------------------------------------
; DATOS partida_del_editor: Once bytes que pinta_el_editor copia a 0xDC82 con
;   0x11 de largo (los seis siguientes son ya codigo): la fila y la columna
;   del cursor (3, 1), la puerta (0x18, 0x18) y los tres enemigos
;   0xb9b6..0xb9c1  (11 bytes)
DATA_B9B6:
	defb 003h,001h,018h,018h,000h,010h,008h,010h,008h,010h,008h	; b9b6  ...........

; ======================================================================
; CODIGO 0xb9c1..0xc175  (1972 bytes)
; ======================================================================


cada_cuadro_del_editor:		; La entrada 7: las teclas de funcion (fila 6 de la matriz, con flanco en 0xDC90) y Q; luego salta por el estado de 0xDC80
	ld a,(0dc80h)		;b9c1   ; B = el estado del editor (0xDC80)
	ld b,a			;b9c4   ; B = el estado
	ld a,006h		;b9c5   ; la fila 6 de la matriz: F3 F2 F1 CODE CAPS GRAPH CTRL SHIFT
	call 00141h		;b9c7   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	cpl			;b9ca   ; a 1 lo pulsado
	ld hl,0dc91h		;b9cb   ; 0xDC91: la muestra anterior
	ld c,(hl)			;b9ce   ; C = la muestra anterior
	ld (hl),a			;b9cf   ; guarda la nueva
	xor c			;b9d0   ; los bits recien pulsados...
	and (hl)			;b9d1   ; solo los recien pulsados
	dec hl			;b9d2
	ld (hl),a			;b9d3   ; ...en 0xDC90
	bit 1,a		;b9d4   ; CTRL recien pulsada: sigue el editor
	jr nz,estado_1_menu		;b9d6
	ld a,004h		;b9d8   ; la fila 4: Q es el bit 6
	call 00141h		;b9da   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	bit 6,a		;b9dd   ; sin Q: sigue el editor
	jr nz,estado_1_menu		;b9df   ; sin Q, al estado que toque
	ld hl,00000h		;b9e1   ; con Q: la tarea 0 (0xD800-0xD803 a cero)...
	ld (0d800h),hl		;b9e4   ; 0xD800-0xD803 a cero: la tarea 0
	ld (0d802h),hl		;b9e7
	ld hl,0dc80h		;b9ea   ; ...y 0xDC80-0xDCAF a cero: se sale del editor
	ld de,0dc81h		;b9ed
	ld bc,0002fh		;b9f0
	ld (hl),000h		;b9f3
	ldir		;b9f5   ; 0x30 bytes a cero
	ret			;b9f7   ; fuera del editor
estado_1_menu:		; Estado 1, el menu de caracteres: F3 elige, F2 pregunta si se borra todo, F4 y F5 las otras pantallas; si no, los cursores mueven la eleccion (0xDC81)
	dec b			;b9f8   ; estado 1?
	jp nz,estado_2_coloca		;b9f9   ; los demas estados
	push hl			;b9fc
	ld hl,0c1c4h		;b9fd   ; cinco bytes de 0xC1C4 al sprite de 0xD8B4
	ld de,0d8b4h		;ba00
	ld bc,00005h		;ba03
	ldir		;ba06   ; la flecha en el menu
	pop hl			;ba08
	ld a,(hl)			;ba09   ; A = los recien pulsados de la fila 6
	bit 7,a		;ba0a   ; F3: elegir
	jr nz,elige		;ba0c   ; F3
	bit 6,a		;ba0e   ; F2: borrar
	jr nz,a_borrar_todo		;ba10   ; F2
	ld a,007h		;ba12   ; la fila 7: F4 es el bit 0, F5 el 1
	call 00141h		;ba14   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	bit 0,a		;ba17   ; F4
	jr z,a_guardar_o_cargar		;ba19   ; F4 (a cero lo pulsado)
	bit 1,a		;ba1b   ; F5
	jr z,a_cambiar_la_piramide		;ba1d   ; F5
	ld hl,0dc81h		;ba1f   ; si no, la eleccion del menu (0xDC81)...
	ld a,(0d808h)		;ba22   ; ...sube o baja con los cursores (flanco de 0xD808)
	call con_arriba_y_abajo		;ba25   ; con arriba y abajo...
	and 00fh		;ba28   ; de 0 a 15
	ld (hl),a			;ba2a   ; ...la eleccion nueva
	ld hl,0c175h		;ba2b   ; y su posicion en la tabla de 0xC175...
	ld de,0d8b0h		;ba2e
	add a,a			;ba31   ; dos bytes por eleccion
	call 08156h		;ba32
	ldi		;ba35   ; ...va al sprite de la flecha (0xD8B0)
	ldi		;ba37   ; Y y X de la flecha
patron_y_parpadeo:		; El patron 0xA0 del sprite y su color: 8 o 0 segun el bit 3 del contador de cuadros (parpadea)
	ex de,hl			;ba39   ; HL = el patron del sprite
	ld (hl),0a0h		;ba3a   ; el patron 0xA0
	inc hl			;ba3c
	ld a,(0d803h)		;ba3d   ; el contador de cuadros...
	bit 3,a		;ba40   ; el bit 3 del contador
	ld (hl),000h		;ba42   ; ...color 0 con el bit 3...
	ret nz			;ba44
	ld (hl),008h		;ba45   ; ...y 8 sin el
	ret			;ba47
a_cambiar_la_piramide:		; F5: "CHANGE THE PYRAMID" (0xC2B9) y el estado 0x0E
	call borra_texto_y_flecha		;ba48   ; borra la zona del texto
	ld de,0c2b9h		;ba4b   ; el guion de 0xC2B9
	call 0819fh		;ba4e   ; el guion de texto (0x819F de KING.USR)
	ld a,001h		;ba51   ; 0xDCB0 = 1, 0xDCB1 = 1...
	ld hl,0dcb0h		;ba53   ; 0xDCB0 = 1 (la piramide 01, en BCD)...
	ld (hl),a			;ba56
	inc hl			;ba57
	ld (hl),a			;ba58   ; ...0xDCB1 = 1 (en binario)...
	inc hl			;ba59
	ld (hl),010h		;ba5a   ; ...0xDCB2 = 0x10, 0xDCB3 = 0x11
	inc hl			;ba5c
	ld (hl),011h		;ba5d   ; ...y sus letras "0" y "1"
	ld a,00eh		;ba5f   ; el estado 0x0E
	jr pon_el_estado		;ba61   ; al estado 14
a_guardar_o_cargar:		; F4: 0xDCB1 = 1, la pantalla de 0xC8BD y el estado 9
	ld a,001h		;ba63   ; la fase 1...
	ld (0dcb1h),a		;ba65
	call puerta_de_la_fase		;ba68   ; ...su puerta
	ld a,009h		;ba6b   ; al estado 9: montar la fase
pon_el_estado:		; 0xDC80 = A
	ld (0dc80h),a		;ba6d   ; el estado
	ret			;ba70
a_borrar_todo:		; F2: "ARE YOU SURE TO CLEAR DATA" (0xC1A5) y el estado 3
	call borra_texto_y_flecha		;ba71
	ld de,0c1a5h		;ba74   ; el guion de 0xC1A5
	call 0819fh		;ba77   ; el guion de texto (0x819F de KING.USR)
	jr dos_estados_mas		;ba7a   ; al estado 3
a_guardar_o_cargar_2:		; La eleccion 15 (SAVE OR LOAD): el estado 0x0D y el texto de 0xC29C
	ld (hl),00dh		;ba7c   ; HL = 0xDC80: el estado 0x0D
	call borra_texto_y_flecha		;ba7e
	ld de,0c29ch		;ba81   ; el guion de 0xC29C
	call 0819fh		;ba84   ; el guion de texto (0x819F de KING.USR)
	ret			;ba87
elige:		; F3: segun la eleccion del menu (0xDC81: 0 NULL, 1 WALL, 2 y 3 STEPS, 4 SWORD, 5 PICK, 6 ENEMY, 7 ENEMY DELETE, 8-13 CRYSTAL, 14 CLEAR DOOR, 15 SAVE OR LOAD), el estado: 4 y 5 las escaleras, 6 la puerta, 7 y 8 los enemigos, 0x0D guardar o cargar, y 2 (poner el caracter) las demas
	call redibuja_la_vista		;ba88   ; redibuja la vista
	ld hl,0dc81h		;ba8b   ; A = la eleccion
	ld a,(hl)			;ba8e   ; A = la eleccion, HL = el estado
	dec hl			;ba8f
	cp 00fh		;ba90   ; 15 (SAVE OR LOAD): el estado 0x0D
	jr z,a_guardar_o_cargar_2		;ba92
	cp 002h		;ba94   ; 2 (STEPS): el estado 4
	jr z,L_BAAD		;ba96
	cp 003h		;ba98   ; 3 (STEPS, la otra): el 5
	jr z,L_BAAC		;ba9a
	cp 00eh		;ba9c   ; 14 (CLEAR DOOR): el 6
	jr z,L_BAAB		;ba9e
	cp 006h		;baa0   ; 6 (ENEMY): el 7
	jr z,L_BAAA		;baa2
	cp 007h		;baa4   ; 7 (ENEMY DELETE): el 8; las demas, el 2 (0xC066)
	jp nz,estado_mas_uno		;baa6
	inc (hl)			;baa9   ; cada inc, un estado mas
L_BAAA:
	inc (hl)			;baaa
L_BAAB:
	inc (hl)			;baab
L_BAAC:
	inc (hl)			;baac
L_BAAD:
	inc (hl)			;baad
dos_estados_mas:		; 0xDC80 += 2
	ld hl,0dc80h		;baae
	inc (hl)			;bab1   ; + 2
	inc (hl)			;bab2
	ret			;bab3
estado_2_coloca:		; Estado 2: la flecha fuera y el cursor por la sala; con la barra pone el caracter elegido en la celda; F1 vuelve al menu
	dec b			;bab4   ; estado 2?
	jp nz,estado_3_borra		;bab5   ; los demas estados
	ld a,0c3h		;bab8   ; 0xC3: los sprites de 0xD8B4 y 0xD8B8 fuera...
	ld (0d8b4h),a		;baba   ; y 0xD8B8
	ld (0d8b8h),a		;babd
	ld a,0d0h		;bac0   ; ...y 0xD0 en 0xD8DC: fin de la lista
	ld (0d8dch),a		;bac2
	ld a,(hl)			;bac5   ; A = los recien pulsados de la fila 6
	ld hl,0dc80h		;bac6
	bit 5,a		;bac9   ; F1: al menu
	jr z,mueve_el_cursor		;bacb   ; sin F1: el cursor
al_menu:		; El estado 1: borra la zona de texto y pinta "CHARACTER MENU" (0xC1C9); es tambien la entrada 9
	ld a,001h		;bacd   ; el estado 1
	ld (0dc80h),a		;bacf
	call borra_texto		;bad2   ; borra la zona de texto
	ld de,0c1c9h		;bad5   ; el guion de 0xC1C9
	call 0819fh		;bad8   ; el guion de texto (0x819F de KING.USR)
	ret			;badb
mueve_el_cursor:		; Mueve el cursor de la sala (fila en 0xDC82, de 3 a 21; columna en 0xDC83, de 1 a 30) con los cursores, y su sprite en 0xD8B0; con la barra, pone el caracter elegido en el mapa de 0xCA80
	ld hl,0dc82h		;badc   ; la fila del cursor...
	ld de,0d8b0h		;badf   ; el sprite del cursor
	ld a,(0d808h)		;bae2   ; ...arriba y abajo
	call con_arriba_y_abajo		;bae5   ; con arriba y abajo
	cp 002h		;bae8   ; no menos de 3
	jr nz,L_BAEE		;baea
	ld a,003h		;baec   ; 2 pasa a 3
L_BAEE:
	cp 016h		;baee   ; ni mas de 21
	jr nz,L_BAF4		;baf0
	ld a,015h		;baf2   ; 22 pasa a 21
L_BAF4:
	ld (hl),a			;baf4   ; la fila
	add a,a			;baf5   ; la Y del sprite: fila x 8 - 2
	add a,a			;baf6
	add a,a			;baf7
	dec a			;baf8
	dec a			;baf9
	ld (de),a			;bafa   ; la Y
	inc hl			;bafb
	inc de			;bafc
	ld a,c			;bafd   ; la columna, con izquierda y derecha
	call con_arriba_y_abajo		;bafe   ; con izquierda y derecha
	and 01fh		;bb01   ; de 0 a 31
	or a			;bb03   ; no menos de 1
	jr nz,L_BB08		;bb04
	ld a,001h		;bb06   ; 0 pasa a 1
L_BB08:
	cp 01fh		;bb08   ; ni mas de 30
	jr nz,L_BB0E		;bb0a
	ld a,01eh		;bb0c   ; 31 pasa a 30
L_BB0E:
	ld (hl),a			;bb0e   ; la columna
	add a,a			;bb0f   ; la X del sprite: columna x 8 - 1
	add a,a			;bb10
	add a,a			;bb11
	dec a			;bb12
	ld (de),a			;bb13   ; la X
	inc de			;bb14
	call patron_y_parpadeo		;bb15   ; el patron y el parpadeo
	ld a,c			;bb18   ; la barra (bit 4 de 0xD808, aqui en el bit 0)?
	bit 0,a		;bb19
	jr z,L_BB3C		;bb1b   ; sin barra: solo se redibuja
	ld de,0dc81h		;bb1d   ; la eleccion...
	ld a,(de)			;bb20
	ld hl,0c195h		;bb21   ; ...da el caracter de la tabla de 0xC195
	call 08156h		;bb24
	ld b,(hl)			;bb27   ; B = el caracter
	inc de			;bb28
	ld a,(de)			;bb29   ; la fila x 32...
	ld l,a			;bb2a   ; HL = la fila...
	ld h,000h		;bb2b
	add hl,hl			;bb2d   ; ...x 32
	add hl,hl			;bb2e
	add hl,hl			;bb2f
	add hl,hl			;bb30
	add hl,hl			;bb31
	inc de			;bb32
	ld a,(de)			;bb33   ; ...mas la columna...
	call 08156h		;bb34
	ld de,0ca80h		;bb37   ; ...en el mapa de 0xCA80
	add hl,de			;bb3a
	ld (hl),b			;bb3b   ; el caracter, puesto
L_BB3C:
	jp redibuja_la_vista		;bb3c   ; y se redibuja la vista
estado_3_borra:		; Estado 3, tras ARE YOU SURE TO CLEAR DATA: con la barra, el mapa vacio (el RLE de 0xC338) y al menu; con F1, al menu sin borrar
	djnz estado_4_escalera		;bb3f
	ld a,(0d808h)		;bb41   ; la barra?
	bit 4,a		;bb44
	jr z,f1_al_menu		;bb46   ; sin barra
	ld de,0c338h		;bb48   ; el mapa vacio, RLE de 0xC338
	call copia_rle		;bb4b
	jp al_menu		;bb4e   ; y al menu
f1_al_menu:		; Con F1 (0xDC90 bit 5), al menu
	ld a,(hl)			;bb51
	bit 5,a		;bb52   ; F1?
	jp nz,al_menu		;bb54
	ret			;bb57
estado_4_escalera:		; Estado 4 (STEPS): una escalera desde el cursor de 0xDCA0; comprueba que las celdas de alrededor la dejan y la dibuja en sprites (0xD8E0)
	dec b			;bb58   ; estado 4?
	jp nz,estado_5_escalera		;bb59   ; los demas estados
	ld a,0c3h		;bb5c   ; los sprites de 0xD8B0, 0xD8B4 y 0xD8B8 fuera
	ld (0d8b0h),a		;bb5e
	ld (0d8b4h),a		;bb61
	ld (0d8b8h),a		;bb64
	ld a,(hl)			;bb67
	bit 5,a		;bb68
	jp nz,al_menu		;bb6a   ; F1: al menu
	call cursor_de_escalera		;bb6d   ; el cursor de escalera: A = su celda
	cp 017h		;bb70   ; 0x17 o 0x18: no se puede
	jp z,borra_la_escalera		;bb72   ; 0x17 o 0x18 debajo: fuera la escalera
	cp 018h		;bb75
	jp z,borra_la_escalera		;bb77
	and 0f0h		;bb7a   ; ni en una celda que no sea 0x1n
	cp 010h		;bb7c
	jp nz,borra_la_escalera		;bb7e   ; sin suelo (0x1n): fuera
	inc hl			;bb81   ; la de la derecha...
	ld a,(hl)			;bb82
	cp 017h		;bb83   ; ...no puede ser 0x17
	jp z,borra_la_escalera		;bb85   ; 0x17 a la derecha: fuera
	ld bc,00020h		;bb88   ; la de arriba (-32)...
	sbc hl,bc		;bb8b   ; HL - 32: la fila de arriba
	ld a,(hl)			;bb8d
	and 0f0h		;bb8e
	cp 010h		;bb90   ; ...no puede ser 0x1n
	jp z,borra_la_escalera		;bb92
	ld bc,00040h		;bb95   ; ni la de abajo (+32)
	add hl,bc			;bb98   ; HL + 32: la de abajo
	ld a,(hl)			;bb99
	and 0f0h		;bb9a
	cp 010h		;bb9c
	jp z,borra_la_escalera		;bb9e
	ld hl,0d8dch		;bba1   ; copia el sprite del cursor (0xD8DC) a 0xD8E0
	ld de,0d8e0h		;bba4
	ld bc,00004h		;bba7
	ldir		;bbaa   ; los cuatro bytes del cursor
	dec de			;bbac
	dec de			;bbad
	ld a,0b4h		;bbae   ; con el patron 0xB4
	ld (de),a			;bbb0   ; el patron del primer peldano
	ld hl,0d8e0h		;bbb1   ; hasta veinte sprites de escalera
	ld b,014h		;bbb4   ; B = 20
L_BBB6:
	ld a,(hl)			;bbb6   ; la celda del sprite: Y + 9...
	add a,009h		;bbb7
	ld e,a			;bbb9
	inc hl			;bbba
	ld a,(hl)			;bbbb   ; ...X + 16
	add a,010h		;bbbc
	ld d,a			;bbbe
	cp 0f8h		;bbbf   ; fuera por abajo: no
	jp nc,borra_la_escalera		;bbc1   ; 0xF8 o mas: fuera de la sala
	ex de,hl			;bbc4
	call pixeles_a_celda		;bbc5   ; su celda en el mapa
	ld a,(hl)			;bbc8   ; A = la celda
	ex de,hl			;bbc9
	cp 022h		;bbca   ; 0x22 o 0x23: no
	jp z,borra_la_escalera		;bbcc   ; 0x22 o 0x23: otra escalera
	cp 023h		;bbcf
	jp z,borra_la_escalera		;bbd1
	and 0f0h		;bbd4   ; al llegar a una 0x1n, se acaba
	cp 010h		;bbd6
	jr z,escalera_completa		;bbd8   ; 0x1n: hasta aqui llega
	ld d,h			;bbda   ; el sprite siguiente: Y + 8, X + 8 y el mismo patron y color
	ld e,l			;bbdb
	dec hl			;bbdc   ; HL = el peldano, DE = el siguiente
	inc de			;bbdd
	inc de			;bbde
	inc de			;bbdf
	ld a,(hl)			;bbe0
	add a,008h		;bbe1   ; Y + 8
	ld (de),a			;bbe3
	inc de			;bbe4
	inc hl			;bbe5
	ld a,(hl)			;bbe6
	add a,008h		;bbe7   ; X + 8
	ld (de),a			;bbe9
	inc de			;bbea
	inc hl			;bbeb
	ld a,(hl)			;bbec
	ld (de),a			;bbed   ; el patron
	inc de			;bbee
	inc hl			;bbef
	ld a,(hl)			;bbf0
	ld (de),a			;bbf1   ; y el color
	inc hl			;bbf2
	djnz L_BBB6		;bbf3   ; el siguiente
	jr pon_la_escalera		;bbf5   ; y ya
escalera_completa:		; Quita los sprites de mas (0xC0CD)
	call corta_la_escalera		;bbf7   ; los que sobran fuera
pon_la_escalera:		; Con la barra, la escalera se escribe en el mapa: las celdas de los sprites de 0xD8E0 pasan a 0x13/0x15 y 0x21/0x13/0x16
	ld a,(0d808h)		;bbfa   ; la barra?
	bit 4,a		;bbfd
	ret z			;bbff   ; sin barra: nada
	ld hl,0d8e0h		;bc00   ; el primer sprite: 0xC3, ninguno
	ld a,(hl)			;bc03
	cp 0c3h		;bc04
	ret z			;bc06   ; ninguno: nada
	inc a			;bc07   ; su celda (Y+1, X)
	inc hl			;bc08
	ld d,(hl)			;bc09
	ld e,a			;bc0a
	ex de,hl			;bc0b
	call pixeles_a_celda		;bc0c   ; la celda del primer peldano
	ld a,(hl)			;bc0f
	and 00fh		;bc10
	cp 003h		;bc12   ; 3: 0x15; si no, 0x13
	ld (hl),013h		;bc14   ; 0x13 o 0x15
	jr nz,L_BC1A		;bc16
	ld (hl),015h		;bc18
L_BC1A:
	inc hl			;bc1a   ; la de la derecha
	ld a,(hl)			;bc1b
	cp 021h		;bc1c   ; 0x21: a cero
	ld (hl),000h		;bc1e   ; 0x21 pasa a 0
	jr z,L_BC33		;bc20
	and 00fh		;bc22   ; 0: 0x21
	or a			;bc24
	jr nz,L_BC2B		;bc25
	ld (hl),021h		;bc27   ; 0 pasa a 0x21
	jr L_BC33		;bc29
L_BC2B:
	cp 003h		;bc2b   ; 3: 0x16; si no, 0x13
	ld (hl),013h		;bc2d   ; 0x13 o 0x16
	jr nz,L_BC33		;bc2f
	ld (hl),016h		;bc31
L_BC33:
	ex de,hl			;bc33   ; el sprite siguiente
	inc hl			;bc34   ; el peldano siguiente, 4 bytes mas alla
	inc hl			;bc35
	inc hl			;bc36
pon_la_escalera_2:		; Los demas sprites de la escalera: sus dos celdas a 0x20 y 0x21 (o a cero si ya lo eran)
	ld a,(hl)			;bc37
	cp 0c3h		;bc38   ; 0xC3: se acaba
	ret z			;bc3a   ; el ultimo: se acaba
	inc a			;bc3b   ; la Y + 1...
	inc hl			;bc3c
	ld d,(hl)			;bc3d   ; ...y la X
	ld e,a			;bc3e
	ex de,hl			;bc3f
	call pixeles_a_celda		;bc40   ; su celda
	ld a,(hl)			;bc43
	and 0f0h		;bc44
	cp 020h		;bc46   ; 0x2n: a cero; si no, 0x20
	ld (hl),020h		;bc48   ; 0x2n pasa a 0; si no, 0x20
	jr nz,L_BC4E		;bc4a
	ld (hl),000h		;bc4c
L_BC4E:
	inc hl			;bc4e
	ld a,(hl)			;bc4f
	and 0f0h		;bc50
	cp 020h		;bc52   ; la de la derecha: 0x2n a cero; si no, 0x21
	ld (hl),021h		;bc54   ; 0x2n pasa a 0; si no, 0x21
	jr nz,L_BC5A		;bc56
	ld (hl),000h		;bc58
L_BC5A:
	ex de,hl			;bc5a
	inc hl			;bc5b   ; el siguiente, 4 bytes mas alla
	inc hl			;bc5c
	inc hl			;bc5d
	push hl			;bc5e
	call redibuja_la_vista		;bc5f   ; y se redibuja la vista
	pop hl			;bc62
	jr pon_la_escalera_2		;bc63
borra_la_escalera:		; 0xD8E0-0xD92F a 0xC3: ningun sprite de escalera
	ld hl,0d8e0h		;bc65
	ld de,0d8e1h		;bc68
	ld bc,0004fh		;bc6b   ; 0x50 bytes
	ld (hl),0c3h		;bc6e   ; (0x4F bytes)
	ldir		;bc70
	ret			;bc72
estado_5_escalera:		; Estado 5 (la otra STEPS): como el 4, con la escalera hacia la izquierda (X - 8 en cada peldano) y el patron 0xB8
	dec b			;bc73   ; estado 5?
	jp nz,estado_6_puerta		;bc74   ; los demas estados
	ld a,0c3h		;bc77   ; los sprites de 0xD8B0, 0xD8B4 y 0xD8B8 fuera
	ld (0d8b0h),a		;bc79
	ld (0d8b4h),a		;bc7c
	ld (0d8b8h),a		;bc7f
	ld a,(hl)			;bc82
	bit 5,a		;bc83
	jp nz,al_menu		;bc85   ; F1: al menu
	call cursor_de_escalera		;bc88   ; el cursor de escalera: A = su celda
	cp 015h		;bc8b   ; 0x15 o 0x16: no se puede
	jr z,borra_la_escalera		;bc8d   ; 0x15 o 0x16 debajo: fuera
	cp 016h		;bc8f
	jr z,borra_la_escalera		;bc91
	and 0f0h		;bc93   ; ni en una celda que no sea 0x1n
	cp 010h		;bc95
	jr nz,borra_la_escalera		;bc97   ; sin suelo: fuera
	dec hl			;bc99   ; la de la izquierda...
	ld a,(hl)			;bc9a
	cp 016h		;bc9b   ; ...no puede ser 0x16
	jr z,borra_la_escalera		;bc9d   ; 0x16 a la izquierda: fuera
	ld bc,0001eh		;bc9f   ; la de arriba (-32 desde la de la izquierda)...
	sbc hl,bc		;bca2   ; la fila de arriba
	ld a,(hl)			;bca4
	and 0f0h		;bca5
	cp 010h		;bca7
	jr z,borra_la_escalera		;bca9
	ld bc,00040h		;bcab   ; ...ni la de abajo
	add hl,bc			;bcae   ; la de abajo
	ld a,(hl)			;bcaf
	and 0f0h		;bcb0
	cp 010h		;bcb2
	jr z,borra_la_escalera		;bcb4
	ld hl,0d8dch		;bcb6   ; copia el sprite del cursor a 0xD8E0
	ld de,0d8e0h		;bcb9
	ld bc,00004h		;bcbc
	ldir		;bcbf   ; los cuatro bytes del cursor
	dec de			;bcc1
	dec de			;bcc2
	ld a,0b8h		;bcc3   ; con el patron 0xB8...
	ld (de),a			;bcc5   ; el patron del primer peldano
	dec de			;bcc6
	ld a,(de)			;bcc7   ; ...y la X 8 a la izquierda
	sub 008h		;bcc8
	ld (de),a			;bcca
	ld hl,0d8e0h		;bccb
	ld b,014h		;bcce   ; hasta veinte peldanos
L_BCD0:
	ld a,(hl)			;bcd0   ; la celda del sprite: Y + 9...
	add a,009h		;bcd1
	ld e,a			;bcd3
	inc hl			;bcd4
	ld a,(hl)			;bcd5   ; ...X - 8
	sub 008h		;bcd6
	ld d,a			;bcd8   ; D = X - 8
	or a			;bcd9   ; en el borde izquierdo: no
	jr z,borra_la_escalera		;bcda   ; X a cero: el borde
	ex de,hl			;bcdc
	call pixeles_a_celda		;bcdd   ; su celda en el mapa
	ld a,(hl)			;bce0   ; A = la celda
	ex de,hl			;bce1
	cp 020h		;bce2   ; 0x20 o 0x21: no
	jp z,borra_la_escalera		;bce4   ; 0x20 o 0x21: otra escalera
	cp 021h		;bce7
	jp z,borra_la_escalera		;bce9
	and 0f0h		;bcec   ; al llegar a una 0x1n, se acaba
	cp 010h		;bcee
	jr z,escalera_izq_completa		;bcf0   ; 0x1n: hasta aqui llega
	ld d,h			;bcf2   ; el peldano siguiente: Y + 8, X - 8, el mismo patron y color
	ld e,l			;bcf3
	dec hl			;bcf4
	inc de			;bcf5
	inc de			;bcf6
	inc de			;bcf7
	ld a,(hl)			;bcf8
	add a,008h		;bcf9   ; Y + 8
	ld (de),a			;bcfb
	inc de			;bcfc
	inc hl			;bcfd
	ld a,(hl)			;bcfe
	sub 008h		;bcff   ; X - 8
	ld (de),a			;bd01
	inc de			;bd02
	inc hl			;bd03
	ld a,(hl)			;bd04
	ld (de),a			;bd05   ; el patron
	inc de			;bd06
	inc hl			;bd07
	ld a,(hl)			;bd08
	ld (de),a			;bd09   ; y el color
	inc hl			;bd0a
	djnz L_BCD0		;bd0b   ; el siguiente
	jr pon_la_escalera_izq		;bd0d   ; y ya
escalera_izq_completa:		; Quita los sprites de mas (0xC0CD)
	call corta_la_escalera		;bd0f   ; los que sobran fuera
pon_la_escalera_izq:		; Con la barra, la escalera hacia la izquierda se escribe en el mapa: 0x22/0x13/0x17 y 0x13/0x18 arriba, 0x22 y 0x23 en los peldanos
	ld a,(0d808h)		;bd12   ; la barra?
	bit 4,a		;bd15
	ret z			;bd17   ; sin barra: nada
	ld hl,0d8e0h		;bd18   ; el primer sprite: 0xC3, ninguno
	ld a,(hl)			;bd1b
	cp 0c3h		;bd1c
	ret z			;bd1e   ; ninguno: nada
	inc a			;bd1f   ; su celda (Y+1, X)
	inc hl			;bd20
	ld d,(hl)			;bd21
	ld e,a			;bd22
	ex de,hl			;bd23
	call pixeles_a_celda		;bd24   ; la celda del primer peldano
	ld a,(hl)			;bd27
	cp 022h		;bd28   ; 0x22: a cero; 0: 0x22
	ld (hl),000h		;bd2a   ; 0x22 pasa a 0
	jr z,L_BD3F		;bd2c
	and 00fh		;bd2e
	or a			;bd30
	jr nz,L_BD37		;bd31
	ld (hl),022h		;bd33   ; 0 pasa a 0x22
	jr L_BD3F		;bd35
L_BD37:
	cp 003h		;bd37   ; 3: 0x17; si no, 0x13
	ld (hl),013h		;bd39
	jr nz,L_BD3F		;bd3b
	ld (hl),017h		;bd3d
L_BD3F:
	inc hl			;bd3f   ; la de la derecha: 3 da 0x18; si no, 0x13
	ld a,(hl)			;bd40
	and 00fh		;bd41
	cp 003h		;bd43
	ld (hl),013h		;bd45
	jr nz,L_BD4B		;bd47
	ld (hl),018h		;bd49
L_BD4B:
	ex de,hl			;bd4b   ; el sprite siguiente
	inc hl			;bd4c   ; el peldano siguiente
	inc hl			;bd4d
	inc hl			;bd4e
peldanos_izq:		; Los demas peldanos: sus dos celdas a 0x22 y 0x23 (o a cero si ya eran 0x2n). La entrada 0 de la tabla (0xB92D, jp 0xBD5B) cae en medio de este bucle: es la direccion de copia_filas en GAME.USR, y ningun call/jp de KING.USR va a 0xB92D
	ld a,(hl)			;bd4f
	cp 0c3h		;bd50   ; 0xC3: se acaba
	ret z			;bd52   ; el ultimo: se acaba
	inc a			;bd53
	inc hl			;bd54
	ld d,(hl)			;bd55
	ld e,a			;bd56
	ex de,hl			;bd57
	call pixeles_a_celda		;bd58   ; su celda
L_BD5B:
	ld a,(hl)			;bd5b   ; A = la celda
	and 0f0h		;bd5c
	cp 020h		;bd5e   ; 0x2n: a cero; si no, 0x22
	ld (hl),022h		;bd60
	jr nz,L_BD66		;bd62
	ld (hl),000h		;bd64
L_BD66:
	inc hl			;bd66
	ld a,(hl)			;bd67   ; la de la derecha: 0x2n a cero; si no, 0x23
	and 0f0h		;bd68
	cp 020h		;bd6a
	ld (hl),023h		;bd6c
	jr nz,L_BD72		;bd6e
	ld (hl),000h		;bd70
L_BD72:
	ex de,hl			;bd72
	inc hl			;bd73
	inc hl			;bd74
	inc hl			;bd75
	push hl			;bd76
	call redibuja_la_vista		;bd77   ; y se redibuja la vista
	pop hl			;bd7a
	jr peldanos_izq		;bd7b   ; el siguiente
estado_6_puerta:		; Estado 6 (CLEAR DOOR): la puerta de salida, cinco sprites (0xD8BC-0xD8CF, patrones 0xA4, 0xA8 y 0xAC, color 8) que se mueven de 8 en 8 pixeles; su sitio en 0xDC84 (Y) y 0xDC85 (X)
	dec b			;bd7d   ; estado 6?
	jp nz,estado_7_enemigos		;bd7e   ; los demas estados
	ld a,0c3h		;bd81   ; los sprites de 0xD8B0, 0xD8B4 y 0xD8B8 fuera
	ld (0d8b0h),a		;bd83
	ld (0d8b4h),a		;bd86
	ld (0d8b8h),a		;bd89
	ld a,0d0h		;bd8c   ; y 0xD0 en 0xD8DC
	ld (0d8dch),a		;bd8e
	ld a,(hl)			;bd91
	bit 5,a		;bd92
	jp nz,al_menu		;bd94   ; F1: al menu
	ld a,(0d808h)		;bd97   ; los cursores (flanco)
	ld c,a			;bd9a
	ld hl,0dc84h		;bd9b
	call de_ocho_en_ocho		;bd9e   ; la Y, de 8 en 8 (arriba y abajo)
	cp 010h		;bda1   ; no menos de 0x18
	jr nz,L_BDA7		;bda3
	ld a,018h		;bda5   ; 0x10 pasa a 0x18
L_BDA7:
	cp 0a8h		;bda7   ; ni mas de 0xA0
	jr nz,L_BDAD		;bda9
	ld a,0a0h		;bdab   ; 0xA8 pasa a 0xA0
L_BDAD:
	ld (hl),a			;bdad   ; la Y de la puerta
	sub 008h		;bdae   ; la Y de los sprites: los tres de arriba...
	dec a			;bdb0
	ld (0d8bch),a		;bdb1
	ld (0d8c0h),a		;bdb4
	ld (0d8c4h),a		;bdb7
	add a,010h		;bdba   ; ...y los dos de abajo, 16 mas
	ld (0d8c8h),a		;bdbc
	ld (0d8cch),a		;bdbf
	inc hl			;bdc2
	call de_ocho_en_ocho		;bdc3   ; la X, de 8 en 8 (izquierda y derecha)
	cp 010h		;bdc6   ; no menos de 0x18
	jr nz,L_BDCC		;bdc8
	ld a,018h		;bdca   ; 0x10 pasa a 0x18
L_BDCC:
	cp 0e8h		;bdcc   ; ni mas de 0xE0
	jr nz,L_BDD2		;bdce
	ld a,0e0h		;bdd0   ; 0xE8 pasa a 0xE0
L_BDD2:
	ld (hl),a			;bdd2   ; la X de la puerta
	sub 010h		;bdd3   ; la X de los sprites: -16, -8 y +8
	ld (0d8bdh),a		;bdd5
	add a,008h		;bdd8
	ld (0d8c1h),a		;bdda
	ld (0d8c9h),a		;bddd
	add a,010h		;bde0
	ld (0d8c5h),a		;bde2
	ld (0d8cdh),a		;bde5
	ld a,0a4h		;bde8   ; los patrones: 0xA4...
	ld (0d8beh),a		;bdea
	ld a,008h		;bded   ; el color 8 en los cinco
	ld (0d8bfh),a		;bdef
	ld (0d8c3h),a		;bdf2
	ld (0d8c7h),a		;bdf5
	ld (0d8cbh),a		;bdf8
	ld (0d8cfh),a		;bdfb
	ld a,0a8h		;bdfe   ; ...0xA8...
	ld (0d8c2h),a		;be00
	ld (0d8c6h),a		;be03
	ld a,0ach		;be06   ; ...y 0xAC
	ld (0d8cah),a		;be08
	ld (0d8ceh),a		;be0b
	ret			;be0e
estado_7_enemigos:		; Estado 7 (ENEMY): tres enemigos; la barra cambia cual se mueve (0xDC86, de 0 a 2) y los cursores mueven el suyo (0xDC87 + 2 x el numero), en el sprite de 0xD8D0 + 4 x el numero (patron 0xB0, color 4)
	dec b			;be0f   ; estado 7?
	jr nz,estado_8_borra_enemigo		;be10   ; los demas estados
	ld a,0c3h		;be12
	ld (0d8b0h),a		;be14
	ld (0d8b4h),a		;be17
	ld (0d8b8h),a		;be1a
	ld a,0d0h		;be1d
	ld (0d8dch),a		;be1f
	ld a,(hl)			;be22   ; F1: al menu
	bit 5,a		;be23
	jp nz,al_menu		;be25
	ld a,(0d808h)		;be28   ; los cursores y la barra (flanco)
	ld hl,0dc86h		;be2b
	ld de,0d8d0h		;be2e
	ld c,a			;be31
	bit 4,a		;be32   ; la barra: el enemigo siguiente
	jr z,L_BE37		;be34   ; sin barra: el mismo enemigo
	inc (hl)			;be36
L_BE37:
	ld a,(hl)			;be37
	cp 003h		;be38   ; de 0 a 2
	jr nz,L_BE3E		;be3a
	xor a			;be3c   ; 3 vuelve a 0
	ld (hl),a			;be3d
L_BE3E:
	add a,a			;be3e   ; su posicion, en 0xDC87 + 2 x el numero...
	push af			;be3f
	inc hl			;be40
	call 08156h		;be41
	pop af			;be44
	add a,a			;be45   ; ...y su sprite, en 0xD8D0 + 4 x el numero
	call 0815bh		;be46
	call de_ocho_en_ocho		;be49   ; la Y, de 8 en 8
	cp 008h		;be4c   ; no menos de 0x10
	jr nz,L_BE52		;be4e
	ld a,010h		;be50   ; 0x08 pasa a 0x10
L_BE52:
	cp 0a8h		;be52   ; ni mas de 0xA0
	jr nz,L_BE58		;be54
	ld a,0a0h		;be56   ; 0xA8 pasa a 0xA0
L_BE58:
	ld (hl),a			;be58   ; la Y del enemigo
	inc hl			;be59
	call de_ocho_en_ocho		;be5a   ; la X
	or a			;be5d   ; no menos de 8
	jr nz,L_BE62		;be5e
	ld a,008h		;be60   ; 0 pasa a 8
L_BE62:
	cp 0f0h		;be62   ; ni mas de 0xE8
	jr nz,L_BE68		;be64
	ld a,0e8h		;be66   ; 0xF0 pasa a 0xE8
L_BE68:
	ld (hl),a			;be68   ; la X del enemigo
	dec hl			;be69   ; al sprite: Y - 1...
	ld a,(hl)			;be6a
	dec a			;be6b
	ld (de),a			;be6c
	inc hl			;be6d
	inc de			;be6e
	ld a,(hl)			;be6f   ; ...y X
	ld (de),a			;be70
	ex de,hl			;be71
	inc hl			;be72
	ld (hl),0b0h		;be73   ; el patron 0xB0 y el color 4
	inc hl			;be75
	ld (hl),004h		;be76
	ret			;be78
estado_8_borra_enemigo:		; Estado 8 (ENEMY DELETE): un cursor (0xDC92/0xDC93, sprite 0xD8DC, patron 0xA0 color 8); con la barra sobre un enemigo, su sprite pasa a color 0: borrado
	dec b			;be79   ; estado 8?
	jr nz,estado_9_monta_la_fase		;be7a   ; los demas estados
	ld a,0c3h		;be7c
	ld (0d8b0h),a		;be7e
	ld (0d8b4h),a		;be81
	ld (0d8b8h),a		;be84
	ld a,0d0h		;be87   ; 0xD0 en 0xD8E0: fin de la lista de sprites
	ld (0d8e0h),a		;be89
	ld a,(hl)			;be8c
	bit 5,a		;be8d
	jp nz,al_menu		;be8f   ; F1: al menu
	ld a,(0d808h)		;be92
	ld c,a			;be95
	ld hl,0dc92h		;be96   ; la Y del cursor, de 8 en 8...
	ld de,0d8dch		;be99
	call de_ocho_en_ocho		;be9c
	cp 00bh		;be9f   ; ...entre 0x13 y 0xA3
	jr nz,L_BEA5		;bea1
	ld a,013h		;bea3   ; 0x0B pasa a 0x13
L_BEA5:
	cp 0abh		;bea5
	jr nz,L_BEAB		;bea7
	ld a,0a3h		;bea9   ; 0xAB pasa a 0xA3
L_BEAB:
	ld (hl),a			;beab   ; la Y, en el cursor y en su sprite
	ld (de),a			;beac
	inc hl			;bead
	inc de			;beae
	call de_ocho_en_ocho		;beaf   ; la X, entre 0x0C y 0xEC
	cp 004h		;beb2
	jr nz,L_BEB8		;beb4
	ld a,00ch		;beb6   ; 0x04 pasa a 0x0C
L_BEB8:
	cp 0f4h		;beb8
	jr nz,L_BEBE		;beba
	ld a,0ech		;bebc   ; 0xF4 pasa a 0xEC
L_BEBE:
	ld (hl),a			;bebe   ; la X, en el cursor y en su sprite
	ld (de),a			;bebf
	ex de,hl			;bec0
	inc hl			;bec1
	ld (hl),0a0h		;bec2   ; el patron 0xA0 y el color 8
	inc hl			;bec4
	ld (hl),008h		;bec5
	rr c		;bec7   ; la barra?
	ret nc			;bec9   ; sin barra: nada
	ld de,0d8dch		;beca   ; los tres enemigos (0xD8D0, 0xD8D4, 0xD8D8)
	ld hl,0d8d0h		;becd
	ld b,003h		;bed0
L_BED2:
	ld a,(de)			;bed2   ; el cursor - 4 en Y...
	sub 004h		;bed3
	cp (hl)			;bed5
	inc hl			;bed6
	inc de			;bed7
	jr nz,L_BEE5		;bed8
	ld a,(de)			;beda   ; ...y en X: si coinciden, es ese enemigo
	sub 004h		;bedb
	cp (hl)			;bedd
	jr nz,L_BEE5		;bede
	inc hl			;bee0
	inc hl			;bee1
	ld (hl),000h		;bee2   ; si: su color a 0
	ret			;bee4   ; y ya
L_BEE5:
	dec de			;bee5   ; el siguiente
	inc hl			;bee6   ; el enemigo siguiente, 4 bytes mas alla
	inc hl			;bee7
	inc hl			;bee8
	djnz L_BED2		;bee9
	ret			;beeb
estado_9_monta_la_fase:		; Estado 9 (tras F4): monta en 0xCD80 la fase en el formato de los ficheros de fase (lo que lee lee_los_elementos de KING.USR): las cuatro entradas con la puerta, los enemigos, y del mapa de 0xCA80 los cristales (0x4n, hasta 10), las espadas (0x3n, hasta 6) y los picos (0x8n, hasta 15); y pasa al estado 10
	dec b			;beec
	jp nz,estado_10_prueba		;beed   ; los demas estados
L_BEF0:
	ld de,0cd80h		;bef0   ; tres ceros en 0xCD80
	xor a			;bef3
	ld (de),a			;bef4
	inc de			;bef5
	ld (de),a			;bef6
	inc de			;bef7
	ld (de),a			;bef8
	inc de			;bef9
	ex de,hl			;befa
	push hl			;befb
	ld de,(0dc84h)		;befc   ; la puerta (0xDC84) y 0xDCB4...
	ld bc,(0dcb4h)		;bf00
	ld (hl),e			;bf04   ; ...en la primera entrada: Y, X, 0 y los dos de 0xDCB4
	inc hl			;bf05
	ld (hl),d			;bf06
	inc hl			;bf07
	ld (hl),000h		;bf08   ; un cero
	inc hl			;bf0a
	ld (hl),c			;bf0b   ; y 0xDCB4 (Y, X de la salida)
	inc hl			;bf0c
	ld (hl),b			;bf0d
	inc hl			;bf0e
	ex de,hl			;bf0f
	pop hl			;bf10
	ld bc,0000fh		;bf11   ; copiada tres veces mas: las cuatro entradas
	ldir		;bf14   ; las tres entradas mas
	push de			;bf16   ; IX = la cuenta de enemigos
	pop ix		;bf17
	inc de			;bf19
	ld hl,0d8d3h		;bf1a   ; los tres sprites de enemigo: su color...
	ld b,003h		;bf1d
	xor a			;bf1f   ; la cuenta, a cero en A'
	ex af,af'			;bf20
L_BF21:
	ld a,(hl)			;bf21   ; el color del sprite
	inc hl			;bf22
	inc hl			;bf23
	inc hl			;bf24
	inc hl			;bf25
	push hl			;bf26
	or a			;bf27   ; color 0: no esta
	jr z,L_BF43		;bf28
	ld hl,0dc87h		;bf2a   ; su posicion (0xDC87 + 2 x el numero)...
	ld a,004h		;bf2d   ; el numero del enemigo (0 a 2)...
	sub b			;bf2f
	add a,a			;bf30
	call 08156h		;bf31   ; ...su posicion
	ld a,(hl)			;bf34   ; ...dos bytes y dos ceros
	ld (de),a			;bf35   ; Y...
	inc hl			;bf36
	inc de			;bf37
	ld a,(hl)			;bf38
	ld (de),a			;bf39   ; ...X
	xor a			;bf3a
	inc de			;bf3b
	ld (de),a			;bf3c   ; y dos ceros
	inc de			;bf3d
	ld (de),a			;bf3e
	inc de			;bf3f
	ex af,af'			;bf40   ; uno mas
	inc a			;bf41   ; la cuenta + 1
	ex af,af'			;bf42
L_BF43:
	pop hl			;bf43
	djnz L_BF21		;bf44   ; los tres
	ex af,af'			;bf46   ; la cuenta
	ld (ix+000h),a		;bf47   ; la cuenta delante de la lista
	push de			;bf4a
	pop ix		;bf4b
	inc de			;bf4d   ; IX = la cuenta de cristales
	ld hl,0ca80h		;bf4e   ; todo el mapa (0x300 celdas)
	ld bc,00300h		;bf51
	xor a			;bf54
	ex af,af'			;bf55
busca_cristales:		; Las celdas 0x4n del mapa: (n << 4) | 1, su posicion en pixeles (0xC124) y un cero; hasta diez
	push bc			;bf56
	ld a,(hl)			;bf57   ; A = la celda
	inc hl			;bf58
	push hl			;bf59
	ld b,a			;bf5a
	and 0f0h		;bf5b   ; 0x4n?
	cp 040h		;bf5d
	jr nz,siguiente_celda_4		;bf5f
	ld a,b			;bf61   ; (n << 4) | 1
	and 00fh		;bf62
	rlca			;bf64   ; n << 4...
	rlca			;bf65
	rlca			;bf66
	rlca			;bf67
	set 0,a		;bf68   ; ...| 1
	ld (de),a			;bf6a
	call celda_a_pixeles		;bf6b   ; la posicion de la celda en pixeles
	ld a,l			;bf6e   ; Y...
	inc de			;bf6f
	ld (de),a			;bf70
	ld a,h			;bf71   ; ...X...
	inc de			;bf72
	ld (de),a			;bf73
	xor a			;bf74   ; ...y un cero
	inc de			;bf75
	ld (de),a			;bf76
	inc de			;bf77
	ex af,af'			;bf78
	inc a			;bf79   ; la cuenta: con diez, se acaba
	cp 00ah		;bf7a
	call z,lista_llena		;bf7c
	ex af,af'			;bf7f
siguiente_celda_4:		; La celda siguiente
	pop hl			;bf80
	pop bc			;bf81
	dec bc			;bf82
	ld a,b			;bf83
	or c			;bf84
	jr nz,busca_cristales		;bf85   ; las 0x300
	ex af,af'			;bf87   ; la cuenta de cristales
	ld (ix+000h),a		;bf88
	push de			;bf8b   ; IX = la cuenta de espadas
	pop ix		;bf8c
	inc de			;bf8e
	ld hl,0ca80h		;bf8f
	ld bc,00300h		;bf92
	xor a			;bf95
	ex af,af'			;bf96
busca_espadas:		; Las celdas 0x3n: su posicion y un cero; hasta seis
	push bc			;bf97
	ld a,(hl)			;bf98   ; A = la celda
	inc hl			;bf99
	push hl			;bf9a
	ld b,a			;bf9b
	and 0f0h		;bf9c   ; 0x3n?
	cp 030h		;bf9e
	jr nz,siguiente_celda_3		;bfa0
	call celda_a_pixeles		;bfa2   ; la posicion
	ld a,l			;bfa5   ; Y...
	ld (de),a			;bfa6
	ld a,h			;bfa7   ; ...X...
	inc de			;bfa8
	ld (de),a			;bfa9
	xor a			;bfaa   ; ...y un cero
	inc de			;bfab
	ld (de),a			;bfac
	inc de			;bfad
	ex af,af'			;bfae   ; la cuenta: con seis, se acaba
	inc a			;bfaf
	cp 006h		;bfb0
	call z,lista_llena		;bfb2
	ex af,af'			;bfb5
siguiente_celda_3:		; La celda siguiente
	pop hl			;bfb6
	pop bc			;bfb7
	dec bc			;bfb8
	ld a,b			;bfb9
	or c			;bfba
	jr nz,busca_espadas		;bfbb   ; las 0x300
	ex af,af'			;bfbd   ; la cuenta de espadas
	ld (ix+000h),a		;bfbe
	push de			;bfc1   ; IX = la cuenta de picos
	pop ix		;bfc2
	inc de			;bfc4
	ld hl,0ca80h		;bfc5
	ld bc,00300h		;bfc8
	xor a			;bfcb
	ex af,af'			;bfcc
busca_picos:		; Las celdas 0x8n: su posicion y un cero; hasta quince
	push bc			;bfcd
	ld a,(hl)			;bfce   ; A = la celda
	inc hl			;bfcf
	push hl			;bfd0
	ld b,a			;bfd1
	and 0f0h		;bfd2   ; 0x8n?
	cp 080h		;bfd4
	jr nz,siguiente_celda_8		;bfd6
	call celda_a_pixeles		;bfd8   ; la posicion
	ld a,l			;bfdb   ; Y...
	ld (de),a			;bfdc
	ld a,h			;bfdd   ; ...X...
	inc de			;bfde
	ld (de),a			;bfdf
	xor a			;bfe0   ; ...y un cero
	inc de			;bfe1
	ld (de),a			;bfe2
	inc de			;bfe3
	ex af,af'			;bfe4   ; la cuenta: con quince, se acaba
	inc a			;bfe5
	cp 00fh		;bfe6
	call z,lista_llena		;bfe8
	ex af,af'			;bfeb
siguiente_celda_8:		; La celda siguiente
	pop hl			;bfec
	pop bc			;bfed
	dec bc			;bfee
	ld a,b			;bfef
	or c			;bff0
	jr nz,busca_picos		;bff1   ; las 0x300
	ex af,af'			;bff3   ; la cuenta de picos
	ld (ix+000h),a		;bff4
	xor a			;bff7   ; y el final: 0, 0, 0, 1, 0xFF
	ld (de),a			;bff8
	inc de			;bff9
	ld (de),a			;bffa
	inc de			;bffb
	ld (de),a			;bffc
	inc de			;bffd
	inc a			;bffe
	ld (de),a			;bfff
	inc de			;c000
	ld a,0ffh		;c001
	ld (de),a			;c003
	ld a,020h		;c004   ; 0xD804 = 0x20
	ld (0d804h),a		;c006
	jr estado_mas_uno		;c009   ; y el estado siguiente
lista_llena:		; Con la lista llena: deja el bucle (saca la vuelta y los dos de la pila) y salta 8 bytes mas alla en el codigo de quien llamo, al cierre de esa lista
	ex af,af'			;c00b
	pop hl			;c00c   ; fuera la vuelta de la llamada...
	pop bc			;c00d   ; ...y el contador y el puntero del bucle
	pop bc			;c00e
	ld bc,00008h		;c00f   ; + 8: tras el bucle, en quien llamo
	add hl,bc			;c012
	push hl			;c013   ; y alli sigue
	ret			;c014
estado_10_prueba:		; Estado 10: los sprites fuera y la tarea 3 de KING.USR (0xD800 = 3, jp 0x82D5): se juega la fase montada
	dec b			;c015
	jr nz,estado_11		;c016   ; los demas estados
	call 08549h		;c018   ; los sprites fuera
	ld a,003h		;c01b   ; la tarea 3...
	ld (0d800h),a		;c01d
	jp 082d5h		;c020   ; ...de KING.USR
estado_11:		; Estado 11: a 0xC3A9
	djnz estado_12		;c023   ; estado 11
	jp guarda_o_carga		;c025
estado_12:		; Estado 12: a 0xC3A9
	djnz estado_13_s_o_l		;c028   ; estado 12
	jp guarda_o_carga		;c02a
estado_13_s_o_l:		; Estado 13, tras SAVE OR LOAD: S (fila 5, bit 0) al estado 11, L (fila 4, bit 1) al 12
	djnz estado_14		;c02d   ; estado 13
	ld a,005h		;c02f   ; la fila 5: S es el bit 0
	call 00141h		;c031   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	bit 0,a		;c034   ; S
	jr z,a_guardar		;c036
	ld a,004h		;c038   ; la fila 4: L es el bit 1
	call 00141h		;c03a   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	bit 1,a		;c03d
	ret nz			;c03f   ; ni S ni L: sigue esperando
	ld a,00ch		;c040   ; L: estado 12
	ld (0dc80h),a		;c042
	jr borra_el_nombre		;c045   ; y la zona de texto
a_guardar:		; S: estado 11
	ld a,00bh		;c047   ; S: estado 11
	ld (0dc80h),a		;c049
borra_el_nombre:		; 0xC3A2 a 1 y borra la zona de texto
	ld hl,0c3a2h		;c04c
	ld (hl),001h		;c04f   ; el paso 1
	call borra_texto_y_flecha		;c051
	ret			;c054
estado_14:		; Estado 14: a 0xC73B (CHANGE THE PYRAMID)
	djnz estado_15		;c055   ; estado 14
	jp estado_14_piramide		;c057
estado_15:		; Los estados de mas: CHARACTER MENU, el mapa vacio (RLE de 0xC338) y un estado mas
	ld de,0c1c9h		;c05a   ; el guion de 0xC1C9
	call 0819fh		;c05d   ; el guion de texto (0x819F de KING.USR)
	ld de,0c338h		;c060   ; el mapa vacio
	call copia_rle		;c063   ; copia_rle
estado_mas_uno:		; 0xDC80 + 1
	ld hl,0dc80h		;c066
	inc (hl)			;c069
	ret			;c06a
con_arriba_y_abajo:		; B = (HL) - 1 con el bit 0 de A (arriba), + 1 con el 1 (abajo); A = B y C = A desplazado dos bits (izquierda y derecha quedan en los bits 0 y 1)
	ld b,(hl)			;c06b   ; B = el valor
	rra			;c06c   ; arriba: menos uno
	jr nc,L_C070		;c06d
	dec b			;c06f   ; arriba
L_C070:
	rra			;c070   ; abajo: mas uno
	jr nc,L_C074		;c071
	inc b			;c073   ; abajo
L_C074:
	ld c,a			;c074   ; C = los bits que quedan
	ld a,b			;c075
	ret			;c076
de_ocho_en_ocho:		; A = (HL) - 8 con el bit 0 de C, + 8 con el 1; C se queda desplazado dos bits
	xor a			;c077   ; sin nada, 0
	rr c		;c078   ; el bit 0: -8
	jr nc,L_C07E		;c07a
	ld a,0f8h		;c07c   ; arriba o izquierda: -8
L_C07E:
	rr c		;c07e   ; el bit 1: +8
	jr nc,L_C084		;c080
	ld a,008h		;c082   ; abajo o derecha: +8
L_C084:
	add a,(hl)			;c084   ; mas el valor
	ret			;c085
cursor_de_escalera:		; Mueve el cursor de escalera (0xDCA0 fila de 2 a 20, 0xDCA1 columna de 2 a 29) y su sprite (0xD8DC, patron 0xA0 color 15); A = la celda de su derecha en el mapa
	ld hl,0dca0h		;c086
	ld de,0d8dch		;c089
	ld a,(0d808h)		;c08c   ; los cursores (flanco)
	call con_arriba_y_abajo		;c08f   ; la fila
	cp 001h		;c092   ; no menos de 2
	jr nz,L_C098		;c094   ; 1 pasa a 2
	ld a,002h		;c096
L_C098:
	cp 015h		;c098   ; ni mas de 20
	jr nz,L_C09E		;c09a   ; 21 pasa a 20
	ld a,014h		;c09c
L_C09E:
	ld (hl),a			;c09e   ; la fila
	add a,a			;c09f   ; la Y del sprite: fila x 8 - 1
	add a,a			;c0a0
	add a,a			;c0a1
	dec a			;c0a2
	ld (de),a			;c0a3   ; la Y
	inc hl			;c0a4
	inc de			;c0a5
	ld a,c			;c0a6   ; la columna
	call con_arriba_y_abajo		;c0a7
	and 01fh		;c0aa   ; de 0 a 31
	cp 001h		;c0ac   ; no menos de 2
	jr nz,L_C0B2		;c0ae
	ld a,002h		;c0b0   ; 1 pasa a 2
L_C0B2:
	cp 01eh		;c0b2   ; ni mas de 29
	jr nz,L_C0B8		;c0b4
	ld a,01dh		;c0b6   ; 30 pasa a 29
L_C0B8:
	ld (hl),a			;c0b8   ; la columna
	add a,a			;c0b9   ; la X: columna x 8
	add a,a			;c0ba
	add a,a			;c0bb
	ld (de),a			;c0bc   ; la X
	ex de,hl			;c0bd
	inc hl			;c0be
	ld (hl),0a0h		;c0bf   ; el patron 0xA0...
	inc hl			;c0c1
	ld (hl),00fh		;c0c2   ; ...y el color 15
	ld hl,(0d8dch)		;c0c4   ; la celda del sprite, una a la derecha
	inc l			;c0c7
	call pixeles_a_celda		;c0c8   ; su celda
	ld a,(hl)			;c0cb   ; A = la celda
	ret			;c0cc
corta_la_escalera:		; Tras el ultimo peldano bueno, 0xC3 en todos los que quedan (B); si el primero ya es 0xC3, la lista se corre uno
	inc hl			;c0cd   ; el peldano siguiente
	inc hl			;c0ce
	inc hl			;c0cf
	ld (hl),0c3h		;c0d0   ; 0xC3: el primero de los que sobran
	ld d,h			;c0d2   ; DE = el byte siguiente
	ld e,l			;c0d3
	inc de			;c0d4
	ld a,b			;c0d5   ; 4 x B - 1 bytes mas
	dec a			;c0d6
	add a,a			;c0d7
	add a,a			;c0d8
	dec a			;c0d9
	ld c,a			;c0da
	ld b,000h		;c0db
	ldir		;c0dd   ; 0xC3 en todos
	ld hl,0d8e4h		;c0df   ; si solo hay uno...
	ld a,(hl)			;c0e2   ; el segundo peldano...
	cp 0c3h		;c0e3
	ret nz			;c0e5   ; ...ya es bueno: nada
	ld de,0d8e3h		;c0e6   ; ...se corre
	ld bc,00004h		;c0e9
	lddr		;c0ec   ; el primero, un sprite atras
	ret			;c0ee
borra_texto_y_flecha:		; La flecha fuera (0xD0 en 0xD8B0) y borra_texto
	ld a,0d0h		;c0ef
	ld (0d8b0h),a		;c0f1   ; la flecha fuera
borra_texto:		; 0x2E0 ceros en VRAM 0x3820: la tabla de nombres de la zona de la sala
	ld hl,07820h		;c0f4   ; desde VRAM 0x3820...
	ld bc,002e0h		;c0f7   ; ...0x2E0 nombres...
	xor a			;c0fa   ; ...a cero
	call 0869ch		;c0fb   ; rellena_vram de KING.USR
	ret			;c0fe
copia_rle:		; RLE a RAM, como los mapas de Konami: dos bytes de destino; luego n repite el byte siguiente n veces, 0x80 | n copia n bytes; 0x00 acaba y 0x80 empieza otro destino
	ex de,hl			;c0ff
	ld e,(hl)			;c100   ; el destino
	inc hl			;c101
	ld d,(hl)			;c102
	ex de,hl			;c103   ; HL = el destino
	inc de			;c104
L_C105:
	ld a,(de)			;c105   ; el byte de cuenta...
	and 07fh		;c106   ; ...sin el bit 7
	ld b,a			;c108
	ld a,(de)			;c109
	inc de			;c10a
	jr z,fin_o_destino		;c10b   ; cero: fin o destino nuevo
	cp b			;c10d   ; sin el bit 7: repetir
	jr z,repite_n		;c10e
copia_n:		; 0x80 | n: n bytes tal cual
	ld a,(de)			;c110   ; un byte...
	inc de			;c111
	ld (hl),a			;c112   ; ...tal cual
	inc hl			;c113
	djnz copia_n		;c114   ; n veces
	jr L_C105		;c116
repite_n:		; n: el byte siguiente n veces
	ld a,(de)			;c118   ; el byte...
	inc de			;c119
L_C11A:
	ld (hl),a			;c11a   ; ...n veces
	inc hl			;c11b
	djnz L_C11A		;c11c
	jr L_C105		;c11e
fin_o_destino:		; 0x00 acaba; 0x80, otro destino
	cp b			;c120
	jr nz,copia_rle		;c121   ; 0x80: otro destino
	ret			;c123   ; 0x00: se acaba
celda_a_pixeles:		; De la direccion de una celda del mapa de 0xCA80 mas uno (HL, como queda tras ld a,(hl) / inc hl) a sus coordenadas en pixeles: L = fila x 8 (Y) y H = columna x 8 (X)
	add hl,hl			;c124   ; HL x 8
	add hl,hl			;c125
	add hl,hl			;c126
	ld a,h			;c127   ; A = H x 8...
	or a			;c128
	rla			;c129
	rla			;c12a
	rla			;c12b
	and 0f8h		;c12c
	sub 0a0h		;c12e   ; ...- 0xA0: la fila x 8 (Y)
	ld b,a			;c130
	ld a,l			;c131   ; L - 8: la columna x 8 (X)
	sub 008h		;c132
	ld h,a			;c134   ; H = X
	ld l,b			;c135   ; L = Y
	ret			;c136
pixeles_a_celda:		; De Y (L) y X (H) en pixeles a la direccion de su celda en el mapa: 0xCA80 + (Y/8) x 32 + X/8
	ld a,l			;c137   ; la Y / 8...
	rra			;c138
	rra			;c139
	rra			;c13a
	rra			;c13b
	rr h		;c13c   ; ...con la X / 8 en el byte bajo
	rra			;c13e
	rr h		;c13f
	rra			;c141
	rr h		;c142
	ld l,h			;c144
	and 003h		;c145   ; las dos filas de mas
	add a,0cah		;c147   ; la parte alta, sobre 0xCA00...
	ld h,a			;c149
	push bc			;c14a
	ld bc,00080h		;c14b   ; ...mas 0x80
	add hl,bc			;c14e
	pop bc			;c14f
	ret			;c150
redibuja_la_vista:		; La vista entera desde el mapa de 0xCAA0 (vuelca_la_vista)
	ld de,0caa0h		;c151   ; desde el mapa de 0xCAA0 (la fila 1)
vuelca_la_vista:		; Vuelca a la tabla de nombres (desde VRAM 0x3820) la ventana del buffer de sala que empieza en DE, traduciendo cada celda con traduce_celda_a_patron
	ld hl,03820h		;c154   ; HL = VRAM 0x3820, la primera fila util de la pantalla
	call 08727h		;c157   ; arma la escritura en VRAM (0x8727 de KING.USR)
	ld b,016h		;c15a   ; 22 filas
L_C15C:
	push bc			;c15c
	push de			;c15d
	ld b,020h		;c15e   ; de 32 celdas
escribe_fila_de_celdas:		; Escribe una fila de B celdas del buffer de sala en el puerto de datos del VDP, traduciendo cada byte con traduce_celda_a_patron
	ld a,(de)			;c160   ; A = el byte del buffer de sala
	call 0a947h		;c161   ; traducido a numero de patron
	exx			;c164
	out (c),a		;c165   ; al puerto de datos del VDP
	exx			;c167
	inc de			;c168
	djnz escribe_fila_de_celdas		;c169   ; hasta acabar la fila
	pop de			;c16b
	ld a,020h		;c16c   ; la fila siguiente del mapa
	call 0815bh		;c16e
	pop bc			;c171
	djnz L_C15C		;c172   ; las 22
	ret			;c174

; ----------------------------------------------------------------------
; DATOS flecha_del_menu: Las 16 posiciones (Y, X) de la flecha del menu de
;   caracteres, una por eleccion: dos columnas de ocho
;   0xc175..0xc195  (32 bytes)
DATA_flecha_del_menu:
	defb 02eh,00fh,03eh,00fh,04eh,00fh,05eh,00fh,06eh,00fh,07eh,00fh,08eh,00fh,09eh,00fh	; c175  ..>.N.^.n.~.....
	defb 02eh,08fh,03eh,08fh,04eh,08fh,05eh,08fh,06eh,08fh,07eh,08fh,08eh,08fh,09eh,08fh	; c185  ..>.N.^.n.~.....

; ----------------------------------------------------------------------
; DATOS caracter_de_cada_eleccion: El caracter del mapa de cada eleccion del
;   menu: NULL 0x00, WALL 0x13, SWORD 0x30, PICK 0x80, CRYSTAL 1-6 0x43-0x48
;   (las escaleras, enemigos, puerta y guardar no ponen caracter)
;   0xc195..0xc1a5  (16 bytes)
DATA_caracter_de_cada_eleccion:
	defb 000h,013h,000h,000h,030h,080h,000h,000h,043h,044h,045h,046h,047h,048h,000h,000h	; c195  ....0...CDEFGH..

; ----------------------------------------------------------------------
; DATOS guion_borrar: Guion de texto con direccion: "ARE YOU SURE TO CLEAR
;   DATA <"
;   0xc1a5..0xc1c4  (31 bytes)
DATA_guion_borrar:
	defb 003h,039h,021h,032h,025h,000h,039h,02fh,035h,000h,033h,035h,032h,025h,000h,034h	; c1a5  .9!2%.9/5.352%.4
	defb 02fh,000h,023h,02ch,025h,021h,032h,000h,024h,021h,034h,021h,000h,01ch,0ffh	; c1b5  /.#,%!2.$!4!...

; ----------------------------------------------------------------------
; DATOS sprite_del_menu: Un sprite (Y 0x8C, X 0x0C, patron 0xB0 -el de los
;   enemigos-, color 4) y el 0xD0 que cierra la lista: estado_1_menu lo copia
;   a 0xD8B4
;   0xc1c4..0xc1c9  (5 bytes)
DATA_sprite_del_menu:
	defb 08ch,00ch,0b0h,004h,0d0h	; c1c4

; ----------------------------------------------------------------------
; DATOS guion_menu: El menu de caracteres: "CHARACTER MENU" y las 16
;   elecciones (NULL, WALL, STEPS, STEPS, SWORD, PICK, ENEMY, ENEMY DELETE,
;   CRYSTAL 1-6, CLEAR DOOR, SAVE OR LOAD), en guion de texto con direccion
;   0xc1c9..0xc29c  (211 bytes)
DATA_guion_menu:
	defb 067h,038h,020h,000h,023h,028h,021h,032h,021h,023h,034h,025h,032h,000h,02dh,025h	; c1c9  g8 .#(!2!#4%2.-%
	defb 02eh,035h,000h,020h,0feh,0c4h,038h,02eh,035h,02ch,02ch,0feh,002h,039h,040h,000h	; c1d9  .5. ..8.5,,..9@.
	defb 037h,021h,02ch,02ch,0feh,042h,039h,073h,000h,033h,034h,025h,030h,033h,0feh,082h	; c1e9  7!,,.B9s.34%03..
	defb 039h,082h,000h,033h,034h,025h,030h,033h,0feh,0c2h,039h,04bh,000h,033h,037h,02fh	; c1f9  9..34%03..9K.37/
	defb 032h,024h,0feh,002h,03ah,04ch,000h,030h,029h,023h,02bh,0feh,044h,03ah,025h,02eh	; c209  2$..:L.0)#+.D:%.
	defb 025h,02dh,039h,0feh,084h,03ah,025h,02eh,025h,02dh,039h,000h,024h,025h,02ch,025h	; c219  %-9..:%.%-9.$%,%
	defb 034h,025h,0feh,0d2h,038h,086h,000h,023h,032h,039h,033h,034h,021h,02ch,000h,011h	; c229  4%..8..#2934!,..
	defb 0feh,012h,039h,087h,000h,023h,032h,039h,033h,034h,021h,02ch,000h,012h,0feh,052h	; c239  ..9..#2934!,...R
	defb 039h,088h,000h,023h,032h,039h,033h,034h,021h,02ch,000h,013h,0feh,092h,039h,089h	; c249  9..#2934!,....9.
	defb 000h,023h,032h,039h,033h,034h,021h,02ch,000h,014h,0feh,0d2h,039h,08ah,000h,023h	; c259  .#2934!,....9..#
	defb 032h,039h,033h,034h,021h,02ch,000h,015h,0feh,012h,03ah,08bh,000h,023h,032h,039h	; c269  2934!,....:..#29
	defb 033h,034h,021h,02ch,000h,016h,0feh,054h,03ah,023h,02ch,025h,021h,032h,000h,024h	; c279  34!,...T:#,%!2.$
	defb 02fh,02fh,032h,0feh,094h,03ah,033h,021h,036h,025h,000h,02fh,032h,000h,02ch,02fh	; c289  //2..:3!6%./2.,/
	defb 021h,024h,0ffh	; c299

; ----------------------------------------------------------------------
; DATOS guion_save_or_load: "SAVE  OR  LOAD", "[S]" y "[L]"
;   0xc29c..0xc2b9  (29 bytes)
DATA_guion_save_or_load:
	defb 089h,039h,033h,021h,036h,025h,000h,000h,02fh,032h,000h,000h,02ch,02fh,021h,024h	; c29c  .93!6%../2..,/!$
	defb 0feh,0cah,039h,03bh,033h,03bh,0feh,0d3h,039h,03bh,02ch,03bh,0ffh	; c2ac  ..9.3...9.,..

; ----------------------------------------------------------------------
; DATOS guion_piramide: "CHANGE THE PYRAMID" y "[01]"
;   0xc2b9..0xc2d5  (28 bytes)
DATA_guion_piramide:
	defb 067h,039h,023h,028h,021h,02eh,027h,025h,000h,034h,028h,025h,000h,030h,039h,032h	; c2b9  g9#(!.'%.4(%.092
	defb 021h,02dh,029h,024h,0feh,0ceh,039h,03bh,010h,011h,03bh,0ffh	; c2c9  !-)$..9.....

; ----------------------------------------------------------------------
; DATOS marco_del_editor: El guion con direccion (destino 0x1D00) que
;   pinta_el_editor dibuja primero, y lo que le sigue hasta el mapa vacio
;   0xc2d5..0xc338  (99 bytes)
DATA_marco_del_editor:
	defb 000h,01dh,081h,0ffh,008h,080h,081h,0ffh,006h,000h,081h,0c0h,008h,040h,081h,0c0h	; c2d5  .............@..
	defb 006h,000h,00ah,0ffh,006h,000h,038h,0ffh,008h,000h,008h,0ffh,008h,000h,082h,000h	; c2e5  ......8.........
	defb 003h,004h,007h,0a2h,003h,003h,007h,006h,005h,001h,003h,007h,00eh,008h,000h,0c0h	; c2f5  ................
	defb 0e0h,040h,0e0h,000h,0e0h,0c0h,0e0h,078h,048h,0c0h,0e8h,0f8h,018h,000h,000h,0eeh	; c305  .@.....xH.......
	defb 06eh,02eh,000h,00eh,006h,002h,00bh,000h,085h,0f0h,000h,0e0h,0e0h,0efh,00bh,000h	; c315  n...............
	defb 085h,00fh,000h,007h,007h,0f7h,009h,000h,087h,077h,076h,074h,000h,070h,060h,040h	; c325  .........wvt.p`@
	defb 008h,000h,000h	; c335

; ----------------------------------------------------------------------
; DATOS mapa_vacio: El mapa vacio en RLE (copia_rle) sobre 0xCA80: una fila
;   vacia, paredes (0x13) en los dos bordes, una fila de 0x13 y 0x14 y otra
;   vacia abajo
;   0xc338..0xc397  (95 bytes)
DATA_mapa_vacio:
	defb 080h,0cah,020h,000h,081h,013h,01eh,000h,002h,013h,01eh,000h,002h,013h,01eh,000h	; c338  .. .............
	defb 002h,013h,01eh,000h,002h,013h,01eh,000h,002h,013h,01eh,000h,002h,013h,01eh,000h	; c348  ................
	defb 002h,013h,01eh,000h,002h,013h,01eh,000h,002h,013h,01eh,000h,002h,013h,01eh,000h	; c358  ................
	defb 002h,013h,01eh,000h,002h,013h,01eh,000h,002h,013h,01eh,000h,002h,013h,01eh,000h	; c368  ................
	defb 002h,013h,01eh,000h,002h,013h,01eh,000h,002h,013h,01eh,000h,002h,013h,01eh,000h	; c378  ................
	defb 002h,013h,01eh,000h,002h,013h,01eh,000h,081h,013h,020h,014h,020h,000h,000h	; c388  .......... . ..

; ----------------------------------------------------------------------
; DATOS nombre_edata: "EDATA0     ": los ficheros del editor (la cifra la
;   cambia nombre_edata)
;   0xc397..0xc3a2  (11 bytes)
DATA_nombre_edata:
	defb 045h,044h,041h,054h,041h,030h,020h,020h,020h,020h,020h	; c397  EDATA0

; ----------------------------------------------------------------------
; DATOS pasos_de_guardar: Variables de guarda_o_carga dentro del propio
;   fichero: 0xC3A2 el paso, 0xC3A3 la cuenta, 0xC3A4-0xC3A7 las filas de
;   cifras (ahora y antes), 0xC3A8 la cifra
;   0xc3a2..0xc3a9  (7 bytes)
DATA_pasos_de_guardar:
	defb 0a2h,057h,082h,057h,06ah,06fh,082h	; c3a2

; ======================================================================
; CODIGO 0xc3a9..0xc512  (361 bytes)
; ======================================================================


guarda_o_carga:		; Estados 11 (guardar) y 12 (cargar): pasos de 0xC3A2. 1: el rotulo; 2: la cifra del fichero (EDATA0-EDATA9) hasta RETURN; 3: abre y, si se puede, guarda o carga 0xDC80-0xDCAF y el mapa de 0xCA80; 4: ALREADY EXIST o FILE NOT FOUND; 5: RETURN sobrescribe, F1 al menu; 6: espera y al menu
	ld a,(0c3a2h)		;c3a9   ; B = el paso
	ld b,a			;c3ac   ; B = el paso
	ld a,(0dc80h)		;c3ad   ; A = el estado: 11 guardar, 12 cargar
	djnz paso_2_cifra		;c3b0   ; paso 1
	cp 00bh		;c3b2
	push af			;c3b4
	ld de,0c528h		;c3b5   ; "DATA SAVE" y "FILE NAME 0" (0xC528)
	call 0819fh		;c3b8   ; el guion de texto (0x819F de KING.USR)
	pop af			;c3bb
	jr z,L_C3C4		;c3bc
	ld de,0c57fh		;c3be   ; al cargar, "LOAD" encima (0xC57F)
	call 0819fh		;c3c1   ; el guion de texto (0x819F de KING.USR)
L_C3C4:
	ld a,010h		;c3c4   ; la cifra empieza en "0" (0x10, ASCII - 0x20)
	ld (0c3a8h),a		;c3c6   ; en 0xC3A8
	jr paso_siguiente		;c3c9
paso_2_cifra:		; Paso 2: una cifra del teclado y, con RETURN, el paso siguiente
	djnz paso_3_abre		;c3cb   ; paso 2
	call lee_la_cifra		;c3cd   ; la cifra y RETURN...
	ret z			;c3d0   ; ...sin RETURN, se sigue aqui
paso_siguiente:		; 0xC3A2 + 1
	ld hl,0c3a2h		;c3d1
	inc (hl)			;c3d4
	ret			;c3d5
paso_3_abre:		; Paso 3: el nombre EDATAn en el FCB y abre: al guardar, si ya esta, al paso 4 (ALREADY EXIST); al cargar, si no esta, al paso 4 (FILE NOT FOUND)
	dec b			;c3d6   ; paso 3
	jp nz,paso_4_aviso		;c3d7
	push af			;c3da
	call nombre_edata		;c3db   ; el nombre EDATAn
	pop af			;c3de
	cp 00bh		;c3df   ; guardar?
	jr z,L_C3EA		;c3e1
	call 0963dh		;c3e3   ; cargar: abre; no esta, al paso 4
	jr z,paso_siguiente		;c3e6   ; no esta: paso 4
	jr guarda_o_carga_ya		;c3e8   ; esta: a cargar
L_C3EA:
	call 0963dh		;c3ea   ; guardar: abre; ya esta, al paso 4
	jr nz,paso_siguiente		;c3ed   ; ya esta: paso 4
guarda_o_carga_ya:		; "SAVE START" (0xC54C; al cargar, con "LOAD" en VRAM 0x392D), crea o abre el fichero y escribe o lee 0x30 bytes en 0xDC80 y 0x300 en 0xCA80; cierra y "END" (0xC55E)
	ld a,(0dc80h)		;c3ef
	cp 00bh		;c3f2   ; guardar?
	push af			;c3f4
	ld de,0c54ch		;c3f5   ; el guion de 0xC54C
	call 0819fh		;c3f8   ; el guion de texto (0x819F de KING.USR)
	pop af			;c3fb
	push af			;c3fc
	jr z,L_C408		;c3fd
	ld hl,0392dh		;c3ff   ; al cargar, "LOAD" (0xC581) en 0x392D
	ld de,0c581h		;c402
	call 081a7h		;c405   ; el guion de texto en HL (0x81A7 de KING.USR)
L_C408:
	call nombre_edata		;c408   ; el FCB otra vez
	pop af			;c40b
	push af			;c40c
	call z,09648h		;c40d   ; guardar: crea el fichero (crea_fichero de KING.USR)
	pop af			;c410
	push af			;c411
	call nz,0963dh		;c412   ; cargar: lo abre
	call 09601h		;c415   ; registros de un byte, desde el 0
	ld hl,00000h		;c418   ; desde el byte 0
	call 09630h		;c41b
	ld de,0dc80h		;c41e   ; la zona de transferencia en 0xDC80 (el estado del editor)
	ld c,01ah		;c421
	call 0f37dh		;c423   ; BDOS 0x1A
	ld hl,00030h		;c426   ; 0x30 bytes...
	pop af			;c429
	push af			;c42a
	call z,09672h		;c42b   ; ...escritos (escribe_bloque de KING.USR)...
	pop af			;c42e
	push af			;c42f
	call nz,09664h		;c430   ; ...o leidos
	ld de,0ca80h		;c433   ; la zona de transferencia en el mapa (0xCA80)
	ld c,01ah		;c436
	call 0f37dh		;c438   ; BDOS 0x1A
	ld hl,00300h		;c43b   ; 0x300 bytes
	pop af			;c43e
	push af			;c43f
	call z,09672h		;c440
	pop af			;c443
	call nz,09664h		;c444
	call 09656h		;c447   ; cierra
	ld de,0c55eh		;c44a   ; "END" (0xC55E)
	call 0819fh		;c44d   ; el guion de texto (0x819F de KING.USR)
al_paso_6:		; El paso 6 y su cuenta de 0xFF cuadros (0xC3A3)
	ld hl,0c3a2h		;c450
	ld (hl),006h		;c453   ; paso 6...
	inc hl			;c455
	ld (hl),0ffh		;c456   ; ...y 0xFF cuadros de espera
	ret			;c458
paso_4_aviso:		; Paso 4: al guardar, "ALREADY EXIST" y "DELETE" (0xC566) y al paso 5; al cargar, "FILE NOT FOUND" (0xC586) y al 6
	djnz paso_5_sobrescribe		;c459   ; paso 4
	cp 00ch		;c45b   ; cargar?
	jr z,no_esta		;c45d
	ld de,0c566h		;c45f   ; el guion de 0xC566
	call 0819fh		;c462   ; el guion de texto (0x819F de KING.USR)
	jp paso_siguiente		;c465   ; al paso 5
no_esta:		; "FILE NOT FOUND" (0xC586) y al paso 6
	ld de,0c586h		;c468
	call 0819fh		;c46b   ; el guion de texto (0x819F de KING.USR)
	jr al_paso_6		;c46e   ; al paso 6
paso_5_sobrescribe:		; Paso 5: con F1 al menu; con RETURN borra el aviso y guarda encima
	djnz paso_6_espera		;c470   ; paso 5
	ld a,006h		;c472   ; la fila 6: F1 es el bit 5
	call 00141h		;c474   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	bit 5,a		;c477
	jp z,al_menu		;c479   ; F1: al menu
	call return		;c47c   ; RETURN?
	ret z			;c47f   ; sin RETURN, se espera
	ld hl,03949h		;c480   ; borra 0x100 nombres desde VRAM 0x3949
	xor a			;c483
	ld bc,00100h		;c484
	call 0869ch		;c487
	jp guarda_o_carga_ya		;c48a   ; y guarda
paso_6_espera:		; Paso 6: baja la cuenta de 0xC3A3 y, a cero, al menu
	ld hl,0c3a3h		;c48d
	dec (hl)			;c490   ; la cuenta
	ret nz			;c491
	jp al_menu		;c492   ; a cero: al menu
nombre_edata:		; "EDATA0     " (0xC397) en el FCB de 0xDD28, con la cifra de 0xC3A8 (+ 0x20) en su sexta letra
	ld hl,0c397h		;c495
	ld de,0dd28h		;c498
	call 095eah		;c49b   ; prepara_fcb de KING.USR
	ld hl,0dd2eh		;c49e
	ld de,0c3a8h		;c4a1   ; la cifra...
	ld a,(de)			;c4a4
	add a,020h		;c4a5   ; ...en ASCII
	ld (hl),a			;c4a7
	ret			;c4a8   ; y vuelve
lee_la_cifra:		; Una cifra del teclado (lee_cifra) en 0xC3A8 y en VRAM 0x38D4; Z si RETURN no esta pulsada
	call lee_cifra		;c4a9
	or a			;c4ac   ; ninguna: se queda la de antes
	jr z,L_C4B2		;c4ad
	ld (0c3a8h),a		;c4af   ; la cifra nueva
L_C4B2:
	ld a,(0c3a8h)		;c4b2   ; A = la cifra
	ld hl,038d4h		;c4b5   ; en pantalla
	call 0004dh		;c4b8   ; BIOS WRTVRM - Writes data in VRAM | WRTVRM
return:		; NZ con RETURN pulsada (fila 7, bit 7)
	ld a,007h		;c4bb
	call 00141h		;c4bd   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	cpl			;c4c0   ; a 1 lo pulsado
	bit 7,a		;c4c1   ; RETURN es el bit 7
	ret			;c4c3
lee_cifra:		; A = la cifra recien pulsada (filas 0 y 1 de la matriz, con las mascaras de 0xC526 y la tabla de 0xC512), o 0
	ld hl,0c3a4h		;c4c4   ; la muestra anterior a 0xC3A6
	ld de,0c3a6h		;c4c7
	ld bc,00002h		;c4ca
	ldir		;c4cd
	ld hl,0c526h		;c4cf   ; las mascaras de 0xC526
	ld de,0c3a4h		;c4d2   ; a 0xC3A4
	xor a			;c4d5
L_C4D6:
	push af			;c4d6   ; la fila (0 y 1)...
	call 00141h		;c4d7   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	cpl			;c4da   ; ...a 1 lo pulsado...
	and (hl)			;c4db   ; ...con su mascara
	ld (de),a			;c4dc
	inc hl			;c4dd
	inc de			;c4de
	pop af			;c4df
	inc a			;c4e0
	cp 002h		;c4e1   ; hasta la fila 1
	jr nz,L_C4D6		;c4e3
	ld bc,00200h		;c4e5   ; las dos filas
	ld hl,0c3a4h		;c4e8   ; las dos filas, ahora y antes (B = 2)
recien_pulsada:		; Un bit que esta ahora y no antes
	ld a,(de)			;c4eb   ; A = lo de antes...
	cpl			;c4ec
	and (hl)			;c4ed   ; ...negado y con lo de ahora: lo recien pulsado
	jr nz,cifra_de_la_tecla		;c4ee
	inc hl			;c4f0
	inc de			;c4f1
	inc c			;c4f2   ; C = la fila
	djnz recien_pulsada		;c4f3
	ret			;c4f5   ; ninguno: A = 0
cifra_de_la_tecla:		; El puntero de la fila (0xC512) y el bit: el caracter
	ld d,a			;c4f6   ; D = los bits
	ld a,c			;c4f7
	add a,a			;c4f8
	ld hl,0c512h		;c4f9   ; la tabla de punteros por fila
	call 08156h		;c4fc   ; HL = el puntero de esa fila
	ld a,(hl)			;c4ff
	inc hl			;c500
	ld h,(hl)			;c501
	ld l,a			;c502
	ld a,d			;c503
	ld c,000h		;c504   ; C = 0
cuenta_el_bit:		; C = el numero del bit pulsado
	rrca			;c506   ; el bit siguiente...
	jr c,L_C50C		;c507
	inc c			;c509
	jr cuenta_el_bit		;c50a
L_C50C:
	ld a,c			;c50c   ; A = el numero del bit
	call 08156h		;c50d   ; el caracter de esa fila por el bit
	ld a,(hl)			;c510   ; A = el caracter
	ret			;c511

; ----------------------------------------------------------------------
; DATOS filas_de_cifras: Dos punteros, uno por fila de la matriz (0 y 1): a
;   sus caracteres
;   0xc512..0xc516  (4 bytes)
DATA_filas_de_cifras:
	defb 016h,0c5h,01eh,0c5h	; c512

; ----------------------------------------------------------------------
; DATOS cifras: "0123456789" (ASCII - 0x20) y ceros: las cifras de las filas 0
;   y 1
;   0xc516..0xc526  (16 bytes)
DATA_cifras:
	defb 010h,011h,012h,013h,014h,015h,016h,017h,018h,019h,000h,000h,000h,000h,000h,000h	; c516  ................

; ----------------------------------------------------------------------
; DATOS mascaras_de_cifras: Las mascaras de las filas 0 (0xFF) y 1 (0x03): las
;   diez teclas de cifra
;   0xc526..0xc528  (2 bytes)
DATA_mascaras_de_cifras:
	defb 0ffh,003h	; c526

; ----------------------------------------------------------------------
; DATOS guiones_de_guardar: Los textos de guardar y cargar: "DATA SAVE", "FILE
;   NAME 0", "DATA SAVE START", "END", "ALREADY EXIST", "DELETE", "LOAD",
;   "FILE NOT FOUND"
;   0xc528..0xc597  (111 bytes)
DATA_guiones_de_guardar:
	defb 086h,038h,040h,040h,040h,040h,000h,024h,021h,034h,021h,000h,033h,021h,036h,025h	; c528  .8@@@@.$!4!.3!6%
	defb 000h,040h,040h,040h,040h,0feh,0cah,038h,026h,029h,02ch,025h,000h,02eh,021h,02dh	; c538  .@@@@..8&),%..!-
	defb 025h,000h,010h,0ffh,028h,039h,024h,021h,034h,021h,000h,033h,021h,036h,025h,000h	; c548  %...(9$!4!.3!6%.
	defb 033h,034h,021h,032h,034h,0ffh,032h,039h,025h,02eh,024h,000h,000h,0ffh,049h,039h	; c558  34!24.29%.$...I9
	defb 021h,02ch,032h,025h,021h,024h,039h,000h,025h,038h,029h,033h,034h,0feh,0ach,039h	; c568  !,2%!$9.%8)34..9
	defb 024h,025h,02ch,025h,034h,025h,0ffh,090h,038h,02ch,02fh,021h,024h,0ffh,049h,039h	; c578  $%,%4%..8,/!$.I9
	defb 026h,029h,02ch,025h,000h,02eh,02fh,034h,000h,026h,02fh,035h,02eh,024h,0ffh	; c588  &),%../4.&/5.$.

; ======================================================================
; CODIGO 0xc597..0xc918  (897 bytes)
; ======================================================================


carga_la_fase_del_editor:		; La entrada 1: como carga_la_fase de GAME.USR, pero sin ficheros: el mapa del editor (0xCA80) copiado a las tres pantallas de 0xCF00 y los elementos de la fase montada en 0xCD83 (estado 9)
	call 0aa55h		;c597   ; la columna decorativa de KING.USR
	xor a			;c59a   ; 0xD85E a cero
	ld (0d85eh),a		;c59b
	ld hl,0d930h		;c59e   ; 0xD930-0xDC7F a cero
	ld de,0d931h		;c5a1
	ld bc,0034fh		;c5a4
	ld (hl),a			;c5a7   ; ...a cero
	ldir		;c5a8
	inc a			;c5aa   ; 0xD853 = 1
	ld (0d853h),a		;c5ab
	call 08549h		;c5ae   ; los sprites fuera
	call mapa_a_las_tres_pantallas		;c5b1   ; el mapa a las tres pantallas
	ld de,0cd83h		;c5b4   ; los elementos, desde 0xCD83
	ld hl,0d9c4h		;c5b7   ; HL = 0xD9C4
	ld (hl),004h		;c5ba   ; := 4, las cuatro entradas fijas de esta lista
	inc hl			;c5bc
	ex de,hl			;c5bd   ; DE = 0xD9C5, HL = los elementos
	exx			;c5be
	ld b,000h		;c5bf   ; B := 0, el contador de las cuatro
reparte_una_de_las_cuatro:		; Una entrada: el 0xFF del descriptor marca la que no existe (se copia tal cual y se saltan sus siete bytes); el resto se descomprime
	exx			;c5c1
	ldi		;c5c2   ; dos bytes, un hueco y dos mas
	inc de			;c5c4
	ldi		;c5c5
	ldi		;c5c7
	ld a,(0d856h)		;c5c9   ; A = (0xD856)
	srl a		;c5cc   ; su mitad, topada en 3
	cp 004h		;c5ce
	jr nz,L_C5D3		;c5d0
	dec a			;c5d2
L_C5D3:
	exx			;c5d3
	cp b			;c5d4   ; comparada con el indice de esta entrada
	exx			;c5d5
	ld a,010h		;c5d6   ; por defecto, el byte vale 0x10
	jr z,L_C5DB		;c5d8   ; si coincide, se queda en 0x10
	xor a			;c5da
L_C5DB:
	ld (de),a			;c5db
	inc de			;c5dc
	ldi		;c5dd   ; y otros dos
	ldi		;c5df
siguiente_de_las_cuatro:		; Final del bucle de las cuatro entradas fijas, y de ahi al reparto de los enemigos
	exx			;c5e1
	inc b			;c5e2   ; una entrada mas
	ld a,004h		;c5e3   ; hasta cuatro
	cp b			;c5e5
	jr nz,reparte_una_de_las_cuatro		;c5e6
	exx			;c5e8
	ld a,(hl)			;c5e9   ; A = cuantos ENEMIGOS trae la sala
	ld (0d964h),a		;c5ea   ; anotado en 0xD964, el tope de la lista de enemigos
	inc hl			;c5ed   ; HL al byte siguiente
	or a			;c5ee
	jr z,L_C5FB		;c5ef
	add a,a			;c5f1   ; x 4 bytes cada uno
	add a,a			;c5f2
	ld b,000h		;c5f3
	ld c,a			;c5f5
	ld de,0d94eh		;c5f6
	ldir		;c5f9   ; copiados de golpe a 0xD94E
L_C5FB:
	ld de,0d9f3h		;c5fb   ; DE = 0xD9F3, el tope de la lista de objetos
	ld a,(hl)			;c5fe   ; A = cuantos objetos trae la sala
	ldi		;c5ff   ; la cuenta tambien a 0xD9F3
	inc de			;c601
	ld b,a			;c602   ; B = cuantos
	or a			;c603
	jr z,L_C653		;c604
L_C606:
	push bc			;c606   ; uno: su primer byte, 1, y sus otros datos
	ldi		;c607
	ld a,001h		;c609
	ld (de),a			;c60b
	inc de			;c60c
	ldi		;c60d
	inc de			;c60f
	ldi		;c610
	ldi		;c612
	inc de			;c614   ; los tres bytes que quedan del registro
	inc de			;c615
	inc de			;c616
	pop bc			;c617
	djnz L_C606		;c618   ; todas
	push hl			;c61a   ; guarda HL
	xor a			;c61b   ; desde la entidad 0
	ld (0d9f4h),a		;c61c
L_C61F:
	ld a,002h		;c61f   ; HL = el campo 2 de la entidad
	call 0ac5dh		;c621   ; HL = el campo 2 de la entidad
	call 09c90h		;c624   ; su celda en el mapa
	push hl			;c627
	ld bc,0ffa0h		;c628   ; una fila por encima, con los caracteres 0x40, 0x41 y 0x42
	add hl,bc			;c62b
	ld a,040h		;c62c
	ld (hl),a			;c62e
	ld bc,0005fh		;c62f   ; la fila siguiente, una celda a la izquierda
	add hl,bc			;c632
	inc a			;c633
	ld (hl),a			;c634
	inc hl			;c635   ; dos celdas a la derecha
	inc hl			;c636
	inc a			;c637
	ld (hl),a			;c638
	xor a			;c639   ; y la de su sitio, segun su campo 0
	call 0ac5dh		;c63a   ; y la de su sitio, segun su campo 0
	srl a		;c63d
	srl a		;c63f
	srl a		;c641
	srl a		;c643
	add a,040h		;c645   ; mas 0x40: el patron del objeto en la sala
	pop hl			;c647
	ld (hl),a			;c648
siguiente_objeto_a_estampar:		; Final del bucle de estampado, y de ahi al reparto de la lista de 17 bytes
	ld hl,0d9f4h		;c649   ; la siguiente
	inc (hl)			;c64c   ; el indice sube uno
	ld a,(hl)			;c64d
	dec hl			;c64e
	cp (hl)			;c64f   ; contra el tope de 0xD9F3
	jr nz,L_C61F		;c650
	pop hl			;c652   ; HL vuelve a los elementos
L_C653:
	ld de,0da87h		;c653   ; DE = 0xDA87, el tope de la lista de 17
	ld a,(hl)			;c656
	ld (de),a			;c657   ; anotado
	inc hl			;c658
	inc de			;c659   ; DE = la primera
	or a			;c65a
	jr z,L_C670		;c65b   ; con cero, esa lista se salta entera
	ld b,a			;c65d   ; B = cuantas
reparte_una_de_diecisiete:		; Una entidad de la lista de 17 bytes: solo la posicion descomprimida, y el salto de 0x0B+2 = 13 bytes hasta la siguiente
	push bc			;c65e   ; una entrada de 0xDA87
	inc de			;c65f   ; dos bytes de hueco...
	inc de			;c660
	ldi		;c661   ; ...y tres de los elementos
	inc de			;c663
	ldi		;c664
	ldi		;c666
	ld a,00bh		;c668
	call 0815bh		;c66a   ; 0x0B mas los dos inc de arriba: el paso dentro del descriptor
	pop bc			;c66d
	djnz reparte_una_de_diecisiete		;c66e
L_C670:
	ld de,0daefh		;c670   ; DE = 0xDAEF
	ld a,(hl)			;c673
	ld (de),a			;c674   ; anotado
	inc de			;c675
	inc hl			;c676
	and a			;c677
	jr z,reparte_los_bloques		;c678   ; con cero, esta lista se salta entera
	ld b,a			;c67a   ; B = cuantas
L_C67B:
	push bc			;c67b   ; cada una: estado 1 y sus datos
	ld a,001h		;c67c   ; el campo 0 vale 1
	ld (de),a			;c67e
	inc de			;c67f
	ldi		;c680   ; sus tres bytes
	inc de			;c682
	ldi		;c683
	ldi		;c685
	pop bc			;c687
	djnz L_C67B		;c688   ; todas
	push hl			;c68a   ; guarda HL
	ld hl,0daefh		;c68b   ; HL = 0xDAEF, para recorrerla otra vez y marcar sus celdas
	ld b,(hl)			;c68e   ; B = cuantas hay
	inc hl			;c68f   ; HL = la primera, dos bytes mas alla
	inc hl			;c690   ; B = la cuenta; HL = la primera, dos bytes mas alla
L_C691:
	push bc			;c691   ; cada una de la otra lista
	push hl			;c692
	call 09c90h		;c693   ; lee su celda de sala
	ld (hl),080h		;c696   ; y le pone 0x80
	pop hl			;c698
	ld a,005h		;c699
	call 08156h		;c69b   ; HL += 5: la entrada siguiente
	pop bc			;c69e
	djnz L_C691		;c69f
	pop hl			;c6a1
reparte_los_bloques:		; Anota en 0xDB41 cuantos bloques que se abren trae la sala y reparte sus campos
	ld a,(hl)			;c6a2   ; A = cuantos bloques
	inc hl			;c6a3   ; HL al byte siguiente
	ld de,0db41h		;c6a4   ; DE = 0xDB41, el tope de la lista de bloques
	ld (de),a			;c6a7   ; la cuenta a 0xDB41
	or a			;c6a8
	jr z,reparte_las_trampas		;c6a9   ; sin bloques, se salta entera
	inc de			;c6ab   ; DE = la primera
	ld b,a			;c6ac   ; B = cuantos
reparte_un_bloque:		; Un bloque: copia dos bytes tal cual y parte el tercero en tres campos -la X alineada a 8, el bit 1 y los bits que acaban en 0x0C-
	push bc			;c6ad   ; cada uno, 2 + 3 bytes
	ldi		;c6ae   ; los dos primeros bytes, tal cual
	ldi		;c6b0
	inc de			;c6b2   ; un hueco y tres bytes
	ld bc,00003h		;c6b3
	ldir		;c6b6
	inc de			;c6b8   ; y otro hueco: 7 por bloque
	pop bc			;c6b9
	djnz reparte_un_bloque		;c6ba   ; todos
	push hl			;c6bc   ; guarda HL
	ld ix,0db42h		;c6bd   ; IX = 0xDB42, para estampar los bloques recien repartidos
estampa_un_bloque:		; Estampa en el buffer de sala el bloque numero (0xDB40) y pasa al siguiente, siete bytes mas alla
	call 0b067h		;c6c1   ; estampa este bloque
	ld de,00007h		;c6c4   ; IX += 7: el bloque siguiente
	add ix,de		;c6c7
	ld hl,0db40h		;c6c9   ; la cuenta de los estampados (0xDB40)...
	inc (hl)			;c6cc   ; el indice sube uno
	ld a,(hl)			;c6cd
	inc hl			;c6ce
	cp (hl)			;c6cf   ; ...hasta la de 0xDB41
	jr nz,estampa_un_bloque		;c6d0
	pop hl			;c6d2   ; HL vuelve a los elementos
reparte_las_trampas:		; Anota en 0xDC22 cuantas trampas trae la sala y descomprime la posicion de cada una
	ld de,0dc22h		;c6d3   ; DE = 0xDC22, el tope de la lista de trampas
	ld a,(hl)			;c6d6   ; A = cuantas hay
	ldi		;c6d7   ; la cuenta, copiada
	or a			;c6d9
	jr z,entidad_al_azar		;c6da   ; sin trampas, se salta entera
	ld b,a			;c6dc
reparte_una_trampa:		; Una trampa: solo su posicion descomprimida
	push bc			;c6dd
	inc de			;c6de   ; un hueco y un byte...
	ldi		;c6df
	inc de			;c6e1   ; ...otro hueco y dos bytes
	ldi		;c6e2
	ldi		;c6e4
	pop bc			;c6e6
	djnz reparte_una_trampa		;c6e7
entidad_al_azar:		; Como en GAME.USR (0xBB48): una entidad de la lista de 9 bytes al azar (0xD803 + H) va a 0xDC78, con sus 5 bytes del campo 2 en 0xDC7B; aqui, si no hay ninguna, nada
	nop			;c6e9
	ld a,(0d9f3h)		;c6ea   ; sin entidades: nada
	or a			;c6ed
	ret z			;c6ee
	ld a,(0d803h)		;c6ef   ; el contador de cuadros + H...
	add a,h			;c6f2
	and 003h		;c6f3   ; ...de 0 a 3
L_C6F5:
	dec a			;c6f5   ; baja hasta quedar por debajo de la cuenta de 0xD9F4
	ld hl,0d9f4h		;c6f6
	cp (hl)			;c6f9
	jr nc,L_C6F5		;c6fa
	push af			;c6fc
	ld de,0dc78h		;c6fd   ; 0xDC78: su numero
	ld (de),a			;c700
	xor a			;c701
	inc de			;c702   ; 0xDC79 a cero
	ld (de),a			;c703
	inc de			;c704   ; DE = 0xDC7B
	inc de			;c705
	pop af			;c706
	ld (0d9f4h),a		;c707   ; esa es la entidad activa
	ld a,002h		;c70a   ; y los 5 bytes de su campo 2...
	call 0ac5dh		;c70c   ; y sus 5 bytes
	ld bc,00005h		;c70f   ; ...a 0xDC7B
	ldir		;c712
	ret			;c714
mapa_a_las_tres_pantallas:		; El mapa del editor (0xCA80, 23 filas de 32) copiado tres veces a 0xCF00, cada pantalla 32 bytes mas alla (las filas del mapa de juego son de 0x60)
	ld b,003h		;c715   ; tres pantallas
	ld de,0cf00h		;c717
L_C71A:
	push bc			;c71a
	push de			;c71b
	ld hl,0ca80h		;c71c   ; desde el mapa del editor
	ld b,017h		;c71f   ; 23 filas
L_C721:
	push bc			;c721
	push de			;c722
	ld bc,00020h		;c723   ; de 32 bytes
	ldir		;c726
	pop de			;c728
	ld a,060h		;c729   ; la fila siguiente, 0x60 mas alla
	call 0815bh		;c72b
	pop bc			;c72e
	djnz L_C721		;c72f
	pop hl			;c731   ; la pantalla siguiente
	ld bc,00020h		;c732
	add hl,bc			;c735
	ex de,hl			;c736
	pop bc			;c737
	djnz L_C71A		;c738
	ret			;c73a
estado_14_piramide:		; Estado 14 (F5, CHANGE THE PYRAMID): arriba y abajo cambian el numero (0xDCB0, en BCD, de 01 a 60); RETURN guarda la fase editada en GAMEnn.DAT y la apunta en WORK.DAT; F3 la borra; F1 al menu
	ld a,(0dcb6h)		;c73b   ; con ALREADY CHANGED en pantalla...
	or a			;c73e
	jp nz,quita_el_aviso		;c73f
	bit 5,(hl)		;c742   ; F1: al menu
	jp nz,al_menu		;c744
	bit 7,(hl)		;c747   ; F3: borra la fase editada
	jp nz,borra_la_piramide		;c749
	ld a,007h		;c74c   ; la fila 7: RETURN
	call 00141h		;c74e   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	cpl			;c751
	bit 7,a		;c752
	jr nz,guarda_la_piramide		;c754   ; RETURN: guarda
	ld a,(0d803h)		;c756   ; uno de cada ocho cuadros...
	and 007h		;c759
	ret nz			;c75b
	ld a,(0d809h)		;c75c   ; ...arriba o abajo (0xD809, la entrada sin flanco)
	and 003h		;c75f
	ret z			;c761
	ld b,a			;c762   ; B = la tecla
	ld hl,0dcb0h		;c763   ; el numero, en BCD
	ld a,(hl)			;c766
	add a,001h		;c767   ; + 1...
	daa			;c769
	bit 1,b		;c76a   ; ...o, con abajo, - 1
	jr z,L_C771		;c76c
	sub 002h		;c76e
	daa			;c770
L_C771:
	or a			;c771   ; de 00 pasa a 60
	jr nz,L_C776		;c772
	ld a,060h		;c774
L_C776:
	cp 061h		;c776   ; y de 61 a 01
	jr nz,L_C77C		;c778
	ld a,001h		;c77a
L_C77C:
	ld (hl),a			;c77c
	call bcd_a_binario		;c77d   ; en binario y en letras
	ld hl,039cfh		;c780   ; las dos cifras en VRAM 0x39CF
	ld de,0dcb2h		;c783
	ld bc,00002h		;c786
	call 086b1h		;c789
	ret			;c78c
guarda_la_piramide:		; RETURN: monta la fase (mapa a las tres pantallas, la puerta de 0xC8BD, los elementos del estado 9) y, si GAMEnn.DAT no esta, la escribe (0x900 bytes del mapa y 0x100 de elementos) y anade nn a WORK.DAT; si ya esta, ALREADY CHANGED
	call mapa_a_las_tres_pantallas		;c78d   ; el mapa a las tres pantallas
	call puerta_de_la_fase		;c790   ; la puerta de esa fase
	call L_BEF0		;c793   ; los elementos (el estado 9)...
	dec (hl)			;c796   ; ...sin pasar de estado
	call nombre_gamenn		;c797   ; GAMEnn.DAT
	call 0963dh		;c79a   ; ya esta: ALREADY CHANGED
	jr nz,ya_cambiada		;c79d
	call nombre_gamenn		;c79f   ; otra vez el nombre...
	call 09648h		;c7a2   ; crea el fichero
	call 09601h		;c7a5   ; registros de un byte, desde el 0
	ld hl,00000h		;c7a8   ; desde el byte 0
	call 09630h		;c7ab
	ld de,0cf00h		;c7ae   ; el mapa (0xCF00)...
	ld c,01ah		;c7b1   ; la zona de transferencia en 0xCF00
	call 0f37dh		;c7b3
	ld hl,00900h		;c7b6   ; ...0x900 bytes
	call 09672h		;c7b9
	ld de,0cd83h		;c7bc   ; los elementos (0xCD83)...
	ld c,01ah		;c7bf
	call 0f37dh		;c7c1
	ld hl,00100h		;c7c4   ; ...0x100 bytes
	call 09672h		;c7c7
	call 09656h		;c7ca   ; cierra
	call lee_work		;c7cd   ; la lista de WORK.DAT
	ld hl,0dd4ch		;c7d0
busca_el_final:		; El 0xFF del final de la lista
	inc hl			;c7d3
	ld a,(hl)			;c7d4
	inc a			;c7d5
	jr nz,busca_el_final		;c7d6
	ld a,(0dcb1h)		;c7d8   ; el numero de la fase...
	ld (hl),a			;c7db
	inc hl			;c7dc
	ld (hl),0ffh		;c7dd   ; ...y otro 0xFF
	call escribe_work		;c7df   ; WORK.DAT reescrito
	ret			;c7e2
ya_cambiada:		; "ALREADY CHANGED" (0xC92E) y 0xDCB6 = 0xFF
	ld de,0c92eh		;c7e3
	call 0819fh		;c7e6
	ld a,0ffh		;c7e9
	ld (0dcb6h),a		;c7eb
	ret			;c7ee
quita_el_aviso:		; Con F2, borra el aviso (32 nombres desde VRAM 0x3A00) y 0xDCB6 a cero
	bit 6,(hl)		;c7ef   ; F2?
	ret z			;c7f1
	ld hl,03a00h		;c7f2
	ld bc,00020h		;c7f5
	xor a			;c7f8
	ld (0dcb6h),a		;c7f9
	call 0869ch		;c7fc
	ret			;c7ff
borra_la_piramide:		; F3: borra GAMEnn.DAT (BDOS 0x13) y saca nn de la lista de WORK.DAT
	call nombre_gamenn		;c800   ; GAMEnn.DAT
	ld de,0dd28h		;c803
	ld c,013h		;c806   ; BDOS 0x13: borrar
	call 0f37dh		;c808
	call lee_work		;c80b   ; la lista de WORK.DAT
	ld hl,0dd4dh		;c80e
busca_en_la_lista:		; Busca nn en la lista de 0xDD4D y corre lo que sigue un byte hacia atras
	ld a,(hl)			;c811
	ld c,a			;c812
	inc hl			;c813
	inc a			;c814   ; 0xFF: no esta
	jr z,reescribe_work		;c815
	ld a,(0dcb1h)		;c817   ; la fase?
	cp c			;c81a
	jr nz,busca_en_la_lista		;c81b
	ld d,h			;c81d   ; si: todo lo de detras, un byte atras
	ld e,l			;c81e
	dec de			;c81f
	ld bc,00040h		;c820
	ldir		;c823
reescribe_work:		; WORK.DAT reescrito
	call escribe_work		;c825   ; y cierra
	ret			;c828
nombre_gamenn:		; "GAME01  DAT" (0xC918) en el FCB de 0xDD28, con las dos cifras de 0xDCB2 (+ 0x20). La entrada 4 de la tabla (jp 0xC83F, la direccion de GAME.USR) cae en su penultima instruccion
	ld hl,0c918h		;c829   ; "GAME01  DAT"...
	ld de,0dd28h		;c82c
	call 095eah		;c82f   ; prepara_fcb de KING.USR
	ld hl,0dd2dh		;c832   ; las dos cifras
	ld de,0dcb2h		;c835
	ld a,(de)			;c838
	add a,020h		;c839
	ld (hl),a			;c83b
	inc hl			;c83c
	inc de			;c83d
	ld a,(de)			;c83e
L_C83F:
	add a,020h		;c83f
	ld (hl),a			;c841
	ret			;c842
bcd_a_binario:		; 0xDCB1 = el numero de 0xDCB0 (BCD) en binario, y sus dos cifras en letras (ASCII - 0x20) en 0xDCB2 y 0xDCB3
	ld hl,0dcb0h		;c843
	ld a,(hl)			;c846   ; A = el BCD
	inc hl			;c847
	ld (hl),a			;c848
	xor a			;c849   ; las decenas (rld)...
	rld		;c84a
	add a,a			;c84c   ; ...x 10...
	ld b,a			;c84d
	add a,a			;c84e
	add a,a			;c84f
	add a,b			;c850
	ld b,a			;c851
	xor a			;c852   ; ...mas las unidades
	rld		;c853
	add a,b			;c855
	ld (hl),a			;c856   ; en 0xDCB1
	dec hl			;c857
	ld de,0dcb3h		;c858   ; y las dos cifras
	ld a,(hl)			;c85b
	call cifra_en_letra		;c85c
	ld a,(hl)			;c85f
	rrca			;c860
	rrca			;c861
	rrca			;c862
	rrca			;c863
cifra_en_letra:		; El nibble bajo de A como letra (0x10 + n, o + 7 de la A en adelante) en (DE), y DE - 1
	and 00fh		;c864
	ld b,010h		;c866
	cp 00ah		;c868
	jr c,L_C86E		;c86a
	add a,007h		;c86c
L_C86E:
	add a,b			;c86e
	ld (de),a			;c86f
	dec de			;c870
	ret			;c871
lee_work:		; WORK.DAT (0xC923) abierto y sus 0x40 bytes, desde el 7 (tras su cabecera BLOAD), en 0xDD4D
	ld hl,0c923h		;c872
	ld de,0dd28h		;c875
	call 095eah		;c878
	call 0963dh		;c87b   ; abre
	call 09601h		;c87e
	ld hl,00007h		;c881   ; desde el byte 7
	call 09630h		;c884
	ld de,0dd4dh		;c887   ; a 0xDD4D
	ld c,01ah		;c88a
	call 0f37dh		;c88c
	ld hl,00040h		;c88f   ; 0x40 bytes
	call 09664h		;c892
	ret			;c895
escribe_work:		; WORK.DAT creado de nuevo y los 0x40 bytes de 0xDD4D escritos desde el byte 7; cierra
	ld hl,0c923h		;c896
	ld de,0dd28h		;c899
	call 095eah		;c89c
	call 09648h		;c89f   ; crea
	call 09601h		;c8a2
	ld hl,00007h		;c8a5
	call 09630h		;c8a8
	ld de,0dd4dh		;c8ab   ; desde 0xDD4D
	ld c,01ah		;c8ae
	call 0f37dh		;c8b0
	ld hl,00040h		;c8b3   ; 0x40 bytes
	call 09672h		;c8b6
	call 09656h		;c8b9
	ret			;c8bc
puerta_de_la_fase:		; La salida de la fase 0xDCB1 en el juego: de las cuatro entradas de la fase original (DATA1 hasta la 29, DATA2 desde la 30) la que lleva a la fase siguiente (su byte 3 = fase + 1); sus bytes 3 y 4 en 0xDCB4. Sin ninguna, o en la 60, 0x01 0x08
	ld a,(0dcb1h)		;c8bd   ; la fase
	cp 03ch		;c8c0   ; la 60: la de por defecto
	jr z,puerta_por_defecto		;c8c2
	cp 01eh		;c8c4   ; de la 30 en adelante...
	push af			;c8c6
	ld hl,0dd03h		;c8c7   ; ...el FCB de DATA2
	jr nc,L_C8CF		;c8ca
	ld hl,0dcdeh		;c8cc   ; ...o el de DATA1
L_C8CF:
	call 095feh		;c8cf   ; en uso
	pop af			;c8d2
	jr c,L_C8D7		;c8d3
	sub 01dh		;c8d5   ; en DATA2, restando 29
L_C8D7:
	dec a			;c8d7   ; (fase - 1) x 4 + 2...
	ld l,a			;c8d8
	ld h,000h		;c8d9
	add hl,hl			;c8db
	add hl,hl			;c8dc
	inc hl			;c8dd
	inc hl			;c8de
	call 096b5h		;c8df   ; ...la palabra que dice donde esta la fase
	inc hl			;c8e2   ; sus entradas, tres bytes mas alla
	inc hl			;c8e3
	inc hl			;c8e4
	ld b,004h		;c8e5   ; cuatro entradas
L_C8E7:
	call 096aah		;c8e7   ; su primer byte: 0xFF, no hay
	inc a			;c8ea
	call nz,mira_la_entrada		;c8eb
	ld de,00005h		;c8ee   ; de 5 en 5 bytes
	add hl,de			;c8f1
	djnz L_C8E7		;c8f2
puerta_por_defecto:		; 0x01, 0x08
	ld de,00108h		;c8f4
guarda_la_puerta:		; 0xDCB4 = D, 0xDCB5 = E
	ld hl,0dcb4h		;c8f7
	ld (hl),d			;c8fa
	inc hl			;c8fb
	ld (hl),e			;c8fc
	ret			;c8fd
mira_la_entrada:		; Si el byte 3 de la entrada es la fase + 1: DE = ese byte y el 4, y sale de puerta_de_la_fase
	push hl			;c8fe
	inc hl			;c8ff
	inc hl			;c900
	inc hl			;c901
	call 096aah		;c902   ; el byte 3
	ld d,a			;c905
	ld a,(0dcb1h)		;c906   ; la fase + 1?
	inc a			;c909
	cp d			;c90a
	jr nz,L_C916		;c90b
	inc hl			;c90d
	call 096aah		;c90e   ; el byte 4
	ld e,a			;c911
	pop hl			;c912   ; sale de las dos rutinas
	pop hl			;c913
	jr guarda_la_puerta		;c914
L_C916:
	pop hl			;c916
	ret			;c917

; ----------------------------------------------------------------------
; DATOS nombre_game01: "GAME01  DAT": el nombre de las fases editadas
;   (nombre_gamenn cambia las cifras)
;   0xc918..0xc923  (11 bytes)
DATA_nombre_game01:
	defb 047h,041h,04dh,045h,030h,031h,020h,020h,044h,041h,054h	; c918  GAME01  DAT

; ----------------------------------------------------------------------
; DATOS nombre_work: "WORK    DAT": la lista de las fases editadas
;   0xc923..0xc92e  (11 bytes)
DATA_nombre_work:
	defb 057h,04fh,052h,04bh,020h,020h,020h,020h,044h,041h,054h	; c923  WORK    DAT

; ----------------------------------------------------------------------
; DATOS guion_already_changed: Guion de texto con direccion (VRAM 0x3A08):
;   "ALREADY CHANGED" (ASCII - 0x20, 0xFF acaba), y el ultimo byte del fichero
;   0xc92e..0xc941  (19 bytes)
DATA_guion_already_changed:
	defb 008h,03ah,021h,02ch,032h,025h,021h,024h,039h,000h,023h,028h,021h,02eh,027h,025h	; c92e  .:!,2%!$9.#(!.'%
	defb 024h,0ffh,03eh	; c93e

; ----------------------------------------------------------------------
; DATOS fuera_del_fichero: Fuera del fichero (4.123 bytes en la FAT): el resto
;   de sus sectores en el disco, con restos de otros datos (CRYSTAL BALL, NILE
;   RIVER, KING SHIP, YOSHITAKA ITOH, KEYWORD: los textos de la cola de
;   KING.USR)
;   0xc941..0xcd26  (997 bytes)
DATA_fuera_del_fichero:
	defb 0a8h,039h,0cdh,0b1h,086h,03eh,007h,0cdh,041h,001h,0cbh,07fh,020h,0cfh,011h,030h	; c941  .9...>..A... ..0
	defb 0ceh,0cdh,0a8h,0cdh,020h,01bh,021h,010h,001h,022h,055h,0d8h,0cdh,0bbh,0abh,03eh	; c951  .... .!.."U....>
	defb 002h,032h,057h,0d8h,03eh,001h,032h,00dh,0d8h,021h,080h,0dch,0cbh,0beh,0c3h,0bfh	; c961  .2W.>.2..!......
	defb 0cch,011h,040h,0ceh,0cdh,0a8h,0cdh,020h,008h,021h,01fh,004h,022h,055h,0d8h,018h	; c971  ..@.... .!.."U..
	defb 0dbh,011h,050h,0ceh,0cdh,0a8h,0cdh,020h,008h,021h,02eh,001h,022h,055h,0d8h,018h	; c981  ..P.... .!.."U..
	defb 0cbh,011h,060h,0ceh,0cdh,0a8h,0cdh,020h,0cbh,021h,03ch,001h,022h,055h,0d8h,021h	; c991  ..`.... .!<."U.!
	defb 008h,004h,022h,056h,0d8h,018h,0b5h,021h,092h,0dch,006h,010h,01ah,0beh,0c0h,023h	; c9a1  .."V...!.......#
	defb 013h,010h,0f9h,0c9h,021h,088h,0dch,011h,08ch,0dch,001h,004h,000h,0edh,0b0h,021h	; c9b1  ....!..........!
	defb 02ch,0ceh,011h,088h,0dch,03eh,002h,0f5h,0cdh,041h,001h,02fh,0a6h,012h,023h,013h	; c9c1  ,....>...A./..#.
	defb 0f1h,03ch,0feh,006h,020h,0f1h,001h,000h,004h,021h,088h,0dch,01ah,02fh,0a6h,020h	; c9d1  .<.. ....!.../.
	defb 006h,023h,013h,00ch,010h,0f6h,0c9h,057h,079h,087h,021h,004h,0ceh,0cdh,056h,081h	; c9e1  .#.....Wy.!...V.
	defb 07eh,023h,066h,06fh,07ah,00eh,000h,00fh,038h,003h,00ch,018h,0fah,079h,0cdh,056h	; c9f1  ~#foz...8....y.V
	defb 081h,07eh,0c9h,00ch,0ceh,014h,0ceh,01ch,0ceh,024h,0ceh,000h,000h,000h,000h,000h	; ca01  .~.......$......
	defb 000h,021h,022h,023h,024h,025h,026h,027h,028h,029h,02ah,02bh,02ch,02dh,02eh,02fh	; ca11  .!"#$%&'()*+,-./
	defb 030h,031h,032h,033h,034h,035h,036h,037h,038h,039h,03ah,0c0h,0ffh,0ffh,0ffh,023h	; ca21  0123456789:....#
	defb 032h,039h,033h,034h,021h,02ch,000h,022h,021h,02ch,02ch,000h,000h,000h,000h,02eh	; ca31  2934!,."!,,.....
	defb 029h,02ch,025h,000h,032h,029h,036h,025h,032h,000h,000h,000h,000h,000h,000h,02bh	; ca41  ),%.2)6%2......+
	defb 029h,02eh,027h,000h,033h,028h,029h,030h,000h,000h,000h,000h,000h,000h,000h,039h	; ca51  ).'.3()0.......9
	defb 02fh,033h,028h,029h,034h,021h,02bh,021h,000h,029h,034h,02fh,028h,000h,000h,000h	; ca61  /3()4!+!.)4/(...
	defb 000h,001h,000h,02bh,025h,039h,037h,02fh,032h,024h,000h,01ch,000h,000h,000h,000h	; ca71  ...+%97/2$......
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ca81  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ca91  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; caa1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; cab1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; cac1  ................
	defb 000h,000h,000h,000h,000h,000h,0ffh,001h,001h,001h,001h,001h,001h,001h,001h,001h	; cad1  ................
	defb 001h,001h,001h,001h,001h,0bfh,0c2h,0c6h,0c6h,0c1h,0c2h,0c6h,0c6h,0c1h,0c2h,0c6h	; cae1  ................
	defb 0c6h,0c1h,0c0h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h	; caf1  ................
	defb 001h,0c8h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h	; cb01  ................
	defb 001h,0c8h,001h,001h,001h,001h,001h,0c3h,0c6h,0c1h,0c2h,0c6h,0c6h,0c1h,0c2h,0c6h	; cb11  ................
	defb 0c6h,0c1h,0c0h,001h,001h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; cb21  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; cb31  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; cb41  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; cb51  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; cb61  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; cb71  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; cb81  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; cb91  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; cba1  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; cbb1  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; cbc1  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; cbd1  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; cbe1  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; cbf1  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; cc01  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; cc11  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; cc21  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; cc31  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; cc41  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; cc51  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; cc61  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; cc71  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; cc81  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; cc91  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; cca1  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; ccb1  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; ccc1  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; ccd1  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; cce1  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; ccf1  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; cd01  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; cd11  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h	; cd21
