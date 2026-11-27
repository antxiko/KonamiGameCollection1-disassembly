; ==========================================================================
; Konami Game Collection - vol1_d2 - game (se ejecuta en 0xB926)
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
L_B93D:	equ 0x0b93d

; ----------------------------------------------------------------------
; DATOS cabecera_bload: La cabecera de BLOAD: 0xFE, inicio 0xB92D, fin 0xCED7,
;   ejecucion 0xB92D. KING.USR carga GAME.USR alli encima de su propia cola
;   (carga_la_fase, 0xB94B) para volver del editor al juego.
;   0xb926..0xb92d  (7 bytes)
DATA_cabecera_bload:
	defb 0feh,02dh,0b9h,0d7h,0ceh,02dh,0b9h	; b926

; ======================================================================
; CODIGO 0xb92d..0xbb6f  (578 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; -----  La parte del juego (0xB92D-0xCED7): la misma que GAME.USR; EDIT.USR la sustituye en el editor  -----
; ----------------------------------------------------------------------
tabla_del_juego:		; siete saltos que llama el resto de KING.USR; EDIT.USR trae en el mismo sitio los suyos (diez)
	jp copia_filas		;b92d   ; 0: a 0xBD5B
L_B930:
	jp carga_la_fase		;b930   ; 1: cargar la fase (0xB94B)
L_B933:
	jp pinta_el_mapa		;b933   ; 2: a 0xBBFB
L_B936:
	jp anima_el_mapa		;b936   ; 3: a 0xBC6C
L_B939:
	jp secuencia_4		;b939   ; 4: a 0xC83F
L_B93C:
	jp L_C41D		;b93c   ; 5: a 0xC41D
L_B93F:
	jp entrada_de_claves		;b93f   ; 6: a 0xCCD1
L_B942:
	or b			;b942
	jr nz,$-6		;b943
L_B945:
	ld de,03800h		;b945
L_B948:
	ld hl,08400h		;b948
carga_la_fase:		; borra la RAM de la sala (0xD930-0xDC7F) y carga la fase de 0xD855: de su GAMEnn.DAT si esta en la lista de WORK.DAT (fases editadas), si no de DATA1 o DATA2
	call 0aa55h		;b94b   ; a columna_decorativa de KING.USR: Dibuja 5 veces el mismo guion de 9 bytes en VRAM, 8 pixeles mas abajo...
	xor a			;b94e   ; 0xD85E a cero
	ld (0d85eh),a		;b94f
	ld hl,0d930h		;b952   ; 0xD930-0xDC7F...
	ld de,0d931h		;b955
	ld bc,0034fh		;b958
	ld (hl),a			;b95b   ; ...a cero
	ldir		;b95c
	inc a			;b95e   ; 0xD853 = 1
	ld (0d853h),a		;b95f
	call 08549h		;b962   ; los sprites fuera
	ld hl,0bb85h		;b965   ; el nombre "WORK    DAT"
	ld de,0dd28h		;b968   ; en el FCB de 0xDD28
	call 095eah		;b96b   ; a prepara_fcb de KING.USR: 0xDCB7 = el FCB (DE)
	call 0963dh		;b96e   ; abre WORK.DAT
	call 09601h		;b971   ; a registros_de_un_byte de KING.USR: en el FCB en uso
	ld hl,00007h		;b974   ; desde el byte 7: tras su cabecera BLOAD
	call 09630h		;b977   ; a pon_registro de KING.USR: el registro aleatorio del FCB en uso = HL (desde donde se lee)
	ld de,0dd4dh		;b97a   ; a 0xDD4D...
	ld c,01ah		;b97d
	call 0f37dh		;b97f   ; el BDOS
	ld hl,00040h		;b982   ; ...0x40 bytes: la lista de las fases editadas
	call 09664h		;b985   ; a lee_bloque de KING.USR: BDOS 0x27, HL registros del FCB en uso
	call 09656h		;b988   ; a cierra de KING.USR: BDOS 0x10 con el FCB en uso
	ld b,040h		;b98b   ; hasta 64 numeros
	ld hl,0dd4dh		;b98d
L_B990:
	ld a,(hl)			;b990   ; 0xFF: fin de la lista
	inc a			;b991
	jr z,L_B99E		;b992
	ld a,(0d855h)		;b994   ; la fase actual...
	cp (hl)			;b997   ; ...esta en la lista?
	jp z,carga_fase_editada		;b998   ; si: de su GAMEnn.DAT
	inc hl			;b99b
	djnz L_B990		;b99c
L_B99E:
	call 095bah		;b99e   ; de DATA1/DATA2: HL = las dos palabras de su entrada (DE = donde empieza)
	ld b,003h		;b9a1   ; tres pantallas
	ld ix,0cf00h		;b9a3   ; el mapa en 0xCF00
L_B9A7:
	push bc			;b9a7   ; una pantalla: guarda la cuenta, el puntero de la entrada y el destino
	push de			;b9a8
	push ix		;b9a9
	push ix		;b9ab
	ex de,hl			;b9ad   ; HL = el puntero de la entrada
	call 096aah		;b9ae   ; A = el byte de esta pantalla en la entrada
	ex de,hl			;b9b1
	pop ix		;b9b2   ; IX = el destino de esta pantalla
	or a			;b9b4   ; 0: esa pantalla no esta
	jr z,L_B9CD		;b9b5
	push ix		;b9b7   ; DE = IX: su sitio en el mapa
	pop de			;b9b9
	ld b,017h		;b9ba   ; 23 filas
L_B9BC:
	push bc			;b9bc   ; una fila
	push de			;b9bd
	ld bc,00020h		;b9be   ; de 32 bytes
	call 096cdh		;b9c1   ; 32 bytes del fichero a DE
	pop de			;b9c4
	ld a,060h		;b9c5   ; la fila siguiente, 0x60 mas alla (las tres pantallas van entrelazadas)
	call 0815bh		;b9c7   ; DE += 0x60
	pop bc			;b9ca
	djnz L_B9BC		;b9cb   ; las 23 filas
L_B9CD:
	pop ix		;b9cd
	ld bc,00020h		;b9cf   ; la pantalla siguiente, 32 bytes mas alla
	add ix,bc		;b9d2
	pop de			;b9d4
	pop bc			;b9d5
	inc de			;b9d6   ; el byte siguiente de la entrada
	djnz L_B9A7		;b9d7   ; las tres pantallas
	ld hl,0d9c4h		;b9d9   ; 0xD9C4 = 4: las cuatro entradas de la fase
	ld (hl),004h		;b9dc
	inc hl			;b9de   ; HL = 0xD9C5, la primera entrada
	ex de,hl			;b9df   ; DE = las entradas; HL vuelve a ser la posicion en el fichero
lee_los_elementos:		; lo que sigue al mapa en el fichero: las 4 entradas (6 bytes cada una, 0xD9C5), los bloques de 0xD94E, las entidades de 9 bytes (cuenta en 0xD9F3, lista en 0xD9F5), los de 0xDA87, la otra lista de entidades, las que se recogen (cuenta en 0xDAEF), los bloques que se abren (cuenta en 0xDB41) y los de 0xDC22, cada grupo con su cuenta delante
	ld b,000h		;b9e0   ; las 4 entradas
L_B9E2:
	call 096c2h		;b9e2   ; su primer byte
	inc de			;b9e5   ; DE salta un byte
	call 096c2h		;b9e6   ; y dos mas
	call 096c2h		;b9e9   ; a copia_byte_en de KING.USR: (DE) = el byte HL del fichero
	ld a,(0d856h)		;b9ec   ; la entrada de la fase...
	srl a		;b9ef
	cp 004h		;b9f1
	jr nz,L_B9F6		;b9f3
	dec a			;b9f5
L_B9F6:
	cp b			;b9f6   ; ...la que toca marca 0x10
	ld a,010h		;b9f7
	jr z,L_BA0A		;b9f9
	push bc			;b9fb
	push de			;b9fc
	push hl			;b9fd
	call 0ab80h		;b9fe   ; las demas: segun 0xAB80, 0x00 o 0x80
	ld a,000h		;ba01
	jr z,L_BA07		;ba03
	ld a,080h		;ba05
L_BA07:
	pop hl			;ba07
	pop de			;ba08
	pop bc			;ba09
L_BA0A:
	ld (de),a			;ba0a   ; el byte de la marca
	inc de			;ba0b
	call 096c2h		;ba0c   ; y dos bytes mas del fichero
	call 096c2h		;ba0f   ; a copia_byte_en de KING.USR: (DE) = el byte HL del fichero
	inc b			;ba12   ; la siguiente
	ld a,004h		;ba13
	cp b			;ba15
	jr nz,L_B9E2		;ba16   ; las cuatro
	call 096aah		;ba18   ; la cuenta de 0xD94E
	ld (0d964h),a		;ba1b
	or a			;ba1e
	inc hl			;ba1f   ; HL al byte siguiente del fichero
	jr z,L_BA2D		;ba20
	add a,a			;ba22   ; x 4 bytes cada uno
	add a,a			;ba23
	ld b,000h		;ba24
	ld c,a			;ba26
	ld de,0d94eh		;ba27
	call 096cdh		;ba2a   ; esos bytes a 0xD94E
L_BA2D:
	ld de,0d9f3h		;ba2d   ; las entidades de 9 bytes (0xD9F3): la cuenta...
	call 096aah		;ba30   ; a lee_byte_en de KING.USR: A = el byte HL del fichero en uso
	call 096c2h		;ba33   ; la cuenta tambien va a 0xD9F3
	inc de			;ba36
	ld b,a			;ba37   ; B = cuantas
L_BA38:
	push bc			;ba38   ; una: estado 1 y sus datos
	call 096c2h		;ba39   ; su byte 0
	ld a,001h		;ba3c
	ld (de),a			;ba3e
	inc de			;ba3f
	call 096c2h		;ba40   ; el siguiente
	inc de			;ba43
	call 096c2h		;ba44   ; a copia_byte_en de KING.USR: (DE) = el byte HL del fichero
	call 096c2h		;ba47   ; a copia_byte_en de KING.USR: (DE) = el byte HL del fichero
	inc de			;ba4a   ; tres bytes de hueco: 9 por entidad
	inc de			;ba4b
	inc de			;ba4c
	pop bc			;ba4d
	djnz L_BA38		;ba4e   ; todas
	push hl			;ba50   ; y se colocan
	xor a			;ba51
	ld (0d9f4h),a		;ba52
L_BA55:
	ld a,002h		;ba55   ; la entidad 0xD9F4...
	call 0ac5dh		;ba57   ; HL = el campo 2 de la entidad
	push hl			;ba5a
	call 0ab80h		;ba5b   ; 0xAB80 decide si se queda
	pop hl			;ba5e
	jr z,L_BA6A		;ba5f   ; ...segun 0xAB80
	ld a,(hl)			;ba61
	and 0f0h		;ba62
	ld (hl),a			;ba64
	inc hl			;ba65
	ld (hl),003h		;ba66
	jr L_BA8F		;ba68
L_BA6A:
	call 09c90h		;ba6a   ; su celda en el mapa
	push hl			;ba6d
	ld bc,0ffa0h		;ba6e   ; tres celdas por encima (una fila: -0x60)...
	add hl,bc			;ba71
	ld a,040h		;ba72   ; ...con los caracteres 0x40, 0x41 y 0x42
	ld (hl),a			;ba74
	ld bc,0005fh		;ba75   ; la fila siguiente, una celda a la izquierda (0x60 - 1)
	add hl,bc			;ba78
	inc a			;ba79
	ld (hl),a			;ba7a
	inc hl			;ba7b   ; dos celdas a la derecha
	inc hl			;ba7c
	inc a			;ba7d
	ld (hl),a			;ba7e
	xor a			;ba7f
	call 0ac5dh		;ba80   ; y la de su sitio, segun su campo 0
	srl a		;ba83
	srl a		;ba85
	srl a		;ba87
	srl a		;ba89
	add a,040h		;ba8b
	pop hl			;ba8d
	ld (hl),a			;ba8e
L_BA8F:
	ld hl,0d9f4h		;ba8f   ; la siguiente
	inc (hl)			;ba92
	ld a,(hl)			;ba93
	dec hl			;ba94
	cp (hl)			;ba95
	jr nz,L_BA55		;ba96   ; hasta la cuenta de 0xD9F3
	pop hl			;ba98
	ld de,0da87h		;ba99   ; los de 0xDA87: la cuenta
	call 096aah		;ba9c   ; A = la cuenta
	push af			;ba9f
	call 096c2h		;baa0   ; que tambien se copia a 0xDA87
	pop af			;baa3
	or a			;baa4
	jr z,L_BABD		;baa5
	ld b,a			;baa7
L_BAA8:
	push bc			;baa8   ; una entrada de 0xDA87
	inc de			;baa9   ; dos bytes que no se leen
	inc de			;baaa
	call 096c2h		;baab   ; tres del fichero
	inc de			;baae
	call 096c2h		;baaf   ; a copia_byte_en de KING.USR: (DE) = el byte HL del fichero
	call 096c2h		;bab2   ; a copia_byte_en de KING.USR: (DE) = el byte HL del fichero
	ld a,00bh		;bab5   ; y 11 de hueco: 16 por entrada
	call 0815bh		;bab7   ; a suma_a_de de KING.USR: El mismo truco que suma_a_hl pero sobre DE, para cuando el puntero a...
	pop bc			;baba
	djnz L_BAA8		;babb
L_BABD:
	ld de,0daefh		;babd   ; la otra lista, las entidades que se recogen (0xDAEF): la cuenta
	call 096aah		;bac0   ; a lee_byte_en de KING.USR: A = el byte HL del fichero en uso
	push af			;bac3
	call 096c2h		;bac4   ; la cuenta tambien a 0xDAEF
	pop af			;bac7
	and a			;bac8
	jr z,L_BAF6		;bac9
	ld b,a			;bacb
L_BACC:
	push bc			;bacc   ; cada una: estado 1 y sus datos
	ld a,001h		;bacd
	ld (de),a			;bacf
	inc de			;bad0
	call 096c2h		;bad1   ; sus tres bytes
	inc de			;bad4
	call 096c2h		;bad5   ; a copia_byte_en de KING.USR: (DE) = el byte HL del fichero
	call 096c2h		;bad8   ; a copia_byte_en de KING.USR: (DE) = el byte HL del fichero
	pop bc			;badb
	djnz L_BACC		;badc   ; todas
	push hl			;bade
	ld hl,0daefh		;badf   ; y en el mapa, su celda a 0x80
	ld b,(hl)			;bae2
	inc hl			;bae3
	inc hl			;bae4   ; B = la cuenta; HL = la primera, dos bytes mas alla
L_BAE5:
	push bc			;bae5   ; cada una de la otra lista
	push hl			;bae6
	call 09c90h		;bae7   ; su celda...
	ld (hl),080h		;baea   ; ...a 0x80
	pop hl			;baec
	ld a,005h		;baed
	call 08156h		;baef   ; HL += 5: la siguiente
	pop bc			;baf2
	djnz L_BAE5		;baf3
	pop hl			;baf5
L_BAF6:
	call 096aah		;baf6   ; los bloques que se abren (0xDB41): la cuenta
	inc hl			;baf9   ; HL al byte siguiente del fichero
	ld de,0db41h		;bafa
	ld (de),a			;bafd   ; la cuenta a 0xDB41
	or a			;bafe
	jr z,L_BB2C		;baff   ; ninguno: a los de 0xDC22
	inc de			;bb01   ; DE = el primero, tras la cuenta
	ld b,a			;bb02   ; B = cuantos
L_BB03:
	push bc			;bb03   ; cada uno, 2 + 3 bytes
	call 096c2h		;bb04   ; dos bytes...
	call 096c2h		;bb07   ; a copia_byte_en de KING.USR: (DE) = el byte HL del fichero
	inc de			;bb0a   ; ...un hueco...
	ld bc,00003h		;bb0b   ; ...y tres seguidos
	call 096cdh		;bb0e   ; a lee_bytes_en de KING.USR: lee BC bytes desde el byte HL del fichero a DE
	inc de			;bb11   ; y otro hueco: 7 por bloque
	pop bc			;bb12
	djnz L_BB03		;bb13   ; todos
	push hl			;bb15   ; guarda la posicion en el fichero
	ld ix,0db42h		;bb16   ; y se estampan en el mapa
L_BB1A:
	call 0b067h		;bb1a   ; estampa un bloque
	ld de,00007h		;bb1d   ; el siguiente, 7 bytes mas alla
	add ix,de		;bb20
	ld hl,0db40h		;bb22   ; la cuenta de los estampados (0xDB40)...
	inc (hl)			;bb25
	ld a,(hl)			;bb26
	inc hl			;bb27
	cp (hl)			;bb28   ; ...hasta la de 0xDB41
	jr nz,L_BB1A		;bb29
	pop hl			;bb2b   ; HL vuelve a ser la posicion en el fichero
L_BB2C:
	ld de,0dc22h		;bb2c   ; los de 0xDC22: la cuenta
	call 096aah		;bb2f   ; A = la cuenta...
	call 096c2h		;bb32   ; ...que tambien se copia
	or a			;bb35
	jr z,L_BB48		;bb36   ; ninguno: se acaba
	ld b,a			;bb38   ; B = cuantos
L_BB39:
	push bc			;bb39   ; cada uno, 3 bytes
	inc de			;bb3a   ; un hueco y un byte del fichero
	call 096c2h		;bb3b   ; a copia_byte_en de KING.USR: (DE) = el byte HL del fichero
	inc de			;bb3e   ; otro hueco y dos bytes
	call 096c2h		;bb3f   ; a copia_byte_en de KING.USR: (DE) = el byte HL del fichero
	call 096c2h		;bb42   ; a copia_byte_en de KING.USR: (DE) = el byte HL del fichero
	pop bc			;bb45
	djnz L_BB39		;bb46   ; todos
L_BB48:
	nop			;bb48
	ld a,(0d803h)		;bb49   ; una entidad de la lista de 9 bytes al azar (0xD803 + H, entre las que hay)
	add a,h			;bb4c
	and 003h		;bb4d
L_BB4F:
	dec a			;bb4f   ; baja hasta quedar por debajo de la cuenta de 0xD9F4
	ld hl,0d9f4h		;bb50
	cp (hl)			;bb53
	jr nc,L_BB4F		;bb54
	push af			;bb56
	ld de,0dc78h		;bb57   ; 0xDC78: su numero
	ld (de),a			;bb5a
	xor a			;bb5b   ; 0xDC79 a cero
	inc de			;bb5c
	ld (de),a			;bb5d
	inc de			;bb5e   ; DE = 0xDC7B
	inc de			;bb5f
	pop af			;bb60
	ld (0d9f4h),a		;bb61   ; esa es la entidad activa
	ld a,002h		;bb64
	call 0ac5dh		;bb66   ; y sus 5 bytes
	ld bc,00005h		;bb69
	ldir		;bb6c   ; a 0xDC7B
	ret			;bb6e

; ----------------------------------------------------------------------
; DATOS ocho_bytes_bb6f: 00 00 00 0E 00 00 04 06; ninguna instruccion trazada
;   los lee.
;   0xbb6f..0xbb77  (8 bytes)
DATA_ocho_bytes_bb6f:
	defb 000h,000h,000h,00eh,000h,000h,004h,006h	; bb6f  ........

; ======================================================================
; CODIGO 0xbb77..0xbb85  (14 bytes)
; ======================================================================


rellena_el_mapa:		; 0xCF60-0xD7FF a 0x14 (la celda vacia)
	ld hl,0cf60h		;bb77   ; 0xCF60...
	ld de,0cf61h		;bb7a
	ld bc,0089fh		;bb7d   ; ...0x89F bytes...
	ld (hl),014h		;bb80   ; ...a 0x14
	ldir		;bb82
	ret			;bb84

; ----------------------------------------------------------------------
; DATOS nombre_work: "WORK    DAT"
;   0xbb85..0xbb90  (11 bytes)
DATA_nombre_work:
	defb 057h,04fh,052h,04bh,020h,020h,020h,020h,044h,041h,054h	; bb85  WORK    DAT

; ======================================================================
; CODIGO 0xbb90..0xbbf0  (96 bytes)
; ======================================================================


carga_fase_editada:		; la fase de 0xD855 desde su GAMEnn.DAT: el mapa (0x900 bytes) en 0xCF00 y luego lo mismo que en DATA1/DATA2 (lee_los_elementos)
	ld hl,0d855h		;bb90   ; la fase...
	ld a,(hl)			;bb93
	dec hl			;bb94   ; ...tambien en 0xD854
	ld (hl),a			;bb95
	call nombre_gamenn		;bb96   ; el nombre GAMEnn.DAT
	call 0963dh		;bb99   ; abre
	jp z,095a3h		;bb9c   ; no esta: reinicia
	call nombre_gamenn		;bb9f   ; otra vez el nombre...
	call 0963dh		;bba2   ; ...y se abre de verdad
	call 09601h		;bba5   ; registros de un byte
	ld hl,00000h		;bba8   ; desde el byte 0
	call 09630h		;bbab   ; a pon_registro de KING.USR: el registro aleatorio del FCB en uso = HL (desde donde se lee)
	ld de,0cf00h		;bbae   ; el mapa en 0xCF00
	ld c,01ah		;bbb1   ; la zona de transferencia en 0xCF00
	call 0f37dh		;bbb3   ; el BDOS
	ld hl,00900h		;bbb6   ; 0x900 bytes
	push hl			;bbb9   ; HL = 0x900, la posicion tras el mapa (se guarda)
	call 09664h		;bbba   ; a lee_bloque de KING.USR: BDOS 0x27, HL registros del FCB en uso
	ld de,0d9c4h		;bbbd   ; 0xD9C4 = 4...
	ld a,004h		;bbc0
	ld (de),a			;bbc2
	inc de			;bbc3
	ld c,01ah		;bbc4   ; ...y lo demas detras
	call 0f37dh		;bbc6   ; el BDOS
	pop hl			;bbc9
	call lee_los_elementos		;bbca   ; lee_los_elementos
	call 09656h		;bbcd   ; y cierra
	ret			;bbd0
nombre_gamenn:		; pone en el FCB de 0xDD28 el nombre "GAMEnn  DAT" con nn = la fase de 0xD855 en decimal
	ld hl,0bbf0h		;bbd1   ; "GAME01  DAT"...
	ld de,0dd28h		;bbd4
	call 095eah		;bbd7   ; a prepara_fcb de KING.USR: 0xDCB7 = el FCB (DE)
	ld hl,0dd2dh		;bbda   ; ...y sus dos cifras
	ld a,(0d855h)		;bbdd   ; la fase
	call 0856ch		;bbe0   ; a BCD
	call 08685h		;bbe3   ; decenas y unidades
	ld a,030h		;bbe6   ; la primera cifra en ASCII
	add a,b			;bbe8
	ld (hl),a			;bbe9
	inc hl			;bbea
	ld a,030h		;bbeb   ; la segunda
	add a,c			;bbed
	ld (hl),a			;bbee
	ret			;bbef

; ----------------------------------------------------------------------
; DATOS nombre_gamenn: "GAME01  DAT": las cifras las cambia nombre_gamenn
;   0xbbf0..0xbbfb  (11 bytes)
DATA_nombre_gamenn:
	defb 047h,041h,04dh,045h,030h,031h,020h,020h,044h,041h,054h	; bbf0  GAME01  DAT

; ======================================================================
; CODIGO 0xbbfb..0xbcfc  (257 bytes)
; ======================================================================


pinta_el_mapa:		; la pantalla entre fases: dos guiones en los tres tercios (0xBD6A en 0x25F8 y 0xBEAB en 0x05F8), otro (0xBEE0), el efecto 0x9C, el dibujo del grupo de la fase de 0xD854 (pinta_el_grupo) y la marca de la fase (pon_la_marca)
	call 08549h		;bbfb   ; a aparca_buffer_de_sprites de KING.USR: Deja en 0xE1 (-31) la Y de las 32 entradas del buffer de sprites de...
	ld de,0bd6ah		;bbfe   ; el guion de 0xBD6A...
	ld hl,025f8h		;bc01   ; ...en 0x25F8
	call 086e2h		;bc04   ; a dibuja_guion_x3_tercios de KING.USR: Ejecuta el mismo guion TRES veces, subiendo VRAM +0x800 cada vez
	ld de,0beabh		;bc07   ; el de 0xBEAB...
	ld hl,005f8h		;bc0a   ; ...en 0x05F8
	call 086e2h		;bc0d   ; a dibuja_guion_x3_tercios de KING.USR: Ejecuta el mismo guion TRES veces, subiendo VRAM +0x800 cada vez
	ld de,0bee0h		;bc10   ; y el de 0xBEE0
	call 08705h		;bc13   ; a dibuja_guion_con_direccion de KING.USR: Variante de dibuja_guion que primero lee dos bytes de (DE) como...
	xor a			;bc16   ; 0xD930 y 0xD940 a cero: las cuentas de la animacion
	ld (0d930h),a		;bc17
	ld (0d940h),a		;bc1a
	ld a,09ch		;bc1d   ; el efecto 0x9C
	call 08eb5h		;bc1f   ; a reproduce_efecto de KING.USR: Punto de entrada publico (28 llamadas desde el juego)
	ld a,(0d854h)		;bc22   ; la fase de la que se viene
	call pinta_el_grupo		;bc25
	ld a,(0d857h)		;bc28   ; y la marca en su sitio
	ld de,0c3deh		;bc2b
pon_la_marca:		; la marca de una fase en el mapa: con A, el indice de 0xC3D5 da el desplazamiento en la tabla DE; sus dos bytes mas 0xD8FC/0xD8FD van a 0xD900/0xD901, y el tercero a 0xD902
	ld hl,0c3d5h		;bc2e   ; el desplazamiento de esta fase
	call 08156h		;bc31   ; a suma_a_hl de KING.USR: HL += A con acarreo a H
	ld a,(hl)			;bc34
	call 0815bh		;bc35   ; en la tabla de DE
	ld a,(de)			;bc38
	ld hl,0d8fch		;bc39   ; la base de 0xD8FC...
	ld bc,0d900h		;bc3c   ; ...y el resultado en 0xD900
	add a,(hl)			;bc3f
	ld (bc),a			;bc40
	inc hl			;bc41
	inc de			;bc42
	inc bc			;bc43
	ld a,(de)			;bc44
	add a,(hl)			;bc45
	ld (bc),a			;bc46
	inc de			;bc47
	inc bc			;bc48
	ld a,(de)			;bc49
	ld (bc),a			;bc4a
	ret			;bc4b
marca_de_llegada:		; la marca con la base 0x97/0x73 y la tabla de 0xC3EA (indice 1); despues 0xD8FC = 0xC3
	ld hl,0d8fch		;bc4c   ; la base de la marca...
	push hl			;bc4f
	ld (hl),097h		;bc50   ; ...0x97, 0x73
	inc hl			;bc52
	ld (hl),073h		;bc53
	ld a,001h		;bc55   ; la marca 1 de 0xC3EA
	call L_BC67		;bc57
	pop hl			;bc5a
	ld (hl),0c3h		;bc5b   ; y despues 0xD8FC = 0xC3
	ret			;bc5d
pinta_la_fase_nueva:		; el dibujo del grupo de la fase de 0xD855 y la marca de la de 0xD856 (tabla 0xC3EA)
	ld a,(0d855h)		;bc5e   ; la fase nueva
	call pinta_el_grupo		;bc61
	ld a,(0d856h)		;bc64   ; y su marca
L_BC67:
	ld de,0c3eah		;bc67   ; la tabla de 0xC3EA
	jr pon_la_marca		;bc6a   ; a pon_la_marca
anima_el_mapa:		; un cuadro de la pantalla del mapa: el color de la marca al azar (tabla 0xC355), y la cuenta de 0xD930 lleva el paso de una fase a la otra; en los cambios de grupo (de la 15 a la 16, de la 30 a la 31, de la 45 a la 46) el paso es otro (0xBCE7)
	ld a,(0d803h)		;bc6c   ; un numero al azar...
	and 007h		;bc6f
	ld hl,0c355h		;bc71   ; ...de la tabla de 0xC355
	call 08156h		;bc74   ; a suma_a_hl de KING.USR: HL += A con acarreo a H
	ld a,(hl)			;bc77
	ld (0d8ffh),a		;bc78   ; el color de las dos marcas
	ld (0d903h),a		;bc7b
	call 09754h		;bc7e
	call 097f0h		;bc81
	ld hl,(0d854h)		;bc84   ; la fase de la que se viene (0xD854) y la nueva (0xD855)
	push hl			;bc87
	ld bc,0100fh		;bc88   ; de la 15 a la 16
	or a			;bc8b
	sbc hl,bc		;bc8c
	pop hl			;bc8e
	jr z,paso_de_grupo		;bc8f
	push hl			;bc91
	ld bc,01f1eh		;bc92   ; de la 30 a la 31
	or a			;bc95
	sbc hl,bc		;bc96
	pop hl			;bc98
	jr z,paso_de_grupo		;bc99
	ld bc,02e2dh		;bc9b   ; de la 45 a la 46
	or a			;bc9e
	sbc hl,bc		;bc9f
	jr z,paso_de_grupo		;bca1
	ld hl,0d854h		;bca3   ; cuantas fases se avanzan
	ld a,(hl)			;bca6
	inc hl			;bca7
	sub (hl)			;bca8
	ld hl,0d930h		;bca9   ; la cuenta del paso
	inc (hl)			;bcac
	cp 03bh		;bcad   ; 59 (0x3B): de la fase 60 a la 1
	ld a,(hl)			;bcaf
	jr z,vuelta_al_principio		;bcb0
	cp 058h		;bcb2   ; a los 0x58 cuadros, la fase nueva
	jr z,pinta_la_fase_nueva		;bcb4
	cp 0e0h		;bcb6   ; a los 0xE0, se acaba
	ret nz			;bcb8
	inc a			;bcb9   ; 0xD80D = 0xE1
	ld (0d80dh),a		;bcba
	ret			;bcbd
vuelta_al_principio:		; con 0x3B en 0xD854 - 0xD855: a los 0x58 cuadros la marca de llegada; despues, cuando calla el sonido, 0x80 cuadros mas y a la tarea 0x0A
	cp 058h		;bcbe
	jr z,marca_de_llegada		;bcc0
	ld a,(0d810h)		;bcc2   ; el canal de sonido de 0xD810
	or a			;bcc5
	ret nz			;bcc6   ; aun suena: espera
	ld hl,0d940h		;bcc7   ; la cuenta de 0xD940
	ld a,(hl)			;bcca
	inc (hl)			;bccb
	cp 080h		;bccc
	ret nz			;bcce
	ld hl,0d858h		;bccf   ; 0xD858 + 1...
	inc (hl)			;bcd2
	xor a			;bcd3   ; ...y 0xD859-0xD86A a cero
	inc hl			;bcd4
	ld (hl),a			;bcd5
	ld d,h			;bcd6
	ld e,l			;bcd7
	inc de			;bcd8
	ld bc,00011h		;bcd9
	ld a,c			;bcdc
	ldir		;bcdd
	ld a,00ah		;bcdf   ; la tarea 0x0A
	call 08396h		;bce1
	jp 082deh		;bce4
paso_de_grupo:		; el paso entre dos grupos: a los 0x58 cuadros la fase nueva; a los 0xE0, la tarea 0x0D
	ld hl,0d930h		;bce7
	inc (hl)			;bcea
	ld a,(hl)			;bceb
	cp 058h		;bcec
	jp z,pinta_la_fase_nueva		;bcee
	cp 0e0h		;bcf1
	ret nz			;bcf3
	ld a,00dh		;bcf4   ; la tarea 0x0D
	call 08396h		;bcf6
	jp 082deh		;bcf9

; ----------------------------------------------------------------------
; DATOS felicitacion_suelta: Codigo que el trazado no alcanza: el guion de
;   0xC3F6 (CONGRATULATION) por 0x8705 y dos veces 0x85FA con DE = 0x5000.
;   0xbcfc..0xbd0e  (18 bytes)
DATA_felicitacion_suelta:
	defb 011h,0f6h,0c3h,0cdh,005h,087h,011h,000h,050h,0cdh,0fah,085h,011h,000h,050h,0c3h	; bcfc  ........P.....P.
	defb 0fah,085h	; bd0c

; ======================================================================
; CODIGO 0xbd0e..0xbd6a  (92 bytes)
; ======================================================================


pinta_el_grupo:		; el dibujo del grupo de la fase A (hasta la 15: 0xC005; hasta la 30: 0xC0D5; hasta la 45: 0xC1A5; si no, 0xC275), 13 filas de 16 caracteres en 0x38EC; sus 4 colores (0xC345...) a 0xD904, y la base de las marcas (0xC35D + 2 x (A - 1)) a 0xD8FC con 0xE4
	push af			;bd0e
	cp 010h		;bd0f   ; hasta la 15...
	ld de,0c005h		;bd11
	ld hl,0c345h		;bd14
	jr c,L_BD33		;bd17
	ld de,0c0d5h		;bd19   ; hasta la 30...
	ld hl,0c349h		;bd1c
	cp 01fh		;bd1f
	jr c,L_BD33		;bd21
	ld de,0c1a5h		;bd23   ; hasta la 45...
	ld hl,0c34dh		;bd26
	cp 02eh		;bd29
	jr c,L_BD33		;bd2b
	ld de,0c275h		;bd2d   ; desde la 46
	ld hl,0c351h		;bd30
L_BD33:
	push hl			;bd33
	ld hl,038ech		;bd34   ; en la fila 7, columna 12
	ld bc,00d10h		;bd37   ; 13 filas de 16
	call copia_filas		;bd3a
	pop hl			;bd3d
	ld de,0d904h		;bd3e   ; sus 4 colores a 0xD904
	ld c,004h		;bd41
	ldir		;bd43
	pop af			;bd45
	dec a			;bd46   ; la base de la marca de la fase A
	add a,a			;bd47
	ld de,0c35dh		;bd48
	call 0815bh		;bd4b   ; a suma_a_de de KING.USR: El mismo truco que suma_a_hl pero sobre DE, para cuando el puntero a...
	ld hl,0d8fch		;bd4e
	ld a,(de)			;bd51
	ld (hl),a			;bd52
	inc de			;bd53
	inc hl			;bd54
	ld a,(de)			;bd55
	ld (hl),a			;bd56
	inc hl			;bd57
	ld (hl),0e4h		;bd58   ; 0xE4
	ret			;bd5a
copia_filas:		; C bytes del guion DE a la VRAM HL, B veces, 32 mas abajo cada vez
	push bc			;bd5b
	ld b,000h		;bd5c
	call 086b1h		;bd5e   ; una fila
	pop bc			;bd61
	ld a,020h		;bd62   ; la siguiente: 32 mas abajo
	call 08156h		;bd64   ; a suma_a_hl de KING.USR: HL += A con acarreo a H
	djnz copia_filas		;bd67
	ret			;bd69

; ----------------------------------------------------------------------
; DATOS cabeza_guion_mapa: Los cuatro primeros bytes del guion de 0xBD6A (el
;   mapa entre fases, en VRAM 0x25F8, por 0xBBFE); desde 0xBD6E sigue como el
;   de 0x7836 del cartucho.
;   0xbd6a..0xbd6e  (4 bytes)
DATA_cabeza_guion_mapa:
	defb 0a0h,001h,003h,007h	; bd6a

; ----------------------------------------------------------------------
; DATOS guion_dibujo_7836_disco: Guion para 0x451A del cartucho, cargado por
;   0x773C del cartucho. Es el guion de 0x7836 del cartucho, corrido aqui a
;   0xBD6E, con 43 bytes distintos del cartucho.
;   0xbd6e..0xbe17  (169 bytes)
DATA_guion_dibujo_7836_disco:
	defb 00fh,01fh,03fh,00fh,003h,080h,0c0h,0e0h,0f0h,0f8h,0fch,0f0h,0c0h,001h,003h,007h	; bd6e  ..?.............
	defb 00fh,01fh,03fh,00fh,003h,080h,0c0h,0e0h,0f0h,0f8h,0fch,0f0h,0c0h,005h,000h,081h	; bd7e  ..?.............
	defb 0ffh,00fh,080h,081h,0ffh,007h,000h,081h,0ffh,007h,000h,081h,0ffh,00fh,001h,083h	; bd8e  ................
	defb 0ffh,000h,000h,008h,003h,008h,0c0h,0a3h,0ffh,038h,049h,081h,09dh,049h,038h,0ffh	; bd9e  .........8I..I8.
	defb 0ffh,0e1h,013h,012h,013h,012h,0e2h,0ffh,0ffh,0c8h,068h,028h,0e8h,028h,02fh,0ffh	; bdae  ..........h(.(/.
	defb 001h,003h,007h,00fh,01fh,03fh,07fh,07fh,0f0h,0f9h,0fdh,007h,0ffh,003h,0dfh,091h	; bdbe  .....?..........
	defb 0cbh,089h,080h,000h,081h,0d1h,0f3h,0f3h,0fbh,0ffh,0ffh,00fh,01fh,03fh,03fh,07fh	; bdce  .............??.
	defb 07fh,005h,0ffh,08ah,0f7h,0f3h,0d7h,083h,085h,0f8h,0f8h,0f0h,0fah,0feh,005h,0ffh	; bdde  ................
	defb 004h,07fh,007h,03fh,007h,07fh,004h,03fh,00bh,00fh,00dh,01fh,004h,080h,00ch,0c0h	; bdee  ...?...?........
	defb 003h,0f0h,00ch,0e0h,00bh,0f0h,006h,0e0h,006h,080h,004h,000h,007h,080h,00ch,0c0h	; bdfe  ................
	defb 007h,080h,006h,000h,004h,080h,002h,0c0h,006h	; be0e  .........

; ----------------------------------------------------------------------
; DATOS sigue_guion_mapa: Sigue el guion de 0xBD6A: no hay otra referencia
;   hasta 0xBEAB.
;   0xbe17..0xbeab  (148 bytes)
DATA_sigue_guion_mapa:
	defb 000h,082h,007h,007h,006h,000h,082h,0ffh,0ffh,006h,000h,084h,0e0h,0e0h,03ch,01eh	; be17  ..............<.
	defb 004h,00fh,0a2h,01eh,03ch,018h,01ch,0feh,0ffh,0ffh,0feh,01ch,018h,0ffh,0ffh,0f8h	; be27  ....<...........
	defb 090h,0d7h,069h,036h,001h,0ffh,0ffh,031h,0e1h,0f0h,058h,001h,001h,0ffh,0ffh,0f1h	; be37  ..i6...1..X.....
	defb 0a1h,044h,09eh,0bfh,01fh,005h,0ffh,08dh,07fh,03fh,0dfh,082h,082h,0cch,058h,050h	; be47  .D.......?....XP
	defb 070h,010h,018h,007h,001h,004h,000h,09ah,001h,000h,0ceh,0ceh,084h,080h,080h,080h	; be57  p...............
	defb 0c0h,060h,00ch,004h,006h,002h,006h,004h,004h,00ch,040h,040h,020h,020h,070h,038h	; be67  .`........@@  p8
	defb 078h,0f8h,005h,018h,0a3h,010h,030h,020h,0ffh,07fh,01fh,01fh,00fh,00fh,007h,003h	; be77  x.....0 ........
	defb 020h,020h,030h,010h,018h,00ch,006h,003h,080h,080h,0c0h,040h,020h,030h,01ch,007h	; be87    0........@ 0..
	defb 09ch,0f6h,002h,002h,002h,004h,038h,0c0h,005h,040h,082h,060h,030h,00ch,000h,002h	; be97  ......8..@.`0...
	defb 003h,003h,000h,000h	; bea7

; ----------------------------------------------------------------------
; DATOS guion_mapa_2: El guion del mapa que 0xBC07 dibuja en los tres tercios
;   (VRAM 0x05F8).
;   0xbeab..0xbee0  (53 bytes)
DATA_guion_mapa_2:
	defb 005h,08fh,003h,06fh,005h,09fh,008h,08fh,083h,061h,06fh,06fh,005h,09fh,083h,081h	; beab  ...o.....aoo....
	defb 08fh,08fh,038h,01fh,011h,06fh,006h,04fh,002h,06fh,006h,04fh,002h,06fh,006h,04fh	; bebb  ..8..o.O.o.O.o.O
	defb 081h,06fh,008h,0e0h,078h,0f0h,048h,0f0h,028h,0a0h,077h,04fh,081h,00ah,007h,00fh	; becb  .o..x.H.(.wO....
	defb 081h,00ah,008h,06fh,000h	; bedb

; ----------------------------------------------------------------------
; DATOS guion_mapa_3: El guion con direccion del mapa, por 0xBC10.
;   0xbee0..0xc005  (293 bytes)
DATA_guion_mapa_3:
	defb 020h,01fh,088h,006h,009h,010h,020h,040h,0c0h,030h,00fh,00ah,000h,085h,080h,040h	; bee0   ..... @.0.....@
	defb 020h,030h,0c0h,009h,000h,084h,010h,038h,07ch,0feh,003h,038h,032h,000h,087h,010h	; bef0   0.....8|..82...
	defb 018h,0fch,0feh,0fch,018h,010h,003h,038h,084h,0feh,07ch,038h,010h,032h,000h,088h	; bf00  .......8..|8.2..
	defb 010h,030h,07eh,0feh,07eh,030h,010h,0ffh,00eh,080h,002h,0ffh,00eh,001h,081h,0ffh	; bf10  .0~.~0..........
	defb 080h,067h,038h,092h,020h,000h,030h,039h,032h,021h,02dh,029h,024h,01bh,033h,000h	; bf20  .g8. .092!-)$.3.
	defb 000h,02dh,021h,030h,000h,020h,052h,000h,085h,0cfh,0d0h,001h,001h,0d2h,004h,001h	; bf30  .-!0. R.........
	defb 088h,0d0h,0d3h,001h,001h,001h,0d2h,0d0h,0d5h,00fh,000h,081h,0d8h,010h,001h,081h	; bf40  ................
	defb 0dch,00eh,000h,081h,0dbh,010h,001h,081h,0dfh,005h,000h,081h,0e8h,004h,0e9h,081h	; bf50  ................
	defb 0eah,003h,000h,081h,0d9h,010h,001h,081h,0e0h,006h,000h,084h,0edh,0eeh,0efh,0f0h	; bf60  ................
	defb 004h,000h,081h,0dah,010h,001h,081h,0e1h,006h,000h,084h,001h,0f1h,0f2h,0f3h,004h	; bf70  ................
	defb 000h,081h,0d7h,010h,001h,081h,0ddh,006h,000h,084h,001h,0f4h,001h,0f5h,004h,000h	; bf80  ................
	defb 011h,001h,081h,0e2h,006h,000h,089h,001h,0f6h,001h,0f7h,000h,0ebh,0ech,000h,0d6h	; bf90  ................
	defb 010h,001h,081h,0e3h,006h,000h,084h,001h,0f8h,001h,001h,004h,000h,081h,0d8h,010h	; bfa0  ................
	defb 001h,081h,0e4h,006h,000h,084h,001h,001h,0f9h,001h,004h,000h,081h,0dbh,010h,001h	; bfb0  ................
	defb 081h,0dfh,006h,000h,084h,001h,001h,0fdh,0fah,004h,000h,081h,0d9h,010h,001h,081h	; bfc0  ................
	defb 0e0h,005h,000h,081h,0e8h,003h,0fch,082h,0fbh,0eah,003h,000h,081h,0dah,010h,001h	; bfd0  ................
	defb 081h,0deh,00eh,000h,081h,0d7h,010h,001h,081h,0e5h,00eh,000h,011h,001h,081h,0e6h	; bfe0  ................
	defb 00eh,000h,084h,0d6h,0d1h,0d4h,0d1h,004h,001h,08ah,0d4h,001h,001h,001h,0d1h,0d1h	; bff0  ................
	defb 001h,001h,0d1h,0e7h,000h	; c000

; ----------------------------------------------------------------------
; DATOS grupo_1: El dibujo del grupo de las fases 1-15: 13 filas de 16
;   caracteres (pinta_el_grupo, 0xBD11).
;   0xc005..0xc0d5  (208 bytes)
DATA_grupo_1:
	defb 001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h	; c005  ................
	defb 0bfh,0c2h,0c6h,0c6h,0c1h,0c2h,0c6h,0c6h,0c1h,0c2h,0c6h,0c6h,0c1h,0c0h,001h,001h	; c015  ................
	defb 001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,0c8h,001h,001h,001h	; c025  ................
	defb 001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,0c8h,001h,001h,001h	; c035  ................
	defb 0bfh,0c2h,0c6h,0c6h,0c1h,0c2h,0c6h,0c6h,0c1h,0c2h,0c6h,0c6h,0c1h,0c0h,001h,001h	; c045  ................
	defb 0c8h,001h,001h,001h,0c8h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h	; c055  ................
	defb 0c8h,001h,001h,001h,0c8h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h	; c065  ................
	defb 0bfh,0c2h,0c6h,0c6h,0c1h,0c2h,0c6h,0c6h,0c1h,0c2h,0c6h,0c6h,0c1h,0c0h,001h,001h	; c075  ................
	defb 001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,0c8h,001h,001h,001h	; c085  ................
	defb 001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,0c8h,001h,001h,001h	; c095  ................
	defb 001h,001h,0bfh,0c2h,0c6h,0c6h,0c1h,0c2h,0c6h,0c6h,0c1h,0c2h,0c9h,001h,001h,001h	; c0a5  ................
	defb 001h,001h,0c8h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h	; c0b5  ................
	defb 001h,001h,0c8h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h	; c0c5  ................

; ----------------------------------------------------------------------
; DATOS grupo_2: El dibujo del grupo de las fases 16-30.
;   0xc0d5..0xc1a5  (208 bytes)
DATA_grupo_2:
	defb 001h,001h,0c8h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h	; c0d5  ................
	defb 001h,001h,0bfh,0c2h,0c6h,0c6h,0c6h,0c6h,0c1h,0c2h,0c6h,0c6h,0c1h,0c0h,001h,001h	; c0e5  ................
	defb 001h,001h,001h,001h,001h,001h,001h,001h,0c8h,001h,001h,001h,0c8h,001h,001h,001h	; c0f5  ................
	defb 001h,001h,001h,001h,001h,001h,001h,001h,0c8h,001h,001h,001h,0c8h,001h,001h,001h	; c105  ................
	defb 0bfh,0c2h,0c6h,0c6h,0c1h,0c2h,0c6h,0c6h,0c1h,0c2h,0c6h,0c6h,0c1h,0c0h,001h,001h	; c115  ................
	defb 0c8h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h	; c125  ................
	defb 0c8h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h	; c135  ................
	defb 0bfh,0c2h,0c6h,0c6h,0c1h,0c2h,0c6h,0c6h,0c1h,0c2h,0c6h,0c6h,0c1h,0c2h,0c7h,001h	; c145  ................
	defb 001h,001h,001h,001h,001h,001h,001h,001h,0c8h,001h,001h,001h,001h,001h,0c8h,001h	; c155  ................
	defb 001h,001h,001h,001h,001h,001h,001h,001h,0c8h,001h,001h,001h,001h,001h,0c8h,001h	; c165  ................
	defb 0bfh,0c2h,0c6h,0c6h,0c1h,0c2h,0c6h,0c6h,0c1h,0c2h,0c6h,0c6h,0c1h,0c2h,0c9h,001h	; c175  ................
	defb 0c8h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h	; c185  ................
	defb 0c8h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h	; c195  ................

; ----------------------------------------------------------------------
; DATOS grupo_3: El dibujo del grupo de las fases 31-45.
;   0xc1a5..0xc275  (208 bytes)
DATA_grupo_3:
	defb 001h,0c4h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h	; c1a5  ................
	defb 001h,0c5h,0c1h,0c2h,0c6h,0c6h,0c6h,0c6h,0c1h,0c2h,0c6h,0c6h,0c1h,0c0h,001h,001h	; c1b5  ................
	defb 001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,0c8h,001h,001h,001h	; c1c5  ................
	defb 001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,0c8h,001h,001h,001h	; c1d5  ................
	defb 0c3h,0c1h,0c2h,0c6h,0c1h,0c2h,0c6h,0c6h,0c1h,0c2h,0c6h,0c6h,0c1h,0c0h,001h,001h	; c1e5  ................
	defb 0c4h,001h,001h,001h,0c8h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h	; c1f5  ................
	defb 0c4h,001h,001h,001h,0c8h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h	; c205  ................
	defb 0c5h,0c6h,0c6h,0c6h,0c1h,0c2h,0c6h,0c6h,0c6h,0c1h,0c2h,0c6h,0c6h,0c6h,0c1h,0c0h	; c215  ................
	defb 001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,0c8h,001h	; c225  ................
	defb 001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,0c8h,001h	; c235  ................
	defb 001h,001h,0bfh,0c2h,0c6h,0c1h,0c2h,0c6h,0c1h,0c2h,0c6h,0c1h,0c2h,0c6h,0c1h,0c0h	; c245  ................
	defb 001h,001h,0c8h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h	; c255  ................
	defb 001h,001h,0c8h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h	; c265  ................

; ----------------------------------------------------------------------
; DATOS grupo_4: El dibujo del grupo de las fases 46-60.
;   0xc275..0xc345  (208 bytes)
DATA_grupo_4:
	defb 001h,0c8h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h	; c275  ................
	defb 001h,0bfh,0c2h,0c6h,0c6h,0c1h,0c2h,0c6h,0c6h,0c1h,0c2h,0c6h,0c6h,0c1h,0c0h,001h	; c285  ................
	defb 001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,0c8h,001h,001h	; c295  ................
	defb 001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,0c8h,001h,001h	; c2a5  ................
	defb 001h,0bfh,0c2h,0c6h,0c6h,0c1h,0c2h,0c6h,0c6h,0c1h,0c2h,0c6h,0c6h,0c1h,0c0h,001h	; c2b5  ................
	defb 001h,0c8h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h	; c2c5  ................
	defb 001h,0c8h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h	; c2d5  ................
	defb 001h,0bfh,0c2h,0c6h,0c6h,0c1h,0c2h,0c6h,0c6h,0c1h,0c2h,0c6h,0c6h,0c1h,0c0h,001h	; c2e5  ................
	defb 001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,0c8h,001h,001h	; c2f5  ................
	defb 001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,0c8h,001h,001h	; c305  ................
	defb 001h,001h,001h,0c3h,0c6h,0c1h,0c2h,0c6h,0c6h,0c1h,0c2h,0c6h,0c6h,0c1h,0c0h,001h	; c315  ................
	defb 001h,001h,001h,0c4h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h	; c325  ................
	defb 001h,0cah,0cch,0cdh,0ceh,0cbh,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h	; c335  ................

; ----------------------------------------------------------------------
; DATOS donde_va_cada_grupo: Cuatro grupos de 4 bytes (HL de pinta_el_grupo),
;   uno por dibujo de grupo.
;   0xc345..0xc355  (16 bytes)
DATA_donde_va_cada_grupo:
	defb 05bh,01ch,0f8h,006h,066h,01fh,0f8h,006h,06eh,021h,0f8h,006h,077h,024h,0f8h,006h	; c345  [...f...n!..w$..

; ----------------------------------------------------------------------
; DATOS colores_del_aviso: Los ocho colores por los que pantalla_en_reposo
;   (0x77BC del cartucho) hace ciclar los sprites 19 y 20, uno por cada valor
;   de (0xD803) mod 8
;   0xc355..0xc35d  (8 bytes)
DATA_colores_del_aviso:
	defb 001h,006h,006h,00ah,00ah,006h,006h,006h	; c355  ........

; ----------------------------------------------------------------------
; DATOS sesenta_parejas: 120 bytes, 60 parejas de valores (0x3F-0x87,
;   0x62-0xD2); ninguna instruccion trazada apunta aqui.
;   0xc35d..0xc3d5  (120 bytes)
DATA_sesenta_parejas:
	defb 03fh,062h,03fh,082h,03fh,0a2h,03fh,0c2h,057h,0c2h,057h,0a2h,057h,082h,057h,062h	; c35d  ?b?.?.?.W.W.W.Wb
	defb 06fh,062h,06fh,082h,06fh,0a2h,06fh,0c2h,087h,0b2h,087h,092h,087h,072h,03fh,072h	; c36d  obo.o.o......r?r
	defb 03fh,0a2h,03fh,0c2h,057h,0c2h,057h,0a2h,057h,082h,057h,062h,06fh,062h,06fh,082h	; c37d  ?.?.W.W.W.Wbobo.
	defb 06fh,0a2h,06fh,0c2h,087h,0c2h,087h,0a2h,087h,082h,087h,062h,03fh,072h,03fh,0a2h	; c38d  o.o........b?r?.
	defb 03fh,0c2h,057h,0c2h,057h,0a2h,057h,082h,057h,06ah,06fh,082h,06fh,0aah,06fh,0d2h	; c39d  ?.W.W.W.Wjo.o.o.
	defb 087h,0d2h,087h,0bah,087h,0a2h,087h,08ah,087h,072h,03fh,06ah,03fh,08ah,03fh,0aah	; c3ad  .........r?j?.?.
	defb 03fh,0cah,057h,0cah,057h,0aah,057h,08ah,057h,06ah,06fh,06ah,06fh,08ah,06fh,0aah	; c3bd  ?.W.W.W.Wjojo.o.
	defb 06fh,0cah,087h,0cah,087h,0aah,087h,08ah	; c3cd  o.......

; ----------------------------------------------------------------------
; DATOS desplazamiento_por_marca: El desplazamiento de cada marca del mapa
;   (indice A, por pon_la_marca 0xBC2E).
;   0xc3d5..0xc3de  (9 bytes)
DATA_desplazamiento_por_marca:
	defb 000h,000h,003h,000h,006h,000h,000h,000h,009h	; c3d5  .........

; ----------------------------------------------------------------------
; DATOS marcas_de_la_fase: La tabla de marcas de la fase de la que se viene
;   (DE de 0xBC2B): tres bytes por marca, dos sumados a 0xD8FC/0xD8FD.
;   0xc3de..0xc3ea  (12 bytes)
DATA_marcas_de_la_fase:
	defb 0f9h,002h,0e8h,008h,002h,0f0h,0f9h,0f1h,0f4h,0f9h,004h,0ech	; c3de  ............

; ----------------------------------------------------------------------
; DATOS marcas_fase_nueva: La de la fase nueva (DE de 0xBC67).
;   0xc3ea..0xc3f6  (12 bytes)
DATA_marcas_fase_nueva:
	defb 0f9h,002h,0f0h,008h,002h,0e8h,0f9h,0f1h,0ech,0f9h,004h,0f4h	; c3ea  ............

; ----------------------------------------------------------------------
; DATOS guion_congratulation: Guion de texto con direccion (VRAM 0x38C9):
;   CONGRATULATION y SPECIAL BONUS (ASCII-0x20). Solo lo apunta el codigo
;   suelto de 0xBCFC.
;   0xc3f6..0xc41d  (39 bytes)
DATA_guion_congratulation:
	defb 0c9h,038h,08eh,023h,02fh,02eh,027h,032h,021h,034h,035h,02ch,021h,034h,029h,02fh	; c3f6  .8.#/.'2!45,!4)/
	defb 02eh,02fh,000h,090h,033h,030h,025h,023h,029h,021h,02ch,000h,022h,02fh,02eh,035h	; c406  ./..30%#)!,."/.5
	defb 033h,000h,000h,011h,004h,010h,000h	; c416

; ======================================================================
; CODIGO 0xc41d..0xc443  (38 bytes)
; ======================================================================


L_C41D:
	push bc			;c41d   ; B: el paso del orden
	call 09754h		;c41e
	call 097c3h		;c421   ; vuelca el buffer de sprites a la SAT
	pop bc			;c424
	djnz $+34		;c425   ; solo el primer paso del orden hace lo de abajo
	ld hl,0c7efh		;c427   ; HL = 0xC7EF, la plantilla del registro del jugador
	ld de,0d934h		;c42a   ; DE = 0xD934, el registro del jugador
	ld bc,0000ch		;c42d   ; BC = 12 bytes: estado, entrada, direccion, posicion y lo que sigue
	ldir		;c430
	call 098d9h		;c432   ; y lo redibuja con la plantilla ya cargada
	ld hl,0c443h		;c435   ; (0xD880) := 0xC443, el guion de parametros
	ld (0d880h),hl		;c438
	ld a,08eh		;c43b
	ld (0d882h),a		;c43d
L_C440:
	jp 08257h		;c440   ; a avanza_orden de KING.USR: Suma 1 al "orden" (0xD801), el sub-paso dentro de la tarea activa

; ----------------------------------------------------------------------
; DATOS parametros_75d4: Cuatro bytes; su direccion se guarda en (0xD880) por
;   0xC435, no se leen aqui
;   0xc443..0xc447  (4 bytes)
DATA_parametros_75d4:
	defb 004h,01bh,014h,0ffh	; c443

; ======================================================================
; CODIGO 0xc447..0xc679  (562 bytes)
; ======================================================================


tarea_10_paso_2:		; Segundo paso: da un paso a la maquina de estados del jugador y, cuando 0xD853 se libera, prepara la direccion y deja el contador en 2
	djnz paso_3		;c447   ; paso 2
	call 087c7h		;c449   ; la puesta a punto de 0x87C7
	call 09838h		;c44c   ; un paso de la maquina de estados del jugador
	ld a,(0d853h)		;c44f   ; (0xD853): mientras siga puesto, se espera aqui
	and a			;c452
	ret nz			;c453
	ld a,003h		;c454   ; 0xD948 = 3
	ld (0d948h),a		;c456
L_C459:
	jr $-25		;c459   ; a avanza_orden
paso_3:		; 0xD945 cuenta hacia atras: con su nibble bajo distinto de cero solo cambia 0xD93F (9 u 8 segun su bit 4); al llegar a cero alterna el bit 4, recarga la cuenta (4 u 8) y, con 8, baja 0xD948 con el efecto 0x45; con 0xD948 a cero, cierra (0xD934 y 0xD804 a cero, un rectangulo de 0xC801 en 0x3A2F) y al paso siguiente
	djnz paso_4		;c45b
	ld hl,098d9h		;c45d   ; al volver, 0x98D9
	push hl			;c460
	ld hl,0d945h		;c461   ; la cuenta de 0xD945
	dec (hl)			;c464
	ld a,(hl)			;c465
	and 00fh		;c466   ; su nibble bajo
	jr z,L_C476		;c468   ; a cero: recarga
	ld a,(hl)			;c46a
	bit 4,a		;c46b   ; bit 4: 8; si no, 9
	ld a,009h		;c46d
	jr z,L_C472		;c46f
	dec a			;c471
L_C472:
	ld (0d93fh),a		;c472   ; a 0xD93F
	ret			;c475
L_C476:
	ld a,(hl)			;c476
	bit 4,a		;c477   ; bit 4 puesto: cuenta 4
	ld b,004h		;c479
	jr nz,recarga_la_cuenta		;c47b
	ld b,008h		;c47d   ; si no: cuenta 8...
	push bc			;c47f
	push hl			;c480
	ld hl,0d948h		;c481   ; ...0xD948 menos uno...
	dec (hl)			;c484
	ld a,045h		;c485   ; ...y el efecto 0x45
	call 08eb5h		;c487   ; a reproduce_efecto de KING.USR: Punto de entrada publico (28 llamadas desde el juego)
	pop hl			;c48a
	pop bc			;c48b
recarga_la_cuenta:		; 0xD945 = su nibble alto con la cuenta de B, y alterna el bit 4; con 0xD948 a cero, cierra el paso
	ld a,(hl)			;c48c
	and 0f0h		;c48d   ; el nibble alto
	or b			;c48f   ; con la cuenta nueva
	xor 010h		;c490   ; alterna el bit 4
	ld (hl),a			;c492
	ld a,(0d948h)		;c493   ; 0xD948
	and a			;c496
	ret nz			;c497   ; aun no
	ld a,001h		;c498
	call L_C472		;c49a
	xor a			;c49d
	ld (0d934h),a		;c49e   ; 0xD934 a cero
	ld (0d804h),a		;c4a1   ; 0xD804 a cero
	call 09a78h		;c4a4   ; a guarda_accion_pendiente de KING.USR: Guarda A en 0xD944 (la accion pendiente) y repinta el marcador que...
	ld de,0c801h		;c4a7   ; el rectangulo de 0xC801...
	ld hl,03a2fh		;c4aa   ; ...en la fila 17, columna 15 (0x3A2F)
	ld bc,00203h		;c4ad   ; 3 de ancho, 2 de alto
	call 0ac70h		;c4b0   ; a dibuja_rectangulo_vram de KING.USR: Copia B filas de C bytes desde DE a la tabla de nombres, avanzando 32...
	ld hl,0d939h		;c4b3   ; 0xD939 + 3
	inc (hl)			;c4b6
	inc (hl)			;c4b7
	inc (hl)			;c4b8
	ld a,001h		;c4b9   ; y 0xC653 con 1
	call pon_el_personaje		;c4bb
L_C4BE:
	jr L_C459		;c4be
paso_4:		; 0xD804 + 1; los sprites de 0xD8C8 (Y 0x84, X 0x7C, patron 0xD4 o 0xD0 segun el bit 4, color 0x0E); con el bit 6 de 0xD804, otro sprite (patron 0xDC en Y 0x94) y 0xD804 a cero
	djnz paso_5		;c4c0
	ld hl,0d804h		;c4c2   ; 0xD804 + 1
	inc (hl)			;c4c5
	ld a,(hl)			;c4c6
	ld hl,0d8c8h		;c4c7   ; el sprite de 0xD8C8: Y...
	ld (hl),084h		;c4ca
	inc hl			;c4cc   ; ...X...
	ld (hl),07ch		;c4cd
	inc hl			;c4cf
	bit 4,a		;c4d0   ; ...patron 0xD4...
	ld (hl),0d4h		;c4d2
	jr z,color_y_otro_sprite		;c4d4
	ld (hl),0d0h		;c4d6   ; ...o 0xD0 con el bit 4
color_y_otro_sprite:		; el color 0x0E y, con el bit 6 de 0xD804, el segundo sprite
	inc hl			;c4d8
	ld (hl),00eh		;c4d9   ; color 14
	bit 6,a		;c4db   ; bit 6: el segundo
	ret z			;c4dd
	dec hl			;c4de
	ld (hl),0d8h		;c4df   ; el patron del primero, 0xD8
	inc hl			;c4e1
	inc hl			;c4e2
	ld (hl),094h		;c4e3   ; el segundo: Y 0x94...
	inc hl			;c4e5
	ld (hl),07ch		;c4e6   ; ...X 0x7C...
	inc hl			;c4e8
	ld (hl),0dch		;c4e9   ; ...patron 0xDC...
	inc hl			;c4eb
	ld (hl),00eh		;c4ec   ; ...color 14
	xor a			;c4ee   ; 0xD804 a cero
	ld (0d804h),a		;c4ef
	jr L_C4BE		;c4f2
paso_5:		; mueve el sprite de 0xD8C8 segun los bits de 0xD804 (0: Y - 1; 1: X + 1 o - 1 segun el bit 4) y copia su posicion al de 0xD8CC (16 mas abajo)
	djnz paso_6		;c4f4
	call parpadea_al_salir		;c4f6
	ld hl,0d8c8h		;c4f9
	push hl			;c4fc
	ld a,(0d804h)		;c4fd   ; 0xD804
	bit 0,a		;c500   ; bit 0: la Y no se toca
	jr nz,L_C505		;c502
	dec (hl)			;c504   ; si no, sube
L_C505:
	inc hl			;c505
	bit 1,a		;c506   ; bit 1: la X...
	jr z,copia_al_segundo		;c508
	bit 4,a		;c50a   ; ...con el bit 4 a la izquierda...
	jr z,L_C511		;c50c
	dec (hl)			;c50e
	jr copia_al_segundo		;c50f
L_C511:
	inc (hl)			;c511   ; ...si no, a la derecha
copia_al_segundo:		; el sprite de 0xD8CC en la Y del primero + 16 y su misma X
	pop hl			;c512
	ld de,0d8cch		;c513   ; el segundo
	ld a,(hl)			;c516
	push af			;c517
	add a,010h		;c518   ; Y + 16
	ld (de),a			;c51a
	inc de			;c51b
	inc hl			;c51c
	ld a,(hl)			;c51d   ; la misma X
	ld (de),a			;c51e
	pop af			;c51f   ; la Y del primero...
	cp 038h		;c520   ; ...hasta 0x38
	ret nz			;c522
	dec de			;c523
	dec hl			;c524
	ld a,0c3h		;c525   ; los dos sprites fuera (Y 0xC3)
	ld (hl),a			;c527
	ld (de),a			;c528
	ld a,001h		;c529   ; y 0xC653 con 1
	call pon_el_personaje		;c52b
L_C52E:
	jr L_C4BE		;c52e
paso_6:		; "KEYWORD" (0xC807, en 0x38CC) y, si la fase de la que se viene es la 15, la 30 o la 45, la palabra clave de ese grupo en 0x3909: "CRYSTAL BALL", "NILE RIVER" o "KING SHIP"; despues el efecto 0x19
	djnz tarea_10_paso_5		;c530
	ld de,0c807h		;c532   ; "KEYWORD"
	call 08705h		;c535   ; a dibuja_guion_con_direccion de KING.USR: Variante de dibuja_guion que primero lee dos bytes de (DE) como...
	ld a,(0d854h)		;c538   ; la fase acabada
	cp 00fh		;c53b   ; la 15...
	jr nz,L_C54A		;c53d
	ld de,0c812h		;c53f   ; ...CRYSTAL BALL
	ld hl,03909h		;c542   ; en la fila 8, columna 9
	call 0870bh		;c545   ; a dibuja_guion de KING.USR: El interprete de guiones
	jr L_C566		;c548
L_C54A:
	cp 01eh		;c54a   ; la 30...
	jr nz,L_C559		;c54c
	ld de,0c822h		;c54e   ; ...NILE RIVER
	ld hl,03909h		;c551
	call 0870bh		;c554   ; a dibuja_guion de KING.USR: El interprete de guiones
	jr L_C566		;c557
L_C559:
	cp 02dh		;c559   ; la 45...
	jr nz,L_C566		;c55b
	ld de,0c831h		;c55d   ; ...KING SHIP
	ld hl,03909h		;c560
	call 0870bh		;c563   ; a dibuja_guion de KING.USR: El interprete de guiones
L_C566:
	ld a,019h		;c566   ; el efecto 0x19
	call 08eb5h		;c568   ; a reproduce_efecto de KING.USR: Punto de entrada publico (28 llamadas desde el juego)
	xor a			;c56b
	ld (0d804h),a		;c56c   ; 0xD804 a cero
	jr L_C52E		;c56f
tarea_10_paso_5:		; Quinto paso: agota el contador de 0xD0 fotogramas y pasa a la tarea 8
	djnz tarea_10_pantalla_final		;c571
	ld hl,0d804h		;c573   ; HL = 0xD804, el contador
	dec (hl)			;c576   ; mientras quede, espera
	ret nz			;c577
	ld a,008h		;c578
	ld (0d800h),a		;c57a   ; (0xD800) := 8: a la tarea 8
	ret			;c57d
tarea_10_pantalla_final:		; Sexto paso: monta la pantalla final. Aparca los sprites, deja la accion pendiente en 0x20, suena el efecto 0x8b, borra la sala entera (los 0x721 bytes del buffer de 0xCF00), dibuja los dos guiones grandes de 0xC67B y 0xC6C1, y remata con cinco rotulos y una franja de patron 0x96
	call 08549h		;c57e   ; aparca todos los sprites del buffer
	call 084fdh		;c581   ; el temporizador de 0x84FD; P = todavia no toca
	ret p			;c584
	ld a,020h		;c585   ; accion pendiente := 0x20
	call 09a78h		;c587   ; a guarda_accion_pendiente de KING.USR: Guarda A en 0xD944 (la accion pendiente) y repinta el marcador que...
	ld a,08bh		;c58a   ; efecto de sonido 0x8b
	call 08eb5h		;c58c   ; a reproduce_efecto de KING.USR: Punto de entrada publico (28 llamadas desde el juego)
	call rellena_el_mapa		;c58f   ; borra el dibujo de la sala
	ld hl,0cf00h		;c592   ; y borra tambien el buffer de sala entero
	ld de,0cf01h		;c595
	ld bc,00720h		;c598   ; 0x720 bytes: las 22 filas de 96 mas el remate
	ld (hl),000h		;c59b
	ldir		;c59d
	ld hl,02480h		;c59f   ; el guion 0xC67B en VRAM 0x2480
	ld de,0c67bh		;c5a2
	call 086e2h		;c5a5   ; a dibuja_guion_x3_tercios de KING.USR: Ejecuta el mismo guion TRES veces, subiendo VRAM +0x800 cada vez
	ld hl,00480h		;c5a8   ; el guion 0xC6C1 en VRAM 0x0480
	ld de,0c6c1h		;c5ab
	call 086e2h		;c5ae   ; a dibuja_guion_x3_tercios de KING.USR: Ejecuta el mismo guion TRES veces, subiendo VRAM +0x800 cada vez
	ld de,0c6dfh		;c5b1
	call 08705h		;c5b4   ; a dibuja_guion_con_direccion de KING.USR: Variante de dibuja_guion que primero lee dos bytes de (DE) como...
	ld hl,0391fh		;c5b7   ; el primer rotulo, patron base 0x90
	ld c,090h		;c5ba
	xor a			;c5bc
	call rotulo_horizontal		;c5bd
	ld hl,03a03h		;c5c0   ; el segundo y el tercero, patron base 0x92
	ld c,092h		;c5c3
	call rotulo_horizontal		;c5c5
	ld hl,03a2bh		;c5c8
	call rotulo_horizontal		;c5cb
	ld hl,03a04h		;c5ce   ; el cuarto y el quinto, patron base 0x94, con el flanco puesto
	ld c,094h		;c5d1
	inc a			;c5d3
	call rotulo_horizontal		;c5d4
	ld hl,03a2ch		;c5d7
	call rotulo_horizontal		;c5da
	ld de,0c7e2h		;c5dd   ; un rectangulo de 3x2 celdas desde 0xC7E2 en VRAM 0x3A1E
	ld bc,00302h		;c5e0
	ld hl,03a1eh		;c5e3
	call 0ac70h		;c5e6   ; a dibuja_rectangulo_vram de KING.USR: Copia B filas de C bytes desde DE a la tabla de nombres, avanzando 32...
	ld a,096h		;c5e9   ; una franja de 32 celdas con el patron 0x96
	ld hl,03a60h		;c5eb
	ld bc,00020h		;c5ee
	call 0869ch		;c5f1   ; a rellena_vram de KING.USR: Arma VRAM en HL (prepara_escritura_vdp) y escribe A en el puerto de...
	call 085efh		;c5f4
	ld de,0c7fbh		;c5f7
	ld hl,03a2fh		;c5fa
	ld bc,00203h		;c5fd
	call 0ac70h		;c600   ; el nombre de la sala
	ld de,0c7e8h		;c603   ; y seis celdas sueltas con el patron 0x97, cuyas posiciones estan en 0xC7E8
	ld b,006h		;c606
pinta_celdas_sueltas:		; Escribe el patron 0x97 en las seis celdas de la fila 0x39xx cuyos bytes bajos lista la tabla de 0xC7E8
	ld a,(de)			;c608   ; A = el byte bajo de la celda
	ld l,a			;c609
	ld h,039h		;c60a   ; la fila alta es siempre 0x39
	ld a,097h		;c60c   ; patron 0x97
	call 0004dh		;c60e   ; BIOS WRTVRM - Writes data in VRAM
	inc de			;c611
	djnz pinta_celdas_sueltas		;c612
	ld hl,0d801h		;c614   ; y avanza el orden de la tarea
	inc (hl)			;c617
	ret			;c618
rotulo_horizontal:		; Dibuja un rotulo que se estira: escribe el patron C en la celda de HL y va rellenando hacia la izquierda con C+1, bajando una fila (32 celdas) en cada vuelta hasta pasar de VRAM 0x3A80
	ld b,000h		;c619   ; B := 0, el ancho arranca a cero y crece solo
fila_del_rotulo:		; Una fila del rotulo: rellena B celdas hacia la izquierda con el patron C+1 y remata con C
	push hl			;c61b
	push bc			;c61c
	dec b			;c61d   ; con B a cero, esta fila solo lleva la celda de remate
	inc b			;c61e
	jr z,remate_del_rotulo		;c61f
celda_de_relleno:		; Una celda de relleno del rotulo, con el patron C+1
	ex af,af'			;c621
	ld a,c			;c622   ; A = C+1, el patron de relleno
	inc a			;c623
	call 0004dh		;c624   ; BIOS WRTVRM - Writes data in VRAM | lo escribe
	ex af,af'			;c627
	dec hl			;c628   ; una celda a la izquierda
	and a			;c629   ; con el flanco a cero avanza de una en una; con el flanco puesto, de dos en dos
	jr z,L_C62E		;c62a
	inc hl			;c62c
	inc hl			;c62d
L_C62E:
	djnz celda_de_relleno		;c62e
remate_del_rotulo:		; Cierra la fila escribiendo el patron C (sin el +1) y salta a la fila siguiente, parando al pasar de VRAM 0x3A80
	pop bc			;c630
	inc b			;c631   ; el ancho crece una celda para la fila siguiente
	ex af,af'			;c632
	ld a,c			;c633   ; A = C, el patron de remate
	call 0004dh		;c634   ; BIOS WRTVRM - Writes data in VRAM | lo escribe
	ex af,af'			;c637
	pop hl			;c638
	ld de,00020h		;c639   ; HL += 32: la fila siguiente
	add hl,de			;c63c
	push hl			;c63d
	and a			;c63e
	ld de,03a80h		;c63f   ; tope: VRAM 0x3A80
	sbc hl,de		;c642
	pop hl			;c644
	jr c,fila_del_rotulo		;c645   ; mientras no se pase, otra fila
	ret			;c647
parpadea_al_salir:		; 0xD804 + 1, y con su bit 5 el dibujo 0 o 1 del personaje (0xC653)
	ld hl,0d804h		;c648
	inc (hl)			;c64b
	bit 5,(hl)		;c64c   ; bit 5: cada 32 cuadros
	ld a,000h		;c64e
	jr z,pon_el_personaje		;c650
	inc a			;c652
pon_el_personaje:		; dos sprites en 0xD8C0 en la posicion de 0xD937/0xD939 (la X dos menos con A = 0), con el patron de la tabla 0xC679 segun A y el siguiente + 4
	ld hl,0d937h		;c653   ; la X...
	ld c,(hl)			;c656
	inc hl			;c657
	inc hl			;c658
	ld b,(hl)			;c659   ; ...y la Y
	ld hl,0d8c0h		;c65a   ; el buffer de sprites
	or a			;c65d
	jr nz,L_C662		;c65e
	dec c			;c660   ; A = 0: la X dos menos
	dec c			;c661
L_C662:
	ld de,0c679h		;c662   ; el patron de la tabla 0xC679
	call 0815bh		;c665   ; a suma_a_de de KING.USR: El mismo truco que suma_a_hl pero sobre DE, para cuando el puntero a...
	ld a,(de)			;c668
	ld d,a			;c669
	call un_sprite		;c66a
un_sprite:		; Y, X, patron (y + 4 para el siguiente) en HL; HL avanza 4
	ld (hl),c			;c66d   ; la Y
	inc hl			;c66e
	ld (hl),b			;c66f   ; la X
	inc hl			;c670
	ld a,d			;c671   ; el patron
	ld (hl),a			;c672
	add a,004h		;c673
	ld d,a			;c675
	inc hl			;c676
	inc hl			;c677
	ret			;c678

; ----------------------------------------------------------------------
; DATOS patrones_c679: Dos patrones (0xC0, 0xC8) que 0xC662 escoge por
;   suma_a_de.
;   0xc679..0xc67b  (2 bytes)
DATA_patrones_c679:
	defb 0c0h,0c8h	; c679

; ----------------------------------------------------------------------
; DATOS guion_dibujo_76d6: Guion para 0x451A del cartucho, cargado en 0x7642
;   del cartucho (por su puntero; hasta donde los bytes son los del cartucho)
;   0xc67b..0xc6ab  (48 bytes)
DATA_guion_dibujo_76d6:
	defb 088h,000h,002h,006h,000h,00fh,02fh,06fh,000h,003h,0feh,081h,000h,003h,0efh,088h	; c67b  ....../o........
	defb 000h,001h,003h,007h,00fh,01fh,03fh,07fh,009h,0ffh,087h,080h,0c0h,0e0h,0f0h,0f8h	; c68b  ......?.........
	defb 0fch,0feh,009h,0ffh,087h,055h,0aah,055h,0aah,066h,099h,066h,008h,000h,081h,0c0h	; c69b  .....U.U.f.f....

; ----------------------------------------------------------------------
; DATOS cola_guion_c67b: 22 bytes entre el guion de 0xC67B y el de 0xC6C1;
;   ninguna instruccion trazada apunta a ellos.
;   0xc6ab..0xc6c1  (22 bytes)
DATA_cola_guion_c67b:
	defb 004h,000h,084h,00dh,00fh,007h,003h,004h,000h,084h,024h,0a5h,0c3h,081h,004h,000h	; c6ab  ..........$.....
	defb 084h,0b0h,0f0h,0e0h,0c0h,000h	; c6bb

; ----------------------------------------------------------------------
; DATOS guion_7707: Guion para 0x451A del cartucho, cargado en 0x764B del
;   cartucho (por su puntero; hasta donde los bytes son los del cartucho)
;   0xc6c1..0xc6dc  (27 bytes)
DATA_guion_7707:
	defb 088h,060h,060h,0a0h,0a0h,060h,060h,0a0h,0a0h,002h,060h,002h,0a0h,002h,060h,002h	; c6c1  .``..``...`...`.
	defb 0a0h,010h,080h,010h,060h,004h,08ah,004h,06ah,008h,050h	; c6d1  ....`...j.P

; ----------------------------------------------------------------------
; DATOS tres_bytes_c6dc: 18 D0 00; nada apunta aqui (el guion siguiente
;   empieza en 0xC6DF).
;   0xc6dc..0xc6df  (3 bytes)
DATA_tres_bytes_c6dc:
	defb 018h,0d0h,000h	; c6dc

; ----------------------------------------------------------------------
; DATOS guion_c6df: Guion con direccion que dibujan 0xC5B1 y 0xC995.
;   0xc6df..0xc7e2  (259 bytes)
DATA_guion_c6df:
	defb 000h,01eh,0afh,000h,001h,003h,000h,007h,008h,000h,000h,000h,003h,003h,001h,001h	; c6df  ................
	defb 000h,000h,006h,000h,0c0h,0e0h,000h,0f0h,008h,000h,000h,000h,0e0h,0e0h,0c0h,0c0h	; c6ef  ................
	defb 000h,000h,030h,000h,000h,000h,003h,000h,007h,007h,00bh,019h,00ch,004h,000h,002h	; c6ff  ..0.............
	defb 003h,002h,004h,000h,0bch,0e0h,000h,0f0h,0f0h,0e8h,0cch,018h,010h,000h,020h,060h	; c70f  .............. `
	defb 020h,000h,000h,001h,003h,000h,007h,008h,000h,000h,000h,001h,003h,001h,001h,000h	; c71f   ...............
	defb 000h,006h,000h,0c0h,0e0h,000h,0f0h,008h,000h,000h,000h,0c0h,0e0h,0c0h,0c0h,000h	; c72f  ................
	defb 000h,030h,000h,000h,000h,003h,000h,007h,007h,003h,001h,002h,004h,004h,002h,003h	; c73f  .0..............
	defb 002h,004h,000h,08ch,0e0h,000h,0f0h,0f0h,0e0h,0c0h,020h,010h,010h,020h,060h,020h	; c74f  .......... .. `
	defb 005h,000h,087h,002h,007h,003h,005h,007h,003h,005h,009h,000h,087h,0c0h,0a0h,0f0h	; c75f  ................
	defb 0d0h,0e0h,0a0h,040h,007h,000h,08ch,001h,00ah,01fh,01fh,00fh,017h,03fh,01fh,007h	; c76f  ...@.........?..
	defb 00fh,00bh,006h,004h,000h,0b3h,080h,0e0h,0f0h,0f0h,0e0h,0f0h,0e8h,0f8h,0f8h,0d0h	; c77f  ................
	defb 0f0h,0c0h,000h,000h,00fh,03fh,07fh,07fh,0ffh,0b5h,095h,0a5h,0b5h,0b5h,0ffh,07fh	; c78f  .....?..........
	defb 03fh,00fh,007h,003h,0f0h,0fch,0feh,0feh,0ffh,091h,077h,071h,077h,091h,0ffh,0feh	; c79f  ?.........wqw...
	defb 0fch,0f0h,0e0h,0c0h,001h,000h,000h,001h,001h,00bh,000h,085h,080h,000h,000h,080h	; c7af  ................
	defb 080h,00dh,000h,09eh,020h,000h,008h,004h,000h,000h,0b0h,000h,000h,004h,008h,000h	; c7bf  .... ...........
	defb 020h,000h,000h,000h,082h,000h,088h,090h,000h,000h,00dh,000h,000h,090h,088h,000h	; c7cf   ...............
	defb 082h,000h,000h	; c7df

; ----------------------------------------------------------------------
; DATOS bloque_final_3x2: Las seis celdas del rectangulo de 3x2 que
;   tarea_10_pantalla_final dibuja en VRAM 0x3A1E (0xC5DD-0xC5E6: DE=0xC7E2,
;   BC=0x0302)
;   0xc7e2..0xc7e8  (6 bytes)
DATA_bloque_final_3x2:
	defb 063h,064h	; c7e2
	defb 000h,065h	; c7e4
	defb 066h,067h	; c7e6

; ----------------------------------------------------------------------
; DATOS celdas_sueltas: Los bytes bajos de las seis celdas de la fila 0x39xx
;   que pinta_celdas_sueltas (0xC603) llena con el patron 0x97.
;   0xc7e8..0xc7ee  (6 bytes)
DATA_celdas_sueltas:
	defb 009h	; c7e8
	defb 016h	; c7e9
	defb 038h	; c7ea
	defb 067h	; c7eb
	defb 074h	; c7ec
	defb 08eh	; c7ed

; ----------------------------------------------------------------------
; DATOS plantilla_registro_del_jugador: Los doce bytes con que
;   tarea_10_reinicia_al_jugador (0x75B8 del cartucho-0x75C1 del cartucho)
;   recarga el registro del jugador de 0xD934: estado, entrada, direccion,
;   posicion y el resto de campos. La copia empieza en 0xC7EF, un byte dentro
;   de este bloque
;   0xc7ee..0xc7fb  (13 bytes)
DATA_plantilla_registro_del_jugador:
	defb 0a9h,000h,004h,001h,088h,000h,0f0h,000h,0c0h,000h,000h,000h,000h	; c7ee  .............

; ----------------------------------------------------------------------
; DATOS rectangulo_c7fb: Rectangulo de 3x2 caracteres que 0xC5F7 pone en VRAM
;   0x3A2F (el nombre de la sala).
;   0xc7fb..0xc801  (6 bytes)
DATA_rectangulo_c7fb:
	defb 000h,051h,000h,052h,088h,053h	; c7fb

; ----------------------------------------------------------------------
; DATOS rectangulo_c801: El rectangulo de 3x2 que 0xC4A7 pone en VRAM 0x3A2F.
;   0xc801..0xc807  (6 bytes)
DATA_rectangulo_c801:
	defb 000h,000h,000h,098h,099h,09ah	; c801

; ----------------------------------------------------------------------
; DATOS texto_keyword: guion de texto: destino 0x38CC, 7 letras, "KEYWORD"
;   (cada letra, su ASCII menos 0x20)
;   0xc807..0xc812  (11 bytes)
DATA_texto_keyword:
	defb 0cch,038h,087h,02bh,025h,039h,037h,02fh,032h,024h,000h	; c807  .8.+%97/2$.

; ----------------------------------------------------------------------
; DATOS clave_15: "[CRYSTAL BALL]" (14 caracteres; los corchetes son el 0x3B),
;   la palabra clave del primer grupo
;   0xc812..0xc822  (16 bytes)
DATA_clave_15:
	defb 08eh,03bh,023h,032h,039h,033h,034h,021h,02ch,000h,022h,021h,02ch,02ch,03bh,000h	; c812  ..#2934!,."!,,..

; ----------------------------------------------------------------------
; DATOS clave_30: "NILE RIVER", entre espacios y corchetes: la del segundo
;   grupo
;   0xc822..0xc831  (15 bytes)
DATA_clave_30:
	defb 08dh,000h,03bh,02eh,029h,02ch,025h,000h,032h,029h,036h,025h,032h,03bh,000h	; c822  ....),%.2)6%2..

; ----------------------------------------------------------------------
; DATOS clave_45: "KING SHIP": la del tercero
;   0xc831..0xc83f  (14 bytes)
DATA_clave_45:
	defb 08ch,000h,03bh,02bh,029h,02eh,027h,000h,033h,028h,029h,030h,03bh,000h	; c831  ...+).'.3()0..

; ======================================================================
; CODIGO 0xc83f..0xca7a  (571 bytes)
; ======================================================================


secuencia_4:		; una secuencia por pasos (B = el paso del orden), con nueve sprites en 0xD8C8
	push bc			;c83f
	call 09754h		;c840
	pop bc			;c843
	djnz tras_la_fase_paso_2		;c844   ; paso 1
	ld hl,0cb9fh		;c846   ; el registro del jugador de 0xCB9F...
	ld de,0d934h		;c849   ; ...a 0xD934 (12 bytes)
	ld bc,0000ch		;c84c
	ldir		;c84f
	ld a,001h		;c851   ; y 0xCA52 con 1
	call L_CA52		;c853
	ld hl,0cc55h		;c856   ; nueve sprites de 0xCC55...
	ld de,0d8c8h		;c859   ; ...al buffer de 0xD8C8
	ld bc,00024h		;c85c
	ldir		;c85f
	ld a,003h		;c861   ; 0xD948 = 3
	ld (0d948h),a		;c863
	xor a			;c866   ; 0xD804 a cero
	ld (0d804h),a		;c867
L_C86A:
	jp 08257h		;c86a   ; a avanza_orden de KING.USR: Suma 1 al "orden" (0xD801), el sub-paso dentro de la tarea activa
tras_la_fase_paso_2:		; 0xD804 + 1; el patron de los nueve (0xD4 o 0xD0 segun su bit 4); con su bit 7, otros nueve sprites (0xCC79) y 27 bytes de 0xCC9D a 0xD96C, 0xD804 = 0x38, 0xD96A = 0 y 0xD96B = 0xFF
	djnz tras_la_fase_paso_3		;c86d
	ld hl,0d804h		;c86f
	inc (hl)			;c872
	ld c,(hl)			;c873
	bit 4,c		;c874   ; bit 4...
	ld a,0d4h		;c876   ; ...0xD4...
	jr nz,L_C87C		;c878
	ld a,0d0h		;c87a   ; ...o 0xD0
L_C87C:
	ld b,009h		;c87c   ; nueve sprites
	ld hl,0d8cah		;c87e   ; desde el patron del primero
pon_patron_9:		; el patron A en los nueve sprites, de 4 en 4
	ld (hl),a			;c881
	inc hl			;c882
	inc hl			;c883
	inc hl			;c884
	inc hl			;c885
	djnz pon_patron_9		;c886
	bit 7,c		;c888   ; bit 7: cambio
	ret z			;c88a
	ld hl,0cc79h		;c88b   ; los nueve de 0xCC79
	ld de,0d8c8h		;c88e
	ld bc,00024h		;c891
	ldir		;c894
	ld hl,0cc9dh		;c896   ; 27 bytes de 0xCC9D...
	ld de,0d96ch		;c899   ; ...a 0xD96C
	ld bc,0001bh		;c89c
	ldir		;c89f
	ld a,038h		;c8a1   ; 0xD804 = 0x38
	ld (0d804h),a		;c8a3
	xor a			;c8a6
	ld hl,0d96ah		;c8a7   ; 0xD96A = 0...
	ld (hl),a			;c8aa
	inc hl			;c8ab
	dec a			;c8ac
	ld (hl),a			;c8ad   ; ...0xD96B = 0xFF
L_C8AE:
	jr L_C86A		;c8ae
tras_la_fase_paso_3:		; cuenta 0xD804 hacia atras moviendo los sprites (0xC9D7, 0xCA7C); a cero alterna 0xD96A, sube 0xD96B y toma su cuenta de 0xCCB8; con 0xFF en la tabla, los nueve fuera (Y 0xE0) y 0xD804 = 0x20; con el bit 0 de 0xD96B, alterna el bit 0 de los nueve colores
	djnz tras_la_fase_paso_4		;c8b0
	call mueve_en_la_secuencia		;c8b2   ; mueve
	ld hl,0d804h		;c8b5   ; la cuenta
	dec (hl)			;c8b8
	push hl			;c8b9
	call L_CA7C		;c8ba   ; y 0xCA7C
	pop hl			;c8bd
	ld a,(hl)			;c8be
	or a			;c8bf
	ret nz			;c8c0   ; aun no
	push hl			;c8c1
	ld hl,0d96ah		;c8c2   ; 0xD96A alterna...
	ld a,001h		;c8c5
	xor (hl)			;c8c7
	ld (hl),a			;c8c8
	inc hl			;c8c9   ; ...0xD96B sube...
	ld a,(hl)			;c8ca
	inc a			;c8cb
	ld (hl),a			;c8cc
	ld de,0ccb8h		;c8cd   ; ...y da la cuenta nueva de 0xCCB8
	call 0815bh		;c8d0   ; a suma_a_de de KING.USR: El mismo truco que suma_a_hl pero sobre DE, para cuando el puntero a...
	ld a,(de)			;c8d3
	ld b,a			;c8d4
	inc a			;c8d5
	pop hl			;c8d6
	jr z,fuera_los_9		;c8d7   ; 0xFF: se acabo
	ld (hl),b			;c8d9   ; la cuenta nueva
	ld hl,0d96bh		;c8da   ; 0xD96B impar...
	bit 0,(hl)		;c8dd
	ret z			;c8df
	inc hl			;c8e0   ; ...alterna el bit 0 de los nueve colores
	ld b,009h		;c8e1
L_C8E3:
	ld a,001h		;c8e3   ; alterna el bit 0 del color
	xor (hl)			;c8e5
	ld (hl),a			;c8e6
	inc hl			;c8e7   ; de 3 en 3...
	inc hl			;c8e8
	inc hl			;c8e9
	djnz L_C8E3		;c8ea
	ret			;c8ec
fuera_los_9:		; los nueve sprites a Y 0xE0, 0xD804 = 0x20, y al paso siguiente
	ld a,0e0h		;c8ed
	ld b,009h		;c8ef
	ld hl,0d8cah		;c8f1
L_C8F4:
	ld (hl),a			;c8f4   ; Y en el sprite
	inc hl			;c8f5   ; de 4 en 4
	inc hl			;c8f6
	inc hl			;c8f7
	inc hl			;c8f8
	djnz L_C8F4		;c8f9
	ld a,020h		;c8fb
	ld (0d804h),a		;c8fd
	jr L_C8AE		;c900
tras_la_fase_paso_4:		; espera 0xD804 cuadros y pone los nueve sprites en Y 0xC3
	djnz tras_la_fase_paso_5		;c902
	ld hl,0d804h		;c904
	dec (hl)			;c907
	ret nz			;c908
	ld a,0c3h		;c909   ; Y 0xC3
	ld b,009h		;c90b
	ld hl,0d8c8h		;c90d
L_C910:
	ld (hl),a			;c910   ; Y en el sprite
	inc hl			;c911   ; de 4 en 4
	inc hl			;c912
	inc hl			;c913
	inc hl			;c914
	djnz L_C910		;c915
L_C917:
	jr L_C8AE		;c917
tras_la_fase_paso_5:		; 0xCA3E; con 0xD804 a 0x5F o mas, dos sprites (0xD8C2) fuera y 0xD804 = 0x20
	djnz tras_la_fase_paso_6		;c919
	call L_CA3E		;c91b
	ld a,(0d804h)		;c91e   ; hasta 0x5F
	cp 05fh		;c921
	ret c			;c923
	ld a,0e0h		;c924   ; los dos de 0xD8C2 a Y 0xE0
	ld b,002h		;c926
	ld hl,0d8c2h		;c928
L_C92B:
	ld (hl),a			;c92b   ; Y en el sprite
	inc hl			;c92c   ; de 4 en 4
	inc hl			;c92d
	inc hl			;c92e
	inc hl			;c92f
	djnz L_C92B		;c930
	ld a,020h		;c932
	ld (0d804h),a		;c934
	jr L_C917		;c937
tras_la_fase_paso_6:		; espera 0xD804 cuadros, los dos de 0xD8C0 a Y 0xC3 y 0xD804 = 0x40
	djnz tras_la_fase_paso_7		;c939   ; paso 6
	ld hl,0d804h		;c93b   ; la cuenta
	dec (hl)			;c93e
	ret nz			;c93f
	ld a,0c3h		;c940
	ld b,002h		;c942
	ld hl,0d8c0h		;c944
L_C947:
	ld (hl),a			;c947   ; Y en el sprite
	inc hl			;c948   ; de 4 en 4
	inc hl			;c949
	inc hl			;c94a
	inc hl			;c94b
	djnz L_C947		;c94c
	ld a,040h		;c94e
	ld (0d804h),a		;c950
	jr L_C917		;c953
tras_la_fase_paso_7:		; espera 0xD804 cuadros y pasa a la tarea 8 (0xD800)
	djnz pantalla_final_4		;c955
	ld hl,0d804h		;c957
	dec (hl)			;c95a
	ret nz			;c95b
	ld a,008h		;c95c   ; la tarea 8
	ld (0d800h),a		;c95e
	ret			;c961
pantalla_final_4:		; como la pantalla final de 0xC57E: sprites fuera, la accion pendiente 0x20, el efecto 0x93, el mapa vacio, los guiones 0xCAF3 (0x2480) y 0xCB79 (0x0480), 0xC6DF y 0xCBAB, y diez y cinco rectangulos de 4x2 de las tablas 0xCC27/0xCC3B y 0xCC43/0xCC4D
	call 08549h		;c962   ; a aparca_buffer_de_sprites de KING.USR: Deja en 0xE1 (-31) la Y de las 32 entradas del buffer de sprites de...
	call 084fdh		;c965   ; el temporizador: aun no
	ret p			;c968
	ld a,020h		;c969   ; la accion pendiente 0x20
	call 09a78h		;c96b   ; a guarda_accion_pendiente de KING.USR: Guarda A en 0xD944 (la accion pendiente) y repinta el marcador que...
	ld a,093h		;c96e   ; el efecto 0x93
	call 08eb5h		;c970   ; a reproduce_efecto de KING.USR: Punto de entrada publico (28 llamadas desde el juego)
	call rellena_el_mapa		;c973   ; el mapa vacio...
	ld hl,0cf00h		;c976   ; ...y el buffer de sala a cero
	ld de,0cf01h		;c979
	ld bc,00720h		;c97c
	ld (hl),000h		;c97f
	ldir		;c981
	ld hl,02480h		;c983   ; el guion de 0xCAF3 en 0x2480 (tres tercios)
	ld de,0caf3h		;c986
	call 086e2h		;c989   ; a dibuja_guion_x3_tercios de KING.USR: Ejecuta el mismo guion TRES veces, subiendo VRAM +0x800 cada vez
	ld hl,00480h		;c98c   ; el de 0xCB79 en 0x0480
	ld de,0cb79h		;c98f
	call 086e2h		;c992   ; a dibuja_guion_x3_tercios de KING.USR: Ejecuta el mismo guion TRES veces, subiendo VRAM +0x800 cada vez
	ld de,0c6dfh		;c995   ; 0xC6DF
	call 08705h		;c998   ; a dibuja_guion_con_direccion de KING.USR: Variante de dibuja_guion que primero lee dos bytes de (DE) como...
	ld de,0cbabh		;c99b   ; 0xCBAB
	call 08705h		;c99e   ; a dibuja_guion_con_direccion de KING.USR: Variante de dibuja_guion que primero lee dos bytes de (DE) como...
	ld b,00ah		;c9a1   ; diez rectangulos: posiciones en 0xCC27...
	ld hl,0cc27h		;c9a3
	ld ix,0cc3bh		;c9a6   ; ...y dibujos desde 0xCC3B
	call rectangulos		;c9aa
	ld b,005h		;c9ad   ; y cinco: 0xCC43 y 0xCC4D
	ld hl,0cc43h		;c9af
	ld ix,0cc4dh		;c9b2
	call rectangulos		;c9b6
	call 085efh		;c9b9
	ld hl,0d801h		;c9bc   ; al paso siguiente
	inc (hl)			;c9bf
	ret			;c9c0
rectangulos:		; B rectangulos de 4x2: la posicion VRAM de cada uno de la tabla HL, el dibujo de IX (que avanza)
	push bc			;c9c1
	ld e,(hl)			;c9c2   ; la posicion
	inc hl			;c9c3
	ld d,(hl)			;c9c4
	inc hl			;c9c5
	ex de,hl			;c9c6
	push de			;c9c7
	push ix		;c9c8
	pop de			;c9ca
	ld bc,00402h		;c9cb   ; 4 de ancho, 2 de alto
	call 0ac70h		;c9ce   ; a dibuja_rectangulo_vram de KING.USR: Copia B filas de C bytes desde DE a la tabla de nombres, avanzando 32...
	pop de			;c9d1
	ex de,hl			;c9d2
	pop bc			;c9d3
	djnz rectangulos		;c9d4
	ret			;c9d6
mueve_en_la_secuencia:		; con 0xD934 a cero, la misma cuenta que paso_3 de 0xC45B (0xD945, 0xD93F, el efecto 0x45 y 0xD948); al acabar 0xD948 la repone a 3, 0xD934 = 1, alterna 0xD936 y 0xD940 = 0x10; con 0xD934 puesto, a 0xCA32
	ld hl,098d9h		;c9d7   ; al volver, 0x98D9
	push hl			;c9da
	ld a,(0d934h)		;c9db   ; 0xD934 puesto...
	or a			;c9de
	jr nz,L_CA32		;c9df   ; ...a 0xCA32
	ld hl,0d945h		;c9e1   ; la cuenta de 0xD945
	dec (hl)			;c9e4
	ld a,(hl)			;c9e5
	and 00fh		;c9e6
	jr z,L_C9F6		;c9e8
	ld a,(hl)			;c9ea
	bit 4,a		;c9eb
	ld a,009h		;c9ed
	jr z,L_C9F2		;c9ef
	dec a			;c9f1
L_C9F2:
	ld (0d93fh),a		;c9f2
	ret			;c9f5
L_C9F6:
	ld a,(hl)			;c9f6   ; bit 4 de la cuenta: 4 u 8
	bit 4,a		;c9f7
	ld b,004h		;c9f9
	jr nz,recarga_4		;c9fb
	ld b,008h		;c9fd
	push bc			;c9ff
	push hl			;ca00
	ld hl,0d948h		;ca01   ; 0xD948 - 1...
	dec (hl)			;ca04
	ld a,045h		;ca05   ; ...con el efecto 0x45
	call 08eb5h		;ca07   ; a reproduce_efecto de KING.USR: Punto de entrada publico (28 llamadas desde el juego)
	pop hl			;ca0a
	pop bc			;ca0b
recarga_4:		; como recarga_la_cuenta (0xC48C), y al llegar 0xD948 a cero la repone a 3 y cambia de sentido (0xD936)
	ld a,(hl)			;ca0c
	and 0f0h		;ca0d
	or b			;ca0f
	xor 010h		;ca10
	ld (hl),a			;ca12
	ld a,(0d948h)		;ca13
	and a			;ca16
	ret nz			;ca17
	ld a,003h		;ca18   ; 0xD948 = 3 otra vez
	ld (0d948h),a		;ca1a
	ld a,001h		;ca1d   ; 0xD934 = 1
	ld (0d934h),a		;ca1f
	ld hl,0d936h		;ca22   ; alterna 0xD936
	xor (hl)			;ca25
	ld (hl),a			;ca26
	ld a,010h		;ca27   ; 0xD940 = 0x10
	ld (0d940h),a		;ca29
	ld a,001h		;ca2c
	call L_C9F2		;ca2e
	ret			;ca31
L_CA32:
	ld hl,0d940h		;ca32   ; la cuenta de 0xD940
	dec (hl)			;ca35
	ld a,(hl)			;ca36
	or a			;ca37   ; aun no
	ret nz			;ca38
	xor a			;ca39
	ld (0d934h),a		;ca3a
	ret			;ca3d
L_CA3E:
	ld hl,0d804h		;ca3e   ; 0xD804 + 1
	inc (hl)			;ca41
	ld a,020h		;ca42   ; a los 0x20...
	cp (hl)			;ca44
	jr nz,L_CA4C		;ca45
	ld a,016h		;ca47   ; ...el efecto 0x16
	call 08eb5h		;ca49   ; a reproduce_efecto de KING.USR: Punto de entrada publico (28 llamadas desde el juego)
L_CA4C:
	xor a			;ca4c
	bit 5,(hl)		;ca4d
	jr nz,L_CA52		;ca4f
	inc a			;ca51
L_CA52:
	ld hl,0d937h		;ca52   ; la X del jugador
	ld c,(hl)			;ca55
	inc hl			;ca56
	inc hl			;ca57
	ld b,(hl)			;ca58   ; su Y
	ld hl,0d8c0h		;ca59
	dec c			;ca5c
	dec c			;ca5d
	or a			;ca5e
	jr nz,L_CA63		;ca5f
	dec c			;ca61
	dec c			;ca62
L_CA63:
	ld de,0ca7ah		;ca63
	call 0815bh		;ca66   ; a suma_a_de de KING.USR: El mismo truco que suma_a_hl pero sobre DE, para cuando el puntero a...
	ld a,(de)			;ca69
	ld d,a			;ca6a
	call L_CA6E		;ca6b
L_CA6E:
	ld (hl),c			;ca6e   ; la Y
	inc hl			;ca6f
	ld (hl),b			;ca70   ; la X
	inc hl			;ca71
	ld a,d			;ca72   ; el patron
	ld (hl),a			;ca73
	add a,004h		;ca74
	ld d,a			;ca76
	inc hl			;ca77
	inc hl			;ca78
	ret			;ca79

; ----------------------------------------------------------------------
; DATOS patrones_ca7a: Dos patrones (0xC0, 0xC8) que 0xCA63 escoge por
;   suma_a_de.
;   0xca7a..0xca7c  (2 bytes)
DATA_patrones_ca7a:
	defb 0c0h,0c8h	; ca7a

; ======================================================================
; CODIGO 0xca7c..0xcaeb  (111 bytes)
; ======================================================================


L_CA7C:
	ld a,(0d96ah)		;ca7c   ; 0xD96A...
	or a			;ca7f
	ld a,(0d804h)		;ca80   ; ...y la cuenta de 0xD804
	jr nz,L_CAD6		;ca83   ; 0xD96A puesto: a 0xCAD6
	bit 0,a		;ca85   ; cuadros impares: nada
	ret nz			;ca87
	ld b,009h		;ca88
	ld ix,0d96ch		;ca8a
	ld hl,0d8c8h		;ca8e
L_CA91:
	push bc			;ca91   ; una de las nueve
	ld a,(ix+000h)		;ca92   ; su estado
	push af			;ca95
	bit 0,a		;ca96   ; bit 0: sube; si no, baja
	jr z,L_CA9F		;ca98
	dec (ix+002h)		;ca9a
	jr L_CAA2		;ca9d
L_CA9F:
	inc (ix+002h)		;ca9f
L_CAA2:
	ld a,(ix+002h)		;caa2   ; la Y del sprite, / 4...
	rra			;caa5
	rra			;caa6
	and 007h		;caa7   ; ...ocho dibujos
	ld c,(ix+001h)		;caa9
	ld b,(ix+002h)		;caac
	dec c			;caaf
	dec c			;cab0
	push af			;cab1
	rra			;cab2
	jr c,L_CAB6		;cab3
	inc c			;cab5
L_CAB6:
	pop af			;cab6   ; el patron de la tabla 0xCAEB
	ld de,0caebh		;cab7
	call 0815bh		;caba   ; a suma_a_de de KING.USR: El mismo truco que suma_a_hl pero sobre DE, para cuando el puntero a...
	ld a,(de)			;cabd
	ld d,a			;cabe
	ld (hl),c			;cabf   ; la Y al sprite
	inc hl			;cac0
	ld (hl),b			;cac1   ; la X
	inc hl			;cac2
	pop af			;cac3
	rra			;cac4   ; impar...
	ld a,d			;cac5
	jr nc,L_CACA		;cac6
	add a,060h		;cac8   ; ...+ 0x60
L_CACA:
	ld (hl),a			;caca   ; el patron (+ 0x60 en impares)
	inc hl			;cacb
	inc hl			;cacc
	ld de,00003h		;cacd   ; la siguiente entrada de 0xD96C, 3 bytes mas alla
	add ix,de		;cad0
	pop bc			;cad2
	djnz L_CA91		;cad3
	ret			;cad5
L_CAD6:
	bit 4,a		;cad6
	ld c,030h		;cad8
	jr nz,L_CADE		;cada
	ld c,090h		;cadc
L_CADE:
	ld b,009h		;cade
	ld hl,0d8cah		;cae0
L_CAE3:
	ld (hl),c			;cae3   ; Y
	inc hl			;cae4
	inc hl			;cae5
	inc hl			;cae6
	inc hl			;cae7
	djnz L_CAE3		;cae8
	ret			;caea

; ----------------------------------------------------------------------
; DATOS datos_caeb: 180 bytes antes del registro del jugador; empiezan como
;   patrones_del_enemigo (0x70B6 del cartucho, 8 de 11 bytes iguales); ninguna
;   instruccion trazada apunta a 0xCAEB.
;   0xcaeb..0xcb9f  (180 bytes)
DATA_datos_caeb:
	defb 02ch,028h,030h,02ch,028h,030h,028h,030h,09fh,0feh,0feh,0feh,000h,0efh,0efh,0efh	; caeb  ,(0,(0(0........
	defb 000h,0feh,0feh,0feh,000h,0efh,0efh,0efh,000h,0feh,0feh,0feh,000h,0efh,0efh,0efh	; cafb  ................
	defb 000h,007h,006h,03eh,030h,0efh,0efh,0efh,005h,000h,09bh,001h,001h,00fh,00eh,07eh	; cb0b  ...>0..........~
	defb 07eh,0feh,000h,0efh,0efh,0efh,000h,000h,000h,003h,002h,01fh,01fh,0efh,0e0h,0e0h	; cb1b  ~...............
	defb 0e0h,0fch,00ch,0efh,0efh,0efh,005h,000h,0c4h,080h,080h,0f0h,010h,0feh,0feh,0ffh	; cb2b  ................
	defb 000h,0efh,0efh,0efh,000h,000h,000h,0c0h,040h,0f8h,0e8h,0efh,00fh,07fh,080h,080h	; cb3b  ........@.......
	defb 07fh,07fh,080h,080h,07fh,0feh,001h,001h,0feh,0feh,001h,001h,0feh,000h,000h,000h	; cb4b  ................
	defb 01fh,030h,000h,060h,0c0h,000h,000h,000h,0f8h,00ch,000h,006h,003h,0c0h,0c0h,000h	; cb5b  .0.`............
	defb 0c0h,0c0h,000h,0c0h,0c0h,003h,003h,000h,003h,003h,000h,003h,003h,000h,090h,060h	; cb6b  ...............`
	defb 060h,090h,090h,060h,060h,090h,090h,0e0h,050h,070h,070h,050h,050h,070h,070h,049h	; cb7b  `..``...PppPPppI
	defb 0e0h,08fh,0a0h,0a0h,0f0h,0e0h,0a0h,0a0h,0f0h,0e0h,0a0h,0a0h,0f0h,0e0h,0a0h,0a0h	; cb8b  ................
	defb 0f0h,020h,040h,000h	; cb9b

; ----------------------------------------------------------------------
; DATOS registro_del_jugador_inicial: Los 12 bytes que 0xC846 copia a 0xD934:
;   el registro del jugador al empezar.
;   0xcb9f..0xcbab  (12 bytes)
DATA_registro_del_jugador_inicial:
	defb 000h,004h,001h,021h,000h,078h,000h,0c0h,000h,000h,000h,000h	; cb9f  ...!.x......

; ----------------------------------------------------------------------
; DATOS datos_cbab: 170 bytes entre el registro del jugador y los sprites;
;   ninguna instruccion trazada apunta aqui.
;   0xcbab..0xcc55  (170 bytes)
DATA_datos_cbab:
	defb 040h,038h,021h,090h,01eh,000h,002h,090h,01eh,000h,002h,090h,01eh,000h,002h,090h	; cbab  @8!.............
	defb 01eh,091h,002h,090h,01eh,000h,002h,090h,01eh,000h,002h,090h,01eh,000h,002h,090h	; cbbb  ................
	defb 01eh,091h,002h,090h,01eh,000h,002h,090h,01eh,000h,002h,090h,01eh,000h,002h,090h	; cbcb  ................
	defb 01eh,091h,002h,090h,01eh,000h,002h,090h,01eh,000h,002h,090h,01eh,000h,002h,090h	; cbdb  ................
	defb 004h,000h,082h,094h,093h,012h,091h,082h,097h,098h,004h,000h,002h,090h,003h,000h	; cbeb  ................
	defb 083h,096h,095h,092h,012h,091h,083h,092h,099h,09ah,003h,000h,085h,090h,090h,000h	; cbfb  ................
	defb 094h,093h,003h,092h,012h,091h,003h,092h,087h,097h,098h,000h,090h,090h,096h,095h	; cc0b  ................
	defb 004h,092h,012h,091h,004h,092h,082h,099h,09ah,021h,090h,000h,06fh,038h,0eah,038h	; cc1b  .........!..o8.8
	defb 0f4h,038h,064h,039h,06fh,039h,07ah,039h,0eah,039h,0edh,039h,0f1h,039h,0f4h,039h	; cc2b  .8d9o9z9.9.9.9.9
	defb 09dh,09eh,09fh,0a0h,09fh,0a0h,091h,091h,0cfh,038h,04ah,039h,054h,039h,0c7h,039h	; cc3b  .........8J9T9.9
	defb 0d7h,039h,09bh,09ch,09bh,09ch,09bh,09ch,09bh,09ch	; cc4b  .9........

; ----------------------------------------------------------------------
; DATOS nueve_sprites_1: Nueve sprites (36 bytes) que 0xC856 copia al buffer
;   de 0xD8C8.
;   0xcc55..0xcc79  (36 bytes)
DATA_nueve_sprites_1:
	defb 040h,050h,0d0h,00fh,040h,0a0h,0d0h,00fh,060h,020h,0d0h,00fh,060h,078h,0d0h,00fh	; cc55  @P..@...` ..`x..
	defb 060h,0d0h,0d0h,00fh,080h,050h,0d0h,00fh,080h,068h,0d0h,00fh,080h,088h,0d0h,00fh	; cc65  `....P...h......
	defb 080h,0a0h,0d0h,00fh	; cc75

; ----------------------------------------------------------------------
; DATOS nueve_sprites_2: Otros nueve que 0xC88B copia al mismo buffer cuando
;   sale el bit 7.
;   0xcc79..0xcc9d  (36 bytes)
DATA_nueve_sprites_2:
	defb 040h,050h,030h,00fh,040h,0a0h,030h,00fh,060h,020h,090h,00fh,060h,078h,090h,00fh	; cc79  @P0.@.0.` ..`x..
	defb 060h,0d0h,090h,00fh,080h,050h,030h,00fh,080h,068h,030h,00fh,080h,088h,030h,00fh	; cc89  `....P0..h0...0.
	defb 080h,0a0h,030h,00fh	; cc99

; ----------------------------------------------------------------------
; DATOS datos_cc9d: Los 27 bytes que el paso 2 copia a 0xD96C, y siete mas.
;   0xcc9d..0xccbf  (34 bytes)
DATA_datos_cc9d:
	defb 000h,040h,050h,000h,040h,0a0h,001h,060h,020h,001h,060h,078h,001h,060h,0d0h,000h	; cc9d  .@P.@..` .`x.`..
	defb 080h,050h,000h,080h,068h,000h,080h,088h,000h,080h,0a0h,040h,070h,040h,070h,040h	; ccad  .P..h......@p@p@
	defb 038h,0ffh	; ccbd

; ======================================================================
; CODIGO 0xccbf..0xce04  (325 bytes)
; ======================================================================


L_CCBF:
	ld hl,0dc92h		;ccbf   ; 0xDC92-0xDCA1 a cero...
	ld (0dc90h),hl		;ccc2   ; ...y el puntero de la entrada al principio
	ld de,0dc93h		;ccc5
	ld bc,0000fh		;ccc8
	ld (hl),000h		;cccb
	ldir		;cccd
	or a			;cccf
	ret			;ccd0
entrada_de_claves:		; con el bit 6 de 0xD802, Ctrl+K abre una entrada de texto ("KEYWORD"): las letras van a 0xDC92 (hasta 16) y, con RETURN, se comparan con las cuatro claves de 0xCE30: CRYSTAL BALL (a la fase 16), NILE RIVER (31), KING SHIP (46) y YOSHITAKA ITOH (60)
	ld a,(0d802h)		;ccd1   ; 0xD802...
	or a			;ccd4
	bit 6,a		;ccd5   ; ...bit 6: si no, nada
	ret z			;ccd7
	ld hl,0dc80h		;ccd8   ; 0xDC80 bit 7: la entrada ya esta abierta
	bit 7,(hl)		;ccdb
	jr nz,teclea		;ccdd
	ld a,006h		;ccdf   ; fila 6, bit 1: Ctrl
	call 00141h		;cce1   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	bit 1,a		;cce4
	jr nz,L_CD20		;cce6
	ld a,004h		;cce8   ; fila 4, bit 0: la K
	call 00141h		;ccea   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	bit 0,a		;cced
	jr nz,L_CD20		;ccef
	set 7,(hl)		;ccf1   ; Ctrl+K: se abre
	ld de,0dc88h		;ccf3   ; los 4 bytes de 0xCE70 a 0xDC88
	ld hl,0ce70h		;ccf6
	ld bc,00004h		;ccf9
	ldir		;ccfc
	jr L_CCBF		;ccfe
teclea:		; con el bit 4 de 0xD808 (la barra) un espacio; si no, la tecla de 0xCDB5; la letra va a 0xDC92 y, con 16, se cierra
	ld a,(0d808h)		;cd00   ; 0xD808 bit 4...
	bit 4,a		;cd03
	ld a,000h		;cd05   ; ...un espacio (0)
	jr nz,L_CD0F		;cd07
	call lee_tecla		;cd09   ; la tecla pulsada
	or a			;cd0c
	jr z,pinta_la_entrada		;cd0d   ; ninguna: pinta y mira RETURN
L_CD0F:
	ld hl,(0dc90h)		;cd0f   ; a su sitio en 0xDC92
	ld (hl),a			;cd12
	inc hl			;cd13
	ld (0dc90h),hl		;cd14
	ld bc,0dca3h		;cd17   ; hasta 16
	sbc hl,bc		;cd1a
	jr nc,cierra_la_entrada		;cd1c
L_CD1E:
	scf			;cd1e   ; acarreo: la entrada sigue
	ret			;cd1f
L_CD20:
	or a			;cd20
	ret			;cd21
pinta_la_entrada:		; el recuadro (0xCE7D, 18x5 en 0x3947), "KEYWORD" (0xCE74, en 0x3969) y lo tecleado (0xDC92, en 0x39A8); con RETURN (fila 7 bit 7) compara con las claves
	ld de,0ce7dh		;cd22   ; el recuadro...
	ld hl,03947h		;cd25   ; ...en la fila 10, columna 7...
	ld bc,00512h		;cd28   ; ...5 filas de 18
	call tabla_del_juego		;cd2b
	ld de,0ce74h		;cd2e   ; "KEYWORD"
	ld bc,00009h		;cd31
	ld hl,03969h		;cd34
	call 086b1h		;cd37   ; a copia_guion_a_vram de KING.USR: Arma VRAM en HL y copia BC bytes de (DE) tal cual, sin repetir
	ld de,0dc92h		;cd3a   ; lo tecleado
	ld bc,00010h		;cd3d
	ld hl,039a8h		;cd40
	call 086b1h		;cd43   ; a copia_guion_a_vram de KING.USR: Arma VRAM en HL y copia BC bytes de (DE) tal cual, sin repetir
	ld a,007h		;cd46   ; fila 7...
	call 00141h		;cd48   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	bit 7,a		;cd4b   ; ...bit 7: RETURN
	jr nz,L_CD1E		;cd4d
	ld de,0ce30h		;cd4f   ; CRYSTAL BALL?
	call compara_clave		;cd52
	jr nz,otras_claves		;cd55
	ld hl,00110h		;cd57   ; la fase 16 (0xD855) y 0xD856 = 1
	ld (0d855h),hl		;cd5a
a_la_fase_de_la_clave:		; 0xABBB y 0xD857 = 2; despues 0xD80D = 1 y la entrada se cierra
	call 0abbbh		;cd5d
	ld a,002h		;cd60
	ld (0d857h),a		;cd62
cierra_la_entrada:		; 0xD80D = 1 y el bit 7 de 0xDC80 a cero
	ld a,001h		;cd65
	ld (0d80dh),a		;cd67
	ld hl,0dc80h		;cd6a
	res 7,(hl)		;cd6d
	jp L_CCBF		;cd6f
otras_claves:		; NILE RIVER: fase 31 (0x1F), 0xD856 = 4; KING SHIP: fase 46 (0x2E), 0xD856 = 1; YOSHITAKA ITOH: fase 60 (0x3C) y 0xD856 = 8 (0xD857 = 4, que a_la_fase_de_la_clave deja en 2); ninguna: se cierra sin cambiar nada
	ld de,0ce40h		;cd72   ; NILE RIVER?
	call compara_clave		;cd75
	jr nz,L_CD82		;cd78
	ld hl,0041fh		;cd7a   ; la fase 31, 0xD856 = 4
	ld (0d855h),hl		;cd7d
	jr a_la_fase_de_la_clave		;cd80
L_CD82:
	ld de,0ce50h		;cd82   ; KING SHIP?
	call compara_clave		;cd85
	jr nz,L_CD92		;cd88
	ld hl,0012eh		;cd8a   ; la fase 46, 0xD856 = 1
	ld (0d855h),hl		;cd8d
	jr a_la_fase_de_la_clave		;cd90
L_CD92:
	ld de,0ce60h		;cd92   ; YOSHITAKA ITOH?
	call compara_clave		;cd95
	jr nz,cierra_la_entrada		;cd98
	ld hl,0013ch		;cd9a   ; la fase 60...
	ld (0d855h),hl		;cd9d
	ld hl,00408h		;cda0   ; ...0xD856 = 8 y 0xD857 = 4
	ld (0d856h),hl		;cda3
	jr a_la_fase_de_la_clave		;cda6
compara_clave:		; Z si los 16 bytes de DE son los de 0xDC92
	ld hl,0dc92h		;cda8
	ld b,010h		;cdab
L_CDAD:
	ld a,(de)			;cdad   ; un byte de la clave
	cp (hl)			;cdae   ; contra lo tecleado
	ret nz			;cdaf
	inc hl			;cdb0
	inc de			;cdb1
	djnz L_CDAD		;cdb2
	ret			;cdb4
lee_tecla:		; A = el caracter de la tecla recien pulsada (filas 2 a 5 de la matriz contra las de antes, por la mascara de 0xCE2C y la tabla de 0xCE04), 0 si ninguna
	ld hl,0dc88h		;cdb5   ; lo de antes a 0xDC8C
	ld de,0dc8ch		;cdb8
	ld bc,00004h		;cdbb
	ldir		;cdbe
	ld hl,0ce2ch		;cdc0   ; la mascara de cada fila
	ld de,0dc88h		;cdc3
	ld a,002h		;cdc6   ; desde la fila 2
L_CDC8:
	push af			;cdc8
	call 00141h		;cdc9   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix | la fila
	cpl			;cdcc   ; a 1 lo pulsado, con su mascara
	and (hl)			;cdcd
	ld (de),a			;cdce
	inc hl			;cdcf
	inc de			;cdd0
	pop af			;cdd1
	inc a			;cdd2
	cp 006h		;cdd3   ; hasta la 5
	jr nz,L_CDC8		;cdd5
	ld bc,00400h		;cdd7   ; cuatro filas
	ld hl,0dc88h		;cdda
L_CDDD:
	ld a,(de)			;cddd   ; lo de antes...
	cpl			;cdde
	and (hl)			;cddf   ; ...y lo de ahora: recien pulsado
	jr nz,tecla_a_caracter		;cde0
	inc hl			;cde2
	inc de			;cde3
	inc c			;cde4
	djnz L_CDDD		;cde5
	ret			;cde7
tecla_a_caracter:		; el caracter de la tabla de esa fila (0xCE04) por el bit pulsado
	ld d,a			;cde8   ; D = los bits pulsados
	ld a,c			;cde9   ; la fila
	add a,a			;cdea
	ld hl,0ce04h		;cdeb
	call 08156h		;cdee   ; a suma_a_hl de KING.USR: HL += A con acarreo a H
	ld a,(hl)			;cdf1
	inc hl			;cdf2
	ld h,(hl)			;cdf3
	ld l,a			;cdf4
	ld a,d			;cdf5
	ld c,000h		;cdf6
L_CDF8:
	rrca			;cdf8   ; el numero del bit
	jr c,L_CDFE		;cdf9
	inc c			;cdfb
	jr L_CDF8		;cdfc
L_CDFE:
	ld a,c			;cdfe
	call 08156h		;cdff   ; a suma_a_hl de KING.USR: HL += A con acarreo a H
	ld a,(hl)			;ce02   ; el caracter
	ret			;ce03

; ----------------------------------------------------------------------
; DATOS filas_de_teclas: Cuatro punteros (0xCE0C, 0xCE14, 0xCE1C, 0xCE24): el
;   caracter de cada bit en las filas 2 a 5 de la matriz (tecla_a_caracter,
;   0xCDEB).
;   0xce04..0xce0c  (8 bytes)
DATA_filas_de_teclas:
	defb 00ch,0ceh,014h,0ceh,01ch,0ceh,024h,0ceh	; ce04  ......$.

; ----------------------------------------------------------------------
; DATOS caracteres_de_teclas: Los caracteres de esas cuatro filas, ocho por
;   fila (0 = ninguno).
;   0xce0c..0xce2c  (32 bytes)
DATA_caracteres_de_teclas:
	defb 000h,000h,000h,000h,000h,000h,021h,022h,023h,024h,025h,026h,027h,028h,029h,02ah	; ce0c  ......!"#$%&'()*
	defb 02bh,02ch,02dh,02eh,02fh,030h,031h,032h,033h,034h,035h,036h,037h,038h,039h,03ah	; ce1c  +,-./0123456789:

; ----------------------------------------------------------------------
; DATOS mascaras_de_filas: La mascara de cada fila (C0 FF FF FF), por 0xCDC0.
;   0xce2c..0xce30  (4 bytes)
DATA_mascaras_de_filas:
	defb 0c0h,0ffh,0ffh,0ffh	; ce2c

; ----------------------------------------------------------------------
; DATOS claves: las cuatro claves, 16 bytes cada una (letra = ASCII - 0x20):
;   "CRYSTAL BALL", "NILE RIVER", "KING SHIP" y "YOSHITAKA ITOH"; la cuarta no
;   sale en ninguna pantalla
;   0xce30..0xce70  (64 bytes)
DATA_claves:
	defb 023h,032h,039h,033h,034h,021h,02ch,000h,022h,021h,02ch,02ch,000h,000h,000h,000h	; ce30  #2934!,."!,,....
	defb 02eh,029h,02ch,025h,000h,032h,029h,036h,025h,032h,000h,000h,000h,000h,000h,000h	; ce40  .),%.2)6%2......
	defb 02bh,029h,02eh,027h,000h,033h,028h,029h,030h,000h,000h,000h,000h,000h,000h,000h	; ce50  +).'.3()0.......
	defb 039h,02fh,033h,028h,029h,034h,021h,02bh,021h,000h,029h,034h,02fh,028h,000h,000h	; ce60  9/3()4!+!.)4/(..

; ----------------------------------------------------------------------
; DATOS textos_entrada: 4 bytes que se copian a 0xDC88 y "KEYWORD" para la
;   entrada
;   0xce70..0xce7d  (13 bytes)
DATA_textos_entrada:
	defb 000h,000h,001h,000h,02bh,025h,039h,037h,02fh,032h,024h,000h,01ch	; ce70  ....+%97/2$..

; ----------------------------------------------------------------------
; DATOS recuadro_de_claves: El recuadro de la entrada de claves: 18 x 5 = 90
;   ceros que pinta_la_entrada (0xCD22) pone en VRAM 0x3947; detras, un 0xFF
;   en 0xCED7, el ultimo byte que carga el BLOAD.
;   0xce7d..0xced8  (91 bytes)
DATA_recuadro_de_claves:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ce7d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ce8d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ce9d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; cead  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; cebd  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0ffh	; cecd  ...........

; ----------------------------------------------------------------------
; DATOS byte_de_mas: Un byte mas del fichero (0x01) que el BLOAD no carga: la
;   cabecera acaba en 0xCED7 (como en KING.USR).
;   0xced8..0xced9  (1 bytes)
DATA_byte_de_mas:
	defb 001h	; ced8

; ----------------------------------------------------------------------
; DATOS fuera_del_fichero: Fuera del fichero (5.554 bytes en la FAT): el resto
;   de su ultimo sector en el disco.
;   0xced9..0xd126  (589 bytes)
DATA_fuera_del_fichero:
	defb 001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,0bfh,0c2h,0c6h	; ced9  ................
	defb 0c6h,0c1h,0c2h,0c6h,0c6h,0c1h,0c2h,0c6h,0c6h,0c1h,0c0h,001h,001h,001h,001h,001h	; cee9  ................
	defb 001h,001h,001h,001h,001h,001h,001h,001h,001h,0c8h,001h,001h,001h,001h,001h,001h	; cef9  ................
	defb 001h,001h,001h,001h,001h,001h,001h,001h,001h,0c8h,001h,001h,001h,001h,001h,0c3h	; cf09  ................
	defb 0c6h,0c1h,0c2h,0c6h,0c6h,0c1h,0c2h,0c6h,0c6h,0c1h,0c0h,001h,001h,0e5h,0e5h,0e5h	; cf19  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; cf29  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; cf39  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; cf49  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; cf59  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; cf69  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; cf79  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; cf89  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; cf99  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; cfa9  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; cfb9  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; cfc9  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; cfd9  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; cfe9  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; cff9  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; d009  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; d019  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; d029  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; d039  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; d049  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; d059  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; d069  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; d079  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; d089  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; d099  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; d0a9  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; d0b9  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; d0c9  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; d0d9  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; d0e9  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; d0f9  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; d109  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; d119  .............
