; ==========================================================================
; Konami Game Collection - vol1_d1 - juego_j0 (se ejecuta en 0x4000)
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
L_7E19:	equ 0x07e19
L_7E34:	equ 0x07e34

; ======================================================================
; CODIGO 0x4000..0x406f  (111 bytes)
; ======================================================================


L_4000:
	di			;4000   ; DISCO: 19 bytes distintos del cartucho, con bytes de mas o de menos
	ld sp,0e800h		;4001
	jp L_400C		;4004
L_4007:
	nop			;4007
	nop			;4008
	nop			;4009
	nop			;400a
	nop			;400b
L_400C:
	ld a,0c9h		;400c
	ld (0fd9ah),a		;400e
	ld (0fd9fh),a		;4011
	ld hl,0e000h		;4014   ; borra las variables: 0xE000..0xE7FF
	ld de,0e001h		;4017
	ld bc,007ffh		;401a
	ld (hl),000h		;401d   ; a cero
	ldir		;401f
	call L_4421		;4021   ; DISCO: 20 bytes distintos del cartucho, con bytes de mas o de menos (tras INIT)
	ld a,0c3h		;4024
	ld (0fd9ah),a		;4026
	ld hl,0c800h		;4029
	ld (0fd9bh),hl		;402c
	call 0013eh		;402f   ; BIOS RDVDP - Reads VDP status register
	ei			;4032
L_4033:
	jr L_4033		;4033

; ----------------------------------------------------------------------
; LAS DOS SUMAS DE 16 BITS QUE USA TODO EL CARTUCHO
; ----------------------------------------------------------------------
suma_a_a_hl:		; HL += A, con el acarreo al alto
	add a,l			;4035   ; hl += a, sin signo
	ld l,a			;4036
	ret nc			;4037   ; el `ret nc` se ahorra el incremento cuando no hay acarreo
	inc h			;4038
	ret			;4039
suma_a_a_de:		; DE += A, igual
	add a,e			;403a   ; de += a, la misma receta
	ld e,a			;403b
	ret nc			;403c
	inc d			;403d
	ret			;403e

; ----------------------------------------------------------------------
; EL REPARTIDOR. Tres puertas al mismo `jp (hl)`: con la tabla en la direccion de retorno, con la tabla ya en HL, y con el indice sacado de (ix+0)
; ----------------------------------------------------------------------
reparte_por_ix:		; El indice sale de (ix+0) menos uno, y la tabla ya viene en HL
	ld a,(ix+000h)		;403f   ; el indice menos uno: la entrada 0 de estas tablas no existe
	dec a			;4042
	ret m			;4043   ; y con (ix+0) a cero, no hay a donde ir
	jr reparte_por_tabla_en_hl		;4044
reparte_por_tabla:		; El `pop hl` recoge la tabla: es la direccion de retorno
	pop hl			;4046   ; el `pop hl` recoge la direccion de retorno, que es la tabla: por eso las tablas van DETRAS del `call`
reparte_por_tabla_en_hl:		; Con la tabla ya en HL, sin sacarla de la pila
	call palabra_de_tabla_en_hl		;4047   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	jp (hl)			;404a   ; aqui esta el unico salto indirecto del cartucho
palabra_de_tabla_doble:		; A se duplica antes de indexar: entradas de dos bytes
	add a,a			;404b   ; dos bytes por entrada
palabra_de_tabla:		; Devuelve en DE la palabra numero A de la tabla HL
	call suma_a_a_hl		;404c
	ld e,(hl)			;404f   ; y la palabra que sale es la direccion
	inc hl			;4050
	ld d,(hl)			;4051
	ret			;4052
palabra_de_tabla_en_hl:		; Lo mismo, pero devolviendola en HL
	call palabra_de_tabla_doble		;4053   ; y la devuelve en HL
	ex de,hl			;4056
	ret			;4057

; ----------------------------------------------------------------------
; EL CUADRO: cuenta, mira la escena y reparte
; ----------------------------------------------------------------------
haz_el_cuadro:		; Cuenta el cuadro y reparte la escena que toque
	ld hl,0e003h		;4058   ; el contador de cuadros, que muchas animaciones usan de reloj
	inc (hl)			;405b
	ld a,(0e000h)		;405c   ; en las escenas 0, 1 y 2 -presentacion, titulo y demostracion-
	cp 003h		;405f
	jr nc,L_4067		;4061
	ld hl,041d0h		;4063   ; DISCO: 13 bytes distintos del cartucho, con bytes de mas o de menos (tras haz_el_cuadro) | se empuja 0x41D0 a mano, para que la escena remate por ahi al volver: es el que mira si se ha pulsado algo
	push hl			;4066
L_4067:
	ld bc,(0e000h)		;4067   ; c = (0xE000) la escena, b = (0xE001) la subescena
	ld a,c			;406b
	call reparte_por_tabla		;406c   ; y a la tabla de diez

; ----------------------------------------------------------------------
; DATOS tabla_de_saltos_406f: Tabla de saltos de la despachadora 0x4046 tras
;   el call de 0x406C: 10 punteros a rutinas (0x4083, 0x409C, 0x40A3, 0x40D8,
;   0x410A, 0x414F, 0x4162, 0x4179, 0x4199, 0x41CD)
;   0x406f..0x4083  (20 bytes)
DATA_tabla_de_saltos_406f:
	defb 083h,040h,09ch,040h,0a3h,040h,0d8h,040h,00ah,041h,04fh,041h,062h,041h,079h,041h	; 406f  .@.@.@.@.AOAbAyA
	defb 099h,041h,0cdh,041h	; 407f

; ======================================================================
; CODIGO 0x4083..0x4217  (404 bytes)
; ======================================================================


escena_presentacion:		; Baja el cartel de KONAMI un paso por cuadro
	djnz L_4088		;4083   ; DISCO: 23 bytes distintos del cartucho, con bytes de mas o de menos (tras escena_presentacion)
	xor a			;4085
	jr L_40D0		;4086
L_4088:
	djnz L_4091		;4088
	call monta_el_titulo		;408a
	xor a			;408d
	jp L_40F5		;408e
L_4091:
	call pon_los_registros_del_vdp		;4091   ; monta la pantalla
	call limpia_sprites_y_nombres		;4094   ; la fuente
	call limpia_la_fuente		;4097   ; y el cartel de KONAMI
	jr L_40D3		;409a
escena_espera:
	ld hl,0e004h		;409c   ; el reloj
	dec (hl)			;409f
	ret nz			;40a0
	jr L_40F3		;40a1
escena_titulo:		; El titulo, la demostracion y el menu
	djnz L_40C3		;40a3
	call L_59EA		;40a5   ; la demostracion
	call mira_la_pausa		;40a8   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | y la pausa
	ld a,(0e064h)		;40ab   ; con demostracion en marcha no se sale
	or a			;40ae
	ret nz			;40af
	ld hl,0e062h		;40b0   ; la fase siguiente de la demostracion, de 0 a 7
	ld a,(hl)			;40b3
	inc a			;40b4
	and 007h		;40b5
	ld (hl),a			;40b7
L_40B8:
	xor a			;40b8
L_40B9:
	ld (0e000h),a		;40b9
	ld a,020h		;40bc
	ld (0e004h),a		;40be
	jr L_40FC		;40c1
L_40C3:
	ld b,0e0h		;40c3   ; borde negro
	call pon_registro_7		;40c5
	call limpia_sprites_y_nombres		;40c8   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call arranca_la_demostracion		;40cb   ; arranca la demostracion
	ld a,020h		;40ce   ; y 0x20 cuadros de espera
L_40D0:
	ld (0e004h),a		;40d0
L_40D3:
	ld hl,0e001h		;40d3   ; (0xE001) es la subescena
	inc (hl)			;40d6
	ret			;40d7
escena_cuenta_atras:		; Parpadea el rotulo y arranca la partida
	djnz L_40EB		;40d8
	ld hl,0e004h		;40da   ; el reloj del parpadeo
	dec (hl)			;40dd
	jr z,L_40D3		;40de
	bit 2,(hl)		;40e0   ; el bit 2 hace el parpadeo
	ld de,044d0h		;40e2   ; el mismo rotulo se pinta...
	jp z,pinta_texto		;40e5   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	jp pinta_texto_en_negro		;40e8
L_40EB:
	djnz L_4101		;40eb
	call L_41FE		;40ed   ; partida nueva
	call el_truco_del_arranque		;40f0   ; y el truco del arranque
L_40F3:
	ld a,020h		;40f3   ; 0x20 cuadros
L_40F5:
	ld (0e004h),a		;40f5
L_40F8:
	ld hl,0e000h		;40f8   ; a la escena siguiente
	inc (hl)			;40fb
L_40FC:
	xor a			;40fc
	ld (0e001h),a		;40fd
	ret			;4100
L_4101:
	ld a,0b7h		;4101   ; el sonido 0xB7 (va al gancho: no es el borde)
	call 0c86bh		;4103   ; DISCO: al gancho (suena_2) en vez de `call pide_pieza`
	ld a,040h		;4106
L_4108:
	jr L_40D0		;4108
escena_juego:		; La escena 4: la que el Game Master vigila
	djnz escena_se_pierde_una_vida		;410a
	ld a,(0e073h)		;410c   ; con (0xE073) puesto la fase ya estaba montada
	or a			;410f
	jr nz,L_4119		;4110
	ld a,(0e02eh)		;4112   ; y se espera a que se calle el sonido
	or a			;4115
	ret nz			;4116
	jr L_411E		;4117
L_4119:
	ld hl,0e004h		;4119
	dec (hl)			;411c
	ret nz			;411d
L_411E:
	call monta_la_fase		;411e   ; monta la fase
	ld a,001h		;4121
	ld (0e064h),a		;4123   ; y (0xE064) dice que hay partida
	jr L_40F8		;4126
escena_se_pierde_una_vida:
	ld b,0e0h		;4128   ; borde negro
	call pon_registro_7		;412a
	call limpia_sprites_y_nombres		;412d   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call monta_el_marcador		;4130
	ld hl,0e060h		;4133   ; una vida menos
	ld a,(hl)			;4136
	sub 001h		;4137   ; una vida menos, en BCD
	daa			;4139
	ld (hl),a			;413a
	call pinta_el_marcador		;413b   ; se repinta el marcador
	ld de,044fch		;413e   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | y el rotulo de STAGE con su numero
	ld hl,0392ch		;4141
	call byte_del_guion		;4144
	inc l			;4147
	call pinta_un_byte_bcd		;4148
	ld a,078h		;414b
	jr L_4108		;414d
escena_fase_pasada:
	call mira_la_pausa		;414f
	ld a,(0e00dh)		;4152   ; con (0xE00D) puesto se ha acabado el tramo
	and a			;4155
	ld a,008h		;4156
	jp nz,L_40B9		;4158
	ld a,(0e064h)		;415b   ; y con (0xE064), la demostracion
	or a			;415e
	ret nz			;415f
L_4160:
	jr L_40F3		;4160
escena_se_acabo_una_vida:		; Si no quedan vidas, el GAME OVER
	ld a,(0e060h)		;4162   ; sin vidas
	or a			;4165
	jr z,L_416D		;4166
L_4168:
	ld a,004h		;4168
	jp L_40B9		;416a
L_416D:
	ld a,0bah		;416d   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | el sonido 0xBA, el de GAME OVER (va al gancho: no es el borde)
	call 0c86bh		;416f
	ld b,0e0h		;4172   ; y otra vez negro
	call pon_registro_7		;4174
	jr L_4160		;4177
escena_game_over:
	djnz L_418A		;4179
	ld a,(0e012h)		;417b   ; hasta que no se acabe el sonido del GAME OVER
	or a			;417e
	ret nz			;417f
	ld hl,0e002h		;4180   ; se apaga el bit 6 de (0xE002): se acabo el sonido
	ld a,(hl)			;4183
	and 0bfh		;4184
	ld (hl),a			;4186
	jp L_40B8		;4187   ; a la escena 0
L_418A:
	call limpia_sprites_y_nombres		;418a   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | limpia
	ld de,04502h		;418d   ; y pinta el GAME OVER
	call pinta_texto		;4190
	call pinta_el_marcador		;4193
	jp L_40D3		;4196
escena_fase_siguiente:		; Sube la fase, el marcador de fase y el record de fase
	xor a			;4199
	ld (0e00dh),a		;419a   ; se apagan los avisos de fin de tramo
	ld (0e073h),a		;419d
	ld hl,0e006h		;41a0   ; y se guarda la fase mas alta a la que se ha llegado
	ld a,(hl)			;41a3
	cp 004h		;41a4
	jr nc,sube_de_fase		;41a6
	ld a,(0e061h)		;41a8
	cp (hl)			;41ab
	jr c,sube_de_fase		;41ac
	ld (hl),a			;41ae
sube_de_fase:
	ld hl,0e060h		;41af   ; una vida mas
	ld a,(hl)			;41b2
	add a,001h		;41b3
	daa			;41b5
	ld (hl),a			;41b6
	inc hl			;41b7   ; y una fase mas, las dos en BCD
	ld a,(hl)			;41b8
	add a,001h		;41b9
	daa			;41bb
	ld (hl),a			;41bc
	inc hl			;41bd   ; la fase interna, de 0 a 7
	inc (hl)			;41be
	ld a,(hl)			;41bf
	and 007h		;41c0
	ld (hl),a			;41c2
	jp nz,L_4168		;41c3   ; y al dar la vuelta, (0xE068) enciende el modo dificil
	ld a,001h		;41c6
	ld (0e068h),a		;41c8
	jr L_4160		;41cb
escena_final:
	jp escena_final_espera		;41cd
mira_si_se_ha_pulsado_algo:
	call lee_mando_y_teclado		;41d0   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | lo que hay pulsado
	ld hl,0e052h		;41d3   ; lo que hay pulsado, a 0xE052
	call guarda_lo_recien_pulsado_en_hl		;41d6   ; y lo que ACABA de pulsarse
	or a			;41d9
	ret z			;41da   ; sin nada nuevo, no se hace nada
	ld hl,0e004h		;41db   ; fuera la espera
	ld (hl),000h		;41de
	ld hl,0e000h		;41e0
	ld b,(hl)			;41e3
	djnz L_41F4		;41e4   ; con la escena 1 -el titulo- se sigue por aqui
	and 030h		;41e6   ; y solo con los botones de disparo
	ret z			;41e8
	ld a,040h		;41e9   ; (0xE002) enciende el sonido
	ld (0e002h),a		;41eb
	ld (hl),003h		;41ee   ; escena 3, subescena 0: a jugar
	inc hl			;41f0
	ld (hl),000h		;41f1
	ret			;41f3
L_41F4:
	ld (hl),001h		;41f4   ; y desde cualquier otra escena, se vuelve al titulo
	ld a,03dh		;41f6   ; con el silencio
	call 0c86bh		;41f8   ; DISCO: al gancho (suena_2) en vez de `call pide_pieza`
	jp monta_el_titulo		;41fb
L_41FE:
	ld hl,0e056h		;41fe   ; desde el marcador
	ld bc,006fah		;4201   ; borra 0x6FA bytes, hasta 0xE750
	ld d,h			;4204
	ld e,l			;4205
	inc e			;4206
	ld (hl),000h		;4207
	ldir		;4209
	ld hl,04217h		;420b   ; y pone las cuatro variables de arranque
	ld de,0e060h		;420e
	ld bc,00004h		;4211
	ldir		;4214
	ret			;4216

; ----------------------------------------------------------------------
; DATOS partida_recien_puesta: Los cuatro bytes que 0x4217 copia a 0xE060:
;   tres vidas, fase 1, fase interna 0 y el umbral de la vida extra en 0x10
;   (10.000 puntos en BCD)
;   0x4217..0x421b  (4 bytes)
DATA_partida_recien_puesta:
	defb 003h,001h,000h,010h	; 4217

; ======================================================================
; CODIGO 0x421b..0x432e  (275 bytes)
; ======================================================================


suma_puntos_bc:		; Con el byte alto a cero
	ld c,000h		;421b
suma_puntos:		; DE:C se suma en BCD a la puntuacion de 0xE056; topa en 999999 y, si se pasa el umbral de (0xE063), regala una vida
	ld a,(0e002h)		;421d   ; el bit 6 de (0xE002) es el que deja sumar
	add a,a			;4220   ; subido al 7 para poder mirarlo con `ret p`
	ret p			;4221
	ld hl,0e056h		;4222   ; el marcador, tres bytes en BCD
	ld a,(hl)			;4225
	add a,e			;4226   ; el byte bajo
	daa			;4227   ; y `daa` arregla el resultado a decimal
	ld (hl),a			;4228
	inc hl			;4229
	ld a,(hl)			;422a   ; el de en medio, con acarreo
	adc a,d			;422b
	daa			;422c
	ld (hl),a			;422d
	inc hl			;422e
	ld a,(hl)			;422f   ; y el alto
	adc a,c			;4230
	daa			;4231
	ld (hl),a			;4232
	jr nc,L_4242		;4233   ; si se pasa de 999999
	ld bc,09999h		;4235   ; se clava en 999999
	ld (0e053h),bc		;4238   ; y tambien el record
	ld (0e054h),bc		;423c
	jr pinta_puntuacion_y_record		;4240
L_4242:
	ex de,hl			;4242
	ld hl,0e063h		;4243   ; el umbral de la vida extra
	cp (hl)			;4246
	jr c,L_4258		;4247
	ld a,(hl)			;4249
	ld b,010h		;424a   ; se sube 0x10 -diez mil puntos- para la siguiente
	add a,b			;424c
	daa			;424d
	jr nc,L_4252		;424e
	ld a,0ffh		;4250
L_4252:
	ld (hl),a			;4252
	push de			;4253
	call una_vida_mas		;4254
	pop de			;4257
L_4258:
	ld b,003h		;4258
	ld hl,0e055h		;425a
	ex de,hl			;425d
L_425E:
	ld a,(de)			;425e   ; el marcador contra el record, byte a byte
	sub (hl)			;425f
	jr c,L_4268		;4260
	jr nz,pinta_puntuacion_y_record		;4262   ; si es mayor, no hay record nuevo
	dec l			;4264
	dec e			;4265
	djnz L_425E		;4266
L_4268:
	ld bc,00003h		;4268
	ld e,055h		;426b
	ld l,058h		;426d
	lddr		;426f
	jr pinta_puntuacion_y_record		;4271
una_vida_mas:
	ld hl,0e060h		;4273
	ld a,(hl)			;4276
	cp 099h		;4277   ; con 99 vidas ya no se suman mas
	ret z			;4279
	add a,001h		;427a   ; una mas, en BCD
	daa			;427c
	ld (hl),a			;427d
	ld a,015h		;427e   ; y su sonido
	call 0c828h		;4280   ; DISCO: al gancho (suena) en vez de `call pide_pieza_si_la_escena_lo_permite`
pinta_las_vidas:
	ld hl,03af5h		;4283   ; las vidas, en 0x3AF5
	ld de,0e060h		;4286
	ld b,001h		;4289
	jr escribe_en_bcd		;428b
pinta_el_marcador:		; Los cuatro rotulos, las vidas, la fase, la puntuacion y el record
	ld de,044e1h		;428d   ; los cuatro rotulos
	call pinta_texto		;4290   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call pinta_las_vidas		;4293   ; las vidas
	call pinta_la_fase		;4296   ; y la fase
pinta_puntuacion_y_record:
	ld hl,03aebh		;4299   ; la puntuacion, en 0x3AEB
	ld de,0e055h		;429c
	call L_42A8		;429f
	ld hl,03ae2h		;42a2   ; y el record, en 0x3AE2
	ld de,0e058h		;42a5
L_42A8:
	ld b,003h		;42a8
	jr escribe_en_bcd		;42aa
pinta_la_fase:
	ld hl,03afch		;42ac   ; la fase, en 0x3AFC
pinta_un_byte_bcd:
	ld de,0e061h		;42af
	ld b,001h		;42b2
escribe_en_bcd:		; Nibble alto y bajo por separado, +0x10 para caer en las cifras de la fuente; el `ld c,0xFF` come los ceros a la izquierda
	ld c,000h		;42b4   ; sin ceros a la izquierda de momento
L_42B6:
	ld a,(de)			;42b6   ; el nibble alto
	rra			;42b7
	rra			;42b8
	rra			;42b9
	rra			;42ba
	and 00fh		;42bb   ; en cifras de 0 a 9
	jr z,L_42C1		;42bd
	ld c,0ffh		;42bf
L_42C1:
	dec b			;42c1   ; el ultimo byte los pinta siempre
	jr nz,L_42C6		;42c2
	ld c,0ffh		;42c4
L_42C6:
	inc b			;42c6
	add a,010h		;42c7   ; +0x10 para caer en las cifras de la fuente
	and c			;42c9
	call 0004dh		;42ca   ; BIOS WRTVRM - Writes data in VRAM | WRTVRM de una en una
	inc hl			;42cd
	ld a,(de)			;42ce
	and 00fh		;42cf
	jr z,L_42D5		;42d1
	ld c,0ffh		;42d3
L_42D5:
	add a,010h		;42d5
	and c			;42d7
	call 0004dh		;42d8   ; BIOS WRTVRM - Writes data in VRAM
	dec de			;42db
	inc hl			;42dc
	djnz L_42B6		;42dd
	ret			;42df

; ----------------------------------------------------------------------
; DE PIXELES A CASILLA. Con (x,y) en HL devuelve en HL la direccion de la
; tabla de nombres: y/8 por 32 mas x/8, y el 0x38 de arriba, que es la
; tabla de nombres de 0x3800.
; ----------------------------------------------------------------------
de_pixeles_a_direccion:		; De (x,y) en HL a la direccion de la tabla de nombres
	ld a,l			;42e0   ; la x
	rra			;42e1   ; partida por ocho, arrastrando los bits de la y
	rra			;42e2
	rra			;42e3
	rra			;42e4
	rr h		;42e5
	rra			;42e7
	rr h		;42e8
	rra			;42ea
	rr h		;42eb
	ld l,h			;42ed
	and 003h		;42ee   ; la y ya cabe en dos bits...
	add a,038h		;42f0   ; ...y con 0x38 delante sale la direccion de 0x3800
	ld h,a			;42f2
	ret			;42f3
limpia_sprites_y_nombres:		; Aparca los 32 sprites en 0x3B00 -y su sombra de 0xE320- y borra la tabla de nombres
	ld hl,03b00h		;42f4   ; el primer atributo, aparcado en 0xD0
	ld a,0d0h		;42f7
	call 0004dh		;42f9   ; BIOS WRTVRM - Writes data in VRAM
	ld hl,03b01h		;42fc   ; y los demas con 0xC3
	ld bc,0007fh		;42ff
	ld a,0c3h		;4302
	call 00056h		;4304   ; BIOS FILVRM - Fills VRAM with value
	ld hl,0e320h		;4307   ; lo mismo en la sombra de la RAM
	ld de,0e321h		;430a
	ld bc,0005fh		;430d
	ld (hl),0c3h		;4310
	ldir		;4312
	ld hl,03800h		;4314   ; la tabla de nombres
	ld bc,00300h		;4317
	xor a			;431a
	jp 00056h		;431b   ; BIOS FILVRM - Fills VRAM with value | a cero de un golpe
abre_para_escribir:		; SETWRT y deja en C' el puerto de datos del VDP
	ex af,af'			;431e   ; guarda a, que el que llama lo esta usando
	call 00053h		;431f   ; BIOS SETWRT - Enables VDP to write
	exx			;4322
	ld a,(00007h)		;4323   ; 0x0007 de la ROM del BIOS trae el puerto de datos del VDP
	ld c,a			;4326
	exx			;4327
	ex af,af'			;4328
	ret			;4329
vuelca_a_vram:
	ex de,hl			;432a   ; LDIRVM con los registros al reves
	jp 0005ch		;432b   ; BIOS LDIRVM - Block transfers to VRAM from memory

; ----------------------------------------------------------------------
; DATOS tres_tercios_suelto: Codigo que el trazado no alcanza (ningun call/jp
;   ni palabra de la imagen apunta a 0x432E): llama tres veces a 0x432A
;   (LDIRVM con los registros al reves) sumando 0x0800 a HL cada vez, los tres
;   tercios de la pantalla. El cartucho no lo trae
;   0x432e..0x4341  (19 bytes)
DATA_tres_tercios_suelto:
	defb 0d9h,006h,003h,0d9h,0c5h,0d5h,0cdh,02ah,043h,011h,000h,008h,019h,0d1h,0c1h,0d9h	; 432e  .......*C.......	DISCO: datos distintos del cartucho (rellena_los_tres_bancos) (desde 0x432E, 19 bytes)
	defb 010h,0f1h,0c9h	; 433e

; ======================================================================
; CODIGO 0x4341..0x443f  (254 bytes)
; ======================================================================


rellena_los_tres_bancos:
	ld d,003h		;4341   ; los tres bancos
L_4343:
	push bc			;4343
	push de			;4344
	call 00056h		;4345   ; BIOS FILVRM - Fills VRAM with value | uno cada vuelta
	ld de,00800h		;4348
	add hl,de			;434b
	pop de			;434c
	pop bc			;434d
	dec d			;434e
	jr nz,L_4343		;434f
	ret			;4351
descomprime_en_los_tres_bancos:
	ld b,003h		;4352
L_4354:
	push bc			;4354
	push de			;4355
	call descomprime		;4356   ; la misma tanda en cada banco
	ld de,00800h		;4359   ; 0x800 mas alla
	add hl,de			;435c
	pop de			;435d
	pop bc			;435e
	djnz L_4354		;435f
	ret			;4361
vuelca_el_guion_en_los_tres_tercios:
	ld b,003h		;4362
L_4364:
	push bc			;4364
	push de			;4365
	call descomprime_espejado		;4366   ; y aqui espejada
	ld de,00800h		;4369
	add hl,de			;436c
	pop de			;436d
	pop bc			;436e
	djnz L_4364		;436f
	ret			;4371
pinta_texto:		; Guion de rotulos: palabra con la direccion de VRAM, codigos de casilla, 0xFE para cambiar de sitio y 0xFF para acabar
	ld c,0ffh		;4372
pinta_texto_desde_la_palabra:
	ex de,hl			;4374
	ld e,(hl)			;4375   ; los dos primeros bytes son la direccion de VRAM
	inc hl			;4376
	ld d,(hl)			;4377
	ex de,hl			;4378
	inc de			;4379   ; y el guion sigue detras
byte_del_guion:
	ld a,(de)			;437a
	inc de			;437b   ; el byte siguiente del guion
	ld b,a			;437c
	inc b			;437d   ; 0xFF: se acabo
	ret z			;437e
	inc b			;437f   ; 0xFE: cambia de sitio y sigue
	jr z,pinta_texto_desde_la_palabra		;4380
	and c			;4382   ; aqui es donde la mascara decide
	call 0004dh		;4383   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;4386
	jr byte_del_guion		;4387
pinta_texto_en_negro:		; Lo mismo con la mascara a cero: borra el rotulo
	ld c,000h		;4389   ; c = 0: el mismo guion, pero escribiendo ceros
	jr pinta_texto_desde_la_palabra		;438b
descomprime_desde_la_palabra:
	ex de,hl			;438d
	ld e,(hl)			;438e   ; la direccion de VRAM, dentro del guion
	inc hl			;438f
	ld d,(hl)			;4390
	ex de,hl			;4391
	inc de			;4392
descomprime:
	ld c,000h		;4393   ; sin espejar
descomprime_en_hl:
	call abre_para_escribir		;4395   ; con el destino ya puesto
byte_del_bloque_comprimido:		; El formato: n con el bit 7 puesto = n bytes tal cual; n sin el bit 7 = el byte siguiente repetido n veces; 0x80 = cambio de direccion; 0x00 = fin
	ld a,(de)			;4398   ; el byte de cuenta
	and a			;4399
	ret z			;439a   ; el 0x00 cierra el bloque
	inc de			;439b
	ld b,a			;439c
	and 07fh		;439d   ; sin el bit 7: la cuenta
	cp b			;439f   ; si eran iguales, es una repeticion
	jr z,L_43B1		;43a0
	and a			;43a2
	jr z,descomprime_desde_la_palabra		;43a3
	ld b,a			;43a5
L_43A6:
	call lee_y_traduce		;43a6   ; b bytes tal cual
	exx			;43a9
	out (c),a		;43aa   ; por el puerto del VDP
	exx			;43ac
	djnz L_43A6		;43ad
	jr byte_del_bloque_comprimido		;43af
L_43B1:
	call lee_y_traduce		;43b1
L_43B4:
	exx			;43b4
	out (c),a		;43b5
	exx			;43b7
	djnz L_43B4		;43b8
	jr byte_del_bloque_comprimido		;43ba
lee_y_traduce:		; El byte que sale, pasado por el banco de casillas de (0xE661): cinco codigos -0xE1, 0xEC, 0xE8, 0xE6 y 0xE5- bajan 0x50, y otros 0x50 mas si esta el bit 1
	ld a,(0e661h)		;43bc   ; el banco de casillas de esta fase
	or a			;43bf
	ld a,(de)			;43c0   ; el byte que sale del guion
	inc de			;43c1
	jr z,espeja_si_toca		;43c2   ; sin banco, no se traduce
	cp 0e1h		;43c4   ; los cinco codigos que se traducen
	jr z,L_43D7		;43c6
	cp 0ech		;43c8
	jr z,L_43D7		;43ca
	cp 0e8h		;43cc
	jr z,L_43D7		;43ce
	cp 0e6h		;43d0
	jr z,L_43D7		;43d2
	cp 0e5h		;43d4
	ret nz			;43d6
L_43D7:
	sub 050h		;43d7   ; los cinco codigos bajan 0x50
	ex af,af'			;43d9
	ld a,(0e661h)		;43da
	push bc			;43dd
	ld b,a			;43de
	ex af,af'			;43df
	bit 1,b		;43e0   ; y con el bit 1 del banco, otros 0x50
	pop bc			;43e2
	ret z			;43e3
	sub 050h		;43e4
	ret			;43e6
espeja_si_toca:
	bit 0,c		;43e7   ; y con c a uno, el byte sale del reves
	ret z			;43e9
vuelve_los_bits:		; Da la vuelta a los ocho bits de A
	push bc			;43ea   ; los ocho bits, al reves
	ld c,a			;43eb
	ld b,008h		;43ec
L_43EE:
	rr c		;43ee
	rla			;43f0
	djnz L_43EE		;43f1
	pop bc			;43f3
	ret			;43f4
descomprime_espejado:
	ld c,001h		;43f5   ; espejado
	jr descomprime_en_hl		;43f7
espeja_sprites:
	call espeja_un_sprite		;43f9   ; uno
	ld a,020h		;43fc   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | y el siguiente, 32 bytes mas alla
	call suma_a_a_de		;43fe
	dec c			;4401
	jr nz,espeja_sprites		;4402
	ret			;4404
espeja_un_sprite:
	push de			;4405   ; dieciseis filas de golpe
L_4406:
	ld b,010h		;4406
L_4408:
	call 0004ah		;4408   ; BIOS RDVRM - Reads the content of VRAM | lee de la VRAM
	call vuelve_los_bits		;440b   ; le da la vuelta a los ocho bits
	ex de,hl			;440e
	call 0004dh		;440f   ; BIOS WRTVRM - Writes data in VRAM | y la escribe en el destino
	ex de,hl			;4412
	inc e			;4413
	inc hl			;4414
	djnz L_4408		;4415
	ld a,e			;4417
	sub 020h		;4418
	ld e,a			;441a
	bit 4,e		;441b   ; el bit 4 dice cuando se han hecho las dos mitades
	jr z,L_4406		;441d
	pop de			;441f
	ret			;4420
L_4421:
	call 0c8d7h		;4421   ; DISCO: al gancho (inicia_scc) en vez de el cartucho
	ld hl,00000h		;4424   ; borra los 16 KB de VRAM enteros
	ld bc,04000h		;4427
	xor a			;442a
	call 00056h		;442b   ; BIOS FILVRM - Fills VRAM with value
pon_los_registros_del_vdp:
	ld hl,0443fh		;442e   ; la tabla de ocho registros
	ld d,008h		;4431
	ld c,000h		;4433
L_4435:
	ld b,(hl)			;4435
	call 00047h		;4436   ; BIOS WRTVDP - Writes data in the VDP-register
	inc hl			;4439
	inc c			;443a
	dec d			;443b
	jr nz,L_4435		;443c
	ret			;443e

; ----------------------------------------------------------------------
; DATOS registros_del_vdp: Los ocho valores de R0 a R7. R3=0x7F y R4=0x07
;   ponen los COLORES en 0x0000 y los PATRONES en 0x2000, o sea al reves de lo
;   corriente; los nombres en 0x3800, los sprites en 0x1800 y sus atributos en
;   0x3B00
;   0x443f..0x4447  (8 bytes)
DATA_registros_del_vdp:
	defb 002h,0e2h,00eh,07fh,007h,076h,003h,0e4h	; 443f  .....v..

; ======================================================================
; CODIGO 0x4447..0x4492  (75 bytes)
; ======================================================================


pon_registro_7:
	ld c,007h		;4447   ; el registro 7 lleva el borde en el nibble bajo
	jp 00047h		;4449   ; BIOS WRTVDP - Writes data in the VDP-register | DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
lee_los_mandos:
	call lee_mando_y_teclado		;444c   ; lo que hay pulsado
guarda_lo_recien_pulsado:
	ld hl,0e009h		;444f   ; aqui se entra tambien DESDE LA DEMOSTRACION
guarda_lo_recien_pulsado_en_hl:		; (hl) queda con lo que hay pulsado y (hl-1) con lo que ACABA de pulsarse
	ld c,(hl)			;4452   ; lo de antes
	ld (hl),a			;4453
	xor c			;4454   ; lo que ha cambiado
	and (hl)			;4455   ; y de eso, lo que se acaba de PULSAR
	dec hl			;4456
	ld (hl),a			;4457
	ret			;4458
lee_mando_y_teclado:		; Junta el mando del PSG con las filas 7 y 8 del teclado en un solo byte
	ld e,08fh		;4459   ; 0x8F selecciona el puerto A del PSG como entrada
	ld a,00fh		;445b
	call 00093h		;445d   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,00eh		;4460   ; y el registro 14 trae el mando
	di			;4462
	call 00096h		;4463   ; BIOS RDPSG - Reads value from PSG-register
	ei			;4466
	cpl			;4467   ; el mando da los bits al reves
	and 03fh		;4468
	push af			;446a
	ld a,007h		;446b   ; fila 7 del teclado
	call 00141h		;446d   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	cpl			;4470
	rrca			;4471
	and 020h		;4472
	ld e,a			;4474
	ld a,008h		;4475   ; fila 8
	call 00141h		;4477   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	cpl			;447a
	rrca			;447b
	rrca			;447c
	ld b,a			;447d
	and 004h		;447e   ; el bit 2: izquierda
	or e			;4480
	ld c,a			;4481
	ld a,b			;4482
	rrca			;4483
	rrca			;4484
	ld b,a			;4485
	and 018h		;4486   ; los bits 3 y 4: derecha y disparo
	or c			;4488
	ld c,a			;4489
	ld a,b			;448a
	rrca			;448b
	and 003h		;448c   ; y los dos ultimos
	or c			;448e
	pop bc			;448f
	or b			;4490   ; y las dos cosas se juntan en el mismo byte
	ret			;4491

; ----------------------------------------------------------------------
; DATOS fondo_de_la_presentacion: Bloque comprimido para la tabla de nombres
;   desde 0x394A: el cartel de KONAMI que baja
;   0x4492..0x44a3  (17 bytes)
DATA_fondo_de_la_presentacion:
	defb 04ah,039h,00ch,05ah,080h,06ch,039h,088h,024h,022h,027h,025h,02dh,01bh,023h,01dh	; 4492  J9.Z.l9.$"'%-.#.
	defb 000h	; 44a2

; ----------------------------------------------------------------------
; DATOS rotulos_del_titulo: KNIGHTMARE en la fila 4, (c)KONAMI 1986 en la 12 y
;   PUSH SPACE KEY en la 16; los codigos son casillas de la fuente, no ASCII
;   (tools/guiones.py)
;   0x44a3..0x44d0  (45 bytes)
DATA_rotulos_del_titulo:
	defb 08bh,038h,028h,02ah,020h,01eh,01fh,025h,021h,01bh,023h,01dh,0feh,08ah,039h,01ah	; 44a3  .8(* ..%!.#...9.
	defb 028h,022h,02ah,01bh,021h,020h,000h,011h,019h,018h,016h,0feh,009h,03ah,02bh,02ch	; 44b3  ("*.! .......:+,
	defb 024h,01fh,000h,024h,02bh,01bh,01ch,01dh,000h,028h,01dh,02eh,0ffh	; 44c3  $..$+....(...

; ----------------------------------------------------------------------
; DATOS rotulo_play_start: PLAY START, encima de donde estaba el PUSH SPACE
;   KEY
;   0x44d0..0x44e1  (17 bytes)
DATA_rotulo_play_start:
	defb 009h,03ah,000h,000h,02bh,029h,01bh,02eh,000h,024h,025h,01bh,023h,025h,000h,000h	; 44d0  .:..+)...$%.#%..
	defb 0ffh	; 44e0

; ----------------------------------------------------------------------
; DATOS rotulos_del_marcador: SCORE, HISCORE, REST y STAGE, los cuatro de la
;   fila 22
;   0x44e1..0x4502  (33 bytes)
DATA_rotulos_del_marcador:
	defb 0cah,03ah,01fh,020h,024h,01ch,022h,023h,01dh,0feh,0c3h,03ah,024h,01ch,022h,023h	; 44e1  .:. $."#...:$."#
	defb 01dh,0feh,0d3h,03ah,023h,01dh,024h,025h,0feh,0d9h,03ah,024h,025h,01bh,01eh,01dh	; 44f1  ...:#.$%..:$%...
	defb 0ffh	; 4501

; ----------------------------------------------------------------------
; DATOS rotulo_game_over: GAME OVER en la fila 9
;   0x4502..0x450f  (13 bytes)
DATA_rotulo_game_over:
	defb 02bh,039h,01eh,01bh,021h,01dh,000h,000h,022h,026h,01dh,023h,0ffh	; 4502  +9..!..."&.#.

; ======================================================================
; CODIGO 0x450f..0x4543  (52 bytes)
; ======================================================================


limpia_la_fuente:		; Casillas 0x00 a 0x0F: patron a cero y color 0..15, o sea dieciseis cuadros macizos
	ld hl,02000h		;450f   ; las dieciseis primeras casillas
	ld bc,00080h		;4512
	xor a			;4515
	call rellena_los_tres_bancos		;4516   ; a cero
	ld hl,00000h		;4519   ; y su color, uno distinto cada una
	ld de,00008h		;451c
	ld b,010h		;451f
L_4521:
	push bc			;4521
	ld bc,00008h		;4522   ; ocho bytes por casilla
	push hl			;4525
	call rellena_los_tres_bancos		;4526
	pop hl			;4529
	add hl,de			;452a   ; y a la casilla siguiente
	inc a			;452b
	pop bc			;452c
	djnz L_4521		;452d
monta_la_fuente:		; Las 35 casillas de la fuente en los tres bancos, en blanco sobre transparente
	ld de,04543h		;452f   ; la fuente
	ld hl,02080h		;4532   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call descomprime_en_los_tres_bancos		;4535
	ld a,0f0h		;4538   ; blanco sobre transparente
	ld hl,00080h		;453a
	ld bc,00118h		;453d   ; las 35 casillas de la fuente
	jp rellena_los_tres_bancos		;4540

; ----------------------------------------------------------------------
; DATOS fuente: Comprimida; 280 bytes = 35 casillas, que es justo el 0x118 del
;   relleno de color de 0x453D. En orden: las diez cifras, el simbolo de
;   copyright, las doce letras mas usadas en orden alfabetico (A C E G H I M O
;   R S T V), las ocho que faltaban (F K L N P U W Y) tambien en orden, y al
;   final punto, D, cierre de exclamacion y B
;   0x4543..0x4649  (262 bytes)
DATA_fuente:
	defb 083h,000h,01ch,022h,003h,063h,085h,022h,01ch,000h,018h,038h,004h,018h,0aeh,07eh	; 4543  ...".c."...8...~
	defb 000h,03eh,063h,003h,00eh,03ch,070h,07fh,000h,03eh,063h,003h,00eh,003h,063h,03eh	; 4553  .>c..<p..>c...c>
	defb 000h,00eh,01eh,036h,066h,066h,07fh,006h,000h,07fh,060h,07eh,063h,003h,063h,03eh	; 4563  ...6ff....`~c.c>
	defb 000h,03eh,063h,060h,07eh,063h,063h,03eh,000h,07fh,063h,006h,00ch,003h,018h,0a3h	; 4573  .>c`~cc>..c.....
	defb 000h,03eh,063h,063h,03eh,063h,063h,03eh,000h,03eh,063h,063h,03fh,003h,063h,03eh	; 4583  .>cc>cc>.>cc?.c>
	defb 03ch,042h,099h,0a1h,0a1h,099h,042h,03ch,000h,01ch,036h,063h,063h,07fh,063h,063h	; 4593  <B....B<..6cc.cc
	defb 000h,03eh,063h,003h,060h,093h,063h,03eh,000h,07fh,060h,060h,07eh,060h,060h,07fh	; 45a3  .>c.`.c>..``~``.
	defb 000h,03eh,063h,060h,067h,063h,063h,03fh,000h,003h,063h,081h,07fh,003h,063h,082h	; 45b3  .>c`gcc?..c...c.
	defb 000h,03ch,005h,018h,08bh,03ch,000h,063h,077h,07fh,07fh,06bh,063h,063h,000h,03eh	; 45c3  .<...<.cw..kcc.>
	defb 005h,063h,093h,03eh,000h,07eh,063h,063h,062h,07ch,066h,063h,000h,03eh,063h,060h	; 45d3  .c.>.~ccb|fc.>c`
	defb 03eh,003h,063h,03eh,000h,07eh,006h,018h,081h,000h,004h,063h,088h,036h,01ch,008h	; 45e3  >.c>.~.....c.6..
	defb 000h,07fh,060h,060h,07eh,003h,060h,089h,000h,063h,066h,06ch,078h,07ch,06eh,067h	; 45f3  ..``~.`..cflx|ng
	defb 000h,006h,060h,08bh,07fh,000h,063h,073h,07bh,07fh,06fh,067h,063h,000h,07eh,003h	; 4603  ..`...cs{.ogc.~.
	defb 063h,084h,07eh,060h,060h,000h,006h,063h,08eh,03eh,000h,063h,063h,06bh,06bh,07fh	; 4613  c.~``..c.>.cckk.
	defb 077h,022h,000h,066h,066h,07eh,03ch,003h,018h,006h,000h,002h,018h,083h,000h,07ch	; 4623  w".ff~<........|
	defb 066h,003h,063h,083h,066h,07ch,000h,004h,018h,08bh,000h,018h,018h,000h,07eh,063h	; 4633  f.c.f|........~c
	defb 063h,07eh,063h,063h,07eh,000h	; 4643

; ======================================================================
; CODIGO 0x4649..0x469a  (81 bytes)
; ======================================================================


arranca_la_presentacion:		; Catorce pasos y el cartel arrancando en 0x3AAA
	ld a,00eh		;4649   ; catorce pasos
	ld (0e00ah),a		;464b
	ld hl,03aaah		;464e   ; empezando por la ultima fila
	ld (0e00eh),hl		;4651
monta_el_cartel:
	ld de,0469ah		;4654   ; DISCO: 8 bytes distintos del cartucho, con bytes de mas o de menos (tras arranca_la_presentacion)
	ld hl,06200h		;4657
	call descomprime_en_los_tres_bancos		;465a
	ld hl,00200h		;465d   ; y su color
	ld bc,000d8h		;4660
	ld a,0f0h		;4663   ; blanco sobre negro
	jp rellena_los_tres_bancos		;4665
baja_un_paso:
	ld hl,(0e00eh)		;4668   ; por donde va el cartel
	ld de,0ffe0h		;466b   ; una fila menos: 0x20 casillas hacia atras
	add hl,de			;466e
	ld (0e00eh),hl		;466f
	ld a,040h		;4672   ; la casilla 0x40, tres seguidas
	ld b,003h		;4674
	call escribe_seguidas_subiendo		;4676
	ld bc,00b0ch		;4679   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call escribe_seguidas_subiendo		;467c
	ld b,c			;467f
	call escribe_seguidas_subiendo		;4680
	xor a			;4683   ; y lo que queda de fila, a cero
	call 00056h		;4684   ; BIOS FILVRM - Fills VRAM with value
	ld hl,0e00ah		;4687   ; un paso menos
	dec (hl)			;468a
	ret			;468b
escribe_seguidas_subiendo:
	push hl			;468c
L_468D:
	call 0004dh		;468d   ; BIOS WRTVRM - Writes data in VRAM | casilla
	inc hl			;4690
	inc a			;4691   ; y la siguiente, una mas
	djnz L_468D		;4692
	pop de			;4694
	ld hl,00020h		;4695   ; al acabar, se baja una fila
	add hl,de			;4698
	ret			;4699

; ----------------------------------------------------------------------
; DATOS cartel_de_konami: Comprimido; los patrones del logotipo de KONAMI y el
;   simbolo de copyright, a 0x2200 en los tres bancos
;   0x469a..0x4731  (151 bytes)
DATA_cartel_de_konami:
	defb 00fh,000h,001h,001h,006h,000h,082h,0ffh,0feh,008h,00fh,084h,0c3h,0c7h,0cfh,0dfh	; 469a  ................
	defb 003h,0ffh,089h,0feh,0fch,0f8h,0f0h,0e0h,0c0h,080h,007h,007h,005h,000h,083h,003h	; 46aa  ................
	defb 0cfh,0dfh,005h,000h,083h,0e1h,0f9h,07dh,005h,000h,083h,0efh,0ffh,0f7h,005h,000h	; 46ba  .......}........
	defb 083h,007h,08fh,09eh,005h,000h,083h,0f0h,0f8h,078h,005h,000h,083h,0f7h,0ffh,0fbh	; 46ca  .........x......
	defb 005h,000h,08bh,08fh,0dfh,0f7h,00ch,01eh,01eh,00ch,000h,01eh,09eh,09eh,008h,00fh	; 46da  ................
	defb 090h,0ffh,0ffh,0dfh,0cfh,0c7h,0c3h,0c1h,0c0h,007h,087h,0c7h,0efh,0ffh,0ffh,0ffh	; 46ea  ................
	defb 0fch,004h,0deh,084h,09eh,09fh,00fh,003h,005h,03dh,083h,07dh,0f9h,0e1h,008h,0e3h	; 46fa  .........=.}....
	defb 090h,0dch,0c0h,0c7h,0deh,0dch,0deh,0cfh,0c3h,03ch,07ch,0fch,03ch,03ch,07ch,0fch	; 470a  .........<|.<<|.
	defb 0deh,008h,0f1h,008h,0e3h,008h,0deh,088h,038h,044h,0bah,0aah,0b2h,0aah,044h,038h	; 471a  ........8D....D8
	defb 003h,000h,001h,0ffh,004h,000h,000h	; 472a

; ======================================================================
; CODIGO 0x4731..0x476d  (60 bytes)
; ======================================================================


monta_el_titulo:
	ld b,0e0h		;4731
	call pon_registro_7		;4733   ; borde negro
	call limpia_sprites_y_nombres		;4736   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | borra las 768 casillas
	call monta_la_fuente		;4739
	ld hl,02300h		;473c   ; los patrones del rotulo, en los tres bancos desde 0x2300
	ld de,0476dh		;473f
	call descomprime_en_los_tres_bancos		;4742
	ld hl,00300h		;4745   ; y su color, desde 0x0300
	ld de,04871h		;4748
	call descomprime_en_los_tres_bancos		;474b
	ld hl,038cbh		;474e   ; la tabla de nombres, en 0x38CB
	ld de,00020h		;4751
	ld a,060h		;4754   ; desde la casilla 0x60
	ld c,003h		;4756   ; tres filas
L_4758:
	ld b,00bh		;4758   ; de once casillas
	push hl			;475a
L_475B:
	call 0004dh		;475b   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;475e
	inc a			;475f
	djnz L_475B		;4760
	pop hl			;4762
	add hl,de			;4763
	dec c			;4764
	jr nz,L_4758		;4765
	ld de,044a3h		;4767   ; y el rotulo del titulo
	jp pinta_texto		;476a   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)

; ----------------------------------------------------------------------
; DATOS rotulo_knightmare: Comprimido; los patrones del rotulo del titulo, a
;   0x2300 en los tres bancos
;   0x476d..0x4871  (260 bytes)
DATA_rotulo_knightmare:
	defb 002h,000h,096h,006h,00fh,01fh,01fh,01eh,00eh,01ch,01eh,00fh,0ffh,0ffh,030h,0fbh	; 476d  ..............0.
	defb 0f1h,000h,000h,038h,0fch,0fch,060h,0fch,0fch,005h,000h,083h,070h,078h,039h,003h	; 477d  ...8..`.....px9.
	defb 000h,085h,018h,03ch,01ch,01dh,0bfh,005h,000h,08bh,0e0h,070h,0b1h,000h,000h,020h	; 478d  ...<.......p...
	defb 030h,070h,071h,0e3h,0e7h,005h,000h,08bh,080h,0feh,0ffh,000h,006h,00eh,00fh,007h	; 479d  0pq.............
	defb 003h,006h,0bfh,003h,000h,08fh,00ch,09eh,01eh,00fh,0c7h,000h,070h,078h,07ch,0fch	; 47ad  ............px|.
	defb 0fch,0f8h,0e0h,00fh,00fh,003h,00eh,002h,01eh,0d1h,03eh,0f9h,0b6h,00fh,07fh,0e6h	; 47bd  ..........>.....
	defb 0dfh,0ceh,0ffh,078h,07ch,0ech,0f1h,039h,0bch,07ch,078h,031h,03bh,0fbh,0f9h,0f1h	; 47cd  ...x|..9.|x1....
	defb 0b1h,031h,03dh,0ffh,0dfh,08eh,0eeh,0feh,0ffh,0f7h,0b7h,0c7h,0cfh,00fh,00fh,0efh	; 47dd  .1=.............
	defb 0edh,0d9h,083h,0c7h,0c3h,0c0h,0cfh,0dfh,0cfh,0e3h,0efh,0ffh,080h,067h,0ffh,0ffh	; 47ed  .............g..
	defb 09bh,080h,00ch,09fh,000h,09fh,0cfh,0c0h,09fh,007h,019h,09fh,01fh,018h,09ch,039h	; 47fd  ...............9
	defb 0bfh,01eh,00ch,0f8h,07ch,038h,038h,0bch,0fch,0f9h,0c2h,003h,07ch,0d0h,07bh,077h	; 480d  ....|88.....|.{w
	defb 077h,027h,000h,0f9h,075h,076h,0eeh,0eeh,09fh,01fh,003h,0f0h,0b8h,0e1h,0ddh,03ch	; 481d  w'..uv.........<
	defb 0feh,0ffh,0c6h,0fbh,0f3h,0e7h,0e7h,0ceh,01eh,03ch,000h,0b7h,0b7h,0efh,0edh,0d9h	; 482d  .........<......
	defb 0d0h,000h,000h,083h,0c3h,0f7h,0f7h,0fbh,0fbh,07bh,038h,0ceh,0deh,0dfh,09fh,09fh	; 483d  .........{8.....
	defb 08fh,000h,000h,006h,007h,0ffh,0ffh,0f3h,003h,001h,000h,01fh,09fh,0cch,0ddh,0dfh	; 484d  ................
	defb 0dfh,08ch,000h,08dh,0cbh,0dbh,0dbh,0bbh,077h,073h,000h,084h,08ch,09eh,003h,0feh	; 485d  ........ws......
	defb 082h,0fch,038h,000h	; 486d

; ----------------------------------------------------------------------
; DATOS color_del_rotulo: Comprimido; 0x7F + 0x7F + 0x0A = 264 bytes de 0x81,
;   que son las 33 casillas del rotulo (11 x 3) en rojo sobre negro
;   0x4871..0x4878  (7 bytes)
DATA_color_del_rotulo:
	defb 07fh,081h,07fh,081h,00ah,081h,000h	; 4871

; ======================================================================
; CODIGO 0x4878..0x4aa3  (555 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; PEDIR UNA PIEZA
; ----------------------------------------------------------------------
pide_pieza_si_la_escena_lo_permite:
	di			;4878   ; aqui solo suena si la escena lo permite
	push hl			;4879
	ld hl,0e002h		;487a
	bit 6,(hl)		;487d   ; el bit 6 de (0xE002) es el que deja sonar: sin el, no se pide nada
	jr z,L_48ED		;487f
	jr L_4885		;4881
pide_pieza:
	di			;4883   ; esta es la puerta de al lado, la que suena pase lo que pase
	push hl			;4884
L_4885:
	push de			;4885
	push bc			;4886
	push af			;4887
	ld c,a			;4888   ; el numero de pieza
	ld d,03fh		;4889   ; el numero de pieza cabe en seis bits
	and d			;488b
	ld b,002h		;488c   ; dos voces por defecto
	ld hl,0e02eh		;488e   ; y la tercera voz, 0xE02C, como primera
	cp 01dh		;4891   ; los efectos por debajo de 0x1D van a la tercera voz
	jr c,L_48A2		;4893
	cp 025h		;4895
	ld hl,0e012h		;4897   ; y de 0x1D a 0x24, a la segunda
	jr c,L_48BD		;489a
	ld hl,0e012h		;489c
	inc b			;489f   ; de 0x25 arriba son piezas de tres voces
	jr L_48BD		;48a0
L_48A2:
	dec b			;48a2
	cp 018h		;48a3   ; los efectos de 0x18 y 0x19 van a la segunda voz
	jr c,L_48B1		;48a5
	ld hl,0e012h		;48a7
	cp 01ah		;48aa
	jr c,L_48B1		;48ac
	ld hl,0e020h		;48ae
L_48B1:
	ld a,c			;48b1
	or a			;48b2
	jp m,L_48C5		;48b3
	ld a,(0e600h)		;48b6   ; con (0xE600) a 2 no se interrumpe lo que suena
	cp 002h		;48b9
	jr z,L_48EA		;48bb
L_48BD:
	ld a,(hl)			;48bd   ; y si no, solo entra la pieza si pesa mas que la que hay: el numero de pieza hace de prioridad
	and d			;48be
	ld e,a			;48bf
	ld a,c			;48c0
	and d			;48c1
	cp e			;48c2
	jr c,L_48EA		;48c3
L_48C5:
	and d			;48c5
	add a,a			;48c6
	ld de,04aadh		;48c7   ; 0x4AAD es la tabla de punteros de voz MENOS DOS: la pieza 1 es la primera entrada, no hay pieza 0
	call suma_a_a_de		;48ca   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	dec hl			;48cd
	dec hl			;48ce
arranca_una_voz:
	ld (hl),001h		;48cf   ; el contador a uno: la voz suena en el cuadro siguiente
	inc hl			;48d1
	inc hl			;48d2
	ld (hl),c			;48d3   ; el numero de pieza, que es tambien su peso
	inc hl			;48d4
	ld a,(de)			;48d5   ; el puntero al guion
	ld (hl),a			;48d6
	inc hl			;48d7
	inc de			;48d8
	ld a,(de)			;48d9
	ld (hl),a			;48da
	ld a,005h		;48db   ; cinco bytes mas alla
	call suma_a_a_hl		;48dd
	xor a			;48e0   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld (hl),a			;48e1   ; las vueltas del repetidor, a cero
	ld a,005h		;48e2
	call suma_a_a_hl		;48e4
	inc de			;48e7   ; las voces de una pieza van seguidas en la tabla
	djnz arranca_una_voz		;48e8   ; dos o tres
L_48EA:
	pop af			;48ea   ; y si no, se sale sin tocar nada
	pop bc			;48eb
	pop de			;48ec
L_48ED:
	pop hl			;48ed
	ei			;48ee
	ret			;48ef

; ----------------------------------------------------------------------
; EL 0xFE DEL GUION: repetir un trozo
; ----------------------------------------------------------------------
repite_un_trozo:
	inc hl			;48f0
	ld a,(ix+009h)		;48f1   ; cuantas vueltas lleva
	inc a			;48f4
	cp (hl)			;48f5   ; contra las que pide el guion
	jr z,L_490B		;48f6   ; si ya estan hechas, se sigue de largo
	jp m,L_48FC		;48f8   ; el 0x00 quiere decir para siempre
	dec a			;48fb
L_48FC:
	ld (ix+009h),a		;48fc
	inc hl			;48ff   ; y si no, se vuelve a la direccion que trae el guion
	ld a,(hl)			;4900
	ld (ix+003h),a		;4901
	inc hl			;4904
	ld a,(hl)			;4905
	ld (ix+004h),a		;4906
	jr L_4914		;4909
L_490B:
	inc hl			;490b   ; dos bytes de la orden
	inc hl			;490c
	xor a			;490d
	ld (ix+009h),a		;490e   ; la cuenta se reinicia
	call avanza_el_guion		;4911
L_4914:
	inc (ix+000h)		;4914
	jr sigue_el_guion		;4917

; ----------------------------------------------------------------------
; EL MEZCLADOR. OJO: los bits que toca son el 3, el 4 y el 5, o sea los
; del RUIDO, no los del tono. La copia del registro 7 (0xE03A) arranca a
; cero con el borrado de 0x4014, y este es el UNICO sitio del cartucho
; que escribe el registro 7, asi que el tono de las tres voces queda
; abierto de principio a fin: para callar una voz se le baja el volumen,
; no se cierra aqui.
; Y el sentido de D es el contrario del que parece: el `dec d` manda al
; `or e` con D=1, y el registro 7 del PSG va al reves, asi que con D=1
; el bit se PONE y el ruido se APAGA.
; ----------------------------------------------------------------------
enciende_o_apaga_el_ruido:
	ld a,(0e03ah)		;4919   ; la copia del registro 7
	ld e,a			;491c
	ld a,c			;491d   ; c es 1, 3 o 5: la voz
	cp 001h		;491e
	jr z,L_4923		;4920
	dec a			;4922
L_4923:
	rlca			;4923   ; tres rotaciones dejan 0x08, 0x10 o 0x20, los bits de RUIDO
	rlca			;4924
	rlca			;4925
	dec d			;4926   ; con D a uno...
	jr z,L_492D		;4927
	cpl			;4929   ; el bit se quita y el ruido suena
	and e			;492a
	jr escribe_el_mezclador		;492b
L_492D:
	or e			;492d   ; ...el bit se pone y el ruido calla
escribe_el_mezclador:
	ld (0e03ah),a		;492e
	ld e,a			;4931
	ld a,007h		;4932   ; el registro 7 del PSG es el mezclador
	jp 00093h		;4934   ; BIOS WRTPSG - Writes data to PSG-register

; ----------------------------------------------------------------------
; EL SONIDO DE CADA CUADRO
; ----------------------------------------------------------------------
suena_el_cuadro:
	ld a,(0e03ah)		;4937   ; primero el mezclador, tal como quedo
	call escribe_el_mezclador		;493a
	ld c,001h		;493d   ; la voz A, que en el PSG es el registro 1
	ld ix,0e010h		;493f   ; y su bloque de catorce bytes
	exx			;4943
	ld b,003h		;4944   ; tres voces
	ld de,0000eh		;4946   ; catorce bytes de una a otra
L_4949:
	exx			;4949
	ld a,(ix+002h)		;494a   ; si la voz esta callada
	or a			;494d
	jr nz,L_4955		;494e
	call apaga_la_voz_y_dejala_libre		;4950   ; se apaga
	jr L_4958		;4953   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
L_4955:
	call calla_la_voz_si_lo_pide_la_orden		;4955   ; y si no, suena
L_4958:
	inc c			;4958   ; c va 1, 3, 5: son los registros de periodo de las tres voces
	inc c			;4959
	exx			;495a
	add ix,de		;495b   ; y ix salta al siguiente bloque
	djnz L_4949		;495d
	ret			;495f
calla_la_voz_si_lo_pide_la_orden:
	bit 6,a		;4960
	ld d,001h		;4962
	call z,enciende_o_apaga_el_ruido		;4964
sigue_el_guion:
	ld a,(ix+002h)		;4967   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | el estado de la voz
	or a			;496a
	jp m,envolvente		;496b   ; con el bit 7 puesto, la envolvente
	dec (ix+000h)		;496e   ; la nota sigue sonando: solo baja el contador
	ret nz			;4971
paso_del_guion:
	ld l,(ix+003h)		;4972   ; y cuando llega a cero, el guion da el siguiente paso
	ld h,(ix+004h)		;4975
	ld a,(hl)			;4978
	cp 0feh		;4979   ; 0xFE: repetir un trozo
	jp z,repite_un_trozo		;497b
	jp nc,apaga_la_voz_y_dejala_libre		;497e   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	bit 7,(ix+002h)		;4981   ; con el bit 7 puesto, lo que viene es una orden larga
	jp nz,orden_larga		;4985
	and 0f0h		;4988   ; el nibble alto de la orden
	cp 020h		;498a   ; 0x2n fija la duracion de las notas que siguen
	jr nz,L_4995		;498c
	ld a,(hl)			;498e   ; 0x2n: la duracion de las notas
	and 00fh		;498f
	ld (ix+001h),a		;4991
	inc hl			;4994
L_4995:
	ld a,(hl)			;4995
	and 0f0h		;4996
	cp 010h		;4998   ; 0x1n fija el ruido: el registro 6 del PSG y el ruido abierto en el mezclador
	jr nz,L_49AC		;499a
	ld a,(hl)			;499c   ; 0x1n: el ruido
	and 00fh		;499d
	add a,a			;499f
	ld e,a			;49a0
	ld a,006h		;49a1
	call 00093h		;49a3   ; BIOS WRTPSG - Writes data to PSG-register | el registro 6 del PSG es el periodo del ruido
	ld d,000h		;49a6
	call enciende_o_apaga_el_ruido		;49a8   ; y con D=0 se abre el ruido de esa voz en el mezclador
	inc hl			;49ab
L_49AC:
	ld a,(hl)			;49ac

; ----------------------------------------------------------------------
; LA NOTA
; ----------------------------------------------------------------------
toca_la_nota:
	and 0f0h		;49ad   ; el nibble alto es el semitono
	ld b,a			;49af
	xor (hl)			;49b0   ; lo que queda es el semitono
	ld d,a			;49b1
	inc hl			;49b2
	ld e,(hl)			;49b3   ; y detras va el segundo byte de la nota
	call avanza_el_guion		;49b4   ; y el byte siguiente
	ex de,hl			;49b7   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call pon_el_periodo		;49b8   ; se escribe el periodo en el PSG
	ld a,b			;49bb
	rrca			;49bc   ; el nibble bajo, bajado
	rrca			;49bd
	rrca			;49be
	rrca			;49bf
L_49C0:
	ld h,a			;49c0
	ld e,(ix+001h)		;49c1   ; la duracion que fijo el 0x2n
	ld (ix+000h),e		;49c4
	ld a,(ix+00ch)		;49c7   ; mas el ataque
	add a,e			;49ca
	ld (ix+008h),a		;49cb   ; en el contador de la envolvente
	jr escribe_el_volumen		;49ce

; ----------------------------------------------------------------------
; CALLAR LA VOZ Y DEJARLA LIBRE
; ----------------------------------------------------------------------
apaga_la_voz_y_dejala_libre:
	ld d,001h		;49d0
	call enciende_o_apaga_el_ruido		;49d2   ; con D=1: se cierra el ruido de esa voz
	xor a			;49d5
	ld (ix+002h),a		;49d6   ; y la voz queda libre
	ld (ix+00bh),a		;49d9
	ld h,a			;49dc
	jr escribe_el_volumen		;49dd

; ----------------------------------------------------------------------
; LA ENVOLVENTE
; ----------------------------------------------------------------------
envolvente:
	dec (ix+000h)		;49df   ; la nota se acaba
	jp z,paso_del_guion		;49e2   ; al llegar a cero, el guion sigue
	dec (ix+008h)		;49e5   ; el volumen baja
	ld a,(ix+008h)		;49e8
	cp (ix+000h)		;49eb   ; hasta el sostenido
	jr nz,L_49F9		;49ee
	ld e,a			;49f0
	ld a,(ix+00dh)		;49f1   ; y de ahi, la caida
	cp e			;49f4
	ld a,e			;49f5
	jr nc,L_49FC		;49f6
	ret			;49f8
L_49F9:
	dec (ix+008h)		;49f9
L_49FC:
	ld a,(ix+007h)		;49fc   ; el volumen de ahora
	dec a			;49ff   ; uno menos cada vez
	ret m			;4a00   ; y por debajo de cero, nada
	ld (ix+007h),a		;4a01
	ld h,a			;4a04
escribe_el_volumen:
	ld a,c			;4a05   ; c es 1, 3 o 5
	rrca			;4a06   ; una rotacion y sumar 0x88 los convierte en los registros 8, 9 y 10, que son los tres volumenes: un truco para no llevar tabla
	add a,088h		;4a07
	ld e,h			;4a09
	jp 00093h		;4a0a   ; BIOS WRTPSG - Writes data to PSG-register | el registro de volumen de esa voz

; ----------------------------------------------------------------------
; LAS ORDENES LARGAS
; ----------------------------------------------------------------------
orden_larga:
	ld a,(hl)			;4a0d
	and 0f0h		;4a0e   ; 0xDn fija el paso del volumen
	cp 0d0h		;4a10
	ld a,(hl)			;4a12
	jr nz,L_4A1C		;4a13
	and 00fh		;4a15
	ld (ix+00ah),a		;4a17   ; el paso, en el nibble bajo
	inc hl			;4a1a
	ld a,(hl)			;4a1b
L_4A1C:
	cp 0f0h		;4a1c   ; 0xFn, el ataque y el sostenido
	jr c,L_4A38		;4a1e
	and 00fh		;4a20
	ld (ix+006h),a		;4a22
	inc hl			;4a25
	ld a,(hl)			;4a26
	and 00fh		;4a27   ; el sostenido, en el nibble bajo
	ld (ix+00dh),a		;4a29
	xor (hl)			;4a2c   ; y el ataque en el alto
	rrca			;4a2d
	rrca			;4a2e
	rrca			;4a2f
	rrca			;4a30
	and 00fh		;4a31
	ld (ix+00ch),a		;4a33
	inc hl			;4a36
	ld a,(hl)			;4a37
L_4A38:
	cp 0e0h		;4a38   ; 0xEn
	jr c,L_4A4D		;4a3a
	and 00fh		;4a3c
	bit 3,a		;4a3e   ; con el bit 3 puesto es el desafine
	jr z,L_4A48		;4a40
	ld (ix+00bh),a		;4a42   ; con el bit 3, el desafine
	inc hl			;4a45
	jr orden_larga		;4a46
L_4A48:
	ld (ix+005h),a		;4a48   ; y sin el, la octava
	inc hl			;4a4b
	ld a,(hl)			;4a4c
L_4A4D:
	and 00fh		;4a4d   ; y lo que queda es cuantas veces se suma el paso del volumen
	ld b,a			;4a4f
	ld a,(ix+00ah)		;4a50
	jr z,L_4A5A		;4a53
L_4A55:
	add a,(ix+00ah)		;4a55   ; de ahi sale el volumen de arranque
	djnz L_4A55		;4a58
L_4A5A:
	ld (ix+001h),a		;4a5a
	ld a,(hl)			;4a5d   ; y detras, ya, la nota
	call avanza_el_guion		;4a5e   ; y el guion avanza
	and 0f0h		;4a61
	rrca			;4a63
	rrca			;4a64
	rrca			;4a65
	rrca			;4a66
	ld b,a			;4a67
	sub 00ch		;4a68   ; el semitono 0x0C deja el volumen a cero: es el silencio
	jr z,L_4A6F		;4a6a
	ld a,(ix+006h)		;4a6c
L_4A6F:
	ld (ix+007h),a		;4a6f
	call L_49C0		;4a72   ; el volumen, escrito
	ld hl,04aa3h		;4a75   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,b			;4a78
	call suma_a_a_hl		;4a79   ; el periodo de esa nota, en la octava mas alta
	ld l,(hl)			;4a7c
	ld h,000h		;4a7d
	ld a,(ix+005h)		;4a7f   ; y la octava
	or a			;4a82
	jr z,pon_el_periodo		;4a83
	ld b,a			;4a85
L_4A86:
	add hl,hl			;4a86   ; doblar el periodo es bajar una octava exacta
	djnz L_4A86		;4a87
pon_el_periodo:
	ld a,(ix+00bh)		;4a89   ; con esto se le suma uno, para desafinar a proposito
	or a			;4a8c
	jr z,escribe_las_dos_mitades_del_tono		;4a8d
	inc hl			;4a8f
escribe_las_dos_mitades_del_tono:
	ld a,c			;4a90   ; c es el registro alto del periodo
	ld e,h			;4a91
	call 00093h		;4a92   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,c			;4a95
	dec a			;4a96   ; y c-1 el bajo
	ld e,l			;4a97
	jp 00093h		;4a98   ; BIOS WRTPSG - Writes data to PSG-register
avanza_el_guion:
	inc hl			;4a9b   ; el guion avanza un byte
	ld (ix+003h),l		;4a9c
	ld (ix+004h),h		;4a9f   ; y queda apuntado
	ret			;4aa2

; ----------------------------------------------------------------------
; DATOS periodos_de_los_doce_semitonos: Doce bytes, de 0x6B a 0x39: la octava
;   mas alta. Las razones entre uno y el siguiente dan 1,059, que es la raiz
;   doceava de dos; y bajar de octava es doblar el periodo, que es lo que
;   hacen los `add hl,hl` de 0x4A86
;   0x4aa3..0x4aaf  (12 bytes)
DATA_periodos_de_los_doce_semitonos:
	defb 06bh,065h,05fh,05ah,055h,050h,04ch,047h,043h,040h,03ch,039h	; 4aa3  ke_ZUPLGC@<9

; ----------------------------------------------------------------------
; DATOS punteros_de_voz: 63 punteros, uno por VOZ: cada pieza gasta una, dos o
;   tres seguidos. La cuenta de 0x48C7 es 0x4AAD + n*2, o sea que la pieza 1
;   es la primera entrada -no hay pieza 0-, y el `and 0x3F` de 0x488B topa el
;   numero en 63, que es justo el ultimo. Los 63 caen dentro del bloque de
;   guiones, y 55 son distintos: 0x5349, la voz vacia, se repite en las piezas
;   que gastan menos voces (con sus punteros recolocados)
;   0x4aaf..0x4b2d  (126 bytes)
DATA_punteros_de_voz:
	defb 088h,04bh,0a6h,04bh,0e5h,04dh,029h,04dh,0f7h,04dh,00bh,04eh,03bh,04bh,0e9h,04ch	; 4aaf  .K.K.M)M.M.N.K.L
	defb 0d8h,04eh,056h,04bh,050h,04dh,044h,04dh,0dbh,04bh,0eah,04eh,0b6h,04eh,094h,04eh	; 4abf  .NVKPMDM.K.N.N.N
	defb 0aeh,04eh,07ah,04eh,081h,04bh,049h,053h,0c0h,04eh,023h,04fh,0bfh,04ch,006h,04dh	; 4acf  .NzN.KIS.N#O.L.M
	defb 014h,04dh,095h,04dh,07fh,04dh,049h,053h,005h,051h,0a8h,051h,0eah,04fh,052h,050h	; 4adf  .M.M.MIS.Q.Q.ORP
	defb 052h,04fh,049h,053h,086h,04fh,098h,04fh,031h,04eh,04fh,04eh,06dh,04eh,049h,053h	; 4aef  ROIS.O.O1NONmNIS
	defb 02dh,04bh,02eh,04bh,0ffh,04bh,080h,04ch,042h,04ch,0d3h,050h,049h,053h,0ech,050h	; 4aff  -K.K.K.LBL.PIS.P
	defb 049h,053h,0f6h,04eh,0f7h,04eh,0a3h,052h,0d6h,052h,00eh,053h,038h,052h,05eh,052h	; 4b0f  IS.N.N.R.R.S8R^R
	defb 07bh,052h,0e4h,051h,0fdh,051h,011h,052h,049h,053h,049h,053h,049h,053h	; 4b1f  {R.Q.Q.RISISIS

; ----------------------------------------------------------------------
; DATOS guiones_de_musica: Los guiones que 0x49F0 del cartucho va leyendo, uno
;   por voz. Los apuntan los 63 punteros de 0x4B38 del cartucho y no hay ni un
;   byte suelto entre el primero -0x4B2D, el minimo- y el ultimo
;   0x4b2d..0x534a  (2077 bytes)
DATA_guiones_de_musica:
	defb 0e8h,0d1h,0fbh,088h,0e1h,004h,074h,044h,074h,0fbh,023h,0e0h,009h,0ffh,022h,01eh	; 4b2d  ......tDt.#...".
	defb 0f0h,040h,0d0h,060h,0e0h,060h,022h,016h,0f0h,020h,0e0h,040h,0d0h,020h,0c0h,040h	; 4b3d  .@.`.`".. .@. .@
	defb 0b0h,020h,0a0h,040h,090h,020h,080h,040h,0ffh,021h,0e0h,078h,0d0h,078h,0c0h,078h	; 4b4d  . .@. .@.!.x.x.x
	defb 0b0h,078h,0b0h,079h,0a0h,078h,0d0h,079h,0c0h,079h,0c0h,078h,0b0h,078h,0a0h,078h	; 4b5d  .x.y.x.y.y.x.x.x
	defb 090h,078h,023h,0b0h,078h,090h,079h,0a0h,078h,080h,079h,090h,078h,070h,079h,080h	; 4b6d  .x#.x.y.x.y.xpy.
	defb 078h,060h,079h,0ffh,025h,0b0h,040h,02ah,0b0h,080h,0ffh,021h,012h,0a0h,000h,0c0h	; 4b7d  x`y.%.@*...!....
	defb 000h,090h,000h,0b0h,000h,016h,090h,000h,0b0h,000h,080h,000h,0a0h,000h,070h,000h	; 4b8d  ..............p.
	defb 080h,000h,060h,000h,0feh,00ah,088h,04bh,0ffh,022h,0b0h,01ch,021h,0b0h,019h,0a0h	; 4b9d  ..`....K."..!...
	defb 01ch,0a0h,01dh,090h,01dh,090h,01dh,070h,01dh,023h,0a0h,01dh,021h,0a0h,01eh,0a0h	; 4bad  .......p.#..!...
	defb 01eh,000h,000h,0b0h,01ch,0b0h,01ch,0b0h,019h,0a0h,01ch,0a0h,01dh,090h,01dh,090h	; 4bbd  ................
	defb 01dh,070h,01dh,023h,0a0h,01dh,022h,0a0h,01eh,0feh,002h,0a6h,04bh,0ffh,022h,01fh	; 4bcd  .p.#..".....K.".
	defb 0a3h,059h,01eh,0b2h,002h,01dh,0c1h,0f0h,01eh,0e1h,070h,01fh,0d1h,0d9h,0d2h,002h	; 4bdd  .Y........p.....
	defb 0e1h,090h,0f2h,040h,0c1h,0a0h,0b2h,010h,0a2h,03ah,028h,091h,0c0h,082h,04ah,073h	; 4bed  ...@.....:(...Js
	defb 03ah,0ffh,022h,01fh,0b3h,000h,0b1h,050h,0b1h,080h,0b3h,030h,0b1h,040h,0b3h,070h	; 4bfd  :."....P...0.@.p
	defb 0a1h,022h,0a3h,010h,091h,080h,0b3h,020h,0b1h,0a0h,0c3h,070h,0c1h,010h,0d3h,000h	; 4c0d  ."..... ...p....
	defb 0d1h,000h,0c3h,020h,0c1h,040h,0b3h,030h,0b1h,045h,0b3h,067h,0a1h,020h,0c3h,027h	; 4c1d  ... .@.0.E.g. .'
	defb 0a1h,029h,093h,010h,081h,080h,083h,032h,071h,020h,073h,000h,061h,080h,063h,032h	; 4c2d  .).....2q s.a.c2
	defb 051h,020h,053h,000h,0ffh,022h,01fh,0a2h,0f0h,0a1h,060h,0a3h,010h,0a1h,020h,0a3h	; 4c3d  Q S.."....`... .
	defb 050h,0a1h,002h,0b2h,0f0h,0c1h,060h,0c3h,000h,0c1h,080h,0d3h,050h,0d1h,000h,0e2h	; 4c4d  P.....`.....P...
	defb 0e0h,0e1h,030h,0d3h,000h,0d1h,020h,0c3h,010h,0c1h,032h,0c3h,020h,0b1h,010h,0b3h	; 4c5d  ..0... ...2. ...
	defb 057h,0b1h,021h,0a2h,0f0h,091h,060h,083h,012h,081h,010h,072h,0d0h,073h,012h,061h	; 4c6d  W.!...`....r.s.a
	defb 010h,062h,0d0h,022h,01dh,091h,0f0h,090h,060h,092h,010h,0a1h,020h,0b2h,050h,0c1h	; 4c7d  .b."....`... .P.
	defb 002h,091h,0f0h,0a1h,060h,0a2h,000h,0a1h,080h,0b2h,050h,0b1h,000h,0c1h,0e0h,0c1h	; 4c8d  ....`.....P.....
	defb 030h,0b2h,000h,0b1h,020h,0a2h,010h,0a1h,032h,0a2h,020h,091h,010h,092h,057h,091h	; 4c9d  0... ...2. ...W.
	defb 021h,081h,0f0h,071h,060h,062h,012h,061h,010h,051h,0d0h,052h,012h,051h,010h,051h	; 4cad  !..q`b.a.Q.R.Q.Q
	defb 0d0h,0ffh,023h,0f0h,0d0h,0f0h,050h,000h,000h,0e0h,0d0h,0e0h,050h,000h,000h,0d0h	; 4cbd  ..#...P.....P...
	defb 0d0h,0d0h,050h,000h,000h,0c0h,0d0h,0c0h,050h,000h,000h,0b0h,0d0h,0b0h,050h,000h	; 4ccd  ..P.....P.....P.
	defb 000h,0a0h,0d0h,0a0h,050h,000h,000h,090h,0d0h,090h,050h,0ffh,026h,0b0h,0c4h,0b0h	; 4cdd  ....P.....P.&...
	defb 0c2h,0a0h,0c4h,090h,0c2h,080h,0c4h,070h,0c2h,060h,0c2h,024h,0b0h,0aah,0a0h,0ach	; 4ced  .......p.`.$....
	defb 090h,0aah,080h,0abh,070h,0a9h,060h,0a9h,0ffh,021h,0d0h,070h,0b0h,070h,02fh,000h	; 4cfd  ....p.`..!.p.p/.
	defb 000h,000h,000h,0feh,0ffh,006h,04dh,02ah,000h,000h,000h,000h,021h,000h,000h,0d0h	; 4d0d  ......M*....!...
	defb 070h,0b0h,070h,02ah,000h,000h,000h,000h,0feh,0ffh,019h,04dh,021h,018h,090h,000h	; 4d1d  p.p*.......M!...
	defb 0a0h,021h,0b0h,025h,0c0h,021h,0d0h,025h,0c0h,021h,0b0h,025h,0a0h,021h,090h,021h	; 4d2d  .!.%.!.%.!.%.!.!
	defb 080h,021h,070h,021h,060h,021h,0ffh,022h,0c0h,02ch,0a0h,02ch,080h,02bh,000h,000h	; 4d3d  .!p!`!.".,.,.+..
	defb 080h,02bh,0ffh,021h,0f0h,080h,0f1h,000h,0f2h,000h,0d1h,080h,0b1h,040h,091h,020h	; 4d4d  .+.!.........@.
	defb 024h,0f2h,000h,0e1h,000h,0d4h,000h,0c1h,000h,0b2h,000h,0a1h,000h,094h,000h,081h	; 4d5d  $...............
	defb 000h,082h,000h,081h,000h,0a1h,000h,094h,000h,081h,000h,082h,000h,081h,000h,084h	; 4d6d  ................
	defb 000h,0ffh,021h,073h,030h,053h,060h,093h,060h,0c2h,020h,0c3h,060h,0c2h,0d0h,093h	; 4d7d  ..!s0S`.`. .`...
	defb 0c0h,0a2h,060h,093h,060h,072h,0d0h,0ffh,022h,01eh,0e2h,040h,0e2h,000h,0c2h,060h	; 4d8d  ..`.`r.."..@...`
	defb 0e1h,020h,01ch,0e2h,070h,0d1h,000h,01eh,0d2h,0d0h,0b1h,000h,0e2h,070h,0d1h,010h	; 4d9d  . ..p........p..
	defb 01ch,0c1h,070h,021h,01ch,0e2h,040h,0c1h,0d0h,0b2h,000h,0e1h,0b0h,0d2h,070h,0d2h	; 4dad  ..p!..@.......p.
	defb 000h,01bh,0c2h,0c0h,0a1h,000h,0d2h,000h,0c1h,0a0h,01eh,0b1h,020h,021h,01ch,0d2h	; 4dbd  ............ !..
	defb 020h,0b1h,0a0h,0a2h,000h,0d1h,010h,01eh,0c2h,070h,0c1h,010h,01ch,0b2h,0f0h,091h	; 4dcd   ........p......
	defb 000h,0c2h,000h,0c1h,0a0h,0c2h,0e0h,0ffh,021h,0d1h,0a0h,0d1h,0a0h,0c0h,0a0h,0b0h	; 4ddd  ........!.......
	defb 0b0h,0a0h,0c0h,090h,0d0h,080h,0e0h,070h,0f0h,0ffh,021h,061h,020h,0a1h,0d0h,0c1h	; 4ded  .......p..!a ...
	defb 030h,0b1h,080h,082h,000h,061h,0b0h,000h,000h,0feh,00ch,0f7h,04dh,0ffh,021h,0e0h	; 4dfd  0....a......M.!.
	defb 080h,0e1h,000h,0d1h,080h,0d2h,000h,0c2h,080h,0c3h,000h,0b3h,000h,0b4h,000h,0a4h	; 4e0d  ................
	defb 080h,0a5h,000h,098h,000h,098h,080h,0a9h,000h,0a9h,080h,09ah,000h,09ah,080h,08bh	; 4e1d  ................
	defb 000h,08bh,080h,0ffh,0d2h,0fch,044h,0e1h,000h,0c0h,020h,0c0h,040h,0c0h,060h,0c0h	; 4e2d  ......D... .@.`.
	defb 080h,0c0h,0a0h,0c0h,0e0h,000h,0c0h,020h,0c0h,0d7h,0fch,022h,0e1h,000h,0c0h,000h	; 4e3d  ....... ..."....
	defb 026h,0ffh,0d2h,0fch,044h,0e3h,000h,0c0h,020h,0c0h,040h,0c0h,060h,0c0h,080h,0c0h	; 4e4d  &...D... .@.`...
	defb 0a0h,0c0h,0e2h,000h,0c0h,020h,0c0h,0d7h,0fbh,022h,000h,0c0h,000h,0e3h,0b6h,0ffh	; 4e5d  ..... ..."......
	defb 0d2h,0fch,044h,0e1h,0cfh,0d7h,0fch,022h,070h,0c0h,070h,076h,0ffh,023h,0d0h,09fh	; 4e6d  ..D...."p.pv.#..
	defb 0d0h,058h,0c0h,09fh,0c0h,058h,0b0h,09fh,0b0h,058h,0a0h,09fh,0a0h,058h,090h,09fh	; 4e7d  .X...X...X...X..
	defb 090h,058h,080h,09fh,080h,058h,0ffh,021h,0f0h,0a0h,0b0h,0a0h,000h,000h,0e0h,070h	; 4e8d  .X...X.!.......p
	defb 0a0h,070h,023h,000h,000h,021h,0d0h,052h,0a0h,052h,000h,000h,0b0h,052h,090h,052h	; 4e9d  .p#..!.R.R...R.R
	defb 0ffh,022h,0e0h,040h,000h,000h,0a0h,041h,0ffh,022h,0d0h,080h,0c0h,070h,0b0h,040h	; 4ead  .".@...A."...p.@
	defb 0a0h,070h,0ffh,022h,0d0h,090h,0e0h,092h,0d0h,090h,0b0h,092h,0c0h,090h,0a0h,092h	; 4ebd  .p."............
	defb 0c0h,060h,0a0h,062h,0b0h,060h,090h,062h,080h,060h,0ffh,024h,0d0h,0a0h,0c0h,09fh	; 4ecd  .`.b.`.b.`.$....
	defb 0b0h,09ch,0a0h,097h,090h,090h,080h,087h,070h,080h,070h,077h,0ffh,021h,0d0h,040h	; 4edd  ........p.pw.!.@
	defb 0b0h,050h,0c0h,050h,0a0h,050h,080h,050h,0ffh,0e8h,0d4h,0fdh,031h,0e2h,090h,0e1h	; 4eed  .P.P.P.P....1...
	defb 030h,070h,090h,0e0h,030h,070h,0e2h,0a0h,0e1h,050h,090h,0a0h,0e0h,050h,090h,0d3h	; 4efd  0p..0p...P...P..
	defb 0e1h,000h,070h,0b0h,0e0h,000h,070h,0b0h,0c1h,0d4h,0fah,011h,0b0h,0c1h,0f7h,011h	; 4f0d  ..p...p.........
	defb 0b0h,0c1h,0f4h,011h,0b0h,0ffh,022h,010h,0f0h,030h,0e0h,02eh,0d0h,02ch,0c0h,02ah	; 4f1d  ......"..0...,.*
	defb 0feh,002h,023h,04fh,0e0h,030h,0d0h,02eh,0c0h,02ch,0b0h,02ah,0feh,002h,031h,04fh	; 4f2d  ..#O.0...,.*..1O
	defb 0c0h,030h,0b0h,02eh,0a0h,02ch,090h,02ah,0feh,002h,03dh,04fh,0b0h,030h,0a0h,02eh	; 4f3d  .0...,.*..=O.0..
	defb 090h,02ch,080h,02ah,0ffh,0d8h,0fch,021h,0c1h,0e3h,070h,040h,010h,0e4h,0a0h,0feh	; 4f4d  .,.*...!..p@....
	defb 004h,056h,04fh,060h,030h,000h,0e4h,090h,0feh,004h,060h,04fh,0e4h,0a0h,0e3h,010h	; 4f5d  .VO`0.....`O....
	defb 040h,070h,040h,070h,0a0h,070h,030h,060h,090h,0e2h,000h,0e3h,090h,0e2h,000h,030h	; 4f6d  @p@p.p0`.......0
	defb 000h,0feh,002h,069h,04fh,0feh,0ffh,056h,04fh,0dah,0fdh,011h,0e3h,0c0h,00bh,01bh	; 4f7d  ...iO..VO.......	DISCO: datos distintos del cartucho (datos guiones_de_musica) (desde 0x4F82, 2 bytes)
	defb 03bh,0e4h,0bbh,0e3h,01bh,04bh,01bh,0feh,0ffh,08bh,04fh,0d2h,0fah,011h,0e2h,0c4h	; 4f8d  .....K....O.....
	defb 070h,0c0h,070h,0c0h,070h,0c0h,070h,0c0h,070h,0c0h,0e1h,000h,0c0h,000h,0c0h,000h	; 4f9d  p.p.p.p.p.......
	defb 0c0h,000h,0c0h,000h,0c0h,0e2h,0b0h,0c0h,0b0h,0c0h,0b0h,0c0h,0b0h,0c0h,0b0h,0c0h	; 4fad  ................
	defb 0feh,00ah,09dh,04fh,0e2h,070h,0c0h,070h,0c0h,070h,0c0h,070h,0c0h,070h,0c0h,0e1h	; 4fbd  ...O.p.p.p.p.p..
	defb 010h,0c0h,010h,0c0h,010h,0c0h,010h,0c0h,010h,0c0h,0e2h,0a0h,0c0h,0a0h,0c0h,0a0h	; 4fcd  ................
	defb 0c0h,0a0h,0c0h,0a0h,0c0h,0feh,004h,0c1h,04fh,0feh,0ffh,09dh,04fh,0d7h,0fbh,023h	; 4fdd  ........O...O..#	DISCO: datos distintos del cartucho (datos guiones_de_musica) (desde 0x4FE6, 2 bytes)
	defb 0e1h,000h,020h,030h,070h,0e0h,001h,0e1h,071h,063h,0c1h,061h,053h,0c1h,031h,003h	; 4fed  .. 0p...qc.aS.1.
	defb 0c0h,0e2h,0b0h,0a0h,0b0h,0e1h,000h,020h,030h,070h,0e0h,001h,0e1h,071h,063h,0c1h	; 4ffd  ....... 0p...qc.
	defb 061h,053h,070h,050h,030h,010h,005h,0c1h,030h,070h,0feh,004h,015h,050h,060h,090h	; 500d  aSpP0...0p...P`.	DISCO: datos distintos del cartucho (datos guiones_de_musica) (desde 0x501B, 10 bytes)
	defb 0feh,004h,01bh,050h,050h,080h,0feh,003h,021h,050h,0e0h,010h,050h,031h,000h,0e1h	; 501d  ...PP...!P..P1..
	defb 072h,0c1h,030h,070h,0feh,004h,02fh,050h,060h,090h,0feh,004h,035h,050h,050h,080h	; 502d  r.0p../P`...5PP.	DISCO: datos distintos del cartucho (datos guiones_de_musica) (desde 0x5035, 10 bytes)
	defb 0feh,003h,03bh,050h,0e0h,010h,050h,030h,000h,0e1h,0b0h,080h,070h,050h,030h,020h	; 503d  ...P..P0....pP0
	defb 0feh,0ffh,0eah,04fh,0ffh,0d7h,0fbh,023h,0e2h,000h,030h,0e3h,070h,0e2h,030h,0feh	; 504d  ...O...#..0.p.0.
	defb 002h,056h,050h,020h,060h,0e3h,090h,0e2h,060h,0feh,002h,060h,050h,010h,050h,0e3h	; 505d  .VP `...`..`P.P.
	defb 080h,0e2h,050h,0feh,002h,06ah,050h,000h,030h,0e3h,070h,0e2h,030h,000h,0e3h,0b0h	; 506d  ..P..jP.0.p.0...
	defb 0a0h,0b0h,0e2h,000h,030h,0e3h,070h,0e2h,030h,0feh,002h,07fh,050h,0e2h,020h,060h	; 507d  ....0.p.0...P. `
	defb 0e3h,090h,0e2h,060h,0feh,002h,08ah,050h,0e2h,020h,050h,0e3h,080h,0e2h,050h,0feh	; 508d  ...`...P. P...P.
	defb 002h,095h,050h,000h,030h,0e3h,070h,0e2h,030h,0feh,003h,0a0h,050h,000h,0e3h,0b0h	; 509d  ..P.0.p.0...P...
	defb 0e2h,000h,010h,020h,060h,0e3h,090h,0e2h,060h,0feh,002h,0b0h,050h,010h,050h,0e3h	; 50ad  ... `...`...P.P.
	defb 080h,0e2h,050h,0feh,002h,0bah,050h,000h,0e1h,000h,0e2h,0b0h,080h,070h,050h,030h	; 50bd  ..P...P......pP0
	defb 020h,0feh,0ffh,052h,050h,0ffh,0d3h,0fbh,021h,0e2h,071h,0b1h,051h,091h,041h,071h	; 50cd   ..RP...!.q.Q.Aq
	defb 021h,001h,0fah,011h,0e3h,070h,0f9h,011h,050h,0f8h,011h,040h,020h,001h,0ffh,0d3h	; 50dd  !....p..P..@ ...
	defb 0fbh,021h,0e3h,071h,0b1h,051h,091h,041h,071h,021h,001h,0fah,011h,0e2h,070h,0f9h	; 50ed  .!.q.Q.Aq!....p.
	defb 011h,050h,0f8h,011h,040h,020h,000h,0ffh,0d6h,0fbh,033h,0e1h,031h,000h,0c0h,0e4h	; 50fd  .P..@ ....3.1...
	defb 000h,000h,000h,000h,0e3h,031h,030h,030h,0e2h,050h,070h,080h,0a0h,0e1h,001h,0e2h	; 510d  .....100.Pp.....
	defb 080h,0e1h,000h,0e2h,020h,030h,050h,030h,021h,0e3h,0a0h,0e2h,020h,050h,020h,0a0h	; 511d  .... 0P0!... P .
	defb 050h,0e1h,004h,0c0h,020h,030h,021h,002h,0c0h,0e2h,070h,0a0h,0e1h,002h,020h,030h	; 512d  P... 0!...p... 0
	defb 050h,070h,050h,030h,020h,003h,0e2h,070h,0a0h,0feh,002h,005h,051h,0f5h,000h,0e1h	; 513d  PpP0 ..p....Q...
	defb 000h,0f6h,000h,000h,0f7h,000h,000h,0f8h,000h,000h,0f9h,000h,000h,0fah,000h,000h	; 514d  ................
	defb 0fbh,000h,000h,0fch,010h,000h,0c1h,0f9h,010h,000h,0c1h,0f7h,010h,000h,0c1h,0fch	; 515d  ................
	defb 010h,030h,000h,0c0h,0f9h,020h,030h,000h,0f8h,020h,030h,000h,0c0h,0feh,002h,06ch	; 516d  .0... 0.. 0....l
	defb 051h,0fch,012h,070h,050h,030h,0c0h,0fah,022h,070h,050h,030h,020h,0fch,012h,080h	; 517d  Q..pP0.."pP0 ...
	defb 070h,050h,0c0h,0fah,022h,080h,070h,050h,0a0h,0d1h,0fah,000h,0c1h,080h,090h,0a0h	; 518d  pP..".pP........
	defb 0b0h,0d9h,0fch,033h,0e0h,009h,0feh,0ffh,005h,051h,0ffh,0d6h,0fdh,034h,0e3h,001h	; 519d  ...3.....Q...4..
	defb 000h,000h,001h,000h,000h,001h,000h,000h,001h,000h,000h,0e4h,081h,080h,080h,081h	; 51ad  ................
	defb 080h,080h,0a1h,0a0h,0a0h,0a1h,0a0h,0a0h,0e3h,001h,000h,000h,001h,000h,000h,001h	; 51bd  ................
	defb 000h,000h,001h,000h,000h,031h,030h,030h,031h,030h,030h,0e4h,0a1h,0a0h,0a0h,0a1h	; 51cd  .....100100.....
	defb 0a0h,0a0h,0feh,0ffh,0a8h,051h,0ffh,0d9h,0fch,032h,0e1h,043h,000h,040h,073h,050h	; 51dd  .....Q...2.C.@sP
	defb 040h,052h,0fah,021h,002h,002h,0dah,0fch,023h,0e2h,0a0h,050h,020h,0e2h,047h,0ffh	; 51ed  @R.!....#..P .G.
	defb 0d9h,0fbh,024h,0e2h,073h,070h,070h,0a3h,0a0h,0a0h,092h,052h,032h,0dah,050h,020h	; 51fd  ..$.spp....R2.P
	defb 0c0h,0e3h,007h,0ffh,0d9h,0fdh,032h,0e3h,000h,000h,000h,0fbh,024h,0e2h,002h,0fdh	; 520d  ......2.....$...
	defb 032h,0e4h,0a0h,0a0h,0a0h,0fbh,024h,0e3h,0a2h,0fdh,032h,0e4h,090h,090h,090h,0fbh	; 521d  2.....$...2.....
	defb 023h,0e3h,092h,082h,0dah,0a2h,0fbh,034h,0e3h,077h,0ffh,0d4h,0fbh,023h,0e1h,041h	; 522d  #......4.w...#.A
	defb 0c1h,0e2h,091h,0e1h,049h,011h,011h,0e2h,0b1h,091h,0e1h,041h,041h,0e2h,091h,0e1h	; 523d  ....I......AA...
	defb 045h,0e2h,093h,0b3h,0e1h,013h,041h,0c1h,041h,095h,075h,021h,021h,021h,04fh,0ffh	; 524d  E.....A.A.u!!!O.
	defb 0ffh,0d4h,0fbh,023h,0e2h,091h,0c1h,041h,099h,041h,045h,091h,091h,041h,095h,013h	; 525d  ...#...A.AE..A..
	defb 043h,093h,091h,0c1h,091h,0e1h,045h,005h,0e2h,091h,091h,091h,08fh,0ffh,0d4h,0fch	; 526d  C.....E.........
	defb 023h,0e4h,093h,0e3h,041h,091h,041h,091h,0feh,002h,07eh,052h,0e4h,073h,0e3h,041h	; 527d  #...A.A...~R.s.A
	defb 091h,041h,091h,0feh,002h,089h,052h,0e4h,053h,0e3h,001h,051h,001h,051h,0feh,002h	; 528d  .A....R.S..Q.Q..
	defb 094h,052h,0e4h,04fh,0c5h,0ffh,0dah,0fch,033h,0e1h,0c3h,012h,0e2h,095h,090h,0e1h	; 529d  .R.O....3.......
	defb 020h,010h,012h,0e2h,093h,050h,070h,090h,0b0h,0e1h,020h,042h,0e2h,070h,0e1h,000h	; 52ad   ....Pp... B.p..
	defb 040h,022h,0e2h,072h,0e1h,042h,070h,050h,040h,022h,072h,090h,090h,090h,090h,050h	; 52bd  @".r.BpP@"r....P
	defb 090h,0b0h,0b0h,0b0h,070h,090h,0b0h,09ah,0ffh,0e8h,0dah,0fch,033h,0e1h,0c3h,012h	; 52cd  ....p.......3...
	defb 0e2h,092h,055h,092h,042h,022h,090h,0b0h,0e1h,020h,042h,0e2h,070h,0e1h,000h,040h	; 52dd  ..U.B"... B.p..@
	defb 022h,0e2h,072h,002h,040h,020h,000h,0e3h,0b2h,0e2h,022h,050h,000h,050h,050h,000h	; 52ed  ".r.@ ...."P.PP.
	defb 050h,070h,020h,070h,0f9h,003h,0e2h,070h,090h,0b0h,0e1h,010h,0e2h,090h,020h,017h	; 52fd  Pp p...p...... .
	defb 0ffh,0dah,0fch,015h,0e4h,0c3h,092h,090h,0e3h,040h,090h,0e4h,092h,090h,090h,090h	; 530d  .........@......
	defb 092h,090h,0e3h,040h,090h,050h,020h,040h,050h,070h,0b0h,002h,000h,000h,000h,0e4h	; 531d  ...@.P @Pp......
	defb 072h,070h,0e3h,020h,070h,002h,002h,0e4h,072h,072h,050h,050h,0e3h,000h,052h,0e4h	; 532d  rp. p...rrPP..R.
	defb 070h,070h,0e3h,020h,072h,0e4h,090h,090h,0e3h,040h,097h,0ffh,0ffh	; 533d  pp. r....@...

; ======================================================================
; CODIGO 0x534a..0x558c  (578 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ====================================================================
; MONTAR LA FASE. Se llama al empezar cada fase y cada vez que se pierde
; una vida: borra las variables del juego, coge de la tabla de 0x99CD del cartucho el
; mapa que toca, siembra los enemigos y sube todos los graficos.
; ====================================================================
; ----------------------------------------------------------------------
monta_la_fase:
	ld a,(0e092h)		;534a   ; el tramo dentro de la fase
	cp 009h		;534d   ; el noveno es el del jefe, y ese conserva su marca
	jr z,L_5355		;534f
	xor a			;5351
	ld (0e3b0h),a		;5352   ; en los demas se limpia (0xE3B0)
L_5355:
	ld a,(0e3b0h)		;5355   ; con la marca puesta, la pantalla del jefe
	or a			;5358
	jr z,L_5360		;5359
	call pon_la_musica_del_jefe		;535b   ; la pantalla del jefe
	jr L_5363		;535e   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
L_5360:
	call pon_la_musica_de_la_fase		;5360   ; y sin ella, la corriente
L_5363:
	ld hl,0e609h		;5363   ; los siete bytes de cabecera del tramo, a 0xE080
	ld de,0e080h		;5366
	ld bc,00007h		;5369
	ldir		;536c   ; los siete bytes de cabecera del tramo
	ld hl,0e600h		;536e   ; borra de 0xE600 a 0xE750: el jugador, los disparos y todo lo de la fase
	ld de,0e601h		;5371
	ld bc,0014fh		;5374
	ld (hl),000h		;5377
	ldir		;5379   ; de un golpe
	ld hl,0e600h		;537b   ; y con esos ceros deja limpios los 0x80 bytes de 0xE4F0
	ld de,0e4f0h		;537e
	ld bc,00080h		;5381
	ldir		;5384   ; y con esos ceros, los 0x80 de 0xE4F0
	ld a,(0e062h)		;5386   ; la fase 5 arranca con (0xE3F0) a 0x80
	cp 005h		;5389
	jr nz,L_5392		;538b
	ld a,080h		;538d
	ld (0e3f0h),a		;538f
L_5392:
	ld a,(0e062h)		;5392   ; y la 6 con (0xE3D0) a cero
	sub 006h		;5395
	jr nz,L_539C		;5397
	ld (0e3d0h),a		;5399
L_539C:
	xor a			;539c   ; tres marcas mas, a cero
	ld (0e590h),a		;539d
	ld (0e5b0h),a		;53a0
	ld (0e5d0h),a		;53a3
	ld hl,0e073h		;53a6   ; (0xE073) dice si la fase ya estaba montada: si lo estaba, solo se
	ld a,(hl)			;53a9
	or a			;53aa
	jr nz,L_53DB		;53ab
	ld (0e092h),a		;53ad   ; tramo 0, y el guion de oleadas al principio
	ld (0e09fh),a		;53b0
	inc (hl)			;53b3   ; queda marcada como montada
	ld hl,09944h		;53b4   ; la tabla de las ocho fases, de cuatro bytes por fase
	ld a,(0e062h)		;53b7   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	add a,a			;53ba   ; cuatro bytes por fase
	call palabra_de_tabla_doble		;53bb
	ld (0e093h),de		;53be   ; (0xE093) la lista de tramos
	inc hl			;53c2   ; la segunda palabra
	ld e,(hl)			;53c3
	inc hl			;53c4
	ld d,(hl)			;53c5
	ld (0e095h),de		;53c6   ; y (0xE095) el final del mapa de bits de repeticion
	ld a,(0e062h)		;53ca
	ld (0e065h),a		;53cd   ; la fase, tambien en (0xE065)
	ld hl,0e080h		;53d0   ; y la cabecera del tramo se guarda de vuelta
	ld de,0e609h		;53d3
	ld bc,00007h		;53d6
	ldir		;53d9   ; y de vuelta a su sitio
L_53DB:
	ld ix,0e600h		;53db   ; la posicion de salida del muneco: x 0x87, y 0x78
	ld (ix+002h),087h		;53df   ; la columna de salida
	ld (ix+004h),078h		;53e3   ; y la fila
	ld hl,0e620h		;53e7   ; las cuatro ranuras de 0xE620, marcadas con 0x80 y su numero
	ld bc,00400h		;53ea
L_53ED:
	ld a,080h		;53ed   ; marcadas con 0x80 y su numero
	or c			;53ef
	ld (hl),a			;53f0
	ld de,00010h		;53f1
	add hl,de			;53f4
	inc c			;53f5
	djnz L_53ED		;53f6
	ld hl,0e0a0h		;53f8   ; borra de 0xE0A0 a 0xE2C0: los generadores y los enemigos
	ld de,0e0a1h		;53fb
	ld bc,00220h		;53fe
	xor a			;5401
	ld (hl),a			;5402   ; a cero
	ldir		;5403
	ld (0e09eh),a		;5405
	ld a,(0e062h)		;5408
	ld hl,06fc2h		;540b   ; el guion de oleadas de esta fase
	call palabra_de_tabla_doble		;540e   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | el guion de la fase
	ld hl,0e09fh		;5411
	dec (hl)			;5414   ; y se rebobina
L_5415:
	dec (hl)			;5415   ; rebobina el guion hasta la ultima entrada cuyo nibble bajo no sea cero
	ld a,(hl)			;5416
	cp 0feh		;5417   ; por debajo de 0xFE se ha pasado del principio: se deja en cero
	jr c,L_541F		;5419
	xor a			;541b
	ld (hl),a			;541c
	jr L_542C		;541d
L_541F:
	add a,a			;541f
	push de			;5420   ; la entrada por dos
	call suma_a_a_de		;5421
	inc de			;5424
	ld a,(de)			;5425
	pop de			;5426
	and 00fh		;5427   ; su nibble bajo dice si vale
	jr nz,L_5415		;5429
	inc (hl)			;542b
L_542C:
	call L_758A		;542c   ; aparca los siete enemigos
	call borra_el_objeto		;542f   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | y monta el marcador
	ld de,0a695h		;5432   ; los 37 patrones de sprite de la fase: armas, disparos y objetos
	call descomprime_desde_la_palabra		;5435
	ld ix,0ee20h		;5438
	ld hl,0558ch		;543c
	ld b,002h		;543f
L_5441:
	push bc			;5441
	ld e,(hl)			;5442   ; el puntero del bloque
	inc hl			;5443
	ld d,(hl)			;5444
	inc hl			;5445
	push hl			;5446
	push ix		;5447
	pop hl			;5449
	push hl			;544a
	ld bc,00010h		;544b   ; se descomprime en la segunda mitad...
	add hl,bc			;544e
	call descomprime_espejado_en_ram		;544f   ; se descomprime
	pop de			;5452
	ld hl,00020h		;5453
	add hl,de			;5456
	ld bc,00010h		;5457   ; ...y luego se copia la mitad de arriba sobre la de abajo, que es como
	ldir		;545a
	pop hl			;545c
	ld de,00020h		;545d
	add ix,de		;5460
	pop bc			;5462
	djnz L_5441		;5463   ; y el siguiente
	ld a,(0e3b0h)		;5465   ; con la marca del jefe puesta, un retoque mas
	or a			;5468
	jr z,L_546F		;5469
	call reparte_por_la_fase		;546b   ; un retoque para el jefe
	dec (hl)			;546e   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
L_546F:
	ld a,(0e062h)		;546f   ; la tabla de graficos de la fase, cuatro bytes por fase
	add a,a			;5472
	ld hl,055b3h		;5473
	call palabra_de_tabla_doble		;5476   ; cuatro bytes por fase
	inc hl			;5479
	push hl			;547a
	ld hl,02280h		;547b   ; los patrones de las casillas, a 0x2280 en los tres bancos
	call descomprime_en_los_tres_bancos		;547e   ; los patrones, a 0x2280
	ld hl,02580h		;5481
	call vuelca_el_guion_en_los_tres_tercios		;5484
	pop hl			;5487
	ld e,(hl)			;5488   ; el guion de color, que va detras del de patrones en la tabla
	inc hl			;5489
	ld d,(hl)			;548a
	ld a,(0e062h)		;548b   ; las fases 3 y 7 usan el color de la 0 pasado por el traductor...
	ld h,001h		;548e
	cp 003h		;5490   ; ...la 3 con (0xE661) a uno...
	jr z,L_549A		;5492
	ld h,002h		;5494
	cp 007h		;5496   ; ...y la 7 con dos, que baja los cinco codigos 0x50 mas
	jr nz,L_549E		;5498
L_549A:
	ld a,h			;549a
	ld (0e661h),a		;549b
L_549E:
	ld hl,00280h		;549e   ; el color, en 0x0280
	call descomprime_en_los_tres_bancos		;54a1
	ld hl,00580h		;54a4   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | y otra vez en 0x0580, para las casillas espejadas: dar la vuelta a
	call descomprime_en_los_tres_bancos		;54a7
	xor a			;54aa   ; y el traductor, apagado otra vez
	ld (0e661h),a		;54ab
	ld a,(0e062h)		;54ae
	cp 007h		;54b1   ; solo la fase 7 carga las casillas de mas
	jr nz,monta_el_tramo		;54b3
	ld de,0bdb8h		;54b5
	ld hl,02470h		;54b8   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | los patrones de mas de la fase 7
	call descomprime_en_los_tres_bancos		;54bb
	ld hl,02770h		;54be
	call vuelca_el_guion_en_los_tres_tercios		;54c1
	ld de,0be2eh		;54c4
	ld hl,00470h		;54c7   ; y su color
	call descomprime_en_los_tres_bancos		;54ca
	ld hl,00770h		;54cd
	call descomprime_en_los_tres_bancos		;54d0
monta_el_tramo:
	xor a			;54d3   ; a montar el tramo que toque
	ld (0e090h),a		;54d4   ; el reloj del tramo, a cero
	ld (0e09ah),a		;54d7
	ld a,(0e092h)		;54da   ; (0xE091) = 24 veces el numero de tramo: las filas de casilla que hay
	add a,a			;54dd   ; por veinticuatro
	ld e,a			;54de
	add a,a			;54df
	ld d,a			;54e0
	add a,a			;54e1
	ld b,a			;54e2
	add a,a			;54e3
	add a,b			;54e4
	ld (0e091h),a		;54e5
	ld a,d			;54e8   ; y por seis
	add a,e			;54e9
	ld e,a			;54ea
	ld d,000h		;54eb
	ld hl,(0e095h)		;54ed   ; y el mapa de bits del tramo, seis bytes mas atras por cada tramo
	or a			;54f0
	sbc hl,de		;54f1   ; restado del final del mapa de bits
	ld (0e088h),hl		;54f3
	ld a,(0e092h)		;54f6
	ld hl,(0e093h)		;54f9   ; los codigos de bloque, de la lista de tramos de la fase
	call palabra_de_tabla_en_hl		;54fc   ; la lista de tramos, indexada
	ld (0e097h),hl		;54ff
	ld (0e09ch),hl		;5502   ; y queda por duplicado, que 0x6479 gasta una copia
	xor a			;5505   ; siete bandas de cuatro filas
L_5506:
	push af			;5506
	call monta_una_banda		;5507   ; cada una monta ocho grupos de cuatro columnas
	pop af			;550a
	inc a			;550b   ; siete bandas
	cp 007h		;550c
	jr c,L_5506		;550e
	ld a,(0e3b0h)		;5510
	or a			;5513
	call nz,monta_el_decorado_del_jefe		;5514   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | si es la pantalla del jefe, encima va lo suyo
	call retrocede_un_byte_del_mapa		;5517   ; y el mapa de bits retrocede un byte
	ld hl,06a0fh		;551a   ; la tabla de enemigos de la fase, doce bytes por fase
	ld a,(0e062h)		;551d
	add a,a			;5520
	add a,a			;5521
	ld b,a			;5522
	add a,a			;5523
	add a,b			;5524
	call palabra_de_tabla		;5525   ; doce bytes por fase
	inc hl			;5528   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | y detras van los diez indices
	push hl			;5529
	ld a,(0e092h)		;552a
	call enemigo_numero		;552d   ; donde empieza la lista de enemigos de este tramo
	ld (0e570h),hl		;5530   ; donde acaba la lista de este tramo
	pop hl			;5533
	ld a,(0e092h)		;5534   ; el tramo 0 y el 8 no siembran enemigos
	dec a			;5537   ; el tramo 0 no siembra
	jp m,L_5561		;5538
	cp 008h		;553b   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	jr z,L_5561		;553d   ; ni el 8
	call enemigo_numero		;553f   ; los del tramo siguiente
	push hl			;5542
	pop iy		;5543
	sub c			;5545   ; cuantos hay: los que van de un tramo al siguiente
	ld b,a			;5546
	ld ix,0e4f0h		;5547   ; y se van montando de 0x10 en 0x10 desde 0xE4F0
L_554B:
	call monta_un_objeto		;554b
	ld a,(0e091h)		;554e   ; la y, contada desde el techo del tramo y multiplicada por ocho
	sub (iy-002h)		;5551
	add a,a			;5554   ; por ocho: la fila en pixeles
	add a,a			;5555
	add a,a			;5556
	ld (ix+002h),a		;5557
	ld de,00010h		;555a   ; y el enemigo siguiente
	add ix,de		;555d
	djnz L_554B		;555f
L_5561:
	jp vuelca_la_pantalla		;5561   ; a pintar la pantalla

; ----------------------------------------------------------------------
; RETROCEDER UN BYTE DEL MAPA DE BITS. Cada bit puesto quiere decir que
; ese grupo gastaba un codigo de bloque, asi que retroceder el byte es
; retroceder tantos codigos como bits tenga.
; ----------------------------------------------------------------------
retrocede_un_byte_del_mapa:
	ld hl,(0e088h)		;5564
	dec hl			;5567   ; un byte atras
	ld a,(hl)			;5568   ; el byte de bits
	ld (0e088h),hl		;5569
	ld b,008h		;556c   ; sus ocho bits
	ld hl,(0e097h)		;556e
L_5571:
	rla			;5571   ; y por cada uno puesto, un codigo de bloque menos
	jr nc,L_5575		;5572
	dec hl			;5574
L_5575:
	djnz L_5571		;5575
	ld (0e097h),hl		;5577   ; y el puntero, retrocedido
	ld (0e09ch),hl		;557a
	ret			;557d

; ----------------------------------------------------------------------
; LA DIRECCION DE UN ENEMIGO DENTRO DE SU FASE. El byte numero A de la
; lista dice cuantos enemigos van por delante, y cada uno ocupa tres
; bytes: por eso el `add hl,hl / add hl,bc` multiplica por tres.
; ----------------------------------------------------------------------
enemigo_numero:
	call suma_a_a_hl		;557e
	ld a,(hl)			;5581   ; y de paso queda en A' el indice, que 0x5545 necesita para restar
	ex af,af'			;5582
	ld l,(hl)			;5583
	ld h,000h		;5584
	ld b,h			;5586   ; y de paso queda en A' el indice
	ld c,l			;5587
	add hl,hl			;5588   ; por tres
	add hl,bc			;5589
	add hl,de			;558a   ; y sobre la base de la fase
	ret			;558b

; ----------------------------------------------------------------------
; DATOS punteros_de_los_dos_bloques_de_ram: 0xA5B7 y 0xA5D4, y un 0x000E;
;   0x54C5 del cartucho los recorre para montar 0xEE20 y 0xEE40 (con sus
;   punteros recolocados)
;   0x558c..0x5592  (6 bytes)
DATA_punteros_de_los_dos_bloques_de_ram:
	defb 0b7h,0a5h,0d4h,0a5h,00eh,000h	; 558c

; ======================================================================
; CODIGO 0x5592..0x55b3  (33 bytes)
; ======================================================================


L_5592:
	ld a,(de)			;5592   ; el byte de cuenta
	inc de			;5593
	and a			;5594
	ret z			;5595   ; el 0x00 cierra
	ld b,a			;5596
	and 07fh		;5597
	cp b			;5599
	ld b,a			;559a
	jr z,L_55A6		;559b
L_559D:
	call lee_y_traduce		;559d
	ld (hl),a			;55a0   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	inc hl			;55a1
	djnz L_559D		;55a2
	jr L_5592		;55a4
L_55A6:
	call lee_y_traduce		;55a6
L_55A9:
	ld (hl),a			;55a9
	inc hl			;55aa
	djnz L_55A9		;55ab
	jr L_5592		;55ad
descomprime_espejado_en_ram:
	ld c,001h		;55af   ; c a uno: los bytes salen con los bits dados la vuelta
	jr L_5592		;55b1

; ----------------------------------------------------------------------
; DATOS graficos_por_fase: Ocho entradas de cuatro bytes -0x54FC del cartucho
;   indexa con (0xE062)*4-: el guion de patrones y el de color de las casillas
;   de esa fase. Las fases 0, 3 y 7 apuntan al MISMO par, y la 5 y la 6
;   tambien (con sus punteros recolocados)
;   0x55b3..0x55d3  (32 bytes)
DATA_graficos_por_fase:
	defb 08eh,0b2h,047h,0b4h,0e7h,0b4h,0beh,0b5h,025h,0b6h,075h,0b7h,08eh,0b2h,047h,0b4h	; 55b3  ..G.....%.u...G.
	defb 0e8h,0b7h,0d2h,0b9h,072h,0bah,0d4h,0bch,072h,0bah,0d4h,0bch,08eh,0b2h,047h,0b4h	; 55c3  ....r...r.....G.

; ======================================================================
; CODIGO 0x55d3..0x5619  (70 bytes)
; ======================================================================


monta_el_marcador:
	ld de,0b0f2h		;55d3   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld hl,02138h		;55d6
	call descomprime_en_los_tres_bancos		;55d9
	ld hl,02438h		;55dc   ; y la copia espejada del rotulo
	call vuelca_el_guion_en_los_tres_tercios		;55df
	ld de,0b1fch		;55e2
	ld hl,00138h		;55e5
	call descomprime_en_los_tres_bancos		;55e8
	ld hl,00438h		;55eb
	call descomprime_en_los_tres_bancos		;55ee
	ld de,0b272h		;55f1   ; el marco, aparte
	ld hl,02500h		;55f4
	call descomprime_en_los_tres_bancos		;55f7
	ld de,0b28bh		;55fa
	ld hl,00500h		;55fd
	jp descomprime_en_los_tres_bancos		;5600
pon_la_musica_de_la_fase:
	xor a			;5603
	ld (0e667h),a		;5604
pon_la_musica_de_la_tabla:
	ld hl,05619h		;5607
L_560A:
	ld a,(0e062h)		;560a   ; indexada por la fase
	call suma_a_a_hl		;560d
	ld a,(hl)			;5610
	jp 0c828h		;5611   ; y a pedir la pieza
pon_la_musica_del_jefe:
	ld hl,05621h		;5614
	jr L_560A		;5617

; ----------------------------------------------------------------------
; DATOS dieciseis_codigos_de_casilla: 0x5690 del cartucho y 0x569D del
;   cartucho los leen
;   0x5619..0x5629  (16 bytes)
DATA_dieciseis_codigos_de_casilla:
	defb 09dh,09fh,09dh,09dh,09fh,09dh,09dh,09fh,0a3h,0a1h,0a3h,0a3h,0a3h,0a1h,0a3h,0a3h	; 5619  ................

; ======================================================================
; CODIGO 0x5629..0x562f  (6 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; REPARTIR POR LA FASE. Ocho entradas, una por fase: cada una monta lo
; suyo en la pantalla del jefe. Las fases 0, 4 y 5 comparten la primera.
; ----------------------------------------------------------------------
reparte_por_la_fase:
	ld a,(0e065h)		;5629
	call reparte_por_tabla		;562c

; ----------------------------------------------------------------------
; DATOS tabla_de_reparto_56B8: 8 entradas; tras el `call 406Ch` de 0x562C;
;   OCHO, no diez: ver abajo
;   0x562f..0x563f  (16 bytes)
DATA_tabla_de_reparto_56B8:
	defb 05dh,08ah,0ceh,08dh,036h,090h,09bh,091h,05dh,08ah,05dh,08ah,0ach,093h,0bch,095h	; 562f  ]...6...].].....	DISCO: datos distintos del cartucho (datos tabla_de_reparto_56B8) (desde 0x5631, 6 bytes)

; ======================================================================
; CODIGO 0x563f..0x58f9  (698 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; PASAR LA FASE PEDIDA AL INDICE INTERNO. No la llama nadie de este
; cartucho: la llama el Konami Game Master desde la otra ranura, y su
; direccion esta declarada en 0x4023 del cartucho, dentro de la cabecera de 0x4010 del cartucho.
; ----------------------------------------------------------------------
fase_pedida_a_indice:
	ld hl,0e061h		;563f   ; la fase que el Game Master acaba de escribir, en BCD
	ld a,(hl)			;5642
	sub 001h		;5643   ; menos uno
	daa			;5645
	inc hl			;5646   ; y a (0xE062), que es el indice con el que trabaja el juego
	ld (hl),a			;5647
	ret			;5648

; ----------------------------------------------------------------------
; LA PAUSA. La tecla STOP -fila 6, bit 4- congela el juego: se guarda la
; zona de sprites 0x1D00 en la RAM, se aparcan todos y se pinta el
; rotulo; al volver a pulsar, se devuelve todo.
; ----------------------------------------------------------------------
mira_la_pausa:
	ld a,(0e002h)		;5649
	bit 6,a		;564c   ; con el sonido apagado no hay pausa
	jp z,haz_el_cuadro_del_juego		;564e   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(0e3b0h)		;5651
	or a			;5654   ; ni en la pantalla del jefe
	jp nz,haz_el_cuadro_del_juego		;5655
	ld a,(0e600h)		;5658
	or a			;565b   ; ni si el muneco esta muriendose
	jp nz,haz_el_cuadro_del_juego		;565c
	ld a,006h		;565f
	call 00141h		;5661   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix | fila 6 del teclado: la tecla STOP
	ld hl,0e06bh		;5664
	cpl			;5667
	ld c,(hl)			;5668   ; lo que ACABA de pulsarse
	ld (hl),a			;5669
	xor c			;566a
	and (hl)			;566b
	ld c,a			;566c
	dec hl			;566d
	ld a,(hl)			;566e
	or a			;566f
	jr z,L_56A7		;5670   ; si ya estaba en pausa
	bit 5,c		;5672   ; y se vuelve a pulsar, se sale
	jp z,L_587F		;5674
	ld (hl),000h		;5677
	ld a,(0e618h)		;5679   ; se devuelve el escudo que habia
	ld (0e60ch),a		;567c
	ld a,03ch		;567f
	ld (0e06ch),a		;5681   ; 0x3C cuadros de gracia
	ld hl,01d00h		;5684   ; y los patrones guardados vuelven a la VRAM
	ld de,0ee60h		;5687
	ld bc,00100h		;568a
	call vuelca_a_vram		;568d
	ld hl,03b00h		;5690   ; los sprites, aparcados
	ld bc,00080h		;5693
	ld a,0c3h		;5696
	call 00056h		;5698   ; BIOS FILVRM - Fills VRAM with value
	ld a,0a8h		;569b
	call 0c828h		;569d   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | y el sonido de salir
	ld ix,0e600h		;56a0
	jp pinta_al_muneco		;56a4
L_56A7:
	bit 5,c		;56a7   ; y si no estaba en pausa, se entra
	jr z,haz_el_cuadro_del_juego		;56a9
	ld a,001h		;56ab
	ld (hl),a			;56ad
	ld (0e667h),a		;56ae   ; quedan marcados el escudo y la musica
	ld a,(0e60ch)		;56b1
	ld (0e618h),a		;56b4
	ld hl,00258h		;56b7   ; 0x258 cuadros de pausa como mucho
	ld (0e06ch),hl		;56ba
	ld a,058h		;56bd
	ld (0e003h),a		;56bf
	ld hl,03b24h		;56c2   ; se aparcan los sprites del muneco
	ld a,0c3h		;56c5
	call 0004dh		;56c7   ; BIOS WRTVRM - Writes data in VRAM
	ld hl,03b28h		;56ca
	ld a,0d0h		;56cd
	call 0004dh		;56cf   ; BIOS WRTVRM - Writes data in VRAM
	ld hl,01d00h		;56d2   ; y se guardan los patrones de 0x1D00 en la RAM
	ld de,0ee60h		;56d5
	ld bc,00100h		;56d8
	call 00059h		;56db   ; BIOS LDIRMV - Block transfers to memory from VRAM
	ld de,05964h		;56de   ; para poner encima el rotulo de la pausa
	call descomprime_desde_la_palabra		;56e1   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld hl,01d00h		;56e4   ; con su copia espejada
	ld de,01d90h		;56e7
	ld c,004h		;56ea
	call espeja_sprites		;56ec
	ld a,0a8h		;56ef   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | y el sonido de entrar
	call 0c828h		;56f1
	jp L_587F		;56f4
haz_el_cuadro_del_juego:
	ld hl,03b20h		;56f7   ; los sprites del giro empiezan en el 8
	call abre_para_escribir		;56fa
	exx			;56fd
	ld hl,0e300h		;56fe   ; el paso del giro, de 11 a 0 y vuelta a empezar
	dec (hl)			;5701
	jp p,L_5707		;5702
	ld (hl),00bh		;5705
L_5707:
	ld a,(hl)			;5707   ; doce pasos de seis bytes: por doce
	add a,a			;5708
	ld b,a			;5709
	add a,a			;570a
	add a,b			;570b
	ld de,0591ch		;570c
	add a,e			;570f
	ld e,a			;5710
	jr nc,L_5714		;5711
	inc d			;5713
L_5714:
	ld b,00ch		;5714   ; los doce sprites del giro
L_5716:
	push bc			;5716
	ld a,b			;5717
	rra			;5718   ; en los pares el nibble bajo, en los impares el alto: cada byte lleva
	ld a,(de)			;5719
	jr nc,L_5721		;571a
	inc de			;571c
	rra			;571d
	rra			;571e
	rra			;571f
	rra			;5720
L_5721:
	and 00fh		;5721   ; por ocho: la sombra de atributos va de cuatro en cuatro, y cada
	add a,a			;5723
	add a,a			;5724
	add a,a			;5725
	ld hl,0e320h		;5726
	add a,l			;5729
	ld l,a			;572a
	jr nc,L_572E		;572b
	inc h			;572d
L_572E:
	ld b,008h		;572e
L_5730:
	outi		;5730   ; ocho bytes de un tiron por el puerto del VDP
	jp nz,L_5730		;5732
	pop bc			;5735
	djnz L_5716		;5736
	ld hl,0e06ch		;5738   ; mientras (0xE06C) no llegue a cero, el juego esta parado
	ld a,(hl)			;573b
	or a			;573c
	jr z,L_5741		;573d
	dec (hl)			;573f
	ret			;5740
L_5741:
	ld a,(0e600h)		;5741   ; con (0xE600) en 2 o mas el muneco esta muriendose
	cp 002h		;5744
	jr nc,L_5778		;5746
	ld hl,0e668h		;5748   ; el aviso de que se ha cogido algo
	ld a,(hl)			;574b
	or a			;574c
	jr z,L_5756		;574d
	ld (hl),000h		;574f
	ld a,018h		;5751
	call 0c828h		;5753   ; DISCO: al gancho (suena) en vez de `call pide_pieza_si_la_escena_lo_permite`
L_5756:
	dec hl			;5756   ; y el de que hay que cambiar de musica
	ld a,(hl)			;5757
	or a			;5758
	jr z,L_5778		;5759
	ld a,(0e012h)		;575b
	or a			;575e
	jr nz,L_5778		;575f
	ld (hl),000h		;5761
	ld a,(0e663h)		;5763   ; (0xE663) dice si suena la del jefe
	or a			;5766
	jr z,L_5775		;5767
	cp 001h		;5769
	ld a,018h		;576b
	jr z,L_5770		;576d
	inc a			;576f
L_5770:
	call 0c828h		;5770   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	jr L_5778		;5773
L_5775:
	call pon_la_musica_de_la_fase		;5775   ; y si no, la corriente de la fase
L_5778:
	ld hl,0e090h		;5778   ; el reloj del cuadro
	inc (hl)			;577b
	ld a,(0e663h)		;577c
	or a			;577f
	jr nz,cuenta_atras_del_jefe		;5780
	ld a,(hl)			;5782
	and 03fh		;5783   ; cada 64 cuadros, una vuelta al generador
	call z,sube_un_paso		;5785
	ld hl,0e091h		;5788
	ld a,(hl)			;578b   ; mientras no se llegue al techo de la fase
	cp 0d8h		;578c
	jr nc,L_5799		;578e
	dec hl			;5790
	ld a,(hl)			;5791
	sub 0f2h		;5792   ; y en la franja de trece filas de arriba, otra cosa
	cp 00dh		;5794
	call c,monta_una_banda_si_toca		;5796
L_5799:
	call haz_al_jefe		;5799   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | los choques
	call haz_el_muneco		;579c   ; el muneco
	call mira_si_se_acaba_el_tramo		;579f   ; y los disparos
	ld a,(0e600h)		;57a2
	cp 003h		;57a5   ; con (0xE600) en 3 o mas ya no se mueve nada
	ret nc			;57a7
	ld a,(0e090h)		;57a8
	rra			;57ab   ; un cuadro si y otro no
	jr nc,L_57B7		;57ac
	call haz_los_enemigos		;57ae
	call haz_los_disparos_del_enemigo		;57b1   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	jp el_objeto		;57b4
L_57B7:
	ld a,(0e091h)		;57b7
	cp 0d8h		;57ba   ; cerca del techo del tramo ya no se mueven los enemigos
	jr nc,L_57D0		;57bc
	ld ix,0e4f0h		;57be   ; los ocho de la lista de 0xE4F0
	ld b,008h		;57c2
L_57C4:
	push bc			;57c4
	call haz_un_objeto_de_la_lista		;57c5   ; a cada uno, su vuelta
	ld de,00010h		;57c8
	add ix,de		;57cb
	pop bc			;57cd
	djnz L_57C4		;57ce
L_57D0:
	call mueve_los_disparos		;57d0   ; y los generadores
	ld a,(0e090h)		;57d3
	and 03fh		;57d6   ; cada 64 cuadros
	ret z			;57d8
	ld a,(0e3b0h)		;57d9   ; en la pantalla del jefe no se recarga nada
	or a			;57dc
	ret nz			;57dd
	jp recarga_los_patrones_de_los_generadores		;57de   ; y si no, a por los patrones del enemigo que toque

; ----------------------------------------------------------------------
; EL RELOJ DEL JEFE. Mientras (0xE663) no sea cero hay jefe, y en vez de
; la vuelta corriente se descuenta un reloj en BCD que se pinta arriba.
; Al llegar a cuatro cambia la musica; al llegar a cero, se acabo.
; ----------------------------------------------------------------------
cuenta_atras_del_jefe:
	ld a,(0e664h)		;57e1   ; por dieciseis: la ranura del reloj
	add a,a			;57e4
	add a,a			;57e5
	add a,a			;57e6
	add a,a			;57e7
	ld hl,0e4f5h		;57e8
	call suma_a_a_hl		;57eb
	push hl			;57ee   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call pinta_el_reloj		;57ef   ; pintarlo
	pop hl			;57f2
	ld a,(hl)			;57f3
	sub 001h		;57f4   ; un segundo menos, en BCD
	daa			;57f6
	ld (hl),a			;57f7
	jr nc,L_5799		;57f8
	ld (hl),059h		;57fa   ; al pasar de 00 a 59 se baja un minuto
	inc hl			;57fc
	ld a,(hl)			;57fd
	sub 001h		;57fe
	daa			;5800
	ld (hl),a			;5801
	jr c,L_5814		;5802
	cp 004h		;5804   ; a los cuatro minutos, la musica de la prisa
	jr nz,L_5832		;5806
	ld a,002h		;5808
	ld (0e663h),a		;580a
	ld a,019h		;580d
	call 0c828h		;580f   ; DISCO: al gancho (suena) en vez de `call pide_pieza_si_la_escena_lo_permite`
	jr L_5832		;5812
L_5814:
	push hl			;5814   ; se acabo el tiempo: reloj a cero
	xor a			;5815
	ld (hl),a			;5816
	dec hl			;5817
	ld (hl),a			;5818
	call pinta_el_reloj		;5819
	pop hl			;581c
	inc hl			;581d
	ld a,(hl)			;581e
	ld (0e090h),a		;581f   ; y el contador de cuadros se pone a lo que diga el reloj
	dec hl			;5822
	dec hl			;5823
	dec hl			;5824
	xor a			;5825
	ld (hl),a			;5826
	ld (0e663h),a		;5827   ; fuera la marca de jefe
	ld a,(0e600h)		;582a
	cp 002h		;582d
	call c,pon_la_musica_de_la_tabla		;582f   ; y vuelve la musica de la fase
L_5832:
	jp L_5799		;5832   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
pinta_el_reloj:
	ex de,hl			;5835
	ld hl,03838h		;5836   ; en la fila 1, columna 24
	inc de			;5839
	ld b,001h		;583a
	call escribe_en_bcd		;583c
	ld a,0a2h		;583f   ; el 0xA2 de en medio son los dos puntos
	call 0004dh		;5841   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;5844
	ld b,001h		;5845
	jp escribe_en_bcd		;5847
mira_si_se_acaba_el_tramo:
	ld a,(0e600h)		;584a
	cp 002h		;584d   ; muriendose, no
	ret nc			;584f
	ld a,(0e660h)		;5850   ; con (0xE660) puesto, el muneco ha tocado algo mortal
	or a			;5853
	jr z,L_585F		;5854
	ld a,003h		;5856
	ld (0e600h),a		;5858
	xor a			;585b
	ld (0e60bh),a		;585c
L_585F:
	ld de,0e091h		;585f
	ld a,(de)			;5862
	cp 0cfh		;5863   ; en la fila 0xCF del tramo se enciende la marca del jefe
	ret nz			;5865
	ld hl,0e3b0h		;5866
	ld a,(hl)			;5869
	or a			;586a
	jr nz,L_586F		;586b
	ld (hl),001h		;586d
L_586F:
	dec de			;586f
	ld a,(de)			;5870
	sub 0c0h		;5871   ; y entre 0xC0 y 0xC1 se cambia de musica
	cp 002h		;5873
	ret nc			;5875
	or a			;5876
	ld a,03dh		;5877
	jp z,0c828h		;5879   ; DISCO: al gancho (suena) en vez de `jp z,pide_pieza_si_la_escena_lo_permite`
	jp pon_la_musica_del_jefe		;587c
L_587F:
	ld ix,0e600h		;587f
	ld hl,03b00h		;5883
	ld de,058f9h		;5886
	call 00053h		;5889   ; BIOS SETWRT - Enables VDP to write
	ld a,(00007h)		;588c
	ld c,a			;588f
	ld b,009h		;5890
pinta_los_sprites_del_remate:
	ld a,(de)			;5892   ; la fila del sprite mas la del muneco
	add a,(ix+002h)		;5893
	out (c),a		;5896
	inc de			;5898
	ld a,(de)			;5899   ; y la columna
	push de			;589a
	ld d,a			;589b
	ld a,(ix+004h)		;589c
	cp 008h		;589f
	jr nc,L_58A5		;58a1
	ld a,008h		;58a3
L_58A5:
	add a,d			;58a5
	pop de			;58a6
	out (c),a		;58a7
	inc de			;58a9
	ld a,009h		;58aa   ; el patron, 0x9C mas cuatro por sprite
	sub b			;58ac
	add a,a			;58ad
	add a,a			;58ae
	add a,09ch		;58af
	out (c),a		;58b1
	push bc			;58b3
	pop bc			;58b4
	ld a,(de)			;58b5   ; y su color
	out (c),a		;58b6
	inc de			;58b8
	djnz pinta_los_sprites_del_remate		;58b9
	ld hl,(0e06ch)		;58bb   ; mientras quede pausa
	ld a,l			;58be
	or h			;58bf
	jr nz,L_58F4		;58c0
	ld hl,03b24h		;58c2   ; el sprite del rotulo, en 0x3B24
	call 00053h		;58c5   ; BIOS SETWRT - Enables VDP to write
	ld a,0eeh		;58c8   ; con la fila del muneco
	add a,(ix+002h)		;58ca
	out (c),a		;58cd
	ld a,(ix+004h)		;58cf
	cp 008h		;58d2   ; topado en 8
	jr nc,L_58D8		;58d4
	ld a,008h		;58d6
L_58D8:
	out (c),a		;58d8
	ld a,(0e003h)		;58da   ; el color, de la tira de 0x5914
	rra			;58dd
	rra			;58de
	rra			;58df
	rra			;58e0
	and 007h		;58e1   ; uno de cada dieciseis cuadros
	ld de,05914h		;58e3
	call suma_a_a_de		;58e6   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(de)			;58e9
	out (c),a		;58ea
	or a			;58ec
	jr z,L_58F1		;58ed
	ld a,00fh		;58ef
L_58F1:
	out (c),a		;58f1
	ret			;58f3
L_58F4:
	dec hl			;58f4
	ld (0e06ch),hl		;58f5
	ret			;58f8

; ----------------------------------------------------------------------
; DATOS sprites_del_remate: Nueve tercias [dy][dx][patron] que 0x5886 suelta
;   en 0x3B00, sumandoles la posicion de (ix+2) y (ix+4)
;   0x58f9..0x5914  (27 bytes)
DATA_sprites_del_remate:
	defb 0f6h,000h,007h	; 58f9
	defb 006h,0f8h,006h	; 58fc
	defb 016h,0f8h,006h	; 58ff
	defb 0ffh,0f8h,00fh	; 5902
	defb 00fh,0f8h,00fh	; 5905
	defb 006h,008h,006h	; 5908
	defb 016h,008h,006h	; 590b
	defb 0ffh,008h,00fh	; 590e
	defb 00fh,008h,00fh	; 5911

; ----------------------------------------------------------------------
; DATOS colores_que_giran: Ocho colores; 0x58E3 indexa con los bits 4 a 6 del
;   contador de cuadros, asi que el sprite cambia de color solo
;   0x5914..0x591c  (8 bytes)
DATA_colores_que_giran:
	defb 000h,000h,05ch,098h,084h,084h,098h,05ch	; 5914  ..\....\

; ----------------------------------------------------------------------
; DATOS pasos_del_giro: Doce pasos de seis bytes; 0x570C los indexa con
;   (0xE300), que va de 11 a 0 y vuelve a empezar
;   0x591c..0x5964  (72 bytes)
DATA_pasos_del_giro:
	defb 001h,023h,045h,067h,089h,0abh	; 591c
	defb 0bah,098h,076h,054h,032h,010h	; 5922
	defb 012h,034h,050h,078h,09ah,0b6h	; 5928
	defb 06bh,0a9h,087h,005h,043h,021h	; 592e
	defb 023h,045h,001h,089h,0abh,067h	; 5934
	defb 076h,0bah,098h,010h,054h,032h	; 593a
	defb 034h,050h,012h,09ah,0b6h,078h	; 5940
	defb 087h,06bh,0a9h,021h,005h,043h	; 5946
	defb 045h,001h,023h,0abh,067h,089h	; 594c
	defb 098h,076h,0bah,032h,010h,054h	; 5952
	defb 050h,012h,034h,0b6h,078h,09ah	; 5958
	defb 0a9h,087h,06bh,043h,021h,005h	; 595e

; ----------------------------------------------------------------------
; DATOS patrones_del_remate: Comprimido con palabra; 160 bytes = 5 patrones a
;   0x1D00, y 0x56E4 deja la copia espejada en 0x1D90
;   0x5964..0x59bd  (89 bytes)
DATA_patrones_del_remate:
	defb 0e0h,01ch,00ah,000h,083h,007h,00fh,01bh,003h,017h,00ah,000h,082h,0e0h,0f0h,004h	; 5964  ................
	defb 0f8h,085h,000h,001h,007h,004h,00ch,00bh,008h,090h,03fh,0e0h,000h,000h,00fh,07fh	; 5974  ..........?.....
	defb 0fbh,0f5h,0fbh,0dfh,0afh,0dfh,0fbh,0f5h,0fbh,0dfh,003h,008h,084h,00ch,004h,007h	; 5984  ................
	defb 001h,009h,000h,083h,0afh,0dfh,07fh,003h,000h,081h,0ffh,009h,000h,082h,001h,003h	; 5994  ................
	defb 003h,006h,00bh,007h,087h,0bfh,05fh,0dfh,0dfh,0ffh,07fh,09fh,009h,0ffh,00ah,007h	; 59a4  ......_.........
	defb 002h,003h,004h,000h,00dh,0ffh,003h,000h,000h	; 59b4  .........

; ======================================================================
; CODIGO 0x59bd..0x5a0c  (79 bytes)
; ======================================================================


arranca_la_demostracion:
	call monta_el_marcador		;59bd
	ld hl,0e070h		;59c0   ; borra de 0xE070 a 0xE750
	ld de,0e071h		;59c3
	ld bc,006e0h		;59c6
	ld (hl),000h		;59c9
	ldir		;59cb
	xor a			;59cd
	ld (0e061h),a		;59ce
	call pinta_el_marcador		;59d1
	call monta_la_fase		;59d4   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(0e062h)		;59d7
	inc a			;59da
	ld (0e061h),a		;59db   ; la fase que toque
	ld hl,00800h		;59de   ; y el indice de la grabacion a cero, con ocho cuadros de espera
	ld (0e00bh),hl		;59e1
	ld a,001h		;59e4
	ld (0e064h),a		;59e6   ; (0xE064) dice que hay demostracion en marcha
	ret			;59e9
L_59EA:
	ld hl,0e00ch		;59ea
	dec (hl)			;59ed   ; el reloj de la grabacion
	jr nz,L_59F5		;59ee
	ld (hl),008h		;59f0   ; ocho cuadros por paso
	dec hl			;59f2
	inc (hl)			;59f3
	inc hl			;59f4
L_59F5:
	dec hl			;59f5
	ld a,(hl)			;59f6   ; por donde va la grabacion
	ld hl,05a0ch		;59f7
	call suma_a_a_hl		;59fa   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | el byte que le toca
	ld a,(hl)			;59fd
	cp 0ffh		;59fe   ; el 0xFF la cerraria
	jp nz,guarda_lo_recien_pulsado		;5a00   ; y si no, se cuela como si fuera el mando
	xor a			;5a03
	ld (0e064h),a		;5a04
	ld a,03dh		;5a07
	jp 0c86bh		;5a09   ; DISCO: al gancho (suena_2) en vez de `jp pide_pieza`

; ----------------------------------------------------------------------
; DATOS partida_grabada: 118 pulsaciones, una cada ocho cuadros: unos
;   diecinueve segundos a 50 Hz. El `cp 0xFF` de 0x5A87 del cartucho la
;   cerraria, pero dentro del bloque NO hay ni un 0xFF: la demostracion se
;   corta por (0xE064), que 0x59E6 pone a uno
;   0x5a0c..0x5a82  (118 bytes)
DATA_partida_grabada:
	defb 001h,001h,009h,018h,018h,002h,005h,005h,004h,014h,004h,006h,002h,00ah,008h,011h	; 5a0c  ................
	defb 001h,001h,001h,001h,001h,008h,008h,008h,005h,014h,00ah,00ah,01ah,008h,019h,011h	; 5a1c  ................
	defb 014h,012h,01ah,008h,011h,004h,004h,006h,006h,014h,014h,004h,006h,014h,005h,004h	; 5a2c  ................
	defb 006h,016h,005h,004h,014h,014h,011h,011h,009h,009h,008h,018h,018h,00ah,01ah,01ah	; 5a3c  ................
	defb 01ah,010h,010h,010h,010h,010h,010h,012h,016h,004h,004h,004h,004h,015h,019h,008h	; 5a4c  ................
	defb 018h,018h,008h,00ah,018h,018h,009h,019h,008h,008h,019h,009h,012h,012h,002h,004h	; 5a5c  ................
	defb 014h,012h,002h,019h,014h,01ah,008h,008h,00ah,011h,011h,008h,008h,008h,019h,018h	; 5a6c  ................
	defb 004h,004h,006h,006h,008h,008h	; 5a7c

; ======================================================================
; CODIGO 0x5a82..0x5beb  (361 bytes)
; ======================================================================


escena_final_espera:
	djnz L_5AAC		;5a82
	ld hl,0e004h		;5a84
	dec (hl)			;5a87
	ret nz			;5a88
	ld hl,0e602h		;5a89   ; el muneco vuelve a la columna 0x97, fila 0x78
	ld (hl),097h		;5a8c
	inc hl			;5a8e
	inc hl			;5a8f
	ld (hl),078h		;5a90
	ld hl,0e682h		;5a92
	ld (hl),000h		;5a95
	inc hl			;5a97
	inc hl			;5a98
	ld (hl),078h		;5a99
	ld hl,00070h		;5a9b   ; y sube despacio
	ld (0e676h),hl		;5a9e
	call aparca_los_sprites_del_muneco		;5aa1
	call pinta_el_marcador		;5aa4   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call vuelca_la_pantalla		;5aa7
	jr L_5B0C		;5aaa
L_5AAC:
	djnz L_5AF8		;5aac
	ld ix,0e600h		;5aae
	call pinta_al_muneco_en_0x3B20		;5ab2   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | el muneco, en los sprites de 0x3B20
	ld ix,0e680h		;5ab5
	call arrastra_al_muneco		;5ab9   ; y lo que sube con el
	ld hl,03b30h		;5abc
	ld de,05bebh		;5abf
	call 00053h		;5ac2   ; BIOS SETWRT - Enables VDP to write
	ld a,(00007h)		;5ac5
	ld c,a			;5ac8
	ld b,004h		;5ac9
pinta_los_cuatro_sprites_del_final:
	ld a,(de)			;5acb
	add a,(ix+002h)		;5acc   ; la fila del muneco mas el desplazamiento
	out (c),a		;5acf
	inc de			;5ad1
	ld a,(de)			;5ad2
	add a,(ix+004h)		;5ad3   ; y la columna
	out (c),a		;5ad6
	inc de			;5ad8
	ld a,004h		;5ad9
	sub b			;5adb
	add a,a			;5adc
	add a,a			;5add
	add a,00ch		;5ade   ; el patron, 0x0C mas cuatro por sprite
	out (c),a		;5ae0
	push bc			;5ae2
	pop bc			;5ae3
	ld a,(de)			;5ae4   ; y el color
	out (c),a		;5ae5
	inc de			;5ae7
	djnz pinta_los_cuatro_sprites_del_final		;5ae8
	ld a,(ix+002h)		;5aea
	cp 048h		;5aed   ; pasada la columna 0x48 se le empuja a la izquierda
	ret c			;5aef
	ld hl,0ff60h		;5af0
	ld (0e676h),hl		;5af3
	jr L_5B0C		;5af6
L_5AF8:
	djnz L_5B0F		;5af8
	ld ix,0e600h		;5afa
	call arrastra_y_pinta_al_muneco		;5afe
	ld a,(ix+002h)		;5b01   ; hasta la columna 0x5B
	cp 05bh		;5b04
	ret nc			;5b06
	ld a,078h		;5b07
	ld (0e690h),a		;5b09
L_5B0C:
	jp L_40D3		;5b0c
L_5B0F:
	djnz L_5B23		;5b0f
	ld hl,0e690h		;5b11   ; el reloj del rotulo
	dec (hl)			;5b14
	ret nz			;5b15
	ld hl,05bf7h		;5b16   ; los cinco bytes de arranque, a 0xE6A0
	ld de,0e6a0h		;5b19
	ld bc,00005h		;5b1c
	ldir		;5b1f
	jr L_5B0C		;5b21
L_5B23:
	djnz L_5B36		;5b23
	ld a,(0e003h)		;5b25   ; uno de cada dos cuadros
	rra			;5b28
	ret c			;5b29
	call el_rotulo_del_final_se_escribe_solo		;5b2a   ; escribe una letra
	ret p			;5b2d   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld de,05c1bh		;5b2e
	call pinta_texto		;5b31
	jr L_5B0C		;5b34
L_5B36:
	djnz escena_final_rotulos		;5b36
	ld hl,0e690h		;5b38   ; el reloj de la espera
	dec (hl)			;5b3b
	ret nz			;5b3c
	ld hl,0e080h		;5b3d
	ld de,0e609h		;5b40
	ld bc,00007h		;5b43
	ldir		;5b46
	jp L_4168		;5b48
escena_final_rotulos:
	ld a,(0e012h)		;5b4b   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | hasta que no se acabe lo que suena
	or a			;5b4e
	ret nz			;5b4f
	call limpia_sprites_y_nombres		;5b50
	ld a,0b4h		;5b53   ; con la musica del final
	call 0c86bh		;5b55
	ld hl,0e609h		;5b58
	ld de,0e080h		;5b5b
	ld bc,00007h		;5b5e
	ldir		;5b61
	xor a			;5b63
	ld (0e60ch),a		;5b64
	call monta_la_fuente		;5b67
	ld de,05c30h		;5b6a   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | los patrones del rotulo
	call descomprime_desde_la_palabra		;5b6d   ; y el texto
	ld de,05bfch		;5b70
	call pinta_texto		;5b73
	ld a,0b4h		;5b76
	ld (0e004h),a		;5b78
	jr L_5B0C		;5b7b
el_rotulo_del_final_se_escribe_solo:
	ld hl,0e6a4h		;5b7d
	dec (hl)			;5b80   ; su reloj
	ret m			;5b81
	ld hl,(0e6a0h)		;5b82   ; por donde va
	ld bc,(0e6a2h)		;5b85
	ld a,c			;5b89
	cp b			;5b8a   ; hasta que se acaba la linea
	jr c,L_5BAD		;5b8b
	push af			;5b8d
	push bc			;5b8e
	call L_5BDE		;5b8f
	pop bc			;5b92   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,c			;5b93
	dec a			;5b94
	call suma_a_a_hl		;5b95
	call L_5BDE		;5b98
	ld hl,(0e6a0h)		;5b9b
	inc hl			;5b9e
	ld (0e6a0h),hl		;5b9f
	ld a,(0e6a2h)		;5ba2
	dec a			;5ba5
	dec a			;5ba6
	ld (0e6a2h),a		;5ba7
	pop af			;5baa
	jr nz,L_5BDC		;5bab
L_5BAD:
	ld bc,(0e6a2h)		;5bad   ; y entonces se borra lo que sobra
	xor a			;5bb1
	ld b,a			;5bb2
	inc bc			;5bb3
	push bc			;5bb4
	push hl			;5bb5
	call 00056h		;5bb6   ; BIOS FILVRM - Fills VRAM with value
	ld hl,(0e6a3h)		;5bb9   ; y se pasa a la linea siguiente
	dec l			;5bbc
	xor a			;5bbd
	ld h,a			;5bbe
	add hl,hl			;5bbf
	add hl,hl			;5bc0
	add hl,hl			;5bc1
	add hl,hl			;5bc2
	add hl,hl			;5bc3
	pop de			;5bc4
	add hl,de			;5bc5
	pop bc			;5bc6
	call 00056h		;5bc7   ; BIOS FILVRM - Fills VRAM with value
	ld hl,(0e6a0h)		;5bca   ; 0x20 casillas mas abajo
	ld de,00020h		;5bcd
	add hl,de			;5bd0
	ld (0e6a0h),hl		;5bd1
	ld a,(0e6a3h)		;5bd4
	dec a			;5bd7
	dec a			;5bd8
	ld (0e6a3h),a		;5bd9
L_5BDC:
	xor a			;5bdc
	ret			;5bdd
L_5BDE:
	push hl			;5bde
	xor a			;5bdf
	ld de,00020h		;5be0
L_5BE3:
	call 0004dh		;5be3   ; BIOS WRTVRM - Writes data in VRAM
	add hl,de			;5be6
	djnz L_5BE3		;5be7
	pop hl			;5be9
	ret			;5bea

; ----------------------------------------------------------------------
; DATOS sprites_del_final: Cuatro tercias [dy][dx][patron] a 0x3B30 (0x5B48
;   del cartucho)
;   0x5beb..0x5bf7  (12 bytes)
DATA_5BEB:
	defb 0fbh,003h,00bh	; 5beb
	defb 0f8h,000h,006h	; 5bee
	defb 006h,001h,00fh	; 5bf1
	defb 009h,004h,007h	; 5bf4

; ----------------------------------------------------------------------
; DATOS cinco_bytes_a_0xE6A0: Los copia 0x5B16
;   0x5bf7..0x5bfc  (5 bytes)
DATA_cinco_bytes_a_0xE6A0:
	defb 000h,038h,020h,016h,00dh	; 5bf7

; ----------------------------------------------------------------------
; DATOS rotulo_you_have_beaten_all_demons: YOU HAVE BEATEN ALL DEMONS ! en la
;   fila 13, columna 2 (tools/guiones.py)
;   0x5bfc..0x5c1b  (31 bytes)
DATA_rotulo_you_have_beaten_all_demons:
	defb 0a2h,039h,02eh,022h,02ch,000h,01fh,01bh,026h,01dh,000h,032h,01dh,01bh,025h,01dh	; 5bfc  .9.",...&..2..%.
	defb 02ah,000h,01bh,029h,029h,000h,030h,01dh,021h,022h,02ah,024h,000h,031h,0ffh	; 5c0c  *..)).0.!"*$.1.

; ----------------------------------------------------------------------
; DATOS rotulo_love_is_forever: LOVE IS FOREVER... en la fila 15, columna 7.
;   Es lo ultimo que dice el cartucho
;   0x5c1b..0x5c30  (21 bytes)
DATA_rotulo_love_is_forever:
	defb 0e7h,039h,029h,022h,026h,01dh,000h,020h,024h,000h,027h,022h,023h,01dh,026h,01dh	; 5c1b  .9)"&.. $.'"#.&.
	defb 023h,02fh,02fh,02fh,0ffh	; 5c2b

; ----------------------------------------------------------------------
; DATOS patrones_del_final: Comprimido con palabra; 128 bytes = 4 patrones
;   (0x5BF3 del cartucho)
;   0x5c30..0x5c79  (73 bytes)
DATA_patrones_del_final:
	defb 060h,018h,08ch,088h,049h,07fh,055h,03eh,000h,010h,03eh,06bh,07fh,036h,01ch,004h	; 5c30  `...I.U>..>k.6..
	defb 000h,081h,080h,016h,000h,089h,008h,01fh,03dh,038h,032h,070h,0f9h,0e0h,040h,007h	; 5c40  ........=82p..@.
	defb 000h,092h,020h,0f0h,0f8h,038h,098h,01ch,03eh,00eh,004h,038h,07fh,03fh,007h,030h	; 5c50  .. ..8..>..8.?.0
	defb 07dh,07fh,0ffh,03fh,007h,000h,089h,0e0h,0f0h,0e0h,000h,060h,0f0h,0f0h,0f8h,0e0h	; 5c60  }..?.......`....
	defb 007h,000h,083h,0c6h,07ch,010h,01dh,000h,000h	; 5c70  ....|....

; ======================================================================
; CODIGO 0x5c79..0x5c83  (10 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ====================================================================
; EL MUNECO. (0xE600) es su estado y reparte por la tabla de 0x5D0C del cartucho:
; 0 = jugando, 1 = recogiendo, 2 = muriendose, 3 = se acabo.
; ====================================================================
; ----------------------------------------------------------------------
haz_el_muneco:
	ld ix,0e600h		;5c79
	ld a,(ix+000h)		;5c7d   ; su estado
	call reparte_por_tabla		;5c80

; ----------------------------------------------------------------------
; DATOS tabla_de_reparto_5D0C: 4 entradas; tras el `call 406Ch` de 0x5C80;
;   sigue en 0x5D14 del cartucho
;   0x5c83..0x5c8b  (8 bytes)
DATA_tabla_de_reparto_5D0C:
	defb 08bh,05ch,0a7h,05ch,0beh,05ch,00ch,05dh	; 5c83  .\.\.\.]

; ======================================================================
; CODIGO 0x5c8b..0x6034  (937 bytes)
; ======================================================================


muneco_jugando:
	call mueve_al_muneco_con_el_mando		;5c8b   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | mirar el mando y moverse
	ld a,(ix+00ch)		;5c8e
	cp 003h		;5c91   ; con la animacion 3 no se recoge nada
	jr z,L_5CA4		;5c93
	ld a,(0e008h)		;5c95
	bit 4,a		;5c98   ; el bit 4 de (0xE008) es lo que se acaba de pulsar
	jr z,L_5CA4		;5c9a
	ld (ix+000h),001h		;5c9c   ; al estado 1
	ld (ix+00bh),000h		;5ca0
L_5CA4:
	jp pinta_al_muneco		;5ca4
muneco_recogiendo:
	call mueve_al_muneco_con_el_mando		;5ca7   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	inc (ix+00bh)		;5caa   ; seis cuadros de recogida
	ld a,(ix+00bh)		;5cad
	cp 004h		;5cb0
	call z,suelta_un_disparo		;5cb2   ; al cuarto se aplica lo recogido
	cp 006h		;5cb5
	jr c,L_5CA4		;5cb7
	ld (ix+000h),000h		;5cb9   ; y vuelta a jugar
	ret			;5cbd
muneco_muriendose:
	dec (ix+00bh)		;5cbe   ; la cuenta atras de la muerte
	ld a,(ix+00bh)		;5cc1
	jr z,L_5CFC		;5cc4   ; al llegar a cero, se acabo la vida
	cp 051h		;5cc6   ; los primeros 0x50 cuadros solo parpadea
	jr c,L_5CD8		;5cc8
	bit 2,a		;5cca   ; el bit 2 alterna entre cian y blanco
	ld a,007h		;5ccc
	jr z,L_5CD2		;5cce
	ld a,00fh		;5cd0
L_5CD2:
	ld hl,03b07h		;5cd2   ; el color del segundo sprite del muneco
	jp 0004dh		;5cd5   ; BIOS WRTVRM - Writes data in VRAM
L_5CD8:
	ld b,000h		;5cd8   ; y de 0x50 abajo va cambiando de fotograma cada ocho cuadros
	cp 049h		;5cda
	jr nc,L_5D00		;5cdc
	inc b			;5cde
	cp 041h		;5cdf
	jr nc,L_5D00		;5ce1
	inc b			;5ce3
	cp 039h		;5ce4
	jr nc,L_5D00		;5ce6
	inc b			;5ce8
	cp 031h		;5ce9
	jr nc,L_5D00		;5ceb
	ld hl,03b00h		;5ced   ; y aparcando sus sprites de dos en dos
	cp 029h		;5cf0
	jr nc,L_5CF7		;5cf2
	ld hl,03b04h		;5cf4
L_5CF7:
	ld a,0c3h		;5cf7
	jp 0004dh		;5cf9   ; BIOS WRTVRM - Writes data in VRAM
L_5CFC:
	ld (0e064h),a		;5cfc   ; (0xE064) a cero: la escena se entera de que se acabo
	ret			;5cff
L_5D00:
	ld (ix+006h),b		;5d00   ; el fotograma de la explosion
	ld de,0a582h		;5d03   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | y sus atributos, los de 0xA582
	ld (ix+00ch),004h		;5d06
	jr pinta_al_muneco_muriendose		;5d0a
muneco_acabado:
	ld b,(ix+00bh)		;5d0c
	djnz L_5D34		;5d0f
	call arrastra_y_pinta_al_muneco		;5d11   ; mira si hay que soltarlo por donde entro
	cp 020h		;5d14   ; por debajo de la fila 0x20
	jr c,L_5D24		;5d16
	ld a,(0e675h)		;5d18   ; y con la columna cuadrada
	and 07fh		;5d1b
	ret nz			;5d1d
	ld a,(ix+004h)		;5d1e
	cp 078h		;5d21
	ret nz			;5d23
L_5D24:
	inc (ix+00bh)		;5d24   ; y a la fase siguiente
	ld hl,00000h		;5d27
	ld (0e678h),hl		;5d2a
	ld hl,0ff50h		;5d2d
	ld (0e676h),hl		;5d30
	ret			;5d33
L_5D34:
	djnz L_5D42		;5d34   ; la segunda vuelta del remate
	call arrastra_y_pinta_al_muneco		;5d36   ; si esta abajo del todo
	cp 005h		;5d39
	ret nc			;5d3b
	ld a,001h		;5d3c
	ld (0e00dh),a		;5d3e   ; (0xE00D) avisa a la escena de que se ha acabado el tramo
	ret			;5d41
L_5D42:
	inc (ix+00bh)		;5d42   ; y si no, sale por arriba
	call aparca_los_sprites_del_muneco		;5d45
	call angulo_hasta_el_muneco		;5d48   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld (0e675h),a		;5d4b   ; (0xE675) es su posicion dentro de la pantalla siguiente
	call seno_y_coseno		;5d4e
	ld a,(0e675h)		;5d51
	and 07fh		;5d54
	cp 005h		;5d56   ; fuera del margen 0x05..0x7B se recoloca en el borde
	jr c,L_5D5E		;5d58
	cp 07bh		;5d5a
	jr c,L_5D64		;5d5c
L_5D5E:
	xor a			;5d5e
	ld (0e675h),a		;5d5f
	ld b,a			;5d62
	ld c,a			;5d63
L_5D64:
	ld (0e676h),bc		;5d64
	ld (0e678h),de		;5d68
	ld a,0b7h		;5d6c   ; y suena el paso de tramo
	jp 0c86bh		;5d6e   ; DISCO: al gancho (suena_2) en vez de `jp pide_pieza`
pinta_al_muneco_muriendose:
	ld hl,03b00h		;5d71
	jr L_5D9B		;5d74
pinta_al_muneco:
	ld hl,03b00h		;5d76
L_5D79:
	ld de,0a539h		;5d79   ; los atributos corrientes
	ld a,(ix+00ch)		;5d7c
	cp 002h		;5d7f   ; con la animacion 2 se alterna con los de 0xA566
	jr nz,L_5D9B		;5d81
	ld de,0a566h		;5d83
	ld a,(ix+00eh)		;5d86
	cp 012h		;5d89   ; y solo por debajo de 0x12
	jr nc,L_5D9B		;5d8b
	ld a,(0e003h)		;5d8d
	bit 3,a		;5d90
	jr z,L_5D9B		;5d92
	ld de,0a539h		;5d94
	ld (ix+00ch),080h		;5d97
L_5D9B:
	call 00053h		;5d9b   ; BIOS SETWRT - Enables VDP to write
	ld a,(00007h)		;5d9e
	ld c,a			;5da1
	ld b,003h		;5da2
pinta_los_tres_sprites_del_muneco:
	push bc			;5da4
	call L_5E4C		;5da5
	ld a,003h		;5da8   ; el patron: 0, 4 y 8
	sub b			;5daa
	add a,a			;5dab
	add a,a			;5dac
	out (c),a		;5dad
	ld a,(ix+00ch)		;5daf   ; con la animacion 3 y el color 7...
	cp 003h		;5db2
	ld a,(de)			;5db4
	jr nz,pinta_el_resto_del_muneco		;5db5
	cp 007h		;5db7
	jr nz,pinta_el_resto_del_muneco		;5db9
	ld a,(ix+00eh)		;5dbb   ; ...y por debajo de 0x12, parpadea
	cp 012h		;5dbe
	jr nc,L_5DCA		;5dc0
	ld a,(0e003h)		;5dc2
	bit 2,a		;5dc5
	ld a,(de)			;5dc7
	jr nz,pinta_el_resto_del_muneco		;5dc8
L_5DCA:
	ld a,006h		;5dca
pinta_el_resto_del_muneco:
	out (c),a		;5dcc
	inc de			;5dce
	pop bc			;5dcf
	djnz pinta_los_tres_sprites_del_muneco		;5dd0
	ld a,(ix+00ch)		;5dd2
	dec a			;5dd5   ; la animacion 1 lleva un sprite mas
	jr nz,L_5DF5		;5dd6
	ld de,0a551h		;5dd8   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	call L_5E4C		;5ddb
	ld a,(de)			;5dde
	out (c),a		;5ddf
	ld b,007h		;5de1
	ld a,(ix+00fh)		;5de3   ; y su color cambia con lo que quede de escudo
	cp 00ah		;5de6
	jr nc,L_5DF1		;5de8
	ld b,00ah		;5dea
	cp 005h		;5dec
	jr nc,L_5DF1		;5dee
	dec b			;5df0
L_5DF1:
	out (c),b		;5df1
	jr L_5DF9		;5df3
L_5DF5:
	ld a,0c3h		;5df5
	out (c),a		;5df7
L_5DF9:
	ld hl,0a52bh		;5df9
	ld a,(ix+00ch)		;5dfc   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | la animacion, en los cuatro bits bajos
	and 00fh		;5dff
	call palabra_de_tabla_en_hl		;5e01
	ld a,(ix+006h)		;5e04   ; y el fotograma dentro de ella
	call palabra_de_tabla_doble		;5e07
	bit 7,(ix+00ch)		;5e0a
	jr z,L_5E14		;5e0e
	ld (ix+00ch),002h		;5e10
L_5E14:
	ld hl,01800h		;5e14
	call 00053h		;5e17   ; BIOS SETWRT - Enables VDP to write
	ex de,hl			;5e1a
L_5E1B:
	ld a,(hl)			;5e1b   ; el byte de cuenta del guion
	and a			;5e1c
	ret z			;5e1d   ; el 0x00 lo cierra
	inc hl			;5e1e
	ld e,(hl)			;5e1f   ; y detras, el puntero a los datos
	inc hl			;5e20
	ld d,(hl)			;5e21
	inc hl			;5e22
	inc a			;5e23
	jr nz,L_5E42		;5e24
L_5E26:
	ld a,(de)			;5e26
	and a			;5e27   ; el 0x00 cierra el tramo
	jr z,L_5E1B		;5e28
	inc de			;5e2a
	ld b,a			;5e2b
	and 07fh		;5e2c   ; sin el bit 7: la cuenta
	cp b			;5e2e
	ld b,a			;5e2f
	jr z,L_5E3A		;5e30
L_5E32:
	ld a,(de)			;5e32
	inc de			;5e33
	out (c),a		;5e34
	djnz L_5E32		;5e36
	jr L_5E26		;5e38
L_5E3A:
	ld a,(de)			;5e3a
	inc de			;5e3b
L_5E3C:
	out (c),a		;5e3c
	djnz L_5E3C		;5e3e
	jr L_5E26		;5e40
L_5E42:
	ld b,020h		;5e42
L_5E44:
	ld a,(de)			;5e44
	inc de			;5e45
	out (c),a		;5e46
	djnz L_5E44		;5e48
	jr L_5E1B		;5e4a
L_5E4C:
	ld a,(ix+008h)		;5e4c   ; con el fotograma 0x0B o 0x0C
	and 00ch		;5e4f
	cp 00bh		;5e51   ; FALLO DEL JUEGO: el and 0x0C deja 0, 4, 8 o 0x0C, nunca 0x0B: el jz no se cumple; solo el cp 0x0C (fotogramas con los bits 2 y 3: 0x0C-0x0F, 0x1C...) resta 1 a la fila. El 0x0B no la recibe
	jr z,L_5E5A		;5e53
	cp 00ch		;5e55
	ld a,(de)			;5e57   ; la fila del sprite
	jr nz,L_5E5C		;5e58
L_5E5A:
	ld a,(de)			;5e5a
	dec a			;5e5b
L_5E5C:
	add a,(ix+002h)		;5e5c   ; la fila del sprite, mas la del muneco
	out (c),a		;5e5f
	inc de			;5e61
	ld a,(ix+004h)		;5e62   ; y la columna
	out (c),a		;5e65
	ret			;5e67

; ----------------------------------------------------------------------
; EL MANDO. Lee lo que hay pulsado en (0xE009) y mueve al muneco: los
; dos bits bajos son arriba y abajo, los dos siguientes izquierda y
; derecha, y cada eje se mueve por separado con su tope.
; ----------------------------------------------------------------------
mueve_al_muneco_con_el_mando:
	ld a,(0e008h)		;5e68   ; lo que se acaba de pulsar
	bit 5,a		;5e6b   ; el bit 5 es el segundo boton: cambia de arma
	jr z,L_5E88		;5e6d
	ld hl,0e069h		;5e6f   ; solo si hay armas cogidas
	ld a,(hl)			;5e72
	and 01fh		;5e73
	jr z,L_5E88		;5e75
	bit 4,a		;5e77   ; con el bit 4 puesto no rota
	jr nz,L_5E83		;5e79
	inc (hl)			;5e7b   ; y si no, la siguiente de las cuatro
	ld a,(hl)			;5e7c
	cp 004h		;5e7d
	jr c,L_5E83		;5e7f
	ld (hl),000h		;5e81
L_5E83:
	ld hl,0e60ch		;5e83
	ld (hl),002h		;5e86   ; medio segundo de espera para que no se pase de largo
L_5E88:
	ld hl,06259h		;5e88   ; la pareja de velocidades que toca, de la tabla de 0x6259
	ld a,(ix+00ch)		;5e8b
	cp 003h		;5e8e   ; con la animacion 3 vale la quinta pareja
	ld a,(ix+00ah)		;5e90
	jr nz,L_5E97		;5e93
	ld a,004h		;5e95
L_5E97:
	add a,a			;5e97
	call suma_a_a_hl		;5e98
	ld b,(hl)			;5e9b
	inc hl			;5e9c
	ld c,(hl)			;5e9d
	ld a,(0e009h)		;5e9e   ; sin nada pulsado, a parar
	and 00fh		;5ea1
	call z,para_al_muneco		;5ea3
	and 003h		;5ea6   ; los dos bits bajos: arriba y abajo
	jr z,L_5ED2		;5ea8
	ld e,(ix+001h)		;5eaa   ; se guarda donde estaba, por si hay que devolverlo
	ld d,(ix+002h)		;5ead
	ld (0e074h),de		;5eb0
	ld l,b			;5eb4
	call suma_el_paso		;5eb5   ; y se mueve
	ld (ix+001h),l		;5eb8
	ld a,020h		;5ebb   ; topado por arriba en 0x20...
	cp h			;5ebd
	jr c,L_5EC1		;5ebe
	ld h,a			;5ec0
L_5EC1:
	ld a,09fh		;5ec1   ; ...y por abajo en 0x9F
	cp h			;5ec3
	jr nc,L_5EC7		;5ec4
	ld h,a			;5ec6
L_5EC7:
	ld (ix+002h),h		;5ec7
	ld a,(0e009h)		;5eca
	and 00ch		;5ecd
	call z,suma_al_recorrido		;5ecf
L_5ED2:
	ld a,(0e009h)		;5ed2
	and 00ch		;5ed5   ; los dos siguientes: izquierda y derecha
	jr z,L_5F03		;5ed7
	ld e,(ix+003h)		;5ed9
	ld d,(ix+004h)		;5edc
	ld (0e076h),de		;5edf
	ld l,c			;5ee3
	rra			;5ee4   ; los bits, bajados a su sitio
	rra			;5ee5
	call suma_el_paso		;5ee6
	ld (ix+003h),l		;5ee9
	ld a,003h		;5eec   ; topado a la izquierda en 3...
	cp h			;5eee
	jr c,L_5EF2		;5eef
	ld h,a			;5ef1
L_5EF2:
	ld a,0efh		;5ef2   ; ...y a la derecha en 0xEF
	cp h			;5ef4
	jr nc,L_5EF8		;5ef5
	ld h,a			;5ef7
L_5EF8:
	ld (ix+004h),h		;5ef8
	ld a,(0e009h)		;5efb
	and 00ch		;5efe
	call nz,suma_al_recorrido		;5f00
L_5F03:
	call elige_el_fotograma		;5f03   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | el fotograma que toca
	call choca_con_el_decorado		;5f06   ; y el arma
	ld a,(0e3b0h)		;5f09   ; en la pantalla del jefe
	or a			;5f0c
	jr z,L_5F27		;5f0d
	ld a,(0e3c0h)		;5f0f
	or a			;5f12
	jr nz,L_5F27		;5f13
	ld a,(0e062h)		;5f15
	cp 006h		;5f18   ; la fase 6 tiene lo suyo
	jr nz,L_5F22		;5f1a
	ld a,(0e3d0h)		;5f1c
	or a			;5f1f
	jr z,L_5F27		;5f20
L_5F22:
	call toca_el_decorado_al_muneco		;5f22   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | mira si choca con el decorado
	jr nc,L_5F32		;5f25
L_5F27:
	ld a,(ix+002h)		;5f27
	cp 0a0h		;5f2a   ; y si se pasa de 0xA0, se le clava en 0x9F
	jr c,L_5F36		;5f2c
	ld (ix+002h),09fh		;5f2e
L_5F32:
	pop hl			;5f32
	jp mata_al_muneco		;5f33
L_5F36:
	ld a,(ix+00ch)		;5f36   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | con la animacion 0 o 1 no hay nada mas que hacer
	cp 002h		;5f39
	ret c			;5f3b
	call pinta_la_municion		;5f3c   ; pinta la municion que queda
	dec (ix+00dh)		;5f3f   ; y cada 0x14 cuadros se gasta una
	ret nz			;5f42
	ld (ix+00dh),014h		;5f43
	ld a,(ix+00eh)		;5f47
	or a			;5f4a
	jr z,L_5F54		;5f4b
	cp 012h		;5f4d   ; por debajo de 0x12 avisa de que se acaba
	ld a,013h		;5f4f
	call c,0c828h		;5f51   ; DISCO: al gancho (suena) en vez de `call c,pide_pieza_si_la_escena_lo_permite`
L_5F54:
	ld a,(ix+00eh)		;5f54
	sub 001h		;5f57   ; una menos, en BCD
	daa			;5f59
	ld (ix+00eh),a		;5f5a
	ret nz			;5f5d
	ld a,(ix+00fh)		;5f5e   ; al llegar a cero se vuelve al arma corriente
	or a			;5f61
	ld c,000h		;5f62
	jr z,L_5F67		;5f64
	inc c			;5f66
L_5F67:
	ld (ix+00ch),c		;5f67
	ld a,014h		;5f6a
	call 0c828h		;5f6c   ; DISCO: al gancho (suena) en vez de `call pide_pieza_si_la_escena_lo_permite`
pinta_la_municion:
	ld hl,03824h		;5f6f   ; en la fila 1, columna 4
	ld de,0e60eh		;5f72
	ld b,001h		;5f75
	jp escribe_en_bcd		;5f77

; ----------------------------------------------------------------------
; UN PASO CON SIGNO. HL trae la velocidad en dieciseisavos; el primer bit
; de A dice si se resta y el segundo si se suma, o sea que con los dos
; puestos -las dos direcciones a la vez- el muneco se queda quieto.
; ----------------------------------------------------------------------
suma_el_paso:
	ld h,000h		;5f7a
	add hl,hl			;5f7c   ; por dieciseis: la parte entera del paso
	add hl,hl			;5f7d
	add hl,hl			;5f7e
	add hl,hl			;5f7f
	ex de,hl			;5f80
	rra			;5f81   ; el primer bit: hacia atras
	jr nc,L_5F87		;5f82
	or a			;5f84
	sbc hl,de		;5f85
L_5F87:
	rra			;5f87   ; y el segundo: hacia delante
	ret nc			;5f88
	add hl,de			;5f89
	ret			;5f8a
elige_el_fotograma:
	ld a,(ix+008h)		;5f8b   ; el contador de animacion
L_5F8E:
	rra			;5f8e   ; su bit 3 alterna los dos fotogramas
	rra			;5f8f
	rra			;5f90
	and 001h		;5f91
	ld b,(ix+006h)		;5f93   ; y el de antes se guarda, que el pintor lo compara
	ld (ix+005h),b		;5f96
	ld (ix+006h),a		;5f99
	ret			;5f9c

; ----------------------------------------------------------------------
; SOLTAR UN DISPARO. Busca una ranura libre de las cuatro de 0xE620 y la
; llena con el arma que lleva el muneco.
; ----------------------------------------------------------------------
suelta_un_disparo:
	ld a,(ix+009h)		;5f9d   ; el arma
	ld c,a			;5fa0
	ld hl,06034h		;5fa1   ; su pareja [cuantos][ajuste de y] de la tabla de 0x6034
	add a,a			;5fa4   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call suma_a_a_hl		;5fa5
	ld b,(hl)			;5fa8
	inc hl			;5fa9
	ld d,(hl)			;5faa
	ld hl,0e620h		;5fab   ; las cuatro ranuras
L_5FAE:
	bit 7,(hl)		;5fae   ; con el bit 7 puesto la ranura esta ocupada
	jr z,L_5FC5		;5fb0
	ld a,c			;5fb2
	srl a		;5fb3   ; el arma 4 -la de tres disparos- necesita ademas las dos de al lado
	cp 004h		;5fb5
	jr nz,L_5FCD		;5fb7
	push hl			;5fb9
	pop iy		;5fba
	ld a,(iy+010h)		;5fbc
	or (iy+020h)		;5fbf
	rla			;5fc2
	jr c,L_5FCD		;5fc3
L_5FC5:
	ld a,010h		;5fc5   ; a la siguiente, 0x10 mas alla
	call suma_a_a_hl		;5fc7
	djnz L_5FAE		;5fca
	ret			;5fcc
L_5FCD:
	res 7,(hl)		;5fcd   ; ranura tomada
	res 4,(hl)		;5fcf
	inc hl			;5fd1
	inc hl			;5fd2
	ld a,(ix+002h)		;5fd3   ; la x del muneco, ocho a la izquierda
	sub 008h		;5fd6
	ld (hl),a			;5fd8
	inc hl			;5fd9
	inc hl			;5fda
	ld a,(ix+004h)		;5fdb   ; y la y con el ajuste del arma
	add a,d			;5fde
	ld (hl),a			;5fdf
	inc hl			;5fe0
	ld (hl),c			;5fe1   ; el arma, en su sitio
	inc hl			;5fe2
	xor a			;5fe3
	ld (hl),a			;5fe4
	inc hl			;5fe5
	ld (hl),a			;5fe6
	inc hl			;5fe7
	ld de,063b9h		;5fe8   ; y el recorrido, que es siempre 0x63B9
	ld (hl),e			;5feb
	inc hl			;5fec
	ld (hl),d			;5fed
	ld a,c			;5fee
	srl a		;5fef
	ld c,a			;5ff1
	ld hl,0604ch		;5ff2   ; el sonido del arma
	call suma_a_a_hl		;5ff5   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,(hl)			;5ff8
	call 0c828h		;5ff9
	ld a,c			;5ffc
	cp 004h		;5ffd   ; el arma 4 se copia a las dos ranuras de al lado
	ret nz			;5fff
	ld hl,0e621h		;6000
	ld de,0e631h		;6003
	ld bc,0000fh		;6006
	ldir		;6009
	res 7,(hl)		;600b
	inc hl			;600d
	inc de			;600e
	ld c,00fh		;600f
	ldir		;6011
	res 7,(hl)		;6013
	ld a,(ix+009h)		;6015
	cp 009h		;6018
	ret nz			;601a
	ld a,(iy+002h)		;601b
	add a,010h		;601e
	ld (iy+012h),a		;6020
	ld (iy+022h),a		;6023
	ld a,(iy+004h)		;6026
	sub 010h		;6029
	ld (iy+014h),a		;602b
	add a,020h		;602e
	ld (iy+024h),a		;6030
	ret			;6033

; ----------------------------------------------------------------------
; DATOS treinta_bytes_de_0x5FA1: 0x5FA1 y 0x5FF2 los indexan
;   0x6034..0x6052  (30 bytes)
DATA_treinta_bytes_de_0x5FA1:
	defb 002h,006h,002h,006h,002h,002h,003h,002h,003h,005h,003h,002h,002h,003h,003h	; 6034  ...............
	defb 003h,001h,006h,001h,006h,002h,004h,003h,004h,003h,003h,044h,005h,006h,006h	; 6043  ...........D...

; ======================================================================
; CODIGO 0x6052..0x618d  (315 bytes)
; ======================================================================


arrastra_y_pinta_al_muneco:
	call arrastra_al_muneco		;6052
	call L_5F8E		;6055   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | y el fotograma
pinta_al_muneco_en_0x3B20:
	ld hl,03b20h		;6058
	call L_5D79		;605b
	ld a,(ix+002h)		;605e
	ret			;6061
arrastra_al_muneco:
	ld l,(ix+003h)		;6062   ; su posicion vertical
	ld h,(ix+004h)		;6065
	ld de,(0e678h)		;6068   ; mas el arrastre del tramo, que es lo que hace el scroll
	add hl,de			;606c
	ld (ix+003h),l		;606d
	ld (ix+004h),h		;6070
	ld l,(ix+001h)		;6073   ; y lo mismo con la horizontal
	ld h,(ix+002h)		;6076
	ld de,(0e676h)		;6079
	add hl,de			;607d
	ld (ix+001h),l		;607e
	ld (ix+002h),h		;6081
	ld a,(0e003h)		;6084   ; devuelve en el acarreo el bit 0 del contador de cuadros
	rra			;6087
	ret			;6088
aparca_los_sprites_del_muneco:
	ld hl,03b00h		;6089
	ld bc,00020h		;608c   ; los ocho primeros atributos, a cero
	xor a			;608f
	call 00056h		;6090   ; BIOS FILVRM - Fills VRAM with value
	ld hl,03b00h		;6093
	ld b,008h		;6096   ; y aparcados: los cuatro primeros en la fila 5 y los otros abajo del todo
L_6098:
	ld a,b			;6098
	cp 005h		;6099
	ld a,005h		;609b
	jr c,L_60A1		;609d
	ld a,0fch		;609f
L_60A1:
	call 0004dh		;60a1   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;60a4
	inc hl			;60a5
	inc hl			;60a6
	inc hl			;60a7
	djnz L_6098		;60a8
	ld hl,0e330h		;60aa   ; y la sombra de 0xE330 en adelante, con 0xC3
	ld de,0e331h		;60ad
	ld bc,0004fh		;60b0
	ld (hl),0c3h		;60b3
	ldir		;60b5
	ret			;60b7
para_al_muneco:
	push af			;60b8
	xor a			;60b9
	ld (ix+001h),a		;60ba   ; las dos fracciones de posicion, a cero
	ld (ix+003h),a		;60bd
	ld l,b			;60c0   ; y el paso por ocho
	ld h,000h		;60c1
	add hl,hl			;60c3
	add hl,hl			;60c4
	add hl,hl			;60c5
	ex de,hl			;60c6
	call suma_al_recorrido		;60c7
	pop af			;60ca
	ret			;60cb
suma_al_recorrido:
	ld l,(ix+007h)		;60cc   ; el recorrido
	ld h,(ix+008h)		;60cf
	add hl,de			;60d2   ; mas el paso
	ld (ix+007h),l		;60d3
	ld (ix+008h),h		;60d6
	ret			;60d9

; ----------------------------------------------------------------------
; CHOCAR CON EL DECORADO. Lee de la VRAM las OCHO casillas que rodean al
; muneco -los desplazamientos estan en 0x618D-, las guarda en 0xE610 y
; para cada direccion pulsada mira si las dos de ese lado dejan pasar. Si
; no, se devuelve la posicion que se habia guardado antes de moverse.
; ----------------------------------------------------------------------
choca_con_el_decorado:
	ld hl,0618dh		;60da   ; los ocho desplazamientos
	ld iy,0e610h		;60dd   ; y donde se guardan las ocho casillas
	ld b,008h		;60e1
L_60E3:
	ld a,(ix+002h)		;60e3
	add a,(hl)			;60e6   ; la x del muneco mas el desplazamiento
	inc hl			;60e7
	ld e,a			;60e8
	ld a,(ix+004h)		;60e9   ; y la y
	add a,(hl)			;60ec
	inc hl			;60ed
	ld d,a			;60ee
	ex de,hl			;60ef
	call de_pixeles_a_direccion		;60f0   ; de pixeles a casilla
	call 0004ah		;60f3   ; BIOS RDVRM - Reads the content of VRAM | leida de la VRAM
	ld (iy+000h),a		;60f6
	ex de,hl			;60f9
	inc iy		;60fa
	djnz L_60E3		;60fc
	ld iy,0e610h		;60fe
	ld hl,(0e074h)		;6102   ; la posicion vertical de antes de moverse
	ld a,(0e009h)		;6105
	rra			;6108   ; el primer bit: arriba
	push af			;6109
	jr nc,L_6122		;610a
	ld a,(iy+000h)		;610c   ; las dos casillas de arriba
	call se_puede_pisar		;610f
	jr nc,L_6122		;6112   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(iy+001h)		;6114
	call se_puede_pisar		;6117
	jr nc,L_6122		;611a
	ld (ix+001h),l		;611c   ; alguna estorba: se devuelve la y
	ld (ix+002h),h		;611f
L_6122:
	pop af			;6122
	rra			;6123   ; el segundo: abajo
	push af			;6124
	jr nc,L_613D		;6125
	ld a,(iy+004h)		;6127   ; las dos casillas de abajo
	call se_puede_pisar		;612a
	jr nc,L_613D		;612d   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | alguna estorba: se devuelve la y
	ld a,(iy+005h)		;612f
	call se_puede_pisar		;6132
	jr nc,L_613D		;6135
	ld (ix+001h),l		;6137
	ld (ix+002h),h		;613a
L_613D:
	pop af			;613d
	ld hl,(0e076h)		;613e   ; y aqui la horizontal
	rra			;6141   ; el tercero: izquierda
	push af			;6142
	jr nc,L_6163		;6143
	ld a,(iy+002h)		;6145
	call se_puede_pisar		;6148
	jr c,L_615D		;614b   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(iy+000h)		;614d
	call se_puede_pisar		;6150
	jr nc,L_6163		;6153
	ld a,(iy+004h)		;6155
	call se_puede_pisar		;6158
	jr nc,L_6163		;615b
L_615D:
	ld (ix+003h),l		;615d
	ld (ix+004h),h		;6160
L_6163:
	pop af			;6163
	rra			;6164   ; y el cuarto: derecha
	ret nc			;6165
	ld a,(iy+003h)		;6166   ; las dos de la derecha
	call se_puede_pisar		;6169
	jr c,L_617C		;616c   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(iy+001h)		;616e   ; y si esa no, las de las esquinas
	call se_puede_pisar		;6171
	ret nc			;6174
	ld a,(iy+005h)		;6175
	call se_puede_pisar		;6178
	ret nc			;617b
L_617C:
	ld (ix+003h),l		;617c
	ld (ix+004h),h		;617f
	ret			;6182

; ----------------------------------------------------------------------
; ESTORBA ESTA CASILLA? Las casillas de 0x43 a 0x7F y las de 0xA3 a
; 0xDF -su copia espejada- son PARED, y devuelve el acarreo puesto si
; estorba: 0x60DA solo devuelve al muneco a su sitio cuando las dos
; casillas de ese lado salen con acarreo. Lo demuestra el mapa: el agua
; (0x43, 0x67) bloquea y el puente (0x3F-0x42) se pisa. Por eso el bloque
; gris de 0x6EAB (0x4C-0x4F) cierra el paso y el interrogante (0x2A-0x2D),
; los pergaminos y el cartel EXIT se pisan.
; ----------------------------------------------------------------------
se_puede_pisar:
	sub 043h		;6183   ; de 0x43 arriba...
	cp 03dh		;6185   ; ...y menos de 0x3D mas alla: 0x43..0x7F
	ret c			;6187
	sub 060h		;6188   ; y lo mismo 0x60 mas alla, que es el banco espejado
	cp 03dh		;618a
	ret			;618c

; ----------------------------------------------------------------------
; DATOS pares_de_0x60DA: Dieciseis bytes, en parejas
;   0x618d..0x619d  (16 bytes)
DATA_pares_de_0x60DA:
	defb 001h,004h	; 618d
	defb 001h,00bh	; 618f
	defb 008h,002h	; 6191
	defb 008h,00dh	; 6193
	defb 00eh,004h	; 6195
	defb 00eh,00bh	; 6197
	defb 0f9h,004h	; 6199
	defb 0f9h,00bh	; 619b

; ======================================================================
; CODIGO 0x619d..0x61d9  (60 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; EL ANGULO AL MUNECO. Da el angulo, de 0 a 63, en el que queda el
; muneco visto desde (ix+2),(ix+4). Divide el cateto vertical entre el
; horizontal con 0x84E0 y busca el resultado en la tabla de tangentes de
; 0x61D9: la primera entrada que se le queda por debajo da el angulo.
; ----------------------------------------------------------------------
angulo_hasta_el_muneco:
	ld a,(ix+002h)		;619d   ; el cateto horizontal, contado desde 0x20
	sub 020h		;61a0
	ld l,000h		;61a2
	jr z,L_61A7		;61a4
	ld l,a			;61a6
L_61A7:
	ld a,078h		;61a7   ; y el vertical, desde 0x78
	sub (ix+004h)		;61a9
	ld d,000h		;61ac
	ld b,d			;61ae
	jr z,L_61B7		;61af
	jr nc,L_61B6		;61b1
	inc d			;61b3   ; con D a uno se ha cruzado el eje: el angulo va del otro lado
	neg		;61b4
L_61B6:
	ld b,a			;61b6
L_61B7:
	push de			;61b7
	ld h,000h		;61b8
	call divide_con_fraccion		;61ba   ; la division, que devuelve la tangente en DE con ocho bits de fraccion
	ld hl,061d9h		;61bd   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld b,040h		;61c0   ; las 64 entradas de la tabla
L_61C2:
	ld a,(hl)			;61c2   ; la palabra siguiente
	inc hl			;61c3
	push hl			;61c4
	ld h,(hl)			;61c5
	ld l,a			;61c6
	and a			;61c7
	sbc hl,de		;61c8   ; hasta que una se queda por debajo
	pop hl			;61ca
	jr c,L_61D1		;61cb
	inc hl			;61cd   ; y una entrada mas contada
	dec b			;61ce
	jr nz,L_61C2		;61cf
L_61D1:
	pop de			;61d1
	dec d			;61d2
	ld a,b			;61d3   ; y el numero de entradas que quedaban es el angulo
	ret nz			;61d4
	ld a,080h		;61d5   ; o su complemento, si se cruzo el eje
	sub b			;61d7
	ret			;61d8

; ----------------------------------------------------------------------
; DATOS tabla_de_tangentes: 64 palabras que BAJAN de 0x28B5 a 0x0000: la
;   tangente, con ocho bits de fraccion, de los angulos 90 - (k+1)*90/64.
;   Comprobado entrada a entrada: 0x28B5/256 = 40,707 y tan(88,59) = 40,735;
;   la 31 da 0,996 y tan(45) = 1; la 62 da 0,023 y tan(1,41) = 0,025. 0x619D
;   la recorre con `ld b,040h` y el numero de entradas que quedan es el angulo
;   0x61d9..0x6259  (128 bytes)
DATA_tabla_de_tangentes:
	defw 028b5h,01459h,00d8dh,00a26h,0081bh,006bdh,005c3h,00506h	; 61d9
	defw 00473h,003fdh,0039dh,0034bh,00306h,002cbh,00297h,0026ah	; 61e9
	defw 00241h,0021dh,001fch,001deh,001c3h,001abh,00194h,0017fh	; 61f9
	defw 0016bh,00159h,00148h,00137h,00128h,0011ah,0010ch,000ffh	; 6209
	defw 000f3h,000e8h,000dch,000d2h,000c7h,000bdh,000b4h,000abh	; 6219
	defw 000a2h,00099h,00091h,00088h,00080h,00079h,00071h,0006ah	; 6229
	defw 00062h,0005bh,00054h,0004dh,00046h,00040h,00039h,00032h	; 6239
	defw 0002ch,00025h,0001fh,00019h,00012h,0000ch,00006h,00000h	; 6249

; ----------------------------------------------------------------------
; DATOS cinco_parejas_de_0x5E88: 0x5E88 indexa con (ix+0x0A), o con un 4 fijo
;   si (ix+0x0C) vale 3
;   0x6259..0x6263  (10 bytes)
DATA_cinco_parejas_de_0x5E88:
	defb 00eh,010h	; 6259
	defb 013h,015h	; 625b
	defb 017h,01ah	; 625d
	defb 01ch,01eh	; 625f
	defb 020h,024h	; 6261

; ======================================================================
; CODIGO 0x6263..0x6372  (271 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ====================================================================
; LOS DISPAROS. Tres ranuras de 0x10 bytes desde 0xE620. El bit 7 de
; (ix+0) dice que la ranura esta libre; los cuatro bits bajos, cual es y
; (ix+5) que arma la lanzo.
; ====================================================================
; ----------------------------------------------------------------------
mueve_los_disparos:
	ld ix,0e620h		;6263
	ld b,003h		;6267
L_6269:
	push bc			;6269
	bit 7,(ix+000h)		;626a   ; con el bit 7 puesto no hay disparo en esta ranura
	jr nz,L_62B8		;626e
	ld a,(ix+005h)		;6270   ; el arma 8 tiene recorrido propio
	cp 008h		;6273
	jr z,L_627C		;6275
L_6277:
	call mueve_un_disparo_corriente		;6277   ; y las demas, el corriente
	jr L_62B8		;627a
L_627C:
	ld a,(ix+000h)		;627c
	and 00fh		;627f   ; el numero de disparo dentro del arma
	jr z,L_6277		;6281
	dec a			;6283
	ld de,0fd00h		;6284   ; el primero sube -0x300 y el segundo baja +0x300
	jr z,L_628C		;6287
	ld de,00300h		;6289
L_628C:
	ld l,(ix+003h)		;628c   ; la posicion vertical
	ld h,(ix+004h)		;628f
	add hl,de			;6292
	ld (ix+003h),l		;6293
	ld (ix+004h),h		;6296
	ld a,h			;6299
	add a,009h		;629a   ; y fuera de pantalla se apaga
	cp 009h		;629c
	jr nc,L_62A4		;629e
	set 7,(ix+000h)		;62a0
L_62A4:
	ld de,0f8a7h		;62a4   ; 0xF8A7 es el paso horizontal: casi ocho a la izquierda
	call suma_el_paso_horizontal		;62a7
	ld a,h			;62aa
	sub 0e5h		;62ab   ; fuera del margen 0xE5..0xEE, apagado
	cp 00ah		;62ad
	jr nc,L_62B5		;62af
	set 7,(ix+000h)		;62b1
L_62B5:
	call mira_si_el_disparo_toca_al_objeto		;62b5   ; mira si le da a alguien
L_62B8:
	call pinta_un_disparo		;62b8   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | y se pinta
	ld de,00010h		;62bb   ; la ranura siguiente
	add ix,de		;62be
	pop bc			;62c0
	djnz L_6269		;62c1
	ret			;62c3
mueve_un_disparo_corriente:
	ld a,(ix+005h)		;62c4
	srl a		;62c7   ; el arma partida por dos
	cp 003h		;62c9
	push af			;62cb
	jr z,L_62E4		;62cc
	ld a,(ix+005h)		;62ce   ; y su paso horizontal: la 2 va a -0x0980
	ld de,0f680h		;62d1
	cp 002h		;62d4
	jr z,L_62FA		;62d6
	ld de,0f700h		;62d8   ; la 4 a -0x0900
	cp 004h		;62db
	jr z,L_62FA		;62dd
	ld de,0f800h		;62df   ; y las demas a -0x0800
	jr L_62FA		;62e2
L_62E4:
	inc (ix+007h)		;62e4   ; las armas 6 y 7 tienen animacion propia
	ld a,(ix+007h)		;62e7
	rra			;62ea   ; su fotograma, uno de cada cuatro cuadros
	rra			;62eb
	and 003h		;62ec
	ld (ix+006h),a		;62ee
	ld a,(0e604h)		;62f1   ; y se pegan a la y del muneco
	ld (ix+004h),a		;62f4
	call sigue_el_recorrido		;62f7   ; con su recorrido grabado
L_62FA:
	call suma_el_paso_horizontal		;62fa   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	pop af			;62fd   ; con el arma 8, otra comprobacion
	jr z,L_6309		;62fe
	ld a,h			;6300   ; fuera del margen 0xE5..0xEE se apaga
	sub 0e5h		;6301
	cp 00ah		;6303
	jr c,L_6313		;6305
	jr L_6317		;6307
L_6309:
	ld a,(0e602h)		;6309   ; y fuera de la banda de diez alrededor del muneco, se apaga
	add a,008h		;630c
	sub h			;630e
	cp 00ah		;630f
	jr nc,L_6317		;6311
L_6313:
	set 7,(ix+000h)		;6313
L_6317:
	jp mira_si_el_disparo_toca_al_objeto		;6317
suma_el_paso_horizontal:
	ld l,(ix+001h)		;631a   ; la posicion horizontal
	ld h,(ix+002h)		;631d
	add hl,de			;6320   ; mas el paso
	ld (ix+001h),l		;6321
	ld (ix+002h),h		;6324
	ret			;6327
pinta_un_disparo:
	ld a,(ix+000h)		;6328
	and 00fh		;632b   ; el numero de disparo, por cuatro: su atributo
	add a,a			;632d
	add a,a			;632e
	ld hl,03b10h		;632f   ; los disparos van del sprite 4 en adelante
	call suma_a_a_hl		;6332
	call 00053h		;6335   ; BIOS SETWRT - Enables VDP to write
	ld a,(00007h)		;6338
	ld c,a			;633b
	ld a,(ix+002h)		;633c
	bit 7,(ix+000h)		;633f   ; apagado o en la fila 0xD0, se aparca con 0xC3
	jr nz,L_6349		;6343
	cp 0d0h		;6345
	jr nz,L_634B		;6347
L_6349:
	ld a,0c3h		;6349
L_634B:
	out (c),a		;634b
	ld a,(ix+004h)		;634d
	out (c),a		;6350
	ld a,(ix+005h)		;6352
	cp 005h		;6355   ; el arma 5 pinta como la 12
	jr nz,L_635B		;6357
	ld a,00ch		;6359
L_635B:
	and 00eh		;635b   ; la pareja [patron][color] de la tabla de 0x6372
	ld l,a			;635d
	ld h,000h		;635e
	ld de,06372h		;6360
	add hl,de			;6363
	ld d,(hl)			;6364
	ld a,(ix+006h)		;6365   ; mas cuatro por cada fotograma
	add a,a			;6368
	add a,a			;6369
	add a,d			;636a
	out (c),a		;636b
	inc hl			;636d
	ld a,(hl)			;636e
	out (c),a		;636f
	ret			;6371

; ----------------------------------------------------------------------
; DATOS siete_parejas_de_0x6360: Pareja [patron][color] por arma; 0x6360 la
;   indexa con el arma partida por dos
;   0x6372..0x6380  (14 bytes)
DATA_siete_parejas_de_0x6360:
	defb 00ch,001h	; 6372
	defb 010h,001h	; 6374
	defb 018h,00fh	; 6376
	defb 01ch,001h	; 6378
	defb 02ch,00ah	; 637a
	defb 014h,00fh	; 637c
	defb 040h,00fh	; 637e

; ======================================================================
; CODIGO 0x6380..0x63b8  (56 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; SEGUIR EL RECORRIDO GRABADO. (ix+8) apunta a una tira de bytes con el
; paso de cada cuadro; el bit 4 de (ix+0) dice si se lee hacia delante o
; hacia atras, y un 0xFF o un 0xFE dan la vuelta.
; ----------------------------------------------------------------------
sigue_el_recorrido:
	ld l,(ix+008h)		;6380
	ld h,(ix+009h)		;6383
	ld a,(hl)			;6386   ; el paso de este cuadro
	bit 4,(ix+000h)		;6387   ; con el bit 4 puesto se va hacia atras
	jr nz,L_639A		;638b
	inc hl			;638d
	cpl			;638e   ; hacia delante: el paso cambiado de signo y con medio bit de fraccion
	ld d,a			;638f
	ld a,0ffh		;6390
	scf			;6392
	rr d		;6393
	rra			;6395
	ld e,a			;6396
	inc de			;6397
	jr L_63A1		;6398
L_639A:
	dec hl			;639a   ; hacia atras: tal cual, tambien con medio bit
	ld d,a			;639b
	xor a			;639c
	srl d		;639d
	rra			;639f
	ld e,a			;63a0
L_63A1:
	ld a,(hl)			;63a1
	inc a			;63a2   ; un 0xFF da la vuelta
	jr nz,L_63B2		;63a3
	dec hl			;63a5
	dec hl			;63a6
	set 4,(ix+000h)		;63a7
L_63AB:
	ld (ix+008h),l		;63ab
	ld (ix+009h),h		;63ae
	ret			;63b1
L_63B2:
	inc a			;63b2
	jr nz,L_63AB		;63b3
	inc hl			;63b5
	jr L_63AB		;63b6

; ----------------------------------------------------------------------
; DATOS rampa_de_0x5FE8: De 0xFE a 0x08 bajando: veinticuatro bytes
;   0x63b8..0x63d0  (24 bytes)
DATA_rampa_de_0x5FE8:
	defb 0feh,00ch,00ch,00bh,00bh,00ah,00ah,009h,009h,009h,009h,008h	; 63b8  ............
	defb 008h,008h,007h,007h,006h,006h,005h,004h,003h,002h,001h,0ffh	; 63c4  ............

; ======================================================================
; CODIGO 0x63d0..0x655d  (397 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; SUBIR UN PASO. Cada 64 cuadros el tramo avanza una fila de pixeles, y
; cada 24 filas se cambia de tramo. Los 0xD8 son el techo del tramo.
; ----------------------------------------------------------------------
sube_un_paso:
	ld a,(0e600h)		;63d0
	cp 002h		;63d3   ; muriendose no se avanza
	ret nc			;63d5
	ld hl,0e091h		;63d6
	ld a,(hl)			;63d9
	cp 0d8h		;63da   ; y en el techo, tampoco
	ret nc			;63dc
	inc (hl)			;63dd   ; una fila mas
	ld hl,0e09ah		;63de   ; (0xE09A) cuenta las filas dentro de la banda
	inc (hl)			;63e1
	ld a,(hl)			;63e2
	cp 003h		;63e3   ; a la tercera fila se enciende (0xE09E)
	jr c,L_63F8		;63e5
	ex af,af'			;63e7
	ld a,001h		;63e8
	ld (0e09eh),a		;63ea
	ex af,af'			;63ed
	cp 018h		;63ee   ; y a la 24 se cambia de tramo
	jr c,L_63F8		;63f0
	ld (hl),000h		;63f2
	ld hl,0e092h		;63f4
	inc (hl)			;63f7
L_63F8:
	ld a,(0e090h)		;63f8
	or a			;63fb
	call z,retrocede_un_byte_del_mapa		;63fc   ; con (0xE090) a cero se retrocede un byte del mapa de bits
	ld ix,0e4f0h		;63ff
	ld b,008h		;6403
L_6405:
	bit 4,(ix+000h)		;6405   ; los enemigos con el bit 4 puesto bajan con el decorado
	jr z,L_6413		;6409
	ld a,(ix+002h)		;640b
	add a,008h		;640e
	ld (ix+002h),a		;6410
L_6413:
	ld de,00010h		;6413
	add ix,de		;6416
	djnz L_6405		;6418
vuelca_la_pantalla:
	ld hl,03800h		;641a   ; la tabla de nombres entera
	call 00053h		;641d   ; BIOS SETWRT - Enables VDP to write
	ld a,(00007h)		;6420
	ld c,a			;6423
	ld a,(0e091h)		;6424   ; la fila de arranque, en la ventana de cuatro
	and 003h		;6427
	ld l,a			;6429
	ld h,000h		;642a
	add hl,hl			;642c   ; por 32: el desplazamiento dentro del buffer
	add hl,hl			;642d
	add hl,hl			;642e
	add hl,hl			;642f
	add hl,hl			;6430
	ld de,0e8a0h		;6431   ; el buffer de casillas de la RAM, 0xE820 menos lo que se ha subido
	ex de,hl			;6434
	or a			;6435
	sbc hl,de		;6436
	ld b,000h		;6438
	call vuelca_256_casillas		;643a   ; tres tandas de 256 casillas
	call vuelca_256_casillas		;643d   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld b,0c0h		;6440   ; y la ultima, 0xC0: en total 0x300, las 768 de la pantalla
	call vuelca_256_casillas		;6442
	ld ix,0e600h		;6445
	ld a,(ix+010h)		;6449
	call se_puede_pisar		;644c   ; mira si el muneco ha quedado dentro de una pared...
	jr nc,L_6459		;644f   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(ix+011h)		;6451
	call se_puede_pisar		;6454
	jr c,L_6467		;6457
L_6459:
	ld a,(ix+016h)		;6459
	call se_puede_pisar		;645c   ; las dos casillas de abajo del muneco
	ret nc			;645f
	ld a,(ix+017h)		;6460
	call se_puede_pisar		;6463
	ret nc			;6466
L_6467:
	ld a,(ix+002h)		;6467   ; ...y si es asi, se le empuja ocho pixeles abajo
	add a,008h		;646a
	ld (ix+002h),a		;646c
	ret			;646f
vuelca_256_casillas:
	outi		;6470   ; `outi` hasta que B da la vuelta
	jp nz,vuelca_256_casillas		;6472
	ret			;6475
monta_una_banda_si_toca:
	srl a		;6476
	ret c			;6478

; ----------------------------------------------------------------------
; MONTAR UNA BANDA DEL DECORADO. Cuatro filas de 32 casillas, en ocho
; grupos de cuatro columnas. De cada grupo sale un codigo de bloque:
; los siete bits bajos indexan la tabla de 0x99ED del cartucho y el bit 7 dice que el
; bloque va espejado. Detras de cada grupo, el `rl` de 0x64C8 saca un bit
; del mapa: con el puesto el puntero avanza, y con el a cero SE REPITE el
; bloque anterior. Ahi esta la compresion del decorado.
; ----------------------------------------------------------------------
monta_una_banda:
	push af			;6479
	ld hl,(0e088h)		;647a   ; el byte del mapa de bits de esta banda
	call suma_a_a_hl		;647d
	ld a,(hl)			;6480
	ld iy,0e08ah		;6481
	ld (iy+000h),a		;6485   ; guardado, que el `rl` lo va a ir sacando bit a bit
	pop af			;6488
	ld hl,00000h		;6489   ; la banda por 0x80: cuatro filas de 32
	ld de,00080h		;648c
	or a			;648f
	ld b,a			;6490
	jr z,L_6496		;6491
L_6493:
	add hl,de			;6493
	djnz L_6493		;6494
L_6496:
	ld de,0e820h		;6496   ; sobre el buffer de casillas
	add hl,de			;6499
	ld ix,(0e09ch)		;649a   ; y los codigos de bloque, por donde iban
	ld c,008h		;649e   ; ocho grupos de cuatro columnas
L_64A0:
	push hl			;64a0
	ld a,(ix+000h)		;64a1
	and 07fh		;64a4   ; los siete bits bajos: el bloque
	ld l,a			;64a6
	ld h,000h		;64a7
	add hl,hl			;64a9   ; dos bytes por entrada
	ld de,09964h		;64aa   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	add hl,de			;64ad
	ld e,(hl)			;64ae
	inc hl			;64af
	ld d,(hl)			;64b0
	pop hl			;64b1
	push hl			;64b2
	ld b,004h		;64b3   ; cuatro filas
L_64B5:
	push bc			;64b5
	push hl			;64b6
	call L_64D8		;64b7   ; una fila de cuatro casillas
	pop hl			;64ba
	ld bc,00020h		;64bb   ; y a la fila siguiente, 0x20 mas alla
	add hl,bc			;64be
	pop bc			;64bf
	djnz L_64B5		;64c0
	pop hl			;64c2
	ld a,004h		;64c3
	call suma_a_a_hl		;64c5
	rl (iy+000h)		;64c8
	jr nc,L_64D0		;64cc
	inc ix		;64ce
L_64D0:
	dec c			;64d0
	jr nz,L_64A0		;64d1
	ld (0e09ch),ix		;64d3
	ret			;64d7
L_64D8:
	ld b,004h		;64d8
	bit 7,(ix+000h)		;64da
	jr z,L_64FD		;64de
	ld a,003h		;64e0
	call suma_a_a_hl		;64e2
L_64E5:
	call L_64ED		;64e5   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld (hl),a			;64e8
	dec hl			;64e9
	djnz L_64E5		;64ea
	ret			;64ec
L_64ED:
	ld a,(de)			;64ed
	and 0f0h		;64ee   ; las casillas por debajo de 0x10 pasan tal cual
	ld a,(de)			;64f0
	inc de			;64f1
	ret z			;64f2
	cp 0a0h		;64f3   ; de 0xA0 arriba restan 0x60...
	jr nc,L_64FA		;64f5
	add a,060h		;64f7
	ret			;64f9
L_64FA:
	sub 060h		;64fa   ; ...y las demas suman 0x60: es el banco espejado
	ret			;64fc
L_64FD:
	ld a,(de)			;64fd   ; b bytes tal cual
	inc de			;64fe
	ld (hl),a			;64ff
	inc hl			;6500
	djnz L_64FD		;6501
	ret			;6503

; ----------------------------------------------------------------------
; ====================================================================
; EL OBJETO QUE SE PUEDE COGER. Solo hay uno a la vez, en 0xE290: el
; primer byte dice si esta suelto, y por la lista de la fase se sabe en
; que fila aparece. La lista es una tira de bytes con la fila -partida
; por dos- y su bit 7 diciendo cual de los dos objetos sale.
; ====================================================================
; ----------------------------------------------------------------------
el_objeto:
	call pinta_el_objeto		;6504   ; pintarlo, si lo hay
	ld hl,0e290h		;6507   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(hl)			;650a   ; con el primer byte puesto ya esta en marcha
	or a			;650b
	jp nz,mueve_el_objeto		;650c
	inc l			;650f
	inc l			;6510
	inc l			;6511
	ld (hl),0e0h		;6512   ; aparcado
	ld a,(0e3b0h)		;6514
	or a			;6517   ; en la pantalla del jefe no salen objetos
	ret nz			;6518
	ld a,(0e663h)		;6519
	and a			;651c
	ret nz			;651d   ; ni con el jefe sonando
	ld a,(0e062h)		;651e
	ld hl,0655dh		;6521   ; la lista de la fase
	call palabra_de_tabla_en_hl		;6524   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(0e091h)		;6527   ; la fila de ahora, partida por dos
	srl a		;652a
	ld b,a			;652c
L_652D:
	ld a,(hl)			;652d   ; un 0xFF cierra la lista
	inc a			;652e
	ret z			;652f
	dec a			;6530
	and 07fh		;6531   ; sin su bit 7
	cp b			;6533   ; hasta dar con la fila
	jr z,L_6539		;6534
	inc hl			;6536
	jr L_652D		;6537
L_6539:
	push hl			;6539
	call borra_el_objeto		;653a   ; se borra lo que hubiera
	pop hl			;653d
	ld a,(hl)			;653e
	ld hl,0e290h		;653f
	ld (hl),001h		;6542   ; objeto suelto
	inc l			;6544
	rlc a		;6545   ; y el bit 7 de la entrada dice cual de los dos
	and 001h		;6547
	ld (hl),a			;6549
	ld a,(0e604h)		;654a   ; sale por donde este el muneco, topado entre 0x28 y 0xD0
	ld b,028h		;654d
	cp b			;654f
	jr c,L_6558		;6550
	ld b,0d0h		;6552
	cp b			;6554
	jr nc,L_6558		;6555
	ld b,a			;6557
L_6558:
	ld a,b			;6558
	ld (0e29ah),a		;6559
	ret			;655c

; ----------------------------------------------------------------------
; DATOS listas_por_fase: Ocho punteros; 0x6521 indexa con (0xE062) (con sus
;   punteros recolocados)
;   0x655d..0x656d  (16 bytes)
DATA_listas_por_fase:
	defb 06dh,065h,077h,065h,081h,065h,08bh,065h,095h,065h,09fh,065h,0adh,065h,0bbh,065h	; 655d  mewe.e.e.e.e.e.e

; ----------------------------------------------------------------------
; DATOS listas_de_0x652D: Los ocho tramos que apunta la tabla de arriba;
;   0x652D los recorre hasta un 0xFF
;   0x656d..0x65c9  (92 bytes)
DATA_listas_de_0x652D:
	defb 08ch,098h,024h,030h,0b6h,03ch,0c8h,0d4h,060h,0ffh	; 656d  ..$0.<..`.
	defb 08ch,098h,024h,030h,0b6h,03ch,0c8h,0d4h,060h,0ffh	; 6577  ..$0.<..`.
	defb 08ch,098h,024h,030h,0b6h,03ch,0c8h,0d4h,060h,0ffh	; 6581  ..$0.<..`.
	defb 08ch,098h,024h,030h,0b6h,03ch,0c8h,0d4h,060h,0ffh	; 658b  ..$0.<..`.
	defb 08ch,098h,024h,030h,0b6h,03ch,0c8h,0d4h,060h,0ffh	; 6595  ..$0.<..`.
	defb 08ch,092h,018h,0a4h,02ah,0b0h,036h,0c2h,048h,0ceh	; 659f  ....*.6.H.
	defb 054h,0dah,060h,0ffh,08ch,092h,018h,0a4h,02ah,0b0h	; 65a9  T.`.....*.
	defb 036h,0c2h,048h,0ceh,054h,0dah,060h,0ffh,08ch,092h	; 65b3  6.H.T.`...
	defb 018h,0a4h,02ah,0b0h,036h,0c2h,048h,0ceh,054h,0dah	; 65bd  ..*.6.H.T.
	defb 060h,0ffh	; 65c7

; ======================================================================
; CODIGO 0x65c9..0x6626  (93 bytes)
; ======================================================================


mueve_el_objeto:
	ld a,(0e600h)		;65c9
	cp 002h		;65cc   ; muriendose no se coge nada
	jr nc,L_65D6		;65ce
	call toca_el_objeto_al_muneco		;65d0   ; mira si el muneco lo toca
	jp nc,coge_el_objeto		;65d3   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
L_65D6:
	ld hl,0e290h		;65d6
	ld a,(hl)			;65d9
	cp 002h		;65da   ; con el 2 esta cogido y se anima
	jr nz,L_65FE		;65dc
	inc l			;65de
	ld a,(hl)			;65df
	and a			;65e0
	ld bc,00803h		;65e1   ; el primero da tres fotogramas y el segundo uno
	jr z,L_65E9		;65e4
	ld bc,00701h		;65e6
L_65E9:
	ld l,09dh		;65e9
	inc (hl)			;65eb   ; el fotograma que toca
	ld a,(hl)			;65ec
	cp b			;65ed
	jr c,L_65F2		;65ee
	xor a			;65f0
	ld (hl),a			;65f1
L_65F2:
	ld d,a			;65f2
	dec l			;65f3
	ld a,(hl)			;65f4   ; hasta el tope de su fotograma
	cp c			;65f5
	jr nc,L_65FE		;65f6
	ld a,d			;65f8
	srl a		;65f9
	srl a		;65fb
	ld (hl),a			;65fd
L_65FE:
	ld hl,0e290h		;65fe
	ld (hl),001h		;6601
	call mueve_el_objeto_por_su_angulo		;6603   ; su recorrido
	ld hl,(0e292h)		;6606   ; y el paso de este cuadro
	ld bc,(0e296h)		;6609
	add hl,bc			;660d
	ld (0e292h),hl		;660e
	ld a,(0e293h)		;6611
	cp 0a8h		;6614   ; entre la fila 0xA8 y la 0xD8 se queda; fuera de ahi, se borra
	ret c			;6616
	cp 0d8h		;6617
	ret nc			;6619
borra_el_objeto:
	ld hl,06626h		;661a   ; los dieciseis bytes de 0x6626, que lo dejan aparcado
	ld de,0e290h		;661d
	ld bc,00010h		;6620
	ldir		;6623
	ret			;6625

; ----------------------------------------------------------------------
; DATOS dieciseis_bytes_de_0x661A: Los dieciseis bytes con los que 0x661A deja
;   el objeto aparcado en la fila 0xE0
;   0x6626..0x6636  (16 bytes)
DATA_dieciseis_bytes_de_0x661A:
	defb 000h,000h,000h,0e0h,000h,000h,09fh,000h,000h,000h,000h,040h,000h,000h,000h,001h	; 6626  ...........@....

; ======================================================================
; CODIGO 0x6636..0x66c2  (140 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; PINTAR EL OBJETO. Dos sprites, uno encima del otro, en 0xE378 y 0xE37C.
; ----------------------------------------------------------------------
pinta_el_objeto:
	ld hl,0e290h		;6636
	ld a,(hl)			;6639
	and a			;663a   ; sin objeto, los dos aparcados en la fila 0xE0
	ld de,0e37ch		;663b
	jr nz,L_6647		;663e
	ld a,0e0h		;6640
	ld (de),a			;6642
	ld (0e378h),a		;6643
	ret			;6646
L_6647:
	ld hl,0e291h		;6647
	ld a,(hl)			;664a
	and a			;664b
	push af			;664c
	inc l			;664d
	inc l			;664e
	ldi		;664f   ; la fila y la columna, copiadas del bloque del objeto
	inc l			;6651
	ldi		;6652
	ex de,hl			;6654
	ld (hl),094h		;6655   ; patron 0x94 y color 1
	inc l			;6657
	ld (hl),001h		;6658
	pop af			;665a
	jr z,L_6668		;665b
	ld de,066c6h		;665d   ; y si es el segundo objeto, el color sale de la tabla de 0x66C6
	ld a,(0e29dh)		;6660   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call suma_a_a_de		;6663
	ld a,(de)			;6666
	ld (hl),a			;6667
L_6668:
	ld de,0e378h		;6668
	ld hl,0e291h		;666b
	ld a,(hl)			;666e
	inc l			;666f
	inc l			;6670
	and a			;6671
	jr nz,L_66A2		;6672
	ld b,(hl)			;6674   ; la fila y la columna del objeto
	inc l			;6675
	inc l			;6676
	ld c,(hl)			;6677
	ld a,(0e29dh)		;6678
	ld hl,067b0h		;667b   ; la tabla de fotogramas de 0x67B0
	call suma_a_a_hl		;667e   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(0e609h)		;6681   ; y (0xE609) alterna entre dos
	and 0feh		;6684
	cp (hl)			;6686
	ld a,(hl)			;6687
	jr nz,L_668B		;6688
	inc a			;668a
L_668B:
	ld hl,066cdh		;668b   ; los dos sprites del fotograma, de la tabla de 0x66CD
	push de			;668e   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call palabra_de_tabla_en_hl		;668f
	pop de			;6692
	ld a,(hl)			;6693
	add a,b			;6694   ; con el desplazamiento de cada uno
	ld (de),a			;6695
	inc hl			;6696
	inc e			;6697
	ld a,(hl)			;6698
	add a,c			;6699
	ld (de),a			;669a
	inc hl			;669b
	inc e			;669c
	ldi		;669d
	ex de,hl			;669f
	jr L_66B2		;66a0
L_66A2:
	ld a,(hl)			;66a2   ; y con el objeto quieto, un ajuste fijo de 3 y 5
	add a,003h		;66a3
	ld (de),a			;66a5
	inc l			;66a6
	inc l			;66a7
	inc e			;66a8
	ld a,(hl)			;66a9
	add a,005h		;66aa
	ld (de),a			;66ac
	inc e			;66ad
	ex de,hl			;66ae
	ld (hl),038h		;66af   ; patron 0x38
	inc l			;66b1
L_66B2:
	ld a,(0e003h)		;66b2   ; y el color, que da vueltas cada cuatro cuadros
	rra			;66b5
	rra			;66b6
	and 003h		;66b7
	ld de,066c2h		;66b9
	call suma_a_a_de		;66bc   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(de)			;66bf
	ld (hl),a			;66c0
	ret			;66c1

; ----------------------------------------------------------------------
; DATOS tablas_de_0x665D: Tres tramos, que leen 0x665D, 0x668B y 0x66B9
;   0x66c2..0x66fa  (56 bytes)
DATA_tablas_de_0x665D:
	defb 00fh,001h,00fh,004h,001h,001h,001h,005h	; 66c2  ........
	defb 007h,00fh,006h,0e5h,066h,0e5h,066h,0e8h	; 66ca  ....f.f.
	defb 066h,0e8h,066h,0ebh,066h,0eeh,066h,0f1h	; 66d2  f.f.f.f.
	defb 066h,0f1h,066h,0f4h,066h,0f4h,066h,0f7h	; 66da  f.f.f.f.
	defb 066h,0f7h,066h,000h,000h,094h,001h,002h	; 66e2  f.f.....
	defb 010h,000h,005h,018h,001h,001h,040h,003h	; 66ea  ......@.
	defb 006h,01ch,000h,000h,034h,001h,004h,014h	; 66f2  ....4...

; ======================================================================
; CODIGO 0x66fa..0x67b0  (182 bytes)
; ======================================================================


toca_el_objeto_al_muneco:
	ld hl,0e293h		;66fa
	ld a,(hl)			;66fd
	inc l			;66fe
	inc l			;66ff
	ld h,(hl)			;6700
	ld l,a			;6701
	ld bc,01010h		;6702   ; la caja del objeto, 16 por 16
	ld a,(0e602h)		;6705   ; contra la posicion del muneco
	ld (0e0d0h),a		;6708
	ld a,(0e604h)		;670b
	ld (0e0d1h),a		;670e
	ld de,00e0eh		;6711
	jp se_cruzan_las_cajas		;6714
mira_si_el_disparo_toca_al_objeto:
	ld a,(0e290h)		;6717
	dec a			;671a   ; solo si esta suelto
	ret nz			;671b
	push ix		;671c
	pop hl			;671e
	inc l			;671f
	inc l			;6720
	call caja_de_lo_apuntado_por_hl		;6721   ; la caja del disparo
	ld hl,0e293h		;6724
	ld a,(hl)			;6727
	inc l			;6728
	inc l			;6729
	ld h,(hl)			;672a
	ld l,a			;672b
	ld bc,01010h		;672c
	call se_cruzan_las_cajas		;672f
	ret c			;6732   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,00eh		;6733   ; suena el toque
	call 0c86bh		;6735
	set 7,(ix+000h)		;6738   ; el disparo se apaga
	ld a,002h		;673c
	ld (0e290h),a		;673e   ; y el objeto pasa al estado 2: cogido
	ret			;6741

; ----------------------------------------------------------------------
; COGER EL OBJETO. Suma los puntos, aplica lo que sea y deja el remate
; en la pila para que al volver se borre.
; ----------------------------------------------------------------------
coge_el_objeto:
	ld hl,0661ah		;6742   ; se empuja el borrado, que es por donde se sale
	push hl			;6745
	ld hl,0e291h		;6746
	ld a,(hl)			;6749
	and a			;674a
	ld hl,067b0h		;674b   ; la tabla de valores del primer objeto...
	jr z,L_6753		;674e   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld hl,067b8h		;6750   ; ...o la del segundo
L_6753:
	ld a,(0e29dh)		;6753
	call suma_a_a_hl		;6756
	ld a,(hl)			;6759
	and a			;675a
	push af			;675b
	ld de,00200h		;675c   ; el que no vale nada da 0x0200 puntos y el otro 0x1000
	jr nz,L_6764		;675f
	ld de,01000h		;6761
L_6764:
	call suma_puntos_bc		;6764
	pop af			;6767   ; el premio que ha salido
	ld b,a			;6768
	jr z,L_67AB		;6769
	ld a,0a5h		;676b   ; su sonido
	call 0c828h		;676d   ; DISCO: al gancho (suena) en vez de `call pide_pieza_si_la_escena_lo_permite`
	ld a,001h		;6770
	ld (0e667h),a		;6772   ; y el aviso de que hay que cambiar de musica
	ld a,(0e291h)		;6775
	or a			;6778
	jr nz,L_6787		;6779
	ld hl,0e609h		;677b   ; el objeto que no vale nada solo cambia el arma de (0xE609)
	ld a,(hl)			;677e
	and 0feh		;677f
	cp b			;6781
	jr nz,L_6785		;6782
	inc b			;6784
L_6785:
	ld (hl),b			;6785
	ret			;6786
L_6787:
	ld a,b			;6787   ; y los que valen: el 1 sube el nivel de arma
	dec a			;6788
	jr z,L_67A0		;6789
	ld (0e60ch),a		;678b   ; el 2 pone (0xE60C)
	dec a			;678e
	jr z,L_679A		;678f
	dec hl			;6791
	ld bc,04514h		;6792   ; y los demas, 0x14 y 0x45 en la municion
	ld (0e60dh),bc		;6795
	ret			;6799
L_679A:
	ld a,01eh		;679a   ; el 3 da 0x1E de otra cosa
	ld (0e60fh),a		;679c
	ret			;679f
L_67A0:
	ld hl,0e60ah		;67a0   ; el 4 sube (0xE60A), topado en 4
	inc (hl)			;67a3
	ld a,(hl)			;67a4
	cp 005h		;67a5
	ret c			;67a7
	ld (hl),004h		;67a8
	ret			;67aa
L_67AB:
	ld a,012h		;67ab   ; y suena el toque
	jp 0c86bh		;67ad   ; DISCO: al gancho (suena_2) en vez de `jp pide_pieza`

; ----------------------------------------------------------------------
; DATOS tabla_de_0x667B: La leen 0x667B, 0x674B y 0x67D9 del cartucho
;   0x67b0..0x67bf  (15 bytes)
DATA_tabla_de_0x667B:
	defb 000h,000h,000h,002h,008h,006h,004h,00ah,000h,000h,000h,001h,002h,003h,004h	; 67b0  ...............

; ======================================================================
; CODIGO 0x67bf..0x6880  (193 bytes)
; ======================================================================


mueve_el_objeto_por_su_angulo:
	ld hl,0e29ch		;67bf   ; el angulo del objeto, mas su paso
	ld a,(hl)			;67c2
	dec l			;67c3
	add a,(hl)			;67c4
	ld (hl),a			;67c5
	call seno_y_coseno		;67c6   ; seno y coseno de ese angulo
	ld h,d			;67c9
	ld l,e			;67ca
	add hl,hl			;67cb   ; por ocho
	add hl,hl			;67cc
	add hl,hl			;67cd
	add hl,hl			;67ce
	add hl,hl			;67cf
	ld a,(0e29ah)		;67d0   ; mas el centro
	add a,h			;67d3
	ld h,a			;67d4
	ld (0e294h),hl		;67d5   ; y el paso queda en (0xE294)
	ret			;67d8

; ----------------------------------------------------------------------
; UN OBJETO DE LA LISTA DE 0xE4F0: los interrogantes, los bloques grises,
; los puentes, los carteles EXIT y los pasadizos. Ocho ranuras de 0x10
; bytes: son los que la fase siembra por filas (0x6A6F), no los bichos de
; los generadores. (ix+0) es el tipo: a cero espera a que llegue su fila;
; con el bit 5 nace visible y sin el esta ESCONDIDO hasta el primer
; disparo, que es cuando (ix+1) deja de ser cero y se pinta el
; interrogante de 0x6EB7; con el bit 7 ya esta roto y se reparte por sus
; tres bits bajos lo que suelta (0x6909 del cartucho). Los tipos 0x17 en adelante nacen
; ya rotos con el 7: son los pasadizos.
; ----------------------------------------------------------------------
haz_un_objeto_de_la_lista:
	ld a,b			;67d9   ; el numero de ranura, que hace falta luego
	ld (0e665h),a		;67da
	ld a,(ix+000h)		;67dd
	bit 7,a		;67e0   ; con el bit 7 puesto esta muriendose
	jr nz,objeto_roto		;67e2
	or a			;67e4   ; a cero, todavia no ha salido
	jr nz,L_67FA		;67e5
	ld iy,(0e570h)		;67e7   ; el siguiente de la lista de la fase
	ld a,(0e091h)		;67eb
	cp (iy+001h)		;67ee   ; sale cuando el tramo llega a su fila
	ret nz			;67f1
	call monta_un_objeto		;67f2   ; se monta
	ld (0e570h),iy		;67f5   ; y la lista avanza
	ret			;67f9
L_67FA:
	ld a,(ix+001h)		;67fa   ; su recorrido, el de 0x6EB7
	or a			;67fd
	ld de,06eb7h		;67fe
	call nz,borra_lo_que_dejo		;6801   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(ix+002h)		;6804
	cp 0b0h		;6807   ; por debajo de la fila 0xB0 no se le puede dar
	jp nc,apaga_la_ranura		;6809
	ld hl,0e620h		;680c   ; las tres ranuras de disparo
	ld b,003h		;680f
L_6811:
	bit 7,(hl)		;6811   ; saltando las vacias
	jr nz,L_682C		;6813
	push hl			;6815
	push bc			;6816
	inc l			;6817
	inc l			;6818
	call caja_de_lo_apuntado_por_hl		;6819   ; la caja del disparo
	ld l,(ix+002h)		;681c
	ld h,(ix+003h)		;681f
	ld bc,00808h		;6822   ; contra la del bicho, ocho por ocho
	call se_cruzan_las_cajas		;6825
	pop bc			;6828
	pop hl			;6829
	jr nc,L_6833		;682a
L_682C:
	ld de,00010h		;682c
	add hl,de			;682f
	djnz L_6811		;6830
	ret			;6832
L_6833:
	set 7,(hl)		;6833   ; tocado: el disparo se apaga
	ld a,00fh		;6835   ; y suena
	call 0c86bh		;6837   ; DISCO: al gancho (suena_2) en vez de `call pide_pieza`
	inc (ix+001h)		;683a   ; un impacto mas
	ld a,(ix+001h)		;683d
	cp (ix+008h)		;6840   ; hasta los que aguanta (ix+8)
	ret c			;6843
	set 7,(ix+000h)		;6844   ; y entonces se muere
	ld a,010h		;6848   ; con su sonido
	jp 0c86bh		;684a   ; DISCO: al gancho (suena_2) en vez de `jp pide_pieza`
objeto_roto:
	ld h,a			;684d
	and 007h		;684e   ; los tres bits bajos dicen que premio deja
	cp 004h		;6850
	jr nc,L_6874		;6852
	ld de,06e9bh		;6854   ; el pergamino que deja: amarillo, cian, azul o rojo, de 0x6E9B en adelante
	add a,a			;6857   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	add a,a			;6858
	call suma_a_a_de		;6859
	bit 6,h		;685c
	jr z,L_6863		;685e
	ld de,06eb3h		;6860   ; o el bloque blanco de 0x6EB3 si ya se recogio (bit 6)
L_6863:
	call borra_lo_que_dejo		;6863
	bit 6,(ix+000h)		;6866   ; con el bit 6 ya se conto
	ret nz			;686a
	call L_69DE		;686b   ; mira si toca al muneco
	ret c			;686e
	ld a,012h		;686f
	call 0c86bh		;6871
L_6874:
	set 6,(ix+000h)		;6874   ; marcado, para no contarlo dos veces
	ld a,(ix+000h)		;6878
	and 007h		;687b
	call reparte_por_tabla		;687d   ; y se reparte por lo que deje

; ----------------------------------------------------------------------
; DATOS tabla_de_reparto_6909: 8 entradas; tras el `call 406Ch` de 0x687D;
;   sigue en 0x4273
;   0x6880..0x6890  (16 bytes)
DATA_tabla_de_reparto_6909:
	defb 073h,042h,090h,068h,096h,068h,0c5h,068h,0fah,068h,001h,069h,033h,069h,04ch,069h	; 6880  sB.h.h.h.h.i3iLi	DISCO: datos distintos del cartucho (datos tabla_de_reparto_6909) (desde 0x6882, 10 bytes)

; ======================================================================
; CODIGO 0x6890..0x69f6  (358 bytes)
; ======================================================================


deja_500_puntos:
	ld de,00500h		;6890   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	jp suma_puntos_bc		;6893
mata_a_todos:
	ld a,056h		;6896   ; suena la bomba
	call 0c828h		;6898
L_689B:
	push ix		;689b   ; los siete enemigos de 0xE100
	ld ix,0e100h		;689d
	ld b,007h		;68a1
L_68A3:
	push bc			;68a3
	ld a,(ix+001h)		;68a4
	and 00fh		;68a7
	ld hl,07521h		;68a9   ; el tope de cada uno, de la tabla de 0x7521
	call suma_a_a_hl		;68ac   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(ix+000h)		;68af
	and a			;68b2
	jr z,L_68B9		;68b3
	cp (hl)			;68b5   ; los que estan por debajo del tope, mueren
	call c,mata_a_este_enemigo_del_jefe		;68b6
L_68B9:
	pop bc			;68b9
	ld de,00020h		;68ba   ; la ranura siguiente
	add ix,de		;68bd
	djnz L_68A3		;68bf
	pop ix		;68c1
	jr L_68EB		;68c3
congela_a_todos:
	ld a,03dh		;68c5   ; su sonido
	call 0c828h		;68c7   ; DISCO: al gancho (suena) en vez de `call pide_pieza_si_la_escena_lo_permite`
	ld hl,0e665h		;68ca
	ld a,008h		;68cd   ; el reloj de la congelacion
	sub (hl)			;68cf
	dec hl			;68d0
	ld (hl),a			;68d1
	dec hl			;68d2
	ld a,001h		;68d3
	ld (0e668h),a		;68d5   ; y el aviso de que hay que cambiar de musica
	ld (ix+004h),a		;68d8
	ld (hl),a			;68db
	ld hl,01000h		;68dc
	ld (ix+005h),l		;68df
	ld (ix+006h),h		;68e2
	ld a,(0e090h)		;68e5
	ld (ix+007h),a		;68e8
L_68EB:
	ld hl,0e200h		;68eb   ; y borra los ocho enemigos de 0xE200
	ld b,008h		;68ee
L_68F0:
	ld (hl),000h		;68f0
	ld a,010h		;68f2
	call suma_a_a_hl		;68f4
	djnz L_68F0		;68f7   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ret			;68f9
deja_el_bloque_gris:
	ld de,06eabh		;68fa
	call borra_lo_que_dejo		;68fd
	ret			;6900
el_cartel_exit:
	ld de,06eafh		;6901   ; su dibujo
	call borra_lo_que_dejo		;6904
	call L_69DE		;6907   ; si el muneco lo toca
	ret c			;690a
	ld hl,06a03h		;690b   ; la tabla de 0x6A03, seis parejas
	ld b,006h		;690e
L_6910:
	ld a,(ix+009h)		;6910   ; busca el que casa con (ix+9)
	cp (hl)			;6913
	inc hl			;6914
	jr z,L_691B		;6915
	inc hl			;6917
	djnz L_6910		;6918
	ret			;691a
L_691B:
	ld b,(hl)			;691b   ; y salta esas fases: se le suman a (0xE061) en BCD y a (0xE062) tal cual
	ld hl,0e061h		;691c
	ld a,(hl)			;691f
	add a,b			;6920
	daa			;6921
	ld (hl),a			;6922
	inc hl			;6923
	ld a,(hl)			;6924
	add a,b			;6925
	ld (hl),a			;6926
	ld a,001h		;6927
	ld (0e00dh),a		;6929   ; (0xE00D) avisa a la escena de que hay salto de fase
	ld a,0b1h		;692c   ; y su sonido
	call 0c828h		;692e   ; DISCO: al gancho (suena) en vez de `call pide_pieza_si_la_escena_lo_permite`
L_6931:
	jr apaga_la_ranura		;6931
deja_un_puente:
	ld l,(ix+002h)		;6933
	ld a,l			;6936
	add a,010h		;6937   ; por debajo de la fila 0xD0 no se pinta
	cp 0d0h		;6939
	jr nc,L_6931		;693b
	ld h,(ix+003h)		;693d
	ld de,0f7f0h		;6940
	add hl,de			;6943
	ld de,09a13h		;6944   ; el puente de 0x9A13, cuatro por cuatro casillas, dos filas arriba y una columna a la izquierda
	ld bc,00404h		;6947
	jr L_6989		;694a
el_pasadizo_lateral:
	ld a,(ix+002h)		;694c
	cp 0b0h		;694f   ; por debajo de 0xB0 no se puede tocar
	jr nc,apaga_la_ranura		;6951
	ld a,(ix+008h)		;6953
	and 0f0h		;6956   ; el nibble alto de (ix+8) por dos: el ALTO de la franja, 32, 64 o 96; el ancho son 8
	add a,a			;6958
	ld b,a			;6959
	ld c,008h		;695a
	call L_69E8		;695c   ; mira si el muneco esta dentro
	ret c			;695f
	ld a,(0e009h)		;6960
	bit 0,(ix+008h)		;6963   ; el bit 0 dice si hace falta izquierda o derecha
	jr z,L_696E		;6967
	bit 3,a		;6969
	ret z			;696b
	jr L_6971		;696c
L_696E:
	bit 2,a		;696e
	ret z			;6970
L_6971:
	ld hl,0e604h		;6971   ; y la x del muneco (0xE604) pasa al otro borde: sale por el otro lado de la pantalla
	ld a,(hl)			;6974
	neg		;6975
	sub 010h		;6977
	ld (hl),a			;6979
	ret			;697a
borra_lo_que_dejo:
	ld l,(ix+002h)		;697b
	ld h,(ix+003h)		;697e
	ld bc,00202h		;6981   ; dos por dos casillas
	ld a,l			;6984
	cp 0b0h		;6985   ; por debajo de 0xB0 no se toca la pantalla
	jr nc,L_698C		;6987
L_6989:
	jp pinta_un_bloque_de_casillas		;6989
L_698C:
	pop hl			;698c
apaga_la_ranura:
	xor a			;698d
	ld (ix+000h),a		;698e
	ld (ix+001h),a		;6991
	ret			;6994

; ----------------------------------------------------------------------
; MONTAR UN OBJETO DE LA LISTA. Los registros de la fase son de tres
; bytes: tipo, fila y x. Nace en la fila 0 de la pantalla cuando (0xE091)
; iguala su fila, y baja con el decorado (bit 4, 0x6405). El tipo trae en
; los cuatro bits bajos el indice de la tabla de 0x69F6, que da cuantos
; disparos aguanta, uno mas si nace visible.
; ----------------------------------------------------------------------
monta_un_objeto:
	ld a,(iy+000h)		;6995
	ld c,a			;6998
	cp 015h		;6999   ; el tipo 0x15 solo sale a partir de la fase que diga (0xE006)
	jr nz,L_69A6		;699b
	ld a,(0e006h)		;699d
	ld hl,0e061h		;69a0
	cp (hl)			;69a3
	jr c,L_69D8		;69a4
L_69A6:
	ld a,c			;69a6
	and 01fh		;69a7
	cp 017h		;69a9   ; de 0x17 arriba se cambia por 0x97
	jr c,L_69AF		;69ab
	ld a,097h		;69ad
L_69AF:
	ld (ix+000h),a		;69af
	ld (ix+002h),000h		;69b2
	ld a,(iy+002h)		;69b6   ; la columna
	ld (ix+003h),a		;69b9
	ld a,c			;69bc
	and 00fh		;69bd
	ld hl,069f6h		;69bf   ; y los impactos que aguanta, de la tabla de 0x69F6
	call suma_a_a_hl		;69c2   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(hl)			;69c5
	bit 5,c		;69c6
	jr z,L_69CF		;69c8
	ld (ix+001h),001h		;69ca
	inc a			;69ce
L_69CF:
	ld (ix+008h),a		;69cf
	ld a,(iy+001h)		;69d2
	ld (ix+009h),a		;69d5
L_69D8:
	ld de,00003h		;69d8
	add iy,de		;69db
	ret			;69dd
L_69DE:
	ld a,(0e600h)		;69de
	cp 002h		;69e1
	jr nc,L_69F4		;69e3
	ld bc,00808h		;69e5
L_69E8:
	call caja_del_muneco		;69e8
	ld l,(ix+002h)		;69eb
	ld h,(ix+003h)		;69ee
	jp se_cruzan_las_cajas		;69f1
L_69F4:
	scf			;69f4
	ret			;69f5

; ----------------------------------------------------------------------
; DATOS disparos_que_aguanta_cada_tipo: Quince valores; 0x69BF la indexa con
;   los cuatro bits bajos del tipo y el resultado va a (ix+8). Los dos ultimos
;   (13 y 14, que ningun registro usa) son a la vez la primera pareja de la
;   tabla de saltos de 0x6A03
;   0x69f6..0x6a05  (15 bytes)
DATA_disparos_que_aguanta_cada_tipo:
	defb 00fh,005h,00ah,00ah,004h,01eh,005h,010h,011h,020h,021h,030h,031h,050h,000h	; 69f6  ......... !01P.

; ----------------------------------------------------------------------
; DATOS saltos_del_cartel_exit: Las otras cinco parejas [fila][fases de mas]
;   de la tabla de 0x6A03, que 0x6994 del cartucho recorre para saber cuantas
;   fases salta cada EXIT: las seis filas son las de los seis registros de
;   tipo 0x15
;   0x6a05..0x6a0f  (10 bytes)
DATA_saltos_del_cartel_exit:
	defb 088h,001h,070h,000h,0bch,001h,086h,001h,03eh,001h	; 6a05  ..p.....>.

; ----------------------------------------------------------------------
; DATOS objetos_por_fase: Ocho entradas de doce bytes -0x55A3 del cartucho
;   indexa con (0xE062)*12-: una palabra con la base de los objetos de esa
;   fase y diez bytes, uno por tramo, con el indice del primero de cada uno
;   (con sus punteros recolocados)
;   0x6a0f..0x6a6f  (96 bytes)
DATA_objetos_por_fase:
	defb 06fh,06ah,000h,003h,009h,010h,013h,016h,01bh,021h,024h,000h,0dbh,06ah,000h,004h	; 6a0f  oj.......!$..j..
	defb 00ah,00fh,014h,018h,01ch,023h,02ah,000h,059h,06bh,000h,003h,007h,00eh,014h,01bh	; 6a1f  .....#*.Yk......
	defb 022h,027h,02ah,000h,0d7h,06bh,000h,004h,00ah,010h,016h,01dh,021h,027h,02eh,000h	; 6a2f  "'*..k......!'..
	defb 061h,06ch,000h,006h,00ch,012h,01ah,01fh,025h,02dh,034h,000h,0fdh,06ch,000h,006h	; 6a3f  al......%-4..l..
	defb 00ch,012h,01ah,020h,027h,02ch,030h,032h,093h,06dh,000h,005h,00bh,011h,018h,01ch	; 6a4f  ... ',02.m......
	defb 022h,026h,02ch,02dh,01ah,06eh,000h,003h,009h,010h,017h,01ch,020h,026h,02bh,000h	; 6a5f  "&,-.n...... &+.

; ----------------------------------------------------------------------
; DATOS objetos_de_la_fase: 356 registros de tres bytes -tipo, fila, x-,
;   agrupados por fase (36, 42, 42, 46, 52, 50, 45 y 43); los ultimos 32 bytes
;   (0x6E9B) son los ocho dibujos de 2x2 que pintan: los cuatro pergaminos, el
;   bloque gris, el cartel EXIT, el bloque blanco y el interrogante. 0x6995
;   los lee: el tipo da (ix+0) y, por la tabla de 0x69F6, (ix+8). La fila es
;   la de (0xE091) a la que nace, y en el mapa cae en la 220 - fila (medido,
;   tools/objetos.py)
;   0x6a6f..0x6ebb  (1100 bytes)
DATA_objetos_de_la_fase:
	defb 031h,004h,044h	; 6a6f
	defb 031h,00eh,094h	; 6a72
	defb 031h,010h,094h	; 6a75
	defb 012h,018h,0e4h	; 6a78
	defb 032h,020h,074h	; 6a7b
	defb 011h,020h,0c4h	; 6a7e
	defb 011h,024h,0c4h	; 6a81
	defb 031h,028h,034h	; 6a84
	defb 011h,028h,0c4h	; 6a87
	defb 09bh,030h,001h	; 6a8a
	defb 09ch,030h,0f8h	; 6a8d
	defb 031h,038h,054h	; 6a90
	defb 031h,03ch,054h	; 6a93
	defb 011h,040h,054h	; 6a96
	defb 033h,042h,0b4h	; 6a99
	defb 011h,044h,054h	; 6a9c
	defb 015h,050h,014h	; 6a9f
	defb 031h,056h,0d4h	; 6aa2
	defb 013h,05eh,064h	; 6aa5
	defb 010h,06ch,0e4h	; 6aa8
	defb 031h,072h,054h	; 6aab
	defb 031h,072h,0b4h	; 6aae
	defb 031h,086h,034h	; 6ab1
	defb 097h,088h,001h	; 6ab4
	defb 098h,088h,0f8h	; 6ab7
	defb 015h,088h,0e4h	; 6aba
	defb 032h,08ah,064h	; 6abd
	defb 097h,090h,001h	; 6ac0
	defb 098h,090h,0f8h	; 6ac3
	defb 011h,098h,084h	; 6ac6
	defb 011h,09eh,084h	; 6ac9
	defb 013h,09eh,0d4h	; 6acc
	defb 031h,0a4h,084h	; 6acf
	defb 012h,0ach,034h	; 6ad2
	defb 09bh,0bch,001h	; 6ad5
	defb 09ch,0bch,0f8h	; 6ad8
	defb 011h,008h,0a4h	; 6adb
	defb 012h,00ah,034h	; 6ade
	defb 011h,00eh,0a4h	; 6ae1
	defb 011h,014h,0a4h	; 6ae4
	defb 034h,020h,074h	; 6ae7
	defb 034h,020h,084h	; 6aea
	defb 034h,020h,094h	; 6aed
	defb 034h,020h,0a4h	; 6af0
	defb 097h,028h,001h	; 6af3
	defb 098h,028h,0f8h	; 6af6
	defb 031h,038h,0a4h	; 6af9
	defb 011h,03ah,094h	; 6afc
	defb 031h,03ch,084h	; 6aff
	defb 011h,03eh,074h	; 6b02
	defb 013h,044h,0b4h	; 6b05
	defb 031h,04eh,054h	; 6b08
	defb 031h,050h,074h	; 6b0b
	defb 031h,052h,094h	; 6b0e
	defb 031h,054h,0b4h	; 6b11
	defb 012h,05ah,044h	; 6b14
	defb 011h,06ah,064h	; 6b17
	defb 011h,070h,064h	; 6b1a
	defb 015h,070h,0e4h	; 6b1d
	defb 011h,076h,064h	; 6b20
	defb 014h,07ah,094h	; 6b23
	defb 031h,084h,044h	; 6b26
	defb 033h,088h,0c4h	; 6b29
	defb 011h,08ch,094h	; 6b2c
	defb 012h,092h,034h	; 6b2f
	defb 097h,094h,001h	; 6b32
	defb 098h,094h,0f8h	; 6b35
	defb 011h,09ch,054h	; 6b38
	defb 031h,09ch,084h	; 6b3b
	defb 011h,09ch,0b4h	; 6b3e
	defb 014h,0a6h,064h	; 6b41
	defb 014h,0a8h,064h	; 6b44
	defb 031h,0b2h,044h	; 6b47
	defb 031h,0b2h,0b4h	; 6b4a
	defb 031h,0b6h,074h	; 6b4d
	defb 031h,0b6h,094h	; 6b50
	defb 015h,0bch,014h	; 6b53
	defb 014h,0beh,044h	; 6b56
	defb 031h,006h,034h	; 6b59
	defb 031h,00ah,054h	; 6b5c
	defb 031h,00eh,074h	; 6b5f
	defb 012h,024h,0b4h	; 6b62
	defb 036h,026h,06ch	; 6b65
	defb 033h,02ah,044h	; 6b68
	defb 031h,02ah,0d4h	; 6b6b
	defb 09bh,034h,001h	; 6b6e
	defb 09ch,034h,0f8h	; 6b71
	defb 031h,038h,0a4h	; 6b74
	defb 031h,03ch,084h	; 6b77
	defb 011h,040h,064h	; 6b7a
	defb 010h,042h,0d4h	; 6b7d
	defb 031h,044h,044h	; 6b80
	defb 031h,052h,044h	; 6b83
	defb 031h,052h,0b4h	; 6b86
	defb 011h,054h,064h	; 6b89
	defb 011h,054h,094h	; 6b8c
	defb 014h,05ah,044h	; 6b8f
	defb 014h,05ah,0b4h	; 6b92
	defb 016h,062h,04ch	; 6b95
	defb 011h,06ah,044h	; 6b98
	defb 011h,06ah,0c4h	; 6b9b
	defb 031h,072h,054h	; 6b9e
	defb 031h,072h,0a4h	; 6ba1
	defb 031h,074h,074h	; 6ba4
	defb 031h,074h,084h	; 6ba7
	defb 099h,080h,001h	; 6baa
	defb 09ah,080h,0f8h	; 6bad
	defb 015h,086h,014h	; 6bb0
	defb 011h,088h,0b4h	; 6bb3
	defb 031h,08ah,044h	; 6bb6
	defb 031h,08eh,044h	; 6bb9
	defb 013h,08eh,0f4h	; 6bbc
	defb 010h,09ch,014h	; 6bbf
	defb 012h,09ch,0e4h	; 6bc2
	defb 09bh,0a4h,001h	; 6bc5
	defb 09ch,0a4h,0f8h	; 6bc8
	defb 016h,0a6h,0cch	; 6bcb
	defb 034h,0aah,054h	; 6bce
	defb 011h,0b6h,044h	; 6bd1
	defb 011h,0b6h,064h	; 6bd4
	defb 031h,006h,054h	; 6bd7
	defb 031h,00ah,0d4h	; 6bda
	defb 031h,00ch,084h	; 6bdd
	defb 031h,016h,074h	; 6be0
	defb 011h,020h,084h	; 6be3
	defb 011h,022h,074h	; 6be6
	defb 011h,024h,084h	; 6be9
	defb 097h,028h,001h	; 6bec
	defb 098h,028h,0f8h	; 6bef
	defb 012h,02eh,0c4h	; 6bf2
	defb 032h,030h,014h	; 6bf5
	defb 031h,036h,044h	; 6bf8
	defb 034h,038h,0c4h	; 6bfb
	defb 016h,03ah,0ach	; 6bfe
	defb 013h,03eh,034h	; 6c01
	defb 015h,03eh,0e4h	; 6c04
	defb 014h,054h,044h	; 6c07
	defb 014h,054h,054h	; 6c0a
	defb 014h,054h,064h	; 6c0d
	defb 014h,054h,094h	; 6c10
	defb 014h,054h,0a4h	; 6c13
	defb 014h,054h,0b4h	; 6c16
	defb 011h,06ah,074h	; 6c19
	defb 011h,06ah,084h	; 6c1c
	defb 011h,06eh,074h	; 6c1f
	defb 011h,06eh,084h	; 6c22
	defb 016h,072h,04ch	; 6c25
	defb 011h,076h,074h	; 6c28
	defb 011h,076h,084h	; 6c2b
	defb 034h,082h,0c4h	; 6c2e
	defb 010h,084h,014h	; 6c31
	defb 016h,086h,0cch	; 6c34
	defb 034h,08ah,054h	; 6c37
	defb 031h,090h,0c4h	; 6c3a
	defb 016h,092h,04ch	; 6c3d
	defb 031h,096h,074h	; 6c40
	defb 013h,096h,0d4h	; 6c43
	defb 031h,09eh,044h	; 6c46
	defb 012h,0a2h,084h	; 6c49
	defb 099h,0b0h,001h	; 6c4c
	defb 09ah,0b0h,0f8h	; 6c4f
	defb 016h,0b2h,04ch	; 6c52
	defb 031h,0b6h,024h	; 6c55
	defb 031h,0b6h,0b4h	; 6c58
	defb 031h,0b8h,0c4h	; 6c5b
	defb 016h,0bah,0cch	; 6c5e
	defb 034h,002h,064h	; 6c61
	defb 031h,00ch,0d4h	; 6c64
	defb 013h,00eh,044h	; 6c67
	defb 031h,012h,024h	; 6c6a
	defb 031h,012h,094h	; 6c6d
	defb 012h,012h,0e4h	; 6c70
	defb 031h,018h,0d4h	; 6c73
	defb 031h,01eh,064h	; 6c76
	defb 031h,022h,064h	; 6c79
	defb 031h,026h,084h	; 6c7c
	defb 031h,02ah,084h	; 6c7f
	defb 013h,02eh,0b4h	; 6c82
	defb 031h,03ah,064h	; 6c85
	defb 011h,03ah,094h	; 6c88
	defb 031h,040h,074h	; 6c8b
	defb 011h,040h,084h	; 6c8e
	defb 09bh,040h,001h	; 6c91
	defb 09ch,040h,0f8h	; 6c94
	defb 012h,048h,074h	; 6c97
	defb 031h,048h,084h	; 6c9a
	defb 011h,054h,024h	; 6c9d
	defb 011h,056h,0c4h	; 6ca0
	defb 011h,058h,024h	; 6ca3
	defb 034h,05ah,074h	; 6ca6
	defb 011h,05ah,0c4h	; 6ca9
	defb 034h,05ch,084h	; 6cac
	defb 031h,06ah,084h	; 6caf
	defb 09bh,070h,001h	; 6cb2
	defb 09ch,070h,0f8h	; 6cb5
	defb 011h,072h,0d4h	; 6cb8
	defb 011h,076h,024h	; 6cbb
	defb 012h,078h,014h	; 6cbe
	defb 034h,07eh,054h	; 6cc1
	defb 034h,082h,074h	; 6cc4
	defb 034h,088h,084h	; 6cc7
	defb 013h,08ah,0d4h	; 6cca
	defb 010h,08eh,014h	; 6ccd
	defb 012h,096h,014h	; 6cd0
	defb 099h,098h,001h	; 6cd3
	defb 09ah,098h,0f8h	; 6cd6
	defb 031h,09ch,0a4h	; 6cd9
	defb 031h,09eh,0a4h	; 6cdc
	defb 031h,0a0h,0a4h	; 6cdf
	defb 014h,0a6h,074h	; 6ce2
	defb 014h,0a6h,084h	; 6ce5
	defb 013h,0aeh,0e4h	; 6ce8
	defb 012h,0aeh,0f4h	; 6ceb
	defb 031h,0b6h,044h	; 6cee
	defb 09bh,0bch,001h	; 6cf1
	defb 09ch,0bch,0f8h	; 6cf4
	defb 034h,0bch,074h	; 6cf7
	defb 031h,0beh,084h	; 6cfa
	defb 011h,004h,084h	; 6cfd
	defb 014h,008h,074h	; 6d00
	defb 016h,00ah,04ch	; 6d03
	defb 016h,00ah,0ach	; 6d06
	defb 011h,010h,034h	; 6d09
	defb 011h,012h,0c4h	; 6d0c
	defb 097h,018h,001h	; 6d0f
	defb 098h,018h,0f8h	; 6d12
	defb 012h,01ch,0a4h	; 6d15
	defb 011h,022h,044h	; 6d18
	defb 011h,026h,034h	; 6d1b
	defb 011h,028h,034h	; 6d1e
	defb 011h,032h,054h	; 6d21
	defb 013h,034h,064h	; 6d24
	defb 011h,036h,074h	; 6d27
	defb 011h,038h,084h	; 6d2a
	defb 014h,03ah,094h	; 6d2d
	defb 016h,042h,04ch	; 6d30
	defb 012h,048h,0e4h	; 6d33
	defb 014h,050h,064h	; 6d36
	defb 014h,050h,074h	; 6d39
	defb 014h,050h,084h	; 6d3c
	defb 014h,050h,094h	; 6d3f
	defb 013h,054h,024h	; 6d42
	defb 011h,05ch,074h	; 6d45
	defb 011h,05ch,0d4h	; 6d48
	defb 016h,062h,0cch	; 6d4b
	defb 011h,068h,034h	; 6d4e
	defb 011h,068h,074h	; 6d51
	defb 012h,06ah,094h	; 6d54
	defb 016h,06eh,06ch	; 6d57
	defb 010h,072h,0f4h	; 6d5a
	defb 011h,07eh,084h	; 6d5d
	defb 011h,082h,074h	; 6d60
	defb 011h,084h,0c4h	; 6d63
	defb 011h,086h,084h	; 6d66
	defb 011h,088h,0c4h	; 6d69
	defb 012h,08ah,074h	; 6d6c
	defb 014h,08eh,084h	; 6d6f
	defb 016h,096h,0ach	; 6d72
	defb 013h,09ah,014h	; 6d75
	defb 097h,09ch,001h	; 6d78
	defb 098h,09ch,0f8h	; 6d7b
	defb 016h,09eh,04ch	; 6d7e
	defb 014h,0b0h,024h	; 6d81
	defb 014h,0b0h,034h	; 6d84
	defb 016h,0b6h,0cch	; 6d87
	defb 014h,0beh,0c4h	; 6d8a
	defb 011h,0c0h,034h	; 6d8d
	defb 011h,0c0h,094h	; 6d90
	defb 011h,008h,084h	; 6d93
	defb 016h,00eh,04ch	; 6d96
	defb 097h,014h,001h	; 6d99
	defb 098h,014h,0f8h	; 6d9c
	defb 016h,016h,08ch	; 6d9f
	defb 012h,01ah,024h	; 6da2
	defb 011h,01ch,034h	; 6da5
	defb 012h,024h,0e4h	; 6da8
	defb 016h,026h,0ach	; 6dab
	defb 016h,02ah,0ach	; 6dae
	defb 014h,02eh,034h	; 6db1
	defb 011h,034h,084h	; 6db4
	defb 013h,036h,024h	; 6db7
	defb 011h,036h,084h	; 6dba
	defb 016h,03eh,0cch	; 6dbd
	defb 010h,042h,024h	; 6dc0
	defb 016h,046h,02ch	; 6dc3
	defb 011h,050h,094h	; 6dc6
	defb 014h,052h,094h	; 6dc9
	defb 09bh,054h,001h	; 6dcc
	defb 09ch,054h,0f8h	; 6dcf
	defb 016h,056h,0cch	; 6dd2
	defb 016h,05ah,0cch	; 6dd5
	defb 016h,05eh,0cch	; 6dd8
	defb 031h,066h,0a4h	; 6ddb
	defb 013h,068h,0b4h	; 6dde
	defb 016h,072h,04ch	; 6de1
	defb 016h,076h,04ch	; 6de4
	defb 09bh,084h,001h	; 6de7
	defb 09ch,084h,0f8h	; 6dea
	defb 016h,086h,04ch	; 6ded
	defb 016h,086h,0ach	; 6df0
	defb 016h,08eh,06ch	; 6df3
	defb 016h,08eh,08ch	; 6df6
	defb 011h,096h,0c4h	; 6df9
	defb 012h,098h,044h	; 6dfc
	defb 016h,09eh,08ch	; 6dff
	defb 016h,0a6h,06ch	; 6e02
	defb 016h,0aah,06ch	; 6e05
	defb 011h,0b0h,0c4h	; 6e08
	defb 097h,0b0h,001h	; 6e0b
	defb 098h,0b0h,0f8h	; 6e0e
	defb 016h,0b2h,0ach	; 6e11
	defb 010h,0b6h,064h	; 6e14
	defb 031h,0c0h,044h	; 6e17
	defb 011h,008h,0b4h	; 6e1a
	defb 011h,00eh,044h	; 6e1d
	defb 011h,00eh,094h	; 6e20
	defb 013h,018h,044h	; 6e23
	defb 012h,018h,0d4h	; 6e26
	defb 014h,020h,0b4h	; 6e29
	defb 014h,024h,054h	; 6e2c
	defb 011h,02ch,084h	; 6e2f
	defb 014h,02eh,084h	; 6e32
	defb 011h,036h,0a4h	; 6e35
	defb 011h,038h,054h	; 6e38
	defb 011h,03eh,0a4h	; 6e3b
	defb 012h,03eh,0c4h	; 6e3e
	defb 011h,040h,054h	; 6e41
	defb 011h,042h,0a4h	; 6e44
	defb 011h,044h,054h	; 6e47
	defb 012h,050h,0e4h	; 6e4a
	defb 014h,054h,084h	; 6e4d
	defb 011h,05ah,014h	; 6e50
	defb 013h,05ch,014h	; 6e53
	defb 011h,05ch,054h	; 6e56
	defb 014h,05ch,0a4h	; 6e59
	defb 011h,05eh,0a4h	; 6e5c
	defb 014h,06eh,044h	; 6e5f
	defb 011h,070h,064h	; 6e62
	defb 011h,070h,0c4h	; 6e65
	defb 014h,072h,074h	; 6e68
	defb 012h,074h,074h	; 6e6b
	defb 011h,080h,074h	; 6e6e
	defb 012h,082h,024h	; 6e71
	defb 011h,082h,074h	; 6e74
	defb 013h,086h,0c4h	; 6e77
	defb 012h,090h,014h	; 6e7a
	defb 014h,098h,054h	; 6e7d
	defb 011h,098h,084h	; 6e80
	defb 014h,09ch,054h	; 6e83
	defb 011h,0a0h,054h	; 6e86
	defb 014h,0a4h,0a4h	; 6e89
	defb 014h,0aeh,094h	; 6e8c
	defb 014h,0aeh,0a4h	; 6e8f
	defb 011h,0b4h,044h	; 6e92
	defb 011h,0b8h,0a4h	; 6e95
	defb 014h,0bch,064h	; 6e98
	defb 030h,02eh,031h	; 6e9b
	defb 02fh,034h,032h	; 6e9e
	defb 035h,033h,038h	; 6ea1
	defb 036h,039h,037h	; 6ea4
	defb 03ch,03ah,03dh	; 6ea7
	defb 03bh,04fh,04ch	; 6eaa
	defb 04dh,04eh,0a0h	; 6ead
	defb 0a1h,001h,001h	; 6eb0
	defb 028h,03eh,029h	; 6eb3
	defb 027h,02dh,02ch	; 6eb6
	defb 02bh,02ah	; 6eb9

; ======================================================================
; CODIGO 0x6ebb..0x6faa  (239 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ====================================================================
; UN TRUCO ESCONDIDO. Lo llama 0x4182 del cartucho, justo despues de `partida_nueva`,
; o sea UNA VEZ, al arrancar la partida. Pide que (0xE009) valga 0x2C en
; sus seis bits bajos -bits 2, 3 y 5: IZQUIERDA y DERECHA a la vez mas
; el segundo boton, que en un joystick no se puede hacer- y ademas una
; tecla. Con la matriz estandar del MSX -fila 3 = C D E F G H I J,
; fila 4 = K L M N O P Q R, fila 5 = S T U V W X Y Z- los bits que
; comprueba son la 'I', la 'N' y la 'Y'.
; Falta grabarlo en el emulador: esto es lectura del codigo.
; ====================================================================
; ----------------------------------------------------------------------
el_truco_del_arranque:
	ld a,(0e009h)		;6ebb   ; lo que hay pulsado
	and 03fh		;6ebe
	cp 02ch		;6ec0   ; 0x2C = izquierda + derecha + el segundo boton
	ret nz			;6ec2
	ld a,003h		;6ec3
	call 00141h		;6ec5   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix | fila 3 del teclado: C D E F G H I J
	cp 0bfh		;6ec8   ; el bit 6 a cero es la 'I'
	ld a,001h		;6eca
	call z,L_6EE2		;6ecc
	ld a,004h		;6ecf
	call 00141h		;6ed1   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix | fila 4: K L M N O P Q R
	cp 0f7h		;6ed4   ; el bit 3 a cero es la 'N'
	jr z,L_6EE6		;6ed6
	ld a,005h		;6ed8
	call 00141h		;6eda   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix | fila 5: S T U V W X Y Z
	cp 0bfh		;6edd   ; y el bit 6, la 'Y'
	ret nz			;6edf
	ld a,010h		;6ee0
L_6EE2:
	ld (0e069h),a		;6ee2   ; con la 'I' y con la 'Y' se toca el arma de (0xE069)
	ret			;6ee5
L_6EE6:
	ld a,026h		;6ee6   ; y con la 'N', 26 VIDAS de golpe
	ld (0e060h),a		;6ee8
	ret			;6eeb

; ----------------------------------------------------------------------
; EL GENERADOR DE OLEADAS. Cada dos cuadros baja el reloj de (0xE1E1);
; cuando llega a cero saca la entrada siguiente del guion de la fase y
; la mete en una de las dos ranuras de 0xE0A0.
; ----------------------------------------------------------------------
el_generador:
	ld a,(0e09eh)		;6eec   ; hasta que (0xE09E) no se enciende no hay oleadas
	and a			;6eef
	jr nz,L_6EF6		;6ef0
	ld (0e1e1h),a		;6ef2
	ret			;6ef5
L_6EF6:
	ld a,(0e003h)		;6ef6
	and 01eh		;6ef9   ; uno de cada dos cuadros
	ret nz			;6efb
	ld hl,0e1e1h		;6efc
	ld a,(hl)			;6eff
	and 07fh		;6f00   ; el reloj, sin su bit 7
	jr z,L_6F06		;6f02
	dec (hl)			;6f04   ; todavia no toca
	ret			;6f05
L_6F06:
	ld a,(hl)			;6f06
	rla			;6f07   ; con el bit 7 puesto se salta la espera
	jr c,L_6F23		;6f08
	ld a,(0e0a0h)		;6f0a   ; con las dos ranuras ocupadas no se saca nada
	and a			;6f0d
	ret nz			;6f0e
	ld a,(0e0b0h)		;6f0f
	and a			;6f12
	ret nz			;6f13
	ld hl,0e100h		;6f14   ; ni con alguno de los siete enemigos vivo
	ld b,007h		;6f17
L_6F19:
	ld a,(hl)			;6f19   ; con alguno vivo no se saca oleada
	and a			;6f1a
	ret nz			;6f1b
	ld a,020h		;6f1c   ; y el siguiente, 0x20 mas alla
	call suma_a_a_hl		;6f1e
	djnz L_6F19		;6f21
L_6F23:
	ld ix,0e0a0h		;6f23   ; la primera ranura
	ld a,(ix+000h)		;6f27
	and a			;6f2a
	jr z,L_6F36		;6f2b
	ld ix,0e0b0h		;6f2d   ; y si esta ocupada, la segunda
	ld a,(ix+000h)		;6f31
	and a			;6f34
	ret nz			;6f35
L_6F36:
	push ix		;6f36
	pop hl			;6f38
	xor a			;6f39
	ld b,008h		;6f3a
L_6F3C:
	ld (hl),a			;6f3c   ; se borra entera
	inc hl			;6f3d
	djnz L_6F3C		;6f3e
	ld a,(0e062h)		;6f40
	ld hl,06fc2h		;6f43   ; el guion de oleadas de la fase
	call palabra_de_tabla_doble		;6f46   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld hl,0e09fh		;6f49
	ld a,(hl)			;6f4c   ; por la entrada que toque, de dos bytes
	add a,a			;6f4d
	call suma_a_a_de		;6f4e
	ld a,(de)			;6f51
	ld c,a			;6f52
	ld (ix+000h),a		;6f53   ; el primer byte es el tipo de bicho
	inc de			;6f56
	ld a,(de)			;6f57
	rra			;6f58   ; el nibble alto del segundo, cuantos
	rra			;6f59
	rra			;6f5a
	rra			;6f5b
	and 00fh		;6f5c
	ld b,a			;6f5e
	ld a,(0e068h)		;6f5f   ; con (0xE068) puesto salen dos mas
	and a			;6f62
	jr z,L_6F6B		;6f63
	ld a,b			;6f65
	dec a			;6f66
	jr z,L_6F6B		;6f67
	inc b			;6f69
	inc b			;6f6a
L_6F6B:
	ld (ix+006h),b		;6f6b
	ld a,(de)			;6f6e   ; y el nibble bajo por dos es la espera hasta la oleada siguiente
	and 00fh		;6f6f
	add a,a			;6f71
	bit 5,c		;6f72   ; con el bit 5 del tipo, el bit 7: sin espera
	jr z,L_6F78		;6f74
	set 7,a		;6f76
L_6F78:
	ld (0e1e1h),a		;6f78
	ld a,(ix+000h)		;6f7b
	and a			;6f7e
	jr z,L_6F85		;6f7f
	ld (ix+008h),001h		;6f81   ; la ranura queda pidiendo patrones
L_6F85:
	ld a,(0e062h)		;6f85
	ld de,06fbah		;6f88   ; cuantas entradas tiene el guion de esta fase
	call suma_a_a_de		;6f8b   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(de)			;6f8e
	ld c,a			;6f8f
	inc (hl)			;6f90   ; y a la siguiente, dando la vuelta al llegar al final
	ld a,(hl)			;6f91
	cp c			;6f92
	jr c,L_6F97		;6f93
	ld (hl),000h		;6f95
L_6F97:
	ld a,(ix+000h)		;6f97
	bit 6,a		;6f9a   ; con el bit 6 del tipo, ademas se le pone el (ix+3) de la tabla de 0x6FAA
	ret z			;6f9c
	ld hl,06faah		;6f9d
	and 00fh		;6fa0   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call suma_a_a_hl		;6fa2
	ld a,(hl)			;6fa5
	ld (ix+003h),a		;6fa6
	ret			;6fa9

; ----------------------------------------------------------------------
; DATOS tabla_de_los_dieciseis: Dieciseis bytes; 0x6F9D la indexa con los
;   cuatro bits bajos de (ix+0) y el resultado va a (ix+3)
;   0x6faa..0x6fba  (16 bytes)
DATA_tabla_de_los_dieciseis:
	defb 001h,005h,005h,005h,005h,005h,001h,001h,006h,004h,004h,001h,001h,001h,001h,001h	; 6faa  ................

; ----------------------------------------------------------------------
; DATOS entradas_por_fase: Ocho cuentas -34, 41, 41, 38, 36, 33, 30 y 35-: las
;   entradas del guion de oleadas de cada fase
;   0x6fba..0x6fc2  (8 bytes)
DATA_entradas_por_fase:
	defb 022h,029h,029h,026h,024h,021h,01eh,023h	; 6fba  "))&$!.#

; ----------------------------------------------------------------------
; DATOS guiones_de_oleada: Ocho punteros, uno por fase; 0x540B los indexa con
;   (0xE062) (con sus punteros recolocados)
;   0x6fc2..0x6fd2  (16 bytes)
DATA_guiones_de_oleada:
	defb 0d2h,06fh,016h,070h,068h,070h,0bah,070h,006h,071h,04eh,071h,090h,071h,0cch,071h	; 6fc2  .o.php.p.qNq.q.q

; ----------------------------------------------------------------------
; DATOS oleadas: Los ocho guiones, de dos bytes por entrada y seguidos. Cada
;   tramo cuadra con su cuenta de 0x6FBA: 0x7016-0x6FD2 son 68 = 34*2, y asi
;   las ocho
;   0x6fd2..0x7212  (576 bytes)
DATA_oleadas:
	defb 00eh,060h	; 6fd2
	defb 02eh,044h	; 6fd4
	defb 041h,010h	; 6fd6
	defb 041h,010h	; 6fd8
	defb 041h,010h	; 6fda
	defb 00eh,040h	; 6fdc
	defb 002h,040h	; 6fde
	defb 002h,040h	; 6fe0
	defb 02eh,024h	; 6fe2
	defb 001h,020h	; 6fe4
	defb 001h,040h	; 6fe6
	defb 001h,040h	; 6fe8
	defb 000h,013h	; 6fea
	defb 009h,040h	; 6fec
	defb 089h,040h	; 6fee
	defb 0aeh,064h	; 6ff0
	defb 081h,060h	; 6ff2
	defb 041h,010h	; 6ff4
	defb 0c1h,010h	; 6ff6
	defb 0c1h,010h	; 6ff8
	defb 0aeh,023h	; 6ffa
	defb 0c2h,010h	; 6ffc
	defb 0c2h,010h	; 6ffe
	defb 0c2h,010h	; 7000
	defb 08eh,080h	; 7002
	defb 000h,013h	; 7004
	defb 0a9h,042h	; 7006
	defb 081h,040h	; 7008
	defb 081h,040h	; 700a
	defb 0aeh,043h	; 700c
	defb 081h,060h	; 700e
	defb 0a1h,061h	; 7010
	defb 089h,040h	; 7012
	defb 081h,0a0h	; 7014
	defb 02eh,052h	; 7016
	defb 082h,060h	; 7018
	defb 082h,060h	; 701a
	defb 004h,040h	; 701c
	defb 084h,040h	; 701e
	defb 0e9h,013h	; 7020
	defb 084h,040h	; 7022
	defb 0aeh,043h	; 7024
	defb 0c9h,010h	; 7026
	defb 0c9h,010h	; 7028
	defb 000h,013h	; 702a
	defb 00ch,020h	; 702c
	defb 02ch,043h	; 702e
	defb 082h,0a0h	; 7030
	defb 007h,030h	; 7032
	defb 0aeh,044h	; 7034
	defb 0c1h,010h	; 7036
	defb 0c1h,010h	; 7038
	defb 0c1h,010h	; 703a
	defb 0a7h,034h	; 703c
	defb 0c1h,010h	; 703e
	defb 000h,012h	; 7040
	defb 00bh,020h	; 7042
	defb 0e1h,011h	; 7044
	defb 00bh,020h	; 7046
	defb 0e1h,013h	; 7048
	defb 00bh,030h	; 704a
	defb 0aeh,082h	; 704c
	defb 00bh,030h	; 704e
	defb 0a0h,022h	; 7050
	defb 00bh,030h	; 7052
	defb 0a0h,031h	; 7054
	defb 00bh,040h	; 7056
	defb 0a0h,041h	; 7058
	defb 00bh,060h	; 705a
	defb 0a1h,0a1h	; 705c
	defb 003h,080h	; 705e
	defb 0a2h,0a1h	; 7060
	defb 003h,080h	; 7062
	defb 0a3h,081h	; 7064
	defb 00bh,060h	; 7066
	defb 04ah,010h	; 7068
	defb 04ah,010h	; 706a
	defb 04ah,010h	; 706c
	defb 04ah,010h	; 706e
	defb 00bh,060h	; 7070
	defb 0aeh,042h	; 7072
	defb 003h,060h	; 7074
	defb 083h,040h	; 7076
	defb 0e1h,012h	; 7078
	defb 00bh,040h	; 707a
	defb 0e1h,011h	; 707c
	defb 00bh,040h	; 707e
	defb 0e1h,011h	; 7080
	defb 00bh,060h	; 7082
	defb 0e1h,011h	; 7084
	defb 00bh,060h	; 7086
	defb 02ch,044h	; 7088
	defb 084h,040h	; 708a
	defb 0c4h,010h	; 708c
	defb 0c4h,010h	; 708e
	defb 0c4h,010h	; 7090
	defb 0aeh,022h	; 7092
	defb 0a0h,042h	; 7094
	defb 08eh,030h	; 7096
	defb 0a7h,042h	; 7098
	defb 08ah,0a0h	; 709a
	defb 0e4h,012h	; 709c
	defb 0cah,010h	; 709e
	defb 0e4h,012h	; 70a0
	defb 00bh,040h	; 70a2
	defb 08bh,040h	; 70a4
	defb 0aeh,042h	; 70a6
	defb 08ah,080h	; 70a8
	defb 0a7h,061h	; 70aa
	defb 08bh,0a0h	; 70ac
	defb 02ch,041h	; 70ae
	defb 081h,0a0h	; 70b0
	defb 0a2h,0a1h	; 70b2
	defb 08ah,0a0h	; 70b4
	defb 0abh,0a1h	; 70b6
	defb 087h,040h	; 70b8
	defb 0aeh,042h	; 70ba
	defb 081h,040h	; 70bc
	defb 0e1h,011h	; 70be
	defb 084h,040h	; 70c0
	defb 0c1h,010h	; 70c2
	defb 0e1h,011h	; 70c4
	defb 084h,060h	; 70c6
	defb 0aeh,083h	; 70c8
	defb 080h,060h	; 70ca
	defb 02ch,042h	; 70cc
	defb 08ah,0a0h	; 70ce
	defb 0e2h,011h	; 70d0
	defb 0cah,010h	; 70d2
	defb 000h,014h	; 70d4
	defb 0aeh,042h	; 70d6
	defb 00bh,060h	; 70d8
	defb 0c1h,010h	; 70da
	defb 0c1h,010h	; 70dc
	defb 0e1h,011h	; 70de
	defb 08bh,060h	; 70e0
	defb 0a1h,081h	; 70e2
	defb 08bh,080h	; 70e4
	defb 02ch,052h	; 70e6
	defb 080h,080h	; 70e8
	defb 0e3h,011h	; 70ea
	defb 080h,060h	; 70ec
	defb 0e3h,011h	; 70ee
	defb 080h,080h	; 70f0
	defb 0e4h,011h	; 70f2
	defb 081h,060h	; 70f4
	defb 0e4h,011h	; 70f6
	defb 082h,060h	; 70f8
	defb 0a9h,041h	; 70fa
	defb 0cah,010h	; 70fc
	defb 0eah,011h	; 70fe
	defb 0c3h,010h	; 7100
	defb 0eah,011h	; 7102
	defb 0c3h,010h	; 7104
	defb 048h,010h	; 7106
	defb 048h,010h	; 7108
	defb 0aeh,041h	; 710a
	defb 048h,010h	; 710c
	defb 0aeh,062h	; 710e
	defb 089h,040h	; 7110
	defb 089h,041h	; 7112
	defb 088h,0a0h	; 7114
	defb 088h,040h	; 7116
	defb 000h,012h	; 7118
	defb 0aeh,041h	; 711a
	defb 025h,060h	; 711c
	defb 045h,010h	; 711e
	defb 045h,010h	; 7120
	defb 02ch,041h	; 7122
	defb 087h,040h	; 7124
	defb 02ch,041h	; 7126
	defb 085h,080h	; 7128
	defb 085h,060h	; 712a
	defb 02ch,021h	; 712c
	defb 0c5h,010h	; 712e
	defb 02ch,021h	; 7130
	defb 0c5h,010h	; 7132
	defb 0a7h,041h	; 7134
	defb 089h,040h	; 7136
	defb 0c8h,010h	; 7138
	defb 0c8h,010h	; 713a
	defb 0e8h,011h	; 713c
	defb 0c5h,010h	; 713e
	defb 0a8h,0a1h	; 7140
	defb 0c5h,010h	; 7142
	defb 02ch,041h	; 7144
	defb 085h,060h	; 7146
	defb 0a5h,041h	; 7148
	defb 00ch,041h	; 714a
	defb 088h,080h	; 714c
	defb 089h,080h	; 714e
	defb 0a8h,081h	; 7150
	defb 082h,080h	; 7152
	defb 0c2h,010h	; 7154
	defb 0c2h,010h	; 7156
	defb 0e2h,011h	; 7158
	defb 089h,040h	; 715a
	defb 0a6h,048h	; 715c
	defb 081h,060h	; 715e
	defb 0a6h,012h	; 7160
	defb 0c1h,010h	; 7162
	defb 0c1h,010h	; 7164
	defb 0afh,0b2h	; 7166
	defb 085h,0f0h	; 7168
	defb 0e5h,011h	; 716a
	defb 089h,060h	; 716c
	defb 0afh,062h	; 716e
	defb 082h,0d0h	; 7170
	defb 0c5h,010h	; 7172
	defb 0c5h,010h	; 7174
	defb 085h,081h	; 7176
	defb 081h,0a0h	; 7178
	defb 0c1h,010h	; 717a
	defb 0afh,061h	; 717c
	defb 085h,0a0h	; 717e
	defb 0a2h,0a1h	; 7180
	defb 085h,0a0h	; 7182
	defb 0a5h,041h	; 7184
	defb 082h,060h	; 7186
	defb 0a2h,0a1h	; 7188
	defb 085h,0a0h	; 718a
	defb 0a3h,0a1h	; 718c
	defb 085h,0a0h	; 718e
	defb 00dh,080h	; 7190
	defb 0c8h,010h	; 7192
	defb 0c8h,010h	; 7194
	defb 0a0h,081h	; 7196
	defb 08bh,080h	; 7198
	defb 08dh,060h	; 719a
	defb 0e8h,011h	; 719c
	defb 08bh,080h	; 719e
	defb 0c8h,010h	; 71a0
	defb 0c8h,010h	; 71a2
	defb 02ch,042h	; 71a4
	defb 080h,060h	; 71a6
	defb 0adh,0a2h	; 71a8
	defb 08bh,0c0h	; 71aa
	defb 08dh,040h	; 71ac
	defb 02ch,041h	; 71ae
	defb 088h,040h	; 71b0
	defb 088h,060h	; 71b2
	defb 0a0h,081h	; 71b4
	defb 084h,080h	; 71b6
	defb 0a8h,0a1h	; 71b8
	defb 08dh,0a0h	; 71ba
	defb 0a4h,081h	; 71bc
	defb 08dh,0c0h	; 71be
	defb 0a8h,0a1h	; 71c0
	defb 08bh,0a1h	; 71c2
	defb 08dh,080h	; 71c4
	defb 0a0h,0a1h	; 71c6
	defb 08bh,0a1h	; 71c8
	defb 08dh,080h	; 71ca
	defb 0abh,0c3h	; 71cc
	defb 081h,080h	; 71ce
	defb 0a1h,082h	; 71d0
	defb 0a9h,062h	; 71d2
	defb 08bh,040h	; 71d4
	defb 0a8h,0a2h	; 71d6
	defb 08bh,080h	; 71d8
	defb 0a5h,042h	; 71da
	defb 081h,040h	; 71dc
	defb 0a1h,081h	; 71de
	defb 080h,080h	; 71e0
	defb 0a8h,081h	; 71e2
	defb 08bh,080h	; 71e4
	defb 000h,012h	; 71e6
	defb 02ch,041h	; 71e8
	defb 0a0h,061h	; 71ea
	defb 08bh,060h	; 71ec
	defb 0a1h,081h	; 71ee
	defb 0a2h,081h	; 71f0
	defb 083h,080h	; 71f2
	defb 0abh,0a1h	; 71f4
	defb 02ch,041h	; 71f6
	defb 0adh,062h	; 71f8
	defb 081h,040h	; 71fa
	defb 0a5h,061h	; 71fc
	defb 08ah,060h	; 71fe
	defb 0a8h,0a1h	; 7200
	defb 085h,080h	; 7202
	defb 000h,011h	; 7204
	defb 02ch,082h	; 7206
	defb 0a0h,041h	; 7208
	defb 08bh,080h	; 720a
	defb 0abh,081h	; 720c
	defb 0a5h,061h	; 720e
	defb 089h,050h	; 7210

; ======================================================================
; CODIGO 0x7212..0x7345  (307 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; SOLTAR LOS BICHOS DE LA OLEADA. Las dos ranuras de 0xE0A0 van
; soltando bichos de uno en uno hasta completar la oleada.
; ----------------------------------------------------------------------
suelta_los_bichos:
	ld a,(0e091h)		;7212
	cp 0c8h		;7215   ; cerca del techo del tramo, ya no
	ret nc			;7217
	ld iy,0e0a0h		;7218   ; las dos ranuras
	ld b,002h		;721c
L_721E:
	push bc			;721e
	call suelta_de_una_ranura		;721f   ; cada una suelta lo suyo
	pop bc			;7222
	ld de,00010h		;7223   ; y la siguiente, 0x10 mas alla
	add iy,de		;7226
	djnz L_721E		;7228
	ret			;722a
suelta_de_una_ranura:
	ld a,(iy+000h)		;722b
	and a			;722e   ; vacia, nada que hacer
	ret z			;722f
	ld a,(iy+008h)		;7230   ; con (iy+8) puesto esta esperando sus patrones
	and a			;7233
	ret nz			;7234
	ld a,(iy+005h)		;7235   ; (iy+5) es lo que queda de rafaga
	and a			;7238
	jr nz,L_7245		;7239
	ld a,(iy+001h)		;723b   ; y (iy+1) la espera entre bichos
	and a			;723e
	jr z,L_7263		;723f
	dec (iy+001h)		;7241
	ret			;7244
L_7245:
	ld a,(iy+004h)		;7245
	and a			;7248
	jr z,L_724F		;7249
	dec (iy+004h)		;724b
	ret			;724e
L_724F:
	ld hl,07345h		;724f   ; la espera de esta oleada, de la tabla de 0x7345
	ld a,(iy+000h)		;7252   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	and 00fh		;7255
	call suma_a_a_hl		;7257
	ld a,(hl)			;725a
	ld (iy+004h),a		;725b
	dec (iy+005h)		;725e   ; un bicho menos de la rafaga
	jr L_7271		;7261
L_7263:
	ld a,(iy+000h)		;7263
	bit 6,a		;7266   ; con el bit 6 del tipo la rafaga vuelve a empezar
	jr z,L_7271		;7268
	ld a,(iy+003h)		;726a
	ld (iy+005h),a		;726d
	ret			;7270
L_7271:
	call busca_ranura_de_enemigo		;7271   ; busca una ranura de enemigo libre
	ret nz			;7274   ; sin sitio, no sale
	ld (ix+000h),001h		;7275   ; ranura tomada
	ld (ix+011h),0ffh		;7279
	ld a,(iy+007h)		;727d   ; el patron base de la ranura de sprites en la que esta cargado
	ld (ix+016h),a		;7280
	ld a,(iy+000h)		;7283   ; y el tipo
	ld (ix+001h),a		;7286
	bit 6,a		;7289   ; los del bit 6 van en formacion
	jr z,L_72C6		;728b
	ld hl,0e1e2h		;728d   ; y llevan su cuenta en 0xE1E2
	ld a,(hl)			;7290
	push af			;7291
	ld c,a			;7292
	add a,a			;7293
	add a,c			;7294
	inc hl			;7295
	call suma_a_a_hl		;7296
	pop af			;7299
	rla			;729a
	rla			;729b
	rla			;729c
	rla			;729d
	and 0f0h		;729e
	ld c,a			;72a0
	ld a,(hl)			;72a1
	ld b,a			;72a2
	or c			;72a3
	ld (ix+011h),a		;72a4
	inc (hl)			;72a7
	inc hl			;72a8
	ld a,(ix+001h)		;72a9
	and 00fh		;72ac
	ld de,06faah		;72ae   ; la tabla de 0x6FAA dice si el recorrido es fijo
	call suma_a_a_de		;72b1   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(de)			;72b4
	cp 001h		;72b5
	jr nz,L_72BB		;72b7
	ld a,0ffh		;72b9
L_72BB:
	ld (hl),a			;72bb
	ld a,b			;72bc
	and a			;72bd
	jr nz,L_72C6		;72be
	ld a,(0e604h)		;72c0   ; la columna de la formacion se guarda
	ld (0e1f2h),a		;72c3
L_72C6:
	ld a,(iy+000h)		;72c6
	and 00fh		;72c9
	ld hl,0736ch		;72cb   ; la fila de salida, de la tabla de 0x736C
	call suma_a_a_hl		;72ce   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(hl)			;72d1
	ld (ix+003h),a		;72d2
	ld hl,0737ch		;72d5   ; y la columna, de la de 0x737C
	ld a,(iy+002h)		;72d8
	ld c,a			;72db
	and 007h		;72dc
	call suma_a_a_hl		;72de
	ld a,c			;72e1
	and a			;72e2
	ld c,(hl)			;72e3
	jr nz,L_72FB		;72e4
	ld a,(ix+001h)		;72e6
	bit 6,a		;72e9
	ld a,(0e1f2h)		;72eb
	jr nz,L_72F3		;72ee
	ld a,(0e604h)		;72f0
L_72F3:
	cp 087h		;72f3   ; a la derecha del centro sale por 0x50, y a la izquierda por 0xB0
	ld c,050h		;72f5
	jr nc,L_72FB		;72f7
	ld c,0b0h		;72f9
L_72FB:
	ld (ix+005h),c		;72fb
	ld hl,07384h		;72fe   ; la espera hasta el siguiente, de la tabla de 0x7384
	ld a,(ix+001h)		;7301   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	and 00fh		;7304
	call suma_a_a_hl		;7306
	ld a,(hl)			;7309
	ld (iy+001h),a		;730a
	ld a,(iy+005h)		;730d   ; solo al acabar la rafaga
	and a			;7310
	ret nz			;7311
	ld a,(iy+000h)		;7312
	bit 6,a		;7315   ; con el bit 6 se pasa a la formacion siguiente, de cuatro
	jr z,L_7330		;7317
	ld hl,0e1e2h		;7319   ; la formacion siguiente, de cuatro
	inc (hl)			;731c
	ld a,(hl)			;731d
	and 003h		;731e
	ld (hl),a			;7320
	ld hl,0e1e3h		;7321   ; y sus tres bytes de cuenta, a cero
	ld c,a			;7324
	add a,a			;7325
	add a,c			;7326
	call suma_a_a_hl		;7327
	xor a			;732a
	ld (hl),a			;732b
	inc hl			;732c
	ld (hl),a			;732d
	inc hl			;732e
	ld (hl),a			;732f
L_7330:
	inc (iy+002h)		;7330   ; un bicho mas soltado
	ld a,(iy+002h)		;7333
	cp (iy+006h)		;7336   ; hasta los que pide (iy+6)
	ret c			;7339
	xor a			;733a   ; y la ranura queda libre
	ld (iy+000h),a		;733b
	ld (iy+001h),a		;733e
	ld (iy+002h),a		;7341
	ret			;7344

; ----------------------------------------------------------------------
; DATOS dieciseis_bytes_de_0x724F: La espera entre bicho y bicho de cada tipo
;   de oleada; 0x724F indexa con los cuatro bits bajos
;   0x7345..0x7355  (16 bytes)
DATA_dieciseis_bytes_de_0x724F:
	defb 001h,005h,005h,005h,007h,007h,001h,001h,008h,010h,006h,001h,001h,001h,001h,001h	; 7345  ................

; ======================================================================
; CODIGO 0x7355..0x736c  (23 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; BUSCAR UNA RANURA DE ENEMIGO LIBRE. Siete, de 0x20 en 0x20 desde
; 0xE100. Sale con Z puesto y la ranura en IX, o con Z a cero si no hay.
; ----------------------------------------------------------------------
busca_ranura_de_enemigo:
	ld hl,0e100h		;7355
	ld b,007h		;7358
L_735A:
	ld a,(hl)			;735a   ; la ranura, si esta a cero, esta libre
	and a			;735b
	jr z,L_7368		;735c
	ld a,020h		;735e   ; y si no, 0x20 mas alla
	call suma_a_a_hl		;7360
	djnz L_735A		;7363
	or 001h		;7365
	ret			;7367
L_7368:
	push hl			;7368
	pop ix		;7369
	ret			;736b

; ----------------------------------------------------------------------
; DATOS tres_tramos_de_0x72CB: Los leen 0x72CB, 0x735E del cartucho y 0x72FE
;   0x736c..0x7394  (40 bytes)
DATA_tres_tramos_de_0x72CB:
	defb 0f0h,0f0h,0f0h,088h,0f0h,0f0h,0f0h,0f0h	; 736c  ........
	defb 0f0h,0f0h,010h,001h,010h,001h,0f0h,001h	; 7374  ........
	defb 050h,028h,0b0h,080h,0d8h,07fh,0b0h,028h	; 737c  P(.....(
	defb 028h,010h,010h,010h,010h,010h,070h,050h	; 7384  (.....pP
	defb 010h,018h,020h,010h,030h,028h,040h,030h	; 738c  .. .0(@0

; ======================================================================
; CODIGO 0x7394..0x7521  (397 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ====================================================================
; LOS SIETE ENEMIGOS. Ranuras de 0x20 bytes desde 0xE100. Cada cuadro:
; se mueven, se mira si los tocan los disparos y se mira si tocan al
; muneco.
; ====================================================================
; ----------------------------------------------------------------------
haz_los_enemigos:
	ld a,(0e3b0h)		;7394
	and a			;7397   ; en la pantalla del jefe no hay enemigos corrientes
	ret nz			;7398
	ld a,(0e091h)		;7399
	cp 0cah		;739c   ; pasada la fila 0xCA, se los mata a todos
	call nc,L_689B		;739e
	call L_76A1		;73a1   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | los sprites
	ld a,(0e663h)		;73a4
	and a			;73a7   ; y sin jefe sonando, tambien las oleadas
	jr nz,L_73B0		;73a8
	call el_generador		;73aa
	call suelta_los_bichos		;73ad
L_73B0:
	ld ix,0e100h		;73b0   ; las siete ranuras
	ld b,007h		;73b4
L_73B6:
	push bc			;73b6
	call mueve_un_enemigo		;73b7   ; mover
	call le_dan_los_disparos		;73ba   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | recibir disparos
	call toca_al_muneco		;73bd   ; y tocar al muneco
	pop bc			;73c0
	ld de,00020h		;73c1
	add ix,de		;73c4
	djnz L_73B6		;73c6
	ret			;73c8
toca_al_muneco:
	call tope_de_este_enemigo		;73c9
	ret z			;73cc   ; ranura vacia
	cp (hl)			;73cd   ; o por encima del tope, no toca
	ret nc			;73ce
	ld a,(ix+001h)		;73cf
	and 00fh		;73d2
	cp 007h		;73d4   ; el tipo 7 solo toca a partir del estado 4
	jr nz,L_73DE		;73d6
	ld a,(ix+000h)		;73d8
	cp 004h		;73db
	ret nc			;73dd
L_73DE:
	ld iy,0e600h		;73de
	call toca_el_bicho_al_muneco		;73e2   ; mira si las cajas se cruzan
	ret c			;73e5
	ld iy,0e600h		;73e6
	ld a,(iy+000h)		;73ea
	cp 002h		;73ed   ; muriendose ya, no
	ret nc			;73ef
	ld a,(iy+00ch)		;73f0   ; con la animacion 0 o 1 el muneco muere
	cp 002h		;73f3
	jr c,L_73FB		;73f5
	ret z			;73f7
	jp mata_a_este_enemigo		;73f8   ; y con la 3 solo empuja
L_73FB:
	call mata_al_muneco		;73fb   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	jp pon_al_enemigo_a_morir		;73fe
tope_de_este_enemigo:
	ld a,(ix+001h)		;7401
	and 00fh		;7404
	ld hl,07521h		;7406   ; la tabla de topes de 0x7521, por tipo
	call suma_a_a_hl		;7409
	ld a,(ix+000h)		;740c
	and a			;740f
	ret			;7410
le_dan_los_disparos:
	call tope_de_este_enemigo		;7411
	ret z			;7414
	cp (hl)			;7415
	ret nc			;7416
	ld a,(ix+001h)		;7417   ; el tipo decide a partir de que estado se le puede dar
	and 00fh		;741a
	jr nz,L_742F		;741c
	ld a,(0e663h)		;741e   ; el tipo 0 solo entre el estado 3 y el 4, y sin jefe
	and a			;7421
	jr nz,L_745B		;7422
	ld a,(ix+000h)		;7424
	cp 003h		;7427
	ret c			;7429
	cp 005h		;742a
	ret nc			;742c
	jr L_745B		;742d
L_742F:
	cp 00fh		;742f   ; el 15, del 3 al 4
	jr nz,L_743F		;7431
	ld a,(ix+000h)		;7433
	cp 003h		;7436
	jr c,L_743F		;7438
	cp 005h		;743a
	ret nz			;743c
	jr L_745B		;743d
L_743F:
	cp 007h		;743f   ; el 7, por debajo del 4
	jr nz,L_744B		;7441
	ld a,(ix+000h)		;7443
	cp 004h		;7446
	ret nc			;7448
	jr L_745B		;7449
L_744B:
	cp 00ch		;744b   ; y el 12, por debajo del 3 y sin jefe
	jr nz,L_745B		;744d
	ld a,(0e663h)		;744f
	and a			;7452
	jr nz,L_745B		;7453
	ld a,(ix+000h)		;7455
	cp 003h		;7458
	ret nc			;745a
L_745B:
	ld hl,0e620h		;745b   ; las tres ranuras de disparo, una a una
	ld a,(hl)			;745e
	rla			;745f
	jr c,L_746A		;7460
	call toca_el_disparo_al_bicho		;7462
	ld hl,0e625h		;7465
	jr nc,L_7486		;7468
L_746A:
	ld hl,0e630h		;746a
	ld a,(hl)			;746d   ; la segunda ranura de disparo
	rla			;746e
	jr c,L_7479		;746f
	call toca_el_disparo_al_bicho		;7471
	ld hl,0e635h		;7474
	jr nc,L_7486		;7477
L_7479:
	ld hl,0e640h		;7479
	ld a,(hl)			;747c   ; y la tercera
	rla			;747d
	ret c			;747e
	call toca_el_disparo_al_bicho		;747f
	ld hl,0e645h		;7482
	ret c			;7485
L_7486:
	ld a,(hl)			;7486   ; el arma partida por dos
	srl a		;7487
	ld b,a			;7489
	cp 003h		;748a   ; las armas 0, 1 y 2 gastan el disparo
	jr nc,L_7495		;748c
	dec l			;748e
	dec l			;748f
	dec l			;7490
	dec l			;7491
	dec l			;7492
	set 7,(hl)		;7493
L_7495:
	ld a,(ix+001h)		;7495   ; el tipo 15 se queda en el estado 3
	and 00fh		;7498
	cp 00fh		;749a   ; el tipo 15
	jr nz,L_74B4		;749c
	ld a,(ix+000h)		;749e
	cp 003h		;74a1
	jr nc,L_74B4		;74a3
	ld a,(0e663h)		;74a5   ; y sin jefe sonando
	and a			;74a8
	jr nz,L_74B4		;74a9
	ld (ix+000h),003h		;74ab
	ld a,00ah		;74af
	jp 0c86bh		;74b1   ; DISCO: al gancho (suena_2) en vez de `jp pide_pieza`
L_74B4:
	cp 007h		;74b4   ; el 7 aguanta (ix+0x14) impactos
	jr nz,L_74CC		;74b6
	dec (ix+014h)		;74b8
	jr z,L_74CC		;74bb
	ld a,(0e663h)		;74bd
	and a			;74c0
	jr nz,L_74CC		;74c1
	ld (ix+000h),004h		;74c3
	ld a,00ah		;74c7
	jp 0c86bh		;74c9   ; DISCO: al gancho (suena_2) en vez de `jp pide_pieza`
L_74CC:
	cp 00ch		;74cc   ; el tipo 12 se queda en el estado 3
	jr nz,L_74DF		;74ce
	ld a,(0e663h)		;74d0
	and a			;74d3
	jr nz,L_74DF		;74d4
	ld (ix+000h),003h		;74d6
	ld a,04dh		;74da
	jp 0c828h		;74dc   ; DISCO: al gancho (suena) en vez de `jp pide_pieza_si_la_escena_lo_permite`
L_74DF:
	ld a,b			;74df   ; y las armas 0, 1 y 2 gastan (ix+0x0B) impactos
	cp 003h		;74e0
	jr nc,mata_a_este_enemigo		;74e2
	dec (ix+00bh)		;74e4
	ret nz			;74e7
mata_a_este_enemigo:
	ld c,000h		;74e8
	ld a,(0e663h)		;74ea   ; con jefe sonando valen los puntos de la segunda mitad de la tabla
	and a			;74ed
	jr z,L_74F2		;74ee
mata_a_este_enemigo_del_jefe:
	ld c,010h		;74f0
L_74F2:
	ld hl,07531h		;74f2   ; la tabla de puntos de 0x7531, por tipo
	ld a,(ix+001h)		;74f5
	and 00fh		;74f8
	add a,c			;74fa
	call suma_a_a_hl		;74fb
	ld l,(hl)			;74fe
	ld h,000h		;74ff
	add hl,hl			;7501   ; por dieciseis: los puntos de verdad
	add hl,hl			;7502
	add hl,hl			;7503
	add hl,hl			;7504
	ex de,hl			;7505
	call suma_puntos_bc		;7506   ; sumados al marcador
pon_al_enemigo_a_morir:
	ld a,(ix+001h)		;7509   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	and 00fh		;750c
	ld hl,07521h		;750e   ; el tope de su tipo es tambien su estado de muerte
	call suma_a_a_hl		;7511
	ld a,(hl)			;7514
	ld (ix+000h),a		;7515
	ld (ix+00eh),006h		;7518   ; seis cuadros de agonia
	ld a,04dh		;751c   ; y su sonido
	jp 0c828h		;751e   ; DISCO: al gancho (suena) en vez de `jp pide_pieza_si_la_escena_lo_permite`

; ----------------------------------------------------------------------
; DATOS cuatro_tramos_de_0x68A9: Los leen 0x68A9, 0x748F del cartucho, 0x74F2
;   y 0x7597 del cartucho
;   0x7521..0x7551  (48 bytes)
DATA_cuatro_tramos_de_0x68A9:
	defb 006h,003h,003h,004h,004h,007h,003h,008h,004h,004h,005h,003h,005h,004h,003h,006h	; 7521  ................
	defb 010h,005h,005h,005h,005h,020h,005h,020h,010h,010h,010h,030h,000h,020h,001h,010h	; 7531  ..... . ...0. ..
	defb 020h,010h,010h,010h,010h,040h,010h,040h,020h,020h,020h,050h,020h,040h,005h,020h	; 7541   ....@.@   P @.

; ======================================================================
; CODIGO 0x7551..0x756a  (25 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; MOVER UN ENEMIGO. El despacho es de DOS niveles: el tipo elige una de
; las dieciseis subtablas de 0x75F3 del cartucho y el estado, la entrada dentro.
; ----------------------------------------------------------------------
mueve_un_enemigo:
	ld a,(0e663h)		;7551
	and a			;7554   ; sin jefe, todos se mueven
	jr z,L_755C		;7555
	call tope_de_este_enemigo		;7557   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | y con jefe, solo los que ya pasaron su tope
	cp (hl)			;755a
	ret c			;755b
L_755C:
	ld a,(ix+001h)		;755c
	and 00fh		;755f   ; el tipo
L_7561:
	ld hl,0756ah		;7561   ; DISCO: cambia en mueve_un_enemigo; en el cartucho, `ld hl,075f3h / call palabra_de_tabla_en_hl / jp reparte_por_ix` | su subtabla
	call palabra_de_tabla_en_hl		;7564
	jp reparte_por_ix		;7567   ; y el estado, menos uno, elige dentro

; ----------------------------------------------------------------------
; DATOS tabla_de_tablas_del_despacho: Dieciseis punteros a subtablas; 0x75F0
;   del cartucho la indexa con (ix+1) & 0x0F y deja la subtabla en HL para que
;   0x403F la indexe con (ix+0) - 1 (con 24 bytes distintos del cartucho)
;   0x756a..0x758a  (32 bytes)
DATA_tabla_de_tablas_del_despacho:
	defb 02ch,07bh,0cah,078h,0ech,079h,03bh,07ah,09ch,07bh,06ch,07ch,004h,07dh,026h,07dh	; 756a  ,{.x.y.z.{l|.}&}	DISCO: datos distintos del cartucho (datos tabla_de_tablas_del_despacho) (desde 0x7570, 26 bytes)
	defb 09fh,07ah,022h,07eh,094h,07eh,050h,07fh,07bh,07fh,013h,080h,07fh,080h,09eh,080h	; 757a  .z"~.~P.{.......

; ======================================================================
; CODIGO 0x758a..0x7634  (170 bytes)
; ======================================================================


L_758A:
	ld hl,0e103h		;758a
	ld b,007h		;758d
L_758F:
	ld (hl),0e0h		;758f
	ld a,020h		;7591
	call suma_a_a_hl		;7593
	djnz L_758F		;7596
	ret			;7598
hay_alguna_ranura_de_disparo_libre:
	ld b,004h		;7599
	ld hl,0e620h		;759b
L_759E:
	ld a,(hl)			;759e
	rla			;759f   ; el bit 7 dice que esta libre
	ret nc			;75a0
	ld a,010h		;75a1
	call suma_a_a_hl		;75a3
	djnz L_759E		;75a6
	scf			;75a8   ; sin ninguna, sale con acarreo
	ret			;75a9
dispara_el_enemigo:
	ld a,(ix+003h)		;75aa
	cp 0c0h		;75ad   ; por debajo de la columna 0xC0 no dispara
	ret nc			;75af
	ld a,(ix+001h)		;75b0
	and 00fh		;75b3
	ld c,a			;75b5
	ld hl,07664h		;75b6   ; cuantos disparos suelta, de la tabla de 0x7664
	call suma_a_a_hl		;75b9   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld b,(hl)			;75bc
	ld a,(0e061h)		;75bd   ; en las tres primeras fases, uno menos
	dec a			;75c0
	and 00fh		;75c1
	cp 003h		;75c3
	jr nc,L_75C8		;75c5
	dec b			;75c7
L_75C8:
	ld a,c			;75c8
	ld hl,07644h		;75c9   ; y el reparto de angulos, de la de 0x7644
	call palabra_de_tabla_en_hl		;75cc   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(0e061h)		;75cf
	dec a			;75d2
	and 00fh		;75d3
	cp 003h		;75d5
	ld a,(ix+00fh)		;75d7   ; el contador de disparos de este enemigo
	jr nc,L_75DF		;75da
	cp 0ffh		;75dc
	ret z			;75de
L_75DF:
	inc a			;75df
	ld (ix+00fh),a		;75e0
L_75E3:
	cp (hl)			;75e3   ; solo dispara en los cuadros que dice su tira de angulos
	jr z,L_75EA		;75e4
	inc hl			;75e6
	djnz L_75E3		;75e7
	ret			;75e9
L_75EA:
	ld a,(0e602h)		;75ea   ; y solo si el muneco esta a mas de 0x18 en horizontal...
	add a,008h		;75ed
	sub (ix+003h)		;75ef
	jr nc,L_75F6		;75f2
	neg		;75f4
L_75F6:
	cp 018h		;75f6
	ret c			;75f8
	ld a,(0e604h)		;75f9   ; ...y a mas de 0x18 en vertical: de cerca no dispara
	add a,008h		;75fc
	sub (ix+005h)		;75fe
	jr nc,L_7605		;7601
	neg		;7603
L_7605:
	cp 018h		;7605
	ret c			;7607
	ld b,(ix+001h)		;7608
	ld a,(0e068h)		;760b   ; con (0xE068) puesto disparan todos
	and a			;760e
	jr nz,L_7625		;760f
	ld a,(0e062h)		;7611   ; en las cuatro primeras fases, solo los que llevan el bit 7 del tipo
	cp 004h		;7614
	jr nc,L_7625		;7616
	ld a,b			;7618
	rla			;7619
	ret nc			;761a
	ld a,(ix+011h)		;761b   ; y de esos, uno de cada dos de la formacion
	cp 0ffh		;761e
	jr z,L_7625		;7620
	and 001h		;7622
	ret nz			;7624
L_7625:
	ld a,b			;7625
	and 00fh		;7626
	ld hl,07634h		;7628   ; cuantos disparos suelta, de la tabla de 0x7634
	call suma_a_a_hl		;762b   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld c,004h		;762e   ; y el tipo de disparo, el 4
	ld b,(hl)			;7630
	jp suelta_una_rafaga		;7631

; ----------------------------------------------------------------------
; DATOS tres_tramos_de_0x7628: 0x7628 indexa el primero con cuatro bits; los
;   otros dos los leen 0x75C9 y 0x75B6
;   0x7634..0x76a1  (109 bytes)
DATA_tres_tramos_de_0x7628:
	defb 005h,002h,002h,002h,003h,004h,007h,006h,003h,001h,003h,003h,001h,004h,003h,003h	; 7634  ................
	defb 074h,076h,074h,076h,077h,076h,07ah,076h,07dh,076h,080h,076h,083h,076h,086h,076h	; 7644  tvtvwvzv}v.v.v.v
	defb 089h,076h,08ch,076h,08fh,076h,092h,076h,074h,076h,095h,076h,098h,076h,09dh,076h	; 7654  .v.v.v.vtv.v.v.v
	defb 003h,003h,003h,003h,003h,003h,003h,003h,003h,003h,003h,003h,003h,003h,005h,004h	; 7664  ................
	defb 010h,050h,090h,010h,028h,048h,030h,008h,050h,00bh,028h,048h,010h,060h,0b0h,050h	; 7674  .P..(H0.P.(H.`.P
	defb 0a0h,0f0h,018h,070h,0c0h,010h,038h,090h,018h,060h,0a8h,020h,050h,080h,002h,00ch	; 7684  ...p..8..`. P...
	defb 017h,010h,050h,090h,010h,030h,050h,070h,090h,010h,030h,050h,070h	; 7694  ..P..0Pp..0Pp

; ======================================================================
; CODIGO 0x76a1..0x76e9  (72 bytes)
; ======================================================================


L_76A1:
	ld ix,0e100h		;76a1
	ld hl,0e320h		;76a5
	ld b,007h		;76a8
L_76AA:
	push bc			;76aa
	ld a,(ix+00ah)		;76ab
	ld b,h			;76ae   ; se guarda donde va la sombra de atributos
	ld c,l			;76af
	add a,a			;76b0
	ld hl,076e9h		;76b1   ; el bloque de dos sprites de este enemigo
	call suma_a_a_hl		;76b4   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld e,(hl)			;76b7
	inc hl			;76b8
	ld d,(hl)			;76b9
	ld h,b			;76ba
	ld l,c			;76bb
	ld b,002h		;76bc
L_76BE:
	ld a,(de)			;76be   ; la fila del enemigo mas el desplazamiento
	add a,(ix+003h)		;76bf
	ld (hl),a			;76c2
	inc l			;76c3
	inc de			;76c4
	ld a,(de)			;76c5   ; y la columna
	add a,(ix+005h)		;76c6
	ld (hl),a			;76c9
	inc de			;76ca
	inc l			;76cb
	ld a,(ix+00ah)		;76cc
	cp 005h		;76cf
	ld a,(de)			;76d1
	jr c,L_76D7		;76d2
	add a,(ix+016h)		;76d4
L_76D7:
	ld (hl),a			;76d7   ; el patron
	inc de			;76d8
	inc l			;76d9
	ld a,(de)			;76da   ; y el color
	ld (hl),a			;76db
	inc de			;76dc
	inc l			;76dd
	djnz L_76BE		;76de
	pop bc			;76e0
	ld de,00020h		;76e1
	add ix,de		;76e4
	djnz L_76AA		;76e6
	ret			;76e8

; ----------------------------------------------------------------------
; DATOS tabla_de_sprites_de_enemigo: 38 punteros a bloques de ocho bytes;
;   0x76B1 indexa con (ix+0x0A). Cierran solos: el mas bajo, 0x7735, esta a 76
;   bytes del principio (con sus punteros recolocados)
;   0x76e9..0x7735  (76 bytes)
DATA_tabla_de_sprites_de_enemigo:
	defb 049h,077h,035h,077h,03dh,077h,045h,077h,04dh,077h,055h,077h,05dh,077h,065h,077h	; 76e9  Iw5w=wEwMwUw]wew
	defb 06dh,077h,075h,077h,07dh,077h,085h,077h,08dh,077h,095h,077h,09dh,077h,0a5h,077h	; 76f9  mwuw}w.w.w.w.w.w
	defb 0adh,077h,0b5h,077h,0bdh,077h,0c5h,077h,0cdh,077h,0d5h,077h,0ddh,077h,0e5h,077h	; 7709  .w.w.w.w.w.w.w.w
	defb 0edh,077h,0f5h,077h,0fdh,077h,005h,078h,00dh,078h,015h,078h,01dh,078h,025h,078h	; 7719  .w.w.w.x.x.x.x%x
	defb 02dh,078h,035h,078h,03dh,078h,045h,078h,04dh,078h,055h,078h	; 7729  -x5x=xExMxUx

; ----------------------------------------------------------------------
; DATOS sprites_de_los_enemigos: 38 bloques de ocho bytes: dos sprites de
;   [dy][dx][patron][color] que se suman a la posicion del enemigo. A las
;   entradas 0 a 4 el patron les va absoluto; de la 5 en adelante -0x76CC hace
;   `cp 005h` y `jr c`- al patron se le suma ademas (ix+0x16), que es el
;   patron base de la ranura en la que se ha cargado ese enemigo. Cual es el
;   bloque de cada entrada lo dice el TIPO, que manda las dos cosas: 0x788B lo
;   usa (nibble bajo) para elegir el bloque de 0xA993 del cartucho y 0x755C
;   para elegir la subtabla de 0x75F3 del cartucho cuyas rutinas escriben
;   (ix+0x0A). Atadas las dos puntas cuadra solo: los patrones que piden las
;   entradas de cada tipo son exactamente los que trae su bloque, ni uno de
;   mas ni uno de menos, en los dieciseis (test propio)
;   0x7735..0x785d  (296 bytes)
DATA_sprites_de_los_enemigos:
	defb 0fdh,0fch,044h,00ah	; 7735
	defb 0f8h,0f8h,048h,006h	; 7739
	defb 000h,0fch,04ch,00ah	; 773d
	defb 0f8h,0fah,050h,006h	; 7741
	defb 0f8h,0fch,054h,006h	; 7745
	defb 000h,000h,000h,000h	; 7749
	defb 000h,000h,000h,000h	; 774d
	defb 0f8h,0f8h,03ch,00fh	; 7751
	defb 0f8h,0f8h,000h,00ah	; 7755
	defb 00ah,0f8h,004h,001h	; 7759
	defb 0f8h,0f8h,008h,00fh	; 775d
	defb 009h,0f8h,00ch,001h	; 7761
	defb 0f8h,0f8h,000h,001h	; 7765
	defb 0fbh,0fch,004h,00fh	; 7769
	defb 0f8h,0f8h,010h,001h	; 776d
	defb 0fbh,0f4h,014h,00fh	; 7771
	defb 0f8h,0f8h,000h,001h	; 7775
	defb 00ch,0f8h,008h,001h	; 7779
	defb 0f8h,0f8h,004h,001h	; 777d
	defb 00ch,0f8h,008h,001h	; 7781
	defb 0f8h,0f8h,000h,007h	; 7785
	defb 00eh,0f8h,008h,001h	; 7789
	defb 0f8h,0f8h,004h,007h	; 778d
	defb 00eh,0f8h,008h,001h	; 7791
	defb 0f8h,0f8h,000h,001h	; 7795
	defb 0fah,0fch,004h,00bh	; 7799
	defb 0f8h,0f8h,010h,001h	; 779d
	defb 0fah,0f4h,014h,00bh	; 77a1
	defb 0f8h,0f8h,000h,001h	; 77a5
	defb 0feh,0fch,004h,00fh	; 77a9
	defb 0f9h,0f8h,010h,001h	; 77ad
	defb 0ffh,0f4h,014h,00fh	; 77b1
	defb 0f8h,0f8h,000h,00fh	; 77b5
	defb 0f8h,0f8h,004h,001h	; 77b9
	defb 0f9h,0f8h,010h,00fh	; 77bd
	defb 0f9h,0f8h,014h,001h	; 77c1
	defb 0f0h,0f0h,008h,00fh	; 77c5
	defb 0f0h,000h,00ch,00fh	; 77c9
	defb 0f0h,0e8h,008h,00fh	; 77cd
	defb 0f0h,008h,00ch,00fh	; 77d1
	defb 0f8h,0e0h,008h,00fh	; 77d5
	defb 0f8h,010h,00ch,00fh	; 77d9
	defb 0f8h,0f8h,000h,00fh	; 77dd
	defb 00eh,0f8h,004h,001h	; 77e1
	defb 0f8h,0f8h,010h,00fh	; 77e5
	defb 00eh,0f8h,014h,001h	; 77e9
	defb 0f8h,0f8h,000h,005h	; 77ed
	defb 0f8h,0f8h,004h,001h	; 77f1
	defb 0f9h,0f8h,010h,005h	; 77f5
	defb 0f9h,0f8h,014h,001h	; 77f9
	defb 0f8h,0f8h,000h,006h	; 77fd
	defb 00ch,0f8h,008h,001h	; 7801
	defb 0f8h,0f8h,004h,006h	; 7805
	defb 00ch,0f8h,008h,001h	; 7809
	defb 0f8h,0f8h,000h,00fh	; 780d
	defb 009h,0f8h,008h,001h	; 7811
	defb 0f8h,0f8h,004h,00fh	; 7815
	defb 009h,0f8h,008h,001h	; 7819
	defb 0f8h,0f8h,000h,001h	; 781d
	defb 0fah,0fch,004h,008h	; 7821
	defb 0f8h,0f8h,010h,001h	; 7825
	defb 0fah,0f4h,014h,008h	; 7829
	defb 0f8h,0f8h,000h,001h	; 782d
	defb 0fch,0fbh,008h,00fh	; 7831
	defb 0f8h,0f8h,004h,001h	; 7835
	defb 0fbh,0fch,008h,00fh	; 7839
	defb 0f8h,0f8h,000h,006h	; 783d
	defb 0f8h,0f8h,004h,001h	; 7841
	defb 0f9h,0f8h,010h,006h	; 7845
	defb 0f9h,0f8h,014h,001h	; 7849
	defb 0f8h,0f8h,008h,006h	; 784d
	defb 0f8h,0f8h,00ch,001h	; 7851
	defb 0f9h,0f8h,018h,006h	; 7855
	defb 0f9h,0f8h,01ch,001h	; 7859

; ======================================================================
; CODIGO 0x785d..0x78bb  (94 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; RECARGAR LOS PATRONES DE UN ENEMIGO. La hoja de sprites no tiene sitio
; para todos, asi que hay TRES ranuras de cuatro patrones -0x1D00, 0x1E00
; y 0x1F00- que se van reutilizando por turno. Cada ranura de generador
; que pide patrones se lleva la siguiente, y con ella el patron base que
; luego se le suma a cada sprite.
; ----------------------------------------------------------------------
recarga_los_patrones_de_los_generadores:
	ld iy,0e0a0h		;785d
	ld b,002h		;7861
L_7863:
	push bc			;7863
	call recarga_los_patrones_de_una_ranura		;7864   ; cada ranura pide lo suyo
	pop bc			;7867
	ld de,00010h		;7868
	add iy,de		;786b
	djnz L_7863		;786d
	ret			;786f
recarga_los_patrones_de_una_ranura:
	ld a,(iy+008h)		;7870   ; con (iy+8) a cero no ha pedido nada
	and a			;7873
	ret z			;7874
	ld (iy+008h),000h		;7875   ; pedido atendido
	ld a,(0e1f1h)		;7879   ; la ranura que toca, de 0 a 2
	ld hl,078c7h		;787c   ; su patron base: 0xA0, 0xC0 o 0xE0
	call suma_a_a_hl		;787f   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(hl)			;7882
	ld (iy+007h),a		;7883   ; guardado para el que lo pinte
	ld a,(iy+000h)		;7886
	and 00fh		;7889
	ld hl,0a90ah		;788b   ; los cuatro patrones de este tipo de bicho, del banco de 0xA90A
	call palabra_de_tabla_doble		;788e   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	push de			;7891
	ld hl,078bbh		;7892   ; la direccion de VRAM de la ranura
	ld a,(0e1f1h)		;7895
	call palabra_de_tabla_en_hl		;7898
	pop de			;789b
	push hl			;789c
	call descomprime		;789d   ; descomprimidos
	ld hl,078c1h		;78a0   ; y la copia espejada, 0x90 mas alla
	ld a,(0e1f1h)		;78a3
	call palabra_de_tabla_doble		;78a6
	pop hl			;78a9
	ld c,004h		;78aa
	call espeja_sprites		;78ac
	ld hl,0e1f1h		;78af   ; y la ranura siguiente, dando la vuelta a las tres
	ld a,(hl)			;78b2
	inc a			;78b3
	cp 003h		;78b4
	jr c,L_78B9		;78b6
	xor a			;78b8
L_78B9:
	ld (hl),a			;78b9
	ret			;78ba

; ----------------------------------------------------------------------
; DATOS ranuras_de_enemigo: Las tres direcciones de VRAM donde 0x7926 del
;   cartucho descomprime los patrones: 0x1D00, 0x1E00 y 0x1F00. Cada ranura
;   son OCHO patrones: cuatro tal cual y cuatro espejados 0x80 mas alla, que
;   es donde acaba escribiendo `espeja_un_sprite` aunque la tabla de al lado
;   diga 0x1D90 -esa rutina arranca en destino+0x10 porque ademas de dar la
;   vuelta a los bits INTERCAMBIA las dos mitades del sprite-
;   0x78bb..0x78c1  (6 bytes)
DATA_ranuras_de_enemigo:
	defw 01d00h,01e00h,01f00h	; 78bb

; ----------------------------------------------------------------------
; DATOS espejos_de_las_ranuras: Y donde 0x7935 del cartucho deja la copia
;   espejada: 0x90 mas alla de cada una
;   0x78c1..0x78c7  (6 bytes)
DATA_espejos_de_las_ranuras:
	defw 01d90h,01e90h,01f90h	; 78c1

; ----------------------------------------------------------------------
; DATOS patrones_base_de_las_ranuras: 0xA0, 0xC0 y 0xE0, que son 0x1D00,
;   0x1E00 y 0x1F00 contados en numero de patron. Es lo que 0x7883 guarda en
;   (iy+7) y acaba sumandose en 0x76D4
;   0x78c7..0x78ca  (3 bytes)
DATA_patrones_base_de_las_ranuras:
	defb 0a0h,0c0h,0e0h	; 78c7

; ----------------------------------------------------------------------
; DATOS subtabla_1_del_despacho: La subtabla 1 de tabla_de_tablas_del_despacho
;   (0x756A): 6 punteros a rutina (0x78D6, 0x7914, 0x7BEB, 0x7C01, 0x7C17,
;   0x7C66); el codigo sigue donde apunta el primero
;   0x78ca..0x78d6  (12 bytes)
DATA_subtabla_1_del_despacho:
	defb 0d6h,078h,014h,079h,0ebh,07bh,001h,07ch,017h,07ch,066h,07ch	; 78ca  .x.y.{.|.|f|	DISCO: datos distintos del cartucho (datos tabla_de_reparto_7953) (desde 0x78CA, 2 bytes)

; ======================================================================
; CODIGO 0x78d6..0x7908  (50 bytes)
; ======================================================================


bicho_01_arranca:
	call limpia_el_bicho		;78d6   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld (ix+006h),030h		;78d9   ; su velocidad
	ld (ix+007h),001h		;78dd
	ld (ix+00ah),009h		;78e1   ; su sprite, el 9
	ld (ix+00dh),080h		;78e5
	ld b,006h		;78e9
	ld hl,07908h		;78eb   ; mira si su columna es una de las seis de 0x7908
	ld a,(ix+005h)		;78ee
L_78F1:
	cp (hl)			;78f1
	jr z,L_78F8		;78f2
	inc hl			;78f4
	djnz L_78F1		;78f5
	ret			;78f7
L_78F8:
	ld a,006h		;78f8
	sub b			;78fa
	ld hl,0790eh		;78fb   ; y le pone el desvio que le toque, de la tira de 0x790E
	call suma_a_a_hl		;78fe   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(hl)			;7901
	ld (ix+009h),a		;7902
	jp sube_de_estado		;7905

; ----------------------------------------------------------------------
; DATOS dos_tramos_de_0x78EB: Los leen 0x78EB y 0x78FB
;   0x7908..0x7914  (12 bytes)
DATA_dos_tramos_de_0x78EB:
	defb 028h,050h,07fh,080h,0b0h,0d8h	; 7908
	defb 000h,005h,0fah,006h,0fbh,0ffh	; 790e

; ======================================================================
; CODIGO 0x7914..0x79ec  (216 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; LOS RECORRIDOS. Cada bicho lleva en (ix+6..9) su velocidad en 8.8 y en
; (ix+3),(ix+5) su posicion; el paso de cada cuadro es sumarle una a la
; otra. Los tirones de 0x7983 y 0x79A9 lo curvan hacia (ix+0x0C),(ix+0x0D),
; que es a donde va.
; ----------------------------------------------------------------------
bicho_01_persigue:
	ld c,000h		;7914
persigue_en_vertical:
	call tira_hacia_la_fila_c		;7916
mueve_y_suena:
	call suena_el_aleteo		;7919   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
mueve_y_dispara:
	call dispara_el_enemigo		;791c
mueve_al_bicho:
	push ix		;791f
L_7921:
	pop hl			;7921
	inc l			;7922   ; apunta a la posicion
	inc l			;7923
	ld d,h			;7924
	ld e,l			;7925
	inc e			;7926   ; y cuatro mas alla, a la velocidad
	inc e			;7927
	inc e			;7928
	inc e			;7929
	ld a,(de)			;792a   ; la fraccion de la vertical
	add a,(hl)			;792b
	ld (hl),a			;792c
	inc l			;792d
	inc e			;792e
	ld a,(de)			;792f   ; y la parte entera, con acarreo
	adc a,(hl)			;7930
	ld (hl),a			;7931
	cp 0a8h		;7932   ; entre 0xA8 y 0xE8 esta fuera de pantalla por abajo: se apaga
	jr c,L_793A		;7934
	cp 0e8h		;7936
	jr c,L_794B		;7938
L_793A:
	inc l			;793a   ; lo mismo con la horizontal
	inc e			;793b
	ld a,(de)			;793c
	add a,(hl)			;793d
	ld (hl),a			;793e
	inc l			;793f
	inc e			;7940
	ld a,(de)			;7941
	adc a,(hl)			;7942
	ld (hl),a			;7943
	sub 008h		;7944   ; y por los lados, tambien
	cp 0f0h		;7946
	ret c			;7948
	dec l			;7949
	dec l			;794a
L_794B:
	ld (hl),0e0h		;794b   ; fila 0xE0: aparcado
	dec l			;794d
	dec l			;794e
	dec l			;794f
	ld (hl),000h		;7950   ; y la ranura, libre
	ret			;7952
suena_el_aleteo:
	ld a,(0e02eh)		;7953   ; solo si no suena ya otra cosa en esa voz
	and a			;7956
	jr nz,L_796F		;7957
	ld a,(ix+010h)		;7959
	bit 0,a		;795c   ; alterna entre dos sonidos
	ld a,041h		;795e
	jr z,L_7964		;7960
	ld a,002h		;7962
L_7964:
	call 0c86bh		;7964   ; DISCO: al gancho (suena_2) en vez de `call pide_pieza`
	ld a,(ix+010h)		;7967
	xor 001h		;796a
	ld (ix+010h),a		;796c
L_796F:
	ld b,009h		;796f   ; y entre dos sprites, cada ocho cuadros
L_7971:
	ld a,(0e003h)		;7971
	bit 3,a		;7974
	jr z,L_7979		;7976
	inc b			;7978
L_7979:
	ld (ix+00ah),b		;7979
	ret			;797c
tira_hacia_la_fila:
	ld c,000h		;797d
	jr tira_hacia_la_fila_c		;797f
tira_hacia_la_fila_a_la_mitad:
	ld c,001h		;7981
tira_hacia_la_fila_c:
	ld a,(ix+005h)		;7983   ; lo que le falta para llegar
	sub (ix+00dh)		;7986
	ld e,a			;7989
	ld d,000h		;798a
	add a,a			;798c   ; con signo
	jr nc,L_7990		;798d
	dec d			;798f
L_7990:
	ld a,c			;7990
	and a			;7991
	jr z,L_7999		;7992
L_7994:
	sra e		;7994   ; partido por dos tantas veces como diga C
	dec a			;7996
	jr nz,L_7994		;7997
L_7999:
	ld l,(ix+008h)		;7999   ; y se le resta a la velocidad vertical: eso es la curva
	ld h,(ix+009h)		;799c
	and a			;799f
	sbc hl,de		;79a0
	ld (ix+008h),l		;79a2
	ld (ix+009h),h		;79a5
	ret			;79a8
tira_hacia_la_columna:
	ld c,000h		;79a9
	jr tira_hacia_la_columna_c		;79ab
tira_hacia_la_columna_a_la_mitad:
	ld c,001h		;79ad
tira_hacia_la_columna_c:
	ld a,(ix+003h)		;79af   ; igual, pero con la columna
	sub (ix+00ch)		;79b2
	ld e,a			;79b5
	ld d,000h		;79b6
	add a,a			;79b8
	jr nc,L_79BC		;79b9
	dec d			;79bb
L_79BC:
	ld a,c			;79bc
	and a			;79bd
	jr z,L_79C5		;79be
L_79C0:
	sra e		;79c0
	dec a			;79c2
	jr nz,L_79C0		;79c3
L_79C5:
	ld l,(ix+006h)		;79c5   ; la velocidad horizontal
	ld h,(ix+007h)		;79c8
	and a			;79cb
	sbc hl,de		;79cc   ; menos el tiron
	ld (ix+006h),l		;79ce
	ld (ix+007h),h		;79d1
	ret			;79d4
limpia_el_bicho:
	push ix		;79d5
	pop hl			;79d7
	ld a,006h		;79d8   ; desde (ix+6)
	call suma_a_a_hl		;79da
	ld d,h			;79dd
	ld e,l			;79de
	inc de			;79df
	ld bc,00009h		;79e0   ; nueve bytes a cero
	ld (hl),000h		;79e3
	ldir		;79e5
	ld (ix+00bh),001h		;79e7   ; y al estado 1
	ret			;79eb

; ----------------------------------------------------------------------
; DATOS subtabla_2_del_despacho: La subtabla 2 de tabla_de_tablas_del_despacho
;   (0x756A): 6 punteros a rutina (0x79F8, 0x7A36, 0x7BEB, 0x7C01, 0x7C17,
;   0x7C66); el codigo sigue donde apunta el primero
;   0x79ec..0x79f8  (12 bytes)
DATA_subtabla_2_del_despacho:
	defb 0f8h,079h,036h,07ah,0ebh,07bh,001h,07ch,017h,07ch,066h,07ch	; 79ec  .y6z.{.|.|f|	DISCO: datos distintos del cartucho (datos tabla_de_reparto_7A75) (desde 0x79EC, 2 bytes)

; ======================================================================
; CODIGO 0x79f8..0x7a3b  (67 bytes)
; ======================================================================


bicho_02_arranca:
	call limpia_el_bicho		;79f8   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld (ix+007h),002h		;79fb
	ld (ix+00ah),009h		;79ff
	ld a,(0e604h)		;7a03   ; la columna del muneco
	ld c,a			;7a06
	ld a,(ix+011h)		;7a07
	cp 0ffh		;7a0a   ; los que no van en formacion, la miran directamente
	jr z,L_7A17		;7a0c
	and 00fh		;7a0e
	ld hl,0e1f0h		;7a10   ; y los de formacion se quedan con la del primero, en (0xE1F0)
	jr nz,L_7A16		;7a13
	ld (hl),c			;7a15
L_7A16:
	ld c,(hl)			;7a16
L_7A17:
	ld a,c			;7a17
	cp 080h		;7a18   ; a la derecha del centro entra por un lado...
	ld bc,00380h		;7a1a
	ld de,02010h		;7a1d
	jr nc,L_7A28		;7a20
	ld bc,0fc80h		;7a22   ; ...y a la izquierda por el otro
	ld de,0e0f0h		;7a25
L_7A28:
	ld (ix+008h),c		;7a28   ; con su velocidad y su destino
	ld (ix+009h),b		;7a2b
	ld (ix+00dh),d		;7a2e
	ld (ix+005h),e		;7a31
	jr $+65		;7a34
bicho_02_persigue:
	ld c,001h		;7a36
	jp persigue_en_vertical		;7a38

; ----------------------------------------------------------------------
; DATOS subtabla_3_del_despacho: La subtabla 3 de tabla_de_tablas_del_despacho
;   (0x756A): 7 punteros a rutina (0x7A49, 0x7A7E, 0x7A97, 0x7BEB, 0x7C01,
;   0x7C17, 0x7C66); el codigo sigue donde apunta el primero
;   0x7a3b..0x7a49  (14 bytes)
DATA_subtabla_3_del_despacho:
	defb 049h,07ah,07eh,07ah,097h,07ah,0ebh,07bh,001h,07ch,017h,07ch,066h,07ch	; 7a3b  Iz~z.z.{.|.|f|	DISCO: datos distintos del cartucho (datos tabla_de_reparto_7AC4) (desde 0x7A3B, 2 bytes)

; ======================================================================
; CODIGO 0x7a49..0x7a9f  (86 bytes)
; ======================================================================


bicho_03_arranca:
	call limpia_el_bicho		;7a49   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld (ix+006h),0c0h		;7a4c   ; sube despacio
	ld (ix+007h),0ffh		;7a50
	ld (ix+00ah),009h		;7a54
	ld (ix+00ch),030h		;7a58   ; y va hacia la fila 0x30, columna 0x80: el centro de arriba
	ld (ix+00dh),080h		;7a5c
	ld a,(ix+005h)		;7a60
	cp 080h		;7a63   ; segun por que lado entre, se le da un empujon u otro
	ld b,003h		;7a65
	ld c,010h		;7a67
	jr c,L_7A6F		;7a69
	ld b,0fdh		;7a6b
	ld c,0f0h		;7a6d
L_7A6F:
	ld (ix+009h),b		;7a6f
	ld (ix+005h),c		;7a72
sube_de_estado:
	ld a,(ix+000h)		;7a75   ; con el estado a cero no hay bicho
	and a			;7a78
	ret z			;7a79
	inc (ix+000h)		;7a7a
	ret			;7a7d
bicho_03_vuela:
	call mueve_y_suena		;7a7e
	ld a,(ix+005h)		;7a81   ; cuando llega al centro...
	sub 080h		;7a84
	jr nc,L_7A8A		;7a86
	neg		;7a88
L_7A8A:
	cp 005h		;7a8a   ; ...a menos de cinco...
	ret nc			;7a8c
	ld (ix+006h),000h		;7a8d   ; ...se para en seco y cambia de estado
	ld (ix+007h),000h		;7a91
	jr sube_de_estado		;7a95
bicho_03_baja:
	call tira_hacia_la_columna_a_la_mitad		;7a97
	ld c,001h		;7a9a   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	jp persigue_en_vertical		;7a9c

; ----------------------------------------------------------------------
; DATOS subtabla_8_del_despacho: La subtabla 8 de tabla_de_tablas_del_despacho
;   (0x756A): 7 punteros a rutina (0x7AAD, 0x7ADC, 0x7AF8, 0x7BEB, 0x7C01,
;   0x7C17, 0x7C66); el codigo sigue donde apunta el primero
;   0x7a9f..0x7aad  (14 bytes)
DATA_subtabla_8_del_despacho:
	defb 0adh,07ah,0dch,07ah,0f8h,07ah,0ebh,07bh,001h,07ch,017h,07ch,066h,07ch	; 7a9f  .z.z.z.{.|.|f|

; ======================================================================
; CODIGO 0x7aad..0x7b2c  (127 bytes)
; ======================================================================


bicho_09_arranca:
	call limpia_el_bicho		;7aad   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld (ix+006h),030h		;7ab0
	ld (ix+007h),001h		;7ab4
	ld (ix+00ah),016h		;7ab8   ; su sprite, el 0x16
	ld a,(ix+005h)		;7abc
	cp 080h		;7abf   ; entra por arriba o por abajo segun de donde venga
	ld b,018h		;7ac1
	ld c,003h		;7ac3
	ld d,006h		;7ac5
	jr c,L_7ACF		;7ac7
	ld b,0e8h		;7ac9
	ld c,002h		;7acb
	ld d,0fah		;7acd
L_7ACF:
	ld (ix+00dh),b		;7acf
	ld (ix+005h),b		;7ad2
	ld (ix+000h),c		;7ad5
	ld (ix+009h),d		;7ad8
	ret			;7adb
bicho_09_baja:
	call bicho_09_se_mueve		;7adc
	ld a,(ix+005h)		;7adf
	cp 0e9h		;7ae2   ; al pasar de la fila 0xE9 da la vuelta
	ret c			;7ae4
	ld (ix+008h),000h		;7ae5
	ld (ix+009h),006h		;7ae9
	ld a,018h		;7aed
	ld (ix+005h),a		;7aef
	ld (ix+00dh),a		;7af2
	jp sube_de_estado		;7af5
bicho_09_sube:
	call bicho_09_se_mueve		;7af8   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(ix+005h)		;7afb
	cp 017h		;7afe   ; y al pasar de la 0x17, tambien
	ret nc			;7b00
	ld (ix+008h),000h		;7b01
	ld (ix+009h),0fah		;7b05
	ld a,0e8h		;7b09
	ld (ix+005h),a		;7b0b
	ld (ix+00dh),a		;7b0e
baja_de_estado:
	ld a,(ix+000h)		;7b11
	and a			;7b14
	ret z			;7b15
	dec (ix+000h)		;7b16
	ret			;7b19
bicho_09_se_mueve:
	call tira_hacia_la_fila		;7b1a
	ld a,(ix+009h)		;7b1d   ; el signo de la velocidad elige el sprite
	rla			;7b20
	ld a,016h		;7b21
	jr nc,L_7B26		;7b23
	inc a			;7b25
L_7B26:
	ld (ix+00ah),a		;7b26
	jp mueve_y_dispara		;7b29

; ----------------------------------------------------------------------
; DATOS subtabla_0_del_despacho: La subtabla 0 de tabla_de_tablas_del_despacho
;   (0x756A): 9 punteros a rutina (0x7B3E, 0x7B59, 0x7B76, 0x7B81, 0x791F,
;   0x7BEB, 0x7C01, 0x7C17, 0x7C66); el codigo sigue donde apunta el primero
;   0x7b2c..0x7b3e  (18 bytes)
DATA_subtabla_0_del_despacho:
	defb 03eh,07bh,059h,07bh,076h,07bh,081h,07bh,01fh,079h,0ebh,07bh,001h,07ch,017h,07ch	; 7b2c  >{Y{v{.{.y.{.|.|	DISCO: datos distintos del cartucho (datos tabla_de_reparto_7BB5) (desde 0x7B2C, 8 bytes)
	defb 066h,07ch	; 7b3c

; ======================================================================
; CODIGO 0x7b3e..0x7b9c  (94 bytes)
; ======================================================================


bicho_00_arranca:
	call limpia_el_bicho		;7b3e   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(ix+005h)		;7b41   ; por el lado por el que entre
	cp 080h		;7b44
	ld c,002h		;7b46
	jr c,L_7B4C		;7b48
	ld c,0feh		;7b4a
L_7B4C:
	ld (ix+009h),c		;7b4c
	ld (ix+007h),006h		;7b4f
	ld (ix+00ah),006h		;7b53   ; su sprite, el 6
	jr L_7B73		;7b57
bicho_00_baja:
	call mueve_al_bicho		;7b59
	ld a,(ix+003h)		;7b5c
	cp 008h		;7b5f   ; entre la columna 8 y la 0xC0
	ret c			;7b61
	cp 0c0h		;7b62
	ret nc			;7b64
	ld a,(0e602h)		;7b65   ; y a menos de 0x50 del muneco
	sub (ix+003h)		;7b68
	cp 050h		;7b6b
	ret nc			;7b6d
	ld a,020h		;7b6e   ; se queda 0x20 cuadros en el sitio
L_7B70:
	ld (ix+00eh),a		;7b70
L_7B73:
	jp sube_de_estado		;7b73
bicho_00_dispara:
	call cuenta_los_cuadros_del_bicho		;7b76   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ret nz			;7b79
	call L_75EA		;7b7a   ; suelta lo suyo
	ld a,008h		;7b7d   ; y ocho cuadros mas
	jr L_7B70		;7b7f
bicho_00_se_va:
	call cuenta_los_cuadros_del_bicho		;7b81
	ret nz			;7b84
	ld (ix+006h),000h		;7b85   ; sube deprisa
	ld (ix+007h),0fah		;7b89
	ld (ix+00ah),006h		;7b8d
	jr L_7B73		;7b91
cuenta_los_cuadros_del_bicho:
	ld b,007h		;7b93
	call L_7971		;7b95
	dec (ix+00eh)		;7b98   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ret			;7b9b

; ----------------------------------------------------------------------
; DATOS subtabla_4_del_despacho: La subtabla 4 de tabla_de_tablas_del_despacho
;   (0x756A): 7 punteros a rutina (0x7BAA, 0x7BBB, 0x7BE6, 0x7BEB, 0x7C01,
;   0x7C17, 0x7C66); el codigo sigue donde apunta el primero
;   0x7b9c..0x7baa  (14 bytes)
DATA_subtabla_4_del_despacho:
	defb 0aah,07bh,0bbh,07bh,0e6h,07bh,0ebh,07bh,001h,07ch,017h,07ch,066h,07ch	; 7b9c  .{.{.{.{.|.|f|

; ======================================================================
; CODIGO 0x7baa..0x7c6c  (194 bytes)
; ======================================================================


bicho_04_arranca:
	call limpia_el_bicho		;7baa   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld (ix+006h),050h		;7bad
	ld (ix+007h),002h		;7bb1
	ld (ix+00ah),00bh		;7bb5   ; su sprite, el 0x0B
L_7BB9:
	jr $-70		;7bb9
bicho_04_persigue:
	call bicho_04_se_mueve		;7bbb
	ld a,(ix+003h)		;7bbe
	cp 008h		;7bc1   ; entre la columna 8 y la 0xC0
	ret c			;7bc3
	cp 0c0h		;7bc4
	ret nc			;7bc6
	ld a,(0e602h)		;7bc7   ; y a menos de 0x50 del muneco
	sub (ix+003h)		;7bca
	cp 050h		;7bcd
	ret nc			;7bcf
	ld a,(0e604h)		;7bd0   ; se lanza hacia el, por arriba o por abajo
	cp (ix+005h)		;7bd3
	ld bc,0027fh		;7bd6
	jr nc,L_7BDE		;7bd9
	ld bc,0fd81h		;7bdb
L_7BDE:
	ld (ix+008h),c		;7bde
	ld (ix+009h),b		;7be1
	jr L_7BB9		;7be4
bicho_04_se_mueve:
	ld b,00bh		;7be6
	jp anima_y_dispara		;7be8   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)

; ----------------------------------------------------------------------
; LOS TRES ESTADOS DE MORIRSE, iguales para todos los bichos: cambian de
; sprite cada dos cuadros y descuentan (ix+0x0E) hasta el siguiente.
; ----------------------------------------------------------------------
muriendose_1:
	ld a,(0e003h)		;7beb
	bit 1,a		;7bee   ; el bit 1 del contador de cuadros alterna los dos sprites
	ld a,001h		;7bf0
	jr z,L_7BF5		;7bf2
	inc a			;7bf4
L_7BF5:
	ld (ix+00ah),a		;7bf5
	dec (ix+00eh)		;7bf8   ; y la cuenta de la agonia
	ret nz			;7bfb
	ld a,006h		;7bfc
	jp L_7B70		;7bfe
muriendose_2:
	ld a,(0e003h)		;7c01
	bit 1,a		;7c04
	ld a,002h		;7c06
	jr z,L_7C0B		;7c08
	inc a			;7c0a
L_7C0B:
	ld (ix+00ah),a		;7c0b
	dec (ix+00eh)		;7c0e
	ret nz			;7c11
	ld a,006h		;7c12
	jp L_7B70		;7c14
muriendose_3:
	ld a,(0e003h)		;7c17
	bit 1,a		;7c1a
	ld a,003h		;7c1c
	jr z,L_7C21		;7c1e
	xor a			;7c20
L_7C21:
	ld (ix+00ah),a		;7c21
	dec (ix+00eh)		;7c24
	ret nz			;7c27
	ld a,(0e600h)		;7c28
	cp 002h		;7c2b   ; si el muneco esta muriendose, no hay premio
	jr z,borra_al_bicho		;7c2d
	ld a,(ix+001h)		;7c2f
	bit 6,a		;7c32   ; los de formacion cuentan aparte
	jr z,borra_al_bicho		;7c34
	ld a,(ix+011h)		;7c36   ; cual de las cuatro formaciones
	rra			;7c39
	rra			;7c3a
	rra			;7c3b
	rra			;7c3c
	and 00fh		;7c3d
	ld hl,0e1e4h		;7c3f
	ld c,a			;7c42
	add a,a			;7c43
	add a,c			;7c44
	call suma_a_a_hl		;7c45
	ld a,(hl)			;7c48
	inc hl			;7c49
	inc (hl)			;7c4a   ; uno mas caido de esa formacion
	cp (hl)			;7c4b   ; y al caer todos, 0x1000 puntos
	jr nz,borra_al_bicho		;7c4c
	ld de,01000h		;7c4e
	call suma_puntos_bc		;7c51
	ld a,008h		;7c54
	ld (ix+00ah),004h		;7c56
	jp L_7B70		;7c5a
borra_al_bicho:
	ld (ix+000h),000h		;7c5d
	ld (ix+003h),0e0h		;7c61   ; y lo aparca en la fila 0xE0
	ret			;7c65
acaba_de_morirse:
	dec (ix+00eh)		;7c66
	ret nz			;7c69
	jr borra_al_bicho		;7c6a

; ----------------------------------------------------------------------
; DATOS subtabla_5_del_despacho: La subtabla 5 de tabla_de_tablas_del_despacho
;   (0x756A): 10 punteros a rutina (0x7C80, 0x7C9B, 0x7CBC, 0x7CD2, 0x7CEB,
;   0x7CFC, 0x7BEB, 0x7C01, 0x7C17, 0x7C66); el codigo sigue donde apunta el
;   primero
;   0x7c6c..0x7c80  (20 bytes)
DATA_subtabla_5_del_despacho:
	defb 080h,07ch,09bh,07ch,0bch,07ch,0d2h,07ch,0ebh,07ch,0fch,07ch,0ebh,07bh,001h,07ch	; 7c6c  .|.|.|.|.|.|.{.|	DISCO: datos distintos del cartucho (datos tabla_de_reparto_7CF5) (desde 0x7C6C, 6 bytes)
	defb 017h,07ch,066h,07ch	; 7c7c

; ======================================================================
; CODIGO 0x7c80..0x7d04  (132 bytes)
; ======================================================================


bicho_05_arranca:
	call limpia_el_bicho		;7c80   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld (ix+007h),003h		;7c83
	ld (ix+00ah),00dh		;7c87   ; su sprite, el 0x0D
	ld a,(ix+005h)		;7c8b
	cp 080h		;7c8e   ; entra por un lado o por el otro
	ld a,020h		;7c90
	jr c,L_7C96		;7c92
	ld a,0e0h		;7c94
L_7C96:
	ld (ix+005h),a		;7c96
	jr L_7CB9		;7c99
bicho_05_entra:
	call bicho_05_dispara		;7c9b   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(ix+003h)		;7c9e
	cp 0e0h		;7ca1   ; por debajo de la fila 0xE0 todavia no
	ret nc			;7ca3
	cp 050h		;7ca4   ; ni por encima de la 0x50
	ret c			;7ca6
	ld (ix+00ch),050h		;7ca7   ; y ahi se le manda a la fila 0x50, columna 0x70 o 0x90
	ld a,(ix+005h)		;7cab
	cp 080h		;7cae
	ld a,090h		;7cb0
	jr nc,L_7CB6		;7cb2
	ld a,070h		;7cb4
L_7CB6:
	ld (ix+00dh),a		;7cb6
L_7CB9:
	jp L_7B73		;7cb9
bicho_05_va_al_centro:
	call bicho_05_se_mueve		;7cbc   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(ix+003h)		;7cbf
	cp 04fh		;7cc2   ; al llegar a la fila 0x4F, al centro
	ret nc			;7cc4
	ld (ix+00dh),080h		;7cc5
L_7CC9:
	xor a			;7cc9
	ld (ix+008h),a		;7cca
	ld (ix+009h),a		;7ccd
	jr L_7CB9		;7cd0
bicho_05_baja:
	call bicho_05_se_mueve		;7cd2
	ld a,(ix+003h)		;7cd5   ; pasada la fila 0x50
	cp 050h		;7cd8
	ret c			;7cda
	ld a,(ix+005h)		;7cdb   ; se le manda al lado por el que entro
	cp 080h		;7cde
	ld a,070h		;7ce0
	jr nc,L_7CE6		;7ce2
	ld a,090h		;7ce4
L_7CE6:
	ld (ix+00dh),a		;7ce6
	jr L_7CC9		;7ce9
bicho_05_vuelve:
	call bicho_05_se_mueve		;7ceb
	ld a,(ix+003h)		;7cee
	cp 04fh		;7cf1
	ret nc			;7cf3
	jr L_7CC9		;7cf4
bicho_05_se_mueve:
	call tira_hacia_la_fila_a_la_mitad		;7cf6
	call tira_hacia_la_columna_a_la_mitad		;7cf9   ; DISCO: cambia en bicho_05_se_mueve; en el cartucho, `call tira_hacia_la_columna_a_la_mitad / ld b,00dh / call L_79FA`
bicho_05_dispara:
	ld b,00dh		;7cfc
anima_y_dispara:
	call L_7971		;7cfe
	jp mueve_y_dispara		;7d01

; ----------------------------------------------------------------------
; DATOS subtabla_6_del_despacho: La subtabla 6 de tabla_de_tablas_del_despacho
;   (0x756A): 6 punteros a rutina (0x7D10, 0x7D22, 0x7BEB, 0x7C01, 0x7C17,
;   0x7C66); el codigo sigue donde apunta el primero
;   0x7d04..0x7d10  (12 bytes)
DATA_subtabla_6_del_despacho:
	defb 010h,07dh,022h,07dh,0ebh,07bh,001h,07ch,017h,07ch,066h,07ch	; 7d04  .}"}.{.|.|f|

; ======================================================================
; CODIGO 0x7d10..0x7d26  (22 bytes)
; ======================================================================


bicho_06_arranca:
	call limpia_el_bicho		;7d10   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld (ix+006h),0a0h		;7d13
	ld (ix+00ah),00fh		;7d17   ; su sprite, el 0x0F
	ld (ix+00bh),005h		;7d1b
	jp L_7B73		;7d1f
bicho_06_se_mueve:
	ld b,00fh		;7d22   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	jr $-38		;7d24

; ----------------------------------------------------------------------
; DATOS subtabla_7_del_despacho: La subtabla 7 de tabla_de_tablas_del_despacho
;   (0x756A): 11 punteros a rutina (0x7D3C, 0x7D62, 0x7DA2, 0x7DC3, 0x7DD9,
;   0x7DEC, 0x7E01, 0x7BEB, 0x7C01, 0x7C17, 0x7C66); el codigo sigue donde
;   apunta el primero
;   0x7d26..0x7d3c  (22 bytes)
DATA_subtabla_7_del_despacho:
	defb 03ch,07dh,062h,07dh,0a2h,07dh,0c3h,07dh,0d9h,07dh,0ech,07dh,001h,07eh,0ebh,07bh	; 7d26  <}b}.}.}.}.}.~.{
	defb 001h,07ch,017h,07ch,066h,07ch	; 7d36

; ======================================================================
; CODIGO 0x7d3c..0x7d8a  (78 bytes)
; ======================================================================


bicho_07_arranca:
	call limpia_el_bicho		;7d3c   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld (ix+00ah),011h		;7d3f   ; su sprite, el 0x11
	ld (ix+014h),004h		;7d43   ; aguanta cuatro impactos
	ld (ix+015h),000h		;7d47
	ld a,(ix+005h)		;7d4b
	cp 080h		;7d4e   ; entra por un lado o por el otro, y (ix+0x10) se acuerda de cual
	ld a,020h		;7d50
	ld b,000h		;7d52
	jr c,L_7D59		;7d54
	ld a,0e0h		;7d56
	inc b			;7d58
L_7D59:
	ld (ix+005h),a		;7d59
	ld (ix+010h),b		;7d5c
	jp L_7B73		;7d5f
bicho_07_elige_velocidad:
	ld a,(ix+010h)		;7d62   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | segun el lado, una tabla u otra
	and a			;7d65
	ld hl,07d8ah		;7d66
	jr z,L_7D6E		;7d69
	ld hl,07d92h		;7d6b
L_7D6E:
	ld a,(ix+015h)		;7d6e   ; y (ix+0x15) dice cuantas vueltas lleva: cada una va mas deprisa
	push af			;7d71
	call palabra_de_tabla_doble		;7d72
	ld (ix+008h),e		;7d75
	ld (ix+009h),d		;7d78
	pop af			;7d7b
	ld hl,07d9ah		;7d7c   ; la velocidad vertical, de la tabla de 0x7D9A
	call palabra_de_tabla_doble		;7d7f   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld (ix+006h),e		;7d82
	ld (ix+007h),d		;7d85
	jr $+78		;7d88

; ----------------------------------------------------------------------
; DATOS tres_parejas_de_0x7DEF: del cartucho  Las leen 0x7DEF del cartucho,
;   0x7DF4 del cartucho y 0x7D7C
;   0x7d8a..0x7da2  (24 bytes)
DATA_tres_parejas_de_0x7DEF:
	defb 080h,001h,000h,002h,080h,002h,000h,003h	; 7d8a  ........
	defb 080h,0feh,000h,0feh,080h,0fdh,000h,0fdh	; 7d92  ........
	defb 060h,000h,090h,000h,0c0h,000h,000h,001h	; 7d9a  `.......

; ======================================================================
; CODIGO 0x7da2..0x7e22  (128 bytes)
; ======================================================================


bicho_07_cruza:
	ld b,011h		;7da2
	call anima_y_dispara		;7da4
	ld a,(ix+010h)		;7da7
	and a			;7daa
	ld a,(ix+005h)		;7dab
	jr nz,L_7DB5		;7dae
	cp 0e0h		;7db0   ; al llegar al otro lado
	ret c			;7db2
	jr L_7DB8		;7db3
L_7DB5:
	cp 021h		;7db5
	ret nc			;7db7
L_7DB8:
	ld a,(ix+010h)		;7db8
	xor 001h		;7dbb   ; da la vuelta
	ld (ix+010h),a		;7dbd
	jp baja_de_estado		;7dc0
bicho_07_tocado:
	ld de,00100h		;7dc3   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | cien puntos por impacto
	call suma_puntos_bc		;7dc6
	ld (ix+00ah),013h		;7dc9   ; y se pone a parpadear
	ld (ix+012h),002h		;7dcd
	ld a,006h		;7dd1
L_7DD3:
	ld (ix+00eh),a		;7dd3
L_7DD6:
	jp L_7B73		;7dd6
bicho_07_parpadea:
	dec (ix+00eh)		;7dd9
	ret nz			;7ddc
	inc (ix+00ah)		;7ddd   ; sube de sprite cada seis cuadros
	ld (ix+00eh),006h		;7de0
	dec (ix+012h)		;7de4
	ret nz			;7de7
	ld a,020h		;7de8
	jr L_7DD3		;7dea
bicho_07_recupera:
	dec (ix+00eh)		;7dec
	ret nz			;7def
	ld (ix+00ah),015h		;7df0
	ld (ix+012h),002h		;7df4
	ld a,009h		;7df8
	call 0c86bh		;7dfa   ; DISCO: al gancho (suena_2) en vez de `call pide_pieza` | con su sonido
	ld a,006h		;7dfd
	jr L_7DD3		;7dff
bicho_07_vuelve_a_su_sprite:
	dec (ix+00eh)		;7e01
	ret nz			;7e04
	dec (ix+00ah)		;7e05   ; baja de sprite cada seis cuadros
	ld (ix+00eh),006h		;7e08
	dec (ix+012h)		;7e0c
	ret nz			;7e0f
	ld a,(ix+015h)		;7e10   ; una vuelta mas, topada en cuatro
	inc a			;7e13
	cp 004h		;7e14
	jr c,L_7E1A		;7e16
	ld a,004h		;7e18
L_7E1A:
	ld (ix+015h),a		;7e1a
	ld (ix+000h),002h		;7e1d   ; y a cruzar otra vez
	ret			;7e21

; ----------------------------------------------------------------------
; DATOS subtabla_9_del_despacho: La subtabla 9 de tabla_de_tablas_del_despacho
;   (0x756A): 7 punteros a rutina (0x7E30, 0x7E41, 0x7E75, 0x7BEB, 0x7C01,
;   0x7C17, 0x7C66); el codigo sigue donde apunta el primero
;   0x7e22..0x7e30  (14 bytes)
DATA_subtabla_9_del_despacho:
	defb 030h,07eh,041h,07eh,075h,07eh,0ebh,07bh,001h,07ch,017h,07ch,066h,07ch	; 7e22  0~A~u~.{.|.|f|	DISCO: datos distintos del cartucho (datos tabla_de_reparto_7EAB) (desde 0x7E22, 6 bytes)

; ======================================================================
; CODIGO 0x7e30..0x7e94  (100 bytes)
; ======================================================================


bicho_09_arranca_b:
	call limpia_el_bicho		;7e30   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
L_7E33:
	ld (ix+007h),001h		;7e33
	ld (ix+00ah),018h		;7e37   ; su sprite, el 0x18
	ld (ix+00bh),003h		;7e3b   ; aguanta tres impactos
	jr L_7E72		;7e3f
bicho_09_se_acerca:
	call bicho_09_dispara_y_se_mueve		;7e41
	ld a,(ix+003h)		;7e44
	cp 0c0h		;7e47   ; por debajo de la columna 0xC0
	ret nc			;7e49
	ld a,(0e602h)		;7e4a   ; y a menos de 0x40 del muneco
	sub (ix+003h)		;7e4d
	cp 040h		;7e50
	ret nc			;7e52
	ld a,(ix+005h)		;7e53   ; se lanza de lado y se queda 0x30 cuadros asi
	cp 080h		;7e56
	ld bc,00120h		;7e58
	jr c,L_7E60		;7e5b
	ld bc,0fee0h		;7e5d
L_7E60:
	ld (ix+008h),c		;7e60
	ld (ix+009h),b		;7e63
	xor a			;7e66   ; y se queda quieto
	ld (ix+006h),a		;7e67
	ld (ix+007h),a		;7e6a
	ld a,030h		;7e6d   ; 0x30 cuadros asi
	ld (ix+00eh),a		;7e6f
L_7E72:
	jp sube_de_estado		;7e72
bicho_09_se_lanza:
	call bicho_09_dispara_y_se_mueve		;7e75   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	dec (ix+00eh)		;7e78   ; pasados los 0x30 cuadros
	ret nz			;7e7b
	xor a			;7e7c
	ld (ix+008h),a		;7e7d
	ld (ix+009h),a		;7e80
	ld (ix+006h),080h		;7e83   ; vuelve a bajar
	ld (ix+007h),001h		;7e87
	ret			;7e8b
bicho_09_dispara_y_se_mueve:
	call dispara_el_enemigo		;7e8c
L_7E8F:
	ld b,018h		;7e8f   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	jp anima_y_mueve		;7e91

; ----------------------------------------------------------------------
; DATOS subtabla_10_del_despacho: La subtabla 10 de
;   tabla_de_tablas_del_despacho (0x756A): 8 punteros a rutina (0x7EA4,
;   0x7EDB, 0x7F0E, 0x7F48, 0x7BEB, 0x7C01, 0x7C17, 0x7C66); el codigo sigue
;   donde apunta el primero
;   0x7e94..0x7ea4  (16 bytes)
DATA_subtabla_10_del_despacho:
	defb 0a4h,07eh,0dbh,07eh,00eh,07fh,048h,07fh,0ebh,07bh,001h,07ch,017h,07ch,066h,07ch	; 7e94  .~.~..H..{.|.|f|

; ======================================================================
; CODIGO 0x7ea4..0x7f50  (172 bytes)
; ======================================================================


bicho_10_arranca:
	call limpia_el_bicho		;7ea4   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld (ix+006h),000h		;7ea7
	ld (ix+007h),002h		;7eab
	ld (ix+00ah),01ah		;7eaf   ; su sprite, el 0x1A
	ld (ix+00ch),050h		;7eb3
	ld a,(ix+005h)		;7eb7
	cp 080h		;7eba   ; entra por el lado que le toque, con su destino
	ld bc,0fa80h		;7ebc
	ld d,0b0h		;7ebf
	ld e,0f0h		;7ec1
	jr c,L_7ECC		;7ec3
	ld bc,00580h		;7ec5
	ld d,050h		;7ec8
	ld e,010h		;7eca
L_7ECC:
	ld (ix+005h),e		;7ecc
	ld (ix+008h),c		;7ecf
	ld (ix+009h),b		;7ed2
	ld (ix+00dh),d		;7ed5
L_7ED8:
	jp L_7E72		;7ed8
bicho_10_baja:
	call tira_hacia_la_fila		;7edb   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld b,01ah		;7ede
	call anima_y_dispara		;7ee0
	ld a,(ix+003h)		;7ee3
	cp 038h		;7ee6   ; al llegar a la fila 0x38
	ret c			;7ee8
	ld (ix+00ch),068h		;7ee9   ; se le manda al centro
	ld (ix+00dh),080h		;7eed
	ld a,(ix+005h)		;7ef1
	cp 080h		;7ef4
	ld bc,00480h		;7ef6
	jr nc,L_7EFE		;7ef9
	ld bc,0fb80h		;7efb
L_7EFE:
	ld (ix+006h),000h		;7efe
	ld (ix+007h),001h		;7f02
	ld (ix+008h),c		;7f06
	ld (ix+009h),b		;7f09
	jr L_7ED8		;7f0c
bicho_10_va_al_centro:
	call tira_hacia_la_fila		;7f0e
	call tira_hacia_la_columna		;7f11   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld b,01ah		;7f14
	call anima_y_dispara		;7f16
	ld a,(ix+003h)		;7f19
	cp 038h		;7f1c   ; por encima de la fila 0x38
	ret nc			;7f1e
	ld a,(ix+005h)		;7f1f   ; se le manda al lado contrario
	cp 080h		;7f22
	ld a,050h		;7f24
	ld bc,0fb20h		;7f26
	jr nc,L_7F30		;7f29
	ld a,0b0h		;7f2b
	ld bc,004e0h		;7f2d
L_7F30:
	ld (ix+00dh),a		;7f30   ; su destino
	ld (ix+00ch),050h		;7f33
	ld (ix+006h),000h		;7f37   ; y sube despacio
	ld (ix+007h),0feh		;7f3b
	ld (ix+008h),c		;7f3f
	ld (ix+009h),b		;7f42
	jp L_7E72		;7f45
bicho_10_se_va:
	call tira_hacia_la_fila		;7f48   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld b,01ah		;7f4b
	jp anima_y_dispara		;7f4d

; ----------------------------------------------------------------------
; DATOS subtabla_11_del_despacho: La subtabla 11 de
;   tabla_de_tablas_del_despacho (0x756A): 6 punteros a rutina (0x7F5C,
;   0x791C, 0x7BEB, 0x7C01, 0x7C17, 0x7C66); el codigo sigue donde apunta el
;   primero
;   0x7f50..0x7f5c  (12 bytes)
DATA_subtabla_11_del_despacho:
	defb 05ch,07fh,01ch,079h,0ebh,07bh,001h,07ch,017h,07ch,066h,07ch	; 7f50  \..y.{.|.|f|

; ======================================================================
; CODIGO 0x7f5c..0x7f77  (27 bytes)
; ======================================================================


bicho_11_arranca:
	call limpia_el_bicho		;7f5c   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld (ix+00ah),005h		;7f5f   ; su sprite, el 5
	ld a,(0e003h)		;7f63   ; una de las cuatro columnas de 0x7F77, por el contador de cuadros
	rra			;7f66
	rra			;7f67
	and 003h		;7f68
	ld hl,07f77h		;7f6a   ; DISCO: cambia en bicho_11_arranca; en el cartucho, `ld hl,08000h / call suma_a_a_hl / ld l,(hl)`
	call suma_a_a_hl		;7f6d
	ld l,(hl)			;7f70
	call angulo_a_la_columna_l		;7f71   ; el angulo hasta ahi
	jp pon_la_velocidad_del_angulo		;7f74

; ----------------------------------------------------------------------
; DATOS cuatro_columnas: Las cuatro columnas (0xB0, 0x90, 0x70, 0x50) de las
;   que 0x7F6A escoge una por el contador de cuadros (0xE003 / 4, de 0 a 3),
;   para angulo_a_la_columna_l
;   0x7f77..0x7f7b  (4 bytes)
DATA_cuatro_columnas:
	defb 0b0h,090h,070h,050h	; 7f77

; ----------------------------------------------------------------------
; DATOS subtabla_12_del_despacho: La subtabla 12 de
;   tabla_de_tablas_del_despacho (0x756A): 8 punteros a rutina (0x7F8B,
;   0x7FBB, 0x7FED, 0x800B, 0x7BEB, 0x7C01, 0x7C17, 0x7C66); el codigo sigue
;   donde apunta el primero
;   0x7f7b..0x7f8b  (16 bytes)
DATA_subtabla_12_del_despacho:
	defb 08bh,07fh,0bbh,07fh,0edh,07fh,00bh,080h,0ebh,07bh,001h,07ch,017h,07ch,066h,07ch	; 7f7b  .........{.|.|f|

; ======================================================================
; CODIGO 0x7f8b..0x8013  (136 bytes)
; ======================================================================


bicho_12_arranca:
	call limpia_el_bicho		;7f8b   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld (ix+006h),080h		;7f8e
	ld (ix+00ah),01ch		;7f92   ; su sprite, el 0x1C
	ld (ix+00ch),010h		;7f96
	ld (ix+012h),000h		;7f9a
	ld a,(ix+005h)		;7f9e   ; entra por un lado o por el otro
	cp 080h		;7fa1
	ld a,010h		;7fa3
	ld bc,00100h		;7fa5
	jr c,L_7FAF		;7fa8
	ld a,0f0h		;7faa
	ld bc,0ff00h		;7fac
L_7FAF:
	ld (ix+005h),a		;7faf
	ld (ix+008h),c		;7fb2
	ld (ix+009h),b		;7fb5
L_7FB8:
	jp L_7E72		;7fb8
bicho_12_serpentea:
	call tira_hacia_la_columna		;7fbb   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call bicho_12_se_mueve		;7fbe
	ld a,(ix+012h)		;7fc1   ; el destino vertical sube 0x20 dieciseisavos por cuadro
	add a,020h		;7fc4
	ld (ix+012h),a		;7fc6
	jr nc,L_7FCE		;7fc9
	inc (ix+00ch)		;7fcb
L_7FCE:
	ld a,(ix+003h)		;7fce
	cp 060h		;7fd1   ; pasada la fila 0x60
	ret nc			;7fd3
	ld a,(ix+005h)		;7fd4
	cp 018h		;7fd7   ; y cerca de un borde, se le da la vuelta
	jr nc,L_7FE0		;7fd9
	ld bc,00100h		;7fdb
	jr L_7FE6		;7fde
L_7FE0:
	cp 0e8h		;7fe0
	ret c			;7fe2
	ld bc,0ff00h		;7fe3
L_7FE6:
	ld (ix+008h),c		;7fe6
	ld (ix+009h),b		;7fe9
	ret			;7fec
bicho_12_apunta_al_muneco:
	call angulo_al_muneco		;7fed
pon_la_velocidad_del_angulo:
	call seno_y_coseno		;7ff0   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | seno y coseno del angulo
	ld h,b			;7ff3
	ld l,c			;7ff4
	add hl,hl			;7ff5   ; el coseno por ocho: la velocidad horizontal
	add hl,hl			;7ff6
	add hl,hl			;7ff7
	ld (ix+006h),l		;7ff8
	ld (ix+007h),h		;7ffb
	ld h,d			;7ffe
	ld l,e			;7fff
	add hl,hl			;8000   ; y el seno por cinco: la vertical
	add hl,hl			;8001
	add hl,de			;8002
	ld (ix+008h),l		;8003
	ld (ix+009h),h		;8006
	jr L_7FB8		;8009
bicho_12_se_mueve:
	ld b,01ch		;800b
anima_y_mueve:
	call L_7971		;800d
	jp mueve_al_bicho		;8010   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)

; ----------------------------------------------------------------------
; DATOS subtabla_13_del_despacho: La subtabla 13 de
;   tabla_de_tablas_del_despacho (0x756A): 7 punteros a rutina (0x8021,
;   0x802F, 0x805A, 0x7BEB, 0x7C01, 0x7C17, 0x7C66); el codigo sigue donde
;   apunta el primero
;   0x8013..0x8021  (14 bytes)
DATA_subtabla_13_del_despacho:
	defb 021h,080h,02fh,080h,05ah,080h,0ebh,07bh,001h,07ch,017h,07ch,066h,07ch	; 8013  !./.Z..{.|.|f|

; ======================================================================
; CODIGO 0x8021..0x807f  (94 bytes)
; ======================================================================


bicho_13_arranca:
	call limpia_el_bicho		;8021   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld (ix+00ah),01eh		;8024   ; su sprite, el 0x1E
	ld (ix+010h),001h		;8028
	jp apunta_al_muneco_y_arranca		;802c   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
bicho_13_espera:
	call bicho_13_se_mueve		;802f
	ld a,(ix+010h)		;8032
	rra			;8035   ; con el bit 0 a cero se hace invisible
	jr c,L_803C		;8036
	ld (ix+00ah),000h		;8038
L_803C:
	call hay_alguna_ranura_de_disparo_libre		;803c   ; y sale cuando hay ranura de disparo libre
	ld b,000h		;803f
	jr nc,L_8044		;8041
	inc b			;8043
L_8044:
	ld a,(ix+010h)		;8044
	and 001h		;8047   ; hasta que cambia si hay hueco
	xor b			;8049
	ret z			;804a
	ld a,(ix+010h)		;804b
	xor 001h		;804e
	ld (ix+010h),a		;8050
	ld (ix+00eh),008h		;8053
	jp L_7E72		;8057
bicho_13_sale:
	call bicho_13_se_mueve		;805a   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(ix+00eh)		;805d
	bit 0,a		;8060   ; y parpadea mientras sale
	jr z,L_8068		;8062
	ld (ix+00ah),000h		;8064
L_8068:
	dec (ix+00eh)		;8068
	ret nz			;806b
	jp baja_de_estado		;806c
bicho_13_se_mueve:
	ld b,01eh		;806f   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call anima_y_dispara		;8071
	ld a,(0e003h)		;8074
	and 03eh		;8077   ; y suena cada 64 cuadros
	ret nz			;8079
	ld a,008h		;807a
	jp 0c86bh		;807c   ; DISCO: la misma instruccion que en la ROM, con el destino recolocado (el disco lleva el codigo en otro orden): `jp 0490ch` -> `jp 0c86bh`

; ----------------------------------------------------------------------
; DATOS subtabla_14_del_despacho: La subtabla 14 de
;   tabla_de_tablas_del_despacho (0x756A): 6 punteros a rutina (0x808B,
;   0x8099, 0x7BEB, 0x7C01, 0x7C17, 0x7C66); el codigo sigue donde apunta el
;   primero
;   0x807f..0x808b  (12 bytes)
DATA_subtabla_14_del_despacho:
	defb 08bh,080h,099h,080h,0ebh,07bh,001h,07ch,017h,07ch,066h,07ch	; 807f  .....{.|.|f|

; ======================================================================
; CODIGO 0x808b..0x809e  (19 bytes)
; ======================================================================


bicho_14_arranca:
	call limpia_el_bicho		;808b   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld (ix+006h),080h		;808e
	ld (ix+00ah),020h		;8092   ; su sprite, el 0x20
	jp L_7E72		;8096
bicho_14_se_mueve:
	ld b,020h		;8099   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	jp anima_y_dispara		;809b

; ----------------------------------------------------------------------
; DATOS subtabla_15_del_despacho: La subtabla 15 de
;   tabla_de_tablas_del_despacho (0x756A): 9 punteros a rutina (0x80B0,
;   0x80CC, 0x80D1, 0x80F8, 0x812C, 0x7BEB, 0x7C01, 0x7C17, 0x7C66); el codigo
;   sigue donde apunta el primero
;   0x809e..0x80b0  (18 bytes)
DATA_subtabla_15_del_despacho:
	defb 0b0h,080h,0cch,080h,0d1h,080h,0f8h,080h,02ch,081h,0ebh,07bh,001h,07ch,017h,07ch	; 809e  ........,..{.|.|
	defb 066h,07ch	; 80ae

; ======================================================================
; CODIGO 0x80b0..0x81c7  (279 bytes)
; ======================================================================


bicho_15_arranca:
	call limpia_el_bicho		;80b0   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld (ix+00ah),022h		;80b3   ; su sprite, el 0x22
apunta_al_muneco_y_arranca:
	call angulo_al_muneco		;80b7   ; el angulo hasta el muneco
	call seno_y_coseno		;80ba   ; su seno y su coseno
	ld (ix+006h),c		;80bd
	ld (ix+007h),b		;80c0
	ld (ix+008h),e		;80c3
	ld (ix+009h),d		;80c6
L_80C9:
	jp L_7E72		;80c9
bicho_15_se_mueve:
	ld b,022h		;80cc   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	jp anima_y_dispara		;80ce
bicho_15_se_parte_en_dos:
	call limpia_el_bicho		;80d1
	ld (ix+009h),0f9h		;80d4   ; uno sube
	ld (ix+00eh),004h		;80d8
	call L_80C9		;80dc   ; y se busca ranura para el otro
	push ix		;80df   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	push ix		;80e1
	call busca_ranura_de_enemigo		;80e3
	pop hl			;80e6
	jr nz,L_80F5		;80e7
	push ix		;80e9
	pop de			;80eb
	ld bc,00020h		;80ec   ; que es una copia de los 0x20 bytes de este
	ldir		;80ef
	ld (ix+009h),007h		;80f1   ; pero bajando
L_80F5:
	pop ix		;80f5
	ret			;80f7
bicho_15_rebota:
	call bicho_15_se_mueve_b		;80f8
	ld a,(ix+005h)		;80fb
	ld b,a			;80fe
	cp 018h		;80ff   ; topado por arriba en 0x18...
	jr nc,L_8105		;8101
	ld b,018h		;8103
L_8105:
	cp 0e8h		;8105   ; ...y por abajo en 0xE7
	jr c,L_810B		;8107
	ld b,0e7h		;8109
L_810B:
	ld (ix+005h),b		;810b
	dec (ix+00eh)		;810e   ; y al acabar la cuenta, apunta al muneco al doble de velocidad
	ret nz			;8111
	call angulo_al_muneco		;8112   ; el angulo hasta el muneco
	call seno_y_coseno		;8115   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld h,b			;8118
	ld l,c			;8119
	add hl,hl			;811a   ; al doble
	ld (ix+006h),l		;811b
	ld (ix+007h),h		;811e
	ld h,d			;8121
	ld l,e			;8122
	add hl,hl			;8123
	ld (ix+008h),l		;8124
	ld (ix+009h),h		;8127
	jr L_80C9		;812a
bicho_15_se_mueve_b:
	ld b,024h		;812c
	jp anima_y_dispara		;812e

; ----------------------------------------------------------------------
; ====================================================================
; LOS DISPAROS DEL ENEMIGO. Ocho ranuras de 0x10 bytes desde 0xE200, y
; sus sprites en 0xE358. (iy+0) es el estado: 1 volando, 2 saliendo y
; 3 el especial.
; ====================================================================
; ----------------------------------------------------------------------
haz_los_disparos_del_enemigo:
	ld a,(0e3b0h)		;8131
	or a			;8134   ; en la pantalla del jefe...
	jr z,L_8140		;8135
	ld a,(0e065h)		;8137   ; ...solo las fases 1 y 3 los tienen
	cp 001h		;813a
	ret z			;813c
	cp 003h		;813d
	ret z			;813f
L_8140:
	xor a			;8140
	ld (0e0c1h),a		;8141
	ld iy,0e200h		;8144   ; las ocho ranuras
L_8148:
	ld hl,disparo_del_enemigo_siguiente		;8148   ; se empuja el remate, que pasa a la ranura siguiente
	push hl			;814b   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(iy+000h)		;814c
	dec a			;814f
	jp z,disparo_del_enemigo_volando		;8150
	dec a			;8153
	jp z,mueve_un_disparo_del_enemigo		;8154
	dec a			;8157
	jp z,disparo_del_enemigo_saliendo		;8158
	jp aparca_este_disparo		;815b
disparo_del_enemigo_siguiente:
	ld de,00010h		;815e
	add iy,de		;8161
	ld hl,0e0c1h		;8163
	inc (hl)			;8166
	ld a,(hl)			;8167
	cp 008h		;8168   ; hasta las ocho
	ret nc			;816a
	jr L_8148		;816b
aparca_este_disparo:
	ld (iy+002h),0e0h		;816d
	ld a,(0e0c1h)		;8171   ; su sprite, tambien aparcado
	add a,a			;8174
	add a,a			;8175
	ld hl,0e358h		;8176
	add a,l			;8179
	ld l,a			;817a
	ld (hl),0e0h		;817b
	ret			;817d
disparo_del_enemigo_volando:
	call pinta_un_disparo_del_enemigo		;817e
	call mueve_un_disparo_del_enemigo		;8181   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	push iy		;8184
	jp L_7921		;8186
disparo_del_enemigo_saliendo:
	dec (iy+00dh)		;8189   ; la cuenta de la salida
	jp m,apaga_este_disparo		;818c
	ld b,(iy+00dh)		;818f
	ld a,(0e0c1h)		;8192
	add a,a			;8195
	add a,a			;8196
	ld hl,0e358h		;8197   ; su sprite
	add a,l			;819a
	ld l,a			;819b
	ld a,(iy+003h)		;819c
	ld (hl),a			;819f
	inc l			;81a0
	ld a,(iy+005h)		;81a1
	ld (hl),a			;81a4
	inc l			;81a5
	ld a,b			;81a6
	add a,a			;81a7
	ld de,081c7h		;81a8   ; y la pareja [patron][color] de la tabla de 0x81C7
	add a,e			;81ab
	ld e,a			;81ac
	jr nc,L_81B0		;81ad
	inc d			;81af
L_81B0:
	ex de,hl			;81b0
	ldi		;81b1   ; la pareja [patron][color]
	ldi		;81b3
	dec e			;81b5
	dec e			;81b6
	ld a,(de)			;81b7   ; el patron 0x44 va cinco pixeles mas abajo
	dec e			;81b8
	dec e			;81b9
	cp 044h		;81ba   ; el patron 0x44 se pinta cinco pixeles mas abajo
	ret nz			;81bc
	ld a,(de)			;81bd
	add a,005h		;81be
	ld (de),a			;81c0
	ret			;81c1
apaga_este_disparo:
	ld (iy+000h),000h		;81c2
	ret			;81c6

; ----------------------------------------------------------------------
; DATOS tabla_de_0x81A8: Pareja [patron][color] por fotograma del disparo que
;   sale; 0x81A8 la indexa con la cuenta de salida
;   0x81c7..0x81d5  (14 bytes)
DATA_tabla_de_0x81A8:
	defb 054h,008h	; 81c7
	defb 054h,000h	; 81c9
	defb 054h,008h	; 81cb
	defb 050h,008h	; 81cd
	defb 044h,00ah	; 81cf
	defb 050h,008h	; 81d1
	defb 044h,00ah	; 81d3

; ======================================================================
; CODIGO 0x81d5..0x8237  (98 bytes)
; ======================================================================


cuantos_disparos_del_enemigo_caben:
	ld a,(0e0c3h)		;81d5   ; el tope, de (0xE0C3)
	ld d,a			;81d8
	ld hl,0e200h		;81d9
	ld bc,00800h		;81dc   ; las ocho ranuras
L_81DF:
	ld a,(hl)			;81df
	or a			;81e0
	jr nz,L_81E8		;81e1
	inc c			;81e3   ; se cuentan las vacias
	ld a,c			;81e4
	cp d			;81e5
	ccf			;81e6
	ret c			;81e7
L_81E8:
	ld a,010h		;81e8
	add a,l			;81ea
	ld l,a			;81eb
	djnz L_81DF		;81ec
	ret			;81ee
pinta_un_disparo_del_enemigo:
	ld a,(0e0c1h)		;81ef   ; su sprite, cuatro bytes por ranura
	add a,a			;81f2
	add a,a			;81f3
	ld de,0e358h		;81f4
	add a,e			;81f7
	ld e,a			;81f8
	push iy		;81f9
	pop hl			;81fb
	inc l			;81fc   ; la fila y la columna
	inc l			;81fd
	inc l			;81fe
	ldi		;81ff
	inc hl			;8201
	ldi		;8202
	ld a,(iy+00ah)		;8204   ; el patron
	ld (de),a			;8207
	inc de			;8208
	ld a,00fh		;8209   ; y el color, blanco
	ld (de),a			;820b
	ld a,(iy+001h)		;820c   ; los tipos 6 y 12 tienen animacion
	cp 006h		;820f
	jr z,L_8216		;8211
	cp 00ch		;8213
	ret nz			;8215
L_8216:
	and 002h		;8216   ; el tipo 12 alterna cuatro dibujos y el 6, ocho
	add a,a			;8218
	ld b,a			;8219
	inc (iy+00dh)		;821a   ; su contador de animacion
	ld a,(iy+001h)		;821d
	cp 006h		;8220
	ld a,(iy+00dh)		;8222
	jr z,L_8228		;8225
	rra			;8227
L_8228:
	and 003h		;8228
	add a,b			;822a
	ld hl,08237h		;822b   ; su patron sale de la tabla de 0x8237
	add a,l			;822e
	ld l,a			;822f
	jr nc,L_8233		;8230
	inc h			;8232
L_8233:
	dec de			;8233
	ldi		;8234
	ret			;8236

; ----------------------------------------------------------------------
; DATOS ocho_bytes_de_0x822B: Los ocho patrones con los que se animan los
;   disparos de los tipos 6 y 12; 0x822B los indexa
;   0x8237..0x823f  (8 bytes)
DATA_ocho_bytes_de_0x822B:
	defb 0a8h,0b4h,0b0h,0ach,064h,068h,06ch,070h	; 8237  ....dhlp

; ======================================================================
; CODIGO 0x823f..0x8278  (57 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; SOLTAR UN DISPARO DE ENEMIGO. Se llena la ranura con la posicion del
; bicho que lo tira y el patron que le toca a su tipo.
; ----------------------------------------------------------------------
suelta_un_disparo_del_enemigo:
	inc (iy+000h)		;823f
	push iy		;8242
	pop hl			;8244
	inc l			;8245
	ld a,(0e0c6h)		;8246   ; el tipo, de (0xE0C6)
	ld (hl),a			;8249
	inc l			;824a
	inc l			;824b
	ld e,(ix+003h)		;824c   ; la fila del bicho
	ld (hl),e			;824f
	inc l			;8250
	inc l			;8251
	ld d,(ix+005h)		;8252   ; y la columna
	ld (hl),d			;8255
	push iy		;8256
	pop de			;8258
	ld a,00ah		;8259
	add a,e			;825b
	ld e,a			;825c
	ld a,(iy+001h)		;825d
	dec a			;8260
	ld hl,08278h		;8261   ; el patron de su tipo, de la tabla de 0x8278
	add a,l			;8264
	ld l,a			;8265
	jr nc,L_8269		;8266
	inc h			;8268
L_8269:
	ldi		;8269
	ld a,00fh		;826b   ; en blanco
	ld (de),a			;826d
	ld a,(iy+001h)		;826e   ; salvo el tipo 11, que va en rojo
	cp 00bh		;8271
	ret nz			;8273
	ld a,008h		;8274
	ld (de),a			;8276
	ret			;8277

; ----------------------------------------------------------------------
; DATOS tabla_de_0x8261: El patron de cada tipo de disparo de enemigo; 0x8261
;   indexa con (iy+1) menos uno
;   0x8278..0x8286  (14 bytes)
DATA_tabla_de_0x8261:
	defb 074h,058h,058h,060h,060h,064h,058h	; 8278
	defb 060h,000h,084h,084h,090h,098h,098h	; 827f

; ======================================================================
; CODIGO 0x8286..0x83c5  (319 bytes)
; ======================================================================


mueve_un_disparo_del_enemigo:
	ld a,(0e600h)		;8286
	cp 002h		;8289   ; con el muneco muriendose, nada
	ret nc			;828b
	push iy		;828c
	pop ix		;828e
L_8290:
	ld a,(0e60ch)		;8290   ; (0xE60C) es el escudo: 1 lo para, 2 lo devuelve
	and a			;8293
	jr z,L_829C		;8294
	dec a			;8296
	jr z,el_escudo_lo_para		;8297
	dec a			;8299
	jr z,mira_si_el_disparo_choca_con_otro		;829a
L_829C:
	call toca_el_disparo_del_enemigo_al_muneco		;829c   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | mira si le da al muneco
	jr c,mira_si_el_disparo_choca_con_otro		;829f
	ld (iy+000h),000h		;82a1   ; y se apaga
	ld (iy+003h),0e0h		;82a5
	ld a,(0e60ch)		;82a9
	cp 003h		;82ac
	ret z			;82ae
mata_al_muneco:
	ld hl,0e600h		;82af
	ld a,002h		;82b2   ; ya estaba muriendose
	cp (hl)			;82b4
	ret z			;82b5
	ld (hl),a			;82b6
	ld a,090h		;82b7   ; 0x90 cuadros de agonia
	ld (0e60bh),a		;82b9
	ld a,0aeh		;82bc   ; y su sonido
	jp 0c86bh		;82be   ; DISCO: al gancho (suena_2) en vez de `jp pide_pieza`
el_escudo_lo_para:
	call caja_del_disparo_del_muneco		;82c1
	ld a,(0e602h)		;82c4   ; la caja del escudo, alrededor del muneco
	sub 009h		;82c7
	ld (0e0d0h),a		;82c9
	ld a,(0e604h)		;82cc
	ld (0e0d1h),a		;82cf
	ld de,00810h		;82d2
	call se_cruzan_las_cajas		;82d5   ; si lo toca
	jr c,L_829C		;82d8   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,011h		;82da   ; suena el rebote
	call 0c86bh		;82dc
	xor a			;82df   ; y el disparo se apaga
	ld (ix+000h),a		;82e0
	ld (ix+003h),0e0h		;82e3
	ld a,(iy+001h)		;82e7
	cp 007h		;82ea
	ld hl,0e60fh		;82ec
	ld a,(hl)			;82ef
	ld b,001h		;82f0   ; el escudo se gasta: uno de los tipos rapidos gasta cuatro
	jr c,L_82F6		;82f2
	ld b,004h		;82f4
L_82F6:
	sub b			;82f6
	ld (hl),a			;82f7
	ret p			;82f8
	xor a			;82f9
	ld (hl),a			;82fa
	ld (0e60ch),a		;82fb   ; y al agotarse, fuera
	ret			;82fe
mira_si_el_disparo_choca_con_otro:
	ld a,(0e3b0h)		;82ff
	cp 004h		;8302   ; en la pantalla del jefe pasada la fase 4, no
	ret nc			;8304
	ld a,(iy+001h)		;8305
	cp 006h		;8308   ; solo el tipo 6 se puede tumbar
	ret nz			;830a
	ld hl,0e620h		;830b   ; las tres ranuras de disparo del muneco
	ld a,(hl)			;830e
	rla			;830f
	jr c,L_831A		;8310
	call toca_el_disparo_al_disparo_del_enemigo		;8312
	ld hl,0e625h		;8315
	jr nc,L_8338		;8318
L_831A:
	ld hl,0e630h		;831a
	ld a,(hl)			;831d   ; la segunda ranura
	rla			;831e
	jr c,L_8329		;831f
	call toca_el_disparo_al_disparo_del_enemigo		;8321
	ld hl,0e635h		;8324
	jr nc,L_8338		;8327
L_8329:
	ld hl,0e640h		;8329
	ld a,(hl)			;832c   ; y la tercera
	rla			;832d
	jr c,L_8353		;832e
	call toca_el_disparo_al_disparo_del_enemigo		;8330
	ld hl,0e645h		;8333
	jr c,L_8353		;8336
L_8338:
	ld a,(hl)			;8338   ; el arma partida por dos
	srl a		;8339
	cp 003h		;833b
	jr nc,L_8346		;833d
	dec l			;833f
	dec l			;8340
	dec l			;8341
	dec l			;8342
	dec l			;8343
	set 7,(hl)		;8344
L_8346:
	ld a,04dh		;8346   ; suena el rebote
	call 0c828h		;8348   ; DISCO: al gancho (suena) en vez de `call pide_pieza_si_la_escena_lo_permite`
	ld (ix+000h),003h		;834b   ; y el disparo se pone a morirse
	ld (ix+00dh),007h		;834f
L_8353:
	push ix		;8353
	pop iy		;8355
	ret			;8357

; ----------------------------------------------------------------------
; SENO Y COSENO DE UN ANGULO. El angulo va de 0 a 255 y se parte en
; cuatro cuadrantes; dentro de cada uno, las tablas de 0x83C5 y 0x8406
; -una vuelta de coseno escalada a 255 y otra a 128- se leen hacia
; delante para el coseno y hacia atras, entrando por 0x40 - k, para el
; seno. Devuelve BC y DE, y ademas los deja en (0xE0CF).
; ----------------------------------------------------------------------
seno_y_coseno:
	ld b,a			;8358
	ld c,000h		;8359
	cp 041h		;835b   ; primer cuadrante
	jr c,L_8375		;835d
	inc c			;835f
	cp 080h		;8360   ; segundo: el angulo se refleja
	jr nc,L_8369		;8362
	ld a,080h		;8364
	sub b			;8366
	jr L_8375		;8367
L_8369:
	inc c			;8369
	cp 0c0h		;836a   ; tercero
	jr nc,L_8372		;836c
	sub 080h		;836e
	jr L_8375		;8370
L_8372:
	inc c			;8372   ; y cuarto
	neg		;8373
L_8375:
	ld b,a			;8375
	ex af,af'			;8376
	ld a,b			;8377
	ex af,af'			;8378
	ld hl,083c5h		;8379   ; el coseno, con la tabla de 255
	add a,l			;837c
	ld l,a			;837d
	jr nc,L_8381		;837e
	inc h			;8380
L_8381:
	ld d,000h		;8381
	ld e,(hl)			;8383
	ld a,c			;8384
	sub 001h		;8385   ; en los cuadrantes 1 y 2 cambia de signo
	cp 002h		;8387
	ld a,e			;8389
	jr nc,L_838F		;838a
	dec d			;838c
	neg		;838d
L_838F:
	ld e,a			;838f
	ld hl,083c5h		;8390   ; y el seno, entrando por 0x40 - k
	ld a,040h		;8393
	sub b			;8395
	add a,l			;8396
	ld l,a			;8397
	jr nc,L_839B		;8398
	inc h			;839a
L_839B:
	ld b,000h		;839b   ; el signo
	ld a,c			;839d
	cp 002h		;839e   ; los cuadrantes 0 y 1 lo llevan cambiado
	ld a,(hl)			;83a0
	jr nc,L_83A6		;83a1
	dec b			;83a3
	neg		;83a4
L_83A6:
	ld c,a			;83a6
	exx			;83a7
	ex af,af'			;83a8
	ld b,a			;83a9
	ld hl,08406h		;83aa   ; lo mismo con la tabla de 128
	add a,l			;83ad
	ld l,a			;83ae
	jr nc,L_83B2		;83af
	inc h			;83b1
L_83B2:
	ld d,(hl)			;83b2
	ld hl,08406h		;83b3   ; y el seno, entrando por 0x40 - k
	ld a,040h		;83b6
	sub b			;83b8
	add a,l			;83b9
	ld l,a			;83ba
	jr nc,L_83BE		;83bb
	inc h			;83bd
L_83BE:
	ld e,(hl)			;83be
	ld (0e0cfh),de		;83bf   ; y las dos parejas quedan en (0xE0CF)
	exx			;83c3
	ret			;83c4

; ----------------------------------------------------------------------
; DATOS tabla_de_coseno_de_255: 65 entradas: 255 * cos(k * 90/64), o sea un
;   cuadrante. 0x8358 la indexa con el angulo doblado por 0x8379 y 0x8390 -una
;   para el coseno y otra, entrando por 0x40 - k, para el seno-. El ajuste es
;   exacto: la desviacion media contra la funcion es de 0,48 y la maxima de
;   4,03... salvo UNA. Ver abajo
;   0x83c5..0x8406  (65 bytes)
DATA_tabla_de_coseno_de_255:
	defb 0ffh,0ffh,0ffh,0ffh,0feh,0feh,0fdh,0fch,0fbh,0f9h,0f8h,0f6h,0f4h,0f3h,0f1h,0eeh	; 83c5  ................
	defb 0ech,0eah,0e7h,0e4h,0e1h,0deh,0dch,0d9h,0d4h,0d1h,0cdh,0c9h,0c5h,0c1h,0bdh,0b9h	; 83d5  ................
	defb 0b5h,0b0h,0abh,0a7h,0a2h,09dh,098h,093h,08eh,088h,083h,07eh,078h,073h,069h,067h	; 83e5  ...........~xsig
	defb 061h,05ch,056h,050h,04ah,044h,03eh,038h,02eh,02bh,02fh,01fh,019h,012h,00ch,006h	; 83f5  a\VPJD>8.+/.....
	defb 001h	; 8405

; ----------------------------------------------------------------------
; DATOS tabla_de_coseno_de_128: Otras 65: 128 * cos(k * 90/64). La misma
;   receta en 0x83AA y 0x83B3. Desviacion media 1,73 y maxima 3,78, salvo una
;   0x8406..0x8447  (65 bytes)
DATA_tabla_de_coseno_de_128:
	defb 080h,07fh,07fh,07fh,07fh,07fh,07eh,07eh,07dh,07ch,07ch,07bh,074h,079h,078h,077h	; 8406  ......~~}||{tyxw
	defb 075h,074h,073h,071h,070h,06eh,06dh,06bh,069h,067h,066h,064h,062h,05fh,05dh,05bh	; 8416  utsqpnmkigfdb_][
	defb 059h,057h,054h,052h,04fh,04dh,04ah,048h,045h,042h,040h,03dh,03ah,037h,034h,031h	; 8426  YWTROMJHEB@=:741
	defb 02eh,02bh,028h,025h,022h,01fh,01ch,019h,016h,013h,00fh,00ch,009h,006h,003h,001h	; 8436  .+(%"...........
	defb 000h	; 8446

; ----------------------------------------------------------------------
; DATOS tabla_de_tangentes_de_ocho: Ocho palabras que 0x8526 del cartucho
;   recorre con `ld b,040h` bajando de ocho en ocho: es la tabla de tangentes
;   gruesa, la que usa 0x845D para sacar el angulo entre dos puntos
;   0x8447..0x8457  (16 bytes)
DATA_tabla_de_tangentes_de_ocho:
	defw 004f6h,00266h,0017dh,000ffh,000aah,00069h,00032h,00000h	; 8447

; ======================================================================
; CODIGO 0x8457..0x8553  (252 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; EL ANGULO DE 0 A 255 ENTRE EL MUNECO Y UN BICHO. Los dos catetos en
; valor absoluto, el cociente por 0x84E0 y la busqueda en la tabla de
; ----------------------------------------------------------------------
angulo_al_muneco:
	ld a,(0e602h)		;8457
	add a,008h		;845a
	ld l,a			;845c
angulo_a_la_columna_l:
	ld a,(0e604h)		;845d   ; la fila del muneco
	add a,008h		;8460
	ld h,a			;8462
	ld d,001h		;8463   ; el signo, de momento positivo
	ld a,l			;8465   ; el cateto horizontal, con su signo en D
	add a,008h		;8466
	sub (ix+003h)		;8468
	ld b,000h		;846b
	jr z,L_8476		;846d
	ld b,a			;846f
	jr nc,L_8476		;8470
	dec d			;8472
	neg		;8473
	ld b,a			;8475
L_8476:
	ld a,h			;8476   ; y el vertical, con el suyo en E
	add a,008h		;8477   ; el cateto vertical
	sub (ix+005h)		;8479
	ld e,000h		;847c
	ld c,000h		;847e
	jr z,L_8489		;8480
	ld c,a			;8482   ; con su signo en E
	jr nc,L_8489		;8483
	inc e			;8485
	neg		;8486
	ld c,a			;8488
L_8489:
	ld a,d			;8489   ; los dos signos dan el cuadrante
	add a,e			;848a
	cp 001h		;848b
	jr nz,L_8494		;848d
	dec d			;848f
	jr nz,L_8494		;8490
	ld a,003h		;8492
L_8494:
	ld d,a			;8494
	ld l,b			;8495
	ld h,000h		;8496
	ld b,c			;8498
	push de			;8499
	call divide_con_fraccion		;849a   ; el cociente
	ld hl,08447h		;849d   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | y se busca en la tabla, bajando de ocho en ocho
	ld b,040h		;84a0
L_84A2:
	ld a,(hl)			;84a2   ; la entrada siguiente de la tabla
	inc hl			;84a3
	push hl			;84a4
	ld h,(hl)			;84a5
	ld l,a			;84a6
	and a			;84a7
	sbc hl,de		;84a8   ; hasta que se queda por debajo
	pop hl			;84aa
	jr c,L_84B4		;84ab
	inc hl			;84ad
	ld a,b			;84ae
	sub 008h		;84af
	ld b,a			;84b1
	jr nz,L_84A2		;84b2
L_84B4:
	pop de			;84b4
	dec d			;84b5   ; el cuadrante decide como se cuenta el angulo
	jr nz,L_84BE		;84b6
	ld a,040h		;84b8
	sub b			;84ba
	add a,040h		;84bb
	ret			;84bd
L_84BE:
	dec d			;84be
	jr nz,L_84C5		;84bf
	ld a,080h		;84c1
	add a,b			;84c3
	ret			;84c4
L_84C5:
	ld a,b			;84c5
	dec d			;84c6
	ret nz			;84c7
	neg		;84c8
	ret			;84ca

; ----------------------------------------------------------------------
; LA DIVISION. HL entre B, ocho vueltas de restar y desplazar: el
; cociente sale en L y el resto en H.
; ----------------------------------------------------------------------
divide_hl_entre_b:
	ld c,008h		;84cb
	xor a			;84cd
L_84CE:
	adc hl,hl		;84ce   ; se dobla el dividendo
	ld a,h			;84d0
	jr c,L_84D6		;84d1
	cp b			;84d3   ; y si cabe, se resta
	jr c,L_84D9		;84d4
L_84D6:
	sub b			;84d6
	ld h,a			;84d7
	xor a			;84d8
L_84D9:
	ccf			;84d9
	dec c			;84da
	jr nz,L_84CE		;84db
	rl l		;84dd   ; el ultimo bit del cociente
	ret			;84df

; ----------------------------------------------------------------------
; DIVIDIR CON OCHO BITS DE FRACCION. Devuelve en DE el cociente de L
; entre B con la parte entera en D y la fraccion en E; con B a cero,
; devuelve 0xFFFF, que es el infinito de esta aritmetica.
; ----------------------------------------------------------------------
divide_con_fraccion:
	ld a,b			;84e0
	or a			;84e1
	jr z,L_84F2		;84e2   ; con divisor cero, infinito
	ld de,00000h		;84e4
	call divide_hl_entre_b		;84e7   ; la parte entera
	ld d,l			;84ea   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld l,000h		;84eb
	call divide_hl_entre_b		;84ed   ; y con el resto, otra vuelta: la fraccion
	ld e,l			;84f0
	ret			;84f1
L_84F2:
	dec a			;84f2
	ld d,a			;84f3
	ld e,a			;84f4
	ret			;84f5
suelta_una_rafaga:
	ld hl,085d3h		;84f6
	ld (0e0c7h),hl		;84f9   ; la lista de parejas de 0x85D3, para el tipo que la use
	ld a,b			;84fc
	ld (0e0c6h),a		;84fd   ; el tipo de rafaga
	ld hl,086beh		;8500   ; cuantos disparos suelta, de la tabla de 0x86BE
	dec a			;8503
	add a,l			;8504
	ld l,a			;8505
	jr nc,L_8509		;8506
	inc h			;8508
L_8509:
	ld a,(hl)			;8509
	ld (0e0c3h),a		;850a
	call angulo_al_muneco		;850d   ; el angulo hasta el muneco
	ld hl,0e0c2h		;8510
	ld (hl),a			;8513
	inc l			;8514
	ld b,(hl)			;8515
	inc l			;8516
	xor a			;8517
	ld (hl),a			;8518
	call cuantos_disparos_del_enemigo_caben		;8519   ; y solo si caben todos
	ret nc			;851c
	ld a,(0e0c6h)		;851d
	cp 005h		;8520   ; los tipos 5 y 10 abren el abanico hacia atras
	jr z,L_8528		;8522
	cp 00ah		;8524
	jr nz,L_8537		;8526
L_8528:
	ld hl,0e0c2h		;8528   ; el angulo y el numero de disparo
	ld b,(hl)			;852b
	inc l			;852c
	ld a,(hl)			;852d
	add a,a			;852e   ; por seis: el abanico se abre hacia atras
	ld c,a			;852f
	add a,a			;8530
	add a,c			;8531
	sub b			;8532
	neg		;8533
	dec l			;8535
	ld (hl),a			;8536
L_8537:
	xor a			;8537
	ld (0e0c1h),a		;8538
	ld iy,0e200h		;853b   ; las ocho ranuras
L_853F:
	ld a,(iy+000h)		;853f
	or a			;8542
	jr nz,$+52		;8543
	ld hl,0856fh		;8545   ; se empuja el remate
	push hl			;8548   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call suelta_un_disparo_del_enemigo		;8549   ; se llena la ranura
	ld a,(0e0c6h)		;854c
	dec a			;854f
	call reparte_por_tabla		;8550   ; y el tipo decide el angulo de ESTE disparo

; ----------------------------------------------------------------------
; DATOS tabla_de_saltos_8553: Tabla de saltos de la despachadora 0x4046 tras
;   el call de 0x8550: 14 punteros a rutinas (0x8586, 0x85BD, 0x85BD, 0x85BD,
;   0x85B6, 0x85BD, 0x85C3, 0x85BD, 0x85BD, 0x85AD, 0x85BD, 0x85EB, 0x85BD,
;   0x85BD)
;   0x8553..0x856f  (28 bytes)
DATA_tabla_de_saltos_8553:
	defb 086h,085h,0bdh,085h,0bdh,085h,0bdh,085h,0b6h,085h,0bdh,085h,0c3h,085h,0bdh,085h	; 8553  ................
	defb 0bdh,085h,0adh,085h,0bdh,085h,0ebh,085h,0bdh,085h,0bdh,085h	; 8563  ............

; ======================================================================
; CODIGO 0x856f..0x859d  (46 bytes)
; ======================================================================


disparo_de_la_rafaga_siguiente:
	ld hl,0e0c4h		;856f
	inc (hl)			;8572   ; uno mas soltado
	ld a,(hl)			;8573
	dec l			;8574
	cp (hl)			;8575   ; hasta los que pedia la rafaga
	ret z			;8576
salta_a_la_ranura_siguiente:
	ld de,00010h		;8577   ; la ranura siguiente
	add iy,de		;857a
	ld hl,0e0c1h		;857c
	inc (hl)			;857f
	ld a,(hl)			;8580   ; hasta las ocho
	cp 008h		;8581
	ret z			;8583
	jr $-69		;8584
rafaga_01_por_octantes:
	ld a,(0e0c2h)		;8586   ; el nibble alto del angulo: uno de dieciseis
	rra			;8589
	rra			;858a
	rra			;858b
	rra			;858c
	and 00fh		;858d
	ld de,0859dh		;858f   ; y su velocidad, de la tabla de 0x859D
	add a,e			;8592
	ld e,a			;8593
	jr nc,L_8597		;8594
	inc d			;8596
L_8597:
	ld a,(de)			;8597
	ld (iy+00ah),a		;8598
	jr $+34		;859b

; ----------------------------------------------------------------------
; DATOS dieciseis_bytes_de_0x858F: La velocidad de cada uno de los dieciseis
;   octantes; 0x858F indexa con el nibble alto del angulo
;   0x859d..0x85ad  (16 bytes)
DATA_dieciseis_bytes_de_0x858F:
	defb 08ch,088h,088h,00ch,00ch,080h,080h,07ch,07ch,078h,078h,074h,074h,090h,090h,08ch	; 859d  .......||xxtt...

; ======================================================================
; CODIGO 0x85ad..0x85d3  (38 bytes)
; ======================================================================


rafaga_10_abre_diez_grados:
	ld hl,0e0c2h		;85ad
	ld a,(hl)			;85b0
	add a,00ah		;85b1
	ld (hl),a			;85b3
	jr rafaga_por_el_angulo		;85b4
rafaga_05_abre_dieciseis:
	ld hl,0e0c2h		;85b6
	ld a,(hl)			;85b9
	add a,010h		;85ba
	ld (hl),a			;85bc
rafaga_por_el_angulo:
	call pon_la_velocidad_de_la_rafaga		;85bd   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
L_85C0:
	jp guarda_la_velocidad_del_disparo		;85c0
rafaga_07_por_la_lista:
	ld hl,(0e0c7h)		;85c3   ; la pareja siguiente de 0x85D3
	ld c,(hl)			;85c6   ; la velocidad horizontal
	inc hl			;85c7
	ld b,(hl)			;85c8
	inc hl			;85c9
	ld e,(hl)			;85ca   ; y la vertical
	inc hl			;85cb
	ld d,(hl)			;85cc
	inc hl			;85cd
	ld (0e0c7h),hl		;85ce
	jr L_85C0		;85d1

; ----------------------------------------------------------------------
; DATOS doce_parejas_de_0x857F: del cartucho  Doce parejas [velocidad
;   horizontal][vertical] que 0x85C3 va sacando una por disparo
;   0x85d3..0x85eb  (24 bytes)
DATA_doce_parejas_de_0x857F:
	defb 000h,0fdh	; 85d3
	defb 000h,000h	; 85d5
	defb 080h,0feh	; 85d7
	defb 040h,0feh	; 85d9
	defb 080h,001h	; 85db
	defb 040h,0feh	; 85dd
	defb 000h,003h	; 85df
	defb 000h,000h	; 85e1
	defb 080h,001h	; 85e3
	defb 0c0h,001h	; 85e5
	defb 080h,0feh	; 85e7
	defb 0c0h,001h	; 85e9

; ======================================================================
; CODIGO 0x85eb..0x8603  (24 bytes)
; ======================================================================


rafaga_12_en_abanico:
	ld a,(0e0c4h)		;85eb
	ld hl,08603h		;85ee   ; el desvio de este disparo, de la tabla de 0x8603
	call suma_a_a_hl		;85f1   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(hl)			;85f4
	add a,(iy+005h)		;85f5
	ld (iy+005h),a		;85f8
	ld bc,00300h		;85fb   ; y todos con la misma velocidad
	ld de,00000h		;85fe
	jr $-65		;8601

; ----------------------------------------------------------------------
; DATOS tabla_de_0x8677: El desvio de cada disparo del abanico; 0x85EE indexa
;   con los que lleva sueltos (con sus punteros recolocados)
;   0x8603..0x862c  (41 bytes)
DATA_tabla_de_0x8677:
	defb 0ebh,015h,03ah,0c2h,0e0h,047h,03eh,020h	; 8603  ..:..G>
	defb 090h,0edh,044h,047h,0ddh,07eh,001h,0e6h	; 860b  ..DG.~..
	defb 0f0h,0feh,010h,028h,00dh,03ah,003h,0e0h	; 8613  ...(.:..
	defb 01fh,04fh,03ah,005h,0e1h,081h,0e6h,03fh	; 861b  .O:....?
	defb 080h,047h,078h,032h,0c2h,0e0h,0cdh,058h	; 8623  .Gx2...X
	defb 083h	; 862b

; ======================================================================
; CODIGO 0x862c..0x86a2  (118 bytes)
; ======================================================================


pon_la_velocidad_de_la_rafaga:
	ld a,(0e0c2h)		;862c   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call seno_y_coseno		;862f   ; seno y coseno del angulo
	ld a,(iy+001h)		;8632
	dec a			;8635
	add a,a			;8636
	ld hl,086a2h		;8637   ; la velocidad de su tipo, de la tabla de 0x86A2
	add a,l			;863a
	ld l,a			;863b
	jr nc,L_863F		;863c
	inc h			;863e
L_863F:
	ld a,(0e068h)		;863f   ; con (0xE068) puesto, o de la fase 4 arriba, van mas deprisa
	and a			;8642
	jr nz,L_864C		;8643
	ld a,(0e062h)		;8645
	cp 004h		;8648
	jr c,L_864D		;864a
L_864C:
	inc hl			;864c
L_864D:
	ld a,(hl)			;864d
	and 00fh		;864e
	dec a			;8650   ; la velocidad 2 es la de 0x8675, la 3 la de 0x8668
	dec a			;8651
	jr z,L_8675		;8652
	dec a			;8654
	jr z,L_8668		;8655
	sla c		;8657   ; y las demas, por cuatro
	rl b		;8659
	sla c		;865b
	rl b		;865d
	sla e		;865f
	rl d		;8661
	sla e		;8663
	rl d		;8665
	ret			;8667
L_8668:
	ld h,b			;8668   ; la 3: por tres
	ld l,c			;8669
	add hl,hl			;866a
	add hl,bc			;866b   ; mas uno: por tres
	ld b,h			;866c
	ld c,l			;866d
	ld h,d			;866e
	ld l,e			;866f
	add hl,hl			;8670
	add hl,de			;8671
	ld d,h			;8672
	ld e,l			;8673
	ret			;8674
L_8675:
	ld a,(hl)			;8675   ; la 2: por dos, y con el bit 7 se le suma el resto de (0xE0CE)
	ld h,b			;8676   ; por dos: el paso horizontal
	ld l,c			;8677
	add hl,hl			;8678
	ld b,h			;8679
	ld c,l			;867a
	ld h,d			;867b
	ld l,e			;867c
	add hl,hl			;867d   ; y el vertical
	ld d,h			;867e
	ld e,l			;867f
	rla			;8680   ; con el bit 7 puesto, ademas se le suma el resto
	ret nc			;8681
	ld a,(0e0ceh)		;8682
	ld l,a			;8685
	ld h,000h		;8686
	add hl,bc			;8688
	ld b,h			;8689
	ld c,l			;868a
	ld a,(0e0cfh)		;868b
	ld l,a			;868e
	ld h,000h		;868f
	add hl,de			;8691
	ld d,h			;8692
	ld e,l			;8693
	ret			;8694
guarda_la_velocidad_del_disparo:
	ld (iy+006h),c		;8695
	ld (iy+007h),b		;8698
	ld (iy+008h),e		;869b
	ld (iy+009h),d		;869e
	ret			;86a1

; ----------------------------------------------------------------------
; DATOS dos_tramos_de_0x8500: Los leen 0x8500 y 0x86C0 del cartucho
;   0x86a2..0x86cc  (42 bytes)
DATA_dos_tramos_de_0x8500:
	defb 003h,004h,082h,003h,002h,082h,003h,004h,003h,004h,002h,082h,003h,004h	; 86a2  ..............
	defb 004h,004h,000h,000h,004h,004h,003h,003h,004h,004h,004h,004h,004h,004h	; 86b0  ..............
	defb 001h,001h,001h,001h,004h,001h,006h,001h,001h,007h,001h,002h,001h,001h	; 86be  ..............

; ======================================================================
; CODIGO 0x86cc..0x873b  (111 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; LAS CAJAS. Cada choque compara dos rectangulos: uno lo monta la rutina
; que corresponda -la del bicho, la del muneco, la del disparo- y el
; otro, la de enfrente; 0x884A decide si se cruzan.
; ----------------------------------------------------------------------
toca_el_bicho_al_muneco:
	call caja_del_bicho		;86cc
	call caja_del_muneco		;86cf   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	jp se_cruzan_las_cajas		;86d2
toca_el_decorado_al_muneco:
	call caja_del_decorado_de_la_fase		;86d5
L_86D8:
	call caja_del_muneco		;86d8
	jp se_cruzan_las_cajas		;86db
toca_el_disparo_al_bicho:
	ld a,(ix+003h)		;86de
	cp 0d0h		;86e1   ; entre la fila 0xD0 y la 0xFA no se puede tocar
	jr c,L_86E9		;86e3
	cp 0fah		;86e5
	jr c,L_86F4		;86e7
L_86E9:
	inc l			;86e9
	inc l			;86ea
	call caja_de_lo_apuntado_por_hl		;86eb
	call caja_del_bicho		;86ee   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	jp se_cruzan_las_cajas		;86f1
L_86F4:
	scf			;86f4
	ret			;86f5
toca_el_disparo_del_enemigo_al_muneco:
	call caja_del_muneco		;86f6
	call caja_del_disparo_del_muneco		;86f9
	jp se_cruzan_las_cajas		;86fc
toca_el_disparo_al_disparo_del_enemigo:
	ld a,(hl)			;86ff   ; con el bit 7 puesto la ranura esta vacia
	rla			;8700
	jr c,L_86F4		;8701
	inc l			;8703
	inc l			;8704
	call caja_de_lo_apuntado_por_hl		;8705
	call caja_del_disparo_del_muneco		;8708   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	jp se_cruzan_las_cajas		;870b
toca_el_disparo_a_la_puerta:
	inc l			;870e
	inc l			;870f
	call caja_de_lo_apuntado_por_hl		;8710
	call caja_del_disparo_del_enemigo		;8713
	jp se_cruzan_las_cajas		;8716
caja_del_bicho:
	push de			;8719
	ld a,(ix+001h)		;871a
	and 00fh		;871d   ; su tipo, por cuatro
	add a,a			;871f
	add a,a			;8720
	ld hl,0873bh		;8721   ; la tabla de 0x873B: [ajuste y][ajuste x][alto][ancho]
	add a,l			;8724
	ld l,a			;8725
	jr nc,L_8729		;8726
	inc h			;8728
L_8729:
	ld a,(ix+003h)		;8729
	add a,(hl)			;872c   ; la fila del bicho mas el ajuste
	ld e,a			;872d
	inc hl			;872e
	ld a,(ix+005h)		;872f   ; la columna
	add a,(hl)			;8732
	ld d,a			;8733
	inc hl			;8734
	ld b,(hl)			;8735   ; y el alto y el ancho
	inc hl			;8736
	ld c,(hl)			;8737
	ex de,hl			;8738
	pop de			;8739
	ret			;873a

; ----------------------------------------------------------------------
; DATOS dieciseis_por_cuatro: 0x8721 indexa con cuatro bits y multiplica por
;   cuatro: dieciseis entradas de cuatro bytes, sesenta y cuatro justos
;   0x873b..0x877b  (64 bytes)
DATA_dieciseis_por_cuatro:
	defb 0fah,0fah,00ch,00ch	; 873b
	defb 0fch,0fbh,008h,00ah	; 873f
	defb 0fch,0fbh,008h,00ah	; 8743
	defb 0fch,0fbh,008h,00ah	; 8747
	defb 0fah,0fah,00ch,00ch	; 874b
	defb 0fbh,0fah,00ah,00ah	; 874f
	defb 0fah,0fah,00ch,00ch	; 8753
	defb 0fah,0fch,00ah,008h	; 8757
	defb 0feh,0fch,008h,008h	; 875b
	defb 0fah,0fah,00ch,00ch	; 875f
	defb 0fch,0fch,008h,008h	; 8763
	defb 0fbh,0fbh,00ah,00ah	; 8767
	defb 0fah,0fah,00ch,00ch	; 876b
	defb 0fbh,0fah,00ah,00ah	; 876f
	defb 0fbh,0fbh,00ah,00ah	; 8773
	defb 0fbh,0fbh,00ah,00ah	; 8777

; ======================================================================
; CODIGO 0x877b..0x87af  (52 bytes)
; ======================================================================


caja_del_disparo_del_enemigo:
	ld a,(ix+006h)		;877b
	add a,004h		;877e   ; cuatro a la derecha
	ld l,a			;8780
	ld a,(ix+007h)		;8781
	add a,001h		;8784   ; y uno abajo
	ld h,a			;8786
	ld bc,0080eh		;8787
	ret			;878a
caja_del_decorado_de_la_fase:
	ld iy,0e3d0h		;878b
	ld a,(0e065h)		;878f   ; la fase decide la caja, de la tabla de 0x87AF
	and 00fh		;8792
	ld hl,087afh		;8794
	add a,a			;8797
	add a,a			;8798
	add a,l			;8799
	ld l,a			;879a
	jr nc,L_879E		;879b
	inc h			;879d
L_879E:
	ld c,(hl)			;879e   ; el alto y el ancho de la caja
	inc hl			;879f
	ld b,(hl)			;87a0
	inc hl			;87a1
	ld a,(iy+003h)		;87a2   ; mas la posicion del jefe
	add a,(hl)			;87a5
	ld e,a			;87a6
	inc hl			;87a7
	ld a,(iy+005h)		;87a8
	add a,(hl)			;87ab
	ld h,a			;87ac
	ld l,e			;87ad
	ret			;87ae

; ----------------------------------------------------------------------
; DATOS tabla_de_0x8794: Cuatro bytes por fase -alto, ancho y los dos
;   desplazamientos- con la caja del decorado; 0x8794 indexa con (0xE065)
;   0x87af..0x87cf  (32 bytes)
DATA_tabla_de_0x8794:
	defb 024h,024h,002h,002h,01ah,020h,0fch,0fbh	; 87af  $$... ..
	defb 008h,008h,010h,010h,01ah,020h,003h,0f7h	; 87b7  ..... ..
	defb 024h,020h,00dh,002h,024h,025h,008h,002h	; 87bf  $ ..$%..
	defb 00ch,00ch,0fah,0fah,020h,020h,008h,008h	; 87c7  ....  ..

; ======================================================================
; CODIGO 0x87cf..0x87e8  (25 bytes)
; ======================================================================


caja_del_disparo_del_muneco:
	ld a,(ix+001h)		;87cf
	dec a			;87d2
	and 00fh		;87d3
	ld hl,087e8h		;87d5   ; la tabla de 0x87E8, doce parejas [alto][ancho]
	add a,a			;87d8
	add a,l			;87d9
	ld l,a			;87da
	jr nc,L_87DE		;87db
	inc h			;87dd
L_87DE:
	ld c,(hl)			;87de   ; el alto y el ancho
	inc hl			;87df
	ld b,(hl)			;87e0
	ld l,(ix+003h)		;87e1   ; y la posicion del disparo
	ld h,(ix+005h)		;87e4
	ret			;87e7

; ----------------------------------------------------------------------
; DATOS tabla_de_0x87D5: Pareja [alto][ancho] por arma, la caja del disparo
;   del muneco; 0x87D5 indexa con (ix+1) menos uno
;   0x87e8..0x8806  (30 bytes)
DATA_tabla_de_0x87D5:
	defb 008h,008h,002h,003h,004h,004h,008h,008h,008h,008h	; 87e8  ..........
	defb 00ah,00ah,004h,004h,008h,008h,00eh,00eh,008h,008h	; 87f2  ..........
	defb 008h,008h,00ch,00ch,008h,008h,008h,008h,00ch,010h	; 87fc  ..........

; ======================================================================
; CODIGO 0x8806..0x8832  (44 bytes)
; ======================================================================


caja_del_muneco:
	ld de,0e602h		;8806
	ld a,(de)			;8809
	add a,003h		;880a   ; tres pixeles dentro por cada lado
	ld (0e0d0h),a		;880c
	inc e			;880f
	inc e			;8810
	ld a,(de)			;8811
	add a,003h		;8812
	ld (0e0d1h),a		;8814
	ld de,00a0ah		;8817   ; diez por diez
	ret			;881a
caja_de_lo_apuntado_por_hl:
	ld e,(hl)			;881b   ; la fila y la columna
	inc l			;881c
	inc l			;881d
	ld d,(hl)			;881e
	ld (0e0d0h),de		;881f
	inc l			;8823
	ld a,(hl)			;8824   ; y el tipo, que indexa las doce cajas de 0x8832
	ld hl,08832h		;8825
	add a,a			;8828
	add a,l			;8829
	ld l,a			;882a
	jr nc,L_882E		;882b
	inc h			;882d
L_882E:
	ld e,(hl)			;882e
	inc hl			;882f
	ld d,(hl)			;8830
	ret			;8831

; ----------------------------------------------------------------------
; DATOS doce_cajas: Doce parejas [alto][ancho] que 0x8825 indexa; son las
;   cajas con las que se miden los choques
;   0x8832..0x884a  (24 bytes)
DATA_doce_cajas:
	defb 004h,008h	; 8832
	defb 004h,008h	; 8834
	defb 00dh,008h	; 8836
	defb 00dh,008h	; 8838
	defb 004h,008h	; 883a
	defb 00dh,008h	; 883c
	defb 00ah,008h	; 883e
	defb 00ah,008h	; 8840
	defb 005h,005h	; 8842
	defb 005h,005h	; 8844
	defb 005h,008h	; 8846
	defb 005h,008h	; 8848

; ======================================================================
; CODIGO 0x884a..0x8869  (31 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; SE CRUZAN LAS DOS CAJAS? Una viene en (0xE0D0) con su tamano en DE y la
; otra en HL con el suyo en BC. Sale con acarreo si NO se tocan.
; ----------------------------------------------------------------------
se_cruzan_las_cajas:
	ld a,(0e0d0h)		;884a
	add a,d			;884d   ; la distancia en vertical
	sub l			;884e
	ld l,a			;884f
	ld a,b			;8850   ; contra la suma de los dos altos
	add a,d			;8851
	cp l			;8852
	ret c			;8853
	ld a,(0e0d1h)		;8854   ; y lo mismo en horizontal
	add a,e			;8857
	sub h			;8858
	ld h,a			;8859
	ld a,c			;885a
	add a,e			;885b
	cp h			;885c
	ret			;885d

; ----------------------------------------------------------------------
; LA PANTALLA DEL JEFE. Cada fase tiene la suya; (0xE3B0) lleva su
; estado y (0xE065) la fase. Las fases 0, 4 y 5 comparten la primera.
; ----------------------------------------------------------------------
haz_al_jefe:
	ld a,(0e3b0h)		;885e
	and a			;8861   ; sin marca de jefe, nada
	ret z			;8862
	ld a,(0e065h)		;8863
	call reparte_por_tabla		;8866

; ----------------------------------------------------------------------
; DATOS tabla_de_reparto_88F2: 8 entradas; tras el `call 406Ch` de 0x8866;
;   sigue en 0x8A0C
;   0x8869..0x8879  (16 bytes)
DATA_tabla_de_reparto_88F2:
	defb 00ch,08ah,0abh,08dh,007h,090h,078h,091h,00ch,08ah,00ch,08ah,094h,093h,05bh,095h	; 8869  ......x.......[.

; ======================================================================
; CODIGO 0x8879..0x8910  (151 bytes)
; ======================================================================


arranca_al_jefe:
	ld a,005h		;8879
L_887B:
	ld (0e3b0h),a		;887b   ; estado 5
	ld (0e3c0h),a		;887e
	ld b,00ah		;8881   ; aparca los diez trozos del jefe
	ld hl,0e200h		;8883
	ld de,0000dh		;8886
L_8889:
	ld (hl),000h		;8889
	inc hl			;888b
	inc hl			;888c
	inc hl			;888d
	ld (hl),0e0h		;888e
	add hl,de			;8890
	djnz L_8889		;8891
	call monta_los_sprites_de_los_trozos		;8893   ; y sus sprites
	ld a,040h		;8896
	ld (0e3b1h),a		;8898   ; 0x40 cuadros de entrada
	ld a,017h		;889b   ; con su musica
	jp 0c828h		;889d   ; DISCO: al gancho (suena) en vez de `jp pide_pieza_si_la_escena_lo_permite`
espera_al_jefe:
	call le_dan_los_disparos_al_jefe		;88a0
	ld a,(0e3bfh)		;88a3
	and a			;88a6
	ret			;88a7
monta_diez_trozos_de_la_cabeza:
	ld bc,0440ah		;88a8   ; patron 0x44, color 0x0A
	ld de,00405h		;88ab
	exx			;88ae
	ld bc,04806h		;88af   ; y el de detras, patron 0x48
	ld de,00000h		;88b2
	exx			;88b5
L_88B6:
	ld a,00ah		;88b6   ; diez trozos
	ld (0e3bah),a		;88b8
	ld hl,0e320h		;88bb
	exx			;88be
	ld hl,0e320h		;88bf
	exx			;88c2
	ld ix,08910h		;88c3   ; los desplazamientos de la tabla de 0x8910
L_88C7:
	ld a,(0e3d3h)		;88c7   ; la fila del jefe mas el desplazamiento
	add a,(ix+000h)		;88ca
	add a,e			;88cd
	ld (hl),a			;88ce
	inc hl			;88cf
	ld a,(0e3d5h)		;88d0   ; y la columna
	add a,(ix+001h)		;88d3
	add a,d			;88d6
	ld (hl),a			;88d7
	inc hl			;88d8
	ld (hl),b			;88d9   ; con su patron y su color
	inc hl			;88da
	ld (hl),c			;88db
	inc hl			;88dc
	exx			;88dd
	inc hl			;88de
	inc hl			;88df
	inc hl			;88e0
	inc hl			;88e1
	inc ix		;88e2
	inc ix		;88e4
	ld a,(0e3bah)		;88e6
	dec a			;88e9
	ld (0e3bah),a		;88ea
	jr nz,L_88C7		;88ed
	ret			;88ef
monta_diez_trozos_del_cuerpo:
	ld bc,04c0ah		;88f0   ; patron 0x4C, color 0x0A
	ld de,00208h		;88f3
	exx			;88f6
	ld bc,05006h		;88f7   ; y el de detras, patron 0x50
	ld de,00000h		;88fa
	exx			;88fd
	jr L_88B6		;88fe
monta_diez_trozos_de_la_cola:
	ld bc,05406h		;8900   ; patron 0x54
	ld de,00000h		;8903
	exx			;8906
	ld bc,0ff00h		;8907   ; y el segundo, apagado
	ld de,00000h		;890a
	exx			;890d
	jr L_88B6		;890e

; ----------------------------------------------------------------------
; DATOS tabla_de_0x88C3: La carga con `ld ix`
;   0x8910..0x8924  (20 bytes)
DATA_tabla_de_0x88C3:
	defb 000h,000h,000h,000h	; 8910
	defb 008h,0f0h,008h,0f0h	; 8914
	defb 012h,010h,012h,010h	; 8918
	defb 01ah,014h,01ah,014h	; 891c
	defb 01fh,0fah,01fh,0fah	; 8920

; ======================================================================
; CODIGO 0x8924..0x8a1d  (249 bytes)
; ======================================================================


monta_los_sprites_del_jefe:
	ld ix,0e3d0h		;8924
	ld de,0e320h		;8928
L_892B:
	ld a,(ix+003h)		;892b   ; la fila del jefe mas el desplazamiento
	add a,(hl)			;892e
	ld (de),a			;892f
	inc hl			;8930
	inc de			;8931
	ld a,(ix+005h)		;8932   ; la columna
	add a,(hl)			;8935
	ld (de),a			;8936
	inc hl			;8937
	inc de			;8938
	ld a,(hl)			;8939   ; el patron
	ld (de),a			;893a
	inc hl			;893b
	inc de			;893c
	ld a,(hl)			;893d   ; y el color
	ld (de),a			;893e
	inc hl			;893f
	inc de			;8940
	djnz L_892B		;8941
	ret			;8943

; ----------------------------------------------------------------------
; MOVER AL JEFE. La posicion va en 8.8 y el paso se saca multiplicando
; la distancia que le falta por su velocidad: por eso se acerca
; frenando.
; ----------------------------------------------------------------------
mueve_al_jefe:
	ld hl,(0e3b7h)		;8944
	ld a,(0e3d3h)		;8947   ; lo que le falta en horizontal
	sub l			;894a
	neg		;894b
	ld (0e3b6h),a		;894d
	ld h,a			;8950
	ld a,(0e3b3h)		;8951   ; por su velocidad
	ld e,a			;8954
	call multiplica_con_signo		;8955
	ld de,(0e3d6h)		;8958   ; sumado al paso...
	add hl,de			;895c
	ld (0e3d6h),hl		;895d
	ld de,(0e3d2h)		;8960   ; ...y el paso a la posicion
	add hl,de			;8964
	ld (0e3d2h),hl		;8965
	ld hl,(0e3b7h)		;8968
	ld a,(0e3d5h)		;896b   ; y lo mismo en vertical
	sub h			;896e
	neg		;896f
	ld (0e3b5h),a		;8971
	ld h,a			;8974
	ld a,(0e3b4h)		;8975
	ld e,a			;8978
	call multiplica_con_signo		;8979
	ld de,(0e3d8h)		;897c
	add hl,de			;8980
	ld (0e3d8h),hl		;8981
	ld de,(0e3d4h)		;8984
	add hl,de			;8988
	ld (0e3d4h),hl		;8989
	ret			;898c
multiplica_con_signo:
	bit 7,h		;898d   ; con el multiplicando negativo
	jp z,multiplica_h_por_e		;898f
	ld a,h			;8992   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	neg		;8993   ; se hace positivo, se multiplica y se niega el resultado
	ld h,a			;8995
	call multiplica_h_por_e		;8996
	ld a,l			;8999
	cpl			;899a
	ld l,a			;899b
	ld a,h			;899c
	cpl			;899d
	ld h,a			;899e
	inc hl			;899f
	ret			;89a0
monta_los_sprites_de_los_trozos:
	ld de,0e358h		;89a1
	ld hl,0e200h		;89a4
	exx			;89a7
	ld b,00ah		;89a8   ; los diez trozos
L_89AA:
	exx			;89aa
	ld a,(hl)			;89ab   ; el estado del trozo
	and a			;89ac   ; el trozo apagado se aparca en la fila 0xE0
	jr nz,L_89BA		;89ad
	ld a,0e0h		;89af
	ld (de),a			;89b1
	inc e			;89b2   ; saltando su patron y su color
	inc e			;89b3
	inc e			;89b4
	inc e			;89b5
	ld a,010h		;89b6
	jr L_89CC		;89b8
L_89BA:
	inc l			;89ba
	inc l			;89bb
	inc l			;89bc
	ldi		;89bd   ; y el vivo copia su fila, su columna, su patron y su color
	inc l			;89bf
	ldi		;89c0   ; el patron
	inc l			;89c2
	inc l			;89c3
	inc l			;89c4
	inc l			;89c5
	ldi		;89c6
	ldi		;89c8
	ld a,004h		;89ca
L_89CC:
	call suma_a_a_hl		;89cc
	exx			;89cf
	djnz L_89AA		;89d0
	ret			;89d2
mueve_los_trozos:
	ld ix,0e200h		;89d3
	ld b,00ah		;89d7
L_89D9:
	push bc			;89d9
	ld a,(ix+000h)		;89da   ; solo los del estado 1
	dec a			;89dd
	call z,mueve_al_bicho		;89de
	pop bc			;89e1
	ld de,00010h		;89e2   ; y al siguiente, 0x10 mas alla
	add ix,de		;89e5
	djnz L_89D9		;89e7
	ret			;89e9
multiplica_h_por_e:
	ld l,000h		;89ea
	ld d,l			;89ec
	ld b,008h		;89ed   ; ocho vueltas de doblar y sumar
L_89EF:
	add hl,hl			;89ef
	jr nc,L_89F3		;89f0
	add hl,de			;89f2
L_89F3:
	djnz L_89EF		;89f3
	sra h		;89f5   ; y el resultado, partido por ocho
	rr l		;89f7
	sra h		;89f9
	rr l		;89fb
	sra h		;89fd
	rr l		;89ff
	ret			;8a01
baja_el_reloj_del_jefe:
	ld hl,(0e3b1h)		;8a02
	dec hl			;8a05   ; un cuadro menos de jefe
	ld (0e3b1h),hl		;8a06
	ld a,l			;8a09
	or h			;8a0a
	ret			;8a0b

; ----------------------------------------------------------------------
; EL JEFE DE LAS FASES 0, 4 y 5. Siete estados en la tabla de 0x8AA6 del cartucho.
; ----------------------------------------------------------------------
jefe_de_las_fases_0_4_y_5:
	ld a,(0e3b0h)		;8a0c
	dec a			;8a0f
	ret m			;8a10   ; estado 0: no hay jefe
	cp 002h		;8a11   ; en el estado 2 ademas se pinta la barra de vida
	jr nz,L_8A1A		;8a13
	push af			;8a15
	call pinta_el_cuadro_del_jefe		;8a16
	pop af			;8a19   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
L_8A1A:
	call reparte_por_tabla		;8a1a

; ----------------------------------------------------------------------
; DATOS tabla_de_saltos_8a1d: Tabla de saltos de la despachadora 0x4046 tras
;   el call de 0x8A1A: 7 punteros a rutinas (0x8A2B, 0x8A71, 0x8A92, 0x8B27,
;   0x9223, 0x923A, 0x9249)
;   0x8a1d..0x8a2b  (14 bytes)
DATA_tabla_de_saltos_8a1d:
	defb 02bh,08ah,071h,08ah,092h,08ah,027h,08bh,023h,092h,03ah,092h,049h,092h	; 8a1d  +.q...'.#.:.I.	DISCO: datos distintos del cartucho (datos tabla_de_reparto_8AA6) (desde 0x8A25, 4 bytes)

; ======================================================================
; CODIGO 0x8a2b..0x8b8b  (352 bytes)
; ======================================================================


jefe_1_monta:
	ld hl,0e3d0h		;8a2b   ; borra sus 0x40 bytes de variables
	ld de,0e3d1h		;8a2e
	ld bc,0003fh		;8a31
	ld (hl),000h		;8a34
	ldir		;8a36
	ld a,0d8h		;8a38   ; y lo pone en la fila 0xD8, columna 0x70
	ld (0e3d3h),a		;8a3a
	ld a,070h		;8a3d
	ld (0e3d5h),a		;8a3f
	ld a,(0e065h)		;8a42
	ld hl,08b8bh		;8a45   ; su variante, de la tabla de 0x8B8B
	call suma_a_a_hl		;8a48   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(hl)			;8a4b
	ld (0e3e0h),a		;8a4c
	ld hl,08b93h		;8a4f   ; y su reloj, de la de 0x8B93
	call palabra_de_tabla_en_hl		;8a52
	ld (0e3b1h),hl		;8a55
	ld a,080h		;8a58
	ld (0e3f0h),a		;8a5a
jefe_1_sube_sus_patrones:
	ld de,0aeeah		;8a5d   ; ocho patrones a 0x1CC0
	ld hl,01cc0h		;8a60   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call descomprime		;8a63
	ld de,0ac8eh		;8a66   ; y tres mas a 0x1E00
	ld hl,01e00h		;8a69
	call descomprime		;8a6c
	jr L_8A8A		;8a6f
jefe_1_entra:
	ld a,(0e090h)		;8a71
	and 03fh		;8a74   ; uno de cada 64 cuadros
	cp 001h		;8a76
	ret nz			;8a78
	ld hl,0e3d3h		;8a79   ; sube ocho pixeles
	ld a,(hl)			;8a7c
	add a,008h		;8a7d
	ld (hl),a			;8a7f
	ret m			;8a80
	cp 020h		;8a81   ; hasta la fila 0x20
	ret c			;8a83
	call monta_el_decorado_del_jefe		;8a84   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	call jefe_1_elige_a_donde_va		;8a87
L_8A8A:
	jp sube_de_estado_al_jefe		;8a8a
jefe_1_a_morirse:
	ld a,004h		;8a8d
	jp L_887B		;8a8f
jefe_1_pelea:
	call baja_el_reloj_del_jefe		;8a92   ; mientras le quede reloj
	jr z,jefe_1_a_morirse		;8a95
	ld a,(0e090h)		;8a97
	bit 4,a		;8a9a   ; el bit 4 del reloj alterna sus dos dibujos
	ld a,000h		;8a9c
	jr z,L_8AA1		;8a9e
	inc a			;8aa0
L_8AA1:
	ld (0e3e1h),a		;8aa1
	call la_lengua_de_la_fase_5		;8aa4
	call el_rayo_de_la_fase_4		;8aa7   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call los_tres_satelites		;8aaa
	call espera_al_jefe		;8aad   ; y cuando le dan bastante, se muere
	jr nz,jefe_1_a_morirse		;8ab0
	ld a,(0e3d3h)		;8ab2   ; su posicion, para la rafaga
	add a,00ch		;8ab5
	ld (0e583h),a		;8ab7
	ld a,(0e3d5h)		;8aba
	add a,00ah		;8abd
	ld (0e585h),a		;8abf
	ld a,(0e003h)		;8ac2
	and 01fh		;8ac5   ; cada 32 cuadros suelta una
	jr nz,L_8ADA		;8ac7
	ld a,(0e3e0h)		;8ac9
	ld hl,08b99h		;8acc   ; del tipo que diga la tabla de 0x8B99
	call suma_a_a_hl		;8acf   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld b,(hl)			;8ad2
	ld ix,0e580h		;8ad3
	call suelta_una_rafaga		;8ad7
L_8ADA:
	ld hl,0e3dbh		;8ada
	ld a,(hl)			;8add   ; con reloj de espera puesto, esperando
	or a			;8ade
	jr nz,jefe_1_espera		;8adf
	ld hl,(0e3d4h)		;8ae1   ; el paso horizontal
	ld a,h			;8ae4   ; redondeado a cuatro
	and 0fch		;8ae5
	add a,00ch		;8ae7
	ld c,a			;8ae9
	ld a,(0e3dah)		;8aea
	cp c			;8aed   ; al llegar a su sitio
	jr z,L_8B1D		;8aee
	ld de,(0e3d8h)		;8af0
	add hl,de			;8af4
	ld (0e3d4h),hl		;8af5
	ld a,h			;8af8
	cp 020h		;8af9   ; topado entre la columna 0x20 y la 0xBF
	ld h,020h		;8afb
	ld e,050h		;8afd
	jr c,L_8B08		;8aff
	cp 0bfh		;8b01
	ld h,0bfh		;8b03
	ld e,088h		;8b05
	ret c			;8b07
L_8B08:
	ld (0e3d4h),hl		;8b08
	ld a,(0e065h)		;8b0b   ; la fase 0 se queda quieta al llegar
	cp 000h		;8b0e
	jr z,L_8B1D		;8b10
	ld a,d			;8b12   ; y las demas rebotan
	neg		;8b13
	ld (0e3d9h),a		;8b15
	ld a,e			;8b18
	ld (0e3dah),a		;8b19
	ret			;8b1c
L_8B1D:
	ld a,050h		;8b1d   ; y al llegar al sitio, 0x50 cuadros parado
	ld (0e3dbh),a		;8b1f
	ret			;8b22
jefe_1_espera:
	dec (hl)			;8b23
	ret nz			;8b24
	jr jefe_1_elige_a_donde_va		;8b25
jefe_1_muriendose:
	ld a,(0e065h)		;8b27
	cp 005h		;8b2a   ; la fase 5 tiene lo suyo
	jr nz,L_8B36		;8b2c
	ld hl,0e3f0h		;8b2e
	bit 7,(hl)		;8b31
	call z,la_lengua_crece		;8b33
L_8B36:
	call parpadea_el_borde		;8b36   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld hl,0e3b1h		;8b39
	dec (hl)			;8b3c
	ret nz			;8b3d
	ld (hl),030h		;8b3e   ; 0x30 cuadros de agonia
	call vuelca_la_banda_de_arriba		;8b40
	ld a,(0e3d5h)		;8b43
	add a,012h		;8b46   ; y se hunde 0x12 pixeles
	ld (0e3d5h),a		;8b48
	jp apaga_el_borde_y_suena_el_remate		;8b4b
jefe_1_elige_a_donde_va:
	ld a,(0e604h)		;8b4e   ; la columna del muneco, redondeada a cuatro
	and 0fch		;8b51
	ld b,a			;8b53
	ld a,(0e3d5h)		;8b54
	and 0fch		;8b57
	add a,00ch		;8b59
	cp b			;8b5b   ; y se le persigue por arriba o por abajo
	ld hl,00000h		;8b5c
	jr z,L_8B67		;8b5f
	ld h,001h		;8b61
	jr c,L_8B67		;8b63
	ld h,0ffh		;8b65
L_8B67:
	ld a,(0e065h)		;8b67
	cp 000h		;8b6a   ; la fase 0 puede quedarse quieta
	jr z,L_8B74		;8b6c
	ld a,h			;8b6e   ; las demas, no
	or a			;8b6f
	jr nz,L_8B74		;8b70
	ld h,001h		;8b72
L_8B74:
	ld (0e3d8h),hl		;8b74
	inc h			;8b77   ; el signo, subido a 1 o 2
	ld a,(0e3e0h)		;8b78   ; y la variante del jefe, por tres
	ld c,a			;8b7b
	add a,a			;8b7c
	add a,c			;8b7d
	add a,h			;8b7e
	ld hl,08b9ch		;8b7f   ; el destino sale de la tabla de 0x8B9C, tres por variante
	call suma_a_a_hl		;8b82   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(hl)			;8b85
	add a,b			;8b86
	ld (0e3dah),a		;8b87
	ret			;8b8a

; ----------------------------------------------------------------------
; DATOS tabla_de_0x8A45: La leen 0x8A45, 0x8AD8 del cartucho, 0x8ACC y 0x8B7F
;   0x8b8b..0x8ba5  (26 bytes)
DATA_tabla_de_0x8A45:
	defb 000h,000h,000h,000h,001h,002h,000h,000h,010h,00eh,020h,01ch,020h	; 8b8b  .......... .
	defb 01ch,008h,00ch,00dh,000h,000h,000h,0e0h,010h,020h,0d0h,010h,030h	; 8b98  ......... ..0

; ======================================================================
; CODIGO 0x8ba5..0x8c36  (145 bytes)
; ======================================================================


los_tres_satelites:
	ld a,(0e065h)		;8ba5
	cp 000h		;8ba8   ; solo el jefe de la fase 0 los tiene
	ret nz			;8baa
L_8BAB:
	ld a,(0e090h)		;8bab
	rra			;8bae   ; uno de cada dos cuadros
	ret c			;8baf
	ld ix,0e590h		;8bb0   ; tres, de 0x20 en 0x20 desde 0xE590
	ld b,003h		;8bb4
L_8BB6:
	ld hl,08c36h		;8bb6
	ld a,b			;8bb9   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call suma_a_a_hl		;8bba
	ld c,(hl)			;8bbd
	inc (ix+018h)		;8bbe
	ld a,(ix+018h)		;8bc1
	cp c			;8bc4
	jr nz,L_8BE5		;8bc5
	ld a,(ix+000h)		;8bc7
	or a			;8bca
	jr nz,L_8BE5		;8bcb
	ld (ix+000h),001h		;8bcd   ; y sale como bicho del tipo 0x0C
	ld (ix+001h),00ch		;8bd1
	ld (ix+003h),010h		;8bd5
	ld hl,0e666h		;8bd9
	inc (hl)			;8bdc
	ld a,(hl)			;8bdd
	and 001h		;8bde
	add a,07fh		;8be0   ; y entra por el lado que toque
	ld (ix+005h),a		;8be2
L_8BE5:
	push bc			;8be5
	ld a,(ix+001h)		;8be6
	call L_7561		;8be9   ; se mueve como un bicho cualquiera
	call le_dan_los_disparos		;8bec   ; DISCO: al gancho en vez de `call le_dan_los_disparos`
	call toca_al_muneco		;8bef
	pop bc			;8bf2
	ld a,b			;8bf3
	exx			;8bf4
	add a,a			;8bf5
	add a,a			;8bf6
	add a,a			;8bf7
	ld de,0e338h		;8bf8
	call suma_a_a_de		;8bfb
	ld a,(ix+00ah)		;8bfe   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	cp 01ch		;8c01   ; el sprite 0x1C tiene su pareja en 0x780D y los demas en 0x7815
	ld hl,0780dh		;8c03
	jr z,L_8C0B		;8c06
	ld hl,07815h		;8c08
L_8C0B:
	ld b,002h		;8c0b
L_8C0D:
	ld a,(ix+000h)		;8c0d
	or a			;8c10
	ld a,(ix+003h)		;8c11
	jr nz,L_8C18		;8c14
	ld a,0cah		;8c16   ; apagado, se aparca en la fila 0xCA
L_8C18:
	add a,(hl)			;8c18   ; la fila del satelite
	ld (de),a			;8c19
	inc hl			;8c1a
	inc de			;8c1b
	ld a,(ix+005h)		;8c1c   ; y su columna
	add a,(hl)			;8c1f
	ld (de),a			;8c20
	inc hl			;8c21
	inc de			;8c22
	ld a,(hl)			;8c23
	add a,0c0h		;8c24   ; y el patron va 0xC0 mas alla
	ld (de),a			;8c26
	inc hl			;8c27
	inc de			;8c28
	ldi		;8c29
	djnz L_8C0D		;8c2b
	exx			;8c2d
	ld de,00020h		;8c2e
	add ix,de		;8c31
	djnz L_8BB6		;8c33
	ret			;8c35

; ----------------------------------------------------------------------
; DATOS tres_mascaras: 0x55, 0xAA y 0xFF; las lee 0x8BB6
;   0x8c36..0x8c39  (3 bytes)
DATA_tres_mascaras:
	defb 055h,0aah,0ffh	; 8c36

; ======================================================================
; CODIGO 0x8c39..0x8d26  (237 bytes)
; ======================================================================


el_rayo_de_la_fase_4:
	ld a,(0e065h)		;8c39
	cp 004h		;8c3c   ; solo la fase 4
	ret nz			;8c3e
	ld hl,0e3e2h		;8c3f
	ld a,(0e090h)		;8c42
	and 07fh		;8c45   ; cada 128 cuadros cambia
	jr nz,L_8C4A		;8c47
	inc (hl)			;8c49
L_8C4A:
	bit 0,(hl)		;8c4a
	ret z			;8c4c
	or a			;8c4d
	jr nz,L_8C55		;8c4e
	ld a,047h		;8c50   ; con su sonido
	call 0c828h		;8c52   ; DISCO: al gancho (suena) en vez de `call pide_pieza_si_la_escena_lo_permite`
L_8C55:
	ld de,0bec1h		;8c55   ; y pinta el cuadro de tres por tres de 0xBEC1 encima del jefe
	ld bc,00303h		;8c58
	ld a,(0e3d3h)		;8c5b
	add a,008h		;8c5e
	ld l,a			;8c60
	ld a,(0e3d5h)		;8c61
	add a,008h		;8c64
	ld h,a			;8c66
	jp pinta_un_bloque_de_casillas		;8c67
la_lengua_de_la_fase_5:
	ld a,(0e065h)		;8c6a
	cp 005h		;8c6d   ; solo la fase 5
	ret nz			;8c6f
	ld hl,0e3f0h		;8c70
	bit 7,(hl)		;8c73
	jr nz,la_lengua_pega		;8c75
la_lengua_crece:
	inc hl			;8c77
	inc (hl)			;8c78   ; el largo de la lengua
	ld a,(hl)			;8c79
	inc hl			;8c7a
	and 003h		;8c7b
	jr nz,L_8C80		;8c7d
	inc (hl)			;8c7f
L_8C80:
	ld a,(hl)			;8c80
	inc hl			;8c81
	ld de,08d8bh		;8c82   ; las casillas de la tabla de 0x8D8B
	ld b,a			;8c85
	cp 011h		;8c86
	jr nc,L_8CC3		;8c88
	sub 010h		;8c8a
	neg		;8c8c
	add a,a			;8c8e
	call suma_a_a_de		;8c8f
	ld c,002h		;8c92   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld h,(hl)			;8c94
	ld l,050h		;8c95   ; se pintan en la columna 0x50
	call pinta_un_bloque_de_casillas		;8c97
	jr mira_si_el_muneco_toca_la_lengua		;8c9a
la_lengua_pega:
	ld a,(0e604h)		;8c9c
	ld b,a			;8c9f
	ld a,(0e3d5h)		;8ca0
	add a,01ah		;8ca3   ; si el muneco esta debajo
	sub b			;8ca5
	cp 005h		;8ca6
	jr c,L_8CB0		;8ca8
	ld a,(0e003h)		;8caa
	and 07fh		;8cad
	ret nz			;8caf
L_8CB0:
	xor a			;8cb0
	ld (hl),a			;8cb1
	inc a			;8cb2
	ld (0e3f2h),a		;8cb3   ; se le engancha
	ld a,(0e3d5h)		;8cb6
	add a,018h		;8cb9
	ld (0e3f3h),a		;8cbb
	ld a,05ah		;8cbe   ; con su sonido
	jp 0c828h		;8cc0   ; DISCO: al gancho (suena) en vez de `jp pide_pieza_si_la_escena_lo_permite`
L_8CC3:
	cp 015h		;8cc3   ; pasado el 0x15, la lengua se ha estirado del todo
	jr c,mira_si_el_muneco_toca_la_lengua		;8cc5
	ld hl,0e3f0h		;8cc7   ; y queda marcada
	set 7,(hl)		;8cca
	ld hl,03940h		;8ccc   ; se borra la fila 0x3940
	call abre_para_escribir		;8ccf
	exx			;8cd2
	ld hl,0e9e0h		;8cd3
	ld b,000h		;8cd6
	call L_8D3A		;8cd8
	ld b,080h		;8cdb
	jr $+93		;8cdd
mira_si_el_muneco_toca_la_lengua:
	ld a,(0e600h)		;8cdf
	cp 002h		;8ce2
	ret nc			;8ce4
	ld hl,0e610h		;8ce5   ; las seis casillas de alrededor del muneco
	ld b,006h		;8ce8
L_8CEA:
	ld a,(hl)			;8cea
	sub 06bh		;8ceb   ; las de 0x6B a 0x74 -y las mismas 0x60 mas alla- son la lengua
	cp 00ah		;8ced
	jr c,L_8CFB		;8cef
	sub 060h		;8cf1
	cp 00ah		;8cf3
	jr c,L_8CFB		;8cf5
	inc hl			;8cf7
	djnz L_8CEA		;8cf8
	ret			;8cfa
L_8CFB:
	jp mata_al_muneco		;8cfb
monta_el_decorado_del_jefe:
	ld a,(0e065h)		;8cfe   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld hl,08d26h		;8d01   ; el bloque de esta fase, de la tabla de 0x8D26
	call suma_a_a_hl		;8d04
	ld a,(hl)			;8d07
	inc a			;8d08   ; un 0xFF quiere decir que esta fase no lo tiene
	ret z			;8d09
	push hl			;8d0a
	pop ix		;8d0b
	ld iy,0e08ah		;8d0d
	ld (iy+000h),000h		;8d11
	ld hl,0e92ch		;8d15   ; dos bandas de dos filas, arriba y 0x78 mas abajo
	ld c,002h		;8d18
	call L_64A0		;8d1a
	ld de,00078h		;8d1d   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	add hl,de			;8d20
	ld c,002h		;8d21
	jp L_64A0		;8d23

; ----------------------------------------------------------------------
; DATOS ocho_bytes_de_0x8D8A: del cartucho  El bloque de decorado del jefe de
;   cada fase, o 0xFF si esa fase no lo tiene; 0x8D8A del cartucho indexa con
;   (0xE065)
;   0x8d26..0x8d2e  (8 bytes)
DATA_ocho_bytes_de_0x8D8A:
	defb 000h,0ffh,0ffh,0ffh,01ah,000h,0ffh,010h	; 8d26  ........

; ======================================================================
; CODIGO 0x8d2e..0x8d8b  (93 bytes)
; ======================================================================


vuelca_la_banda_de_arriba:
	ld hl,03880h		;8d2e
	call abre_para_escribir		;8d31
	exx			;8d34
	ld hl,0e920h		;8d35
	ld b,0c0h		;8d38
L_8D3A:
	jp vuelca_256_casillas		;8d3a
pinta_el_cuadro_del_jefe:
	call vuelca_la_banda_de_arriba		;8d3d   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(0e3d3h)		;8d40   ; su fila y su columna
	ld l,a			;8d43
	ld a,(0e3d5h)		;8d44
	ld h,a			;8d47
pinta_el_cuadro:
	push hl			;8d48
	ld a,(0e3e0h)		;8d49
	ld hl,0be43h		;8d4c   ; el cuadro que toca, de la tabla de 0xBE43
	call palabra_de_tabla_en_hl		;8d4f   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(0e3e1h)		;8d52
	call palabra_de_tabla_doble		;8d55
	pop hl			;8d58
	ld bc,00605h		;8d59   ; seis filas de cinco casillas
	ld a,(0e065h)		;8d5c
	cp 007h		;8d5f   ; la fase 7 pinta una columna mas
	jr nz,L_8D64		;8d61
	inc c			;8d63
L_8D64:
	or a			;8d64
	jr nz,pinta_un_bloque_de_casillas		;8d65
	dec b			;8d67
pinta_un_bloque_de_casillas:
	call de_pixeles_a_direccion		;8d68   ; de pixeles a direccion de VRAM
L_8D6B:
	push bc			;8d6b
	ld b,c			;8d6c
	call 00053h		;8d6d   ; BIOS SETWRT - Enables VDP to write | una fila por vuelta
	ld a,(00007h)		;8d70
	ld c,a			;8d73
	ex de,hl			;8d74
	call L_8D3A		;8d75
	ex de,hl			;8d78   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,020h		;8d79   ; y a la fila siguiente
	call suma_a_a_hl		;8d7b
	push hl			;8d7e
	ld bc,03ac0h		;8d7f   ; sin pasarse de 0x3AC0, que es donde acaba la pantalla
	or a			;8d82
	sbc hl,bc		;8d83
	pop hl			;8d85
	pop bc			;8d86
	ret nc			;8d87
	djnz L_8D6B		;8d88
	ret			;8d8a

; ----------------------------------------------------------------------
; DATOS tabla_de_0x8C82: Las parejas de casillas con las que crece la lengua
;   de la fase 5; 0x8C82 las indexa con lo estirada que este
;   0x8d8b..0x8dab  (32 bytes)
DATA_tabla_de_0x8C82:
	defb 06ch,0cbh	; 8d8b
	defb 06bh,0cch	; 8d8d
	defb 073h,0cbh	; 8d8f
	defb 06bh,0d3h	; 8d91
	defb 074h,0cbh	; 8d93
	defb 06ch,0cch	; 8d95
	defb 06ch,0cbh	; 8d97
	defb 06bh,0cch	; 8d99
	defb 073h,0cbh	; 8d9b
	defb 06bh,0d3h	; 8d9d
	defb 074h,0cbh	; 8d9f
	defb 06ch,0cch	; 8da1
	defb 075h,0d5h	; 8da3
	defb 091h,0f1h	; 8da5
	defb 092h,0f2h	; 8da7
	defb 093h,094h	; 8da9

; ======================================================================
; CODIGO 0x8dab..0x8dbb  (16 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; EL JEFE DE LA FASE 1. Ocho estados en la tabla de 0x8E44 del cartucho.
; ----------------------------------------------------------------------
jefe_de_la_fase_1:
	ld a,(0e3b0h)		;8dab
	dec a			;8dae
	ret m			;8daf
	cp 004h		;8db0
	jr nc,L_8DB8		;8db2
	ld hl,08f83h		;8db4   ; con los estados 1, 2 y 3 se empuja el remate de 0x8F83
	push hl			;8db7   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
L_8DB8:
	call reparte_por_tabla		;8db8

; ----------------------------------------------------------------------
; DATOS tabla_de_saltos_8dbb: Tabla de saltos de la despachadora 0x4046 tras
;   el call de 0x8DB8: 8 punteros a rutinas (0x8DCB, 0x91AF, 0x8DE0, 0x8DEC,
;   0x9206, 0x9223, 0x923A, 0x9249)
;   0x8dbb..0x8dcb  (16 bytes)
DATA_tabla_de_saltos_8dbb:
	defb 0cbh,08dh,0afh,091h,0e0h,08dh,0ech,08dh,006h,092h,023h,092h,03ah,092h,049h,092h	; 8dbb  ..........#.:.I.

; ======================================================================
; CODIGO 0x8dcb..0x8fa4  (473 bytes)
; ======================================================================


jefe_2_monta:
	call monta_el_jefe_en_la_puerta		;8dcb   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
jefe_2_sube_sus_patrones:
	ld de,0ace0h		;8dce   ; once patrones
	call descomprime_desde_la_palabra		;8dd1
	ld hl,01f80h		;8dd4
	ld de,0ab53h		;8dd7   ; y tres mas a 0x1F80
	call descomprime		;8dda
	jp sube_de_estado_al_jefe		;8ddd
jefe_2_entra:
	ld hl,00140h		;8de0
	ld de,00180h		;8de3
	ld bc,00e10h		;8de6
	jp pon_los_datos_del_jefe		;8de9
jefe_2_pelea:
	call baja_el_reloj_del_jefe		;8dec   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	jr z,jefe_2_se_muere		;8def   ; al acabarse el reloj, se muere
	call mueve_al_jefe		;8df1
	call haz_los_trozos_del_jefe_2		;8df4
	call espera_al_jefe		;8df7
	jr nz,jefe_2_se_muere		;8dfa
	call mueve_lo_que_solto_el_jefe		;8dfc
	ld a,(0e003h)		;8dff   ; cada dieciseis cuadros suelta uno
	and 00fh		;8e02
	ret nz			;8e04
	ld b,a			;8e05
	ld ix,0e3d0h		;8e06
	jp suelta_algo_el_jefe_2		;8e0a
jefe_2_se_muere:
	call arranca_al_jefe		;8e0d   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld hl,0e3d3h		;8e10
	ld a,(hl)			;8e13
	sub 010h		;8e14   ; y sube 0x10
	ld (hl),a			;8e16
	pop hl			;8e17
	ret			;8e18
mueve_lo_que_solto_el_jefe:
	ld a,(0e600h)		;8e19
	cp 002h		;8e1c   ; con el muneco muriendose, nada
	ret z			;8e1e
	ld ix,0e200h		;8e1f   ; las ocho ranuras de disparo del enemigo
	exx			;8e23
	ld b,008h		;8e24
L_8E26:
	exx			;8e26
	ld a,(ix+000h)		;8e27   ; solo los del estado 1
	dec a			;8e2a
	jr nz,L_8E33		;8e2b
	call L_8290		;8e2d   ; se mueven
	call le_dan_a_lo_que_solto		;8e30   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
L_8E33:
	exx			;8e33
	ld de,00010h		;8e34
	add ix,de		;8e37
	djnz L_8E26		;8e39
	ret			;8e3b
le_dan_a_lo_que_solto:
	ld hl,0e620h		;8e3c   ; las tres ranuras de disparo del muneco
	ld b,003h		;8e3f
L_8E41:
	push bc			;8e41
	ld a,(hl)			;8e42   ; con el bit 7 puesto la ranura esta vacia
	rla			;8e43
	jr c,L_8E4D		;8e44
	push hl			;8e46
	call toca_el_disparo_al_disparo_del_enemigo		;8e47   ; y si toca
	pop hl			;8e4a
	jr nc,L_8E55		;8e4b
L_8E4D:
	pop bc			;8e4d
	ld de,00010h		;8e4e
	add hl,de			;8e51
	djnz L_8E41		;8e52
	ret			;8e54
L_8E55:
	pop bc			;8e55
	pop bc			;8e56
	set 7,(hl)		;8e57   ; tocado: el disparo se apaga
	ld (ix+000h),000h		;8e59   ; y lo suyo tambien
	ld (ix+003h),0e0h		;8e5d
	ret			;8e61
suelta_algo_el_jefe_2:
	ld hl,0e200h		;8e62   ; busca ranura libre entre las cinco primeras
	ld de,00010h		;8e65
	ld b,005h		;8e68
L_8E6A:
	ld a,(hl)			;8e6a   ; busca ranura libre entre las cinco primeras
	and a			;8e6b
	jr z,L_8E72		;8e6c
	add hl,de			;8e6e
	djnz L_8E6A		;8e6f
	ret			;8e71
L_8E72:
	ld (hl),001h		;8e72   ; tipo 6
	inc hl			;8e74
	ld (hl),006h		;8e75
	inc hl			;8e77
	inc hl			;8e78
	ld a,(0e3d3h)		;8e79   ; sale 0x10 debajo del jefe
	add a,010h		;8e7c
	ld (hl),a			;8e7e
	inc hl			;8e7f
	inc hl			;8e80
	ld a,(0e3d5h)		;8e81
	add a,004h		;8e84
	ld (hl),a			;8e86
	push af			;8e87
	inc hl			;8e88
	ld (hl),000h		;8e89
	inc hl			;8e8b
	ld (hl),000h		;8e8c
	inc hl			;8e8e
	ld de,00180h		;8e8f
	pop af			;8e92
	ld c,a			;8e93
	ld a,(0e3cfh)		;8e94   ; y con el bit 1 de (0xE3CF) apunta al muneco
	and 002h		;8e97
	call z,niega_de		;8e99
	ld (hl),e			;8e9c
	inc hl			;8e9d
	ld (hl),d			;8e9e
	inc hl			;8e9f
	ld (hl),07ch		;8ea0
	inc hl			;8ea2
	ld (hl),00fh		;8ea3   ; color 0x0F, patron 0x64
	inc hl			;8ea5
	ld (hl),064h		;8ea6
	inc hl			;8ea8
	ld (hl),c			;8ea9
	inc hl			;8eaa
	ld (hl),000h		;8eab
	ld hl,0e3cfh		;8ead   ; y la cuenta que decide si apunta o no
	inc (hl)			;8eb0
	ret			;8eb1
niega_de:
	ld a,e			;8eb2   ; se niega DE: el paso, al reves
	cpl			;8eb3
	ld e,a			;8eb4
	ld a,d			;8eb5
	cpl			;8eb6
	ld d,a			;8eb7
	inc de			;8eb8
	ret			;8eb9
haz_los_trozos_del_jefe_2:
	call mueve_lo_que_solto_el_jefe_2		;8eba
	call mueve_los_trozos		;8ebd   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call mira_si_lo_que_solto_vuelve_al_jefe		;8ec0
	jp monta_los_sprites_de_los_trozos		;8ec3
mueve_lo_que_solto_el_jefe_2:
	ld ix,0e200h		;8ec6
	ld b,008h		;8eca   ; las ocho ranuras
L_8ECC:
	ld a,(ix+000h)		;8ecc
	and a			;8ecf
	jr z,L_8F34		;8ed0
	ld a,(ix+00ch)		;8ed2   ; cuando llega a su columna...
	sub (ix+003h)		;8ed5
	or a			;8ed8
	jr nz,L_8EDE		;8ed9
	inc (ix+00eh)		;8edb   ; ...sube de fase
L_8EDE:
	ld e,(ix+006h)		;8ede
	ld d,(ix+007h)		;8ee1
	call frena_el_paso		;8ee4   ; el paso horizontal, frenando
	ld (ix+006h),l		;8ee7
	ld (ix+007h),h		;8eea
	xor a			;8eed
	bit 7,(ix+00eh)		;8eee
	jr nz,L_8F0B		;8ef2
	ld a,(ix+00dh)		;8ef4   ; y el vertical, hasta engancharse
	sub (ix+005h)		;8ef7
	ld c,a			;8efa
	or a			;8efb
	jr nz,L_8F0B		;8efc
	ld a,(ix+00eh)		;8efe
	cp 002h		;8f01
	ld a,c			;8f03
	jr c,L_8F0B		;8f04
	set 7,(ix+00eh)		;8f06
	xor a			;8f0a
L_8F0B:
	ld e,(ix+008h)		;8f0b
	ld d,(ix+009h)		;8f0e
	call frena_el_paso		;8f11
	ld (ix+008h),l		;8f14
	ld (ix+009h),h		;8f17
	ld hl,0e020h		;8f1a   ; su sonido, si la voz esta libre
	ld a,01bh		;8f1d
	cp (hl)			;8f1f
	call nz,0c828h		;8f20   ; DISCO: al gancho (suena) en vez de `call nz,pide_pieza_si_la_escena_lo_permite`
	ld a,(ix+000h)		;8f23
	cp 002h		;8f26
	jr z,L_8F34		;8f28
	ld a,(0e003h)		;8f2a   ; y su fotograma, uno de cada cuatro cuadros
	and 00ch		;8f2d
	add a,07ch		;8f2f
	ld (ix+00ah),a		;8f31
L_8F34:
	ld de,00010h		;8f34
	add ix,de		;8f37
	djnz L_8ECC		;8f39
	ret			;8f3b
frena_el_paso:
	sra a		;8f3c   ; la distancia partida por cuatro, con signo
	sra a		;8f3e
	ld l,a			;8f40
	ld h,000h		;8f41
	add a,a			;8f43
	jr nc,L_8F47		;8f44
	dec h			;8f46
L_8F47:
	add hl,de			;8f47
	ret			;8f48
mira_si_lo_que_solto_vuelve_al_jefe:
	ld ix,0e200h		;8f49
	ld b,008h		;8f4d
L_8F4F:
	ld a,(ix+000h)		;8f4f
	and a			;8f52
	jr z,L_8F7B		;8f53
	bit 7,(ix+007h)		;8f55   ; solo los que ya se engancharon
	jr z,L_8F7B		;8f59
	ld a,(0e3d3h)		;8f5b   ; dentro de una caja de 0x38 por 0x50 alrededor del jefe
	sub (ix+003h)		;8f5e
	add a,018h		;8f61
	cp 038h		;8f63
	jr nc,L_8F7B		;8f65
	ld a,(0e3d5h)		;8f67
	sub (ix+005h)		;8f6a
	add a,030h		;8f6d
	cp 050h		;8f6f
	jr nc,L_8F7B		;8f71
	ld (ix+000h),000h		;8f73   ; vuelve a entrar, y la ranura queda libre
	ld (ix+003h),0e0h		;8f77
L_8F7B:
	ld de,00010h		;8f7b
	add ix,de		;8f7e
	djnz L_8F4F		;8f80
	ret			;8f82
pinta_al_jefe_2:
	ld hl,08fa4h		;8f83   ; sus siete sprites, de la tabla de 0x8FA4
	ld b,007h		;8f86   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call monta_los_sprites_del_jefe		;8f88
	call pon_las_tres_bolas		;8f8b   ; y las tres bolas
	ld a,(0e3d1h)		;8f8e   ; el color cambia con lo que le queda de vida: blanco, amarillo, cian
	ld c,00fh		;8f91
	cp 00ah		;8f93
	jr c,L_8F9F		;8f95
	ld c,00ah		;8f97
	cp 014h		;8f99
	jr c,L_8F9F		;8f9b
	ld c,007h		;8f9d
L_8F9F:
	ld a,c			;8f9f
	ld (0e323h),a		;8fa0
	ret			;8fa3

; ----------------------------------------------------------------------
; DATOS tabla_de_0x8F83: Siete sprites [dy][dx][patron][color]: el jefe de la
;   fase 1
;   0x8fa4..0x8fc0  (28 bytes)
DATA_tabla_de_0x8F83:
	defb 000h,000h,060h,00fh	; 8fa4
	defb 0f0h,000h,064h,004h	; 8fa8
	defb 000h,0f5h,068h,004h	; 8fac
	defb 000h,00ch,06ch,004h	; 8fb0
	defb 010h,0f5h,070h,004h	; 8fb4
	defb 010h,005h,074h,004h	; 8fb8
	defb 010h,015h,078h,004h	; 8fbc

; ======================================================================
; CODIGO 0x8fc0..0x9023  (99 bytes)
; ======================================================================


pon_las_tres_bolas:
	ld hl,0e344h		;8fc0
	ld a,(0e3d3h)		;8fc3   ; la fila del jefe
	ld c,a			;8fc6
	ld a,(0e3d5h)		;8fc7
	sub 006h		;8fca
	ld d,a			;8fcc
	ld b,000h		;8fcd
L_8FCF:
	ld a,c			;8fcf
	add a,028h		;8fd0   ; y 0x28 a su derecha
	ld e,a			;8fd2
	ld a,(0e065h)		;8fd3
	cp 003h		;8fd6   ; la fase 3 las pone 0x10 mas alla
	jr nz,L_8FDE		;8fd8
	ld a,e			;8fda
	add a,010h		;8fdb
	ld e,a			;8fdd
L_8FDE:
	ld (hl),e			;8fde
	ld a,(0e3b0h)		;8fdf   ; y a partir del estado 4 se clavan en la columna 0x48
	cp 004h		;8fe2
	jr c,L_8FF1		;8fe4
	ld (hl),048h		;8fe6
	ld a,(0e065h)		;8fe8
	cp 003h		;8feb
	jr nz,L_8FF1		;8fed
	ld (hl),058h		;8fef
L_8FF1:
	inc l			;8ff1
	ld a,b			;8ff2   ; seis pixeles entre bola y bola
	add a,a			;8ff3
	ld e,a			;8ff4
	add a,a			;8ff5
	add a,e			;8ff6
	add a,d			;8ff7
	ld (hl),a			;8ff8
	inc l			;8ff9
	ld (hl),0f8h		;8ffa   ; patron 0xF8, color 1
	inc l			;8ffc
	ld (hl),001h		;8ffd
	inc l			;8fff
	inc b			;9000
	ld a,b			;9001
	cp 003h		;9002
	jr c,L_8FCF		;9004
	ret			;9006

; ----------------------------------------------------------------------
; EL JEFE DE LA FASE 2. Otros ocho estados, en la tabla de 0x90AC del cartucho.
; ----------------------------------------------------------------------
jefe_de_la_fase_2:
	ld a,(0e3c0h)		;9007
	or a			;900a   ; mientras no se le haya matado, tocarlo mata
	jr nz,L_9013		;900b
	call toca_el_jefe_3_al_muneco		;900d
	jp nc,mata_al_muneco		;9010   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
L_9013:
	ld a,(0e3b0h)		;9013
	dec a			;9016   ; estado 0: no hay jefe
	ret m			;9017
	cp 004h		;9018   ; con los estados 1, 2 y 3 se empuja el remate
	jr nc,L_9020		;901a
	ld hl,090cdh		;901c   ; DISCO: cambia en jefe_de_la_fase_2; en el cartucho, `ld hl,09156h / push hl / call reparte_por_tabla`
	push hl			;901f
L_9020:
	call reparte_por_tabla		;9020

; ----------------------------------------------------------------------
; DATOS tabla_de_saltos_9023: Tabla de saltos de la despachadora 0x4046 tras
;   el call de 0x9020: 8 punteros a rutinas (0x9033, 0x91AF, 0x91C3, 0x905C,
;   0x9206, 0x9223, 0x923A, 0x9249)
;   0x9023..0x9033  (16 bytes)
DATA_tabla_de_saltos_9023:
	defb 033h,090h,0afh,091h,0c3h,091h,05ch,090h,006h,092h,023h,092h,03ah,092h,049h,092h	; 9023  3.....\...#.:.I.

; ======================================================================
; CODIGO 0x9033..0x9093  (96 bytes)
; ======================================================================


jefe_3_monta:
	call monta_el_jefe_en_la_puerta		;9033   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
jefe_3_sube_sus_patrones:
	ld hl,01c20h		;9036   ; ocho patrones a 0x1C20
	ld de,0aeeah		;9039
	call descomprime		;903c
	ld de,0afd7h		;903f   ; y ocho mas encima
	call descomprime_desde_la_palabra		;9042
	ld hl,01ca0h		;9045   ; seis, espejados, a 0x1D50
	ld de,01d50h		;9048
	ld c,006h		;904b
	call espeja_sprites		;904d
	ld hl,01e00h		;9050   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | y tres a 0x1E00
	ld de,0ab53h		;9053
	call descomprime		;9056
	jp sube_de_estado_al_jefe		;9059
jefe_3_pelea:
	call baja_el_reloj_del_jefe		;905c
	jp z,arranca_al_jefe		;905f   ; al acabarse el reloj, se muere
	call mueve_al_jefe		;9062
	call jefe_3_mira_si_le_han_dado		;9065
	jp nz,arranca_al_jefe		;9068
	ld a,(0e3e1h)		;906b
	or a			;906e
	ret nz			;906f
	ld a,(0e003h)		;9070   ; cada 32 cuadros suelta una rafaga del tipo 10
	and 01fh		;9073
	ret nz			;9075
	ld b,00ah		;9076
	ld ix,0e3d0h		;9078
	jp suelta_una_rafaga		;907c
jefe_3_mira_si_le_han_dado:
	ld a,(0e3e1h)		;907f   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	or a			;9082
	jr nz,L_9088		;9083
	jp espera_al_jefe		;9085
L_9088:
	ld hl,09093h		;9088
	call le_dan_con_esta_caja		;908b
	ld a,(0e3bfh)		;908e
	or a			;9091
	ret			;9092

; ----------------------------------------------------------------------
; DATOS cuatro_bytes_de_0x9111: del cartucho  Los cuatro bytes de la caja del
;   jefe de la fase 2 con la boca cerrada
;   0x9093..0x9097  (4 bytes)
DATA_cuatro_bytes_de_0x9111:
	defb 003h,013h,0feh,01ah	; 9093

; ======================================================================
; CODIGO 0x9097..0x9130  (153 bytes)
; ======================================================================


toca_el_jefe_3_al_muneco:
	ld a,(0e3d3h)		;9097
	add a,002h		;909a   ; su caja, dos pixeles dentro
	ld l,a			;909c
	ld a,(0e3d5h)		;909d
	sub 003h		;90a0
	ld h,a			;90a2
	ld a,(0e3e1h)		;90a3   ; con la boca abierta es una caja de 0x18 por 0x16
	or a			;90a6
	jr z,L_90AF		;90a7
	ld bc,01816h		;90a9
	jp L_86D8		;90ac
L_90AF:
	dec l			;90af   ; y cerrada, dos: la cabeza...
	ld a,h			;90b0
	sub 009h		;90b1
	ld h,a			;90b3
	ld bc,00e28h		;90b4
	call L_86D8		;90b7
	ret nc			;90ba
	ld a,(0e3d3h)		;90bb   ; ...y el cuerpo
	add a,00eh		;90be
	ld l,a			;90c0
	ld a,(0e3d5h)		;90c1
	sub 004h		;90c4
	ld h,a			;90c6
	ld bc,0100fh		;90c7
	jp L_86D8		;90ca
pinta_al_jefe_3:
	ld a,(0e3b0h)		;90cd   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	cp 004h		;90d0   ; a partir del estado 4 vale el juego de sprites de 0x9160
	ld de,09160h		;90d2
	jr c,L_90F7		;90d5
	ld hl,0e3e0h		;90d7
	inc (hl)			;90da   ; y si no, alterna cada 64 cuadros
	ld a,(hl)			;90db
	and 03fh		;90dc
	jr nz,L_90E7		;90de
	ld (hl),a			;90e0
	inc hl			;90e1
	ld a,001h		;90e2
	xor (hl)			;90e4
	ld (hl),a			;90e5
	dec hl			;90e6
L_90E7:
	inc hl			;90e7
	ld a,(hl)			;90e8
	and a			;90e9
	jr nz,L_90F7		;90ea
	dec hl			;90ec
	bit 2,(hl)		;90ed   ; entre el de 0x9130 y el de 0x9148
	ld de,09130h		;90ef
	jr z,L_90F7		;90f2   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld de,09148h		;90f4
L_90F7:
	ex de,hl			;90f7
	ld b,006h		;90f8   ; seis sprites
	call monta_los_sprites_del_jefe		;90fa
	ld hl,0e338h		;90fd   ; y la cola, 0x34 a la derecha
	ld a,(0e3d3h)		;9100
	add a,034h		;9103
	ld (hl),a			;9105
	ld a,(0e3b0h)		;9106
	cp 004h		;9109   ; clavada en 0x54 a partir del estado 4
	jr c,L_910F		;910b
	ld (hl),054h		;910d
L_910F:
	inc hl			;910f
	ld a,(0e3d5h)		;9110   ; la fila del jefe
	ld (hl),a			;9113
	inc hl			;9114
	ld (hl),0c8h		;9115   ; patron 0xC8, color 1
	inc hl			;9117
	ld (hl),001h		;9118
	ld a,(0e3d1h)		;911a   ; su color cambia con la vida que le queda
	ld c,00fh		;911d
	cp 00ah		;911f
	jr c,L_912B		;9121
	ld c,00ah		;9123
	cp 014h		;9125
	jr c,L_912B		;9127
	ld c,005h		;9129
L_912B:
	ld a,c			;912b
	ld (0e333h),a		;912c
	ret			;912f

; ----------------------------------------------------------------------
; DATOS tres_tramos_de_0x915B: del cartucho  Los leen 0x915B del cartucho
;   (0x9160), 0x90EF y 0x917D del cartucho
;   0x9130..0x9178  (72 bytes)
DATA_tres_tramos_de_0x915B:
	defb 000h,000h,090h,001h	; 9130
	defb 000h,0f3h,094h,001h	; 9134
	defb 000h,00dh,0a8h,001h	; 9138
	defb 010h,0f8h,098h,001h	; 913c
	defb 009h,001h,08ch,00fh	; 9140
	defb 010h,008h,0ach,001h	; 9144
	defb 000h,000h,090h,001h	; 9148
	defb 000h,0f3h,09ch,001h	; 914c
	defb 000h,00dh,0b0h,001h	; 9150
	defb 010h,0f8h,098h,001h	; 9154
	defb 009h,001h,08ch,00fh	; 9158
	defb 010h,008h,0ach,001h	; 915c
	defb 003h,0f8h,0a0h,001h	; 9160
	defb 003h,008h,0b4h,001h	; 9164
	defb 013h,0f8h,0a4h,001h	; 9168
	defb 013h,008h,0b8h,001h	; 916c
	defb 009h,004h,088h,00fh	; 9170
	defb 013h,008h,0b8h,001h	; 9174

; ======================================================================
; CODIGO 0x9178..0x9188  (16 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; EL JEFE DE LA FASE 3. Los mismos ocho estados, en 0x9211 del cartucho.
; ----------------------------------------------------------------------
jefe_de_la_fase_3:
	ld a,(0e3b0h)		;9178
	dec a			;917b   ; estado 0: no hay jefe
	ret m			;917c
	cp 004h		;917d   ; y con los tres primeros, el remate de 0x928E
	jr nc,L_9185		;917f
	ld hl,0928eh		;9181   ; DISCO: cambia en jefe_de_la_fase_3; en el cartucho, `ld hl,09317h / push hl / call reparte_por_tabla`
	push hl			;9184
L_9185:
	call reparte_por_tabla		;9185

; ----------------------------------------------------------------------
; DATOS tabla_de_saltos_9188: Tabla de saltos de la despachadora 0x4046 tras
;   el call de 0x9185: 8 punteros a rutinas (0x9198, 0x91AF, 0x91C3, 0x91E5,
;   0x9206, 0x9223, 0x923A, 0x9249)
;   0x9188..0x9198  (16 bytes)
DATA_tabla_de_saltos_9188:
	defb 098h,091h,0afh,091h,0c3h,091h,0e5h,091h,006h,092h,023h,092h,03ah,092h,049h,092h	; 9188  ..........#.:.I.

; ======================================================================
; CODIGO 0x9198..0x92af  (279 bytes)
; ======================================================================


jefe_4_monta:
	call monta_el_jefe_en_la_puerta		;9198   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
jefe_4_sube_sus_patrones:
	ld de,0ae1dh		;919b   ; diecisiete patrones
	call descomprime_desde_la_palabra		;919e
	ld hl,01f80h		;91a1   ; y tres a 0x1F80
	ld de,0ab53h		;91a4
	call descomprime		;91a7
sube_de_estado_al_jefe:
	ld hl,0e3b0h		;91aa
	inc (hl)			;91ad
	ret			;91ae
jefe_entra_desde_abajo:
	ld a,(0e090h)		;91af
	and 03fh		;91b2   ; uno de cada 64 cuadros
	dec a			;91b4
	ret nz			;91b5
	ld hl,0e3d3h		;91b6
	ld a,(hl)			;91b9
	add a,008h		;91ba   ; sube ocho pixeles
	ld (hl),a			;91bc
	ret m			;91bd
	cp 020h		;91be   ; hasta la fila 0x20
	ret c			;91c0
	jr sube_de_estado_al_jefe		;91c1
jefe_arranca_con_estos_datos:
	ld hl,00208h		;91c3
	ld de,00280h		;91c6
	ld bc,01c20h		;91c9
pon_los_datos_del_jefe:
	ld (0e3b3h),hl		;91cc   ; la velocidad, el paso y el reloj
	ld (0e3d8h),de		;91cf
	ld (0e3b1h),bc		;91d3
	ld hl,00100h		;91d7   ; y la posicion de partida
	ld (0e3d6h),hl		;91da
	ld hl,07820h		;91dd
	ld (0e3b7h),hl		;91e0
	jr sube_de_estado_al_jefe		;91e3
jefe_4_pelea:
	call baja_el_reloj_del_jefe		;91e5
	jp z,arranca_al_jefe		;91e8   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | al acabarse el reloj, se muere
	call mueve_al_jefe		;91eb   ; se mueve
	call haz_los_trozos_del_jefe_4		;91ee   ; y sus trozos
	call espera_al_jefe		;91f1
	jp nz,arranca_al_jefe		;91f4
	ld a,(0e003h)		;91f7   ; cada 32 cuadros, una rafaga del tipo 11
	and 01fh		;91fa
	ret nz			;91fc
	ld b,00bh		;91fd
	ld ix,0e3d0h		;91ff
	jp suelta_una_rafaga		;9203
jefe_muriendose_1:
	call parpadea_el_borde		;9206   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld hl,0e3b1h		;9209   ; 0x30 cuadros
	dec (hl)			;920c
	ret nz			;920d
	ld (hl),030h		;920e
apaga_el_borde_y_suena_el_remate:
	ld b,0e0h		;9210   ; borde a cero
	call pon_registro_7		;9212
	ld a,06bh		;9215   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | y el sonido de que se ha acabado
	call 0c828h		;9217
	ld bc,0005fh		;921a   ; y se aparcan todos los sprites
	call aparca_sprites_bc		;921d
	jp sube_de_estado_al_jefe		;9220
jefe_muriendose_2:
	ld a,(0e003h)		;9223   ; alternando cabeza y cuerpo cada ocho cuadros
	and 008h		;9226
	push af			;9228
	call z,monta_diez_trozos_de_la_cabeza		;9229
	pop af			;922c
	call nz,monta_diez_trozos_del_cuerpo		;922d
baja_el_reloj_y_sube_de_estado:
	ld hl,0e3b1h		;9230
	dec (hl)			;9233
	ret nz			;9234
	ld (hl),030h		;9235
	jp sube_de_estado_al_jefe		;9237
jefe_muriendose_3:
	ld a,(0e003h)		;923a   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	and 008h		;923d   ; alternando cuerpo y cola cada ocho cuadros
	push af			;923f
	call nz,monta_diez_trozos_del_cuerpo		;9240
	pop af			;9243
	call z,monta_diez_trozos_de_la_cola		;9244
	jr baja_el_reloj_y_sube_de_estado		;9247
jefe_muriendose_4:
	ld a,(0e003h)		;9249
	and 008h		;924c
	push af			;924e
	call z,monta_diez_trozos_de_la_cola		;924f
	pop af			;9252   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call nz,aparca_los_diez_sprites		;9253
	ld hl,0e3b1h		;9256
	dec (hl)			;9259
	ret nz			;925a
	ld hl,0e3b0h		;925b   ; y al acabar, se borran sus 0x40 bytes
	ld de,0e3b1h		;925e
	ld bc,0003fh		;9261
	ld (hl),000h		;9264
	ldir		;9266
	ld hl,0e660h		;9268   ; y (0xE660) mata al muneco... o abre la puerta
	ld (hl),001h		;926b
aparca_los_diez_sprites:
	ld bc,00027h		;926d
aparca_sprites_bc:
	ld hl,0e320h		;9270
	ld de,0e321h		;9273
	ld (hl),0e0h		;9276
	ldir		;9278
	ret			;927a
haz_los_trozos_del_jefe_4:
	ld a,(0e003h)		;927b   ; uno de cada dos cuadros
	rra			;927e
	call c,mueve_los_trozos		;927f
	call decide_cuando_sale_cada_trozo		;9282   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | se decide quien sale
	call apaga_los_trozos_gastados		;9285
	call mueve_los_trozos_del_jefe_4		;9288
	jp monta_los_sprites_de_los_trozos		;928b
pinta_al_jefe_4:
	ld hl,092afh		;928e   ; sus nueve sprites, de la tabla de 0x92AF
	ld b,009h		;9291
	call monta_los_sprites_del_jefe		;9293
	call pon_las_tres_bolas		;9296
	ld a,(0e3d1h)		;9299   ; y el color, por la vida que le queda
	ld c,006h		;929c
	cp 00fh		;929e
	jr c,L_92AA		;92a0
	ld c,005h		;92a2
	cp 01eh		;92a4
	jr c,L_92AA		;92a6
	ld c,00eh		;92a8
L_92AA:
	ld a,c			;92aa
	ld (0e323h),a		;92ab
	ret			;92ae

; ----------------------------------------------------------------------
; DATOS tabla_de_0x9317: del cartucho  Nueve sprites [dy][dx][patron][color]:
;   el jefe de la fase 3
;   0x92af..0x92d3  (36 bytes)
DATA_tabla_de_0x9317:
	defb 0fch,000h,060h,008h	; 92af
	defb 0fch,0f6h,064h,00fh	; 92b3
	defb 0fch,006h,068h,00fh	; 92b7
	defb 00ch,0efh,06ch,00fh	; 92bb
	defb 00ch,0ffh,070h,00fh	; 92bf
	defb 00ch,00fh,074h,00fh	; 92c3
	defb 01ch,0f1h,078h,00fh	; 92c7
	defb 01ch,001h,07ch,00fh	; 92cb
	defb 01ch,011h,080h,00fh	; 92cf

; ======================================================================
; CODIGO 0x92d3..0x939b  (200 bytes)
; ======================================================================


apaga_los_trozos_gastados:
	ld ix,0e200h		;92d3
	ld de,00010h		;92d7
	ld b,00bh		;92da
L_92DC:
	ld a,(ix+000h)		;92dc
	cp 002h		;92df   ; solo los del estado 2
	jr nz,L_92FD		;92e1
	bit 2,(ix+00ch)		;92e3   ; su fotograma alterna con el bit 2 de la cuenta
	ld c,088h		;92e7
	jr z,L_92ED		;92e9
	ld c,08ch		;92eb
L_92ED:
	ld (ix+00ah),c		;92ed
	dec (ix+00ch)		;92f0   ; y al acabarse, fuera
	jr nz,L_92FD		;92f3
	ld (ix+000h),000h		;92f5
	ld (ix+003h),0e0h		;92f9
L_92FD:
	add ix,de		;92fd
	djnz L_92DC		;92ff
	ret			;9301
decide_cuando_sale_cada_trozo:
	ld a,(0e602h)		;9302   ; la posicion del muneco
	ld l,a			;9305
	ld a,(0e604h)		;9306
	ld h,a			;9309
	ld ix,0e200h		;930a
	ld b,00ah		;930e
L_9310:
	ld a,(ix+000h)		;9310
	dec a			;9313
	jr nz,L_933A		;9314
	ld a,(ix+00ch)		;9316
	and a			;9319
	jr nz,al_trozo_le_toca_salir		;931a
	ld a,(ix+003h)		;931c   ; los que estan a mas de 0x28 por delante no salen
	sub l			;931f
	add a,028h		;9320
	jp m,L_933A		;9322
	ld a,r		;9325   ; el registro R como numero al azar
	and 00fh		;9327
	add a,008h		;9329
	ld c,a			;932b
	ld a,(ix+005h)		;932c   ; mas la distancia vertical partida por dos: cuanto tarda en salir
	sub h			;932f
	jr nc,L_9334		;9330
	neg		;9332
L_9334:
	sra a		;9334
	add a,c			;9336
	ld (ix+00ch),a		;9337
L_933A:
	ld de,00010h		;933a
	add ix,de		;933d
	djnz L_9310		;933f
	ret			;9341
al_trozo_le_toca_salir:
	dec (ix+00ch)		;9342
	jr nz,L_933A		;9345
	ld (ix+000h),002h		;9347   ; estado 2, tipo 0x0F, y 0x18 cuadros
	ld (ix+001h),00fh		;934b
	ld (ix+00ch),018h		;934f
	jr L_933A		;9353
mueve_los_trozos_del_jefe_4:
	ld a,(0e600h)		;9355
	cp 002h		;9358
	ret z			;935a
	ld ix,0e200h		;935b
	ld b,008h		;935f
L_9361:
	exx			;9361
	ld a,(ix+000h)		;9362   ; solo los estados 1 y 2
	and a			;9365
	jr z,L_936F		;9366
	cp 003h		;9368
	jr nc,L_936F		;936a
	call L_8290		;936c
L_936F:
	exx			;936f
	ld de,00010h		;9370
	add ix,de		;9373
	djnz L_9361		;9375
	ret			;9377
parpadea_el_borde:
	ld a,(0e003h)		;9378   ; entre negro y 0xEE cada dos cuadros
	ld b,0e0h		;937b
	and 002h		;937d
	jr z,L_9383		;937f
	ld b,0eeh		;9381
L_9383:
	jp pon_registro_7		;9383
monta_el_jefe_en_la_puerta:
	call borra_las_variables_del_jefe		;9386   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,0d8h		;9389   ; fila 0xD8, columna 0x78
	ld (0e3d3h),a		;938b
	ld a,078h		;938e
	ld (0e3d5h),a		;9390
	ret			;9393

; ----------------------------------------------------------------------
; EL JEFE DE LAS FASES 6 y 7. Siete estados, en 0x9424 del cartucho.
; ----------------------------------------------------------------------
jefe_de_las_fases_6_y_7:
	ld a,(0e3b0h)		;9394
	dec a			;9397
	call reparte_por_tabla		;9398

; ----------------------------------------------------------------------
; DATOS tabla_de_reparto_9424: 7 entradas; tras el `call 406Ch` de 0x9398;
;   sigue en 0x9432 del cartucho
;   0x939b..0x93a9  (14 bytes)
DATA_tabla_de_reparto_9424:
	defb 0a9h,093h,0c2h,093h,0cbh,093h,006h,092h,023h,092h,03ah,092h,049h,092h	; 939b  ........#.:.I.	DISCO: datos distintos del cartucho (datos tabla_de_reparto_9424) (desde 0x939B, 6 bytes)

; ======================================================================
; CODIGO 0x93a9..0x9462  (185 bytes)
; ======================================================================


jefe_5_monta:
	call borra_las_variables_del_jefe		;93a9   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
jefe_5_sube_sus_patrones:
	ld de,0ab14h		;93ac   ; dos patrones a 0x1E00
	ld hl,01e00h		;93af
	call descomprime		;93b2
	ld hl,01e00h		;93b5   ; y su copia espejada
	ld de,01e90h		;93b8
	ld c,004h		;93bb
	call espeja_sprites		;93bd
	jr L_93C8		;93c0
jefe_5_espera_al_techo:
	ld a,(0e091h)		;93c2
	cp 0d8h		;93c5   ; hasta la fila 0xD8 del tramo
	ret nz			;93c7
L_93C8:
	jp sube_de_estado_al_jefe		;93c8
jefe_5_pelea:
	ld a,(0e090h)		;93cb   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	rra			;93ce   ; uno de cada dos cuadros
	jr c,L_942B		;93cf
	call L_76A1		;93d1   ; sus sprites
	ld ix,0e3d0h		;93d4
	ld a,(0e090h)		;93d8
	cp 00eh		;93db   ; al cuadro 0x0E suelta el primero
	jr nz,L_93E6		;93dd
	ld a,(0e3d0h)		;93df
	or a			;93e2
	call z,pon_un_bicho_del_jefe_5		;93e3
L_93E6:
	call mueve_al_jefe_5		;93e6   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld de,0e348h		;93e9   ; su dibujo
	call pinta_un_bicho_del_jefe_5		;93ec
	ld ix,0e100h		;93ef   ; y los cinco bichos que lleva
	ld b,005h		;93f3
L_93F5:
	ld hl,09462h		;93f5
	ld a,b			;93f8   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call suma_a_a_hl		;93f9
	ld c,(hl)			;93fc
	inc (ix+018h)		;93fd
	ld a,(ix+018h)		;9400
	cp c			;9403
	jr nz,L_9417		;9404
	ld a,(ix+000h)		;9406
	or a			;9409
	jr nz,L_9417		;940a
	call pon_un_bicho_del_jefe_5		;940c
	ld (ix+001h),009h		;940f   ; salen como bichos del tipo 9, con la ranura de patrones 0xC0
	ld (ix+016h),0c0h		;9413
L_9417:
	push bc			;9417
	call mueve_un_bicho_del_jefe_5		;9418   ; se mueven
	pop bc			;941b   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	push bc			;941c
	call le_dan_los_disparos		;941d   ; y se les puede dar
	call toca_al_muneco		;9420
	ld bc,00020h		;9423
	add ix,bc		;9426
	pop bc			;9428
	djnz L_93F5		;9429
L_942B:
	call espera_al_jefe		;942b
	jr nz,jefe_5_se_muere		;942e
	ld a,(0e090h)		;9430
	and 01fh		;9433   ; cada 32 cuadros, una rafaga del tipo 1
	ret nz			;9435
	ld b,001h		;9436
	ld ix,0e3d0h		;9438
	jp suelta_una_rafaga		;943c
jefe_5_se_muere:
	ld a,004h		;943f   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call L_887B		;9441
	ld a,(0e3d3h)		;9444   ; y se aparta 0x10 por cada lado
	sub 010h		;9447
	ld (0e3d3h),a		;9449
	ld a,(0e3d5h)		;944c
	sub 010h		;944f
	ld (0e3d5h),a		;9451
	ret			;9454
pon_un_bicho_del_jefe_5:
	ld (ix+000h),001h		;9455
	ld (ix+003h),020h		;9459   ; fila 0x20, columna 0x7E
	ld (ix+005h),07eh		;945d
	ret			;9461

; ----------------------------------------------------------------------
; DATOS rampa_de_0x93F5: 0x00, 0x33, 0x66, 0x99, 0xCC y 0xFF: seis pasos
;   iguales
;   0x9462..0x9468  (6 bytes)
DATA_rampa_de_0x93F5:
	defb 000h,033h,066h,099h,0cch,0ffh	; 9462

; ======================================================================
; CODIGO 0x9468..0x94c0  (88 bytes)
; ======================================================================


pinta_un_bicho_del_jefe_5:
	ld a,(ix+00ah)		;9468
	cp 018h		;946b   ; el sprite 0x18 tiene su pareja en 0x77ED y los demas en 0x77F5
	ld hl,077edh		;946d
	jr z,L_9475		;9470   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld hl,077f5h		;9472
L_9475:
	ld b,002h		;9475
L_9477:
	ld a,(ix+000h)		;9477
	or a			;947a
	ld a,(ix+003h)		;947b
	jr nz,L_9482		;947e
	ld a,0cah		;9480   ; apagado, a la fila 0xCA
L_9482:
	add a,(hl)			;9482   ; la fila del jefe mas el desplazamiento
	ld (de),a			;9483
	inc hl			;9484
	inc de			;9485
	ld a,(ix+005h)		;9486   ; y la columna
	add a,(hl)			;9489
	ld (de),a			;948a
	inc hl			;948b
	inc de			;948c
	ld a,(hl)			;948d
	add a,0c0h		;948e   ; el patron va 0xC0 mas alla
	ld (de),a			;9490
	inc hl			;9491
	inc de			;9492
	ld c,(hl)			;9493   ; el color de la tabla
	ld a,c			;9494
	cp 005h		;9495   ; el color 5 parpadea segun lo que le quede de vida
	jr nz,L_94B1		;9497
	ld c,00fh		;9499   ; blanco...
	ld a,(0e003h)		;949b
	bit 2,a		;949e
	jr nz,L_94B1		;94a0
	ld a,(ix+001h)		;94a2
	cp 014h		;94a5
	jr c,L_94B1		;94a7
	ld c,004h		;94a9   ; ...azul...
	cp 028h		;94ab
	jr c,L_94B1		;94ad
	ld c,006h		;94af   ; ...o rojo
L_94B1:
	ld a,c			;94b1   ; el color, ya elegido
	ld (de),a			;94b2
	inc hl			;94b3
	inc de			;94b4
	djnz L_9477		;94b5
	ret			;94b7
mueve_un_bicho_del_jefe_5:
	ld a,(ix+000h)		;94b8
	dec a			;94bb
	ret m			;94bc
	call reparte_por_tabla		;94bd

; ----------------------------------------------------------------------
; DATOS tabla_de_reparto_9549: 7 entradas; tras el `call 406Ch` de 0x94BD
;   0x94c0..0x94ce  (14 bytes)
DATA_tabla_de_reparto_9549:
	defb 030h,07eh,0ceh,094h,08ch,07eh,0ebh,07bh,001h,07ch,017h,07ch,066h,07ch	; 94c0  0~...~.{.|.|f|	DISCO: datos distintos del cartucho (datos tabla_de_reparto_9549) (desde 0x94C2, 2 bytes)

; ======================================================================
; CODIGO 0x94ce..0x94f9  (43 bytes)
; ======================================================================


bicho_del_jefe_apunta:
	call bicho_09_dispara_y_se_mueve		;94ce   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(ix+003h)		;94d1
	cp 038h		;94d4   ; pasada la fila 0x38
	ret c			;94d6
	call angulo_al_muneco		;94d7   ; se lanza al muneco al doble de velocidad
	call seno_y_coseno		;94da
	ld h,b			;94dd
	ld l,c			;94de
	add hl,hl			;94df
	ld (ix+006h),l		;94e0
	ld (ix+007h),h		;94e3
	ld h,d			;94e6
	ld l,e			;94e7
	add hl,hl			;94e8
	ld (ix+008h),l		;94e9
	ld (ix+009h),h		;94ec
	jr $+28		;94ef
mueve_al_jefe_5:
	ld a,(ix+000h)		;94f1
	dec a			;94f4
	ret m			;94f5
	call reparte_por_tabla		;94f6

; ----------------------------------------------------------------------
; DATOS tabla_de_reparto_9582: 3 entradas; tras el `call 406Ch` de 0x94F6
;   0x94f9..0x94ff  (6 bytes)
DATA_tabla_de_reparto_9582:
	defb 033h,07eh,0ffh,094h,00fh,095h	; 94f9

; ======================================================================
; CODIGO 0x94ff..0x956e  (111 bytes)
; ======================================================================


jefe_5_entra:
	call L_7E8F		;94ff   ; DISCO: cambia en datos tabla_de_reparto_9582; en el cartucho, `call L_7F18 / ld a,(0e3d3h) / cp 038h`
	ld a,(0e3d3h)		;9502
	cp 038h		;9505   ; hasta la fila 0x38
	ret c			;9507
	call jefe_5_apunta_al_muneco		;9508
L_950B:
	inc (ix+000h)		;950b
	ret			;950e
jefe_5_carga:
	call L_7E8F		;950f
	dec (ix+00eh)		;9512
	ret nz			;9515
jefe_5_apunta_al_muneco:
	call angulo_al_muneco		;9516
	call seno_y_coseno		;9519   ; su seno y su coseno
	ld a,(0e3d1h)		;951c   ; y va mas deprisa cuanta menos vida le queda
	cp 014h		;951f
	jr c,L_954E		;9521
	cp 028h		;9523
	jr c,L_9531		;9525
	ld h,b			;9527   ; con poca vida, al doble
	ld l,c			;9528
	add hl,hl			;9529
	ld b,h			;952a
	ld c,l			;952b
	ex de,hl			;952c
	add hl,hl			;952d
	ex de,hl			;952e
	jr L_954E		;952f
L_9531:
	ld h,b			;9531   ; y con la mitad, a la mitad
	ld l,c			;9532
	srl b		;9533
	rr c		;9535
	bit 6,b		;9537   ; con signo: si el bit 6 estaba puesto, se estira el 7
	jr z,L_953D		;9539
	set 7,b		;953b
L_953D:
	add hl,bc			;953d   ; la mitad, sumada: por tres cuartos
	ld b,h			;953e
	ld c,l			;953f
	ld h,d			;9540
	ld l,e			;9541
	srl d		;9542   ; y lo mismo con la otra componente
	rr e		;9544
	bit 6,d		;9546
	jr z,L_954C		;9548
	set 7,d		;954a
L_954C:
	add hl,de			;954c
	ex de,hl			;954d
L_954E:
	ld (0e3d6h),bc		;954e   ; la velocidad, y 0x30 cuadros de carga
	ld (0e3d8h),de		;9552
	ld (ix+00eh),030h		;9556
	ret			;955a

; ----------------------------------------------------------------------
; EL JEFE DE LA FASE 5, el de las seis puertas. Nueve estados en 0x95F7 del cartucho.
; ----------------------------------------------------------------------
jefe_de_la_fase_5:
	call pinta_el_decorado_del_jefe_6		;955b   ; su decorado
	ld a,(0e3b0h)		;955e
	dec a			;9561
	ret m			;9562
	cp 005h		;9563
	jr nc,L_956B		;9565
	ld hl,09643h		;9567
	push hl			;956a   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
L_956B:
	call reparte_por_tabla		;956b

; ----------------------------------------------------------------------
; DATOS tabla_de_saltos_956e: Tabla de saltos de la despachadora 0x4046 tras
;   el call de 0x956B: 9 punteros a rutinas (0x9580, 0x91AF, 0x95D9, 0x95FE,
;   0x9638, 0x9206, 0x9223, 0x923A, 0x9249)
;   0x956e..0x9580  (18 bytes)
DATA_tabla_de_saltos_956e:
	defb 080h,095h,0afh,091h,0d9h,095h,0feh,095h,038h,096h,006h,092h,023h,092h,03ah,092h	; 956e  ........8...#.:.
	defb 049h,092h	; 957e

; ======================================================================
; CODIGO 0x9580..0x95d3  (83 bytes)
; ======================================================================


jefe_6_monta:
	call borra_las_variables_del_jefe		;9580   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,0d8h		;9583   ; fila 0xD8, columna 0x68
	ld (0e3d3h),a		;9585
	ld a,068h		;9588
	ld (0e3d5h),a		;958a
	ld a,003h		;958d
	ld (0e3e0h),a		;958f
	ld ix,0e400h		;9592   ; las SEIS puertas, de 0x10 en 0x10 desde 0xE400
	ld hl,095d3h		;9596   ; sus columnas, de la tira de 0x95D3
	ld de,00010h		;9599
	ld b,006h		;959c
L_959E:
	ld (ix+000h),001h		;959e
	ld a,(hl)			;95a2
	inc hl			;95a3
	ld (ix+004h),a		;95a4
	ld (ix+003h),00fh		;95a7   ; con 0x0F de fotograma y 0x14 de aguante
	ld (ix+008h),014h		;95ab
	add ix,de		;95af
	djnz L_959E		;95b1
	xor a			;95b3
	ld (0e400h),a		;95b4   ; la primera, apagada
	ld a,040h		;95b7
	ld (0e408h),a		;95b9
jefe_6_sube_sus_patrones:
	ld de,0b09bh		;95bc   ; cinco patrones
	call descomprime_desde_la_palabra		;95bf   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	jp jefe_1_sube_sus_patrones		;95c2
borra_las_variables_del_jefe:
	ld hl,0e3d0h		;95c5   ; los 0xE0 bytes de 0xE3D0
	ld de,0e3d1h		;95c8
	ld bc,000dfh		;95cb
	ld (hl),000h		;95ce
	ldir		;95d0
	ret			;95d2

; ----------------------------------------------------------------------
; DATOS seis_bytes_de_0x9596: Las columnas de las seis puertas del jefe de la
;   fase 5
;   0x95d3..0x95d9  (6 bytes)
DATA_seis_bytes_de_0x9596:
	defb 080h,030h,070h,0a0h,080h,0e0h	; 95d3

; ======================================================================
; CODIGO 0x95d9..0x9667  (142 bytes)
; ======================================================================


jefe_6_entra:
	call monta_el_decorado_del_jefe		;95d9   ; su decorado
	ld hl,0e604h		;95dc   ; y persigue la columna del muneco, redondeada a ocho
	ld a,(hl)			;95df
	and 0f8h		;95e0
	ld (0e3dah),a		;95e2
	ld b,a			;95e5
	ld a,(0e3d5h)		;95e6
	and 0f8h		;95e9
	add a,010h		;95eb
	cp b			;95ed
	ld hl,00000h		;95ee
	jr z,L_95F8		;95f1
	inc h			;95f3
	jr c,L_95F8		;95f4
	ld h,0ffh		;95f6
L_95F8:
	ld (0e3d8h),hl		;95f8
L_95FB:
	jp sube_de_estado_al_jefe		;95fb
jefe_6_se_mueve:
	ld a,(0e003h)		;95fe   ; alterna sus dos dibujos cada cuatro cuadros
	bit 2,a		;9601
	ld a,001h		;9603
	jr z,L_9608		;9605
	dec a			;9607
L_9608:
	ld (0e3e1h),a		;9608
	ld hl,(0e3d4h)		;960b
	ld a,h			;960e
	and 0f8h		;960f
	add a,010h		;9611
	ld c,a			;9613
	ld a,(0e3dah)		;9614   ; hasta llegar a la columna que buscaba
	cp c			;9617
	jr z,L_9631		;9618
	ld de,(0e3d8h)		;961a
	add hl,de			;961e
	ld (0e3d4h),hl		;961f
	ld a,h			;9622
	cp 020h		;9623   ; topado entre 0x20 y 0xB0
	ld h,020h		;9625
	jr c,L_962E		;9627
	cp 0b0h		;9629
	ld h,0b0h		;962b
	ret c			;962d
L_962E:
	ld (0e3d4h),hl		;962e
L_9631:
	ld a,050h		;9631   ; y 0x50 cuadros parado
	ld (0e3dbh),a		;9633
	jr L_95FB		;9636
jefe_6_espera:
	ld hl,0e3dbh		;9638
	dec (hl)			;963b   ; el reloj de la espera
	ret nz			;963c
	ld a,003h		;963d   ; y a abrir las puertas
	ld (0e3b0h),a		;963f
	ret			;9642
haz_las_seis_puertas:
	ld a,(0e3b0h)		;9643
	cp 003h		;9646   ; hasta el estado 3 no se abren
	jr c,L_965C		;9648
	ld ix,0e400h		;964a
	ld b,006h		;964e
	ld de,00010h		;9650
L_9653:
	exx			;9653
	call haz_una_puerta		;9654   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	exx			;9657
	add ix,de		;9658
	djnz L_9653		;965a
L_965C:
	jp pinta_las_seis_puertas		;965c
haz_una_puerta:
	ld a,(ix+000h)		;965f
	dec a			;9662
	ret m			;9663
	call reparte_por_tabla		;9664

; ----------------------------------------------------------------------
; DATOS tabla_de_saltos_9667: Tabla de saltos de la despachadora 0x4046 tras
;   el call de 0x9664: 4 punteros a rutinas (0x966F, 0x9722, 0x974D, 0x9767)
;   0x9667..0x966f  (8 bytes)
DATA_tabla_de_saltos_9667:
	defb 06fh,096h,022h,097h,04dh,097h,067h,097h	; 9667  o.".M.g.

; ======================================================================
; CODIGO 0x966f..0x971c  (173 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; UNA PUERTA CERRADA. Los disparos la van rompiendo: cada uno le suma lo
; que diga su arma en la tabla de 0x971C, y al llegar a (ix+8) se abre.
; ----------------------------------------------------------------------
puerta_cerrada:
	ld a,(ix+002h)		;966f
	and 0fbh		;9672
	cp 002h		;9674   ; solo el estado 2 se puede romper
	jr nz,L_96B9		;9676
	ld iy,0e620h		;9678   ; las tres ranuras de disparo
	ld b,003h		;967c
L_967E:
	push bc			;967e
	ld a,(iy+000h)		;967f
	rla			;9682
	jr c,L_96B1		;9683
	push iy		;9685
	pop hl			;9687
	call toca_el_disparo_a_la_puerta		;9688   ; si toca
	jr c,L_96B1		;968b   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,00bh		;968d   ; suena el golpe
	call 0c828h		;968f
	set 7,(iy+000h)		;9692   ; el disparo se gasta
	ld a,(iy+005h)		;9696
	srl a		;9699
	ld hl,0971ch		;969b   ; y el arma dice cuanto suma, de la tabla de 0x971C
	call suma_a_a_hl		;969e   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(ix+001h)		;96a1
	add a,(hl)			;96a4
	ld (ix+001h),a		;96a5
	cp (ix+008h)		;96a8   ; al llegar al aguante, la puerta se abre
	jr c,L_96B1		;96ab
	pop bc			;96ad
	jp sube_de_estado_la_puerta		;96ae
L_96B1:
	pop bc			;96b1
	ld de,00010h		;96b2
	add iy,de		;96b5
	djnz L_967E		;96b7
L_96B9:
	call dispara_la_puerta		;96b9
	ld a,(ix+001h)		;96bc   ; lo roto que este
	ld b,00fh		;96bf   ; el fotograma va con lo roto que este: 0x0F, 7, 0x0A, 9 y 8
	cp 006h		;96c1
	jr c,L_96D7		;96c3
	ld b,007h		;96c5
	cp 00bh		;96c7
	jr c,L_96D7		;96c9
	ld b,00ah		;96cb
	cp 010h		;96cd
	jr c,L_96D7		;96cf
	dec b			;96d1
	cp 015h		;96d2
	jr c,L_96D7		;96d4
	dec b			;96d6
L_96D7:
	ld (ix+003h),b		;96d7
	ld a,(ix+004h)		;96da   ; su reloj
	sub 008h		;96dd
	ld c,a			;96df
	ld a,(ix+005h)		;96e0
	and a			;96e3
	jr z,la_puerta_arranca		;96e4   ; con el reloj a cero se arranca
	cp c			;96e6   ; y al llegar a la mitad se da la vuelta
	jr nz,L_96FB		;96e7
	ld a,(ix+002h)		;96e9
	and 002h		;96ec
	xor 002h		;96ee
	ld (ix+002h),a		;96f0
	bit 1,a		;96f3
	jr nz,L_96FB		;96f5
	ld (ix+005h),020h		;96f7
L_96FB:
	dec (ix+005h)		;96fb   ; cada dieciseis pasos, cambio de dibujo
	ld a,(ix+005h)		;96fe
	and 00fh		;9701
	ret nz			;9703
	ld a,(ix+002h)		;9704
	xor 004h		;9707
	ld (ix+002h),a		;9709
	ret			;970c
la_puerta_arranca:
	ld a,(ix+004h)		;970d
	ld (ix+005h),a		;9710   ; el reloj entero
	ld a,(ix+002h)		;9713
	xor 001h		;9716
	ld (ix+002h),a		;9718
	ret			;971b

; ----------------------------------------------------------------------
; DATOS seis_bytes_de_0x969B: Lo que suma cada arma al romper una puerta: uno
;   las tres primeras y dos las otras tres
;   0x971c..0x9722  (6 bytes)
DATA_seis_bytes_de_0x969B:
	defb 001h,001h,001h,002h,002h,002h	; 971c

; ======================================================================
; CODIGO 0x9722..0x983a  (280 bytes)
; ======================================================================


puerta_abierta:
	ld hl,0e3f0h		;9722
	inc (hl)			;9725   ; una puerta abierta mas
	ld a,(hl)			;9726
	cp 006h		;9727   ; y con las SEIS, el jefe se muere
	jr nz,L_9740		;9729
	exx			;972b
	push bc			;972c
	push de			;972d
	push hl			;972e
	ld hl,0e3d5h		;972f
	ld a,(hl)			;9732
	add a,018h		;9733   ; y se hunde 0x18
	ld (hl),a			;9735
	ld a,006h		;9736
	call L_887B		;9738
	pop hl			;973b
	pop de			;973c
	pop bc			;973d
	exx			;973e
	ret			;973f
L_9740:
	ld a,04dh		;9740   ; con su sonido
	call 0c828h		;9742   ; DISCO: al gancho (suena) en vez de `call pide_pieza_si_la_escena_lo_permite`
	ld (ix+003h),009h		;9745
	ld a,020h		;9749
	jr pon_el_reloj_de_la_puerta		;974b
puerta_abriendose:
	ld a,(ix+005h)		;974d
	bit 1,a		;9750   ; alterna sus dos dibujos
	ld a,008h		;9752
	jr z,L_9757		;9754
	inc a			;9756
L_9757:
	ld (ix+002h),a		;9757
	dec (ix+005h)		;975a
	ret nz			;975d
	ld a,020h		;975e
pon_el_reloj_de_la_puerta:
	ld (ix+005h),a		;9760
sube_de_estado_la_puerta:
	inc (ix+000h)		;9763
	ret			;9766
puerta_cerrandose:
	bit 1,(ix+005h)		;9767
	ld a,009h		;976b
	jr z,L_9770		;976d
	inc a			;976f
L_9770:
	ld (ix+002h),a		;9770
	dec (ix+005h)		;9773
	ret nz			;9776
	ld (ix+002h),00bh		;9777   ; y vuelve a estar cerrada
	ld (ix+003h),006h		;977b
	ld (ix+000h),000h		;977f
	ld a,(0e3f0h)		;9783   ; con cinco abiertas, la sexta tambien se abre
	sub 005h		;9786
	ret nz			;9788
	inc a			;9789
	ld (0e400h),a		;978a
	ret			;978d
dispara_la_puerta:
	ld a,(ix+002h)		;978e
	and 0fbh		;9791   ; solo las cerradas
	cp 002h		;9793
	ret nz			;9795
	ld a,(0e3f0h)		;9796   ; cuantas mas puertas abiertas, mas a menudo dispara
	ld c,03fh		;9799
	cp 002h		;979b
	jr c,L_97A7		;979d
	ld c,01fh		;979f
	cp 004h		;97a1
	jr c,L_97A7		;97a3
	ld c,00fh		;97a5
L_97A7:
	ld a,(ix+005h)		;97a7
	and c			;97aa   ; solo cada tantos cuadros
	ret nz			;97ab
	ld hl,0e463h		;97ac   ; desde su posicion
	ld a,(ix+006h)		;97af   ; nueve a la derecha
	add a,009h		;97b2
	ld (hl),a			;97b4
	inc hl			;97b5
	inc hl			;97b6
	ld a,(ix+007h)		;97b7   ; y seis abajo
	add a,006h		;97ba
	ld (hl),a			;97bc
	push ix		;97bd   ; se guarda todo, que la rafaga usa IX y los registros alternos
	exx			;97bf
	push bc			;97c0
	push de			;97c1
	push hl			;97c2
	ld ix,0e460h		;97c3
	ld b,00eh		;97c7   ; una rafaga del tipo 14
	call suelta_una_rafaga		;97c9
	pop hl			;97cc
	pop de			;97cd
	pop bc			;97ce
	exx			;97cf
	pop ix		;97d0
	ret			;97d2
pinta_el_decorado_del_jefe_6:
	ld a,(0e3b0h)		;97d3
	cp 003h		;97d6   ; hasta el estado 3, nada
	ret c			;97d8
	ld a,(0e3b0h)		;97d9
	cp 006h		;97dc
	push af			;97de
	call nz,vuelca_la_banda_de_arriba		;97df   ; la banda de arriba
	pop af			;97e2
	ret nc			;97e3
	ld de,0e3d3h		;97e4
	ld a,(de)			;97e7
	ld l,a			;97e8
	inc de			;97e9
	inc de			;97ea
	ld a,(de)			;97eb
	and 0f8h		;97ec
	ld h,a			;97ee
	call pinta_el_cuadro		;97ef   ; y su cuadro
	jp L_8BAB		;97f2   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
pinta_las_seis_puertas:
	ld a,(0e3b0h)		;97f5
	cp 006h		;97f8
	ret nc			;97fa
	ld de,0e320h		;97fb   ; los seis sprites, desde 0xE320
	ld hl,0983ah		;97fe
	ld ix,0e400h		;9801
	ld b,006h		;9805
L_9807:
	ld a,(0e3d3h)		;9807   ; la fila del jefe mas el desplazamiento de 0x983A
	add a,(hl)			;980a
	ld (de),a			;980b
	ld (ix+006h),a		;980c
	inc de			;980f
	inc hl			;9810
	ld a,(0e3d5h)		;9811   ; y la columna, redondeada a ocho
	and 0f8h		;9814
	add a,(hl)			;9816
	ld (de),a			;9817
	ld (ix+007h),a		;9818
	inc de			;981b
	inc hl			;981c
	push hl			;981d
	ld hl,09846h		;981e   ; el patron, de la tira de 0x9846
	ld a,(ix+002h)		;9821   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call suma_a_a_hl		;9824
	ld a,(hl)			;9827
	ld (de),a			;9828
	inc de			;9829
	ld a,(ix+003h)		;982a
	ld (de),a			;982d
	ex de,hl			;982e
	ld de,00010h		;982f
	add ix,de		;9832
	ex de,hl			;9834
	pop hl			;9835
	inc de			;9836
	djnz L_9807		;9837
	ret			;9839

; ----------------------------------------------------------------------
; DATOS tabla_de_0x97FE: La leen 0x97FE y 0x981E
;   0x983a..0x9852  (24 bytes)
DATA_tabla_de_0x97FE:
	defb 0fch,010h,002h,003h	; 983a
	defb 002h,01dh,00ch,010h	; 983e
	defb 012h,003h,012h,01dh	; 9842
	defb 090h,08ch,084h,08ch	; 9846
	defb 090h,08ch,088h,08ch	; 984a
	defb 048h,050h,054h,094h	; 984e

; ======================================================================
; CODIGO 0x9852..0x9909  (183 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; LE DAN LOS DISPAROS AL JEFE. Cada fase trae en la tabla de 0x9910 los
; cuatro bytes de su caja -alto, ancho y los dos desplazamientos- y en
; la de 0x9909, cuantos impactos aguanta.
; ----------------------------------------------------------------------
le_dan_los_disparos_al_jefe:
	ld a,(0e065h)		;9852   ; su fase, por cuatro
	add a,a			;9855
	add a,a			;9856
	ld hl,09910h		;9857
	call suma_a_a_hl		;985a   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
le_dan_con_esta_caja:
	ld de,0e3bbh		;985d   ; los cuatro bytes de la caja, a 0xE3BB
	ld bc,00004h		;9860
	ldir		;9863
	ld ix,0e620h		;9865   ; las tres ranuras de disparo
	ld b,003h		;9869
L_986B:
	bit 7,(ix+000h)		;986b   ; saltando las vacias
	jr nz,L_98A6		;986f
	ld a,(ix+005h)		;9871
	ld hl,0992ch		;9874   ; el arma decide su caja, de la tabla de 0x992C
	add a,a			;9877   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call suma_a_a_hl		;9878
	ld a,(0e3bbh)		;987b
	add a,(hl)			;987e
	ld e,a			;987f
	ld a,(0e3bch)		;9880
	add a,e			;9883
	ld d,a			;9884
	ld a,(0e3d5h)		;9885   ; la distancia vertical...
	sub (ix+004h)		;9888
	neg		;988b
	add a,e			;988d
	cp d			;988e
	jr nc,L_98A6		;988f
	ld a,(0e3bdh)		;9891
	ld e,a			;9894
	ld a,(0e3beh)		;9895
	ld d,a			;9898
	ld a,(0e3d3h)		;9899   ; ...y la horizontal, contra la caja
	sub (ix+002h)		;989c
	neg		;989f
	add a,e			;98a1
	cp d			;98a2
	call c,dale_al_jefe		;98a3
L_98A6:
	ld de,00010h		;98a6
	add ix,de		;98a9
	djnz L_986B		;98ab
	ret			;98ad
dale_al_jefe:
	ld (ix+002h),0e0h		;98ae   ; el disparo se apaga
	set 7,(ix+000h)		;98b2
	ld a,(0e3bfh)		;98b6   ; y si ya estaba muerto, no cuenta
	and a			;98b9
	ret nz			;98ba
	call la_fase_2_tiene_la_boca_abierta		;98bb   ; la fase 2 solo se deja dar con la boca abierta...
	ld a,00ch		;98be   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	jp z,0c828h		;98c0
	call la_fase_4_tiene_el_rayo_apagado		;98c3   ; ...y la fase 4, con el rayo apagado
	ld a,00ch		;98c6
	jp z,0c828h		;98c8
	ld a,00bh		;98cb   ; su sonido
	call 0c828h		;98cd
	inc hl			;98d0
	ld e,(hl)			;98d1
	ld a,(0e065h)		;98d2
	ld hl,09909h		;98d5   ; cuanto aguanta esta fase, de la tabla de 0x9909
	call suma_a_a_hl		;98d8
	ld c,(hl)			;98db
	ld hl,0e3d1h		;98dc
	ld a,(hl)			;98df
	add a,e			;98e0   ; un impacto mas
	ld (hl),a			;98e1
	cp c			;98e2
	ret c			;98e3
	ld a,001h		;98e4
	ld (0e3bfh),a		;98e6   ; y al llegar, se muere
	pop bc			;98e9
	ld de,00000h		;98ea   ; con un punto, que es lo que dispara el marcador
	ld c,001h		;98ed
	jp suma_puntos		;98ef
la_fase_2_tiene_la_boca_abierta:
	ld a,(0e065h)		;98f2   ; la fase 2
	cp 002h		;98f5
	ret nz			;98f7
	ld a,(0e3e1h)		;98f8   ; con (0xE3E1) a uno tiene la boca abierta
	dec a			;98fb
	ret			;98fc
la_fase_4_tiene_el_rayo_apagado:
	ld a,(0e065h)		;98fd   ; la fase 4
	cp 004h		;9900
	ret nz			;9902
	ld a,(0e3e2h)		;9903   ; con el bit 0 de (0xE3E2) el rayo esta encendido
	bit 0,a		;9906
	ret			;9908

; ----------------------------------------------------------------------
; DATOS tabla_de_0x995E: del cartucho  0x995E del cartucho la indexa con
;   (0xE065), que es la fase; 0x9857 y 0x9874 entran en 0x9910 y 0x992C
;   0x9909..0x9944  (59 bytes)
DATA_tabla_de_0x995E:
	defb 014h,01eh,01eh,02dh,02dh,02dh,03ch,0f2h	; 9909  ...---<.
	defb 01ah,0f8h,010h,000h,010h,000h,010h,0feh	; 9911  ........
	defb 00eh,0fbh,011h,001h,00bh,0f9h,005h,0f4h	; 9919  ........
	defb 01ch,0f2h,00ch,0f5h,01dh,0f8h,012h,006h	; 9921  ........
	defb 006h,006h,00ch,004h,001h,004h,001h,00dh	; 9929  ........
	defb 001h,00dh,001h,005h,001h,00dh,001h,00ah	; 9931  ........
	defb 002h,00ah,002h,005h,002h,005h,002h,005h	; 9939  ........
	defb 002h,005h,002h	; 9941

; ----------------------------------------------------------------------
; DATOS tabla_de_las_ocho_fases_9944: parte (0x99CD-0x9A6D del cartucho) de
;   tabla_de_las_ocho_fases: Ocho entradas de cuatro bytes -0x53B4 indexa con
;   (0xE062)*4-: la lista de tramos y el final del mapa de bits. Los ocho
;   pares van seguidos y sin hueco de 0x9E3D del cartucho a 0xA5B4 del
;   cartucho (con 119 bytes distintos del cartucho)
;   0x9944..0x99e4  (160 bytes)
DATA_tabla_de_las_ocho_fases_9944:
	defb 0b4h,09dh,09ch,09eh,0a4h,09eh,0ceh,09fh,0d5h,09fh,0ach,0a0h,0b3h,0a0h,076h,0a1h	; 9944  ..............v.
	defb 07dh,0a1h,059h,0a2h,060h,0a2h,043h,0a3h,04ah,0a3h,03ah,0a4h,041h,0a4h,024h,0a5h	; 9954  }.Y.`.C.J.:.A.$.
	defb 0f3h,099h,003h,09ah,013h,09ah,023h,09ah,0e4h,099h,033h,09ah,043h,09ah,053h,09ah	; 9964  ......#...3.C.S.
	defb 063h,09ah,073h,09ah,083h,09ah,093h,09ah,0a3h,09ah,0b3h,09ah,0c3h,09ah,0e1h,09ah	; 9974  c.s.............
	defb 0f1h,09ah,001h,09bh,011h,09bh,021h,09bh,031h,09bh,041h,09bh,051h,09bh,061h,09bh	; 9984  ......!.1.A.Q.a.
	defb 071h,09bh,081h,09bh,098h,09bh,0b5h,09bh,0c5h,09bh,0d5h,09bh,0a5h,09bh,0d1h,09ah	; 9994  q...............
	defb 0e5h,09bh,003h,09ch,013h,09ch,023h,09ch,033h,09ch,043h,09ch,0f3h,09bh,053h,09ch	; 99a4  ......#.3.C...S.
	defb 06bh,09ch,06fh,09ch,063h,09ch,07fh,09ch,08fh,09ch,0a7h,09ch,097h,09ch,0b7h,09ch	; 99b4  k.o.c...........
	defb 0c7h,09ch,0d7h,09ch,0e7h,09ch,0f7h,09ch,007h,09dh,017h,09dh,027h,09dh,037h,09dh	; 99c4  ............'.7.
	defb 091h,09bh,054h,09dh,064h,09dh,074h,09dh,084h,09dh,094h,09dh,0a4h,09dh,044h,09dh	; 99d4  ..T.d.t.......D.

; ----------------------------------------------------------------------
; DATOS bloques_de_4x4: Los bloques que apunta la tabla de 0x99ED del
;   cartucho: dieciseis casillas cada uno, cuatro filas de cuatro. Algunos SE
;   SOLAPAN -0x9B98 y 0x9BB5 caen a medio bloque de otro-, que es otra vuelta
;   de tuerca de la compresion del decorado
;   0x99e4..0x9db4  (976 bytes)
DATA_bloques_de_4x4:
	defb 085h,09dh,080h,080h	; 99e4
	defb 096h,088h,080h,080h	; 99e8
	defb 08bh,09ah,0e9h,080h	; 99ec
	defb 08fh,094h,091h,080h	; 99f0
	defb 080h,081h,080h,082h	; 99f4
	defb 080h,083h,080h,083h	; 99f8
	defb 081h,080h,080h,080h	; 99fc
	defb 083h,080h,081h,050h	; 9a00
	defb 051h,050h,051h,043h	; 9a04
	defb 044h,043h,044h,04bh	; 9a08
	defb 04bh,04bh,04bh,084h	; 9a0c
	defb 085h,084h,085h,03fh	; 9a10
	defb 040h,041h,042h,03fh	; 9a14
	defb 040h,041h,042h,03fh	; 9a18
	defb 040h,041h,042h,03fh	; 9a1c
	defb 040h,041h,042h,07fh	; 9a20
	defb 054h,055h,076h,05ch	; 9a24
	defb 05dh,05eh,077h,07fh	; 9a28
	defb 05bh,05fh,074h,07fh	; 9a2c
	defb 057h,07fh,078h,067h	; 9a30
	defb 068h,067h,068h,043h	; 9a34
	defb 044h,043h,044h,04bh	; 9a38
	defb 04bh,04bh,04bh,08eh	; 9a3c
	defb 08fh,08eh,08fh,07fh	; 9a40
	defb 07fh,058h,079h,07fh	; 9a44
	defb 057h,07fh,076h,063h	; 9a48
	defb 066h,067h,07dh,07fh	; 9a4c
	defb 058h,068h,07eh,086h	; 9a50
	defb 080h,086h,080h,052h	; 9a54
	defb 053h,059h,086h,07fh	; 9a58
	defb 07fh,07fh,07ch,07fh	; 9a5c
	defb 07fh,058h,07ah,060h	; 9a60
	defb 062h,062h,076h,061h	; 9a64
	defb 061h,05ah,075h,087h	; 9a68
	defb 088h,089h,080h,080h	; 9a6c
	defb 086h,080h,086h,045h	; 9a70
	defb 045h,045h,045h,046h	; 9a74
	defb 046h,046h,046h,071h	; 9a78
	defb 047h,047h,047h,080h	; 9a7c
	defb 072h,048h,048h,045h	; 9a80
	defb 045h,045h,045h,046h	; 9a84
	defb 046h,046h,046h,047h	; 9a88
	defb 047h,047h,047h,048h	; 9a8c
	defb 048h,048h,048h,086h	; 9a90
	defb 08eh,08fh,090h,088h	; 9a94
	defb 09bh,091h,092h,087h	; 9a98
	defb 09ch,093h,094h,089h	; 9a9c
	defb 09bh,091h,092h,060h	; 9aa0
	defb 080h,080h,080h,05ch	; 9aa4
	defb 055h,059h,056h,05ch	; 9aa8
	defb 05fh,05ah,051h,05ch	; 9aac
	defb 06dh,05eh,051h,05ch	; 9ab0
	defb 052h,053h,051h,05ch	; 9ab4
	defb 001h,054h,051h,05ch	; 9ab8
	defb 05dh,050h,051h,05ch	; 9abc
	defb 06dh,05eh,051h,05ch	; 9ac0
	defb 052h,053h,051h,061h	; 9ac4
	defb 066h,054h,051h,066h	; 9ac8
	defb 066h,05bh,058h,084h	; 9acc
	defb 085h,080h,080h,081h	; 9ad0
	defb 080h,082h,080h,078h	; 9ad4
	defb 079h,083h,081h,07ch	; 9ad8
	defb 07dh,080h,083h,077h	; 9adc
	defb 07fh,062h,064h,055h	; 9ae0
	defb 056h,063h,065h,05eh	; 9ae4
	defb 051h,080h,052h,053h	; 9ae8
	defb 051h,080h,066h,057h	; 9aec
	defb 058h,086h,087h,086h	; 9af0
	defb 087h,088h,089h,088h	; 9af4
	defb 089h,087h,086h,087h	; 9af8
	defb 086h,089h,088h,089h	; 9afc
	defb 088h,0f0h,0efh,0eeh	; 9b00
	defb 087h,0f2h,0f1h,0fbh	; 9b04
	defb 089h,0f4h,0f3h,0fch	; 9b08
	defb 086h,0f2h,0f1h,0fbh	; 9b0c
	defb 088h,086h,09dh,095h	; 9b10
	defb 098h,088h,09eh,096h	; 9b14
	defb 099h,087h,086h,087h	; 9b18
	defb 086h,089h,088h,089h	; 9b1c
	defb 088h,0f8h,0fah,0fdh	; 9b20
	defb 087h,0f9h,0f7h,0feh	; 9b24
	defb 089h,087h,086h,087h	; 9b28
	defb 086h,089h,088h,089h	; 9b2c
	defb 088h,045h,045h,045h	; 9b30
	defb 045h,046h,046h,046h	; 9b34
	defb 046h,069h,047h,047h	; 9b38
	defb 047h,06dh,06ah,048h	; 9b3c
	defb 048h,045h,045h,045h	; 9b40
	defb 045h,046h,046h,046h	; 9b44
	defb 046h,047h,049h,06ch	; 9b48
	defb 06ch,048h,04ah,06dh	; 9b4c
	defb 06dh,05ch,052h,053h	; 9b50
	defb 051h,061h,066h,054h	; 9b54
	defb 051h,066h,066h,05bh	; 9b58
	defb 058h,08ch,08dh,0e8h	; 9b5c
	defb 088h,0b1h,0b3h,0b2h	; 9b60
	defb 0bch,0b1h,0b4h,0c6h	; 9b64
	defb 0c1h,0b8h,0bbh,0c6h	; 9b68
	defb 0c6h,089h,088h,0ebh	; 9b6c
	defb 0eah,060h,087h,086h	; 9b70
	defb 087h,05ch,055h,059h	; 9b74
	defb 056h,05ch,05fh,05ah	; 9b78
	defb 051h,05ch,06dh,05eh	; 9b7c
	defb 051h,086h,087h,086h	; 9b80
	defb 0c0h,0b6h,0b9h,0b5h	; 9b84
	defb 0bch,0b1h,0bah,0bfh	; 9b88
	defb 0bch,0b1h,0beh,06dh	; 9b8c
	defb 0bch,09ch,095h,08ah	; 9b90
	defb 080h,001h,099h,0ech	; 9b94
	defb 080h,080h,080h,080h	; 9b98
	defb 080h,080h,080h,080h	; 9b9c
	defb 080h,080h,080h,080h	; 9ba0
	defb 080h,080h,080h,080h	; 9ba4
	defb 06ah,080h,080h,06bh	; 9ba8
	defb 0b4h,080h,06ch,0b9h	; 9bac
	defb 0b8h,06dh,0beh,0bdh	; 9bb0
	defb 0bch,060h,080h,080h	; 9bb4
	defb 080h,054h,061h,080h	; 9bb8
	defb 080h,058h,059h,062h	; 9bbc
	defb 080h,05ch,05dh,05eh	; 9bc0
	defb 063h,050h,051h,052h	; 9bc4
	defb 053h,054h,055h,056h	; 9bc8
	defb 057h,058h,059h,05ah	; 9bcc
	defb 05bh,05ch,05dh,05eh	; 9bd0
	defb 05fh,064h,051h,052h	; 9bd4
	defb 053h,065h,067h,056h	; 9bd8
	defb 057h,066h,068h,069h	; 9bdc
	defb 05bh,081h,082h,083h	; 9be0
	defb 084h,045h,045h,045h	; 9be4
	defb 045h,046h,046h,046h	; 9be8
	defb 046h,047h,049h,070h	; 9bec
	defb 070h,048h,04ah,080h	; 9bf0
	defb 080h,098h,099h,082h	; 9bf4
	defb 080h,09dh,09ch,083h	; 9bf8
	defb 081h,080h,080h,080h	; 9bfc
	defb 083h,080h,081h,09fh	; 9c00
	defb 080h,081h,080h,07ah	; 9c04
	defb 07bh,076h,080h,06eh	; 9c08
	defb 0ddh,07eh,080h,095h	; 9c0c
	defb 096h,097h,081h,064h	; 9c10
	defb 080h,081h,080h,05ah	; 9c14
	defb 065h,088h,080h,05eh	; 9c18
	defb 05fh,066h,088h,061h	; 9c1c
	defb 062h,063h,067h,056h	; 9c20
	defb 057h,058h,059h,05ah	; 9c24
	defb 05bh,05ch,05dh,05eh	; 9c28
	defb 05fh,060h,054h,061h	; 9c2c
	defb 062h,063h,067h,050h	; 9c30
	defb 057h,058h,059h,051h	; 9c34
	defb 052h,053h,05dh,001h	; 9c38
	defb 001h,084h,085h,001h	; 9c3c
	defb 086h,087h,080h,068h	; 9c40
	defb 069h,068h,069h,043h	; 9c44
	defb 044h,043h,044h,04bh	; 9c48
	defb 04bh,04bh,04bh,08ah	; 9c4c
	defb 089h,08ah,089h,09ah	; 9c50
	defb 0f9h,0f8h,080h,001h	; 9c54
	defb 09bh,09eh,080h,083h	; 9c58
	defb 081h,080h,080h,080h	; 9c5c
	defb 083h,080h,081h,068h	; 9c60
	defb 069h,068h,069h,043h	; 9c64
	defb 044h,043h,044h,04bh	; 9c68
	defb 04bh,04bh,04bh,04bh	; 9c6c
	defb 04bh,04bh,04bh,04bh	; 9c70
	defb 04bh,04bh,04bh,04bh	; 9c74
	defb 04bh,04bh,04bh,08fh	; 9c78
	defb 090h,08fh,090h,068h	; 9c7c
	defb 069h,068h,069h,043h	; 9c80
	defb 044h,043h,044h,04bh	; 9c84
	defb 04bh,04bh,04bh,08fh	; 9c88
	defb 090h,08fh,090h,06fh	; 9c8c
	defb 06dh,06fh,06dh,043h	; 9c90
	defb 044h,043h,044h,04bh	; 9c94
	defb 04bh,04bh,04bh,04bh	; 9c98
	defb 04bh,04bh,04bh,04bh	; 9c9c
	defb 04bh,04bh,04bh,08ah	; 9ca0
	defb 089h,08ah,089h,06fh	; 9ca4
	defb 06dh,06fh,06dh,043h	; 9ca8
	defb 044h,043h,044h,04bh	; 9cac
	defb 04bh,04bh,04bh,08fh	; 9cb0
	defb 090h,08fh,090h,06fh	; 9cb4
	defb 06dh,06fh,06dh,043h	; 9cb8
	defb 044h,043h,044h,04bh	; 9cbc
	defb 04bh,04bh,04bh,08ah	; 9cc0
	defb 089h,08ah,089h,08bh	; 9cc4
	defb 08bh,08bh,08bh,08ch	; 9cc8
	defb 08ch,08ch,08ch,08dh	; 9ccc
	defb 08dh,08dh,08dh,08eh	; 9cd0
	defb 08eh,08eh,08eh,084h	; 9cd4
	defb 080h,081h,080h,001h	; 9cd8
	defb 085h,083h,080h,001h	; 9cdc
	defb 086h,080h,080h,001h	; 9ce0
	defb 087h,080h,081h,088h	; 9ce4
	defb 080h,081h,080h,001h	; 9ce8
	defb 085h,083h,080h,001h	; 9cec
	defb 086h,080h,080h,001h	; 9cf0
	defb 087h,080h,081h,050h	; 9cf4
	defb 051h,052h,053h,051h	; 9cf8
	defb 050h,051h,054h,050h	; 9cfc
	defb 051h,050h,055h,051h	; 9d00
	defb 050h,051h,056h,080h	; 9d04
	defb 080h,081h,080h,082h	; 9d08
	defb 080h,083h,080h,05ah	; 9d0c
	defb 05bh,080h,080h,051h	; 9d10
	defb 050h,05bh,08ch,050h	; 9d14
	defb 051h,057h,059h,058h	; 9d18
	defb 058h,059h,059h,001h	; 9d1c
	defb 001h,08ah,089h,08bh	; 9d20
	defb 08bh,080h,081h,084h	; 9d24
	defb 080h,081h,080h,087h	; 9d28
	defb 080h,083h,080h,083h	; 9d2c
	defb 081h,080h,080h,080h	; 9d30
	defb 083h,080h,081h,080h	; 9d34
	defb 080h,092h,0f5h,080h	; 9d38
	defb 080h,08ch,098h,080h	; 9d3c
	defb 080h,080h,080h,080h	; 9d40
	defb 080h,080h,080h,0fdh	; 9d44
	defb 080h,080h,080h,0e8h	; 9d48
	defb 080h,080h,089h,0fah	; 9d4c
	defb 080h,080h,08dh,0f4h	; 9d50
	defb 06fh,06dh,06dh,0cfh	; 9d54
	defb 043h,044h,043h,044h	; 9d58
	defb 04bh,04bh,04bh,04bh	; 9d5c
	defb 08fh,090h,08fh,090h	; 9d60
	defb 06fh,06dh,06dh,0cfh	; 9d64
	defb 043h,044h,043h,044h	; 9d68
	defb 04bh,04bh,04bh,04bh	; 9d6c
	defb 08ah,089h,08ah,089h	; 9d70
	defb 080h,080h,06bh,073h	; 9d74
	defb 082h,080h,093h,097h	; 9d78
	defb 083h,081h,098h,099h	; 9d7c
	defb 080h,083h,095h,09bh	; 9d80
	defb 090h,091h,092h,080h	; 9d84
	defb 06fh,0f7h,094h,080h	; 9d88
	defb 09ah,0f9h,0f8h,080h	; 9d8c
	defb 09ch,0fbh,096h,081h	; 9d90
	defb 080h,080h,09fh,09dh	; 9d94
	defb 082h,080h,083h,080h	; 9d98
	defb 083h,081h,080h,080h	; 9d9c
	defb 080h,083h,080h,081h	; 9da0
	defb 09eh,0fdh,0ffh,080h	; 9da4
	defb 082h,080h,083h,080h	; 9da8
	defb 083h,081h,080h,080h	; 9dac
	defb 080h,083h,080h,081h	; 9db0

; ----------------------------------------------------------------------
; DATOS mapas_de_las_ocho_fases_9DB4: parte (0x9E3D-0xA5C2 del cartucho) de
;   mapas_de_las_ocho_fases: Los ocho mapas, seguidos y sin un byte suelto
;   entre ellos. Cada uno empieza por la lista de punteros a sus tramos -la
;   que carga (0xE093)- y acaba con el mapa de bits de repeticion, que 0x5564
;   lee HACIA ATRAS desde (0xE095) (con 135 bytes distintos del cartucho)
;   0x9db4..0xa539  (1925 bytes)
DATA_mapas_de_las_ocho_fases_9DB4:
	defb 058h,09eh,048h,09eh,03ch,09eh,02ch,09eh,01ah,09eh,00bh,09eh,000h,09eh,0f0h,09dh	; 9db4  X.H.<.,.........
	defb 0e3h,09dh,0c8h,09dh,000h,00dh,009h,00ah,020h,0a0h,00ah,089h,08dh,00dh,000h,03bh	; 9dc4  ........ .......
	defb 03ch,000h,08dh,00dh,000h,03dh,03eh,000h,08dh,00dh,000h,08dh,00dh,000h,08dh,00dh	; 9dd4  <....=>.........
	defb 000h,08dh,00eh,000h,08eh,000h,005h,002h,085h,000h,00fh,000h,000h,005h,002h,085h	; 9de4  ................
	defb 002h,085h,000h,00fh,000h,08fh,00fh,000h,08fh,00fh,000h,08fh,00fh,000h,08fh,000h	; 9df4  ................
	defb 000h,08fh,000h,005h,002h,085h,000h,00ch,000h,08fh,00dh,000h,08fh,00dh,000h,00dh	; 9e04  ................
	defb 000h,00dh,000h,00dh,000h,08ch,00dh,000h,08dh,00dh,000h,08dh,00dh,000h,08dh,00eh	; 9e14  ................
	defb 000h,08eh,005h,002h,005h,002h,085h,000h,00fh,000h,00fh,000h,08ch,00fh,000h,08dh	; 9e24  ................
	defb 000h,08dh,00fh,000h,08dh,00fh,000h,08eh,00fh,000h,000h,005h,002h,085h,000h,00ch	; 9e34  ................
	defb 000h,00dh,000h,08fh,00dh,000h,08fh,00dh,000h,00dh,000h,00dh,000h,08ch,00dh,000h	; 9e44  ................
	defb 08dh,00dh,000h,08dh,00dh,000h,08dh,00dh,000h,08dh,00eh,000h,08eh,000h,000h,000h	; 9e54  ................
	defb 000h,000h,001h,0ffh,0bbh,0bbh,083h,083h,083h,083h,001h,061h,001h,081h,001h,03dh	; 9e64  ...........a...=
	defb 001h,083h,083h,083h,083h,001h,003h,001h,019h,001h,083h,083h,081h,081h,081h,083h	; 9e74  ................
	defb 083h,083h,083h,083h,079h,001h,081h,083h,083h,003h,083h,083h,081h,001h,029h,001h	; 9e84  ....y.........).
	defb 081h,083h,083h,081h,081h,083h,083h,083h,083h,083h,083h,001h,001h,001h,001h,001h	; 9e94  ................
	defb 081h,09fh,06ah,09fh,058h,09fh,03fh,09fh,02ch,09fh,015h,09fh,002h,09fh,0e9h,09eh	; 9ea4  ..j.X.?.,.......
	defb 0d5h,09eh,0b8h,09eh,000h,034h,009h,00ah,020h,0a0h,00ah,089h,0b4h,033h,032h,000h	; 9eb4  .....4.. ....32.
	defb 0b2h,0b3h,033h,031h,000h,0b1h,0b3h,033h,031h,000h,0b1h,0b3h,033h,031h,000h,0b1h	; 9ec4  ..31...31...31..
	defb 0b3h,035h,036h,000h,0b1h,0b3h,000h,0b6h,0b5h,000h,034h,000h,033h,032h,000h,0b4h	; 9ed4  .56.......4.32..
	defb 033h,031h,000h,0b2h,0b3h,033h,031h,000h,0b1h,0b3h,035h,036h,000h,0b1h,0b3h,000h	; 9ee4  31...31...56....
	defb 0b1h,0b3h,034h,000h,0b1h,0b3h,033h,032h,000h,0b6h,0b5h,035h,036h,000h,000h,000h	; 9ef4  ..4...32...56...
	defb 0b4h,034h,000h,0b2h,0b3h,033h,032h,000h,0b6h,0b5h,033h,031h,000h,033h,031h,000h	; 9f04  .4...32...31.31.
	defb 0b4h,033h,031h,000h,0b2h,0b3h,033h,031h,000h,0b6h,0b5h,033h,031h,000h,033h,031h	; 9f14  .31...31...31.31
	defb 000h,035h,036h,000h,0b4h,000h,0b2h,0b3h,000h,0b1h,0b3h,000h,0b1h,0b3h,000h,0b1h	; 9f24  .56.............
	defb 0b3h,000h,0b1h,0b3h,000h,0b1h,0b3h,034h,000h,0b1h,0b3h,033h,032h,000h,0b6h,0b5h	; 9f34  .......4...32...
	defb 033h,031h,000h,033h,031h,000h,033h,031h,000h,0b4h,033h,031h,000h,0b2h,0b3h,033h	; 9f44  31.31.31..31...3
	defb 031h,000h,0b1h,0b3h,033h,031h,000h,0b6h,0b5h,033h,031h,000h,035h,036h,000h,000h	; 9f54  1...31...31.56..
	defb 000h,0b4h,034h,000h,0b2h,0b3h,033h,032h,000h,0b1h,0b3h,035h,036h,000h,0b1h,0b3h	; 9f64  ..4...32...56...
	defb 000h,0b1h,0b3h,000h,0b1h,0b3h,000h,0b1h,0b3h,034h,000h,0b1h,0b3h,033h,032h,000h	; 9f74  .........4...32.
	defb 0b1h,0b3h,033h,031h,000h,0b1h,0b3h,033h,031h,000h,0b6h,0b5h,033h,031h,000h,035h	; 9f84  ..31...31...31.5
	defb 036h,000h,000h,000h,001h,0ffh,0c7h,0c7h,0c7h,0c7h,0c7h,007h,001h,081h,0c3h,0c7h	; 9f94  6...............
	defb 0c7h,0c7h,007h,087h,0c7h,0c1h,001h,003h,087h,0c7h,0c1h,0c3h,0c7h,0c7h,0c1h,0c1h	; 9fa4  ................
	defb 0c3h,007h,007h,007h,007h,007h,007h,087h,0c7h,0c1h,0c1h,0c3h,0c7h,0c7h,0c7h,0c1h	; 9fb4  ................
	defb 0c1h,001h,003h,087h,0c7h,0c7h,007h,007h,007h,087h,0c7h,0c7h,0c7h,0c1h,0c1h,001h	; 9fc4  ................
	defb 001h,068h,0a0h,059h,0a0h,04fh,0a0h,040h,0a0h,032h,0a0h,023h,0a0h,018h,0a0h,00eh	; 9fd4  .h.Y.O.@.2.#....
	defb 0a0h,0feh,09fh,0e9h,09fh,000h,003h,009h,00ah,020h,0a0h,00ah,089h,086h,003h,000h	; 9fe4  ......... ......
	defb 083h,006h,000h,083h,003h,000h,086h,006h,000h,086h,006h,000h,083h,003h,000h,088h	; 9ff4  ................
	defb 006h,000h,003h,000h,087h,008h,000h,083h,000h,088h,000h,001h,081h,000h,001h,002h	; a004  ................
	defb 081h,000h,007h,000h,006h,000h,003h,000h,008h,000h,000h,001h,002h,081h,000h,000h	; a014  ................
	defb 007h,000h,087h,003h,000h,086h,006h,000h,083h,008h,000h,083h,000h,088h,001h,081h	; a024  ................
	defb 000h,000h,087h,007h,000h,083h,003h,000h,086h,006h,000h,086h,006h,000h,083h,003h	; a034  ................
	defb 000h,086h,006h,000h,088h,003h,000h,003h,000h,008h,000h,000h,000h,000h,001h,081h	; a044  ................
	defb 002h,081h,000h,000h,087h,000h,086h,000h,088h,001h,002h,081h,000h,087h,007h,000h	; a054  ................
	defb 086h,006h,000h,086h,003h,000h,083h,006h,000h,088h,006h,000h,003h,000h,008h,000h	; a064  ................
	defb 000h,000h,001h,0ffh,083h,083h,083h,083h,083h,083h,081h,083h,083h,003h,001h,011h	; a074  ................
	defb 001h,019h,001h,081h,081h,081h,081h,001h,031h,001h,001h,083h,083h,083h,083h,003h	; a084  ........1.......
	defb 011h,001h,003h,083h,083h,083h,083h,083h,083h,081h,081h,081h,001h,001h,001h,017h	; a094  ................
	defb 001h,003h,003h,003h,019h,003h,083h,083h,083h,083h,081h,081h,081h,001h,001h,034h	; a0a4  ...............4
	defb 0a1h,027h,0a1h,01ch,0a1h,011h,0a1h,008h,0a1h,0ffh,0a0h,0f5h,0a0h,0e7h,0a0h,0dch	; a0b4  .'..............
	defb 0a0h,0c7h,0a0h,000h,00fh,009h,00ah,020h,0a0h,00ah,089h,08fh,00fh,000h,08fh,00fh	; a0c4  ....... ........
	defb 000h,08fh,00fh,000h,08fh,00fh,000h,08fh,00fh,000h,08fh,000h,005h,085h,000h,005h	; a0d4  ................
	defb 002h,085h,000h,000h,00fh,000h,08fh,00fh,000h,08fh,00fh,000h,08fh,00fh,000h,08fh	; a0e4  ................
	defb 000h,005h,085h,000h,000h,005h,085h,000h,00fh,000h,08fh,000h,08fh,000h,005h,085h	; a0f4  ................
	defb 000h,00fh,000h,000h,000h,000h,08fh,000h,000h,00fh,000h,00fh,000h,00fh,000h,000h	; a104  ................
	defb 000h,08fh,00fh,000h,005h,002h,085h,000h,000h,000h,00fh,000h,08fh,000h,000h,08fh	; a114  ................
	defb 00fh,000h,08fh,00fh,000h,08fh,000h,005h,002h,085h,000h,00fh,000h,08fh,00fh,000h	; a124  ................
	defb 00fh,000h,08fh,000h,08fh,000h,00fh,000h,000h,08fh,000h,000h,001h,0ffh,083h,083h	; a134  ................
	defb 083h,083h,083h,001h,011h,001h,019h,001h,001h,083h,083h,083h,083h,001h,011h,001h	; a144  ................
	defb 001h,011h,001h,083h,003h,001h,011h,001h,081h,001h,001h,003h,001h,001h,081h,081h	; a154  ................
	defb 081h,001h,003h,081h,031h,001h,001h,001h,083h,001h,003h,083h,083h,001h,031h,001h	; a164  ....1.........1.
	defb 083h,081h,083h,003h,001h,081h,003h,001h,001h,012h,0a2h,004h,0a2h,0f8h,0a1h,0ech	; a174  ................
	defb 0a1h,0dah,0a1h,0d0h,0a1h,0c2h,0a1h,0b7h,0a1h,0ach,0a1h,091h,0a1h,01ah,01ch,009h	; a184  ................
	defb 00ah,020h,0a0h,00ah,089h,09ch,01ch,01ah,03fh,004h,01ah,09ch,01ch,01ah,037h,038h	; a194  . ......?.....78
	defb 01ah,09ch,01ch,01ah,09ch,01ch,01ah,09ch,01ch,01ah,09ch,01dh,01ah,09dh,01ah,01ah	; a1a4  ................
	defb 01ah,01bh,01ah,01ch,01ah,01ch,01ah,01ch,01ah,01ch,01ah,01dh,01ah,01ah,01ah,01ah	; a1b4  ................
	defb 01eh,01ah,09ch,01bh,01ah,09ch,01ch,01ah,09ch,01ch,01ah,09ch,01dh,01ah,09ch,01ah	; a1c4  ................
	defb 09ch,01ah,09dh,01ah,01ah,01ah,01bh,01ah,01eh,01ch,01ah,09ch,01ch,01ah,09ch,01ch	; a1d4  ................
	defb 01ah,09ch,01ch,01ah,09ch,01ch,01ah,09ch,01ch,01ah,09ch,01ch,01ah,09ch,01dh,01ah	; a1e4  ................
	defb 09dh,01ah,01ah,01ah,01ah,01eh,01ah,09ch,01ah,09ch,01ah,09ch,01ah,09dh,01bh,01ah	; a1f4  ................
	defb 01ch,01ah,01ch,01ah,01ch,01ah,01ch,01ah,01ch,01ah,01eh,01ch,01ah,09ch,01ch,01ah	; a204  ................
	defb 09ch,01ch,01ah,09ch,01dh,01ah,09ch,01ah,09ch,01ah,09ch,01ah,09ch,01ah,09ch,001h	; a214  ................
	defb 0ffh,0bbh,0bbh,083h,083h,083h,083h,001h,001h,001h,081h,081h,081h,081h,081h,081h	; a224  ................
	defb 001h,001h,003h,003h,083h,083h,083h,083h,003h,003h,001h,001h,001h,083h,083h,083h	; a234  ................
	defb 083h,083h,083h,083h,083h,083h,001h,001h,001h,003h,003h,003h,003h,003h,081h,081h	; a244  ................
	defb 081h,081h,081h,083h,083h,083h,083h,083h,003h,003h,003h,003h,0fdh,0a2h,0efh,0a2h	; a254  ................
	defb 0dfh,0a2h,0d3h,0a2h,0c3h,0a2h,0b6h,0a2h,0aah,0a2h,09ch,0a2h,08fh,0a2h,074h,0a2h	; a264  ..............t.
	defb 000h,023h,009h,00ah,020h,0a0h,00ah,089h,0a2h,023h,000h,01fh,021h,000h,0a3h,023h	; a274  .#.. ....#..!..#
	defb 000h,026h,027h,000h,0a3h,023h,000h,0a3h,023h,000h,0a3h,023h,000h,0a3h,024h,000h	; a284  .&'..#..#..#..$.
	defb 0a3h,000h,0a4h,025h,0a5h,000h,022h,000h,023h,000h,023h,000h,0a2h,024h,000h,0a4h	; a294  ...%..".#.#..$..
	defb 025h,0a5h,000h,025h,002h,0a5h,000h,022h,000h,024h,000h,000h,0a2h,000h,0a3h,022h	; a2a4  %..%...".$....."
	defb 000h,0a3h,023h,000h,0a4h,023h,000h,024h,000h,025h,0a5h,022h,000h,024h,000h,025h	; a2b4  ..#..#.$.%.".$.%
	defb 002h,0a5h,000h,0a2h,022h,000h,0a3h,023h,000h,0a3h,024h,000h,0a3h,000h,0a3h,000h	; a2c4  ...."..#..$.....
	defb 0a4h,000h,025h,0a5h,000h,0a2h,000h,0a3h,022h,000h,0a3h,023h,000h,0a3h,023h,000h	; a2d4  ..%....."..#..#.
	defb 0a4h,024h,000h,025h,002h,0a5h,000h,0a2h,022h,000h,0a4h,024h,000h,000h,022h,000h	; a2e4  .$.%...."..$..".
	defb 0a2h,024h,000h,0a4h,025h,002h,0a5h,022h,000h,023h,000h,023h,000h,0a2h,023h,000h	; a2f4  .$..%..".#.#..#.
	defb 0a3h,023h,000h,0a4h,023h,000h,024h,000h,000h,001h,0ffh,0bbh,0bbh,083h,083h,083h	; a304  .#..#.$.........
	defb 083h,003h,011h,001h,081h,081h,083h,083h,011h,001h,029h,001h,081h,081h,003h,003h	; a314  ..........).....
	defb 083h,083h,081h,081h,011h,081h,081h,0c1h,003h,083h,083h,083h,003h,003h,001h,011h	; a324  ................
	defb 003h,003h,083h,083h,083h,081h,00dh,003h,083h,081h,001h,083h,083h,031h,081h,081h	; a334  .............1..
	defb 083h,083h,083h,081h,081h,001h,0f5h,0a3h,0edh,0a3h,0dfh,0a3h,0d1h,0a3h,0bfh,0a3h	; a344  ................
	defb 0ach,0a3h,0a0h,0a3h,088h,0a3h,073h,0a3h,05eh,0a3h,000h,022h,009h,00ah,020h,0a0h	; a354  ......s.^..".. .
	defb 00ah,089h,0a3h,023h,000h,0a3h,023h,000h,0a3h,023h,000h,0a3h,023h,000h,0a3h,024h	; a364  ...#..#..#..#..$
	defb 000h,0a3h,000h,0a4h,02ah,002h,0aah,002h,0aah,028h,002h,0a8h,002h,0a8h,029h,039h	; a374  ....*....(....)9
	defb 0a9h,039h,0a9h,030h,02ch,002h,02ch,0ach,002h,0ach,028h,039h,029h,039h,028h,028h	; a384  .9.0,.,...(9)9((
	defb 030h,028h,028h,02dh,0adh,028h,028h,030h,028h,028h,030h,028h,028h,030h,028h,029h	; a394  0((-.((0((0((0()
	defb 02dh,0adh,029h,030h,02dh,0adh,030h,030h,030h,02ch,002h,0ach,002h,0ach,02eh,03ah	; a3a4  -.)0-.000,.....:
	defb 02eh,03ah,02eh,022h,000h,023h,000h,0a2h,024h,000h,0a4h,000h,02ah,002h,02ah,02bh	; a3b4  .:.".#..$...*.*+
	defb 0aah,028h,002h,028h,002h,028h,029h,039h,029h,002h,029h,030h,030h,030h,02ch,02dh	; a3c4  .(.(.()9).)000,-
	defb 0adh,0ach,028h,030h,028h,029h,02dh,0adh,029h,030h,030h,030h,030h,02ch,002h,02ch	; a3d4  ..(0()-.)0000,.,
	defb 002h,0ach,029h,039h,029h,039h,029h,030h,030h,030h,02dh,0adh,030h,02dh,0adh,030h	; a3e4  ..)9)9)000-.0-.0
	defb 030h,030h,030h,02fh,002h,0afh,000h,0a2h,022h,000h,0a3h,023h,000h,0a4h,023h,000h	; a3f4  000/...."..#..#.
	defb 001h,0ffh,083h,083h,083h,083h,083h,003h,03dh,03dh,03dh,001h,0d7h,0c7h,083h,093h	; a404  ........===.....
	defb 083h,083h,083h,093h,001h,011h,001h,001h,001h,01fh,01fh,081h,083h,083h,001h,079h	; a414  ...............y
	defb 079h,079h,001h,001h,001h,093h,083h,093h,001h,001h,001h,001h,0f1h,0f1h,001h,001h	; a424  yy..............
	defb 001h,011h,001h,011h,001h,001h,001h,001h,029h,003h,083h,083h,081h,0e5h,0a4h,0d5h	; a434  ........).......
	defb 0a4h,0c6h,0a4h,0b4h,0a4h,0ach,0a4h,09ch,0a4h,08ch,0a4h,07fh,0a4h,070h,0a4h,055h	; a444  .............p.U
	defb 0a4h,010h,00dh,014h,00ah,015h,095h,00ah,094h,08dh,00dh,010h,00bh,011h,010h,08dh	; a454  ................
	defb 00dh,010h,012h,013h,010h,08dh,00dh,010h,08dh,00dh,010h,08dh,00dh,010h,08dh,00dh	; a464  ................
	defb 010h,017h,00dh,010h,00dh,010h,00dh,010h,00dh,010h,019h,00dh,010h,08dh,016h,010h	; a474  ................
	defb 08dh,010h,017h,010h,010h,018h,010h,019h,016h,010h,08dh,010h,08dh,010h,08dh,018h	; a484  ................
	defb 010h,08dh,00dh,010h,08dh,00dh,010h,08dh,00dh,010h,08dh,00dh,010h,08dh,00dh,010h	; a494  ................
	defb 08dh,016h,010h,08dh,010h,08dh,010h,08dh,010h,08dh,010h,017h,010h,010h,010h,010h	; a4a4  ................
	defb 018h,010h,019h,00dh,010h,08dh,00dh,010h,08dh,00dh,010h,08dh,00dh,010h,08dh,00dh	; a4b4  ................
	defb 010h,08dh,00dh,010h,08dh,00dh,010h,017h,00dh,010h,00dh,010h,00dh,010h,016h,010h	; a4c4  ................
	defb 019h,010h,08dh,010h,08dh,018h,010h,08dh,00dh,010h,08dh,00dh,010h,08dh,00dh,010h	; a4d4  ................
	defb 017h,00dh,010h,016h,010h,010h,010h,010h,010h,010h,001h,0ffh,0bbh,0bbh,083h,083h	; a4e4  ................
	defb 083h,083h,081h,081h,081h,083h,083h,083h,003h,001h,001h,083h,083h,003h,003h,083h	; a4f4  ................
	defb 083h,083h,083h,083h,083h,083h,003h,003h,003h,003h,001h,001h,001h,001h,083h,083h	; a504  ................
	defb 083h,083h,083h,083h,083h,083h,081h,081h,081h,083h,003h,003h,083h,083h,083h,083h	; a514  ................
	defb 081h,081h,001h,001h,001h,001h,001h,035h,0a5h,04dh,0a5h,062h,0a5h,035h,0a5h,07ah	; a524  .......5.M.b.5.z	DISCO: datos distintos del cartucho (datos animaciones_del_jugador) (desde 0xA52B, 13 bytes)
	defb 0a5h,03fh,0a5h,046h,0a5h	; a534

; ----------------------------------------------------------------------
; DATOS atributos_del_jugador: Tres parejas [ajuste de y][color] para los tres
;   sprites del muneco: -10 en blanco, 0 en cian y +7 en negro. 0x5D79 lo usa
;   por defecto
;   0xa539..0xa53f  (6 bytes)
DATA_atributos_del_jugador:
	defb 0f6h,00fh	; a539
	defb 000h,007h	; a53b
	defb 007h,001h	; a53d

; ----------------------------------------------------------------------
; DATOS fotogramas_de_andar_A53F: parte (0xA5C8-0xA62D del cartucho) de
;   fotogramas_de_andar: Los dos guiones de la animacion 0, y su tabla de dos
;   punteros en 0xA5BE del cartucho (con 42 bytes distintos del cartucho)
;   0xa53f..0xa5a4  (101 bytes)
DATA_fotogramas_de_andar_A53F:
	defb 0ffh,0a4h,0a5h,0ffh,0b7h,0a5h,000h,0ffh,0a4h,0a5h,0feh,020h,0eeh,000h,054h,0a5h	; a53f  ........... ..T.	DISCO: datos distintos del cartucho (datos fotogramas_de_andar) (desde 0xA542, 35 bytes)
	defb 05bh,0a5h,0eeh,030h,007h,0ffh,0f2h,0a5h,0ffh,0b7h,0a5h,000h,0ffh,0f2h,0a5h,0feh	; a54f  [..0............
	defb 020h,0eeh,000h,06ch,0a5h,073h,0a5h,0f6h,00fh,000h,001h,007h,000h,0ffh,0a4h,0a5h	; a55f   ..l.s..........
	defb 0ffh,0d4h,0a5h,000h,0ffh,0a4h,0a5h,0feh,040h,0eeh,000h,088h,0a5h,08fh,0a5h,096h	; a56f  ........@.......	DISCO: datos distintos del cartucho (datos atributos_del_parpadeo) (desde 0xA56F, 50 bytes)
	defb 0a5h,09dh,0a5h,000h,00fh,000h,001h,010h,000h,0ffh,014h,0a6h,0ffh,082h,0a6h,000h	; a57f  ................
	defb 0ffh,035h,0a6h,0ffh,082h,0a6h,000h,0ffh,057h,0a6h,0ffh,082h,0a6h,000h,0ffh,072h	; a58f  .5......W......r
	defb 0a6h,0ffh,082h,0a6h,000h	; a59f

; ----------------------------------------------------------------------
; DATOS patrones_del_jugador: Los bloques comprimidos que arman los diez
;   fotogramas. Cada fotograma son 64 bytes justos, o sea DOS patrones de
;   16x16; el tercer sprite del muneco sale del banco de la fase
;   0xa5a4..0xa695  (241 bytes)
DATA_patrones_del_jugador:
	defb 00ah,000h,086h,040h,0c0h,0c4h,0e8h,068h,008h,00ah,000h,086h,002h,003h,003h,007h	; a5a4  ...@...h........
	defb 006h,000h,000h,082h,007h,00fh,005h,01fh,08bh,02fh,070h,077h,02fh,000h,00fh,00fh	; a5b4  ........./pw/...
	defb 009h,006h,0e0h,0f0h,005h,0f8h,086h,0f4h,00eh,0eeh,0f6h,006h,0f0h,003h,000h,000h	; a5c4  ................
	defb 082h,007h,008h,005h,010h,08bh,030h,04fh,048h,030h,00fh,010h,030h,036h,009h,0e0h	; a5d4  ......0OH0..06..
	defb 010h,005h,008h,089h,00ch,0f2h,012h,00ah,0f6h,008h,0fch,0fch,0f0h,000h,0a0h,000h	; a5e4  ................
	defb 00fh,03fh,070h,040h,001h,001h,000h,000h,000h,040h,0c0h,0c4h,0e8h,068h,008h,000h	; a5f4  .?p@.....@...h..
	defb 0f0h,0fch,00eh,002h,080h,080h,000h,000h,000h,002h,003h,003h,007h,006h,000h,000h	; a604  ................
	defb 09dh,044h,08bh,056h,08dh,06ah,015h,00ah,025h,050h,025h,00ah,000h,005h,00ah,001h	; a614  .D.V.j..%P%.....
	defb 004h,0a2h,051h,0aah,055h,0aah,050h,0a8h,054h,00ah,054h,0a2h,004h,050h,003h,000h	; a624  ..Q.U.P.T.T..P..
	defb 000h,0a0h,000h,002h,000h,008h,000h,002h,000h,00ah,005h,011h,00ah,00eh,005h,01ah	; a634  ................
	defb 007h,000h,000h,000h,020h,080h,000h,0a0h,050h,080h,028h,040h,090h,044h,070h,0f0h	; a644  .... ...P.(@.Dp.
	defb 0e0h,000h,000h,004h,000h,08bh,001h,000h,000h,000h,002h,001h,00ah,005h,00ah,00fh	; a654  ................
	defb 007h,008h,000h,089h,080h,000h,000h,0c0h,040h,0f0h,0f0h,0e0h,000h,000h,00bh,000h	; a664  ........@.......
	defb 083h,003h,007h,003h,00ch,000h,086h,080h,0c0h,0e0h,0c0h,000h,000h,000h,00ah,000h	; a674  ................
	defb 086h,007h,01fh,03fh,03fh,01fh,007h,00ah,000h,086h,0e0h,0f8h,0fch,0fch,0f8h,0e0h	; a684  ...??...........
	defb 000h	; a694

; ----------------------------------------------------------------------
; DATOS sprites_de_la_fase: Comprimido; 1184 bytes = 37 patrones a 0x1840. Las
;   armas, los disparos y los objetos, iguales en las ocho fases
;   0xa695..0xa90a  (629 bytes)
DATA_sprites_de_la_fase:
	defb 040h,018h,089h,010h,00fh,008h,010h,00fh,01fh,03fh,03fh,00fh,007h,000h,089h,008h	; a695  @........??.....
	defb 0f0h,010h,008h,0f0h,0f8h,0fch,0fch,0f0h,007h,000h,002h,020h,081h,070h,004h,020h	; a6a5  ........... .p.
	defb 086h,070h,0a8h,070h,0a8h,050h,088h,013h,000h,002h,020h,081h,070h,004h,020h,086h	; a6b5  .p.p.P.... .p. .
	defb 070h,0a9h,070h,0a9h,050h,089h,003h,000h,002h,040h,081h,0e0h,004h,040h,086h,0e0h	; a6c5  p.p.P....@...@..
	defb 050h,0e0h,050h,0a0h,010h,003h,000h,08eh,010h,038h,03ah,078h,034h,054h,010h,091h	; a6d5  P.P......8:x4T..
	defb 038h,054h,038h,054h,028h,044h,012h,000h,002h,010h,008h,030h,082h,0fch,010h,003h	; a6e5  8T8T(D.....0....
	defb 030h,081h,020h,010h,000h,08ah,040h,060h,030h,018h,038h,038h,070h,060h,0c0h,080h	; a6f5  0. ...@`0.88p`..
	defb 016h,000h,084h,01ch,03eh,06fh,0c3h,00fh,000h,082h,080h,0c0h,00bh,000h,08ah,008h	; a705  ....>o..........
	defb 018h,030h,070h,0e0h,0e0h,0c0h,060h,030h,010h,016h,000h,085h,0c0h,070h,03dh,01fh	; a715  .0p...`0.....p=.
	defb 00eh,00ch,000h,082h,0c0h,080h,00dh,000h,081h,060h,003h,0f0h,086h,0a0h,050h,080h	; a725  .........`....P.
	defb 020h,000h,040h,021h,000h,004h,07fh,081h,01fh,00bh,000h,004h,0feh,08fh,0f8h,000h	; a735   .@!............
	defb 000h,001h,003h,033h,07bh,07ah,079h,052h,028h,040h,011h,000h,020h,004h,000h,090h	; a745  ...3{zyR(@.. ...
	defb 080h,0c0h,0cch,0deh,09eh,05eh,014h,08ah,010h,004h,000h,008h,000h,000h,0fch,0feh	; a755  .....^..........
	defb 003h,0c6h,082h,0feh,0fch,003h,0c0h,016h,000h,082h,04eh,0cah,004h,04ah,081h,0eeh	; a765  ..........N..J..
	defb 009h,000h,081h,0eeh,005h,0aah,081h,0eeh,009h,000h,002h,010h,008h,030h,082h,0fdh	; a775  .............0..
	defb 010h,003h,030h,003h,020h,008h,060h,082h,0f8h,020h,003h,060h,08bh,040h,010h,010h	; a785  ..0. .`.. .`.@..
	defb 024h,050h,054h,0fah,0feh,0feh,07ch,038h,016h,000h,089h,002h,000h,001h,007h,016h	; a795  $PT...|8........
	defb 00dh,01fh,01fh,03fh,003h,07fh,002h,03fh,08bh,01fh,007h,040h,080h,090h,050h,0c0h	; a7a5  ...?...?...@..P.
	defb 040h,0d0h,0e8h,0f8h,004h,0fch,086h,0f8h,0f0h,0c0h,040h,060h,060h,003h,0f0h,081h	; a7b5  @.........@``...
	defb 060h,019h,000h,08ah,004h,012h,008h,012h,05ah,048h,024h,05ch,05eh,07eh,004h,0ffh	; a7c5  `.......ZH$\^~..
	defb 082h,07eh,03ch,006h,000h,002h,080h,008h,000h,08bh,020h,000h,008h,020h,000h,090h	; a7d5  .~<....... .. ..
	defb 020h,010h,038h,078h,030h,015h,000h,084h,060h,0f0h,0f0h,060h,027h,000h,085h,010h	; a7e5   .8x0...`..`'...
	defb 038h,038h,030h,010h,010h,000h,089h,010h,020h,039h,00fh,02dh,04ch,0b5h,007h,005h	; a7f5  880..... 9.-L...
	defb 00ah,000h,082h,040h,080h,004h,000h,081h,080h,008h,000h,083h,003h,007h,003h,006h	; a805  ...@............
	defb 001h,083h,003h,007h,003h,004h,000h,083h,040h,0e0h,0c0h,006h,080h,083h,0c0h,0e0h	; a815  ........@.......
	defb 040h,009h,000h,086h,001h,003h,01fh,01eh,006h,006h,005h,000h,002h,030h,085h,03ch	; a825  @............0.<
	defb 07ch,0e0h,0c0h,080h,00ch,000h,086h,010h,038h,03fh,01fh,038h,010h,00ah,000h,086h	; a835  |.......8?.8....
	defb 008h,01ch,0fch,0f8h,01ch,008h,007h,000h,002h,00ch,085h,03ch,03eh,007h,003h,001h	; a845  ...........<>...
	defb 00eh,000h,086h,080h,0c0h,0f8h,078h,060h,060h,003h,000h,086h,088h,050h,0a8h,070h	; a855  ......x``....P.p
	defb 0a8h,070h,004h,020h,083h,070h,020h,020h,015h,000h,089h,002h,003h,00bh,00ch,00eh	; a865  .p. .p  ........
	defb 010h,060h,060h,080h,005h,000h,002h,080h,083h,0e0h,000h,080h,00ch,000h,083h,021h	; a875  .``............!
	defb 0ffh,021h,00ch,000h,085h,0a8h,050h,0e0h,050h,0a8h,00bh,000h,089h,080h,060h,060h	; a885  .!....P.P.....``
	defb 010h,00eh,00ch,00bh,003h,002h,00dh,000h,085h,080h,000h,0e0h,080h,080h,00bh,000h	; a895  ................
	defb 08ah,038h,07ch,0deh,0beh,0beh,0feh,07ch,078h,030h,010h,013h,000h,088h,001h,00eh	; a8a5  .8|....|x0......
	defb 006h,03ah,018h,0e8h,020h,020h,005h,000h,083h,020h,0c0h,0c0h,00dh,000h,085h,0a8h	; a8b5  .:..  ... ......
	defb 054h,03fh,054h,0a8h,00ch,000h,083h,020h,0f8h,020h,00ch,000h,002h,020h,086h,0e8h	; a8c5  T?T.... . ... ..
	defb 018h,03ah,006h,00eh,001h,010h,000h,002h,0c0h,081h,020h,005h,000h,085h,007h,01fh	; a8d5  .:........ .....
	defb 03fh,07fh,07fh,006h,0ffh,002h,07fh,088h,03fh,01fh,007h,0e0h,0f8h,0fch,0feh,0feh	; a8e5  ?.......?.......
	defb 006h,0ffh,002h,0feh,083h,0fch,0f8h,0e0h,009h,000h,087h,038h,05ch,05ch,07ch,078h	; a8f5  ...........8\\|x
	defb 030h,010h,010h,000h,000h	; a905

; ----------------------------------------------------------------------
; DATOS banco_de_enemigos: Dieciseis punteros; 0x788B indexa con (iy+0) &
;   0x0F. Las entradas 1, 2 y 3 apuntan al mismo bloque, y la 5 y la 13
;   tambien (con sus punteros recolocados)
;   0xa90a..0xa92a  (32 bytes)
DATA_banco_de_enemigos:
	defb 02ah,0a9h,081h,0a9h,081h,0a9h,081h,0a9h,0c7h,0a9h,01ah,0aah,040h,0aah,066h,0aah	; a90a  *...........@.f.
	defb 0e1h,0aah,014h,0abh,053h,0abh,0a3h,0abh,08eh,0ach,01ah,0aah,0d6h,0abh,016h,0ach	; a91a  ....S...........

; ----------------------------------------------------------------------
; DATOS patrones_de_los_enemigos: Los bloques que apunta 0xA993 del cartucho:
;   dos, tres o cuatro patrones cada uno, y los dieciseis dan 45 patrones en
;   total. Los enemigos se pintan con DOS sprites -0x76A1 monta las dos
;   parejas [dy][dx][patron][color]-, asi que muchos bloques traen la silueta
;   y su relleno macizo
;   0xa92a..0xac8e  (868 bytes)
DATA_patrones_de_los_enemigos:
	defb 0a0h,000h,07bh,05fh,08bh,03dh,077h,0fbh,0fbh,0ddh,08eh,0dfh,0feh,03bh,07fh,07fh	; a92a  ..{_.=w.........
	defb 01fh,000h,0dch,0fah,0d5h,0beh,0eeh,0dfh,0dfh,0bbh,077h,0fah,07ch,0dch,0feh,0feh	; a93a  ..........w.|...
	defb 0f8h,008h,0ffh,019h,000h,091h,00ch,03eh,03fh,078h,077h,037h,037h,01bh,067h,07fh	; a94a  .......>?xw77.g.
	defb 07fh,07dh,03bh,001h,000h,000h,070h,003h,0f8h,091h,0fch,0f6h,0fah,0fah,0f4h,0ech	; a95a  .}....p.........
	defb 0fch,0f0h,0f0h,0e0h,000h,007h,01fh,03fh,03fh,01fh,007h,00ah,000h,086h,0e0h,0f8h	; a96a  .......??.......
	defb 0fch,0fch,0f8h,0e0h,00ah,000h,000h,08ah,060h,0b8h,03ch,03eh,07ch,0bah,01bh,01dh	; a97a  ........`.<>|...
	defb 013h,001h,006h,000h,08ah,006h,01dh,03ch,07ch,03eh,05dh,0d8h,0b8h,0c8h,080h,00bh	; a98a  .......<|>].....
	defb 000h,08bh,002h,013h,01dh,03bh,03dh,078h,074h,060h,050h,020h,010h,005h,000h,091h	; a99a  ......=xt`P ....
	defb 040h,0c8h,0b8h,0dch,0bch,01eh,02eh,006h,00ah,004h,008h,007h,01fh,03fh,03fh,01fh	; a9aa  @............??.
	defb 007h,00ah,000h,086h,0e0h,0f8h,0fch,0fch,0f8h,0e0h,00ah,000h,000h,0c6h,088h,0e5h	; a9ba  ................
	defb 0f7h,06fh,04bh,029h,06fh,0f5h,0dah,08dh,0ceh,017h,01bh,01ch,00ch,038h,011h,0a7h	; a9ca  .oK)o........8..
	defb 0efh,0f6h,0d2h,094h,0f6h,0afh,05bh,0b1h,073h,0e8h,0d8h,038h,030h,01ch,000h,008h	; a9da  ......[.s..80...
	defb 005h,007h,00fh,02bh,029h,06fh,075h,06ah,0cdh,016h,01bh,00ch,002h,00eh,000h,010h	; a9ea  ...+)ouj........
	defb 0a0h,0e0h,0f0h,0d4h,094h,0f6h,0aeh,056h,0b3h,068h,0d8h,030h,040h,070h,007h,01fh	; a9fa  .......V.h.0@p..
	defb 03fh,03fh,01fh,007h,00ah,000h,086h,0e0h,0f8h,0fch,0fch,0f8h,0e0h,00ah,000h,000h	; aa0a  ??..............
	defb 0a0h,003h,007h,00eh,01ch,018h,014h,012h,030h,07ah,079h,0fch,0feh,07fh,03fh,01fh	; aa1a  ........0zy...?.
	defb 007h,0c0h,0e0h,070h,038h,018h,028h,048h,008h,05ch,09eh,03eh,07eh,0fch,0fch,0f8h	; aa2a  ...p8.(H.\.>~...
	defb 0e0h,00ah,0ffh,016h,000h,000h,0a0h,001h,003h,087h,0cfh,0efh,0ffh,0fbh,0fdh,07fh	; aa3a  ................
	defb 07fh,03fh,03fh,07fh,07fh,03fh,00fh,080h,0c0h,0e4h,0f6h,0f7h,0ffh,0dfh,0bfh,0feh	; aa4a  .??..?..........
	defb 0feh,0fch,0fch,0feh,0feh,0cch,090h,00ah,0ffh,016h,000h,000h,0a6h,006h,00dh,01fh	; aa5a  ................
	defb 01fh,01bh,019h,05eh,0efh,0c3h,090h,01bh,00dh,000h,00eh,006h,01ch,0e0h,070h,078h	; aa6a  ...^..........px
	defb 0f8h,0d8h,098h,0f8h,0f6h,0c7h,04bh,0d9h,0b3h,008h,030h,000h,000h,009h,012h,020h	; aa7a  ......K...0....
	defb 020h,024h,066h,004h,0ffh,08dh,0a4h,032h,07fh,071h,039h,003h,010h,088h,084h,004h	; aa8a   $f....2.q9.....
	defb 024h,064h,006h,006h,0ffh,083h,0ceh,0fch,0f0h,003h,000h,08dh,001h,019h,03eh,069h	; aa9a  $d............>i
	defb 0cdh,0c7h,089h,04dh,007h,01dh,0d8h,070h,030h,003h,000h,099h,080h,098h,07ch,096h	; aaaa  ...M...p0.....|.
	defb 0b3h,0e3h,091h,0b2h,0e0h,0b8h,01bh,00eh,00ch,006h,00dh,01fh,01fh,01dh,018h,01dh	; aaba  ................
	defb 00eh,003h,003h,002h,001h,004h,000h,08ch,0e0h,070h,078h,0f8h,0b8h,018h,0b8h,0f0h	; aaca  .........px.....
	defb 0c0h,0c0h,040h,080h,004h,000h,000h,0a6h,000h,001h,023h,00fh,004h,01dh,00dh,0bch	; aada  ..@.......#.....
	defb 07fh,0bfh,06eh,06fh,036h,079h,03fh,006h,0e0h,0f0h,0f8h,0fch,072h,00ah,0d8h,0d8h	; aaea  ..no6y?.....r...
	defb 004h,0fbh,07fh,0bah,078h,0f0h,0c0h,000h,007h,01fh,03fh,03fh,01fh,007h,00ah,000h	; aafa  ....x.....??....
	defb 086h,0e0h,0f8h,0fch,0fch,0f8h,0e0h,00ah,000h,000h,084h,000h,007h,008h,007h,003h	; ab0a  ................
	defb 00dh,086h,037h,078h,077h,04fh,000h,00fh,004h,000h,083h,0e0h,010h,0e0h,003h,050h	; ab1a  ..7xwO.........P
	defb 091h,0ech,01ch,0ech,0f0h,000h,0f0h,0f0h,060h,000h,047h,0c8h,0f7h,0f8h,072h,012h	; ab2a  ........`.G...r.
	defb 032h,048h,004h,0ffh,08bh,030h,07fh,07fh,03fh,0e2h,013h,0efh,01fh,0aeh,0a8h,0ach	; ab3a  2H...0..?.......
	defb 004h,0feh,085h,0fch,00ch,00eh,09eh,0fch,000h,08eh,000h,004h,009h,04fh,067h,03fh	; ab4a  .............Og?
	defb 03fh,01fh,05fh,06fh,03fh,01fh,003h,00eh,003h,000h,08eh,0ebh,0c0h,0f8h,0fch,0feh	; ab5a  ?._o?...........
	defb 0fah,0fdh,0fdh,0feh,0feh,0f2h,0f4h,020h,0c0h,003h,000h,08ah,004h,009h,02fh,027h	; ab6a  ....... ....../'
	defb 037h,01bh,01fh,027h,01fh,00eh,006h,000h,08bh,0e0h,090h,0c0h,0f8h,0fch,0f4h,0f0h	; ab7a  7..'............
	defb 0d4h,0d0h,060h,0c0h,003h,000h,086h,007h,01fh,03fh,03fh,01fh,007h,00ah,000h,086h	; ab8a  ..`......??.....
	defb 0e0h,0f8h,0fch,0fch,0f8h,0e0h,00ah,000h,000h,08eh,000h,002h,001h,009h,007h,002h	; ab9a  ................
	defb 02fh,01fh,007h,00bh,015h,002h,004h,008h,003h,000h,095h,020h,004h,0d8h,030h,0d8h	; abaa  /.......... ..0.
	defb 0eeh,0f8h,0d8h,0b8h,0f4h,066h,0a0h,010h,000h,000h,007h,01fh,03fh,03fh,01fh,007h	; abba  .....f......??..
	defb 00ah,000h,086h,0e0h,0f8h,0fch,0fch,0f8h,0e0h,00ah,000h,000h,002h,000h,084h,007h	; abca  ................
	defb 01fh,039h,03fh,003h,06fh,084h,037h,03fh,01fh,007h,005h,000h,084h,0e0h,0f8h,0fch	; abda  .9?.o.7?........
	defb 0fch,003h,0feh,002h,0fch,082h,0f8h,0e0h,004h,000h,085h,001h,007h,00dh,00fh,01bh	; abea  ................
	defb 003h,017h,002h,01fh,002h,00fh,088h,007h,001h,000h,000h,0c0h,0f0h,0f8h,0f8h,006h	; abfa  ................
	defb 0fch,002h,0f8h,083h,0f0h,0c0h,000h,008h,0ffh,018h,000h,000h,08dh,000h,007h,00fh	; ac0a  ................
	defb 00bh,02ch,06fh,073h,07ah,06bh,06ch,067h,070h,036h,004h,000h,094h,0e0h,0d0h,0d0h	; ac1a  .,oszklgp6......
	defb 0b4h,0f6h,036h,0d6h,0eah,012h,0e6h,014h,070h,060h,070h,01ch,007h,008h,010h,034h	; ac2a  ..6.....p`p....4
	defb 053h,007h,0ffh,089h,049h,07fh,03fh,00fh,0e0h,010h,028h,02ch,04ah,006h,0ffh,085h	; ac3a  S...I.?...(,J...
	defb 0eah,08eh,09eh,08ch,0e0h,003h,000h,08dh,003h,002h,006h,017h,01bh,03dh,02dh,026h	; ac4a  .............=-&
	defb 037h,013h,006h,003h,00eh,003h,000h,08ch,0f0h,0e8h,0e8h,058h,0f4h,0dah,0dah,072h	; ac5a  7..........X...r
	defb 086h,0f4h,020h,018h,003h,000h,086h,003h,004h,005h,019h,028h,024h,004h,0ffh,08ch	; ac6a  .. ........($...
	defb 02ch,039h,03ch,011h,000h,000h,0f0h,008h,014h,014h,0a4h,00ah,004h,0ffh,084h,00ah	; ac7a  ,9<.............
	defb 0dch,0e4h,0f8h,000h	; ac8a

; ----------------------------------------------------------------------
; DATOS sprites_del_jefe: Comprimido; 96 bytes = 3 patrones a 0x1E00 (0x8AF5
;   del cartucho). Es tambien la entrada 12 del banco de enemigos
;   0xac8e..0xace0  (82 bytes)
DATA_sprites_del_jefe:
	defb 002h,000h,08ch,003h,007h,00fh,00fh,037h,03fh,077h,06fh,06fh,037h,018h,003h,004h	; ac8e  .......7?woo7...
	defb 000h,0a0h,0b0h,0c0h,0d0h,018h,0dch,0ech,0ech,0d8h,0f0h,0e8h,0f8h,0f0h,0c0h,000h	; ac9e  ................
	defb 000h,00ch,03eh,03fh,078h,077h,037h,037h,01bh,067h,07fh,07fh,07dh,03bh,001h,000h	; acae  ..>?xw77.g..}...
	defb 000h,070h,003h,0f8h,091h,0fch,0f6h,0fah,0fah,0f4h,0ech,0fch,0f0h,0f0h,0e0h,000h	; acbe  .p..............
	defb 007h,01fh,03fh,03fh,01fh,007h,00ah,000h,086h,0e0h,0f8h,0fch,0fch,0f8h,0e0h,00ah	; acce  ..??............
	defb 000h,000h	; acde

; ----------------------------------------------------------------------
; DATOS dibujo_del_remate: Comprimido y con la palabra de destino dentro; 352
;   bytes = 11 patrones (0x8E5A del cartucho)
;   0xace0..0xae1d  (317 bytes)
DATA_dibujo_del_remate:
	defb 000h,01bh,0a0h,003h,007h,00fh,01fh,031h,021h,063h,0ffh,0fdh,07fh,01fh,00fh,00dh	; ace0  .......1!c......
	defb 002h,007h,003h,0c0h,0e0h,0f0h,0f8h,08ch,084h,0c6h,0ffh,07fh,0feh,0f8h,0f0h,050h	; acf0  ...............P
	defb 0a0h,0e0h,0c0h,006h,000h,08ah,001h,003h,007h,00fh,01fh,03eh,07eh,07eh,0fch,0f8h	; ad00  ...........>~~..
	defb 006h,000h,08ah,040h,060h,070h,078h,07ch,0feh,0ffh,0ffh,07fh,01fh,004h,000h,092h	; ad10  ...@`px|........
	defb 002h,006h,007h,00fh,00fh,01fh,03fh,07fh,0ffh,0f7h,0efh,05fh,03eh,03ch,038h,030h	; ad20  ......?...._><80
	defb 030h,060h,003h,040h,08eh,020h,080h,0c0h,0e0h,0f0h,0e0h,09eh,0f8h,078h,03ah,01bh	; ad30  0`.@. .......x:.
	defb 01dh,00dh,005h,003h,007h,086h,00fh,01fh,01fh,03fh,03fh,00fh,004h,000h,082h,080h	; ad40  .........??.....
	defb 0c0h,003h,0e0h,09bh,0f0h,0f8h,0fch,0bch,0beh,0deh,0deh,03fh,07eh,0f9h,0ffh,0ffh	; ad50  ...........?~...
	defb 07fh,03fh,03fh,01fh,00fh,005h,008h,000h,000h,001h,000h,07fh,0feh,0fdh,0fbh,003h	; ad60  .??.............
	defb 0f7h,002h,0efh,004h,0ffh,086h,0bfh,033h,067h,001h,0cdh,0eeh,004h,0efh,006h,0cfh	; ad70  .......3g.......
	defb 002h,087h,093h,003h,0e7h,0fbh,0ffh,07fh,07fh,0bfh,0bfh,0dfh,0ffh,0ffh,0fch,0feh	; ad80  ................
	defb 0fah,0f1h,030h,098h,0d8h,0e0h,003h,0f0h,083h,0e0h,0c0h,0c0h,003h,080h,081h,040h	; ad90  ..0............@
	defb 014h,000h,08eh,003h,001h,000h,001h,007h,00fh,01fh,03eh,039h,076h,068h,050h,020h	; ada0  ..........>9vhP
	defb 020h,004h,000h,086h,030h,0f0h,0f8h,0f8h,0c0h,018h,003h,060h,002h,030h,083h,038h	; adb0   ...0......`.0.8
	defb 000h,018h,003h,000h,08ch,006h,03eh,03eh,01eh,05fh,0dfh,00fh,017h,017h,090h,006h	; adc0  ......>>._......
	defb 001h,005h,000h,09bh,003h,01fh,0fch,060h,000h,000h,080h,0c0h,0f0h,000h,0f0h,000h	; add0  .......`........
	defb 020h,070h,038h,018h,01ch,00eh,006h,000h,003h,01fh,01fh,02fh,016h,009h,006h,004h	; ade0   p8......../....
	defb 000h,002h,004h,08ah,00ch,03ch,0fch,0f8h,0f4h,0e8h,090h,060h,070h,030h,003h,000h	; adf0  .....<.....`p0..
	defb 084h,00fh,003h,00dh,002h,003h,000h,084h,003h,01fh,0fch,0e0h,006h,000h,086h,0c0h	; ae00  ................
	defb 0e0h,0e0h,0f3h,0f7h,07ah,003h,078h,084h,060h,018h,060h,000h,000h	; ae10  ....z.x.`.`..

; ----------------------------------------------------------------------
; DATOS sprites_grandes: Comprimido con palabra; 544 bytes = 17 patrones
;   (0x9227 del cartucho). Los ocho ultimos patrones se comparten: 0xAEEA
;   entra a media tira y acaba en el mismo sitio
;   0xae1d..0xaeea  (205 bytes)
DATA_sprites_grandes:
	defb 000h,01bh,00ch,000h,084h,03eh,063h,0e3h,03eh,00eh,000h,081h,080h,004h,000h,0adh	; ae1d  .....>c.>.......
	defb 001h,003h,003h,015h,00bh,003h,017h,00bh,007h,00eh,02fh,06bh,0c3h,002h,012h,067h	; ae2d  ........../k...g
	defb 0b7h,0f7h,0fah,0fdh,0ffh,0ffh,0f0h,0efh,0d0h,0e0h,001h,080h,0c0h,000h,080h,070h	; ae3d  ...............p
	defb 03ch,07eh,0fah,0fbh,0fdh,0feh,07fh,0bdh,05eh,03ah,007h,00fh,01fh,00ah,000h,0a8h	; ae4d  <~......^:......
	defb 040h,080h,000h,040h,070h,0b0h,003h,002h,007h,007h,00fh,00fh,01fh,03bh,07bh,0f7h	; ae5d  @..@p.........{.
	defb 0f7h,0e7h,04fh,02fh,01fh,03fh,04fh,0efh,0efh,0f7h,0ebh,0cfh,0cfh,087h,096h,0bah	; ae6d  ..O/.?O.........
	defb 09dh,09eh,0dfh,0dbh,0cbh,0edh,060h,0d5h,007h,0ffh,08ah,06fh,02fh,037h,095h,0a5h	; ae7d  ......`....o/7..
	defb 0cbh,0f2h,0dfh,07dh,0fdh,003h,0feh,09ah,0fah,0f9h,0dbh,0d7h,0b7h,0afh,0afh,05fh	; ae8d  ...}..........._
	defb 07fh,0ffh,070h,070h,078h,078h,0fch,0feh,0ffh,0f7h,0f7h,0fbh,0fbh,0f9h,0edh,0ech	; ae9d  ..ppxx..........
	defb 0eeh,0f7h,008h,000h,006h,080h,002h,000h,003h,0ffh,085h,07fh,03fh,03fh,00fh,003h	; aead  ............??..
	defb 008h,000h,08ah,0b7h,0dbh,0dch,0dfh,0efh,0f3h,0fch,0ffh,00fh,003h,006h,000h,085h	; aebd  ................
	defb 0e7h,0ffh,0ffh,03eh,0c1h,005h,0ffh,081h,07eh,005h,000h,007h,0ffh,083h,0feh,0e0h	; aecd  ...>....~.......
	defb 080h,006h,000h,002h,0dch,085h,0ech,0e8h,0e0h,0e0h,080h,019h,000h	; aedd  .............

; ----------------------------------------------------------------------
; DATOS sprites_grandes_cola: 256 bytes = 8 patrones, la cola del bloque de
;   arriba. 0x8AEC del cartucho los lleva a 0x1CC0 y 0x90C5 del cartucho a
;   0x1C20
;   0xaeea..0xafd7  (237 bytes)
DATA_sprites_grandes_cola:
	defb 089h,049h,03eh,03fh,07fh,0bfh,07fh,03eh,04dh,010h,009h,000h,085h,080h,000h,080h	; aeea  .I>?...>M.......
	defb 000h,080h,009h,000h,0c0h,001h,002h,008h,00ch,004h,021h,00ch,009h,031h,08ch,0d8h	; aefa  ..........!..1..
	defb 0fdh,07dh,07fh,03fh,00fh,000h,010h,0a0h,020h,034h,090h,0c0h,09ch,044h,056h,0dbh	; af0a  .}.?.... 4...DV.
	defb 0ffh,0eeh,0feh,0fch,0f0h,000h,000h,004h,000h,000h,009h,003h,019h,012h,02ah,05bh	; af1a  ..............*[
	defb 07fh,077h,07fh,03fh,00fh,080h,000h,020h,040h,040h,004h,020h,000h,080h,030h,01ah	; af2a  .w.?... @@. ..0.
	defb 0beh,0beh,0feh,0fch,0f0h,005h,000h,08eh,002h,000h,001h,001h,000h,008h,031h,025h	; af3a  ..............1%
	defb 012h,01bh,007h,000h,000h,080h,003h,000h,098h,040h,000h,040h,050h,090h,08ch,0d4h	; af4a  .........@.@P...
	defb 0e8h,068h,0e0h,000h,000h,001h,019h,01dh,00bh,007h,03fh,03fh,03eh,03dh,01bh,00ah	; af5a  .h........??>=..
	defb 002h,004h,000h,08ch,0e0h,0f0h,0f8h,0e0h,0dch,0b0h,040h,0e0h,070h,038h,014h,00ch	; af6a  ..........@.p8..
	defb 003h,000h,082h,007h,01fh,003h,03fh,086h,007h,039h,006h,00eh,015h,018h,005h,000h	; af7a  ......?..9......
	defb 086h,008h,01ch,0b8h,0b0h,0c0h,0f0h,003h,0fch,084h,07ah,074h,008h,070h,003h,000h	; af8a  ..........zt.p..
	defb 086h,010h,038h,01dh,00dh,003h,00fh,003h,03fh,084h,05eh,02eh,010h,00eh,003h,000h	; af9a  ..8.....?.^.....
	defb 082h,0e0h,0f8h,003h,0fch,086h,0e0h,09ch,060h,070h,0a8h,018h,006h,000h,08ch,007h	; afaa  ........`p......
	defb 00fh,01fh,007h,03bh,00dh,002h,007h,00eh,01ch,028h,030h,004h,000h,08eh,080h,098h	; afba  .........(0.....
	defb 0b8h,0d0h,0e0h,0fch,0fch,07ch,0bch,0d8h,050h,040h,000h,000h,000h	; afca  .....|..P@...

; ----------------------------------------------------------------------
; DATOS mas_sprites_grandes: Comprimido con palabra; 256 bytes = 8 patrones
;   (0x90CB del cartucho)
;   0xafd7..0xb09b  (196 bytes)
DATA_mas_sprites_grandes:
	defb 040h,01ch,083h,081h,042h,024h,01dh,000h,08bh,090h,088h,084h,040h,030h,010h,008h	; afd7  @...B$......@0..
	defb 00ch,00fh,007h,003h,005h,000h,08ah,024h,044h,084h,008h,030h,020h,040h,0c0h,0c0h	; afe7  .......$D..0 @..
	defb 080h,009h,000h,08dh,018h,02ch,00dh,00fh,01fh,03fh,037h,03bh,03dh,01fh,007h,017h	; aff7  .....,...?7.=...
	defb 01bh,003h,000h,09fh,018h,034h,0b0h,0f0h,0f8h,0fch,0ech,0dch,0bch,0f8h,0e0h,0e8h	; b007  .....4..........
	defb 0d8h,000h,000h,003h,00fh,01fh,03fh,03fh,07fh,07fh,0ffh,0f6h,0e2h,0c0h,080h,082h	; b017  ......??........
	defb 003h,00fh,07eh,003h,0fch,088h,0feh,0ffh,0feh,0f0h,024h,01ch,03ch,07eh,003h,0ffh	; b027  ..~.......$.<~..
	defb 08ah,03eh,03ch,03ch,01ch,01bh,01eh,00eh,00ch,00ch,006h,006h,000h,090h,0f9h,0f8h	; b037  .><<............
	defb 07ch,03eh,07fh,0ffh,0ffh,0fch,0f8h,078h,03ch,01ch,00eh,01eh,030h,020h,007h,000h	; b047  |>.....x<...0 ..
	defb 089h,001h,007h,00fh,01fh,01fh,03ch,030h,062h,083h,006h,000h,087h,03fh,0fch,0f8h	; b057  ......<0b....?..
	defb 0e4h,0dch,03ch,07eh,003h,0ffh,006h,000h,084h,003h,007h,00fh,00fh,005h,01fh,08ah	; b067  ..<~............
	defb 00fh,018h,02ch,00dh,00fh,01fh,03fh,0b7h,0fbh,0fdh,007h,0ffh,003h,00fh,002h,007h	; b077  ..,...?.........
	defb 002h,003h,081h,001h,008h,000h,004h,0ffh,082h,0feh,0fch,003h,0f8h,083h,07ch,01ch	; b087  ..............|.
	defb 006h,004h,000h,000h	; b097

; ----------------------------------------------------------------------
; DATOS sprites_del_final: Comprimido con palabra; 160 bytes = 5 patrones
;   (0x9648 del cartucho)
;   0xb09b..0xb0f2  (87 bytes)
DATA_B09B:
	defb 020h,01ch,007h,000h,088h,007h,01fh,038h,070h,070h,034h,018h,007h,008h,000h,088h	; b09b   ......8pp4.....
	defb 0e0h,0f8h,07ch,03eh,03eh,03ch,078h,0e0h,008h,000h,088h,007h,01fh,03eh,07ch,07ch	; b0ab  ..|>><x......>||
	defb 03ch,01eh,007h,008h,000h,088h,0e0h,0f8h,01ch,00eh,00eh,02ch,018h,0e0h,00ch,000h	; b0bb  <..........,....
	defb 084h,010h,034h,018h,007h,00ch,000h,084h,030h,03ch,078h,0e0h,027h,000h,08ah,007h	; b0cb  ..4.....0<x.'...
	defb 01fh,03dh,076h,078h,074h,078h,035h,01eh,007h,006h,000h,08ah,0e0h,0f8h,0bch,05eh	; b0db  .=vxtx5........^
	defb 03eh,00eh,05eh,02ch,0f8h,0e0h,000h	; b0eb

; ----------------------------------------------------------------------
; DATOS patrones_del_cartel: Comprimido; 328 bytes a 0x2138 en los tres bancos
;   (0x5662 del cartucho)
;   0xb0f2..0xb1fc  (266 bytes)
DATA_patrones_del_cartel:
	defb 007h,003h,082h,001h,07fh,00dh,03fh,002h,000h,090h,007h,03fh,03fh,0ffh,03fh,0ffh	; b0f2  ......?....??.?.
	defb 000h,000h,03fh,03eh,03eh,03fh,03eh,03fh,000h,000h,003h,0ffh,082h,007h,003h,003h	; b102  ..?>>?>?........
	defb 0e3h,085h,07fh,03fh,03fh,038h,030h,003h,031h,002h,0ffh,083h,003h,083h,0d3h,003h	; b112  ...??80.1.......
	defb 0abh,08dh,053h,0d3h,023h,0f3h,013h,003h,003h,001h,07fh,03fh,0c0h,0c1h,0cah,003h	; b122  ..S.#......?....
	defb 0d5h,086h,0cah,0c8h,0c7h,0c8h,0cfh,0c0h,004h,0ffh,09ch,003h,093h,0f3h,023h,0f3h	; b132  ..............#.
	defb 013h,023h,0f3h,00bh,0f3h,00bh,003h,003h,001h,07fh,03fh,0c0h,0c9h,0c8h,0c7h,0c8h	; b142  .#........?.....
	defb 0cfh,0c4h,0c4h,0cfh,0d0h,0cfh,0c0h,004h,0ffh,083h,003h,0c3h,023h,003h,013h,002h	; b152  ............#...
	defb 023h,094h,013h,0e3h,013h,003h,003h,001h,07fh,03fh,0c0h,0c6h,0c8h,0c4h,0c8h,0d1h	; b162  #........?......
	defb 0d6h,0cch,0c7h,0c8h,0cfh,0c0h,004h,0ffh,09ch,003h,09bh,08bh,003h,09bh,0abh,04bh	; b172  ...............K
	defb 0f3h,00bh,0f3h,00bh,003h,003h,001h,07fh,03fh,0c0h,0d0h,0d9h,0c0h,0d9h,0d5h,0d2h	; b182  ........?.......
	defb 0d0h,0cfh,0d0h,0dfh,0c0h,004h,0ffh,006h,003h,0b1h,080h,0c5h,000h,000h,0f1h,0c0h	; b192  ................
	defb 0ffh,07fh,000h,080h,000h,000h,0d8h,000h,0ffh,0ffh,000h,001h,000h,000h,00eh,000h	; b1a2  ................
	defb 0ffh,0ffh,007h,06fh,003h,003h,05fh,007h,0ffh,0feh,048h,0a2h,000h,020h,001h,000h	; b1b2  ...o.._...H.. ..
	defb 000h,080h,010h,044h,001h,008h,000h,000h,008h,000h,0ffh,004h,010h,081h,0ffh,004h	; b1c2  ...D............
	defb 001h,081h,0ffh,004h,010h,017h,0ffh,002h,0e0h,087h,01fh,0ffh,00fh,00fh,0ffh,007h	; b1d2  ................
	defb 007h,00bh,0ffh,08eh,003h,0ffh,0ffh,003h,0ffh,003h,03fh,000h,03fh,000h,000h,03fh	; b1e2  ..........?.?..?
	defb 000h,000h,007h,003h,082h,001h,07fh,007h,03fh,000h	; b1f2  ........?.

; ----------------------------------------------------------------------
; DATOS color_del_cartel: Los mismos 328 bytes de color, a 0x0138 y 0x0438
;   (0x5671 del cartucho y 0x5677 del cartucho)
;   0xb1fc..0xb272  (118 bytes)
DATA_color_del_cartel:
	defb 006h,0feh,004h,0f1h,01eh,0e1h,002h,0ffh,006h,0e1h,002h,0f1h,006h,0e1h,00eh,0fah	; b1fc  ................
	defb 004h,0f1h,00eh,01ah,00eh,0f7h,004h,0f1h,00eh,017h,00eh,0f5h,004h,0f1h,00eh,015h	; b20c  ................
	defb 00eh,0f6h,004h,0f1h,00eh,016h,008h,0feh,007h,01ah,081h,014h,017h,01ah,081h,014h	; b21c  ................
	defb 010h,054h,004h,016h,081h,018h,004h,016h,081h,018h,004h,016h,002h,018h,0a0h,088h	; b22c  .T..............
	defb 011h,088h,066h,066h,011h,088h,066h,066h,011h,088h,066h,011h,088h,066h,011h,088h	; b23c  ..ff..ff..f..f..
	defb 011h,088h,066h,066h,011h,081h,061h,016h,016h,018h,016h,016h,018h,016h,016h,008h	; b24c  ..ff..a.........
	defb 044h,008h,0feh,008h,0e1h,086h,0feh,0f1h,0feh,0f1h,0f1h,0feh,004h,0f1h,086h,0e1h	; b25c  D...............
	defb 0f1h,0f1h,0e1h,0f1h,0e1h,000h	; b26c

; ----------------------------------------------------------------------
; DATOS patrones_del_marco: 24 bytes a 0x2500 (0x5680 del cartucho)
;   0xb272..0xb28b  (25 bytes)
DATA_patrones_del_marco:
	defb 08eh,000h,068h,045h,062h,045h,068h,000h,000h,000h,0aeh,024h,024h,024h,0a4h,004h	; b272  ..hEbEh....$$$..
	defb 000h,086h,018h,000h,000h,018h,000h,000h,000h	; b282  .........

; ----------------------------------------------------------------------
; DATOS color_del_marco: 24 bytes a 0x0500 (0x5689 del cartucho); tres bytes
;   comprimidos, que es una repeticion y el cero de cierre
;   0xb28b..0xb28e  (3 bytes)
DATA_color_del_marco:
	defb 018h,0f1h,000h	; b28b

; ----------------------------------------------------------------------
; DATOS casillas_de_las_fases_0_3_y_7: Comprimido; 640 bytes = 80 casillas a
;   0x2280, y la copia espejada a 0x2580
;   0xb28e..0xb447  (441 bytes)
DATA_casillas_de_las_fases_0_3_y_7:
	defb 002h,07fh,005h,0ffh,081h,07fh,008h,0dah,099h,0ffh,07fh,01fh,007h,009h,006h,001h	; b28e  ................
	defb 000h,0fah,0fah,0f6h,0f6h,0cdh,039h,0f3h,003h,007h,007h,00fh,00fh,01fh,01fh,03fh	; b29e  ......9........?
	defb 03fh,000h,006h,0ffh,083h,07fh,000h,0d8h,006h,0dah,002h,007h,002h,00fh,081h,01fh	; b2ae  ?...............
	defb 003h,000h,005h,0dah,081h,01ah,003h,000h,00eh,0ffh,003h,07fh,003h,0ffh,003h,000h	; b2be  ................
	defb 008h,0aeh,08dh,080h,0c0h,0e0h,0f0h,0f9h,0fdh,0feh,0ffh,0bfh,0c7h,0ebh,0f5h,0f4h	; b2ce  ................
	defb 003h,0fah,08ah,0bfh,0dfh,0efh,0f7h,0fbh,0fdh,0feh,0ffh,000h,0ach,008h,0aeh,088h	; b2de  ................
	defb 00eh,0f2h,0fch,0ffh,000h,000h,01fh,07fh,00bh,0ffh,08ah,07fh,03fh,007h,080h,0dfh	; b2ee  ............?...
	defb 0efh,0e7h,0ebh,0f5h,0f6h,003h,0f7h,002h,0efh,082h,0dfh,03fh,00ah,0ffh,0a8h,044h	; b2fe  ...........?...D
	defb 033h,0fdh,06eh,080h,048h,066h,0bfh,0a4h,092h,0fdh,06eh,0c4h,062h,03bh,0efh,0ffh	; b30e  3.n.Hf....n.b...
	defb 0ffh,0c0h,0c0h,0f0h,0f0h,0fch,0fch,0ffh,0ffh,0c0h,0c0h,0e0h,0f8h,0f8h,0fch,040h	; b31e  ...............@
	defb 031h,03bh,01bh,033h,031h,03ch,013h,010h,0ffh,090h,0e7h,0c3h,000h,081h,0c3h,0e7h	; b32e  1..31<..........
	defb 066h,000h,0e7h,0c3h,000h,081h,0c3h,0e7h,066h,000h,00ah,0ffh,002h,03fh,002h,00fh	; b33e  f.......f....?..
	defb 002h,003h,002h,0ffh,002h,03fh,08ch,01fh,007h,007h,003h,074h,0f8h,071h,03eh,07fh	; b34e  .....?.....t.q>.
	defb 0efh,0dfh,0dfh,060h,000h,09dh,005h,020h,010h,082h,000h,020h,004h,000h,001h,080h	; b35e  ...`... ... ....
	defb 014h,02ah,018h,01eh,040h,012h,082h,010h,025h,02ah,01eh,080h,010h,041h,050h,006h	; b36e  .*..@...%*...AP.
	defb 006h,040h,009h,003h,060h,005h,000h,08bh,020h,004h,000h,01fh,01fh,03fh,03fh,0ffh	; b37e  .@..`... ....??.
	defb 020h,004h,000h,008h,0feh,082h,07fh,03fh,006h,07fh,006h,0feh,082h,0fch,000h,007h	; b38e   ......?........
	defb 07fh,005h,000h,002h,07fh,086h,03fh,000h,01fh,01fh,03fh,03fh,003h,0ffh,005h,000h	; b39e  ......?...??....
	defb 003h,07fh,088h,000h,01eh,01eh,03eh,03eh,0feh,0feh,0fch,005h,000h,084h,010h,082h	; b3ae  ......>>........
	defb 008h,0e7h,003h,000h,088h,010h,041h,004h,038h,0ffh,000h,0efh,0f7h,005h,0ffh,0d4h	; b3be  ......A.8.......
	defb 000h,087h,0eeh,0fch,0fbh,0f7h,0f9h,0fbh,0e0h,0f0h,0e8h,000h,000h,080h,084h,0b8h	; b3ce  ................
	defb 007h,046h,036h,036h,09dh,0e3h,0e7h,03eh,038h,060h,0b2h,0d7h,0e7h,072h,0beh,01ch	; b3de  .F66...>8`...r..
	defb 0efh,076h,035h,033h,01bh,03bh,031h,040h,0dch,0beh,072h,0e7h,0d7h,0b2h,068h,070h	; b3ee  .v53..1@..r...hp
	defb 0ffh,0dfh,0efh,0e4h,0f4h,0f4h,0fch,0fch,0cfh,02bh,0c3h,003h,040h,0a0h,0f8h,0fch	; b3fe  .........+..@...
	defb 0cch,086h,006h,007h,00fh,01fh,03fh,01fh,0a1h,091h,066h,03ch,0bdh,0dbh,0c3h,0e7h	; b40e  ......?...f<....
	defb 0f4h,0f3h,0cch,083h,003h,000h,0a1h,098h,042h,024h,0ffh,000h,0ffh,009h,032h,0c4h	; b41e  ........B$....2.
	defb 090h,04ch,0a3h,018h,027h,0c4h,0f8h,0ffh,008h,030h,0c0h,000h,0c3h,03ch,000h,081h	; b42e  .L..'....0...<..
	defb 003h,007h,003h,007h,00fh,00fh,007h,001h,000h	; b43e  .........

; ----------------------------------------------------------------------
; DATOS color_de_las_fases_0_3_y_7: Los 640 de color, a 0x0280 y 0x0580. Las
;   fases 3 y 7 usan ESTE MISMO guion pasado por el traductor de 0x43BC con
;   (0xE661) a 1 y a 2, que baja 0x50 o 0xA0 a cinco codigos: de ahi salen
;   tres paletas de un solo bloque
;   0xb447..0xb4e7  (160 bytes)
DATA_color_de_las_fases_0_3_y_7:
	defb 07fh,0e1h,011h,0e1h,010h,0ech,010h,0e1h,008h,010h,084h,09ch,08ch,086h,086h,003h	; b447  ................
	defb 016h,099h,014h,09ch,08ch,08ch,086h,018h,016h,016h,014h,088h,011h,0e8h,0e6h,0e6h	; b457  ................
	defb 0e1h,0e8h,0e6h,066h,011h,0e8h,0e6h,0e1h,0e8h,0e6h,0e1h,008h,01ch,086h,088h,011h	; b467  ...f............
	defb 088h,066h,066h,011h,00ah,0e1h,002h,01bh,006h,0fbh,008h,01bh,097h,088h,011h,088h	; b477  .ff.............
	defb 066h,066h,011h,0cch,0cch,088h,011h,08ch,06ch,06ch,01ch,08ch,06ch,066h,011h,08ch	; b487  ff......ll..lf..
	defb 06ch,01ch,08ch,06ch,009h,01ch,060h,000h,00bh,0ach,083h,03ch,02ch,01ch,005h,0ach	; b497  l..l..`....<,...
	defb 082h,03ch,01ch,004h,0ach,087h,0ech,01ch,0ach,0ach,0ech,0ech,01ch,004h,0e1h,004h	; b4a7  .<..............
	defb 0ach,005h,0c1h,003h,0ach,081h,051h,007h,0e1h,081h,051h,007h,0e5h,008h,0e1h,007h	; b4b7  ......Q...Q.....
	defb 0e5h,015h,0e1h,003h,0e5h,009h,0e1h,007h,054h,081h,0c4h,006h,054h,002h,0c4h,038h	; b4c7  ........T...T..8
	defb 01ch,012h,01bh,005h,06bh,081h,061h,008h,06bh,020h,016h,003h,06ch,005h,01ch,000h	; b4d7  ....k.a.k ..l...

; ----------------------------------------------------------------------
; DATOS casillas_de_la_fase_1: 488 bytes = 61 casillas
;   0xb4e7..0xb5be  (215 bytes)
DATA_casillas_de_la_fase_1:
	defb 098h,008h,007h,012h,04ch,030h,048h,009h,080h,002h,004h,010h,042h,009h,090h,080h	; b4e7  ....L0H.....B...
	defb 065h,000h,005h,021h,002h,010h,041h,006h,001h,003h,0ffh,0a9h,0dfh,09fh,0bfh,07fh	; b4f7  e..!..A.........
	defb 07fh,09fh,03fh,067h,013h,08fh,00fh,031h,043h,02fh,01fh,007h,053h,08bh,00eh,029h	; b507  ..?g...1C/..S..)
	defb 017h,04bh,031h,00fh,01fh,033h,047h,03fh,09fh,020h,086h,041h,004h,016h,02fh,063h	; b517  .K1..3G?. .A../c
	defb 0ffh,006h,049h,0cfh,0bfh,00ch,0ffh,090h,04ah,024h,000h,000h,030h,048h,009h,080h	; b527  ..I.....J$..0H..
	defb 06fh,095h,043h,009h,001h,048h,002h,010h,07fh,000h,021h,000h,00ah,0ffh,002h,03fh	; b537  o.C..H....!....?
	defb 002h,00fh,002h,003h,002h,0ffh,002h,03fh,084h,01fh,007h,007h,003h,069h,000h,092h	; b547  .......?.....i..
	defb 030h,032h,032h,040h,040h,004h,004h,030h,078h,078h,038h,002h,002h,020h,020h,000h	; b557  022@@..0xx8..  .
	defb 040h,040h,003h,00eh,002h,0c0h,003h,00eh,002h,020h,002h,081h,0b1h,000h,0ffh,0fah	; b567  @@....... ......
	defb 0feh,0fdh,0efh,0feh,0f9h,0feh,060h,0c0h,098h,0ech,070h,0f0h,0eeh,0bch,0f0h,0e0h	; b577  ......`...p.....
	defb 0f8h,0ach,070h,0f0h,0d6h,0ech,0bch,0eeh,0f0h,0f0h,0ech,0b8h,0c0h,060h,000h,060h	; b587  ..p..........`.`
	defb 0dah,0edh,0fbh,0eeh,0ffh,0feh,0ffh,0f6h,0fbh,0ach,070h,0f0h,0d6h,0ech,003h,0ffh	; b597  ..........p.....
	defb 095h,0fbh,0ffh,0bdh,0edh,09ah,0f9h,0b6h,032h,032h,040h,040h,004h,004h,030h,078h	; b5a7  ........22@@..0x
	defb 078h,038h,002h,06ch,0d9h,066h,000h	; b5b7

; ----------------------------------------------------------------------
; DATOS color_de_la_fase_1: Los 488 bytes de color, a 0x0280 y 0x0580
;   0xb5be..0xb625  (103 bytes)
DATA_color_de_la_fase_1:
	defb 084h,0ach,03ch,01ch,03ch,003h,01ch,086h,0ach,01ch,0ach,0ach,01ch,03ch,007h,01ch	; b5be  ..<.<........<..
	defb 081h,0ach,03bh,01ch,004h,08ch,004h,01ch,004h,08ch,004h,01ch,07fh,000h,021h,000h	; b5ce  ..............!.
	defb 086h,088h,011h,088h,066h,066h,011h,003h,088h,08fh,011h,088h,068h,068h,018h,088h	; b5de  ....ff......hh..
	defb 068h,066h,011h,088h,068h,018h,088h,068h,018h,068h,000h,003h,098h,085h,018h,098h	; b5ee  hf..h..h.h......
	defb 018h,098h,018h,003h,0c8h,093h,018h,098h,018h,098h,018h,098h,098h,018h,098h,098h	; b5fe  ................
	defb 018h,098h,018h,0e8h,0e8h,018h,098h,018h,098h,03ch,018h,086h,098h,018h,098h,018h	; b60e  .........<......
	defb 098h,018h,003h,0c8h,005h,018h,000h	; b61e

; ----------------------------------------------------------------------
; DATOS casillas_de_la_fase_2: 472 bytes = 59 casillas
;   0xb625..0xb775  (336 bytes)
DATA_casillas_de_la_fase_2:
	defb 092h,008h,044h,033h,001h,010h,048h,066h,040h,070h,012h,001h,0e7h,080h,062h,03bh	; b625  ..D3..Hf@p....b.
	defb 010h,0feh,003h,007h,000h,082h,0fch,007h,007h,000h,086h,002h,000h,002h,004h,00fh	; b635  ................
	defb 0ffh,003h,000h,085h,008h,000h,008h,010h,0e0h,00ah,004h,081h,000h,003h,004h,085h	; b645  ................
	defb 009h,001h,008h,008h,000h,003h,008h,002h,002h,002h,000h,086h,080h,070h,00ch,002h	; b655  .............p..
	defb 002h,001h,005h,0ffh,085h,0fch,0fdh,0f0h,0ffh,060h,006h,000h,088h,0ffh,0f8h,0c0h	; b665  .........`......
	defb 000h,000h,00dh,0e0h,0f8h,003h,0ffh,002h,0fdh,087h,0fbh,0d9h,001h,003h,0ffh,0ffh	; b675  ................
	defb 01ch,004h,000h,088h,03fh,00fh,080h,0e0h,0f8h,0feh,0ffh,0ffh,003h,001h,084h,002h	; b685  ....?...........
	defb 007h,01fh,0f0h,00bh,000h,089h,004h,000h,004h,0f8h,0ffh,00fh,01fh,0e3h,0fch,015h	; b695  ................
	defb 0ffh,088h,007h,01fh,07bh,012h,0c0h,0f0h,0fch,0feh,003h,07fh,088h,00eh,0f1h,0ffh	; b6a5  ....{...........
	defb 07fh,03fh,01eh,0c0h,0f8h,045h,0ffh,002h,000h,002h,0c0h,002h,0f0h,002h,0fch,002h	; b6b5  .?...E..........
	defb 000h,002h,0c0h,084h,0e0h,0f8h,0f8h,0fch,008h,000h,0b8h,0e0h,0e2h,0d0h,080h,0a4h	; b6c5  ................
	defb 080h,090h,040h,0e8h,0e2h,0d0h,0a0h,084h,060h,061h,088h,030h,018h,01ah,01ch,018h	; b6d5  ..@.....`a.0....
	defb 014h,01ah,034h,030h,010h,019h,0d0h,0f8h,0f0h,0e4h,0e0h,021h,028h,020h,034h,010h	; b6e5  ..40.......!( 4.
	defb 010h,018h,01ah,0a0h,042h,028h,010h,01ah,018h,034h,039h,018h,01ch,01ch,01ah,01ch	; b6f5  ....B(...49.....
	defb 019h,014h,039h,008h,000h,098h,088h,0a0h,0d0h,064h,030h,014h,018h,039h,030h,038h	; b705  ..9......d0..908
	defb 070h,074h,0e0h,0f2h,0e0h,0c8h,008h,021h,090h,040h,024h,010h,010h,019h,008h,0ffh	; b715  pt.....!.@$.....
	defb 0a0h,000h,004h,020h,012h,0e0h,004h,010h,082h,000h,041h,013h,00eh,040h,001h,008h	; b725  ... ......A..@..
	defb 070h,000h,020h,008h,008h,030h,001h,000h,040h,020h,002h,008h,040h,00ah,028h,001h	; b735  p. ..0..@ ..@.(.
	defb 084h,004h,000h,084h,010h,082h,008h,0e7h,003h,000h,08dh,010h,041h,004h,038h,0ffh	; b745  ............A.8.
	defb 004h,086h,020h,030h,000h,040h,000h,002h,003h,0ffh,092h,0f1h,04ah,020h,000h,011h	; b755  .. 0.@......J ..
	defb 0ffh,0feh,0e4h,010h,042h,000h,088h,000h,000h,004h,040h,000h,020h,00bh,000h,000h	; b765  ....B.....@. ...

; ----------------------------------------------------------------------
; DATOS color_de_la_fase_2: Los 472 bytes de color, a 0x0280 y 0x0580
;   0xb775..0xb7e8  (115 bytes)
DATA_color_de_la_fase_2:
	defb 083h,098h,068h,068h,004h,016h,082h,041h,098h,003h,068h,003h,016h,081h,041h,010h	; b775  ..hh...A..h...A.
	defb 069h,030h,089h,008h,069h,008h,019h,005h,086h,084h,061h,091h,091h,088h,007h,061h	; b785  i0..i.....a....a
	defb 081h,098h,007h,086h,002h,061h,006h,091h,006h,089h,00ah,086h,007h,089h,083h,086h	; b795  .....a..........
	defb 061h,061h,016h,091h,084h,098h,086h,061h,061h,007h,091h,082h,098h,068h,004h,061h	; b7a5  aa.....aa....h.a
	defb 03fh,091h,098h,088h,011h,088h,066h,066h,011h,099h,099h,088h,011h,098h,096h,096h	; b7b5  ?.....ff........
	defb 091h,098h,098h,066h,011h,098h,096h,091h,098h,096h,091h,060h,069h,008h,099h,00eh	; b7c5  ...f.......`i...
	defb 089h,002h,069h,010h,089h,007h,054h,081h,094h,006h,054h,082h,094h,099h,008h,089h	; b7d5  ..i...T...T.....
	defb 020h,069h,000h	; b7e5

; ----------------------------------------------------------------------
; DATOS casillas_de_la_fase_4: 632 bytes = 79 casillas
;   0xb7e8..0xb9d2  (490 bytes)
DATA_casillas_de_la_fase_4:
	defb 081h,00ch,003h,008h,085h,098h,0f8h,038h,018h,030h,005h,010h,002h,018h,082h,066h	; b7e8  .......8.0.....f
	defb 046h,004h,042h,08bh,043h,063h,06dh,025h,025h,027h,035h,02dh,025h,0e5h,018h,004h	; b7f8  F.B.Ccm%%'5-%...
	defb 008h,002h,00ch,084h,00eh,01ch,01fh,019h,005h,010h,085h,07ah,0ceh,0c6h,0c2h,042h	; b808  ...........z...B
	defb 003h,043h,0b4h,077h,03dh,02dh,027h,025h,035h,03dh,0efh,00fh,00dh,008h,008h,088h	; b818  .C.w=-'%5=......
	defb 0c8h,078h,038h,030h,0f0h,070h,030h,018h,018h,01ch,01eh,042h,062h,066h,07eh,066h	; b828  .x80.p0....Bbf~f
	defb 042h,043h,043h,065h,025h,027h,035h,02dh,025h,027h,0a5h,018h,018h,008h,008h,00ch	; b838  BCCe%'5-%'......
	defb 00ch,00eh,00fh,013h,010h,018h,018h,003h,010h,083h,0f8h,0c3h,0c2h,003h,042h,09ch	; b848  ..............B.
	defb 062h,066h,07fh,0e5h,037h,02dh,02dh,025h,027h,025h,0b5h,0ffh,041h,021h,011h,09fh	; b858  bf..7--%'%..A!..
	defb 0f0h,03eh,019h,0ffh,041h,021h,011h,01fh,010h,01eh,011h,0ffh,003h,041h,08dh,07fh	; b868  .>..A!.......A..
	defb 064h,042h,043h,0ffh,041h,021h,021h,03fh,024h,026h,0b5h,00ch,004h,008h,0bch,088h	; b878  dBC.A!!?$&......
	defb 068h,038h,018h,0fch,004h,003h,000h,000h,080h,0ffh,000h,080h,070h,0ffh,003h,000h	; b888  h8..........p...
	defb 000h,0ffh,01ch,01fh,019h,010h,090h,050h,070h,0f8h,004h,002h,001h,0ffh,000h,080h	; b898  .......Pp.......
	defb 060h,0ffh,042h,062h,0e6h,0feh,072h,012h,01bh,0ffh,0ffh,002h,004h,008h,0f9h,00fh	; b8a8  `.Bb..r.........
	defb 07ch,098h,0ffh,002h,004h,008h,0f8h,018h,078h,088h,0ffh,003h,002h,08ch,0feh,026h	; b8b8  |.......x......&
	defb 042h,0c2h,0ffh,002h,004h,004h,0fch,024h,064h,0adh,010h,000h,006h,0ffh,002h,010h	; b8c8  B......$d.......
	defb 002h,000h,002h,0c0h,002h,0f0h,002h,0fch,002h,000h,002h,0c0h,003h,0f8h,081h,0fch	; b8d8  ................
	defb 068h,000h,081h,0ffh,003h,001h,081h,0ffh,003h,010h,0a1h,00ch,002h,0ffh,00ch,003h	; b8e8  h...............
	defb 0ffh,044h,0ffh,003h,001h,0ffh,00ch,003h,0ffh,044h,0ffh,001h,080h,0ffh,008h,006h	; b8f8  .D.......D......
	defb 0ffh,044h,0ffh,025h,0f7h,0edh,03dh,01dh,0ffh,045h,0ffh,0ffh,003h,001h,091h,0ffh	; b908  .D.%..=..E......
	defb 010h,018h,018h,0e0h,0e3h,0f7h,0e5h,0edh,06dh,02dh,00fh,0ffh,0c1h,081h,001h,0ffh	; b918  ........m-......
	defb 003h,010h,08dh,0c7h,0e7h,0efh,0f7h,0f7h,0f6h,0f4h,000h,0ffh,007h,01fh,03fh,03fh	; b928  ..............??
	defb 003h,07fh,089h,0ffh,03ch,038h,078h,0f8h,0b8h,070h,0ffh,0ffh,006h,05ah,083h,0dbh	; b938  ....<8x..p...Z..
	defb 0ffh,07fh,004h,0ffh,083h,07fh,01fh,07fh,004h,03fh,083h,01fh,00fh,00fh,008h,000h	; b948  .........?......
	defb 087h,07eh,081h,0ffh,0fdh,0feh,0feh,0ffh,009h,000h,002h,0feh,08bh,07fh,0ffh,0ffh	; b958  .~..............
	defb 07fh,07eh,07eh,0ffh,003h,001h,0ffh,0ffh,003h,010h,098h,000h,081h,0ffh,0fdh,0feh	; b968  .~~.............
	defb 0feh,0ffh,000h,07ch,0fch,0f8h,0f4h,0e8h,0d4h,02eh,0deh,03eh,0deh,0e0h,0e6h,0eeh	; b978  ...|.......>....
	defb 00eh,0c2h,03ch,004h,0e7h,099h,0ffh,0c3h,03ch,0c3h,014h,01bh,0c8h,0e8h,0e0h,0e0h	; b988  ..<.....<.......
	defb 0e8h,0dch,07fh,03eh,001h,03eh,001h,03eh,03ch,000h,0feh,07ch,080h,07ch,03ch,003h	; b998  ...>.>.><..|.|<.
	defb 000h,099h,0f0h,0b0h,0b3h,0b7h,0b7h,0e7h,0d7h,0bbh,07eh,081h,07eh,000h,0c3h,066h	; b9a8  ..........~.~..f
	defb 000h,000h,0ffh,000h,0bdh,0bdh,03ch,0bdh,018h,03ch,0ffh,003h,080h,086h,004h,006h	; b9b8  ......<..<......
	defb 007h,007h,0ffh,0dbh,004h,05ah,082h,07eh,0ffh,000h	; b9c8  .....Z.~..

; ----------------------------------------------------------------------
; DATOS color_de_la_fase_4: Los 632 bytes de color, a 0x0280 y 0x0580
;   0xb9d2..0xba72  (160 bytes)
DATA_color_de_la_fase_4:
	defb 07fh,014h,071h,014h,010h,000h,098h,088h,011h,088h,066h,066h,011h,014h,015h,088h	; b9d2  ..q.......ff....
	defb 011h,048h,056h,016h,041h,048h,056h,066h,011h,048h,056h,011h,048h,046h,051h,068h	; b9e2  .HV.AHVf.HV.HFQh
	defb 000h,003h,014h,081h,015h,003h,014h,081h,015h,023h,014h,087h,015h,014h,014h,094h	; b9f2  .........#......
	defb 095h,061h,064h,006h,061h,003h,014h,081h,015h,003h,014h,083h,015h,061h,064h,006h	; ba02  .ad.a........ad.
	defb 061h,085h,011h,094h,064h,065h,061h,003h,064h,088h,011h,064h,014h,065h,061h,064h	; ba12  a...dea.d..d.ead
	defb 064h,055h,008h,061h,007h,014h,089h,015h,061h,014h,094h,065h,061h,064h,014h,015h	; ba22  dU.a....a..ead..
	defb 008h,000h,002h,061h,005h,069h,081h,061h,008h,000h,088h,061h,014h,091h,061h,061h	; ba32  ...a.i.a...a..aa
	defb 064h,014h,015h,003h,014h,081h,055h,003h,014h,083h,015h,061h,061h,005h,069h,011h	; ba42  d.....U....aa.i.
	defb 061h,002h,069h,003h,068h,083h,061h,091h,096h,018h,061h,081h,091h,00bh,061h,004h	; ba52  a.i.h.a...a...a.
	defb 0f1h,007h,061h,081h,015h,003h,014h,085h,015h,061h,064h,064h,065h,008h,061h,000h	; ba62  ..a......adde.a.

; ----------------------------------------------------------------------
; DATOS casillas_de_las_fases_5_y_6: 640 bytes = 80 casillas; las dos fases
;   comparten casillas Y color, y solo se diferencian en el mapa
;   0xba72..0xbcd4  (610 bytes)
DATA_casillas_de_las_fases_5_y_6:
	defb 0b4h,080h,060h,030h,008h,000h,001h,081h,040h,009h,006h,000h,061h,018h,004h,000h	; ba72  ..`0....@...a...
	defb 000h,020h,010h,004h,084h,063h,001h,010h,00eh,0ceh,0e7h,073h,079h,01ch,08fh,047h	; ba82  . ...c.....sy..G
	defb 023h,0ech,070h,001h,003h,00eh,0e4h,0e1h,0f4h,0f9h,0fch,0feh,0feh,0cfh,0f7h,0fbh	; ba92  #.p.............
	defb 0f9h,0c0h,0f0h,0fch,0feh,004h,0ffh,0c2h,0feh,0ffh,0ffh,0fbh,03dh,08eh,0c7h,0c0h	; baa2  ............=...
	defb 0e7h,0f9h,0fch,0fch,0fdh,07bh,03bh,051h,0fdh,0fch,0feh,07eh,0bfh,0dfh,0efh,0ffh	; bab2  .....{.Q...~....
	defb 07fh,09fh,0e7h,0f1h,0f8h,0feh,0ffh,0ffh,0e3h,0f8h,0fch,0feh,0feh,07eh,00ch,0c1h	; bac2  .............~..
	defb 0ceh,0e7h,073h,079h,01ch,0cfh,0f7h,0fbh,07dh,07ch,0beh,0deh,0ceh,017h,037h,09bh	; bad2  ..sy....}|....7.
	defb 0ffh,0ffh,03fh,0cfh,031h,0cch,0f0h,0fch,0e0h,0fch,004h,0ffh,0a7h,03fh,0dfh,0f8h	; bae2  ..?.1........?..
	defb 0fch,07eh,0beh,08fh,0b7h,0cbh,0f3h,03eh,00fh,007h,001h,00ch,00eh,007h,001h,024h	; baf2  .~.....>.......$
	defb 019h,0c1h,0f8h,0fch,07eh,087h,0f9h,0f9h,0feh,0ffh,0ffh,07fh,03fh,09fh,0dfh,03bh	; bb02  ....~.......?...
	defb 00eh,003h,003h,001h,003h,000h,0a8h,03fh,007h,003h,001h,001h,07eh,00ch,0c1h,007h	; bb12  .......?....~...
	defb 003h,001h,07fh,08fh,0b7h,0cbh,0f3h,006h,063h,001h,001h,0cfh,0f7h,0fbh,0f9h,008h	; bb22  ........c.......
	defb 044h,033h,001h,010h,048h,066h,040h,070h,012h,001h,0e7h,080h,062h,03bh,010h,008h	; bb32  D3..Hf@p....b...
	defb 000h,002h,0c8h,090h,088h,090h,010h,010h,090h,090h,0a0h,0c0h,0c0h,0e0h,0e0h,0f0h	; bb42  ................
	defb 0e8h,0c8h,0ffh,0ffh,006h,000h,087h,07eh,03ch,099h,0c3h,03ch,042h,018h,003h,0ffh	; bb52  .......~<..<B...
	defb 002h,0f8h,002h,07ch,002h,03eh,00ah,0ffh,002h,03fh,002h,00fh,002h,003h,002h,0ffh	; bb62  ...|.>...?......
	defb 002h,03fh,085h,01fh,007h,007h,003h,0c8h,003h,0a8h,087h,0c8h,0d0h,0e0h,0f0h,0a0h	; bb72  .?..............
	defb 0c0h,0c0h,003h,0a0h,08ah,020h,0a0h,0c8h,0e0h,0f0h,0e8h,0e8h,0c8h,0c8h,0e0h,004h	; bb82  ..... ..........
	defb 000h,088h,0c0h,0f0h,0f8h,0fch,07eh,07ah,07eh,03ch,003h,000h,095h,001h,00fh,03fh	; bb92  ......~z~<.....?
	defb 07fh,07fh,0feh,0ffh,0ffh,083h,000h,0c3h,0c7h,0efh,0efh,06fh,05dh,05bh,0c3h,0e7h	; bba2  ...........o][..
	defb 0fdh,0ffh,003h,0feh,099h,0ffh,000h,0c0h,0e0h,0f1h,0f3h,0f3h,0bbh,0dbh,001h,000h	; bbb2  ................
	defb 000h,001h,001h,083h,03ch,07eh,0d8h,0dch,0efh,0eeh,0ceh,0c7h,087h,001h,003h,0feh	; bbc2  ....<~..........
	defb 002h,0ffh,08ch,07fh,03fh,01fh,0fch,0fbh,0dfh,0dfh,06fh,033h,08fh,081h,07bh,003h	; bbd2  ....?.....o3..{.
	defb 0cfh,002h,0fch,002h,0bfh,09ah,0b7h,0fch,0fch,08fh,087h,0c7h,0fdh,05fh,0c3h,081h	; bbe2  ............._..
	defb 0c3h,0c3h,0feh,037h,037h,0ech,0fbh,0bch,0f7h,07fh,0e5h,0c0h,0c1h,0e1h,018h,004h	; bbf2  ...77...........
	defb 006h,000h,088h,0ech,070h,001h,003h,006h,01bh,03eh,077h,003h,000h,08eh,001h,007h	; bc02  ....p....>w.....
	defb 00dh,03fh,0f7h,001h,007h,01dh,0f7h,0feh,037h,037h,0ech,0deh,003h,0f3h,002h,0ffh	; bc12  .?......77......
	defb 082h,07fh,03fh,004h,000h,084h,010h,082h,008h,0e7h,003h,000h,092h,010h,041h,004h	; bc22  ..?...........A.
	defb 038h,0ffh,003h,070h,0f4h,0f4h,0fch,0bch,0fch,0b4h,0b4h,0f4h,0fch,0f4h,0f4h,007h	; bc32  8..p............
	defb 0fch,003h,0f4h,0a3h,0bch,0fch,0fch,0b4h,0bch,0f4h,0b4h,030h,000h,080h,000h,000h	; bc42  ...........0....
	defb 001h,020h,000h,0a2h,048h,000h,008h,000h,000h,008h,001h,044h,010h,0f0h,0fch,0fah	; bc52  . ..H......D....
	defb 0f2h,0e2h,0f8h,0fch,0fch,0e2h,0dah,003h,0fch,087h,0f8h,0f6h,0feh,0fdh,0fdh,0fbh	; bc62  ................
	defb 0ffh,004h,0feh,002h,03fh,002h,05fh,081h,0efh,003h,0ffh,083h,05eh,018h,0ffh,004h	; bc72  ....?._.....^...
	defb 0bdh,084h,0ffh,03eh,0ddh,01ch,003h,03eh,085h,01ch,080h,07fh,00fh,003h,003h,0feh	; bc82  ...>...>........
	defb 086h,0f8h,080h,003h,003h,007h,007h,004h,00fh,08bh,0c0h,0e0h,0f8h,0c0h,0f0h,0fch	; bc92  ................
	defb 0fch,0f8h,0ffh,0c3h,0c3h,004h,0ffh,084h,000h,00fh,01fh,01fh,003h,03fh,087h,007h	; bca2  .............?..
	defb 000h,0f0h,0c8h,038h,0e0h,080h,003h,000h,098h,007h,003h,000h,007h,00fh,000h,000h	; bcb2  ...8............
	defb 0e0h,0e0h,0c0h,000h,000h,0c0h,0f0h,0f0h,007h,0ffh,0bfh,0cfh,0e3h,0c3h,087h,083h	; bcc2  ................
	defb 0c3h,000h	; bcd2

; ----------------------------------------------------------------------
; DATOS color_de_las_fases_5_y_6: Los 640 bytes de color, a 0x0280 y 0x0580
;   0xbcd4..0xbdb8  (228 bytes)
DATA_color_de_las_fases_5_y_6:
	defb 022h,0e1h,003h,091h,007h,0e9h,074h,0e1h,00dh,09eh,003h,0e1h,003h,09eh,005h,0e1h	; bcd4  ".....t.........
	defb 004h,09eh,004h,0e1h,083h,098h,068h,068h,004h,016h,082h,041h,098h,003h,068h,003h	; bce4  ......hh...A..h.
	defb 016h,081h,041h,008h,000h,010h,091h,008h,061h,005h,0b1h,083h,0f1h,0bdh,0bdh,008h	; bcf4  ..A.....a.......
	defb 061h,098h,088h,011h,088h,066h,066h,011h,099h,099h,088h,011h,089h,069h,069h,019h	; bd04  a....ff......ii.
	defb 089h,069h,066h,011h,089h,069h,019h,089h,069h,019h,018h,091h,00fh,0b9h,081h,069h	; bd14  .if..i..i......i
	defb 004h,0b9h,088h,0b1h,0b9h,0b9h,0b6h,0b9h,0b9h,0b6h,0b6h,006h,0b1h,006h,0bfh,003h	; bd24  ................
	defb 0b9h,003h,0b6h,002h,0b1h,081h,016h,004h,0b6h,083h,096h,0b9h,0b9h,005h,0b1h,003h	; bd34  ................
	defb 0b6h,005h,0b9h,003h,0b1h,008h,061h,090h,096h,09eh,09eh,091h,09eh,091h,09fh,091h	; bd44  ......a.........
	defb 096h,09fh,091h,09eh,09eh,091h,096h,096h,003h,09eh,084h,091h,096h,09fh,091h,003h	; bd54  ................
	defb 096h,002h,098h,002h,092h,082h,09ch,091h,00ah,0e1h,013h,091h,087h,09fh,091h,096h	; bd64  ................
	defb 096h,09eh,09eh,091h,004h,09eh,00eh,054h,002h,094h,081h,041h,01fh,0a1h,010h,054h	; bd74  .......T...A...T
	defb 020h,091h,002h,0b1h,002h,06fh,082h,061h,06fh,004h,061h,005h,0b6h,084h,061h,0b1h	; bd84   ....o.ao.a...a.
	defb 0b6h,0b6h,007h,069h,003h,0b9h,003h,0b1h,003h,061h,003h,0b6h,002h,0b1h,084h,011h	; bd94  ...i.....a......
	defb 01fh,01eh,011h,004h,061h,083h,0b1h,061h,061h,014h,0b1h,083h,091h,0b1h,061h,005h	; bda4  ....a..aa.....a.
	defb 0b1h,009h,091h,000h	; bdb4

; ----------------------------------------------------------------------
; DATOS casillas_de_mas_de_la_fase_7: 136 bytes a 0x2470, y la copia espejada
;   a 0x2770; solo la fase 7 los carga (0x5544 del cartucho)
;   0xbdb8..0xbe2e  (118 bytes)
DATA_casillas_de_mas_de_la_fase_7:
	defb 004h,000h,003h,001h,083h,00fh,01fh,07fh,006h,0ffh,08ah,0e0h,0fch,0ffh,0f8h,0e0h	; bdb8  ................
	defb 0c0h,080h,080h,0ffh,003h,006h,000h,002h,080h,083h,0c0h,060h,038h,003h,03fh,002h	; bdc8  ...........`8.?.
	defb 000h,081h,003h,005h,0ffh,0a1h,07fh,0ffh,0ffh,0f8h,0e0h,0c0h,080h,080h,000h,000h	; bdd8  ................
	defb 003h,0ffh,06bh,005h,030h,07ch,07ch,03eh,01fh,03fh,056h,0ach,0a8h,000h,07ch,018h	; bde8  ..k.0||>.?V...|.
	defb 078h,0d0h,0b0h,0a0h,020h,000h,07fh,005h,0ffh,084h,06fh,015h,0c0h,010h,008h,000h	; bdf8  x... .....o.....
	defb 08ah,003h,0ffh,06bh,005h,0d0h,0fch,03fh,07fh,0fch,0f8h,004h,0f0h,085h,0f8h,0fch	; be08  ...k...?........
	defb 0ffh,07fh,03fh,003h,01fh,08ah,0f8h,07ch,02fh,015h,07fh,03fh,01fh,003h,01fh,07fh	; be18  ..?....|/..?....
	defb 004h,0ffh,082h,07fh,01fh,000h	; be28

; ----------------------------------------------------------------------
; DATOS color_de_las_casillas_de_mas: Los mismos 136 de color, a 0x0470 y
;   0x0770
;   0xbe2e..0xbe43  (21 bytes)
DATA_color_de_las_casillas_de_mas:
	defb 013h,064h,02bh,061h,012h,091h,016h,061h,002h,091h,002h,064h,009h,061h,005h,064h	; be2e  .d+a...a...d.a.d
	defb 004h,061h,00ch,014h,000h	; be3e

; ----------------------------------------------------------------------
; DATOS cuadros_del_remate_BE43: parte (0xBECC-0xBED8 del cartucho) de
;   cuadros_del_remate: Cuatro punteros; 0x8D4C indexa con (0xE3E0) y saca una
;   tabla de dos, que 0x8DDE del cartucho indexa con (0xE3E1) (con 8 bytes
;   distintos del cartucho)
;   0xbe43..0xbe4f  (12 bytes)
DATA_cuadros_del_remate_BE43:
	defb 04bh,0beh,081h,0beh,0cah,0beh,00ah,0bfh,04fh,0beh,068h,0beh	; be43  K.......O.h.	DISCO: datos distintos del cartucho (datos cuadros_del_remate) (desde 0xBE43, 2 bytes)

; ----------------------------------------------------------------------
; DATOS cuadros_0: Dos bloques de 25 casillas
;   0xbe4f..0xbe81  (50 bytes)
DATA_cuadros_0:
	defb 06bh,073h,090h,091h,092h,093h,097h,06eh,0f7h,094h,098h,099h,09ah,0f9h,0f8h,095h,09bh,09ch,0fbh,096h,09fh,09dh,09eh,0fdh,0ffh	; be4f  ks.....n.................
	defb 0f2h,0f1h,090h,0d3h,0cbh,0f4h,097h,06fh,0f7h,0f3h,098h,099h,09ah,0f9h,0f8h,0f6h,09bh,09ch,0fbh,0f5h,09fh,09dh,09eh,0fdh,0ffh	; be68  .......o.................

; ----------------------------------------------------------------------
; DATOS pareja_de_cuadros_1: Los dos cuadros de la variante 1 (con sus
;   punteros recolocados)
;   0xbe81..0xbe85  (4 bytes)
DATA_pareja_de_cuadros_1:
	defb 085h,0beh,0a3h,0beh	; be81

; ----------------------------------------------------------------------
; DATOS cuadros_1: Dos bloques de 30 casillas
;   0xbe85..0xbec1  (60 bytes)
DATA_cuadros_1:
	defb 080h,0fdh,085h,09dh,080h,080h,0e8h,096h,088h,080h,089h,0fah,08bh,09ah,0e9h,08dh,0f4h,08fh,094h,091h,092h,0f5h,09ch,095h,08ah,08ch,098h,001h,099h,0ech	; be85  ..............................
	defb 080h,0fdh,085h,09dh,080h,080h,0e8h,096h,088h,080h,089h,0fah,08bh,09ah,0e9h,0f1h,0f4h,08fh,094h,0edh,0eah,0f5h,09ch,095h,087h,08ch,0f9h,001h,0f8h,0ech	; bea3  ..............................

; ----------------------------------------------------------------------
; DATOS cuadro_de_tres_por_tres: Las nueve casillas que 0x8CDE del cartucho
;   pinta con su `ld bc,00303h`
;   0xbec1..0xbeca  (9 bytes)
DATA_cuadro_de_tres_por_tres:
	defb 086h,09eh,0e6h	; bec1
	defb 097h,09bh,0f7h	; bec4
	defb 0f4h,093h,094h	; bec7

; ----------------------------------------------------------------------
; DATOS pareja_de_cuadros_2: Los dos cuadros de la variante 2 (con sus
;   punteros recolocados)
;   0xbeca..0xbece  (4 bytes)
DATA_pareja_de_cuadros_2:
	defb 0ceh,0beh,0ech,0beh	; beca

; ----------------------------------------------------------------------
; DATOS cuadros_2: Dos bloques de 30 casillas
;   0xbece..0xbf0a  (60 bytes)
DATA_cuadros_2:
	defb 080h,081h,09fh,080h,081h,078h,079h,07ah,07bh,076h,07ch,07dh,06eh,0ddh,07eh,077h,07fh,095h,096h,097h,098h,099h,09ah,0f9h,0f8h,09dh,09ch,001h,09bh,09eh	; bece  .....xyz{v|}n.~w..............
	defb 080h,081h,0ffh,080h,081h,0d6h,0dbh,07ah,0d9h,0d8h,0deh,07dh,06eh,0ddh,0dch,0f7h,0f6h,095h,0dfh,0d7h,098h,099h,09ah,0f9h,0f8h,0feh,0fbh,001h,0fch,0fdh	; beec  .......z...}n.................

; ----------------------------------------------------------------------
; DATOS pareja_de_cuadros_3: Los dos cuadros de la variante 3 (con sus
;   punteros recolocados)
;   0xbf0a..0xbf0e  (4 bytes)
DATA_pareja_de_cuadros_3:
	defb 00eh,0bfh,032h,0bfh	; bf0a

; ----------------------------------------------------------------------
; DATOS cuadros_3: Dos bloques de 36 casillas
;   0xbf0e..0xbf56  (72 bytes)
DATA_cuadros_3:
	defb 08eh,08fh,090h,0f0h,0efh,0eeh,09bh,091h,092h,0f2h,0f1h,0fbh,09ch,093h,094h,0f4h,0f3h,0fch,09bh,091h,092h,0f2h,0f1h,0fbh,09dh,095h,098h,0f8h,0fah,0fdh,09eh,096h,099h,0f9h,0f7h,0feh	; bf0e  ....................................
	defb 08eh,08fh,090h,0f0h,0efh,0eeh,09bh,091h,092h,0f2h,0f1h,0fbh,09ch,093h,094h,0f4h,0f3h,0fch,09bh,091h,092h,0f2h,0f1h,0fbh,09dh,09ah,098h,0f8h,0f5h,0fdh,09eh,097h,099h,0f9h,0f6h,0feh	; bf32  ....................................

; ----------------------------------------------------------------------
; DATOS relleno_final: 170 bytes solo de 0xFF y 0x00, en tiras de 16 y 32;
;   ninguna instruccion trazada los lee y el cartucho no los trae: el final de
;   la imagen en el disco
;   0xbf56..0xc000  (170 bytes)
DATA_relleno_final:
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bf56  ....................
	defb 000h,000h,000h,000h,000h,000h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bf6a  ....................	DISCO: datos distintos del cartucho (datos cabecera_del_game_master) (desde 0xBF6C, 4 bytes)
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,000h,000h	; bf7e  ....................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bf92  ....................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bfa6  ....................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bfba  ....................
	defb 000h,000h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,000h,000h	; bfce  ....................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bfe2  ....................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bff6  ..........
