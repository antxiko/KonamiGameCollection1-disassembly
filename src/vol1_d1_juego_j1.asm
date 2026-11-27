; ==========================================================================
; Konami Game Collection - vol1_d1 - juego_j1 (se ejecuta en 0x4000)
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x04000


; ----------------------------------------------------------------------
; Direcciones que solo aparecen como VALOR -en un `ld`, no en
; un salto-: son punteros que el codigo se pasa o numeros que
; casualmente coinciden con una direccion. No hay nada que
; trazar en ellas; el equ existe para que el listado ensamble.
; ----------------------------------------------------------------------
l4f78h:	equ 0x04f78

; ======================================================================
; CODIGO 0x4000..0x40b6  (182 bytes)
; ======================================================================


L_4000:
	di			;4000   ; DISCO: 9 bytes distintos del cartucho, con bytes de mas o de menos
	ld sp,0e400h		;4001
	ld a,0c9h		;4004
	ld (0fd9fh),a		;4006
	ld hl,0e000h		;4009   ; Borra los 2 KB de 0xE000-0xE7FF, que es donde vive todo el estado
	ld de,0e001h		;400c
	ld bc,007ffh		;400f
	ld (hl),000h		;4012
	ldir		;4014
	call 0c8bch		;4016   ; DISCO: 23 bytes distintos del cartucho, con bytes de mas o de menos (tras INIT)
	di			;4019
	ld a,0c3h		;401a
	ld (0fd9ah),a		;401c
	ld hl,0c800h		;401f
	ld (0fd9bh),hl		;4022
	ld a,001h		;4025   ; Estado 1: arranca. El cerrojo de 0xE005 se pone para que la interrupcion no entre todavia
	ld (0e005h),a		;4027
	call ARRANCA_MAQUINA		;402a   ; Registros del VDP, PSG y VRAM a cero
	di			;402d
	xor a			;402e
	ld (0e005h),a		;402f
	inc a			;4032
	ld (0e000h),a		;4033   ; Estado 1 en 0xE000; ya puede empezar la maquina de estados
	call 0013eh		;4036   ; BIOS RDVDP - Reads VDP status register | DISCO: 10 bytes distintos del cartucho, con bytes de mas o de menos (tras INIT)
	ei			;4039
L_403A:
	jr L_403A		;403a
DESPACHA:		; Salta al destino A de la tabla que va detras del CALL
	add a,a			;403c   ; el indice por dos, que la tabla es de palabras
	pop hl			;403d   ; La direccion de retorno es la tabla
	call SUMA_A_HL		;403e
	ld e,(hl)			;4041   ; la palabra apuntada es el destino, y el `jp (hl)` salta sin volver aqui
	inc hl			;4042
	ld d,(hl)			;4043
	ex de,hl			;4044
	jp (hl)			;4045

; ----------------------------------------------------------------------
; ----------------------------------------------------------------------
; LOS MANDOS
; ----------------------------------------------------------------------
; Tres fuentes distintas segun 0xE002:
; bit 6 a 0  -> no hay partida: los mandos se leen de una
; GRABACION que va en la propia ROM (la demo)
; bit 4 a 1  -> teclado, leyendo la matriz
; bit 4 a 0  -> joystick, por el registro 14 del PSG
; Las tres acaban en 0x405F, que guarda la lectura de este
; fotograma en 0xE009 y la del anterior en 0xE008.
; ----------------------------------------------------------------------
LEE_MANDOS:		; Deja en 0xE009 lo pulsado ahora y en 0xE008 lo de antes
	ld a,(0e000h)		;4046   ; antes del estado 7 no hay nada que leer: no se juega
	cp 007h		;4049   ; Antes del estado 7 (la demo) no se lee nada
	ret c			;404b
	ld a,(0e002h)		;404c
	bit 6,a		;404f   ; Bit 6 de 0xE002: sin partida, los mandos salen de la grabacion de la demo
	jr z,LEE_MANDOS_GRABADOS		;4051
	bit 4,a		;4053
	jr nz,LEE_TECLADO		;4055
	ld a,00eh		;4057
	call 00096h		;4059   ; BIOS RDPSG - Reads value from PSG-register | Registro 14 del PSG: el puerto del joystick
	cpl			;405c
	and 03fh		;405d   ; Bits 0-3 direcciones, 4 y 5 gatillos, en logica positiva
GUARDA_MANDOS:		; 0xE009 = ahora, 0xE008 = el fotograma anterior
	ld hl,0e009h		;405f
	ld c,(hl)			;4062   ; C hace de tercera mano: lo que estaba en 0xE009 baja a 0xE008 sin tocar A
	ld (hl),a			;4063
	dec hl			;4064
	ld (hl),c			;4065
	ret			;4066
LEE_TECLADO:		; Monta con las filas 7 y 8 de la matriz el mismo mapa de bits que el joystick
	ld a,007h		;4067
	call 00141h		;4069   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix | Fila 7: flechas arriba y ...
	cpl			;406c   ; El `cpl` endereza la logica negativa de SNSMAT y la rotacion baja la tecla al bit 5: el segundo gatillo
	rrca			;406d
	and 020h		;406e
	ld e,a			;4070
	ld a,008h		;4071
	call 00141h		;4073   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix | Fila 8: el resto de flechas y la barra espaciadora
	cpl			;4076
	rrca			;4077
	rrca			;4078
	ld b,a			;4079
	and 004h		;407a   ; Tres tandas de rotaciones recolocan la fila 8 en el mapa del joystick: izquierda al bit 2, derecha y espacio al 3 y al 4, arriba y abajo al 0 y al 1
	or e			;407c
	ld c,a			;407d
	ld a,b			;407e
	rrca			;407f
	rrca			;4080
	ld b,a			;4081
	and 018h		;4082
	or c			;4084
	ld c,a			;4085
	ld a,b			;4086
	rrca			;4087
	and 003h		;4088
	or c			;408a
	jr GUARDA_MANDOS		;408b

; ----------------------------------------------------------------------
; ----------------------------------------------------------------------
; LA DEMO SE JUEGA SOLA CON UNA GRABACION
; ----------------------------------------------------------------------
; 0xE0EC apunta a una tira de bytes de la ROM (empieza en
; 0x6B12, ver 0x41AC del cartucho). Cada 32 fotogramas coge el siguiente y
; lo usa de "lo pulsado"; entre medias repite el nibble bajo de
; la lectura anterior. O sea que la partida de demostracion no
; la juega ninguna inteligencia: va grabada.
; ----------------------------------------------------------------------
LEE_MANDOS_GRABADOS:		; Los mandos de la demo, leidos de la ROM
	ld de,(0e0ech)		;408d
	ld hl,0e0ebh		;4091
	inc (hl)			;4094   ; 0xE0EB es el contador; solo cada 32 fotogramas se avanza
	ld a,(hl)			;4095
	and 01fh		;4096
	jr nz,REPITE_MANDO		;4098
	ld a,(de)			;409a
	inc de			;409b
	ld (0e0ech),de		;409c
	jr GUARDA_MANDOS		;40a0
REPITE_MANDO:		; Entre byte y byte se mantiene la direccion anterior
	ld a,(0e009h)		;40a2
	and 00fh		;40a5
	jr GUARDA_MANDOS		;40a7
PASO_DE_JUEGO:		; Un paso de la maquina de estados: cuenta el fotograma y despacha por 0xE000
	ld hl,0e003h		;40a9   ; DISCO: 105 bytes distintos del cartucho, con bytes de mas o de menos (tras datos tres_bytes_jp_cero) | 0xE003 es el contador de fotogramas, y se usa de reloj por todo el juego
	inc (hl)			;40ac
	call MIRA_TECLAS_1_2		;40ad   ; Mira si se ha pulsado 1 o 2 para empezar la partida
	ld a,(0e000h)		;40b0
	call DESPACHA		;40b3

; ----------------------------------------------------------------------
; DATOS tabla_de_estados: los 16 estados del juego (0xE000) que reparte
;   DESPACHA desde 0x40B3: ESTADO_00_PARADO, ESTADO_01_ARRANCA...
;   ESTADO_08_MENU... ESTADO_15_MAPA
;   0x40b6..0x40d6  (32 bytes)
DATA_tabla_de_estados:
	defw 040d6h,040d7h,040ddh,040e0h,040e6h,040f4h,040fch,04103h	; 40b6
	defw 04152h,041beh,04200h,04219h,0423fh,04264h,04275h,0486bh	; 40c6

; ======================================================================
; CODIGO 0x40d6..0x4109  (51 bytes)
; ======================================================================


ESTADO_00_PARADO:		; Estado 0: no hace nada. Es el que deja INIT hasta que se pone el 1
	ret			;40d6
ESTADO_01_ARRANCA:		; Estado 1: prepara la pantalla de presentacion
	call MONTA_LA_FUENTE		;40d7   ; Estado 1: el titulo, con la cortinilla ya montada
	jp SIGUIENTE_ESTADO		;40da
L_40DD:
	jp ESPERA_80_Y_ESTADO		;40dd
L_40E0:
	call PREPARA_ROTULO		;40e0   ; el rotulo se prepara antes de dibujarlo, que va letra a letra
	jp ESPERA_A_Y_ESTADO		;40e3
ESTADO_04_ROTULO:		; Estado 4: dibuja el rotulo columna a columna; mientras dibuja, vuelve con acarreo
	call DIBUJA_ROTULO		;40e6   ; mientras DIBUJA_ROTULO devuelva acarreo, sigue escribiendo
	ret c			;40e9
	ld hl,05751h		;40ea   ; "PLAY SELECT", "1 JOYSTICK" y "2 KEYBOARD"
	call ESCRIBE_CADENA		;40ed
	xor a			;40f0
	jp ESPERA_A_Y_ESTADO		;40f1
ESTADO_05_ESPERA:		; Estado 5: otra espera de 0xE004 fotogramas
	ld hl,0e004h		;40f4
	dec (hl)			;40f7
	ret nz			;40f8
	jp ESPERA_80_Y_ESTADO		;40f9
ESTADO_06_CORTINILLA:		; Estado 6: borra la pantalla por columnas; sale cuando la cortinilla vuelve negativa
	call CORTINILLA		;40fc   ; la cortinilla devuelve el signo: mientras sea negativo, sigue
	ret p			;40ff
	jp SIGUIENTE_ESTADO		;4100
ESTADO_07_DEMO:		; Estado 7: la partida de demostracion, en tres pasos
	ld a,(0e001h)		;4103   ; 0xE001 es el paso dentro del estado, y tiene su propia tabla
	call DESPACHA		;4106

; ----------------------------------------------------------------------
; DATOS tabla_demo: Los TRES pasos del estado 7, del CALL de 0x41A3 del
;   cartucho (con 3 bytes distintos del cartucho)
;   0x4109..0x410f  (6 bytes)
DATA_tabla_demo:
	defb 00fh,041h,026h,041h,047h,041h	; 4109

; ======================================================================
; CODIGO 0x410f..0x4158  (73 bytes)
; ======================================================================


DEMO_0_ARRANCA:		; Paso 0: pone a cero la partida y arranca la grabacion
	call REINICIA_PARTIDA		;410f   ; la demo empieza como una partida: se reinicia todo igual
	ld hl,0e002h		;4112
	res 6,(hl)		;4115   ; Bit 6 a cero: no hay partida de verdad, asi que no se puntua
	ld hl,0073ch		;4117   ; 1852 pasos de demostracion
	ld (0e0eeh),hl		;411a
	ld hl,057adh		;411d   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Aqui empieza la tira de mandos grabados
	ld (0e0ech),hl		;4120
	jp ESTADO_09_PREPARA		;4123   ; Y a partir de aqui, como una fase normal
DEMO_1_CORRE:		; Paso 1: mientras corre la demo, escribe el aviso y descuenta
	ld hl,05744h		;4126   ; El texto de 0x5742 pero en otro sitio: aqui empieza el cuerpo, sin la palabra de destino
	ld de,038cah		;4129
	call ESCRIBE_CADENA_EN_DE		;412c
	ld a,001h		;412f
	ld (0e133h),a		;4131   ; 0xE133: el reloj de la fase corre
	call PASO_DE_PARTIDA		;4134   ; Un paso de partida
	ld hl,(0e0eeh)		;4137
	dec hl			;413a   ; un paso menos de los 1852
	ld (0e0eeh),hl		;413b
	ld a,h			;413e
	or l			;413f
	ret nz			;4140
	ld (0e133h),a		;4141   ; al agotarse se para el reloj y se pasa de estado
	jp ESPERA_80_Y_PASO		;4144
DEMO_2_SALE:		; Paso 2: cortinilla, y vuelta al estado 0
	call CORTINILLA		;4147   ; DISCO: cambia en DEMO_2_SALE; en el cartucho, `call CORTINILLA / ret p / xor a`
	ret p			;414a
	xor a			;414b   ; el estado vuelve a 0: la demo termina donde empezo
	ld (0e000h),a		;414c
	jp SIGUIENTE_ESTADO		;414f
ESTADO_08_MENU:		; Estado 8: el menu de eleccion de mando, en cuatro pasos
	ld a,(0e001h)		;4152
	call DESPACHA		;4155

; ----------------------------------------------------------------------
; DATOS tabla_del_menu: los 4 pasos del menu de eleccion de mando (0xE001) que
;   reparte DESPACHA desde 0x4155: MENU_0_PINTA, MENU_1_ROTULO,
;   MENU_2_PARPADEA, MENU_3_CORTINILLA
;   0x4158..0x4160  (8 bytes)
DATA_tabla_del_menu:
	defw 04160h,04171h,04184h,041b4h	; 4158  -> MENU_0_PINTA MENU_1_ROTULO MENU_2_PARPADEA MENU_3_CORTINILLA

; ======================================================================
; CODIGO 0x4160..0x427b  (283 bytes)
; ======================================================================


MENU_0_PINTA:		; Paso 0: limpia y prepara el rotulo
	call BORRA_SPRITES		;4160   ; el menu se monta con la pantalla limpia: sprites y nombres
	call BORRA_NOMBRES		;4163
	call PREPARA_ROTULO		;4166
	ld a,092h		;4169
	call 0c850h		;416b   ; Sonido 0x92
	jp SIGUIENTE_PASO		;416e
MENU_1_ROTULO:		; Paso 1: dibuja el rotulo entero de una vez, sin repartirlo por fotogramas
	call DIBUJA_ROTULO		;4171   ; el rotulo se dibuja poco a poco, y mientras haya acarreo se vuelve
	jr c,MENU_1_ROTULO		;4174
	ld hl,05751h		;4176
	call ESCRIBE_CADENA		;4179
	ld a,006h		;417c   ; seis parpadeos de la opcion elegida antes de entrar
	ld (0e18dh),a		;417e   ; Seis parpadeos
	jp SIGUIENTE_PASO		;4181
MENU_2_PARPADEA:		; Paso 2: parpadea la linea elegida, ocho fotogramas encendida y ocho apagada
	ld hl,0e003h		;4184
	ld a,(hl)			;4187   ; ocho fotogramas por medio parpadeo: el `and 7` deja pasar uno de cada ocho...
	and 007h		;4188
	ret nz			;418a
	ld a,(hl)			;418b
	bit 3,a		;418c   ; ...y el bit 3 dice si toca encender o apagar
	jr nz,MENU_2_ENCIENDE		;418e
	ld de,03a00h		;4190   ; 0x3A00 es la fila 16 de la tabla de nombres
	ld bc,00020h		;4193   ; 0x20 casillas: la fila entera
	ld a,(0e002h)		;4196   ; Bit 4 de 0xE002: 0 joystick (fila 16), 1 teclado (fila 18)
	and 010h		;4199
	rlca			;419b
	rlca			;419c
	call SUMA_A_DE		;419d
	ld a,001h		;41a0   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call RELLENA_VRAM		;41a2   ; el tile 1 es el blanco: apagar la linea es rellenarla con el
	ret			;41a5
MENU_2_ENCIENDE:		; La otra mitad del parpadeo: repinta el texto
	ld hl,05751h		;41a6   ; y encenderla es volver a escribir el texto
	call ESCRIBE_CADENA		;41a9
	ld hl,0e18dh		;41ac   ; 0xE18D cuenta los parpadeos que quedan; agotados, la espera de 0x80 y al paso siguiente
	dec (hl)			;41af   ; y un parpadeo menos
	ret nz			;41b0
	jp ESPERA_80_Y_PASO		;41b1
MENU_3_CORTINILLA:		; Paso 3: cortinilla y a empezar la partida
	call CORTINILLA		;41b4   ; la cortinilla otra vez, y detras el reinicio de la partida
	ret p			;41b7   ; el `ret p` vuelve mientras la cortinilla no acabe
	call REINICIA_PARTIDA		;41b8
	jp SIGUIENTE_ESTADO		;41bb
ESTADO_09_PREPARA:		; Estado 9: saca de la tabla la distancia y el tiempo de la fase que toca
	ld a,(0e0e8h)		;41be   ; 0xE0E8: la fase dentro del recorrido, 0-9
	ld hl,04a3ch		;41c1
	add a,a			;41c4   ; Cuatro bytes por fase
	add a,a			;41c5
	call SUMA_A_HL		;41c6
	ld e,(hl)			;41c9
	inc hl			;41ca
	ld d,(hl)			;41cb
	inc hl			;41cc
	ld (0e0e6h),de		;41cd   ; Centenas de metros y posicion en el mapa
	ld e,(hl)			;41d1
	inc hl			;41d2
	ld d,(hl)			;41d3
	ld a,(0e0e1h)		;41d4   ; Al tiempo de la fase se le resta lo que sobro de esa misma fase la vuelta anterior
	ld hl,0e0d5h		;41d7
	call SUMA_A_HL		;41da
	ld a,(hl)			;41dd
	sub 010h		;41de   ; Menos de 0x10 guardado: no se descuenta nada
	jr c,PREPARA_TIEMPO		;41e0
	daa			;41e2   ; el `daa` detras de cada resta: el tiempo va en BCD y hay que ajustarlo a mano
	ld c,a			;41e3
	ld a,e			;41e4
	sub c			;41e5   ; y del tiempo de la fase se descuenta lo que sobro
	jr nc,PREPARA_AJUSTA		;41e6
	daa			;41e8
	dec d			;41e9   ; la resta se lleva una centena
	jr PREPARA_GUARDA		;41ea
PREPARA_AJUSTA:
	daa			;41ec
PREPARA_GUARDA:
	ld e,a			;41ed
PREPARA_TIEMPO:
	ld (0e0e3h),de		;41ee   ; El tiempo de la fase, en BCD
	call PINTA_PANEL		;41f2   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | el panel y la fuente se montan antes de que se vea nada
	call MONTA_LA_FUENTE		;41f5
	ld a,00eh		;41f8   ; Estado 14 y el avance de abajo lo deja en 15: primero el mapa
	ld (0e000h),a		;41fa
	jp ESPERA_80_Y_ESTADO		;41fd
ESTADO_10_ENTRA:		; Estado 10: cortinilla, monta la pista y suena la musica de salida
	call CORTINILLA		;4200
	ret p			;4203
	call MONTA_LA_FASE		;4204   ; con la cortinilla ya pasada, la fase se monta entera
	ld a,(0e002h)		;4207
	bit 6,a		;420a   ; En la demo no suena
	ld a,08ah		;420c   ; el sonido 0x8A es el del arranque de la fase
	call nz,0c850h		;420e   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,001h		;4211
	ld (0e133h),a		;4213   ; y el reloj se echa a andar
	jp SIGUIENTE_ESTADO		;4216
ESTADO_11_PARTIDA:		; Estado 11: la partida. Un paso de juego por fotograma hasta que se acaba el tiempo o se llega a la meta
	ld a,(0e002h)		;4219   ; el bit 6 de 0xE002 distingue la partida de verdad de la demo
	bit 6,a		;421c
	jr z,PARTIDA_ERA_DEMO		;421e
	call PASO_DE_PARTIDA		;4220   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Un paso de partida
	ld hl,(0e00ch)		;4223   ; 0xE00C: se acabo el tiempo. 0xE00D: se ha llegado a la meta
	ld a,l			;4226
	add a,h			;4227
	ret z			;4228
	ld a,l			;4229
	ld hl,0e133h		;422a
	ld (hl),000h		;422d   ; y el reloj se para
	or a			;422f
	ld a,00ch		;4230   ; Estado 12, se acabo el tiempo
	jr nz,PARTIDA_CAMBIA		;4232
	ld a,00eh		;4234   ; Estado 14, meta
PARTIDA_CAMBIA:
	ld (0e000h),a		;4236
	ret			;4239
PARTIDA_ERA_DEMO:		; Si no habia partida de verdad, vuelve al paso 1 de la demo
	ld hl,00107h		;423a   ; estado 7, paso 1: la demo se recoge por otro lado
	jr PONE_ESTADO		;423d
ESTADO_12_TIME_OUT:		; Estado 12: se acabo el tiempo
	xor a			;423f
	ld (0e00ch),a		;4240
	ld hl,0e0b8h		;4243   ; Aparca las cuatro nubes fuera de la pantalla
	ld de,00004h		;4246
	ld b,004h		;4249   ; cuatro nubes
TIME_OUT_SPRITES:
	ld (hl),0e0h		;424b   ; la Y 0xE0 deja el sprite fuera de la pantalla
	add hl,de			;424d
	djnz TIME_OUT_SPRITES		;424e
	call VUELCA_ATRIBUTOS		;4250   ; y los atributos se vuelcan ya, sin esperar al fotograma siguiente
	ld (0e0e2h),a		;4253   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,08ch		;4256
	call 0c850h		;4258   ; Sonido 0x8C
	ld hl,05791h		;425b   ; El rotulo "TIME OUT"
	call ESCRIBE_CADENA		;425e
	jp ESPERA_80_Y_ESTADO		;4261
ESTADO_13_FIN:		; Estado 13: espera a que acabe la musica y vuelve a la demo
	ld a,(0e012h)		;4264   ; 0xE012 lo pone a cero el reproductor cuando termina
	or a			;4267
	ret nz			;4268
	ld hl,0e002h		;4269   ; y al soltarse se apaga la partida: lo que venga despues es demo otra vez
	res 6,(hl)		;426c   ; Se acabo la partida: a partir de aqui los mandos vuelven a ser los grabados
	ld hl,00207h		;426e   ; Estado 7, paso 2
PONE_ESTADO:		; Estado en L y paso en H, de una sentada
	ld (0e000h),hl		;4271
	ret			;4274

; ----------------------------------------------------------------------
; ----------------------------------------------------------------------
; ESTADO 14 - LA META
; ----------------------------------------------------------------------
; Llegada a la base: la animacion, el cambio de fase, el bonus
; por el tiempo que ha sobrado y la cortinilla para la siguiente.
; ----------------------------------------------------------------------
ESTADO_14_META:		; Estado 14: la llegada a la base, en ocho pasos
	ld a,(0e001h)		;4275
	call DESPACHA		;4278   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)

; ----------------------------------------------------------------------
; DATOS tabla_meta: Los OCHO pasos del estado 14, del CALL de 0x4278
;   0x427b..0x428b  (16 bytes)
DATA_tabla_meta:
	defb 08bh,042h,09eh,042h,0deh,042h,0ech,042h,009h,043h,033h,043h,03ch,043h,063h,043h	; 427b  .B.B.B.B.C3C<CcC

; ======================================================================
; CODIGO 0x428b..0x43f4  (361 bytes)
; ======================================================================


META_0_FRENA:		; Paso 0: espera a que el pinguino termine de frenar
	ld hl,0e0f9h		;428b   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | 0xE0F9 es lo que le queda al salto por frenar
	ld a,(hl)			;428e   ; A cero ya estaba parado: al paso siguiente sin mas
	or a			;428f
	jp z,SIGUIENTE_PASO		;4290
	call SIGUE_SALTO		;4293   ; Un paso mas de frenada; si con el llega a cero, al paso siguiente en este mismo fotograma
	ld a,(0e0f9h)		;4296
	or a			;4299
	ret nz			;429a
	jp SIGUIENTE_PASO		;429b
META_1_SIGUIENTE:		; Paso 1: sube el numero de fase y guarda el tiempo que ha sobrado. Son DOS contadores distintos y conviene no mezclarlos: 0xE0E0 es el numero que se ve en el panel, en BCD y SIN TOPE -sigue subiendo a 11, 12...-, y 0xE0E1 es el indice 0-9 de la base, que DA LA VUELTA al llegar a diez. Esa pareja es la vuelta completa: el juego arranca con 0xE0E1 = 0, que es FRANCE (los valores iniciales estan en 0x43F4), y cada llegada lo sube UNO, asi que se va de una base a la siguiente hasta que en la decima se vuelve al 0 y se cierra el circuito en Francia. Como el numero del panel no se reinicia, la vuelta siguiente son las mismas diez bases pero mas dificiles, que es lo que mira 0x765A
	ld hl,0e0e0h		;429e   ; 0xE0E0 es el numero de fase que se ve, en BCD, y 0xE0E1 el indice de verdad
	ld a,(hl)			;42a1
	add a,001h		;42a2   ; El numero que se ve, en BCD
	daa			;42a4   ; el `daa` ajusta la suma, que el numero va en BCD
	ld (hl),a			;42a5
	inc hl			;42a6
	ld a,(hl)			;42a7   ; Y el indice 0-9, que da la vuelta al llegar a diez
	ld c,a			;42a8
	inc a			;42a9
	cp 00ah		;42aa   ; diez fases y vuelta a empezar
	jr c,META_1_GUARDA		;42ac
	xor a			;42ae
	ld (0e0e2h),a		;42af
META_1_GUARDA:
	ld (hl),a			;42b2
	ld a,c			;42b3
	ld hl,0e0d5h		;42b4   ; Lo que sobro de tiempo se guarda en 0xE0D5+fase y se descuenta la proxima vuelta
	call SUMA_A_HL		;42b7
	ld a,(0e0e3h)		;42ba
	ld (hl),a			;42bd
	xor a			;42be
	ld (0e00dh),a		;42bf   ; el aviso de meta se consume
	ld hl,0e0e8h		;42c2   ; La casilla del mapa tambien avanza y da la vuelta
	inc (hl)			;42c5
	ld a,(hl)			;42c6
	cp 00ah		;42c7   ; diez fases y vuelta a empezar
	jr nz,META_1_ANIMA		;42c9
	ld (hl),000h		;42cb
META_1_ANIMA:
	ld a,(0e079h)		;42cd
	ld h,a			;42d0
	ld l,001h		;42d1
	ld (0e138h),hl		;42d3   ; 0xE138 arranca la animacion de la vuelta completa
	ld a,013h		;42d6
	ld (0e100h),a		;42d8   ; Periodo 0x13 en 0xE100, que es lo mas lento que hay, para la animacion
	jp SIGUIENTE_PASO		;42db
META_2_ANDA:		; Paso 2: el pinguino sigue andando hasta la bandera
	ld c,0ffh		;42de   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | C = 0xFF: que ANDA_HASTA_LA_BASE calcule la X de destino en su primer paso
	call ANDA_HASTA_LA_BASE		;42e0   ; el pinguino anda solo hasta la base; hasta que no llega, no se pasa de paso
	ret nz			;42e3   ; hasta que no llega, no se pasa de paso
	ld a,00ch		;42e4   ; Llegado (dieciseis pasos), el paso 3 arranca con la cuenta en 12: cuatro pasos mas de subida
	ld (0e138h),a		;42e6
	jp SIGUIENTE_PASO		;42e9
META_3_LLEGA:		; Paso 3: llega, se monta el decorado de la base y suena la musica
	ld c,000h		;42ec   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | C = 0: el andar de vuelta no lleva prisa
	ld a,(0e079h)		;42ee
	ld h,a			;42f1
	call ANDA_HASTA_LA_BASE		;42f2
	ret nz			;42f5
	call MONTA_SPRITES_BASE		;42f6   ; los sprites de la base, el dibujo y el montaje, en ese orden
	call DIBUJA_LA_BASE		;42f9
	call MONTA_LA_BASE		;42fc
	ld a,08fh		;42ff   ; el sonido 0x8F es el de la llegada a la base
	call 0c850h		;4301   ; Sonido 0x8F
	ld a,004h		;4304   ; Se salta el paso 4... no: entra en el, poniendolo a mano
	ld (0e001h),a		;4306
META_4_SALUDA:		; Paso 4: la escena de la base
	ld a,(0e01ah)		;4309   ; 0xE01A es el "lo que queda de nota" del segundo canal de sonido: la escena avanza justo cuando la nota va a acabar, al compas de la musica
	dec a			;430c   ; 0xE01A es el 'lo que queda de nota' del segundo canal: la escena avanza al compas de la musica
	ret nz			;430d
	call SUBE_LA_BANDERA		;430e
	ld a,(0e0e1h)		;4311   ; la bandera solo se sube en la fase 2
	or a			;4314
	jr z,META_4_FASE_ESPECIAL		;4315
	cp 002h		;4317
	jr nz,META_4_NORMAL		;4319
META_4_FASE_ESPECIAL:		; Cuando 0xE0E1 vale 0 o 2, la llegada tiene un remate propio, y esos dos numeros son EL POLO SUR y FRANCIA. 0xE0E1 es el indice 0-9 de la base a la que se llega, y 0x429E lo sube UN PASO ANTES, en el paso 1 de esta misma escena, asi que aqui ya apunta a la base de destino: 0 es FRANCE y 2 es THE SOUTH POLE en la tabla de 0x553C. El caso 2 esta MEDIDO en la partida grabada (t=270,2), con STAGE-02 en el panel y el rotulo SOUTH POLE debajo. El caso 0 es la llegada que cierra la vuelta, volviendo a FRANCE, y tambien esta MEDIDO: en la partida larga (la del cartucho con el reloj parado) cae en t=1391-1403, con STAGE-10 en el panel, el rotulo FRANCE y la bandera francesa subiendo por el mastil. En el paso 5 aparecen los mismos cuatro sprites que en el Polo -0xF0 y 0xF4 en amarillo, 0xF8 y 0xFC en negro- o sea que las dos llegadas especiales comparten remate: el pinguino inclinado saludando
	ld a,(0e13ah)		;431b
	cp 00fh		;431e
	jr nz,META_4_NORMAL		;4320
	call L_5494		;4322   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	jp SIGUIENTE_PASO		;4325
META_4_NORMAL:
	call DIBUJA_LA_BASE_PASO		;4328
	ld a,(0e13ah)		;432b
	cp 010h		;432e
	ret nz			;4330
	jr SIGUIENTE_PASO		;4331
META_5_ESPERA:		; Paso 5: espera a que se acabe la musica
	ld a,(0e012h)		;4333   ; no se sigue hasta que el reproductor suelta 0xE012: la musica se oye entera
	or a			;4336
	ret nz			;4337
	ld a,010h		;4338
	jr ESPERA_A_Y_PASO		;433a
META_6_BONUS:		; Paso 6: cada cuatro fotogramas cambia un segundo que sobra por 100 puntos
	ld hl,0e004h		;433c   ; 0xE004 es la espera que dejo el paso anterior: se descuenta antes de empezar a canjear
	ld a,(hl)			;433f   ; una espera con su propio contador
	or a			;4340
	jr z,BONUS_PASO		;4341
	dec (hl)			;4343   ; y mientras quede, se descuenta
	ret			;4344
BONUS_PASO:
	ld a,(0e003h)		;4345   ; uno de cada cuatro fotogramas: el bonus se descuenta despacio para que se vea
	and 003h		;4348   ; los dos bits bajos: uno de cada cuatro
	ret nz			;434a
	ld hl,(0e0e3h)		;434b   ; Cuando el reloj llega a cero se acabo el bonus
	ld a,h			;434e   ; los dos bytes del tiempo juntos: a cero, se acabo el bonus
	add a,l			;434f
	jr z,ESPERA_80_Y_PASO		;4350
	ld c,000h		;4352
	call RESTA_UN_SEGUNDO		;4354   ; un segundo menos de tiempo...
	ld de,00100h		;4357   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Cien puntos por segundo
	call SUMA_AL_MARCADOR		;435a   ; ...y sus puntos al marcador
	ld a,001h		;435d
	call 0c850h		;435f   ; Sonido 1, el tic-tic del bonus
	ret			;4362
META_7_CORTINILLA:		; Paso 7: cortinilla y vuelta al estado 9 con la fase siguiente
	call CORTINILLA		;4363
	ret p			;4366   ; el `ret p` vuelve mientras la cortinilla no acabe
	ld a,008h		;4367   ; el estado 8 con 0x50 fotogramas de espera
	ld (0e000h),a		;4369

; ----------------------------------------------------------------------
; ----------------------------------------------------------------------
; LAS SEIS SALIDAS QUE HACEN AVANZAR LA MAQUINA
; ----------------------------------------------------------------------
; Van encadenadas de mas a menos: cada una hace lo suyo y cae en
; la siguiente. Las tres de arriba pasan al ESTADO siguiente
; (y ponen el paso a cero); las tres de abajo, solo al PASO
; siguiente. 0xE004 es la espera en fotogramas.
; ----------------------------------------------------------------------
ESPERA_80_Y_ESTADO:		; Espera 80 fotogramas y pasa al estado siguiente
	ld a,050h		;436c
ESPERA_A_Y_ESTADO:		; Espera A fotogramas y pasa al estado siguiente
	ld (0e004h),a		;436e
SIGUIENTE_ESTADO:		; Sube 0xE000 y pone el paso a cero
	ld hl,0e000h		;4371   ; el estado sube uno y el paso vuelve a cero
	inc (hl)			;4374
	xor a			;4375
	ld (0e001h),a		;4376
	ret			;4379
ESPERA_80_Y_PASO:		; Espera 80 fotogramas y pasa al paso siguiente
	ld a,050h		;437a   ; 0x50 fotogramas de espera y un paso mas
ESPERA_A_Y_PASO:		; Espera A fotogramas y pasa al paso siguiente
	ld (0e004h),a		;437c
SIGUIENTE_PASO:		; Sube 0xE001 dentro del mismo estado
	ld hl,0e001h		;437f
	inc (hl)			;4382
	ret			;4383

; ----------------------------------------------------------------------
; ----------------------------------------------------------------------
; CODIGO MUERTO: EL NUMERO DE JUGADOR
; ----------------------------------------------------------------------
; Escribe una cadena y detras un '1' o un '2' sacado del bit 7
; de 0xE002. Nadie la llama: la palabra 0x4384 no aparece en los
; 16 KB. Y el bit 7 de 0xE002 no lo pone nadie tampoco, porque
; los dos valores que se le escriben son 0x40 y 0x50. Es lo que
; queda de un modo de dos jugadores, a juego con el rotulo fijo
; "1P" del marcador.
; ----------------------------------------------------------------------
MUERTA_JUGADOR:		; Codigo muerto: escribe el numero de jugador. No la llama nadie
	call ESCRIBE_CADENA		;4384
	ld a,(0e002h)		;4387
	rlca			;438a   ; Bit 7 de 0xE002: el jugador. Nadie lo pone
	and 001h		;438b
	add a,031h		;438d   ; el 0x31 es el tile del "1": el numero de jugador sale de sumarle el bit 0 de 0xE002
	ld de,03933h		;438f   ; 0x3933 es la casilla donde va ese digito
	call ESCRIBE_BYTE_VRAM		;4392
	ret			;4395

; ----------------------------------------------------------------------
; ----------------------------------------------------------------------
; LAS TECLAS 1 Y 2, QUE ES POR DONDE SE EMPIEZA A JUGAR
; ----------------------------------------------------------------------
; Se mira en cada fotograma, en cualquier estado. El POP HL de
; 0x43BC tira la direccion de retorno, o sea que no vuelve a
; quien la llamo: corta el paso de juego en seco y planta el
; estado 7.
; ----------------------------------------------------------------------
MIRA_TECLAS_1_2:		; Empieza la partida si se pulsa 1 (joystick) o 2 (teclado)
	ld a,(0e13bh)		;4396   ; 0xE13B: durante la llegada a la base no se puede empezar otra
	or a			;4399
	ret nz			;439a
	ld a,(0e002h)		;439b
	bit 6,a		;439e   ; Con una partida en marcha tampoco
	ret nz			;43a0
	ld a,000h		;43a1
	call 00141h		;43a3   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix | Fila 0 de la matriz: bit 1 la tecla 1, bit 2 la tecla 2
	cpl			;43a6
	and 006h		;43a7
	ld b,040h		;43a9   ; Tecla 1 -> 0x40: partida con joystick
	cp 002h		;43ab
	jr z,EMPIEZA_PARTIDA		;43ad
	ld b,050h		;43af   ; Tecla 2 -> 0x50: partida con teclado (el bit 4 es el que lo dice)
	cp 004h		;43b1
	ret nz			;43b3
EMPIEZA_PARTIDA:
	xor a			;43b4
	ld (0e133h),a		;43b5
	ld a,b			;43b8
	ld (0e002h),a		;43b9
	pop hl			;43bc   ; Tira la direccion de retorno: no se vuelve del paso de juego
	ld a,007h		;43bd   ; Estado 7, y el avance de abajo lo deja en 8: el menu
	ld (0e000h),a		;43bf
	jp ESPERA_80_Y_ESTADO		;43c2
MUERTA_RET:		; Codigo muerto: un RET suelto que no llama nadie
	ret			;43c5
REINICIA_PARTIDA:		; Deja a cero el marcador y todas las variables de partida
	ld hl,0e043h		;43c6   ; Borra 0x100 bytes desde 0xE043: marcador, pinguino y objetos. El record de 0xE040 se salva por tres bytes
	ld de,0e044h		;43c9   ; 0x100 bytes desde 0xE044 a cero: las fichas de los objetos
	ld bc,00100h		;43cc
	ld (hl),000h		;43cf
	ldir		;43d1
	ld hl,043f4h		;43d3   ; Los nueve valores iniciales de 0xE0E0 (fase, tiempo, distancia...)
	ld de,0e0e0h		;43d6   ; y nueve bytes mas desde 0xE0E0: fase, mapa y tiempo
	ld bc,00009h		;43d9
	ldir		;43dc
	ld de,00900h		;43de   ; Colores del banco 0 de la VRAM
	ld bc,00100h		;43e1
	ld a,0f0h		;43e4   ; el tile 0xF0 rellena la pantalla: el fondo de la fase
	call RELLENA_VRAM		;43e6
	ld b,00ah		;43e9   ; Los diez huecos de tiempo sobrante, uno por fase, a 5
	ld hl,0e0d5h		;43eb   ; los diez huecos de tiempo sobrante vuelven a cinco segundos cada uno
REINICIA_HUECOS:
	ld (hl),005h		;43ee
	inc hl			;43f0
	djnz REINICIA_HUECOS		;43f1
	ret			;43f3

; ----------------------------------------------------------------------
; DATOS valores_iniciales: Los nueve bytes que 0x43D3 copia a 0xE0E0: fase 1,
;   indice 0, y el resto a cero salvo 0xE0E4=2 y 0xE0E6=0x17. Solo los cinco
;   primeros se usan: 0x425B del cartucho machaca la distancia y el tiempo en
;   cuanto empieza la fase
;   0x43f4..0x43fd  (9 bytes)
DATA_valores_iniciales:
	defb 001h,000h,000h,000h,002h,000h,017h,000h,000h	; 43f4  .........

; ======================================================================
; CODIGO 0x43fd..0x4442  (69 bytes)
; ======================================================================


ARRANCA_MAQUINA:		; Registros del VDP, mezclador del PSG y VRAM a cero
	call PONE_REGISTROS_VDP		;43fd
	ld a,007h		;4400   ; Registro 7 del PSG: los tres tonos abiertos, el ruido cerrado
	ld e,0b8h		;4402
	call 00093h		;4404   ; BIOS WRTPSG - Writes data to PSG-register
	call ABRE_VOLUMENES		;4407
	call SUENA_95		;440a   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld de,00000h		;440d   ; Los 16 KB de VRAM a cero
	ld bc,04000h		;4410
BORRA_VRAM:		; Rellena de ceros BC bytes desde DE
	xor a			;4413
	call RELLENA_VRAM		;4414
	ret			;4417
BORRA_NOMBRES:		; Las 768 casillas de la tabla de nombres
	ld de,03800h		;4418   ; 0x3800 son las 24 filas de la tabla de nombres, 0x300 bytes
	ld bc,00300h		;441b
	jr BORRA_VRAM		;441e
SUENA_95:		; Sonido 0x95
	ld a,095h		;4420
	call 0c850h		;4422   ; DISCO: al gancho (suena) en vez de `call PIDE_SONIDO`
	ret			;4425
PONE_REGISTROS_VDP:		; Copia los ocho registros a 0xE038 y los manda al VDP con WRTVDP
	ld hl,04442h		;4426
	ld de,0e038h		;4429   ; 0xE038 guarda la copia en RAM de los ocho registros, que el VDP no deja leer
	ld bc,00008h		;442c
	ldir		;442f
	ld hl,0e038h		;4431
	ld d,008h		;4434
	ld c,000h		;4436
PONE_REGISTROS_BUCLE:
	ld b,(hl)			;4438
	call 00047h		;4439   ; BIOS WRTVDP - Writes data in the VDP-register
	inc hl			;443c
	inc c			;443d
	dec d			;443e
	jr nz,PONE_REGISTROS_BUCLE		;443f
	ret			;4441

; ----------------------------------------------------------------------
; DATOS registros_vdp: Los ocho registros del VDP: 02 E2 0E 7F 07 76 03 E4.
;   Colores en 0x0000 y patrones en 0x2000, al reves de lo corriente; nombres
;   en 0x3800, patrones de sprite en 0x1800 y atributos de sprite en 0x3B00.
;   Sprites de 16x16 sin ampliar, y SCREEN 2
;   0x4442..0x444a  (8 bytes)
DATA_registros_vdp:
	defb 002h	; 4442
	defb 0e2h	; 4443
	defb 00eh	; 4444
	defb 07fh	; 4445
	defb 007h	; 4446
	defb 076h	; 4447
	defb 003h	; 4448
	defb 0e4h	; 4449

; ======================================================================
; CODIGO 0x444a..0x46ea  (672 bytes)
; ======================================================================


PONE_REGISTRO_7:		; Escribe B en el registro 7 del VDP: color de fondo y de borde
	ld c,007h		;444a
	jp 00047h		;444c   ; BIOS WRTVDP - Writes data in the VDP-register
COPIA_A_VRAM:		; Copia BC bytes de (HL) a la VRAM DE
	call APUNTA_VRAM		;444f
	di			;4452
COPIA_A_VRAM_BUCLE:
	ld a,(hl)			;4453
	exx			;4454
	out (c),a		;4455   ; El puerto de datos vive en C', puesto por APUNTA_VRAM
	exx			;4457
	inc hl			;4458
	dec bc			;4459   ; El `dec bc` no toca banderas: el `ld a,b / or c` es el "BC == 0" de un contador de 16 bits
	ld a,b			;445a
	or c			;445b
	jr nz,COPIA_A_VRAM_BUCLE		;445c
	ei			;445e
	ret			;445f
RELLENA_VRAM:		; Escribe el byte A en BC posiciones de la VRAM desde DE
	di			;4460
	ld h,a			;4461
	set 6,d		;4462   ; Bit 14 de la direccion: la escritura
	call APUNTA_VRAM		;4464
	res 6,d		;4467
RELLENA_VRAM_BUCLE:
	ld a,h			;4469   ; El byte se relee de H en cada vuelta, porque el `or c` del final gasta A
	exx			;446a
	out (c),a		;446b
	exx			;446d
	dec bc			;446e
	ld a,b			;446f
	or c			;4470
	jr nz,RELLENA_VRAM_BUCLE		;4471
	ei			;4473
	ret			;4474
PINTA_FRANJAS:		; Rellena tiras de la tabla de nombres a partir de una lista (largo, posicion), con el byte que va delante
	ld a,(hl)			;4475   ; el primer byte de la lista es el que se va a escribir; detras vienen las parejas de largo y posicion
	inc hl			;4476
	ld (0e0dfh),a		;4477   ; El byte con el que se rellena, que va el primero de la lista
	ld d,039h		;447a   ; 0x3900 es la tabla de nombres mas 0x100, o sea la fila 8: por ahi empiezan las franjas
FRANJAS_BUCLE:
	ld c,(hl)			;447c
	inc hl			;447d
	xor a			;447e   ; Un largo 0 cierra la lista
	cp c			;447f
	ret z			;4480
	ld b,a			;4481   ; B a cero: el largo cabe en un byte y el otro no se usa
	ld e,(hl)			;4482
	inc hl			;4483
	ld a,e			;4484
	cp 020h		;4485   ; Posicion menor de 0x20: la fila de mas abajo
	jr nc,FRANJAS_PINTA		;4487
	inc d			;4489   ; el `inc d` suma 0x100, que en la tabla de nombres son ocho filas
FRANJAS_PINTA:
	ld a,(0e0dfh)		;448a
	push hl			;448d   ; La lista y el destino se salvan alrededor del relleno, que gasta los seis registros
	push de			;448e
	call RELLENA_VRAM		;448f
	pop de			;4492
	pop hl			;4493
	jr FRANJAS_BUCLE		;4494

; ----------------------------------------------------------------------
; ----------------------------------------------------------------------
; EL INTERPRETE DE BLOQUES, que dibuja los decorados y la pista
; ----------------------------------------------------------------------
; Un bloque es una tira de bytes que se lee asi:
; primer byte: nibble alto = columna, nibble bajo = tercio de
; pantalla (0-3), que se suma a 0x78 y da la fila
; luego, por cada fila: un byte de desplazamiento y detras las
; casillas que se escriben seguidas
; un byte >= 0xE0 cierra la fila y abre la siguiente
; un 0x00 cierra el bloque
; Con esto se dibujan los dieciseis bloques de decorado de
; 0x7290-0x747B y los 92 trozos de pista de 0x6BE9 del cartucho-0x7241 del cartucho.
; ----------------------------------------------------------------------
DIBUJA_BLOQUE:		; Interprete de los bloques de decorado y de pista
	ld a,(hl)			;4496
	or a			;4497
	ret z			;4498
	and 0f0h		;4499   ; El nibble alto del primer byte es la columna
	ld c,a			;449b
	ld a,(hl)			;449c
	inc hl			;449d
	and 003h		;449e   ; El nibble bajo (0-3) mas 0x78: el byte alto de la casilla en la tabla de nombres, con el bit de escritura ya puesto
	add a,078h		;44a0
	ld d,a			;44a2   ; y con eso D queda hecho: el byte alto de la casilla, con el bit de escritura ya dentro
	ld a,c			;44a3
BLOQUE_FILA:
	ld b,(hl)			;44a4
	inc hl			;44a5
	ld a,020h		;44a6   ; Una fila mas abajo son 32 casillas: se suman al byte bajo y el acarreo sube el alto
	add a,c			;44a8
	ld c,a			;44a9
	jr nc,BLOQUE_APUNTA		;44aa
	inc d			;44ac
BLOQUE_APUNTA:
	ld a,c			;44ad
	add a,b			;44ae
	sub 0e0h		;44af   ; El byte que cerro la fila hace de desplazamiento de la siguiente: el `sub 0xE0` le quita la marca
	ld e,a			;44b1
	call APUNTA_VRAM		;44b2
BLOQUE_CASILLA:
	ld a,(hl)			;44b5   ; El 0x00 cierra el bloque
	or a			;44b6
	ret z			;44b7   ; Y un byte de 0xE0 para arriba cierra la fila y abre la siguiente
	cp 0e0h		;44b8
	jr nc,BLOQUE_FILA		;44ba
	inc hl			;44bc   ; Las casillas de la fila salen seguidas por el puerto de datos
	exx			;44bd
	out (c),a		;44be   ; El puerto de datos sigue en C', apuntado por APUNTA_VRAM: las casillas de la fila salen seguidas
	exx			;44c0
	jr BLOQUE_CASILLA		;44c1

; ----------------------------------------------------------------------
; ----------------------------------------------------------------------
; EL DESCOMPRESOR, con cuatro entradas
; ----------------------------------------------------------------------
; El flujo se lee asi:
; 0x00          se acabo todo
; 0x80          cierra el bloque y vuelve arriba a leer OTRO
; destino del propio flujo
; n con bit7=0  repite n veces el byte siguiente
; n con bit7=1  (n & 0x7F) bytes copiados tal cual
; Es facil leerlo al reves, y lo que lo decide son los dos DJNZ:
; el de 0x44E7 vuelve DESPUES de leer el byte, asi que lo
; repite; el de 0x44F5 vuelve ANTES, asi que lee uno cada vez.
; OJO: dos llamadas seguidas sin `ld hl` en medio siguen con el
; HL que quedo, o sea con el flujo de al lado.
; ----------------------------------------------------------------------
DESCOMPRIME:		; El destino de VRAM viene en el propio flujo
	ld e,(hl)			;44c3
	inc hl			;44c4
	ld d,(hl)			;44c5
	inc hl			;44c6
DESCOMPRIME_DE:		; El destino ya viene en DE
	ld c,000h		;44c7
	jr DESCOMPRIME_APUNTA		;44c9
DESCOMPRIME_ESPEJO:		; El destino en DE, y ademas espeja cada byte
	ld c,001h		;44cb
DESCOMPRIME_APUNTA:
	call APUNTA_VRAM		;44cd
DESCOMPRIME_SIGUE:		; El bucle
	ld a,(hl)			;44d0
	inc hl			;44d1
	cp 080h		;44d2   ; Un 0x80 cierra este bloque y arriba se lee otro destino
	jr z,DESCOMPRIME		;44d4
	or a			;44d6
	jr z,DESCOMPRIME_FIN		;44d7   ; Un 0x00 acaba
	bit 7,a		;44d9
	jr nz,DESCOMPRIME_TIRADA		;44db
	ld b,a			;44dd
	call LEE_BYTE_QUIZA_ESPEJADO		;44de
DESCOMPRIME_REPITE:
	exx			;44e1
	out (c),a		;44e2
	exx			;44e4
	push hl			;44e5   ; Dos bytes de relleno para dar tiempo al VDP entre escritura y escritura
	pop hl			;44e6
	djnz DESCOMPRIME_REPITE		;44e7
	jr DESCOMPRIME_SIGUE		;44e9
DESCOMPRIME_TIRADA:
	res 7,a		;44eb
	ld b,a			;44ed
DESCOMPRIME_TIRADA_BUCLE:
	call LEE_BYTE_QUIZA_ESPEJADO		;44ee
	exx			;44f1
	out (c),a		;44f2
	exx			;44f4
	djnz DESCOMPRIME_TIRADA_BUCLE		;44f5   ; Este `djnz` vuelve ANTES de leer: un byte nuevo por vuelta, al reves que el bucle de repetir
	jr DESCOMPRIME_SIGUE		;44f7
DESCOMPRIME_FIN:
	ei			;44f9
	ret			;44fa
LEE_BYTE_QUIZA_ESPEJADO:		; Lee (HL) y, con el bit 0 de C, le da la vuelta a los bits: espejo horizontal
	ld a,(hl)			;44fb
	inc hl			;44fc
	bit 0,c		;44fd   ; El bit 0 de C lo fijo la entrada del descompresor: sin el, el byte sale tal cual
	ret z			;44ff
	push bc			;4500
	ld b,008h		;4501
	ld c,a			;4503
ESPEJA_BUCLE:
	rr c		;4504
	rla			;4506
	djnz ESPEJA_BUCLE		;4507
	pop bc			;4509
	ret			;450a

; ----------------------------------------------------------------------
; ----------------------------------------------------------------------
; LAS CADENAS
; ----------------------------------------------------------------------
; Formato: palabra de destino en la VRAM, los caracteres, y de
; remate un 0xFF. Un 0xFE en medio no acaba: cambia de destino y
; sigue, que es como una sola cadena pone rotulos en cinco
; sitios de la pantalla.
; EL TEXTO VA CIFRADO A LA MANERA DE KONAMI: cada byte es su
; ASCII menos 0x20. No es cifrado de verdad, es que la fuente
; empieza en el espacio: el codigo 0x11 es el '1' y el 0x21 la
; 'A'. Por eso los rotulos no se ven al mirar el volcado.
; ----------------------------------------------------------------------
ESCRIBE_CADENA:		; Escribe la cadena de (HL); el destino va en los dos primeros bytes
	ld e,(hl)			;450b   ; cada cadena trae delante su destino de VRAM, dos bytes
	inc hl			;450c
	ld d,(hl)			;450d
	inc hl			;450e
ESCRIBE_CADENA_EN_DE:		; Igual, pero el destino ya viene en DE
	ld a,(hl)			;450f
	inc hl			;4510
	ld b,a			;4511   ; el byte se mira con dos `inc b` seguidos: el primero caza el 0xFF y el segundo el 0xFE
	inc b			;4512
	ret z			;4513   ; 0xFF: se acabo
	inc b			;4514
	jr z,ESCRIBE_CADENA		;4515   ; 0xFE: sigue en otro sitio de la pantalla
	call ESCRIBE_BYTE_VRAM		;4517
	inc de			;451a
	jr ESCRIBE_CADENA_EN_DE		;451b
REPITE_4_BYTES:		; Copia C veces los mismos cuatro bytes de (HL) a (DE): un atributo de sprite repetido
	push hl			;451d   ; cuatro bytes por vuelta, y HL vuelve atras: el mismo grupo repetido C veces
	ld b,004h		;451e
REPITE_4_BUCLE:
	ld a,(hl)			;4520
	ld (de),a			;4521
	inc hl			;4522
	inc de			;4523
	djnz REPITE_4_BUCLE		;4524
	dec c			;4526
	jr z,REPITE_4_FIN		;4527
	pop hl			;4529   ; HL vuelve al principio de los cuatro bytes; DE sigue avanzando y la copia se repite
	jr REPITE_4_BYTES		;452a
REPITE_4_FIN:
	pop bc			;452c   ; Recoge el ultimo PUSH HL en BC, que ya no hace falta
	ret			;452d

; ----------------------------------------------------------------------
; ----------------------------------------------------------------------
; LA CORTINILLA
; ----------------------------------------------------------------------
; Borra la pantalla dos columnas por vuelta, una por cada lado,
; cerrandose hacia el centro. 0xE004 lleva la cuenta y el bit 6
; del mismo byte dice si toca la columna de la izquierda o la de
; la derecha. Devuelve M cuando ya no queda nada que borrar, que
; es como los estados saben que pueden seguir.
; ----------------------------------------------------------------------
CORTINILLA:		; Borra la pantalla por columnas; devuelve M al terminar
	call BORRA_SPRITES		;452e
	ld d,038h		;4531   ; 0x3800 es la tabla de nombres; la cortinilla se pinta ahi
	ld hl,0e004h		;4533
	ld b,018h		;4536   ; 0x18 filas: la pantalla entera
	bit 6,(hl)		;4538   ; Bit 6 de 0xE004: un lado o el otro
	jr nz,CORTINILLA_DERECHA		;453a
	ld a,01fh		;453c   ; La columna izquierda es 0x1F menos la cuenta: las dos avanzan a la vez hacia el centro
	sub (hl)			;453e
	ld e,a			;453f
	set 6,(hl)		;4540   ; el bit 6 se enciende y se apaga en vueltas alternas: una columna por lado y por fotograma
	jr CORTINILLA_COLUMNA		;4542
CORTINILLA_DERECHA:
	res 6,(hl)		;4544
	dec (hl)			;4546   ; y solo se descuenta al cerrar la pareja; con el signo negativo, se acabo
	ret m			;4547
	ld e,(hl)			;4548
CORTINILLA_COLUMNA:
	ld a,(0e000h)		;4549   ; En partida no se toca el panel: dos filas menos y 0x40 mas abajo
	cp 00ah		;454c
	jr c,CORTINILLA_BUCLE		;454e
	ld a,040h		;4550
	add a,e			;4552
	ld e,a			;4553
	dec b			;4554   ; los dos `dec b` se comen las dos filas del panel
	dec b			;4555
CORTINILLA_BUCLE:
	xor a			;4556
	call ESCRIBE_BYTE_VRAM		;4557
	ld a,020h		;455a   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | 0x20 casillas para bajar una fila
	call SUMA_A_DE		;455c   ; Baja una fila
	djnz CORTINILLA_BUCLE		;455f
	xor a			;4561
	ret			;4562
BORRA_SPRITES:		; Deja a cero los 128 bytes de atributos de sprite (VRAM 0x3B00), pasando por 0xE050
	ld hl,0e050h		;4563   ; los sprites se borran en la copia de RAM y luego se vuelca entera
	push hl			;4566
	ld b,080h		;4567   ; 0x80 bytes son los 32 atributos de sprite
BORRA_SPRITES_BUCLE:
	ld (hl),000h		;4569
	inc hl			;456b
	djnz BORRA_SPRITES_BUCLE		;456c
	ld de,03b00h		;456e   ; Y la copia limpia entera a la tabla de atributos: 0xE050 es su espejo en RAM
	pop hl			;4571
	ld bc,00080h		;4572
	jp COPIA_A_VRAM		;4575
ABRE_VOLUMENES:		; Registro 15 del PSG a 0x8F (?)
	ld e,08fh		;4578
	ld a,00fh		;457a
	call 00093h		;457c   ; BIOS WRTPSG - Writes data to PSG-register
	ret			;457f
LEE_GATILLOS_NUEVOS:		; Deja en A los gatillos que se acaban de pulsar en este fotograma
	ld a,(0e009h)		;4580   ; 0xE009 es lo pulsado ahora y 0xE008 lo de la vuelta anterior
	ld b,a			;4583
	ld a,(0e008h)		;4584
	and 030h		;4587
	cpl			;4589   ; Lo de antes negado y en AND con lo de ahora: el flanco de los bits 4-5, los gatillos recien pulsados
	ld c,a			;458a
	ld a,b			;458b
	and 030h		;458c
	and c			;458e   ; y el `and` de los dos deja solo lo que acaba de pulsarse
	ret			;458f
SUMA_AL_MARCADOR:		; Suma DE al marcador, en BCD, y actualiza el record
	ld a,(0e002h)		;4590   ; Bit 6 de 0xE002 al bit de signo: en la demo no se puntua
	add a,a			;4593
	ret p			;4594
	ld hl,0e043h		;4595   ; el marcador son tres parejas BCD en 0xE043, y se suma pareja a pareja
	ld a,(hl)			;4598
	add a,e			;4599
	daa			;459a
	ld (hl),a			;459b
	ld e,a			;459c   ; Las dos parejas bajas vuelven a DE: COMPARA_RECORD las compara de golpe con el `sbc hl,de`
	inc hl			;459d
	ld a,(hl)			;459e
	adc a,d			;459f   ; la pareja de en medio va con `adc`: el acarreo viene de la de abajo
	daa			;45a0
	ld (hl),a			;45a1
	ld d,a			;45a2
	inc hl			;45a3
	jr nc,COMPARA_RECORD		;45a4
	ld a,(hl)			;45a6
	adc a,000h		;45a7   ; y la de arriba igual, con su `daa`
	daa			;45a9
	ld (hl),a			;45aa
	jr nc,COMPARA_RECORD		;45ab
	ld bc,09999h		;45ad   ; Al pasarse de 999999 el record se clava en ese tope
	ld (0e040h),bc		;45b0   ; los seis nueves se escriben dos veces, en 0xE040 y 0xE041, que es como se cubre la pareja de en medio
	ld (0e041h),bc		;45b4
	jr PINTA_RECORD		;45b8
COMPARA_RECORD:
	ld a,(0e042h)		;45ba   ; el record se compara de arriba abajo, y solo se mira lo de abajo si lo de arriba empata
	ld b,(hl)			;45bd
	sub (hl)			;45be   ; Byte alto contra byte alto: con acarreo hay record nuevo; empatados, deciden las parejas bajas
	jr c,NUEVO_RECORD		;45bf
	jr nz,PINTA_MARCADOR		;45c1
	ld hl,(0e040h)		;45c3
	sbc hl,de		;45c6
	jr nc,PINTA_MARCADOR		;45c8
NUEVO_RECORD:
	ld (0e040h),de		;45ca   ; el record nuevo son las dos parejas bajas y la alta, en ese orden
	ld a,b			;45ce
	ld (0e042h),a		;45cf
	jr PINTA_RECORD		;45d2
CUENTA_EL_TIEMPO:		; Descuenta un segundo cada 64 fotogramas mientras 0xE133 diga que el reloj corre
	ld a,(0e133h)		;45d4   ; 0xE133 apagado es el reloj parado: en el menu y en las cortinillas no corre
	or a			;45d7
	ret z			;45d8
	ld hl,(0e0e3h)		;45d9   ; Si el reloj esta a cero, 0xE00C avisa de que se acabo el tiempo
	ld a,h			;45dc
	add a,l			;45dd
	jr nz,TIEMPO_CADA_64		;45de
	inc a			;45e0
	ld (0e00ch),a		;45e1
	ret			;45e4
TIEMPO_CADA_64:
	ld a,(0e003h)		;45e5   ; uno de cada 64 fotogramas, y 0xE003 sube uno por interrupcion: el "segundo" del juego dura 1,28 s en una maquina PAL y 1,07 en una NTSC, o sea que en las dos es mas largo que el de verdad
	and 03fh		;45e8
	ret nz			;45ea
	ld c,001h		;45eb
RESTA_UN_SEGUNDO:		; Baja el reloj en uno, en BCD, y avisa con un pitido cuando quedan menos de once
	ld hl,0e0e3h		;45ed   ; el reloj tambien va en BCD, dos parejas
	ld a,(hl)			;45f0
	sub 001h		;45f1   ; `sub 1 / daa` en vez de `dec`: el `dec` no deja el acarreo que la pareja alta BCD necesita
	daa			;45f3
	ld (hl),a			;45f4
	inc hl			;45f5
	ld a,(hl)			;45f6   ; La pareja alta solo baja si la baja pidio prestamo
	jr nc,TIEMPO_MIRA_AVISO		;45f7
	sub 001h		;45f9
	daa			;45fb
	ld (hl),a			;45fc
TIEMPO_MIRA_AVISO:
	dec hl			;45fd
	or a			;45fe
	jr nz,PINTA_TIEMPO		;45ff
	ld a,(hl)			;4601
	cp 011h		;4602   ; Menos de 0x11 segundos: el aviso
	jr nc,PINTA_TIEMPO		;4604
	dec c			;4606
	jr nz,PINTA_TIEMPO		;4607
	push af			;4609   ; el aviso suena y la vuelta sigue: el `push` guarda las banderas que hacen falta despues
	push hl			;460a
	ld a,009h		;460b
	call 0c850h		;460d   ; DISCO: al gancho (suena) en vez de `call PIDE_SONIDO` | Sonido 9
	pop hl			;4610
	pop af			;4611
PINTA_TIEMPO:		; Las cuatro cifras del reloj
	ld b,002h		;4612   ; dos parejas BCD: los cuatro digitos del reloj
	ld de,03827h		;4614
	ld hl,0e0e4h		;4617
	jp PINTA_BCD		;461a
PINTA_PANEL:		; Pinta el panel entero: rotulos, tiempo, distancia, fase, record y marcador
	ld hl,05713h		;461d   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | el panel se pinta entero de una vez: rotulos, reloj, distancia, fase, record y marcador
	call ESCRIBE_CADENA		;4620
	call PINTA_TIEMPO		;4623
	call PINTA_DISTANCIA		;4626
	call PINTA_FASE		;4629
PINTA_RECORD:		; Las seis cifras del record
	ld hl,0e042h		;462c   ; el record va en 0x380F, tres bytes
	ld de,0380fh		;462f
	call PINTA_TRES_BYTES		;4632
PINTA_MARCADOR:		; Las seis cifras del marcador
	ld de,03805h		;4635   ; y el marcador en 0x3805
	ld hl,0e045h		;4638
PINTA_TRES_BYTES:
	ld b,003h		;463b
	jr PINTA_BCD		;463d
AVANZA_DISTANCIA:		; Descuenta la distancia que queda al ritmo que marca la velocidad
	ld hl,0e0e9h		;463f
	dec (hl)			;4642   ; 0xE0E9 es el contador; se recarga con la mitad del periodo de 0xE100, y esa recarga es lo que demuestra que 0xE100 es un periodo y no una velocidad
	ret nz			;4643
	ld a,(0e100h)		;4644
	srl a		;4647   ; la mitad del periodo: la distancia baja al doble de ritmo que la animacion
	dec a			;4649
	ld (hl),a			;464a
	ld hl,0e0e6h		;464b   ; Distancia a cero: 0xE00D avisa de que se ha llegado a la meta
	ld a,(hl)			;464e   ; los dos bytes de la distancia mirados de una vez con el `or`
	dec hl			;464f
	or (hl)			;4650
	jr nz,DISTANCIA_RESTA		;4651
	inc a			;4653
	ld (0e00dh),a		;4654
	ret			;4657
DISTANCIA_RESTA:
	ld a,(hl)			;4658   ; un metro por paso, en BCD
	sub 001h		;4659   ; Un descuento por paso, en BCD, con el prestamo subiendo al byte alto
	daa			;465b
	ld (hl),a			;465c
	ld c,a			;465d   ; C se queda el byte bajo, que DISTANCIA_MIRA consulta
	inc hl			;465e
	jr nc,DISTANCIA_MIRA		;465f
	ld a,(hl)			;4661
	sub 001h		;4662
	daa			;4664
	ld (hl),a			;4665
DISTANCIA_MIRA:
	ld a,c			;4666
	or a			;4667
	jr nz,DISTANCIA_PINTA		;4668
	or (hl)			;466a   ; con el byte bajo a cero y el alto distinto, se acaba de cruzar una centena
	jr z,DISTANCIA_PINTA		;466b
	ld a,(hl)			;466d
	and 003h		;466e   ; y de esas, una de cada cuatro: cada 400 metros
	jr nz,DISTANCIA_PINTA		;4670
	inc a			;4672
	ld (0e107h),a		;4673   ; Cada 400 metros (?), 0xE107
DISTANCIA_PINTA:
	call MIRA_LA_CURVA		;4676
PINTA_DISTANCIA:		; Las cuatro cifras de la distancia
	ld b,002h		;4679   ; dos parejas: los cuatro digitos de la distancia
	ld de,0382fh		;467b
	ld hl,0e0e6h		;467e
	jr PINTA_BCD		;4681
PINTA_FASE:		; Las dos cifras del numero de fase
	ld de,0381ch		;4683   ; la fase es un solo byte, dos digitos
	ld hl,0e0e0h		;4686
	ld b,001h		;4689
PINTA_BCD:		; Escribe B bytes BCD de (HL) hacia abajo en la VRAM (DE) hacia arriba, dos cifras por byte
	ld a,(hl)			;468b
	push af			;468c
	and 00fh		;468d
	or 010h		;468f   ; Los digitos empiezan en la casilla 0x10, que es el '0' de la fuente
	ld c,a			;4691   ; el nibble bajo se guarda en C mientras se saca el alto
	pop af			;4692   ; El mismo byte otra vez: ahora el nibble alto, bajado con las cuatro rotaciones
	and 0f0h		;4693
	rra			;4695
	rra			;4696
	rra			;4697
	rra			;4698
	or 010h		;4699
	call ESCRIBE_BYTE_VRAM		;469b
	inc de			;469e   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | el alto se escribe primero y el bajo detras, que en pantalla van en ese orden
	ld a,c			;469f
	call ESCRIBE_BYTE_VRAM		;46a0
	dec hl			;46a3   ; Los bytes BCD se recorren hacia abajo y la pantalla hacia arriba: van al reves
	inc de			;46a4
	djnz PINTA_BCD		;46a5
	ret			;46a7

; ----------------------------------------------------------------------
; ----------------------------------------------------------------------
; QUE DECORADO TOCA
; ----------------------------------------------------------------------
; Cuatro tablas encadenadas, y las cuatro cierran clavadas:
; 0x46EA  dos bytes por fase; elige uno de los dos segun el
; bit 4 de la distancia -> 0xE18A
; 0x47C3 del cartucho  un puntero por fase, que apunta dentro de la tabla
; de abajo (las ventanas se solapan)
; 0x47D7 del cartucho  veinte punteros a las listas
; 0x46FE  cinco listas de ocho bytes -> 0xE18B
; ----------------------------------------------------------------------
ELIGE_DECORADO:		; Segun la fase y la distancia, deja en 0xE18A y 0xE18B lo que toca dibujar a los lados de la pista
	ld a,(0e0e0h)		;46a8   ; la fase, en su nibble bajo, elige la pareja de decorados
	and 00fh		;46ab
	ld hl,046eah		;46ad
	add a,a			;46b0   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | por dos: la tabla son parejas
	call SUMA_A_HL		;46b1
	ld a,(0e0e6h)		;46b4
	and 010h		;46b7   ; Bit 4 de la distancia: uno u otro
	jr z,DECORADO_SEGUNDA		;46b9
	inc hl			;46bb
DECORADO_SEGUNDA:
	ld a,(hl)			;46bc
	ld (0e18ah),a		;46bd   ; 0xE18A se queda el byte del decorado elegido por la fase y el bit 4 de la distancia
	ld a,(0e0e0h)		;46c0
	and 00fh		;46c3
	ld hl,04726h		;46c5
	add a,a			;46c8   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call SUMA_A_HL		;46c9
	ld e,(hl)			;46cc   ; El puntero de la fase abre una VENTANA dentro de la tabla de veinte punteros; la distancia elige dentro de ella
	inc hl			;46cd
	ld d,(hl)			;46ce
	ex de,hl			;46cf
	ld a,(0e0e6h)		;46d0   ; La distancia, por cuartos
	and 0fch		;46d3   ; los dos bits de abajo fuera y dos rotaciones: la distancia partida en cuartos de centena
	rrca			;46d5
	rrca			;46d6
	res 3,a		;46d7
	cp 004h		;46d9   ; por debajo de cuatro se coge la entrada tal cual
	jr c,DECORADO_INDICE		;46db
	dec a			;46dd
DECORADO_INDICE:
	add a,a			;46de
	call SUMA_A_HL		;46df
	ld e,(hl)			;46e2
	inc hl			;46e3
	ld d,(hl)			;46e4
	ex de,hl			;46e5
	ld (0e18bh),hl		;46e6   ; 0xE18B queda apuntando a la lista de ocho bytes que toca
	ret			;46e9

; ----------------------------------------------------------------------
; DATOS decorado_por_fase: Dos bytes por fase, diez fases: 0x46AD los indexa y
;   el bit 4 de la distancia elige cual de los dos. Acaba justo donde empiezan
;   las listas
;   0x46ea..0x46fe  (20 bytes)
DATA_decorado_por_fase:
	defb 080h,000h	; 46ea
	defb 0a0h,0a0h	; 46ec
	defb 050h,050h	; 46ee
	defb 0e0h,0e0h	; 46f0
	defb 050h,050h	; 46f2
	defb 000h,020h	; 46f4
	defb 0e0h,0e0h	; 46f6
	defb 020h,020h	; 46f8
	defb 000h,000h	; 46fa
	defb 0ffh,0ffh	; 46fc

; ----------------------------------------------------------------------
; DATOS listas_de_decorado: Cinco listas de ocho bytes. Es a donde apuntan los
;   veinte punteros de 0x47D7 del cartucho, y acaban clavadas donde empieza la
;   tabla de fases
;   0x46fe..0x4726  (40 bytes)
DATA_listas_de_decorado:
	defb 001h,005h,0ffh,000h,012h,005h,0ffh,000h	; 46fe  ........
	defb 011h,001h,000h,012h,000h,001h,012h,000h	; 4706  ........
	defb 000h,0ffh,003h,011h,001h,005h,0ffh,003h	; 470e  ........
	defb 000h,0ffh,003h,003h,000h,011h,001h,012h	; 4716  ........
	defb 005h,0ffh,005h,0ffh,003h,012h,005h,0ffh	; 471e  ........

; ----------------------------------------------------------------------
; DATOS decorado_puntero_por_fase_4726: parte (0x47C3-0x47FF del cartucho) de
;   decorado_puntero_por_fase: Diez punteros, uno por fase, que apuntan DENTRO
;   de la tabla de al lado con ventanas que se solapan. 0x46C5 lo indexa (con
;   34 bytes distintos del cartucho)
;   0x4726..0x4762  (60 bytes)
DATA_decorado_puntero_por_fase_4726:
	defb 05ah,047h,048h,047h,050h,047h,05ah,047h,052h,047h,054h,047h,05ch,047h,048h,047h	; 4726  ZGHGPGZGRGTG\GHG	DISCO: datos distintos del cartucho (datos decorado_puntero_por_fase) (desde 0x4726, 20 bytes)
	defb 054h,047h,03ah,047h,016h,047h,0feh,046h,016h,047h,0feh,046h,01eh,047h,00eh,047h	; 4736  TG:G.G.F.G.F.G.G
	defb 0feh,046h,00eh,047h,006h,047h,016h,047h,006h,047h,0feh,046h,016h,047h,006h,047h	; 4746  .F.G.G.G.G.F.G.G
	defb 00eh,047h,006h,047h,01eh,047h,006h,047h,01eh,047h,006h,047h	; 4756  .G.G.G.G.G.G

; ======================================================================
; CODIGO 0x4762..0x479c  (58 bytes)
; ======================================================================


HAY_SORPRESA:		; Mientras 0xE18E este encendido devuelve C=3, y descuenta 0xE18F hasta apagarlo
	ld a,(0e18eh)		;4762   ; la sorpresa es la que aparece de tarde en tarde y no en cada tramo
	rra			;4765   ; El bit 0 de 0xE18E al acarreo: apagado, no hay sorpresa
	ret nc			;4766
	ld hl,0e18fh		;4767
	dec (hl)			;476a   ; 0xE18F es la vida que le queda; al agotarse, la sorpresa se apaga sola
	jr nz,SORPRESA_SI		;476b
	xor a			;476d
	ld (0e18eh),a		;476e
SORPRESA_SI:
	ld c,003h		;4771   ; C = 3 al apagarse: es lo que el llamador lee para saber que ya no esta
	ret			;4773
MIRA_SORPRESA:		; Enciende 0xE18E en ciertos multiplos de 100 metros, con la duracion que da la tabla de al lado
	ld a,(0e0e0h)		;4774   ; la tabla de 0x479C da la vida de la sorpresa, una por fase
	and 00fh		;4777
	ld hl,0479ch		;4779
	call SUMA_A_HL		;477c   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld de,(0e0e5h)		;477f
	ld a,d			;4783
	cp 004h		;4784   ; Solo con 400 metros o mas por delante
	ret c			;4786
	ld a,e			;4787   ; Y justo en la centena exacta
	or a			;4788
	ret nz			;4789
	ld a,(0e0e0h)		;478a
	add a,d			;478d   ; y la fase corre el reparto, asi que no salen siempre en los mismos sitios
	and 003h		;478e   ; Una de cada cuatro centenas, corrida segun la fase
	cp 002h		;4790
	ret nz			;4792
	inc a			;4793
	ld (0e18eh),a		;4794   ; encendida, con su vida cargada
	ld a,(hl)			;4797
	ld (0e18fh),a		;4798
	ret			;479b

; ----------------------------------------------------------------------
; DATOS duracion_sorpresa: Diez bytes, uno por fase: cuanto dura lo que
;   enciende 0x4774. La fase 1 lleva 7 y las demas entre 2 y 6
;   0x479c..0x47a6  (10 bytes)
DATA_duracion_sorpresa:
	defb 007h,002h,002h,003h,003h,004h,004h,005h,006h,006h	; 479c  ..........

; ======================================================================
; CODIGO 0x47a6..0x4871  (203 bytes)
; ======================================================================


PREPARA_ROTULO:		; Limpia la pantalla y pone en blanco los colores del tercio de abajo para el rotulo
	call MONTA_LA_FUENTE		;47a6
	ld de,01080h		;47a9   ; Colores del banco 2, casillas 0x10 a 0x40
	ld bc,00180h		;47ac
	ld a,070h		;47af   ; el 0x70 en los colores del banco 2 antes de escribir nada
	call RELLENA_VRAM		;47b1
	xor a			;47b4
	ld (0e00ah),a		;47b5
	ld b,0e0h		;47b8   ; Fondo y borde a 0xE0
	call PONE_REGISTRO_7		;47ba
	ld de,03800h		;47bd
	ld bc,00300h		;47c0
	xor a			;47c3
	call RELLENA_VRAM		;47c4
DIBUJA_ROTULO:		; Dibuja una columna del rotulo por llamada, 23 columnas de dos casillas; devuelve C mientras queda
	ld hl,0e00ah		;47c7   ; 0xE00A cuenta por que columna va el rotulo
	ld a,(hl)			;47ca
	inc (hl)			;47cb
	cp 017h		;47cc   ; 23 columnas
	jr nc,ROTULO_ESPERA		;47ce
	ld de,03885h		;47d0   ; 0x3885 es la casilla por la que empieza
	ld c,a			;47d3
	add a,e			;47d4
	ld e,a			;47d5
	ld a,c			;47d6
	add a,a			;47d7
	add a,0b2h		;47d8   ; Las casillas van de dos en dos: 0xB2, 0xB4, 0xB6...
	ld c,a			;47da
	ld b,003h		;47db   ; tres escrituras por columna, una fila cada una
	xor a			;47dd
ROTULO_COLUMNA:
	call ESCRIBE_BYTE_VRAM		;47de   ; La primera pasada escribe un 0 -la casilla vacia de encima- y las otras dos, las dos casillas del rotulo, una fila cada una
	ld a,020h		;47e1   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | 0x20 casillas para bajar de fila
	call SUMA_A_DE		;47e3
	ld a,c			;47e6
	inc c			;47e7
	djnz ROTULO_COLUMNA		;47e8
	scf			;47ea   ; El acarreo dice que quedan columnas
	ret			;47eb
ROTULO_ESPERA:
	push af			;47ec   ; y con las 23 columnas puestas, el copyright debajo
	ld hl,05742h		;47ed   ; "(c)KONAMI 1984"
	call ESCRIBE_CADENA		;47f0   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	pop af			;47f3
	cp 034h		;47f4   ; Y despues, 29 fotogramas mas de pausa antes de seguir
	ret c			;47f6
	or a			;47f7
	ret			;47f8
SUBE_LOGO:		; Dibuja el logotipo -tres filas de 3, 11 y 12 casillas- una fila mas arriba cada vez, y borra el rastro que deja debajo
	ld hl,(0e00eh)		;47f9   ; 0xE00E lleva la altura a la que va el logotipo
	ld de,00020h		;47fc
	add hl,de			;47ff   ; Una fila menos en cada llamada
	ld (0e00eh),hl		;4800
	ex de,hl			;4803
	or a			;4804
	ld hl,03aaah		;4805
	sbc hl,de		;4808
	ex de,hl			;480a
	ld a,044h		;480b   ; Las 26 casillas van seguidas desde la 0x44; las filas las corta el 0x0E - C de abajo: 3, 11 y 12 de ancho
	ld bc,00303h		;480d   ; tres filas y tres columnas para empezar
LOGO_FILA:
	push de			;4810
LOGO_CASILLA:
	call ESCRIBE_BYTE_VRAM		;4811
	inc de			;4814   ; A no se reinicia entre filas: las casillas van seguidas por todo el logotipo
	inc a			;4815
	djnz LOGO_CASILLA		;4816
	pop de			;4818
	ld hl,00020h		;4819
	add hl,de			;481c
	ex de,hl			;481d
	ld h,a			;481e
	ld a,00eh		;481f   ; B se recarga con 0x0E menos C: la fila de arriba lleva 3 casillas y las dos de abajo 11 y 12
	sub c			;4821
	ld b,a			;4822
	ld a,h			;4823
	dec c			;4824
	jr nz,LOGO_FILA		;4825
	ld bc,0000ch		;4827   ; Borra las doce casillas que quedan debajo
	xor a			;482a
	call RELLENA_VRAM		;482b
	ld hl,0e00ah		;482e   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	dec (hl)			;4831
	ret			;4832
ESCRIBE_BYTE_VRAM:		; Escribe A en la VRAM (DE)
	call APUNTA_VRAM		;4833
	exx			;4836   ; El puerto va en C': APUNTA_VRAM lo dejo alli
	out (c),a		;4837
	exx			;4839
	ei			;483a
	ret			;483b
MUERTA_LEE_BYTE_VRAM:		; Codigo muerto: lee un byte de la VRAM (DE). Gemela de la de escribir, que se usa diez veces
	call MUERTA_APUNTA_VRAM_LEER		;483c
	exx			;483f
	in a,(c)		;4840   ; La gemela muerta lee por el `in` del puerto que dejo en C' la otra rutina muerta
	exx			;4842
	ei			;4843
	ret			;4844
APUNTA_VRAM:		; Apunta la VRAM para ESCRIBIR y deja el puerto de datos en C'
	ex af,af'			;4845
	ex de,hl			;4846
	call 00053h		;4847   ; BIOS SETWRT - Enables VDP to write
	di			;484a
	ex de,hl			;484b
	exx			;484c
	ld a,(00007h)		;484d   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld c,a			;4850
	exx			;4851
	ex af,af'			;4852
	ret			;4853
MUERTA_APUNTA_VRAM_LEER:		; Codigo muerto: apunta la VRAM para LEER. Solo la llama la otra rutina muerta
	ex de,hl			;4854
	call 00050h		;4855   ; BIOS SETRD - Enables VDP to read
	di			;4858
	ex de,hl			;4859
	exx			;485a
	ld a,(00006h)		;485b   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld c,a			;485e
	exx			;485f
	ret			;4860
SUMA_A_HL:		; HL = HL + A
	add a,l			;4861   ; suma A a HL de 16 bits, que el Z80 no tiene `add hl,a`
	ld l,a			;4862
	ret nc			;4863
	inc h			;4864
	ret			;4865
SUMA_A_DE:		; DE = DE + A
	add a,e			;4866   ; y la misma para DE
	ld e,a			;4867
	ret nc			;4868
	inc d			;4869
	ret			;486a
ESTADO_15_MAPA:		; Estado 15: el mapa, en siete pasos
	ld a,(0e001h)		;486b   ; el mapa tambien va por pasos, con su tabla
	call DESPACHA		;486e   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)

; ----------------------------------------------------------------------
; DATOS tabla_mapa: Los SIETE pasos del estado 15, del CALL de 0x486E
;   0x4871..0x487f  (14 bytes)
DATA_tabla_mapa:
	defb 07fh,048h,099h,048h,0a0h,048h,0d7h,048h,0f3h,048h,000h,049h,057h,049h	; 4871  .H.H.H.H.H.IWI

; ======================================================================
; CODIGO 0x487f..0x4964  (229 bytes)
; ======================================================================


MAPA_0_PREPARA:		; Paso 0: prepara los punteros y pinta de blanco los colores del mapa
	ld hl,04964h		;487f   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Aqui empiezan las filas del dibujo
	ld (0e0f2h),hl		;4882
	ld hl,03884h		;4885   ; Y esta es la casilla por la que se empieza a pintar
	ld (0e0f0h),hl		;4888
	ld de,01080h		;488b   ; los colores del banco 2 a 0xF4 antes de dibujar el mapa
	ld bc,00180h		;488e
	ld a,0f4h		;4891
	call RELLENA_VRAM		;4893
	jp SIGUIENTE_PASO		;4896   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
MAPA_1_BORDE:		; Paso 1: la linea de arriba del marco
	ld de,03883h		;4899   ; y el borde de arriba con el tile 0x92
	ld a,092h		;489c
	jr MAPA_BORDE		;489e
MAPA_2_FILA:		; Paso 2: una fila del mapa cada dos fotogramas, hasta el 0x00 que cierra los datos
	ld a,(0e003h)		;48a0   ; una fila cada dos fotogramas: el mapa se dibuja a la vista
	rra			;48a3
	ret c			;48a4
	ld hl,(0e0f0h)		;48a5
	ld a,020h		;48a8   ; Baja una fila
	call SUMA_A_HL		;48aa
	ld (0e0f0h),hl		;48ad
	ex de,hl			;48b0
	push de			;48b1
	ld a,00ah		;48b2   ; Limpia la fila antes de escribirla
	ld bc,00018h		;48b4
	call RELLENA_VRAM		;48b7
	pop de			;48ba
	inc de			;48bb   ; y por dentro el 4, 0x16 casillas: el marco deja una a cada lado
	ld a,004h		;48bc
	ld c,016h		;48be
	call RELLENA_VRAM		;48c0
	ld hl,(0e0f2h)		;48c3
	ld a,(hl)			;48c6
	inc hl			;48c7
	or a			;48c8
	jp z,SIGUIENTE_PASO		;48c9   ; Un 0x00 en los datos: se acabo el dibujo
	ld e,a			;48cc   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	inc a			;48cd
	jr z,MAPA_2_GUARDA		;48ce   ; 0xFF: esta fila no lleva texto
	call ESCRIBE_CADENA_EN_DE		;48d0
MAPA_2_GUARDA:
	ld (0e0f2h),hl		;48d3
	ret			;48d6
MAPA_3_BORDE:		; Paso 3: la linea de abajo del marco
	ld de,03aa3h		;48d7   ; el borde de abajo: esquina, tramo de 24 y la otra esquina
	ld a,091h		;48da
MAPA_BORDE:
	call ESCRIBE_BYTE_VRAM		;48dc
	inc de			;48df
	ld bc,00018h		;48e0
	add a,004h		;48e3   ; Tres casillas: la esquina (A), el tramo (A + 4, 24 veces) y la otra esquina (A + 2)
	push af			;48e5
	call RELLENA_VRAM		;48e6
	pop af			;48e9
	sub 002h		;48ea
	exx			;48ec
	out (c),a		;48ed   ; El puerto sigue apuntado tras el relleno: la esquina derecha sale por el `out` directo
	exx			;48ef
	jp SIGUIENTE_PASO		;48f0
MAPA_4_TRAZO:		; Paso 4: prepara el trazado del recorrido
	ld hl,03a14h		;48f3   ; Por donde empieza el camino, en la tabla de nombres
	ld (0e0f4h),hl		;48f6
	xor a			;48f9
	ld (0e0f6h),a		;48fa
	jp SIGUIENTE_PASO		;48fd
MAPA_5_TRAZA:		; Paso 5: un paso del recorrido cada dos fotogramas
	ld a,(0e003h)		;4900   ; tambien uno de cada dos fotogramas
	rra			;4903
	ret c			;4904
	ld hl,0e0f6h		;4905
	ld a,(hl)			;4908
	ld de,04a13h		;4909   ; El paso que toca, de la lista de 0x4A13
	call SUMA_A_DE		;490c   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(de)			;490f
	ld (0e0d0h),a		;4910
	cp 020h		;4913   ; Un 0x20 cierra la lista
	jp z,SIGUIENTE_PASO		;4915
	inc (hl)			;4918
	ld c,097h		;4919
	ld a,(0e0e7h)		;491b   ; Hasta donde ha llegado el pinguino va de un color, y lo que falta de otro
	cp (hl)			;491e
	jr c,TRAZO_PARTE		;491f
	ld c,0a4h		;4921
TRAZO_PARTE:
	ld hl,0e0d0h		;4923
	xor a			;4926
	rrd		;4927   ; El RRD parte el byte: nibble bajo a B (la casilla) y nibble alto a A (la direccion)
	ld b,a			;4929
	ld a,(hl)			;492a
	ld hl,PASO_ARRIBA		;492b   ; El nibble alto indexa el codigo de abajo, que va de cuatro en cuatro bytes
	call SUMA_A_HL		;492e   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld de,(0e0f4h)		;4931
	call SALTA_A_HL		;4935
	ld (0e0f4h),de		;4938
	ld a,b			;493c
	add a,c			;493d
	call ESCRIBE_BYTE_VRAM		;493e
	scf			;4941   ; el acarreo dice que quedan pasos por trazar
	ret			;4942
SALTA_A_HL:		; El otro despachador: aqui A no indexa direcciones sino el codigo de abajo
	jp (hl)			;4943

; ----------------------------------------------------------------------
; ----------------------------------------------------------------------
; LOS CUATRO PASOS DEL RECORRIDO
; ----------------------------------------------------------------------
; Cuatro trozos de cuatro bytes justos, para que el nibble alto
; del dato (0, 4, 8 o C) caiga clavado en uno de ellos.
; ----------------------------------------------------------------------
PASO_ARRIBA:		; Una fila menos: -0x20
	ld a,0e0h		;4944   ; arriba es restar 0x20, o sea sumar 0xE0
	jr PASO_ARRIBA_SUMA		;4946
PASO_DERECHA:		; Una casilla mas
	ld a,001h		;4948   ; y a la derecha, una casilla
	jr PASO_SUMA		;494a
PASO_ABAJO:		; Una fila mas: +0x20
	ld a,020h		;494c
	jr PASO_SUMA		;494e
PASO_IZQUIERDA:		; Una casilla menos
	ld a,0ffh		;4950
PASO_ARRIBA_SUMA:
	dec d			;4952
PASO_SUMA:
	call SUMA_A_DE		;4953
	ret			;4956
MAPA_6_ESPERA:		; Paso 6: espera y pone 0xE000 a 9, pero ESPERA_80_Y_ESTADO lo sube: cae en el estado 10, el que monta la fase (el 9 ya corrio antes del mapa)
	ld hl,0e004h		;4957
	dec (hl)			;495a
	ret nz			;495b
	ld a,009h		;495c   ; El 9 que ESPERA_80_Y_ESTADO subira a 10
	ld (0e000h),a		;495e
	jp ESPERA_80_Y_ESTADO		;4961

; ----------------------------------------------------------------------
; DATOS mapa_dibujo: Las filas del mapa, una detras de otra: un byte de
;   columna y detras las casillas, o un 0xFF si la fila va vacia. El 0x00 de
;   0x4A12 lo cierra. Son dieciseis filas, y la ultima es el rotulo ANTARCTICA
;   (c)KONAMI
;   0x4964..0x4a13  (175 bytes)
DATA_mapa_dibujo:
	defb 0ffh,0ceh,05eh,05fh,060h,061h,0ffh,0edh,062h,00fh,00fh,00fh,00fh,00fh,063h,064h	; 4964  ..^_`a..b.....cd
	defb 065h,0ffh,008h,066h,004h,004h,004h,004h,067h,00fh,00fh,00fh,00fh,00fh,00fh,00fh	; 4974  e..f....g.......
	defb 068h,0ffh,028h,069h,06ah,064h,088h,089h,07eh,00fh,00fh,00fh,00fh,00fh,00fh,00fh	; 4984  h.(ijd..~.......
	defb 06bh,0ffh,049h,06ch,06dh,07fh,007h,080h,00fh,00fh,00fh,00fh,00fh,00fh,00fh,061h	; 4994  k.Ilm..........a
	defb 0ffh,06ah,067h,081h,082h,00fh,00fh,00fh,08dh,08eh,08fh,090h,00fh,00fh,06eh,0ffh	; 49a4  .jg...........n.
	defb 08ah,06fh,00fh,00fh,00fh,00fh,00fh,08ch,00fh,00fh,00fh,00fh,00fh,070h,0ffh,0abh	; 49b4  .o...........p..
	defb 071h,00fh,00fh,083h,084h,00fh,00fh,00fh,00fh,00fh,00fh,072h,0ffh,0cbh,073h,00fh	; 49c4  q..........r..s.
	defb 00fh,085h,007h,086h,00fh,00fh,00fh,00fh,00fh,074h,0ffh,0ebh,069h,075h,076h,08ah	; 49d4  .........t..iuv.
	defb 08bh,087h,00fh,00fh,00fh,00fh,077h,0ffh,010h,078h,00fh,00fh,00fh,00fh,079h,0ffh	; 49e4  ......w..x....y.
	defb 030h,07ah,075h,07bh,07ch,07dh,0ffh,0ffh,067h,021h,02eh,034h,021h,032h,023h,034h	; 49f4  0zu{|}..g!.4!2#4
	defb 029h,023h,021h,004h,004h,01ah,02bh,02fh,02eh,021h,02dh,029h,0ffh,0ffh,000h	; 4a04  )#!...+/.!-)...

; ----------------------------------------------------------------------
; DATOS mapa_recorrido: Los cuarenta pasos del camino: nibble alto la
;   direccion (0 arriba, 4 derecha, 8 abajo, C izquierda) y nibble bajo la
;   casilla que se dibuja. El 0x20 de 0x4A3B lo cierra
;   0x4a13..0x4a3c  (41 bytes)
DATA_mapa_recorrido:
	defb 0c4h,0c4h,0c0h,00bh,002h,002h,0c5h,00ch,0c5h,0c5h,0c6h,086h,087h,0c5h,002h,00ch	; 4a13  ................
	defb 00ah,009h,048h,043h,00ch,00ch,001h,045h,045h,045h,042h,085h,047h,042h,082h,082h	; 4a23  ..HC...EEEB.GB..
	defb 085h,04bh,082h,082h,08bh,0c4h,082h,08bh,020h	; 4a33  .K......

; ----------------------------------------------------------------------
; DATOS tabla_de_fases: Las DIEZ fases, cuatro bytes cada una: centenas de
;   metros, casilla del mapa donde empieza, y el tiempo en BCD. Cierra clavada
;   en 0x4A64, donde vuelve a haber codigo. Salen 1500 m/100 s, 1700/120,
;   1100/80, 1200/80, 1200/80, 500/40, 2600/165, 1200/90, 1500/100 y 1200/90
;   0x4a3c..0x4a64  (40 bytes)
DATA_tabla_de_fases:
	defb 015h,000h,000h,001h	; 4a3c
	defb 017h,003h,020h,001h	; 4a40
	defb 011h,008h,080h,000h	; 4a44
	defb 012h,00ch,080h,000h	; 4a48
	defb 012h,010h,080h,000h	; 4a4c
	defb 005h,015h,040h,000h	; 4a50
	defb 026h,016h,065h,001h	; 4a54
	defb 012h,01dh,090h,000h	; 4a58
	defb 015h,022h,000h,001h	; 4a5c
	defb 012h,025h,090h,000h	; 4a60

; ======================================================================
; CODIGO 0x4a64..0x4ae7  (131 bytes)
; ======================================================================


MONTA_LA_FASE:		; Prepara la fase entera: borra las variables de pista, carga los graficos y monta el decorado
	ld hl,0e0f0h		;4a64   ; Borra 0x130 bytes de variables de pista, obstaculos y sonido
	ld de,0e0f1h		;4a67
	ld bc,00130h		;4a6a
	ld (hl),000h		;4a6d   ; el `ld (hl),0` mas el `ldir` es el borrado clasico: se siembra el primero y se arrastra
	ldir		;4a6f
	ld a,010h		;4a71
	ld h,a			;4a73
	ld l,a			;4a74
	ld (0e100h),hl		;4a75   ; Periodo inicial 0x10, cerca del tope lento: cada fase arranca despacio
	ld (0e110h),a		;4a78   ; 0xE110 es el otro periodo, el del decorado
	ld a,008h		;4a7b   ; 0xE149 arranca en 8
	ld (0e149h),a		;4a7d
	ld a,005h		;4a80
	ld (0e0e9h),a		;4a82   ; y 0xE0E9 en 5, que es lo que tarda el primer descuento de distancia
	ld hl,03030h		;4a85   ; Segun sea la fase par o impar, una pareja de casillas u otra
	ld a,(0e0e0h)		;4a88   ; el bit 0 de la fase: par o impar
	rra			;4a8b
	jr nc,FASE_CASILLAS		;4a8c
	ld hl,03434h		;4a8e
FASE_CASILLAS:
	ld (0e10eh),hl		;4a91
	ld a,001h		;4a94
	ld (0e13bh),a		;4a96   ; Mientras se monta la fase no se puede empezar otra partida
	call CARGA_BANCO_1		;4a99   ; Los cuatro cargadores de graficos comprimidos
	call CARGA_BANCO_2		;4a9c   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call CARGA_SPRITES		;4a9f
	call MONTA_SPRITES_PARTIDA		;4aa2
	call MONTA_LA_PISTA		;4aa5   ; Y el montaje de la pista
	xor a			;4aa8
	ld (0e13bh),a		;4aa9   ; montada la fase, se levanta el cerrojo
	ret			;4aac
PASO_DE_PARTIDA:		; Todo lo que pasa en un fotograma de juego
	call PINTA_VELOCIMETRO		;4aad   ; el paso de partida empieza por lo que se ve: el velocimetro y el pez
	call MUEVE_EL_PEZ		;4ab0
	ld a,(0e140h)		;4ab3   ; 0xE140: esta en el agua, y entonces no se juega
	or a			;4ab6
	jp nz,SIGUE_EN_EL_AGUA		;4ab7
	ld a,(0e142h)		;4aba   ; 0xE142: se esta cayendo
	or a			;4abd
	jp nz,SIGUE_CAIDA		;4abe
	call AJUSTA_DIFICULTAD		;4ac1   ; la dificultad se ajusta antes de leer el mando
	call MUEVE_PINGUINO		;4ac4   ; Los mandos
	call ARRASTRA_PINGUINO		;4ac7
	call MIRA_EL_PEZ		;4aca   ; El pez
	call MIRA_EL_BORDE		;4acd   ; y el borde se mira despues de moverse, no antes
	ld a,(0e140h)		;4ad0   ; si se ha caido al agua, la pista ya no avanza en este paso
	or a			;4ad3
	ret nz			;4ad4
	call AVANZA_LA_PISTA		;4ad5
	call DIBUJA_LA_META		;4ad8
	call AVANZA_DISTANCIA		;4adb   ; La distancia que queda y el decorado que toca
	call ELIGE_DECORADO		;4ade
	call CREA_OBSTACULO		;4ae1   ; y por ultimo los obstaculos nuevos y las nubes
	jp LAS_NUBES		;4ae4

; ----------------------------------------------------------------------
; DATOS poses_del_pinguino: Diez poses de cuatro bytes: los cuatro patrones de
;   sprite que forman el pinguino en cada postura. 0x4BD5 del cartucho las
;   reparte de cuatro en cuatro por los atributos
;   0x4ae7..0x4b0f  (40 bytes)
DATA_poses_del_pinguino:
	defb 000h,004h,008h,00ch	; 4ae7
	defb 010h,014h,018h,01ch	; 4aeb
	defb 020h,024h,028h,02ch	; 4aef
	defb 000h,004h,030h,034h	; 4af3
	defb 038h,03ch,040h,044h	; 4af7
	defb 060h,064h,068h,06ch	; 4afb
	defb 020h,048h,04ch,050h	; 4aff
	defb 054h,014h,058h,05ch	; 4b03
	defb 010h,0a8h,018h,0ach	; 4b07
	defb 0b0h,024h,0b4h,02ch	; 4b0b

; ======================================================================
; CODIGO 0x4b0f..0x4be3  (212 bytes)
; ======================================================================


MUEVE_PINGUINO:		; Lee los mandos y mueve al pinguino, o sigue el salto si ya estaba saltando
	ld hl,0e0f9h		;4b0f   ; 0xE0F9 distinto de cero: hay un salto en marcha
	ld a,(hl)			;4b12
	or a			;4b13
	jp nz,SIGUE_SALTO		;4b14
	call LEE_GATILLOS_NUEVOS		;4b17   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Gatillo recien pulsado: empieza el salto
	jp nz,EMPIEZA_SALTO		;4b1a
	ld a,b			;4b1d   ; B trae el mando: en el salto solo importan los bits de los lados
	ld de,(0e078h)		;4b1e   ; Posicion actual: E la Y, D la X
	call MUEVE_A_LOS_LADOS		;4b22
PINGUINO_COLOCA:
	ex de,hl			;4b25
PINGUINO_SPRITES:
	call COLOCA_SPRITES		;4b26
PINGUINO_A_VRAM:		; Vuelca los cuatro atributos del pinguino a la VRAM
	ld hl,0e078h		;4b29
	ld de,03b28h		;4b2c   ; Sprites 10 a 13
	ld bc,00010h		;4b2f   ; 0x10 bytes: cuatro atributos de cuatro
	call COPIA_A_VRAM		;4b32
	jp COLOCA_SOMBRA		;4b35   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
PONE_POSE:		; Copia los cuatro patrones de la pose A a los atributos, saltando de cuatro en cuatro
	exx			;4b38   ; la pose se escribe en el juego alterno para no gastar los registros del llamador
	ld hl,04ae7h		;4b39   ; la tabla de 0x4AE7 son los cuatro patrones de cada pose
	call SUMA_A_HL		;4b3c
	ld de,0e07ah		;4b3f
	ld b,004h		;4b42
POSE_BUCLE:
	ld a,(hl)			;4b44
	ld (de),a			;4b45
	ld a,004h		;4b46   ; De cuatro en cuatro: el campo de patron de cada uno de los cuatro atributos
	add a,e			;4b48
	ld e,a			;4b49
	inc hl			;4b4a
	djnz POSE_BUCLE		;4b4b
	exx			;4b4d
	ret			;4b4e
COLOCA_SPRITES:		; Reparte HL (Y en L, X en H) por los cuatro sprites, sumando 16 a la derecha y abajo
	ld d,h			;4b4f   ; El pinguino son cuatro sprites de 16x16 en cuadro: 0xE078, 0xE07C, 0xE080 y 0xE084
	ld (0e078h),hl		;4b50
	ld a,h			;4b53
	add a,010h		;4b54   ; la pareja de la derecha, 16 pixeles mas alla
	ld h,a			;4b56
	ld (0e07ch),hl		;4b57
	ld a,l			;4b5a
	add a,010h		;4b5b   ; Con la Y bajada 16, la pareja de abajo
	ld l,a			;4b5d
	ld e,a			;4b5e
	ld (0e080h),de		;4b5f
	ld (0e084h),hl		;4b63
	ret			;4b66

; ----------------------------------------------------------------------
; ----------------------------------------------------------------------
; EL SALTO
; ----------------------------------------------------------------------
; Once pasos, uno cada cuatro fotogramas, contados en 0xE0F9.
; Mientras dura, la Y del pinguino se corrige con la curva de
; 0x4BE3, que sube cuatro pixeles y baja otros cuatro; y si el
; gatillo se pulso con una direccion metida, ademas se mueve al
; doble de velocidad hacia ese lado.
; ----------------------------------------------------------------------
EMPIEZA_SALTO:		; Gatillo: suena el salto y se apunta hacia donde va
	ld a,002h		;4b67
	call 0c850h		;4b69   ; DISCO: al gancho (suena) en vez de `call PIDE_SONIDO` | Sonido 2
	ld a,b			;4b6c   ; el mando se mira una sola vez, al arrancar el salto: lo que se pulse despues ya no cambia el rumbo
	and 00ch		;4b6d   ; Bits 2 y 3: izquierda y derecha
	jr z,SALTO_SENTIDO		;4b6f
	ld a,(0e0fah)		;4b71
	and 003h		;4b74
SALTO_SENTIDO:
	ld (0e0fbh),a		;4b76
	jr SALTO_PASO		;4b79
SIGUE_SALTO:		; Un paso de salto cada cuatro fotogramas
	ld a,(0e003h)		;4b7b   ; el salto avanza uno de cada cuatro fotogramas
	and 003h		;4b7e
	ret nz			;4b80
SALTO_PASO:
	ld a,(hl)			;4b81
	inc (hl)			;4b82   ; el paso sube y el valor leido es el de antes
	cp 00bh		;4b83   ; Once pasos y vuelta a cero
	jr nz,SALTO_POSE		;4b85
	ld (hl),000h		;4b87
SALTO_POSE:
	push af			;4b89
	ld c,000h		;4b8a   ; Tres poses: al rematar (paso 11) la de parado (0); durante el salto alternan la 0x10 y la 0x0C con el bit 0 del paso
	cp 00bh		;4b8c
	jr z,SALTO_COLOCA		;4b8e
	ld c,010h		;4b90
	rra			;4b92
	jr c,SALTO_COLOCA		;4b93
	ld c,00ch		;4b95
SALTO_COLOCA:
	ld a,c			;4b97
	call PONE_POSE		;4b98
	pop af			;4b9b   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld hl,04be3h		;4b9c   ; La curva del salto, que se suma a la Y
	call SUMA_A_HL		;4b9f
	ld a,(hl)			;4ba2
	ld de,(0e078h)		;4ba3   ; la altura se le suma a la Y del pinguino
	add a,e			;4ba7
	ld e,a			;4ba8
	ld hl,0e0fbh		;4ba9
	ld a,(hl)			;4bac
	dec a			;4bad
	jr z,SALTO_A_LA_IZQUIERDA		;4bae   ; 0xE0FB dice si el salto lleva ademas movimiento lateral
	dec a			;4bb0
	jr z,SALTO_A_LA_DERECHA		;4bb1
SALTO_TERMINA:
	ex de,hl			;4bb3
	call PINGUINO_SPRITES		;4bb4
	ld a,(0e0f9h)		;4bb7   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | si el salto se acabo en este paso, no se miran choques
	or a			;4bba
	ret nz			;4bbb
	call MIRA_CHOQUES		;4bbc   ; La sombra
	ld a,(0e140h)		;4bbf   ; ni en el agua ni cayendose se puntua el salto
	ld hl,0e142h		;4bc2
	add a,(hl)			;4bc5
	ret nz			;4bc6
	ld hl,0e132h		;4bc7   ; 0xE132 evita cobrar el mismo salto dos veces
	cp (hl)			;4bca
	ret z			;4bcb
	ld (hl),a			;4bcc
	ld de,00030h		;4bcd   ; Treinta puntos por saltar (?)
	jp SUMA_AL_MARCADOR		;4bd0
SALTO_A_LA_IZQUIERDA:
	call MUEVE_IZQUIERDA		;4bd3   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | el salto lateral mueve DOS casillas, no una: por eso las dos llamadas seguidas
	call MUEVE_IZQUIERDA		;4bd6
	jr SALTO_TERMINA		;4bd9
SALTO_A_LA_DERECHA:
	call MUEVE_DERECHA		;4bdb
	call MUEVE_DERECHA		;4bde
	jr SALTO_TERMINA		;4be1

; ----------------------------------------------------------------------
; DATOS curva_del_salto: Doce correcciones con signo para la Y del pinguino:
;   -4,-3,-3,-2,-1,-1,+1,+1,+2,+3,+3,+4. Es el arco del salto, y tambien el
;   balanceo de andar
;   0x4be3..0x4bef  (12 bytes)
DATA_curva_del_salto:
	defb 0fch,0fdh,0fdh,0feh,0ffh,0ffh,001h,001h,002h,003h,003h,004h	; 4be3  ............

; ======================================================================
; CODIGO 0x4bef..0x4c8d  (158 bytes)
; ======================================================================


MUEVE_A_LOS_LADOS:		; Mueve al pinguino a izquierda o derecha segun los bits 2 y 3 de los mandos
	and 00ch		;4bef   ; Sin izquierda ni derecha no hay nada que hacer
	ret z			;4bf1
	ld hl,0e0fah		;4bf2
	cp 00ch		;4bf5   ; Las dos a la vez: se mantiene el sentido que llevaba
	jr z,MANTIENE_SENTIDO		;4bf7
	res 7,(hl)		;4bf9
	cp 004h		;4bfb
	jr nz,MUEVE_DERECHA		;4bfd
MUEVE_IZQUIERDA:		; Una columna a la izquierda; el borde esta en X=0x14
	ld a,d			;4bff   ; con la columna por debajo de 0x14 no se puede ir mas a la izquierda
	cp 014h		;4c00
	ret c			;4c02
	dec d			;4c03
	set 0,(hl)		;4c04   ; Los bits 0 y 1 de 0xE0FA apuntan el ultimo sentido: izquierda enciende el 0 y apaga el 1
	res 1,(hl)		;4c06
	ret			;4c08
MANTIENE_SENTIDO:		; Con las dos direcciones metidas, la primera vez INVIERTE el sentido que llevaba y lo deja apuntado (bit 7 de 0xE0FA); las siguientes repite el nuevo
	ld a,(hl)			;4c09   ; 0xE0FA a cero: no habia sentido anterior que mantener
	or a			;4c0a
	ret z			;4c0b
	bit 7,a		;4c0c   ; El bit 7 marca el empate ya resuelto: la primera vez se invierte el sentido (bit 1: venia de la derecha) y las siguientes se repite el nuevo (bit 0)
	jr z,SENTIDO_CAMBIA		;4c0e
	bit 0,a		;4c10
	jr nz,MUEVE_IZQUIERDA		;4c12
	jr MUEVE_DERECHA		;4c14
SENTIDO_CAMBIA:
	set 7,(hl)		;4c16
	bit 1,a		;4c18
	jr nz,MUEVE_IZQUIERDA		;4c1a
MUEVE_DERECHA:		; Una columna a la derecha; el borde esta en X=0xCC
	ld a,d			;4c1c
	cp 0cch		;4c1d   ; y por la derecha el tope es 0xCC
	ret nc			;4c1f
	set 1,(hl)		;4c20   ; El espejo de la izquierda: enciende el bit 1 y apaga el 0
	res 0,(hl)		;4c22
	inc d			;4c24
	ret			;4c25
ANIMA_ANDAR:		; Las tres poses de andar, una cada ocho fotogramas. La llama la interrupcion, no el paso de partida
	ld hl,0e0f9h		;4c26   ; Ni saltando ni en la escena de la base
	ld a,(0e130h)		;4c29
	or (hl)			;4c2c
	ret nz			;4c2d
	ld a,(0e003h)		;4c2e   ; uno de cada ocho fotogramas: una zancada
	and 007h		;4c31
	ret nz			;4c33
ANDAR_PASO:
	ld hl,0e0f8h		;4c34
	inc (hl)			;4c37   ; 0xE0F8 cuenta las zancadas
	ld a,(hl)			;4c38
	ld c,000h		;4c39   ; Los bits 0-1 de la cuenta reparten el ciclo de poses 0, 4, 0, 8: el paso central entre cada zancada
	rra			;4c3b
	jr nc,ANDAR_POSE		;4c3c
	ld c,004h		;4c3e
	rra			;4c40
	jr nc,ANDAR_POSE		;4c41
	ld c,008h		;4c43
ANDAR_POSE:
	ld a,c			;4c45
	call PONE_POSE		;4c46
	jp PINGUINO_A_VRAM		;4c49   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
COLOCA_SOMBRA:		; Los dos sprites de debajo del pinguino; en el salto y en la caida las dos mitades se MONTAN una sobre otra y la sombra se estrecha cuanto mas alto va
	ld hl,(0e078h)		;4c4c
	ld a,l			;4c4f   ; la sombra va 0x1E pixeles mas abajo y 0x10 a la derecha del pinguino
	add a,01eh		;4c50
	ld l,a			;4c52
	ld c,a			;4c53
	ld a,h			;4c54
	add a,010h		;4c55
	ld b,a			;4c57
	ld de,04c8ch		;4c58   ; La tabla del salto, apuntada un byte antes (ver la nota de abajo)
	ld a,(0e0f9h)		;4c5b   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	or a			;4c5e
	jr nz,SOMBRA_SEPARA		;4c5f
	ld de,04c96h		;4c61   ; Y la de la caida
	ld a,(0e143h)		;4c64
	or a			;4c67
	jr z,SOMBRA_GUARDA		;4c68
SOMBRA_SEPARA:
	ex de,hl			;4c6a   ; la tabla se recorre con el paso de la caida
	call SUMA_A_HL		;4c6b
	ld l,(hl)			;4c6e
	ld a,d			;4c6f   ; La separacion se SUMA a la mitad izquierda y se RESTA a la derecha: las medias sombras se montan y la sombra se estrecha
	add a,l			;4c70
	ld d,a			;4c71
	ld a,b			;4c72
	sub l			;4c73
	ld b,a			;4c74
	ld e,0aeh		;4c75   ; La Y de la sombra se clava en 0xAE, el suelo: no acompana al pinguino
	ld c,0aeh		;4c77
	ex de,hl			;4c79
SOMBRA_GUARDA:
	ld (0e0a0h),hl		;4c7a   ; las dos mitades de la sombra van a 0xE0A0 y 0xE0A4
	ld (0e0a4h),bc		;4c7d
SOMBRA_A_VRAM:
	ld hl,0e0a0h		;4c81
	ld de,03b50h		;4c84   ; Sprites 20 y 21
	ld bc,00008h		;4c87   ; ocho bytes: los dos atributos de la sombra
	jp COPIA_A_VRAM		;4c8a

; ----------------------------------------------------------------------
; DATOS arco_del_salto: Diez alturas, indexadas de 1 a 10 desde 0x4C8C: lo que
;   se montan las dos medias sombras en cada paso del salto (la izquierda
;   avanza eso y la derecha retrocede lo mismo)
;   0x4c8d..0x4c97  (10 bytes)

; ----------------------------------------------------------------------
; ----------------------------------------------------------------------
; TRES TABLAS QUE SE APUNTAN UN BYTE ANTES DE EMPEZAR
; ----------------------------------------------------------------------
; El indice de las tres empieza en 1, nunca en 0, asi que en vez
; de restarle uno se apunta a la direccion anterior y se deja
; que el byte 0 caiga donde caiga: 0x4C8C es el ultimo byte de un
; `jp`, 0x4C96 es el ultimo dato de la tabla de encima y 0x4E4F
; es un RET. Ninguna de las tres lee su byte cero.
; ----------------------------------------------------------------------
DATA_arco_del_salto:
	defb 001h,002h,002h,003h,003h,003h,003h,003h,002h,002h	; 4c8d  ..........

; ----------------------------------------------------------------------
; DATOS arco_de_la_caida: Veintiuna alturas, indexadas de 1 a 21 desde 0x4C96
;   con 0xE143, que es el contador de la caida. Cierra clavada en 0x4CAC
;   0x4c97..0x4cac  (21 bytes)
DATA_arco_de_la_caida:
	defb 001h,001h,002h,002h,003h,002h,002h,001h,000h,001h,002h,002h,002h,001h,000h,001h	; 4c97  ................
	defb 002h,002h,002h,001h,000h	; 4ca7

; ======================================================================
; CODIGO 0x4cac..0x4d2b  (127 bytes)
; ======================================================================


MIRA_CHOQUES:		; Con el pinguino en el suelo: recorre las fichas y mira si alguna esta en el paso 13 a su altura
	ld a,(0e0f9h)		;4cac   ; saltando no se choca con nada: se pasa por encima
	or a			;4caf
	ret nz			;4cb0
	ld b,004h		;4cb1   ; cuatro fichas de obstaculo, cinco a partir de la fase 5
	ld a,(0e0e0h)		;4cb3   ; A partir de la fase 5 hay una ficha mas
	cp 005h		;4cb6
	jr c,CHOQUES_EMPIEZA		;4cb8
	inc b			;4cba
CHOQUES_EMPIEZA:
	ld hl,0e112h		;4cbb
CHOQUES_FICHA:
	ld a,(hl)			;4cbe
	cp 00dh		;4cbf   ; El paso 13 es el que esta a la altura del pinguino
	ld a,005h		;4cc1
	jr nz,CHOQUES_SIGUIENTE		;4cc3
	inc hl			;4cc5
	ld c,(hl)			;4cc6
	inc hl			;4cc7
	inc hl			;4cc8
	inc hl			;4cc9
	ld e,(hl)			;4cca
	inc hl			;4ccb
	ld d,(hl)			;4ccc
	ex de,hl			;4ccd
	dec a			;4cce   ; el tipo se compara con 5: los de mas arriba son objetos que se cogen
	cp c			;4ccf
	ld a,(0e079h)		;4cd0   ; La X del pinguino
	jr nc,CHOQUES_AGUJERO		;4cd3
	sub (hl)			;4cd5
	inc hl			;4cd6
	cp (hl)			;4cd7
	jp c,COGE_OBJETO		;4cd8   ; Tipos 5 y 6: se cogen y dan puntos
	jr CHOQUES_NADA		;4cdb
CHOQUES_AGUJERO:
	ld c,(hl)			;4cdd   ; el hueco tiene dos zonas: el agua por dentro y el borde por fuera
	dec c			;4cde
	jr z,CHOQUES_BORDE		;4cdf
	ld c,a			;4ce1
	sub (hl)			;4ce2
	inc hl			;4ce3
	cp (hl)			;4ce4
	jp c,CAE_AL_AGUA		;4ce5   ; El hueco de dentro: se cae al agua
	ld a,c			;4ce8   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
CHOQUES_BORDE:
	inc hl			;4ce9
	sub (hl)			;4cea
	inc hl			;4ceb
	cp (hl)			;4cec
	jp c,TROPIEZA		;4ced   ; Y el borde: tropieza
CHOQUES_NADA:
	ex de,hl			;4cf0
	xor a			;4cf1
CHOQUES_SIGUIENTE:
	inc a			;4cf2   ; seis bytes de una ficha a la siguiente
	call SUMA_A_HL		;4cf3
	djnz CHOQUES_FICHA		;4cf6
	ret			;4cf8
MIRA_CHOQUES_SALTANDO:		; Lo mismo, pero en el aire: solo mira una lista propia, la de 0x4D2B
	ld a,(0e0f9h)		;4cf9   ; esta es la gemela de arriba para cuando SI se esta saltando
	or a			;4cfc
	ret z			;4cfd
	ld b,005h		;4cfe   ; aqui siempre son cinco fichas
	ld hl,0e112h		;4d00
SALTANDO_FICHA:
	ld a,(hl)			;4d03
	inc hl			;4d04
	cp 00dh		;4d05   ; Solo las fichas que van por el paso 0x0D
	ld a,005h		;4d07   ; El 5 mas el `inc hl` de arriba: seis bytes por ficha
	jr nz,SALTANDO_SIGUIENTE		;4d09
	ex de,hl			;4d0b
	ld a,(de)			;4d0c
	cp 005h		;4d0d   ; el `cp 5` y el `add a,a` juntos: el tipo por dos, que la tabla son parejas
	add a,a			;4d0f
	ld hl,04d2bh		;4d10
	call SUMA_A_HL		;4d13   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(0e079h)		;4d16   ; La X del pinguino contra el par (posicion, ancho): dentro del ancho, se ha saltado por encima
	sub (hl)			;4d19
	inc hl			;4d1a
	cp (hl)			;4d1b
	jr c,SALTANDO_ACIERTA		;4d1c
	ex de,hl			;4d1e
SALTANDO_SIGUIENTE:
	call SUMA_A_HL		;4d1f   ; y a la ficha siguiente
	djnz SALTANDO_FICHA		;4d22
	ret			;4d24
SALTANDO_ACIERTA:
	ld a,001h		;4d25   ; 0xE132: se ha saltado por encima, y eso se premia en 0x4BCD
	ld (0e132h),a		;4d27
	ret			;4d2a

; ----------------------------------------------------------------------
; DATOS choque_en_el_aire: Cinco pares (posicion, ancho) para los choques con
;   el pinguino saltando: 0x58/0x30, 0x18/0x30, 0x98/0x30, 0x2C/0x58 y
;   0x64/0x58
;   0x4d2b..0x4d35  (10 bytes)
DATA_choque_en_el_aire:
	defb 058h,030h	; 4d2b
	defb 018h,030h	; 4d2d
	defb 098h,030h	; 4d2f
	defb 02ch,058h	; 4d31
	defb 064h,058h	; 4d33

; ======================================================================
; CODIGO 0x4d35..0x4e50  (283 bytes)
; ======================================================================


MIRA_EL_PEZ:		; Si el pinguino pisa el pez, suena, se lo lleva y suma 300 puntos
	ld a,(0e142h)		;4d35   ; ni en el agua ni cayendose se puede coger el pez
	ld hl,0e140h		;4d38
	add a,(hl)			;4d3b
	ret nz			;4d3c
	ld de,(0e188h)		;4d3d   ; 0xE188 es donde esta el pez
	ld a,e			;4d41
	cp 0e0h		;4d42   ; 0xE0 en la Y: el pez no esta en la pantalla
	ret z			;4d44
	ld hl,(0e078h)		;4d45
	sub l			;4d48
	ld e,a			;4d49
	sub 00ah		;4d4a   ; Tiene que estar a menos de diez pixeles en vertical
	ret nc			;4d4c
	ld a,013h		;4d4d   ; la caja del pez no es un rectangulo: el ancho depende de la diferencia de altura, asi que es un rombo
	add a,e			;4d4f
	ld l,a			;4d50
	ld a,e			;4d51
	add a,a			;4d52
	add a,017h		;4d53
	ld e,a			;4d55
	ld a,d			;4d56
	sub h			;4d57
	sub l			;4d58
	add a,e			;4d59
	ret nc			;4d5a
	ld a,007h		;4d5b
	call 0c850h		;4d5d   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Sonido 7
	ld hl,0e08ch		;4d60   ; cogido el pez, se le quita de la pantalla y se avanza su ciclo
	ld de,0e183h		;4d63
	call QUITA_EL_PEZ		;4d66
	call PEZ_PASO		;4d69
	ld de,00300h		;4d6c   ; Trescientos puntos
	jp SUMA_AL_MARCADOR		;4d6f
MIRA_EL_BORDE:		; Choque con lo que haya en 0xE090 cuando esta abajo del todo
	ld hl,(0e090h)		;4d72   ; la foca solo pilla cuando esta asomada del todo
	ld a,l			;4d75
	cp 08fh		;4d76   ; Solo con la Y de 0xE090 en 0x8F: la foca asomada del todo
	ret nz			;4d78
	ld a,(0e079h)		;4d79
	ld l,a			;4d7c
	ld a,h			;4d7d
	sub l			;4d7e
	push af			;4d7f
	sub 018h		;4d80   ; La pareja `sub`/`add` deja el acarreo con la diferencia de X entre -11 y +23: el ancho del choque
	add a,023h		;4d82
	jp c,CHOCA		;4d84
	pop af			;4d87
	ret			;4d88
TROPIEZA:		; El pinguino tropieza y rueda hacia el lado por el que iba
	ld a,(0e135h)		;4d89   ; Durante la escena de la base no se tropieza
	or a			;4d8c
	ret nz			;4d8d
	ld a,003h		;4d8e   ; el sonido 3 es el tropiezo
	call 0c850h		;4d90   ; DISCO: al gancho (suena) en vez de `call PIDE_SONIDO` | Sonido 3
	ld hl,00101h		;4d93   ; el bit 0 de 0xE0FA -el ultimo sentido- decide hacia donde se cae
	ld a,(0e0fah)		;4d96
	cpl			;4d99
	rra			;4d9a
	jr PONE_CAIDA		;4d9b
CHOCA:		; Choque de frente: se cae hacia atras
	ld hl,00101h		;4d9d   ; y esta es la caida al agua, con su sonido 8
	ld (0e136h),hl		;4da0
	ld a,008h		;4da3
	call 0c850h		;4da5   ; DISCO: al gancho (suena) en vez de `call PIDE_SONIDO` | Sonido 8
	ld hl,00102h		;4da8
	ld a,(0e0f9h)		;4dab   ; cayendo desde un salto la cuenta empieza un paso mas alla
	or a			;4dae
	jr z,CAIDA_RECUPERA		;4daf
	inc l			;4db1
CAIDA_RECUPERA:
	pop af			;4db2
PONE_CAIDA:		; Deja la caida montada en 0xE142 y le pone la pose
	ld (0e142h),hl		;4db3
	ld a,020h		;4db6   ; Pose 0x20 o 0x24 segun el lado
	jr nc,CAIDA_POSE		;4db8
	ld a,024h		;4dba
CAIDA_POSE:
	ld (0e144h),a		;4dbc
	call PONE_POSE		;4dbf
	call PINGUINO_A_VRAM		;4dc2   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld hl,01313h		;4dc5   ; Y el periodo SUBE a 0x13, o sea que al caerse se queda a la minima velocidad
	ld (0e100h),hl		;4dc8
	ret			;4dcb
SIGUE_CAIDA:		; Un paso de caida cada cuatro fotogramas: rueda de lado y baja
	ld a,(0e003h)		;4dcc   ; la caida avanza uno de cada cuatro fotogramas, como el salto
	and 003h		;4dcf
	ret nz			;4dd1
	ld hl,0e142h		;4dd2
	ld a,(hl)			;4dd5
	cp 003h		;4dd6   ; Tres pasos y se acaba
	jp z,CAIDA_TERCER_PASO		;4dd8
	inc hl			;4ddb   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(hl)			;4ddc   ; y su propio contador de paso
	inc (hl)			;4ddd
	ld hl,RET_COMPARTIDO		;4dde   ; El desplazamiento de este paso, apuntado un byte antes
	call SUMA_A_HL		;4de1
	ld c,(hl)			;4de4   ; C se queda el desplazamiento de este paso
	ld de,(0e078h)		;4de5
CAIDA_LADO:
	ld hl,0e0d0h		;4de9
	ld a,(0e144h)		;4dec
	bit 2,a		;4def   ; Bit 2 de 0xE144: hacia que lado rueda
	call z,TRES_A_LA_IZQUIERDA		;4df1   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call nz,TRES_A_LA_DERECHA		;4df4
	ld hl,0e142h		;4df7   ; Mientras 0xE142 pase de 1, otra tanda: el tropiezo entra con 1, el choque con 2 y el choque saltando con 3 tandas de tres columnas
	ld a,(hl)			;4dfa
	dec a			;4dfb
	jr z,CAIDA_COLOCA		;4dfc
	dec (hl)			;4dfe
	jr CAIDA_LADO		;4dff
CAIDA_COLOCA:
	ex de,hl			;4e01
	ld a,l			;4e02   ; el desplazamiento se le suma a la Y y se recolocan los cuatro sprites
	add a,c			;4e03
	ld l,a			;4e04
	call PINGUINO_SPRITES		;4e05
	ld a,(0e078h)		;4e08
	cp 090h		;4e0b   ; Y=0x90: ya ha llegado abajo
	jr nz,CAIDA_CUENTA		;4e0d
CAIDA_ABAJO:
	ld a,004h		;4e0f
	call 0c850h		;4e11   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Sonido 4
	call PISTA_GRUPO_B		;4e14   ; al tocar el suelo se cambia de grupo de pista y se pasa a la siguiente
	call PISTA_SIGUIENTE		;4e17
	xor a			;4e1a
	ld b,a			;4e1b
	ld hl,0e136h		;4e1c   ; Si 0xE136 (el choque de frente) estaba puesto, se apaga y el repintado corre con 0xE135 levantado
	cp (hl)			;4e1f
	jr z,CAIDA_REPINTA		;4e20
	ld (hl),a			;4e22
	inc a			;4e23
	ld (0e135h),a		;4e24
CAIDA_REPINTA:
	call MUEVE_OBSTACULOS		;4e27   ; los obstaculos se mueven con el repintado especial levantado
	xor a			;4e2a
	ld (0e135h),a		;4e2b
CAIDA_CUENTA:
	ld hl,0e143h		;4e2e
	ld a,(hl)			;4e31
	sub 015h		;4e32   ; Veintiun pasos y se acabo la caida
	ret nz			;4e34
	ld (hl),a			;4e35
	dec hl			;4e36   ; los tres contadores de la caida a cero
	ld (hl),a			;4e37
	ld (0e137h),a		;4e38
	ret			;4e3b
TRES_A_LA_DERECHA:		; Tres columnas de golpe
	call MUEVE_DERECHA		;4e3c   ; tres a la derecha de una vez: la caida arrastra tres columnas por tanda
	call MUEVE_DERECHA		;4e3f   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	jp MUEVE_DERECHA		;4e42
TRES_A_LA_IZQUIERDA:
	call MUEVE_IZQUIERDA		;4e45   ; y su espejo, tres a la izquierda
	call MUEVE_IZQUIERDA		;4e48
	call MUEVE_IZQUIERDA		;4e4b
	xor a			;4e4e
RET_COMPARTIDO:		; Un RET que ademas hace de base de la tabla de al lado
	ret			;4e4f

; ----------------------------------------------------------------------
; DATOS rodada_de_la_caida: Veinte desplazamientos con signo, indexados de 1 a
;   20 desde 0x4E4F con 0xE143. Son tres tramos casi iguales: cada vuelta el
;   pinguino rueda un poco menos
;   0x4e50..0x4e64  (20 bytes)
DATA_rodada_de_la_caida:
	defb 0fdh,0feh,0feh,0ffh,001h,002h,002h,003h,0feh,0feh,0ffh,001h,002h,002h,0feh,0feh	; 4e50  ................
	defb 0ffh,001h,002h,002h	; 4e60

; ======================================================================
; CODIGO 0x4e64..0x50a8  (580 bytes)
; ======================================================================


CAIDA_TERCER_PASO:		; El tercer paso de la caida, que ya es levantarse
	ld hl,0e0f9h		;4e64   ; levantarse son once pasos, contados con el mismo byte que el salto
	ld a,(hl)			;4e67   ; 0xE0F9 vuelve a contar como en el salto: once pasos de levantarse
	inc (hl)			;4e68
	cp 00bh		;4e69
	jr nz,CAIDA_LEVANTA		;4e6b
	ld (hl),000h		;4e6d   ; y a los once vuelve a cero
CAIDA_LEVANTA:
	push af			;4e6f
	ld a,(0e144h)		;4e70   ; la pose de levantarse sale de 0xE144, el lado por el que se cayo
	ld c,a			;4e73
	call PONE_POSE		;4e74
	pop af			;4e77   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld hl,04be3h		;4e78   ; La misma curva que el salto
	call SUMA_A_HL		;4e7b
	ld a,(hl)			;4e7e
	ld de,(0e078h)		;4e7f
	add a,e			;4e83
	ld e,a			;4e84
	bit 2,c		;4e85   ; El bit 2 de la pose (en C) dice el lado: se sigue rodando tres columnas por paso mientras se levanta
	ld hl,0e0d0h		;4e87
	call z,TRES_A_LA_IZQUIERDA		;4e8a
	call nz,TRES_A_LA_DERECHA		;4e8d   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ex de,hl			;4e90
	call PINGUINO_SPRITES		;4e91
	ld a,(0e0f9h)		;4e94
	or a			;4e97
	ret nz			;4e98
	ld a,001h		;4e99   ; el remate levanta 0xE135 para que el repintado sepa que es especial
	ld (0e135h),a		;4e9b
	call CAIDA_ABAJO		;4e9e   ; El remate reutiliza CAIDA_ABAJO para repintar la fila y los obstaculos donde ha quedado
	xor a			;4ea1
	ld (0e135h),a		;4ea2
	dec hl			;4ea5   ; y deja la cuenta de la caida como se la encontro
	inc a			;4ea6
	ld (hl),a			;4ea7
	ld a,004h		;4ea8
	call 0c850h		;4eaa   ; DISCO: al gancho (suena) en vez de `call PIDE_SONIDO` | Sonido 4
	ret			;4ead

; ----------------------------------------------------------------------
; ----------------------------------------------------------------------
; CAERSE AL AGUA
; ----------------------------------------------------------------------
; Al caer al agujero se encienden OCHO sprites en vez de cuatro
; -0xE068 a 0xE087, que se vuelcan de una vez a la VRAM 0x3B18-,
; y el pinguino se queda ahi hasta que se pulsa el gatillo. El
; tiempo sigue corriendo, que es el castigo.
; ----------------------------------------------------------------------
CAE_AL_AGUA:		; Se cae por el agujero: ocho sprites y a esperar
	ld hl,00001h		;4eae   ; caer al agua enciende 0xE140 y apaga la caida
	ld (0e140h),hl		;4eb1   ; 0xE140: esta en el agua
	xor a			;4eb4
	ld (0e142h),a		;4eb5
	ld a,0ffh		;4eb8   ; 0xE0F8 a 0xFF: el ciclo de zancadas se reinicia al salir
	ld (0e0f8h),a		;4eba
	ld a,005h		;4ebd
	call 0c850h		;4ebf   ; DISCO: al gancho (suena) en vez de `call PIDE_SONIDO` | Sonido 5
	ld hl,0e068h		;4ec2
	ld bc,004b6h		;4ec5   ; los cuatro sprites del chapoteo, de cuatro en cuatro bytes
AGUA_SPRITES:
	ld (hl),c			;4ec8   ; el 0xB6 es el primer patron del chapoteo
	ld a,004h		;4ec9
	call SUMA_A_HL		;4ecb
	djnz AGUA_SPRITES		;4ece   ; cuatro sprites

; ----------------------------------------------------------------------
; ----------------------------------------------------------------------
; LAS PATAS AMARILLAS, QUE SON LA SOMBRA PINTADA DE OTRO COLOR
; ----------------------------------------------------------------------
; Mientras el pinguino chapotea en el agujero se le ven dos patas
; amarillas moviendose. No hay un sprite nuevo para eso: es el
; MISMO atributo que hace de sombra, al que estas dos
; instrucciones le cambian el color de azul oscuro a amarillo.
; Luego 0x4F29 le va poniendo los patrones 0x70, 0x74 y 0x78,
; que son las patas en tres posturas, y al salir del agua
; 0x4F75 le devuelve el patron 0xA0 y el color 4.
; Es la misma idea que las banderas o la foca: el color de un
; sprite no esta en su dibujo, esta en su entrada de atributo,
; asi que se puede cambiar sin tocar un solo byte de grafico.
; ----------------------------------------------------------------------
DIBUJA_EN_EL_AGUA:		; Coloca al pinguino asomando por el agujero, en Y=0x9F, y le PONE LAS PATAS AMARILLAS
	ld hl,(0e078h)		;4ed0
	ld l,09fh		;4ed3   ; la Y se clava en 0x9F: la altura del agua
	call COLOCA_SPRITES		;4ed5
	ld a,010h		;4ed8   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call PONE_POSE		;4eda
	ld a,0e0h		;4edd   ; la Y 0xE0 deja el sprite fuera de la pantalla
	ld (0e0a0h),a		;4edf   ; Saca de la pantalla el sprite de la sombra...
	ld hl,0e00ah		;4ee2   ; ...y con este par de bytes le cambia el COLOR a 0x0A, que es amarillo, y aparca el de al lado
	ld (0e0a3h),hl		;4ee5
VUELCA_OCHO_SPRITES:		; Los ocho atributos de 0xE068 a la VRAM, sprites 6 a 13
	ld hl,0e068h		;4ee8
	ld de,03b18h		;4eeb   ; 0x3B18 son los sprites 6 a 13
	ld bc,00020h		;4eee   ; 0x20 bytes: los ocho atributos
	call COPIA_A_VRAM		;4ef1
	jp SOMBRA_A_VRAM		;4ef4   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
SIGUE_EN_EL_AGUA:		; Manotea hasta que se pulsa el gatillo
	ld hl,0e141h		;4ef7   ; 0xE141 cuenta lo que se lleva en el agua
	inc (hl)			;4efa
	res 7,(hl)		;4efb   ; el bit 7 se apaga cada vuelta: la cuenta no pasa de 0x7F
	ld a,(hl)			;4efd
	cp 020h		;4efe   ; Los primeros 32 fotogramas no vale pulsar
	jr c,DIBUJA_EN_EL_AGUA		;4f00
	call LEE_GATILLOS_NUEVOS		;4f02
	jr nz,SALE_DEL_AGUA		;4f05
	ld a,(0e003h)		;4f07
	ld c,a			;4f0a
	and 007h		;4f0b   ; Las patas cambian cada ocho fotogramas
	ret nz			;4f0d
	ld a,008h		;4f0e
	ld b,099h		;4f10
	ld de,01470h		;4f12   ; Los tres patrones de pataleo: 0x70, 0x74 y 0x78
	bit 3,c		;4f15   ; los bits 3 y 4 del contador reparten los tres dibujos
	jr z,AGUA_ANIMA		;4f17
	ld a,004h		;4f19
	ld b,096h		;4f1b
	ld de,01874h		;4f1d
	bit 4,c		;4f20
	jr z,AGUA_ANIMA		;4f22
	ld a,00bh		;4f24
	ld de,01c78h		;4f26
AGUA_ANIMA:		; Mueve las patas: el patron va cambiando entre 0x70, 0x74 y 0x78, y la posicion los sigue
	ld hl,(0e078h)		;4f29   ; A trae el ajuste de X, B la Y del chapoteo y DE la pareja pose (D) y patron de las patas (E)
	ld l,b			;4f2c
	add a,h			;4f2d
	ld c,a			;4f2e
	ld a,b			;4f2f
	ld b,e			;4f30
	ld (0e0a1h),bc		;4f31
	add a,010h		;4f35   ; La Y del sprite de las patas queda 16 por debajo del cuerpo, que sube y baja con el manoteo
	ld (0e0a0h),a		;4f37
	push de			;4f3a
	call COLOCA_SPRITES		;4f3b   ; los cuatro sprites del pinguino se recolocan con la Y del manoteo
	pop af			;4f3e   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call PONE_POSE		;4f3f
	jp VUELCA_OCHO_SPRITES		;4f42
SALE_DEL_AGUA:		; Con el gatillo se sale, y el periodo vuelve a 0x13: se sale del agua a la minima velocidad
	xor a			;4f45   ; salir del agua apaga las dos banderas y reinicia las zancadas
	ld (0e140h),a		;4f46
	ld (0e0f8h),a		;4f49
	ld hl,00313h		;4f4c   ; 0xE100 vuelve al periodo 0x13: del agua se sale a la minima velocidad
	ld (0e100h),hl		;4f4f
	ld a,(0e079h)		;4f52
	push af			;4f55
	ld hl,06653h		;4f56   ; El atributo de 0x6653, cuatro veces sobre los sprites 6 a 9: los que encendio el agua se recogen
	ld de,0e068h		;4f59   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld c,004h		;4f5c   ; cuatro sprites con el mismo atributo
	call REPITE_4_BYTES		;4f5e
	ld b,004h		;4f61   ; cuatro juegos mas
SALIDA_SPRITES:
	ld c,(hl)			;4f63   ; La lista sigue con cuatro juegos mas: un byte de cuantas veces y los cuatro del atributo
	inc hl			;4f64
	push bc			;4f65
	call REPITE_4_BYTES		;4f66
	pop bc			;4f69
	djnz SALIDA_SPRITES		;4f6a   ; tantos juegos como diga B
	pop hl			;4f6c
	ld l,090h		;4f6d   ; y el pinguino vuelve a la Y de andar, 0x90
	call COLOCA_SPRITES		;4f6f
	ld hl,004a0h		;4f72   ; El patron 0xA0 y el color 4: la sombra vuelve a ser sombra
	ld (0e0a2h),hl		;4f75
L_4F78:
	call PINGUINO_A_VRAM		;4f78
	call VUELCA_ATRIBUTOS		;4f7b   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ret			;4f7e
COGE_OBJETO:		; LAS BANDERAS DE LA PISTA. Los tipos 5 y 6 son las dos banderas que hay plantadas en el hielo -una inclinada a cada lado- y NO se esquivan: se recogen. Al tocarlas suena, se borra la ficha, se repinta el hueco y suman 500 puntos. Lo dice tambien el reparto de 0x4CCE: los tipos 0 a 4 se van al choque y solo el 5 y el 6 caen aqui. OJO, no confundirlas con la bandera que sube por el mastil de la base, que es otra cosa y va por sprites (0x5510)
	ex de,hl			;4f7f   ; el dibujo se lee hacia ATRAS: los bytes que van delante del puntero
	dec hl			;4f80
	dec hl			;4f81
	ld d,(hl)			;4f82
	dec hl			;4f83
	ld e,(hl)			;4f84
	dec hl			;4f85
	dec hl			;4f86
	ld (hl),000h		;4f87
	ex de,hl			;4f89
	inc hl			;4f8a
	ld de,0e1a0h		;4f8b   ; Los trece bytes del dibujo se copian a RAM para poder rematarlos con un cero
	ld bc,0000dh		;4f8e
	ldir		;4f91
	xor a			;4f93
	ld (de),a			;4f94
	ld a,006h		;4f95
	call 0c850h		;4f97   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Sonido 6
	ld hl,0e1a0h		;4f9a
	call DIBUJA_BLOQUE		;4f9d   ; y de ahi lo pinta el interprete de bloques normal
	ld de,00500h		;4fa0   ; Quinientos puntos
	call SUMA_AL_MARCADOR		;4fa3
	ret			;4fa6
MONTA_LA_PISTA:		; Monta la pista de la fase: colores, cielo, hielo, decorados y la lista de lo que va saliendo
	ld a,(0e0e1h)		;4fa7   ; La fase elige la pareja de colores
	ld hl,050f8h		;4faa
	call SUMA_A_HL		;4fad
	ld a,007h		;4fb0
	bit 0,(hl)		;4fb2   ; el bit 0 elige entre la casilla 7 y la 9 para el cielo
	jr z,PISTA_COLORES		;4fb4
	ld a,009h		;4fb6
PISTA_COLORES:
	ld (0e10ch),a		;4fb8
	ld a,(hl)			;4fbb
	ld hl,05d47h		;4fbc   ; Dos juegos de colores comprimidos, uno para cada tipo de fase
	ld de,061a9h		;4fbf   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	or a			;4fc2
	jr z,PISTA_DESCOMPRIME		;4fc3
	ld hl,05d52h		;4fc5
	ld de,061c6h		;4fc8
PISTA_DESCOMPRIME:
	push de			;4fcb   ; Las dos tiradas del descompresor -a 0x44EB y a 0x4000- van con el juego de flujos del tipo de fase
	ld de,04588h		;4fcc   ; y se descomprimen en dos sitios: la tabla de colores y los patrones
	call DESCOMPRIME_DE		;4fcf
	pop hl			;4fd2
	ld de,l4f78h		;4fd3
	call DESCOMPRIME_DE		;4fd6
	ld de,03860h		;4fd9   ; El cielo, con la casilla 7 o la 9
	ld bc,000e0h		;4fdc   ; 0xE0 casillas: siete filas de cielo
	ld a,(0e10ch)		;4fdf
	call RELLENA_VRAM		;4fe2
	ld de,03940h		;4fe5   ; Y el hielo, con la 0x0F
	ld bc,001c0h		;4fe8
	ld a,00fh		;4feb
	call RELLENA_VRAM		;4fed
	ld hl,071b4h		;4ff0   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call PINTA_DECORADO		;4ff3
	ld hl,071f1h		;4ff6
	call PINTA_DECORADO		;4ff9
	ld hl,050a8h		;4ffc   ; Ocho bytes por fase: la lista de decorados que van saliendo
	ld a,(0e0e1h)		;4fff
	add a,a			;5002
	add a,a			;5003
	add a,a			;5004
	call SUMA_A_HL		;5005
	ld (0e10ah),hl		;5008
	xor a			;500b
	ld (0e102h),a		;500c
	ld (0e108h),a		;500f
	ld hl,071ach		;5012   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Los punteros de los dos grupos de trozos arrancan en 0x71AC y 0x71E9
	ld (0e103h),hl		;5015
	ld hl,071e9h		;5018
	ld (0e105h),hl		;501b
	call PISTA_GRUPO_B		;501e
	call PISTA_GRUPO_A		;5021
	ret			;5024
SIGUIENTE_DECORADO:		; Coge el siguiente decorado de la lista de la fase; 0xFF quiere decir que ya no hay mas
	ld hl,0e108h		;5025
	ld a,(hl)			;5028
	inc (hl)			;5029
	ld hl,(0e10ah)		;502a
	call SUMA_A_HL		;502d
	ld a,(hl)			;5030   ; El 0xFF de la lista: ya no hay mas decorados en esta fase
	cp 0ffh		;5031
	ret z			;5033
	ld (0e109h),a		;5034
	ld bc,0e103h		;5037   ; El bit 0 del decorado elige la pareja de punteros: 0xE103 (grupo A) o 0xE105 (grupo B)
	bit 0,a		;503a
	jr z,DECORADO_GRUPO		;503c
	inc bc			;503e
	inc bc			;503f
DECORADO_GRUPO:
	add a,a			;5040
	ld hl,071a4h		;5041   ; Los cuatro grupos de decorado
	call SUMA_A_HL		;5044   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(hl)			;5047
	ld e,a			;5048
	ld (bc),a			;5049   ; El puntero elegido se apunta en la pareja y queda tambien en DE, que se dibuja ya
	inc hl			;504a
	inc bc			;504b
	ld a,(hl)			;504c
	ld d,a			;504d
	ld (bc),a			;504e
	ex de,hl			;504f
	ld a,008h		;5050   ; Los ocho primeros bytes del grupo son sus cuatro punteros de trozos; el dibujo empieza en el byte 8
	call SUMA_A_HL		;5052
PINTA_DECORADO:		; Pinta un decorado: franjas, cadena y las dieciseis casillas que se guardan en 0xE1xx
	call PINTA_FRANJAS		;5055   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call ESCRIBE_CADENA		;5058
	ld e,(hl)			;505b
DECORADO_CASILLAS:
	ld a,(0e10ch)		;505c   ; Los ceros se cambian por la casilla del cielo de esta fase
	ld c,a			;505f
	ld b,010h		;5060
	ld d,0e1h		;5062
DECORADO_BUCLE:
	inc hl			;5064
	ld a,(hl)			;5065
	or a			;5066
	jr nz,DECORADO_CASILLA		;5067
	ld a,c			;5069
DECORADO_CASILLA:
	ld (de),a			;506a
	inc de			;506b
	djnz DECORADO_BUCLE		;506c
PINTA_FILA_DE_PISTA:		; Escribe la fila compuesta en 0xE14E, que va siempre a la fila 9
	ld de,03920h		;506e   ; La cabecera 0x3920 (la fila 9) y el 0xFF de cierre arropan la fila compuesta, y ESCRIBE_CADENA la lleva a pantalla
	ld (0e14eh),de		;5071
	ld a,0ffh		;5075
	ld (0e170h),a		;5077
	ld hl,0e14eh		;507a
	call ESCRIBE_CADENA		;507d
	xor a			;5080   ; DISCO: al gancho en vez de `xor a`
	ret			;5081
AVANZA_DECORADO:		; Cada 400 metros toca decorado nuevo
	call DESPLAZA_LA_PISTA		;5082
	ld hl,0e107h		;5085   ; 0xE107 lo enciende el marcador de la distancia (0x4673)
	ld a,(hl)			;5088
	dec a			;5089
	ret nz			;508a
	ld a,(0e102h)		;508b   ; Y solo con el contador de trozos en 1, para no pisar un trozo a medias
	dec a			;508e
	ret nz			;508f
	ld (hl),a			;5090   ; el aviso se consume al atenderlo
	call SIGUIENTE_DECORADO		;5091
	or a			;5094
	ret nz			;5095
	ld hl,(0e103h)		;5096
	ld a,(0e109h)		;5099
	bit 0,a		;509c   ; el bit 0 de 0xE109 elige entre los dos decorados apuntados
	jr z,DECORADO_DIBUJA		;509e
	ld hl,(0e105h)		;50a0
DECORADO_DIBUJA:
	xor a			;50a3
	call PISTA_DIBUJA		;50a4
	ret			;50a7

; ----------------------------------------------------------------------
; DATOS decorados_por_fase: Ocho bytes por fase, diez fases: la lista de
;   decorados que van saliendo. Un 0xFF acaba la lista y los 0x77 son relleno
;   0x50a8..0x50f8  (80 bytes)
DATA_decorados_por_fase:
	defb 002h,003h,000h,001h,077h,077h,077h,077h	; 50a8  ....wwww
	defb 003h,002h,001h,000h,077h,077h,077h,077h	; 50b0  ....wwww
	defb 003h,0ffh,001h,077h,077h,077h,077h,077h	; 50b8  ...wwwww
	defb 0ffh,002h,000h,077h,077h,077h,077h,077h	; 50c0  ...wwwww
	defb 003h,0ffh,001h,077h,077h,077h,077h,077h	; 50c8  ...wwwww
	defb 0ffh,077h,077h,077h,077h,077h,077h,077h	; 50d0  .wwwwwww
	defb 002h,003h,000h,002h,001h,000h,0ffh,077h	; 50d8  .......w
	defb 002h,0ffh,000h,077h,077h,077h,077h,077h	; 50e0  ...wwwww
	defb 002h,000h,003h,001h,077h,077h,077h,077h	; 50e8  ....wwww
	defb 0ffh,003h,001h,077h,077h,077h,077h,077h	; 50f0  ...wwwww

; ----------------------------------------------------------------------
; DATOS color_por_fase: Un byte por fase: con 0 el cielo es la casilla 7 y con
;   1 la 9. Cierra clavada en 0x5102, donde vuelve a haber codigo
;   0x50f8..0x5102  (10 bytes)
DATA_color_por_fase:
	defb 000h,000h,001h,000h,001h,001h,000h,000h,001h,000h	; 50f8  ..........

; ======================================================================
; CODIGO 0x5102..0x522e  (300 bytes)
; ======================================================================


AVANZA_LA_PISTA:		; Al ritmo de la velocidad, va sacando los trozos de decorado y moviendo los obstaculos
	ld hl,0e100h		;5102   ; 0xE100 es el periodo y 0xE101 su cuenta atras: los trabajos del dibujo se reparten dentro del periodo (3 el decorado, 1 el grupo B, 0 la recarga y el grupo A)
	ld c,(hl)			;5105
	inc hl			;5106
	dec (hl)			;5107
	jr z,PISTA_RECARGA		;5108
	ld a,(hl)			;510a
	cp 003h		;510b
	jp z,AVANZA_DECORADO		;510d
	dec a			;5110
	jr nz,PISTA_MIRA		;5111
PISTA_GRUPO_B:
	ld hl,(0e105h)		;5113
	ld a,(0e102h)		;5116
	jr PISTA_DIBUJA		;5119
PISTA_RECARGA:
	ld (hl),c			;511b
PISTA_SIGUIENTE:
	ld hl,0e102h		;511c
	ld a,(hl)			;511f
	inc (hl)			;5120
	res 2,(hl)		;5121
PISTA_GRUPO_A:
	ld hl,(0e103h)		;5123
PISTA_DIBUJA:		; Dibuja el trozo A de la tabla que apunta HL
	add a,a			;5126   ; A por dos: la tabla del grupo es de punteros y el trozo se dibuja con el interprete de bloques
	call SUMA_A_HL		;5127
	ld e,(hl)			;512a   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	inc hl			;512b
	ld d,(hl)			;512c
	ex de,hl			;512d
	call DIBUJA_BLOQUE		;512e
	ret			;5131
PISTA_MIRA:
	ld b,000h		;5132
	dec a			;5134
	jr z,MUEVE_OBSTACULOS		;5135
	inc b			;5137
	srl c		;5138   ; A media cuenta (periodo/2 contra la cuenta) se entra con B = 1
	ld a,(hl)			;513a
	cp c			;513b
	ret nz			;513c
MUEVE_OBSTACULOS:		; Da un paso a cada ficha de obstaculo y dibuja el trozo que le toca
	ld hl,0e112h		;513d
	ld c,b			;5140
	ld b,004h		;5141
	ld a,(0e0e0h)		;5143   ; Cuatro fichas, y cinco a partir de la fase 5
	cp 005h		;5146
	jr c,OBSTACULO_FICHA		;5148
	inc b			;514a
OBSTACULO_FICHA:
	ld a,c			;514b
	or a			;514c
	jr z,OBSTACULO_PASO		;514d
	ld a,(hl)			;514f
	cp 00bh		;5150   ; A media cuenta solo avanzan las fichas del paso 0x0B en adelante: lo cercano corre el doble, que es la perspectiva
	ld a,006h		;5152
	jr c,OBSTACULO_SIGUIENTE		;5154
OBSTACULO_PASO:
	ld a,(hl)			;5156
	or a			;5157
	ld a,006h		;5158
	jr z,OBSTACULO_SIGUIENTE		;515a
	inc (hl)			;515c
	ld a,(hl)			;515d
	cp 010h		;515e   ; Quince pasos y la ficha vuelve a quedar libre
	jr c,OBSTACULO_DIBUJA		;5160
	ld (hl),000h		;5162
OBSTACULO_DIBUJA:
	inc hl			;5164
	inc hl			;5165
	ld e,(hl)			;5166   ; El trozo de dibujo que toca, que avanza en cada paso
	inc hl			;5167
	ld d,(hl)			;5168
	ex de,hl			;5169
	push de			;516a
	push bc			;516b
	call DIBUJA_BLOQUE		;516c   ; el bloque se pinta antes de avanzar el puntero
	pop bc			;516f
	pop de			;5170
	inc hl			;5171   ; El puntero de dibujo se guarda avanzado: cada paso dibuja el trozo siguiente de la secuencia
	ex de,hl			;5172
	ld (hl),d			;5173
	dec hl			;5174
	ld (hl),e			;5175
	ld a,004h		;5176   ; cuatro bytes por ficha de obstaculo
OBSTACULO_SIGUIENTE:
	call SUMA_A_HL		;5178
	djnz OBSTACULO_FICHA		;517b   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call SUELTA_EL_PEZ		;517d   ; Detras del barrido van el pez, la foca y los dos choques: una vez por paso de pista
	call ANIMA_LA_FOCA		;5180
	call MIRA_CHOQUES		;5183
	call MIRA_CHOQUES_SALTANDO		;5186
	ret			;5189
CREA_OBSTACULO:		; Cada cierto numero de pasos mete un obstaculo nuevo en la primera ficha libre
	call MIRA_SORPRESA		;518a
	ld hl,(0e0e5h)		;518d   ; Con menos de 0x186 metros por delante ya no salen mas
	ld a,h			;5190
	and a			;5191
	jr nz,CREA_CUENTA		;5192
	ld a,l			;5194
	cp 086h		;5195
	ret c			;5197
CREA_CUENTA:
	ld hl,0e10eh		;5198   ; 0xE10E es el periodo y 0xE10F la cuenta
	ld a,(hl)			;519b
	inc hl			;519c
	dec (hl)			;519d
	ret nz			;519e
	ld (hl),a			;519f   ; Al dispararse, la cuenta se recarga con el periodo de 0xE10E y se busca ficha libre
	ld hl,0e112h		;51a0
	ld b,003h		;51a3   ; Tres fichas donde elegir (cuatro desde la fase 5); la de 0xE12A no entra: es la reservada de la pareja
	ld a,(0e0e0h)		;51a5
	cp 005h		;51a8
	jr c,CREA_BUSCA_FICHA		;51aa
	inc b			;51ac
CREA_BUSCA_FICHA:
	ld a,(hl)			;51ad
	or a			;51ae
	jr z,CREA_EN_ESTA		;51af
	ld a,006h		;51b1   ; El 6 salta a la ficha siguiente
	call SUMA_A_HL		;51b3
	djnz CREA_BUSCA_FICHA		;51b6
	ret			;51b8
CREA_EN_ESTA:
	inc (hl)			;51b9
	inc hl			;51ba
	ex de,hl			;51bb
	ld hl,0e111h		;51bc   ; 0xE111 cuenta 0-7 (el `res 3` lo pliega): la posicion en la lista de ocho del decorado
	inc (hl)			;51bf
	res 3,(hl)		;51c0
	ld a,(hl)			;51c2
	ld hl,(0e18bh)		;51c3   ; Que obstaculo toca sale de la lista que dejo ELIGE_DECORADO
	call SUMA_A_HL		;51c6
	ld c,(hl)			;51c9   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	push de			;51ca
	call HAY_SORPRESA		;51cb
	pop de			;51ce
	ld a,c			;51cf
	inc a			;51d0
	jr z,CREA_NADA		;51d1
	dec a			;51d3
	bit 4,a		;51d4   ; Bit 4: el obstaculo viene emparejado con otro
	jr z,CREA_CORRE		;51d6
	ld hl,0e190h		;51d8
	ld (hl),001h		;51db
	inc hl			;51dd
	and 003h		;51de
	ld c,a			;51e0
	ld (hl),a			;51e1
	jr CREA_RELLENA		;51e2
CREA_CORRE:
	ld a,c			;51e4
	or a			;51e5
	jr z,CREA_RELLENA		;51e6
	ld a,(0e0fch)		;51e8   ; Con el pinguino en la mitad derecha, el obstaculo se corre uno
	or a			;51eb
	jr z,CREA_RELLENA		;51ec
	inc c			;51ee
CREA_RELLENA:
	ex de,hl			;51ef
	call RELLENA_FICHA		;51f0
	ld a,(0e190h)		;51f3   ; Si 0xE190 quedo levantado, la pareja: el complemento del lado en 0xE191 y la ficha reservada de 0xE12A
	rra			;51f6
	ret nc			;51f7
	ld a,(0e191h)		;51f8
	cpl			;51fb
	and 003h		;51fc   ; los dos bits bajos son el lado
	ld c,a			;51fe
	ld hl,0e12ah		;51ff
	ld a,(hl)			;5202   ; Solo si la reservada esta libre; si no, la pareja se pierde
	or a			;5203
	jr nz,CREA_PAREJA_FIN		;5204
	inc (hl)			;5206   ; la ficha reservada queda ocupada
	inc hl			;5207
	call RELLENA_FICHA		;5208
CREA_PAREJA_FIN:
	ld hl,0e190h		;520b
	ld (hl),000h		;520e
	ret			;5210
CREA_NADA:
	ex de,hl			;5211
	dec hl			;5212
	ld (hl),a			;5213
	ret			;5214
RELLENA_FICHA:		; Copia a la ficha el tipo, el puntero de dibujo y el de choque, sacados de la tabla de al lado
	ld (hl),c			;5215
	inc hl			;5216
	ld de,0522eh		;5217
	ld a,c			;521a   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	add a,a			;521b   ; Tipo por seis -el doble, el cuadruple y la suma-: lo que ocupa cada entrada de la tabla
	ld c,a			;521c
	add a,a			;521d
	add a,c			;521e
	call SUMA_A_DE		;521f
	ld a,(de)			;5222
	ld (hl),a			;5223   ; Los dos primeros bytes de la entrada, el puntero al primer trozo de dibujo
	inc de			;5224
	inc hl			;5225
	ld a,(de)			;5226
	ld (hl),a			;5227
	inc de			;5228
	inc hl			;5229
	ld (hl),e			;522a   ; Y como puntero de choque se guarda DE mismo: los cuatro bytes de pares estan ahi, en la propia tabla
	inc hl			;522b
	ld (hl),d			;522c
	ret			;522d

; ----------------------------------------------------------------------
; DATOS tabla_de_obstaculos: Los SIETE obstaculos: los tipos 0, 1 y 2 son los
;   agujeros -de los que salen la foca y el pez-, el 3 y el 4 los dos
;   monticulos con los que se choca, y el 5 y el 6 LAS DOS BANDERAS que se
;   recogen por 500 puntos. Seis bytes cada uno: los dos primeros son el
;   puntero al primer trozo de dibujo, y los cuatro siguientes los pares
;   (posicion, ancho) con los que se mira el choque. Los siete dibujos caen
;   dentro de los 92 trozos de 0x6BE9 del cartucho-0x7241 del cartucho, que es
;   lo que confirma para que son. Cierra clavada en 0x5258 (con 11 bytes
;   distintos del cartucho)
;   0x522e..0x5258  (42 bytes)
DATA_tabla_de_obstaculos:
	defb 07ch,06eh,001h,053h,03ah,000h,035h,06fh,001h,013h,03bh,000h,0f4h,06fh,001h,092h	; 522e  |n.S:.5o.....o..	DISCO: datos distintos del cartucho (datos tabla_de_obstaculos) (desde 0x5230, 34 bytes)
	defb 03bh,000h,04ch,06bh,02bh,05bh,010h,090h,0e8h,06ch,064h,053h,048h,088h,02bh,071h	; 523e  ..Lk+[...ldSH.+q
	defb 080h,02ch,000h,000h,0b3h,070h,02eh,02ch,000h,000h	; 524e  .,...p.,..

; ======================================================================
; CODIGO 0x5258..0x5344  (236 bytes)
; ======================================================================


MIRA_LA_CURVA:		; Cada 200 del marcador (la distancia va en BCD: dispara con las centenas impares y el resto en 82) mira en la tabla de nibbles que curva toca y monta el cambio
	ld hl,(0e0e5h)		;5258
	ld a,h			;525b   ; La distancia va en BCD: dispara con las centenas impares y el resto en 82, cada 200 del marcador
	and 001h		;525c
	ret z			;525e
	ld a,l			;525f
	cp 082h		;5260
	ret nz			;5262
	ld hl,0e0e2h		;5263   ; 0xE0E2 es el indice de curva, que solo avanza aqui
	ld a,(hl)			;5266
	inc (hl)			;5267
	srl a		;5268   ; Dos curvas por byte: el acarreo dice si toca la mitad alta o la baja
	push af			;526a
	ld hl,05344h		;526b
	call SUMA_A_HL		;526e   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	pop af			;5271
	ld a,(hl)			;5272
	jr c,CURVA_MONTA		;5273
	rra			;5275
	rra			;5276
	rra			;5277
	rra			;5278
CURVA_MONTA:
	ld c,a			;5279
	and 003h		;527a   ; El nibble: los bits 0-1 son el rumbo de 0xE194 (11: recto, nada que hacer) y el bit 3 enciende el "va torcida" (bit 1)
	cp 003h		;527c
	ret z			;527e
	bit 3,c		;527f
	jr z,CURVA_GUARDA		;5281
	set 1,a		;5283
CURVA_GUARDA:
	ld hl,0e194h		;5285
	ld (hl),a			;5288
	inc hl			;5289
	bit 2,c		;528a   ; El bit 2 del nibble alarga la curva: 0xE195 a 2
	jr z,CURVA_RITMO		;528c
	ld (hl),002h		;528e
CURVA_RITMO:
	inc hl			;5290
	ld (hl),001h		;5291
	inc hl			;5293
	ld (hl),000h		;5294
	inc hl			;5296
	ld a,(0e100h)		;5297   ; El periodo de 0xE100, dividido por cuatro, marca cada cuantos fotogramas se desplaza la pista
	srl a		;529a
	srl a		;529c
	ld (hl),a			;529e
	call RETOCA_DECORADO_B		;529f   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
PINTA_HORIZONTE:		; Dibuja el horizonte que corresponde a la curva
	ld hl,05365h		;52a2
PINTA_HORIZONTE_HL:
	ld a,(0e194h)		;52a5   ; 0xE194 por dos indexa los punteros: cada rumbo tiene su dibujo de horizonte
	add a,a			;52a8
	call SUMA_A_HL		;52a9
	ld e,(hl)			;52ac
	inc hl			;52ad
	ld d,(hl)			;52ae
	ex de,hl			;52af
	call ESCRIBE_CADENA		;52b0
	ret			;52b3
DESPLAZA_LA_PISTA:		; Gira la fila de 32 casillas a un lado o al otro: eso es la curva
	ld a,(0e196h)		;52b4
	or a			;52b7
	ret z			;52b8
	ld bc,0001fh		;52b9
	ld a,(0e194h)		;52bc
	rra			;52bf   ; Bit 0 de 0xE194: a que lado gira
	jr c,DESPLAZA_DERECHA		;52c0
	ld a,(0e150h)		;52c2   ; Hacia la izquierda, con LDIR
	ld hl,0e151h		;52c5
	ld de,0e150h		;52c8
	ldir		;52cb
	ld (0e16fh),a		;52cd
	jr DESPLAZA_PINTA		;52d0
DESPLAZA_DERECHA:
	ld a,(0e16fh)		;52d2   ; Hacia la derecha, con LDDR
	ld hl,0e16eh		;52d5
	ld de,0e16fh		;52d8
	lddr		;52db
	ld (0e150h),a		;52dd
DESPLAZA_PINTA:
	call PINTA_FILA_DE_PISTA		;52e0
	ld hl,0e197h		;52e3
	inc (hl)			;52e6   ; 0xE197 cuenta los desplazamientos: cada dieciseis se consume una tanda de 0xE195
	ld a,(hl)			;52e7
	and 00fh		;52e8   ; los cuatro bits bajos: una tanda cada dieciseis pasos
	jr nz,CURVA_ENDEREZA		;52ea
	dec hl			;52ec
	dec hl			;52ed
	cp (hl)			;52ee
	jr z,CURVA_ENDEREZA		;52ef
	dec (hl)			;52f1   ; y una tanda menos
	jr nz,CURVA_ENDEREZA		;52f2
	dec hl			;52f4   ; Agotadas las tandas, el rumbo (bit 0 de 0xE194) se INVIERTE y se repinta el horizonte: la curva se deshace girando al otro lado
	ld a,(hl)			;52f5
	xor 001h		;52f6
	ld (hl),a			;52f8
	call PINTA_HORIZONTE		;52f9
CURVA_ENDEREZA:
	ld hl,(0e0e5h)		;52fc
	ld a,h			;52ff
	and 001h		;5300
	ret nz			;5302
	ld a,l			;5303
	cp 045h		;5304   ; Con menos de 0x145 metros la pista se endereza para llegar a la base
	ret nc			;5306
	ld hl,0e197h		;5307
	ld a,(hl)			;530a
	and 00fh		;530b   ; Solo con la cuenta de 0xE197 redonda, para no cortar una tanda a medias
	ret nz			;530d
	dec hl			;530e   ; 0xE196 a cero -la pista deja de girar- y el horizonte pasa a los dibujos de la llegada (0x536D)
	ld (hl),a			;530f
	ld hl,0536dh		;5310   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	call PINTA_HORIZONTE_HL		;5313
	call RETOCA_DECORADO		;5316
ARRASTRA_PINGUINO:		; En las curvas el pinguino se va de lado solo, al ritmo de la velocidad
	ld hl,0e196h		;5319
	ld a,(hl)			;531c   ; Sin curva en marcha (0xE196 a cero) no hay arrastre
	or a			;531d
	ret z			;531e
	inc hl			;531f
	inc hl			;5320
	dec (hl)			;5321
	ret nz			;5322
	ld a,(0e100h)		;5323   ; El mismo ritmo que el desplazamiento de la pista: periodo/4, contado en 0xE198
	srl a		;5326
	srl a		;5328
	ld (hl),a			;532a
	ld hl,0e0d1h		;532b   ; HL apunta a 0xE0D1, un byte de paso: el arrastre usa MUEVE_* sin tocar los bits de sentido de 0xE0FA
	ld de,(0e078h)		;532e
	ld a,(0e194h)		;5332
	rra			;5335
	jr c,ARRASTRA_DERECHA		;5336
	call MUEVE_IZQUIERDA		;5338
	jp PINGUINO_COLOCA		;533b   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
ARRASTRA_DERECHA:
	call MUEVE_DERECHA		;533e
	jp PINGUINO_COLOCA		;5341

; ----------------------------------------------------------------------
; DATOS curvas_por_fase: Sesenta y seis curvas en treinta y tres bytes, a
;   nibble por curva: 0x5268 elige la mitad alta o la baja. Cierra con el 0xFF
;   de 0x5364, justo delante de los punteros
;   0x5344..0x5365  (33 bytes)
DATA_curvas_por_fase:
	defb 0f8h,0ffh,0ffh,0ffh,099h,0f8h,08fh,0f9h,0f9h,0ffh,0ffh,088h,01fh,0f9h,0f9h,00fh	; 5344  ................
	defb 01fh,0ffh,08fh,099h,0ffh,081h,00fh,0ffh,0f8h,08fh,0ffh,08fh,099h,0ffh,0f0h,099h	; 5354  ................
	defb 0ffh	; 5364

; ----------------------------------------------------------------------
; DATOS punteros_del_horizonte: Ocho punteros a los siete dibujos de horizonte
;   (dos apuntan al mismo). Cierra clavada en 0x5375, que es el primero de
;   ellos (con sus punteros recolocados)
;   0x5365..0x5375  (16 bytes)
DATA_punteros_del_horizonte:
	defb 075h,053h,086h,053h,0a8h,053h,0c7h,053h,097h,053h,097h,053h,005h,054h,0e6h,053h	; 5365  uS.S.S.S.S.S.T.S

; ----------------------------------------------------------------------
; DATOS dibujos_del_horizonte: Los siete horizontes, en el formato de las
;   cadenas: recto, curva a un lado, curva al otro, y los cuatro de la llegada
;   a la base. Todos escriben en las filas 10 y 11. Acaba clavado en 0x5424
;   0x5375..0x5424  (175 bytes)
DATA_dibujos_del_horizonte:
	defb 049h,039h,014h,014h,013h,013h,015h,030h,030h,031h,010h,010h,010h,032h,033h,023h	; 5375  I9.....001...23#
	defb 0ffh,049h,039h,023h,074h,032h,010h,010h,010h,031h,030h,030h,015h,013h,013h,014h	; 5385  .I9#t2...100....
	defb 014h,0ffh,049h,039h,015h,014h,013h,012h,052h,010h,00fh,00fh,010h,011h,012h,013h	; 5395  ..I9....R.......
	defb 014h,015h,0ffh,049h,039h,014h,014h,013h,013h,015h,030h,030h,031h,010h,010h,010h	; 53a5  ...I9.....001...
	defb 041h,047h,053h,053h,054h,054h,054h,054h,054h,054h,054h,054h,0feh,072h,039h,00fh	; 53b5  AGSSTTTTTTTT.r9.
	defb 03eh,0ffh,040h,039h,054h,054h,054h,054h,054h,054h,054h,054h,053h,053h,088h,082h	; 53c5  >.@9TTTTTTTTSS..
	defb 010h,010h,010h,031h,030h,030h,015h,013h,013h,014h,014h,0feh,06ch,039h,07fh,00fh	; 53d5  ...100......l9..
	defb 0ffh,040h,039h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h	; 53e5  .@9.............
	defb 07dh,07ah,00fh,00fh,010h,011h,012h,013h,014h,015h,0feh,06ch,039h,079h,078h,0ffh	; 53f5  }z.........l9yx.
	defb 049h,039h,015h,014h,013h,012h,052h,010h,00fh,00fh,039h,03ch,004h,004h,004h,004h	; 5405  I9....R...9<....
	defb 004h,004h,004h,004h,004h,004h,004h,004h,004h,0feh,072h,039h,037h,038h,0ffh	; 5415  ..........r978.

; ======================================================================
; CODIGO 0x5424..0x54af  (139 bytes)
; ======================================================================


RETOCA_DECORADO:		; Con la pista torcida, cambia las casillas del decorado para que encajen
	ld hl,0724ah		;5424
	jr RETOCA_LADO		;5427   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
RETOCA_DECORADO_B:		; La otra entrada, con el otro juego de casillas
	ld hl,071d8h		;5429
RETOCA_LADO:
	ld a,(0e194h)		;542c
	bit 1,a		;542f   ; El bit 1 de 0xE194 dice que la pista va torcida; el bit 0 (al acarreo por el `rra`) elige el juego de casillas, 0x10 mas abajo en un lado
	ret z			;5431
	rra			;5432
	ld a,(hl)			;5433
	jr nc,RETOCA_ESCRIBE		;5434
	sub 010h		;5436
RETOCA_ESCRIBE:
	ld e,a			;5438
	jp DECORADO_CASILLAS		;5439
ANDA_HASTA_LA_BASE:		; Dieciseis pasos subiendo por la pantalla, interpolando la X entre donde estaba y donde esta la bandera
	ld a,(0e003h)		;543c   ; Un paso cada cuatro fotogramas
	and 003h		;543f
	ret nz			;5441
	inc c			;5442   ; Con C=0xFF se calcula la X de destino; con C=0 se sigue con la que habia
	jr nz,BASE_ANDA		;5443
	ld a,(0e139h)		;5445
	ld c,a			;5448
	xor a			;5449
	ld b,a			;544a
	ld hl,00070h		;544b
	sbc hl,bc		;544e
	ld a,(0e138h)		;5450
	ld b,a			;5453
	ld e,l			;5454
	ld d,h			;5455
BASE_MULTIPLICA:
	add hl,de			;5456   ; Multiplicar sumando: no hay instruccion de multiplicar
	djnz BASE_MULTIPLICA		;5457
	ld a,h			;5459   ; Las ocho rotaciones en dos tandas montan HL/16: el nibble bajo de H y el alto de L
	rlca			;545a
	rlca			;545b
	rlca			;545c
	rlca			;545d
	and 0f0h		;545e
	ld e,a			;5460
	ld a,l			;5461
	rrca			;5462
	rrca			;5463
	rrca			;5464
	rrca			;5465
	and 00fh		;5466
	or e			;5468
	add a,c			;5469   ; Sumado a la X de partida: la interpolacion lineal, paso/16 del camino hasta la bandera
	ld h,a			;546a
BASE_ANDA:
	ld a,(0e078h)		;546b
	dec a			;546e   ; Una linea mas arriba en cada paso
	ld l,a			;546f
	call COLOCA_SPRITES		;5470
	call ANDAR_PASO		;5473   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld hl,0e138h		;5476
	inc (hl)			;5479
	ld a,010h		;547a   ; Dieciseis pasos
	cp (hl)			;547c
	ret			;547d
DIBUJA_LA_BASE:		; Empieza a dibujar la base
	xor a			;547e
	ld (0e13ah),a		;547f
DIBUJA_LA_BASE_PASO:		; Alterna los dos bloques de la escena de la base
	ld hl,0e13ah		;5482
	ld a,(hl)			;5485
	inc (hl)			;5486
	ld hl,054afh		;5487   ; El bit 0 de la cuenta 0xE13A elige bloque: pares el A (0x54AF), impares el B (0x54C3)
	rra			;548a   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	jr nc,BASE_DIBUJA		;548b
	ld hl,054c3h		;548d
BASE_DIBUJA:
	call DIBUJA_BLOQUE		;5490
	ret			;5493
L_5494:
	ld hl,06ae4h		;5494
	call DESCOMPRIME		;5497
	ld hl,066a9h		;549a
	ld de,0e06ch		;549d   ; Los dieciseis bytes de 0x66A9, los atributos, encima de los sprites 7 a 10
	ld bc,00010h		;54a0
	ldir		;54a3
	call VUELCA_ATRIBUTOS		;54a5
	ld hl,054cdh		;54a8   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call DIBUJA_BLOQUE		;54ab
	ret			;54ae

; ----------------------------------------------------------------------
; DATOS bloque_base_a: Uno de los dos bloques que se van alternando para
;   dibujar la base
;   0x54af..0x54c3  (20 bytes)
DATA_bloque_base_a:
	defb 0e1h,0efh,0b6h,0b7h,0eeh,0b8h,0b9h,0bah,0bbh,0eeh,0beh,0bfh,0c0h,0bch,0eeh,0c3h	; 54af  ................
	defb 0c4h,0c5h,0c6h,000h	; 54bf

; ----------------------------------------------------------------------
; DATOS bloque_base_b: El otro
;   0x54c3..0x54cd  (10 bytes)
DATA_bloque_base_b:
	defb 002h,0eeh,0c2h,0eeh,0bdh,0c1h,0eeh,0c7h,0c8h,000h	; 54c3  ..........

; ----------------------------------------------------------------------
; DATOS bloque_base_polo: El tercero, el del remate de 0x5531 del cartucho
;   0x54cd..0x54e2  (21 bytes)
DATA_bloque_base_polo:
	defb 0e1h,0eeh,0d2h,0d5h,0d8h,0eeh,0d3h,0d6h,0d9h,0dbh,0eeh,0d4h,0d7h,0dah,0dch,0eeh	; 54cd  ................
	defb 0ddh,0deh,0dfh,00fh,000h	; 54dd

; ======================================================================
; CODIGO 0x54e2..0x553c  (90 bytes)
; ======================================================================


MONTA_LA_BASE:		; Escribe el nombre de la base y descomprime su bandera en los patrones de sprite
	ld hl,065b3h		;54e2   ; Los dibujos de la base, a la VRAM 0x1100
	ld de,05100h		;54e5   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	call DESCOMPRIME_DE		;54e8
	ld hl,0553ch		;54eb   ; El nombre que toca, de la tabla de las diez fases
	ld a,(0e0e1h)		;54ee
	ld c,a			;54f1   ; El nombre que toca sale de la tabla de las diez fases
	add a,a			;54f2
	call SUMA_A_HL		;54f3
	ld e,(hl)			;54f6
	inc hl			;54f7
	ld d,(hl)			;54f8
	ex de,hl			;54f9
	call ESCRIBE_CADENA		;54fa
	ld hl,055bfh		;54fd   ; La bandera, indexada aparte con 0xE0E0
	ld a,(0e0e0h)		;5500   ; La bandera se indexa aparte, con 0xE0E0, que es el numero del panel
	and 00fh		;5503
	add a,a			;5505
	call SUMA_A_HL		;5506
	ld e,(hl)			;5509
	inc hl			;550a
	ld d,(hl)			;550b
	ex de,hl			;550c
	ld de,05f40h		;550d   ; VRAM 0x1F40: los patrones de sprite
	call DESCOMPRIME_DE		;5510
	ld a,(hl)			;5513   ; Y detras de la bandera van los dos colores
	ld (0e063h),a		;5514
	inc hl			;5517
	ld a,(hl)			;5518
	ld (0e067h),a		;5519
	jr BANDERA_A_VRAM		;551c
SUBE_LA_BANDERA:		; Sube la bandera dos pixeles por llamada hasta el tope del mastil. OJO CON DONDE SE PARA: el `cp 036h / ret z` se vuelve SIN GUARDAR el valor nuevo, asi que la bandera nunca llega a Y=0x36; se queda en 0x38. Medido en la llegada a Francia de la partida grabada: 0x50, 0x48, 0x3E y 0x38, y ahi se queda clavada
	ld a,(0e060h)		;551e
	sub 002h		;5521
	cp 036h		;5523
	ret z			;5525
	ld (0e060h),a		;5526   ; La misma Y en los tres atributos: los tres sprites de la bandera van montados en el mismo sitio
	ld (0e064h),a		;5529
	ld (0e068h),a		;552c
BANDERA_A_VRAM:		; Los TRES sprites de la bandera, a la VRAM. Son doce bytes, o sea tres atributos: el patron 0xE8 con el primer color, el 0xEC con el segundo, y el 0xE4 con blanco fijo. Ese tercero no viene en el flujo comprimido -sale de la carga general de sprites- y es un rectangulo blanco macizo de 16x12 que hace de fondo. Y como en un MSX el sprite de numero mas bajo va DELANTE, el orden de dibujo es blanco, segundo color y primer color encima
	ld hl,0e060h		;552f
	ld de,03b10h		;5532
	ld bc,0000ch		;5535
	call COPIA_A_VRAM		;5538
	ret			;553b   ; DISCO: al gancho en vez de `ret`

; ----------------------------------------------------------------------
; DATOS punteros_de_las_bases: Diez punteros, uno por fase, a los nombres de
;   las bases. Cierra clavada en 0x5550, que es la primera cadena; con ocho,
;   nueve, once o doce entradas no cierra (con sus punteros recolocados)
;   0x553c..0x5550  (20 bytes)
DATA_punteros_de_las_bases:
	defb 068h,055h,083h,055h,0ach,055h,083h,055h,083h,055h,08bh,055h,099h,055h,050h,055h	; 553c  hU.U.U.U.U.U.UPU
	defb 05ah,055h,05ah,055h	; 554c

; ----------------------------------------------------------------------
; DATOS nombres_de_las_bases: OCHO cadenas para diez fases: JAPAN, AUSTRALIA,
;   FRANCE, NEW ZEALAND, ARGENTINA, UNITED KINGDOM, THE SOUTH POLE y USA. El
;   reparto que sale de la tabla de arriba es FRANCE, USA, THE SOUTH POLE,
;   USA, USA, ARGENTINA, UNITED KINGDOM, JAPAN, AUSTRALIA y AUSTRALIA. NEW
;   ZEALAND (0x5573..0x5582) NO LA VISITA NADIE: no esta en la tabla, ninguna
;   instruccion la apunta, y ninguna de sus dieciseis direcciones aparece como
;   palabra en los 16 KB. En la PRIMERA version japonesa del cartucho si se
;   visita, y es la fase 4; ver la pagina de las versiones. Los dos primeros
;   bytes de cada cadena son el destino en la tabla de nombres de la VRAM, o
;   sea el centrado: 0x3AC8 para las dos de catorce letras y 0x3ACE para USA
;   0x5550..0x55bf  (111 bytes)
DATA_nombres_de_las_bases:
	defb 0cdh,03ah,020h,02ah,021h,030h,021h,02eh,020h,0ffh,0cbh,03ah,020h,021h,035h,033h	; 5550  .: *!0!. ..: !53
	defb 034h,032h,021h,02ch,029h,021h,020h,0ffh,0cch,03ah,020h,0c9h,032h,021h,02eh,023h	; 5560  42!,)! ..: .2!.#
	defb 025h,020h,0ffh,0cah,03ah,020h,02eh,025h,0cah,00fh,0cbh,025h,021h,02ch,021h,02eh	; 5570  % ..: .%...%!,!.
	defb 024h,020h,0ffh,0ceh,03ah,020h,035h,033h,021h,020h,0ffh,0cbh,03ah,020h,021h,032h	; 5580  $ ..: 53! ..: !2
	defb 027h,025h,02eh,034h,029h,02eh,021h,020h,0ffh,0c8h,03ah,020h,035h,02eh,029h,034h	; 5590  '%.4).! ..: 5.)4
	defb 025h,024h,00fh,02bh,029h,02eh,027h,024h,02fh,02dh,020h,0ffh,0c8h,03ah,020h,034h	; 55a0  %$.+).'$/- ..: 4
	defb 028h,025h,00fh,033h,02fh,035h,034h,028h,00fh,030h,02fh,02ch,025h,020h,0ffh	; 55b0  (%.3/54(.0/,% .

; ----------------------------------------------------------------------
; DATOS punteros_de_banderas: Diez punteros a los graficos de bandera. Cierra
;   clavada en 0x55D3 (con sus punteros recolocados)
;   0x55bf..0x55d3  (20 bytes)
DATA_punteros_de_banderas:
	defb 0ech,055h,01bh,056h,054h,056h,0d8h,056h,054h,056h,054h,056h,078h,056h,09bh,056h	; 55bf  .U.VTV.VTVTVxV.V
	defb 0d3h,055h,0ech,055h	; 55cf

; ----------------------------------------------------------------------
; DATOS banderas_comprimidas: Siete banderas distintas para diez ranuras. Los
;   diez flujos miden entre 11 y 59 bytes y TODOS descomprimen a 64 bytes
;   exactos, que son dos sprites de 16x16; detras de cada uno van sus dos
;   colores
;   0x55d3..0x571a  (327 bytes)
DATA_banderas_comprimidas:
	defb 002h,000h,082h,003h,007h,003h,00fh,082h,007h,003h,009h,000h,082h,080h,0c0h,003h	; 55d3  ................
	defb 0e0h,082h,0c0h,080h,027h,000h,000h,006h,00fh,087h,0cch,06dh,00ch,0ffh,00ch,06dh	; 55e3  ....'......m...m
	defb 0cch,009h,000h,087h,0c0h,080h,000h,0c0h,000h,080h,0c0h,009h,000h,007h,000h,002h	; 55f3  ................
	defb 0ffh,002h,0fbh,001h,0ffh,004h,000h,089h,03fh,03bh,03fh,03dh,02fh,03bh,03fh,0ffh	; 5603  ........?.?=/.?.
	defb 0f7h,003h,0ffh,004h,000h,000h,006h,00dh,010h,000h,00ch,03fh,004h,000h,00ch,0f8h	; 5613  ...........?....
	defb 014h,000h,000h,006h,004h,087h,0cch,06dh,00ch,0ffh,00ch,06dh,0cch,009h,000h,087h	; 5623  .......m...m....
	defb 0c0h,080h,000h,0c0h,000h,080h,0c0h,009h,000h,007h,000h,005h,0ffh,004h,000h,08ch	; 5633  ................
	defb 03fh,03fh,037h,03fh,03bh,02fh,03fh,0ffh,0ffh,0f7h,0ffh,0ffh,004h,000h,000h,006h	; 5643  ??7?./?.........
	defb 00dh,007h,000h,085h,0ffh,000h,0ffh,000h,0ffh,005h,000h,08bh,0ffh,000h,0ffh,000h	; 5653  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,004h,000h,086h,055h,0aah,055h,0aah,055h,0aah	; 5663  ..........U.U.U.
	defb 01ah,000h,000h,006h,004h,004h,000h,084h,001h,003h,003h,001h,00ch,000h,084h,080h	; 5673  ................
	defb 0c0h,0c0h,080h,008h,000h,004h,0ffh,004h,000h,004h,0ffh,004h,000h,004h,0ffh,004h	; 5683  ................
	defb 000h,004h,0ffh,004h,000h,000h,00ah,007h,08ch,061h,031h,019h,00dh,001h,0ffh,0ffh	; 5693  .........a1.....
	defb 001h,00dh,019h,031h,061h,004h,000h,08ch,086h,08ch,098h,0b0h,080h,0ffh,0ffh,080h	; 56a3  ...1a...........
	defb 0b0h,098h,08ch,086h,004h,000h,084h,00ch,084h,0c0h,0e0h,004h,000h,084h,0e0h,0c0h	; 56b3  ................
	defb 084h,00ch,004h,000h,084h,030h,021h,003h,007h,004h,000h,084h,007h,003h,021h,030h	; 56c3  .....0!.......!0
	defb 004h,000h,000h,008h,005h,08bh,003h,004h,00ah,00ch,02ch,03eh,018h,008h,008h,00ch	; 56d3  ..........,>....
	defb 007h,005h,000h,08bh,0c0h,020h,050h,010h,030h,078h,01ch,014h,010h,030h,0e0h,005h	; 56e3  ..... P.0x...0..
	defb 000h,085h,000h,000h,002h,001h,003h,003h,000h,083h,000h,000h,018h,005h,000h,085h	; 56f3  ................
	defb 000h,000h,040h,080h,0c0h,003h,000h,083h,000h,000h,018h,005h,000h,000h,001h,00ah	; 5703  ..@.............
	defb 00ch,038h,028h,029h,020h,0feh,016h	; 5713

; ----------------------------------------------------------------------
; DATOS rotulos: Los rotulos de pantalla, en el formato de las cadenas: el
;   panel (1P, HI, STAGE, TIME), (c)KONAMI 1984, PLAY SELECT con JOYSTICK y
;   KEYBOARD, y TIME OUT
;   0x571a..0x579c  (130 bytes)
DATA_rotulos:
	defb 038h,033h,034h,021h,027h,025h,020h,0feh,022h,038h,034h,029h,02dh,025h,020h,0feh	; 571a  834!'% ."84)-% .
	defb 02ch,038h,038h,03ah,03bh,000h,000h,000h,000h,040h,041h,0feh,036h,038h,026h,031h	; 572a  ,88:.....@A.68&1
	defb 037h,0feh,002h,038h,011h,030h,020h,0ffh,00ah,039h,01ah,02bh,02fh,02eh,021h,02dh	; 573a  7..8.0 ..9.+/.!-
	defb 029h,000h,011h,019h,018h,014h,0ffh,0abh,039h,030h,02ch,021h,039h,000h,033h,025h	; 574a  ).......90,!9.3%
	defb 02ch,025h,023h,034h,0feh,006h,03ah,011h,020h,03ch,03dh,000h,000h,030h,02ch,021h	; 575a  ,%#4..:. <=..0,!
	defb 039h,000h,03eh,03fh,000h,02ah,02fh,039h,033h,034h,029h,023h,02bh,0feh,046h,03ah	; 576a  9.>?.*/934)#+.F:
	defb 012h,020h,03ch,03dh,000h,000h,030h,02ch,021h,039h,000h,03eh,03fh,000h,02bh,025h	; 577a  . <=..0,!9.>?.+%
	defb 039h,022h,02fh,021h,032h,024h,0ffh,0ech,038h,034h,029h,02dh,025h,000h,02fh,035h	; 578a  9"/!2$..84)-%./5
	defb 034h,0ffh	; 579a

; ----------------------------------------------------------------------
; DATOS titulo_comprimido_579C: parte (0x5839-0x588A del cartucho) de
;   titulo_comprimido: La pantalla de titulo: relleno y el rotulo SOFTWARE en
;   la fila 10. Pasado por el descompresor son veinte casillas en dos sitios
;   (VRAM 0x394A y 0x396C) y el flujo se acaba en 0x6B12
;   0x579c..0x57ed  (81 bytes)
DATA_titulo_comprimido_579C:
	defb 04ah,039h,00ch,01dh,080h,06ch,039h,088h,033h,02fh,01bh,034h,01ch,021h,032h,025h	; 579c  J9...l9.3/.4.!2%
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,009h,001h,001h	; 57ac  ................
	defb 011h,005h,005h,009h,009h,001h,006h,004h,010h,001h,001h,011h,010h,001h,001h,009h	; 57bc  ................
	defb 009h,001h,005h,015h,009h,019h,001h,001h,005h,011h,001h,001h,001h,011h,001h,001h	; 57cc  ................
	defb 001h,011h,001h,000h,018h,019h,009h,001h,011h,001h,001h,001h,001h,001h,001h,001h	; 57dc  ................
	defb 001h	; 57ec

; ======================================================================
; CODIGO 0x57ed..0x583e  (81 bytes)
; ======================================================================


MONTA_LA_FUENTE:		; Monta la fuente y los colores en los tres bancos de la pantalla. OJO: que la fuente se escriba tres veces NO quiere decir que los tres bancos acaben iguales. Cada escena descomprime luego sus dibujos ENCIMA, banco por banco, y comparando los tres en una VRAM de verdad solo quedan iguales DIECINUEVE casillas: la 0x00-0x0F, que son los cuadrados de color liso, y la 0xFD-0xFF, que estan vacias. Cada tercio de la pantalla tiene su propio juego de 256 casillas, y por eso render_tiles.py saca una hoja por banco y no una para todo
	ld de,00000h		;57ed   ; Los tres bancos de colores de SCREEN 2 (0x0000, 0x0800 y 0x1000), uno por llamada, con el `jp` haciendo de tercera
	call MONTA_UN_BANCO		;57f0   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld de,00800h		;57f3
	call MONTA_UN_BANCO		;57f6
	ld de,01000h		;57f9
	jp MONTA_UN_BANCO		;57fc
MONTA_UN_BANCO:		; Un banco: los dieciseis primeros caracteres en color liso, el resto blanco sobre negro, y encima la fuente
	push de			;57ff
	xor a			;5800
	ld c,010h		;5801   ; Los caracteres 0 a 15 se pintan de un color liso cada uno: son los que se usan para rellenar el cielo y el hielo
BANCO_CARACTER:
	ld b,008h		;5803
BANCO_LINEA:
	call ESCRIBE_BYTE_VRAM		;5805
	inc de			;5808
	djnz BANCO_LINEA		;5809
	inc a			;580b
	dec c			;580c
	jr nz,BANCO_CARACTER		;580d
	ld bc,00270h		;580f   ; El resto del banco, blanco sobre negro
	ld a,0f0h		;5812
	call RELLENA_VRAM		;5814
	ld hl,05d13h		;5817   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Y ahora los dibujos
	call DESCOMPRIME_SIGUE		;581a
	ld b,016h		;581d
BANCO_REPITE:
	ld hl,05d49h		;581f   ; La misma tira veintidos veces
	push bc			;5822
	call DESCOMPRIME_SIGUE		;5823
	pop bc			;5826
	djnz BANCO_REPITE		;5827
	pop de			;5829
	ld hl,06000h		;582a   ; Los patrones del banco que toca
	add hl,de			;582d
	ex de,hl			;582e
	ld hl,0583eh		;582f
	call DESCOMPRIME_DE		;5832   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld hl,05bbeh		;5835
	call DESCOMPRIME_SIGUE		;5838
	jp DESCOMPRIME_SIGUE		;583b

; ----------------------------------------------------------------------
; DATOS fuente_comprimida: La fuente y el logotipo de KONAMI, que van a los
;   tres bancos
;   0x583e..0x5d55  (1303 bytes)
DATA_fuente_comprimida:
	defb 040h,000h,040h,000h,083h,000h,01ch,022h,003h,063h,085h,022h,01ch,000h,018h,038h	; 583e  @.@....".c."...8
	defb 004h,018h,0aeh,07eh,000h,03eh,063h,003h,00eh,03ch,070h,07fh,000h,03eh,063h,003h	; 584e  ...~.>c..<p..>c.
	defb 00eh,003h,063h,03eh,000h,00eh,01eh,036h,066h,066h,07fh,006h,000h,07fh,060h,07eh	; 585e  ..c>...6ff....`~
	defb 063h,003h,063h,03eh,000h,03eh,063h,060h,07eh,063h,063h,03eh,000h,07fh,063h,006h	; 586e  c.c>.>c`~cc>..c.
	defb 00ch,003h,018h,090h,000h,03eh,063h,063h,03eh,063h,063h,03eh,000h,03eh,063h,063h	; 587e  .....>cc>cc>.>cc
	defb 03fh,003h,063h,03eh,0a0h,03ch,042h,099h,0a1h,0a1h,099h,042h,03ch,000h,07fh,060h	; 588e  ?.c>.<B....B<..`
	defb 060h,07eh,060h,060h,060h,000h,063h,063h,06bh,06bh,07fh,077h,022h,000h,000h,000h	; 589e  `~```.cckk.w"...
	defb 0ffh,000h,000h,000h,000h,010h,000h,004h,000h,081h,07eh,004h,000h,092h,01ch,036h	; 58ae  ..........~....6
	defb 063h,063h,07fh,063h,063h,000h,07eh,063h,063h,07eh,063h,063h,07eh,000h,03eh,063h	; 58be  cc.cc.~cc~cc~.>c
	defb 003h,060h,085h,063h,03eh,000h,07ch,066h,003h,063h,09bh,066h,07ch,000h,07fh,060h	; 58ce  .`.c>.|f.c.f|..`
	defb 060h,07eh,060h,060h,07fh,000h,0eeh,0aah,08ah,0eah,02eh,0a8h,0e8h,000h,03eh,063h	; 58de  `~``..........>c
	defb 060h,067h,063h,063h,03fh,000h,003h,063h,081h,07fh,003h,063h,082h,000h,03ch,005h	; 58ee  `gcc?..c...c..<.
	defb 018h,083h,03ch,000h,01fh,004h,006h,08bh,066h,03ch,000h,063h,066h,06ch,078h,07ch	; 58fe  ..<.....f<.cflx|
	defb 06eh,067h,000h,006h,060h,093h,07fh,000h,063h,077h,07fh,07fh,06bh,063h,063h,000h	; 590e  ng..`...cw..kcc.
	defb 063h,073h,07bh,07fh,06fh,067h,063h,000h,03eh,005h,063h,083h,03eh,000h,07eh,003h	; 591e  cs{.ogc.>.c.>.~.
	defb 063h,09dh,07eh,060h,060h,000h,0eeh,088h,088h,0eeh,088h,088h,0eeh,000h,07eh,063h	; 592e  c.~``.........~c
	defb 063h,062h,07ch,066h,063h,000h,03eh,063h,060h,03eh,003h,063h,03eh,000h,07eh,006h	; 593e  cb|fc.>c`>.c>.~.
	defb 018h,081h,000h,006h,063h,082h,03eh,000h,004h,063h,085h,036h,01ch,008h,000h,0c0h	; 594e  ....c.>..c.6....
	defb 005h,0a0h,083h,0c0h,000h,0f3h,003h,0dbh,088h,0f3h,0d3h,0dbh,000h,066h,066h,07eh	; 595e  .............ff~
	defb 03ch,003h,018h,08dh,000h,0dfh,01ah,018h,0cch,006h,016h,0deh,000h,0f8h,060h,060h	; 596e  <.............``
	defb 067h,003h,060h,0a8h,000h,000h,040h,049h,05ah,073h,052h,059h,000h,000h,000h,092h	; 597e  g.`...@IZsRY....
	defb 052h,0ceh,002h,0dch,000h,000h,002h,000h,08ah,0aah,0aah,0dah,000h,000h,008h,048h	; 598e  R..............H
	defb 0eeh,04ah,04ah,06ah,000h,000h,020h,024h,02dh,039h,029h,02dh,004h,000h,001h,0f0h	; 599e  .JJj.. $-9)-....
	defb 003h,050h,001h,000h,007h,0eeh,001h,000h,007h,0e0h,00eh,000h,082h,007h,00fh,006h	; 59ae  .P..............
	defb 000h,082h,0f8h,0f0h,004h,03eh,004h,03fh,08bh,01fh,03fh,07fh,0ffh,0feh,0fch,0f8h	; 59be  .....>.?..?.....
	defb 0f0h,0e0h,0c0h,080h,003h,000h,002h,03eh,005h,000h,083h,01fh,07fh,0fbh,005h,000h	; 59ce  .......>........
	defb 083h,00fh,0cfh,0efh,005h,000h,083h,078h,0fch,0bch,005h,000h,083h,03fh,07fh,0f3h	; 59de  .......x.....?..
	defb 005h,000h,083h,087h,0c7h,0c7h,005h,000h,083h,0bch,0feh,0dfh,005h,000h,088h,078h	; 59ee  ...............x
	defb 0fch,0bch,060h,0f0h,0f0h,060h,000h,003h,0f0h,002h,03fh,006h,03eh,088h,0f8h,0fch	; 59fe  ..`..`....?.>...
	defb 0feh,07fh,03fh,01fh,00fh,007h,003h,03eh,085h,07eh,0fch,0fch,0f8h,0e0h,005h,0f1h	; 5a0e  ..?....>.~......
	defb 083h,0fbh,07fh,01fh,006h,0efh,082h,0cfh,00fh,008h,01eh,088h,0e1h,003h,03fh,0f1h	; 5a1e  ..............?.
	defb 0e1h,0f3h,07fh,01eh,007h,0e7h,081h,0f7h,008h,08fh,008h,01eh,082h,0f1h,0f2h,004h	; 5a2e  ................
	defb 0f5h,097h,0f2h,0f1h,0e0h,010h,0c8h,068h,0c8h,028h,010h,0e0h,000h,000h,008h,02eh	; 5a3e  .......h.(......
	defb 06fh,07fh,03fh,07fh,000h,003h,007h,00fh,0dfh,003h,0ffh,083h,000h,0e0h,0fch,005h	; 5a4e  o.?.............
	defb 0ffh,004h,000h,090h,0e0h,0f0h,0fch,0ffh,000h,003h,003h,000h,001h,001h,003h,007h	; 5a5e  ................
	defb 0c0h,080h,087h,0e7h,004h,0ffh,003h,000h,085h,0c0h,0f0h,0fch,0ffh,0ffh,004h,000h	; 5a6e  ................
	defb 089h,0c0h,0e0h,0e0h,0f0h,010h,018h,018h,01dh,01dh,003h,00fh,002h,01fh,002h,03fh	; 5a7e  ...............?
	defb 002h,07fh,002h,0ffh,002h,0f8h,003h,0e0h,003h,0f0h,083h,007h,003h,001h,005h,000h	; 5a8e  ................
	defb 088h,080h,0ceh,0ffh,07fh,00fh,00fh,01fh,000h,003h,0f8h,003h,0fch,08eh,0ffh,0c0h	; 5a9e  ................
	defb 000h,03eh,03fh,003h,003h,007h,006h,006h,01fh,01fh,00fh,08fh,003h,0cfh,089h,00fh	; 5aae  .>?.............
	defb 000h,080h,0c0h,0c0h,0e0h,0e0h,0f0h,0f0h,003h,07fh,085h,0ffh,07fh,07fh,05fh,04ch	; 5abe  .............._L
	defb 006h,0f0h,002h,0f8h,002h,07fh,004h,03fh,084h,07fh,07fh,0f8h,0fch,003h,0f0h,003h	; 5ace  .......?........
	defb 0e0h,003h,07fh,087h,03fh,03fh,01fh,01fh,00fh,0c0h,080h,003h,000h,083h,080h,0c0h	; 5ade  ....??..........
	defb 0c0h,004h,0ffh,084h,01fh,007h,000h,000h,003h,0ffh,097h,0feh,03eh,01ch,0c0h,000h	; 5aee  ............>...
	defb 0ffh,0ffh,0feh,0feh,0fch,0fch,0f8h,0f0h,00fh,007h,007h,003h,003h,007h,01fh,01fh	; 5afe  ................
	defb 0f0h,0f0h,004h,0e0h,082h,0c0h,080h,003h,01fh,082h,00fh,007h,003h,000h,005h,0ffh	; 5b0e  ................
	defb 083h,0feh,0f0h,000h,005h,0ffh,083h,038h,000h,000h,085h,0feh,0fch,0f8h,0e0h,080h	; 5b1e  .......8........
	defb 003h,000h,08ah,07fh,067h,001h,003h,007h,007h,00fh,00fh,080h,0c0h,003h,0e0h,084h	; 5b2e  ....g...........
	defb 0c0h,0c0h,080h,00fh,005h,01fh,08fh,00fh,00fh,080h,0fch,0f8h,0f1h,0f3h,0f3h,0ffh	; 5b3e  ................
	defb 0ffh,001h,00fh,01fh,03fh,03fh,007h,0ffh,084h,0fdh,0fch,0fch,0f8h,005h,0ffh,084h	; 5b4e  ....??..........
	defb 03fh,01fh,003h,0f8h,004h,0f0h,089h,030h,010h,000h,0ffh,0ffh,07fh,03fh,01fh,00fh	; 5b5e  ?......0.....?..
	defb 003h,003h,084h,007h,00fh,01fh,00fh,003h,007h,005h,000h,088h,001h,00fh,0ffh,000h	; 5b6e  ................
	defb 000h,001h,003h,03fh,006h,0ffh,085h,07fh,03fh,001h,000h,000h,006h,0ffh,082h,01fh	; 5b7e  ...?....?.......
	defb 000h,083h,040h,0e0h,040h,005h,000h,098h,0e0h,0a0h,080h,0e0h,020h,0a8h,0e8h,000h	; 5b8e  ..@.@....... ...
	defb 0eeh,0aah,0aah,0aah,0eah,08ah,08eh,000h,08eh,088h,088h,08eh,088h,088h,0eeh,000h	; 5b9e  ................
	defb 008h,000h,005h,000h,006h,00fh,00ah,000h,006h,0f0h,00ah,000h,006h,0ffh,005h,000h	; 5bae  ................
	defb 006h,0c0h,004h,0ffh,010h,0c0h,00ch,000h,004h,0ffh,006h,000h,008h,003h,003h,007h	; 5bbe  ................
	defb 005h,000h,002h,0ffh,004h,0e0h,084h,0c0h,000h,0ffh,0ffh,013h,0c0h,006h,0e0h,005h	; 5bce  ................
	defb 0c0h,000h,001h,003h,007h,001h,002h,003h,002h,007h,003h,00fh,083h,01fh,01eh,01eh	; 5bde  ................
	defb 003h,03fh,08dh,07ch,078h,0f8h,0e0h,0e0h,0f0h,0f0h,0f8h,0f8h,078h,07ch,03ch,03ch	; 5bee  .?.|x.......x|<<
	defb 003h,0feh,083h,01fh,00fh,00fh,006h,000h,084h,03bh,03fh,03fh,03bh,005h,039h,001h	; 5bfe  ..........??..9.
	defb 0b9h,003h,000h,086h,003h,007h,007h,01fh,09fh,0dfh,005h,0c7h,082h,0c3h,0c1h,006h	; 5c0e  ................
	defb 000h,08ah,0c7h,0cfh,0cfh,000h,00fh,01fh,09ch,0dfh,0cfh,0c7h,006h,000h,083h,0c3h	; 5c1e  ................
	defb 0e3h,0e3h,003h,0f3h,084h,073h,0f3h,0f3h,0bbh,006h,000h,08ah,018h,0b9h,0fbh,0f3h	; 5c2e  .....s..........
	defb 0c3h,083h,083h,081h,081h,080h,006h,000h,003h,0fbh,084h,0c0h,080h,080h,0c0h,003h	; 5c3e  ................
	defb 0f8h,086h,000h,001h,003h,063h,0e1h,0e0h,003h,0fbh,003h,0e3h,094h,0f3h,0fbh,07bh	; 5c4e  .....c.........{
	defb 03bh,000h,000h,080h,080h,000h,000h,08fh,09fh,0bfh,0bch,0b8h,0b8h,0bch,0bfh,09fh	; 5c5e  ................
	defb 08fh,006h,000h,003h,080h,004h,000h,003h,080h,002h,003h,002h,007h,003h,00fh,083h	; 5c6e  ................
	defb 01fh,01eh,01eh,003h,03fh,08dh,07ch,078h,0f8h,0e0h,0e0h,0f0h,0f0h,0f8h,0f8h,078h	; 5c7e  ....?.|x.......x
	defb 07ch,03ch,03ch,003h,0feh,083h,01fh,00fh,00fh,006h,000h,08bh,01eh,03fh,07fh,079h	; 5c8e  |<<..........?.y
	defb 070h,070h,078h,07fh,03fh,09eh,000h,005h,0e0h,001h,0efh,003h,0e7h,003h,0e3h,083h	; 5c9e  ppx.?...........
	defb 0e1h,0e1h,0e0h,006h,000h,08ah,01eh,01ch,0bch,0bdh,0b9h,0f9h,0f9h,0f0h,0f0h,0e0h	; 5cae  ................
	defb 006h,000h,08ah,03ch,0feh,0eeh,0c7h,0ffh,0ffh,0c0h,0e7h,0ffh,03eh,006h,000h,084h	; 5cbe  ...<........>...
	defb 076h,07fh,07fh,07bh,006h,073h,003h,000h,086h,006h,00eh,00eh,03fh,03fh,0bfh,003h	; 5cce  v..{.s......??..
	defb 08eh,084h,08fh,08fh,087h,083h,006h,000h,003h,0b9h,004h,039h,083h,0bdh,09fh,08eh	; 5cde  ...........9....
	defb 006h,000h,085h,0dch,0ddh,0dfh,0dfh,0deh,005h,0dch,006h,000h,08ah,0c3h,0cfh,0ceh	; 5cee  ................
	defb 0dch,01fh,01fh,01ch,00eh,00fh,003h,006h,000h,08ah,0c0h,0e0h,0e0h,070h,0f0h,0f0h	; 5cfe  .............p..
	defb 000h,070h,0f0h,0e0h,000h,018h,0f4h,078h,0f4h,070h,0f4h,050h,0f7h,020h,074h,028h	; 5d0e  .p.....x.p.P. t(
	defb 01fh,020h,060h,010h,06ah,038h,0efh,002h,01eh,006h,01fh,002h,0efh,006h,07fh,00ah	; 5d1e  . `.j8..........
	defb 0e7h,00bh,0efh,006h,01fh,005h,0efh,038h,06fh,002h,016h,006h,01fh,002h,06fh,006h	; 5d2e  .......8o.....o.
	defb 07fh,00ah,067h,00bh,06fh,006h,01fh,005h,06fh,008h,017h,00ah,0f1h,003h,071h,002h	; 5d3e  ..g.o...o.....q.
	defb 051h,001h,041h,000h,008h,019h,000h	; 5d4e

; ======================================================================
; CODIGO 0x5d55..0x5d85  (48 bytes)
; ======================================================================


CARGA_BANCO_1:		; Descomprime los dibujos del banco 1
	ld hl,05d85h		;5d55
	call DESCOMPRIME		;5d58   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld hl,05d87h		;5d5b
	ld de,06a88h		;5d5e
	call DESCOMPRIME_ESPEJO		;5d61   ; Este va espejado: la mitad derecha del dibujo se saca dandole la vuelta a los bits de la izquierda
	call DESCOMPRIME		;5d64   ; Sin `ld hl` delante: sigue con el flujo que quedo
	ld hl,0610dh		;5d67
	call DESCOMPRIME		;5d6a
	ld hl,06114h		;5d6d
	ld de,04a88h		;5d70
	call DESCOMPRIME_DE		;5d73
	call DESCOMPRIME		;5d76
	ld hl,06112h		;5d79
	call DESCOMPRIME		;5d7c
	ld hl,061e3h		;5d7f
	jp DESCOMPRIME		;5d82

; ----------------------------------------------------------------------
; DATOS dibujos_banco1: Dibujos y colores del banco 1, comprimidos
;   0x5d85..0x61c6  (1089 bytes)
DATA_dibujos_banco1:
	defb 080h,068h,082h,000h,0ffh,007h,000h,084h,0ffh,000h,007h,0ffh,004h,000h,0a5h,0ffh	; 5d85  .h..............
	defb 000h,0ffh,0ffh,000h,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h,0ffh,0ffh,000h,0ffh	; 5d95  ................
	defb 000h,0ffh,0ffh,000h,0ffh,0ffh,000h,0ffh,000h,000h,0ffh,000h,000h,0ffh,000h,003h	; 5da5  ................
	defb 01fh,0ffh,015h,002h,003h,000h,003h,0ffh,082h,055h,0aah,003h,000h,003h,0ffh,089h	; 5db5  .........U......
	defb 005h,083h,01fh,0ffh,000h,000h,0ffh,0ffh,000h,003h,0ffh,08ch,000h,000h,0ffh,0ffh	; 5dc5  ................
	defb 000h,0e0h,0ffh,0ffh,000h,000h,0ffh,0ffh,003h,000h,001h,0ffh,003h,000h,087h,0ffh	; 5dd5  ................
	defb 000h,000h,0ffh,0ffh,02ah,005h,006h,000h,089h,0aah,054h,003h,01fh,0ffh,02ah,005h	; 5de5  ....*.....T...*.
	defb 000h,000h,004h,0ffh,085h,0aah,055h,022h,000h,000h,003h,0ffh,08bh,0aah,050h,007h	; 5df5  ......U"......P.
	defb 000h,000h,0ffh,0ffh,0e0h,01fh,0ffh,0ffh,003h,000h,082h,0ffh,000h,003h,0ffh,003h	; 5e05  ................
	defb 000h,089h,0ffh,0ffh,000h,0ffh,0ffh,000h,000h,00fh,001h,004h,000h,088h,017h,0ffh	; 5e15  ................
	defb 0ffh,055h,02ah,005h,000h,000h,003h,0ffh,083h,055h,0aah,011h,005h,000h,082h,00fh	; 5e25  .U*......U......
	defb 002h,004h,000h,088h,01fh,0ffh,0ffh,0aah,054h,003h,01fh,000h,003h,0ffh,001h,000h	; 5e35  ........T.......
	defb 003h,0ffh,001h,000h,003h,0ffh,086h,000h,000h,0ffh,0ffh,0aah,055h,007h,000h,004h	; 5e45  ............U...
	defb 0ffh,085h,0a8h,047h,03fh,000h,000h,003h,0ffh,088h,000h,0ffh,0ffh,000h,00fh,0ffh	; 5e55  ...G?...........
	defb 015h,002h,004h,000h,003h,0ffh,089h,000h,0e0h,0ffh,0ffh,000h,0ffh,000h,0ffh,0ffh	; 5e65  ................
	defb 004h,000h,084h,0ffh,000h,000h,0ffh,00ah,000h,001h,0ffh,004h,000h,084h,03fh,000h	; 5e75  ..............?.
	defb 0ffh,0ffh,003h,000h,08ah,080h,0ffh,000h,000h,0ffh,07fh,01fh,00fh,003h,001h,003h	; 5e85  ................
	defb 000h,005h,0ffh,085h,07fh,03fh,00fh,007h,001h,006h,000h,003h,0ffh,08dh,03fh,01fh	; 5e95  .....?........?.
	defb 007h,003h,000h,0ffh,07fh,01fh,00fh,007h,001h,000h,000h,007h,0ffh,085h,07fh,01fh	; 5ea5  ................
	defb 00fh,007h,001h,004h,000h,006h,0ffh,082h,07fh,03fh,004h,0ffh,091h,01fh,007h,003h	; 5eb5  .........?......
	defb 000h,007h,00fh,01fh,01fh,01fh,00fh,007h,003h,0ffh,03fh,00fh,003h,001h,003h,000h	; 5ec5  ..........?.....
	defb 084h,0ffh,07fh,01fh,00fh,004h,000h,006h,000h,002h,01fh,005h,0ffh,003h,000h,003h	; 5ed5  ................
	defb 0ffh,082h,07fh,01fh,003h,000h,003h,0ffh,005h,000h,090h,07fh,01fh,00fh,01fh,03fh	; 5ee5  ...............?
	defb 00fh,007h,001h,007h,00fh,01fh,03fh,007h,003h,000h,000h,004h,000h,002h,001h,005h	; 5ef5  ......?.........
	defb 0ffh,087h,03fh,01fh,03fh,07fh,0ffh,000h,003h,009h,000h,082h,001h,003h,003h,000h	; 5f05  ..?.?...........
	defb 083h,001h,003h,007h,005h,000h,001h,07fh,005h,03fh,082h,01fh,00fh,006h,0ffh,006h	; 5f15  .........?......
	defb 07fh,08ch,01fh,00fh,007h,001h,07fh,01fh,00fh,003h,001h,000h,003h,007h,003h,0ffh	; 5f25  ................
	defb 005h,03fh,000h,090h,06ch,00bh,000h,001h,0ffh,00bh,000h,001h,003h,007h,000h,001h	; 5f35  .?..l...........
	defb 0ffh,007h,000h,001h,0f0h,004h,000h,001h,01fh,007h,000h,001h,0ffh,004h,000h,082h	; 5f45  ................
	defb 03fh,0ffh,006h,000h,002h,0ffh,006h,000h,082h,0fch,0ffh,005h,000h,082h,001h,00fh	; 5f55  ?...............
	defb 006h,000h,002h,0ffh,006h,000h,082h,0f0h,0feh,006h,000h,004h,0ffh,013h,000h,001h	; 5f65  ................
	defb 00fh,007h,000h,001h,0c0h,004h,000h,001h,0f8h,003h,000h,082h,00fh,07fh,006h,000h	; 5f75  ................
	defb 082h,080h,0f0h,009h,000h,001h,003h,007h,000h,001h,0e0h,007h,000h,001h,00fh,007h	; 5f85  ................
	defb 000h,001h,0c0h,004h,000h,001h,07fh,003h,00fh,004h,000h,001h,0feh,003h,0f0h,01fh	; 5f95  ................
	defb 000h,001h,001h,007h,000h,001h,080h,007h,000h,001h,007h,007h,000h,001h,0e0h,00bh	; 5fa5  ................
	defb 000h,001h,0f8h,007h,000h,001h,01fh,004h,000h,001h,07fh,007h,000h,001h,0feh,009h	; 5fb5  ................
	defb 000h,002h,007h,006h,000h,085h,0e0h,0e0h,000h,01fh,01fh,006h,000h,002h,0ffh,006h	; 5fc5  ................
	defb 000h,002h,0f8h,005h,000h,002h,01fh,006h,000h,002h,0f8h,006h,000h,002h,0ffh,00ah	; 5fd5  ................
	defb 000h,001h,003h,007h,000h,001h,0c0h,003h,000h,084h,07fh,07fh,0ffh,07fh,004h,000h	; 5fe5  ................
	defb 084h,0feh,0feh,0ffh,0feh,004h,000h,004h,0ffh,016h,000h,002h,004h,00ah,000h,002h	; 5ff5  ................
	defb 030h,006h,000h,002h,003h,003h,000h,002h,0c0h,009h,000h,004h,0f0h,00ch,000h,006h	; 6005  0...............
	defb 0ffh,003h,080h,001h,0c0h,003h,00eh,002h,008h,003h,000h,002h,003h,004h,002h,002h	; 6015  ................
	defb 000h,001h,000h,003h,00fh,001h,009h,004h,000h,003h,0e0h,001h,020h,004h,000h,093h	; 6025  ............ ...
	defb 07bh,0e0h,0e4h,0e4h,0e0h,0e0h,098h,000h,0f6h,0ffh,0bfh,0bfh,0ffh,0ffh,053h,000h	; 6035  {.............S.
	defb 030h,070h,077h,00bh,0f8h,087h,0e0h,000h,026h,0eeh,0efh,0ffh,0ffh,004h,09fh,004h	; 6045  0pw.....&.......
	defb 0ffh,088h,0feh,0cch,000h,024h,0eeh,0efh,0ffh,087h,00fh,07fh,09bh,06fh,003h,001h	; 6055  .....$.......o..
	defb 000h,000h,022h,063h,063h,0f3h,0f7h,0f7h,0ffh,0ffh,0ddh,088h,000h,0dbh,0ffh,0ffh	; 6065  .."cc...........
	defb 000h,000h,002h,063h,063h,0f3h,0f7h,0f7h,003h,0ffh,007h,0feh,009h,0ffh,082h,0c3h	; 6075  ...cc...........
	defb 081h,003h,000h,002h,0ffh,001h,00fh,00ch,0ffh,001h,000h,003h,0ffh,085h,0f7h,0c7h	; 6085  ................
	defb 082h,000h,000h,003h,0ffh,007h,01fh,009h,0ffh,007h,0c3h,008h,0ffh,001h,0f8h,00dh	; 6095  ................
	defb 0f7h,00bh,0fch,001h,000h,008h,0ffh,084h,07fh,022h,000h,000h,004h,0f7h,084h,077h	; 60a5  .........".....w
	defb 022h,000h,000h,002h,04fh,006h,07fh,001h,003h,015h,001h,082h,003h,00fh,004h,000h	; 60b5  "...O...........
	defb 084h,080h,0c0h,0e0h,0ffh,005h,000h,082h,00fh,0ffh,005h,000h,093h,0f8h,0e7h,04dh	; 60c5  ...............M
	defb 018h,000h,000h,00fh,01fh,0fah,0ebh,0c5h,080h,000h,000h,0f0h,0fch,03fh,0dch,068h	; 60d5  .............?.h
	defb 003h,000h,085h,003h,0ffh,0ffh,0b5h,016h,005h,000h,003h,01fh,001h,03fh,004h,000h	; 60e5  .............?..
	defb 004h,0ffh,004h,000h,084h,0c0h,0fch,0fch,0ffh,004h,000h,084h,0ffh,0efh,0ffh,0f7h	; 60f5  ................
	defb 004h,000h,084h,0ffh,0d3h,0fdh,0ceh,000h,098h,06ah,010h,000h,000h,080h,048h,078h	; 6105  .........j....Hx
	defb 0efh,078h,0efh,038h,0efh,060h,04fh,006h,04fh,082h,01fh,041h,02ch,04fh,082h,01fh	; 6115  .x.8.`O.O..A,O..
	defb 041h,00ah,04fh,018h,01fh,002h,04fh,003h,041h,00ah,04fh,001h,041h,003h,041h,00bh	; 6125  A.O...O.A.O.A.A.
	defb 04fh,002h,01fh,005h,04fh,003h,041h,000h,090h,04ch,070h,04fh,030h,04fh,020h,01fh	; 6135  O...O.A..LpO0O .
	defb 002h,04fh,002h,041h,006h,04fh,002h,041h,004h,04fh,078h,05fh,030h,05fh,001h,0efh	; 6145  .O.A.O.A.Ox_0_..
	defb 007h,05fh,001h,0efh,007h,05fh,001h,0efh,007h,05fh,04ch,03fh,004h,0efh,003h,03fh	; 6155  ._..._..._L?...?
	defb 005h,0efh,002h,03fh,006h,0efh,010h,09fh,002h,08fh,006h,089h,008h,09fh,004h,08fh	; 6165  ...?............
	defb 00bh,089h,004h,06fh,003h,09fh,004h,097h,006h,09fh,003h,06fh,003h,09fh,00fh,096h	; 6175  ...o.......o....
	defb 003h,09fh,007h,06fh,001h,09fh,005h,0f6h,003h,096h,007h,06eh,001h,08eh,009h,097h	; 6185  ...o.......n....
	defb 01fh,09fh,008h,08fh,020h,097h,003h,09fh,00dh,096h,00bh,076h,00dh,09fh,003h,096h	; 6195  .... ......v....
	defb 005h,09fh,008h,096h,017h,017h,001h,01fh,008h,0f7h,007h,0f7h,001h,0f4h,005h,0f7h	; 61a5  ................
	defb 003h,0f4h,004h,0f7h,004h,0f4h,004h,0f7h,004h,0f4h,003h,0f7h,005h,0f4h,028h,0f7h	; 61b5  ..............(.
	defb 000h	; 61c5

; ----------------------------------------------------------------------
; DATOS colores_de_pista_b: LOS COLORES DE LA PISTA DEL SEGUNDO TIPO DE FASE:
;   29 bytes que descomprimen a 112 en la VRAM 0x0F78. Van EN PAREJA con los
;   otros 29 de 0x61A9-0x61C5 -que son los del primer tipo y caen dentro del
;   rango de arriba-, y 0x5044 del cartucho elige entre las dos parejas
;   mirando el bit 0 de la tabla de 0x50F8 con la fase: o 0x5D47 y 0x61A9, o
;   0x5D52 y 0x61C6. EL PUNTERO NO SE VE MIRANDO LAS INSTRUCCIONES DE AL LADO,
;   y por eso el reconstructor se saltaba estos bytes: 0x5065 del cartucho
;   hace `ld de,06263h`, 0x5068 del cartucho lo GUARDA EN LA PILA y quien lo
;   usa es el `pop hl` de 0x506F del cartucho, dos descompresiones despues. Es
;   el mismo truco que la fuente en 0x58CF del cartucho. Cierra clavado en
;   0x61E3, donde empieza el remate del banco 1
;   0x61c6..0x61e3  (29 bytes)
DATA_colores_de_pista_b:
	defb 017h,019h,001h,01fh,008h,0f9h,007h,0f9h,001h,0f4h,005h,0f9h,003h,0f4h,004h,0f9h	; 61c6  ................
	defb 004h,0f4h,004h,0f9h,004h,0f4h,003h,0f9h,005h,0f4h,028h,0f9h,000h	; 61d6  ..........(..

; ----------------------------------------------------------------------
; DATOS dibujos_banco1_resto: El remate del banco 1
;   0x61e3..0x61f2  (15 bytes)
DATA_dibujos_banco1_resto:
	defb 098h,04ah,004h,04fh,001h,041h,003h,044h,003h,04fh,001h,041h,004h,044h,000h	; 61e3  .J.O.A.D.O.A.D.

; ======================================================================
; CODIGO 0x61f2..0x6228  (54 bytes)
; ======================================================================


CARGA_BANCO_2:		; Descomprime los dibujos del banco 2
	ld hl,06228h		;61f2
	call DESCOMPRIME		;61f5   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Dos llamadas seguidas sin recargar HL: la segunda sigue el flujo donde acabo la primera, que cada bloque trae su destino
	call DESCOMPRIME		;61f8
	ld hl,05b8fh		;61fb
	call DESCOMPRIME_SIGUE		;61fe
	ld hl,0622ah		;6201
	ld de,072b0h		;6204   ; La entrada con espejo: el mismo dibujo con los bits del reves
	call DESCOMPRIME_ESPEJO		;6207
	ld hl,065b8h		;620a
	call DESCOMPRIME		;620d
	ld hl,064dch		;6210
	call DESCOMPRIME		;6213
	call DESCOMPRIME		;6216
	ld hl,064deh		;6219
	ld de,052b0h		;621c
	call DESCOMPRIME_DE		;621f
	ld hl,06616h		;6222
	jp DESCOMPRIME		;6225

; ----------------------------------------------------------------------
; DATOS dibujos_banco2: Dibujos y colores del banco 2, comprimidos
;   0x6228..0x6625  (1021 bytes)
DATA_dibujos_banco2:
	defb 000h,072h,085h,07fh,01fh,00fh,003h,001h,003h,000h,005h,0ffh,085h,07fh,03fh,00fh	; 6228  .r............?.
	defb 007h,001h,006h,000h,003h,0ffh,08dh,03fh,01fh,007h,003h,000h,0ffh,07fh,01fh,00fh	; 6238  .......?........
	defb 007h,001h,000h,000h,007h,0ffh,085h,07fh,01fh,00fh,007h,001h,004h,000h,005h,0ffh	; 6248  ................
	defb 083h,07fh,01fh,00fh,003h,0ffh,085h,07fh,01fh,00fh,007h,001h,004h,0ffh,086h,01fh	; 6258  ................
	defb 007h,003h,000h,0ffh,07fh,006h,000h,085h,0ffh,0ffh,00fh,003h,001h,003h,000h,004h	; 6268  ................
	defb 0ffh,004h,000h,005h,0ffh,08dh,07fh,000h,000h,001h,003h,007h,00fh,00fh,01fh,000h	; 6278  ................
	defb 000h,001h,003h,006h,000h,084h,007h,007h,00fh,01fh,005h,000h,087h,001h,003h,007h	; 6288  ................
	defb 00fh,00fh,01fh,03fh,003h,0ffh,001h,07fh,00ah,03fh,092h,01fh,00fh,07fh,01fh,00fh	; 6298  ...?.....?......
	defb 003h,001h,000h,003h,007h,03fh,03fh,01fh,00fh,007h,001h,000h,000h,000h,060h,073h	; 62a8  .....??.......`s
	defb 003h,000h,005h,0ffh,001h,000h,007h,0ffh,002h,000h,00dh,0ffh,004h,000h,085h,003h	; 62b8  ................
	defb 000h,000h,00fh,07fh,003h,000h,086h,0f8h,000h,000h,0f0h,0ffh,001h,004h,000h,096h	; 62c8  ................
	defb 001h,00fh,000h,0ffh,03fh,000h,000h,00fh,0ffh,0ffh,03fh,0ffh,0fch,0f8h,0c0h,000h	; 62d8  ....?.....?.....
	defb 0f0h,0ffh,0ffh,0f0h,0c0h,080h,003h,000h,084h,0f8h,0ffh,01fh,003h,003h,000h,083h	; 62e8  ................
	defb 01fh,0ffh,003h,003h,000h,085h,0e0h,000h,000h,0e0h,0feh,006h,000h,082h,080h,0f0h	; 62f8  ................
	defb 003h,000h,001h,00fh,006h,000h,086h,007h,0ffh,0ffh,007h,000h,000h,003h,0ffh,087h	; 6308  ................
	defb 0fch,0f0h,0ffh,00fh,000h,0c0h,080h,003h,000h,083h,0c0h,0f0h,07fh,007h,000h,089h	; 6318  ................
	defb 0f0h,0fch,0f8h,0f0h,0c0h,000h,0fch,0ffh,007h,007h,000h,001h,0ffh,003h,000h,082h	; 6328  ................
	defb 0ffh,00fh,004h,000h,086h,00fh,07fh,0ffh,0ffh,07fh,00ch,004h,000h,002h,0ffh,003h	; 6338  ................
	defb 03fh,003h,000h,002h,0ffh,003h,0f8h,002h,0ffh,00dh,00fh,001h,000h,003h,0ffh,001h	; 6348  ?...............
	defb 0fch,00bh,0f0h,001h,0ffh,008h,007h,003h,000h,001h,00fh,004h,0ffh,001h,00fh,004h	; 6358  ................
	defb 0f7h,084h,0f0h,0c0h,000h,000h,007h,01fh,007h,00fh,001h,000h,007h,0f0h,002h,000h	; 6368  ................
	defb 007h,0f8h,002h,0f0h,006h,0f0h,082h,000h,0c0h,006h,00fh,082h,000h,003h,006h,0f0h	; 6378  ................
	defb 082h,00fh,03fh,006h,00fh,001h,0ffh,004h,07fh,001h,00fh,005h,000h,085h,003h,003h	; 6388  ..?.............
	defb 00fh,00fh,003h,00bh,000h,08eh,0c0h,0c0h,0f0h,0f0h,0c0h,000h,000h,001h,007h,007h	; 6398  ................
	defb 01fh,01fh,001h,0ffh,009h,000h,08ch,080h,0e0h,0e0h,0f8h,0f8h,080h,000h,000h,007h	; 63a8  ................
	defb 01fh,0f0h,0e0h,004h,000h,084h,0e0h,0f8h,01fh,007h,006h,000h,004h,00fh,085h,000h	; 63b8  ................
	defb 007h,03fh,0f8h,0c0h,004h,000h,084h,0e0h,0fch,01fh,003h,007h,000h,004h,0f0h,084h	; 63c8  .?..............
	defb 0ffh,0ffh,03fh,001h,004h,000h,004h,0ffh,004h,000h,084h,0ffh,0ffh,0fch,080h,004h	; 63d8  ..?.............
	defb 000h,083h,00fh,00fh,003h,005h,000h,003h,0ffh,001h,01fh,004h,000h,003h,0ffh,001h	; 63e8  ................
	defb 0f8h,004h,000h,083h,0f0h,0f0h,0c0h,009h,000h,083h,00fh,07fh,0f8h,006h,0ffh,003h	; 63f8  ................
	defb 000h,006h,0ffh,002h,000h,003h,0ffh,005h,000h,083h,0ffh,0ffh,03fh,005h,000h,083h	; 6408  ............?...
	defb 0ffh,0ffh,0fch,005h,000h,008h,0f0h,004h,000h,004h,0ffh,008h,00fh,006h,080h,082h	; 6418  ................
	defb 0c0h,0e0h,005h,080h,083h,0c0h,000h,000h,006h,008h,082h,00ch,00fh,005h,008h,001h	; 6428  ................
	defb 00fh,00fh,000h,09bh,00fh,000h,000h,007h,01fh,03fh,07ch,078h,0f2h,0f2h,0f0h,0e0h	; 6438  .........?|x....
	defb 0f8h,0fch,03eh,01eh,04fh,04fh,00fh,000h,000h,001h,007h,00fh,01fh,03ch,030h,005h	; 6448  ..>.OO.......<0.
	defb 0f8h,083h,0fch,0f0h,0c0h,005h,01fh,083h,03fh,00fh,003h,087h,000h,080h,0e0h,0f0h	; 6458  ........?.......
	defb 0f8h,01ch,00ch,006h,080h,00ah,000h,007h,001h,002h,000h,005h,080h,083h,0c0h,0c0h	; 6468  ................
	defb 0e0h,005h,001h,083h,003h,003h,007h,003h,080h,098h,0c0h,040h,060h,0a0h,0e0h,030h	; 6478  ...........@`..0
	defb 03ch,01fh,00fh,007h,003h,001h,000h,000h,001h,001h,003h,007h,003h,000h,000h,070h	; 6488  <..............p
	defb 0ffh,0e3h,003h,0ffh,085h,000h,000h,006h,0ffh,0e7h,003h,0ffh,003h,000h,088h,080h	; 6498  ................
	defb 080h,0c0h,0e0h,0c0h,000h,000h,001h,003h,000h,001h,001h,003h,000h,088h,0f0h,07fh	; 64a8  ................
	defb 033h,07fh,0ffh,0ffh,000h,000h,098h,000h,07fh,060h,060h,07eh,060h,060h,060h,000h	; 64b8  3........``~```.
	defb 063h,063h,06bh,06bh,07fh,077h,022h,000h,07fh,007h,00eh,01ch,038h,070h,07fh,006h	; 64c8  cckk.w".....8p..
	defb 000h,002h,060h,000h,000h,052h,070h,04fh,020h,01fh,006h,04fh,008h,041h,008h,04fh	; 64d8  ..`..RpO ..O.A.O
	defb 002h,01fh,002h,041h,006h,04fh,000h,060h,053h,026h,04fh,002h,01fh,006h,04fh,002h	; 64e8  ...A.O.`S&O...O.
	defb 01fh,005h,04fh,003h,01fh,004h,04fh,004h,01fh,004h,04fh,004h,01fh,004h,04fh,004h	; 64f8  ..O...O...O...O.
	defb 01fh,004h,04fh,004h,01fh,004h,04fh,054h,01fh,006h,04fh,002h,041h,006h,04fh,002h	; 6508  ..O...OT..O.A.O.
	defb 041h,003h,04fh,005h,041h,006h,041h,002h,04fh,005h,04fh,003h,041h,007h,041h,002h	; 6518  A.O.A.A.O.O.A.A.
	defb 0f4h,009h,054h,007h,01fh,004h,01dh,004h,01fh,00eh,045h,001h,04fh,007h,045h,002h	; 6528  ..T.......E.O.E.
	defb 04fh,007h,045h,002h,04fh,006h,045h,002h,05fh,006h,045h,002h,05fh,006h,045h,002h	; 6538  O.E.O.E._.E._.E.
	defb 04fh,006h,045h,005h,01dh,003h,01fh,004h,0efh,006h,05fh,002h,0feh,004h,0f5h,004h	; 6548  O.E......._.....
	defb 0efh,004h,05fh,004h,0efh,004h,05fh,003h,0feh,005h,0f5h,004h,0efh,004h,05fh,004h	; 6558  .._..._......._.
	defb 0efh,002h,0e5h,002h,0f5h,004h,0efh,002h,0e5h,002h,0f5h,006h,0efh,002h,05fh,003h	; 6568  .............._.
	defb 0efh,002h,0e5h,003h,0f5h,003h,0efh,002h,0e5h,003h,0f5h,006h,0efh,06ah,05fh,018h	; 6578  .............j_.
	defb 03fh,017h,0efh,001h,0e1h,005h,0efh,001h,0e1h,012h,01fh,01ah,01fh,002h,016h,006h	; 6588  ?...............
	defb 01fh,002h,016h,047h,01fh,005h,04fh,003h,01fh,005h,04fh,003h,01fh,005h,04fh,003h	; 6598  ...G..O...O...O.
	defb 01fh,005h,04fh,003h,01fh,005h,04fh,003h,01fh,005h,04fh,078h,04fh,078h,04fh,000h	; 65a8  ..O...O...OxOxO.
	defb 090h,076h,082h,002h,005h,002h,000h,006h,007h,002h,001h,006h,002h,003h,001h,003h	; 65b8  .v..............
	defb 000h,084h,027h,057h,007h,007h,006h,0ffh,082h,007h,001h,009h,000h,083h,080h,040h	; 65c8  ..'W...........@
	defb 020h,004h,0ffh,002h,0feh,083h,0fch,0feh,0feh,004h,0ffh,08bh,07fh,03fh,01fh,01fh	; 65d8   ............?..
	defb 00fh,007h,001h,000h,002h,004h,008h,003h,000h,003h,080h,002h,0c0h,084h,0e0h,0f0h	; 65e8  ................
	defb 0f8h,0c0h,004h,000h,098h,000h,001h,001h,001h,000h,000h,000h,000h,0f8h,0f0h,0e0h	; 65f8  ................
	defb 0ffh,000h,000h,000h,000h,000h,0f0h,0fch,0f8h,000h,000h,000h,000h,000h,090h,056h	; 6608  ...............V
	defb 058h,01fh,003h,0afh,001h,04fh,005h,0afh,002h,0a4h,00dh,04fh,000h	; 6618  X....O.....O.

; ======================================================================
; CODIGO 0x6625..0x6652  (45 bytes)
; ======================================================================


MONTA_SPRITES_PARTIDA:		; Monta la tabla de atributos de sprite de la partida
	ld hl,06652h		;6625
	jr MONTA_SPRITES		;6628   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
MONTA_SPRITES_BASE:		; La de la escena de la base
	ld hl,0668fh		;662a
MONTA_SPRITES:		; Compone en 0xE050 los 128 bytes de atributos a partir de una lista (cuantos, y los cuatro bytes) y los vuelca a la VRAM
	push hl			;662d
	ld hl,0e050h		;662e
	push hl			;6631
	ld b,080h		;6632
SPRITES_BORRA:
	ld (hl),000h		;6634
	inc hl			;6636
	djnz SPRITES_BORRA		;6637
	pop de			;6639
	pop hl			;663a
SPRITES_BUCLE:
	ld a,(hl)			;663b
	inc hl			;663c
	or a			;663d
	jr z,VUELCA_ATRIBUTOS		;663e
	ld c,a			;6640   ; Un byte de cuantos y los cuatro del atributo; el cero cierra y se vuelca todo de una vez
	call REPITE_4_BYTES		;6641
	jr SPRITES_BUCLE		;6644
VUELCA_ATRIBUTOS:		; Copia los 128 bytes de 0xE050 a la tabla de atributos de sprite
	ld hl,0e050h		;6646
	ld de,03b00h		;6649
	ld bc,00080h		;664c
	jp COPIA_A_VRAM		;664f

; ----------------------------------------------------------------------
; DATOS atributos_de_partida: La lista con la que se monta la tabla de
;   atributos durante la partida: pares (cuantos, cuatro bytes) y un cero al
;   final. De aqui sale el color de cada sprite, que NO va en su dibujo: el
;   pinguino negro, la foca negra y roja, el pez rojo, la sombra azul. Y AQUI
;   ESTA EL ATRIBUTO 14, con patron 0xD4 -que dibujado es un SOL de puntas- y
;   color amarillo, que no se ve nunca. COMPROBADO QUE ES UN SOL Y QUE SE
;   VERIA: parcheando en una COPIA del cartucho los dos bytes de su posicion
;   (0x666C y 0x666D, la Y y la X) para sacarlo al cielo, aparece un sol
;   amarillo de puntas sobre el azul, sin tocarle ni el dibujo ni el color. La
;   captura y el cartucho parcheado estan fuera del repositorio, en work/,
;   porque esto NO es una modificacion del juego sino la forma de ver lo que
;   el juego tiene y no ensena: se monta con Y=0xE0 -fuera de la pantalla- y
;   nadie se la cambia. MEDIDO sobre los diez minutos de partida grabada con
;   un punto de observacion de escritura en 0xE088-0xE08B
;   (tools/omsx_atributo14.tcl): las UNICAS cuatro cosas que lo tocan son
;   barridos de la tabla entera -el ldir de 0x43D1, el copiador de cuatro
;   bytes de 0x4521, BORRA_SPRITES en 0x4569 y el borrado previo de 0x6634-, y
;   ninguna va a por el. Al acabar la partida su entrada en la VRAM sigue
;   siendo Y=0xE0, patron 0xD4, color 0x0A: cargado, coloreado y aparcado
;   fuera del encuadre. El control -los mismos puntos en el atributo 13-
;   recibe ademas 4426 y 41740 escrituras de las rutinas del pinguino, asi que
;   los ceros del 14 son datos y no instrumentacion rota. Y de propina el
;   control mide una cosa que estaba deducida: el 13 recibe 12 escrituras MAS
;   que el 14 desde 0x4521, que son las tres salidas del agua por cuatro
;   bytes, o sea la cadena que rehace los sprites parandose justo antes del 14
;   0x6652..0x668f  (61 bytes)
DATA_atributos_de_partida:
	defb 00ah,0e0h,000h,07ch,000h	; 6652
	defb 001h,090h,070h,000h,001h	; 6657
	defb 001h,090h,080h,004h,001h	; 665c
	defb 001h,0a0h,070h,008h,001h	; 6661
	defb 001h,0a0h,080h,00ch,001h	; 6666
	defb 001h,0e0h,000h,0d4h,00ah	; 666b
	defb 001h,0e0h,000h,000h,008h	; 6670
	defb 001h,0e0h,000h,07ch,001h	; 6675
	defb 003h,0e0h,000h,07ch,006h	; 667a
	defb 001h,0aeh,070h,0a0h,004h	; 667f
	defb 001h,0aeh,080h,0a4h,004h	; 6684
	defb 008h,008h,000h,070h,000h	; 6689
	defb 000h	; 668e

; ----------------------------------------------------------------------
; DATOS atributos_de_base: La misma lista para la escena de la base, pero de
;   OCHO entradas en vez de treinta: 0x662E pone los 128 bytes a cero antes de
;   aplicarla, asi que del atributo 8 en adelante no queda nada. Cierra
;   clavada en 0x66B9, donde vuelve a haber codigo. Sus bytes de 0x66A9 los
;   copia ademas 0x5537 del cartucho. Y AQUI ESTA EL UNICO SPRITE DEL PINGUINO
;   QUE SE GIRA Y SONRIE: el atributo 7, con el patron 0xD0 en amarillo, que
;   es el PICO. Todo lo demas de ese pinguino -la cara, los ojos, la boca roja
;   y hasta la sombra azul de debajo- son CASILLAS, no sprites. Comprobado a
;   t=126,6 de la partida grabada de dos maneras: la tabla de atributos solo
;   tiene ocho entradas puestas, y comparando el fotograma real con la
;   pantalla pintada SOLO con casillas quedan 224 pixeles sin explicar, que
;   son 96+72+24 de la bandera y 32 del pico. Y 32 son exactamente los bits
;   encendidos del patron 0xD0
;   0x668f..0x66b9  (42 bytes)
DATA_atributos_de_base:
	defb 004h,04fh,080h,07ch,000h	; 668f
	defb 001h,052h,080h,0e8h,000h	; 6694
	defb 001h,052h,080h,0ech,000h	; 6699
	defb 001h,052h,080h,0e4h,00fh	; 669e
	defb 001h,07fh,078h,0d0h,00ah	; 66a3
	defb 000h,07fh,070h,0f0h,00ah	; 66a8
	defb 087h,078h,0f4h,00ah,077h	; 66ad
	defb 070h,0f8h,001h,077h,080h	; 66b2
	defb 0fch,001h	; 66b7

; ======================================================================
; CODIGO 0x66b9..0x66bf  (6 bytes)
; ======================================================================


CARGA_SPRITES:		; Descomprime los patrones de sprite
	ld hl,066bfh		;66b9
	jp DESCOMPRIME		;66bc   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)

; ----------------------------------------------------------------------
; DATOS sprites_comprimidos_66BF: parte (0x675C-0x7519 del cartucho) de
;   sprites_comprimidos: Los patrones de sprite: los pinguinos, los peces y
;   las focas (con 32 bytes distintos del cartucho)
;   0x66bf..0x747c  (3517 bytes)
DATA_sprites_comprimidos_66BF:
	defb 000h,058h,00dh,000h,083h,003h,00fh,01fh,003h,000h,08ah,003h,00fh,01bh,037h,06fh	; 66bf  .X............7o
	defb 05fh,0ffh,0ffh,0bfh,0bfh,003h,0ffh,003h,000h,086h,0c0h,0f0h,0f8h,0fch,0feh,0feh	; 66cf  _...............
	defb 007h,0ffh,00dh,000h,086h,0c0h,0e0h,0f0h,03fh,070h,060h,007h,001h,003h,000h,083h	; 66df  ........?p`.....
	defb 003h,003h,000h,00ch,0ffh,084h,07fh,0ffh,0e3h,001h,00ch,0ffh,087h,0feh,0ffh,0c7h	; 66ef  ................
	defb 080h,0f8h,018h,008h,006h,080h,004h,000h,082h,0c0h,0c0h,00bh,000h,005h,001h,001h	; 66ff  ................
	defb 003h,003h,000h,08ah,007h,01fh,037h,06fh,0dfh,0bfh,0ffh,0ffh,0bfh,0bfh,003h,0ffh	; 670f  ......7o........
	defb 003h,000h,085h,0c0h,0f0h,0f8h,0fch,0fch,003h,0feh,005h,0ffh,00ch,000h,08bh,0e0h	; 671f  ................
	defb 0f0h,0f8h,0f8h,007h,00fh,01fh,03eh,038h,030h,020h,009h,000h,008h,0ffh,088h,07fh	; 672f  ......>80 ......
	defb 07fh,03fh,01fh,07fh,077h,000h,000h,00dh,0ffh,086h,0fdh,039h,008h,00ch,000h,000h	; 673f  .?..w......9....
	defb 007h,080h,086h,000h,0c0h,0e0h,0a0h,0e0h,0e0h,00ch,000h,084h,007h,01fh,03fh,07fh	; 674f  ..............?.
	defb 003h,000h,08ah,003h,00fh,01bh,037h,02fh,06fh,07fh,07fh,0dfh,0bfh,003h,0ffh,003h	; 675f  ......7/o.......
	defb 000h,084h,0e0h,0f8h,0fch,0feh,009h,0ffh,00ah,000h,006h,080h,083h,060h,000h,000h	; 676f  .............`..
	defb 007h,001h,086h,000h,003h,007h,005h,007h,007h,00dh,0ffh,083h,0bfh,09ch,010h,008h	; 677f  ................
	defb 0ffh,08fh,0feh,0feh,0fch,0f8h,0feh,0eeh,000h,000h,0e0h,0f0h,0f8h,038h,01ch,00ch	; 678f  .............8..
	defb 004h,009h,000h,083h,03fh,070h,060h,005h,001h,085h,002h,006h,007h,007h,003h,003h	; 679f  ....?p`.........
	defb 000h,00ch,0ffh,084h,03fh,00fh,001h,000h,00ch,0ffh,087h,0feh,0f8h,0e0h,080h,0f8h	; 67af  ....?...........
	defb 018h,008h,005h,080h,085h,040h,060h,0e0h,0e0h,0c0h,00dh,000h,086h,020h,030h,018h	; 67bf  .....@`...... 0.
	defb 01fh,00fh,007h,003h,000h,08ah,003h,00fh,01bh,037h,06fh,05fh,0ffh,0ffh,0bfh,0bfh	; 67cf  .........7o_....
	defb 003h,0ffh,003h,000h,086h,0c0h,0f0h,0f8h,0fch,0feh,0feh,007h,0ffh,00ah,000h,089h	; 67df  ................
	defb 004h,00ch,01ch,0f8h,0f0h,0e0h,003h,000h,000h,005h,001h,085h,002h,006h,007h,007h	; 67ef  ................
	defb 003h,003h,000h,00ch,0ffh,084h,07fh,01fh,007h,001h,00ch,0ffh,087h,0fch,0f0h,080h	; 67ff  ................
	defb 000h,0c0h,000h,000h,005h,080h,085h,040h,060h,0e0h,0e0h,0c0h,006h,000h,084h,0e0h	; 680f  .......@`.......
	defb 0f8h,0fch,0feh,009h,0ffh,009h,000h,005h,080h,083h,0e0h,0f0h,060h,003h,001h,00ch	; 681f  ............`...
	defb 000h,006h,0ffh,08ah,07fh,07fh,03fh,03fh,01fh,01fh,00eh,00ch,008h,000h,007h,0ffh	; 682f  ......??........
	defb 084h,0feh,0feh,0fch,0b8h,005h,000h,083h,0f8h,0fch,00ch,016h,000h,005h,001h,082h	; 683f  ................
	defb 007h,00fh,003h,000h,08ah,007h,01fh,037h,06fh,0dfh,0bfh,0ffh,0ffh,0bfh,0bfh,003h	; 684f  .......7o.......
	defb 0ffh,083h,01fh,03fh,030h,00dh,000h,007h,0ffh,085h,07fh,07fh,03fh,01bh,001h,004h	; 685f  ...?0.......?...
	defb 000h,006h,0ffh,08bh,0feh,0feh,0fch,0fch,0f8h,0f8h,0f0h,030h,010h,000h,00ch,003h	; 686f  ...........0....
	defb 080h,018h,000h,084h,01eh,03fh,03fh,003h,003h,000h,089h,003h,00fh,01bh,037h,06fh	; 687f  .....??.......7o
	defb 05fh,0ffh,0dfh,0dfh,004h,0ffh,003h,000h,086h,0c0h,0f0h,0f8h,0fch,0feh,0feh,007h	; 688f  _...............
	defb 0ffh,00ch,000h,085h,078h,0fch,0fch,0c0h,001h,00fh,000h,008h,0ffh,082h,05fh,00fh	; 689f  ....x........._.
	defb 003h,007h,083h,003h,001h,001h,008h,0ffh,082h,0fah,0f0h,003h,0e0h,084h,080h,000h	; 68af  ................
	defb 000h,080h,017h,000h,086h,020h,070h,0d8h,0f8h,0f8h,070h,00ah,000h,086h,004h,00eh	; 68bf  ..... p...p.....
	defb 01bh,01fh,01fh,00eh,005h,000h,004h,078h,001h,038h,012h,000h,086h,004h,00eh,01bh	; 68cf  .......x.8......
	defb 01fh,01fh,00eh,00ah,000h,086h,020h,070h,0d8h,0f8h,0f8h,070h,003h,000h,004h,00fh	; 68df  ...... p...p....
	defb 001h,00eh,02dh,000h,083h,003h,001h,001h,00eh,000h,085h,080h,080h,0a0h,0c0h,020h	; 68ef  ..-............
	defb 009h,000h,088h,003h,007h,001h,000h,000h,001h,000h,001h,008h,000h,087h,080h,0c0h	; 68ff  ................
	defb 0e0h,0e0h,060h,060h,0c0h,008h,000h,086h,007h,01fh,037h,07fh,03fh,00ch,00ah,000h	; 690f  ..``......7.?...
	defb 001h,080h,003h,0e0h,087h,0f0h,070h,030h,018h,01ch,010h,010h,004h,000h,089h,030h	; 691f  ......p0.......0
	defb 038h,03ch,03fh,01fh,03fh,02fh,027h,003h,00ah,000h,086h,080h,008h,088h,0feh,0f0h	; 692f  8<?.?/'.........
	defb 080h,00bh,000h,085h,001h,001h,005h,003h,004h,00ah,000h,083h,0c0h,080h,080h,00ch	; 693f  ................
	defb 000h,087h,001h,003h,007h,007h,006h,006h,003h,009h,000h,088h,0c0h,0e0h,080h,000h	; 694f  ................
	defb 000h,080h,000h,080h,007h,000h,001h,001h,003h,007h,087h,00fh,00eh,00ch,018h,038h	; 695f  ...............8
	defb 008h,008h,005h,000h,086h,0e0h,0f8h,0ech,0feh,0fch,030h,00ch,000h,086h,001h,080h	; 696f  ..........0.....
	defb 081h,07fh,00fh,001h,007h,000h,089h,00ch,01ch,03ch,0fch,0f8h,0fch,0f4h,0e4h,0c0h	; 697f  .........<......
	defb 006h,000h,082h,007h,007h,00dh,000h,001h,07fh,003h,0ffh,00ch,000h,001h,0feh,003h	; 698f  ................
	defb 0ffh,00dh,000h,082h,0e0h,0e0h,010h,000h,087h,0c0h,0f0h,0f8h,0fch,0fch,0feh,0feh	; 699f  ................
	defb 006h,0ffh,007h,000h,089h,00ch,01ch,03ch,0f8h,0f8h,0f0h,0c0h,000h,080h,00bh,0ffh	; 69af  .......<........
	defb 085h,0feh,0fch,0fch,038h,008h,006h,080h,084h,0b8h,0f8h,0f0h,0e0h,00dh,000h,089h	; 69bf  ....8...........
	defb 030h,038h,03ch,01fh,01fh,00fh,003h,000h,001h,003h,000h,088h,003h,00fh,01bh,037h	; 69cf  08<............7
	defb 02fh,07fh,05fh,0dfh,005h,0ffh,006h,001h,084h,01dh,01fh,00fh,007h,006h,000h,00bh	; 69df  /._.............
	defb 0ffh,085h,07fh,03fh,03fh,01ch,010h,006h,000h,088h,006h,000h,020h,013h,029h,001h	; 69ef  ...??....... .).
	defb 009h,006h,008h,000h,088h,060h,000h,004h,0c8h,094h,080h,090h,060h,004h,000h,085h	; 69ff  .....`......`...
	defb 003h,00fh,01fh,03fh,03fh,009h,07fh,087h,000h,000h,0c0h,0f0h,0f8h,0fch,0fch,009h	; 6a0f  ...??...........
	defb 0feh,008h,000h,088h,006h,00ch,020h,013h,029h,011h,029h,006h,008h,000h,08fh,060h	; 6a1f  ...... .).)....`
	defb 030h,004h,0c8h,094h,088h,094h,060h,001h,001h,003h,00dh,01eh,03fh,03fh,003h,07fh	; 6a2f  0.....`.....??..
	defb 003h,0feh,084h,0fch,0f0h,060h,07fh,00bh,0ffh,081h,03fh,006h,000h,085h,003h,00fh	; 6a3f  .....`....?.....
	defb 03fh,07fh,07fh,008h,0ffh,003h,000h,085h,0c0h,0f0h,0fch,0feh,0feh,008h,0ffh,081h	; 6a4f  ?...............
	defb 0feh,00bh,0ffh,081h,0fch,003h,000h,087h,080h,080h,0c0h,0b0h,078h,0fch,0fch,003h	; 6a5f  ............x...
	defb 0feh,003h,07fh,083h,03fh,00fh,006h,008h,000h,086h,003h,00fh,038h,00ch,007h,003h	; 6a6f  ....?.......8...
	defb 00ah,000h,086h,0c0h,0f0h,01ch,030h,0e0h,0c0h,007h,000h,08bh,004h,004h,0cch,0dfh	; 6a7f  ......0.........
	defb 07fh,03fh,07fh,0ffh,03fh,00dh,010h,007h,000h,089h,040h,0c0h,080h,080h,0c0h,0e0h	; 6a8f  .?..?.....@.....
	defb 0f0h,080h,080h,00bh,000h,085h,01fh,0ffh,07fh,03fh,003h,00bh,000h,085h,0c0h,0f0h	; 6a9f  .........?......
	defb 0ffh,0feh,0f0h,00ch,000h,084h,00fh,03fh,01fh,007h,00dh,000h,083h,0f0h,0fch,0c0h	; 6aaf  .......?........
	defb 00dh,000h,083h,007h,00fh,007h,00dh,000h,083h,080h,0f0h,000h,00ch,0ffh,004h,000h	; 6abf  ................
	defb 00ch,0ffh,004h,000h,006h,000h,084h,003h,00fh,01fh,01fh,00ch,000h,084h,0c0h,0f0h	; 6acf  ................
	defb 0f8h,0f8h,006h,000h,000h,080h,05fh,004h,000h,086h,00fh,01fh,01bh,01dh,01ch,00fh	; 6adf  ......_.........
	defb 00ah,000h,086h,0f0h,0f8h,0dch,0beh,07ch,0f0h,006h,000h,00bh,000h,084h,003h,007h	; 6aef  .......|........
	defb 007h,003h,00ch,000h,085h,0c0h,0c0h,0c0h,080h,000h,0a0h,000h,038h,03ch,00fh,00fh	; 6aff  ............8<..
	defb 006h,004h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0feh,0ffh,0ffh	; 6b0f  ................
	defb 01fh,00fh,007h,000h,000h,000h,000h,000h,000h,000h,000h,0a0h,000h,000h,000h,080h	; 6b1f  ................
	defb 0c1h,0c3h,0e7h,0efh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,080h	; 6b2f  ................
	defb 080h,080h,080h,080h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,041h,0efh	; 6b3f  ..............A.
	defb 093h,000h,041h,0eeh,0a1h,095h,0a2h,000h,041h,0eeh,00fh,00fh,00fh,0eeh,098h,098h	; 6b4f  ..A.....A.......
	defb 0a3h,000h,061h,0eeh,00fh,00fh,00fh,0edh,099h,09ah,09ah,09bh,000h,081h,0edh,00fh	; 6b5f  ..a.............
	defb 00fh,00fh,00fh,0ech,0a4h,09dh,09dh,09dh,09dh,0a5h,000h,0a1h,0ech,00fh,00fh,00fh	; 6b6f  ................
	defb 00fh,00fh,00fh,0eah,0a8h,0aah,09fh,09fh,09fh,09fh,09fh,0abh,0a7h,000h,0c1h,0eah	; 6b7f  ................
	defb 00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,0e9h,070h,082h,06ch,06ch,06ch,06ch	; 6b8f  ..........p.llll
	defb 06ch,06ch,083h,071h,000h,0e1h,0e9h,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh	; 6b9f  ll.q............
	defb 00fh,0e8h,0e7h,072h,073h,084h,08bh,06dh,06dh,06dh,06dh,06dh,06dh,08eh,086h,075h	; 6baf  ...rs..mmmmmm..u
	defb 000h,022h,0e7h,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh	; 6bbf  ."..............
	defb 0e6h,072h,073h,084h,090h,06eh,06eh,06eh,06eh,06eh,06eh,06eh,091h,004h,074h,078h	; 6bcf  .rs..nnnnnnn..tx
	defb 0e5h,079h,07ah,08ah,085h,08ch,06fh,06fh,06fh,06fh,06fh,06fh,06fh,08dh,06fh,07bh	; 6bdf  .yz...ooooooo.o{
	defb 07ch,07dh,000h,042h,0e6h,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh	; 6bef  |}.B............
	defb 00fh,00fh,00fh,00fh,0e5h,072h,073h,084h,090h,06eh,06eh,06eh,06eh,06eh,06eh,06eh	; 6bff  .....rs..nnnnnnn
	defb 06eh,06eh,092h,086h,075h,00fh,0e4h,079h,07ah,08ah,085h,08ch,06fh,06fh,06fh,06fh	; 6c0f  nn..u..yz...oooo
	defb 06fh,06fh,06fh,06fh,06fh,08ch,087h,07eh,07fh,000h,062h,0e5h,00fh,00fh,00fh,00fh	; 6c1f  ooooo..~..b.....
	defb 00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,0e4h,072h,073h,084h	; 6c2f  .............rs.
	defb 090h,06eh,06eh,06eh,06eh,06eh,06eh,06eh,06eh,06eh,06eh,091h,004h,074h,078h,0e3h	; 6c3f  .nnnnnnnnnn..tx.
	defb 079h,07ah,08ah,085h,08ch,06fh,06fh,06fh,06fh,06fh,06fh,06fh,06fh,06fh,06fh,08dh	; 6c4f  yz...oooooooooo.
	defb 06fh,07bh,07ch,07dh,000h,082h,0e4h,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh	; 6c5f  o{|}............
	defb 00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,0e3h,072h,073h,084h,090h,06eh,06eh	; 6c6f  ..........rs..nn
	defb 06eh,06eh,06eh,06eh,06eh,06eh,06eh,06eh,06eh,06eh,092h,086h,075h,00fh,0e2h,079h	; 6c7f  nnnnnnnnnn..u..y
	defb 07ah,08ah,085h,08ch,06fh,06fh,06fh,06fh,06fh,06fh,06fh,06fh,06fh,06fh,06fh,06fh	; 6c8f  z...oooooooooooo
	defb 08ch,087h,07eh,07fh,000h,0a2h,0e3h,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh	; 6c9f  ..~.............
	defb 00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,0e2h,072h,073h,084h,090h,06eh	; 6caf  ...........rs..n
	defb 06eh,06eh,06eh,06eh,06eh,06eh,06eh,06eh,06eh,06eh,06eh,06eh,091h,004h,074h,078h	; 6cbf  nnnnnnnnnnnn..tx
	defb 000h,0c2h,0e2h,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh	; 6ccf  ................
	defb 00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,000h,000h,041h,0f0h,093h,000h,041h,0efh	; 6cdf  ..........A...A.
	defb 094h,095h,096h,000h,041h,0efh,00fh,00fh,00fh,0efh,097h,098h,098h,000h,061h,0efh	; 6cef  ....A.........a.
	defb 00fh,00fh,00fh,0efh,099h,09ah,09ah,09bh,000h,081h,0efh,00fh,00fh,00fh,00fh,0eeh	; 6cff  ................
	defb 09ch,09dh,09dh,09dh,09dh,09eh,000h,0a1h,0eeh,00fh,00fh,00fh,00fh,00fh,00fh,0edh	; 6d0f  ................
	defb 0a6h,0aah,09fh,09fh,09fh,09fh,09fh,0abh,0a7h,000h,0c1h,0edh,00fh,00fh,00fh,00fh	; 6d1f  ................
	defb 00fh,00fh,00fh,00fh,00fh,0edh,070h,082h,06ch,06ch,06ch,06ch,06ch,06ch,083h,077h	; 6d2f  ......p.llllll.w
	defb 000h,0e1h,0edh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,0edh,0ech,076h	; 6d3f  ...............v
	defb 089h,088h,06dh,06dh,06dh,06dh,06dh,06dh,06dh,08eh,086h,075h,000h,022h,0ech,00fh	; 6d4f  ..mmmmmmm..u."..
	defb 00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,0ech,076h,089h,08fh	; 6d5f  .............v..
	defb 06eh,06eh,06eh,06eh,06eh,06eh,06eh,091h,004h,074h,078h,0ebh,080h,081h,093h,085h	; 6d6f  nnnnnnn..tx.....
	defb 06fh,06fh,06fh,06fh,06fh,06fh,06fh,08dh,06fh,07bh,07ch,07dh,000h,042h,0ech,00fh	; 6d7f  ooooooo.o{|}.B..
	defb 00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,0ebh,072h,073h	; 6d8f  ..............rs
	defb 084h,090h,06eh,06eh,06eh,06eh,06eh,06eh,06eh,06eh,091h,004h,074h,078h,0eah,079h	; 6d9f  ..nnnnnnnn..tx.y
	defb 07ah,08ah,085h,08ch,06fh,06fh,06fh,06fh,06fh,06fh,06fh,06fh,08dh,06fh,07bh,07ch	; 6daf  z...oooooooo.o{|
	defb 07dh,000h,062h,0ebh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh	; 6dbf  }.b.............
	defb 00fh,00fh,00fh,00fh,0eah,00fh,076h,089h,08fh,06eh,06eh,06eh,06eh,06eh,06eh,06eh	; 6dcf  ......v..nnnnnnn
	defb 06eh,06eh,06eh,091h,004h,074h,078h,0eah,080h,081h,093h,08dh,06fh,06fh,06fh,06fh	; 6ddf  nnn..tx.....oooo
	defb 06fh,06fh,06fh,06fh,06fh,06fh,08dh,06fh,07bh,07ch,07dh,000h,082h,0ebh,00fh,00fh	; 6def  oooooo.o{|}.....
	defb 00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,0eah	; 6dff  ................
	defb 072h,073h,084h,090h,06eh,06eh,06eh,06eh,06eh,06eh,06eh,06eh,06eh,06eh,06eh,091h	; 6e0f  rs..nnnnnnnnnnn.
	defb 004h,074h,078h,0e9h,079h,07ah,08ah,085h,08ch,06fh,06fh,06fh,06fh,06fh,06fh,06fh	; 6e1f  .tx.yz...ooooooo
	defb 06fh,06fh,06fh,06fh,08dh,06fh,07bh,07ch,07dh,000h,0a2h,0eah,00fh,00fh,00fh,00fh	; 6e2f  oooo.o{|}.......
	defb 00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,0e9h	; 6e3f  ................
	defb 00fh,076h,089h,08fh,06eh,06eh,06eh,06eh,06eh,06eh,06eh,06eh,06eh,06eh,06eh,06eh	; 6e4f  .v..nnnnnnnnnnnn
	defb 06eh,091h,004h,077h,078h,000h,0c2h,0eah,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh	; 6e5f  n..wx...........
	defb 00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,000h,000h,041h,0efh	; 6e6f  ..............A.
	defb 0afh,0b0h,000h,041h,0efh,094h,0a2h,000h,041h,0efh,00fh,00fh,0efh,0bfh,0c0h,000h	; 6e7f  ...A....A.......
	defb 061h,0efh,00fh,00fh,0efh,0b7h,0b8h,000h,081h,0efh,00fh,00fh,0efh,0bch,0bdh,000h	; 6e8f  a...............
	defb 0a1h,0efh,00fh,00fh,0efh,0c1h,0c2h,000h,0c1h,0efh,00fh,00fh,0eeh,094h,095h,095h	; 6e9f  ................
	defb 096h,000h,0e1h,0eeh,00fh,00fh,00fh,00fh,0ffh,0eeh,097h,098h,098h,099h,000h,022h	; 6eaf  ..............."
	defb 0eeh,00fh,00fh,00fh,00fh,0eeh,09ah,098h,098h,09bh,0eeh,0abh,0aah,0aah,0ach,000h	; 6ebf  ................
	defb 042h,0eeh,00fh,00fh,00fh,00fh,0edh,09ch,09dh,098h,098h,09eh,09fh,0edh,0a3h,0a4h	; 6ecf  B...............
	defb 0a1h,0a1h,0a5h,0a6h,000h,062h,0edh,00fh,00fh,00fh,00fh,00fh,00fh,0edh,09ah,098h	; 6edf  .....b..........
	defb 098h,098h,098h,09bh,0edh,0abh,0a1h,0a8h,0a8h,0a1h,0ach,000h,082h,0edh,00fh,00fh	; 6eef  ................
	defb 00fh,00fh,00fh,00fh,0ech,09ch,09dh,098h,098h,098h,098h,09eh,09fh,0ech,0a3h,0a4h	; 6eff  ................
	defb 0a8h,0a9h,0a9h,0a9h,0a5h,0a6h,000h,0a2h,0ech,00fh,00fh,00fh,00fh,00fh,00fh,00fh	; 6f0f  ................
	defb 00fh,0ech,09ah,098h,098h,098h,098h,098h,098h,09bh,000h,0c2h,0ech,00fh,00fh,00fh	; 6f1f  ................
	defb 00fh,00fh,00fh,00fh,00fh,000h,000h,041h,0efh,0b2h,000h,041h,0eeh,0b4h,00fh,000h	; 6f2f  .......A...A....
	defb 041h,0eeh,00fh,0edh,0bfh,0b6h,000h,061h,0edh,00fh,00fh,0edh,0bah,0bbh,000h,081h	; 6f3f  A......a........
	defb 0edh,00fh,00fh,0ech,0beh,0beh,000h,0a1h,0ech,00fh,00fh,0ebh,0c1h,0c3h,0c2h,000h	; 6f4f  ................
	defb 0c1h,0ebh,00fh,00fh,00fh,0e9h,094h,095h,095h,095h,096h,000h,0e1h,0e9h,00fh,00fh	; 6f5f  ................
	defb 00fh,00fh,00fh,0ffh,0e8h,097h,098h,098h,098h,099h,000h,022h,0e8h,00fh,00fh,00fh	; 6f6f  ..........."....
	defb 00fh,00fh,0e7h,09ah,098h,098h,098h,09bh,0e7h,0abh,0aah,0aah,0aah,0ach,000h,042h	; 6f7f  ...............B
	defb 0e7h,00fh,00fh,00fh,00fh,00fh,0e6h,09ah,098h,098h,098h,09eh,09fh,0e6h,0a0h,0a1h	; 6f8f  ................
	defb 0a1h,0a1h,0a5h,0a6h,000h,062h,0e6h,00fh,00fh,00fh,00fh,00fh,00fh,0e5h,09ah,098h	; 6f9f  .....b..........
	defb 098h,098h,098h,09bh,00fh,0e5h,0a0h,0a1h,0a8h,0a8h,0a1h,0a2h,000h,082h,0e5h,00fh	; 6faf  ................
	defb 00fh,00fh,00fh,00fh,00fh,0e4h,09ah,098h,098h,098h,098h,09eh,09fh,0e4h,0a0h,0a1h	; 6fbf  ................
	defb 0a8h,0a8h,0a1h,0a2h,0a6h,000h,0a2h,0e4h,00fh,00fh,00fh,00fh,00fh,00fh,00fh,0e3h	; 6fcf  ................
	defb 09ah,098h,098h,098h,098h,098h,098h,09bh,00fh,000h,0c2h,0e3h,00fh,00fh,00fh,00fh	; 6fdf  ................
	defb 00fh,00fh,00fh,00fh,000h,000h,041h,0f0h,0b1h,000h,041h,0f0h,00fh,0b3h,000h,041h	; 6fef  ......A...A....A
	defb 0f1h,00fh,0f1h,0b5h,0c0h,000h,061h,0f1h,00fh,00fh,0f1h,0b9h,0bah,000h,081h,0f1h	; 6fff  ......a.........
	defb 00fh,00fh,0f2h,0beh,0beh,000h,0a1h,0f2h,00fh,00fh,0f2h,0c1h,0c3h,0c2h,000h,0c1h	; 700f  ................
	defb 0f2h,00fh,00fh,00fh,0f2h,094h,095h,095h,095h,096h,000h,0e1h,0f2h,00fh,00fh,00fh	; 701f  ................
	defb 00fh,00fh,0ffh,0f3h,097h,098h,098h,098h,099h,000h,022h,0f3h,00fh,00fh,00fh,00fh	; 702f  ..........".....
	defb 00fh,0f4h,09ah,098h,098h,098h,09bh,0f4h,0abh,0aah,0aah,0aah,0ach,000h,042h,0f4h	; 703f  ..............B.
	defb 00fh,00fh,00fh,00fh,00fh,0f4h,09ch,09dh,098h,098h,098h,09eh,0f4h,0a3h,0a4h,0a1h	; 704f  ................
	defb 0a1h,0a1h,0a2h,000h,062h,0f4h,00fh,00fh,00fh,00fh,00fh,00fh,0f4h,00fh,09ah,098h	; 705f  ....b...........
	defb 098h,098h,098h,09bh,0f5h,0a0h,0a1h,0a8h,0a8h,0a1h,0a2h,000h,082h,0f5h,00fh,00fh	; 706f  ................
	defb 00fh,00fh,00fh,00fh,0f5h,09ch,09dh,098h,098h,098h,098h,09eh,0f5h,0a3h,0a4h,0a8h	; 707f  ................
	defb 0a9h,0a8h,0a1h,0a2h,000h,0a2h,0f5h,00fh,00fh,00fh,00fh,00fh,00fh,00fh,0f5h,00fh	; 708f  ................
	defb 09ah,098h,098h,098h,098h,098h,098h,09bh,000h,0c2h,0f6h,00fh,00fh,00fh,00fh,00fh	; 709f  ................
	defb 00fh,00fh,00fh,000h,000h,000h,041h,0efh,0c6h,000h,041h,0efh,0c7h,000h,041h,0efh	; 70af  ......A...A...A.
	defb 00fh,0efh,0c9h,000h,061h,0efh,00fh,0eeh,0ceh,000h,081h,0edh,0c8h,0cah,0edh,0cfh	; 70bf  ....a...........
	defb 0cbh,000h,081h,0edh,00fh,00fh,0edh,0cch,00fh,0ech,0a1h,0cdh,000h,0a1h,0edh,00fh	; 70cf  ................
	defb 0ech,00fh,00fh,0ech,003h,0adh,0ebh,0b5h,0b1h,000h,0e1h,0ech,00fh,00fh,0ebh,0aeh	; 70df  ................
	defb 0aeh,0ebh,003h,003h,0eah,07fh,0b0h,000h,000h,002h,0ebh,00fh,00fh,0ebh,00fh,00fh	; 70ef  ................
	defb 0e9h,0afh,003h,003h,0e9h,0afh,003h,003h,0e8h,07fh,0b2h,000h,000h,042h,0e9h,00fh	; 70ff  .............B..
	defb 00fh,00fh,0e9h,00fh,00fh,00fh,0e8h,00fh,00fh,0e5h,003h,003h,003h,0e5h,003h,003h	; 710f  ................
	defb 003h,000h,0a2h,0e5h,00fh,00fh,00fh,0e5h,00fh,00fh,00fh,000h,000h,000h,041h,0f0h	; 711f  ..............A.
	defb 0c6h,000h,041h,0f0h,0c8h,000h,041h,0f0h,00fh,0f1h,0c9h,000h,061h,0f1h,00fh,0f1h	; 712f  ..A...A.....a...
	defb 0ceh,000h,081h,0f1h,0c8h,0cah,0f1h,0cfh,0cbh,000h,081h,0f1h,00fh,00fh,0f1h,00fh	; 713f  ................
	defb 0cch,0f1h,0a1h,0cdh,000h,0a1h,0f2h,00fh,0f1h,00fh,00fh,0f2h,0afh,003h,0f2h,0b2h	; 714f  ................
	defb 000h,0e1h,0f2h,00fh,00fh,0f2h,00fh,0aeh,0aeh,0f3h,003h,003h,0f2h,07fh,0b0h,000h	; 715f  ................
	defb 000h,002h,0f3h,00fh,00fh,0f3h,00fh,00fh,0f2h,00fh,0afh,003h,003h,0f3h,0afh,003h	; 716f  ................
	defb 003h,0f2h,07fh,0b2h,000h,000h,042h,0f3h,00fh,00fh,00fh,0f3h,00fh,00fh,00fh,0f2h	; 717f  ......B.........
	defb 00fh,00fh,0f8h,003h,003h,003h,0f8h,003h,003h,003h,000h,0a2h,0f8h,00fh,00fh,00fh	; 718f  ................
	defb 0f8h,00fh,00fh,00fh,000h,0ach,071h,0e9h,071h,026h,072h,05bh,072h,090h,072h,0b8h	; 719f  ......q.q&r[r.r.	DISCO: datos distintos del cartucho (datos arbol_de_decorados) (desde 0x71A4, 2 bytes)
	defb 072h,0d0h,072h,0f1h,072h,00fh,00fh,051h,00eh,072h,00dh,093h,00bh,0b5h,00ah,0d6h	; 71af  r.r.r..Q.r......
	defb 009h,0f7h,008h,018h,006h,03ah,005h,05bh,003h,07dh,002h,09eh,001h,0bfh,000h,051h	; 71bf  .....:.[.}.....Q
	defb 039h,00fh,010h,011h,012h,013h,014h,015h,0ffh,060h,000h,000h,000h,0f3h,0f4h,0f3h	; 71cf  9........`......
	defb 0f7h,0f5h,0f6h,0f4h,0f3h,0f7h,0f5h,0f6h,000h,000h,009h,073h,031h,073h,049h,073h	; 71df  ...........s1sIs
	defb 06ah,073h,00fh,00fh,040h,00eh,060h,00dh,080h,00bh,0a0h,00ah,0c0h,009h,0e0h,008h	; 71ef  js..@.`.........
	defb 000h,006h,020h,005h,040h,003h,060h,002h,080h,001h,0a0h,000h,048h,039h,015h,014h	; 71ff  .. .@.`.....H9..
	defb 013h,012h,052h,010h,00fh,0ffh,050h,0f3h,0f5h,0f6h,0f4h,0f5h,0f7h,0f6h,0f4h,0f4h	; 720f  ..R...P.........
	defb 0f3h,0f5h,0f6h,0f4h,0f5h,0f6h,000h,082h,073h,0a3h,073h,0c4h,073h,0e2h,073h,004h	; 721f  ........s.s.s.s.
	defb 00dh,053h,00ch,074h,00ah,096h,009h,0b7h,007h,0d9h,006h,0fah,005h,01bh,003h,03dh	; 722f  .S.t...........=
	defb 000h,051h,039h,039h,03ch,0feh,072h,039h,037h,038h,0ffh,060h,000h,000h,000h,000h	; 723f  .Q99<.r978.`....
	defb 0f8h,0fch,0f9h,0fbh,0fch,0f9h,0f9h,0f9h,0fbh,0fah,000h,000h,0ffh,073h,020h,074h	; 724f  .............s t
	defb 041h,074h,05fh,074h,004h,00dh,040h,00ch,060h,00ah,080h,009h,0a0h,007h,0c0h,006h	; 725f  At_t..@.`.......
	defb 0e0h,005h,000h,003h,020h,000h,04dh,039h,07dh,07ah,0feh,06ch,039h,079h,078h,0ffh	; 726f  .... .M9}z.l9yx.
	defb 050h,000h,000h,000h,0f8h,0fbh,0f9h,0fch,0fbh,0f9h,0fbh,0fch,0fah,000h,000h,000h	; 727f  P...............
	defb 000h,021h,0f8h,013h,015h,012h,012h,012h,014h,014h,014h,0f5h,016h,017h,018h,019h	; 728f  .!..............
	defb 019h,01ah,01bh,01ch,01ch,01ch,01ch,0f7h,01dh,01eh,01fh,01fh,01fh,020h,021h,022h	; 729f  ............. !"
	defb 023h,0fah,00fh,024h,025h,026h,026h,026h,000h,021h,0fah,015h,0f5h,027h,028h,029h	; 72af  #..$%&&&.!...'()
	defb 029h,019h,02ah,0f7h,02bh,02bh,01eh,01fh,028h,029h,019h,02dh,0fah,02eh,026h,026h	; 72bf  ).*.++..().-..&&
	defb 000h,021h,0f8h,015h,015h,015h,012h,012h,012h,0f5h,016h,017h,018h,019h,019h,02fh	; 72cf  .!............./
	defb 01bh,01ch,022h,022h,0f7h,01dh,01eh,01fh,01fh,01fh,020h,021h,022h,0fah,00fh,024h	; 72df  ..""...... !"..$
	defb 025h,000h,021h,0fah,012h,0f5h,027h,028h,029h,029h,019h,02dh,0f7h,02bh,02bh,01eh	; 72ef  %.!...'()).-.++.
	defb 01fh,02ch,029h,019h,02dh,0fah,02eh,026h,026h,000h,021h,0e0h,014h,014h,014h,012h	; 72ff  .,).-..&&.!.....
	defb 012h,012h,015h,013h,0e0h,05dh,05dh,05dh,05dh,05ch,05bh,05ah,05ah,059h,058h,057h	; 730f  .....]]]]\[ZZYXW
	defb 0e0h,064h,063h,062h,061h,060h,060h,060h,05fh,05eh,0e0h,067h,067h,067h,066h,065h	; 731f  .dcba```_^.gggfe
	defb 00fh,000h,021h,0e5h,014h,0e5h,06bh,05ah,06ah,06ah,069h,068h,0e1h,06eh,05ah,06ah	; 732f  ..!...kZjjih.nZj
	defb 069h,060h,05fh,06ch,06ch,0e3h,067h,067h,06fh,000h,021h,0e2h,012h,012h,012h,015h	; 733f  i`_ll.ggo.!.....
	defb 015h,015h,0e1h,063h,063h,05dh,05ch,070h,05ah,05ah,059h,058h,057h,0e1h,063h,062h	; 734f  ...cc]\pZZYXW.cb
	defb 061h,060h,060h,060h,05fh,05eh,0e3h,066h,065h,00fh,000h,021h,0e5h,012h,0e5h,06eh	; 735f  a```_^.fe..!...n
	defb 05ah,06ah,06ah,069h,068h,0e1h,06eh,05ah,06ah,06dh,060h,05fh,06ch,06ch,0e3h,067h	; 736f  Zjjih.nZjm`_ll.g
	defb 067h,06fh,000h,061h,0f3h,049h,043h,036h,0f5h,037h,048h,0f6h,03bh,042h,036h,0f8h	; 737f  go.a.IC6.7H..B6.
	defb 037h,038h,0f8h,00fh,00fh,054h,0fah,050h,047h,004h,0fbh,042h,048h,004h,004h,004h	; 738f  78...T.PG..BH...
	defb 0feh,042h,043h,000h,061h,0f3h,00fh,045h,004h,0f6h,038h,0f6h,04ah,04ch,004h,0f7h	; 739f  .BC.a..E..8.JL..
	defb 037h,044h,038h,0fah,040h,041h,0fah,00fh,042h,043h,0fbh,00fh,051h,0fdh,044h,045h	; 73af  7D8.@A..BC..Q.DE
	defb 004h,0feh,046h,04dh,000h,061h,0f4h,04fh,0f5h,040h,03dh,0f6h,00fh,035h,04dh,0f7h	; 73bf  ..FM.a.O.@=..5M.
	defb 04bh,04eh,004h,0f9h,04ah,04bh,0ffh,0fch,00fh,040h,041h,0fdh,00fh,042h,052h,0feh	; 73cf  KN..JK...@A..BR.
	defb 04eh,053h,000h,061h,0f4h,03fh,036h,0f5h,046h,03ah,0f8h,036h,0f7h,00fh,037h,050h	; 73df  NS.a.?6.F:.6..7P
	defb 0f8h,04fh,055h,045h,004h,0fah,046h,04ch,049h,0ffh,0ffh,043h,0feh,00fh,00fh,000h	; 73ef  .OUE..FLI..C....
	defb 061h,0eah,077h,084h,08ah,0e9h,089h,078h,0e7h,077h,083h,07ch,0e6h,079h,078h,0e5h	; 73ff  a.w....x.w.|.yx.
	defb 06ah,00fh,00fh,0e3h,004h,05dh,066h,0e0h,004h,004h,004h,05eh,058h,0e0h,059h,058h	; 740f  j....]f....^X.YX
	defb 000h,061h,0eah,004h,086h,00fh,0e9h,079h,0e7h,004h,08dh,08bh,0e6h,079h,085h,078h	; 741f  .a.....y.....y.x
	defb 0e4h,057h,056h,0e3h,059h,058h,00fh,0e3h,067h,00fh,0e0h,004h,05bh,05ah,0e0h,063h	; 742f  .WV.YX..g...[Z.c
	defb 05ch,000h,061h,0ebh,090h,0e9h,07eh,081h,0e7h,08eh,076h,00fh,0e6h,004h,08fh,08ch	; 743f  \.a...~...v.....
	defb 0e5h,061h,060h,0ffh,0e1h,057h,056h,00fh,0e0h,068h,058h,00fh,0e0h,069h,064h,000h	; 744f  .a`..WV..hX..id.
	defb 061h,0eah,077h,080h,0e9h,07bh,087h,0e7h,077h,0e6h,091h,078h,00fh,0e4h,004h,05bh	; 745f  a.w..{..w..x...[
	defb 06bh,065h,0e3h,05fh,062h,05ch,0ffh,0e0h,059h,0e0h,00fh,00fh,000h	; 746f  ke._b\..Y....

; ======================================================================
; CODIGO 0x747c..0x74c2  (70 bytes)
; ======================================================================


DIBUJA_LA_META:		; En los ultimos 100 metros, cada 32 dibuja un trozo mas de la llegada
	ld hl,(0e0e5h)		;747c   ; Solo con la centena a cero, o sea en los ultimos cien metros
	ld a,h			;747f
	or a			;7480
	ret nz			;7481
	ld a,l			;7482
	and 01fh		;7483   ; Y solo en los multiplos de 32
	ret nz			;7485
	ld a,l			;7486
	rlca			;7487   ; Las tres rotaciones y el doble convierten 0x00/0x20/0x40/0x60/0x80 en 0, 2, 4, 6 y 8: la palabra de la tabla que toca
	rlca			;7488
	rlca			;7489
	add a,a			;748a   ; el `add a,a` remata el por 16
	ld hl,074c2h		;748b
	call SUMA_A_HL		;748e   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld e,(hl)			;7491
	inc hl			;7492
	ld d,(hl)			;7493
	ex de,hl			;7494
	ld a,(hl)			;7495
	and 0f0h		;7496   ; el nibble alto es el caracter
	ld c,a			;7498
	ld a,(hl)			;7499
	inc hl			;749a
	and 003h		;749b   ; y los dos bits bajos, el tercio
	add a,078h		;749d
	ld d,a			;749f
	ld a,c			;74a0
META_FILA:
	ld b,(hl)			;74a1
	inc hl			;74a2
	ld a,020h		;74a3   ; La misma cuenta que el interprete de bloques: 32 casillas por fila y el cierre 0xE0 de desplazamiento
	add a,c			;74a5
	ld c,a			;74a6
	jr nc,META_APUNTA		;74a7
	inc d			;74a9
META_APUNTA:
	ld a,c			;74aa
	add a,b			;74ab
	sub 0e0h		;74ac
	ld e,a			;74ae
	call APUNTA_VRAM		;74af
META_CASILLA:
	ld a,(hl)			;74b2
	or a			;74b3   ; El 0x00 cierra el bloque, igual que en DIBUJA_BLOQUE
	ret z			;74b4
	cp 0e0h		;74b5
	jr nc,META_FILA		;74b7
	inc hl			;74b9
	add a,040h		;74ba   ; Igual que el interprete de bloques, pero con las casillas corridas 0x40
	exx			;74bc
	out (c),a		;74bd
	exx			;74bf
	jr META_CASILLA		;74c0

; ----------------------------------------------------------------------
; DATOS punteros_de_la_meta: Cinco punteros, uno por cada tramo de 32 metros
;   del final. Cierra clavada en 0x74CC, que es el primero de ellos (con sus
;   punteros recolocados)
;   0x74c2..0x74cc  (10 bytes)
DATA_punteros_de_la_meta:
	defb 007h,075h,0e4h,074h,0d6h,074h,0d1h,074h,0cch,074h	; 74c2  .u.t.t.t.t

; ----------------------------------------------------------------------
; DATOS bloques_de_la_meta: Los cinco bloques que va dibujando 0x747C
;   0x74cc..0x7552  (134 bytes)
DATA_bloques_de_la_meta:
	defb 021h,0efh,090h,091h,000h,021h,0efh,092h,093h,000h,001h,0efh,0afh,0eeh,094h,096h	; 74cc  !....!..........
	defb 096h,098h,0eeh,095h,097h,097h,09ah,000h,0e0h,0efh,0afh,0efh,0b1h,0b2h,0edh,09dh	; 74dc  ................
	defb 09bh,09ch,09ch,09ch,09bh,0edh,0c8h,09eh,0a4h,0a6h,0a8h,0a1h,0edh,0c8h,09fh,0a5h	; 74ec  ................
	defb 0a7h,0a9h,0c9h,0edh,0a3h,0a0h,0a0h,0a0h,0adh,0a0h,000h,0c0h,0efh,071h,0efh,0b0h	; 74fc  .............q..
	defb 0efh,0b1h,0b2h,0ebh,09dh,09dh,09bh,09bh,09bh,09ch,09ch,09ch,09ch,09bh,0ebh,0c8h	; 750c  ................
	defb 0c8h,0c9h,0c9h,0c9h,0c9h,0c9h,0a2h,0a2h,0c9h,0ebh,0c8h,0c8h,0c9h,0aah,0c9h,0aah	; 751c  ................
	defb 0c9h,099h,0c9h,0c9h,0ebh,0c8h,0c8h,0c9h,0abh,0c9h,0abh,0c9h,099h,0c9h,0c9h,0ebh	; 752c  ................
	defb 0c8h,0c8h,0c9h,0c9h,0c9h,0c9h,0c9h,0aeh,0c9h,0c9h,0ebh,0a3h,0a3h,0ach,0a0h,0a0h	; 753c  ................
	defb 0ach,0ach,09ah,0a0h,0ach,000h	; 754c

; ======================================================================
; CODIGO 0x7552..0x7696  (324 bytes)
; ======================================================================


SUELTA_EL_PEZ:		; Cuando un agujero llega al paso 7, sale el pez de dentro
	ld hl,0e183h		;7552
	ld a,(hl)			;7555
	and 0e3h		;7556
	ret nz			;7558
	ld de,0e113h		;7559   ; Las tres fichas de obstaculo
	ld b,003h		;755c
PEZ_BUSCA:
	ld a,(de)			;755e
	cp 003h		;755f   ; Solo los tipos 0, 1 y 2, que son los agujeros
	jr nc,PEZ_SIGUIENTE		;7561
	dec de			;7563
	ld a,(de)			;7564
	cp 007h		;7565
	jr z,PEZ_SALE		;7567   ; Y solo en el paso 7
	inc de			;7569
PEZ_SIGUIENTE:
	ld a,006h		;756a
	call SUMA_A_DE		;756c
	djnz PEZ_BUSCA		;756f
	ret			;7571
PEZ_SALE:
	ld (0e181h),de		;7572   ; 0xE181 se queda apuntando al agujero; DE, a su tipo
	inc de			;7576
	ld a,(0e18ah)		;7577
	ld c,a			;757a
	ld a,(0e003h)		;757b   ; Antes de que se cumpla el plazo de 0xE18A el pez sale; despues ya no
	cp c			;757e
	jr nc,PEZ_TARDE		;757f
	ld a,(0e009h)		;7581
	and 00ch		;7584   ; Con izquierda o derecha pulsadas el pez sale mirando alli; sin mando, alterna con 0xE185
	jr z,PEZ_LADO		;7586
	bit 2,a		;7588
	jr PEZ_MONTA		;758a
PEZ_LADO:
	ld a,(0e185h)		;758c
	inc a			;758f
	ld (0e185h),a		;7590
	bit 0,a		;7593
PEZ_MONTA:		; Monta la entrada de atributo del pez. El DIBUJO sale de aqui: 0x90 si mira a un lado y 0x80 si al otro
	ld a,090h		;7595
	set 0,(hl)		;7597
	jr z,PEZ_ALTURA		;7599
	ld a,080h		;759b
	rlc (hl)		;759d
PEZ_ALTURA:
	ld c,a			;759f
	ld hl,0e08ch		;75a0
	ld a,(de)			;75a3
	ld d,c			;75a4
	cp 001h		;75a5
	ld bc,07a66h		;75a7   ; CUIDADO CON ESTE `ld bc,07a66h`: 0x66, 0x64 y 0x92 son las X de los tres saltos -corto, medio y largo-, NO patrones. El patron es el que quedo en D unas instrucciones antes
	jr c,PEZ_SALTO_CORTO		;75aa
	jr z,PEZ_SALTO_MEDIO		;75ac
	ld b,092h		;75ae
PEZ_SALTO_CORTO:
	jr PEZ_GUARDA		;75b0
PEZ_SALTO_MEDIO:
	ld b,064h		;75b2
PEZ_GUARDA:
	ld (hl),c			;75b4   ; C traia el 0x7A del `ld bc`: la Y de salida; B la X del salto y D el patron que quedo antes
	inc hl			;75b5
	ld (hl),b			;75b6
	inc hl			;75b7
	ld (hl),d			;75b8
	ret			;75b9
PEZ_TARDE:		; Ya no da tiempo: se marca el agujero segun su tipo
	xor a			;75ba
	ld (0e192h),a		;75bb   ; El agujero queda marcado en los bits 5-7 de 0xE183 segun su tipo: de ahi saldra la foca
	ld a,(de)			;75be
	cp 001h		;75bf
	jr c,PEZ_TIPO_0		;75c1
	jr z,PEZ_TIPO_1		;75c3
	set 5,(hl)		;75c5
	ret			;75c7
PEZ_TIPO_0:
	set 6,(hl)		;75c8
	ret			;75ca
PEZ_TIPO_1:
	set 7,(hl)		;75cb
	ret			;75cd
MUEVE_EL_PEZ:		; Un paso del pez cada dos fotogramas
	ld a,(0e003h)		;75ce
	rra			;75d1
	ret c			;75d2
PEZ_PASO:		; Lo coloca, lo copia a la VRAM y le lleva el arco del salto
	ld hl,(0e08ch)		;75d3
	ld (0e188h),hl		;75d6   ; 0xE188 es lo que mira MIRA_EL_PEZ para saber si el pinguino lo pisa
	ld hl,0e08ch		;75d9
	ld de,03b3ch		;75dc   ; Sprite 15
	ld bc,00004h		;75df   ; cuatro bytes: el atributo entero del sprite
	call COPIA_A_VRAM		;75e2
	ld de,0e183h		;75e5
	ld a,(de)			;75e8
	and 003h		;75e9   ; los dos bits bajos: la fase del vuelo del pez
	ret z			;75eb
	ld hl,0e08eh		;75ec
	call PEZ_GIRA		;75ef
	ld a,(de)			;75f2
	dec hl			;75f3
	rra			;75f4
	jr c,PEZ_ARCO_SUBE		;75f5
	dec (hl)			;75f7   ; dos pixeles por paso al subir
	dec (hl)			;75f8
	jr PEZ_ARCO		;75f9
PEZ_ARCO_SUBE:
	inc (hl)			;75fb
	inc (hl)			;75fc
PEZ_ARCO:
	push hl			;75fd
	ld hl,0e184h		;75fe   ; 0xE184 cuenta el vuelo: sube hasta el 8, plano hasta el 0x10, cae desde ahi y en el 0x22 se recoge
	inc (hl)			;7601
	ld a,(hl)			;7602
	pop hl			;7603
	dec hl			;7604
	cp 008h		;7605   ; hasta el 8 sube
	jr c,PEZ_SUBE		;7607
	cp 010h		;7609   ; del 8 al 0x10 vuela plano
	ret c			;760b
	jr z,PEZ_CAE		;760c
	cp 022h		;760e
	jr nc,QUITA_EL_PEZ		;7610
	ld c,005h		;7612   ; Cinco por paso al caer, y siete desde el 0x1A
	cp 01ah		;7614
	jr c,PEZ_ARCO_BAJA		;7616
	inc c			;7618
	inc c			;7619
PEZ_ARCO_BAJA:
	ld a,(hl)			;761a
	add a,c			;761b
	ld (hl),a			;761c
	ret			;761d
PEZ_SUBE:
	dec (hl)			;761e
	dec (hl)			;761f
	ret			;7620
PEZ_CAE:		; Al llegar al paso 0x10 del arco le SUMA 8 al byte del patron (0xE08E): el pez cambia al dibujo grande. Con eso y el bit 2 que voltea 0x7630 salen OCHO dibujos, cuatro por lado: 0x80-0x8C mirando a un lado y 0x90-0x9C al otro. Los ocho estan MEDIDOS en la partida grabada (work/sprites_medidos.txt), siempre en el color del atributo 15
	inc hl			;7621
	inc hl			;7622
	ld a,(hl)			;7623
	add a,008h		;7624   ; Ocho arriba en el patron: el dibujo grande
	ld (hl),a			;7626
	ret			;7627
QUITA_EL_PEZ:		; Lo saca de la pantalla poniendole Y=0xE0
	ld (hl),0e0h		;7628
	xor a			;762a   ; Y borra estado y paso (0xE183/0xE184): el agujero queda libre
	ld (de),a			;762b
	inc de			;762c
	ld (de),a			;762d
	jr PEZ_PASO		;762e
PEZ_GIRA:		; Cada 16 fotogramas le da la vuelta al BIT 2 del patron y le deja los dos de abajo a cero: eso es lo que anima al pez. Los tres `srl` mas el `ccf` mas los tres `rla` dejan (patron & 0xF8) | (bit2 invertido) << 2
	ld a,(0e003h)		;7630
	and 00fh		;7633   ; Uno de cada dieciseis fotogramas
	ret nz			;7635
	ld a,(hl)			;7636
	srl a		;7637   ; Tres a la derecha, el acarreo invertido y tres a la izquierda: el bit 2 da la vuelta y los bits 0-1 quedan a cero
	srl a		;7639
	srl a		;763b
	ccf			;763d
	rla			;763e
	rla			;763f
	rla			;7640
	ld (hl),a			;7641
	ret			;7642
AJUSTA_DIFICULTAD:		; De la velocidad y de la fase sale cada cuantos pasos aparece el siguiente obstaculo
	call MANDA_LA_VELOCIDAD		;7643
	ld a,(0e100h)		;7646
	or a			;7649
	rra			;764a
	ld (0e148h),a		;764b   ; 0xE148: la mitad del periodo, que es el ritmo de los sprites de fondo
	ld a,(0e0e6h)		;764e
	and 00ch		;7651
	ld a,02ch		;7653
	jr nz,DIFICULTAD_FASE		;7655
	add a,004h		;7657
DIFICULTAD_FASE:
	ld c,a			;7659
	ld a,(0e0e0h)		;765a
	and 0f0h		;765d   ; De la fase 10 en adelante, cuatro menos; de la 20, otros cuatro
	jr z,DIFICULTAD_VELOCIDAD		;765f
	and 0e0h		;7661
	jr z,DIFICULTAD_RESTA		;7663
	ld a,c			;7665
	sub 004h		;7666
	ld c,a			;7668
DIFICULTAD_RESTA:
	ld a,c			;7669
	sub 004h		;766a
	ld c,a			;766c
DIFICULTAD_VELOCIDAD:
	ld a,(0e100h)		;766d   ; Y lo mismo por tramos de velocidad
	cp 00ch		;7670
	jr c,DIFICULTAD_MENOS_12		;7672
	and 00ch		;7674
	jr z,DIFICULTAD_MENOS_4		;7676
	cp 00ch		;7678
	jr z,DIFICULTAD_MENOS_8		;767a
	ld a,c			;767c
DIFICULTAD_GUARDA:
	ld (0e10eh),a		;767d
	ret			;7680
DIFICULTAD_MENOS_12:
	ld a,c			;7681
	sub 004h		;7682
	ld c,a			;7684
DIFICULTAD_MENOS_8:
	ld a,c			;7685
	sub 004h		;7686
	ld c,a			;7688
DIFICULTAD_MENOS_4:
	ld a,c			;7689
	sub 004h		;768a
	jr DIFICULTAD_GUARDA		;768c

; ----------------------------------------------------------------------
; ----------------------------------------------------------------------
; LA VELOCIDAD
; ----------------------------------------------------------------------
; Los bits 0 y 1 de los mandos son arriba y abajo, y los cuatro
; destinos de la tabla son: no tocar nada, no hace nada; ARRIBA
; ACELERA y ABAJO FRENA; y las dos a la vez, tampoco hace nada.
; En 0xE100 no vive la velocidad sino su PERIODO: los fotogramas
; que pasan entre dos avances. Cuanto mas alto, mas lento. Va de
; 8 -a todo correr- a 0x13, y por eso acelerar es RESTARLE y
; frenar es SUMARLE. Lo confirman sus tres usos: 0x463F recarga
; con el la mitad de un contador descendente, 0x5297 con su
; cuarta parte, y el velocimetro tiene que INVERTIRLO con un cpl
; (0x76E4) para pintar la barra.
; Y no cuestan lo mismo: ganar un escalon lleva doce fotogramas y
; perderlo solo cuatro, o sea que se FRENA TRES VECES MAS RAPIDO
; de lo que se acelera. Cada rutina pone a cero el contador de la
; otra, asi que cambiar de idea empieza la cuenta de nuevo.
; ----------------------------------------------------------------------
MANDA_LA_VELOCIDAD:		; Despacha por arriba/abajo para acelerar o frenar
	ld a,(0e009h)		;768e
	and 003h		;7691
	call DESPACHA		;7693   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)

; ----------------------------------------------------------------------
; DATOS tabla_velocidad: Los CUATRO destinos, del CALL de 0x7693: nada,
;   acelerar, frenar, nada
;   0x7696..0x769e  (8 bytes)
DATA_tabla_velocidad:
	defb 0cch,076h,09eh,076h,0b6h,076h,0cch,076h	; 7696  .v.v.v.v

; ======================================================================
; CODIGO 0x769e..0x7799  (251 bytes)
; ======================================================================


ACELERA:		; Un escalon MENOS de periodo cada doce fotogramas, hasta 8: el tope de velocidad
	ld hl,0e0fdh		;769e
	xor a			;76a1   ; El contador del freno se pone a cero: cambiar de idea empieza la cuenta de nuevo
	ld (hl),a			;76a2
	inc hl			;76a3
	inc hl			;76a4
	ld (hl),a			;76a5
	dec hl			;76a6
	inc (hl)			;76a7
	ld a,(hl)			;76a8
	sub 00ch		;76a9   ; 0x0C fotogramas para subir un escalon de velocidad
	ret nz			;76ab
	ld (hl),a			;76ac
	ld hl,0e100h		;76ad
	ld a,(hl)			;76b0
	cp 009h		;76b1   ; Nunca por debajo de 8, que es todo lo rapido que va el juego
	ret c			;76b3
	dec (hl)			;76b4
	ret			;76b5
FRENA:		; Un escalon MAS cada cuatro fotogramas, hasta 0x13
	ld hl,0e0fdh		;76b6
	xor a			;76b9   ; Y este apaga el del acelerador: cuatro fotogramas contra doce, se frena tres veces mas deprisa
	ld (hl),a			;76ba
	inc hl			;76bb
	ld (hl),a			;76bc
	inc hl			;76bd
	inc (hl)			;76be
	ld a,(hl)			;76bf
	sub 004h		;76c0   ; cuatro fotogramas para bajar un escalon de velocidad
	ret nz			;76c2
	ld (hl),a			;76c3
	ld hl,0e100h		;76c4
	ld a,(hl)			;76c7
	cp 013h		;76c8   ; El tope lento es 0x13
	ret nc			;76ca
	inc (hl)			;76cb   ; y se baja un escalon
NI_UNA_COSA_NI_OTRA:
	ret			;76cc
PINTA_VELOCIMETRO:		; Las seis casillas del velocimetro, en la fila 0
	ld a,(0e140h)		;76cd   ; Cayendose o en el agua, la barra se queda a cero
	ld hl,0e142h		;76d0
	add a,(hl)			;76d3
	ld hl,0e171h		;76d4
	jr nz,VELOCIMETRO_VACIA		;76d7
	ld a,(0e100h)		;76d9
	ld b,a			;76dc
	and 001h		;76dd   ; el bit 0 elige entre las dos medias casillas
	add a,042h		;76df
	ld c,a			;76e1
	ld a,b			;76e2
	rra			;76e3   ; La media vuelta y el `cpl` invierten el periodo -barra larga, periodo corto- y el bit 0 elige la media casilla (0x42/0x43)
	cpl			;76e4
	and 00fh		;76e5   ; los cuatro bits bajos son la longitud de la barra
	sub 006h		;76e7
	jr z,VELOCIMETRO_CASILLA		;76e9
	ld b,a			;76eb
VELOCIMETRO_LLENA:
	ld (hl),042h		;76ec
	inc hl			;76ee
	djnz VELOCIMETRO_LLENA		;76ef
VELOCIMETRO_CASILLA:
	ld (hl),c			;76f1
	inc hl			;76f2
	ld a,l			;76f3
	cp 078h		;76f4   ; Seis casillas
	jr z,VELOCIMETRO_A_VRAM		;76f6
VELOCIMETRO_VACIA:
	ld c,000h		;76f8
	jr VELOCIMETRO_CASILLA		;76fa
VELOCIMETRO_A_VRAM:
	ld hl,0e171h		;76fc
	ld de,03839h		;76ff
	ld bc,00006h		;7702
	jp COPIA_A_VRAM		;7705
LAS_NUBES:		; Las cuatro nubes del cielo. Suben por la pantalla al ritmo de la velocidad, se van abriendo hacia los lados y crecen de patron por el camino: es la perspectiva de acercarse a ellas y pasarles por debajo. Se apagan al llegar arriba (Y=8) y vuelven a salir
	ld a,(0e002h)		;7708   ; En la demo no salen
	bit 6,a		;770b
	ret z			;770d
	ld b,004h		;770e
	ld de,0e0b8h		;7710
	ld hl,0e14ah		;7713
NUBE_NUEVA:
	ld a,(hl)			;7716
	or a			;7717
	ld a,004h		;7718   ; El 4 es el salto de ficha para el `SUMA_A_DE` de abajo: cuatro bytes de atributo por nube
	jr nz,NUBE_SIGUIENTE		;771a
	push hl			;771c
	inc (hl)			;771d
	ld hl,0779bh		;771e   ; Donde empieza cada uno
	ld a,b			;7721   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	add a,a			;7722   ; dos bytes por entrada
	call SUMA_A_HL		;7723
	ld a,(hl)			;7726
	ld (de),a			;7727
	inc hl			;7728
	inc de			;7729
	ld a,(hl)			;772a
	ld (de),a			;772b
	inc de			;772c
	ld a,0e0h		;772d   ; El patron de arranque es el 0xE0 y el color el blanco 0x0F
	ld (de),a			;772f
	inc de			;7730
	ld a,00fh		;7731
	ld (de),a			;7733
	ld a,001h		;7734   ; y la nube queda encendida
	pop hl			;7736
NUBE_SIGUIENTE:
	call SUMA_A_DE		;7737
	inc hl			;773a
	djnz NUBE_NUEVA		;773b
	ld hl,0e149h		;773d
	dec (hl)			;7740
	ret nz			;7741
	ld a,(0e148h)		;7742   ; El ritmo al que suben, que es la mitad del periodo del pinguino
	ld (hl),a			;7745
	ld b,000h		;7746   ; B a cero: ahora hace de indice de nube para los desplazamientos
	ld hl,0e14ah		;7748
	ld de,0e0b8h		;774b
MUEVE_LAS_NUBES:
	ld a,(hl)			;774e
	or a			;774f
	jr z,NUBE_AVANZA		;7750
	ld a,(de)			;7752
	cp 008h		;7753
	jr nz,NUBE_PASO		;7755
	ld a,0d1h		;7757   ; EL 0xD1 NO ES UN PATRON: DE apunta al byte de la Y, asi que esto saca la nube por abajo cuando ha llegado arriba del todo. Los patrones de nube son solo TRES -0xE0 al asomar, 0xDC y 0xD8 segun se acerca-, y el color 0x0F se lo pone a mano 0x7731
	ld (de),a			;7759
	ld (hl),000h		;775a
	jr NUBE_AVANZA		;775c
NUBE_PASO:
	push de			;775e
	inc (hl)			;775f
	ex de,hl			;7760
	dec (hl)			;7761   ; El paso: la Y sube uno y la X se corre lo que diga la tabla de 0x7799 para esa nube
	push de			;7762
	ld de,07799h		;7763   ; La tabla de 0x7799 lleva un byte con signo por nube: -1, +1, -2 y +2
	ld a,b			;7766   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call SUMA_A_DE		;7767
	ld a,(de)			;776a
	inc hl			;776b
	add a,(hl)			;776c
	ld (hl),a			;776d
	ex de,hl			;776e
	pop hl			;776f   ; La Y de la nube, que el `dec (hl)` acaba de subir un pixel
	ld a,(hl)			;7770
	cp 00ch		;7771   ; En los pasos 0x0C y 0x18 el patron pasa a 0xDC y 0xD8: la nube crece al acercarse
	ld a,0dch		;7773
	jr z,NUBE_CRECE		;7775
	ld a,(hl)			;7777
	cp 018h		;7778
	ld a,0d8h		;777a
	jr nz,NUBE_RECUPERA		;777c
NUBE_CRECE:
	inc de			;777e   ; El patron nuevo, al tercer byte del atributo
	ld (de),a			;777f
NUBE_RECUPERA:
	pop de			;7780
NUBE_AVANZA:
	ld a,004h		;7781   ; El 4 salta al atributo siguiente
	call SUMA_A_DE		;7783
	inc hl			;7786
	ld a,004h		;7787   ; Cuatro nubes, y el volcado de los cuatro atributos de una vez (sprites 26 a 29)
	inc b			;7789
	cp b			;778a
	jr nz,MUEVE_LAS_NUBES		;778b
	ld hl,0e0b8h		;778d
	ld de,03b68h		;7790
	ld bc,00010h		;7793
	jp COPIA_A_VRAM		;7796

; ----------------------------------------------------------------------
; DATOS nubes_desplazamientos: Cuanto se corre de lado cada nube en cada paso:
;   -1, +1, -2 y +2. Con la Y subiendo y la X abriendose, las cuatro se
;   separan del centro segun se acercan
;   0x7799..0x779d  (4 bytes)
DATA_nubes_desplazamientos:
	defb 0ffh,001h,0feh,002h	; 7799

; ----------------------------------------------------------------------
; DATOS nubes_posiciones: Por donde asoma cada nube: cuatro parejas (Y, X),
;   las cuatro en la misma columna y a alturas distintas
;   0x779d..0x77a5  (8 bytes)
DATA_nubes_posiciones:
	defb 038h,098h	; 779d
	defb 037h,058h	; 779f
	defb 03ch,07ch	; 77a1
	defb 03ah,074h	; 77a3

; ======================================================================
; CODIGO 0x77a5..0x7824  (127 bytes)
; ======================================================================


ANIMA_LA_FOCA:		; Saca la foca del agujero: ocho pasos, del 7 al 14, con su fotograma sacado de la tabla de 0x7824. Dibujada, se la reconoce: primero asoma un filo, luego la cabeza, y del paso 10 en adelante el cuerpo entero con las dos aletas
	ld a,(0e183h)		;77a5
	and 0e0h		;77a8   ; Los bits 5-7 de 0xE183 los dejo PEZ_TARDE: sin ellos no hay foca
	ret z			;77aa
	ld hl,(0e181h)		;77ab   ; 0xE181 apunta al byte de ESTADO de la ficha, asi que esto es EL PASO en que va, no el tipo
	ld a,(hl)			;77ae
	ld hl,0e183h		;77af
	sub 00fh		;77b2
	jr nz,FOCA_FOTOGRAMA		;77b4
	ld (hl),a			;77b6
	ld hl,07920h		;77b7
	ld b,004h		;77ba   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	jr FOCA_COPIA		;77bc
FOCA_FOTOGRAMA:		; Coge el fotograma del paso en que va
	ld hl,07824h		;77be   ; paso-15+8 = paso-7: ocho entradas, para los pasos 7 a 14
	add a,008h		;77c1
	ld b,a			;77c3
	add a,a			;77c4   ; dos bytes por entrada
	call SUMA_A_HL		;77c5
	ld e,(hl)			;77c8
	inc hl			;77c9
	ld d,(hl)			;77ca
	ld a,b			;77cb
	ld b,004h		;77cc   ; cuatro sprites para la foca
	cp 006h		;77ce   ; En los pasos 13 y 14, con 0xE137 apagado, se enciende 0xE192: la foca pasa a los sprites 0-3, delante de todo
	jr c,FOCA_PASO		;77d0
	ld hl,0e137h		;77d2
	bit 0,(hl)		;77d5
	jr nz,FOCA_PASO		;77d7
	ld hl,0e192h		;77d9
	ld (hl),001h		;77dc
FOCA_PASO:
	cp 003h		;77de
	ex de,hl			;77e0
	ld d,00ch		;77e1   ; D es el tamano de cada variante: 12 bytes (cuatro sprites) o 6 (dos, en los tres primeros pasos)
	jr nc,FOCA_AVANZA		;77e3
	ld d,006h		;77e5
	ld b,002h		;77e7
FOCA_AVANZA:
	ld a,(0e183h)		;77e9
	cp 040h		;77ec   ; 0x40 (tipo 0): la primera variante; 0x20: una mas alla; 0x80: dos, saltando D bytes por variante
	jr z,FOCA_COPIA		;77ee
	jr c,FOCA_AVANZA_UNO		;77f0
	ld a,d			;77f2
	call SUMA_A_HL		;77f3
FOCA_AVANZA_UNO:
	ld a,d			;77f6   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call SUMA_A_HL		;77f7
FOCA_COPIA:
	ld de,0e090h		;77fa
	push de			;77fd
FOCA_ENTRADA:
	ld c,003h		;77fe
FOCA_BYTE:		; Copia Y, X y patron, y se SALTA el cuarto byte del atributo: el color. Por eso el color de la foca no esta en el fotograma sino en la lista de atributos de 0x6652, que le deja el primer sprite en NEGRO y los otros tres en ROJO OSCURO. Dibujada asi es una foca con la cara oscura, porque el negro es el atributo 16 y en un MSX el numero mas bajo va delante
	ld a,(hl)			;7800
	ld (de),a			;7801
	inc hl			;7802
	inc de			;7803
	dec c			;7804
	jr nz,FOCA_BYTE		;7805
	inc de			;7807   ; El `inc de` extra salta el byte de color del atributo, que no se toca
	djnz FOCA_ENTRADA		;7808
	pop hl			;780a
	ld c,010h		;780b
	ld a,(0e192h)		;780d
	rra			;7810
	ld de,03b00h		;7811   ; Cuatro sprites, y si hace falta tambien los otros cuatro
	jr nc,FOCA_A_VRAM		;7814
	call COPIA_A_VRAM		;7816
	ld hl,0e050h		;7819
FOCA_A_VRAM:
	ld de,03b40h		;781c
	ld c,010h		;781f
	jp COPIA_A_VRAM		;7821

; ----------------------------------------------------------------------
; DATOS punteros_de_la_foca_7824: parte (0x78C1-0x79BD del cartucho) de
;   punteros_de_la_foca: Ocho punteros, uno por cada paso del 7 al 14. 0x785B
;   del cartucho los indexa con paso-7, no con el tipo de obstaculo: leido de
;   la otra manera salen punteros que se van fuera del cartucho. Cierra
;   clavada en 0x7836, que es el primero de ellos (con sus punteros
;   recolocados)
;   0x7824..0x7920  (252 bytes)
DATA_punteros_de_la_foca_7824:
	defb 036h,078h,048h,078h,05ah,078h,06ch,078h,090h,078h,0b4h,078h,0d8h,078h,0fch,078h	; 7824  6xHxZxlx.x.x.x.x
	defb 020h,079h,067h,078h,07ch,067h,078h,0e8h,067h,090h,07ch,067h,090h,0e8h,067h,060h	; 7834   ygx|gx.g.|g..g`
	defb 07ch,067h,060h,0e8h,06ch,078h,0b8h,06ch,078h,0bch,06ch,094h,0b8h,06ch,094h,0bch	; 7844  |g`.lx.lx.l..l..
	defb 06ch,05bh,0b8h,06ch,05bh,0bch,078h,078h,0b8h,078h,078h,0bch,078h,09dh,0b8h,078h	; 7854  l[.l[.xx.xx.x..x
	defb 09dh,0bch,078h,053h,0b8h,078h,053h,0bch,07bh,078h,0c0h,08bh,070h,0c4h,07bh,078h	; 7864  ..xS.xS.{x..p.{x
	defb 0c8h,08bh,080h,0cch,07bh,0a4h,0c0h,08bh,09ch,0c4h,07bh,0a4h,0c8h,08bh,0ach,0cch	; 7874  ....{.....{.....
	defb 07bh,04ch,0c0h,08bh,044h,0c4h,07bh,04ch,0c8h,08bh,054h,0cch,086h,078h,0c0h,096h	; 7884  {L..D.{L..T..x..
	defb 070h,0c4h,086h,078h,0c8h,096h,080h,0cch,086h,0ach,0c0h,096h,0a4h,0c4h,086h,0ach	; 7894  p..x............
	defb 0c8h,096h,0b4h,0cch,086h,044h,0c0h,096h,03ch,0c4h,086h,044h,0c8h,096h,04ch,0cch	; 78a4  .....D..<..D..L.
	defb 08fh,078h,0c0h,09fh,070h,0c4h,08fh,078h,0c8h,09fh,080h,0cch,08fh,0b2h,0c0h,09fh	; 78b4  .x..p..x........
	defb 0aah,0c4h,08fh,0b2h,0c8h,09fh,0bah,0cch,08fh,03eh,0c0h,09fh,036h,0c4h,08fh,03eh	; 78c4  .........>..6..>
	defb 0c8h,09fh,046h,0cch,098h,078h,0c0h,0a8h,070h,0c4h,098h,078h,0c8h,0a8h,080h,0cch	; 78d4  ..F..x..p..x....
	defb 098h,0b8h,0c0h,0a8h,0b0h,0c4h,098h,0b8h,0c8h,0a8h,0c0h,0cch,098h,038h,0c0h,0a8h	; 78e4  .............8..
	defb 030h,0c4h,098h,038h,0c8h,0a8h,040h,0cch,0a1h,078h,0c0h,0b1h,070h,0c4h,0a1h,078h	; 78f4  0..8..@..x..p..x
	defb 0c8h,0b1h,080h,0cch,0a1h,0beh,0c0h,0b1h,0b6h,0c4h,0a1h,0beh,0c8h,0b1h,0c6h,0cch	; 7904  ................
	defb 0a1h,032h,0c0h,0b1h,02ah,0c4h,0a1h,032h,0c8h,0b1h,03ah,0cch	; 7914  .2..*..2..:.

; ----------------------------------------------------------------------
; DATOS foca_escondida: El fotograma del paso 15, con las cuatro Y a 0xE0 para
;   sacarla de la pantalla. Cierra clavado en 0x792C, donde vuelve a haber
;   codigo
;   0x7920..0x792c  (12 bytes)
DATA_foca_escondida:
	defb 0e0h,000h,000h,0e0h,000h,000h,0e0h,000h,000h,0e0h,000h,000h	; 7920  ............

; ======================================================================
; CODIGO 0x792c..0x7a9a  (366 bytes)
; ======================================================================


PIDE_SONIDO:		; Pone en marcha el sonido A, si su numero manda mas que el que ya suena
	di			;792c   ; Con las interrupciones paradas: ATIENDE_SONIDO corre en la interrupcion y toca estos mismos bloques
	push hl			;792d
	push de			;792e
	push bc			;792f
	push af			;7930
	call PIDE_SONIDO_SIN_GUARDAR		;7931   ; La entrada sin salvar registros es la que usan el rearranque y el encadenado
	pop af			;7934
	pop bc			;7935
	pop de			;7936
	pop hl			;7937
	ei			;7938
	ret			;7939
PIDE_SONIDO_SIN_GUARDAR:
	ld b,002h		;793a
	ld hl,0e012h		;793c
	cp 08ah		;793f   ; Menos de 0x8A: un canal
	jr c,SONIDO_UN_CANAL		;7941
	cp 08ch		;7943   ; Menos de 0x8C: dos
	jr c,SONIDO_PRIORIDAD		;7945
	inc b			;7947   ; De ahi arriba: los tres
	jr SONIDO_PRIORIDAD		;7948
SONIDO_UN_CANAL:
	dec b			;794a
	ld hl,0e026h		;794b
SONIDO_PRIORIDAD:
	cp (hl)			;794e   ; Si el que suena manda mas, no se toca
	jr c,SONIDO_NO		;794f
	ld c,a			;7951
	and 03fh		;7952
	add a,a			;7954
	ld de,07ab5h		;7955   ; La tabla de flujos
	call SUMA_A_DE		;7958   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
SONIDO_MONTA_CANAL:
	dec hl			;795b   ; Los dos `dec` bajan del +2 del canal al +0: un fotograma de arranque, duracion 1 y el numero, que es lo que marca el canal ocupado
	dec hl			;795c
	ld (hl),001h		;795d   ; la cuenta de arranque, a uno
	inc hl			;795f
	ld (hl),001h		;7960
	inc hl			;7962
	ld a,c			;7963
	ld (hl),a			;7964
	inc hl			;7965
	ld a,(de)			;7966
	ld (hl),a			;7967
	inc hl			;7968
	inc de			;7969
	ld a,(de)			;796a
	ld (hl),a			;796b
	ld a,008h		;796c   ; Ocho mas alla del +4 es el +2 del canal siguiente; los flujos de un sonido de varios canales van seguidos en la tabla
	call SUMA_A_HL		;796e
	inc de			;7971
	djnz SONIDO_MONTA_CANAL		;7972   ; tantos canales como diga B
SONIDO_NO:
	ret			;7974
SONIDO_REPITE:		; El 0xFE: repite el trozo las veces que diga el byte de detras
	inc hl			;7975
	ld a,(hl)			;7976
	inc a			;7977   ; El 0xFF (el `inc a` lo caza) repite siempre; si no, el +9 cuenta las vueltas
	jr z,SONIDO_ENCADENA		;7978
	inc (ix+009h)		;797a
	dec a			;797d
	cp (ix+009h)		;797e
	jr nz,SONIDO_ENCADENA		;7981
	xor a			;7983   ; Cumplidas las vueltas, el +9 a cero y el canal calla
	ld (ix+009h),a		;7984
	jp CALLA_CANAL		;7987
SONIDO_ENCADENA:		; Al acabarse un flujo puede arrancar otro
	ld a,(ix+002h)		;798a   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Rearrancar es volver a pedir el numero del +2: como empata consigo mismo, la prioridad lo deja pasar
	push bc			;798d
	call PIDE_SONIDO_SIN_GUARDAR		;798e
	pop bc			;7991
	ret			;7992
ATIENDE_SONIDO:		; Un paso de los tres canales; la llama la interrupcion
	ld a,007h		;7993
	call 00096h		;7995   ; BIOS RDPSG - Reads value from PSG-register | Respeta el mezclador y solo se queda con los bits que le importan
	and 0b8h		;7998
	ld e,a			;799a
	ld a,007h		;799b
	call 00093h		;799d   ; BIOS WRTPSG - Writes data to PSG-register
	ld c,001h		;79a0
	ld ix,0e010h		;79a2   ; Los tres bloques de estado, de diez en diez bytes
	exx			;79a6
	ld b,003h		;79a7
	ld de,0000ah		;79a9
SONIDO_CANAL:
	exx			;79ac
	ld a,(ix+002h)		;79ad   ; El +2 es el numero del sonido: a cero, el canal esta libre
	or a			;79b0
	call nz,PASO_DE_CANAL		;79b1
	inc c			;79b4   ; C sube de dos en dos (1, 3, 5): el registro ALTO del par de periodo de cada canal del PSG
	inc c			;79b5
	exx			;79b6
	add ix,de		;79b7
	djnz SONIDO_CANAL		;79b9
	exx			;79bb
	ret			;79bc
PASO_DE_CANAL:
	jp m,NOTA_DECAE		;79bd
	dec (ix+000h)		;79c0
	ret nz			;79c3
LEE_NOTA:		; Saca del flujo la nota que toca
	ld l,(ix+003h)		;79c4
	ld h,(ix+004h)		;79c7
	ld a,(hl)			;79ca
	cp 0feh		;79cb   ; 0xFE repite, 0xFF acaba
	jr z,SONIDO_REPITE		;79cd
	jr nc,CALLA_CANAL		;79cf
	bit 7,(ix+002h)		;79d1   ; El bit 7 del NUMERO del sonido separa la musica (NOTA_CONTROL) del efecto
	jp nz,NOTA_CONTROL		;79d5
	and 0f0h		;79d8
	cp 020h		;79da   ; Un evento 0x2n de efecto trae duracion nueva en el nibble bajo
	jr nz,NOTA_NORMAL		;79dc
	ld a,(hl)			;79de
	and 00fh		;79df
	ld (ix+001h),a		;79e1
	inc hl			;79e4
NOTA_NORMAL:
	ld a,(hl)			;79e5
	and 0f0h		;79e6   ; Nibble alto el volumen; el bajo y el byte siguiente, el periodo de 12 bits
	ld b,a			;79e8
	xor (hl)			;79e9
	ld d,a			;79ea
	inc hl			;79eb
	ld e,(hl)			;79ec
	inc hl			;79ed
	ld (ix+003h),l		;79ee   ; Se apunta por donde va el flujo antes de tocar el PSG
	ld (ix+004h),h		;79f1
	ex de,hl			;79f4
	call ESCRIBE_PERIODO		;79f5
	ld a,b			;79f8
	rrca			;79f9
	rrca			;79fa
	rrca			;79fb
	rrca			;79fc
	and 00fh		;79fd
NOTA_VOLUMEN:
	ld h,a			;79ff
	ld a,(ix+001h)		;7a00   ; La duracion pasa del +1 al +0, y el +8 arranca 3 por encima: la cuenta del decaimiento
	ld (ix+000h),a		;7a03
	add a,003h		;7a06
	ld (ix+008h),a		;7a08
	jr ESCRIBE_VOLUMEN		;7a0b
CALLA_CANAL:
	xor a			;7a0d
	ld (ix+002h),a		;7a0e
	ld h,a			;7a11
	jr ESCRIBE_VOLUMEN		;7a12
NOTA_DECAE:		; Mientras dura la nota le va bajando el volumen
	dec (ix+000h)		;7a14
	jr z,LEE_NOTA		;7a17
	dec (ix+008h)		;7a19   ; El +8 arranco 3 por encima del +0; mientras no se igualen baja DOS por vuelta (esta y DECAE_MAS) y el volumen cae un paso
	ld a,(ix+008h)		;7a1c
	cp (ix+000h)		;7a1f
	jr nz,DECAE_MAS		;7a22
	cp 001h		;7a24
	jr c,DECAE_VOLUMEN		;7a26
	ret			;7a28
DECAE_MAS:
	dec (ix+008h)		;7a29
DECAE_VOLUMEN:
	ld a,(ix+007h)		;7a2c
	dec a			;7a2f
	ret m			;7a30
	ld (ix+007h),a		;7a31
	ld h,a			;7a34
ESCRIBE_VOLUMEN:
	ld a,c			;7a35   ; La media vuelta convierte C (1, 3, 5) en 0x80, 0x81 y 0x82, y el `add 0x88` los deja en 8, 9 y 10: el bit alto se va por el acarreo
	rrca			;7a36
	add a,088h		;7a37
	ld e,h			;7a39
	jp 00093h		;7a3a   ; BIOS WRTPSG - Writes data to PSG-register
NOTA_CONTROL:		; El 0xFD: cambia la octava y el decaimiento
	cp 0fdh		;7a3d
	jr nz,NOTA_MONTA		;7a3f
	inc hl			;7a41
	ld a,(hl)			;7a42
	and 007h		;7a43   ; Los tres bits bajos son la octava (+5); el `xor (hl)` deja los altos y las rotaciones los bajan: el volumen de arranque (+6)
	ld (ix+005h),a		;7a45
	xor (hl)			;7a48
	rrca			;7a49
	rrca			;7a4a
	rrca			;7a4b
	ld (ix+006h),a		;7a4c
	inc hl			;7a4f   ; Detras del 0xFD viene ya la nota, sin evento propio
	ld a,(hl)			;7a50
NOTA_MONTA:
	and 00fh		;7a51
	ld b,a			;7a53
	xor (hl)			;7a54
	inc hl			;7a55
	ld (ix+003h),l		;7a56
	ld (ix+004h),h		;7a59
	rrca			;7a5c   ; Cuatro rotaciones bajan el nibble alto: el indice en la tabla de duraciones de 0x7AA7
	rrca			;7a5d
	rrca			;7a5e
	rrca			;7a5f
	ld hl,07aa7h		;7a60
	call SUMA_A_HL		;7a63   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(hl)			;7a66
	ld (ix+001h),a		;7a67
	ld a,b			;7a6a
	sub 00ch		;7a6b   ; Restar 12 mira si la nota era el silencio y de paso deja el volumen a CERO, que es justo lo que toca si lo era; si no, 0x7A72 lo repone del +6
	ld (ix+007h),a		;7a6d
	jr z,NOTA_PERIODO		;7a70
	ld a,(ix+006h)		;7a72
	ld (ix+007h),a		;7a75
NOTA_PERIODO:
	call NOTA_VOLUMEN		;7a78   ; Primero el volumen y las cuentas; B ha guardado la nota para el periodo
	ld a,b			;7a7b   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld hl,07a9bh		;7a7c
	call SUMA_A_HL		;7a7f
	ld l,(hl)			;7a82
	ld h,000h		;7a83
	ld a,(ix+005h)		;7a85   ; La octava del +5 a cero deja el periodo tal cual: la tabla es la octava mas aguda
	or a			;7a88
	jr z,ESCRIBE_PERIODO		;7a89
	ld b,a			;7a8b
NOTA_OCTAVA:		; Cada doblado del periodo BAJA una octava: el +5 cuenta octavas hacia lo grave desde la tabla, que es la mas aguda
	add hl,hl			;7a8c
	djnz NOTA_OCTAVA		;7a8d
ESCRIBE_PERIODO:		; Los dos registros del PSG de este canal
	ld a,c			;7a8f
	ld e,h			;7a90
	call 00093h		;7a91   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,c			;7a94
	dec a			;7a95
	ld e,l			;7a96
	jp 00093h		;7a97   ; BIOS WRTPSG - Writes data to PSG-register

; ----------------------------------------------------------------------
; DATOS byte_suelto: Un 0xFF que no apunta nadie, justo delante de la tabla de
;   notas
;   0x7a9a..0x7a9b  (1 bytes)
DATA_byte_suelto:
	defb 0ffh	; 7a9a

; ----------------------------------------------------------------------
; DATOS tabla_de_notas: Doce periodos, una octava cromatica: la desviacion
;   respecto al temperamento igual es de 0,090 semitonos, y los doce bytes de
;   al lado dan 15,8
;   0x7a9b..0x7aa7  (12 bytes)
DATA_tabla_de_notas:
	defb 06ah,064h,05fh,059h,054h,050h,04bh,047h,043h,03fh,03ch,038h	; 7a9b  jd_YTPKGC?<8

; ----------------------------------------------------------------------
; DATOS tabla_de_duraciones: Las doce duraciones, indexadas por el nibble alto
;   de cada nota. Van de 5 a 100 fotogramas y NO son una escala, aunque esten
;   pegadas a la que si lo es
;   0x7aa7..0x7ab5  (14 bytes)
DATA_tabla_de_duraciones:
	defb 008h,010h,020h,030h,040h,060h,005h,00ah,00fh,014h,064h,01eh,018h,03ch	; 7aa7  .. 0@`....d..<

; ----------------------------------------------------------------------
; DATOS punteros_de_sonido: veinticuatro punteros a los flujos (en el
;   cartucho, 0x7B52); el del sonido 0 apunta fuera (0x2850) porque no se pide
;   0x7ab5..0x7ae5  (48 bytes)
DATA_punteros_de_sonido:
	defw 02850h,07ca9h,07c83h,07ce1h,07ce9h,07ccdh,07cc1h,07cafh	; 7ab5
	defw 07dd8h,07c91h,07ae6h,07b66h,07d85h,07da2h,07dc5h,07c3ch	; 7ac5
	defw 07c5ah,07c71h,07cf1h,07d23h,07d56h,07ae5h,07ae5h,07ae5h	; 7ad5

; ----------------------------------------------------------------------
; DATOS flujos_de_sonido: los flujos de musica y efectos (en el cartucho,
;   desde 0x7B82); el ultimo puntero llega a 0x7DD8 y su 0xFF de fin esta en
;   0x7DE0
;   0x7ae5..0x7de1  (764 bytes)
DATA_flujos_de_sonido:
	defb 0ffh,0fdh,05ah,03bh,0fdh,059h,022h,014h,054h,030h,024h,016h,056h,039h,027h,0fdh	; 7ae5  ..Z..Y".T0$.V9'.
	defb 05ah,01bh,0fdh,059h,032h,020h,0fdh,05ah,01bh,03bh,039h,047h,0fdh,059h,002h,007h	; 7af5  Z..Y2 .Z..9G.Y..
	defb 004h,007h,002h,007h,004h,007h,002h,007h,004h,007h,002h,007h,004h,007h,012h,006h	; 7b05  ................
	defb 00ch,006h,00ch,012h,006h,00ch,006h,00ch,002h,009h,004h,009h,002h,009h,004h,009h	; 7b15  ................
	defb 002h,009h,004h,009h,012h,007h,00ch,007h,00ch,012h,007h,00ch,007h,00ch,002h,007h	; 7b25  ................
	defb 006h,007h,002h,007h,002h,007h,005h,007h,002h,007h,000h,007h,004h,007h,000h,007h	; 7b35  ................
	defb 000h,007h,003h,007h,000h,007h,0fdh,05ah,00bh,0fdh,059h,007h,002h,007h,0fdh,05ah	; 7b45  .......Z..Y....Z
	defb 00bh,0fdh,059h,007h,000h,006h,002h,006h,000h,006h,017h,01ch,016h,017h,02ch,0feh	; 7b55  ..Y...........,.
	defb 0ffh,0fdh,05bh,017h,0fdh,05ah,012h,012h,0fdh,05bh,017h,0fdh,05ah,012h,012h,0fdh	; 7b65  ..[..Z...[..Z...
	defb 05bh,017h,0fdh,05ah,010h,010h,0fdh,05bh,017h,0fdh,05ah,010h,010h,0fdh,05bh,017h	; 7b75  [..Z...[..Z...[.
	defb 0fdh,05ah,014h,014h,0fdh,05bh,017h,0fdh,05ah,014h,014h,0fdh,05bh,016h,0fdh,05ah	; 7b85  .Z...[..Z...[..Z
	defb 012h,012h,0fdh,05bh,016h,0fdh,05ah,012h,012h,0fdh,05bh,010h,019h,019h,017h,0fdh	; 7b95  ...[..Z...[.....
	defb 05ah,012h,012h,0fdh,05bh,017h,0fdh,05ah,012h,012h,0fdh,05bh,019h,0fdh,05ah,012h	; 7ba5  Z...[..Z...[..Z.
	defb 012h,0fdh,05bh,017h,0fdh,05ah,012h,012h,0fdh,05bh,019h,0fdh,05ah,012h,012h,0fdh	; 7bb5  ..[..Z...[..Z...
	defb 05bh,017h,0fdh,05ah,012h,0fdh,05bh,01bh,027h,01ch,01bh,0fdh,05ah,012h,012h,0fdh	; 7bc5  [..Z..[.'...Z...
	defb 05bh,01bh,0fdh,05ah,012h,012h,0fdh,05bh,016h,0fdh,05ah,012h,012h,0fdh,05bh,016h	; 7bd5  [..Z...[..Z...[.
	defb 0fdh,05ah,012h,012h,0fdh,05bh,019h,0fdh,05ah,012h,012h,0fdh,05bh,019h,0fdh,05ah	; 7be5  .Z...[..Z...[..Z
	defb 012h,012h,0fdh,05bh,017h,0fdh,05ah,012h,012h,0fdh,05bh,017h,0fdh,05ah,012h,012h	; 7bf5  ...[..Z...[..Z..
	defb 0fdh,05bh,012h,017h,01bh,017h,01bh,0fdh,05ah,012h,0fdh,05bh,017h,0fdh,05ah,010h	; 7c05  .[......Z..[..Z.
	defb 014h,0fdh,05bh,017h,0fdh,05ah,010h,014h,0fdh,05bh,017h,0fdh,05ah,012h,01ch,0fdh	; 7c15  ..[..Z...[..Z...
	defb 05bh,019h,0fdh,05ah,012h,01ch,012h,01ch,0fdh,05bh,01bh,0fdh,05ah,002h,000h,0fdh	; 7c25  [..Z.....[..Z...
	defb 05bh,00bh,009h,007h,00ch,0feh,0ffh,0fdh,059h,090h,080h,060h,090h,0fdh,05ah,08bh	; 7c35  [.......Y..`..Z.
	defb 069h,097h,094h,097h,094h,072h,074h,075h,077h,079h,077h,079h,07bh,0fdh,061h,090h	; 7c45  i....rtuwywy{.a.
	defb 080h,060h,090h,0ffh,0ffh,0fdh,05bh,097h,097h,097h,09ch,097h,097h,097h,09ch,095h	; 7c55  .`....[.........
	defb 092h,097h,0fdh,05ch,097h,0fdh,063h,090h,097h,097h,0ffh,0ffh,0fdh,05bh,090h,090h	; 7c65  ...\..c......[..
	defb 090h,09ch,090h,090h,090h,09ch,0ach,0fdh,05ah,084h,064h,094h,0ffh,0ffh,022h,0d0h	; 7c75  ........Z.d...".
	defb 07fh,0b0h,070h,0b0h,077h,0a0h,062h,090h,050h,080h,043h,0ffh,023h,090h,060h,090h	; 7c85  ..p.w.b.P.C.#.`.
	defb 040h,090h,060h,090h,040h,090h,060h,090h,040h,090h,060h,090h,040h,090h,060h,090h	; 7c95  @.`.@.`.@.`.@.`.
	defb 040h,090h,060h,0ffh,021h,0a0h,025h,0a0h,027h,0ffh,021h,0c0h,0ddh,0c0h,0bbh,0b0h	; 7ca5  @.`.!.%.'.!.....
	defb 0aah,0b0h,099h,0a0h,088h,0a0h,077h,090h,066h,090h,055h,0ffh,022h,0c0h,055h,0c0h	; 7cb5  ......w.f.U.".U.
	defb 066h,0c0h,055h,0b0h,044h,0a0h,033h,0ffh,022h,0e0h,0a5h,0c0h,0b5h,0a0h,0c5h,090h	; 7cc5  f.U.D.3.".......
	defb 0d5h,080h,0e5h,070h,0f5h,061h,005h,051h,025h,051h,045h,0ffh,021h,0c1h,003h,0c1h	; 7cd5  ...p.a.Q%QE.!...
	defb 00dh,0c1h,006h,0ffh,021h,0c1h,043h,0c1h,04dh,0c1h,046h,0ffh,0fdh,05ah,07bh,0fdh	; 7ce5  ....!.C.M.F..Z{.
	defb 059h,072h,074h,072h,097h,076h,074h,0b2h,0fdh,05ah,07bh,097h,067h,069h,06bh,0fdh	; 7cf5  Yrtr.vt..Z{.gik.
	defb 059h,060h,0fdh,05ah,07bh,0fdh,059h,072h,074h,072h,097h,076h,074h,062h,064h,062h	; 7d05  Y`.Z{.Yrtr.vtbdb
	defb 060h,0fdh,05ah,06bh,0fdh,059h,060h,0fdh,05ah,06bh,069h,097h,09ch,0ffh,0fdh,05ah	; 7d15  `.Zk.Y`.Zki....Z
	defb 077h,07bh,0fdh,059h,070h,0fdh,05ah,07bh,0fdh,059h,092h,070h,070h,0fdh,05ah,0bbh	; 7d25  w{.Yp.Z{.Y.pp.Z.
	defb 077h,092h,09ch,077h,07bh,0fdh,059h,070h,0fdh,05ah,07bh,0fdh,059h,092h,070h,070h	; 7d35  w..w{.Yp.Z{.Y.pp
	defb 0fdh,05ah,06bh,0fdh,059h,060h,0fdh,05ah,06bh,069h,067h,069h,067h,066h,092h,09ch	; 7d45  .Zk.Y`.Zkigigf..
	defb 0ffh,0fdh,05bh,077h,076h,074h,072h,070h,0fdh,05ch,07bh,079h,077h,0fdh,05bh,077h	; 7d55  ..[wvtrp.\{yw.[w
	defb 076h,074h,072h,070h,0fdh,05ch,07bh,079h,077h,0fdh,05bh,077h,076h,074h,072h,070h	; 7d65  vtrp.\{yw.[wvtrp
	defb 0fdh,05ch,07bh,079h,077h,0fdh,05bh,072h,0fdh,05ch,072h,074h,076h,077h,09ch,0ffh	; 7d75  .\{yw.[r.\rtvw..
	defb 0fdh,059h,094h,074h,074h,094h,072h,070h,0b5h,0fdh,05ah,075h,0b5h,0fdh,059h,075h	; 7d85  .Y.tt.rp..Zu..Yu
	defb 094h,070h,074h,092h,0fdh,05ah,079h,07bh,0fdh,059h,0d0h,01ch,0ffh,0fdh,05bh,090h	; 7d95  .pt..Zy{.Y....[.
	defb 070h,070h,090h,0fdh,05ah,07bh,077h,0fdh,059h,0b0h,0fdh,05ah,070h,0b0h,0fdh,059h	; 7da5  pp..Z{w.Y..Zp..Y
	defb 070h,090h,0fdh,05ah,077h,0fdh,059h,070h,0fdh,05ah,09bh,075h,077h,0d7h,01ch,0ffh	; 7db5  p..Zw.Yp.Z.uw...
	defb 0fdh,05bh,097h,094h,097h,094h,099h,095h,099h,095h,097h,094h,097h,095h,097h,097h	; 7dc5  .[..............
	defb 097h,09ch,0ffh,022h,0d1h,0eeh,0d1h,0cch,0c1h,0eeh,0b1h,0ffh	; 7dd5  ..."........

; ----------------------------------------------------------------------
; DATOS flujo_suelto: 15 bytes con forma de flujo (notas y su 0xFF de fin) a
;   los que no llega ningun puntero de la tabla
;   0x7de1..0x7df0  (15 bytes)
DATA_flujo_suelto:
	defb 0a1h,099h,091h,088h,081h,077h,071h,066h,061h,077h,051h,088h,041h,099h,0ffh	; 7de1  .....wqfawQ.A..

; ----------------------------------------------------------------------
; DATOS restos: 528 bytes iguales, en su sitio, a los de la imagen de Yie Ar
;   Kung-Fu (sectores 0xA0-0xBF): lo que quedaba de grabar otra imagen;
;   ninguna instruccion del juego ni de su gancho llega aqui
;   0x7df0..0x8000  (528 bytes)
DATA_restos:
	defb 090h,061h,091h,065h,0c1h,0e2h,01dh,0e3h,091h,0e2h,04fh,01dh,0e3h,091h,0e2h,06fh	; 7df0  .a.e......O....o	DISCO: datos distintos del cartucho (datos flujos_de_sonido) (desde 0x7DF0, 528 bytes)
	defb 0e1h,011h,010h,0e2h,0b0h,0e1h,011h,041h,013h,0e2h,093h,0b0h,0e1h,010h,0e2h,0b0h	; 7e00  .......A........
	defb 090h,061h,091h,0e1h,012h,0e2h,0b0h,0e1h,013h,0c1h,090h,060h,040h,011h,041h,061h	; 7e10  .a.........`@.Aa
	defb 010h,0e2h,0b0h,0e1h,010h,0e2h,091h,0c0h,0e1h,090h,060h,040h,011h,0e2h,0b0h,0e1h	; 7e20  ..........`@....
	defb 010h,065h,0c1h,0b2h,0e0h,010h,0e1h,0b0h,090h,060h,090h,060h,090h,060h,040h,021h	; 7e30  .e.......`.`.`@!
	defb 061h,041h,0e2h,0b0h,0e1h,010h,040h,060h,090h,0b0h,0e0h,012h,0e1h,0b0h,0e0h,013h	; 7e40  aA....@`........
	defb 0e1h,0b0h,0e0h,010h,0e1h,0b0h,090h,060h,090h,060h,040h,020h,040h,020h,0e2h,090h	; 7e50  .......`.`@ @ ..
	defb 0e1h,021h,061h,041h,0e2h,0b0h,0e1h,010h,040h,010h,041h,067h,0ffh,0d8h,0fbh,0e0h	; 7e60  .!aA....@.Ag....
	defb 011h,010h,010h,0e1h,0b1h,0b1h,081h,081h,043h,060h,080h,060h,040h,011h,041h,015h	; 7e70  ........C`.`@.A.
	defb 0c1h,0e3h,061h,060h,060h,0b1h,0e2h,011h,0e3h,061h,060h,060h,0b1h,0e2h,011h,0e3h	; 7e80  ..a``....a``....
	defb 061h,060h,060h,0b1h,0e2h,011h,0e3h,061h,060h,060h,0b1h,0e2h,011h,0e3h,061h,060h	; 7e90  a``....a``....a`
	defb 060h,0b1h,0e2h,011h,0e3h,061h,060h,060h,0b1h,0e2h,011h,0e3h,061h,060h,060h,0b1h	; 7ea0  `....a``....a``.
	defb 0e2h,011h,0e3h,061h,060h,060h,0b1h,0e2h,011h,0e3h,061h,0e2h,061h,011h,061h,0e3h	; 7eb0  ...a``....a.a.a.
	defb 061h,0e2h,061h,011h,061h,0e3h,061h,0e2h,061h,011h,061h,0e3h,061h,0e2h,061h,011h	; 7ec0  a.a.a.a.a.a.a.a.
	defb 061h,0e3h,091h,0e2h,091h,041h,091h,0e3h,091h,0e2h,091h,041h,091h,0e3h,061h,0e2h	; 7ed0  a....A.....A..a.
	defb 061h,011h,061h,0e3h,061h,0e2h,010h,0e3h,0b0h,0e2h,011h,061h,0e4h,0b1h,0e3h,0b1h	; 7ee0  a.a.a......a....
	defb 061h,0b1h,021h,0e2h,021h,0e3h,091h,0e2h,0b1h,0e3h,041h,0e2h,041h,0e3h,0b1h,0e2h	; 7ef0  a.!.!.....A.A...
	defb 041h,0e4h,091h,0e3h,091h,041h,091h,0e4h,0b1h,0e3h,0b1h,061h,0b1h,021h,0e2h,021h	; 7f00  A....A.....a.!.!
	defb 0e3h,091h,0e2h,021h,0e3h,041h,0e2h,041h,0e3h,0b1h,0e2h,041h,0e3h,061h,0e2h,010h	; 7f10  ...!.A.A...A.a..
	defb 0e3h,0b0h,0e2h,011h,061h,0feh,0ffh,0d7h,0fch,0e1h,061h,060h,060h,081h,061h,0a1h	; 7f20  ....a.....a``.a.
	defb 080h,060h,033h,010h,030h,060h,080h,0a4h,0ffh,0d7h,0fch,0e1h,011h,010h,010h,031h	; 7f30  .`3.0`.........1
	defb 011h,061h,030h,010h,0e2h,0a3h,080h,0a0h,0e1h,010h,030h,064h,0ffh,0d8h,0fbh,0e1h	; 7f40  .a0.......0d....
	defb 061h,040h,060h,0d9h,011h,0e2h,0b0h,0e1h,010h,041h,0dah,010h,0dbh,040h,065h,0ffh	; 7f50  a@`......A...@e.
	defb 0d8h,0fch,0e1h,011h,0e2h,0b0h,0e1h,010h,0d9h,0e2h,081h,060h,080h,0b1h,0dah,080h	; 7f60  ...........`....
	defb 0dbh,0b0h,0e1h,015h,0ffh,0d8h,0fch,0e3h,091h,060h,090h,0d9h,041h,010h,040h,060h	; 7f70  .........`..A.@`
	defb 040h,0dah,060h,0dbh,080h,095h,0ffh,03ah,015h,0e1h,0a7h,0c8h,0feh,005h,0c8h,03ah	; 7f80  @.`....:.......:
	defb 017h,0e1h,0feh,005h,03ah,015h,0e1h,0d0h,0afh,0c9h,03ah,003h,0e0h,0e6h,03eh,0cah	; 7f90  ....:.....:...>.
	defb 076h,080h,0cdh,087h,07fh,0cdh,03ah,040h,0c4h,07fh,004h,080h,02bh,080h,045h,080h	; 7fa0  v.....:@....+.E.
	defb 0c4h,07fh,03dh,080h,021h,054h,0e1h,035h,07eh,0a7h,0c9h,03ah,003h,0e0h,01fh,01fh	; 7fb0  ..=.!T.5~..:....
	defb 01fh,0e6h,003h,0c9h,0cdh,0b4h,07fh,0c0h,0cdh,0bbh,07fh,028h,01fh,03dh,028h,005h	; 7fc0  ...........(.=(.
	defb 03dh,028h,015h,018h,013h,03eh,003h,047h,03ah,06ah,0e0h,0a7h,028h,005h,004h,03dh	; 7fd0  =(...>.G:j..(..=
	defb 028h,001h,004h,078h,032h,05ah,0e1h,0c9h,03eh,003h,018h,026h,03eh,020h,032h,054h	; 7fe0  (..x2Z..>..&> 2T
	defb 0e1h,021h,035h,0bah,09bh,0ach,085h,0b9h,0a8h,080h,0b9h,0bah,081h,00ah,025h,0aah	; 7ff0  .!5...........%.
