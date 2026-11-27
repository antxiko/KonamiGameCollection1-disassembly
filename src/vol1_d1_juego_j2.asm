; ==========================================================================
; Konami Game Collection - vol1_d1 - juego_j2 (se ejecuta en 0x4000)
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x04000


; ----------------------------------------------------------------------
; Etiquetas que no caen en ninguna posicion emitida del listado
; (destinos fuera del binario o dentro de una instruccion).
; ----------------------------------------------------------------------
L_45DE:	equ 0x045de
L_72B6:	equ 0x072b6

; ======================================================================
; CODIGO 0x4000..0x4065  (101 bytes)
; ======================================================================


L_4000:
	ld a,0c3h		;4000   ; DISCO: 8 bytes distintos del cartucho, con bytes de mas o de menos | un 0xC3 -o sea un `jp`- en H.KEYI...
	ld (0fd9ah),a		;4002
	ld hl,0c800h		;4005   ; ...y la direccion del manejador detras
	ld (0fd9bh),hl		;4008
	ld sp,0e400h		;400b   ; la pila, justo encima de la RAM de trabajo
	ld hl,0e000h		;400e   ; HL = 0xE000, DE = 0xE001 y un cero: el ldir lo arrastra
	ld de,0e001h		;4011
	ld bc,003ffh		;4014
	ld (hl),000h		;4017
	ldir		;4019
	ld a,001h		;401b
	ld (0e006h),a		;401d   ; (0xE006) := 1: el candado que impide reentrar
	call L_4487		;4020   ; DISCO: 1 bytes distintos del cartucho, con bytes de mas o de menos (tras arranca_el_cartucho) | la luz de CAPS encendida mientras carga
	xor a			;4023
	ld (0e006h),a		;4024   ; el candado, abierto
	call 0013eh		;4027   ; BIOS RDVDP - Reads VDP status register | lee el estado del VDP para reconocer la interrupcion
	ei			;402a
L_402B:
	jr L_402B		;402b
suma_a_hl:		; HL += A, con el acarreo propagado a H. El sumador de 8 bits de todas las tablas indexadas del cartucho
	add a,l			;402d   ; A += L
	ld l,a			;402e
	ret nc			;402f   ; sin desbordar, ya esta
	inc h			;4030
	ret			;4031
suma_a_de:		; Lo mismo con DE
	add a,e			;4032   ; A += E
	ld e,a			;4033
	ret nc			;4034   ; sin desbordar, ya esta
	inc d			;4035
	ret			;4036
despacha_por_la_tabla_de_al_lado:		; EL DESPACHADOR DEL CARTUCHO. La tabla va escrita DETRAS del propio `call`: `pop hl` la coge de la pila, A por dos entra en ella, y el puntero que salga se ejecuta con `jp (hl)`. Como el retorno se ha sacado de la pila, esto no vuelve: se va al destino y ya. Hay NUEVE sitios que despachan asi, y sin declarar sus tablas el trazado se queda en el 7,5 %
	pop hl			;4037   ; HL = la direccion de retorno, o sea la tabla
despacha_con_la_tabla_en_hl:		; La otra entrada, con la tabla ya puesta en HL
	add a,a			;4038   ; A por dos: son punteros de 16 bits
	call suma_a_hl		;4039   ; HL += A
	ld e,(hl)			;403c   ; E = el byte bajo del destino
	inc hl			;403d
	ld d,(hl)			;403e   ; D = el alto
	ex de,hl			;403f
	jp (hl)			;4040   ; y alla va
L_4041:
	ld hl,0e003h		;4041   ; HL = 0xE003, el contador de cuadros
	inc (hl)			;4044   ; un cuadro mas
	ld a,(hl)			;4045
	and 007h		;4046   ; sus tres bits bajos...
	inc hl			;4048
	inc hl			;4049
	ld (hl),a			;404a   ; ...a 0xE005
	ld a,(0e002h)		;404b   ; (0xE002), la lectura del mando
	and 040h		;404e   ; su bit 6
	ld hl,040cah		;4050   ; HL = 0x40CA, el retorno normal
	jr nz,un_cuadro_de_juego_si_no		;4053   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld hl,04525h		;4055   ; o 0x4525 si el bit esta puesto
un_cuadro_de_juego_si_no:		; Dentro de un_cuadro_de_juego
	ld bc,(0e000h)		;4058   ; BC = (0xE000): C la escena y B el paso
	ld a,c			;405c
	cp 003h		;405d   ; la escena 3 no lleva retorno...
	jr z,un_cuadro_de_juego_si_no_2		;405f
	push hl			;4061   ; ...y las demas si
un_cuadro_de_juego_si_no_2:		; Dentro de un_cuadro_de_juego
	call despacha_por_la_tabla_de_al_lado		;4062

; ----------------------------------------------------------------------
; DATOS tabla_de_escenas: Los nueve punteros de la tabla que despacha 0x4062,
;   uno por escena de 0xE000: 0x40B1 del cartucho, 0x40F4 del cartucho, 0x40FC
;   del cartucho, 0x40CB, 0x40F9, 0x41BE del cartucho, 0x41D7 del cartucho,
;   0x4213 del cartucho y 0x41E7. La escribe el propio `call` de al lado, que
;   es como este cartucho hace todos sus despachos
;   0x4065..0x4077  (18 bytes)
DATA_tabla_de_escenas:
	defb 077h,040h,09ch,040h,0a4h,040h,0cbh,040h,0f9h,040h,067h,041h,080h,041h,0bch,041h	; 4065  w@.@.@.@.@gA.A.A	DISCO: datos distintos del cartucho (datos tabla_de_escenas) (desde 0x4065, 6 bytes)
	defb 0e7h,041h	; 4075

; ======================================================================
; CODIGO 0x4077..0x426a  (499 bytes)
; ======================================================================


L_4077:
	djnz L_407B		;4077   ; DISCO: 39 bytes distintos del cartucho, con bytes de mas o de menos | el paso 1 sigue aqui
	jr pon_el_plazo		;4079
L_407B:
	djnz escena_0_paso_3		;407b
	call borra_y_dibuja_el_fondo		;407d
	jr pasa_al_paso_siguiente		;4080
escena_0_paso_3:		; Dibuja los rotulos del titulo y pasa a la escena siguiente. El `ret c` de 0x4087 no se cumple nunca: 0x43AB acaba en `xor a`, que borra el acarreo
	djnz escena_0_monta_la_pantalla		;4082   ; el paso 3 sigue aqui
	call dibuja_los_rotulos_del_titulo		;4084   ; el logotipo y el PUSH SPACE KEY
	ret c			;4087
	xor a			;4088
	jp pasa_a_la_escena_siguiente		;4089
escena_0_monta_la_pantalla:		; Cambia la musica, borra la VRAM, recarga los registros del VDP y dibuja la pantalla de titulo entera
	ld a,092h		;408c   ; A = 0x92, la melodia
	call 0c829h		;408e   ; borra la pantalla
	call borra_la_pantalla		;4091   ; recarga los ocho registros del VDP
	call carga_los_registros_del_vdp		;4094   ; dibuja la pantalla
	call pinta_el_color_de_los_dieciseis		;4097   ; y lo que va encima
	jr pasa_al_paso_siguiente		;409a
escena_1:		; Un plazo y a la escena siguiente
	ld hl,0e004h		;409c   ; HL = 0xE004, el plazo
	dec (hl)			;409f   ; un cuadro menos
	ret nz			;40a0
	jp plazo_de_24		;40a1
escena_2:		; El paso 1 mira si hay partida en marcha en 0xE106; el 2 lleva la cuenta atras
	djnz escena_2_paso_2		;40a4   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | el paso 1 sigue aqui
	call un_cuadro_de_combate		;40a6
	ld a,(0e106h)		;40a9   ; (0xE106): sin partida no hay nada que hacer
	and a			;40ac
	ret z			;40ad
arranca_la_partida:		; A cero y a 0x418D
	xor a			;40ae
	jp salta_a_la_escena		;40af
escena_2_paso_2:		; La cuenta atras, con su plazo de 0x18 cuadros
	call corre_la_cuenta_atras		;40b2   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ret p			;40b5   ; con el resultado positivo, no se sigue
	call monta_la_partida		;40b6
	xor a			;40b9
	ld (0e056h),a		;40ba
	ld a,018h		;40bd   ; A = 0x18, el plazo
pon_el_plazo:		; Deja A en 0xE004 y sube el paso
	ld (0e004h),a		;40bf   ; (0xE004), el plazo
pasa_al_paso_siguiente:		; Sube 0xE001 y borra 0xE110
	ld hl,0e001h		;40c2   ; HL = 0xE001, el paso
	inc (hl)			;40c5   ; uno mas
	xor a			;40c6
	ld (0e110h),a		;40c7   ; (0xE110) := 0
	ret			;40ca
escena_3:		; El paso 1 alterna dibujar y borrar la lista de 0x5535 -el PLAY START- segun el bit 2 del plazo, que es lo que le hace parpadear
	djnz escena_3_arranca_la_musica		;40cb   ; el paso 1 sigue aqui
	ld hl,0e004h		;40cd   ; HL = 0xE004, el plazo
	dec (hl)			;40d0   ; un cuadro menos
	jr z,escena_3_se_acabo_el_plazo		;40d1
	bit 2,(hl)		;40d3   ; su bit 2, que cambia cada cuatro cuadros
	ld de,05535h		;40d5   ; DE = 0x5535, la lista del PLAY START
	jp nz,borra_la_lista		;40d8   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	jp dibuja_la_lista		;40db
escena_3_se_acabo_el_plazo:		; Cierra y salta a 0x413B
	call borra_la_ram_del_combate		;40de
	jp plazo_de_24		;40e1
escena_3_arranca_la_musica:		; Pone la melodia 0x88 y se da 0x50 cuadros
	ld a,088h		;40e4   ; A = 0x88, la melodia
	call 0c829h		;40e6
	ld a,050h		;40e9   ; (0xE004) := 0x50, el plazo
	ld (0e004h),a		;40eb
	jr remata_la_escena		;40ee
borra_y_sigue:		; Borra la pantalla antes de seguir
	call borra_la_pantalla		;40f0   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
remata_la_escena:		; Dibuja lo que toque y pasa al paso siguiente
	call monta_la_pantalla_de_titulo		;40f3
	jp pasa_al_paso_siguiente		;40f6
escena_4:		; El montaje del combate. El paso 1 monta al enemigo -por 0x6BFC si acaba de ganar, por 0x6BDF si no-, dibuja el escenario y coloca a los dos
	djnz L_4112		;40f9   ; el paso 1 sigue aqui
	ld a,(0e058h)		;40fb   ; (0xE058): puesto quiere decir que acaba de ganar
	and a			;40fe
	jr z,escena_4_si_no		;40ff
	call escribe_bonus_stage		;4101   ; monta el enemigo siguiente
	jr escena_4_si_no_2		;4104   ; DISCO: 20 bytes distintos del cartucho, con bytes de mas o de menos
escena_4_si_no:		; Dentro de escena_4
	call escribe_stage_y_el_numero		;4106   ; o el mismo otra vez
escena_4_si_no_2:		; Dentro de escena_4
	call dibuja_el_marcador		;4109   ; dibuja el escenario
	call monta_la_pantalla_de_combate		;410c   ; y coloca a los dos luchadores
	jp pasa_al_paso_siguiente		;410f
L_4112:
	djnz escena_4_paso_3		;4112
	ld hl,0e004h		;4114
	dec (hl)			;4117
	ret nz			;4118
	ld hl,038e0h		;4119   ; VRAM 0x38E0, una fila entera
	ld bc,00020h		;411c   ; 32 columnas
	xor a			;411f
	call 00056h		;4120   ; BIOS FILVRM - Fills VRAM with value | borrada
	call escribe_el_cuarto_sprite_por_aqui		;4123   ; prepara el combate
	call dibuja_el_templo		;4126   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | monta las fichas
	call escribe_el_nombre_del_oponente		;4129   ; y arranca
	jp pasa_al_paso_siguiente		;412c
escena_4_paso_3:		; Un paso vacio, solo para dejar pasar un cuadro
	djnz escena_4_paso_4		;412f
	jp pasa_al_paso_siguiente		;4131
escena_4_paso_4:		; Enciende la marca de 0xE053: el combate esta en marcha
	djnz escena_4_el_combate		;4134
	ld hl,0e053h		;4136   ; (0xE053) := 1
	ld (hl),001h		;4139
plazo_de_24:		; El plazo corriente entre escenas
	ld a,018h		;413b   ; A = 0x18, veinticuatro cuadros
pasa_a_la_escena_siguiente:		; Deja el plazo, sube 0xE000 y empieza por el paso cero
	ld (0e004h),a		;413d   ; (0xE004), el plazo
	ld hl,0e000h		;4140   ; HL = 0xE000, la escena
	inc (hl)			;4143   ; una escena mas
empieza_por_el_paso_cero:		; El paso y 0xE110 a cero
	xor a			;4144
	ld (0e001h),a		;4145   ; (0xE001) := 0, el paso
	ld (0e110h),a		;4148   ; (0xE110) := 0
	ret			;414b
escena_4_el_combate:		; El cuadro de combate: si 0xE01A esta a cero arranca la musica, y luego corre la cuenta atras de 0xE050 y el cuerpo de 0x55E0
	ld a,(0e01ah)		;414c   ; (0xE01A), la marca de la musica
	and a			;414f
	jr nz,escena_4_el_combate_si_no		;4150
	ld a,088h		;4152   ; A = 0x88, la melodia del combate
	call 0c829h		;4154   ; DISCO: 20 bytes distintos del cartucho, con bytes de mas o de menos
escena_4_el_combate_si_no:		; Dentro de escena_4_el_combate
	call corre_la_cuenta_atras		;4157   ; la cuenta atras
	ret p			;415a   ; con el resultado positivo, no se sigue
	ld hl,0e050h		;415b   ; HL = 0xE050, las vidas
	dec (hl)			;415e   ; una menos: se acabo el tiempo
	call L_55E0		;415f   ; el cuerpo del combate
	ld a,038h		;4162
	jp pon_el_plazo		;4164
escena_5:		; El final del combate: con 0xE00B puesto se va a la escena 8, y si no se espera a que 0xE053 se apague
	call un_cuadro_de_combate		;4167   ; lee los mandos
	ld a,(0e00bh)		;416a   ; (0xE00B), la marca del que ha ganado
	or a			;416d
	jr z,escena_5_si_no		;416e
	ld a,092h		;4170   ; A = 0x92, la melodia
	call 0c829h		;4172   ; DISCO: al gancho (suena) en vez de `call pon_la_melodia`
	ld a,008h		;4175   ; A = 8, la escena de haber ganado
	jr salta_a_la_escena		;4177
escena_5_si_no:		; Dentro de escena_5
	ld a,(0e053h)		;4179   ; (0xE053), la marca de combate en marcha
	or a			;417c
	ret nz			;417d
	jr plazo_de_24		;417e   ; DISCO: cambia en escena_5_si_no; en el cartucho, `jr plazo_de_24 / ld a,092h / call pon_la_melodia`
escena_6:		; Se acabo una vida: musica, y si quedan vidas se vuelve al combate
	ld a,092h		;4180   ; A = 0x92, la melodia
	call 0c829h		;4182
	ld a,(0e050h)		;4185   ; (0xE050), las vidas que quedan
	or a			;4188
	jr z,se_acabo_la_partida		;4189
vuelve_a_la_escena_4:		; Otra vez al combate
	ld a,004h		;418b   ; A = 4, la escena de combate
salta_a_la_escena:		; Deja la escena en 0xE000, el plazo en 0x18 y enciende 0xE053
	ld (0e000h),a		;418d   ; (0xE000), la escena
	ld a,018h		;4190
	ld (0e004h),a		;4192   ; (0xE004) := 0x18, el plazo
	ld a,001h		;4195
	ld (0e053h),a		;4197   ; (0xE053) := 1
	jr empieza_por_el_paso_cero		;419a   ; DISCO: cambia en salta_a_la_escena; en el cartucho, `jr empieza_por_el_paso_cero / call corre_la_cuenta_atras / ret p`
se_acabo_la_partida:		; Dibuja el guion de 0x5566 -el cartel del final-, cambia la musica y se va a la escena 6 con cinco pasos
	call corre_la_cuenta_atras		;419c   ; la cuenta atras
	ret p			;419f
	call L_55E0		;41a0   ; cierra el combate
	ld de,05566h		;41a3   ; DE = 0x5566, el cartel del final
	call dibuja_la_lista		;41a6
	ld a,08fh		;41a9   ; A = 0x8f, la melodia del final
	call 0c829h		;41ab
	xor a			;41ae
	ld (0e016h),a		;41af   ; (0xE016) := 0
	ld a,006h		;41b2
	ld (0e000h),a		;41b4   ; (0xE000) := 6
	ld a,005h		;41b7   ; A = 5, el paso
	jp pasa_a_la_escena_siguiente		;41b9
escena_7:		; Lee el mando desde 0xE080 y, si la escena ya no es la 7, baja el bit 6 de 0xE002 y vuelve a la melodia normal
	ld a,(0e080h)		;41bc   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | (0xE080), la entrada
	call L_4525		;41bf
	ld de,0e002h		;41c2   ; DE = 0xE002, la lectura del mando
	ld a,(0e000h)		;41c5   ; (0xE000), la escena
	cp 007h		;41c8
	jr z,escena_7_espera		;41ca
	ld a,(de)			;41cc
	and 0bfh		;41cd   ; el bit 6, fuera
	ld (de),a			;41cf
	pop de			;41d0   ; el retorno que puso 0x4041, tirado
	ld a,092h		;41d1   ; A = 0x92, la melodia
	jp 0c829h		;41d3   ; DISCO: al gancho (suena) en vez de `jp pon_la_melodia`
escena_7_espera:		; Espera a que la musica calle y a que el plazo se agote
	ld a,(0e01ah)		;41d6   ; (0xE01A), la marca de la musica
	and a			;41d9
	ret nz			;41da
	ld hl,0e004h		;41db   ; HL = 0xE004, el plazo
	dec (hl)			;41de   ; un cuadro menos
	ret nz			;41df
	ld a,(de)			;41e0
	and 0bfh		;41e1   ; el bit 6 de 0xE002, fuera
	ld (de),a			;41e3
	jp arranca_la_partida		;41e4
escena_8_ha_ganado:		; Da una vida, apunta el enemigo vencido y, pasado el quinto, sube el escalon de dificultad y da otra vuelta
	ld hl,0e050h		;41e7   ; HL = 0xE050, las vidas
	inc (hl)			;41ea   ; una mas
	ld a,(0e058h)		;41eb   ; (0xE058): si ya estaba puesta...
	and a			;41ee
	jr nz,sube_el_tope		;41ef
	ld a,(0e054h)		;41f1   ; (0xE054), el enemigo que toca
	cp 001h		;41f4   ; el primero...
	jr z,premio		;41f6
	cp 004h		;41f8   ; ...o el cuarto llevan premio
	jr nz,apunta_el_enemigo		;41fa
premio:		; Enciende 0xE058 y cambia la musica
	ld a,001h		;41fc   ; (0xE058) := 1
	ld (0e058h),a		;41fe
	ld a,088h		;4201   ; A = 0x88, la melodia
	call 0c829h		;4203   ; DISCO: al gancho (suena) en vez de `call pon_la_melodia`
	jr y_vuelve_al_combate		;4206
sube_el_tope:		; Sube 0xE057, con tope en cuatro
	ld a,(0e057h)		;4208   ; (0xE057)
	inc a			;420b   ; una mas
	cp 004h		;420c   ; el tope son cuatro
	jr c,sube_el_tope_si_no		;420e
	ld a,004h		;4210
sube_el_tope_si_no:		; Dentro de sube_el_tope
	ld (0e057h),a		;4212   ; guardadas
apunta_el_enemigo:		; Apaga 0xE058, suma uno en BCD a la vuelta de 0xE051 y pasa al enemigo siguiente; al quinto, sube el escalon de dificultad -con tope tres- y da una vuelta mas
	xor a			;4215
	ld (0e058h),a		;4216   ; (0xE058) := 0
	ld a,088h		;4219   ; A = 0x88, la melodia
	call 0c829h		;421b   ; DISCO: al gancho (suena) en vez de `call pon_la_melodia`
	inc hl			;421e
	ld a,(hl)			;421f
	add a,001h		;4220   ; (0xE051) sube uno...
	daa			;4222   ; ...en BCD, que es como se lleva la vuelta
	ld (hl),a			;4223
	ld hl,0e054h		;4224   ; HL = 0xE054, el enemigo
	ld a,(hl)			;4227
	inc a			;4228   ; el siguiente
	cp 005h		;4229   ; pasado el quinto, se da la vuelta
	jr c,guarda_el_enemigo		;422b
	ld a,(0e056h)		;422d   ; (0xE056), el escalon de dificultad
	inc a			;4230
	cp 004h		;4231   ; con tope en tres
	jr c,guarda_el_escalon		;4233
	ld a,003h		;4235
guarda_el_escalon:		; El escalon nuevo
	ld (0e056h),a		;4237
	ld a,(0e059h)		;423a   ; (0xE059), la vuelta
	inc a			;423d
	and 003h		;423e   ; de cuatro en cuatro
	ld (0e059h),a		;4240
	xor a			;4243
guarda_el_enemigo:		; El enemigo que toca ahora
	ld (hl),a			;4244
y_vuelve_al_combate:		; Borra 0xE00B y se va a la escena 4
	xor a			;4245
	ld (0e00bh),a		;4246   ; (0xE00B) := 0
	jp vuelve_a_la_escena_4		;4249
borra_la_ram_del_combate:		; Pone a cero los 235 bytes de 0xE049, que es todo el estado del combate, propagando un cero con ldir
	ld hl,0e049h		;424c   ; HL = 0xE049
	ld bc,000ebh		;424f   ; 235 bytes
	ld d,h			;4252   ; DE = HL+1: el destino va un byte por delante
	ld e,l			;4253
	inc e			;4254
	ld (hl),000h		;4255
	ldir		;4257
	ld hl,0426ah		;4259
	ld de,0e050h		;425c
	ld bc,00004h		;425f
	ldir		;4262
	ld a,003h		;4264
	ld (0e011h),a		;4266
	ret			;4269

; ----------------------------------------------------------------------
; DATOS estado_inicial: Los cuatro bytes con los que arranca una partida, que
;   0x4259 copia a 0xE050: TRES vidas, la vuelta en 1, el proximo premio de
;   vida extra en 2 y 0xE053 en 2
;   0x426a..0x426e  (4 bytes)
DATA_estado_inicial:
	defb 003h,001h,002h,002h	; 426a

; ======================================================================
; CODIGO 0x426e..0x4433  (453 bytes)
; ======================================================================


monta_la_partida:		; Deja el combate listo: borra 0xE013 y 0xE00C, saca de 0xE016 el enemigo que toca, le da la vuelta a esa marca, y monta escenario, luchadores y fichas
	xor a			;426e
	ld (0e013h),a		;426f   ; (0xE013) := 0
	ld (0e00ch),a		;4272   ; (0xE00C) := 0
	ld hl,0e016h		;4275   ; HL = 0xE016
	ld a,(hl)			;4278
	ld (0e054h),a		;4279   ; (0xE054), el enemigo que toca
	and a			;427c
	ld a,001h		;427d   ; A = 1 si estaba a cero...
	jr z,monta_la_partida_si_no		;427f
	xor a			;4281   ; ...y 0 si no: la marca se da la vuelta
monta_la_partida_si_no:		; Dentro de monta_la_partida
	ld (hl),a			;4282
	call monta_la_pantalla_de_combate		;4283   ; coloca a los dos luchadores
	call escribe_el_cuarto_sprite_por_aqui		;4286   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | prepara el combate
	call dibuja_el_marcador		;4289   ; dibuja el marcador
	call dibuja_el_templo		;428c   ; y el escenario
	jp escribe_el_nombre_del_oponente		;428f
corre_la_cuenta_atras:		; Baja el reloj del combate. 0xE003 es el contador de cuadros y 0xE004 los segundos; cuando 0xE004 se pasa de cero devuelve el signo puesto, que es como los que llaman se enteran de que se acabo el tiempo. Cada segundo borra una fila mas de la barra del reloj y la va vaciando de arriba abajo
	ld hl,0e003h		;4292   ; HL = 0xE003, los cuadros
	dec (hl)			;4295   ; uno menos
	inc hl			;4296
	dec (hl)			;4297   ; y un segundo menos
	ret m			;4298   ; pasado de cero, se acabo el tiempo
	ld a,017h		;4299   ; 0x17 menos lo que queda: cuanto se ha gastado
	sub (hl)			;429b
	ld hl,001c0h		;429c   ; HL = 0x01C0, la esquina de la barra
	add a,002h		;429f   ; dos mas
	add a,l			;42a1
	ld l,a			;42a2
	add hl,hl			;42a3   ; por 32: cinco veces doblado
	add hl,hl			;42a4
	add hl,hl			;42a5
	add hl,hl			;42a6
	add hl,hl			;42a7
	ld bc,00020h		;42a8   ; 32 columnas
	xor a			;42ab
	call 00056h		;42ac   ; BIOS FILVRM - Fills VRAM with value | borradas
devuelve_el_reloj_al_tope:		; Repone los 32 tramos de la barra al valor 0xE0
	ld b,020h		;42af   ; 32 tramos
	ld hl,0e0b0h		;42b1   ; HL = 0xE0B0, la barra
un_tramo_del_reloj:		; El tope, y cuatro bytes hasta el siguiente
	ld (hl),0e0h		;42b4   ; el tope
	ld a,004h		;42b6
	call suma_a_hl		;42b8   ; cuatro bytes por tramo
	djnz un_tramo_del_reloj		;42bb   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call vuelca_los_sprites		;42bd   ; y se redibuja
	xor a			;42c0
	ret			;42c1
suma_a_la_puntuacion:		; Suma DE a la puntuacion de tres bytes de 0xE049, en BCD. Si con eso pasa del tercer byte, la puntuacion y el record se clavan en 999999; y si pasa del umbral de 0xE052, se regala una vida y el umbral sube dos, hasta que pasa de 6 y ya no se regalan mas
	ld a,(0e002h)		;42c2   ; (0xE002), la lectura del mando
	add a,a			;42c5   ; su bit 7...
	ret p			;42c6   ; ...puesto quiere decir que no se suma
	ld hl,0e049h		;42c7   ; HL = 0xE049, la puntuacion
	ld a,(hl)			;42ca
	add a,e			;42cb   ; mas el byte bajo...
	daa			;42cc   ; ...en BCD
	ld (hl),a			;42cd
	ld e,a			;42ce
	inc l			;42cf
	ld a,(hl)			;42d0
	adc a,d			;42d1   ; y el de en medio, con el acarreo
	daa			;42d2
	ld (hl),a			;42d3
	ld d,a			;42d4
	inc hl			;42d5
	jr nc,mira_si_hay_record		;42d6
	ld a,(hl)			;42d8
	add a,001h		;42d9   ; y el alto
	daa			;42db
	ld (hl),a			;42dc
	jr nc,mira_si_toca_vida_extra		;42dd
	ld bc,09999h		;42df   ; pasado el tope, todo a 999999
	ld (0e043h),bc		;42e2   ; la puntuacion
	ld (0e044h),bc		;42e6   ; y el record
	jr escribe_el_record		;42ea
mira_si_toca_vida_extra:		; El umbral de 0xE052 sube de dos en dos en BCD; pasado el 6 ya no se regalan mas vidas
	ld a,(0e052h)		;42ec   ; (0xE052), el umbral
	cp 006h		;42ef   ; pasado el 6, ya no hay mas premios
	jr nc,mira_si_hay_record		;42f1
	cp (hl)			;42f3   ; y la puntuacion tiene que haberlo alcanzado
	jr nc,mira_si_hay_record		;42f4
	push de			;42f6
	push hl			;42f7
	add a,002h		;42f8   ; dos mas...
	daa			;42fa   ; ...en BCD
	jr nc,mira_si_toca_vida_extra_si_no		;42fb
	ld a,0ffh		;42fd   ; y con tope en 0xFF
mira_si_toca_vida_extra_si_no:		; Dentro de mira_si_toca_vida_extra
	ld (0e052h),a		;42ff   ; el umbral nuevo
	ld hl,0e050h		;4302   ; HL = 0xE050, las vidas
	inc (hl)			;4305   ; una mas
	call escribe_las_vidas		;4306   ; repintadas
	ld a,005h		;4309   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | A = 5, el sonido del premio
	call 0c829h		;430b
	pop hl			;430e
	pop de			;430f
mira_si_hay_record:		; Compara la puntuacion con el record de 0xE043/0xE045 y, si lo pasa, lo sustituye
	ld a,(0e045h)		;4310   ; (0xE045), el byte alto del record
	ld b,(hl)			;4313   ; contra el de la puntuacion
	sub b			;4314
	jr c,mira_si_hay_record_si_no		;4315
	jr nz,escribe_la_puntuacion		;4317
	ld hl,(0e043h)		;4319   ; (0xE043), los dos bajos del record
	sbc hl,de		;431c   ; contra los de la puntuacion
	jr nc,escribe_la_puntuacion		;431e
mira_si_hay_record_si_no:		; Dentro de mira_si_hay_record
	ld (0e043h),de		;4320   ; el record nuevo
	ld a,b			;4324
	ld (0e045h),a		;4325   ; y su byte alto
	jr escribe_el_record		;4328
dibuja_el_marcador:		; Pinta los cuatro rotulos fijos del marcador -HI SCORE, STAGE, SCORE y REST-, las vidas, la vuelta y las dos cifras del record
	ld de,05511h		;432a   ; DE = 0x5511, la lista de los rotulos
	call dibuja_la_lista		;432d   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call escribe_las_vidas		;4330   ; las vidas
	call escribe_la_vuelta		;4333   ; la vuelta
escribe_el_record:		; Los tres bytes del record, en la fila 0x382C
	ld de,0e045h		;4336   ; DE = 0xE045, el byte alto del record
	ld hl,0382ch		;4339   ; HL = VRAM 0x382C
	call seis_cifras		;433c
escribe_la_puntuacion:		; Los tres bytes de la puntuacion, en la fila 0x3822
	ld hl,03822h		;433f   ; HL = VRAM 0x3822
	ld de,0e04bh		;4342   ; DE = 0xE04B, el byte alto de la puntuacion
seis_cifras:		; Tres bytes, seis cifras, con los ceros de delante tapados
	ld b,003h		;4345   ; B = 3 bytes
	jr empieza_tapando		;4347
escribe_la_vuelta:		; La vuelta de 0xE051, dos cifras, y esta SIN tapar los ceros
	ld hl,0381bh		;4349   ; HL = VRAM 0x381B
dos_cifras_sin_tapar:		; Un solo byte y con C ya a 0xFF: los ceros se ven
	ld de,0e051h		;434c   ; DE = 0xE051, la vuelta
	ld b,001h		;434f   ; un byte, dos cifras
	ld c,0ffh		;4351   ; C = 0xFF: nada se tapa
	jr escribe_una_pareja_de_cifras		;4353
empieza_tapando:		; C a cero: los ceros de delante se escriben como hueco
	ld c,000h		;4355   ; C = 0, la mascara que tapa
escribe_una_pareja_de_cifras:		; El nibble alto y luego el bajo, cada uno como tile 0x10 + cifra, y en cuanto sale una cifra que no es cero la mascara se abre
	ld a,(de)			;4357   ; A = el byte de la pareja
	rra			;4358   ; cuatro rotaciones: el nibble alto abajo
	rra			;4359
	rra			;435a
	rra			;435b
	and 00fh		;435c
	jr z,escribe_una_pareja_de_cifras_si_no		;435e   ; si no es cero...
	ld c,0ffh		;4360   ; ...la mascara se abre y ya no se tapa nada
escribe_una_pareja_de_cifras_si_no:		; Dentro de escribe_una_pareja_de_cifras
	add a,010h		;4362   ; tile 0x10 + la cifra
	and c			;4364   ; tapado o no, segun la mascara
	call 0004dh		;4365   ; BIOS WRTVRM - Writes data in VRAM | escrito en la VRAM
	inc hl			;4368
	djnz y_ahora_el_nibble_bajo		;4369   ; en el ultimo byte...
	ld c,0ffh		;436b   ; ...la mascara se abre siempre: el cero de las unidades se ve
y_ahora_el_nibble_bajo:		; La segunda cifra de la pareja
	inc b			;436d
	ld a,(de)			;436e   ; el byte otra vez
	and 00fh		;436f   ; su nibble bajo
	jr z,y_ahora_el_nibble_bajo_si_no		;4371
	ld c,0ffh		;4373   ; la mascara se abre
y_ahora_el_nibble_bajo_si_no:		; Dentro de y_ahora_el_nibble_bajo
	add a,010h		;4375   ; tile 0x10 + la cifra
	and c			;4377
	call 0004dh		;4378   ; BIOS WRTVRM - Writes data in VRAM | escrito
	dec de			;437b   ; el byte anterior: se va de mas a menos peso
	inc hl			;437c
	djnz escribe_una_pareja_de_cifras		;437d
	ret			;437f
escribe_las_vidas:		; Una sola cifra, la de 0xE050, en la fila 0x383A
	ld hl,0383ah		;4380   ; HL = VRAM 0x383A
	ld a,(0e050h)		;4383   ; (0xE050), las vidas
	add a,010h		;4386   ; tile 0x10 + la cifra
	jp 0004dh		;4388   ; BIOS WRTVRM - Writes data in VRAM
monta_la_pantalla_de_titulo:		; El fondo y el rotulo
	call borra_y_dibuja_el_fondo		;438b   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	jp dibuja_los_rotulos_del_titulo		;438e
borra_y_dibuja_el_fondo:		; Pone el registro 7 a 0xE0, monta el combate y dibuja los dos guiones del fondo
	ld b,0e0h		;4391   ; B = 0xE0, el color de borde
	call escribe_el_registro_7		;4393   ; al registro 7 del VDP
	call L_55E0		;4396
dibuja_los_dos_guiones_del_fondo:		; El de 0x57A0 en la VRAM 0x2600 y el de 0x5799 en la 0x0600: los patrones y sus colores
	ld hl,02600h		;4399   ; HL = VRAM 0x2600, los patrones
	ld de,057a0h		;439c   ; DE = 0x57A0, su guion
	call dibuja_el_guion_en_el_puerto_cero		;439f
	ld hl,00600h		;43a2   ; HL = VRAM 0x0600, los colores
	ld de,05799h		;43a5   ; DE = 0x5799, su guion
	jp dibuja_el_guion_en_el_puerto_cero		;43a8
dibuja_los_rotulos_del_titulo:		; DOS listas, no tres: la de 0x58B4, que es el logotipo del juego en treinta y seis tiles, y la de 0x5546, que trae el PUSH SPACE KEY y el copyright. Sale siempre con A a cero y, por tanto, con el acarreo borrado
	ld de,058b4h		;43ab   ; DE = 0x58B4
	call dibuja_la_lista		;43ae   ; dibujada
	ld de,05546h		;43b1   ; DE = 0x5546
	call dibuja_la_lista		;43b4
	xor a			;43b7
	ret			;43b8
borra_la_pantalla:		; Repone el reloj y pone a cero las 768 posiciones de la tabla de nombres
	call devuelve_el_reloj_al_tope		;43b9   ; el reloj, al tope
	ld hl,03800h		;43bc   ; HL = VRAM 0x3800, la tabla de nombres
	ld bc,00300h		;43bf   ; 768 posiciones
	xor a			;43c2
	jp 00056h		;43c3   ; BIOS FILVRM - Fills VRAM with value | a cero
copia_poniendo_b_a_cero:		; Pone SOLO el byte alto de la cuenta a cero y deja el bajo como venga, asi que copia los C bytes que traiga quien llama. Serian 256 unicamente si C entrase valiendo cero, y el unico que entra por aqui -0x5383- trae en C la anchura de la fila que esta dibujando
	ld b,000h		;43c6   ; solo el byte alto de la cuenta; C ya trae la anchura
copia_a_vram:		; BC bytes de (HL) a la VRAM que trae DE
	ex de,hl			;43c8
	jp 0005ch		;43c9   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM lo hace todo
encadena_el_guion:		; El comando 0x80: lee del propio guion la direccion de VRAM nueva -BYTE BAJO PRIMERO, como en King's Valley- y sigue dibujando ahi
	ex de,hl			;43cc   ; HL = el guion
	ld e,(hl)			;43cd   ; E = el byte bajo de la direccion
	inc hl			;43ce
	ld d,(hl)			;43cf   ; D = el alto
	ex de,hl			;43d0   ; y cambiados: HL la direccion, DE el guion
	inc de			;43d1   ; el guion, dos bytes mas alla
dibuja_el_guion:		; Arma la escritura en HL y ejecuta el guion de DE
	call arma_la_escritura		;43d2   ; arma la escritura y deja el puerto en C'
lee_un_comando_del_guion:		; El cuerpo del interprete. Un byte por vuelta: los siete bits bajos son la cuenta, y si el byte crudo es igual a ella -o sea si el bit 7 estaba a cero- es un relleno; si no, una copia cruda. La cuenta a cero es fin o encadenado
	ld a,(de)			;43d5   ; A = el byte de comando
	and 07fh		;43d6   ; los siete bits de cuenta
	ld b,a			;43d8   ; B = la cuenta
	ld a,(de)			;43d9   ; y A se queda el byte crudo
	inc de			;43da
	jr z,fin_o_encadena		;43db   ; cuenta cero: fin o encadenado
	cp b			;43dd   ; iguales quiere decir bit 7 a cero: relleno
	jr z,relleno		;43de
copia_cruda:		; B bytes del guion al puerto de datos, tal cual
	ld a,(de)			;43e0   ; el byte del guion
	inc de			;43e1
	exx			;43e2
	out (c),a		;43e3   ; al VDP
	exx			;43e5
	djnz copia_cruda		;43e6   ; hasta agotar la cuenta
	jr lee_un_comando_del_guion		;43e8
relleno:		; Un byte repetido B veces
	ld a,(de)			;43ea   ; el byte que se repite
	inc de			;43eb
escribe_el_relleno:		; B veces, con un `push hl / pop hl` de por medio que hace de espera: el VDP necesita unos ciclos entre byte y byte
	exx			;43ec
	out (c),a		;43ed   ; al VDP
	exx			;43ef
	push hl			;43f0   ; doce ciclos de espera para el VDP
	pop hl			;43f1
	djnz escribe_el_relleno		;43f2   ; hasta agotar la cuenta
	jr lee_un_comando_del_guion		;43f4
fin_o_encadena:		; Con la cuenta a cero: 0x00 acaba el guion y 0x80 encadena
	cp b			;43f6   ; 0x00 exacto: fin
	jr nz,encadena_el_guion		;43f7   ; y si no, era 0x80: encadena
	ei			;43f9
	ret			;43fa
dibuja_el_guion_en_el_puerto_cero:		; Como dibuja_el_guion pero con C a cero
	ld c,000h		;43fb   ; C = 0
	jr dibuja_el_guion		;43fd
arma_la_escritura:		; SETWRT en HL y el puerto de datos, del byte 0x0006 de la BIOS, en el C del juego alterno: asi el bucle del guion puede sacar bytes sin tocar los registros normales
	ex af,af'			;43ff
	call 00053h		;4400   ; BIOS SETWRT - Enables VDP to write | arma la escritura en la VRAM
	exx			;4403
	ld a,(00006h)		;4404   ; (0x0006) de la BIOS: el puerto de datos
	ld c,a			;4407   ; a C', el del juego alterno
	exx			;4408
	ex af,af'			;4409
	ret			;440a
refleja_varias_filas:		; Refleja C filas de tiles, subiendo 0x20 cada vez
	call refleja_una_fila		;440b
	ld a,020h		;440e   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | 0x20 hasta la fila siguiente
	call suma_a_de		;4410
	dec c			;4413   ; una fila menos
	jr nz,refleja_varias_filas		;4414
	ret			;4416
refleja_una_fila:		; Lee dieciseis bytes de la VRAM, les da la vuelta bit a bit y los escribe donde diga HL. Es como el cartucho consigue el luchador mirando al otro lado sin gastar un solo byte de dibujo mas
	push de			;4417   ; la fila, a salvo
dieciseis_bytes:		; Dieciseis, que son dos tiles de alto
	ld b,010h		;4418   ; dieciseis bytes
refleja_un_byte:		; Leer, dar la vuelta, escribir
	call 0004ah		;441a   ; BIOS RDVRM - Reads the content of VRAM | lee el byte de la VRAM
	call da_la_vuelta_al_byte		;441d   ; le da la vuelta bit a bit
	ex de,hl			;4420
	call 0004dh		;4421   ; BIOS WRTVRM - Writes data in VRAM | y lo escribe en el otro sitio
	ex de,hl			;4424
	inc e			;4425   ; origen y destino, uno mas
	inc hl			;4426
	djnz refleja_un_byte		;4427
	ld a,e			;4429   ; 0x20 atras
	sub 020h		;442a
	ld e,a			;442c
	bit 4,e		;442d   ; su bit 4 dice si quedan filas
	jr z,dieciseis_bytes		;442f
	pop de			;4431
	ret			;4432

; ----------------------------------------------------------------------
; DATOS resto_448a: Cinco bytes entre dos rutinas. Decodifican como codigo
;   -`ld a,(de) / inc de / bit 0,c / ret z`- y estan pegados al final de
;   refleja_una_fila, pero ningun salto ni llamada de toda la ROM aterriza en
;   ellos: son restos
;   0x4433..0x4438  (5 bytes)
DATA_resto_448a:
	defb 01ah,013h,0cbh,041h,0c8h	; 4433

; ======================================================================
; CODIGO 0x4438..0x44a5  (109 bytes)
; ======================================================================


da_la_vuelta_al_byte:		; Invierte los ocho bits de A: los saca por abajo de C con `rr` y los mete por abajo de A con `rla`, ocho veces
	push bc			;4438
	ld c,a			;4439   ; C = el byte a invertir
	ld b,008h		;443a   ; ocho bits
un_bit_al_reves:		; Sale por abajo y entra por abajo, que es lo que le da la vuelta
	rr c		;443c   ; el bit de menos peso, al acarreo
	rla			;443e   ; y del acarreo al de menos peso de A
	djnz un_bit_al_reves		;443f
	pop bc			;4441
	ret			;4442
dibuja_la_lista_sin_encadenar:		; Entra directamente en el cuerpo, con la lista ya apuntada por DE
	ld c,0ffh		;4443   ; C = 0xFF: se escribe lo que diga la lista
	jr lee_un_tile_de_la_lista		;4445
dibuja_la_lista:		; Dibuja una lista de tiles: escribe lo que diga
	ld c,0ffh		;4447   ; C = 0xFF, la mascara abierta
encadena_la_lista:		; El comando 0xFE: lee la direccion de VRAM nueva -byte bajo primero- y sigue ahi
	ex de,hl			;4449   ; HL = la lista
	ld e,(hl)			;444a   ; E = el byte bajo de la direccion
	inc hl			;444b
	ld d,(hl)			;444c   ; D = el alto
	ex de,hl			;444d   ; cambiados
	inc de			;444e   ; la lista, dos bytes mas alla
lee_un_tile_de_la_lista:		; Un byte por vuelta. 0xFF acaba y 0xFE encadena; el resto es el tile, pasado por la mascara de C
	ld a,(de)			;444f   ; el byte de la lista
	inc de			;4450
	ld b,a			;4451   ; B se lo queda
	inc b			;4452   ; 0xFF: fin de la lista
	ret z			;4453
	inc b			;4454   ; 0xFE: encadena
	jr z,encadena_la_lista		;4455
	and c			;4457   ; por la mascara: 0xFF lo deja pasar y 0x00 escribe un hueco
	call 0004dh		;4458   ; BIOS WRTVRM - Writes data in VRAM | escrito en la VRAM
	inc hl			;445b   ; la posicion siguiente
	jr lee_un_tile_de_la_lista		;445c
borra_la_lista:		; La misma lista, pero con la mascara cerrada: donde habia tiles quedan huecos
	ld c,000h		;445e   ; C = 0, la mascara cerrada
	jr encadena_la_lista		;4460
rellena_los_tres_tercios:		; Rellena el mismo bloque en los tres tercios de SCREEN 2, subiendo 0x800 cada vez
	ld d,003h		;4462   ; tres tercios
un_tercio_relleno:		; FILVRM y 0x800 mas
	push bc			;4464
	push de			;4465
	call 00056h		;4466   ; BIOS FILVRM - Fills VRAM with value | relleno
	ld de,00800h		;4469   ; 0x800: el tercio siguiente
	add hl,de			;446c
	pop de			;446d
	pop bc			;446e
	dec d			;446f   ; un tercio menos
	jr nz,un_tercio_relleno		;4470
	ret			;4472
dibuja_en_dos_tercios:		; El mismo guion en los dos primeros tercios
	ld b,002h		;4473   ; dos tercios
	jr un_tercio_dibujado		;4475
dibuja_en_los_tres_tercios:		; Y en los tres
	ld b,003h		;4477   ; tres tercios
un_tercio_dibujado:		; El guion, y 0x800 mas
	push bc			;4479
	push de			;447a
	call dibuja_el_guion_en_el_puerto_cero		;447b   ; el guion en este tercio
	ld de,00800h		;447e   ; 0x800: el tercio siguiente
	add hl,de			;4481
	pop de			;4482
	pop bc			;4483
	djnz un_tercio_dibujado		;4484   ; un tercio menos
	ret			;4486
L_4487:
	call 0c895h		;4487   ; DISCO: al gancho (inicia_scc) en vez de el cartucho
	ld de,00000h		;448a   ; DE = VRAM 0x0000
	ld bc,04000h		;448d   ; los 16 KB enteros
	xor a			;4490
	call 00056h		;4491   ; BIOS FILVRM - Fills VRAM with value | a cero
carga_los_registros_del_vdp:		; Los ocho valores de 0x44A5, de R0 a R7
	ld hl,044a5h		;4494   ; HL = la tabla de registros
	ld d,008h		;4497   ; ocho
	ld c,000h		;4499   ; empezando por el R0
un_registro_del_vdp:		; Valor y numero, y a por el siguiente
	ld b,(hl)			;449b   ; B = el valor
	call 00047h		;449c   ; BIOS WRTVDP - Writes data in the VDP-register | WRTVDP lo escribe
	inc hl			;449f
	inc c			;44a0   ; el registro siguiente
	dec d			;44a1   ; uno menos
	jr nz,un_registro_del_vdp		;44a2
	ret			;44a4

; ----------------------------------------------------------------------
; DATOS tabla_registros_vdp: Los ocho valores crudos de R0 a R7 que carga
;   0x4494: 02 E2 0E 7F 07 76 03 E0. Son los MISMOS que los de King's Valley y
;   Konami's Baseball salvo R7, el color de borde. El mapa de VRAM entero sale
;   de aqui: R2 = 0x0E pone la tabla de NOMBRES en 0x3800; R3 = 0x7F y R4 =
;   0x07 no son direcciones sino base y mascara, y dicen COLOR en 0x0000 y
;   PATRON en 0x2000, al reves de lo habitual; R5 = 0x76 pone los ATRIBUTOS de
;   sprite en 0x3b00 y R6 = 0x03 los PATRONES de sprite en 0x1800; y R1 =
;   0xE2, con el bit 1 puesto y el 0 a cero, quiere decir sprites de 16x16 sin
;   ampliar
;   0x44a5..0x44ad  (8 bytes)
DATA_tabla_registros_vdp:
	defb 002h,0e2h,00eh,07fh,007h,076h,003h,0e0h	; 44a5  .....v..

; ======================================================================
; CODIGO 0x44ad..0x45af  (258 bytes)
; ======================================================================


escribe_el_registro_7:		; El color de borde y de fondo, que el juego cambia varias veces
	ld c,007h		;44ad   ; C = 7, el registro
	jp 00047h		;44af   ; BIOS WRTVDP - Writes data in the VDP-register
lee_el_joystick:		; El puerto A del joystick, por el PSG. Selecciona el puerto con el registro 15 y lee el 14; los seis bits bajos, invertidos, son arriba, abajo, izquierda, derecha y los dos disparos
	ld e,08fh		;44b2   ; E = 0x8F al registro 15: puerto A seleccionado
	ld a,00fh		;44b4
	call 00093h		;44b6   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,00eh		;44b9   ; y a leer el registro 14
	di			;44bb   ; sin interrupciones mientras se lee el PSG
	call 00096h		;44bc   ; BIOS RDPSG - Reads value from PSG-register
	ei			;44bf
	cpl			;44c0   ; el PSG da los botones a cero: invertidos
	and 03fh		;44c1   ; y solo los seis bits que hay
	ret			;44c3
L_44C4:
	call lee_el_joystick		;44c4   ; el joystick
	push af			;44c7   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call lee_el_teclado		;44c8   ; y el teclado
	pop hl			;44cb
	or h			;44cc   ; los dos juntos, que da igual con cual se juegue
	ld hl,0e002h		;44cd
	bit 6,(hl)		;44d0   ; el bit 6 de 0xE002: hay alguien jugando
	call z,se_inventa_los_mandos		;44d2   ; y si no, los mandos se los inventa la demo
	ld hl,0e00ah		;44d5   ; HL = 0xE00A, el estado del cuadro anterior
	ld c,(hl)			;44d8
	ld (hl),a			;44d9
	xor c			;44da   ; lo que ha cambiado...
	and (hl)			;44db   ; ...y de eso, lo que esta pulsado ahora: los flancos
	dec hl			;44dc
	ld (hl),a			;44dd   ; a 0xE009
	inc hl			;44de
	ld a,(hl)			;44df
	ret			;44e0
lee_el_teclado:		; Las teclas, de las filas 7 y 8 de la matriz, colocadas en los mismos bits que el joystick. Las cinco rotaciones no son adorno: son lo que lleva cada tecla a su bit
	ld a,007h		;44e1   ; la fila 7 de la matriz
	call 00141h		;44e3   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	cpl			;44e6   ; la matriz da las teclas a cero: invertida
	rrca			;44e7   ; una rotacion, y el bit 6 -SELECT- cae en el 5, el del disparo B
	and 020h		;44e8
	ld e,a			;44ea
	ld a,008h		;44eb   ; la fila 8
	call 00141h		;44ed   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	cpl			;44f0   ; invertida tambien
	rrca			;44f1
	rrca			;44f2   ; dos rotaciones: LEFT, que era el bit 4, cae en el 2
	ld b,a			;44f3
	and 004h		;44f4   ; y ese es el unico que se coge de aqui
	or e			;44f6   ; con el disparo B de antes
	ld c,a			;44f7
	ld a,b			;44f8
	rrca			;44f9   ; dos rotaciones mas, cuatro en total
	rrca			;44fa
	ld b,a			;44fb
	and 018h		;44fc   ; RIGHT cae en el 3 y SPACE, dando la vuelta, en el 4
	or c			;44fe
	ld c,a			;44ff
	ld a,b			;4500
	rrca			;4501   ; la quinta: UP cae en el 0 y DOWN en el 1
	and 003h		;4502   ; los dos de arriba y abajo
	or c			;4504   ; y con todo lo demas
	ret			;4505
se_inventa_los_mandos:		; Lo que hace de jugador en la secuencia de atraccion: cada vez que 0xE013 llega a cero, sube 0xE00C y se da otros 0x20 cuadros
	ld hl,0e00ch		;4506   ; HL = 0xE00C, la posicion en la lista
	ld a,(0e013h)		;4509   ; el plazo
	or a			;450c
	jr nz,baja_el_plazo_de_la_atraccion		;450d   ; con plazo, no se cambia
	inc (hl)			;450f   ; una posicion mas
	ld a,020h		;4510   ; y otros 0x20 cuadros
baja_el_plazo_de_la_atraccion:		; Guarda A menos uno en 0xE013 y con lo que traiga 0xE00C busca en la lista de 0x5589; el 0xFF del final marca 0xE106
	dec a			;4512   ; un cuadro menos
	ld (0e013h),a		;4513   ; el plazo, guardado
	ld a,(hl)			;4516   ; la posicion en la lista
	ld hl,05589h		;4517   ; la lista de la atraccion
	call suma_a_hl		;451a   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(hl)			;451d
	cp 0ffh		;451e   ; el 0xFF cierra la vuelta
	ret nz			;4520
	ld (0e106h),a		;4521   ; y queda apuntado en 0xE106
	ret			;4524
L_4525:
	call lee_el_joystick		;4525   ; el joystick
	ld d,a			;4528   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call lee_el_teclado		;4529   ; y el teclado
	or d			;452c
	ld hl,0e040h		;452d   ; HL = 0xE040, el estado de este lector
	ld c,(hl)			;4530
	ld (hl),a			;4531   ; el nuevo entra...
	inc hl			;4532
	ld (hl),c			;4533   ; ...y el viejo pasa a 0xE041
	ld b,a			;4534
	xor c			;4535   ; lo que ha cambiado...
	and b			;4536   ; ...y esta pulsado: los flancos
	ret z			;4537   ; sin nada nuevo, no hay mas que hacer
	ld b,a			;4538
	xor a			;4539
	ld (0e004h),a		;453a   ; el plazo, a cero
	ld a,001h		;453d
	ld hl,0e000h		;453f   ; y con la escena 1 en marcha...
	cp (hl)			;4542
	jr nz,mira_si_arranca_la_partida_si_no		;4543
	ld a,b			;4545
	cp 010h		;4546   ; ...hace falta el bit 4 o mas, o sea el disparo
	ret c			;4548
	ld a,040h		;4549   ; el bit 6 de 0xE002: ya hay alguien jugando
	ld (0e002h),a		;454b
	ld hl,00003h		;454e   ; escena 3 y paso 0, de una tacada
	ld (0e000h),hl		;4551
	ret			;4554
mira_si_arranca_la_partida_si_no:		; Dentro de mira_si_arranca_la_partida
	ld (hl),a			;4555   ; y si no era la escena 1, se pone la 1 y a seguir
	jp borra_y_sigue		;4556
arranca_la_subida:		; Prepara la figura que sube por la portada: diecisiete pasos en 0xE00D, la posicion de partida en 0xE00E -la VRAM 0x3AAA, o sea la fila 21 columna 10- y el borde en 0xE4
	ld a,011h		;4559   ; diecisiete pasos
	ld (0e00dh),a		;455b
	ld hl,03aaah		;455e   ; VRAM 0x3AAA: fila 21, columna 10
	ld (0e00eh),hl		;4561
	ld b,0e4h		;4564   ; B = 0xE4 al registro 7, el color de borde
	jp escribe_el_registro_7		;4566
sube_un_paso:		; Un paso de la figura de la portada: sube una fila y se redibuja con tiles correlativos, tres arriba, once en medio y doce abajo, empezando por el 0x40. Debajo borra doce, que es el rastro que deja al subir. Vuelve con Z puesto cuando se agotan los diecisiete pasos de 0xE00D
	ld hl,(0e00eh)		;4569   ; la posicion de ahora
	ld de,0ffe0h		;456c   ; menos 0x20, o sea una fila mas arriba
	add hl,de			;456f
	ld (0e00eh),hl		;4570
	ld a,040h		;4573   ; A = 0x40, el primer tile
	ld b,003h		;4575   ; tres en la primera fila
	call escribe_tiles_correlativos		;4577
	ld bc,00b0ch		;457a   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | once en la segunda y doce en la tercera
	call escribe_tiles_correlativos		;457d
	ld b,c			;4580
	call escribe_tiles_correlativos		;4581
	xor a			;4584   ; y debajo, doce a cero: el rastro
	call 00056h		;4585   ; BIOS FILVRM - Fills VRAM with value
	ld hl,0e00dh		;4588   ; un paso menos de los diecisiete
	dec (hl)			;458b
	ret			;458c
escribe_tiles_correlativos:		; B tiles seguidos a partir de A, y devuelve HL apuntando a la fila de abajo
	push hl			;458d   ; la fila, a salvo
escribe_tiles_correlativos_otra_vuelta:		; Dentro de escribe_tiles_correlativos
	call 0004dh		;458e   ; BIOS WRTVRM - Writes data in VRAM | el tile
	inc hl			;4591
	inc a			;4592   ; y el siguiente numero
	djnz escribe_tiles_correlativos_otra_vuelta		;4593
	pop de			;4595
	ld hl,00020h		;4596   ; 0x20 mas: la fila de abajo
	add hl,de			;4599
	ret			;459a
un_cuadro_de_combate:		; El cuadro entero de la partida. Cada dos cuadros llama a 0x6B0C, siempre a 0x4ACC, y luego reparte por 0xE110 entre las siete rutinas de la tabla de 0x45AF
	ld a,(0e003h)		;459b   ; el contador de cuadros
	bit 0,a		;459e   ; su bit 0: uno de cada dos
	call z,acerca_el_reloj_a_su_tope		;45a0
	call apunta_los_puntos_del_golpe		;45a3   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,(0e110h)		;45a6   ; 0xE110 dice cual de los siete
	ld hl,045afh		;45a9
	call despacha_por_la_tabla_de_al_lado		;45ac   ; y a repartir por la tabla de al lado

; ----------------------------------------------------------------------
; DATOS tabla_de_saltos_45af: Tabla de saltos de la despachadora 0x4037 tras
;   el call de 0x45AC: 7 punteros a rutinas (0x45BD, 0x46F5, 0x4754, 0x47CA,
;   0x4833, 0x4896, 0x4929)
;   0x45af..0x45bd  (14 bytes)
DATA_tabla_de_saltos_45af:
	defb 0bdh,045h,0f5h,046h,054h,047h,0cah,047h,033h,048h,096h,048h,029h,049h	; 45af  .E.FTG.G3H.H)I	DISCO: datos distintos del cartucho (desde 0x45B3, 2 bytes)

; ======================================================================
; CODIGO 0x45bd..0x46f2  (309 bytes)
; ======================================================================


combate_normal:		; La primera de las siete, la del combate en marcha. Va por partes: los cuadros pares mueven al oponente, los impares rehacen las figuras y las mandan a la VRAM, y despues vienen las comprobaciones de golpe
	ld a,(0e054h)		;45bd   ; el contador de cuadros
	dec a			;45c0
	jr z,L_45C7		;45c1
	dec a			;45c3
	dec a			;45c4
	jr nz,L_45CA		;45c5
L_45C7:
	call mueve_las_tres_armas		;45c7
L_45CA:
	ld a,(0e003h)		;45ca   ; el contador de cuadros
	rra			;45cd   ; su bit 0, al acarreo
	jr c,solo_para_el_tercer_oponente		;45ce
	ld a,(0e111h)		;45d0   ; con 0xE111 puesto, se remata por 0x4685
	and a			;45d3
	jr z,$+10		;45d4
	ld a,(0e1e4h)		;45d6
	call escribe_el_cuarto_sprite_si_no_2		;45d9   ; con lo que traiga 0xE1E4
	jp el_remate		;45dc   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call el_paso_del_oponente		;45df   ; y si no, el paso normal del oponente
solo_para_el_tercer_oponente:		; Cuatro poses del oponente 2 -las 2, 3, 16 y 17 de 0xE184- llevan ademas 0x70F5 y 0x7120. Los otros cuatro oponentes no pasan por aqui
	ld a,(0e054h)		;45e2   ; el oponente de turno
	cp 002h		;45e5   ; solo el 2, o sea CHEN
	jr nz,L_4600		;45e7
	ld a,(0e184h)		;45e9   ; la pose de ahora
	sub 002h		;45ec   ; la 2...
	jr z,solo_para_el_tercer_oponente_por_aqui		;45ee
	dec a			;45f0   ; ...la 3...
	jr z,solo_para_el_tercer_oponente_por_aqui		;45f1
	sub 00dh		;45f3   ; ...la 16...
	jr z,solo_para_el_tercer_oponente_por_aqui		;45f5
	dec a			;45f7   ; ...o la 17
	jr nz,L_4600		;45f8
solo_para_el_tercer_oponente_por_aqui:		; Dentro de solo_para_el_tercer_oponente
	call mueve_el_arma_larga		;45fa
	call redibuja_el_arma_larga		;45fd   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
L_4600:
	ld a,(0e1c0h)		;4600
	and a			;4603
	call nz,L_7074		;4604
rehace_las_figuras:		; Los cuadros IMPARES: la maquina de estados de 0x4CE1, el montaje de la pose en 0xE0C4 y el volcado de los 0x80 bytes de atributos a la VRAM
	ld a,(0e003h)		;4607   ; el contador de cuadros otra vez
	rra			;460a   ; y ahora se quiere el impar
	jr nc,las_comprobaciones		;460b
	call L_4CE1		;460d   ; la maquina de estados grande
	call monta_la_pose		;4610   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | monta la pose en la tabla de atributos
	call vuelca_los_sprites		;4613   ; y los 0x80 bytes, a la VRAM
las_comprobaciones:		; Con 0xE058 distinto de cero no hay nada que comprobar. Si no, van seguidas la cuenta de 0xE11B, el golpe del oponente y el del jugador
	ld a,(0e058h)		;4616   ; con esto puesto no se comprueba nada
	and a			;4619
	jp nz,mira_si_le_da_el_jugador		;461a
	ld hl,0e11bh		;461d   ; HL = 0xE11B, una cuenta atras
	ld a,(hl)			;4620
	push af			;4621
	push hl			;4622
	dec a			;4623   ; valiendo uno, ademas se llama a 0x4B14
	call z,esconde_el_chispazo		;4624
	pop hl			;4627
	pop af			;4628
	and a			;4629
	jr z,mira_si_le_dan_al_jugador		;462a
	dec (hl)			;462c   ; y si no era cero, se baja uno
mira_si_le_dan_al_jugador:		; Con 0xE127 a cero y 0xE150 en 8 o mas, 0x4AAB dice si hay contacto; entonces suena el golpe de 0x49BB con la pose de 0xE172 y se levanta el banderin de 0xE115
	ld a,(0e127h)		;462d   ; con 0xE127 puesto no se comprueba
	and a			;4630
	jr nz,mira_si_se_acaba_el_asalto		;4631
	ld a,(0e150h)		;4633   ; y hace falta que 0xE150 llegue a 8
	cp 008h		;4636
	jr c,mira_si_se_acaba_el_asalto		;4638
	call mira_si_el_golpe_toca_al_arma		;463a   ; y que 0x4AAB diga que si
	jr z,mira_si_se_acaba_el_asalto		;463d   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(0e172h)		;463f   ; la pose de ahora
	call marca_el_golpe_recibido		;4642
	ld a,001h		;4645
	ld (0e115h),a		;4647   ; el banderin, levantado
mira_si_se_acaba_el_asalto:		; 0x4A7F decide; el banderin de 0xE119 hace que solo cuente una vez
	call elige_el_arma_por_la_altura_si_no		;464a   ; con 0x4A7F diciendo que si...
	jr z,mira_si_se_acaba_el_asalto_si_no		;464d
	ld a,(0e119h)		;464f   ; ...y el banderin de 0xE119 sin levantar...
	and a			;4652
	jr nz,mira_el_umbral_del_oponente		;4653
	inc a			;4655   ; ...se levanta
	ld (0e119h),a		;4656
	jr el_remate		;4659
mira_si_se_acaba_el_asalto_si_no:		; Dentro de mira_si_se_acaba_el_asalto
	ld (0e119h),a		;465b
mira_el_umbral_del_oponente:		; Con 0xE1D0 a cero, 0xE16B tiene que llegar al umbral que la tabla de 0x46F1 da para este oponente; por debajo, no se sigue comprobando
	ld a,(0e1d0h)		;465e   ; con esto puesto se salta el umbral
	and a			;4661
	jr nz,remata_al_oponente		;4662
	ld hl,046f1h		;4664   ; la tabla de los cuatro umbrales
	ld a,(0e056h)		;4667   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | indexada por 0xE056
	call suma_a_hl		;466a
	ld a,(0e16bh)		;466d   ; contra 0xE16B
	cp (hl)			;4670
	jr c,mira_si_le_da_el_jugador		;4671   ; por debajo del umbral, a las de abajo
remata_al_oponente:		; Con 0x4A2B diciendo que si y el banderin de 0xE118 sin levantar, se levanta, se llama a 0x4B3F y se pasa al remate
	call mira_si_le_dan_al_jugador_de_verdad		;4673   ; 0x4A2B decide
	jr z,baja_el_banderin_de_e118		;4676
	ld a,(0e118h)		;4678   ; el banderin de 0xE118
	and a			;467b
	jr nz,mira_si_le_da_el_jugador		;467c
	inc a			;467e
	ld (0e118h),a		;467f   ; levantado
	call escribe_el_cuarto_sprite_si_no		;4682
el_remate:		; Plazo de 0x20 cuadros, melodia 0x42 y modo 5 en 0xE110
	ld a,020h		;4685   ; 0x20 cuadros de plazo
	ld (0e004h),a		;4687
	ld a,042h		;468a   ; A = 0x42, la melodia del golpe
	call 0c829h		;468c   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,005h		;468f   ; y el modo 5
	jp fija_el_modo		;4691
baja_el_banderin_de_e118:		; Con A a cero, que es lo que trae 0x4A2B cuando dice que no
	ld (0e118h),a		;4694   ; el banderin, bajado
mira_si_le_da_el_jugador:		; Con 0xE165 en 5 y 0xE160 por debajo de 0x76 se pasa directo; si no, hace falta que 0xE150 llegue a 8
	ld a,(0e165h)		;4697   ; 0xE165 valiendo 5...
	cp 005h		;469a
	jr nz,mira_si_le_da_el_jugador_si_no		;469c
	ld a,(0e160h)		;469e   ; ...y 0xE160 por debajo de 0x76
	cp 076h		;46a1
	jr c,el_golpe_del_jugador		;46a3
mira_si_le_da_el_jugador_si_no:		; Dentro de mira_si_le_da_el_jugador
	ld a,(0e150h)		;46a5   ; y si no, 0xE150 tiene que llegar a 8
	cp 008h		;46a8
	jr c,L_46E8		;46aa
el_golpe_del_jugador:		; Con 0xE1B8 a cero y 0x49D7 diciendo que si, y el banderin de 0xE11A sin levantar: suena la melodia 0x42, se apunta el tanto con 0x4AEA, 0xE165 se copia a 0xE115 y a 0xE11D, y se pasa al modo con plazo de 0x20
	ld a,(0e1b8h)		;46ac   ; con 0xE1B8 puesto no hay golpe
	and a			;46af
	jr nz,L_46E8		;46b0
	call mira_si_el_golpe_da		;46b2   ; 0x49D7 decide
	jr z,L_46E8		;46b5
	ld a,(0e11ah)		;46b7   ; el banderin de 0xE11A
	and a			;46ba
	jr nz,L_46EC		;46bb
	inc a			;46bd
	ld (0e11ah),a		;46be   ; levantado
	ld a,042h		;46c1   ; A = 0x42, la melodia del golpe
	call 0c829h		;46c3   ; DISCO: al gancho (suena) en vez de el cartucho
	call pon_el_chispazo		;46c6   ; apunta el tanto
	ld a,(0e165h)		;46c9   ; 0xE165 se guarda por partida doble
	ld (0e115h),a		;46cc
	ld (0e11dh),a		;46cf
	ld a,(0e003h)		;46d2
	rra			;46d5
	rra			;46d6
	and 003h		;46d7
	ld hl,L_46ED		;46d9
	call suma_a_hl		;46dc   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(hl)			;46df
	ld (0e129h),a		;46e0
	ld a,020h		;46e3
	jp pon_plazo_y_pasa_de_modo		;46e5
L_46E8:
	xor a			;46e8
	ld (0e11ah),a		;46e9
L_46EC:
	ret			;46ec
L_46ED:
	ld (bc),a			;46ed
	dec b			;46ee
	add hl,bc			;46ef
	ld c,007h		;46f0

; ----------------------------------------------------------------------
; DATOS umbrales_por_oponente (tramo): Cuatro bytes, 07 06 03 01, que 0x4664
;   indexa por 0xE056 para compararlos con 0xE16b. Cuanto mas alto el
;   oponente, mas bajo el umbral
;   0x46f2..0x46f5  (3 bytes)  de 0x46f1..0x46f5 (4 bytes)
DATA_umbrales_por_oponente_46F2:
	defb 006h,003h,001h	; 46f2

; ======================================================================
; CODIGO 0x46f5..0x4794  (159 bytes)
; ======================================================================


modo_1_la_pausa:		; El segundo de los siete. Mientras 0xE134 no llegue a 4, mueve 0xE181 arriba y abajo con los dos bits bajos del contador de cuadros -sube en el 0 y baja en el 2- y rehace la figura. Cuando se agota el plazo de 0xE004 lo deja todo listo para el asalto siguiente
	ld de,0e134h		;46f5   ; DE = 0xE134, el contador de la pausa
	ld a,(de)			;46f8
	cp 004h		;46f9   ; hasta cuatro
	jr nc,modo_1_la_pausa_si_no_4		;46fb
	ld hl,0e181h		;46fd   ; HL = 0xE181
	ld a,(0e003h)		;4700   ; los dos bits bajos del contador de cuadros
	and 003h		;4703
	jr nz,modo_1_la_pausa_si_no		;4705
	inc (hl)			;4707   ; con los dos a cero, arriba
	jr modo_1_la_pausa_si_no_2		;4708
modo_1_la_pausa_si_no:		; Dentro de modo_1_la_pausa
	cp 002h		;470a   ; y con el valor 2, abajo
	jr nz,modo_1_la_pausa_si_no_3		;470c
	dec (hl)			;470e
modo_1_la_pausa_si_no_2:		; Dentro de modo_1_la_pausa
	ld a,(de)			;470f
	inc a			;4710   ; una vuelta mas de la pausa
	ld (de),a			;4711
modo_1_la_pausa_si_no_3:		; Dentro de modo_1_la_pausa
	call borra_y_recoloca_al_oponente		;4712
modo_1_la_pausa_si_no_4:		; Dentro de modo_1_la_pausa
	ld hl,0e004h		;4715   ; el plazo
	dec (hl)			;4718
	ret nz			;4719
	xor a			;471a
	ld (de),a			;471b   ; el contador de la pausa, a cero
	xor a			;471c
	ld (0e1d0h),a		;471d
	call pon_el_otro_sprite		;4720
	ld a,020h		;4723   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld (0e11bh),a		;4725   ; 0xE11B a 0x20
	call le_quita_energia_al_oponente		;4728
	call pone_a_cero_las_cuentas		;472b
	ld a,(0e117h)		;472e   ; con 0xE117 puesto se vuelve al modo 0
	and a			;4731
	jr z,modo_1_la_pausa_si_no_5		;4732
	xor a			;4734
	jp fija_el_modo		;4735
modo_1_la_pausa_si_no_5:		; Dentro de modo_1_la_pausa
	call esconde_los_tres_sprites		;4738   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,04ch		;473b   ; A = 0x4c, la melodia
	call 0c829h		;473d
	ld a,(0e185h)		;4740   ; la pose 0x0e o la 0x0f, segun 0xE185
	and a			;4743
	ld a,00eh		;4744
	jr nz,modo_1_la_pausa_si_no_6		;4746
	inc a			;4748
modo_1_la_pausa_si_no_6:		; Dentro de modo_1_la_pausa
	ld (0e184h),a		;4749
	call borra_y_recoloca_al_oponente		;474c
	ld a,030h		;474f   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | y plazo de 0x30
	jp pon_plazo_y_pasa_de_modo		;4751
modo_2_el_final_del_asalto:		; Con 0xE058 a cero se sale enseguida. Si no, y con el plazo por debajo de 0x60, mira 0xE275: valiendo 0x20 justo en el cuadro 0x5f del plazo, da el PERFECT
	call esconde_los_tres_sprites		;4754   ; rehace la figura
	call vuelca_los_sprites		;4757   ; y los atributos a la VRAM
	ld a,(0e058h)		;475a   ; con 0xE058 a cero no hay nada que hacer
	and a			;475d
	jr z,$+83		;475e
	ld a,(0e004h)		;4760   ; y el plazo tiene que haber bajado de 0x60
	cp 060h		;4763
	jr nc,$+62		;4765
	ld a,(0e275h)		;4767   ; 0xE275 valiendo 0x20...
	cp 020h		;476a
	jr nz,modo_2_el_final_del_asalto_si_no		;476c
	ld a,(0e004h)		;476e   ; ...y el plazo justo en 0x5f
	cp 05fh		;4771
	call z,da_el_perfect		;4773
	jr $+59		;4776
modo_2_el_final_del_asalto_si_no:		; Dentro de modo_2_el_final_del_asalto
	ld a,(0e004h)		;4778   ; y si no, se espera al ultimo cuadro del plazo
	cp 001h		;477b
	jr nz,$+52		;477d
	ld (0e00bh),a		;477f   ; (0xE00B) := 1
	ret			;4782
da_el_perfect:		; El premio por acabar el asalto sin recibir un golpe: melodia 7, el rotulo PERFECT 3000 en la fila 16 y TRES MIL puntos a la cuenta. Los 0x3000 que se suman son BCD, que es como este cartucho lleva la puntuacion, asi que se leen 3000
	ld a,007h		;4783   ; A = 7, la melodia del premio
	call 0c829h		;4785   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld de,04794h		;4788   ; DE = 0x4794, la lista del rotulo
	call dibuja_la_lista		;478b
	ld de,03000h		;478e   ; DE = 0x3000 en BCD, o sea tres mil
	jp suma_a_la_puntuacion		;4791   ; a la puntuacion

; ----------------------------------------------------------------------
; DATOS lista_de_perfect: PERFECT 3000 en la fila 16 columna 10: el aviso y
;   los puntos que da acabar el combate sin recibir un golpe. La dibuja 0x47C3
;   del cartucho por la puerta normal -0x4447, que se lee los dos primeros
;   bytes como direccion- y 0x48AD del cartucho por 0x4443, que se los salta y
;   escribe donde ya apunte HL
;   0x4794..0x47a3  (15 bytes)
DATA_lista_de_perfect:
	defb 00ah,03ah,030h,025h,032h,026h,025h,023h,034h,000h,013h,010h,010h,010h,0ffh	; 4794  .:0%2&%#4......

; ======================================================================
; CODIGO 0x47a3..0x481d  (122 bytes)
; ======================================================================


modo_3_la_caida:		; Le pasa el valor al motor de sonido -por 0x7B46 hasta 0xA0 y por 0x7B40 de 0xA0 a 0xC0- y espera a que se agote el plazo. Entonces borra 0xE125, deja 0xE160 en 0x87 y pone la melodia 0x8a
	cp 0a0h		;47a3   ; por debajo de 0xA0...
	jr nc,modo_3_la_caida_si_no		;47a5
	call escribe_la_cuenta_de_golpes		;47a7   ; ...un ruido...
	jr modo_3_la_caida_si_no_2		;47aa   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
modo_3_la_caida_si_no:		; Dentro de modo_3_la_caida
	cp 0c0h		;47ac   ; ...y entre 0xA0 y 0xC0, el otro
	call c,dibuja_number_of_hits		;47ae
modo_3_la_caida_si_no_2:		; Dentro de modo_3_la_caida
	ld hl,0e004h		;47b1   ; el plazo
	dec (hl)			;47b4
	ret nz			;47b5
	xor a			;47b6
	ld (0e125h),a		;47b7   ; 0xE125, a cero
	call esconde_el_chispazo		;47ba
	ld a,087h		;47bd   ; 0xE160 vuelve a 0x87
	ld (0e160h),a		;47bf
	ld a,08ah		;47c2   ; A = 0x8a, la melodia
	call 0c829h		;47c4   ; DISCO: al gancho (suena) en vez de `call pon_la_melodia`
	jp pasa_de_modo		;47c7
modo_4_la_ceremonia:		; Recorre la lista de 0x481D a razon de una entrada cada once cuadros -0xE126 cuenta de 0x0a a 0- y cada valor es una pose, que se monta con 0x4F77 y 0x4F7B. El 0xFF del final cierra el modo. Las entradas de 2 para arriba, y solo en el cuadro 9 de la cuenta, disparan ademas la melodia 1
	ld hl,0e126h		;47ca   ; HL = 0xE126, la cuenta de once cuadros
L_47CD:
	ld de,0e125h		;47cd   ; DE = 0xE125, la posicion en la lista
	ld a,(hl)			;47d0
	and a			;47d1   ; llegando a cero...
	jr nz,modo_4_la_ceremonia_si_no		;47d2
	ld a,(de)			;47d4
	inc a			;47d5   ; ...se avanza una entrada...
	ld (de),a			;47d6
	ld (hl),00ah		;47d7   ; ...y la cuenta vuelve a 0x0a
	jr modo_4_la_ceremonia_si_no_2		;47d9
modo_4_la_ceremonia_si_no:		; Dentro de modo_4_la_ceremonia
	dec (hl)			;47db   ; y si no, un cuadro menos
modo_4_la_ceremonia_si_no_2:		; Dentro de modo_4_la_ceremonia
	ld hl,0481dh		;47dc   ; la lista de reacciones
	ld a,(de)			;47df   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | por la posicion de 0xE125
	call suma_a_hl		;47e0
	ld a,(hl)			;47e3
	push af			;47e4
	cp 002h		;47e5   ; los valores de 2 para arriba...
	jr c,modo_4_la_ceremonia_si_no_3		;47e7
	ld a,(0e126h)		;47e9   ; ...y solo en el cuadro 9...
	cp 009h		;47ec
	ld a,001h		;47ee
	call z,0c829h		;47f0   ; DISCO: al gancho (suena) en vez de `call z,pon_la_melodia` | ...llevan la melodia 1
modo_4_la_ceremonia_si_no_3:		; Dentro de modo_4_la_ceremonia
	pop af			;47f3
	cp 0ffh		;47f4   ; el 0xFF cierra la lista
	jr z,se_acabo_la_lista		;47f6
	and 001h		;47f8   ; el bit 0 del valor, a 0xE162
	ld (0e162h),a		;47fa
	ld a,(hl)			;47fd
	call fija_la_pose		;47fe   ; el valor entero es la pose
	call monta_la_pose		;4801   ; DISCO: cambia
	jp vuelca_los_sprites		;4804   ; y los atributos a la VRAM
se_acabo_la_lista:		; Con 0xE058 puesto sube uno y lo deja en 0xE00B; con 0xE058 a cero, copia 0xE116 a 0xE107 y se va al modo con plazo 0x1a
	ld a,(0e058h)		;4807   ; 0xE058 decide por donde sale
	and a			;480a
	jr z,se_acabo_la_lista_si_no		;480b
	inc a			;480d
	ld (0e00bh),a		;480e   ; (0xE00B) := 0xE058 + 1
	ret			;4811
se_acabo_la_lista_si_no:		; Dentro de se_acabo_la_lista
	ld a,(0e116h)		;4812   ; 0xE116 pasa a 0xE107
	ld (0e107h),a		;4815
	ld a,01ah		;4818   ; y plazo de 0x1a
	jp pon_plazo_y_pasa_de_modo		;481a

; ----------------------------------------------------------------------
; DATOS tabla_de_reacciones: Veintiun valores de 0x00 a 0x0e y un 0xFF de
;   cierre. 0x47DC la indexa por el byte que traiga DE y se queda con el
;   valor; si sale menor que 2 se va por 0x47F3, y si no mira ademas 0xE126
;   contra 9
;   0x481d..0x4833  (22 bytes)
DATA_tabla_de_reacciones:
	defb 000h,000h,000h,000h,006h,000h,001h,007h,001h,000h,002h,000h,001h,003h,001h,000h	; 481d  ................
	defb 00eh,000h,000h,000h,000h,0ffh	; 482d

; ======================================================================
; CODIGO 0x4833..0x48e8  (181 bytes)
; ======================================================================


modo_5_el_recuento:		; Coloca el sprite segun 0xE162 -0xE0 con el a cero y 0xC0 si no-, y cada ocho cuadros convierte una unidad de 0xE116 en DOSCIENTOS puntos, con la melodia 6 en cada una. Cuando 0xE116 se agota, mira si toca el premio grande
	ld a,(0e162h)		;4833   ; 0xE162 decide la altura
	and a			;4836
	ld a,0e0h		;4837   ; 0xE0 con el a cero...
	jr z,modo_5_el_recuento_si_no		;4839
	ld a,0c0h		;483b   ; ...y 0xC0 si no
modo_5_el_recuento_si_no:		; Dentro de modo_5_el_recuento
	ld (0e0cah),a		;483d   ; al campo Y del sprite
	call vuelca_los_sprites		;4840
	ld a,(0e003h)		;4843
	and 006h		;4846   ; uno de cada ocho cuadros
	ret nz			;4848
	ld hl,0e116h		;4849   ; HL = 0xE116, lo que queda por contar
	ld a,(hl)			;484c
	and a			;484d
	jr z,el_premio_de_los_cinco_mil		;484e
	ld a,001h		;4850
	ld (0e128h),a		;4852   ; el aviso de 0xE128
	dec (hl)			;4855   ; una unidad menos...
	ld de,00200h		;4856   ; ...que vale doscientos puntos en BCD
	call suma_a_la_puntuacion		;4859
	ld a,006h		;485c   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | y su melodia
	jp 0c829h		;485e
el_premio_de_los_cinco_mil:		; Cuando ya no queda nada por contar y el plazo va justo por 0x15, con 0xE107 en 0x24 -el tope-, se dibuja el rotulo en la fila 4 y se le cambia el 3 por un 5: PERFECT 5000
	ld a,(0e004h)		;4861   ; el plazo, justo en 0x15
	cp 015h		;4864
	jr nz,y_a_esperar_el_plazo		;4866
	ld a,(0e107h)		;4868   ; y 0xE107 en su tope, 0x24
	cp 024h		;486b
	jr nz,y_a_esperar_el_plazo		;486d
	ld hl,0388ah		;486f   ; HL = VRAM 0x388A, fila 4 columna 10
	ld de,04796h		;4872   ; DE = 0x4796, el texto SIN su direccion
	call dibuja_la_lista_sin_encadenar		;4875   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | y por la puerta que no lee direccion
	ld a,015h		;4878   ; A = 0x15, el digito 5...
	ld hl,03892h		;487a   ; ...encima del 3 de la novena letra
	call 0004dh		;487d   ; BIOS WRTVRM - Writes data in VRAM
	ld a,007h		;4880   ; A = 7, la melodia del premio
	call 0c829h		;4882   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld de,05000h		;4885   ; y cinco mil puntos en BCD
	call suma_a_la_puntuacion		;4888
y_a_esperar_el_plazo:		; Cuando se agota, (0xE00B) := 1
	ld hl,0e004h		;488b   ; el plazo
	dec (hl)			;488e
	ret nz			;488f
	ld a,001h		;4890
	ld (0e00bh),a		;4892   ; y el aviso
	ret			;4895
modo_6_el_zarandeo:		; Mueve 0xE161 un punto arriba y otro abajo segun el bit 0 del contador de cuadros, y rehace la figura. Al agotarse el plazo lo devuelve todo a su sitio
	ld hl,0e161h		;4896   ; HL = 0xE161
	ld a,(0e003h)		;4899   ; el bit 0 del contador de cuadros
	rra			;489c
	inc (hl)			;489d   ; sube uno...
	jr nc,modo_6_el_zarandeo_si_no		;489e
	dec (hl)			;48a0   ; ...o baja uno, que son dos `dec` tras el `inc`
	dec (hl)			;48a1
modo_6_el_zarandeo_si_no:		; Dentro de modo_6_el_zarandeo
	call monta_la_pose		;48a2
	call vuelca_los_sprites		;48a5   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld hl,0e004h		;48a8   ; el plazo
	dec (hl)			;48ab
	ret nz			;48ac
	ld a,087h		;48ad   ; 0xE160 vuelve a 0x87
	ld (0e160h),a		;48af
	xor a			;48b2
	ld (0e163h),a		;48b3   ; y tres banderines a cero
	ld (0e152h),a		;48b6
	ld (0e1d0h),a		;48b9
	call esconde_el_chispazo		;48bc
	ld a,(0e058h)		;48bf   ; con 0xE058 puesto no se sigue
	and a			;48c2
	jr nz,$+71		;48c3
repone_los_sprites:		; Con 0xE116 sin agotar, coge 0xE11C menos uno, saca de la tabla de 0x48E8 el campo de PATRON del sprite que toque y lo escribe con 0x49C1
	call le_quita_energia_al_jugador		;48c5   ; la pantalla
	call pone_a_cero_las_cuentas		;48c8   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(0e116h)		;48cb   ; con 0xE116 a cero no hay nada
	and a			;48ce
	jr z,$+59		;48cf
	ld a,(0e11ch)		;48d1   ; 0xE11C dice cual de los tres
	push af			;48d4
	dec a			;48d5
	ld hl,048e8h		;48d6   ; la tabla de los tres punteros a la RAM
	call indexa_una_tabla_de_punteros		;48d9   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ex de,hl			;48dc
	pop af			;48dd
	call marca_el_sprite		;48de
	xor a			;48e1
	ld (0e111h),a		;48e2   ; 0xE111, a cero
	jp fija_el_modo		;48e5

; ----------------------------------------------------------------------
; DATOS tabla_de_los_tres_patrones: Tres punteros, y no a la ROM sino a la
;   RAM: 0xE0b1, 0xE0b5 y 0xE0b9. Son los bytes de PATRON de los sprites 0, 1
;   y 2 dentro de la tabla de atributos que el juego monta en 0xE0b0. 0x4911
;   del cartucho los indexa con el despachador de tablas de siempre
;   0x48e8..0x48ee  (6 bytes)
DATA_tabla_de_los_tres_patrones:
	defw 0e0b1h,0e0b5h,0e0b9h	; 48e8

; ======================================================================
; CODIGO 0x48ee..0x4a7c  (398 bytes)
; ======================================================================


vuelve_al_estado_de_reposo:		; Melodia 0x4c, 0xE160 a 0x87, 0xE162 a cero y la pose 0x14 montada y volcada
	ld a,04ch		;48ee   ; A = 0x4c, la melodia
	call 0c829h		;48f0   ; DISCO: al gancho (suena) en vez de `call pon_la_melodia`
	call esconde_los_tres_sprites		;48f3
	ld a,087h		;48f6
	ld (0e160h),a		;48f8   ; 0xE160 a 0x87, el reposo
	xor a			;48fb
	ld (0e162h),a		;48fc
	ld a,014h		;48ff   ; A = 0x14, la pose de reposo
	call fija_la_pose		;4901
	call monta_la_pose		;4904   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | montada...
	jp vuelca_los_sprites		;4907   ; ...y a la VRAM
arranca_el_asalto:		; Lo de arriba y, con 0xE058 a cero, la pose 2 o la 3 segun 0xE185, la pantalla rehecha y un plazo de 0x70. Con 0xE058 puesto, el plazo es 0xE0
	call vuelve_al_estado_de_reposo		;490a   ; el reposo
	ld a,(0e058h)		;490d   ; 0xE058 decide
	and a			;4910
	ld a,0e0h		;4911   ; A = 0xE0, el plazo largo
	jr nz,arranca_el_asalto_si_no_2		;4913
	ld a,(0e185h)		;4915   ; 0xE185 elige entre la pose 2...
	and a			;4918
	ld a,002h		;4919
	jr nz,arranca_el_asalto_si_no		;491b
	inc a			;491d   ; ...y la 3
arranca_el_asalto_si_no:		; Dentro de arranca_el_asalto
	ld (0e184h),a		;491e
	call borra_y_recoloca_al_oponente		;4921
	ld a,070h		;4924   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | y el plazo corto, 0x70
arranca_el_asalto_si_no_2:		; Dentro de arranca_el_asalto
	jp pon_plazo_y_pasa_de_modo		;4926
modo_7_el_final:		; Con el plazo por debajo de 0x60 alterna dos parejas de patrones -0xbc y 0xc8- cada ocho cuadros
	ld a,(0e004h)		;4929   ; el plazo
	cp 060h		;492c   ; de 0x60 para arriba, todavia no
	jr nc,el_ruido_de_la_caida		;492e
	ld a,(0e003h)		;4930   ; el contador de cuadros
	bit 3,a		;4933   ; su bit 3: cada ocho
	jr z,suena_y_monta_la_pose_de_reposo		;4935
	ld hl,0e0c6h		;4937   ; HL = 0xE0C6, el patron de un sprite
	ld de,0e0cah		;493a   ; DE = 0xE0CA, el de otro
	ld a,0bch		;493d   ; patron 0xbc...
	ld (hl),a			;493f
	ld a,0c8h		;4940   ; ...y 0xc8
	ld (de),a			;4942
	jr y_a_la_vram		;4943
suena_y_monta_la_pose_de_reposo:		; Con los cuatro bits bajos a cero, la melodia 4; luego la pose 0x14, montada y volcada
	and 00fh		;4945   ; los cuatro bits bajos
	ld a,004h		;4947   ; A = 4, la melodia
	call z,0c829h		;4949   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,014h		;494c   ; A = 0x14, la pose de reposo
	call fija_la_pose		;494e
	call monta_la_pose		;4951
y_a_la_vram:		; Los 0x80 bytes de atributos
	call vuelca_los_sprites		;4954   ; volcados
el_ruido_de_la_caida:		; Con 0xE058 puesto, el plazo elige el ruido: por encima de 0x80 el de 0x7B46 y entre 0x80 y 0xB0 el de 0x7B40. Al agotarse el plazo, o avisa por 0xE00B o pone 0xE053 a cero
	ld a,(0e058h)		;4957   ; con 0xE058 a cero no hay ruido
	and a			;495a
	jr z,el_ruido_de_la_caida_por_aqui		;495b
	ld a,(0e004h)		;495d   ; el plazo manda
	cp 080h		;4960
	jr nc,el_ruido_de_la_caida_si_no		;4962
	call escribe_la_cuenta_de_golpes		;4964   ; por encima de 0x80, un ruido...
	jr el_ruido_de_la_caida_por_aqui		;4967
el_ruido_de_la_caida_si_no:		; Dentro de el_ruido_de_la_caida
	cp 0b0h		;4969   ; ...y entre 0x80 y 0xB0, el otro
	jr nc,el_ruido_de_la_caida_por_aqui		;496b
	call dibuja_number_of_hits		;496d   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
el_ruido_de_la_caida_por_aqui:		; Dentro de el_ruido_de_la_caida
	ld hl,0e004h		;4970   ; el plazo
	dec (hl)			;4973
	ret nz			;4974
	ld a,(0e058h)		;4975
	and a			;4978
	jr z,el_ruido_de_la_caida_si_no_2		;4979
	ld a,001h		;497b
	ld (0e00bh),a		;497d   ; (0xE00B) := 1
	ret			;4980
el_ruido_de_la_caida_si_no_2:		; Dentro de el_ruido_de_la_caida
	ld (0e053h),a		;4981   ; o 0xE053 a cero, que es lo que cierra la partida
	ret			;4984
pone_a_cero_las_cuentas:		; 0xE1C3 a cero, y 0xE150 y 0xE16B a uno
	xor a			;4985   ; 0xE1C3, a cero
	ld (0e1c3h),a		;4986
	inc a			;4989
	ld (0e150h),a		;498a   ; y los otros dos, a uno
	ld (0e16bh),a		;498d
	ret			;4990
esconde_los_tres_sprites:		; Los tres primeros sprites de 0xE0B0 a Y = 0xE0, o sea fuera de pantalla, y de paso borra cinco bytes en 0xE190 y otros cinco en 0xE186
	ld b,003h		;4991   ; tres sprites
	ld hl,0e0b0h		;4993   ; HL = 0xE0B0, la tabla de atributos en RAM
	xor a			;4996
esconde_los_tres_sprites_otra_vuelta:		; Dentro de esconde_los_tres_sprites
	ld (hl),0e0h		;4997   ; Y = 0xE0: fuera de la pantalla
	inc hl			;4999
	ld (hl),a			;499a   ; y el patron, a cero
	inc hl			;499b
	inc hl			;499c   ; los otros dos bytes del sprite, sin tocar
	inc hl			;499d
	djnz esconde_los_tres_sprites_otra_vuelta		;499e
	ld hl,0e190h		;49a0   ; cinco bytes de 0xE190...
	ld de,0e186h		;49a3   ; ...y cinco de 0xE186, todos a cero
	ld b,005h		;49a6
borra_las_dos_ternas:		; Cinco bytes en cada una
	ld (hl),a			;49a8   ; uno de aqui...
	ld (de),a			;49a9   ; ...y otro de alla
	inc hl			;49aa
	inc de			;49ab
	djnz borra_las_dos_ternas		;49ac
	ret			;49ae
fija_el_modo:		; Deja A en 0xE110, que es lo que reparte 0x45A6
	ld (0e110h),a		;49af   ; el modo, puesto
	ret			;49b2
pon_plazo_y_pasa_de_modo:		; Deja A de plazo en 0xE004 y sube 0xE110 al modo siguiente
	ld (0e004h),a		;49b3   ; el plazo
pasa_de_modo:		; La otra entrada, sin tocar el plazo
	ld hl,0e110h		;49b6   ; HL = 0xE110, el modo
	inc (hl)			;49b9   ; uno mas
	ret			;49ba
marca_el_golpe_recibido:		; B = 4 y C = 0x10, y a repartirlos por 0x49C5
	ld b,004h		;49bb   ; B = 4, lo que se escribe
	ld c,010h		;49bd   ; C = 0x10, lo que va a 0xE127
	jr escribe_en_la_terna		;49bf
marca_el_sprite:		; Lo mismo con B = 2 y C = 0
	ld b,002h		;49c1   ; B = 2
	ld c,000h		;49c3   ; y C = 0, o sea 0xE127 se queda a cero
escribe_en_la_terna:		; Segun A valga 1, 2 o mas, escribe B en 0xE190, en 0xE191 o en 0xE192, y deja C en 0xE127
	ld de,0e190h		;49c5   ; DE = 0xE190, el primero de la terna
	dec a			;49c8   ; A = 1 se queda aqui...
	jr z,escribe_en_la_terna_si_no_2		;49c9
	dec a			;49cb   ; ...A = 2 avanza uno...
	jr z,escribe_en_la_terna_si_no		;49cc
	inc de			;49ce   ; ...y el resto, dos
escribe_en_la_terna_si_no:		; Dentro de escribe_en_la_terna
	inc de			;49cf
escribe_en_la_terna_si_no_2:		; Dentro de escribe_en_la_terna
	ld a,b			;49d0
	ld (de),a			;49d1   ; B, escrito
	ld a,c			;49d2
	ld (0e127h),a		;49d3   ; y C a 0xE127
	ret			;49d6
mira_si_el_golpe_da:		; Decide si el golpe del jugador alcanza al oponente comparando la X del golpe, 0xE171, contra las cajas de 0xE198. Antes hay tres cortes: el bit de 0xE173 que corresponde a la pose de 0xE172, que la pose del oponente (0xE184) no sea de 0x0e para arriba, y que 0xE160 haya llegado a 0x72
	ld a,(0e172h)		;49d7   ; la pose del jugador manda
	ld b,a			;49da
	ld c,a			;49db
	ld a,(0e173h)		;49dc   ; y 0xE173 trae un bit por pose
mira_si_el_golpe_da_otra_vuelta:		; Dentro de mira_si_el_golpe_da
	srl a		;49df   ; se baja el bit que toca al acarreo
	djnz mira_si_el_golpe_da_otra_vuelta		;49e1
	jr c,cae_dentro_del_tramo_por_aqui		;49e3   ; puesto: no hay golpe
	ld a,(0e184h)		;49e5   ; la pose del oponente
	and 00fh		;49e8
	cp 00eh		;49ea   ; de 0x0e para arriba, tampoco
	jr nc,cae_dentro_del_tramo_por_aqui		;49ec
	ld a,(0e160h)		;49ee   ; y la Y del jugador tiene que llegar a 0x72
	cp 072h		;49f1
	jr c,cae_dentro_del_tramo_por_aqui		;49f3
	ld hl,0e198h		;49f5   ; HL = 0xE198, la primera caja horizontal
	dec c			;49f8   ; la pose 1 usa esa...
	jr z,mira_si_el_golpe_da_si_no_2		;49f9
	dec c			;49fb   ; ...la 2 la de dos mas alla...
	jr z,mira_si_el_golpe_da_si_no		;49fc
	ld hl,0e19ch		;49fe   ; ...y el resto prueba DOS cajas seguidas
	ld b,(hl)			;4a01
	inc hl			;4a02
	ld c,(hl)			;4a03
	call cae_dentro_del_tramo		;4a04   ; la primera, y si acierta ya esta
	ret nz			;4a07
	inc hl			;4a08
	ld b,(hl)			;4a09
	inc hl			;4a0a
	ld c,(hl)			;4a0b
	jr cae_dentro_del_tramo		;4a0c
mira_si_el_golpe_da_si_no:		; Dentro de mira_si_el_golpe_da
	inc hl			;4a0e
	inc hl			;4a0f
mira_si_el_golpe_da_si_no_2:		; Dentro de mira_si_el_golpe_da
	ld b,(hl)			;4a10
	inc hl			;4a11
	ld c,(hl)			;4a12
cae_dentro_del_tramo:		; La X del golpe es 0xE171; con ella a cero no hay golpe, y si no tiene que caer entre B y C, los dos extremos de la caja
	ld a,(0e171h)		;4a13   ; la X del golpe
	and a			;4a16
	ret z			;4a17   ; a cero no hay golpe
	cp b			;4a18   ; por debajo del principio, no
	jr c,cae_dentro_del_tramo_si_no		;4a19
	cp c			;4a1b   ; por encima del final, tampoco
	jr nc,cae_dentro_del_tramo_si_no_2		;4a1c
	or 001h		;4a1e   ; y en medio: golpe
	ret			;4a20
cae_dentro_del_tramo_si_no:		; Dentro de cae_dentro_del_tramo
	ld a,001h		;4a21
	jr cae_dentro_del_tramo_si_no_3		;4a23
cae_dentro_del_tramo_si_no_2:		; Dentro de cae_dentro_del_tramo
	xor a			;4a25
cae_dentro_del_tramo_si_no_3:		; Dentro de cae_dentro_del_tramo
	ld (0e114h),a		;4a26
cae_dentro_del_tramo_por_aqui:		; Dentro de cae_dentro_del_tramo
	xor a			;4a29
	ret			;4a2a
mira_si_le_dan_al_jugador_de_verdad:		; Coge 0xE1B0 y 0xE1B1 y pasa a 0x4A32
	ld a,(0e1b1h)		;4a2b   ; B = 0xE1B1
	ld b,a			;4a2e
	ld a,(0e1b0h)		;4a2f   ; y A = 0xE1B0
comprueba_el_alcance:		; Con C a cero, o con 0xE1B2 a cero, no hay nada. Si no, el bit de 0xE174 que toca a la pose corta la comprobacion, y para las tres primeras poses hace falta ademas que 0xE160 pase del umbral de 0x4A7C. Al final compara C contra un tramo de diez o doce
	ld c,a			;4a32   ; C se queda con el valor
	ld hl,0e1b2h		;4a33   ; HL = 0xE1B2, la terna de posiciones
	and a			;4a36
	ret z			;4a37   ; con C a cero, nada
	ld a,(hl)			;4a38
	and a			;4a39
	ret z			;4a3a   ; y con la posicion a cero, tampoco
	push bc			;4a3b
	ld a,(0e160h)		;4a3c   ; 0xE174 trae un bit por pose
	cp 086h		;4a3f
	ld a,(0e174h)		;4a41
	jr nc,comprueba_el_alcance_otra_vuelta		;4a44
	xor a			;4a46
comprueba_el_alcance_otra_vuelta:		; Dentro de comprueba_el_alcance
	srl a		;4a47   ; se baja el que toca al acarreo
	djnz comprueba_el_alcance_otra_vuelta		;4a49
	pop bc			;4a4b
	jr c,no_hay_contacto		;4a4c   ; puesto: no hay contacto
	ld a,b			;4a4e
	dec a			;4a4f
	cp 003h		;4a50   ; solo las tres primeras miran el umbral
	jr nc,comprueba_el_alcance_si_no		;4a52
	ld de,04a7ch		;4a54   ; la tabla de los tres umbrales
	call suma_a_de		;4a57   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(0e160h)		;4a5a   ; contra 0xE160
	ex de,hl			;4a5d
	cp (hl)			;4a5e
	ex de,hl			;4a5f
	jr c,no_hay_contacto		;4a60   ; por debajo, no llega
comprueba_el_alcance_si_no:		; Dentro de comprueba_el_alcance
	ld a,b			;4a62
	ld b,00ah		;4a63   ; anchura 10 para la primera...
	dec a			;4a65
	jr z,comprueba_el_alcance_si_no_3		;4a66
	dec a			;4a68
	jr z,comprueba_el_alcance_si_no_2		;4a69
	inc hl			;4a6b
comprueba_el_alcance_si_no_2:		; Dentro de comprueba_el_alcance
	inc hl			;4a6c
	ld b,00ch		;4a6d   ; ...y 12 para la tercera
comprueba_el_alcance_si_no_3:		; Dentro de comprueba_el_alcance
	ld a,(hl)			;4a6f
	cp c			;4a70   ; por debajo del principio, no
	jr nc,no_hay_contacto		;4a71
	add a,b			;4a73
	cp c			;4a74   ; por encima del final, tampoco
	jr c,no_hay_contacto		;4a75
	or 001h		;4a77   ; y en medio: contacto
	ret			;4a79
no_hay_contacto:		; A a cero y fuera
	xor a			;4a7a   ; que no
	ret			;4a7b

; ----------------------------------------------------------------------
; DATOS tres_umbrales: Los tres umbrales (0x72, 0x7C, 0x86) que 0x4A54 indexa
;   con suma_a_de y compara con 0xE160
;   0x4a7c..0x4a7f  (3 bytes)
DATA_tres_umbrales:
	defb 072h,07ch,086h	; 4a7c

; ======================================================================
; CODIGO 0x4a7f..0x4ae0  (97 bytes)
; ======================================================================


elige_el_arma_por_la_altura_si_no:		; Dentro de elige_el_arma_por_la_altura
	ld b,003h		;4a7f
	ld hl,0e0b9h		;4a81   ; HL = 0xE0B9, el tercer sprite
	call prueba_este_sprite		;4a84
	ret nz			;4a87
elige_el_arma_por_la_altura_si_no_2:		; Dentro de elige_el_arma_por_la_altura
	ld b,002h		;4a88
	ld hl,0e0b5h		;4a8a   ; HL = 0xE0B5, el segundo
	call prueba_este_sprite		;4a8d
	ret nz			;4a90
elige_el_arma_por_la_altura_si_no_3:		; Dentro de elige_el_arma_por_la_altura
	ld b,001h		;4a91
	ld hl,0e0b1h		;4a93   ; HL = 0xE0B1, el primero
prueba_este_sprite:		; Apunta en 0xE11C cual se esta probando, le suma 8 al alcance si el oponente es el 1 y 4 si no, y va a comprobarlo
	ld a,b			;4a96
	ld (0e11ch),a		;4a97   ; cual se esta probando
	ld a,(0e054h)		;4a9a   ; el oponente de turno
	dec a			;4a9d
	ld c,008h		;4a9e   ; el oponente 1 alcanza ocho...
	jr z,prueba_este_sprite_si_no		;4aa0
	ld c,004h		;4aa2   ; ...y los demas, cuatro
prueba_este_sprite_si_no:		; Dentro de prueba_este_sprite
	ld a,(hl)			;4aa4
	add a,c			;4aa5   ; la posicion del sprite mas el alcance
	jp comprueba_el_alcance		;4aa6
ninguno_alcanza:		; A a cero
	xor a			;4aa9   ; que no
	ret			;4aaa
mira_si_el_golpe_toca_al_arma:		; La pose del jugador (0xE172) elige uno de los tres sprites -la 1 el primero, la 4 el segundo, la 5 el tercero- y comprueba si su posicion cae en un tramo de quince
	ld hl,0e0b1h		;4aab   ; HL = 0xE0B1, el primer sprite
	ld a,(0e172h)		;4aae   ; la pose del jugador
	dec a			;4ab1
	jr z,mira_si_el_golpe_toca_al_arma_por_aqui		;4ab2   ; la pose 1 usa el primero
	dec a			;4ab4
	jr nz,mira_si_el_golpe_toca_al_arma_si_no		;4ab5
	ld hl,0e0b5h		;4ab7   ; la 4 usa el segundo
	jr mira_si_el_golpe_toca_al_arma_por_aqui		;4aba
mira_si_el_golpe_toca_al_arma_si_no:		; Dentro de mira_si_el_golpe_toca_al_arma
	dec a			;4abc
	jr nz,ninguno_alcanza		;4abd
	ld hl,0e0b9h		;4abf   ; y la 5, el tercero
mira_si_el_golpe_toca_al_arma_por_aqui:		; Dentro de mira_si_el_golpe_toca_al_arma
	ld a,(hl)			;4ac2
	and a			;4ac3   ; con el sprite fuera, no hay nada
	ret z			;4ac4
	ld b,a			;4ac5
	add a,00fh		;4ac6   ; un tramo de quince a partir de ahi
	ld c,a			;4ac8
	jp cae_dentro_del_tramo		;4ac9
apunta_los_puntos_del_golpe:		; Con 0xE115 puesto, saca de la tabla de 0x4AE0 lo que vale ese golpe y lo suma a la puntuacion. Los cinco valores son 100, 300, 300, 500 y 500, leidos en BCD
	ld hl,0e115h		;4acc   ; HL = 0xE115, que golpe ha sido
	ld a,(hl)			;4acf
	and a			;4ad0
	ret z			;4ad1   ; a cero, no hay nada que apuntar
	push hl			;4ad2
	dec a			;4ad3
	ld hl,04ae0h		;4ad4   ; la tabla de los cinco valores
	call indexa_una_tabla_de_punteros		;4ad7   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	pop hl			;4ada
	xor a			;4adb
	ld (hl),a			;4adc   ; y el aviso, borrado
	jp suma_a_la_puntuacion		;4add   ; a la cuenta

; ----------------------------------------------------------------------
; DATOS puntos_por_golpe: Cinco palabras -0x0100, 0x0300, 0x0300, 0x0500 y
;   0x0500- que 0x4B1A del cartucho indexa y 0x4B20 del cartucho le pasa a
;   suma_a_la_puntuacion. Leidas como BCD, que es como este cartucho lleva la
;   puntuacion, son CIEN, TRESCIENTOS, TRESCIENTOS, QUINIENTOS y QUINIENTOS
;   puntos
;   0x4ae0..0x4aea  (10 bytes)
DATA_puntos_por_golpe:
	defw 00100h,00300h,00300h,00500h,00500h	; 4ae0

; ======================================================================
; CODIGO 0x4aea..0x4b0c  (34 bytes)
; ======================================================================


pon_el_chispazo:		; Coloca el cuarto sprite donde ha caido el golpe: la X es 0xE171 menos siete, la Y sale de la tabla de 0x4B11 segun la pose del jugador -0x84 alto, 0x91 medio y 0x9f bajo-, el color es 0xF0 y el patron lo da 0x4B0C por oponente
	call esconde_los_tres_sprites		;4aea   ; los tres primeros, escondidos
	ld a,(0e171h)		;4aed   ; la X del golpe...
	sub 007h		;4af0   ; ...siete pixeles a la izquierda
	ld b,a			;4af2
	ld a,(0e054h)		;4af3   ; el oponente elige el patron
	ld hl,04b0ch		;4af6
	call suma_a_hl		;4af9   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld e,(hl)			;4afc
	ld a,(0e172h)		;4afd   ; y la pose del jugador, la altura
pon_el_chispazo_si_no:		; Dentro de pon_el_chispazo
	dec a			;4b00
	ld hl,04b11h		;4b01   ; la tabla de las tres alturas
	call suma_a_hl		;4b04
	ld a,(hl)			;4b07
	ld d,0f0h		;4b08   ; color 0xF0
	jr $+35		;4b0a

; ----------------------------------------------------------------------
; DATOS cinco_alturas: Cinco bytes, 06 06 06 0F 0F, que 0x4B3C del cartucho
;   indexa y deja en E
;   0x4b0c..0x4b11  (5 bytes)
DATA_cinco_alturas:
	defb 006h,006h,006h,00fh,00fh	; 4b0c

; ----------------------------------------------------------------------
; DATOS tres_patrones: Tres bytes, 0x84, 0x91 y 0x9f, que 0x4B44 del cartucho
;   indexa por (0xE172) menos uno y deja en A, con D a 0xF0
;   0x4b11..0x4b14  (3 bytes)
DATA_tres_patrones:
	defb 084h,091h,09fh	; 4b11

; ======================================================================
; CODIGO 0x4b14..0x4b3a  (38 bytes)
; ======================================================================


esconde_el_chispazo:		; Y = 0xE0, o sea fuera de pantalla, y X = 0
	ld b,000h		;4b14   ; X = 0
	ld a,0e0h		;4b16   ; Y = 0xE0: fuera
	jr escribe_el_cuarto_sprite		;4b18
pon_el_otro_sprite:		; El mismo cuarto sprite, pero en Y = 0x78, con la X de 0xE16E, color blanco y el patron que la tabla de 0x4B3A da para 0xE11D
	ld a,(0e16eh)		;4b1a   ; la X, de 0xE16E
	ld b,a			;4b1d
	ld a,(0e11dh)		;4b1e   ; 0xE11D elige el patron
	dec a			;4b21
	ld hl,04b3ah		;4b22   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | la tabla de los cinco
	call suma_a_hl		;4b25
	ld d,(hl)			;4b28
	ld e,00fh		;4b29   ; color 0x0f, blanco
	ld a,078h		;4b2b   ; y Y = 0x78
escribe_el_cuarto_sprite:		; Los cuatro bytes de 0xE0C0 -Y, X, patron y color- y los 0x80 de la tabla a la VRAM
	ld hl,0e0c0h		;4b2d   ; HL = 0xE0C0, el cuarto sprite
	ld (hl),a			;4b30   ; la Y
	inc hl			;4b31
	ld (hl),b			;4b32   ; la X
	inc hl			;4b33
	ld (hl),d			;4b34   ; el patron
	inc hl			;4b35
	ld (hl),e			;4b36   ; y el color
	jp vuelca_los_sprites		;4b37   ; y todo a la VRAM

; ----------------------------------------------------------------------
; DATOS cinco_alturas_mas: Cinco bytes, F4 F8 F8 FC FC, que 0x4B22 indexa y
;   deja en D, con E a 0x0f y A a 0x78
;   0x4b3a..0x4b3f  (5 bytes)
DATA_cinco_alturas_mas:
	defb 0f4h,0f8h,0f8h,0fch,0fch	; 4b3a

; ======================================================================
; CODIGO 0x4b3f..0x4b59  (26 bytes)
; ======================================================================


escribe_el_cuarto_sprite_si_no:		; Dentro de escribe_el_cuarto_sprite
	call esconde_los_tres_sprites		;4b3f   ; DISCO: cambia
	ld a,(0e1b0h)		;4b42
escribe_el_cuarto_sprite_si_no_2:		; Dentro de escribe_el_cuarto_sprite
	sub 007h		;4b45
	ld b,a			;4b47
	ld e,00dh		;4b48
	ld a,(0e1b1h)		;4b4a
	jr $-77		;4b4d
escribe_el_cuarto_sprite_por_aqui:		; Dentro de escribe_el_cuarto_sprite
	call no_hace_nada		;4b4f
	call borra_y_esconde_todos_los_sprites		;4b52   ; DISCO: cambia
	call L_5212		;4b55
	ret			;4b58

; ----------------------------------------------------------------------
; DATOS tabla_de_oponentes_patrones_4B59: parte (0x4B9C-0x4BB6 del cartucho)
;   de tabla_de_oponentes_patrones: Los cinco punteros a los guiones de PATRON
;   de la figura del oponente, indexados por 0xE054 desde 0x4BE5 del cartucho:
;   0x5E96, 0x61F6, 0x6468, 0x66CF y 0x68AA. En el mismo orden que los nombres
;   de 0x6BCB: WANG, TAO, CHEN, LANG y WU (con sus punteros recolocados)
;   0x4b59..0x4b73  (26 bytes)
DATA_tabla_de_oponentes_patrones_4B59:
	defb 096h,05eh,0f6h,061h,068h,064h,0cfh,066h,0aah,068h,01dh,061h,0cch,063h,046h,066h	; 4b59  .^.ahd.f.h.a.cFf
	defb 04dh,068h,047h,06ah,073h,04bh,07fh,04bh,08bh,04bh	; 4b69  MhGjsK.K.K

; ----------------------------------------------------------------------
; DATOS tres_guiones_cortos: Los tres guiones de doce bytes que despacha la
;   tabla de arriba, uno detras de otro: 0x4B73, 0x4B7F y 0x4B8B. Doce bytes
;   clavados los tres
;   0x4b73..0x4b97  (36 bytes)
DATA_tres_guiones_cortos:
	defb 010h,04fh,088h,070h,050h,040h,000h,070h,050h,040h,000h,000h	; 4b73  .O.pP@.pP@..
	defb 010h,0cfh,088h,030h,020h,0c0h,000h,030h,020h,0c0h,000h,000h	; 4b7f  ...0 ..0 ...
	defb 010h,0efh,088h,0f0h,0e0h,0e0h,000h,0f0h,0e0h,0e0h,000h,000h	; 4b8b  ............

; ======================================================================
; CODIGO 0x4b97..0x4c8f  (248 bytes)
; ======================================================================


monta_la_pantalla_de_combate:		; Con 0xE058 puesto se salta al oponente y solo dibuja el fondo. Si no, saca de las tablas de 0x4B59 y 0x4B63 los guiones del oponente de 0xE054 y los dibuja: el patron en la VRAM 0x2880 y el color en la 0x0880 y otra vez en la 0x0C40, los tres en dos tercios
	ld a,(0e058h)		;4b97   ; con 0xE058 puesto, solo el fondo
	and a			;4b9a
	jp nz,L_4BC3		;4b9b   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,(0e054h)		;4b9e   ; el oponente de turno
	push af			;4ba1
	ld hl,04b59h		;4ba2   ; la tabla de patrones
	call indexa_una_tabla_de_punteros		;4ba5
	ld hl,02880h		;4ba8   ; a la VRAM 0x2880, tiles 0x10 en adelante
	call dibuja_en_dos_tercios		;4bab
	pop af			;4bae
	ld hl,04b63h		;4baf   ; y la de colores
	call indexa_una_tabla_de_punteros		;4bb2
	push de			;4bb5
	ld hl,00880h		;4bb6   ; a la VRAM 0x0880...
	call dibuja_en_dos_tercios		;4bb9
	pop de			;4bbc
	ld hl,00c40h		;4bbd   ; ...y a la 0x0C40
	call dibuja_en_dos_tercios		;4bc0
L_4BC3:
	ld hl,022f0h		;4bc3
	ld de,06006h		;4bc6   ; DE = 0x6006, el patron del templo
	call dibuja_en_los_tres_tercios		;4bc9
	ld hl,002f0h		;4bcc   ; HL = VRAM 0x02F0, su color
	ld de,061b2h		;4bcf
	push de			;4bd2
	push hl			;4bd3
	call dibuja_en_los_tres_tercios		;4bd4
	pop hl			;4bd7
	ld de,003c0h		;4bd8   ; 0x3c0 mas alla: la VRAM 0x06b0
	add hl,de			;4bdb
	pop de			;4bdc
	call dibuja_en_los_tres_tercios		;4bdd
	ld a,(0e059h)		;4be0   ; 0xE059 decide si hay remate
	and a			;4be3
	jr z,espeja_los_tiles_del_oponente		;4be4
	dec a			;4be6
	ld hl,04b6dh		;4be7   ; la tabla de los tres guiones cortos
	call indexa_una_tabla_de_punteros		;4bea   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	push de			;4bed
	ld hl,00428h		;4bee   ; a la VRAM 0x0428...
	call dibuja_en_los_tres_tercios		;4bf1
	pop de			;4bf4
	ld hl,007e8h		;4bf5   ; ...y a la 0x07E8
	call dibuja_en_los_tres_tercios		;4bf8
espeja_los_tiles_del_oponente:		; Copia 0x3c0 bytes de la VRAM 0x2880 a la 0x2440, dando la vuelta a cada byte, y repite el mismo origen en la 0x2c40 y en la 0x3440. El destino, 0x2440, es el tile 0x88: exactamente 0x78 mas alla del 0x10 de donde se copia
	ld hl,02880h		;4bfb   ; HL = VRAM 0x2880, el tile 0x10
	ld de,02440h		;4bfe   ; DE = VRAM 0x2440, el tile 0x88
	ld b,003h		;4c01   ; tres tercios
espeja_un_tercio:		; 0x3c0 bytes leidos con RDVRM, del reves, y escritos con WRTVRM. El ORIGEN no avanza entre tercios: solo el destino
	push bc			;4c03
	push hl			;4c04
	push de			;4c05
	ld bc,003c0h		;4c06   ; 0x3c0 bytes, o sea 120 tiles
espeja_un_tercio_otra_vuelta:		; Dentro de espeja_un_tercio
	call 0004ah		;4c09   ; BIOS RDVRM - Reads the content of VRAM | leidos de la VRAM...
	call da_la_vuelta_al_byte		;4c0c   ; ...del reves...
	ex de,hl			;4c0f
	call 0004dh		;4c10   ; BIOS WRTVRM - Writes data in VRAM | ...y escritos en el otro sitio
	ex de,hl			;4c13
	inc hl			;4c14
	inc de			;4c15
	dec bc			;4c16
	ld a,b			;4c17
	or c			;4c18
	jr nz,espeja_un_tercio_otra_vuelta		;4c19
	pop de			;4c1b
	ld hl,00800h		;4c1c   ; 0x800: el tercio siguiente
	add hl,de			;4c1f
	ex de,hl			;4c20
	pop hl			;4c21   ; y el origen, otra vez el mismo
	pop bc			;4c22
	djnz espeja_un_tercio		;4c23
	ld c,000h		;4c25
	ld de,032b0h		;4c27
copia_un_tile_de_vram_a_vram:		; Coge de la tabla de 0x4C8F la direccion que toque y lleva ocho bytes a donde apunte DE
	ld hl,04c8fh		;4c2a   ; la tabla de las once direcciones
	push bc			;4c2d   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	push de			;4c2e
	ld a,c			;4c2f   ; por el numero de tile
	call indexa_una_tabla_de_punteros		;4c30
	ex de,hl			;4c33
	pop de			;4c34
	ld b,008h		;4c35   ; ocho bytes, o sea un tile
copia_un_tile_de_vram_a_vram_otra_vuelta:		; Dentro de copia_un_tile_de_vram_a_vram
	call 0004ah		;4c37   ; BIOS RDVRM - Reads the content of VRAM
	ex de,hl			;4c3a
	call 0004dh		;4c3b   ; BIOS WRTVRM - Writes data in VRAM
	ex de,hl			;4c3e
	inc hl			;4c3f
	inc de			;4c40
	djnz copia_un_tile_de_vram_a_vram_otra_vuelta		;4c41
	pop bc			;4c43
	inc c			;4c44
	ld a,c			;4c45
	cp 00bh		;4c46
	jr c,copia_un_tile_de_vram_a_vram		;4c48
	ld hl,012b0h		;4c4a
	ld a,0f0h		;4c4d
	ld bc,00060h		;4c4f
	call 00056h		;4c52   ; BIOS FILVRM - Fills VRAM with value
	ld hl,01800h		;4c55
	ld bc,00020h		;4c58
	xor a			;4c5b
	call 00056h		;4c5c   ; BIOS FILVRM - Fills VRAM with value
	ld b,00dh		;4c5f
L_4C61:
	push bc			;4c61
	ld hl,04cadh		;4c62   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | la tabla de los trece guiones
	ld a,b			;4c65
	dec a			;4c66   ; el indice va de 12 a 0
	call indexa_una_tabla_de_punteros		;4c67
	push de			;4c6a
	ld hl,04cc7h		;4c6b   ; y la de los trece destinos
	ld a,b			;4c6e
	dec a			;4c6f
	call indexa_una_tabla_de_punteros		;4c70
	ex de,hl			;4c73
	pop de			;4c74
	call dibuja_el_guion_en_el_puerto_cero		;4c75   ; el guion, dibujado
	pop bc			;4c78
	djnz L_4C61		;4c79
	ld hl,01a00h		;4c7b   ; HL = VRAM 0x1A00, el original
	ld de,01910h		;4c7e   ; DE = VRAM 0x1910, donde va el espejo
	ld c,030h		;4c81   ; 0x30 filas de dieciseis bytes
	call refleja_varias_filas		;4c83
	ld hl,01e40h		;4c86   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | HL = VRAM 0x1E40
	ld de,05cadh		;4c89   ; DE = 0x5CAD, el ultimo guion
	jp dibuja_el_guion_en_el_puerto_cero		;4c8c

; ----------------------------------------------------------------------
; DATOS tabla_de_tiles_a_copiar: Once direcciones de VRAM -0x20d0, 0x2158,
;   0x2178, 0x2170, 0x2108, 0x2168, 0x2148, 0x2088, 0x20c8, 0x20c0 y 0x20a8-,
;   todas en la tabla de patrones. El bucle de 0x4C2A las recorre con C de 0 a
;   10 y copia ocho bytes de cada una a partir de 0x32b0, leyendo con RDVRM y
;   escribiendo con WRTVRM: son once tiles que se reordenan sin volver a pasar
;   por la ROM
;   0x4c8f..0x4ca5  (22 bytes)
DATA_tabla_de_tiles_a_copiar:
	defw 020d0h,02158h,02178h,02170h,02108h,02168h,02148h,02088h,020c8h,020c0h,020a8h	; 4c8f

; ======================================================================
; CODIGO 0x4ca5..0x4cad  (8 bytes)
; ======================================================================


indexa_una_tabla_de_punteros:		; DE := la palabra que haya en HL mas A por dos. El sumador de todas las tablas indexadas del cartucho, y el que hace falta declarar para que el trazado siga sus destinos
	add a,a			;4ca5   ; A por dos, que son punteros
	call suma_a_hl		;4ca6   ; sumado a la tabla
	ld e,(hl)			;4ca9   ; DISCO: al gancho en vez de `ld e,(hl)` | el byte bajo...
	inc hl			;4caa
	ld d,(hl)			;4cab   ; ...y el alto
	ret			;4cac

; ----------------------------------------------------------------------
; DATOS tabla_de_los_trece_guiones: Los trece punteros que recorre el bucle de
;   0x4C61, de B=13 a B=1, o sea del ultimo al primero: 0x591C, 0x5945,
;   0x599D, 0x59EE, 0x5A3A, 0x5A90, 0x5AF5, 0x5B08, 0x5B32, 0x5B6B, 0x5B8F,
;   0x5B94 y 0x5BD3 (con sus punteros recolocados)
;   0x4cad..0x4cc7  (26 bytes)
DATA_tabla_de_los_trece_guiones:
	defb 01ch,059h,045h,059h,09dh,059h,0eeh,059h,03ah,05ah,090h,05ah,0f5h,05ah,008h,05bh	; 4cad  .YEY.Y.Y:Z.Z.Z.[
	defb 032h,05bh,06bh,05bh,08fh,05bh,094h,05bh,0d3h,05bh	; 4cbd  2[k[.[.[.[

; ----------------------------------------------------------------------
; DATOS tabla_de_los_trece_destinos: Y las trece direcciones de VRAM donde va
;   cada uno, en el mismo orden: 0x1a00, 0x1a40, 0x1ac0, 0x1b40, 0x1bc0,
;   0x1c40, 0x1cc0, 0x1ce0, 0x1d20, 0x1d80, 0x1da0, 0x1e00 y 0x1e60. Todas
;   caen en 0x1800-0x1fff, que es donde R6 = 0x03 pone la TABLA DE PATRONES DE
;   SPRITE. O sea que estos trece guiones no dibujan fondo: dibujan las
;   figuras del luchador, y por eso 0x4C7B copia luego 0x1a00 sobre 0x1910
;   dandoles la vuelta bit a bit, para tenerlas tambien mirando al otro lado
;   0x4cc7..0x4ce1  (26 bytes)
DATA_tabla_de_los_trece_destinos:
	defw 01a00h,01a40h,01ac0h,01b40h,01bc0h,01c40h,01cc0h,01ce0h,01d20h,01d80h,01da0h,01e00h,01e60h	; 4cc7

; ======================================================================
; CODIGO 0x4ce1..0x4d2b  (74 bytes)
; ======================================================================


L_4CE1:
	ld a,(0e165h)		;4ce1   ; el golpe de este cuadro...
	ld (0e166h),a		;4ce4   ; ...se guarda para el siguiente
	ld a,(0e150h)		;4ce7   ; con un movimiento en marcha, a despachar
	and a			;4cea
	jr nz,despacha_el_estado		;4ceb
	call L_4F0B		;4ced   ; lee lo que se pide
	ld hl,0e152h		;4cf0   ; HL = 0xE152, el movimiento pedido
	ld a,(hl)			;4cf3
	and a			;4cf4   ; sin nada pedido, a despachar
	jr z,despacha_el_estado		;4cf5
	cp 002h		;4cf7   ; el 2...
	jr z,despacha_el_estado		;4cf9
	cp 004h		;4cfb   ; ...el 4...
	jr z,despacha_el_estado		;4cfd
	cp 008h		;4cff   ; ...y el 8 se encadenan
	jr z,despacha_el_estado		;4d01
	dec hl			;4d03
	xor (hl)			;4d04   ; y tambien si repite lo de 0xE151
	jr nz,despacha_el_estado		;4d05
	ld (0e150h),a		;4d07   ; se acepta: a 0xE150 y a 0xE165
	ld (0e165h),a		;4d0a
	ret			;4d0d
despacha_el_estado:		; Con 0xE150 justo en 0x0c suena la melodia 1. Luego baja 0xE150 en uno y reparte por la tabla de 0x4D2B con el movimiento de 0xE152
	ld a,(0e150h)		;4d0e   ; los cuadros que quedan
	cp 00ch		;4d11   ; justo en 0x0c...
	jr nz,despacha_el_estado_si_no		;4d13
	ld a,001h		;4d15   ; ...suena la melodia 1
	call 0c829h		;4d17   ; DISCO: al gancho (suena) en vez de `call pon_la_melodia`
despacha_el_estado_si_no:		; Dentro de despacha_el_estado
	xor a			;4d1a
	ld (0e165h),a		;4d1b   ; el golpe, borrado
	ld a,(0e152h)		;4d1e   ; el movimiento pedido
	ld hl,0e150h		;4d21
	dec (hl)			;4d24   ; un cuadro menos
	ld hl,04d2bh		;4d25   ; DISCO: cambia; en el cartucho, `ld hl,04d6eh / call despacha_por_la_tabla_de_al_lado / xor a` | y a la tabla de los treinta y dos
	call despacha_por_la_tabla_de_al_lado		;4d28

; ----------------------------------------------------------------------
; DATOS tabla_de_saltos_4d2b: Tabla de saltos de la despachadora 0x4037 tras
;   el call de 0x4D28: 32 punteros a rutinas (0x4D6B, 0x4D70, 0x4DB9, 0x4D6B,
;   0x4DF5, 0x4EEC, 0x4EFA, 0x4D6B, 0x4DBF, 0x4EE5, 0x4EF3, 0x4D6B, 0x4D6B,
;   0x4D6B, 0x4D6B, 0x4D6B, 0x4F01, 0x4E1B, 0x4EB0, 0x4D6B, 0x4EDE, 0x4E1B,
;   0x4EB0, 0x4D6B, 0x4ED7, 0x4E1B, 0x4EB0, 0x4D6B, 0x4D6B, 0x4D6B, 0x4D6B,
;   0x4D6B)
;   0x4d2b..0x4d6b  (64 bytes)
DATA_tabla_de_saltos_4d2b:
	defb 06bh,04dh,070h,04dh,0b9h,04dh,06bh,04dh,0f5h,04dh,0ech,04eh,0fah,04eh,06bh,04dh	; 4d2b  kMpM.MkM.M.N.NkM	DISCO: datos distintos del cartucho (desde 0x4D31, 28 bytes)
	defb 0bfh,04dh,0e5h,04eh,0f3h,04eh,06bh,04dh,06bh,04dh,06bh,04dh,06bh,04dh,06bh,04dh	; 4d3b  .M.N.NkMkMkMkMkM
	defb 001h,04fh,01bh,04eh,0b0h,04eh,06bh,04dh,0deh,04eh,01bh,04eh,0b0h,04eh,06bh,04dh	; 4d4b  .O.N.NkM.N.N.NkM	DISCO: datos distintos del cartucho (desde 0x4D51, 4 bytes)
	defb 0d7h,04eh,01bh,04eh,0b0h,04eh,06bh,04dh,06bh,04dh,06bh,04dh,06bh,04dh,06bh,04dh	; 4d5b  .N.N.NkMkMkMkMkM

; ======================================================================
; CODIGO 0x4d6b..0x4d9e  (51 bytes)
; ======================================================================


el_estado_que_no_hace_nada:		; A y B a cero y a 0x4F28. Es a donde van catorce de las treinta y dos entradas de la tabla
	xor a			;4d6b   ; DISCO: cambia | nada que hacer
	ld b,a			;4d6c
	jp fija_los_cuadros_y_dibuja		;4d6d
el_salto:		; Recorre la curva de 0x4D9E con 0xE163 de indice y le suma cada valor a 0xE160, que es la Y del jugador: seis cuadros de -4, cuatro de -3, dos de -2, uno de -1 y luego los positivos, o sea que sube deprisa, se para arriba y baja. En los dos primeros cuadros, con el disparo pulsado, apunta el movimiento 0x11 en 0xE152: el golpe en el aire. Cuando la curva da su 0xA0 de cierre, se acabo el salto
	ld hl,0e163h		;4d70   ; HL = 0xE163, por donde va el salto
	ld a,(hl)			;4d73
	push af			;4d74
	cp 002h		;4d75   ; solo en los dos primeros cuadros...
	jr nc,el_salto_por_aqui		;4d77
	ld a,(0e00ah)		;4d79   ; ...y con el disparo pulsado...
	bit 4,a		;4d7c
	jr z,el_salto_por_aqui		;4d7e
	ld a,011h		;4d80   ; ...se apunta el movimiento 0x11
	ld (0e152h),a		;4d82
el_salto_por_aqui:		; Dentro de el_salto
	pop af			;4d85
	inc (hl)			;4d86   ; un cuadro mas de salto
	ld hl,04d9eh		;4d87   ; la curva de avance
	call suma_a_hl		;4d8a   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(hl)			;4d8d
	cp 0a0h		;4d8e   ; su 0xA0 acaba el salto
	jr z,el_estado_que_no_hace_nada		;4d90
	ld hl,0e160h		;4d92
	add a,(hl)			;4d95   ; y si no, el valor se suma a la Y
	ld (hl),a			;4d96
	ld a,001h		;4d97
	ld b,004h		;4d99   ; B = 4, la pose
	jp fija_los_cuadros_y_dibuja		;4d9b

; ----------------------------------------------------------------------
; DATOS curva_de_avance: Veintiseis valores y un 0xA0 de cierre: FC FC FC FC
;   FC FC FD FD FD FD FE FE FF 01 02 02 03 03 03 03 04 04 04 04 04 04. 0x4D87
;   los indexa uno por vuelta y se lo suma a 0xE160; cuando le sale el 0xA0 de
;   0x4DB8 se va al estado que no hace nada. Leidos con signo van de -4 a +4
;   pasando por cero: primero atras, cada vez menos, y luego adelante, cada
;   vez mas
;   0x4d9e..0x4db9  (27 bytes)
DATA_curva_de_avance:
	defb 0fch,0fch,0fch,0fch,0fch,0fch,0fdh,0fdh,0fdh,0fdh,0feh,0feh,0ffh,001h,002h,002h	; 4d9e  ................
	defb 003h,003h,003h,003h,004h,004h,004h,004h,004h,004h,0a0h	; 4dae  ...........

; ======================================================================
; CODIGO 0x4db9..0x5063  (682 bytes)
; ======================================================================


el_estado_de_la_pose_ocho:		; A a cero y B a 8
	xor a			;4db9
	ld b,008h		;4dba   ; B = 8, la pose
	jp fija_los_cuadros_y_dibuja		;4dbc
anda_hacia_delante:		; Borra 0xE162 y 0xE150, y mientras 0xE161 no llegue a 0xDD lo sube de uno en uno; 0x542F dice si hay algo que lo pare
	xor a			;4dbf   ; 0xE162 y 0xE150, a cero
	ld (0e162h),a		;4dc0
	ld (0e150h),a		;4dc3
	ld hl,0e161h		;4dc6   ; HL = 0xE161, la posicion
	ld a,(hl)			;4dc9
	cp 0ddh		;4dca   ; con 0xDD ya no se puede seguir
	jp nc,el_estado_que_no_hace_nada		;4dcc   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	push hl			;4dcf
	call mide_la_separacion		;4dd0   ; y 0x542F dice si hay tope
	pop hl			;4dd3
	and a			;4dd4
	jr z,un_paso_adelante		;4dd5
	ld a,b			;4dd7
	dec a			;4dd8
	jp z,el_estado_que_no_hace_nada		;4dd9   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
un_paso_adelante:		; Dos pixeles y a la animacion de andar
	inc (hl)			;4ddc   ; un paso adelante
	inc (hl)			;4ddd   ; el segundo pixel
	jr y_a_la_animacion		;4dde
alterna_la_pose_de_andar:		; Cada ocho cuadros cambia 0xE164 entre 0 y 0x12, que son las dos poses de la zancada, y la deja en B
	ld hl,0e164h		;4de0   ; HL = 0xE164, la pose de la zancada
	ld a,(0e003h)		;4de3
	and 006h		;4de6   ; uno de cada ocho cuadros
	ld a,(hl)			;4de8
	jr nz,alterna_la_pose_de_andar_si_no_2		;4de9
	and a			;4deb
	ld a,000h		;4dec   ; la 0...
	jr nz,alterna_la_pose_de_andar_si_no		;4dee
	ld a,012h		;4df0   ; ...o la 0x12
alterna_la_pose_de_andar_si_no:		; Dentro de alterna_la_pose_de_andar
	ld (hl),a			;4df2   ; guardada
alterna_la_pose_de_andar_si_no_2:		; Dentro de alterna_la_pose_de_andar
	ld b,a			;4df3   ; y a B, que es lo que se dibuja
	ret			;4df4
anda_hacia_atras:		; Lo mismo al reves: 0xE162 puesto, y mientras 0xE161 no baje de 0x23 se resta de dos en dos
	xor a			;4df5
	ld (0e150h),a		;4df6   ; el movimiento, cerrado
	inc a			;4df9
	ld (0e162h),a		;4dfa   ; 0xE162 puesto: mirando al otro lado
	ld hl,0e161h		;4dfd   ; HL = 0xE161, la posicion
	ld a,(hl)			;4e00
	cp 023h		;4e01   ; con 0x23 ya no se puede seguir
	jp c,el_estado_que_no_hace_nada		;4e03   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	push hl			;4e06
	call mide_la_separacion		;4e07   ; y 0x542F dice si hay tope
	pop hl			;4e0a
	and a			;4e0b
	jr nz,anda_hacia_atras_si_no		;4e0c
	ld a,b			;4e0e
	dec a			;4e0f
	jp z,el_estado_que_no_hace_nada		;4e10   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
anda_hacia_atras_si_no:		; Dentro de anda_hacia_atras
	dec (hl)			;4e13   ; dos pixeles atras
	dec (hl)			;4e14
y_a_la_animacion:		; La pose de la zancada y a dibujar
	call alterna_la_pose_de_andar		;4e15   ; la pose de andar
	jp dibuja_la_pose_de_b		;4e18
el_salto_con_golpe:		; Igual que el salto normal, pero atento al disparo: si esta suelto se apunta en 0xE124, y con 0xE123 a cero, 0xE124 puesto, el salto pasado del cuadro 0x0b y el disparo otra vez pulsado, se pide el movimiento 9 y suena la melodia 1. O sea que hay que SOLTAR y volver a pulsar en el aire
	ld a,(0e00ah)		;4e1b   ; el estado del disparo
	and 010h		;4e1e   ; con el bit 4 a cero...
	jr nz,mira_si_se_pide_el_golpe_en_el_aire		;4e20
	inc a			;4e22
	ld (0e124h),a		;4e23   ; ...se apunta que esta suelto
mira_si_se_pide_el_golpe_en_el_aire:		; Las cuatro condiciones seguidas
	ld hl,0e123h		;4e26   ; HL = 0xE123, el golpe en marcha
	ld a,(hl)			;4e29
	and a			;4e2a
	jr nz,recorre_la_curva_del_salto		;4e2b   ; con uno en marcha, no
	inc hl			;4e2d
	ld a,(hl)			;4e2e   ; hace falta haberlo soltado
	and a			;4e2f
	jr z,recorre_la_curva_del_salto		;4e30
	ld a,(0e163h)		;4e32   ; y que el salto pase del cuadro 0x0b
	cp 00bh		;4e35
	jr c,recorre_la_curva_del_salto		;4e37
	ld a,(0e00ah)		;4e39   ; y el disparo, pulsado otra vez
	bit 4,a		;4e3c
	jr z,recorre_la_curva_del_salto		;4e3e
	ld a,009h		;4e40
	dec hl			;4e42
	ld (hl),a			;4e43   ; el golpe 9, pedido
	ld a,001h		;4e44   ; y su melodia
	call 0c829h		;4e46   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
recorre_la_curva_del_salto:		; La misma curva de 0x4D9E que el salto normal; su 0xA0 de cierre borra 0xE123 y 0xE124 y acaba
	ld hl,0e163h		;4e49   ; HL = 0xE163, por donde va el salto
	ld a,(hl)			;4e4c
	inc (hl)			;4e4d   ; un cuadro mas
	ld hl,04d9eh		;4e4e   ; la curva de avance
	call suma_a_hl		;4e51
	ld a,(hl)			;4e54
	cp 0a0h		;4e55   ; su 0xA0 cierra el salto
	jp nz,avanza_en_el_aire		;4e57
	xor a			;4e5a
	ld (0e123h),a		;4e5b   ; los dos avisos del golpe, borrados
	ld (0e124h),a		;4e5e
	jp el_estado_que_no_hace_nada		;4e61   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
avanza_en_el_aire:		; Suma el valor de la curva a la Y, y del cuadro 3 en adelante mueve tambien la posicion: cuatro pixeles atras si 0xE162 esta puesto y cuatro adelante si no, con sus topes en 0x22 y 0xE0
	ld hl,0e160h		;4e64   ; HL = 0xE160, la Y del jugador
	add a,(hl)			;4e67
	ld (hl),a			;4e68
	ld a,001h		;4e69
	ld (0e150h),a		;4e6b   ; un cuadro de movimiento
	ld a,(0e163h)		;4e6e
	cp 003h		;4e71   ; hasta el cuadro 3 no se mueve
	jr c,la_pose_cuatro		;4e73
	ld hl,0e161h		;4e75
	ld a,(0e162h)		;4e78   ; 0xE162 dice hacia donde
	and a			;4e7b
	ld a,(hl)			;4e7c
	jr z,avanza_en_el_aire_si_no_2		;4e7d
	sub 004h		;4e7f   ; cuatro pixeles atras...
	cp 022h		;4e81   ; ...con su tope en 0x22
	jr c,avanza_en_el_aire_si_no		;4e83
	ld (hl),a			;4e85
avanza_en_el_aire_si_no:		; Dentro de avanza_en_el_aire
	ld a,005h		;4e86   ; pose 5 volando a la izquierda
	ld c,00dh		;4e88
	jr y_la_pose_del_golpe		;4e8a
avanza_en_el_aire_si_no_2:		; Dentro de avanza_en_el_aire
	add a,004h		;4e8c   ; cuatro adelante...
	cp 0e0h		;4e8e   ; ...con su tope en 0xE0
	jr nc,avanza_en_el_aire_si_no_3		;4e90
	ld (hl),a			;4e92
avanza_en_el_aire_si_no_3:		; Dentro de avanza_en_el_aire
	ld a,004h		;4e93   ; pose 4 volando a la derecha
	ld c,00ch		;4e95
y_la_pose_del_golpe:		; Con 0xE123 en 2 o mas, se baja uno, se usa la otra pose -0x0d o 0x0c- y se apunta el golpe 5 en 0xE165
	ld b,a			;4e97
	ld hl,0e123h		;4e98
	ld a,(hl)			;4e9b
	cp 002h		;4e9c   ; de 2 para arriba
	jr c,y_la_pose_del_golpe_si_no		;4e9e
	dec (hl)			;4ea0   ; un cuadro menos de golpe
	ld b,c			;4ea1   ; y la pose del golpe en el aire
	ld a,005h		;4ea2
	ld (0e165h),a		;4ea4   ; el golpe 5, apuntado
y_la_pose_del_golpe_si_no:		; Dentro de y_la_pose_del_golpe
	ld a,b			;4ea7
	jp fija_la_pose		;4ea8   ; y la pose, montada
la_pose_cuatro:		; B = 4 y a dibujar
	ld b,004h		;4eab   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | B = 4, la pose
	jp dibuja_la_pose_de_b		;4ead
el_barrido:		; Apunta el golpe 4 en 0xE165 y usa la pose 0x0a o la 0x0b segun el lado. Solo dibuja esa pose mientras 0xE150 este entre 4 y 7 o entre 8 y 0x0b; fuera de esos tramos vuelve a la pose 8
	ld a,004h		;4eb0   ; el golpe 4
	ld (0e165h),a		;4eb2
	ld a,(0e162h)		;4eb5   ; el lado al que se mira
	and a			;4eb8
	ld a,00ah		;4eb9   ; pose 0x0a a la derecha...
	jr z,el_barrido_si_no		;4ebb
	inc a			;4ebd   ; ...y 0x0b a la izquierda
el_barrido_si_no:		; Dentro de el_barrido
	ld b,a			;4ebe
	ld a,(0e150h)		;4ebf   ; los cuadros que quedan
	cp 00ch		;4ec2   ; de 0x0c para arriba, la pose de espera
	jr nc,el_barrido_por_aqui		;4ec4
	cp 008h		;4ec6   ; entre 8 y 0x0b, la del golpe
	jr nc,el_barrido_si_no_2		;4ec8
	cp 004h		;4eca   ; y por debajo de 4, la de espera
	jr c,el_barrido_por_aqui		;4ecc
el_barrido_si_no_2:		; Dentro de el_barrido
	ld a,b			;4ece
	jp fija_la_pose		;4ecf
el_barrido_por_aqui:		; Dentro de el_barrido
	ld b,008h		;4ed2   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | B = 8, la pose de espera
	jp dibuja_la_pose_de_b		;4ed4
golpe_1_derecha:		; C = 1 y pose 2, mirando a la derecha
	ld c,001h		;4ed7   ; C = 1, el primer golpe
	ld b,002h		;4ed9   ; B = 2, su pose
	jp el_golpe_a_la_derecha		;4edb
golpe_1_izquierda:		; El mismo golpe hacia el otro lado
	ld c,001h		;4ede   ; C = 1
	ld b,002h		;4ee0   ; B = 2
	jp el_golpe_a_la_izquierda		;4ee2
golpe_2_derecha:		; C = 2 y pose 6
	ld c,002h		;4ee5   ; C = 2, el segundo golpe
	ld b,006h		;4ee7   ; B = 6, su pose
	jp el_golpe_a_la_derecha		;4ee9
golpe_2_izquierda:		; El mismo hacia el otro lado
	ld c,002h		;4eec   ; C = 2
	ld b,006h		;4eee   ; B = 6
	jp el_golpe_a_la_izquierda		;4ef0
golpe_3_derecha:		; C = 3 y pose 0x0e
	ld c,003h		;4ef3   ; C = 3, el tercer golpe
	ld b,00eh		;4ef5   ; B = 0x0e, su pose
	jp el_golpe_a_la_derecha		;4ef7
golpe_3_izquierda:		; El mismo hacia el otro lado
	ld c,003h		;4efa   ; C = 3
	ld b,00eh		;4efc   ; B = 0x0e
	jp el_golpe_a_la_izquierda		;4efe
golpe_1_hacia_donde_se_mire:		; Mira 0xE162 y se va al 0x4ED7 o al 0x4EDE
	ld a,(0e162h)		;4f01   ; el lado al que se mira
	and a			;4f04
	jp z,golpe_1_derecha		;4f05
	jp golpe_1_izquierda		;4f08
L_4F0B:
	ld hl,0e152h		;4f0b   ; HL = 0xE152, el movimiento pedido
	ld a,(hl)			;4f0e
	dec hl			;4f0f
	ld (hl),a			;4f10   ; el de antes pasa a 0xE151
	ld a,(0e00ah)		;4f11   ; los mandos de este cuadro
	and 01fh		;4f14   ; y solo los cinco bits de direccion y disparo
	inc hl			;4f16
	ld (hl),a			;4f17
	and a			;4f18
	jr nz,lee_lo_que_se_pide_si_no		;4f19
	inc a			;4f1b   ; sin nada, un cuadro...
	jr lee_lo_que_se_pide_si_no_2		;4f1c
lee_lo_que_se_pide_si_no:		; Dentro de lee_lo_que_se_pide
	ld a,00dh		;4f1e   ; ...y con algo, trece
lee_lo_que_se_pide_si_no_2:		; Dentro de lee_lo_que_se_pide
	ld (0e150h),a		;4f20
	xor a			;4f23
	ld (0e163h),a		;4f24   ; y el salto, a cero
	ret			;4f27
fija_los_cuadros_y_dibuja:		; Deja A en 0xE150 y cae en 0x4F2B
	ld (0e150h),a		;4f28   ; los cuadros del movimiento
dibuja_la_pose_de_b:		; Ajusta el lado y monta la pose
	call la_pose_segun_el_lado		;4f2b   ; el lado y la pose
	jr fija_la_pose		;4f2e   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
la_pose_segun_el_lado:		; Mirando a la derecha se usa B tal cual; a la izquierda, B mas uno. Por eso las poses van de dos en dos
	call mira_si_hay_que_darse_la_vuelta		;4f30
	ld a,(0e162h)		;4f33   ; el lado al que se mira
	and a			;4f36
	ld a,b			;4f37   ; a la derecha, B tal cual
	ret z			;4f38
	inc a			;4f39   ; y a la izquierda, la de al lado
	ret			;4f3a
mira_si_hay_que_darse_la_vuelta:		; Solo con 0xE058 a cero y la Y de 0xE160 en 0x85 o mas, o sea con los pies en el suelo: en el aire no se gira. Entonces 0x542F dice de que lado esta el otro y 0xE162 se pone al contrario
	ld a,(0e058h)		;4f3b   ; con 0xE058 puesto no se gira
	and a			;4f3e
	ret nz			;4f3f
	ld a,(0e160h)		;4f40   ; la Y del jugador
	cp 085h		;4f43   ; y por encima de 0x85, o sea en el aire, tampoco
	ret c			;4f45
	push bc			;4f46
	call mide_la_separacion		;4f47   ; de que lado esta el otro
	xor 001h		;4f4a   ; al reves...
	ld (0e162h),a		;4f4c   ; ...y ese es el lado al que se mira
	pop bc			;4f4f
	ret			;4f50
el_golpe_a_la_derecha:		; 0xE162 a cero y a la parte comun
	xor a			;4f51   ; mirando a la derecha
	jr monta_el_golpe		;4f52
el_golpe_a_la_izquierda:		; 0xE162 a uno
	ld a,001h		;4f54   ; mirando a la izquierda
monta_el_golpe:		; Guarda el lado, apunta el golpe de C en 0xE165 y saca la pose. Solo se dibuja la pose del golpe mientras 0xE150 este entre 4 y 0x0a; fuera de ahi se usa la pose 0 o la 1 segun el lado
	ld (0e162h),a		;4f56   ; el lado, guardado
	ld a,c			;4f59
	ld (0e165h),a		;4f5a   ; el numero de golpe
	call la_pose_segun_el_lado		;4f5d   ; la pose, ajustada al lado
	ld b,a			;4f60
	ld a,(0e150h)		;4f61
	cp 00bh		;4f64   ; de 0x0b para arriba, todavia no
	jr nc,monta_el_golpe_por_aqui		;4f66
	cp 004h		;4f68   ; y por debajo de 4, ya no
	jr c,monta_el_golpe_por_aqui		;4f6a
	ld a,b			;4f6c
	jr fija_la_pose		;4f6d
monta_el_golpe_por_aqui:		; Dentro de monta_el_golpe
	ld a,(0e162h)		;4f6f   ; fuera del tramo, la pose de reposo
	and a			;4f72
	jr z,fija_la_pose		;4f73
	ld a,001h		;4f75   ; o la 1 si mira a la izquierda
fija_la_pose:		; Deja A en 0xE154, que es lo que 0x4F9E indexa para sacar la receta
	ld (0e154h),a		;4f77   ; la pose, puesta
	ret			;4f7a
monta_la_pose:		; Reparte los seis patrones de 0x5063 por los seis primeros sprites de 0xE0C4, borra 0xE171 y 0xE172, y ejecuta la receta que 0xE154 elija en la tabla de 0x5069
	ld hl,0e0c4h		;4f7b   ; HL = 0xE0C4, los sprites del jugador
	ld de,05063h		;4f7e   ; DE = 0x5063, los seis patrones
	ld b,006h		;4f81   ; seis
reparte_los_seis_patrones:		; De dos en dos, para caer siempre en el campo de patron y no tocar las coordenadas ni el color
	inc hl			;4f83   ; dos posiciones: el campo de patron
	inc hl			;4f84
	ld a,(de)			;4f85   ; el patron que toca
	ld (hl),a			;4f86
	inc hl			;4f87   ; y otras dos hasta el sprite siguiente
	inc hl			;4f88
	inc de			;4f89
	djnz reparte_los_seis_patrones		;4f8a
	ld a,(0e160h)		;4f8c   ; C = la Y del jugador
	ld c,a			;4f8f
	ld a,(0e161h)		;4f90   ; B = su X
	ld b,a			;4f93
	xor a			;4f94
	ld (0e172h),a		;4f95   ; 0xE172 y 0xE171, borrados
	ld (0e171h),a		;4f98
	ld a,(0e154h)		;4f9b   ; la pose de ahora
	ld hl,05069h		;4f9e   ; la tabla de las veintidos recetas
	add a,a			;4fa1   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | por dos, que son punteros
	call suma_a_hl		;4fa2
	ld e,(hl)			;4fa5
	inc hl			;4fa6
	ld d,(hl)			;4fa7
	ex de,hl			;4fa8
el_campo_setenta:		; Con el nibble alto en 0x7-, el bajo va a 0xE174; si no, ahi queda un cero
	ld a,(hl)			;4fa9
	and 0f0h		;4faa   ; el nibble alto
	cp 070h		;4fac   ; el 0x7-...
	ld a,000h		;4fae
	jr nz,el_campo_ochenta		;4fb0
	ld a,(hl)			;4fb2
	and 00fh		;4fb3   ; ...deja su nibble bajo
	inc hl			;4fb5
el_campo_ochenta:		; Con el nibble alto en 0x8-, el bajo va a 0xE172, que es la pose con la que se comprueban los golpes
	ld (0e174h),a		;4fb6   ; a 0xE174
	ld de,0e172h		;4fb9   ; DE = 0xE172
	ld a,(hl)			;4fbc
	and 0f0h		;4fbd
	cp 080h		;4fbf   ; el 0x8-...
	jr nz,las_tres_posiciones		;4fc1
	ld a,(hl)			;4fc3
	and 00fh		;4fc4   ; ...deja su nibble bajo
	ld (de),a			;4fc6
	inc hl			;4fc7
las_tres_posiciones:		; Tres bytes seguidos, cada uno sumado a la X del jugador, que van a 0xE1B2: son donde queda cada una de las tres armas
	push bc			;4fc8
	ld b,003h		;4fc9   ; tres
	ld de,0e1b2h		;4fcb   ; DE = 0xE1B2, la terna
las_tres_posiciones_otra_vuelta:		; Dentro de las_tres_posiciones
	ld a,(0e161h)		;4fce   ; la X del jugador...
	add a,(hl)			;4fd1   ; ...mas lo que diga la receta
	ld (de),a			;4fd2
	inc hl			;4fd3
	inc de			;4fd4
	djnz las_tres_posiciones_otra_vuelta		;4fd5
	pop bc			;4fd7
	ld a,(0e162h)		;4fd8   ; el lado al que se mira
	and a			;4fdb
	jr z,monta_los_sprites		;4fdc   ; a la derecha, el cuerpo normal
	ld e,(hl)			;4fde   ; y a la izquierda, la receta que este puntero diga
	inc hl			;4fdf
	ld d,(hl)			;4fe0
	ex de,hl			;4fe1
	ld de,0e0c4h		;4fe2   ; DE = 0xE0C4, el primer sprite del jugador
monta_los_sprites_espejados:		; El cuerpo de la izquierda. La primera coordenada se suma tal cual y la segunda se ESPEJA: 0x10 mas el dato, cambiado de signo, mas la del jugador
	ld a,(hl)			;4fe5   ; el nibble alto
	and 0f0h		;4fe6
	cp 080h		;4fe8   ; el 0x8- cierra la lista
	jr z,cierra_la_lista_de_sprites		;4fea
	ld a,(hl)			;4fec
	add a,c			;4fed   ; la primera coordenada, sumada
	ld (de),a			;4fee
	inc hl			;4fef
	inc de			;4ff0
	ld a,010h		;4ff1   ; y la segunda, espejada
	add a,(hl)			;4ff3
	neg		;4ff4
	add a,b			;4ff6
	ld (de),a			;4ff7
	inc hl			;4ff8
	inc de			;4ff9
	push bc			;4ffa
	ld b,a			;4ffb
	ld a,(hl)			;4ffc
	and 0f0h		;4ffd
	cp 0f0h		;4fff   ; con 0xF- de por medio...
	jr nz,monta_los_sprites_espejados_si_no		;5001
	ld a,(hl)			;5003
	and 00fh		;5004
	ld c,a			;5006
	ld a,010h		;5007
	sub c			;5009
	add a,b			;500a
	ld (0e171h),a		;500b   ; ...sale la X del golpe, tambien espejada
	inc hl			;500e
monta_los_sprites_espejados_si_no:		; Dentro de monta_los_sprites_espejados
	pop bc			;500f
	ld a,(hl)			;5010
	ld (de),a			;5011   ; el patron
	inc hl			;5012
	inc de			;5013
	ld a,(hl)			;5014
	ld (de),a			;5015   ; y el color, tal cual
	inc hl			;5016
	inc de			;5017
	jr monta_los_sprites_espejados		;5018
cierra_la_lista_de_sprites:		; Un 0xD0 en el campo Y, que es lo que el TMS9918 entiende por fin de la lista
	ld a,0d0h		;501a   ; 0xD0: no hay mas sprites
	ld (de),a			;501c
	ret			;501d
monta_los_sprites:		; El cuerpo de la derecha, sin espejar
	ld de,0e0c4h		;501e   ; DE = 0xE0C4, el primer sprite del jugador
monta_los_sprites_normales:		; El cuerpo de la derecha. Mientras el nibble alto no sea 0x8-, cada campo da un sprite: el primer byte se suma a la Y del jugador y el segundo a su X, y los otros dos -patron y color- van tal cual. Con 0xF- de por medio sale la X del golpe
	ld a,(hl)			;5021   ; el nibble alto del campo
	and 0f0h		;5022
	cp 080h		;5024   ; el 0x8- cierra la lista
	jr z,cierra_y_encadena_los_guiones		;5026
	ld a,(hl)			;5028
	add a,c			;5029   ; la Y del jugador mas el dato
	ld (de),a			;502a
	inc hl			;502b
	inc de			;502c
	ld a,(hl)			;502d
	add a,b			;502e   ; y la X del jugador mas el siguiente
	ld (de),a			;502f
	inc hl			;5030
	inc de			;5031
	push bc			;5032
	ld b,a			;5033
	ld a,(hl)			;5034
	and 0f0h		;5035
	cp 0f0h		;5037   ; con 0xF- de por medio...
	jr nz,monta_los_sprites_normales_si_no		;5039
	ld a,(hl)			;503b
	and 00fh		;503c
	add a,b			;503e   ; ...sale la X del golpe, a 0xE171
	ld (0e171h),a		;503f
	inc hl			;5042
monta_los_sprites_normales_si_no:		; Dentro de monta_los_sprites_normales
	pop bc			;5043
	inc hl			;5044
	inc de			;5045
	ld a,(hl)			;5046   ; el patron
	ld (de),a			;5047   ; y el color
	inc hl			;5048
	inc de			;5049
	jr monta_los_sprites_normales		;504a
cierra_y_encadena_los_guiones:		; El 0x8- del cuerpo normal hace dos cosas: cierra la lista de sprites con el 0xD0 y, si su nibble bajo no es cero, ese es el numero de PAREJAS de direcciones que vienen detras. Cada pareja se le pasa a encadena_el_guion, que se lee de ella la VRAM de destino
	ld a,0d0h		;504c   ; 0xD0: no hay mas sprites
	ld (de),a			;504e
	ld a,(hl)			;504f
	and 00fh		;5050   ; el nibble bajo dice cuantos guiones
	ret z			;5052   ; a cero, ninguno
	ld b,a			;5053
	inc hl			;5054
dibuja_un_guion_de_la_receta:		; Lee la pareja, la apila y llama a encadena_el_guion. Estas direcciones apuntan DOS BYTES ANTES de lo que dice la tabla de 0x4CAD, porque ahi es donde cada guion lleva escrito su destino
	ld e,(hl)			;5055   ; el byte bajo...
	inc hl			;5056
	ld d,(hl)			;5057   ; ...y el alto
	inc hl			;5058
	push bc			;5059
	push hl			;505a
	call encadena_el_guion		;505b   ; y a dibujar, con el destino dentro
	pop hl			;505e
	pop bc			;505f
	djnz dibuja_un_guion_de_la_receta		;5060   ; el siguiente
	ret			;5062

; ----------------------------------------------------------------------
; DATOS patrones_de_arranque: Los seis bytes que 0x4F83 reparte por el campo
;   de patron de los seis primeros sprites de 0xE0c4
;   0x5063..0x5069  (6 bytes)
DATA_patrones_de_arranque:
	defb 004h,008h,00ch,010h,014h,018h	; 5063

; ----------------------------------------------------------------------
; DATOS tabla_de_recetas_5069: parte (0x50AC-0x5255 del cartucho) de
;   tabla_de_recetas: Los 22 punteros que 0x4F9E indexa por 0xE154. Van a 20
;   recetas distintas: tres indices seguidos comparten la de 0x5217 del
;   cartucho (con 81 bytes distintos del cartucho)
;   0x5069..0x5212  (425 bytes)
DATA_tabla_de_recetas_5069:
	defb 095h,050h,0b5h,050h,0bah,050h,0dch,050h,0e2h,050h,003h,051h,009h,051h,027h,051h	; 5069  .P.P.P.P.P.Q.Q'Q	DISCO: datos distintos del cartucho (desde 0x506B, 30 bytes)
	defb 02dh,051h,04eh,051h,054h,051h,079h,051h,080h,051h,0a3h,051h,0aah,051h,0ceh,051h	; 5079  -QNQTQyQ.Q.Q.Q.Q
	defb 0d4h,051h,0d4h,051h,0d4h,051h,0f2h,051h,0f7h,051h,00dh,052h,0fah,0fah,0fch,0f6h	; 5089  .Q.Q.Q.Q.Q.R....	DISCO: datos distintos del cartucho (desde 0x508F, 5 bytes)
	defb 0f9h,020h,006h,0fbh,0f9h,024h,00bh,009h,0f8h,028h,00bh,000h,008h,02ch,00bh,013h	; 5099  . ...$...(...,..
	defb 0f0h,030h,004h,013h,000h,034h,004h,082h,01ah,059h,043h,059h,0fdh,0fah,0f8h,098h	; 50a9  .0...4...YCY....	DISCO: datos distintos del cartucho (desde 0x50B5, 3 bytes)
	defb 050h,082h,002h,000h,004h,0f6h,001h,020h,006h,0fbh,001h,024h,00bh,00ah,000h,038h	; 50b9  P...... ...$...8
	defb 00bh,004h,010h,0f2h,03ch,00bh,013h,0f8h,040h,004h,013h,008h,044h,004h,082h,01ah	; 50c9  ....<...@...D...
	defb 059h,09bh,059h,082h,0f4h,0f6h,0f0h,0beh,050h,074h,0fah,0fah,0fch,0f6h,0f9h,020h	; 50d9  Y.Y.....Pt.....	DISCO: datos distintos del cartucho (desde 0x50DC, 4 bytes)
	defb 006h,0fbh,0f9h,024h,00bh,007h,0eeh,048h,00bh,0ffh,0feh,04ch,00bh,00fh,0f6h,050h	; 50e9  ...$...H...L...P
	defb 004h,00fh,006h,054h,004h,082h,01ah,059h,0ech,059h,074h,0fah,0fah,0fah,0e6h,050h	; 50f9  ...T...Y.Yt....P	DISCO: datos distintos del cartucho (desde 0x5103, 4 bytes)
	defb 081h,002h,002h,0feh,0f8h,002h,078h,006h,000h,001h,068h,00bh,0fch,010h,0fch,06ch	; 5109  ......x...h....l
	defb 004h,010h,000h,070h,004h,00ch,008h,074h,004h,082h,0f3h,05ah,08eh,05ah,081h,0f4h	; 5119  ...p...t...Z.Z..	DISCO: datos distintos del cartucho (desde 0x5127, 4 bytes)
	defb 0f3h,0f8h,00dh,051h,071h,0fah,0fah,0fch,0fdh,0f9h,020h,006h,002h,0f9h,024h,00bh	; 5129  ...Qq..... ...$.
	defb 00eh,0eeh,048h,00bh,006h,0feh,04ch,00bh,016h,0f6h,050h,004h,016h,006h,054h,004h	; 5139  ..H...L...P...T.
	defb 082h,01ah,059h,0ech,059h,071h,0fah,0fah,0fah,031h,051h,071h,083h,0fah,0fah,0fah	; 5149  ..Y.Yq...1Qq....	DISCO: datos distintos del cartucho (desde 0x514E, 4 bytes)
	defb 0feh,0fah,078h,006h,006h,0f9h,07ch,00bh,0feh,009h,080h,00bh,014h,0f8h,084h,004h	; 5159  ..x...|.........
	defb 014h,008h,088h,004h,01dh,00ch,0fch,08ch,004h,083h,0f3h,05ah,006h,05bh,030h,05bh	; 5169  ...........Z.[0[
	defb 071h,083h,0fch,0f8h,0f4h,059h,051h,074h,081h,0fah,0fah,0fah,0f6h,0f9h,020h,006h	; 5179  q....YQt...... .	DISCO: datos distintos del cartucho (desde 0x5179, 5 bytes)
	defb 0fbh,0f9h,024h,00bh,007h,0f2h,058h,00bh,0fdh,002h,05ch,00bh,00dh,0fah,060h,004h	; 5189  ..$...X...\...`.
	defb 00eh,00ah,0f8h,064h,004h,082h,01ah,059h,038h,05ah,074h,081h,0fch,0fah,0fah,085h	; 5199  ...d...Y8Zt.....	DISCO: datos distintos del cartucho (desde 0x51A3, 5 bytes)
	defb 051h,083h,002h,002h,0feh,0f8h,002h,078h,006h,000h,001h,07ch,00bh,0f8h,011h,080h	; 51a9  Q......x...|....
	defb 00bh,010h,000h,0a0h,004h,00dh,00bh,0a4h,004h,010h,010h,0fdh,0a8h,004h,083h,0f3h	; 51b9  ................
	defb 05ah,006h,05bh,092h,05bh,083h,0f4h,0f3h,0f8h,0aeh,051h,0fah,0fah,0fah,0f6h,0f9h	; 51c9  Z.[.[.....Q.....	DISCO: datos distintos del cartucho (desde 0x51CE, 4 bytes)
	defb 020h,006h,0fbh,0f9h,024h,00bh,009h,0f8h,028h,00bh,000h,008h,02ch,00bh,013h,0f7h	; 51d9   ...$...(...,...
	defb 090h,004h,083h,01ah,059h,043h,059h,069h,05bh,0feh,0fah,0fah,0d7h,051h,008h,008h	; 51e9  ....YCYi[....Q..	DISCO: datos distintos del cartucho (desde 0x51F2, 3 bytes)
	defb 008h,010h,0f4h,0ach,004h,010h,002h,0b0h,004h,010h,0ech,0b4h,00bh,010h,002h,0b8h	; 51f9  ................
	defb 00bh,081h,0d1h,05bh,008h,008h,008h,0fah,051h	; 5209  ...[....Q	DISCO: datos distintos del cartucho (desde 0x520D, 3 bytes)

; ======================================================================
; CODIGO 0x5212..0x527a  (104 bytes)
; ======================================================================


L_5212:
	ld hl,0e100h		;5212   ; HL = 0xE100, DE = 0xE101 y un cero
	ld de,0e101h		;5215
	ld bc,00200h		;5218   ; 512 bytes: el `ldir` los arrastra
	ld (hl),000h		;521b
	ldir		;521d
	ld a,087h		;521f   ; la Y del jugador, en el suelo
	ld (0e160h),a		;5221
	ld a,030h		;5224   ; y su X, en 0x30, o sea a la izquierda
	ld (0e161h),a		;5226
	ld a,024h		;5229   ; 0x24 a los cuatro contadores
	ld (0e116h),a		;522b
	ld (0e130h),a		;522e
	ld (0e117h),a		;5231
	ld (0e131h),a		;5234
	ld a,001h		;5237   ; 0xE185, a uno
	ld (0e185h),a		;5239
	ld a,(0e058h)		;523c   ; 0xE058 decide
	and a			;523f
	jr nz,arranca_el_otro_asalto		;5240
	ld hl,05282h		;5242   ; la tabla de las cuatro semillas
	ld a,(0e056h)		;5245   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | indexada por 0xE056
	call indexa_una_tabla_de_punteros		;5248
	ex de,hl			;524b
	ld de,0e135h		;524c   ; los diez bytes de semilla, a 0xE135
	ld bc,0000ah		;524f
	ldir		;5252
	ld a,012h		;5254   ; 0xE180 a 0x12...
	ld (0e180h),a		;5256
	ld a,01ah		;5259   ; ...y 0xE181 a 0x1a
	ld (0e181h),a		;525b
	call por_ocho		;525e   ; lo que salga, a 0xE16E
	ld (0e16eh),a		;5261
	ld a,020h		;5264   ; y 0xE169 a 0x20
	ld (0e169h),a		;5266
	ret			;5269
arranca_el_otro_asalto:		; Con 0xE058 puesto: 0x20 en 0xE272 y en 0xE25B, y la X del jugador en 0x80, o sea en el centro
	ld a,016h		;526a   ; un 0x16 que se pierde: lo pisa el 0x20 de la linea siguiente
	ld a,020h		;526c
	ld (0e272h),a		;526e   ; 0x20 a los dos
	ld (0e25bh),a		;5271
	ld a,080h		;5274   ; y la X del jugador, en el centro
	ld (0e161h),a		;5276
	ret			;5279

; ----------------------------------------------------------------------
; DATOS dos_grupos_de_cuatro: Ocho bytes en dos grupos iguales salvo el
;   primero: 80 E8 CC 07 y E0 E8 CC 07
;   0x527a..0x5282  (8 bytes)
DATA_dos_grupos_de_cuatro:
	defb 080h,0e8h,0cch,007h	; 527a
	defb 0e0h,0e8h,0cch,007h	; 527e

; ----------------------------------------------------------------------
; DATOS tabla_de_las_cuatro_semillas_5282: parte (0x52C5-0x52E1 del cartucho)
;   de tabla_de_las_cuatro_semillas: Cuatro punteros que 0x5242 indexa por
;   0xE056: 0x52CD del cartucho, 0x52D7 del cartucho, 0x529E y 0x52EB del
;   cartucho (con 15 bytes distintos del cartucho)
;   0x5282..0x529e  (28 bytes)
DATA_tabla_de_las_cuatro_semillas_5282:
	defb 08ah,052h,094h,052h,09eh,052h,0a8h,052h,000h,000h,040h,000h,040h,000h,005h,000h	; 5282  .R.R.R.R..@.@...
	defb 000h,004h,0e4h,02ah,094h,012h,044h,0e4h,013h,0e4h,000h,0e4h	; 5292  ...*..D.....

; ----------------------------------------------------------------------
; DATOS semilla_2: La tercera
;   0x529e..0x52a8  (10 bytes)
DATA_semilla_2:
	defb 04fh,044h,0e4h,05fh,044h,0feh,025h,09fh,064h,0e4h	; 529e  OD._D.%.d.

; ----------------------------------------------------------------------
; DATOS semilla_3: Y la cuarta (con 3 bytes distintos del cartucho)
;   0x52a8..0x52b2  (10 bytes)
DATA_semilla_3:
	defb 0f0h,0e4h,0e7h,0eeh,0f7h,05fh,0f4h,04fh,0ffh,0feh	; 52a8  ....._.O..

; ======================================================================
; CODIGO 0x52b2..0x5471  (447 bytes)
; ======================================================================


monta_las_cajas_de_golpe:		; Coge (0xE16E) y le suma los cuatro primeros bytes de la receta del oponente, y con cada uno escribe una PAREJA en 0xE198: el valor y el valor mas 10, mas 8, mas 6 y mas 6. Son las cuatro cajas horizontales que 0x49D7 consulta. Del quinto byte sale (0xE183), sumandole (0xE181)
	ld hl,0e16eh		;52b2   ; HL = 0xE16E
	ld a,(hl)			;52b5
	ld c,a			;52b6
	ld hl,0e198h		;52b7   ; DE = 0xE198, la primera caja
	ex de,hl			;52ba
	add a,(hl)			;52bb   ; el principio de la caja...
	ld (de),a			;52bc
	inc de			;52bd
	add a,00ah		;52be   ; ...y diez mas alla, su final
	ld (de),a			;52c0
	inc hl			;52c1
	inc de			;52c2
	ld a,c			;52c3
	add a,(hl)			;52c4   ; la segunda...
	ld (de),a			;52c5
	inc de			;52c6
	add a,008h		;52c7   ; ...con ocho de ancho
	ld (de),a			;52c9
	inc hl			;52ca
	ld b,002h		;52cb   ; y las dos ultimas, de seis
las_dos_cajas_de_seis:		; El mismo par dos veces, con seis de anchura
	inc de			;52cd
	ld a,c			;52ce
	add a,(hl)			;52cf   ; el principio
	ld (de),a			;52d0
	inc de			;52d1
	add a,006h		;52d2   ; y seis mas alla
	ld (de),a			;52d4
	inc hl			;52d5
	djnz las_dos_cajas_de_seis		;52d6
	ex de,hl			;52d8
	ld hl,0e181h		;52d9   ; HL = 0xE181
	ex de,hl			;52dc
	ld a,(de)			;52dd
	add a,(hl)			;52de
	ld (0e183h),a		;52df   ; (0xE183) := (0xE181) mas lo que diga la receta
	inc hl			;52e2
monta_al_oponente:		; Lee de la receta 0xE182 -la fila-, y luego los campos con nibble alto 0x7- y 0x8-: el primero deja su nibble bajo en 0xE173, el mapa de bits de los golpes; el segundo, en 0xE1B1, y ademas calcula 0xE1B0 sumando o restando a (0xE16E) segun el bit 0 de la pose
	call la_receta_del_otro_lado		;52e3   ; el primer campo de la receta
	ld de,0e180h		;52e6
	ld a,(de)			;52e9   ; (0xE182) := (0xE180) mas el dato
	add a,(hl)			;52ea
	ld (0e182h),a		;52eb
	inc hl			;52ee
	ex de,hl			;52ef
	xor a			;52f0
	ld (0e1b0h),a		;52f1   ; 0xE1B0 y 0xE173, borrados
	ld (0e173h),a		;52f4
	ld a,(de)			;52f7
	and 0f0h		;52f8   ; el nibble alto
	cp 070h		;52fa   ; el 0x7-...
	jr nz,monta_al_oponente_si_no		;52fc
	ld a,(de)			;52fe
	and 00fh		;52ff
	ld (0e173h),a		;5301   ; ...deja su nibble bajo en 0xE173
	inc de			;5304
monta_al_oponente_si_no:		; Dentro de monta_al_oponente
	ld a,(de)			;5305
	and 0f0h		;5306   ; el nibble alto del siguiente
	cp 080h		;5308   ; el 0x8-...
	jr nz,monta_al_oponente_si_no_3		;530a
	ld a,(de)			;530c
	and 00fh		;530d
	ld (0e1b1h),a		;530f   ; ...deja el suyo en 0xE1B1
	inc de			;5312
	ld hl,0e16eh		;5313
	ld a,(0e184h)		;5316   ; el bit 0 de la pose dice el signo
	rra			;5319
	ld a,(de)			;531a
	jr nc,monta_al_oponente_si_no_2		;531b
	neg		;531d   ; hacia el otro lado
monta_al_oponente_si_no_2:		; Dentro de monta_al_oponente
	add a,(hl)			;531f   ; mas (0xE16E)
	ld (0e1b0h),a		;5320
	inc de			;5323
monta_al_oponente_si_no_3:		; Dentro de monta_al_oponente
	ld a,(de)			;5324   ; y los dos siguientes son alto y ancho
	ld b,a			;5325
	inc de			;5326
	ld a,(de)			;5327
	ld c,a			;5328
	ld (0e104h),bc		;5329
	inc de			;532d
	call descomprime_la_pose		;532e
dibuja_el_bloque_de_tiles:		; Baja hasta la fila que diga 0xE182 y dibuja el bloque columna a columna, recortando lo que se salga de la pantalla por cualquiera de los dos lados
	ld hl,0e182h		;5331   ; HL = 0xE182, la fila
	ld a,(hl)			;5334
	and a			;5335
	ld hl,03800h		;5336   ; HL = VRAM 0x3800, la tabla de nombres
	jr z,dibuja_el_bloque_de_tiles_si_no		;5339
	dec a			;533b
	ld b,a			;533c
dibuja_el_bloque_de_tiles_otra_vuelta:		; Dentro de dibuja_el_bloque_de_tiles
	ld a,020h		;533d   ; 0x20 por cada fila que haya que bajar
	call suma_a_hl		;533f
	djnz dibuja_el_bloque_de_tiles_otra_vuelta		;5342
dibuja_el_bloque_de_tiles_si_no:		; Dentro de dibuja_el_bloque_de_tiles
	ld a,(0e183h)		;5344   ; 0xE183, la columna
	ld b,a			;5347
	cp 001h		;5348   ; negativa quiere decir salirse por la izquierda
	jr nc,dibuja_el_bloque_de_tiles_si_no_2		;534a
	add a,c			;534c
	jr dibuja_el_bloque_de_tiles_si_no_3		;534d
dibuja_el_bloque_de_tiles_si_no_2:		; Dentro de dibuja_el_bloque_de_tiles
	and a			;534f
	jp p,recorta_por_la_derecha		;5350
	add a,c			;5353
	ret nc			;5354
dibuja_el_bloque_de_tiles_si_no_3:		; Dentro de dibuja_el_bloque_de_tiles
	cp 002h		;5355   ; con menos de dos columnas visibles no se dibuja
	ret c			;5357
recorta_por_la_izquierda:		; Corre el origen y acorta la anchura tantas columnas como se salgan
	sub 001h		;5358
	ld b,a			;535a   ; lo que se sale
	ld a,c			;535b
	sub b			;535c
	call suma_a_de		;535d   ; el origen, corrido
	ld c,b			;5360   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | y la anchura, acortada
	ld a,001h		;5361
	call suma_a_hl		;5363
	jr una_fila_del_bloque		;5366
recorta_por_la_derecha:		; Con la columna en 0x1f o mas no se ve nada; si no, se acorta lo que sobrepase las treinta y dos
	cp 01fh		;5368   ; de 0x1f para arriba, fuera
	ret nc			;536a
	add a,c			;536b
	sub 01fh		;536c   ; lo que sobra por la derecha
	jr nc,recorta_por_la_derecha_si_no		;536e
	ld a,b			;5370
	call suma_a_hl		;5371   ; el sitio, con la columna sumada
	jr una_fila_del_bloque		;5374
recorta_por_la_derecha_si_no:		; Dentro de recorta_por_la_derecha
	sub c			;5376
	neg		;5377
	ld c,a			;5379
	ld a,b			;537a
	call suma_a_hl		;537b
una_fila_del_bloque:		; Guarda origen y anchura, copia la fila con LDIRVM, baja una fila y repite hasta agotar 0xE105
	ld (0e102h),de		;537e   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | el origen, guardado
	push bc			;5382
	call copia_poniendo_b_a_cero		;5383   ; la fila, a la VRAM
	pop bc			;5386
	ld a,(0e105h)		;5387
	dec a			;538a   ; una fila menos
	ld (0e105h),a		;538b
	ret z			;538e
	ld a,(0e104h)		;538f   ; el origen avanza la anchura entera
	ld de,(0e102h)		;5392
	call suma_a_de		;5396
	ld a,020h		;5399   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | y el destino, una fila
	call suma_a_hl		;539b
	jr una_fila_del_bloque		;539e
dibuja_con_alto_y_ancho:		; Coge de la receta el alto y el ancho y se mete en el dibujador
	ld a,(de)			;53a0   ; el alto...
	ld b,a			;53a1
	inc de			;53a2
	ld a,(de)			;53a3   ; ...y el ancho
	ld c,a			;53a4
	ld (0e104h),bc		;53a5   ; los dos a 0xE104
	inc de			;53a9
	jp dibuja_el_bloque_de_tiles		;53aa
la_receta_del_otro_lado:		; Con el bit 0 de la pose puesto, la receta continua por el puntero que venga a continuacion
	ld a,(0e184h)		;53ad   ; la pose del oponente
	bit 0,a		;53b0   ; su bit 0 dice si hay que saltar
	ret z			;53b2
	ld e,(hl)			;53b3   ; el puntero, leido
	inc hl			;53b4
	ld d,(hl)			;53b5
	ex de,hl			;53b6
	ret			;53b7
descomprime_la_pose:		; Descomprime en 0xE280 y, si la pose es impar, saca ademas la version espejada en 0xE2D0. DE se queda apuntando al buffer que toque
	push bc			;53b8
	ld hl,0e280h		;53b9   ; HL = 0xE280, el buffer
	call el_descompresor		;53bc
	pop bc			;53bf
	push bc			;53c0
	ld a,(0e184h)		;53c1   ; la pose del oponente
	bit 0,a		;53c4   ; su bit 0: par o impar
	ld de,0e280h		;53c6
	ld hl,0e2d0h		;53c9   ; HL = 0xE2D0, el buffer del espejo
	jr z,descomprime_la_pose_si_no		;53cc   ; la par se queda con el primero
	call espeja_el_bloque		;53ce   ; y la impar se espeja
	ld de,0e2d0h		;53d1
descomprime_la_pose_si_no:		; Dentro de descomprime_la_pose
	pop bc			;53d4
	ret			;53d5
el_descompresor:		; B filas por C columnas, y tres comandos: 0xF- para tiles correlativos, 0xE- para huecos y cualquier otro byte para un tile suelto
	xor a			;53d6
el_descompresor_otra_vuelta:		; Dentro de el_descompresor
	add a,c			;53d7   ; A = B por C, los tiles que hay que sacar
	djnz el_descompresor_otra_vuelta		;53d8
	ld b,a			;53da   ; y esa es la cuenta
lee_un_comando:		; El nibble alto manda
	ld a,(de)			;53db
	and 0f0h		;53dc   ; el nibble alto
	cp 0f0h		;53de   ; el 0xF- son tiles correlativos
	jr nz,mira_si_son_huecos		;53e0
	ld a,(de)			;53e2
	and 00fh		;53e3   ; su nibble bajo es cuantos
	ld c,a			;53e5
	inc de			;53e6
	ld a,(de)			;53e7   ; y el byte siguiente, el primero
escribe_correlativos:		; El tile, y el siguiente numero
	ld (hl),a			;53e8   ; el tile
	inc hl			;53e9
	inc a			;53ea   ; y el de al lado
	dec b			;53eb
	ret z			;53ec   ; con la cuenta agotada, se acabo
	dec c			;53ed
	jr nz,escribe_correlativos		;53ee   ; hasta terminar la tirada
	inc de			;53f0
	jr lee_un_comando		;53f1
mira_si_son_huecos:		; El 0xE- son tiles vacios; su nibble bajo dice cuantos
	cp 0e0h		;53f3   ; el 0xE-...
	jr nz,un_tile_suelto		;53f5
	ld a,(de)			;53f7
	and 00fh		;53f8   ; ...y su nibble bajo, la cuenta
	ld c,a			;53fa
escribe_huecos:		; Ceros, que en la tabla de nombres es el tile vacio
	ld (hl),000h		;53fb   ; un hueco
	inc hl			;53fd
	dec b			;53fe
	ret z			;53ff   ; con la cuenta agotada, se acabo
	dec c			;5400
	jr nz,escribe_huecos		;5401
	inc de			;5403
	jr lee_un_comando		;5404
un_tile_suelto:		; Cualquier otro byte va tal cual
	ld a,(de)			;5406
	ld (hl),a			;5407   ; el tile, copiado
	inc de			;5408
	inc hl			;5409
	djnz lee_un_comando		;540a
	ret			;540c
espeja_el_bloque:		; Reescribe el bloque de derecha a izquierda, fila a fila, cambiando cada tile por su gemelo: mas 0x78 los de 0x10 a 0x87 y menos 0x78 los de 0x88 para arriba. Los menores de 0x10 -que son la fuente y los huecos- se quedan como estan
	ld a,c			;540d   ; al final de la fila
	dec a			;540e
	call suma_a_de		;540f
	push de			;5412
	push bc			;5413
espeja_el_bloque_otra_vuelta:		; Dentro de espeja_el_bloque
	ld a,(de)			;5414
	cp 010h		;5415   ; por debajo de 0x10 no se toca
	jr c,espeja_el_bloque_por_aqui		;5417
	cp 088h		;5419   ; de 0x88 para arriba, se resta
	jr nc,espeja_el_bloque_si_no		;541b
	add a,078h		;541d   ; y de 0x10 a 0x87, se suma
	jr espeja_el_bloque_por_aqui		;541f
espeja_el_bloque_si_no:		; Dentro de espeja_el_bloque
	sub 078h		;5421
espeja_el_bloque_por_aqui:		; Dentro de espeja_el_bloque
	ld (hl),a			;5423   ; el tile gemelo
	inc hl			;5424
	dec de			;5425   ; y hacia atras por la fila
	dec c			;5426
	jr nz,espeja_el_bloque_otra_vuelta		;5427
	pop bc			;5429
	pop de			;542a
	inc de			;542b
	djnz espeja_el_bloque		;542c
	ret			;542e
mide_la_separacion:		; Resta la X del oponente (0xE16E) y la del jugador (0xE161), y deja en A la diferencia sin signo y en C de que lado esta cada uno: 1 con el oponente a la derecha y 0 al reves
	ld a,(0e16eh)		;542f   ; la X del oponente
	ld hl,0e161h		;5432   ; HL = 0xE161, la del jugador
	ld c,001h		;5435   ; C = 1: el oponente, a la derecha
	cp (hl)			;5437
	jr nc,mide_la_separacion_si_no		;5438
	dec c			;543a   ; y si no, C = 0
	ld b,a			;543b
	ld a,(hl)			;543c
	sub b			;543d   ; la resta, del otro lado
	jr en_que_tramo_cae		;543e
mide_la_separacion_si_no:		; Dentro de mide_la_separacion
	sub (hl)			;5440   ; o de este
en_que_tramo_cae:		; Con la separacion en A, recorre los tres bytes del tramo que 0x5471 da para este oponente y devuelve en B en cual de ellos cae
	push af			;5441
	ld a,(0e054h)		;5442   ; el oponente de turno
	ld hl,05471h		;5445   ; la tabla de los cinco tramos
	call indexa_una_tabla_de_punteros		;5448   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ex de,hl			;544b
	pop af			;544c
	ld b,000h		;544d   ; B = 0, el primer tramo
	cp (hl)			;544f   ; por debajo del primero, ya esta
	jr c,apunta_de_que_lado_esta		;5450
	inc b			;5452
	inc hl			;5453
	cp (hl)			;5454
	jr c,apunta_de_que_lado_esta		;5455
	inc b			;5457
	inc hl			;5458
	cp (hl)			;5459
	jr c,apunta_de_que_lado_esta		;545a
	inc b			;545c
	cp 040h		;545d
	jr c,apunta_de_que_lado_esta		;545f
	inc b			;5461
	cp 048h		;5462
	jr c,apunta_de_que_lado_esta		;5464
	inc b			;5466
	cp 068h		;5467
	jr c,apunta_de_que_lado_esta		;5469
	inc b			;546b
apunta_de_que_lado_esta:		; El lado que salio de 0x542F se guarda en 0xE185
	ld a,c			;546c   ; el lado, guardado
	ld (0e185h),a		;546d
	ret			;5470

; ----------------------------------------------------------------------
; DATOS tabla_de_los_cinco_tramos: Cinco punteros que 0x548F del cartucho
;   indexa: 0x547B, 0x547E, 0x5481, 0x5484 y 0x5487 (con sus punteros
;   recolocados)
;   0x5471..0x547b  (10 bytes)
DATA_tabla_de_los_cinco_tramos:
	defb 07bh,054h,07eh,054h,081h,054h,084h,054h,087h,054h	; 5471  {T~T.T.T.T

; ----------------------------------------------------------------------
; DATOS tramos_de_tres: Cinco grupos de tres bytes seguidos, que 0x544F
;   recorre comparando con A hasta que uno se pasa: 14 18 26 / 14 18 22 / 14
;   18 22 / 1A 1E 28 / 1B 1F 28. Los dos de en medio son identicos
;   0x547b..0x548a  (15 bytes)
DATA_tramos_de_tres:
	defb 014h,018h,026h	; 547b
	defb 014h,018h,022h	; 547e
	defb 014h,018h,022h	; 5481
	defb 01ah,01eh,028h	; 5484
	defb 01bh,01fh,028h	; 5487

; ======================================================================
; CODIGO 0x548a..0x54c7  (61 bytes)
; ======================================================================


por_ocho:		; Tres `add a,a` seguidos, o sea A por ocho: pasa de una fila de tiles a su Y en pixeles
	add a,a			;548a   ; por dos...
	add a,a			;548b   ; ...por cuatro...
	add a,a			;548c   ; ...y por ocho
	ret			;548d
L_548E:
	ld a,(0e16ah)		;548e   ; 0xE16A elige la lista
	call indexa_una_tabla_de_punteros		;5491
	ld b,000h		;5494   ; B = 0, el primer tramo
	ld hl,0e16bh		;5496   ; HL = 0xE16B
	dec (hl)			;5499   ; uno menos
	ld a,(hl)			;549a
	push af			;549b
	ld hl,054c7h		;549c
	ld a,(0e056h)		;549f   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	and a			;54a2
	jr z,L_54A8		;54a3
	ld hl,054cah		;54a5
L_54A8:
	pop af			;54a8
	cp (hl)			;54a9   ; por debajo del primero, tramo 0
	jr nc,elige_el_movimiento_del_oponente_por_aqui		;54aa
	inc b			;54ac
	inc hl			;54ad
	cp (hl)			;54ae   ; del segundo, tramo 1
	jr nc,elige_el_movimiento_del_oponente_por_aqui		;54af
	inc b			;54b1
	inc hl			;54b2
	cp (hl)			;54b3   ; del tercero, tramo 2
	jr nc,elige_el_movimiento_del_oponente_por_aqui		;54b4
	inc b			;54b6   ; y si no, tramo 3
elige_el_movimiento_del_oponente_por_aqui:		; Dentro de elige_el_movimiento_del_oponente
	ld a,b			;54b7
	call suma_a_de		;54b8   ; el tramo indexa la lista
	ld a,(0e185h)		;54bb   ; el lado en que esta el jugador
	and a			;54be
	ld a,(de)			;54bf
	jr nz,fija_la_pose_del_oponente		;54c0
	inc a			;54c2   ; a la derecha, uno mas
fija_la_pose_del_oponente:		; El valor elegido va a 0xE184
	ld (0e184h),a		;54c3   ; la pose, puesta
	ret			;54c6

; ----------------------------------------------------------------------
; DATOS umbrales_del_oponente: Tres umbrales (0x14, 0x0D, 0x02) para elegir el
;   movimiento del oponente (0x549C), con 0xE056 a cero
;   0x54c7..0x54ca  (3 bytes)
DATA_umbrales_del_oponente:
	defb 014h,00dh,002h	; 54c7

; ----------------------------------------------------------------------
; DATOS umbrales_del_oponente_2: Los otros tres (0x0F, 0x0A, 0x02), con 0xE056
;   distinto de cero (0x54A5)
;   0x54ca..0x54cd  (3 bytes)
DATA_umbrales_del_oponente_2:
	defb 00fh,00ah,002h	; 54ca

; ======================================================================
; CODIGO 0x54cd..0x5507  (58 bytes)
; ======================================================================


borra_y_recoloca_al_oponente:		; Borra las cinco filas de treinta tiles que empiezan en la VRAM 0x3A01 -donde estaba dibujado-, pasa su fila y su columna a pixeles, y con el oponente de 0xE054 y la pose de 0xE184 vuelve a montar las cajas de golpe
	ld hl,03a01h		;54cd   ; HL = VRAM 0x3A01, fila 16 columna 1
	ld b,005h		;54d0   ; cinco filas
borra_una_fila_de_treinta:		; Treinta tiles a cero y a la fila de abajo
	push bc			;54d2
	ld bc,0001eh		;54d3   ; treinta tiles
	xor a			;54d6
	call 00056h		;54d7   ; BIOS FILVRM - Fills VRAM with value | a cero
	ld a,020h		;54da   ; 0x20: la fila siguiente
	call suma_a_hl		;54dc
	pop bc			;54df
	djnz borra_una_fila_de_treinta		;54e0
	ld hl,0e180h		;54e2   ; HL = 0xE180, la fila en tiles
	ld de,0e16dh		;54e5   ; DE = 0xE16D, la Y en pixeles
	ld a,(hl)			;54e8
	call por_ocho		;54e9   ; la fila por ocho
	ld (de),a			;54ec   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	inc hl			;54ed
	inc de			;54ee
	ld a,(hl)			;54ef
	call por_ocho		;54f0   ; y la columna por ocho, que es la X
	ld (de),a			;54f3
	ld hl,05507h		;54f4   ; la tabla de los cinco oponentes
	ld a,(0e054h)		;54f7   ; por 0xE054
	call indexa_una_tabla_de_punteros		;54fa
	ex de,hl			;54fd
	ld a,(0e184h)		;54fe   ; y el resultado, por la pose
	call indexa_una_tabla_de_punteros		;5501
	jp monta_las_cajas_de_golpe		;5504

; ----------------------------------------------------------------------
; DATOS tabla_de_poses_por_oponente: Cinco punteros indexados por 0xE054 desde
;   0x5549 del cartucho: 0x6D4B del cartucho, 0x6EFA del cartucho, 0x71FB del
;   cartucho, 0x7621 del cartucho y 0x785C del cartucho. Cada uno es a su vez
;   una tabla, porque 0x5553 del cartucho vuelve a indexar el resultado por
;   0xE184, la pose. O sea: primero el oponente, despues su pose (con 8 bytes
;   distintos del cartucho)
;   0x5507..0x5511  (10 bytes)
DATA_tabla_de_poses_por_oponente:
	defb 0e4h,06ch,08bh,06eh,08eh,071h,0adh,075h,0f3h,077h	; 5507  .l.n.q.u.w	DISCO: datos distintos del cartucho (desde 0x5509, 2 bytes)

; ----------------------------------------------------------------------
; DATOS lista_del_marcador: Los cuatro rotulos fijos del marcador, que 0x4384
;   del cartucho dibuja antes de escribir las cifras: HI SCORE en la fila 0
;   columna 11, STAGE en la 0/21, SCORE en la 0/3 y REST en la 1/21. Encadena
;   tres veces con 0xFE
;   0x5511..0x5535  (36 bytes)
DATA_lista_del_marcador:
	defb 00bh,038h,028h,029h,020h,033h,023h,02fh,032h,025h,0feh,015h,038h,033h,034h,021h	; 5511  .8() 3#/2%..834!
	defb 027h,025h,020h,0feh,003h,038h,033h,023h,02fh,032h,025h,0feh,035h,038h,032h,025h	; 5521  '% ..83#/2%.582%
	defb 033h,034h,020h,0ffh	; 5531

; ----------------------------------------------------------------------
; DATOS lista_de_play_start: PLAY START, con dos espacios a cada lado, en la
;   fila 16 columna 9. La de la escena 3: el bit 2 del plazo de 0xE004 decide
;   si 0x412C del cartucho la borra o la dibuja, y como ese bit cambia cada
;   cuatro cuadros, el rotulo parpadea
;   0x5535..0x5546  (17 bytes)
DATA_lista_de_play_start:
	defb 009h,03ah,000h,000h,030h,02ch,021h,039h,000h,033h,034h,021h,032h,034h,000h,000h	; 5535  .:..0,!9.34!24..
	defb 0ffh	; 5545

; ----------------------------------------------------------------------
; DATOS lista_de_push_space_key: PUSH SPACE KEY en la fila 16 columna 9, y
;   encadenado detras el (C) KONAMI 1985 de la fila 9 columna 10. El circulo
;   del copyright es el tile 0x1A. Es la segunda de las dos que dibuja 0x4402
;   del cartucho
;   0x5546..0x5566  (32 bytes)
DATA_lista_de_push_space_key:
	defb 009h,03ah,030h,035h,033h,028h,000h,033h,030h,021h,023h,025h,000h,02bh,025h,039h	; 5546  .:053(.30!#%.+%9
	defb 0feh,02ah,039h,01ah,02bh,02fh,02eh,021h,02dh,029h,000h,011h,019h,018h,015h,0ffh	; 5556  .*9.+/.!-)......

; ----------------------------------------------------------------------
; DATOS lista_de_game_over: GAME  OVER -con dos espacios en medio- en la fila
;   11 columna 11. La dibuja 0x41FD del cartucho al acabarse la partida, justo
;   antes de poner la melodia 0x8f
;   0x5566..0x5573  (13 bytes)
DATA_lista_de_game_over:
	defb 06bh,039h,027h,021h,02dh,025h,000h,000h,02fh,036h,025h,032h,0ffh	; 5566  k9'!-%../6%2.

; ----------------------------------------------------------------------
; DATOS lista_de_video_cartridge: VIDEO CARTRIDGE, centrado en la fila 11
;   columna 6 con un espacio a cada lado. La dibuja 0x40BF del cartucho uno de
;   cada dos cuadros mientras 0x4569 diga que si
;   0x5573..0x5589  (22 bytes)
DATA_lista_de_video_cartridge:
	defb 066h,039h,020h,000h,036h,029h,024h,025h,02fh,000h,023h,021h,032h,034h,032h,029h	; 5573  f9 .6)$%/.#!242)
	defb 024h,027h,025h,000h,020h,0ffh	; 5583

; ----------------------------------------------------------------------
; DATOS secuencia_de_la_atraccion: Cuarenta y ocho valores de 0x00 a 0x12 y un
;   0xFF al final. 0x4506 avanza el indice de 0xE00C cada 0x20 cuadros, lee el
;   valor y vuelve; cuando le sale el 0xFF de 0x55B9, lo escribe en 0xE106 y
;   con eso se cierra la vuelta. Los cuarenta y ocho van en tres tramos que
;   empiezan los tres por 0x01: quince, quince y dieciocho
;   0x5589..0x55ba  (49 bytes)
DATA_secuencia_de_la_atraccion:
	defb 001h,008h,000h,011h,008h,012h,006h,005h,011h,010h,012h,011h,010h,004h,000h,001h	; 5589  ................
	defb 010h,000h,011h,008h,004h,006h,005h,011h,010h,012h,011h,010h,004h,000h,001h,004h	; 5599  ................
	defb 004h,008h,008h,011h,010h,012h,005h,000h,006h,010h,000h,011h,000h,005h,004h,000h	; 55a9  ................
	defb 0ffh	; 55b9

; ======================================================================
; CODIGO 0x55ba..0x55f7  (61 bytes)
; ======================================================================


pinta_el_color_de_los_dieciseis:		; Los tres tercios, cada uno con los dieciseis primeros tiles de color uniforme
	ld hl,00000h		;55ba   ; el primer tercio
	call dieciseis_colores_seguidos		;55bd
	ld hl,00800h		;55c0   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | el segundo
	call dieciseis_colores_seguidos		;55c3
	ld hl,01000h		;55c6   ; y el tercero
	call dieciseis_colores_seguidos		;55c9
	jp L_55E0		;55cc
dieciseis_colores_seguidos:		; Ocho bytes de 0x00, ocho de 0x11, ocho de 0x22 y asi hasta el 0xFF: los dieciseis primeros tiles de un tercio, cada uno de un color plano
	xor a			;55cf   ; A = 0, el primer color
	ld c,010h		;55d0   ; dieciseis tiles
dieciseis_colores_seguidos_otra_vuelta:		; Dentro de dieciseis_colores_seguidos
	ld b,008h		;55d2   ; ocho bytes por tile
dieciseis_colores_seguidos_otra_vuelta_2:		; Dentro de dieciseis_colores_seguidos
	call 0004dh		;55d4   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;55d7
	djnz dieciseis_colores_seguidos_otra_vuelta_2		;55d8
	add a,011h		;55da   ; 0x11 mas: el color siguiente
	dec c			;55dc
	jr nz,dieciseis_colores_seguidos_otra_vuelta		;55dd
	ret			;55df
L_55E0:
	ld de,055f9h		;55e0   ; DE = 0x55F9, el guion de la fuente
	ld hl,02080h		;55e3   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call dibuja_en_los_tres_tercios		;55e6
	ld hl,00080h		;55e9   ; HL = VRAM 0x0080, su color
	ld a,0f0h		;55ec   ; A = 0xF0, tinta blanca sobre negro
	ld bc,00250h		;55ee   ; 0x250 bytes
	call rellena_los_tres_tercios		;55f1
	jp dibuja_los_dos_guiones_del_fondo		;55f4   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)

; ----------------------------------------------------------------------
; DATOS resto_564c: Dos bytes, 0x00 y 0x76, entre el `jp` de 0x5649 del
;   cartucho y el guion de 0x55F9. Ningun puntero de toda la ROM cae en ellos
;   -buscado con tools/apunta_a.py, que mira los 16 KB y no solo el listado-,
;   y el guion no empieza aqui: 0x55E0 carga 0x55F9. Son restos
;   0x55f7..0x55f9  (2 bytes)
DATA_resto_564c:
	defb 000h,076h	; 55f7

; ----------------------------------------------------------------------
; DATOS guion_del_fondo_de_pantalla: Lo primero que hace 0x55E0: 0x563B del
;   cartucho lo dibuja en la VRAM 0x2080, en los TRES tercios. Esa rutina
;   monta el fondo tanto al entrar en la portada (0x43ED del cartucho) como al
;   cerrar el combate (0x41F7 del cartucho)
;   0x55f9..0x5799  (416 bytes)
DATA_guion_del_fondo_de_pantalla:
	defb 08ah,01ch,022h,063h,063h,063h,022h,01ch,000h,018h,038h,004h,018h,0cah,07eh,000h	; 55f9  .."ccc"...8...~.
	defb 03eh,063h,003h,00eh,03ch,070h,07fh,000h,03eh,063h,003h,00eh,003h,063h,03eh,000h	; 5609  >c..<p..>c...c>.
	defb 00eh,01eh,036h,066h,066h,07fh,006h,000h,07fh,060h,07eh,063h,003h,063h,03eh,000h	; 5619  ..6ff....`~c.c>.
	defb 03eh,063h,060h,07eh,063h,063h,03eh,000h,07fh,063h,006h,00ch,018h,018h,018h,000h	; 5629  >c`~cc>..c......
	defb 03eh,063h,063h,03eh,063h,063h,03eh,000h,03eh,063h,063h,03fh,003h,063h,03eh,000h	; 5639  >cc>cc>.>cc?.c>.
	defb 03ch,042h,099h,0a1h,0a1h,099h,042h,03ch,007h,000h,020h,000h,004h,000h,001h,07eh	; 5649  <B....B<.. ....~
	defb 004h,000h,0c1h,01ch,036h,063h,063h,07fh,063h,063h,000h,07eh,063h,063h,07eh,063h	; 5659  ....6cc.cc.~cc~c
	defb 063h,07eh,000h,03eh,063h,060h,060h,060h,063h,03eh,000h,07ch,066h,063h,063h,063h	; 5669  c~.>c```c>.|fccc
	defb 066h,07ch,000h,07fh,060h,060h,07eh,060h,060h,07fh,000h,07fh,060h,060h,07eh,060h	; 5679  f|..``~``...``~`
	defb 060h,060h,000h,03eh,063h,060h,067h,063h,063h,03fh,000h,063h,063h,063h,07fh,063h	; 5689  ``.>c`gcc?.ccc.c
	defb 063h,063h,000h,03ch,005h,018h,081h,03ch,008h,000h,089h,000h,063h,066h,06ch,078h	; 5699  cc.<...<....cflx
	defb 07ch,06eh,067h,000h,006h,060h,093h,07fh,000h,063h,077h,07fh,07fh,06bh,063h,063h	; 56a9  |ng..`...cw..kcc
	defb 000h,063h,073h,07bh,07fh,06fh,067h,063h,000h,03eh,005h,063h,089h,03eh,000h,07eh	; 56b9  .cs{.ogc.>.c.>.~
	defb 063h,063h,063h,07eh,060h,060h,009h,000h,091h,07eh,063h,063h,062h,07ch,066h,063h	; 56c9  ccc~``...~ccb|fc
	defb 000h,03eh,063h,060h,03eh,003h,063h,03eh,000h,07eh,006h,018h,001h,000h,006h,063h	; 56d9  .>c`>.c>.~.....c
	defb 082h,03eh,000h,004h,063h,08bh,036h,01ch,008h,000h,063h,063h,06bh,06bh,07fh,077h	; 56e9  .>..c.6...cckk.w
	defb 022h,009h,000h,087h,066h,066h,07eh,03ch,018h,018h,018h,031h,000h,00eh,000h,082h	; 56f9  "...ff~<...1....
	defb 007h,00fh,006h,000h,082h,0f8h,0f0h,004h,03eh,004h,03fh,08bh,01fh,03fh,07fh,0ffh	; 5709  ........>.?..?..
	defb 0feh,0fch,0f8h,0f0h,0e0h,0c0h,080h,003h,000h,002h,03eh,005h,000h,083h,01fh,07fh	; 5719  ..........>.....
	defb 0fbh,005h,000h,083h,00fh,0cfh,0efh,005h,000h,083h,078h,0fch,0bch,005h,000h,083h	; 5729  ..........x.....
	defb 03fh,07fh,0f3h,005h,000h,083h,087h,0c7h,0c7h,005h,000h,083h,0bch,0feh,0dfh,005h	; 5739  ?...............
	defb 000h,088h,078h,0fch,0bch,060h,0f0h,0f0h,060h,000h,003h,0f0h,002h,03fh,006h,03eh	; 5749  ..x..`..`....?.>
	defb 088h,0f8h,0fch,0feh,07fh,03fh,01fh,00fh,007h,003h,03eh,085h,07eh,0fch,0fch,0f8h	; 5759  .....?....>.~...
	defb 0e0h,005h,0f1h,083h,0fbh,07fh,01fh,006h,0efh,082h,0cfh,00fh,008h,01eh,088h,0e1h	; 5769  ................
	defb 003h,03fh,0f1h,0e1h,0f3h,07fh,01eh,007h,0e7h,081h,0f7h,008h,08fh,008h,01eh,082h	; 5779  .?..............
	defb 0f1h,0f2h,004h,0f5h,08ah,0f2h,0f1h,0e0h,010h,0c8h,068h,0c8h,028h,010h,0e0h,000h	; 5789  ..........h.(...

; ----------------------------------------------------------------------
; DATOS guion_del_color_del_fondo: Siete bytes. 0x43FF del cartucho lo dibuja
;   en la VRAM 0x0600, que en este cartucho es color
;   0x5799..0x57a0  (7 bytes)
DATA_guion_del_color_del_fondo:
	defb 078h,060h,078h,060h,078h,060h,000h	; 5799

; ----------------------------------------------------------------------
; DATOS guion_del_patron_del_fondo: Y 0x43F6 del cartucho dibuja este en la
;   0x2600, que es patron. Los dos van juntos en
;   dibuja_los_dos_guiones_del_fondo
;   0x57a0..0x58b4  (276 bytes)
DATA_guion_del_patron_del_fondo:
	defb 098h,020h,070h,078h,079h,079h,07bh,07fh,03fh,060h,0f3h,0f7h,0f7h,0e3h,0e0h,0cch	; 57a0  . pxyy{.?`......
	defb 08eh,000h,000h,080h,080h,000h,00fh,03fh,07bh,006h,000h,08ch,080h,081h,006h,00fh	; 57b0  .......?{.......
	defb 01fh,03fh,07fh,07bh,0f3h,0f7h,000h,080h,003h,0c0h,003h,0c7h,005h,000h,09ch,060h	; 57c0  .?.{...........`
	defb 0f0h,0f0h,01ch,03eh,03eh,03ch,07dh,07bh,07fh,0ffh,061h,073h,0f7h,0f7h,0e7h,0efh	; 57d0  ...>><}{..as....
	defb 0cfh,08fh,08ch,0ceh,0cfh,0dfh,09fh,09fh,0bfh,03eh,00ch,003h,01eh,002h,03eh,093h	; 57e0  .........>....>.
	defb 03fh,07fh,020h,070h,078h,079h,0f9h,0f3h,0f3h,0e7h,01fh,07fh,0ffh,0f7h,0e7h,0e0h	; 57f0  ?. pxy..........
	defb 0c7h,0dfh,000h,003h,080h,084h,000h,003h,007h,08fh,005h,000h,096h,00ch,0b8h,0f3h	; 5800  ................
	defb 03fh,0ffh,0ffh,07fh,078h,0f8h,0f0h,0fch,00ch,09eh,0beh,03eh,03ch,07ch,07dh,079h	; 5810  ?...x......><|}y
	defb 060h,070h,078h,004h,0f8h,09ch,0f0h,03fh,01fh,01eh,03eh,07ch,0f8h,0f0h,060h,09eh	; 5820  `px....?..>|..`.
	defb 01eh,03ch,03ch,078h,078h,070h,030h,073h,0f7h,0ffh,0e6h,0f0h,0feh,07eh,03ch,087h	; 5830  .<<xxp0s.....~<.
	defb 083h,003h,003h,007h,082h,003h,001h,004h,0ffh,090h,0cfh,0dfh,09eh,08eh,0cfh,08fh	; 5840  ................
	defb 09fh,0beh,03eh,03ch,03ch,018h,0e0h,080h,001h,001h,003h,003h,08ah,001h,0ffh,0feh	; 5850  ..><<...........
	defb 0ffh,0efh,0efh,0c7h,0c7h,083h,01fh,003h,01eh,08eh,09fh,0dfh,0cfh,087h,03eh,07ch	; 5860  ..............>|
	defb 07ch,0f8h,0f9h,0f1h,0e0h,0c0h,07fh,077h,003h,0f7h,085h,0e7h,0e3h,061h,0e7h,0e7h	; 5870  |......w.....a..
	defb 003h,0c7h,08dh,087h,083h,080h,0dfh,08fh,09fh,0bfh,0feh,0fch,0f8h,0e0h,09fh,033h	; 5880  ...............3
	defb 006h,000h,08ch,0e1h,0c1h,003h,003h,007h,007h,003h,001h,0feh,0fch,0e0h,0e0h,003h	; 5890  ................
	defb 0c0h,091h,080h,0f9h,0f3h,0f3h,0f7h,0ffh,0ffh,07fh,03eh,0f0h,0e0h,0e0h,0c0h,0c0h	; 58a0  ..........>.....
	defb 080h,000h,000h,000h	; 58b0

; ----------------------------------------------------------------------
; DATOS lista_del_logotipo: EL ROTULO DEL JUEGO. Dos espacios en la fila 4
;   columna 11 y luego, encadenados, los tiles 0xC0 a 0xD1 en la fila 5
;   columna 7 y los 0xD2 a 0xE3 en la fila 6: treinta y seis tiles en dos
;   filas de dieciocho, que son el dibujo de YIE AR KUNG-FU. La primera de las
;   dos que dibuja 0x4402 del cartucho
;   0x58b4..0x58e3  (47 bytes)
DATA_lista_del_logotipo:
	defb 08bh,038h,000h,000h,0feh,0a7h,038h,0c0h,0c1h,0c2h,0c3h,0c4h,0c5h,0c6h,0c7h,0c8h	; 58b4  .8....8.........
	defb 0c9h,0cah,0cbh,0cch,0cdh,0ceh,0cfh,0d0h,0d1h,0feh,0c7h,038h,0d2h,0d3h,0d4h,0d5h	; 58c4  ...........8....
	defb 0d6h,0d7h,0d8h,0d9h,0dah,0dbh,0dch,0ddh,0deh,0dfh,0e0h,0e1h,0e2h,0e3h,0ffh	; 58d4  ...............

; ======================================================================
; CODIGO 0x58e3..0x5905  (34 bytes)
; ======================================================================


borra_y_esconde_todos_los_sprites:		; Deja a cero los 0x80 bytes de la tabla de atributos de 0xE0B0 y copia encima los cinco primeros bytes de 0x5905: con eso los dos primeros sprites quedan en Y = 0xE0, fuera de pantalla. Luego lo vuelca todo
	ld hl,05905h		;58e3   ; HL = 0x5905, los sprites escondidos
	push hl			;58e6
	ld hl,0e0b0h		;58e7   ; HL = 0xE0B0, la tabla en RAM
	push hl			;58ea
	ld b,080h		;58eb   ; los 0x80 bytes
borra_y_esconde_todos_los_sprites_otra_vuelta:		; Dentro de borra_y_esconde_todos_los_sprites
	ld (hl),000h		;58ed   ; a cero
	inc hl			;58ef
	djnz borra_y_esconde_todos_los_sprites_otra_vuelta		;58f0
	pop de			;58f2
	pop hl			;58f3
	ld bc,00005h		;58f4   ; y los cinco primeros de 0x5905 encima
	ldir		;58f7
vuelca_los_sprites:		; Los 0x80 bytes de 0xE0B0 a la VRAM 0x3B00, que es donde R5 pone la tabla de atributos
	ld bc,00080h		;58f9   ; los 0x80 bytes
	ld hl,03b00h		;58fc   ; a la VRAM 0x3B00
	ld de,0e0b0h		;58ff   ; desde 0xE0B0
	jp copia_a_vram		;5902

; ----------------------------------------------------------------------
; DATOS sprites_ocultos: Cinco entradas de atributo de sprite seguidas, las
;   cinco `E0 00 00 00`: Y = 0xE0, o sea 224, muy por debajo de la ultima
;   linea visible. El `ldir` de 0x58F7 copia SOLO CINCO de estos veinte bytes
;   a 0xE0B0 -y le basta, porque 0x58ED acaba de dejar los 0x80 bytes de ahi a
;   cero-, asi que los quince ultimos no los lee nadie. Buscado con
;   apunta_a.py: ninguna otra direccion de la ROM apunta dentro de este bloque
;   0x5905..0x5919  (20 bytes)
DATA_sprites_ocultos:
	defb 0e0h,000h,000h,000h	; 5905
	defb 0e0h,000h,000h,000h	; 5909
	defb 0e0h,000h,000h,000h	; 590d
	defb 0e0h,000h,000h,000h	; 5911
	defb 0e0h,000h,000h,000h	; 5915

; ======================================================================
; CODIGO 0x5919..0x591a  (1 bytes)
; ======================================================================


no_hace_nada:		; Un `ret` suelto al que se llama por su nombre desde 0x4B4F
	ret			;5919   ; y ya

; ----------------------------------------------------------------------
; DATOS guion_del_luchador_00: Destino incrustado 0x1820; por la tabla va a la
;   VRAM 0x1a00
;   0x591a..0x5943  (41 bytes)
DATA_guion_del_luchador_00:
	defb 020h,018h,00ah,000h,086h,01fh,03fh,07fh,077h,060h,040h,00bh,000h,084h,080h,0c0h	; 591a   .....?.w`@.....
	defb 040h,040h,009h,000h,088h,008h,01fh,0bfh,0f5h,07fh,03dh,01bh,00eh,008h,000h,088h	; 592a  @@........=.....
	defb 080h,080h,0c0h,0c0h,080h,080h,000h,000h,000h	; 593a  .........

; ----------------------------------------------------------------------
; DATOS guion_del_luchador_01: Destino incrustado 0x1860; por la tabla, 0x1a40
;   0x5943..0x599b  (88 bytes)
DATA_guion_del_luchador_01:
	defb 060h,018h,08ah,060h,0f0h,0f8h,0ffh,0eeh,0f1h,0ffh,05fh,060h,03fh,006h,000h,08ah	; 5943  `..`......_`?...
	defb 030h,07dh,0ffh,0ffh,077h,0b0h,0b0h,030h,0e0h,0e0h,00fh,000h,084h,0e0h,0c0h,0c0h	; 5953  0}..w..0........
	defb 080h,014h,000h,083h,001h,003h,003h,005h,007h,084h,003h,001h,003h,00fh,003h,000h	; 5963  ................
	defb 081h,07fh,004h,0ffh,081h,0f8h,003h,0e0h,084h,0c0h,080h,0c0h,0c0h,003h,000h,082h	; 5973  ................
	defb 0f8h,0feh,003h,0ffh,081h,07fh,003h,01fh,084h,00fh,006h,00fh,00fh,007h,000h,005h	; 5983  ................
	defb 080h,003h,000h,081h,0c0h,003h,000h,000h	; 5993  ........

; ----------------------------------------------------------------------
; DATOS guion_del_luchador_02: Destino incrustado 0x1860; por la tabla, 0x1ac0
;   0x599b..0x59ec  (81 bytes)
DATA_guion_del_luchador_02:
	defb 060h,018h,089h,018h,03fh,07fh,0ffh,0ddh,0deh,05fh,03fh,03fh,007h,000h,082h,0e0h	; 599b  `...?...._??....
	defb 0feh,003h,0ffh,081h,000h,003h,0e0h,010h,000h,084h,0e0h,0f8h,0f8h,038h,018h,000h	; 59ab  .............8..
	defb 088h,001h,003h,00fh,03fh,07fh,077h,070h,038h,003h,000h,08ah,03fh,07fh,07fh,0ffh	; 59bb  ....?.wp8...?...
	defb 0ffh,0feh,0fch,0fch,0f8h,0e0h,006h,000h,082h,0f8h,0feh,003h,0ffh,081h,07fh,003h	; 59cb  ................
	defb 01fh,084h,00fh,006h,00fh,00fh,007h,000h,005h,080h,003h,000h,081h,0c0h,003h,000h	; 59db  ................
	defb 000h	; 59eb

; ----------------------------------------------------------------------
; DATOS guion_del_luchador_03: Destino incrustado 0x1860; por la tabla, 0x1b40
;   0x59ec..0x5a38  (76 bytes)
DATA_guion_del_luchador_03:
	defb 060h,018h,088h,000h,003h,007h,008h,017h,017h,016h,018h,008h,000h,089h,0e0h,0f0h	; 59ec  `...............
	defb 0f8h,0fch,07eh,07fh,07fh,0ffh,0c0h,010h,000h,087h,007h,00fh,01fh,03dh,0fch,0f8h	; 59fc  ..~..........=..
	defb 0f8h,00ah,000h,090h,080h,0e0h,0d8h,0bch,05ch,000h,03fh,0ffh,0ffh,0f3h,06fh,01fh	; 5a0c  ........\.?...o.
	defb 03fh,038h,01eh,00fh,006h,000h,083h,0bfh,0dfh,0efh,003h,0f7h,084h,0efh,01fh,0e0h	; 5a1c  ?8..............
	defb 070h,007h,000h,081h,080h,004h,0c0h,081h,080h,019h,000h,000h	; 5a2c  p...........

; ----------------------------------------------------------------------
; DATOS guion_del_luchador_04: Destino incrustado 0x1860; por la tabla, 0x1bc0
;   0x5a38..0x5a8e  (86 bytes)
DATA_guion_del_luchador_04:
	defb 060h,018h,088h,01eh,07fh,0ffh,0ffh,0e3h,0f1h,071h,001h,00ah,000h,083h,080h,0c1h	; 5a38  `........q......
	defb 0e3h,003h,0ffh,082h,0fch,0e0h,00fh,000h,081h,078h,003h,0ffh,083h,0e0h,0c0h,0e0h	; 5a48  .........x......
	defb 00bh,000h,083h,0e0h,0f0h,070h,004h,000h,087h,003h,01fh,07fh,03fh,07fh,0f8h,0f7h	; 5a58  .....p......?...
	defb 003h,0ffh,081h,07fh,003h,000h,005h,0ffh,087h,081h,07eh,078h,0f0h,0e0h,0e0h,0c0h	; 5a68  ..........~x....
	defb 004h,000h,082h,0e0h,0fch,003h,0ffh,083h,001h,000h,001h,00bh,000h,081h,0c0h,003h	; 5a78  ................
	defb 0e0h,081h,0c0h,008h,000h,000h	; 5a88

; ----------------------------------------------------------------------
; DATOS guion_del_luchador_05: Destino incrustado 0x1840; por la tabla, 0x1c40
;   0x5a8e..0x5af3  (101 bytes)
DATA_guion_del_luchador_05:
	defb 040h,018h,083h,007h,003h,002h,004h,000h,081h,063h,003h,0ffh,002h,07fh,002h,03fh	; 5a8e  @........c.....?
	defb 081h,00fh,003h,000h,002h,00eh,082h,007h,0f7h,003h,0ffh,086h,0dfh,0eeh,0f0h,0e0h	; 5a9e  ................
	defb 0c0h,080h,00ah,000h,082h,003h,00fh,003h,07fh,081h,0ffh,006h,000h,084h,007h,00fh	; 5aae  ................
	defb 01eh,0fch,003h,0f0h,08bh,0e0h,0c0h,080h,003h,003h,007h,00fh,01fh,01fh,03fh,03fh	; 5abe  ..............??
	defb 003h,07fh,085h,07eh,03ch,018h,03ch,0fch,003h,0ffh,087h,0feh,0f8h,0f0h,0e0h,0c0h	; 5ace  ...~<.<.........
	defb 080h,080h,006h,000h,084h,007h,00fh,01fh,03fh,00ch,000h,086h,0ffh,0fch,0f8h,0e0h	; 5ade  ........?.......
	defb 0c0h,080h,00ah,000h,000h	; 5aee

; ----------------------------------------------------------------------
; DATOS guion_del_luchador_06: Destino incrustado 0x1820; por la tabla, 0x1cc0
;   0x5af3..0x5b06  (19 bytes)
DATA_guion_del_luchador_06:
	defb 020h,018h,007h,000h,082h,03eh,07fh,005h,0ffh,082h,07eh,038h,009h,000h,005h,080h	; 5af3   ....>....~8....
	defb 002h,000h,000h	; 5b03

; ----------------------------------------------------------------------
; DATOS guion_del_luchador_07: Destino incrustado 0x1840; por la tabla, 0x1ce0
;   0x5b06..0x5b30  (42 bytes)
DATA_guion_del_luchador_07:
	defb 040h,018h,007h,000h,099h,063h,0ffh,0ffh,0ffh,07fh,07fh,03fh,03fh,00fh,070h,030h	; 5b06  @....c.....??.p0
	defb 020h,000h,000h,00fh,0ffh,0ffh,0ffh,0fch,0fch,0fch,0feh,0f8h,0f0h,0c0h,00ah,000h	; 5b16   ...............
	defb 086h,00ch,01ch,07ch,0f8h,0f0h,0c0h,010h,000h,000h	; 5b26  ...|......

; ----------------------------------------------------------------------
; DATOS guion_del_luchador_08: Destino incrustado 0x1880; por la tabla, 0x1d20
;   0x5b30..0x5b69  (57 bytes)
DATA_guion_del_luchador_08:
	defb 080h,018h,002h,000h,08ah,01fh,07fh,0ffh,0ffh,0dfh,0efh,070h,01fh,001h,007h,004h	; 5b30  ...........p....
	defb 000h,082h,007h,01fh,005h,0ffh,085h,0f0h,000h,0e0h,0c0h,080h,004h,000h,081h,0f0h	; 5b40  ................
	defb 006h,0ffh,081h,01fh,00ah,000h,088h,0c0h,0f0h,0fch,0feh,0ffh,0ffh,03fh,001h,016h	; 5b50  .............?..
	defb 000h,084h,00eh,00fh,00fh,00eh,00ch,000h,000h	; 5b60  .........

; ----------------------------------------------------------------------
; DATOS guion_del_luchador_09: Destino incrustado 0x18a0; por la tabla, 0x1d80
;   0x5b69..0x5b8d  (36 bytes)
DATA_guion_del_luchador_09:
	defb 0a0h,018h,0a0h,03fh,07fh,07fh,0ffh,0ffh,0fch,0f8h,0fch,07eh,03eh,00ch,01eh,07eh	; 5b69  ...?.......~>..~
	defb 000h,000h,000h,0f8h,0fch,0fch,0feh,0feh,07eh,03eh,07eh,0fch,0f8h,060h,0f0h,0fch	; 5b79  ........~>~..`..
	defb 000h,000h,000h,000h	; 5b89

; ----------------------------------------------------------------------
; DATOS guion_del_luchador_10: Destino incrustado 0x1860; por la tabla,
;   0x1da0. Cinco bytes: un relleno de 96 ceros y el fin
;   0x5b8d..0x5b92  (5 bytes)
DATA_guion_del_luchador_10:
	defb 060h,018h,060h,000h,000h	; 5b8d

; ----------------------------------------------------------------------
; DATOS guion_del_luchador_11: Destino incrustado 0x1880; por la tabla, 0x1e00
;   0x5b92..0x5bd1  (63 bytes)
DATA_guion_del_luchador_11:
	defb 080h,018h,002h,003h,086h,007h,00fh,01fh,01fh,03fh,03fh,003h,07fh,085h,07eh,03ch	; 5b92  .........??...~<
	defb 018h,03ch,0fch,005h,0ffh,085h,0f0h,0e0h,0c0h,080h,080h,006h,000h,083h,01ch,03fh	; 5ba2  .<.............?
	defb 0ffh,01dh,000h,08ah,0fch,0ffh,0ffh,0e7h,0dfh,05fh,03fh,01fh,007h,003h,008h,000h	; 5bb2  ........._?.....
	defb 084h,080h,0c0h,0e0h,0e0h,003h,0f0h,084h,0f8h,03ch,01eh,00fh,003h,000h,000h	; 5bc2  .........<.....

; ----------------------------------------------------------------------
; DATOS guion_del_luchador_12: Destino incrustado 0x1820; por la tabla,
;   0x1e60. El mas largo de los trece
;   0x5bd1..0x5cad  (220 bytes)
DATA_guion_del_luchador_12:
	defb 020h,018h,088h,0fch,03ch,018h,03ch,07eh,0feh,0e2h,0dch,005h,0ffh,002h,07fh,081h	; 5bd1   ...<.<~........
	defb 01fh,009h,000h,081h,087h,006h,0ffh,088h,03fh,03ch,018h,03ch,07eh,07fh,047h,03bh	; 5be1  ........?<.<~.G.
	defb 005h,0ffh,002h,0feh,081h,0f8h,01dh,000h,083h,087h,0dfh,07fh,00dh,000h,002h,080h	; 5bf1  ................
	defb 081h,0e0h,00dh,000h,002h,001h,081h,007h,00dh,000h,087h,0e1h,0fbh,0feh,000h,033h	; 5c01  ...............3
	defb 033h,000h,003h,021h,002h,000h,081h,021h,006h,03fh,089h,0f0h,0c0h,080h,0e0h,0f8h	; 5c11  3..!...!.?......
	defb 0fch,0c6h,0bah,07fh,004h,0ffh,002h,0feh,081h,0f8h,008h,000h,088h,008h,01fh,0b5h	; 5c21  ................
	defb 0f5h,07fh,035h,01bh,00eh,008h,000h,002h,080h,002h,0c0h,002h,080h,002h,000h,087h	; 5c31  ..5.............
	defb 002h,004h,00fh,00fh,01fh,00fh,003h,009h,000h,087h,050h,080h,0b4h,0e0h,0fdh,0e0h	; 5c41  ..........P.....
	defb 088h,009h,000h,086h,020h,030h,04ch,0c8h,030h,010h,01ah,000h,085h,088h,070h,050h	; 5c51  .... 0L.0.....pP
	defb 070h,088h,01bh,000h,08ah,012h,05ah,03fh,03fh,0ffh,03fh,07fh,0bfh,02ah,008h,007h	; 5c61  p.....Z??.?..*..
	defb 000h,087h,0c0h,080h,000h,0e0h,080h,080h,040h,008h,000h,081h,091h,005h,0aah,081h	; 5c71  ........@.......
	defb 091h,00ah,000h,005h,080h,00ah,000h,087h,0c4h,02ah,02ah,0cah,02ah,02ah,0c4h,009h	; 5c81  .........**.**..
	defb 000h,081h,040h,005h,0a0h,081h,040h,009h,000h,087h,0e4h,08ah,08ah,0cah,02ah,02ah	; 5c91  ..@...@.......**
	defb 0c4h,009h,000h,081h,040h,005h,0a0h,081h,040h,009h,000h,000h	; 5ca1  ....@...@...

; ----------------------------------------------------------------------
; DATOS guion_del_marcador: El guion que 0x4CCF del cartucho dibuja en la VRAM
;   0x1e40, ya sin destino incrustado: lo llama directo con la constante
;   0x5cad..0x5d1f  (114 bytes)
DATA_guion_del_marcador:
	defb 089h,0f0h,0c0h,080h,0e0h,0f8h,0fch,0c6h,0bah,07fh,004h,0ffh,083h,0feh,0feh,0f8h	; 5cad  ................
	defb 013h,000h,08dh,001h,002h,003h,001h,007h,00dh,00bh,00bh,00fh,007h,007h,003h,001h	; 5cbd  ................
	defb 003h,000h,085h,0c0h,020h,0e0h,0c0h,0f0h,004h,0f8h,002h,0f0h,082h,0e0h,0c0h,005h	; 5ccd  .... ...........
	defb 000h,087h,03fh,01fh,02fh,037h,03ch,01ch,00fh,009h,000h,087h,0f8h,0fch,0feh,0feh	; 5cdd  ..?./7<.........
	defb 092h,092h,0feh,026h,000h,085h,031h,01bh,01fh,00fh,003h,009h,000h,087h,060h,0f0h	; 5ced  ...&..1.......`.
	defb 0f8h,054h,0feh,0fch,0f8h,00ch,000h,089h,008h,004h,000h,000h,018h,000h,000h,004h	; 5cfd  .T..............
	defb 008h,006h,000h,08bh,080h,088h,010h,000h,000h,00ch,000h,000h,010h,088h,080h,003h	; 5d0d  ................
	defb 000h,000h	; 5d1d

; ======================================================================
; CODIGO 0x5d1f..0x5d37  (24 bytes)
; ======================================================================


dibuja_el_templo:		; El guion de 0x5D4F en la VRAM 0x38A0 -o sea la tabla de NOMBRES de la fila 5 para abajo- y, con 0xE058 a cero, la cornisa de 0x5D37 en la 0x3860
	ld de,05d4fh		;5d1f   ; DE = 0x5D4F, el templo entero
	ld hl,038a0h		;5d22   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | HL = VRAM 0x38A0, fila 5
	call dibuja_el_guion_en_el_puerto_cero		;5d25
	ld a,(0e058h)		;5d28   ; con 0xE058 puesto no hay cornisa
	and a			;5d2b
	ret nz			;5d2c
	xor a			;5d2d
	ld hl,03860h		;5d2e   ; HL = VRAM 0x3860, fila 3
	ld de,05d37h		;5d31   ; DE = 0x5D37, la cornisa
	jp dibuja_el_guion_en_el_puerto_cero		;5d34   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)

; ----------------------------------------------------------------------
; DATOS nombres_de_la_fila_3: Veinticuatro bytes que 0x5D89 del cartucho
;   dibuja en la VRAM 0x3860, la fila 3 de la tabla de nombres: la cornisa del
;   templo. Solo se dibuja si 0xE058 vale cero
;   0x5d37..0x5d4f  (24 bytes)
DATA_nombres_de_la_fila_3:
	defb 004h,000h,081h,060h,009h,063h,084h,006h,05eh,05fh,006h,009h,063h,081h,0d8h,009h	; 5d37  ...`.c..^_..c...
	defb 000h,083h,02ch,025h,025h,018h,000h,000h	; 5d47  ..,%%...

; ----------------------------------------------------------------------
; DATOS nombres_del_templo: Los 327 que 0x5D7A del cartucho dibuja en la VRAM
;   0x38a0, o sea de la fila 5 para abajo. Es EL FONDO DEL COMBATE ENTERO -las
;   columnas, las lamparas, el cartel de dos kanjis, el gong, las ventanas y
;   el suelo de ladrillo- escrito como tiles en la tabla de nombres. El unico
;   guion largo del cartucho que no va a patrones ni a color
;   0x5d4f..0x5e96  (327 bytes)
DATA_nombres_del_templo:
	defb 0a4h,087h,081h,0f9h,087h,087h,081h,0f9h,087h,087h,081h,0f9h,087h,087h,081h,0f9h	; 5d4f  ................
	defb 087h,087h,081h,0f9h,087h,087h,081h,0f9h,087h,087h,081h,0f9h,087h,087h,081h,0f9h	; 5d5f  ................
	defb 087h,085h,000h,000h,061h,003h,000h,083h,061h,000h,000h,00ch,086h,002h,000h,081h	; 5d6f  ....a...a.......
	defb 061h,003h,000h,088h,061h,000h,000h,0fdh,085h,000h,000h,061h,003h,000h,092h,061h	; 5d7f  a...a......a...a
	defb 000h,000h,086h,00fh,00fh,06ch,06dh,00fh,00fh,070h,071h,00fh,00fh,086h,000h,000h	; 5d8f  .....lm..pq.....
	defb 061h,003h,000h,0a8h,061h,000h,000h,0fdh,085h,000h,074h,075h,0ech,000h,074h,075h	; 5d9f  a...a.....tu..tu
	defb 0ech,000h,086h,00fh,00fh,06eh,06fh,00fh,00fh,072h,073h,00fh,00fh,086h,000h,074h	; 5daf  .....no..rs....t
	defb 075h,0ech,000h,074h,075h,0ech,000h,0fdh,085h,000h,000h,062h,003h,000h,083h,062h	; 5dbf  u..tu......b...b
	defb 000h,000h,00ch,086h,002h,000h,081h,062h,003h,000h,088h,062h,000h,000h,0fdh,085h	; 5dcf  .......b...b....
	defb 000h,000h,062h,003h,000h,081h,062h,006h,000h,084h,076h,000h,000h,076h,006h,000h	; 5ddf  ..b...b...v..v..
	defb 081h,062h,003h,000h,085h,062h,000h,000h,0fdh,085h,00dh,000h,084h,077h,078h,0f0h	; 5def  .b...b.......wx.
	defb 0efh,00dh,000h,08ch,0fdh,085h,000h,000h,07eh,0f6h,000h,07eh,0f6h,000h,07eh,0f6h	; 5dff  ........~..~..~.
	defb 003h,000h,084h,079h,082h,084h,0f1h,003h,000h,096h,07eh,0f6h,000h,07eh,0f6h,000h	; 5e0f  ...y......~..~..
	defb 07eh,0f6h,000h,000h,0fdh,085h,000h,000h,07fh,0f7h,000h,07fh,0f7h,000h,07fh,0f7h	; 5e1f  ~...............
	defb 003h,000h,084h,07ah,083h,07dh,0f2h,003h,000h,096h,07fh,0f7h,000h,07fh,0f7h,000h	; 5e2f  ...z.}..........
	defb 07fh,0f7h,000h,000h,0fdh,085h,000h,000h,080h,0f8h,000h,080h,0f8h,000h,080h,0f8h	; 5e3f  ................
	defb 003h,000h,084h,07bh,07ch,0f4h,0f3h,003h,000h,08ch,080h,0f8h,000h,080h,0f8h,000h	; 5e4f  ...{|...........
	defb 080h,0f8h,000h,000h,0fdh,085h,01eh,000h,082h,0fdh,085h,01eh,000h,082h,0fdh,085h	; 5e5f  ................
	defb 01eh,000h,082h,0fdh,085h,01eh,000h,082h,0fdh,085h,01eh,000h,082h,0fdh,085h,01eh	; 5e6f  ................
	defb 000h,081h,0fdh,040h,087h,003h,000h,08ch,056h,057h,058h,059h,05ah,05bh,05ch,000h	; 5e7f  ...@....VWXYZ[\.
	defb 05dh,05eh,05fh,060h,011h,000h,000h	; 5e8f

; ----------------------------------------------------------------------
; DATOS oponente_0_patrones: Primer puntero de la tabla de 0x4B9C del
;   cartucho: la figura de WANG. A la VRAM 0x2880, en dos tercios
;   0x5e96..0x6006  (368 bytes)
DATA_oponente_0_patrones:
	defb 009h,003h,08fh,007h,009h,03fh,007h,017h,03fh,07fh,0c0h,0e0h,0f0h,0f0h,0f8h,0f8h	; 5e96  .....?..?.......
	defb 0ffh,0ffh,006h,000h,084h,080h,0c0h,001h,003h,003h,007h,083h,003h,000h,000h,005h	; 5ea6  ................
	defb 0ffh,083h,03fh,05fh,06fh,003h,0ffh,002h,0fbh,003h,0f7h,005h,0e0h,002h,0c0h,081h	; 5eb6  ..?_o...........
	defb 080h,004h,000h,087h,001h,003h,007h,007h,07fh,03fh,07fh,00ch,0ffh,084h,0fdh,080h	; 5ec6  .........?......
	defb 080h,0c0h,003h,0e0h,002h,0f0h,004h,007h,089h,003h,001h,007h,01fh,0ffh,0fch,0f8h	; 5ed6  ................
	defb 0f0h,0f0h,003h,0c0h,08ah,003h,01fh,00fh,007h,001h,000h,000h,001h,0f0h,0f8h,003h	; 5ee6  ................
	defb 0fch,086h,038h,07ch,0fch,080h,080h,0c0h,005h,0e0h,094h,0ffh,07fh,03fh,01fh,00fh	; 5ef6  ..8|.........?..
	defb 007h,007h,01fh,083h,0bfh,0bfh,0dfh,0dfh,0deh,0dch,0dfh,0e0h,0c0h,0c0h,080h,00ah	; 5f06  ................
	defb 000h,082h,003h,00fh,005h,07fh,083h,03fh,05fh,06fh,005h,0e0h,002h,0c0h,081h,080h	; 5f16  .......?_o......
	defb 004h,000h,002h,0ffh,006h,000h,002h,0e0h,002h,000h,005h,01fh,085h,00fh,007h,003h	; 5f26  ................
	defb 0c0h,0e0h,003h,0ffh,083h,07fh,0bfh,0cfh,003h,003h,082h,007h,00eh,003h,000h,003h	; 5f36  ................
	defb 0c0h,081h,080h,006h,000h,002h,003h,006h,000h,085h,080h,0f0h,07eh,00fh,001h,006h	; 5f46  ............~...
	defb 000h,090h,0c0h,0f8h,0c0h,0c0h,0e0h,0f0h,0f0h,0f8h,0f8h,0feh,0ffh,0f8h,07fh,07fh	; 5f56  ................
	defb 01fh,007h,003h,000h,08ah,0e0h,03fh,0bfh,0c7h,0f9h,0feh,0ffh,07fh,0efh,01fh,003h	; 5f66  ......?.........
	defb 0ffh,084h,07bh,087h,0ffh,000h,007h,080h,090h,000h,001h,003h,007h,060h,0e0h,0ffh	; 5f76  ..{..........`..
	defb 03fh,0f0h,0cfh,0bfh,07fh,070h,060h,09fh,07fh,003h,0ffh,085h,0e7h,01fh,01fh,0ffh	; 5f86  ?....p`.........
	defb 0ffh,004h,01fh,08ch,00fh,007h,01fh,07fh,080h,080h,0c0h,0e0h,0ech,0eeh,0dfh,0bfh	; 5f96  ................
	defb 005h,000h,083h,0c0h,0f0h,0f8h,004h,000h,088h,003h,00fh,00fh,007h,000h,001h,001h	; 5fa6  ................
	defb 003h,004h,0ffh,092h,0dfh,0b3h,0ach,0afh,0b3h,0f8h,0f0h,0f0h,0efh,0dfh,03fh,0ffh	; 5fb6  ..............?.
	defb 0ffh,0f9h,007h,0ffh,03fh,007h,006h,000h,084h,0f8h,0fch,07fh,03fh,004h,07fh,006h	; 5fc6  ....?.......?...
	defb 0ffh,082h,0feh,0f8h,003h,080h,005h,000h,088h,03fh,01fh,00fh,007h,001h,000h,000h	; 5fd6  .........?......
	defb 001h,006h,000h,08ah,0feh,03eh,03ch,07eh,0ffh,0ffh,0e1h,0deh,0ffh,0ffh,006h,000h	; 5fe6  .....><~........
	defb 082h,081h,0c3h,005h,000h,083h,087h,0dfh,07fh,005h,000h,002h,080h,081h,0e0h,000h	; 5ff6  ................

; ----------------------------------------------------------------------
; DATOS fondo_patrones: Comun a los cinco oponentes: 0x4C0C del cartucho lo
;   dibuja en la VRAM 0x22f0, o sea los tiles 0x5e en adelante, en los TRES
;   tercios. Son los tiles con que la tabla de nombres de 0x5D4F pinta el
;   templo
;   0x6006..0x611d  (279 bytes)
DATA_fondo_patrones:
	defb 08ah,000h,067h,06eh,07ch,07ch,06eh,067h,000h,000h,03eh,004h,063h,083h,03eh,000h	; 6006  ..gn||ng..>.c.>.
	defb 001h,005h,003h,082h,001h,000h,008h,018h,008h,0a5h,081h,0ffh,005h,000h,083h,0ffh	; 6016  ................
	defb 000h,0ffh,005h,0c0h,083h,0ffh,000h,0ffh,005h,0f0h,083h,0ffh,000h,0ffh,005h,0fch	; 6026  ................
	defb 082h,0ffh,000h,007h,0ffh,082h,000h,0ffh,005h,0c0h,083h,0ffh,000h,0ffh,005h,0f0h	; 6036  ................
	defb 083h,0ffh,000h,0ffh,005h,0fch,082h,0ffh,000h,007h,0ffh,081h,000h,004h,0ffh,09ah	; 6046  ................
	defb 0fdh,0f0h,080h,0c3h,0ffh,0cfh,0e7h,0e7h,0e1h,0c0h,004h,084h,0f3h,0f2h,0d0h,081h	; 6056  ................
	defb 086h,0fdh,0ffh,0ffh,0e4h,0cch,098h,001h,0c3h,0e7h,003h,0ffh,0a8h,0f9h,0fch,0fch	; 6066  ................
	defb 0e0h,0f0h,0fch,0fch,0ffh,0ffh,09fh,01fh,03fh,0dfh,08fh,00fh,0c0h,0f8h,0f8h,0f1h	; 6076  ........?.......
	defb 0e3h,00fh,0ffh,0ffh,03fh,0ffh,01fh,087h,0c0h,0e1h,0ffh,0ffh,050h,050h,0ffh,07fh	; 6086  ....?.......PP..
	defb 03fh,01fh,015h,015h,07eh,005h,0ffh,002h,05ah,099h,042h,0e7h,0a5h,0e7h,042h,0e7h	; 6096  ?...~...Z.B...B.
	defb 0a5h,0e7h,042h,0e7h,0a5h,0e7h,047h,0eeh,0bdh,0fbh,00fh,07fh,0f8h,0c7h,0bfh,07fh	; 60a6  ..B...G.........
	defb 0ffh,0ffh,03bh,003h,077h,008h,0efh,003h,077h,086h,03bh,01bh,01dh,00eh,007h,003h	; 60b6  ....w...w.......
	defb 003h,000h,002h,0ffh,0a3h,07fh,08fh,0f0h,0ffh,07fh,00fh,0eeh,0eeh,0ceh,01ch,0fdh	; 60c6  ................
	defb 0f9h,0e3h,00fh,001h,00fh,03fh,07fh,07fh,0f5h,0ffh,0d5h,0d5h,0ffh,0d5h,0d5h,0ffh	; 60d6  .....?..........
	defb 0d5h,0d5h,0ffh,0d5h,0d5h,0ffh,0d5h,0d5h,003h,0ffh,08eh,081h,07fh,040h,053h,05eh	; 60e6  .............@S^
	defb 040h,07fh,081h,0f0h,0c7h,09fh,0bfh,038h,073h,004h,077h,08eh,073h,038h,0bfh,09fh	; 60f6  @......8s.w.s8..
	defb 0c7h,0f0h,00fh,0e3h,0f9h,0fdh,01ch,0ceh,0eeh,0eeh,008h,0fdh,008h,0ffh,003h,0dfh	; 6106  ................
	defb 081h,000h,003h,0fdh,081h,000h,000h	; 6116

; ----------------------------------------------------------------------
; DATOS oponente_0_colores: Primer puntero de la tabla de 0x4BA6 del cartucho:
;   el color de WANG. A la VRAM 0x0880 y a la 0x0c40
;   0x611d..0x61b2  (149 bytes)
DATA_oponente_0_colores:
	defb 008h,060h,038h,0b0h,008h,040h,002h,0b0h,006h,040h,002h,0b0h,006h,040h,081h,0b0h	; 611d  .`8..@...@...@..
	defb 00dh,040h,002h,0f0h,006h,040h,002h,0f0h,007h,040h,081h,0f0h,006h,040h,002h,0f0h	; 612d  .@...@...@...@..
	defb 081h,0b0h,00dh,040h,002h,0f0h,006h,040h,002h,0f0h,010h,040h,006h,0b0h,002h,0b4h	; 613d  ...@...@...@....
	defb 004h,0b0h,002h,0b6h,002h,0b0h,010h,060h,008h,040h,005h,04bh,004h,040h,007h,0f0h	; 614d  .......`.@.K.@..
	defb 081h,040h,007h,0f0h,010h,060h,006h,0b0h,082h,060h,0b6h,008h,0b0h,081h,0b6h,007h	; 615d  .@...`...`......
	defb 0b0h,082h,060h,0b6h,01ah,0b0h,002h,0b6h,006h,0b0h,002h,0b6h,006h,0b0h,002h,0b6h	; 616d  ..`.............
	defb 002h,0b0h,006h,040h,002h,0f0h,081h,0b0h,007h,040h,008h,0f0h,005h,040h,002h,04fh	; 617d  ...@.....@...@.O
	defb 081h,040h,004h,0b0h,004h,040h,005h,0b0h,083h,040h,04bh,04bh,008h,0b0h,008h,040h	; 618d  .@...@...@KK...@
	defb 002h,04bh,006h,040h,002h,0b0h,006h,040h,081h,0b0h,00eh,040h,009h,0f0h,010h,040h	; 619d  .K.@...@...@...@
	defb 008h,0b0h,008h,0b4h,000h	; 61ad

; ----------------------------------------------------------------------
; DATOS fondo_colores: El color de esos mismos tiles: 0x4C17 del cartucho lo
;   dibuja en la VRAM 0x02f0 y 0x4BDD lo repite 0x3c0 mas alla, en la 0x06b0,
;   los dos en los tres tercios
;   0x61b2..0x61f6  (68 bytes)
DATA_fondo_colores:
	defb 010h,0f6h,021h,0f0h,005h,060h,003h,0f0h,005h,060h,003h,0f0h,005h,060h,003h,0f0h	; 61b2  ..!..`...`...`..
	defb 005h,060h,003h,0f0h,005h,050h,003h,0f0h,005h,050h,003h,0f0h,005h,050h,003h,0f0h	; 61c2  .`...P...P...P..
	defb 005h,050h,044h,0f0h,081h,099h,003h,0c0h,002h,0f0h,002h,0a0h,081h,099h,003h,0cch	; 61d2  .PD.............
	defb 002h,0f0h,045h,060h,023h,06fh,010h,069h,010h,06fh,088h,090h,080h,060h,000h,090h	; 61e2  ..E`#o.i.o...`..
	defb 080h,060h,000h,000h	; 61f2

; ----------------------------------------------------------------------
; DATOS oponente_1_patrones: Segundo de la tabla de patrones: la figura de TAO
;   0x61f6..0x63cc  (470 bytes)
DATA_oponente_1_patrones:
	defb 08ch,00fh,01fh,02dh,06bh,0ffh,0dfh,0dfh,07fh,080h,0c0h,0e0h,060h,003h,0a0h,092h	; 61f6  ...-k.......`...
	defb 078h,00fh,01fh,01fh,01bh,01fh,0dfh,0dfh,06fh,0bch,0c3h,0ffh,0ffh,0fch,0fbh,0fbh	; 6206  x.......o.......
	defb 0fdh,0fch,003h,0feh,084h,0deh,03eh,0fch,0f8h,003h,00fh,082h,01fh,03fh,003h,07fh	; 6216  ......>......?..
	defb 083h,0feh,0ffh,040h,004h,000h,089h,040h,000h,0e0h,0f0h,0f0h,0f8h,0f8h,0fch,0fch	; 6226  ...@...@........
	defb 003h,07fh,08ah,03fh,01fh,00eh,03eh,0feh,0cfh,087h,087h,083h,001h,003h,000h,004h	; 6236  ...?..>.........
	defb 0fch,08ch,0f8h,070h,0f8h,0feh,080h,0c0h,0e0h,0e0h,0a0h,0beh,0bfh,07fh,006h,000h	; 6246  ...p............
	defb 08fh,080h,0c0h,03ch,043h,07fh,07fh,077h,03fh,05fh,06fh,0ffh,0ffh,0f7h,0dbh,0fbh	; 6256  ...<C..w?_o.....
	defb 003h,0f7h,005h,0e0h,088h,0c0h,0a0h,060h,06fh,02fh,00fh,01fh,03fh,003h,07fh,083h	; 6266  .......`o/..?...
	defb 0fbh,0fch,040h,004h,000h,08bh,040h,060h,0e0h,0f0h,0f0h,0f8h,0f8h,0fch,0fch,001h	; 6276  ..@...@`........
	defb 003h,004h,007h,002h,003h,090h,0bch,0c3h,0ffh,0ffh,0f7h,03fh,03fh,01fh,0ffh,0ffh	; 6286  ...........??...
	defb 0fbh,0fdh,0ddh,0fbh,0f7h,0f0h,005h,0e0h,083h,0c0h,080h,060h,004h,007h,094h,003h	; 6296  ...........`....
	defb 001h,001h,007h,00fh,007h,000h,040h,020h,010h,0f0h,0f0h,0e0h,0c0h,000h,000h,004h	; 62a6  ......@ ........
	defb 004h,003h,003h,004h,0f0h,097h,0e0h,0c0h,0e0h,0f8h,080h,0c0h,0e0h,0e0h,0a0h,0b8h	; 62b6  ................
	defb 0beh,07eh,003h,00fh,01fh,01eh,01eh,00eh,03eh,0ffh,0c3h,0ffh,07fh,003h,0ffh,083h	; 62c6  .~......>.......
	defb 083h,003h,03fh,003h,01fh,084h,07eh,0f8h,0feh,0fch,005h,000h,083h,007h,01fh,03fh	; 62d6  ..?...~........?
	defb 004h,000h,003h,0feh,081h,0f7h,003h,000h,081h,003h,003h,007h,084h,003h,038h,000h	; 62e6  ..............8.
	defb 07fh,005h,0ffh,084h,02fh,01fh,01fh,01bh,003h,01fh,08ah,00fh,0bch,0c3h,0ffh,0ffh	; 62f6  ..../...........
	defb 0fch,0fbh,0fbh,0fdh,0fch,003h,0feh,086h,0deh,03eh,0fch,0f8h,007h,001h,006h,000h	; 6306  .........>......
	defb 08bh,00fh,003h,03fh,00fh,003h,001h,000h,000h,0feh,0ffh,040h,003h,000h,086h,080h	; 6316  ...?.......@....
	defb 0c0h,01fh,007h,003h,001h,008h,000h,003h,0feh,082h,0f7h,038h,007h,000h,084h,02fh	; 6326  ...........8.../
	defb 01fh,01fh,01bh,003h,01fh,007h,00fh,002h,007h,083h,0feh,0ffh,040h,006h,000h,081h	; 6336  ............@...
	defb 0e0h,005h,0f0h,083h,0e0h,003h,001h,006h,000h,08ch,0c0h,080h,040h,060h,070h,070h	; 6346  ............@`pp
	defb 060h,0c0h,080h,0c0h,0e0h,060h,003h,0a0h,09ah,060h,000h,000h,00eh,00fh,00fh,003h	; 6356  `....`...`......
	defb 000h,000h,00fh,03fh,0ffh,0feh,0fdh,0ddh,01eh,00fh,0bch,0c3h,0ffh,079h,087h,0ffh	; 6366  ...?.........y..
	defb 07fh,080h,0f0h,004h,0f8h,086h,0f0h,0c0h,020h,0ffh,0ffh,040h,004h,000h,089h,040h	; 6376  ........ ..@...@
	defb 0e0h,0e0h,0f0h,0f0h,0f8h,0f8h,0fch,0fch,003h,00fh,005h,01fh,003h,0e0h,004h,0f0h	; 6386  ................
	defb 083h,0e0h,00fh,006h,006h,000h,090h,07fh,0ffh,0ffh,0feh,07dh,073h,0f8h,0feh,0e0h	; 6396  ...........}s...
	defb 0c0h,080h,000h,0c0h,0e0h,060h,0c0h,006h,000h,08ah,0fch,03ch,03ch,07eh,0ffh,0ffh	; 63a6  .....`.....<<~..
	defb 0e1h,0deh,0ffh,0ffh,005h,000h,083h,087h,0dfh,07fh,005h,000h,002h,080h,081h,0e0h	; 63b6  ................
	defb 006h,000h,082h,081h,0c3h,000h	; 63c6

; ----------------------------------------------------------------------
; DATOS oponente_1_colores: Segundo de la tabla de colores: el color de TAO
;   0x63cc..0x6468  (156 bytes)
DATA_oponente_1_colores:
	defb 02ah,0b0h,006h,0d0h,081h,0b0h,006h,0bdh,081h,00dh,00eh,0d0h,002h,0f0h,00eh,0d0h	; 63cc  *...............
	defb 002h,0f0h,02ah,0b0h,006h,0d0h,002h,0b0h,005h,0bdh,082h,00dh,0b0h,007h,0d0h,007h	; 63dc  ..*.............
	defb 0b0h,081h,0d0h,006h,0b0h,002h,0bdh,00fh,0b0h,007h,0d0h,002h,0f0h,002h,0bdh,004h	; 63ec  ................
	defb 00dh,002h,0f0h,004h,0bdh,002h,00dh,002h,0f0h,006h,0d0h,002h,0f0h,008h,0b0h,006h	; 63fc  ................
	defb 0d0h,002h,0f0h,081h,0dbh,005h,0d0h,082h,0dfh,00fh,006h,0bdh,002h,0d0h,010h,0b0h	; 640c  ................
	defb 004h,0d0h,002h,0dfh,002h,0d0h,002h,0b0h,006h,0d0h,003h,0b0h,005h,0bdh,010h,0b0h	; 641c  ................
	defb 008h,0d0h,002h,0bdh,006h,0d0h,002h,0b0h,004h,0bdh,002h,00dh,008h,0d0h,01ah,0b0h	; 642c  ................
	defb 006h,0d0h,081h,0b0h,007h,0bdh,00ch,0d0h,004h,0f0h,004h,0d0h,02ch,0b0h,007h,0bdh	; 643c  ............,...
	defb 082h,00dh,0b0h,007h,0d0h,002h,0b0h,006h,0d0h,081h,0b0h,015h,0d0h,002h,0f0h,004h	; 644c  ................
	defb 0d0h,00ch,0f0h,008h,0d0h,008h,0b0h,008h,0bdh,008h,0d0h,000h	; 645c  ............

; ----------------------------------------------------------------------
; DATOS oponente_2_patrones: Tercero de la tabla de patrones: la figura de
;   CHEN
;   0x6468..0x6646  (478 bytes)
DATA_oponente_2_patrones:
	defb 005h,000h,003h,0e0h,08dh,00fh,01fh,00fh,03fh,01bh,01bh,033h,007h,0c0h,0e0h,0f0h	; 6468  ........?..3....
	defb 0f0h,0fbh,003h,0ffh,002h,070h,081h,078h,004h,0f8h,08ah,0f0h,000h,003h,007h,01fh	; 6478  .....p.x........
	defb 0ffh,0ffh,0e0h,000h,080h,003h,0c0h,002h,080h,002h,0c0h,084h,07fh,00fh,007h,001h	; 6488  ................
	defb 004h,000h,081h,0e0h,007h,0c0h,004h,000h,087h,001h,003h,007h,007h,01fh,007h,078h	; 6498  ...............x
	defb 007h,0ffh,081h,000h,005h,0ffh,088h,0c0h,000h,0e0h,0f8h,0fch,0feh,0ffh,0ffh,004h	; 64a8  ................
	defb 007h,089h,003h,001h,007h,01fh,0ffh,0fch,0f8h,0f0h,0f0h,003h,0c0h,082h,00fh,001h	; 64b8  ................
	defb 006h,000h,003h,0ffh,088h,0feh,07ch,038h,07ch,07fh,0ffh,0ffh,000h,004h,0ffh,085h	; 64c8  ......|8|.......
	defb 0fdh,080h,080h,000h,0c0h,004h,0e0h,094h,0ffh,07fh,03fh,01fh,00fh,007h,007h,01fh	; 64d8  ..........?.....
	defb 083h,0bfh,0bfh,0dfh,0dfh,0deh,0dch,0dfh,0e0h,0c0h,0c0h,080h,004h,000h,002h,00eh	; 64e8  ................
	defb 08fh,01eh,07eh,0fch,0fch,0f8h,0f0h,000h,003h,007h,01fh,0ffh,0ffh,0e0h,00fh,080h	; 64f8  ..~.............
	defb 003h,0c0h,002h,080h,082h,0c0h,040h,005h,01fh,08bh,00fh,007h,003h,0bfh,0cfh,0f0h	; 6508  ......@.........
	defb 0ffh,0ffh,07fh,0bfh,0cfh,003h,003h,082h,007h,00eh,008h,000h,08bh,0f0h,0f8h,03fh	; 6518  ...............?
	defb 0c0h,0e0h,0f0h,0f0h,0f8h,0f8h,0f3h,0e7h,006h,000h,087h,080h,0c0h,03fh,03fh,01fh	; 6528  .............??.
	defb 00fh,003h,003h,000h,081h,0f8h,005h,0ffh,092h,03fh,01fh,01fh,033h,02ch,02fh,02fh	; 6538  .........?..3,//
	defb 0b0h,0bfh,0dfh,0efh,0dfh,03fh,0ffh,0ffh,0f9h,007h,0ffh,005h,0e0h,002h,0c0h,083h	; 6548  .....?..........
	defb 080h,007h,001h,006h,000h,084h,0efh,0f1h,07eh,03fh,004h,07fh,083h,0ffh,0f3h,003h	; 6558  ........~?......
	defb 003h,0ffh,08ch,0feh,0f8h,03fh,01fh,00fh,007h,001h,000h,000h,001h,0f0h,0f8h,003h	; 6568  .....?..........
	defb 0fch,083h,038h,07ch,0fch,003h,000h,0a5h,01fh,0ffh,0ffh,0e3h,000h,00fh,01fh,00fh	; 6578  ..8|............
	defb 03dh,0ddh,0ddh,0bbh,0c3h,0c0h,0e0h,0f0h,0f0h,0f8h,0fch,0feh,083h,01fh,007h,038h	; 6588  =..............8
	defb 03fh,03fh,00fh,03fh,03fh,0c8h,07ch,0fch,0fch,0f8h,0e0h,000h,000h,003h,080h,005h	; 6598  ??.??.|.........
	defb 0c0h,093h,001h,007h,03fh,0ffh,0ffh,0e0h,000h,000h,05fh,047h,0b8h,0bfh,0bfh,08fh	; 65a8  ....?....._G....
	defb 03fh,03fh,0ffh,0ffh,000h,003h,0ffh,09ah,0feh,0fdh,003h,01fh,00fh,007h,001h,000h	; 65b8  ??..............
	defb 000h,001h,000h,000h,001h,0e3h,0ffh,0ffh,03fh,00fh,01fh,047h,0b8h,0bfh,0bfh,08fh	; 65c8  ........?..G....
	defb 03fh,03fh,003h,01fh,08ah,01dh,01eh,00fh,007h,01fh,0dfh,0e7h,0f8h,0ffh,0ffh,003h	; 65d8  ??..............
	defb 07fh,088h,0c0h,000h,0c0h,09ch,0beh,05fh,0deh,0fch,004h,000h,094h,080h,0c0h,0c0h	; 65e8  ......._........
	defb 080h,000h,01ch,01fh,01fh,007h,001h,000h,000h,017h,00fh,0bfh,0ffh,0ffh,0feh,0c0h	; 65f8  ................
	defb 0c0h,004h,03fh,081h,07fh,003h,0ffh,083h,0c0h,000h,0c0h,003h,0e0h,002h,0f0h,006h	; 6608  ..?.............
	defb 000h,08ah,0feh,03eh,03ch,07eh,0ffh,0ffh,0e1h,0deh,0ffh,0ffh,006h,000h,082h,081h	; 6618  ...><~..........
	defb 0c3h,005h,0ffh,002h,07fh,081h,01fh,005h,000h,083h,087h,0dfh,07fh,003h,0c0h,081h	; 6628  ................
	defb 080h,009h,000h,083h,033h,0cch,033h,005h,000h,083h,03ch,0fch,03ch,000h	; 6638  ....3.3...<.<.

; ----------------------------------------------------------------------
; DATOS oponente_2_colores: Tercero de la tabla de colores: el color de CHEN
;   0x6646..0x66cf  (137 bytes)
DATA_oponente_2_colores:
	defb 028h,0b0h,005h,0bch,003h,00ch,008h,0bch,004h,0b0h,02ah,0c0h,002h,0f0h,006h,0c0h	; 6646  (.........*.....
	defb 002h,0f0h,00eh,0c0h,002h,0f0h,016h,0c0h,002h,0f0h,006h,0c0h,002h,0f0h,008h,0c0h	; 6656  ................
	defb 00fh,0b0h,081h,0c0h,005h,0bch,003h,00ch,011h,0c0h,00eh,0f0h,081h,0c0h,006h,0b0h	; 6666  ................
	defb 002h,0bch,008h,0b0h,010h,0c0h,005h,0b0h,003h,0c0h,006h,0b0h,002h,0c0h,006h,0b0h	; 6676  ................
	defb 021h,0c0h,081h,0f0h,006h,0c0h,002h,0f0h,017h,0b0h,081h,0bch,006h,0b0h,002h,0c0h	; 6686  !...............
	defb 008h,0bch,008h,0c0h,00eh,0b0h,011h,0c0h,081h,0f0h,007h,0b0h,081h,0c0h,006h,0b0h	; 6696  ................
	defb 008h,0c0h,002h,0f0h,006h,0c0h,002h,0cfh,007h,0c0h,081h,0cfh,008h,0f0h,00eh,0b0h	; 66a6  ................
	defb 002h,00ch,008h,0cbh,008h,0c0h,008h,0f0h,010h,0c0h,008h,0cbh,008h,0b0h,081h,0c0h	; 66b6  ................
	defb 00dh,0f0h,002h,0e0h,006h,0f0h,002h,0e0h,000h	; 66c6  .........

; ----------------------------------------------------------------------
; DATOS oponente_3_patrones: Cuarto de la tabla de patrones: la figura de LANG
;   0x66cf..0x684d  (382 bytes)
DATA_oponente_3_patrones:
	defb 002h,000h,090h,003h,004h,00dh,00ch,007h,000h,07eh,0ffh,0e7h,000h,048h,000h,030h	; 66cf  .........~...H.0
	defb 081h,001h,003h,004h,007h,086h,003h,000h,0ffh,0ffh,0dbh,0dbh,003h,0f9h,085h,0dbh	; 66df  ................
	defb 0f0h,0f8h,0feh,0cfh,003h,03fh,08eh,0ceh,001h,001h,000h,003h,007h,00fh,01fh,01fh	; 66ef  .....?..........
	defb 0dbh,0ffh,0ffh,07fh,080h,003h,0ffh,002h,0e0h,090h,0c0h,038h,0fch,0feh,0ffh,0ffh	; 66ff  ...........8....
	defb 03fh,03fh,07fh,07eh,07ch,07ch,078h,0f8h,0e1h,080h,006h,000h,08ah,0ffh,07fh,01fh	; 670f  ??.~||x.........
	defb 00fh,007h,007h,003h,003h,080h,080h,005h,0c0h,081h,0e0h,003h,000h,082h,007h,003h	; 671f  ................
	defb 003h,001h,002h,000h,08ah,003h,084h,0cdh,0cch,0e7h,0f0h,0ffh,07fh,03fh,00fh,003h	; 672f  .............?..
	defb 003h,099h,001h,07eh,0ffh,0e7h,000h,048h,000h,030h,081h,01eh,03ch,0fch,078h,0f8h	; 673f  ...~...H.0..<.x.
	defb 0f0h,0f8h,0fch,001h,003h,007h,00fh,01fh,03fh,07eh,07eh,006h,000h,002h,00eh,006h	; 674f  ........?~~.....
	defb 000h,002h,001h,002h,01fh,083h,03dh,07dh,07fh,003h,0ffh,002h,07eh,092h,0feh,0eeh	; 675f  ......=}....~...
	defb 0eeh,0beh,0beh,0fdh,0fch,0fch,0f8h,0f8h,0f0h,0f0h,0e0h,0e0h,003h,003h,007h,007h	; 676f  ................
	defb 004h,000h,083h,0e1h,0c0h,080h,005h,000h,08bh,0fbh,0e7h,01fh,07fh,07fh,07eh,07eh	; 677f  ..............~~
	defb 07ch,0c0h,0c0h,080h,005h,000h,090h,0fch,0f8h,0f8h,0f0h,0f0h,0e0h,0e0h,0c0h,01ch	; 678f  |...............
	defb 01ch,03bh,07ch,079h,078h,07ch,07fh,008h,000h,003h,03fh,081h,003h,004h,000h,002h	; 679f  ..|yx|....?.....
	defb 0ffh,002h,0fdh,088h,03fh,01fh,00fh,003h,0fch,0fch,0f0h,0c0h,004h,000h,002h,0ffh	; 67af  ....?...........
	defb 002h,0bfh,08fh,0ffh,0feh,0f8h,0e0h,00eh,00eh,0ceh,02eh,0beh,03eh,0fch,0fch,0f8h	; 67bf  ............>...
	defb 0f0h,0f0h,004h,0e0h,081h,0cfh,006h,000h,087h,007h,00fh,000h,001h,003h,00fh,03fh	; 67cf  ...............?
	defb 004h,0ffh,082h,07eh,081h,003h,0ffh,082h,0f8h,0c0h,003h,0ffh,082h,0f7h,0efh,003h	; 67df  ...~............
	defb 00fh,081h,080h,003h,0c0h,002h,080h,0ach,000h,080h,000h,000h,003h,004h,00dh,00ch	; 67ef  ................
	defb 007h,0efh,003h,007h,00bh,00ch,01fh,0fch,0e3h,0c3h,0efh,0f7h,0fbh,0fdh,07dh,0feh	; 67ff  ..............}.
	defb 0feh,0fch,083h,0ffh,0feh,07dh,083h,0ffh,0f7h,0e1h,0c0h,0c0h,000h,000h,080h,0e0h	; 680f  .....}..........
	defb 0fch,0fch,001h,001h,004h,000h,002h,001h,002h,0e0h,082h,0c0h,020h,004h,0e0h,004h	; 681f  ............ ...
	defb 003h,081h,001h,003h,000h,082h,0f7h,0efh,003h,0dfh,088h,0e7h,078h,0f9h,0e0h,0e0h	; 682f  ............x...
	defb 0c0h,080h,0e0h,003h,0f0h,002h,0ffh,002h,0dbh,003h,0ffh,081h,0dbh,000h	; 683f  ..............

; ----------------------------------------------------------------------
; DATOS oponente_3_colores: Cuarto de la tabla de colores: el color de LANG
;   0x684d..0x68aa  (93 bytes)
DATA_oponente_3_colores:
	defb 00ah,080h,005h,08bh,081h,00bh,00ch,080h,003h,08bh,005h,080h,003h,08bh,01fh,080h	; 684d  ................
	defb 002h,0f0h,00eh,080h,002h,0f0h,006h,080h,002h,0f0h,005h,0b0h,015h,080h,006h,08bh	; 685d  ................
	defb 008h,080h,003h,0f0h,005h,080h,008h,0b0h,022h,080h,006h,0b0h,01dh,080h,003h,0f0h	; 686d  ........".......
	defb 002h,0b0h,00eh,080h,002h,08bh,01eh,080h,002h,0b0h,00eh,080h,008h,0f0h,016h,080h	; 687d  ................
	defb 002h,0f0h,006h,080h,002h,0f0h,00eh,080h,002h,08fh,010h,080h,002h,0b0h,004h,080h	; 688d  ................
	defb 002h,08bh,01eh,080h,002h,0f0h,006h,080h,002h,0f0h,008h,080h,000h	; 689d  .............

; ----------------------------------------------------------------------
; DATOS oponente_4_patrones: Quinto de la tabla de patrones: la figura de WU
;   0x68aa..0x6a47  (413 bytes)
DATA_oponente_4_patrones:
	defb 090h,00fh,01fh,00fh,03dh,01eh,01dh,03fh,00fh,0c0h,0e0h,0f0h,0f0h,0f8h,0feh,0ffh	; 68aa  ....=..?........
	defb 0ffh,006h,000h,084h,080h,0c0h,007h,001h,006h,000h,088h,080h,0e3h,0f7h,0ffh,0ffh	; 68ba  ................
	defb 07fh,03eh,000h,006h,0ffh,002h,07fh,003h,0ffh,002h,0fbh,003h,0f7h,006h,0e0h,002h	; 68ca  .>..............
	defb 0c0h,003h,000h,082h,001h,007h,003h,00fh,002h,03fh,081h,07fh,00dh,0ffh,084h,080h	; 68da  .........?......
	defb 0c0h,0e0h,0e0h,003h,0f0h,081h,070h,004h,01fh,002h,007h,09ah,00fh,03eh,0ffh,0e0h	; 68ea  ......p......>..
	defb 0c0h,0c0h,000h,080h,080h,000h,0c0h,01fh,00fh,00fh,01fh,01fh,00fh,00fh,0f0h,0f0h	; 68fa  ................
	defb 0e0h,0e0h,0c0h,0c0h,080h,0e0h,004h,000h,081h,001h,005h,003h,081h,001h,005h,000h	; 690a  ................
	defb 090h,0ffh,0fch,0feh,0ffh,07fh,01eh,03eh,078h,0c0h,0e0h,0f6h,0f7h,0f9h,0feh,0ffh	; 691a  .......>x.......
	defb 0ffh,004h,000h,085h,040h,070h,0f8h,0fch,07fh,005h,0ffh,002h,07fh,003h,0fch,08bh	; 692a  ....@p..........
	defb 0f8h,0e0h,0e0h,0c0h,0c0h,07fh,01fh,00eh,00fh,007h,003h,003h,000h,087h,0f8h,07ch	; 693a  ...............|
	defb 03ch,01fh,01fh,00fh,007h,004h,000h,088h,080h,0e0h,0f0h,0f8h,007h,003h,003h,001h	; 694a  <...............
	defb 004h,000h,081h,0fch,004h,0ffh,093h,07fh,03fh,00fh,01fh,023h,05ch,0d7h,0ebh,0fch	; 695a  ........?..#\...
	defb 07fh,03fh,0ffh,0dfh,03fh,0ffh,0ffh,0f3h,00fh,0ffh,008h,080h,082h,003h,001h,006h	; 696a  .?..?...........
	defb 000h,083h,0f0h,0feh,0ffh,004h,07fh,083h,03fh,0ffh,0fch,004h,0ffh,092h,0feh,0f8h	; 697a  ........?.......
	defb 03fh,01fh,00fh,007h,003h,001h,000h,001h,0f0h,0f8h,0fch,0feh,0feh,0f8h,07ch,0fch	; 698a  ?.............|.
	defb 005h,000h,08dh,007h,01fh,0ffh,00fh,01fh,00fh,03dh,01eh,0ddh,0bfh,0cfh,0ffh,0e1h	; 699a  .........=......
	defb 006h,000h,090h,0ffh,0e7h,058h,05fh,06fh,073h,07ch,07fh,000h,01fh,00fh,007h,001h	; 69aa  .....X_os|......
	defb 000h,000h,001h,006h,000h,087h,007h,01fh,0ffh,0e1h,000h,000h,00fh,003h,0ffh,002h	; 69ba  ................
	defb 000h,086h,007h,01fh,03fh,038h,000h,000h,004h,0ffh,084h,0fch,0e0h,000h,000h,003h	; 69ca  ....?8..........
	defb 0ffh,081h,0c7h,004h,000h,085h,0c0h,0e0h,0ffh,0ffh,03fh,003h,07fh,003h,000h,089h	; 69da  ..........?.....
	defb 0c0h,0e0h,0e0h,060h,0c0h,0c0h,0e0h,0f0h,0feh,004h,0ffh,004h,000h,084h,0c0h,007h	; 69ea  ...`............
	defb 007h,00fh,004h,000h,087h,001h,0e7h,0fbh,0ffh,000h,000h,01ch,004h,0fch,091h,0fdh	; 69fa  ................
	defb 000h,070h,0e8h,0d0h,0a0h,0c0h,080h,000h,0ffh,0e7h,018h,01fh,00fh,003h,004h,003h	; 6a0a  .p..............
	defb 007h,00fh,081h,007h,006h,0ffh,082h,0f8h,0c0h,003h,0fdh,082h,0f2h,0c8h,009h,000h	; 6a1a  ................
	defb 083h,0fch,03ch,07eh,003h,0ffh,084h,0e1h,0deh,0ffh,0ffh,006h,000h,082h,081h,0c3h	; 6a2a  ..<~............
	defb 005h,000h,083h,087h,0dfh,07fh,005h,0ffh,002h,07fh,081h,01fh,000h	; 6a3a  .............

; ----------------------------------------------------------------------
; DATOS oponente_4_colores: Quinto de la tabla de colores: el color de WU
;   0x6a47..0x6ab0  (105 bytes)
DATA_oponente_4_colores:
	defb 040h,060h,008h,0e0h,081h,060h,007h,0e0h,081h,060h,007h,0e0h,081h,060h,00bh,0e0h	; 6a47  @`...`...`...`..
	defb 004h,060h,005h,0e0h,003h,060h,006h,0e0h,002h,060h,006h,0e0h,002h,060h,015h,0e0h	; 6a57  .`...`...`...`..
	defb 023h,060h,002h,0e0h,00ah,060h,01ch,0e0h,006h,060h,002h,06eh,010h,060h,008h,0e0h	; 6a67  #`...`...`.n.`..
	defb 002h,0e6h,006h,0e0h,002h,06eh,00dh,0e0h,081h,060h,006h,0e0h,022h,060h,007h,0e0h	; 6a77  .....n...`.."`..
	defb 081h,060h,008h,0e0h,002h,060h,006h,0e0h,008h,060h,010h,0e0h,002h,0e6h,006h,0e0h	; 6a87  .`...`...`......
	defb 015h,060h,003h,0e6h,00bh,0e0h,004h,0e6h,081h,0e0h,010h,060h,008h,0e6h,010h,0e0h	; 6a97  .`.........`....
	defb 008h,060h,010h,0e0h,008h,060h,008h,0e6h,000h	; 6aa7  .`...`...

; ======================================================================
; CODIGO 0x6ab0..0x6aed  (61 bytes)
; ======================================================================


el_paso_del_oponente:		; Dos cuentas atras por delante de todo: 0xE129 primero y 0xE132 despues. Mientras alguna corra, el oponente va a 0x746B con 0xE169 en uno y el lado que digan 0xE185 o 0xE133. Solo cuando las dos se agotan se despacha el movimiento de verdad
	ld hl,0e129h		;6ab0   ; HL = 0xE129, la primera cuenta
	ld a,(hl)			;6ab3
	and a			;6ab4
	jr z,L_6AC4		;6ab5
	xor a			;6ab7
	ld (0e1b8h),a		;6ab8   ; 0xE1B8, borrado
	ld a,(0e185h)		;6abb
	and 001h		;6abe
	xor 001h		;6ac0
	jr L_6ACE		;6ac2
L_6AC4:
	ld hl,0e132h		;6ac4
	ld a,(hl)			;6ac7
	and a			;6ac8
	jr z,despacha_el_movimiento		;6ac9
	ld a,(0e133h)		;6acb
L_6ACE:
	dec (hl)			;6ace
	ld c,000h		;6acf
	and a			;6ad1
	jr z,L_6AD5		;6ad2
	inc c			;6ad4
L_6AD5:
	ld a,001h		;6ad5
	ld (0e169h),a		;6ad7
la_segunda_cuenta_si_no:		; Dentro de la_segunda_cuenta
	jp con_la_pose_dos		;6ada
despacha_el_movimiento:		; Con 0xE058 puesto se va a 0x794E; si no, reparte por la tabla de 0x6AED segun el oponente de 0xE054
	ld a,(0e058h)		;6add   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | 0xE058 decide
	and a			;6ae0
	jp nz,un_cuadro_de_bonus		;6ae1
	ld a,(0e054h)		;6ae4   ; el oponente de turno
	ld hl,06aedh		;6ae7
	call despacha_por_la_tabla_de_al_lado		;6aea   ; y a su rutina

; ----------------------------------------------------------------------
; DATOS tabla_de_saltos_6aed: Tabla de saltos de la despachadora 0x4037 tras
;   el call de 0x6AEA: 5 punteros a rutinas (0x6C29, 0x6E12, 0x6FA3, 0x72B1,
;   0x76DF)
;   0x6aed..0x6af7  (10 bytes)
DATA_tabla_de_saltos_6aed:
	defb 029h,06ch,012h,06eh,0a3h,06fh,0b1h,072h,0dfh,076h	; 6aed  )l.n.o.r.v

; ======================================================================
; CODIGO 0x6af7..0x6bb7  (192 bytes)
; ======================================================================


escribe_el_nombre_del_oponente:		; Con 0xE058 a cero, saca de la tabla de 0x6BC1 los cuatro tiles del nombre y los pone en la VRAM 0x386A; con 0xE058 puesto, escribe en la 0x386A lo que traiga 0x6BFF
	ld a,(0e058h)		;6af7   ; 0xE058 decide
	and a			;6afa
	jr z,escribe_el_nombre_del_oponente_si_no		;6afb
	ld hl,0386ah		;6afd   ; HL = VRAM 0x386A, fila 3 columna 10
	jp escribe_bonus_stage_donde_diga_hl		;6b00
escribe_el_nombre_del_oponente_si_no:		; Dentro de escribe_el_nombre_del_oponente
	ld hl,06bc1h		;6b03   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | la tabla de los cinco nombres
	ld a,(0e054h)		;6b06   ; por el oponente de turno
	call L_6BF1		;6b09
acerca_el_reloj_a_su_tope:		; 0xE130 no puede pasar de 0x24; luego se compara con 0xE116 y se le acerca
	ld a,(0e058h)		;6b0c   ; con 0xE058 puesto no se toca
	and a			;6b0f
	ret nz			;6b10
	ld hl,0e116h		;6b11   ; HL = 0xE116
	ld de,0e130h		;6b14   ; DE = 0xE130
	ld a,(de)			;6b17
	cp 024h		;6b18   ; el tope es 0x24
	jr c,acerca_una_unidad		;6b1a
	ld a,024h		;6b1c   ; y ahi se queda
	ld (de),a			;6b1e
acerca_una_unidad:		; Si la pintada pasa de la de verdad, se le baja una; luego se redibuja la mitad del jugador desde la VRAM 0x386D
	cp (hl)			;6b1f   ; contra la energia de verdad
	jr c,la_mitad_del_oponente		;6b20
	jr z,acerca_una_unidad_si_no		;6b22
	dec a			;6b24   ; una unidad menos
	ld (de),a			;6b25
acerca_una_unidad_si_no:		; Dentro de acerca_una_unidad
	ld hl,0386dh		;6b26   ; HL = VRAM 0x386D, donde empieza su mitad
	ld b,001h		;6b29   ; B = 1: la mitad del jugador
	call dibuja_media_barra		;6b2b
la_mitad_del_oponente:		; Lo mismo con 0xE117 y 0xE131, y se dibuja desde la VRAM 0x3872
	ld hl,0e117h		;6b2e   ; HL = 0xE117, su energia
	ld de,0e131h		;6b31   ; DE = 0xE131, la pintada
	ld a,(de)			;6b34
	cp 024h		;6b35   ; el mismo tope, 0x24
	jr c,la_mitad_del_oponente_si_no		;6b37
	ld a,024h		;6b39
	ld (de),a			;6b3b
la_mitad_del_oponente_si_no:		; Dentro de la_mitad_del_oponente
	cp (hl)			;6b3c
	ret c			;6b3d
	jr z,la_mitad_del_oponente_si_no_2		;6b3e
	dec a			;6b40   ; una unidad menos
	ld (de),a			;6b41
la_mitad_del_oponente_si_no_2:		; Dentro de la_mitad_del_oponente
	ld b,000h		;6b42   ; B = 0: la mitad del oponente
	ld hl,03872h		;6b44   ; HL = VRAM 0x3872
dibuja_media_barra:		; Elige la tira de tiles -la de 0x6BBC de 0x10 para arriba y la de 0x6BB7 por debajo- y, si es la mitad del jugador y 0xE128 esta sin levantar, avisa con la melodia 3 de que le queda poca
	push af			;6b47
	cp 010h		;6b48   ; por debajo de 0x10 queda poca
	ld de,06bbch		;6b4a   ; DE = 0x6BBC, la tira normal
	jr nc,dibuja_media_barra_por_aqui		;6b4d   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld de,06bb7h		;6b4f   ; DE = 0x6BB7, la de aviso
	bit 0,b		;6b52   ; solo la mitad del jugador avisa
	jr z,dibuja_media_barra_por_aqui		;6b54
	ld a,(0e128h)		;6b56   ; y solo una vez
	and a			;6b59
	jr nz,dibuja_media_barra_por_aqui		;6b5a
	ld a,003h		;6b5c   ; A = 3, la melodia del aviso
	call 0c829h		;6b5e   ; DISCO: al gancho (suena) en vez de `call pon_la_melodia`
	ld a,001h		;6b61
	ld (0e128h),a		;6b63   ; el aviso, levantado
dibuja_media_barra_por_aqui:		; Dentro de dibuja_media_barra
	pop af			;6b66
	ld c,000h		;6b67
cuenta_los_tiles_enteros:		; Divide entre cuatro restando: C se queda con los tiles llenos y A con el resto, de 0 a 3
	cp 004h		;6b69   ; por debajo de cuatro ya no hay tile entero
	jr c,rellena_los_tiles_llenos		;6b6b
	sub 004h		;6b6d   ; cuatro menos...
	inc c			;6b6f   ; ...y un tile mas
	jr cuenta_los_tiles_enteros		;6b70
rellena_los_tiles_llenos:		; Con al menos un tile entero, un FILVRM de C posiciones con el tile que traiga la tira. La mitad del jugador se dibuja hacia atras: la posicion se corre restando C
	push bc			;6b72
	ld b,a			;6b73
	ld a,c			;6b74
	and a			;6b75   ; sin tiles enteros no hay relleno
	ld a,b			;6b76
	pop bc			;6b77
	jr z,y_el_tile_de_resto		;6b78
	push hl			;6b7a
	push af			;6b7b
	push bc			;6b7c
	ld a,(de)			;6b7d   ; el tile de la tira
	bit 0,b		;6b7e   ; la mitad del jugador va al reves
	jr z,rellena_los_tiles_llenos_si_no		;6b80
	push af			;6b82
	ld a,l			;6b83
	sub c			;6b84   ; la posicion, corrida hacia atras
	inc a			;6b85
	ld l,a			;6b86
	pop af			;6b87
rellena_los_tiles_llenos_si_no:		; Dentro de rellena_los_tiles_llenos
	ld b,000h		;6b88   ; C tiles
	call 00056h		;6b8a   ; BIOS FILVRM - Fills VRAM with value | rellenados de una vez
	pop bc			;6b8d
	pop af			;6b8e
	pop hl			;6b8f
y_el_tile_de_resto:		; Con el resto a cero se usa el cuarto de la tira; luego se avanza y, con nueve tiles ya puestos, se acabo
	and a			;6b90
	jr nz,y_el_tile_de_resto_si_no		;6b91   ; con resto, el que toque
	ld a,004h		;6b93   ; y sin resto, cuatro mas alla
y_el_tile_de_resto_si_no:		; Dentro de y_el_tile_de_resto
	call suma_a_de		;6b95   ; la tira avanza
	ld a,c			;6b98
	cp 009h		;6b99   ; nueve tiles es media barra entera
	ret z			;6b9b
	and a			;6b9c
	jr z,escribe_el_tile_de_la_barra		;6b9d
	bit 0,b		;6b9f
	jr z,corre_la_posicion		;6ba1
	push af			;6ba3
	ld a,l			;6ba4
	sub c			;6ba5
	ld l,a			;6ba6
	pop af			;6ba7
	jr escribe_el_tile_de_la_barra		;6ba8
corre_la_posicion:		; Le suma a HL lo que traiga A
	call suma_a_hl		;6baa   ; la posicion, corrida
escribe_el_tile_de_la_barra:		; El tile de la tira, y si es la mitad del jugador se le suma 0x78 para usar el gemelo, el que mira al otro lado. Es el mismo 0x78 del descompresor de poses
	ld a,(de)			;6bad   ; el tile de la tira
	bit 0,b		;6bae   ; la mitad del jugador...
	jr z,escribe_el_tile_de_la_barra_si_no		;6bb0
	add a,078h		;6bb2   ; ...usa el tile gemelo, 0x78 mas alla
escribe_el_tile_de_la_barra_si_no:		; Dentro de escribe_el_tile_de_la_barra
	jp 0004dh		;6bb4   ; BIOS WRTVRM - Writes data in VRAM | y a la VRAM

; ----------------------------------------------------------------------
; DATOS cinco_tiles_a: Cinco tiles -0x67, 0x64, 0x65, 0x66 y 0x63- que 0x6BAD
;   del cartucho copia a la VRAM. No son letras: caen fuera del alfabeto
;   0x6bb7..0x6bbc  (5 bytes)
DATA_cinco_tiles_a:
	defb 067h,064h,065h,066h,063h	; 6bb7

; ----------------------------------------------------------------------
; DATOS cinco_tiles_b: Los otros cinco -0x6b, 0x68, 0x69, 0x6a y 0x63- que
;   carga 0x6B4A. Comparten el ultimo con los de arriba
;   0x6bbc..0x6bc1  (5 bytes)
DATA_cinco_tiles_b:
	defb 06bh,068h,069h,06ah,063h	; 6bbc

; ----------------------------------------------------------------------
; DATOS tabla_de_los_cinco_nombres: Cinco punteros (0x6BCB-0x6BDB, de 4 en 4):
;   los nombres de los oponentes, por 0xE054 (0x6B03)
;   0x6bc1..0x6bcb  (10 bytes)
DATA_tabla_de_los_cinco_nombres:
	defb 0cbh,06bh,0cfh,06bh,0d3h,06bh,0d7h,06bh,0dbh,06bh	; 6bc1  .k.k.k.k.k

; ----------------------------------------------------------------------
; DATOS los_nombres_de_los_cinco: LOS NOMBRES DE LOS OPONENTES, cuatro tiles
;   cada uno y sin direccion delante porque van a la VRAM con LDIRVM y no por
;   el interprete de listas: WANG, " TAO", CHEN, LANG y "  WU". Los que no
;   llegan a cuatro letras van alineados a la derecha con tiles vacios
;   0x6bcb..0x6bdf  (20 bytes)
DATA_los_nombres_de_los_cinco:
	defb 037h,021h,02eh,027h	; 6bcb
	defb 000h,034h,021h,02fh	; 6bcf
	defb 023h,028h,025h,02eh	; 6bd3
	defb 02ch,021h,02eh,027h	; 6bd7
	defb 000h,000h,037h,035h	; 6bdb

; ======================================================================
; CODIGO 0x6bdf..0x6c08  (41 bytes)
; ======================================================================


escribe_stage_y_el_numero:		; STAGE en la VRAM 0x38EB y las dos cifras de la fase en la 0x38F1
	ld hl,038ebh		;6bdf   ; HL = VRAM 0x38EB
	ld de,06c0eh		;6be2   ; DE = 0x6C0E, los cinco tiles de STAGE
	ld bc,00005h		;6be5   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | cinco
	call copia_a_vram		;6be8
	ld hl,038f1h		;6beb   ; y las dos cifras al lado
	jp dos_cifras_sin_tapar		;6bee
L_6BF1:
	call indexa_una_tabla_de_punteros		;6bf1
	ld hl,03897h		;6bf4
	ld bc,00004h		;6bf7
	jr L_6C05		;6bfa
escribe_bonus_stage:		; BONUS STAGE, once tiles, en la VRAM 0x38EA
	ld hl,038eah		;6bfc   ; HL = VRAM 0x38EA
escribe_bonus_stage_donde_diga_hl:		; La otra entrada, con el sitio ya puesto
	ld de,06c08h		;6bff   ; DE = 0x6C08, los once tiles
	ld bc,0000bh		;6c02   ; DISCO: al gancho en vez de el cartucho | once
L_6C05:
	jp copia_a_vram		;6c05

; ----------------------------------------------------------------------
; DATOS texto_bonus_stage: BONUS STAGE, once tiles que 0x6C63 del cartucho
;   copia con BC = 0x0b
;   0x6c08..0x6c13  (11 bytes)
DATA_texto_bonus_stage:
	defb 022h,02fh,02eh,035h,033h,000h,033h,034h,021h,027h,025h	; 6c08  "/.53.34!'%

; ======================================================================
; CODIGO 0x6c13..0x6c39  (38 bytes)
; ======================================================================


le_quita_energia_al_oponente:		; Cuatro unidades de 0xE117
	ld a,(0e165h)		;6c13   ; el golpe que ha sido
	ld b,004h		;6c16   ; cuatro unidades
	ld hl,0e117h		;6c18   ; HL = 0xE117, la energia del oponente
	jr resta_sin_pasarse_de_cero		;6c1b
le_quita_energia_al_jugador:		; Las mismas cuatro, pero de 0xE116
	ld b,004h		;6c1d   ; cuatro unidades
	ld hl,0e116h		;6c1f   ; HL = 0xE116, la del jugador
resta_sin_pasarse_de_cero:		; Resta B y, si se pasa, deja cero
	ld a,(hl)			;6c22   ; la energia de ahora
	sub b			;6c23   ; menos las unidades
	jr nc,resta_sin_pasarse_de_cero_si_no		;6c24
	xor a			;6c26
resta_sin_pasarse_de_cero_si_no:		; Dentro de resta_sin_pasarse_de_cero
	ld (hl),a			;6c27
	ret			;6c28
el_cuadro_del_primer_oponente:		; Con 0xE16B a cero se acerca; si no, monta la pose de 0x6DF4 y recoloca
	ld a,(0e16bh)		;6c29   ; el plazo del movimiento
	and a			;6c2c
	jp z,mira_donde_esta		;6c2d   ; a cero, a acercarse
	ld hl,06df4h		;6c30   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | HL = 0x6DF4, su pose
	call L_548E		;6c33
	jp borra_y_recoloca_al_oponente		;6c36

; ----------------------------------------------------------------------
; DATOS despacho_escenario_0: Siete punteros a rutina. El primero y el quinto
;   -0x733C y 0x7448- son comunes a los cinco escenarios. Los 7 punteros:
;   0x733C 0x6CBB del cartucho 0x6CBB del cartucho 0x6CB8 del cartucho 0x7448
;   0x740B 0x740B (con 7 bytes distintos del cartucho)
;   0x6c39..0x6c47  (14 bytes)
DATA_despacho_escenario_0:
	defb 03ch,073h,054h,06ch,054h,06ch,051h,06ch,00bh,074h,048h,074h,048h,074h	; 6c39  <sTlTlQl.tHtHt	DISCO: datos distintos del cartucho (desde 0x6C3B, 6 bytes)

; ======================================================================
; CODIGO 0x6c47..0x6c5a  (19 bytes)
; ======================================================================


el_cuadro_del_primer_oponente_otra_vuelta:		; Dentro de el_cuadro_del_primer_oponente
	ld a,(0e003h)		;6c47
	and 03eh		;6c4a
	ret nz			;6c4c
	pop hl			;6c4d
	jp el_otro_paso_de_todos		;6c4e
el_cuadro_del_primer_oponente_si_no:		; Dentro de el_cuadro_del_primer_oponente
	call el_cuadro_del_primer_oponente_otra_vuelta		;6c51   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
el_cuadro_del_primer_oponente_si_no_2:		; Dentro de el_cuadro_del_primer_oponente
	call que_golpe_cuenta		;6c54
	call despacha_por_la_tabla_de_al_lado		;6c57

; ----------------------------------------------------------------------
; DATOS tabla_de_saltos_6c5a: Tabla de saltos de la despachadora 0x4037 tras
;   el call de 0x6C57: 6 punteros a rutinas (0x6C66, 0x6C85, 0x6C95, 0x6CA4,
;   0x6CB4, 0x6CA4)
;   0x6c5a..0x6c66  (12 bytes)
DATA_tabla_de_saltos_6c5a:
	defb 066h,06ch,085h,06ch,095h,06ch,0a4h,06ch,0b4h,06ch,0a4h,06ch	; 6c5a  fl.l.l.l.l.l	DISCO: datos distintos del cartucho (desde 0x6C5C, 10 bytes)

; ======================================================================
; CODIGO 0x6c66..0x6ce4  (126 bytes)
; ======================================================================


el_oponente_no_hace_nada:		; Baja 0xE169 y, cuando llega a cero, lo repone a 0x0a y sube 0xE168 dentro del tramo de 3 a 6
	ld hl,0e169h		;6c66   ; HL = 0xE169, la cuenta
	dec (hl)			;6c69   ; un cuadro menos
	ld a,(hl)			;6c6a
	and a			;6c6b
	ret nz			;6c6c
	ld a,00ah		;6c6d   ; y vuelta a empezar, 0x0a cuadros
	ld (0e169h),a		;6c6f
	ld hl,0e168h		;6c72   ; HL = 0xE168
	ld a,(hl)			;6c75
	inc a			;6c76   ; uno mas
	cp 003h		;6c77   ; por debajo de 3...
	jr c,el_oponente_no_hace_nada_si_no		;6c79
	cp 007h		;6c7b   ; ...o de 7...
	jr c,el_oponente_no_hace_nada_si_no_2		;6c7d
el_oponente_no_hace_nada_si_no:		; Dentro de el_oponente_no_hace_nada
	ld a,003h		;6c7f   ; ...se queda en 3
el_oponente_no_hace_nada_si_no_2:		; Dentro de el_oponente_no_hace_nada
	ld (hl),a			;6c81
	jp fija_el_movimiento_y_su_plazo		;6c82
caracter_a:		; Con el azar en 1 o 2 no hace nada, con el 3 va a 0x73C7 y con el 0 a 0x73B9
	call saca_un_numero_al_azar		;6c85   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | el azar, de 0 a 3
	dec a			;6c88   ; el 1...
	jr z,el_oponente_no_hace_nada		;6c89
	dec a			;6c8b   ; ...y el 2, quietos
	jr z,el_oponente_no_hace_nada		;6c8c
	dec a			;6c8e   ; el 3, a 0x73C7
	jp z,pide_el_movimiento_cinco		;6c8f
el_oponente_avisa:		; Un salto suelto a 0x73B9 al que se llama por su nombre
	jp pide_cuatro_cuadros_de_espera		;6c92   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | y a 0x73B9
caracter_b:		; El 1 y el 2 avisan, el 3 tambien y el 0 se queda quieto
	call saca_un_numero_al_azar		;6c95   ; el azar
	dec a			;6c98   ; el 1...
	jr z,el_oponente_avisa		;6c99
	dec a			;6c9b   ; ...y el 2, avisan
	jr z,el_oponente_avisa		;6c9c
	dec a			;6c9e   ; el 3, igual
	jp z,pide_cuatro_cuadros_de_espera		;6c9f
	jr el_oponente_no_hace_nada		;6ca2   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
caracter_c:		; El 1 quieto, el 2 avisa, el 3 va a 0x73C3 y el 0 quieto
	call saca_un_numero_al_azar		;6ca4   ; el azar
	dec a			;6ca7   ; el 1, quieto
	jr z,el_oponente_no_hace_nada		;6ca8
	dec a			;6caa   ; el 2, avisa
	jr z,el_oponente_avisa		;6cab
	dec a			;6cad   ; y el 3, a 0x73C3
	jp z,pide_el_movimiento_cuatro		;6cae
	jp el_oponente_no_hace_nada		;6cb1   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
caracter_d:		; El mas movido: el 1 avisa, el 2 va a 0x73BF, el 3 a 0x7345 y el 0 a 0x73C7
	call saca_un_numero_al_azar		;6cb4   ; el azar
	dec a			;6cb7   ; el 1, avisa
	jr z,el_oponente_avisa		;6cb8
	dec a			;6cba   ; el 2, a 0x73BF
	jp z,pide_el_movimiento_seis		;6cbb
	dec a			;6cbe   ; el 3, a 0x7345
	jp z,pide_nueve_cuadros_de_espera		;6cbf
	jp pide_el_movimiento_cinco		;6cc2   ; y el 0, a 0x73C7
saca_un_numero_al_azar:		; Corre el registro de diez bytes de 0xE135 dos posiciones y devuelve los dos bits bajos, o sea un numero de 0 a 3
	ld b,002h		;6cc5   ; dos vueltas
una_vuelta_del_registro:		; El bit de arriba sale por 0xE13E, se arrastra por los nueve de abajo y vuelve a entrar por arriba
	push bc			;6cc7
	ld hl,0e13eh		;6cc8   ; HL = 0xE13E, el byte alto
	ld a,(hl)			;6ccb
	srl a		;6ccc   ; su bit 0 al acarreo
	dec hl			;6cce
	ld b,009h		;6ccf   ; nueve bytes por debajo
una_vuelta_del_registro_otra_vuelta:		; Dentro de una_vuelta_del_registro
	rr (hl)		;6cd1   ; arrastrando el acarreo
	dec hl			;6cd3
	djnz una_vuelta_del_registro_otra_vuelta		;6cd4
	ld hl,0e13eh		;6cd6
	rr (hl)		;6cd9   ; y el ultimo bit vuelve a entrar por arriba
	pop bc			;6cdb
	djnz una_vuelta_del_registro		;6cdc
	ld a,(0e135h)		;6cde   ; los dos bits bajos...
	and 003h		;6ce1   ; ...que es el numero de 0 a 3
	ret			;6ce3

; ----------------------------------------------------------------------
; DATOS tabla_de_poses_oponente_0: Los 18 punteros que 0x5553 del cartucho
;   indexa por 0xE184 para el oponente 0. El primer destino es 0x6D08, que es
;   justo donde acaba la tabla (con sus punteros recolocados)
;   0x6ce4..0x6d08  (36 bytes)
DATA_tabla_de_poses_oponente_0:
	defb 037h,06dh,051h,06dh,008h,06dh,015h,06dh,096h,06dh,0b0h,06dh,037h,06dh,051h,06dh	; 6ce4  7mQm.m.m.m.m7mQm
	defb 076h,06dh,08fh,06dh,0b7h,06dh,0d0h,06dh,058h,06dh,06fh,06dh,0d7h,06dh,0edh,06dh	; 6cf4  vm.m.m.mXmom.m.m
	defb 01ch,06dh,030h,06dh	; 6d04

; ----------------------------------------------------------------------
; DATOS pose_oponente_0_6d6f: 13 bytes, largo. Indice 2 de la tabla de 0x6D4B
;   del cartucho
;   0x6d08..0x6d15  (13 bytes)
DATA_pose_oponente_0_6d6f:
	defb 0fah,0f9h,0f4h,008h,0feh,0ffh,005h,004h,000h,010h,0e3h,0ffh,011h	; 6d08  .............

; ----------------------------------------------------------------------
; DATOS pose_oponente_0_6d7c: 7 bytes, corto. Indice 3 de la tabla de 0x6D4B
;   del cartucho
;   0x6d15..0x6d1c  (7 bytes)
DATA_pose_oponente_0_6d7c:
	defb 0feh,0ffh,0f2h,006h,0feh,00dh,06dh	; 6d15

; ----------------------------------------------------------------------
; DATOS pose_oponente_0_6d83: 20 bytes, largo. Indice 16 de la tabla de 0x6D4B
;   del cartucho
;   0x6d1c..0x6d30  (20 bytes)
DATA_pose_oponente_0_6d83:
	defb 0f3h,0f1h,0f4h,006h,0fdh,0ffh,005h,004h,000h,010h,0e3h,0f7h,011h,000h,019h,01ah,020h,000h,0f3h,021h	; 6d1c  ................ ..!

; ----------------------------------------------------------------------
; DATOS pose_oponente_0_6d97: 7 bytes, corto. Indice 17 de la tabla de 0x6D4B
;   del cartucho
;   0x6d30..0x6d37  (7 bytes)
DATA_pose_oponente_0_6d97:
	defb 0feh,005h,000h,006h,0ffh,021h,06dh	; 6d30

; ----------------------------------------------------------------------
; DATOS pose_oponente_0_6d9e: 26 bytes, largo. Indice 0, 6 de la tabla de
;   0x6D4B del cartucho
;   0x6d37..0x6d51  (26 bytes)
DATA_pose_oponente_0_6d9e:
	defb 002h,001h,000h,000h,0ffh,000h,074h,004h,006h,000h,0f3h,011h,0e2h,024h,025h,016h,0f5h,026h,01ah,01bh,0e2h,02bh,02ch,01eh,01fh,0e2h	; 6d37  ......t......$%..&...+,...

; ----------------------------------------------------------------------
; DATOS pose_oponente_0_6db8: 7 bytes, corto. Indice 1, 7 de la tabla de
;   0x6D4B del cartucho
;   0x6d51..0x6d58  (7 bytes)
DATA_pose_oponente_0_6db8:
	defb 0f6h,0f7h,000h,000h,0fbh,03ch,06dh	; 6d51

; ----------------------------------------------------------------------
; DATOS pose_oponente_0_6dbf: 23 bytes, largo. Indice 12 de la tabla de 0x6D4B
;   del cartucho
;   0x6d58..0x6d6f  (23 bytes)
DATA_pose_oponente_0_6dbf:
	defb 0fah,0f9h,0f4h,008h,0fch,000h,081h,0e8h,004h,006h,0f3h,02dh,011h,030h,0e3h,0f4h,031h,0e2h,0f4h,018h,0e2h,0f4h,01ch	; 6d58  ...........-.0..1......

; ----------------------------------------------------------------------
; DATOS pose_oponente_0_6dd6: 7 bytes, corto. Indice 13 de la tabla de 0x6D4B
;   del cartucho
;   0x6d6f..0x6d76  (7 bytes)
DATA_pose_oponente_0_6dd6:
	defb 0f6h,0f8h,000h,000h,0feh,05dh,06dh	; 6d6f

; ----------------------------------------------------------------------
; DATOS pose_oponente_0_6ddd: 25 bytes, largo. Indice 8 de la tabla de 0x6D4B
;   del cartucho
;   0x6d76..0x6d8f  (25 bytes)
DATA_pose_oponente_0_6ddd:
	defb 0fah,0fah,0f4h,008h,0fch,000h,082h,0e8h,004h,006h,0e3h,011h,030h,000h,0a0h,027h,0f3h,035h,034h,0e2h,0f4h,018h,0e2h,0f4h,01ch	; 6d76  ............0..'.54......

; ----------------------------------------------------------------------
; DATOS pose_oponente_0_6df6: 7 bytes, corto. Indice 9 de la tabla de 0x6D4B
;   del cartucho
;   0x6d8f..0x6d96  (7 bytes)
DATA_pose_oponente_0_6df6:
	defb 0feh,0ffh,0f2h,006h,0feh,07bh,06dh	; 6d8f

; ----------------------------------------------------------------------
; DATOS pose_oponente_0_6dfd: 26 bytes, largo. Indice 4 de la tabla de 0x6D4B
;   del cartucho
;   0x6d96..0x6db0  (26 bytes)
DATA_pose_oponente_0_6dfd:
	defb 000h,0f8h,00ch,0fch,0fch,001h,073h,083h,0e8h,003h,007h,0e3h,011h,030h,0e2h,0a0h,027h,0f3h,035h,034h,0e3h,038h,02ah,01ah,039h,03ah	; 6d96  ......s......0..'.54.8*.9:

; ----------------------------------------------------------------------
; DATOS pose_oponente_0_6e17: 7 bytes, corto. Indice 5 de la tabla de 0x6D4B
;   del cartucho (con sus punteros recolocados)
;   0x6db0..0x6db7  (7 bytes)
DATA_pose_oponente_0_6e17:
	defb 002h,000h,0feh,006h,0fdh,09bh,06dh	; 6db0

; ----------------------------------------------------------------------
; DATOS pose_oponente_0_6e1e: 25 bytes, largo. Indice 10 de la tabla de 0x6D4B
;   del cartucho
;   0x6db7..0x6dd0  (25 bytes)
DATA_pose_oponente_0_6e1e:
	defb 0f2h,0f2h,0f8h,0f8h,0fch,000h,082h,0e2h,004h,006h,0e2h,0f3h,011h,000h,0f4h,03bh,026h,028h,000h,0f4h,03fh,0e3h,043h,01fh,0e2h	; 6db7  ................&(..?.C..

; ----------------------------------------------------------------------
; DATOS pose_oponente_0_6e37: 7 bytes, corto. Indice 11 de la tabla de 0x6D4B
;   del cartucho (con sus punteros recolocados)
;   0x6dd0..0x6dd7  (7 bytes)
DATA_pose_oponente_0_6e37:
	defb 006h,006h,002h,002h,0feh,0bch,06dh	; 6dd0

; ----------------------------------------------------------------------
; DATOS pose_oponente_0_6e3e: 22 bytes, largo. Indice 14 de la tabla de 0x6D4B
;   del cartucho
;   0x6dd7..0x6ded  (22 bytes)
DATA_pose_oponente_0_6e3e:
	defb 000h,000h,000h,000h,0feh,001h,003h,005h,000h,044h,000h,0bch,0e2h,045h,046h,0bdh,000h,047h,048h,004h,0c0h,0bfh	; 6dd7  .........D...EF..GH...

; ----------------------------------------------------------------------
; DATOS pose_oponente_0_6e54: 37 bytes, largo. Indice 15 de la tabla de 0x6D4B
;   del cartucho (el ultimo, que llega hasta donde acaba el bloque)
;   0x6ded..0x6e12  (37 bytes)
DATA_pose_oponente_0_6e54:
	defb 000h,000h,000h,000h,0feh,0dch,06dh,006h,06eh,0ceh,076h,0cbh,076h,0d4h,076h,0ceh,076h,006h,06eh,0cbh,076h,00ah,06eh,00eh,06eh,002h,000h,00ch,002h,004h,004h,004h,004h,000h,000h,000h,000h	; 6ded  ......m.n.v.v.v.v.n.v.n.n............

; ======================================================================
; CODIGO 0x6e12..0x6e25  (19 bytes)
; ======================================================================


L_6E12:
	ld a,(0e16bh)		;6e12   ; el plazo del movimiento
	and a			;6e15
	jp z,mira_donde_esta		;6e16
	ld hl,06f8fh		;6e19   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | la lista de este oponente
	call L_548E		;6e1c
	call lanza_el_arma		;6e1f   ; el arma, lanzada
	jp borra_y_recoloca_al_oponente		;6e22

; ----------------------------------------------------------------------
; DATOS despacho_escenario_1: Siete punteros a rutina (0x733C, 0x6E36, 0x6E36,
;   0x6E33, 0x740B, 0x743E, 0x743E): la tabla que la de 0x731B (tras el jp de
;   0x7318 a despacha_con_la_tabla_en_hl) da para este escenario
;   0x6e25..0x6e33  (14 bytes)
DATA_despacho_escenario_1:
	defb 03ch,073h,036h,06eh,036h,06eh,033h,06eh,00bh,074h,03eh,074h,03eh,074h	; 6e25  <s6n6n3n.t>t>t	DISCO: datos distintos del cartucho (desde 0x6E27, 6 bytes)

; ======================================================================
; CODIGO 0x6e33..0x6e3c  (9 bytes)
; ======================================================================


el_cuadro_del_segundo_oponente_si_no:		; Dentro de el_cuadro_del_segundo_oponente
	call el_cuadro_del_primer_oponente_otra_vuelta		;6e33   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
el_cuadro_del_segundo_oponente_si_no_2:		; Dentro de el_cuadro_del_segundo_oponente
	call que_golpe_cuenta		;6e36
	call despacha_por_la_tabla_de_al_lado		;6e39

; ----------------------------------------------------------------------
; DATOS tabla_de_saltos_6e3c: Tabla de saltos de la despachadora 0x4037 tras
;   el call de 0x6E39: 6 punteros a rutinas (0x6C66, 0x6E48, 0x6E58, 0x6E6A,
;   0x6E7B, 0x6E6A)
;   0x6e3c..0x6e48  (12 bytes)
DATA_tabla_de_saltos_6e3c:
	defb 066h,06ch,048h,06eh,058h,06eh,06ah,06eh,07bh,06eh,06ah,06eh	; 6e3c  flHnXnjn{njn

; ======================================================================
; CODIGO 0x6e48..0x6e8b  (67 bytes)
; ======================================================================


L_6E48:
	call saca_un_numero_al_azar		;6e48   ; DISCO: cambia
	dec a			;6e4b
	jr z,L_6E78		;6e4c
	dec a			;6e4e
	jp z,pide_el_movimiento_cinco		;6e4f
	dec a			;6e52
	jp z,pide_el_movimiento_seis_otra_vez		;6e53
	jr L_6E67		;6e56
caracter_6eb2:		; Pide un numero de 0 a 3 y reparte: el 1 a el_oponente_no_hace_nada, el 2 a 0x73C7, el 3 a 0x73ED, y el 0 a 0x73B9
	call saca_un_numero_al_azar		;6e58   ; el azar, de 0 a 3
	dec a			;6e5b
	jp z,pide_el_movimiento_cinco		;6e5c   ; el 1, a el_oponente_no_hace_nada
	dec a			;6e5f
	jp z,pide_el_movimiento_cinco		;6e60   ; el 2, a 0x73C7
	dec a			;6e63
	jp z,pide_el_movimiento_seis_otra_vez		;6e64   ; el 3, a 0x73ED
L_6E67:
	jp pide_cuatro_cuadros_de_espera		;6e67   ; y el 0, a 0x73B9
caracter_6ec4:		; Pide un numero de 0 a 3 y reparte: el 1 a 0x73C7, el 2 a 0x73ED, el 3 a 0x73ED, y el 0 a 0x73B9
	call saca_un_numero_al_azar		;6e6a   ; el azar, de 0 a 3
	dec a			;6e6d
	jp z,pide_el_movimiento_cinco		;6e6e   ; el 1, a 0x73C7
	dec a			;6e71
	jp z,pide_el_movimiento_seis_otra_vez		;6e72   ; el 2, a 0x73ED
	dec a			;6e75
	jr z,L_6E67		;6e76
L_6E78:
	jp el_oponente_no_hace_nada		;6e78   ; y el 0, a 0x73B9
caracter_6ed6:		; Pide un numero de 0 a 3 y reparte: el 1 a 0x73C7, el 2 a 0x73ED, el 3 a 0x73B9, y el 0 a el_oponente_no_hace_nada
	call saca_un_numero_al_azar		;6e7b   ; el azar, de 0 a 3
	dec a			;6e7e
	jp z,pide_el_movimiento_cinco		;6e7f   ; el 1, a 0x73C7
	dec a			;6e82
	jp z,pide_el_movimiento_seis_otra_vez		;6e83   ; el 2, a 0x73ED
	dec a			;6e86
	jr z,L_6E67		;6e87
	jr L_6E67		;6e89

; ----------------------------------------------------------------------
; DATOS tabla_de_poses_6e8b: Dieciocho punteros a las poses del oponente
;   (0x6EAF-0x6F88): la tabla de 0x6EFA del cartucho, con sus punteros
;   recolocados; la apunta la palabra de 0x5509
;   0x6e8b..0x6eaf  (36 bytes)
DATA_tabla_de_poses_6e8b:
	defb 0afh,06eh,0bah,06eh,03eh,06fh,051h,06fh,0d5h,06eh,0e4h,06eh,0ebh,06eh,0f8h,06eh	; 6e8b  .n.n>oQo.n.n.n.n
	defb 0ffh,06eh,017h,06fh,01eh,06fh,037h,06fh,0c1h,06eh,0ceh,06eh,058h,06fh,06eh,06fh	; 6e9b  .n.o.o7o.n.nXono
	defb 075h,06fh,088h,06fh	; 6eab

; ----------------------------------------------------------------------
; DATOS pose_oponente_1_6f1e: 11 bytes, largo. Indice 0 de la tabla de 0x6EFA
;   del cartucho
;   0x6eaf..0x6eba  (11 bytes)
DATA_pose_oponente_1_6f1e:
	defb 000h,0fbh,0fah,008h,0ffh,000h,004h,003h,000h,0fbh,010h	; 6eaf  ...........

; ----------------------------------------------------------------------
; DATOS pose_oponente_1_6f29: 7 bytes, corto. Indice 1 de la tabla de 0x6EFA
;   del cartucho (con sus punteros recolocados)
;   0x6eba..0x6ec1  (7 bytes)
DATA_pose_oponente_1_6f29:
	defb 0f6h,0f8h,0f2h,000h,0feh,0b4h,06eh	; 6eba

; ----------------------------------------------------------------------
; DATOS pose_oponente_1_6f30: 13 bytes, largo. Indice 12 de la tabla de 0x6EFA
;   del cartucho
;   0x6ec1..0x6ece  (13 bytes)
DATA_pose_oponente_1_6f30:
	defb 0f8h,0fah,0f9h,008h,0ffh,000h,004h,003h,010h,0f8h,01bh,0f3h,018h	; 6ec1  .............

; ----------------------------------------------------------------------
; DATOS pose_oponente_1_6f3d: 7 bytes, corto. Indice 13 de la tabla de 0x6EFA
;   del cartucho (con sus punteros recolocados)
;   0x6ece..0x6ed5  (7 bytes)
DATA_pose_oponente_1_6f3d:
	defb 0feh,0ffh,001h,0f2h,0feh,0c6h,06eh	; 6ece

; ----------------------------------------------------------------------
; DATOS pose_oponente_1_6f44: 15 bytes, largo. Indice 4 de la tabla de 0x6EFA
;   del cartucho
;   0x6ed5..0x6ee4  (15 bytes)
DATA_pose_oponente_1_6f44:
	defb 000h,0f8h,0f5h,000h,0feh,001h,071h,003h,004h,000h,010h,01bh,01ch,0f8h,023h	; 6ed5  ......q.......#

; ----------------------------------------------------------------------
; DATOS pose_oponente_1_6f53: 7 bytes, corto. Indice 5 de la tabla de 0x6EFA
;   del cartucho (con sus punteros recolocados)
;   0x6ee4..0x6eeb  (7 bytes)
DATA_pose_oponente_1_6f53:
	defb 000h,000h,005h,0fah,0feh,0dah,06eh	; 6ee4

; ----------------------------------------------------------------------
; DATOS pose_oponente_1_6f5a: 13 bytes, largo. Indice 6 de la tabla de 0x6EFA
;   del cartucho
;   0x6eeb..0x6ef8  (13 bytes)
DATA_pose_oponente_1_6f5a:
	defb 000h,000h,0fah,000h,0ffh,002h,073h,002h,003h,000h,010h,0f4h,02bh	; 6eeb  ......s.....+

; ----------------------------------------------------------------------
; DATOS pose_oponente_1_6f67: 7 bytes, corto. Indice 7 de la tabla de 0x6EFA
;   del cartucho (con sus punteros recolocados)
;   0x6ef8..0x6eff  (7 bytes)
DATA_pose_oponente_1_6f67:
	defb 000h,000h,000h,0fah,0feh,0f0h,06eh	; 6ef8

; ----------------------------------------------------------------------
; DATOS pose_oponente_1_6f6e: 24 bytes, largo. Indice 8 de la tabla de 0x6EFA
;   del cartucho
;   0x6eff..0x6f17  (24 bytes)
DATA_pose_oponente_1_6f6e:
	defb 0f8h,0f3h,000h,000h,0fch,000h,082h,0e3h,004h,005h,000h,02fh,030h,010h,011h,0f5h,031h,000h,0f3h,036h,017h,0e3h,039h,01ah	; 6eff  .........../0...1..6..9.

; ----------------------------------------------------------------------
; DATOS pose_oponente_1_6f86: 7 bytes, corto. Indice 9 de la tabla de 0x6EFA
;   del cartucho
;   0x6f17..0x6f1e  (7 bytes)
DATA_pose_oponente_1_6f86:
	defb 0feh,005h,0fah,0fah,0ffh,004h,06fh	; 6f17

; ----------------------------------------------------------------------
; DATOS pose_oponente_1_6f8d: 25 bytes, largo. Indice 10 de la tabla de 0x6EFA
;   del cartucho
;   0x6f1e..0x6f37  (25 bytes)
DATA_pose_oponente_1_6f8d:
	defb 0f0h,0ebh,0f0h,0f0h,0fch,000h,081h,0e3h,004h,004h,02fh,03ah,010h,011h,03bh,03ch,034h,035h,000h,0f3h,03dh,000h,040h,018h,041h	; 6f1e  ........../:...<45..=.@.A

; ----------------------------------------------------------------------
; DATOS pose_oponente_1_6fa6: 7 bytes, corto. Indice 11 de la tabla de 0x6EFA
;   del cartucho
;   0x6f37..0x6f3e  (7 bytes)
DATA_pose_oponente_1_6fa6:
	defb 006h,00dh,00bh,00bh,000h,023h,06fh	; 6f37

; ----------------------------------------------------------------------
; DATOS pose_oponente_1_6fad: 19 bytes, largo. Indice 2 de la tabla de 0x6EFA
;   del cartucho
;   0x6f3e..0x6f51  (19 bytes)
DATA_pose_oponente_1_6fad:
	defb 000h,0fch,0f8h,008h,0feh,000h,004h,004h,0e2h,010h,0f5h,042h,000h,015h,047h,048h,000h,0f3h,018h	; 6f3e  ...........B..GH...

; ----------------------------------------------------------------------
; DATOS pose_oponente_1_6fc0: 7 bytes, corto. Indice 3 de la tabla de 0x6EFA
;   del cartucho
;   0x6f51..0x6f58  (7 bytes)
DATA_pose_oponente_1_6fc0:
	defb 0f0h,0fdh,0f2h,002h,0feh,043h,06fh	; 6f51

; ----------------------------------------------------------------------
; DATOS pose_oponente_1_6fc7: 22 bytes, largo. Indice 14 de la tabla de 0x6EFA
;   del cartucho
;   0x6f58..0x6f6e  (22 bytes)
DATA_pose_oponente_1_6fc7:
	defb 000h,000h,000h,000h,0feh,001h,003h,005h,000h,04eh,000h,0c6h,0e2h,04fh,052h,0c7h,000h,050h,051h,00dh,0c9h,0c8h	; 6f58  .........N...OR..PQ...

; ----------------------------------------------------------------------
; DATOS pose_oponente_1_6fdd: 7 bytes, corto. Indice 15 de la tabla de 0x6EFA
;   del cartucho
;   0x6f6e..0x6f75  (7 bytes)
DATA_pose_oponente_1_6fdd:
	defb 000h,000h,000h,000h,0fdh,05dh,06fh	; 6f6e

; ----------------------------------------------------------------------
; DATOS pose_oponente_1_6fe4: 19 bytes, largo. Indice 16 de la tabla de 0x6EFA
;   del cartucho
;   0x6f75..0x6f88  (19 bytes)
DATA_pose_oponente_1_6fe4:
	defb 0f8h,0f4h,0f8h,0feh,0fdh,000h,004h,004h,0e2h,010h,0f5h,042h,000h,049h,047h,04ah,000h,0f3h,04bh	; 6f75  ...........B.IGJ..K

; ----------------------------------------------------------------------
; DATOS pose_oponente_1_6ff7: 27 bytes, largo. Indice 17 de la tabla de 0x6EFA
;   del cartucho (el ultimo, que llega hasta donde acaba el bloque)
;   0x6f88..0x6fa3  (27 bytes)
DATA_pose_oponente_1_6ff7:
	defb 0feh,005h,002h,002h,0ffh,07ah,06fh,006h,06eh,0cbh,076h,09fh,06fh,0d7h,076h,0d4h,076h,0d7h,076h,0d4h,076h,0dbh,076h,002h,000h,006h,002h	; 6f88  .....zo.n.v.o.v.v.v.v.v....

; ======================================================================
; CODIGO 0x6fa3..0x6fbb  (24 bytes)
; ======================================================================


el_cuadro_del_tercer_oponente:		; Con 0xE1c0 puesto atiende el arma larga; si no, y con 0xE16b puesto, elige movimiento con la lista de 0x7302 del cartucho y lanza
	ld a,(0e1c0h)		;6fa3   ; el arma larga en marcha
	and a			;6fa6
	ret nz			;6fa7
	ld a,(0e16bh)		;6fa8   ; el plazo del movimiento
	and a			;6fab
	jp z,mira_donde_esta		;6fac
	ld hl,07295h		;6faf   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | la lista de este oponente
	call L_548E		;6fb2
	call lanza_el_arma_del_oponente_dos		;6fb5   ; el arma, lanzada
	jp borra_y_recoloca_al_oponente		;6fb8

; ----------------------------------------------------------------------
; DATOS despacho_escenario_2: Siete punteros a rutina (0x733C, 0x7373, 0x6FCC,
;   0x6FC9, 0x740B, 0x7022, 0x7448): la del escenario siguiente, tambien desde
;   la tabla de 0x731B
;   0x6fbb..0x6fc9  (14 bytes)
DATA_despacho_escenario_2:
	defb 03ch,073h,073h,073h,0cch,06fh,0c9h,06fh,00bh,074h,022h,070h,048h,074h	; 6fbb  <sss.o.o.t"pHt	DISCO: datos distintos del cartucho (desde 0x6FBD, 6 bytes)

; ======================================================================
; CODIGO 0x6fc9..0x6fd2  (9 bytes)
; ======================================================================


el_cuadro_del_tercer_oponente_si_no:		; Dentro de el_cuadro_del_tercer_oponente
	call el_cuadro_del_primer_oponente_otra_vuelta		;6fc9   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
el_cuadro_del_tercer_oponente_si_no_2:		; Dentro de el_cuadro_del_tercer_oponente
	call que_golpe_cuenta		;6fcc
	call despacha_por_la_tabla_de_al_lado		;6fcf

; ----------------------------------------------------------------------
; DATOS tabla_de_saltos_6fd2: Tabla de saltos de la despachadora 0x4037 tras
;   el call de 0x6FCF: 6 punteros a rutinas (0x6C66, 0x6FDE, 0x6FED, 0x6FFD,
;   0x7013, 0x73C7)
;   0x6fd2..0x6fde  (12 bytes)
DATA_tabla_de_saltos_6fd2:
	defb 066h,06ch,0deh,06fh,0edh,06fh,0fdh,06fh,013h,070h,0c7h,073h	; 6fd2  fl.o.o.o.p.s

; ======================================================================
; CODIGO 0x6fde..0x7071  (147 bytes)
; ======================================================================


caracter_704f:		; Pide un numero de 0 a 3 y reparte: el 1 a 0x73B9, el 2 a 0x73ED, el 3 a 0x73C7, y el 0 a 0x73B9
	call saca_un_numero_al_azar		;6fde   ; DISCO: cambia | el azar, de 0 a 3
	dec a			;6fe1
	jr z,L_6FEA		;6fe2
	dec a			;6fe4
	jr z,L_700B		;6fe5
	dec a			;6fe7
	jr z,L_6FFA		;6fe8
L_6FEA:
	jp pide_cuatro_cuadros_de_espera		;6fea
L_6FED:
	call saca_un_numero_al_azar		;6fed   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	dec a			;6ff0
	jr z,L_700B		;6ff1
	dec a			;6ff3
	jp z,pide_el_movimiento_seis_otra_vez		;6ff4
	dec a			;6ff7
	jr z,L_700B		;6ff8
L_6FFA:
	jp pide_el_movimiento_cinco		;6ffa   ; y el 0, a 0x73C7
caracter_7073:		; Pide un numero de 0 a 3 y reparte: el 1 a 0x700E, el 2 a 0x73ED, el 3 a 0x73C7, y el 0 a 0x73ED
	call saca_un_numero_al_azar		;6ffd   ; el azar, de 0 a 3
	dec a			;7000
	jr z,pide_el_movimiento_ocho		;7001   ; el 1, a 0x700E
	dec a			;7003
	jp z,pide_el_movimiento_seis_otra_vez		;7004   ; el 2, a 0x73ED
	dec a			;7007
	jp z,pide_el_movimiento_cinco		;7008   ; el 3, a 0x73C7
L_700B:
	jp pide_el_movimiento_cinco		;700b   ; y el 0, a 0x73ED
pide_el_movimiento_ocho:		; A = 8 y al plazo de 0x73C9
	ld a,008h		;700e
	jp L_73C9		;7010
caracter_7089:		; Pide un numero de 0 a 3 y reparte: el 1 a 0x73ED, el 2 a 0x700E, el 3 a 0x73ED, y el 0 a 0x73B9
	call saca_un_numero_al_azar		;7013   ; el azar, de 0 a 3
	dec a			;7016
	jp z,pide_el_movimiento_seis_otra_vez		;7017   ; el 1, a 0x73ED
	dec a			;701a
	jr z,pide_el_movimiento_ocho		;701b   ; el 2, a 0x700E
	dec a			;701d
	jr z,L_700B		;701e
	jr L_6FEA		;7020
caracter_7089_si_no:		; Dentro de caracter_7089
	ld hl,0e1c6h		;7022
	jp L_741F		;7025
lanza_el_arma_del_oponente_dos:		; Como 0x7499 pero para el oponente 2, con su propio juego de bytes en 0xE1C0: patron de la tabla de 0x7071, lado en 0xE1C4, y la columna en 0xE1C2 corrida dos a la derecha o cuatro a la izquierda
	ld a,(0e056h)		;7028   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | la dificultad de 0xE056
	ld hl,07516h		;702b   ; elige el umbral
	call suma_a_hl		;702e
	ld a,(0e16bh)		;7031   ; contra 0xE16B
	cp (hl)			;7034
	ret nz			;7035   ; sin coincidir, nada
	ld a,(0e16ah)		;7036   ; y 0xE16A por debajo de 3
	cp 003h		;7039
	ret nc			;703b
	ld a,(0e1c6h)		;703c   ; 0xE1C6 elige el patron
	inc a			;703f
	ld (0e1b1h),a		;7040   ; y uno mas, a 0xE1B1
	dec a			;7043
	ld de,07071h		;7044   ; la tabla de los tres patrones
	call suma_a_de		;7047   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(de)			;704a
	ld (0e1c1h),a		;704b   ; el patron, guardado
	ld hl,0e1c4h		;704e
	ld de,0e1c0h		;7051
	ld a,(0e185h)		;7054
	ld (hl),a			;7057   ; el lado, apuntado
	ld a,001h		;7058
	ld (de),a			;705a   ; y el arma, en marcha
	ld a,(0e181h)		;705b   ; la columna del oponente
	ld b,a			;705e
	ld a,(hl)			;705f
	and a			;7060
	ld a,002h		;7061   ; dos a la derecha...
	jr z,lanza_el_arma_del_oponente_dos_si_no		;7063
	ld a,0fch		;7065   ; ...o cuatro a la izquierda, que es el 0xFC
lanza_el_arma_del_oponente_dos_si_no:		; Dentro de lanza_el_arma_del_oponente_dos
	add a,b			;7067
	ld (0e1c2h),a		;7068   ; y esa es la columna del arma
	ld a,016h		;706b
	ld (0e1c3h),a		;706d
	ret			;7070

; ----------------------------------------------------------------------
; DATOS tres_patrones_mas: Tres bytes, 0x12, 0x13 y 0x14, que 0x70BF del
;   cartucho indexa y deja en 0xE1c1
;   0x7071..0x7074  (3 bytes)
DATA_tres_patrones_mas:
	defb 012h,013h,014h	; 7071

; ======================================================================
; CODIGO 0x7074..0x70dd  (105 bytes)
; ======================================================================


L_7074:
	ld a,(0e056h)		;7074
	and a			;7077
	jr nz,atiende_el_arma_larga		;7078
	ld a,(0e003h)		;707a
	rra			;707d
	ret c			;707e
atiende_el_arma_larga:		; Con 0xE1C3 a cero la apaga; si no, le baja un cuadro
	ld hl,0e1c3h		;707f   ; HL = 0xE1C3, la cuenta
	ld a,(hl)			;7082
	and a			;7083
	jr nz,el_arma_larga_avanza		;7084
	ld (0e1c0h),a		;7086   ; agotada: el arma se apaga
	ret			;7089
el_arma_larga_avanza:		; Un cuadro menos y la columna dos adelante o dos atras segun el lado de 0xE1C4
	dec a			;708a   ; un cuadro menos
	ld (hl),a			;708b
	ld a,(0e1c4h)		;708c   ; el lado
	and a			;708f
	ld b,000h		;7090   ; B = 0 a un lado...
	jr nz,el_arma_larga_avanza_si_no		;7092
	ld b,002h		;7094   ; ...y B = 2 al otro
el_arma_larga_avanza_si_no:		; Dentro de el_arma_larga_avanza
	ld a,(hl)			;7096
	cp 00ah		;7097
	jr nc,L_709C		;7099
	inc b			;709b
L_709C:
	cp 009h		;709c
	jr z,coloca_el_arma_larga		;709e
	ld hl,0e1c2h		;70a0   ; HL = 0xE1C2, la columna
	ld a,b			;70a3
	and a			;70a4   ; con B a cero, atras
	jr z,estira_o_encoge_si_no		;70a5
	dec a			;70a7
	jr z,estira_o_encoge_por_aqui		;70a8
	dec a			;70aa
	jr z,estira_o_encoge_por_aqui		;70ab
estira_o_encoge_si_no:		; Dentro de estira_o_encoge
	dec (hl)			;70ad   ; dos atras...
	dec (hl)			;70ae
estira_o_encoge_por_aqui:		; Dentro de estira_o_encoge
	inc (hl)			;70af   ; ...y una adelante: en total, una atras
coloca_el_arma_larga:		; La columna de 0xE1C2 por ocho da la X, y si el lado de 0xE1C4 esta a cero se le suman catorce
	push bc			;70b0
	ld a,(0e1c2h)		;70b1   ; la columna
	call por_ocho		;70b4   ; por ocho: la X en pixeles
	ld b,a			;70b7
	ld a,(0e1c4h)		;70b8   ; el lado
	and a			;70bb
	jr nz,dibuja_el_arma_larga		;70bc
	ld a,b			;70be
	add a,00eh		;70bf   ; catorce mas si va hacia el otro lado
	ld b,a			;70c1
dibuja_el_arma_larga:		; Deja la X en 0xE1B0, copia 0xE1C1 y 0xE1C2 a 0xE182 y 0xE183 -la fila y la columna del dibujador- y saca la tira de la tabla de 0x70DD
	ld a,b			;70c2
	ld (0e1b0h),a		;70c3   ; la X, guardada
	pop bc			;70c6
	ld hl,0e1c1h		;70c7   ; HL = 0xE1C1, el patron y la columna
	ld de,0e182h		;70ca   ; DE = 0xE182, lo que lee el dibujador
	ld a,(hl)			;70cd
	ld (de),a			;70ce   ; el patron
	inc hl			;70cf
	inc de			;70d0
	ld a,(hl)			;70d1
	ld (de),a			;70d2   ; y la columna
	ld hl,070ddh		;70d3   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | la tabla de las cuatro tiras
	ld a,b			;70d6   ; por B
	call indexa_una_tabla_de_punteros		;70d7
	jp dibuja_con_alto_y_ancho		;70da

; ----------------------------------------------------------------------
; DATOS tabla_de_las_cuatro_tiras: Cuatro punteros que 0x7144 del cartucho
;   indexa por B: 0x70E5, 0x70E9, 0x70ED y 0x70F1 (con sus punteros
;   recolocados)
;   0x70dd..0x70e5  (8 bytes)
DATA_tabla_de_las_cuatro_tiras:
	defb 0e5h,070h,0e9h,070h,0edh,070h,0f1h,070h	; 70dd  .p.p.p.p

; ----------------------------------------------------------------------
; DATOS tira_7152: 01 02 CB CA: cuenta 2, y los dos patrones
;   0x70e5..0x70e9  (4 bytes)
DATA_tira_7152:
	defb 001h,002h,0cbh,0cah	; 70e5

; ----------------------------------------------------------------------
; DATOS tira_7156: 01 02 00 CB: cuenta 2, con el primero vacio
;   0x70e9..0x70ed  (4 bytes)
DATA_tira_7156:
	defb 001h,002h,000h,0cbh	; 70e9

; ----------------------------------------------------------------------
; DATOS tira_715a: 01 02 52 53: los otros dos patrones
;   0x70ed..0x70f1  (4 bytes)
DATA_tira_715a:
	defb 001h,002h,052h,053h	; 70ed

; ----------------------------------------------------------------------
; DATOS tira_715e: 01 02 53 00: y el ultimo, tambien con un vacio
;   0x70f1..0x70f5  (4 bytes)
DATA_tira_715e:
	defb 001h,002h,053h,000h	; 70f1

; ======================================================================
; CODIGO 0x70f5..0x714a  (85 bytes)
; ======================================================================


mueve_el_arma_larga:		; Suma o resta uno a la columna del oponente segun el lado, y luego hace crecer 0xE1C7 hasta 7 y menguar hasta 0; 0xE1C9 dice en cual de las dos fases va
	ld a,(0e185h)		;70f5   ; el lado
	and a			;70f8
	ld a,001h		;70f9   ; a un lado, uno mas...
	jr nz,estira_hasta_siete		;70fb
	ld a,0ffh		;70fd   ; ...y al otro, uno menos
estira_hasta_siete:		; La columna de partida a 0xE1C8 y luego el largo arriba o abajo
	ld b,a			;70ff
	ld a,(0e181h)		;7100   ; la columna del oponente
	add a,b			;7103
	ld (0e1c8h),a		;7104   ; mas el paso, a 0xE1C8
	ld de,0e1c9h		;7107   ; DE = 0xE1C9, si crece o mengua
	ld hl,0e1c7h		;710a   ; HL = 0xE1C7, el largo
	ld a,(de)			;710d
	and a			;710e
	jr nz,encoge_hasta_cero		;710f
	inc (hl)			;7111   ; creciendo, uno mas
	ld a,(hl)			;7112
	cp 007h		;7113   ; y al llegar a 7...
	ret nz			;7115
	ld a,001h		;7116
	ld (de),a			;7118   ; ...se pasa a menguar
	ret			;7119
encoge_hasta_cero:		; Un punto menos por cuadro; al llegar a cero vuelve a crecer
	dec (hl)			;711a   ; un punto menos
	ld a,(hl)			;711b
	and a			;711c
	ret nz			;711d
	ld (de),a			;711e   ; y a cero, vuelta a crecer
	ret			;711f
redibuja_el_arma_larga:		; Borra las treinta posiciones de la fila 16 y vuelve a dibujar el arma en la fila 0x11, con la columna corregida por la tabla de ajustes de 0x714A
	ld hl,03a01h		;7120   ; HL = VRAM 0x3A01, fila 16 columna 1
	ld bc,0001eh		;7123   ; treinta tiles
	xor a			;7126
	call 00056h		;7127   ; BIOS FILVRM - Fills VRAM with value
	ld de,0e1c7h		;712a   ; DE = 0xE1C7, el largo
	ld a,(de)			;712d
	ld hl,0714ah		;712e   ; la tabla de los ocho ajustes
	call suma_a_hl		;7131   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(0e1c8h)		;7134   ; la columna de partida...
	add a,(hl)			;7137   ; ...corregida
	ld (0e183h),a		;7138
	ld a,011h		;713b   ; la fila 0x11
	ld (0e182h),a		;713d
	ld hl,07152h		;7140   ; la tabla de las ocho tiras
	ld a,(de)			;7143   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call indexa_una_tabla_de_punteros		;7144
	jp dibuja_con_alto_y_ancho		;7147

; ----------------------------------------------------------------------
; DATOS ocho_ajustes: FB FC FD FE 00 00 00 00, que 0x719E del cartucho indexa
;   y suma a 0xE1c8 para dejar 0xE183. Con signo son -5, -4, -3, -2 y luego
;   cuatro ceros: primero corrige hacia atras cada vez menos, y despues ya no
;   corrige
;   0x714a..0x7152  (8 bytes)
DATA_ocho_ajustes:
	defb 0fbh,0fch,0fdh,0feh,000h,000h,000h,000h	; 714a  ........

; ----------------------------------------------------------------------
; DATOS tabla_de_las_ocho_tiras: Ocho punteros que 0x71B1 del cartucho indexa
;   por el byte de (DE): 0x7162, 0x7169, 0x716F, 0x7174, 0x7178, 0x717C,
;   0x7181 y 0x7187 (con sus punteros recolocados)
;   0x7152..0x7162  (16 bytes)
DATA_tabla_de_las_ocho_tiras:
	defb 062h,071h,069h,071h,06fh,071h,074h,071h,078h,071h,07ch,071h,081h,071h,087h,071h	; 7152  bqiqoqtqxq|q.q.q

; ----------------------------------------------------------------------
; DATOS tira_71cf: Cuenta 5: CB CA CA CA CA
;   0x7162..0x7169  (7 bytes)
DATA_tira_71cf:
	defb 001h,005h,0cbh,0cah,0cah,0cah,0cah	; 7162

; ----------------------------------------------------------------------
; DATOS tira_71d6: Cuenta 4: CB CA CA CA
;   0x7169..0x716f  (6 bytes)
DATA_tira_71d6:
	defb 001h,004h,0cbh,0cah,0cah,0cah	; 7169

; ----------------------------------------------------------------------
; DATOS tira_71dc: Cuenta 3: CB CA CA
;   0x716f..0x7174  (5 bytes)
DATA_tira_71dc:
	defb 001h,003h,0cbh,0cah,0cah	; 716f

; ----------------------------------------------------------------------
; DATOS tira_71e1: Cuenta 2: CB CA
;   0x7174..0x7178  (4 bytes)
DATA_tira_71e1:
	defb 001h,002h,0cbh,0cah	; 7174

; ----------------------------------------------------------------------
; DATOS tira_71e5: Cuenta 2: 52 53, ya con los otros patrones
;   0x7178..0x717c  (4 bytes)
DATA_tira_71e5:
	defb 001h,002h,052h,053h	; 7178

; ----------------------------------------------------------------------
; DATOS tira_71e9: Cuenta 3: 52 52 53
;   0x717c..0x7181  (5 bytes)
DATA_tira_71e9:
	defb 001h,003h,052h,052h,053h	; 717c

; ----------------------------------------------------------------------
; DATOS tira_71ee: Cuenta 4: 52 52 52 53
;   0x7181..0x7187  (6 bytes)
DATA_tira_71ee:
	defb 001h,004h,052h,052h,052h,053h	; 7181

; ----------------------------------------------------------------------
; DATOS tira_71f4: Cuenta 5: 52 52 52 52 53
;   0x7187..0x718e  (7 bytes)
DATA_tira_71f4:
	defb 001h,005h,052h,052h,052h,052h,053h	; 7187

; ----------------------------------------------------------------------
; DATOS tabla_de_poses_oponente_2: Los 18 punteros que 0x5553 del cartucho
;   indexa por 0xE184 para el oponente 2. El primer destino es 0x71B2, que es
;   justo donde acaba la tabla (con sus punteros recolocados)
;   0x718e..0x71b2  (36 bytes)
DATA_tabla_de_poses_oponente_2:
	defb 0ddh,071h,0f7h,071h,0b2h,071h,0bdh,071h,03bh,072h,054h,072h,0feh,071h,013h,072h	; 718e  .q.q.q.q.rTr.q.r
	defb 01ah,072h,034h,072h,05bh,072h,071h,072h,078h,072h,08eh,072h,078h,072h,08eh,072h	; 719e  .r4r[rqrxr.rxr.r
	defb 0c4h,071h,0d6h,071h	; 71ae

; ----------------------------------------------------------------------
; DATOS pose_oponente_2_721f: 11 bytes, largo. Indice 2 de la tabla de 0x71FB
;   del cartucho
;   0x71b2..0x71bd  (11 bytes)
DATA_pose_oponente_2_721f:
	defb 0fah,0f8h,0f4h,009h,0feh,000h,004h,004h,000h,0ffh,011h	; 71b2  ...........

; ----------------------------------------------------------------------
; DATOS pose_oponente_2_722a: 7 bytes, corto. Indice 3 de la tabla de 0x71FB
;   del cartucho (con sus punteros recolocados)
;   0x71bd..0x71c4  (7 bytes)
DATA_pose_oponente_2_722a:
	defb 0feh,000h,0f2h,0fah,0feh,0b7h,071h	; 71bd

; ----------------------------------------------------------------------
; DATOS pose_oponente_2_7231: 18 bytes, largo. Indice 16 de la tabla de 0x71FB
;   del cartucho
;   0x71c4..0x71d6  (18 bytes)
DATA_pose_oponente_2_7231:
	defb 0f2h,0f0h,0f4h,0fah,0fdh,000h,004h,004h,000h,0f7h,011h,000h,019h,020h,021h,000h,0f3h,022h	; 71c4  ............. !.."

; ----------------------------------------------------------------------
; DATOS pose_oponente_2_7243: 7 bytes, corto. Indice 17 de la tabla de 0x71FB
;   del cartucho (con sus punteros recolocados)
;   0x71d6..0x71dd  (7 bytes)
DATA_pose_oponente_2_7243:
	defb 006h,008h,006h,000h,0ffh,0c9h,071h	; 71d6

; ----------------------------------------------------------------------
; DATOS pose_oponente_2_724a: 26 bytes, largo. Indice 0 de la tabla de 0x71FB
;   del cartucho
;   0x71dd..0x71f7  (26 bytes)
DATA_pose_oponente_2_724a:
	defb 0fah,0f7h,000h,000h,0feh,0ffh,074h,005h,004h,0e3h,088h,000h,011h,012h,0f3h,025h,016h,017h,028h,029h,01ah,01bh,02ah,051h,01eh,01fh	; 71dd  ......t........%..()..*Q..

; ----------------------------------------------------------------------
; DATOS pose_oponente_2_7264: 7 bytes, corto. Indice 1 de la tabla de 0x71FB
;   del cartucho (con sus punteros recolocados)
;   0x71f7..0x71fe  (7 bytes)
DATA_pose_oponente_2_7264:
	defb 0feh,000h,000h,000h,0feh,0e2h,071h	; 71f7

; ----------------------------------------------------------------------
; DATOS pose_oponente_2_726b: 21 bytes, largo. Indice 6 de la tabla de 0x71FB
;   del cartucho
;   0x71fe..0x7213  (21 bytes)
DATA_pose_oponente_2_726b:
	defb 0f2h,0f2h,0ech,000h,0fdh,000h,004h,004h,0f3h,038h,0e2h,0f3h,03bh,018h,019h,040h,04bh,01ch,01dh,041h,037h	; 71fe  .........8.....@K..A7

; ----------------------------------------------------------------------
; DATOS pose_oponente_2_7280: 7 bytes, corto. Indice 7 de la tabla de 0x71FB
;   del cartucho
;   0x7213..0x721a  (7 bytes)
DATA_pose_oponente_2_7280:
	defb 006h,00ah,0fah,00eh,0ffh,003h,072h	; 7213

; ----------------------------------------------------------------------
; DATOS pose_oponente_2_7287: 26 bytes, largo. Indice 8 de la tabla de 0x71FB
;   del cartucho
;   0x721a..0x7234  (26 bytes)
DATA_pose_oponente_2_7287:
	defb 0f2h,0f2h,0edh,000h,0fdh,000h,082h,0e8h,004h,004h,000h,011h,03ah,000h,03eh,03fh,03ch,03dh,018h,019h,040h,04bh,01ch,01dh,041h,037h	; 721a  ............:.>?<=..@K..A7

; ----------------------------------------------------------------------
; DATOS pose_oponente_2_72a1: 7 bytes, corto. Indice 9 de la tabla de 0x71FB
;   del cartucho
;   0x7234..0x723b  (7 bytes)
DATA_pose_oponente_2_72a1:
	defb 0feh,002h,0fah,00eh,0ffh,01fh,072h	; 7234

; ----------------------------------------------------------------------
; DATOS pose_oponente_2_72a8: 25 bytes, largo. Indice 4 de la tabla de 0x71FB
;   del cartucho
;   0x723b..0x7254  (25 bytes)
DATA_pose_oponente_2_72a8:
	defb 000h,0f0h,0ech,0f4h,0fdh,001h,073h,083h,0e8h,003h,005h,000h,011h,03ah,0e2h,042h,043h,03ch,03dh,000h,044h,045h,040h,046h,047h	; 723b  ......s......:.BC<=.DE@FG

; ----------------------------------------------------------------------
; DATOS pose_oponente_2_72c1: 7 bytes, corto. Indice 5 de la tabla de 0x71FB
;   del cartucho
;   0x7254..0x725b  (7 bytes)
DATA_pose_oponente_2_72c1:
	defb 002h,009h,006h,00eh,0feh,040h,072h	; 7254

; ----------------------------------------------------------------------
; DATOS pose_oponente_2_72c8: 22 bytes, largo. Indice 10 de la tabla de 0x71FB
;   del cartucho
;   0x725b..0x7271  (22 bytes)
DATA_pose_oponente_2_72c8:
	defb 0f2h,0f2h,0f6h,0f8h,0fch,000h,081h,0e3h,004h,005h,02bh,000h,011h,0f7h,02ch,000h,0f3h,033h,0e3h,036h,037h,000h	; 725b  ..........+...,..3.67.

; ----------------------------------------------------------------------
; DATOS pose_oponente_2_72de: 7 bytes, corto. Indice 11 de la tabla de 0x71FB
;   del cartucho
;   0x7271..0x7278  (7 bytes)
DATA_pose_oponente_2_72de:
	defb 006h,00ah,002h,004h,0ffh,060h,072h	; 7271

; ----------------------------------------------------------------------
; DATOS pose_oponente_2_72e5: 22 bytes, largo. Indice 12, 14 de la tabla de
;   0x71FB del cartucho
;   0x7278..0x728e  (22 bytes)
DATA_pose_oponente_2_72e5:
	defb 000h,000h,000h,000h,0fdh,001h,003h,005h,000h,04ch,000h,0c4h,0e2h,04dh,04eh,0c5h,000h,050h,04fh,00ch,0c7h,0c8h	; 7278  .........L...MN..PO...

; ----------------------------------------------------------------------
; DATOS pose_oponente_2_72fb_728E: parte (0x7300-0x7320 del cartucho) de
;   pose_oponente_2_72fb: 37 bytes, largo. Indice 13, 15 de la tabla de 0x71FB
;   del cartucho (el ultimo, que llega hasta donde acaba el bloque) (con 29
;   bytes distintos del cartucho)
;   0x728e..0x72ae  (32 bytes)
DATA_pose_oponente_2_72fb_728E:
	defb 000h,000h,000h,000h,0fdh,07dh,072h,09fh,06fh,0ceh,076h,0cbh,076h,0a7h,072h,0aah,072h,0d4h,076h,0d7h,076h,00ah,06eh,00eh,06eh,002h,000h,00ah,002h,010h,004h,002h	; 728e  .....}r.o.v.v.r.r.v.v.n.n.......

; ======================================================================
; CODIGO 0x72ae..0x731b  (109 bytes)
; ======================================================================


L_72AE:
	djnz $+8		;72ae
	ld (bc),a			;72b0
L_72B1:
	ld a,(0e16bh)		;72b1   ; 0xE16B decide
	and a			;72b4
	jr z,mira_donde_esta		;72b5
	ld hl,076b8h		;72b7   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | la lista de este oponente
	call L_548E		;72ba
	call lanza_el_arma		;72bd   ; el arma, lanzada
	jp borra_y_recoloca_al_oponente		;72c0
mira_donde_esta:		; Con la columna en 0x1d o mas deja 1 en 0xE1B8, y por debajo de 3 deja 2: son los dos bordes
	call mide_la_separacion		;72c3   ; la separacion
	ld a,(0e181h)		;72c6   ; la columna del oponente
	cp 01dh		;72c9   ; pegado al borde de la derecha...
	jr c,mira_donde_esta_si_no		;72cb
	ld a,001h		;72cd   ; ...deja 1
	jr mira_donde_esta_si_no_2		;72cf
mira_donde_esta_si_no:		; Dentro de mira_donde_esta
	cp 003h		;72d1   ; y pegado al de la izquierda...
	jr nc,mira_si_hay_que_volver		;72d3
	ld a,002h		;72d5   ; ...deja 2
mira_donde_esta_si_no_2:		; Dentro de mira_donde_esta
	ld (0e1b8h),a		;72d7   ; apuntado en 0xE1B8
mira_si_hay_que_volver:		; Con 0xE1B8 puesto, C dice hacia donde
	ld a,(0e1b8h)		;72da
	and a			;72dd   ; a cero, no hay nada
	jr z,despacha_por_oponente		;72de
	dec a			;72e0
	ld c,000h		;72e1   ; C = 0 de partida
	jr nz,anda_uno_de_cada_cuatro		;72e3
	inc c			;72e5   ; y C = 1 con el valor 1
anda_uno_de_cada_cuatro:		; El bit 1 del contador de cuadros lo deja pasar uno de cada cuatro, y el bit 3 elige la pose
	ld hl,0e003h		;72e6   ; HL = 0xE003, el contador de cuadros
	bit 1,(hl)		;72e9   ; su bit 1
	ret nz			;72eb
	bit 3,(hl)		;72ec   ; y el bit 3 elige la pose
	call con_la_pose_dieciseis		;72ee
	ld a,(0e181h)		;72f1
	cp 011h		;72f4
	ret nz			;72f6
	xor a			;72f7
	ld (0e1b8h),a		;72f8
	ret			;72fb
despacha_por_oponente:		; Mide la separacion y luego reparte por la tabla de tablas de 0x731B: primero por el oponente de 0xE054 y despues por B
	call mide_la_separacion		;72fc   ; la separacion, medida
	ld a,b			;72ff
	cp 003h		;7300
	jr nc,L_730B		;7302
	ld a,(0e163h)		;7304
	and a			;7307
	jp nz,pide_el_movimiento_cinco		;7308
L_730B:
	push bc			;730b   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,(0e054h)		;730c   ; el oponente de turno
	ld hl,0731bh		;730f   ; la tabla de tablas
	call indexa_una_tabla_de_punteros		;7312
	ex de,hl			;7315
	pop bc			;7316
	ld a,b			;7317
	jp despacha_con_la_tabla_en_hl		;7318   ; y a despachar por B

; ----------------------------------------------------------------------
; DATOS tabla_de_tablas_por_escenario_731B: parte (0x7381-0x7399 del cartucho)
;   de tabla_de_tablas_por_escenario: Los cinco punteros que 0x7375 del
;   cartucho indexa por 0xE054: una tabla de despacho por escenario. Los 5
;   punteros: 0x6CA0 del cartucho 0x6E8F del cartucho 0x702C del cartucho
;   0x738B del cartucho 0x7770 del cartucho (con 14 bytes distintos del
;   cartucho)
;   0x731b..0x7333  (24 bytes)
DATA_tabla_de_tablas_por_escenario_731B:
	defb 039h,06ch,025h,06eh,0bbh,06fh,025h,073h,0f7h,076h,03ch,073h,073h,073h,073h,073h	; 731b  9l%n.o%s.v<sssss	DISCO: datos distintos del cartucho (desde 0x7321, 10 bytes)
	defb 070h,073h,00bh,074h,03eh,074h,03eh,074h	; 732b  ps.t>t>t

; ======================================================================
; CODIGO 0x7333..0x7357  (36 bytes)
; ======================================================================


de_que_lado_esta_el_jugador:		; C = 1 si 0xE185 esta a cero y C = 0 si no
	ld a,(0e185h)		;7333   ; el lado que apunto 0x546C
	ld c,000h		;7336   ; C = 0 de partida
	and a			;7338
	ret nz			;7339
	inc c			;733a   ; y C = 1 al otro lado
	ret			;733b
el_paso_de_todos:		; La primera entrada de las cinco tablas. Mira el lado y, con la Y del jugador en 0x7f o mas -o sea con el jugador por debajo-, deja cinco cuadros de espera en 0xE129
	call de_que_lado_esta_el_jugador		;733c   ; el lado
	ld a,005h		;733f
	ld (0e129h),a		;7341
	ret			;7344
pide_nueve_cuadros_de_espera:		; Deja 9 en 0xE132 y el lado en 0xE133, que es la segunda cuenta atras de 0x6AC4
	ld a,009h		;7345
	ld (0e132h),a		;7347
	ld a,(0e185h)		;734a
	ld (0e133h),a		;734d
	jr $+10		;7350
salta_al_paso_otra_vuelta_2:		; Dentro de salta_al_paso
	call con_la_pose_dos		;7352
	jr $+5		;7355   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)

; ----------------------------------------------------------------------
; DATOS resto_73df: Tres bytes, `call 0x74DA del cartucho`. El `jr` de 0x73DD
;   del cartucho se los salta y ninguna palabra del cartucho vale 0x73DF del
;   cartucho: la entrada alternativa que estos tres bytes serian no la usa
;   nadie (con 1 bytes distintos del cartucho)
;   0x7357..0x735a  (3 bytes)
DATA_resto_73df:
	defb 0cdh,051h,074h	; 7357

; ======================================================================
; CODIGO 0x735a..0x7379  (31 bytes)
; ======================================================================


salta_al_paso_si_no:		; Dentro de salta_al_paso
	ld a,001h		;735a
	ld (0e169h),a		;735c
	ret			;735f
que_golpe_cuenta:		; Con 0xE165 a cero no hay golpe. Y con 0xE150 por debajo de 5 tampoco: el golpe solo cuenta en los cinco primeros cuadros del movimiento
	ld a,(0e165h)		;7360   ; el golpe de ahora
	and a			;7363
	ret z			;7364   ; a cero, ninguno
	ld a,(0e150h)		;7365   ; los cuadros que quedan
	cp 005h		;7368   ; hacen falta cinco
	ld a,(0e165h)		;736a
	ret nc			;736d
	xor a			;736e   ; y si no, ninguno
	ret			;736f
que_golpe_cuenta_si_no:		; Dentro de que_golpe_cuenta
	call el_cuadro_del_primer_oponente_otra_vuelta		;7370
que_golpe_cuenta_si_no_2:		; Dentro de que_golpe_cuenta
	call que_golpe_cuenta		;7373   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call despacha_por_la_tabla_de_al_lado		;7376

; ----------------------------------------------------------------------
; DATOS tabla_de_saltos_7379: Tabla de saltos de la despachadora 0x4037 tras
;   el call de 0x7376: 6 punteros a rutinas (0x7385, 0x73AD, 0x73DE, 0x73F1,
;   0x73FF, 0x73C7)
;   0x7379..0x7385  (12 bytes)
DATA_tabla_de_saltos_7379:
	defb 085h,073h,0adh,073h,0deh,073h,0f1h,073h,0ffh,073h,0c7h,073h	; 7379  .s.s.s.s.s.s	DISCO: datos distintos del cartucho (desde 0x737B, 6 bytes)

; ======================================================================
; CODIGO 0x7385..0x73a9  (36 bytes)
; ======================================================================


espera_y_gira:		; Baja 0xE169 y, al agotarse, lo repone a 0x18 y sube 0xE168 dentro del tramo de 4 a 6. Es el hermano de 0x6C66, con otra cuenta y otro tramo
	ld hl,0e169h		;7385   ; HL = 0xE169, la cuenta
	dec (hl)			;7388   ; un cuadro menos
	ld a,(hl)			;7389
	and a			;738a
	ret nz			;738b
	ld a,018h		;738c   ; y vuelta a empezar, 0x18 cuadros
	ld (0e169h),a		;738e
	ld hl,0e168h		;7391   ; HL = 0xE168
	ld a,(hl)			;7394
	inc a			;7395
	cp 004h		;7396   ; por debajo de 4...
	jr c,espera_y_gira_si_no		;7398
	cp 007h		;739a   ; ...o de 7...
	jr c,espera_y_gira_si_no_2		;739c
espera_y_gira_si_no:		; Dentro de espera_y_gira
	ld a,004h		;739e   ; ...se queda en 4
espera_y_gira_si_no_2:		; Dentro de espera_y_gira
	ld (hl),a			;73a0
fija_el_movimiento_y_su_plazo:		; Deja A en 0xE16A y saca de la tabla de 0x73A9 el plazo que le toca a la dificultad de 0xE056
	ld (0e16ah),a		;73a1   ; el movimiento
	ld hl,073a9h		;73a4   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | la tabla de los cuatro plazos
	jr $+40		;73a7

; ----------------------------------------------------------------------
; DATOS cuatro_umbrales_por_oponente: Cuatro bytes, 0x18, 0x13, 0x0F y 0x0D
;   (los de la version Hard, la del disco; el listado del cartucho, de la otra
;   version, lleva 0x18, 0x10, 0x0D y 0x09), que 0x73A4 indexa por 0xE056 y
;   guarda en 0xE16B. Bajan segun sube el oponente
;   0x73a9..0x73ad  (4 bytes)
DATA_cuatro_umbrales_por_oponente:
	defb 018h,013h,00fh,00dh	; 73a9

; ======================================================================
; CODIGO 0x73ad..0x73da  (45 bytes)
; ======================================================================


caracter_743e:		; Pide un numero de 0 a 3 y reparte: el 1 a 0x73BF, el 2 a 0x73C3 y el 3 a 0x73C7; el 0 cae en 0x73B9
	call saca_un_numero_al_azar		;73ad   ; el azar, de 0 a 3
	dec a			;73b0
	jr z,pide_el_movimiento_seis		;73b1   ; el 1, a 0x73BF
	dec a			;73b3
	jr z,pide_el_movimiento_cuatro		;73b4   ; el 2, a 0x73C3
	dec a			;73b6
	jr z,pide_el_movimiento_cinco		;73b7   ; y el 3, a 0x73C7
pide_cuatro_cuadros_de_espera:		; Deja 4 en 0xE129, que es la primera cuenta atras de 0x6AB0
	ld a,004h		;73b9
	ld (0e129h),a		;73bb
	ret			;73be
pide_el_movimiento_seis:		; A = 6 y al plazo de 0x73C9
	ld a,006h		;73bf
	jr L_73C9		;73c1
pide_el_movimiento_cuatro:		; A = 4 y al plazo de 0x73C9
	ld a,004h		;73c3
	jr L_73C9		;73c5
pide_el_movimiento_cinco:		; A = 5, y cae en el plazo de 0x73C9
	ld a,005h		;73c7
L_73C9:
	call fija_el_movimiento_y_su_plazo		;73c9   ; el movimiento y su plazo
	ld hl,073dah		;73cc   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
L_73CF:
	ld a,(0e056h)		;73cf
	call suma_a_hl		;73d2
	ld a,(hl)			;73d5
	ld (0e16bh),a		;73d6   ; y su plazo, a 0xE16B
	ret			;73d9

; ----------------------------------------------------------------------
; DATOS cuatro_umbrales_mas: 0x0B, 0x09, 0x08 y 0x05 (en el listado del
;   cartucho, 0x0B, 0x09, 0x08 y 0x03), que 0x73CC indexa y tambien guarda en
;   0xE16B
;   0x73da..0x73de  (4 bytes)
DATA_cuatro_umbrales_mas:
	defb 00bh,009h,008h,005h	; 73da

; ======================================================================
; CODIGO 0x73de..0x7417  (57 bytes)
; ======================================================================


caracter_746f:		; Pide un numero de 0 a 3 y reparte: el 1 a 0x73ED, el 2 a z, el 3 a z, y el 0 a 0x7385
	call saca_un_numero_al_azar		;73de   ; el azar, de 0 a 3
	dec a			;73e1
	jr z,pide_el_movimiento_seis_otra_vez		;73e2   ; el 1, a 0x73ED
	dec a			;73e4
	jr z,$-34		;73e5   ; el 2, a z
	dec a			;73e7
	jr z,$-33		;73e8   ; el 3, a z
L_73EA:
	jp espera_y_gira		;73ea   ; y el 0, a 0x7385
pide_el_movimiento_seis_otra_vez:		; A = 6 y de un `jr` corto al plazo
	ld a,006h		;73ed   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	jr $-38		;73ef
caracter_7482:		; El 1 a 0x73ED, el 2 a 0x7385, el 3 a 0x73B9 y el 0 a 0x73C7
	call saca_un_numero_al_azar		;73f1   ; el azar, de 0 a 3
	dec a			;73f4
	jr z,pide_el_movimiento_seis_otra_vez		;73f5   ; el 1, a 0x73ED
	dec a			;73f7
	jr z,L_73EA		;73f8
	dec a			;73fa
	jr z,$-52		;73fb
L_73FD:
	jr $-68		;73fd
L_73FF:
	call saca_un_numero_al_azar		;73ff
	dec a			;7402   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	jr z,pide_el_movimiento_seis_otra_vez		;7403
	dec a			;7405
	jp z,pide_nueve_cuadros_de_espera		;7406
	jr L_73FD		;7409
el_otro_paso_de_todos:		; La quinta entrada de las cinco tablas: mira el lado y se va a 0x7352
	ld a,(0e185h)		;740b   ; el lado
	ld c,000h		;740e   ; C = 0 de partida
	and a			;7410
	jr z,el_otro_paso_de_todos_si_no		;7411
	inc c			;7413   ; y C = 1 al otro lado
el_otro_paso_de_todos_si_no:		; Dentro de el_otro_paso_de_todos
	jp salta_al_paso_otra_vuelta_2		;7414

; ----------------------------------------------------------------------
; DATOS resto_74ae: Ocho bytes, `ld a,030h / ld (0e169h),a / ld hl,0e16ch`.
;   Van detras del `jp 0x7352` de 0x74AB del cartucho, que no vuelve, y nadie
;   apunta aqui
;   0x7417..0x741f  (8 bytes)
DATA_resto_74ae:
	defb 03eh,030h,032h,069h,0e1h,021h,06ch,0e1h	; 7417  >02i.!l.

; ======================================================================
; CODIGO 0x741f..0x750a  (235 bytes)
; ======================================================================


L_741F:
	ld b,03eh		;741f
	ld a,(0e056h)		;7421
	and a			;7424
	jr z,L_742E		;7425
	ld b,01eh		;7427
	dec a			;7429
	jr z,L_742E		;742a
	ld b,00eh		;742c
L_742E:
	ld a,(0e003h)		;742e
	and b			;7431
	ret nz			;7432
	ld a,(hl)			;7433
	inc a			;7434   ; uno mas
	cp 003h		;7435   ; y con 3 vuelve a cero
	jr c,gira_cada_sesenta_y_cuatro_cuadros_si_no		;7437
	xor a			;7439
gira_cada_sesenta_y_cuatro_cuadros_si_no:		; Dentro de gira_cada_sesenta_y_cuatro_cuadros
	ld (hl),a			;743a
	jp fija_el_movimiento_y_su_plazo		;743b
gira_a_media_velocidad:		; Lo mismo sobre 0xE16C, pero solo con el bit 6 del contador puesto, o sea la mitad del tiempo
	ld hl,0e16ch		;743e   ; HL = 0xE16C
	ld a,(0e003h)		;7441
	bit 6,a		;7444   ; el bit 6 del contador de cuadros
	jr nz,L_741F		;7446
anda_hacia_el_jugador:		; Una columna cada dieciseis cuadros: los tres bits bajos del contador tienen que ser cero y el bit 4 elige la pose, la 0x10 o la 2
	ld a,(0e185h)		;7448   ; el lado
	ld c,000h		;744b   ; C = 0 de partida
	and a			;744d
	jr z,L_7451		;744e
	inc c			;7450
L_7451:
	ld a,(0e056h)		;7451
	and a			;7454
	ld hl,0e003h		;7455
	ld a,(hl)			;7458
	jr nz,L_7462		;7459
	and 00eh		;745b
	ret nz			;745d
	bit 4,(hl)		;745e
	jr con_la_pose_dieciseis		;7460
L_7462:
	and 006h		;7462
	ret nz			;7464
	bit 3,(hl)		;7465
con_la_pose_dieciseis:		; B = 0x10
	ld b,010h		;7467   ; B = 0x10, la otra pose
	jr nz,monta_la_pose_y_anda		;7469
con_la_pose_dos:		; B = 2, y si el jugador esta al otro lado se usa la de al lado
	ld b,002h		;746b   ; B = 2, la pose de andar
monta_la_pose_y_anda:		; La pose a 0xE184, sumando uno si el jugador esta al otro lado, y la columna de 0xE181 arriba o abajo segun C
	ld a,(0e185h)		;746d   ; el lado
	and a			;7470
	ld a,b			;7471
	jr nz,monta_la_pose_y_anda_si_no		;7472
	inc a			;7474   ; al otro lado, la pose de al lado
monta_la_pose_y_anda_si_no:		; Dentro de monta_la_pose_y_anda
	ld hl,0e181h		;7475   ; HL = 0xE181, la columna
	ld (0e184h),a		;7478   ; la pose, puesta
	bit 0,c		;747b   ; el bit 0 de C decide hacia donde
	jr nz,monta_la_pose_y_anda_si_no_2		;747d
	call una_columna_a_la_derecha		;747f
	jr monta_la_pose_y_anda_si_no_3		;7482   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
monta_la_pose_y_anda_si_no_2:		; Dentro de monta_la_pose_y_anda
	call una_columna_a_la_izquierda		;7484
monta_la_pose_y_anda_si_no_3:		; Dentro de monta_la_pose_y_anda
	jp borra_y_recoloca_al_oponente		;7487   ; y a redibujarlo en el sitio nuevo
una_columna_a_la_derecha:		; Con tope en 0x1d
	ld a,(hl)			;748a
	cp 01dh		;748b   ; el tope de la derecha
	jr nc,una_columna_a_la_derecha_si_no		;748d
	inc a			;748f   ; una columna mas
una_columna_a_la_derecha_si_no:		; Dentro de una_columna_a_la_derecha
	ld (hl),a			;7490
	ret			;7491
una_columna_a_la_izquierda:		; Con tope en cero
	ld a,(hl)			;7492
	and a			;7493   ; en el borde ya no se puede seguir
	jr z,una_columna_a_la_izquierda_si_no		;7494
	dec a			;7496   ; una columna menos
una_columna_a_la_izquierda_si_no:		; Dentro de una_columna_a_la_izquierda
	ld (hl),a			;7497
	ret			;7498
lanza_el_arma:		; Solo cuando 0xE16B coincide con el umbral que 0x7516 da para 0xE056, y con 0xE16A por debajo de 3. Entonces monta el sprite que 0xE16C diga
	ld a,(0e056h)		;7499   ; la dificultad de 0xE056
	ld hl,07516h		;749c   ; elige el umbral
	call suma_a_hl		;749f   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(0e16bh)		;74a2   ; contra 0xE16B
	cp (hl)			;74a5
	ret nz			;74a6   ; sin coincidir, nada
	ld a,(0e16ah)		;74a7   ; y 0xE16A tiene que estar por debajo de 3
	cp 003h		;74aa
	ret nc			;74ac
	ld a,(0e16ch)		;74ad   ; 0xE16C dice cual de los tres
	push af			;74b0
	ld hl,0750ah		;74b1   ; la tabla de los cuatro sprites
	call indexa_una_tabla_de_punteros		;74b4   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ex de,hl			;74b7
	pop af			;74b8
	ld de,07512h		;74b9   ; y la de las cuatro alturas
	call suma_a_de		;74bc
	ld a,(de)			;74bf
	ld (hl),a			;74c0   ; la Y, escrita
	push hl			;74c1
	ld a,(0e16ch)		;74c2
	ld hl,0e194h		;74c5
	ld de,0e190h		;74c8
	and a			;74cb
	jr z,apunta_el_arma_en_marcha		;74cc
	inc hl			;74ce
	inc de			;74cf
	dec a			;74d0
	jr z,apunta_el_arma_en_marcha		;74d1
	inc hl			;74d3
	inc de			;74d4
apunta_el_arma_en_marcha:		; El lado va a 0xE194 y un uno a 0xE190, cada uno en su hueco de la terna
	ld a,(0e185h)		;74d5   ; el lado
	ld (hl),a			;74d8   ; apuntado
	ld a,001h		;74d9
	ld (de),a			;74db   ; y el arma, en marcha
	ld a,(0e16eh)		;74dc   ; la X del oponente
	ld b,a			;74df
	ld a,(hl)			;74e0
	and a			;74e1
	ld a,012h		;74e2   ; 0x12 a la derecha...
	jr z,apunta_el_arma_en_marcha_si_no		;74e4
	ld a,0eeh		;74e6   ; ...o 0x12 a la izquierda, que es el 0xEE
apunta_el_arma_en_marcha_si_no:		; Dentro de apunta_el_arma_en_marcha
	add a,b			;74e8   ; sumada a la del oponente
	pop hl			;74e9
	inc hl			;74ea
	ld (hl),a			;74eb   ; y esa es la X del sprite
el_patron_y_el_color:		; El oponente 3 usa el patron 0xe8 con color blanco; los demas el 0xc4 o el 0xe4 segun el lado, con color 6
	ld a,(0e054h)		;74ec   ; el oponente de turno
	cp 003h		;74ef   ; solo el 3 va por aqui
	jr nz,el_patron_y_el_color_si_no		;74f1
	ld a,0e8h		;74f3   ; patron 0xe8...
	ld b,00fh		;74f5   ; ...y color 0x0f, blanco
	jr escribe_el_patron_y_el_color		;74f7
el_patron_y_el_color_si_no:		; Dentro de el_patron_y_el_color
	ld a,(0e185h)		;74f9   ; el lado
	and a			;74fc
	ld a,0c4h		;74fd   ; patron 0xc4 a la derecha...
	jr z,el_patron_y_el_color_si_no_2		;74ff
	ld a,0e4h		;7501   ; ...y 0xe4 a la izquierda
el_patron_y_el_color_si_no_2:		; Dentro de el_patron_y_el_color
	ld b,006h		;7503   ; color 6
escribe_el_patron_y_el_color:		; Los dos ultimos bytes del sprite
	inc hl			;7505
	ld (hl),a			;7506   ; el patron
	inc hl			;7507
	ld (hl),b			;7508   ; y el color
	ret			;7509

; ----------------------------------------------------------------------
; DATOS tabla_de_las_cuatro_yes: Cuatro punteros a la RAM: 0xE0b0, 0xE0b4,
;   0xE0b8 y 0xE0bc, o sea el campo Y de los sprites 0 a 3 de la tabla de
;   atributos. Los indexa 0x7530 del cartucho
;   0x750a..0x7512  (8 bytes)
DATA_tabla_de_las_cuatro_yes:
	defw 0e0b0h,0e0b4h,0e0b8h,0e0bch	; 750a

; ----------------------------------------------------------------------
; DATOS cuatro_patrones: 0x84, 0x92, 0xa0 y 0xe0, que 0x7538 del cartucho
;   indexa y escribe donde apunte HL
;   0x7512..0x7516  (4 bytes)
DATA_cuatro_patrones:
	defb 084h,092h,0a0h,0e0h	; 7512

; ----------------------------------------------------------------------
; DATOS cuatro_umbrales_a_comparar: 0x0B, 0x09, 0x09 y 0x09 (en el listado del
;   cartucho, 0x0B, 0x09, 0x08 y 0x03): los comparan con 0xE16B las rutinas
;   que los indexan, y vuelven si no coincide
;   0x7516..0x751a  (4 bytes)
DATA_cuatro_umbrales_a_comparar:
	defb 00bh,009h,009h,009h	; 7516

; ======================================================================
; CODIGO 0x751a..0x75ad  (147 bytes)
; ======================================================================


mueve_las_tres_armas:		; Baja 0xE127 si no esta a cero y luego pasa por los tres proyectiles, cada uno con su sprite, su lado y su estado
	ld a,(0e127h)		;751a   ; 0xE127
	and a			;751d
	jr z,mueve_las_tres_armas_si_no		;751e
	dec a			;7520   ; un cuadro menos
	ld (0e127h),a		;7521
mueve_las_tres_armas_si_no:		; Dentro de mueve_las_tres_armas
	ld hl,0e0b1h		;7524   ; el primero: sprite 0xE0B1
	ld a,(0e194h)		;7527
	ld de,0e190h		;752a
	call mueve_un_arma		;752d
	ld hl,0e0b5h		;7530   ; el segundo: sprite 0xE0B5
	ld a,(0e195h)		;7533
	ld de,0e191h		;7536
	call mueve_un_arma		;7539
	ld hl,0e0b9h		;753c   ; y el tercero: sprite 0xE0B9
	ld a,(0e196h)		;753f
	ld de,0e192h		;7542
mueve_un_arma:		; Con el estado a cero no hay arma. El 4 y el 3 la dejan quieta con el patron 0xdc o 0xf4 en blanco; los demas la mueven
	ld b,a			;7545   ; B = el lado
	ld a,(de)			;7546   ; el estado
	and a			;7547
	ret z			;7548   ; a cero, no hay arma
	cp 004h		;7549   ; el estado 4...
	jr nz,mueve_un_arma_si_no		;754b
	ld b,00ah		;754d   ; ...cuenta hasta 0x0a con el patron 0xdc
	ld a,0dch		;754f
	jr la_deja_quieta		;7551
mueve_un_arma_si_no:		; Dentro de mueve_un_arma
	cp 003h		;7553   ; el estado 3...
	jr nz,mira_si_se_borra		;7555
	ld b,003h		;7557   ; ...hasta 3 con el patron 0xf4
	ld a,0f4h		;7559
la_deja_quieta:		; Escribe el patron y el color blanco, y baja el estado cuando 0xE127 llega a la cuenta
	inc hl			;755b
	ld (hl),a			;755c   ; el patron
	inc hl			;755d
	ld a,00fh		;755e   ; color 0x0f, blanco
	ld (hl),a			;7560
	ld a,(0e127h)		;7561   ; 0xE127 contra la cuenta
	cp b			;7564
	ret nc			;7565
	ex de,hl			;7566
	dec (hl)			;7567   ; y un estado menos
	ex de,hl			;7568
	ret			;7569
mira_si_se_borra:		; El estado 2 la borra: patron a cero, estado a cero y la Y a 0xE0, fuera de pantalla
	cp 002h		;756a   ; el estado 2...
	jr nz,la_hace_volar		;756c
	xor a			;756e
	ld (hl),a			;756f   ; ...borra el patron...
	jr el_arma_se_sale		;7570
la_hace_volar:		; Salvo en el oponente 1, el patron alterna entre 0xe8 y 0xec con el bit 1 del contador de cuadros, que es lo que la hace girar
	ld a,(0e054h)		;7572   ; el oponente de turno
	dec a			;7575   ; el 1 no cambia de patron
	jr z,tres_pixeles_por_cuadro		;7576
	inc hl			;7578
	ld a,(0e003h)		;7579   ; el contador de cuadros
	bit 1,a		;757c   ; su bit 1 alterna...
	ld a,0e8h		;757e   ; ...entre el patron 0xe8...
	jr z,la_hace_volar_si_no		;7580
	ld a,0ech		;7582   ; ...y el 0xec
la_hace_volar_si_no:		; Dentro de la_hace_volar
	ld (hl),a			;7584
	dec hl			;7585
tres_pixeles_por_cuadro:		; Hacia la derecha con el lado a cero y hacia la izquierda si no, tres pixeles cada vez, hasta 0xf8 por un borde y 5 por el otro
	ld a,b			;7586
	and a			;7587   ; el lado manda
	jr nz,tres_pixeles_por_cuadro_si_no		;7588
	inc (hl)			;758a   ; tres pixeles a la derecha
	inc (hl)			;758b
	ld a,(0e056h)		;758c
	and a			;758f
	jr z,L_7593		;7590
	inc (hl)			;7592
L_7593:
	ld a,(hl)			;7593
	cp 0f8h		;7594   ; y el borde, en 0xf8
	ret c			;7596
	jr el_arma_se_sale		;7597
tres_pixeles_por_cuadro_si_no:		; Dentro de tres_pixeles_por_cuadro
	dec (hl)			;7599   ; tres pixeles a la izquierda
	dec (hl)			;759a
	ld a,(0e056h)		;759b
	and a			;759e
	jr z,L_75A2		;759f
	dec (hl)			;75a1
L_75A2:
	ld a,(hl)			;75a2
	cp 005h		;75a3   ; con el borde en 5
	ret nc			;75a5
el_arma_se_sale:		; Y a 0xE0, fuera de pantalla, y el estado a cero
	ld a,0e0h		;75a6   ; fuera de pantalla
	dec hl			;75a8
	ld (hl),a			;75a9
	xor a			;75aa
	ld (de),a			;75ab   ; y el estado, borrado
	ret			;75ac

; ----------------------------------------------------------------------
; DATOS tabla_de_poses_oponente_3: Los 18 punteros que 0x5553 del cartucho
;   indexa por 0xE184 para el oponente 3. El primer destino es 0x75D1, que es
;   justo donde acaba la tabla (con sus punteros recolocados)
;   0x75ad..0x75d1  (36 bytes)
DATA_tabla_de_poses_oponente_3:
	defb 0d1h,075h,0e5h,075h,0ech,075h,002h,076h,009h,076h,01dh,076h,024h,076h,03fh,076h	; 75ad  .u.u.u.v.v.v$v?v
	defb 024h,076h,03fh,076h,046h,076h,060h,076h,067h,076h,07dh,076h,084h,076h,093h,076h	; 75bd  $v?vFv`vgv}v.v.v
	defb 09ah,076h,0b1h,076h	; 75cd

; ----------------------------------------------------------------------
; DATOS pose_oponente_3_7645: 20 bytes, largo. Indice 0 de la tabla de 0x7621
;   del cartucho
;   0x75d1..0x75e5  (20 bytes)
DATA_pose_oponente_3_7645:
	defb 0f6h,0f6h,0f1h,004h,0feh,000h,004h,004h,010h,011h,088h,000h,0f3h,012h,000h,0f3h,015h,000h,0f4h,018h	; 75d1  ....................

; ----------------------------------------------------------------------
; DATOS pose_oponente_3_7659: 7 bytes, corto. Indice 1 de la tabla de 0x7621
;   del cartucho (con sus punteros recolocados)
;   0x75e5..0x75ec  (7 bytes)
DATA_pose_oponente_3_7659:
	defb 002h,00ah,0f6h,00ah,0feh,0d6h,075h	; 75e5

; ----------------------------------------------------------------------
; DATOS pose_oponente_3_7660: 22 bytes, largo. Indice 2 de la tabla de 0x7621
;   del cartucho
;   0x75ec..0x7602  (22 bytes)
DATA_pose_oponente_3_7660:
	defb 0f6h,0f6h,0f1h,004h,0fdh,000h,004h,005h,01ch,01dh,011h,088h,0e2h,01eh,043h,014h,0e2h,0f3h,015h,0e2h,0f4h,018h	; 75ec  ..............C.......

; ----------------------------------------------------------------------
; DATOS pose_oponente_3_7676: 7 bytes, corto. Indice 3 de la tabla de 0x7621
;   del cartucho (con sus punteros recolocados)
;   0x7602..0x7609  (7 bytes)
DATA_pose_oponente_3_7676:
	defb 002h,00ah,0f6h,00ah,0feh,0f1h,075h	; 7602

; ----------------------------------------------------------------------
; DATOS pose_oponente_3_767d: 20 bytes, largo. Indice 4 de la tabla de 0x7621
;   del cartucho
;   0x7609..0x761d  (20 bytes)
DATA_pose_oponente_3_767d:
	defb 0e6h,0eah,0f0h,0f0h,0fch,0ffh,005h,004h,0e2h,022h,000h,010h,01fh,020h,021h,0f8h,023h,0e2h,02bh,000h	; 7609  ........."... !.#.+.

; ----------------------------------------------------------------------
; DATOS pose_oponente_3_7691: 7 bytes, corto. Indice 5 de la tabla de 0x7621
;   del cartucho
;   0x761d..0x7624  (7 bytes)
DATA_pose_oponente_3_7691:
	defb 012h,00eh,00ah,00ah,000h,00eh,076h	; 761d

; ----------------------------------------------------------------------
; DATOS pose_oponente_3_7698: 27 bytes, largo. Indice 6, 8 de la tabla de
;   0x7621 del cartucho
;   0x7624..0x763f  (27 bytes)
DATA_pose_oponente_3_7698:
	defb 0e6h,0eah,0f0h,0f0h,0fch,0ffh,082h,0e0h,005h,004h,0e2h,022h,000h,010h,01fh,020h,021h,02eh,02fh,025h,026h,0e2h,029h,02ah,0e2h,02bh,000h	; 7624  ..........."... !./%&.)*.+.

; ----------------------------------------------------------------------
; DATOS pose_oponente_3_76b3: 7 bytes, corto. Indice 7, 9 de la tabla de
;   0x7621 del cartucho
;   0x763f..0x7646  (7 bytes)
DATA_pose_oponente_3_76b3:
	defb 012h,00eh,00ah,00ah,000h,029h,076h	; 763f

; ----------------------------------------------------------------------
; DATOS pose_oponente_3_76ba: 26 bytes, largo. Indice 10 de la tabla de 0x7621
;   del cartucho
;   0x7646..0x7660  (26 bytes)
DATA_pose_oponente_3_76ba:
	defb 0eeh,0e8h,0eah,0eah,0fch,0ffh,081h,0e0h,005h,004h,000h,09ah,0e2h,099h,098h,01fh,0a4h,09eh,09dh,031h,030h,0a2h,0a1h,0e3h,0a3h,0e2h	; 7646  ...................10.....

; ----------------------------------------------------------------------
; DATOS pose_oponente_3_76d4: 7 bytes, corto. Indice 11 de la tabla de 0x7621
;   del cartucho
;   0x7660..0x7667  (7 bytes)
DATA_pose_oponente_3_76d4:
	defb 00ah,00fh,010h,010h,000h,04bh,076h	; 7660

; ----------------------------------------------------------------------
; DATOS pose_oponente_3_76db: 22 bytes, largo. Indice 12 de la tabla de 0x7621
;   del cartucho
;   0x7667..0x767d  (22 bytes)
DATA_pose_oponente_3_76db:
	defb 0f0h,0e5h,0e0h,0e6h,0fbh,001h,071h,083h,0deh,003h,005h,000h,010h,01fh,032h,0e2h,012h,013h,033h,000h,0f5h,034h	; 7667  ......q.......2...3..4

; ----------------------------------------------------------------------
; DATOS pose_oponente_3_76f1: 7 bytes, corto. Indice 13 de la tabla de 0x7621
;   del cartucho
;   0x767d..0x7684  (7 bytes)
DATA_pose_oponente_3_76f1:
	defb 002h,013h,01ah,014h,000h,06ch,076h	; 767d

; ----------------------------------------------------------------------
; DATOS pose_oponente_3_76f8: 15 bytes, largo. Indice 14 de la tabla de 0x7621
;   del cartucho
;   0x7684..0x7693  (15 bytes)
DATA_pose_oponente_3_76f8:
	defb 000h,000h,000h,000h,0fdh,002h,002h,005h,0e2h,039h,01fh,088h,034h,0f4h,03ah	; 7684  .........9..4.:

; ----------------------------------------------------------------------
; DATOS pose_oponente_3_7707: 7 bytes, corto. Indice 15 de la tabla de 0x7621
;   del cartucho
;   0x7693..0x769a  (7 bytes)
DATA_pose_oponente_3_7707:
	defb 000h,000h,000h,000h,0feh,089h,076h	; 7693

; ----------------------------------------------------------------------
; DATOS pose_oponente_3_770e: 23 bytes, largo. Indice 16 de la tabla de 0x7621
;   del cartucho
;   0x769a..0x76b1  (23 bytes)
DATA_pose_oponente_3_770e:
	defb 0eeh,0eeh,0f0h,0f6h,0fch,000h,004h,004h,01ch,01dh,011h,088h,000h,01eh,043h,014h,000h,03eh,016h,03fh,000h,0f3h,040h	; 769a  ..............C..>.?..@

; ----------------------------------------------------------------------
; DATOS pose_oponente_3_7725_76B1: parte (0x772A-0x7758 del cartucho) de
;   pose_oponente_3_7725: 51 bytes, largo. Indice 17 de la tabla de 0x7621 del
;   cartucho (el ultimo, que llega hasta donde acaba el bloque) (con 34 bytes
;   distintos del cartucho)
;   0x76b1..0x76df  (46 bytes)
DATA_pose_oponente_3_7725_76B1:
	defb 00ah,00ch,006h,00ah,000h,09fh,076h,0c8h,076h,0cbh,076h,0ceh,076h,0ceh,076h,0d1h,076h,0d4h,076h,0d7h,076h,0dbh,076h,002h,000h,002h,002h,000h,004h,002h,000h,008h,002h,010h,00ch,002h,010h,00ah,002h,010h,008h,002h,006h,006h,006h,006h	; 76b1  ......v.v.v.v.v.v.v.v.v.......................

; ======================================================================
; CODIGO 0x76df..0x770e  (47 bytes)
; ======================================================================


el_cuadro_del_quinto_oponente:		; Con 0xE1D0 puesto se va a 0x7796; si no, y con 0xE16B puesto, elige movimiento con la lista de 0x793A
	ld hl,0e1d0h		;76df   ; HL = 0xE1D0
	ld a,(hl)			;76e2
	and a			;76e3
	jp nz,el_movimiento_largo_del_quinto		;76e4   ; puesto: por el otro camino
	ld a,(0e16bh)		;76e7   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | el plazo del movimiento
	and a			;76ea
	jp z,mira_donde_esta		;76eb
	ld hl,0793ah		;76ee   ; la lista de este oponente
	call L_548E		;76f1
	jp borra_y_recoloca_al_oponente		;76f4
L_76F7:
	inc a			;76f7
	ld (hl),e			;76f8
	ld (hl),e			;76f9
	ld (hl),e			;76fa
	ex af,af'			;76fb   ; DISCO: cambia
	ld (hl),a			;76fc
	dec b			;76fd
	ld (hl),a			;76fe
	dec bc			;76ff
	ld (hl),h			;7700
	ld h,d			;7701
	ld (hl),a			;7702
	ld c,b			;7703
	ld (hl),h			;7704
el_cuadro_del_quinto_oponente_si_no:		; Dentro de el_cuadro_del_quinto_oponente
	call el_cuadro_del_primer_oponente_otra_vuelta		;7705   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
el_cuadro_del_quinto_oponente_si_no_2:		; Dentro de el_cuadro_del_quinto_oponente
	call que_golpe_cuenta		;7708
	call despacha_por_la_tabla_de_al_lado		;770b

; ----------------------------------------------------------------------
; DATOS tabla_de_saltos_770e: Tabla de saltos de la despachadora 0x4037 tras
;   el call de 0x770B: 6 punteros a rutinas (0x6C66, 0x771A, 0x772F, 0x773F,
;   0x774F, 0x73C3)
;   0x770e..0x771a  (12 bytes)
DATA_tabla_de_saltos_770e:
	defb 066h,06ch,01ah,077h,02fh,077h,03fh,077h,04fh,077h,0c3h,073h	; 770e  fl.w/w?wOw.s

; ======================================================================
; CODIGO 0x771a..0x7762  (72 bytes)
; ======================================================================


caracter_7793:		; Pide un numero de 0 a 3 y reparte: el 1 a 0x73BF, el 2 a 0x772A, el 3 a 0x73C7, y el 0 a 0x73B9
	call saca_un_numero_al_azar		;771a   ; DISCO: cambia | el azar, de 0 a 3
	dec a			;771d
	jp z,pide_el_movimiento_seis		;771e   ; el 1, a 0x73BF
	dec a			;7721
	jr z,pide_el_movimiento_tres		;7722   ; el 2, a 0x772A
	dec a			;7724
	jp z,pide_el_movimiento_cinco		;7725   ; el 3, a 0x73C7
L_7728:
	jr L_773C		;7728
pide_el_movimiento_tres:		; A = 3 y al plazo de 0x73C9
	ld a,003h		;772a
	jp L_73C9		;772c
caracter_77a9:		; Pide un numero de 0 a 3 y reparte: el 1 a 0x73C7, el 2 a 0x772A, el 3 a 0x73C3, y el 0 a 0x73B9
	call saca_un_numero_al_azar		;772f   ; el azar, de 0 a 3
	dec a			;7732
	jp z,pide_el_movimiento_cinco		;7733   ; el 1, a 0x73C7
	dec a			;7736
	jr z,pide_el_movimiento_tres		;7737   ; el 2, a 0x772A
	dec a			;7739
	jr z,L_774C		;773a
L_773C:
	jp pide_cuatro_cuadros_de_espera		;773c   ; y el 0, a 0x73B9
caracter_77ba:		; Pide un numero de 0 a 3 y reparte: el 1 a 0x73C7, el 2 a 0x772A, el 3 a 0x73B9, y el 0 a 0x73C3
	call saca_un_numero_al_azar		;773f   ; el azar, de 0 a 3
	dec a			;7742
	jp z,pide_el_movimiento_cinco		;7743   ; el 1, a 0x73C7
	dec a			;7746
	jr z,pide_el_movimiento_tres		;7747   ; el 2, a 0x772A
	dec a			;7749
	jr z,L_773C		;774a
L_774C:
	jp pide_el_movimiento_cuatro		;774c
L_774F:
	call saca_un_numero_al_azar		;774f
	dec a			;7752
	jr z,pide_el_movimiento_tres		;7753
	dec a			;7755
	jr z,L_774C		;7756
	dec a			;7758
	jr z,L_7728		;7759
	ld hl,0e003h		;775b
	ld a,020h		;775e
	jr $+25		;7760

; ----------------------------------------------------------------------
; DATOS tabla_de_submodos_escenario_4_771B (tramo): parte (0x778A-0x77E8 del
;   cartucho) de tabla_de_submodos_escenario_4: La que despacha 0x7784 del
;   cartucho. Los 6 punteros: 0x6C66 0x7793 del cartucho 0x77A9 del cartucho
;   0x77BA del cartucho 0x77CB del cartucho 0x73C3 (con 88 bytes distintos del
;   cartucho)
;   0x7762..0x7779  (23 bytes)  de 0x771b..0x7779 (94 bytes)
DATA_tabla_de_submodos_escenario_4_771B_7762:
	defb 006h,03eh,03ah,056h,0e0h,0a7h,028h,007h,006h,01eh,03dh,028h,002h,006h,00eh,021h	; 7762  .>:V..(...=(...!
	defb 003h,0e0h,07eh,0a0h,0c0h,03eh,028h	; 7772

; ======================================================================
; CODIGO 0x7779..0x77ef  (118 bytes)
; ======================================================================


arranca_el_movimiento_del_quinto:		; Deja A en 0xE1d0 y, segun el bit 6 del dato, pone 1 o 0 en 0xE1d2
	ld (0e1d0h),a		;7779   ; el movimiento, apuntado
	ld a,(hl)			;777c
	bit 7,a		;777d
	ld a,000h		;777f
	jr z,apunta_el_lado_y_el_tipo		;7781
	inc a			;7783
apunta_el_lado_y_el_tipo:		; 0xE1D2 con lo que traiga A, el lado en 0xE1D1, y los dos bits que quedan tras dos rotaciones, en 0xE155
	ld (0e1d2h),a		;7784   ; el tipo
	ld a,(0e185h)		;7787   ; el lado en que esta el jugador
	ld (0e1d1h),a		;778a
	ld a,(hl)			;778d
	rlca			;778e   ; dos rotaciones...
	rlca			;778f
	and 003h		;7790   ; ...y sus dos bits bajos
	ld (0e155h),a		;7792   ; a 0xE155
	ret			;7795
el_movimiento_largo_del_quinto:		; Baja la cuenta y, con ella por encima de 0x20, sigue por 0x77E1; si no, la compara con el umbral que 0x77EF da para 0xE155
	dec a			;7796   ; un cuadro menos
	ld (hl),a			;7797
	push af			;7798
	ld a,(0e155h)		;7799   ; 0xE155 elige el umbral
	ld hl,077efh		;779c   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | la tabla de los cuatro
	call suma_a_hl		;779f
	pop af			;77a2
	cp 020h		;77a3   ; por encima de 0x20, otro camino
	jr c,el_movimiento_largo_del_quinto_si_no		;77a5
	ld b,000h		;77a7
	jr el_quinto_se_mueve_por_aqui		;77a9
el_movimiento_largo_del_quinto_si_no:		; Dentro de el_movimiento_largo_del_quinto
	cp (hl)			;77ab   ; contra el umbral
	jr nc,L_77B2		;77ac
	ld b,002h		;77ae
	jr el_quinto_se_mueve_por_aqui		;77b0
L_77B2:
	ld a,(0e056h)		;77b2
	and a			;77b5
	jr nz,L_77BE		;77b6
el_quinto_se_mueve:		; Uno de cada cuatro cuadros: la columna de 0xE181 sube o baja segun 0xE1D1, con sus topes
	ld a,(0e003h)		;77b8   ; el contador de cuadros
	and 002h		;77bb   ; su bit 1: uno de cada cuatro
	ret nz			;77bd
L_77BE:
	ld hl,0e181h		;77be   ; HL = 0xE181, la columna
	ld a,(0e1d1h)		;77c1   ; el lado
	and a			;77c4
	jr nz,el_quinto_se_mueve_si_no_2		;77c5
	ld a,(hl)			;77c7
	cp 01dh		;77c8   ; el tope de la derecha
	jr nc,el_quinto_se_mueve_si_no		;77ca
	inc a			;77cc   ; una columna mas
el_quinto_se_mueve_si_no:		; Dentro de el_quinto_se_mueve
	ld (hl),a			;77cd
	jr el_quinto_se_mueve_si_no_4		;77ce
el_quinto_se_mueve_si_no_2:		; Dentro de el_quinto_se_mueve
	ld a,(hl)			;77d0
	cp 002h		;77d1
	jr c,el_quinto_se_mueve_si_no_3		;77d3
	dec a			;77d5
el_quinto_se_mueve_si_no_3:		; Dentro de el_quinto_se_mueve
	ld (hl),a			;77d6
el_quinto_se_mueve_si_no_4:		; Dentro de el_quinto_se_mueve
	ld a,(0e1d2h)		;77d7
	and a			;77da
	ld b,012h		;77db
	jr z,el_quinto_se_mueve_por_aqui		;77dd
	ld b,00ch		;77df
el_quinto_se_mueve_por_aqui:		; Dentro de el_quinto_se_mueve
	ld a,(0e1d1h)		;77e1
	and a			;77e4
	jr nz,el_quinto_se_mueve_si_no_5		;77e5
	inc b			;77e7
el_quinto_se_mueve_si_no_5:		; Dentro de el_quinto_se_mueve
	ld a,b			;77e8
	ld (0e184h),a		;77e9
	jp borra_y_recoloca_al_oponente		;77ec

; ----------------------------------------------------------------------
; DATOS cuatro_umbrales_del_quinto_77EF: parte (0x7858-0x7884 del cartucho) de
;   cuatro_umbrales_del_quinto: 0x03, 0x08, 0x0e y 0x15, que 0x780E del
;   cartucho indexa antes de comparar A con 0x20 (con sus punteros
;   recolocados)
;   0x77ef..0x781b  (44 bytes)
DATA_cuatro_umbrales_del_quinto_77EF:
	defb 003h,008h,00eh,015h,04eh,078h,060h,078h,01bh,078h,02ch,078h,0a3h,078h,0bch,078h	; 77ef  ....Nx`x.x,x.x.x	DISCO: datos distintos del cartucho (desde 0x77EF, 4 bytes)
	defb 067h,078h,07fh,078h,086h,078h,09ch,078h,0fbh,078h,016h,079h,0c3h,078h,0d8h,078h	; 77ff  gx.x.x.x.x.y.x.x
	defb 01dh,079h,033h,079h,033h,078h,047h,078h,0dfh,078h,0f4h,078h	; 780f  .y3y3xGx.x.x

; ----------------------------------------------------------------------
; DATOS pose_oponente_4_7884: 17 bytes, largo. Indice 2 de la tabla de 0x785C
;   del cartucho
;   0x781b..0x782c  (17 bytes)
DATA_pose_oponente_4_7884:
	defb 0fah,0fah,0f3h,004h,0fdh,000h,004h,005h,0e2h,0f8h,010h,000h,0f4h,018h,000h,0f4h,01ch	; 781b  .................

; ----------------------------------------------------------------------
; DATOS pose_oponente_4_7895: 7 bytes, corto. Indice 3 de la tabla de 0x785C
;   del cartucho
;   0x782c..0x7833  (7 bytes)
DATA_pose_oponente_4_7895:
	defb 0feh,0feh,0f6h,007h,0feh,020h,078h	; 782c

; ----------------------------------------------------------------------
; DATOS pose_oponente_4_789c: 20 bytes, largo. Indice 16 de la tabla de 0x785C
;   del cartucho
;   0x7833..0x7847  (20 bytes)
DATA_pose_oponente_4_789c:
	defb 0f2h,0f2h,0f0h,0fch,0fch,000h,004h,005h,0e2h,0f8h,010h,000h,020h,0f3h,019h,000h,021h,022h,01eh,01fh	; 7833  ............ ...!"..

; ----------------------------------------------------------------------
; DATOS pose_oponente_4_78b0: 7 bytes, corto. Indice 17 de la tabla de 0x785C
;   del cartucho
;   0x7847..0x784e  (7 bytes)
DATA_pose_oponente_4_78b0:
	defb 006h,006h,0feh,00ah,0ffh,038h,078h	; 7847

; ----------------------------------------------------------------------
; DATOS pose_oponente_4_78b7: 18 bytes, largo. Indice 0 de la tabla de 0x785C
;   del cartucho
;   0x784e..0x7860  (18 bytes)
DATA_pose_oponente_4_78b7:
	defb 0fah,0fah,004h,004h,0ffh,000h,004h,003h,010h,0f3h,023h,016h,026h,0f3h,019h,027h,01eh,01fh	; 784e  ..........#.&..'..

; ----------------------------------------------------------------------
; DATOS pose_oponente_4_78c9: 7 bytes, corto. Indice 1 de la tabla de 0x785C
;   del cartucho
;   0x7860..0x7867  (7 bytes)
DATA_pose_oponente_4_78c9:
	defb 0feh,0feh,0f6h,0f4h,0feh,053h,078h	; 7860

; ----------------------------------------------------------------------
; DATOS pose_oponente_4_78d0: 24 bytes, largo. Indice 6 de la tabla de 0x785C
;   del cartucho
;   0x7867..0x787f  (24 bytes)
DATA_pose_oponente_4_78d0:
	defb 0f2h,0f2h,0f8h,0f8h,0fch,000h,081h,0e2h,004h,005h,028h,029h,010h,011h,000h,0f5h,02ah,000h,0f3h,02fh,0e3h,032h,033h,000h	; 7867  ..........()....*../.23.

; ----------------------------------------------------------------------
; DATOS pose_oponente_4_78e8: 7 bytes, corto. Indice 7 de la tabla de 0x785C
;   del cartucho
;   0x787f..0x7886  (7 bytes)
DATA_pose_oponente_4_78e8:
	defb 006h,006h,002h,002h,0ffh,06ch,078h	; 787f

; ----------------------------------------------------------------------
; DATOS pose_oponente_4_78ef: 22 bytes, largo. Indice 8 de la tabla de 0x785C
;   del cartucho
;   0x7886..0x789c  (22 bytes)
DATA_pose_oponente_4_78ef:
	defb 0eah,0eah,0e3h,0f8h,0fch,000h,081h,0e2h,004h,004h,034h,035h,011h,000h,036h,037h,02dh,02eh,0f6h,018h,038h,033h	; 7886  ..........45..67-...83

; ----------------------------------------------------------------------
; DATOS pose_oponente_4_7905: 7 bytes, corto. Indice 9 de la tabla de 0x785C
;   del cartucho
;   0x789c..0x78a3  (7 bytes)
DATA_pose_oponente_4_7905:
	defb 00eh,00eh,017h,008h,000h,08bh,078h	; 789c

; ----------------------------------------------------------------------
; DATOS pose_oponente_4_790c: 25 bytes, largo. Indice 4 de la tabla de 0x785C
;   del cartucho
;   0x78a3..0x78bc  (25 bytes)
DATA_pose_oponente_4_790c:
	defb 0f2h,0f2h,0f2h,0f8h,0fbh,001h,073h,083h,0dch,003h,006h,0e2h,034h,035h,011h,0e2h,039h,03ah,037h,02dh,02eh,0f4h,03bh,031h,03fh	; 78a3  ......s.....45..9:7-...1?

; ----------------------------------------------------------------------
; DATOS pose_oponente_4_7925: 7 bytes, corto. Indice 5 de la tabla de 0x785C
;   del cartucho (con sus punteros recolocados)
;   0x78bc..0x78c3  (7 bytes)
DATA_pose_oponente_4_7925:
	defb 006h,006h,002h,008h,0ffh,0a8h,078h	; 78bc

; ----------------------------------------------------------------------
; DATOS pose_oponente_4_792c: 21 bytes, largo. Indice 12 de la tabla de 0x785C
;   del cartucho
;   0x78c3..0x78d8  (21 bytes)
DATA_pose_oponente_4_792c:
	defb 0eah,000h,000h,000h,0fch,0ffh,076h,081h,0e2h,002h,007h,034h,035h,0f5h,040h,036h,045h,02dh,0f3h,046h,000h	; 78c3  ......v....45.@6E-.F.

; ----------------------------------------------------------------------
; DATOS pose_oponente_4_7941: 7 bytes, corto. Indice 13 de la tabla de 0x785C
;   del cartucho (con sus punteros recolocados)
;   0x78d8..0x78df  (7 bytes)
DATA_pose_oponente_4_7941:
	defb 00eh,006h,000h,000h,0fdh,0c8h,078h	; 78d8

; ----------------------------------------------------------------------
; DATOS pose_oponente_4_7948: 21 bytes, largo. Indice 18 de la tabla de 0x785C
;   del cartucho
;   0x78df..0x78f4  (21 bytes)
DATA_pose_oponente_4_7948:
	defb 000h,0eah,000h,000h,0fch,001h,075h,082h,0e2h,002h,007h,034h,035h,0f5h,040h,036h,045h,02dh,0f3h,046h,000h	; 78df  ......u....45.@6E-.F.

; ----------------------------------------------------------------------
; DATOS pose_oponente_4_795d: 7 bytes, corto. Indice 19 de la tabla de 0x785C
;   del cartucho (con sus punteros recolocados)
;   0x78f4..0x78fb  (7 bytes)
DATA_pose_oponente_4_795d:
	defb 002h,011h,000h,000h,0fdh,0e4h,078h	; 78f4

; ----------------------------------------------------------------------
; DATOS pose_oponente_4_7964: 27 bytes, largo. Indice 10 de la tabla de 0x785C
;   del cartucho
;   0x78fb..0x7916  (27 bytes)
DATA_pose_oponente_4_7964:
	defb 0f2h,0f2h,0f8h,0f8h,0fbh,000h,082h,0ddh,004h,006h,0e2h,034h,035h,011h,0e2h,039h,03ah,037h,02dh,02eh,0f4h,03bh,031h,0e4h,032h,033h,000h	; 78fb  ...........45..9:7-...1.23.

; ----------------------------------------------------------------------
; DATOS pose_oponente_4_797f: 7 bytes, corto. Indice 11 de la tabla de 0x785C
;   del cartucho
;   0x7916..0x791d  (7 bytes)
DATA_pose_oponente_4_797f:
	defb 004h,006h,002h,002h,0ffh,000h,079h	; 7916

; ----------------------------------------------------------------------
; DATOS pose_oponente_4_7986: 22 bytes, largo. Indice 14 de la tabla de 0x785C
;   del cartucho
;   0x791d..0x7933  (22 bytes)
DATA_pose_oponente_4_7986:
	defb 000h,000h,000h,000h,0feh,001h,003h,005h,000h,049h,000h,0c1h,0e2h,04ah,04bh,0c2h,000h,04ch,04dh,00eh,0c5h,0c4h	; 791d  .........I...JK..LM...

; ----------------------------------------------------------------------
; DATOS pose_oponente_4_799c: 27 bytes, largo. Indice 15 de la tabla de 0x785C
;   del cartucho (el ultimo, que llega hasta donde acaba el bloque) (con 16
;   bytes distintos del cartucho)
;   0x7933..0x794e  (27 bytes)
DATA_pose_oponente_4_799c:
	defb 000h,000h,000h,000h,0feh,022h,079h,0adh,072h,0d7h,076h,0cbh,076h,0d4h,076h,0cbh,076h,0adh,072h,0d7h,076h,00eh,06eh,002h,010h,00ah,002h	; 7933  ....."y.r.v.v.v.v.r.v.n....

; ======================================================================
; CODIGO 0x794e..0x7a13  (197 bytes)
; ======================================================================


un_cuadro_de_bonus:		; Lo que corre en vez del oponente. Suelta objetos, los mueve y los comprueba; cuando los tres huecos estan libres y el contador de 0xE270 llega a 0x14, cierra la fase
	call mira_si_toca_soltar		;794e   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | suelta lo que toque
	call mueve_los_tres_objetos		;7951
	call mira_si_les_dan		;7954
	call vuelca_los_tres_objetos		;7957
	ld a,(0e270h)		;795a   ; el contador de la fase
	cp 014h		;795d   ; hasta 0x14 no se cierra
	ret c			;795f
	ld a,(0e250h)		;7960   ; el primer hueco...
	ld hl,0e258h		;7963   ; ...el segundo...
	or (hl)			;7966
	ld l,060h		;7967
	or (hl)			;7969   ; ...y el tercero
	ret nz			;796a   ; con alguno ocupado, todavia no
	ld a,002h		;796b
	ld (0e110h),a		;796d   ; modo 2
	ld a,092h		;7970   ; A = 0x92, la melodia
	call 0c829h		;7972   ; DISCO: al gancho (suena) en vez de `call pon_la_melodia`
	ld a,0d0h		;7975
	ld (0e004h),a		;7977   ; y plazo de 0xD0
	ret			;797a
mira_si_toca_soltar:		; Solo con 0xE273 por debajo de 2 y el contador de 0xE270 por debajo de 0x14; en el contador 1 hace falta ademas que se agote 0xE272
	ld a,(0e273h)		;797b   ; 0xE273 tiene que estar por debajo de 2
	cp 002h		;797e
	ret nc			;7980
	ld a,(0e270h)		;7981   ; el contador de la fase
	cp 014h		;7984   ; y por debajo de 0x14
	ret nc			;7986
	dec a			;7987   ; en el 1...
	jr nz,elige_el_objeto		;7988
	ld hl,0e272h		;798a
	dec (hl)			;798d   ; ...se espera a que 0xE272 se agote
	ret nz			;798e
elige_el_objeto:		; Los tres bits bajos de 0xE057 por veinte, mas el contador de 0xE270, y el resultado a la mitad: la parte entera indexa la tabla de 0x7A13 y el acarreo elige nibble alto o bajo
	ld hl,0e057h		;798f   ; HL = 0xE057
	ld a,(hl)			;7992
	and 007h		;7993   ; sus tres bits bajos
	add a,a			;7995   ; por cuatro...
	add a,a			;7996
	ld c,a			;7997
	add a,a			;7998   ; ...por dieciseis...
	add a,a			;7999
	add a,c			;799a   ; ...y sumando: por veinte
	ld hl,0e270h		;799b
	add a,(hl)			;799e   ; mas el contador de la fase
	rra			;799f   ; a la mitad, y el resto al acarreo
	push af			;79a0
	and 07fh		;79a1
	ld hl,07a13h		;79a3   ; la tabla de los objetos
	call suma_a_hl		;79a6   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	pop af			;79a9
	ld a,(hl)			;79aa
	jr c,monta_el_objeto		;79ab   ; con acarreo, el nibble bajo
	rra			;79ad   ; y sin el, cuatro rotaciones: el alto
	rra			;79ae
	rra			;79af
	rra			;79b0
monta_el_objeto:		; Los dos bits bajos del nibble eligen hueco -de ocho en ocho a partir de 0xE250- y patron: 0x7f, 0x8f o 0x9f. Si el hueco esta ocupado no se suelta nada
	and 00fh		;79b1   ; el nibble
	ld c,a			;79b3
	and 003h		;79b4   ; sus dos bits bajos...
	add a,a			;79b6   ; ...por ocho, que es lo que ocupa un hueco
	add a,a			;79b7
	add a,a			;79b8
	ld hl,0e250h		;79b9   ; HL = 0xE250, el primer hueco
	call suma_a_hl		;79bc
	ld a,(hl)			;79bf
	and a			;79c0   ; ocupado: no se suelta
	ret nz			;79c1
	ld (hl),001h		;79c2   ; y si no, se marca
	inc l			;79c4
	ld a,c			;79c5
	and 003h		;79c6
	ld b,07fh		;79c8   ; patron 0x7f...
	dec a			;79ca
	jr nz,monta_el_objeto_si_no		;79cb
	ld b,08fh		;79cd   ; ...0x8f...
monta_el_objeto_si_no:		; Dentro de monta_el_objeto
	dec a			;79cf
	jr nz,la_altura_y_la_velocidad		;79d0
	ld b,09fh		;79d2   ; ...o 0x9f
la_altura_y_la_velocidad:		; El bit 2 del nibble da la altura -2 o 0xf0- y ademas cambia el signo de la velocidad; el bit 3 elige entre 0x0200 y 0x02A0
	ld (hl),b			;79d4   ; el patron, guardado
	inc l			;79d5
	inc l			;79d6
	ld a,002h		;79d7   ; altura 2...
	bit 2,c		;79d9
	jr z,la_altura_y_la_velocidad_si_no		;79db
	ld a,0f0h		;79dd   ; ...o 0xf0
la_altura_y_la_velocidad_si_no:		; Dentro de la_altura_y_la_velocidad
	ld (hl),a			;79df
	inc l			;79e0
	bit 3,c		;79e1   ; el bit 3 elige la velocidad
	ld de,00200h		;79e3   ; 0x0200...
	jr z,la_altura_y_la_velocidad_si_no_2		;79e6
	ld de,002a0h		;79e8   ; ...o 0x02A0
la_altura_y_la_velocidad_si_no_2:		; Dentro de la_altura_y_la_velocidad
	bit 2,c		;79eb   ; y el bit 2 la cambia de signo
	jr z,guarda_la_velocidad		;79ed
	ld a,e			;79ef
	cpl			;79f0   ; el complemento a dos: se niega...
	ld e,a			;79f1
	ld a,d			;79f2
	cpl			;79f3
	ld d,a			;79f4
	inc de			;79f5   ; ...y se le suma uno
guarda_la_velocidad:		; Los dos bytes, y detras la pareja que 0x7A45 da para este tipo
	ld (hl),e			;79f6   ; el byte bajo
	inc l			;79f7
	ld (hl),d			;79f8   ; y el alto
	inc l			;79f9
	ld a,c			;79fa
	and 003h		;79fb   ; los dos bits bajos del nibble...
	add a,a			;79fd   ; ...por dos, que son parejas
	ld de,07a45h		;79fe   ; la tabla de las tres parejas
	call suma_a_de		;7a01   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ex de,hl			;7a04
	ld bc,00002h		;7a05
	ldir		;7a08
	ld hl,0e270h		;7a0a
	inc (hl)			;7a0d
	ld hl,0e273h		;7a0e
	inc (hl)			;7a11
	ret			;7a12

; ----------------------------------------------------------------------
; DATOS cincuenta_bytes_de_7a7c: Los indexa 0x7A0F del cartucho y se queda con
;   uno; el acarreo decide si lo rota o no. Empiezan con dos veces el mismo
;   grupo, 54 56 10 12
;   0x7a13..0x7a45  (50 bytes)
DATA_cincuenta_bytes_de_7a7c:
	defb 054h,056h,010h,012h,054h,056h,010h,012h,054h,056h,029h,00eh,0c6h,0e4h,096h,0a5h	; 7a13  TV..TV..TV).....
	defb 082h,0e1h,0c1h,00dh,0e5h,04dh,018h,02ch,0e4h,096h,00eh,00ah,0d2h,049h,0a1h,05ch	; 7a23  .....M.,.....I.\
	defb 086h,0e1h,090h,05ah,04eh,0d2h,01ch,0e4h,04eh,05ch,06dh,00ah,029h,018h,06dh,01eh	; 7a33  ...ZN...N\m.).m.
	defb 0a0h,0c5h	; 7a43

; ----------------------------------------------------------------------
; DATOS tres_parejas: Seis bytes que 0x7A6A del cartucho indexa para copiar de
;   DOS EN DOS con un `ldir` de BC = 2: 0x1ea0, 0x07cc y 0x0ed8
;   0x7a45..0x7a4b  (6 bytes)
DATA_tres_parejas:
	defw 007cch,00ed0h,00bd8h	; 7a45

; ======================================================================
; CODIGO 0x7a4b..0x7b52  (263 bytes)
; ======================================================================


mueve_los_tres_objetos:		; Los tres huecos, uno detras de otro
	ld hl,0e250h		;7a4b   ; el primero
	call mueve_un_objeto		;7a4e
	ld hl,0e258h		;7a51   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | el segundo
	call mueve_un_objeto		;7a54
	ld hl,0e260h		;7a57   ; y el tercero
mueve_un_objeto:		; Con el estado 1 le suma la velocidad a la X de dieciseis bits; si la parte alta se sale del tramo util, el objeto se apaga
	ld a,(hl)			;7a5a   ; el estado
	inc l			;7a5b
	inc l			;7a5c
	ld e,l			;7a5d   ; DE apunta a la velocidad
	ld d,h			;7a5e
	inc e			;7a5f
	inc e			;7a60
	dec a			;7a61   ; el estado 1 vuela
	ret m			;7a62   ; a cero, no hay objeto
	jr nz,el_objeto_espera		;7a63
	ld a,(de)			;7a65   ; la velocidad, byte bajo...
	add a,(hl)			;7a66
	ld (hl),a			;7a67   ; ...sumada a la X
	inc l			;7a68
	inc e			;7a69
	ld a,(de)			;7a6a
	adc a,(hl)			;7a6b   ; y el alto, con acarreo
	ld (hl),a			;7a6c
	add a,00fh		;7a6d   ; mas 0x0f...
	cp 011h		;7a6f   ; ...contra 0x11: el tramo util
	ret nc			;7a71
	dec e			;7a72   ; fuera, la velocidad a 0x10
	ld a,010h		;7a73
	ld (de),a			;7a75
	dec l			;7a76
	dec l			;7a77
	dec l			;7a78
	ld (hl),003h		;7a79   ; y el estado a 3
	inc e			;7a7b
	inc e			;7a7c
	inc e			;7a7d
	xor a			;7a7e
	ld (de),a			;7a7f
	ret			;7a80
el_objeto_espera:		; Baja el contador y, cuando se agota, o lo suelta -estado 1- o lo borra y baja 0xE273
	ex de,hl			;7a81
	dec (hl)			;7a82   ; un cuadro menos
	ret nz			;7a83
	dec a			;7a84   ; con el estado 2, se suelta
	jr z,suelta_el_objeto		;7a85
	ex de,hl			;7a87
	dec l			;7a88
	dec l			;7a89
	ld (hl),000h		;7a8a   ; y si no, el hueco queda libre
	ld hl,0e273h		;7a8c   ; HL = 0xE273, los que quedan
	dec (hl)			;7a8f   ; uno menos
	ret			;7a90
suelta_el_objeto:		; Le pone 0x10 de cuenta, estado 3, patron 0xf4 y color blanco
	ld (hl),010h		;7a91   ; 0x10 de cuenta
	dec e			;7a93
	dec e			;7a94
	ld a,003h		;7a95   ; el estado 3
	ld (de),a			;7a97
	inc l			;7a98
	inc l			;7a99
	ld (hl),0f4h		;7a9a   ; patron 0xf4
	inc hl			;7a9c
	ld (hl),00fh		;7a9d   ; y color 0x0f, blanco
	ret			;7a9f
vuelca_los_tres_objetos:		; Pasa los tres huecos de 0xE250 a la tabla de atributos de 0xE0B0, cuatro bytes por sprite
	ld hl,0e250h		;7aa0   ; HL = 0xE250, el primer hueco
	ld de,0e0b0h		;7aa3   ; DE = 0xE0B0, la tabla de atributos
	ld b,003h		;7aa6   ; tres
vuelca_un_objeto:		; Con el hueco libre, la Y va a 0xE0 y el sprite no se ve
	ld a,(hl)			;7aa8   ; el estado
	inc l			;7aa9
	and a			;7aaa
	ld a,(hl)			;7aab
	jr nz,escribe_el_sprite_del_objeto		;7aac
	ld a,0e0h		;7aae   ; libre: fuera de pantalla
escribe_el_sprite_del_objeto:		; Los cuatro bytes, saltandose los que no son de sprite
	ld (de),a			;7ab0   ; la Y
	inc l			;7ab1
	inc l			;7ab2
	inc de			;7ab3
	ld a,(hl)			;7ab4
	ld (de),a			;7ab5   ; la X
	inc l			;7ab6
	inc l			;7ab7
	inc l			;7ab8
	inc de			;7ab9
	ld a,(hl)			;7aba   ; el patron
	ld (de),a			;7abb
	inc l			;7abc
	inc de			;7abd
	ld a,(hl)			;7abe   ; y el color
	ld (de),a			;7abf
	inc de			;7ac0
	inc l			;7ac1
	djnz vuelca_un_objeto		;7ac2
	ret			;7ac4
mira_si_les_dan:		; Comprueba los tres huecos, cada uno con su numero de golpe. El primero solo si 0xE174 no vale uno
	call mira_si_el_golpe_le_da		;7ac5   ; el reloj de la fase
	ld hl,0e250h		;7ac8   ; el primer hueco
	ld a,(0e174h)		;7acb   ; con 0xE174 en uno, este no cuenta
	dec a			;7ace
	ld b,001h		;7acf
	call nz,comprueba_un_objeto		;7ad1
	ld hl,0e258h		;7ad4   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | el segundo
	ld b,002h		;7ad7
	call comprueba_un_objeto		;7ad9
	ld hl,0e260h		;7adc   ; y el tercero
	ld b,003h		;7adf
comprueba_un_objeto:		; Solo con el estado 1, o sea volando
	ld a,(hl)			;7ae1   ; el estado
	dec a			;7ae2   ; el 1 es el unico que se comprueba
	ret nz			;7ae3
	inc l			;7ae4
mira_si_el_arma_le_da:		; Coge la X del objeto mas ocho y se lo pasa al mismo comprobador que usan las armas del oponente. Si acierta: melodia 0x42 y modo 5
	inc l			;7ae5
	inc l			;7ae6
	ld a,(hl)			;7ae7   ; la X del objeto
	add a,008h		;7ae8   ; mas ocho, que es medio sprite
	call comprueba_el_alcance		;7aea   ; el comprobador de siempre
	ret z			;7aed   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,042h		;7aee   ; A = 0x42, la melodia del golpe
	call 0c829h		;7af0
	ld a,005h		;7af3
	ld (0e110h),a		;7af5   ; y el modo 5
	ret			;7af8
mira_si_el_golpe_le_da:		; Los tres huecos, pero solo el que corresponda a la pose de 0xE172: la 1 el primero, la 2 el segundo y la 3 el tercero
	ld hl,0e250h		;7af9   ; el primer hueco
	ld a,(0e172h)		;7afc   ; la pose del jugador
	dec a			;7aff   ; la 1 mira el primero
	push af			;7b00
	call z,comprueba_y_apunta		;7b01
	pop af			;7b04
	ld hl,0e258h		;7b05   ; el segundo hueco
	dec a			;7b08   ; la 2 mira este
	push af			;7b09
	call z,comprueba_y_apunta		;7b0a
	pop af			;7b0d
	ld hl,0e260h		;7b0e   ; y la 3, el tercero
	dec a			;7b11
	ret nz			;7b12
comprueba_y_apunta:		; Solo con el objeto volando. La X del golpe menos la del objeto, menos tres, tiene que caer por debajo de 0x0a. Entonces el objeto pasa a esperar, cambia al patron 0xdc en color 6, la cuenta de 0xE275 sube uno EN BCD y se apuntan cien puntos
	ld e,l			;7b13
	ld d,h			;7b14
	ld a,(hl)			;7b15   ; el estado
	dec a			;7b16   ; solo el 1, o sea volando
	ret nz			;7b17
	inc l			;7b18
	inc l			;7b19
	inc l			;7b1a
	ld a,(0e171h)		;7b1b   ; la X del golpe
	sub (hl)			;7b1e   ; menos la del objeto...
	sub 003h		;7b1f   ; ...menos tres...
	cp 00ah		;7b21   ; ...tiene que caber en diez
	ret nc			;7b23
	ld a,002h		;7b24   ; el estado 2: esperando
	ld (de),a			;7b26
	inc l			;7b27
	ld (hl),010h		;7b28   ; 0x10 de cuenta
	inc l			;7b2a
	inc l			;7b2b
	ld (hl),0dch		;7b2c   ; patron 0xdc...
	inc l			;7b2e
	ld (hl),006h		;7b2f   ; ...y color 6
	ld a,(0e275h)		;7b31   ; la cuenta de golpes
	add a,001h		;7b34   ; uno mas...
	daa			;7b36   ; ...en BCD, que es como se dibuja
	ld (0e275h),a		;7b37
	ld de,00100h		;7b3a   ; y cien puntos
	jp suma_a_la_puntuacion		;7b3d
dibuja_number_of_hits:		; La lista de 0x7B52
	ld de,07b52h		;7b40   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | DE = 0x7B52, la lista
	jp dibuja_la_lista		;7b43
escribe_la_cuenta_de_golpes:		; Las cifras de 0xE275 en la VRAM 0x39F6, tapando los ceros de delante
	ld de,0e275h		;7b46   ; DE = 0xE275, la cuenta
	ld hl,039f6h		;7b49   ; HL = VRAM 0x39F6
	ld b,001h		;7b4c   ; un byte de cifras
	call empieza_tapando		;7b4e
	ret			;7b51

; ----------------------------------------------------------------------
; DATOS lista_de_number_of_hits: NUMBER OF HITS en la fila 15 columna 7, la
;   lista que dibuja 0x7BAC del cartucho
;   0x7b52..0x7b63  (17 bytes)
DATA_lista_de_number_of_hits:
	defb 0e7h,039h,02eh,035h,02dh,022h,025h,032h,000h,02fh,026h,000h,028h,029h,034h,033h	; 7b52  .9.5-"%2./&.()43
	defb 0ffh	; 7b62

; ======================================================================
; CODIGO 0x7b63..0x7d43  (480 bytes)
; ======================================================================


pon_la_melodia:		; La puerta del motor. Se le pasa la melodia en A, y lo hace todo con las interrupciones cerradas y los cuatro registros a salvo
	di			;7b63   ; sin interrupciones
	push hl			;7b64
	push de			;7b65
	push bc			;7b66
	push af			;7b67
	ld d,000h		;7b68   ; D = 0, o sea sin mirar prioridad
	call elige_los_canales		;7b6a
	pop af			;7b6d
	pop bc			;7b6e
	pop de			;7b6f
	pop hl			;7b70
	ei			;7b71
	ret			;7b72
elige_los_canales:		; Los seis bits bajos deciden: por debajo de 8, efecto en 0xE032 con un canal; hasta 0x0c, musica en 0xE01A con dos; y de ahi para arriba, tres
	ld c,a			;7b73   ; C se queda la melodia entera
	ld b,002h		;7b74   ; dos canales de partida
	ld hl,0e01ah		;7b76   ; HL = 0xE01A, los canales de musica
	and 03fh		;7b79   ; los seis bits del indice
	cp 008h		;7b7b   ; por debajo de 8...
	jr c,elige_los_canales_si_no		;7b7d
	cp 00ch		;7b7f   ; ...de 0x0c...
	jr c,mira_la_prioridad		;7b81
	inc b			;7b83   ; ...y de ahi para arriba, tres canales
	jr mira_la_prioridad		;7b84
elige_los_canales_si_no:		; Dentro de elige_los_canales
	dec b			;7b86   ; un canal
	ld hl,0e032h		;7b87   ; y en 0xE032, los de efectos
mira_la_prioridad:		; Solo cuando se entra con D = 1: si lo que ya suena en el canal tiene indice igual o mayor, no se pisa
	dec d			;7b8a   ; con D = 0 se toca sin mirar
	jr z,arranca_los_canales		;7b8b
	ld a,(hl)			;7b8d   ; lo que ya suena
	and 03fh		;7b8e
	ld e,a			;7b90
	ld a,c			;7b91   ; contra lo que se pide
	and 03fh		;7b92
	cp e			;7b94
	ret c			;7b95   ; mas bajo, no se pisa
	ret z			;7b96   ; igual, tampoco
arranca_los_canales:		; Coge de la tabla de 0x7D4D el puntero de la melodia y lo reparte por los canales, de ocho en ocho bytes
	and 03fh		;7b97   ; los seis bits del indice
	add a,a			;7b99   ; por dos, que son punteros
	ld de,07d4dh		;7b9a   ; la tabla de las veintiuna melodias
	call suma_a_de		;7b9d   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	dec hl			;7ba0   ; dos bytes atras: la cabecera del canal
	dec hl			;7ba1
arma_un_canal:		; Los dos primeros bytes a uno, la melodia entera y detras la direccion de donde leer
	ld (hl),001h		;7ba2   ; los dos contadores, a uno
	inc hl			;7ba4
	ld (hl),001h		;7ba5
	inc hl			;7ba7
	ld (hl),c			;7ba8   ; la melodia entera, con sus dos bits altos
	inc hl			;7ba9
	ld a,(de)			;7baa   ; el byte bajo de la direccion...
	ld (hl),a			;7bab
	inc hl			;7bac
	inc de			;7bad
	ld a,(de)			;7bae   ; ...y el alto
	ld (hl),a			;7baf
	ld a,008h		;7bb0   ; ocho bytes: el canal siguiente
	add a,l			;7bb2
	ld l,a			;7bb3
	inc de			;7bb4
	djnz arma_un_canal		;7bb5
	ret			;7bb7
mira_si_toca_cambiar_de_melodia:		; Compara el byte 9 del canal mas uno con lo que venga; si coinciden se acabo, y si no, se pide la melodia del byte 2 CON prioridad, o sea con D = 1
	inc hl			;7bb8
	ld a,(ix+009h)		;7bb9   ; el byte 9 del canal
	inc a			;7bbc
	cp (hl)			;7bbd   ; contra el dato
	jp z,calla_el_canal		;7bbe
	jp m,mira_si_toca_cambiar_de_melodia_si_no		;7bc1   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	dec a			;7bc4
mira_si_toca_cambiar_de_melodia_si_no:		; Dentro de mira_si_toca_cambiar_de_melodia
	ex af,af'			;7bc5
	ld a,(ix+002h)		;7bc6   ; la melodia del byte 2
	push bc			;7bc9
	ld d,001h		;7bca   ; D = 1: esta vez si se mira la prioridad
	call elige_los_canales		;7bcc
	pop bc			;7bcf
	ex af,af'			;7bd0
	ld (ix+009h),a		;7bd1   ; y el byte 9, actualizado
	ret			;7bd4
enciende_o_apaga_el_tono:		; Coloca el bit del canal C en la copia de 0xE03C y lo manda al registro 7 del PSG. Con D a cero se enciende y con D a uno se apaga
	ld a,(0e03ch)		;7bd5   ; la copia del registro 7
	ld e,a			;7bd8
	ld a,c			;7bd9
	cp 001h		;7bda   ; el canal 1 se queda como esta...
	jr z,enciende_o_apaga_el_tono_si_no		;7bdc
	dec a			;7bde   ; ...y los otros bajan uno
enciende_o_apaga_el_tono_si_no:		; Dentro de enciende_o_apaga_el_tono
	rlca			;7bdf   ; tres rotaciones: el bit del canal
	rlca			;7be0
	rlca			;7be1
	dec d			;7be2   ; D dice si encender o apagar
	jr z,enciende_o_apaga_el_tono_si_no_2		;7be3
	cpl			;7be5   ; apagar: el bit al reves y `and`
	and e			;7be6
	jr enciende_o_apaga_el_tono_otra_vuelta		;7be7
enciende_o_apaga_el_tono_si_no_2:		; Dentro de enciende_o_apaga_el_tono
	or e			;7be9   ; encender: `or`
enciende_o_apaga_el_tono_otra_vuelta:		; Dentro de enciende_o_apaga_el_tono
	ld (0e03ch),a		;7bea   ; la copia, guardada
	ld e,a			;7bed
	ld a,007h		;7bee   ; y al registro 7 del PSG
	jp 00093h		;7bf0   ; BIOS WRTPSG - Writes data to PSG-register
un_cuadro_de_sonido:		; Lo que llama la interrupcion. Repone el registro 7, y luego los tres canales, de doce en doce bytes a partir de 0xE018
	ld a,(0e03ch)		;7bf3   ; la copia del registro 7
	call enciende_o_apaga_el_tono_otra_vuelta		;7bf6
	ld c,001h		;7bf9   ; C = 1, el primer canal
	ld ix,0e018h		;7bfb   ; IX = 0xE018, su cabecera
	exx			;7bff
	ld b,003h		;7c00   ; tres canales
	ld de,0000ch		;7c02   ; doce bytes por canal
un_canal:		; Con el byte 2 a cero el canal esta callado
	exx			;7c05
	ld a,(ix+002h)		;7c06   ; la melodia del canal
	or a			;7c09
	call nz,toca_el_canal		;7c0a   ; con algo, se toca
	inc c			;7c0d   ; C sube de dos en dos
	inc c			;7c0e
	exx			;7c0f
	add ix,de		;7c10   ; y IX, doce
	djnz un_canal		;7c12
	ret			;7c14
toca_el_canal:		; Sin el bit 6 puesto, apaga el tono. Con el bit 7, se va por 0x7C95. Si no, baja la cuenta de la nota y solo sigue cuando llega a cero
	bit 6,a		;7c15   ; el bit 6 de la melodia
	ld d,001h		;7c17   ; D = 1: apagar
	call z,enciende_o_apaga_el_tono		;7c19
	ld a,(ix+002h)		;7c1c   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | la melodia otra vez
	or a			;7c1f
	jp m,apaga_poco_a_poco		;7c20   ; con el bit 7, por otro lado
	dec (ix+000h)		;7c23   ; un cuadro menos de nota
	ret nz			;7c26   ; y hasta que no se agote, nada
lee_el_dato_siguiente:		; Coge de los bytes 3 y 4 por donde iba y lee. El 0xFE cambia de melodia y de 0xFE para arriba se cierra
	ld l,(ix+003h)		;7c27   ; el byte bajo...
	ld h,(ix+004h)		;7c2a   ; ...y el alto
	ld a,(hl)			;7c2d
	cp 0feh		;7c2e   ; el 0xFE cambia de melodia
	jp z,mira_si_toca_cambiar_de_melodia		;7c30
	jr nc,calla_el_canal		;7c33   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | y de ahi para arriba, se cierra
	bit 7,(ix+002h)		;7c35   ; con el bit 7 de la melodia, otro camino
	jp nz,el_formato_largo		;7c39
	and 0f0h		;7c3c
	cp 020h		;7c3e   ; el 0x2- da la duracion...
	jr nz,mira_si_hay_envolvente		;7c40
	ld a,(hl)			;7c42
	and 00fh		;7c43
	ld (ix+001h),a		;7c45   ; ...que se guarda en el byte 1
	inc hl			;7c48
mira_si_hay_envolvente:		; El 0x1- escribe los cinco bits bajos en el registro 6 del PSG -el del ruido- y enciende el tono
	ld a,(hl)			;7c49
	and 0f0h		;7c4a   ; el nibble alto
	cp 010h		;7c4c   ; el 0x1-...
	jr nz,la_nota		;7c4e
	ld a,(hl)			;7c50
	and 01fh		;7c51   ; ...deja cinco bits...
	ld e,a			;7c53
	ld a,006h		;7c54   ; ...en el registro 6 del PSG
	call 00093h		;7c56   ; BIOS WRTPSG - Writes data to PSG-register
	ld d,000h		;7c59   ; D = 0: encender el tono
	call enciende_o_apaga_el_tono		;7c5b
	inc hl			;7c5e
la_nota:		; El nibble alto es el volumen y el bajo, con el byte siguiente, la nota. Guarda por donde va y calcula el divisor
	ld a,(hl)			;7c5f
	and 0f0h		;7c60   ; el nibble alto: el volumen
	ld b,a			;7c62
	xor (hl)			;7c63   ; y el bajo, parte de la nota
	ld d,a			;7c64
	inc hl			;7c65
	ld e,(hl)			;7c66   ; el byte siguiente
	inc hl			;7c67
	ld (ix+003h),l		;7c68   ; por donde se ha quedado
	ld (ix+004h),h		;7c6b
	ex de,hl			;7c6e
	call escribe_el_divisor		;7c6f   ; el divisor de la nota
	ld a,b			;7c72
	rrca			;7c73   ; cuatro rotaciones: el volumen abajo
	rrca			;7c74
	rrca			;7c75
	rrca			;7c76
repone_la_duracion:		; La duracion del byte 1 vuelve al byte 0, y el volumen queda en el byte 8 con dos de mas
	ld h,a			;7c77
	ld a,(ix+001h)		;7c78   ; la duracion guardada
	ld (ix+000h),a		;7c7b   ; al contador
	add a,002h		;7c7e   ; y dos mas, al volumen
	ld (ix+008h),a		;7c80
	jr escribe_el_volumen		;7c83
calla_el_canal:		; Bucle a cero, tono apagado, melodia a cero y volumen a cero
	xor a			;7c85
	ld (ix+009h),a		;7c86   ; el bucle, a cero
	ld d,001h		;7c89   ; D = 1: apagar el tono
	call enciende_o_apaga_el_tono		;7c8b
	xor a			;7c8e
	ld (ix+002h),a		;7c8f   ; la melodia, borrada
	ld h,a			;7c92   ; y el volumen a cero
	jr escribe_el_volumen		;7c93
apaga_poco_a_poco:		; El otro camino, el del bit 7: baja la cuenta de la nota y, con ella agotada, lee el dato siguiente. Mientras tanto va bajando el volumen del byte 8 y luego el del byte 7
	dec (ix+000h)		;7c95   ; un cuadro menos de nota
	jp z,lee_el_dato_siguiente		;7c98   ; agotada, a leer
	dec (ix+008h)		;7c9b   ; un punto menos de volumen
	ld a,(ix+008h)		;7c9e
	cp (ix+000h)		;7ca1   ; contra los cuadros que quedan
	jr nz,apaga_poco_a_poco_si_no		;7ca4
	cp 005h		;7ca6   ; por debajo de 5, no se baja mas
	jr c,baja_el_volumen_de_verdad		;7ca8
	ret			;7caa
apaga_poco_a_poco_si_no:		; Dentro de apaga_poco_a_poco
	dec (ix+008h)		;7cab   ; y otro punto menos
baja_el_volumen_de_verdad:		; El byte 7 es el volumen que se manda al PSG; con el en negativo ya no se toca
	ld a,(ix+007h)		;7cae   ; el volumen del byte 7
	dec a			;7cb1   ; uno menos
	ret m			;7cb2   ; en negativo, se deja
	ld (ix+007h),a		;7cb3
	ld h,a			;7cb6   ; y ese es el que va al PSG
escribe_el_volumen:		; El registro de volumen del canal: 0x88 mas la mitad de C, que es 8, 9 o 10
	ld a,c			;7cb7
	rrca			;7cb8   ; C entre dos
	add a,088h		;7cb9   ; mas 0x88: el registro del canal
	ld e,h			;7cbb
	jp 00093h		;7cbc   ; BIOS WRTPSG - Writes data to PSG-register | al PSG
el_formato_largo:		; Los tres campos opcionales, en orden: 0xD- la unidad de duracion, 0xF- el decaimiento y 0xE- la octava o el medio tono
	ld a,(hl)			;7cbf
	and 0f0h		;7cc0   ; el nibble alto
	cp 0d0h		;7cc2   ; el 0xD-...
	ld a,(hl)			;7cc4
	jr nz,mira_si_hay_decaimiento		;7cc5
	and 00fh		;7cc7
	ld (ix+00ah),a		;7cc9   ; ...deja la unidad de duracion en el byte 10
	inc hl			;7ccc
	ld a,(hl)			;7ccd
mira_si_hay_decaimiento:		; El 0xF- deja su nibble bajo en el byte 6
	cp 0f0h		;7cce   ; el 0xF-...
	jr c,mira_si_hay_octava		;7cd0
	and 00fh		;7cd2
	ld (ix+006h),a		;7cd4   ; ...al byte 6
	inc hl			;7cd7
	ld a,(hl)			;7cd8
mira_si_hay_octava:		; El 0xE- con el bit 3 puesto va al byte 11 y vuelve a empezar; sin el, es la octava y va al byte 5
	cp 0e0h		;7cd9   ; el 0xE-...
	jr c,la_duracion_de_la_nota		;7cdb
	and 00fh		;7cdd
	bit 3,a		;7cdf   ; ...con el bit 3...
	jr z,mira_si_hay_octava_si_no		;7ce1
	ld (ix+00bh),a		;7ce3   ; ...al byte 11, el medio tono
	inc hl			;7ce6
	jr el_formato_largo		;7ce7
mira_si_hay_octava_si_no:		; Dentro de mira_si_hay_octava
	ld (ix+005h),a		;7ce9   ; y si no, al byte 5: la octava
	inc hl			;7cec
	ld a,(hl)			;7ced
la_duracion_de_la_nota:		; El nibble bajo dice cuantas veces se suma la unidad de duracion del byte 10
	and 00fh		;7cee
	ld b,a			;7cf0   ; las veces
	ld a,(ix+00ah)		;7cf1   ; la unidad de duracion
	jr z,la_duracion_de_la_nota_si_no		;7cf4
la_duracion_de_la_nota_otra_vuelta:		; Dentro de la_duracion_de_la_nota
	add a,(ix+00ah)		;7cf6   ; sumada tantas veces
	djnz la_duracion_de_la_nota_otra_vuelta		;7cf9
la_duracion_de_la_nota_si_no:		; Dentro de la_duracion_de_la_nota
	ld (ix+001h),a		;7cfb   ; y esa es la duracion
la_nota_y_su_volumen:		; El nibble alto del byte siguiente es la nota; menos 0x0c da el volumen de partida, y si no sale cero se usa el decaimiento del byte 6
	ld a,(hl)			;7cfe
	inc hl			;7cff   ; por donde se ha quedado
	ld (ix+003h),l		;7d00
	ld (ix+004h),h		;7d03
	and 0f0h		;7d06   ; el nibble alto: la nota
	rrca			;7d08
	rrca			;7d09
	rrca			;7d0a
	rrca			;7d0b
	ld b,a			;7d0c
	sub 00ch		;7d0d   ; menos 0x0c
	ld (ix+007h),a		;7d0f   ; al byte 7, el volumen que va al PSG
	jr z,calcula_el_divisor		;7d12
	ld a,(ix+006h)		;7d14   ; y si no era cero, el decaimiento
	ld (ix+007h),a		;7d17
calcula_el_divisor:		; La tabla de 0x7D43 da el divisor de la nota mas aguda, y el byte 5 lo DUPLICA una vez por octava. El byte 11, si esta puesto, le suma uno
	call repone_la_duracion		;7d1a   ; la duracion, repuesta
	ld a,b			;7d1d   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld hl,07d43h		;7d1e   ; la tabla de los diez divisores
	call suma_a_hl		;7d21
	ld l,(hl)			;7d24   ; el divisor, en L con H a cero
	ld h,000h		;7d25
	ld a,(ix+005h)		;7d27   ; las octavas del byte 5
	or a			;7d2a
	jr z,escribe_el_divisor		;7d2b
	ld b,a			;7d2d
calcula_el_divisor_otra_vuelta:		; Dentro de calcula_el_divisor
	add hl,hl			;7d2e   ; duplicar el divisor baja una octava
	djnz calcula_el_divisor_otra_vuelta		;7d2f
	ld a,(ix+00bh)		;7d31   ; el medio tono del byte 11
	or a			;7d34
	jr z,escribe_el_divisor		;7d35
	inc hl			;7d37   ; un punto mas de divisor
escribe_el_divisor:		; Los dos registros de tono del canal: el alto en C y el bajo en C menos uno
	ld a,c			;7d38
	ld e,h			;7d39   ; el byte alto del divisor
	call 00093h		;7d3a   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,c			;7d3d   ; y el bajo, en el registro de al lado
	dec a			;7d3e
	ld e,l			;7d3f
	jp 00093h		;7d40   ; BIOS WRTPSG - Writes data to PSG-register

; ----------------------------------------------------------------------
; DATOS divisores_de_las_notas: Los diez de la escala cromatica: 106, 100, 95,
;   89, 84, 80, 75, 71, 67 y 63. Los indexa 0x7D8A del cartucho y los baja de
;   octava a golpe de `add hl,hl`
;   0x7d43..0x7d4d  (10 bytes)
DATA_divisores_de_las_notas:
	defb 06ah,064h,05fh,059h,054h,050h,04bh,047h,043h,03fh	; 7d43  jd_YTPKGC?

; ----------------------------------------------------------------------
; DATOS tabla_de_melodias: Las veintiuna entradas que indexa 0x7B9A. La 0 vale
;   0x383c y no apunta a nada; las otras veinte van a 16 melodias distintas,
;   porque varias comparten la de 0x7F86
;   0x7d4d..0x7d77  (42 bytes)
DATA_tabla_de_melodias:
	defw 0383ch,07d77h,07da1h,07db6h,07dbdh,07dc7h,07dd2h,07dd6h,07ddfh,07e6dh,07f27h,07f39h,07dabh,07f86h,07f86h,07f4dh	; 7d4d
	defw 07f60h,07f75h,07f86h,07f86h,07f86h	; 7d6d

; ----------------------------------------------------------------------
; DATOS melodia_7de0: 42 bytes. Entrada 1 de la tabla de 0x7D4D
;   0x7d77..0x7da1  (42 bytes)
DATA_melodia_7de0:
	defb 021h,080h,08ah,0a0h,091h,0c0h,08dh,0d0h,08fh,023h,000h,000h,021h,0e0h,071h,0d0h	; 7d77  !........#..!.q.
	defb 072h,0d0h,074h,0c0h,077h,0d0h,07bh,0b0h,080h,0c0h,086h,0a0h,08ch,0b0h,093h,090h	; 7d87  r.t.w.{.........
	defb 09ah,0a0h,0a2h,080h,0ach,090h,0b7h,070h,0c3h,0ffh	; 7d97  .......p..

; ----------------------------------------------------------------------
; DATOS melodia_7e0a: 10 bytes. Entrada 2 de la tabla de 0x7D4D
;   0x7da1..0x7dab  (10 bytes)
DATA_melodia_7e0a:
	defb 021h,0f2h,0e8h,0d2h,051h,022h,015h,0b2h,0d6h,0ffh	; 7da1  !...Q"....

; ----------------------------------------------------------------------
; DATOS melodia_7e14: 11 bytes. Entrada 12 de la tabla de 0x7D4D
;   0x7dab..0x7db6  (11 bytes)
DATA_melodia_7e14:
	defb 021h,015h,0f1h,055h,022h,000h,000h,019h,0f1h,088h,0ffh	; 7dab  !..U"......

; ----------------------------------------------------------------------
; DATOS melodia_7e1f: 7 bytes. Entrada 3 de la tabla de 0x7D4D
;   0x7db6..0x7dbd  (7 bytes)
DATA_melodia_7e1f:
	defb 023h,0b0h,040h,000h,000h,0feh,00ch	; 7db6

; ----------------------------------------------------------------------
; DATOS melodia_7e26: 10 bytes. Entrada 4 de la tabla de 0x7D4D
;   0x7dbd..0x7dc7  (10 bytes)
DATA_melodia_7e26:
	defb 021h,0b0h,058h,022h,000h,000h,021h,0a0h,064h,0ffh	; 7dbd  !.X"..!.d.

; ----------------------------------------------------------------------
; DATOS melodia_7e30: 11 bytes. Entrada 5 de la tabla de 0x7D4D
;   0x7dc7..0x7dd2  (11 bytes)
DATA_melodia_7e30:
	defb 024h,0b1h,01dh,0b0h,0d5h,0b0h,0a9h,0b0h,08eh,0feh,002h	; 7dc7  $..........

; ----------------------------------------------------------------------
; DATOS melodia_7e3b: 4 bytes. Entrada 6 de la tabla de 0x7D4D
;   0x7dd2..0x7dd6  (4 bytes)
DATA_melodia_7e3b:
	defb 021h,0c0h,050h,0ffh	; 7dd2

; ----------------------------------------------------------------------
; DATOS melodia_7e3f: 9 bytes. Entrada 7 de la tabla de 0x7D4D
;   0x7dd6..0x7ddf  (9 bytes)
DATA_melodia_7e3f:
	defb 023h,0c0h,087h,0b0h,078h,0c0h,06dh,0feh,003h	; 7dd6  #...x.m..

; ----------------------------------------------------------------------
; DATOS melodia_7e48: 142 bytes. Entrada 8 de la tabla de 0x7D4D
;   0x7ddf..0x7e6d  (142 bytes)
DATA_melodia_7e48:
	defb 0d8h,0fbh,0e0h,061h,060h,060h,041h,041h,011h,011h,0e1h,093h,0b0h,0e0h,010h,0e1h	; 7ddf  ...a``AA........
	defb 0b0h,090h,061h,091h,065h,0c1h,0e2h,01dh,0e3h,091h,0e2h,04fh,01dh,0e3h,091h,0e2h	; 7def  ..a.e......O....
	defb 06fh,0e1h,011h,010h,0e2h,0b0h,0e1h,011h,041h,013h,0e2h,093h,0b0h,0e1h,010h,0e2h	; 7dff  o.......A.......
	defb 0b0h,090h,061h,091h,0e1h,012h,0e2h,0b0h,0e1h,013h,0c1h,090h,060h,040h,011h,041h	; 7e0f  ..a.........`@.A
	defb 061h,010h,0e2h,0b0h,0e1h,010h,0e2h,091h,0c0h,0e1h,090h,060h,040h,011h,0e2h,0b0h	; 7e1f  a..........`@...
	defb 0e1h,010h,065h,0c1h,0b2h,0e0h,010h,0e1h,0b0h,090h,060h,090h,060h,090h,060h,040h	; 7e2f  ..e.......`.`.`@
	defb 021h,061h,041h,0e2h,0b0h,0e1h,010h,040h,060h,090h,0b0h,0e0h,012h,0e1h,0b0h,0e0h	; 7e3f  !aA....@`.......
	defb 013h,0e1h,0b0h,0e0h,010h,0e1h,0b0h,090h,060h,090h,060h,040h,020h,040h,020h,0e2h	; 7e4f  ........`.`@ @ .
	defb 090h,0e1h,021h,061h,041h,0e2h,0b0h,0e1h,010h,040h,010h,041h,067h,0ffh	; 7e5f  ..!aA....@.Ag.

; ----------------------------------------------------------------------
; DATOS melodia_7ed6: 186 bytes. Entrada 9 de la tabla de 0x7D4D
;   0x7e6d..0x7f27  (186 bytes)
DATA_melodia_7ed6:
	defb 0d8h,0fbh,0e0h,011h,010h,010h,0e1h,0b1h,0b1h,081h,081h,043h,060h,080h,060h,040h	; 7e6d  ...........C`.`@
	defb 011h,041h,015h,0c1h,0e3h,061h,060h,060h,0b1h,0e2h,011h,0e3h,061h,060h,060h,0b1h	; 7e7d  .A...a``....a``.
	defb 0e2h,011h,0e3h,061h,060h,060h,0b1h,0e2h,011h,0e3h,061h,060h,060h,0b1h,0e2h,011h	; 7e8d  ...a``....a``...
	defb 0e3h,061h,060h,060h,0b1h,0e2h,011h,0e3h,061h,060h,060h,0b1h,0e2h,011h,0e3h,061h	; 7e9d  .a``....a``....a
	defb 060h,060h,0b1h,0e2h,011h,0e3h,061h,060h,060h,0b1h,0e2h,011h,0e3h,061h,0e2h,061h	; 7ead  ``....a``....a.a
	defb 011h,061h,0e3h,061h,0e2h,061h,011h,061h,0e3h,061h,0e2h,061h,011h,061h,0e3h,061h	; 7ebd  .a.a.a.a.a.a.a.a
	defb 0e2h,061h,011h,061h,0e3h,091h,0e2h,091h,041h,091h,0e3h,091h,0e2h,091h,041h,091h	; 7ecd  .a.a....A.....A.
	defb 0e3h,061h,0e2h,061h,011h,061h,0e3h,061h,0e2h,010h,0e3h,0b0h,0e2h,011h,061h,0e4h	; 7edd  .a.a.a.a......a.
	defb 0b1h,0e3h,0b1h,061h,0b1h,021h,0e2h,021h,0e3h,091h,0e2h,0b1h,0e3h,041h,0e2h,041h	; 7eed  ...a.!.!.....A.A
	defb 0e3h,0b1h,0e2h,041h,0e4h,091h,0e3h,091h,041h,091h,0e4h,0b1h,0e3h,0b1h,061h,0b1h	; 7efd  ...A....A.....a.
	defb 021h,0e2h,021h,0e3h,091h,0e2h,021h,0e3h,041h,0e2h,041h,0e3h,0b1h,0e2h,041h,0e3h	; 7f0d  !.!...!.A.A...A.
	defb 061h,0e2h,010h,0e3h,0b0h,0e2h,011h,061h,0feh,0ffh	; 7f1d  a......a..

; ----------------------------------------------------------------------
; DATOS melodia_7f90: 18 bytes. Entrada 10 de la tabla de 0x7D4D
;   0x7f27..0x7f39  (18 bytes)
DATA_melodia_7f90:
	defb 0d7h,0fch,0e1h,061h,060h,060h,081h,061h,0a1h,080h,060h,033h,010h,030h,060h,080h	; 7f27  ...a``.a..`3.0`.
	defb 0a4h,0ffh	; 7f37

; ----------------------------------------------------------------------
; DATOS melodia_7fa2: 20 bytes. Entrada 11 de la tabla de 0x7D4D
;   0x7f39..0x7f4d  (20 bytes)
DATA_melodia_7fa2:
	defb 0d7h,0fch,0e1h,011h,010h,010h,031h,011h,061h,030h,010h,0e2h,0a3h,080h,0a0h,0e1h	; 7f39  ......1.a0......
	defb 010h,030h,064h,0ffh	; 7f49

; ----------------------------------------------------------------------
; DATOS melodia_7fb6: 19 bytes. Entrada 15 de la tabla de 0x7D4D
;   0x7f4d..0x7f60  (19 bytes)
DATA_melodia_7fb6:
	defb 0d8h,0fbh,0e1h,061h,040h,060h,0d9h,011h,0e2h,0b0h,0e1h,010h,041h,0dah,010h,0dbh	; 7f4d  ...a@`......A...
	defb 040h,065h,0ffh	; 7f5d

; ----------------------------------------------------------------------
; DATOS melodia_7fc9: 21 bytes. Entrada 16 de la tabla de 0x7D4D
;   0x7f60..0x7f75  (21 bytes)
DATA_melodia_7fc9:
	defb 0d8h,0fch,0e1h,011h,0e2h,0b0h,0e1h,010h,0d9h,0e2h,081h,060h,080h,0b1h,0dah,080h	; 7f60  ...........`....
	defb 0dbh,0b0h,0e1h,015h,0ffh	; 7f70

; ----------------------------------------------------------------------
; DATOS melodia_7fde: 17 bytes. Entrada 17 de la tabla de 0x7D4D
;   0x7f75..0x7f86  (17 bytes)
DATA_melodia_7fde:
	defb 0d8h,0fch,0e3h,091h,060h,090h,0d9h,041h,010h,040h,060h,040h,0dah,060h,0dbh,080h	; 7f75  ....`..A.@`@.`..
	defb 095h	; 7f85

; ----------------------------------------------------------------------
; DATOS melodia_muda: UN SOLO BYTE, 0xFF. Cinco entradas de la tabla de 0x7D4D
;   -la 13, la 14, la 18, la 19 y la 20- apuntan aqui, y lo que hacen es
;   callar el canal: el interprete de 0x7C2E compara con 0xFE y de ahi para
;   arriba cierra. Es la melodia que no suena
;   0x7f86..0x7f87  (1 bytes)
DATA_melodia_muda:
	defb 0ffh	; 7f86

; ----------------------------------------------------------------------
; DATOS resto_7f87: 121 bytes con forma de codigo que el trazado no alcanza:
;   ninguna instruccion trazada ni palabra de la imagen apunta a ellos salvo
;   el `call 0x7F87` de su propio interior (0x7FA2), y saltan a 0x8076, fuera
;   de la imagen de 16 KB
;   0x7f87..0x8000  (121 bytes)
DATA_resto_7f87:
	defb 03ah,015h,0e1h,0a7h,0c8h,0feh,005h,0c8h,03ah,017h,0e1h,0feh,005h,03ah,015h,0e1h	; 7f87  :.......:....:..	DISCO: datos distintos del cartucho (desde 0x7F87, 108 bytes)
	defb 0d0h,0afh,0c9h,03ah,003h,0e0h,0e6h,03eh,0cah,076h,080h,0cdh,087h,07fh,0cdh,03ah	; 7f97  ...:...>.v.....:
	defb 040h,0c4h,07fh,004h,080h,02bh,080h,045h,080h,0c4h,07fh,03dh,080h,021h,054h,0e1h	; 7fa7  @....+.E...=.!T.
	defb 035h,07eh,0a7h,0c9h,03ah,003h,0e0h,01fh,01fh,01fh,0e6h,003h,0c9h,0cdh,0b4h,07fh	; 7fb7  5~..:...........
	defb 0c0h,0cdh,0bbh,07fh,028h,01fh,03dh,028h,005h,03dh,028h,015h,018h,013h,03eh,003h	; 7fc7  ....(.=(.=(...>.
	defb 047h,03ah,06ah,0e0h,0a7h,028h,005h,004h,03dh,028h,001h,004h,078h,032h,05ah,0e1h	; 7fd7  G:j..(..=(..x2Z.
	defb 0c9h,03eh,003h,018h,026h,03eh,020h,032h,054h,0e1h,021h,035h,0bah,09bh,0ach,085h	; 7fe7  .>..&> 2T.!5....
	defb 0b9h,0a8h,080h,0b9h,0bah,081h,00ah,025h,0aah	; 7ff7  .......%.
