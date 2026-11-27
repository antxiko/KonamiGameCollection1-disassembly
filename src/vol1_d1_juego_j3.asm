; ==========================================================================
; Konami Game Collection - vol1_d1 - juego_j3 (se ejecuta en 0x4000)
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
L_705E:	equ 0x0705e

; ======================================================================
; CODIGO 0x4000..0x4062  (98 bytes)
; ======================================================================


L_4000:
	di			;4000   ; DISCO: donde el cartucho lleva su cabecera ("AB" e INIT 0x4070), el principio de ese INIT: di / im 1; lo que el cartucho hace despues (buscar su ranura con RSLREG, call 0x0138 en 0x4073) aqui no esta: sigue borrando la RAM
	im 1		;4001
	ld hl,0e000h		;4003   ; Y toda la RAM de 0xE000 a cero
	ld de,0e001h		;4006
	ld bc,003ffh		;4009
	ld (hl),000h		;400c
	ldir		;400e
	call arranca_la_pantalla		;4010   ; DISCO: 29 bytes distintos del cartucho, con bytes de mas o de menos (tras INIT)
	ld a,0c3h		;4013
	ld (0fd9ah),a		;4015
	ld hl,0c800h		;4018
	ld (0fd9bh),hl		;401b
	ld sp,0e400h		;401e
	call 0013eh		;4021   ; BIOS RDVDP - Reads VDP status register
	ei			;4024
L_4025:
	jr L_4025		;4025
L_4027:
	jp 0c86ch		;4027
L_402A:
	jp monta_el_cartel		;402a
L_402D:
	jp 00047h		;402d   ; BIOS WRTVDP - Writes data in the VDP-register
suma_a_a_hl:		; HL += A, con el acarreo al alto
	add a,l			;4030
	ld l,a			;4031
	ret nc			;4032
	inc h			;4033
	ret			;4034
suma_a_a_de:		; DE += A, igual
	add a,e			;4035
	ld e,a			;4036
	ret nc			;4037
	inc d			;4038
	ret			;4039
reparte_por_tabla:		; El `pop hl` recoge la tabla: es la direccion de retorno
	pop hl			;403a
reparte_por_tabla_en_hl:		; Con la tabla ya en HL, sin sacarla de la pila
	add a,a			;403b   ; Dos bytes por entrada
	call suma_a_a_hl		;403c   ; Avanzar hasta la que toca
	ld e,(hl)			;403f   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Leerla
	inc hl			;4040
	ld d,(hl)			;4041
	ex de,hl			;4042
	jp (hl)			;4043   ; Y saltar ahi: el unico salto indirecto del cartucho
haz_el_cuadro:		; Cuenta el cuadro y reparte la escena que toque
	ld hl,0e003h		;4044   ; El contador de cuadros
	inc (hl)			;4047
	ld a,(0e002h)		;4048   ; El bit 6 de la marca de escena...
	and 040h		;404b
	ld hl,04710h		;404d   ; ...elige el remate que no hace nada
	jr nz,L_4055		;4050   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld hl,042b9h		;4052   ; ...o el que lee los mandos
L_4055:
	ld bc,(0e000h)		;4055   ; La escena y la subescena
	ld a,c			;4059
	cp 003h		;405a   ; En la escena 3 no se remata
	jr z,L_405F		;405c
	push hl			;405e   ; El remate se EMPUJA: la escena volvera por ahi
L_405F:
	call reparte_por_tabla		;405f   ; Y a la escena que toque

; ----------------------------------------------------------------------
; DATOS tabla_de_escenas: 8 entradas; reparte segun (0xE000) el arranque, el
;   titulo, el juego y el remate
;   0x4062..0x4072  (16 bytes)
DATA_tabla_de_escenas:
	defb 072h,040h,092h,040h,09fh,040h,0cch,040h,026h,041h,0a1h,041h,0bfh,041h,09bh,042h	; 4062  r@.@.@.@&A.A.A.B	DISCO: datos distintos del cartucho (datos tabla_de_escenas) (desde 0x4062, 6 bytes)

; ======================================================================
; CODIGO 0x4072..0x434e  (732 bytes)
; ======================================================================


escena_presentacion:
	djnz L_4076		;4072   ; DISCO: 58 bytes distintos del cartucho, con bytes de mas o de menos (tras datos tabla_de_escenas) | B es la subescena
	jr L_40C4		;4074
L_4076:
	djnz L_407F		;4076
	call monta_la_pantalla_del_titulo		;4078
	xor a			;407b
	jp L_415C		;407c
L_407F:
	ld a,025h		;407f
	call 0c86ch		;4081
	call borra_lo_apuntado_del_truco		;4084   ; Los registros del VDP
	call pon_los_registros_del_vdp		;4087   ; Limpiar la pantalla...
	call limpia_la_pantalla		;408a   ; ...y subir la fuente
	call monta_la_fuente		;408d   ; Y arrancar la presentacion
	jr L_40C7		;4090
L_4092:
	call apunta_la_pulsacion_del_truco		;4092   ; Ir apuntando el codigo secreto
	ld hl,0e004h		;4095   ; La espera
	dec (hl)			;4098
	jp nz,L_4C84		;4099   ; Todavia no: seguir animando
	jp escena_siguiente		;409c   ; Se acabo: a la escena siguiente
L_409F:
	djnz L_40B8		;409f
	call lee_la_orden_grabada_de_la_demostracion		;40a1   ; Preparar la partida
	call haz_un_cuadro_de_combate		;40a4
	ld a,(0e059h)		;40a7   ; Hay demostracion en marcha?
	or a			;40aa
	ret nz			;40ab
L_40AC:
	xor a			;40ac
L_40AD:
	ld (0e000h),a		;40ad   ; Escena 0: vuelta a la presentacion
	ld a,020h		;40b0   ; Con veinte y pico cuadros de espera
	ld (0e004h),a		;40b2
	jp subescena_cero		;40b5
L_40B8:
	call barre_la_pantalla_desde_la_fila_2		;40b8   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Mirar si hay que empezar
	ret p			;40bb   ; Todavia no
	call borra_lo_apuntado_del_truco		;40bc
	call monta_la_partida_de_la_demostracion		;40bf   ; Montar la pantalla de la partida
	ld a,020h		;40c2
L_40C4:
	ld (0e004h),a		;40c4   ; Dejar la espera que traiga A
L_40C7:
	ld hl,0e001h		;40c7   ; Y pasar a la subescena siguiente
	inc (hl)			;40ca
	ret			;40cb
L_40CC:
	djnz L_40F0		;40cc
	ld hl,0e004h		;40ce   ; La espera del "PLAY SELECT"
	dec (hl)			;40d1
	jr nz,L_40DB		;40d2
	ld a,020h		;40d4   ; Se agoto: otros 0x20 cuadros y a la subescena siguiente
	ld (0e004h),a		;40d6
	jr L_40C7		;40d9
L_40DB:
	ld a,(0e002h)		;40db   ; Uno o dos jugadores?
	bit 5,a		;40de
	ld de,049bch		;40e0   ; El rotulo de uno...
	jr z,L_40E8		;40e3   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld de,049c6h		;40e5   ; ...o el de dos
L_40E8:
	bit 2,(hl)		;40e8   ; El bit 2 de la espera lo hace parpadear
	jp z,pinta_guion		;40ea   ; Pintarlo...
	jp borra_guion		;40ed   ; ...o borrarlo
L_40F0:
	djnz L_4108		;40f0
	call barre_la_pantalla_desde_la_fila_2		;40f2   ; Ha pulsado?
	ret p			;40f5   ; Todavia no
	call partida_nueva		;40f6   ; Preparar la partida
	call sube_los_sprites_del_muneco		;40f9   ; Y subir los sprites del muneco
	ld a,(0e002h)		;40fc   ; Con dos jugadores...
	bit 5,a		;40ff
	jr z,L_40C7		;4101
	call monta_la_pantalla_de_dos_jugadores		;4103   ; ...hay que montar ademas la pantalla de presentacion
	jr L_40C7		;4106   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
L_4108:
	djnz L_4116		;4108
	call toca_demostracion		;410a   ; Mirar si toca demostracion
	ret z			;410d   ; No toca
	call pon_la_tira_de_escenarios		;410e
	call sube_los_sprites_del_muneco		;4111
	jr escena_siguiente		;4114
L_4116:
	ld a,(0e002h)		;4116   ; Con un jugador...
	bit 5,a		;4119
	jr nz,L_4122		;411b
	ld a,09fh		;411d   ; ...suena la musica del titulo
	call 0c829h		;411f   ; DISCO: al gancho (suena) en vez de `call pide_pieza_si_la_escena_lo_permite`
L_4122:
	ld a,030h		;4122   ; Y 0x30 cuadros de espera
	jr L_40C4		;4124
L_4126:
	djnz L_4168		;4126
	ld a,(0e012h)		;4128   ; Esperar a que la musica acabe
	and a			;412b
	ret nz			;412c
	ld a,020h		;412d   ; 0x20 cuadros
	ld (0e004h),a		;412f
L_4132:
	call barre_la_pantalla_desde_la_fila_2		;4132   ; Esperar a que suelte el boton
	jp p,L_4132		;4135   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	call prepara_el_marcador		;4138   ; Montar el marcador
	call sube_el_guion_de_sprite_suelto		;413b   ; Y los sprites
	call monta_la_pantalla_de_combate		;413e   ; La pantalla de combate entera
	call pinta_la_fila_3_y_los_dos_nombres		;4141   ; Y la fila del decorado
	ld a,001h		;4144   ; Los dos jugadores, vivos
	ld (0e059h),a		;4146
	ld (0e069h),a		;4149
	ld a,(0e107h)		;414c   ; Segun por que ronda vaya...
	and 003h		;414f
	cp 003h		;4151   ; ...suena una musica u otra
	jr z,escena_siguiente		;4153
	ld a,093h		;4155
	call 0c829h		;4157   ; DISCO: al gancho (suena) en vez de `call pide_pieza_si_la_escena_lo_permite`
escena_siguiente:		; Deja 0x20 cuadros de espera, sube (0xE000) y pone la subescena a cero
	ld a,020h		;415a   ; 0x20 cuadros de espera
L_415C:
	ld (0e004h),a		;415c
	ld hl,0e000h		;415f   ; Una escena mas
	inc (hl)			;4162
subescena_cero:
	xor a			;4163   ; Y la subescena, a cero
pon_subescena:
	ld (0e001h),a		;4164
	ret			;4167
L_4168:
	call barre_la_pantalla_desde_la_fila_2		;4168   ; Esperar al boton
	ret p			;416b
	ld hl,0e055h		;416c   ; Las vidas del jugador 1...
	ld a,(hl)			;416f
	sub 001h		;4170   ; ...una menos, en BCD
	daa			;4172
	ld (hl),a			;4173
	ld hl,0e065h		;4174   ; Y las del 2, igual
	ld a,(hl)			;4177
	sub 001h		;4178
	daa			;417a
	ld (hl),a			;417b
	call pinta_el_marcador		;417c   ; Repintar el marcador
	ld de,04997h		;417f   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | El rotulo de dos jugadores...
	ld a,(0e002h)		;4182
	bit 5,a		;4185
	jr nz,L_418C		;4187   ; ...o el de uno
	ld de,0498fh		;4189
L_418C:
	call pinta_guion		;418c   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	inc l			;418f
	call escribe_el_nivel_donde_diga_hl		;4190   ; Poner el numero de vidas
	ld a,(0e012h)		;4193   ; Si no suena nada...
	and a			;4196
	jr nz,L_419E		;4197
	ld a,09fh		;4199   ; ...arrancar la musica
	call 0c829h		;419b   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
L_419E:
	jp L_40C7		;419e
L_41A1:
	call el_combate		;41a1   ; Repartir por la subescena
	ld hl,0e059h		;41a4   ; Los dos jugadores siguen vivos?
	ld a,(0e069h)		;41a7
	and (hl)			;41aa
	ret nz			;41ab   ; Si: seguir jugando
	jr escena_siguiente		;41ac
L_41AE:
	ld a,(0e058h)		;41ae   ; Le queda alguna vida a alguien?
	ld hl,0e068h		;41b1
	or (hl)			;41b4
	call z,baja_el_nivel_en_bcd		;41b5   ; A nadie: fin de la partida
	ld a,0a2h		;41b8   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | La musica de "se acabo"
	call 0c829h		;41ba
	jr escena_siguiente		;41bd
L_41BF:
	djnz L_41E2		;41bf
	ld de,049e1h		;41c1   ; El rotulo del final de ronda
	call pinta_guion		;41c4
	ld hl,0e055h		;41c7   ; Comparar las vidas de los dos...
	ld a,(0e065h)		;41ca
	cp (hl)			;41cd
	jr c,L_41D8		;41ce
	ld hl,038f0h		;41d0   ; ...y marcar en pantalla al que va ganando
	ld a,012h		;41d3
	call 0004dh		;41d5   ; BIOS WRTVRM - Writes data in VRAM
L_41D8:
	ld a,011h		;41d8   ; La musica de ronda superada
	call 0c829h		;41da   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,060h		;41dd   ; 0x60 cuadros para leerlo
	jp L_40C4		;41df
L_41E2:
	djnz L_41EB		;41e2
	ld hl,0e004h		;41e4   ; La espera
	dec (hl)			;41e7
	ret nz			;41e8
	jr L_41AE		;41e9   ; Se acabo el descanso
L_41EB:
	djnz L_41F8		;41eb
	call haz_un_cuadro_del_final		;41ed   ; Animar el paso de ronda
	ld a,(0e17ah)		;41f0   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Ha terminado?
	and a			;41f3
	ret z			;41f4
	jp L_4296		;41f5
L_41F8:
	ld a,(0e002h)		;41f8   ; Con dos jugadores...
	bit 5,a		;41fb
	jr z,L_4221		;41fd
	ld a,(0e059h)		;41ff   ; ...mirar cual sigue vivo
	and a			;4202
	ld hl,0e055h		;4203   ; Las vidas de uno...
	ld de,0e065h		;4206   ; ...y las del otro
	jr z,L_420C		;4209
	ex de,hl			;420b   ; Cambiarlos si le toca al segundo
L_420C:
	ld a,(hl)			;420c   ; Las vidas del que acaba de perder
	cp 002h		;420d   ; Le queda mas de una?
	jr c,L_421D		;420f
	ex de,hl			;4211   ; Si: le toca al otro
	ld a,(hl)			;4212
	add a,001h		;4213   ; Y a este se le suma una vida, en BCD
	daa			;4215
	ld (hl),a			;4216
	call sube_el_nivel_en_bcd		;4217   ; Subir el marcador
	jp L_4296		;421a   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
L_421D:
	dec (hl)			;421d   ; Una vida menos y a seguir
	jp L_40C7		;421e
L_4221:
	ld a,(0e059h)		;4221   ; Con un jugador: sigue vivo?
	and a			;4224
	jr nz,L_423D		;4225
	ld a,(0e055h)		;4227   ; Le quedan vidas?
	and a			;422a
	jr z,L_41AE		;422b   ; No: se acabo
	ld hl,0e061h		;422d   ; La tanda de la coreografia...
	ld a,(hl)			;4230
	sub 002h		;4231   ; ...baja dos, sin pasarse de cero
	jr nc,L_4236		;4233
	xor a			;4235
L_4236:
	ld (hl),a			;4236
	call da_una_vida_al_jugador_2		;4237   ; Y una vida mas
	jp L_4296		;423a   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
L_423D:
	call sube_el_nivel_y_da_una_vida_al_1		;423d   ; Subir el marcador del que gano
	call da_una_vida_al_jugador_2		;4240   ; Y la vida
	xor a			;4243   ; Empezar de cero la tanda...
	ld (0e060h),a		;4244
	ld (0e061h),a		;4247   ; ...y el paso
	ld a,(0e066h)		;424a   ; Si la ronda ha vuelto a cero...
	and a			;424d
	jr nz,L_4296		;424e
	ld a,003h		;4250   ; ...toca la subescena 3
	jp pon_subescena		;4252
sube_el_nivel_y_da_una_vida_al_1:
	call sube_el_nivel_la_ronda_y_la_vuelta		;4255   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Subir el marcador del jugador 1
	ld de,0e055h		;4258
	jr suma_una_vida_en_bcd		;425b
da_una_vida_al_jugador_2:
	ld de,0e065h		;425d   ; El del jugador 2
suma_una_vida_en_bcd:
	ld a,(de)			;4260
	add a,001h		;4261   ; Una VIDA mas, en BCD: 0xE055 y 0xE065 son los contadores de REST, medido metiendoles un valor y mirando que casilla lo pinta
	daa			;4263
	ld (de),a			;4264
	ret			;4265
sube_el_nivel_la_ronda_y_la_vuelta:
	call sube_el_nivel_en_bcd		;4266   ; Subir el nivel
	ret z			;4269   ; No habia que subirlo
	ld hl,0e066h		;426a   ; La ronda...
	ld de,0e06ah		;426d   ; ...y la vuelta
	inc (hl)			;4270
	ld a,(hl)			;4271
	cp 008h		;4272   ; A las ocho rondas...
	ret c			;4274
	xor a			;4275   ; ...vuelta a la primera...
	ld (hl),a			;4276
	ex de,hl			;4277
	ld a,(hl)			;4278
	inc a			;4279   ; ...y una vuelta mas, hasta un maximo de dos
	cp 003h		;427a
	jr c,L_4280		;427c
	ld a,002h		;427e
L_4280:
	ld (hl),a			;4280
	ret			;4281
sube_el_nivel_en_bcd:
	ld hl,0e053h		;4282   ; El nivel, en BCD
	ld a,(hl)			;4285
	add a,001h		;4286
	daa			;4288
	ld (hl),a			;4289
	or 001h		;428a   ; Devolver "no cero"
	ret			;428c
baja_el_nivel_en_bcd:
	ld hl,0e053h		;428d   ; El nivel, uno menos
	ld a,(hl)			;4290
	sub 001h		;4291
	daa			;4293
	ld (hl),a			;4294
	ret			;4295
L_4296:
	ld a,004h		;4296   ; Subescena 4
	jp L_40AD		;4298
L_429B:
	djnz L_42AC		;429b
	ld a,(0e012h)		;429d   ; Esperar a que calle la musica
	or a			;42a0
	ret nz			;42a1
	ld hl,0e002h		;42a2   ; La marca de escena...
	ld a,(hl)			;42a5
	and 0bfh		;42a6   ; ...pierde el bit 6: vuelve a leerse el mando
	ld (hl),a			;42a8
	jp L_40AC		;42a9
L_42AC:
	call barre_la_pantalla_desde_la_fila_2		;42ac   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Esperar al boton
	ret p			;42af
	ld de,049d4h		;42b0   ; El rotulo de "continuar"
	call pinta_guion		;42b3
	jp L_40C4		;42b6
L_42B9:
	ld a,(0e410h)		;42b9   ; Con el truco puesto no se lee el mando
	ld de,0e047h		;42bc
	ld hl,0e000h		;42bf
	and a			;42c2
	jr nz,L_42E7		;42c3
	call lee_mando_y_teclado		;42c5   ; El mando y el teclado
	ld d,a			;42c8   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call lee_las_filas_7_y_8_del_teclado		;42c9   ; Y el segundo mando
	or d			;42cc
	ld hl,0e046h		;42cd   ; Quedarse solo con lo que se acaba de pulsar
	call guarda_lo_pulsado_y_lo_recien_pulsado		;42d0
	or a			;42d3
	and 033h		;42d4   ; Solo interesan el disparo y algunas teclas
	ret z			;42d6
	ld hl,0e004h		;42d7   ; Reiniciar la espera
	ld (hl),000h		;42da
	ld l,(hl)			;42dc
	ld de,0e047h		;42dd
	ld b,(hl)			;42e0   ; Que subescena hay?
	djnz L_42FC		;42e1
	and 030h		;42e3   ; Se pulso disparo?
	jr z,L_4306		;42e5
L_42E7:
	ld a,(de)			;42e7   ; Uno o dos jugadores?
	or a			;42e8
	ld a,041h		;42e9   ; 0x41: un jugador
	jr z,L_42EF		;42eb
	ld a,060h		;42ed   ; 0x60: dos jugadores
L_42EF:
	ld (0e002h),a		;42ef   ; La marca de escena
	ld (hl),003h		;42f2   ; Subescena 3
	inc hl			;42f4
	ld c,000h		;42f5
	ld (hl),c			;42f7
	dec c			;42f8
	jp L_4C8E		;42f9   ; Y a montar la eleccion
L_42FC:
	ld (hl),001h		;42fc   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Subescena 1
	ld a,025h		;42fe   ; Callar la musica
	call 0c86ch		;4300
	jp monta_la_pantalla_del_titulo		;4303   ; Y montar el titulo
L_4306:
	ld a,(de)			;4306   ; Cambiar de uno a dos jugadores
	xor 001h		;4307
	ld (de),a			;4309
	ret			;430a
borra_lo_apuntado_del_truco:
	ld hl,0e410h		;430b   ; Los 0x20 bytes del truco...
	ld de,0e411h		;430e
	ld bc,00020h		;4311
	ld (hl),000h		;4314   ; ...todos a cero
	ldir		;4316
	ret			;4318
apunta_la_pulsacion_del_truco:
	ld hl,0e411h		;4319   ; Cuantas pulsaciones lleva apuntadas
	ld a,(hl)			;431c
	cp 00ah		;431d   ; Ya son diez: no se apunta mas
	ret nc			;431f
	ld a,(0e051h)		;4320   ; La ultima pulsacion
	and 01fh		;4323   ; Sin pulsar nada no cuenta
	ret z			;4325
	push af			;4326
	ld de,0e412h		;4327   ; La lista de las diez
	ld a,(hl)			;432a
	call suma_a_a_de		;432b
	pop af			;432e
	ld (de),a			;432f   ; Apuntada
	inc (hl)			;4330   ; Una mas
	ld a,(hl)			;4331
	cp 00ah		;4332   ; Todavia no son diez
	ret nz			;4334
	ld de,0e412h		;4335   ; Con diez, comparar contra la secuencia buena
	ld hl,0434eh		;4338
	ld b,00ah		;433b
L_433D:
	ld a,(de)			;433d   ; Byte a byte
	cp (hl)			;433e
	ret nz			;433f   ; A la primera que falle, nada
	inc de			;4340
	inc hl			;4341
	djnz L_433D		;4342
	ld a,001h		;4344   ; Las diez cuadran: truco puesto
	ld (0e410h),a		;4346
	xor a			;4349
	ld (0e047h),a		;434a   ; Y a un jugador
	ret			;434d

; ----------------------------------------------------------------------
; DATOS la_secuencia_del_truco: las diez pulsaciones: 01 04 04 02 02 02 08 08
;   08 08
;   0x434e..0x4358  (10 bytes)
DATA_la_secuencia_del_truco:
	defb 001h,004h,004h,002h,002h,002h,008h,008h,008h,008h	; 434e  ..........

; ======================================================================
; CODIGO 0x4358..0x43dc  (132 bytes)
; ======================================================================


toca_demostracion:
	ld a,(0e002h)		;4358   ; Con dos jugadores no hay demostracion
	bit 5,a		;435b
	jr nz,L_4362		;435d
	or 001h		;435f   ; Devolver "no"
	ret			;4361
L_4362:
	ld ix,0e2c0h		;4362   ; La tira de escenarios por ronda
	ld de,0e051h		;4366   ; Lo que se acaba de pulsar
	ld hl,0e06eh		;4369   ; La opcion en la que esta el cursor
	call mueve_el_cursor_del_menu		;436c   ; Mover el cursor
	call pinta_el_cursor_del_menu		;436f   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Y repintarlo
	ld a,(0e06fh)		;4372   ; Se ha elegido algo?
	and a			;4375
	ret			;4376
mueve_el_cursor_del_menu:
	ld a,(de)			;4377   ; El mando...
	ld b,a			;4378
	ld a,(0e008h)		;4379   ; ...y el teclado
	or b			;437c
	push af			;437d
	bit 0,a		;437e   ; Arriba?
	jr z,L_438A		;4380
	ld a,(hl)			;4382   ; Una opcion menos...
	sub 001h		;4383
	jr nc,L_4389		;4385
	ld a,002h		;4387   ; ...y de la primera se pasa a la ultima
L_4389:
	ld (hl),a			;4389
L_438A:
	pop af			;438a
	push af			;438b
	bit 1,a		;438c   ; Abajo?
	jr z,L_4398		;438e
	ld a,(hl)			;4390
	inc a			;4391   ; Una opcion mas...
	cp 003h		;4392   ; ...y de la ultima a la primera
	jr c,L_4397		;4394
	xor a			;4396
L_4397:
	ld (hl),a			;4397
L_4398:
	pop af			;4398
	bit 4,a		;4399   ; Disparo?
	ret z			;439b
	ld b,(hl)			;439c   ; La opcion elegida...
	ld (ix+000h),b		;439d   ; ...se guarda como escenario de la primera ronda
	inc hl			;43a0
	ld a,001h		;43a1   ; Y marca de "elegido"
	ld (hl),a			;43a3
	dec hl			;43a4
	ret			;43a5
pinta_el_cursor_del_menu:
	ld c,(hl)			;43a6   ; En que opcion esta el cursor
	ld b,003h		;43a7   ; Las tres opciones
	ld hl,038c5h		;43a9   ; Donde va la primera
L_43AC:
	ld a,c			;43ac   ; Es esta la del cursor?
	and a			;43ad
	ld a,043h		;43ae   ; Si: la casilla del cursor
	jr z,L_43B3		;43b0
	xor a			;43b2   ; No: casilla vacia
L_43B3:
	call 0004dh		;43b3   ; BIOS WRTVRM - Writes data in VRAM
	ld a,020h		;43b6   ; Bajar una fila
	call suma_a_a_hl		;43b8
	dec c			;43bb   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	djnz L_43AC		;43bc
	ret			;43be
L_43BF:
	ld de,043dch		;43bf   ; "LEE YOUNG", el que se maneja
	call pinta_guion		;43c2
	ld hl,0e2c0h		;43c5   ; La tira de escenarios
	ld de,043e8h		;43c8   ; Y la tabla de nombres de rival
	ld a,(0e066h)		;43cb   ; La ronda...
	call suma_a_a_hl		;43ce   ; ...dice que escenario toca
	ex de,hl			;43d1
	ld a,(de)			;43d2   ; Y el escenario, que rival
	call lee_la_entrada_de_la_tabla		;43d3
	ld hl,03885h		;43d6   ; Su nombre va en la VRAM 0x3885
	jp L_4823		;43d9   ; Se pinta sin palabra de destino delante

; ----------------------------------------------------------------------
; DATOS rotulo_de_lee_young: un guion literal: "LEE YOUNG" en la VRAM 0x3892,
;   el nombre del que se maneja; 1 guion(es), medidos con tools/formatos.py
;   0x43dc..0x43e8  (12 bytes)
DATA_rotulo_de_lee_young:
	defb 092h,038h,02ch,025h,025h,000h,039h,02fh,035h,02eh,027h,0ffh	; 43dc  .8,%%.9/5.'.

; ----------------------------------------------------------------------
; DATOS tabla_de_los_rivales: ocho punteros; cierra en 0x43F8, su primera
;   entrada. 0x4467 del cartucho la indexa con el escenario de la ronda (con
;   sus punteros recolocados)
;   0x43e8..0x43f8  (16 bytes)
DATA_tabla_de_los_rivales:
	defb 0f8h,043h,000h,044h,009h,044h,011h,044h,018h,044h,021h,044h,02ah,044h,033h,044h	; 43e8  .C.D.D.D.D!D*D3D

; ----------------------------------------------------------------------
; DATOS nombres_de_los_rivales: los ocho, cada uno cerrado con 0xFF y sin
;   direccion delante: YEN PEI, LAN FANG, PO CHIN, WEN HU, WEI CHIN, MEI LING,
;   HAN CHEN y LI JEN. Las ocho longitudes suman 66 y acaban al byte en 0x443A
;   0x43f8..0x443a  (66 bytes)
DATA_nombres_de_los_rivales:
	defb 039h,025h,02eh,020h,030h,025h,029h,0ffh	; 43f8  9%. 0%).
	defb 02ch,021h,02eh,020h,026h,021h,02eh,027h,0ffh	; 4400  ,!. &!.'.
	defb 030h,02fh,020h,023h,028h,029h,02eh,0ffh	; 4409  0/ #()..
	defb 037h,025h,02eh,020h,028h,035h,0ffh	; 4411
	defb 037h,025h,029h,020h,023h,028h,029h,02eh,0ffh	; 4418  7%) #()..
	defb 02dh,025h,029h,020h,02ch,029h,02eh,027h,0ffh	; 4421  -%) ,).'.
	defb 028h,021h,02eh,020h,023h,028h,025h,02eh,0ffh	; 442a  (!. #(%..
	defb 02ch,029h,020h,02ah,025h,02eh,0ffh	; 4433

; ======================================================================
; CODIGO 0x443a..0x44ab  (113 bytes)
; ======================================================================


pon_la_tira_de_escenarios:
	xor a			;443a   ; Escenario 0 para empezar
	ld (0e2e0h),a		;443b
	ld a,(0e002h)		;443e   ; Con dos jugadores no se toca la tira
	bit 5,a		;4441
	ret nz			;4443
	xor a			;4444
	ld hl,0e2c0h		;4445   ; Los diez escenarios...
	ld b,00ah		;4448
L_444A:
	ld (hl),a			;444a   ; ...en orden, del 0 al 9
	inc hl			;444b
	inc a			;444c
	djnz L_444A		;444d
	ret			;444f
monta_la_pantalla_de_dos_jugadores:
	ld de,044abh		;4450   ; Los patrones de la presentacion
	ld hl,02200h		;4453   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call vuelca_el_guion_en_dos_tercios		;4456
	ld de,0452ah		;4459   ; Los colores
	push de			;445c
	ld hl,00200h		;445d
	call vuelca_el_guion_en_dos_tercios		;4460
	pop de			;4463
	push de			;4464   ; Y otras dos veces mas a mano...
	ld hl,00500h		;4465
	call vuelca_el_guion_con_destino_en_hl		;4468
	pop de			;446b
	ld hl,00dc0h		;446c   ; ...en 0x0500 y 0x0DC0, que es donde caera el espejo
	call vuelca_el_guion_con_destino_en_hl		;446f
	call espeja_el_decorado		;4472   ; Espejar los patrones
	ld de,04533h		;4475   ; El decorado de la presentacion
	call guion_rle		;4478
	ld de,04593h		;447b   ; Su rotulo
	call pinta_guion		;447e
	ld bc,0070ch		;4481   ; En la fila 12, columna 7: el `ld (nn),bc` deja C -la fila- en 0xE170 y B -la columna- en 0xE171
	ld (0e170h),bc		;4484
	ld de,045b5h		;4488   ; Y la figura de 4x4
	call pinta_figura_sin_sprites		;448b   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld bc,0ba57h		;448e   ; La posicion del muneco
	ld (0e112h),bc		;4491
	ld a,001h		;4495
	ld (0e114h),a		;4497   ; Mirando a la derecha
	ld (0e118h),a		;449a
	call monta_al_jugador		;449d   ; Montarlo
	ld a,0e0h		;44a0   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld (0e080h),a		;44a2
	call sube_los_cuatro_primeros_sprites		;44a5
	jp sube_los_demas_sprites		;44a8

; ----------------------------------------------------------------------
; DATOS patrones_de_la_presentacion: un guion RLE de 152 bytes de VRAM que
;   0x4450 suelta en 0x2200, y L_48AE repite en 0x2A00; 1 guion(es), medidos
;   con tools/formatos.py
;   0x44ab..0x452a  (127 bytes)
DATA_patrones_de_la_presentacion:
	defb 003h,000h,082h,007h,00fh,003h,00ch,003h,000h,002h,0ffh,003h,000h,008h,00ch,08ah,008h,00ch,07eh,07fh,07fh,07eh,00ch,008h,00fh,007h,006h,000h,002h,0ffh,006h,000h,090h,01fh,03fh,07fh,077h,07ah,07fh,077h,038h,080h,0c0h,0e0h,060h,0e0h,0e0h,060h,0c0h,009h,000h,083h,003h,007h,007h,004h,00fh,003h,0ffh,08dh,0fch,0f9h,0b9h,07fh,01fh,0f8h,0feh,0feh,01fh,0cfh,0ceh,0cdh,01dh,004h,000h,002h,0b8h,08fh,0f8h,0f0h,00fh,007h,003h,000h,001h,007h,00fh,00fh,06eh,0eeh,0efh,01eh,0feh,003h,0ffh,085h,07dh,07ch,0fch,078h,07fh,003h,0ffh,081h,0e0h,003h,000h,084h,080h,0e0h,0f0h,0f0h,004h,01fh,089h,00fh,006h,00fh,03fh,0ffh,0f0h,0c0h,0c0h,080h,003h,000h,000h	; 44ab  ..................~..~............?.wz.w8...`..`........................................n.......}|.x..................?........

; ----------------------------------------------------------------------
; DATOS colores_de_la_presentacion: el mismo tamano en 9 bytes; va a 0x0200 y
;   0x0A00 por L_48AE, y ademas a 0x0500 y a 0x0DC0 a mano, que es lo que pide
;   el espejo de 0x59B2
;   0x452a..0x4533  (9 bytes)
DATA_colores_de_la_presentacion:
	defb 018h,0a0h,008h,0f0h,010h,0a0h,068h,080h,000h	; 452a  ......h..

; ----------------------------------------------------------------------
; DATOS guion_del_marcador_grande: un solo guion RLE, 161 casillas; lo pinta
;   0x4514 del cartucho con el destino ya en HL; 1 guion(es), medidos con
;   tools/formatos.py
;   0x4533..0x4593  (96 bytes)
DATA_guion_del_marcador_grande:
	defb 089h,038h,082h,012h,030h,00ah,000h,082h,011h,030h,00dh,000h,081h,040h,009h,041h,084h,0a0h,000h,000h,040h,009h,041h,081h,0a0h,008h,000h,098h,042h,000h,039h,025h,02eh,020h,030h,025h,029h,000h,0a2h,036h,033h,042h,02ch,025h,025h,020h,039h,010h,035h,02eh,027h,0a2h,008h,000h,08eh,042h,000h,02ch,021h,02eh,020h,026h,021h,02eh,027h,0a2h,000h,000h,044h,009h,045h,081h,0a4h,008h,000h,08bh,042h,000h,030h,02fh,020h,023h,028h,029h,02eh,000h,0bah,015h,000h,081h,044h,009h,045h,081h,0bch,000h	; 4533  .8..0....0...@.A....@.A.....B.9%. 0%)..63B,%% 9.5.'....B.,!. &!.'...D.E.....B.0/ #()......D.E...

; ----------------------------------------------------------------------
; DATOS rotulo_de_la_presentacion: un guion literal de dos tramos de 14
;   casillas, en 0x3A29 y 0x3A69; lo pinta 0x451A del cartucho; 1 guion(es),
;   medidos con tools/formatos.py
;   0x4593..0x45b5  (34 bytes)
DATA_rotulo_de_la_presentacion:
	defb 029h,03ah,033h,025h,02ch,025h,023h,034h,000h,012h,030h,02ch,021h,039h,025h,032h,0feh,069h,03ah,030h,035h,033h,028h,000h,033h,030h,021h,023h,025h,000h,02bh,025h,039h,0ffh	; 4593  ):3%,%#4..0,!9%2.i:053(.30!#%.+%9.

; ----------------------------------------------------------------------
; DATOS figura_de_la_presentacion: una figura de 4x4 que 0x4488 pinta en
;   (0xE170) = 0x070C; 1 figura(s), medida con tools/formatos.py
;   0x45b5..0x45bc  (7 bytes)
DATA_figura_de_la_presentacion:
	defb 004h,004h,000h,0fdh,046h,0cah,0c9h	; 45b5

; ======================================================================
; CODIGO 0x45bc..0x45f6  (58 bytes)
; ======================================================================


partida_nueva:		; Pone a cero 0x335 bytes de variables desde 0xE04B
	ld hl,0e04bh		;45bc   ; Desde 0xE04B...
	ld bc,00335h		;45bf   ; ...0x335 bytes...
	ld d,h			;45c2
	ld e,l			;45c3
	inc e			;45c4
	ld (hl),000h		;45c5   ; ...a cero
	ldir		;45c7
	ld hl,045f6h		;45c9   ; Los valores de partida...
	ld de,0e055h		;45cc   ; ...a 0xE055
	ld bc,00004h		;45cf
	ldir		;45d2
	ld a,001h		;45d4
	ld (0e053h),a		;45d6
	ld a,(0e410h)		;45d9
	and a			;45dc
	jr z,L_45E4		;45dd
	ld a,095h		;45df
	ld (0e055h),a		;45e1
L_45E4:
	ld a,(0e002h)		;45e4   ; La marca de escena
	and 020h		;45e7   ; Con un jugador no hay nada que copiar
	ret z			;45e9
	ld hl,0e055h		;45ea   ; Los dieciseis bytes del jugador 1...
	ld de,0e065h		;45ed   ; ...al jugador 2
	ld bc,00010h		;45f0
	ldir		;45f3
	ret			;45f5

; ----------------------------------------------------------------------
; DATOS los_valores_de_partida: cuatro bytes que 0x45C9 copia a 0xE055: las
;   tres vidas, y detras 0x00, 0x02 y 0x01
;   0x45f6..0x45fa  (4 bytes)
DATA_los_valores_de_partida:
	defb 003h,000h,002h,001h	; 45f6

; ======================================================================
; CODIGO 0x45fa..0x47bb  (449 bytes)
; ======================================================================


barre_la_pantalla_desde_la_fila_2:
	ld c,040h		;45fa   ; Desde la columna 0x40...
	ld b,016h		;45fc   ; ...y 22 filas
	jr cortina		;45fe
barre_la_pantalla_desde_la_fila_5:
	ld c,0a0h		;4600   ; Desde 0xA0 y 18 filas
	ld b,012h		;4602
	jr cortina		;4604
barre_la_pantalla_entera:
	ld c,000h		;4606   ; Desde 0 y las 24
	ld b,018h		;4608
cortina:		; Barre la pantalla fila a fila y aparca los sprites en 0x3B00
	ld hl,0e004h		;460a   ; La cuenta de la cortina
	dec (hl)			;460d
	ret m			;460e   ; Ya llego al final
	ld a,(hl)			;460f
	ld h,038h		;4610
	xor 01fh		;4612   ; Al reves: la cortina sube
	add a,c			;4614   ; Sumado el desplazamiento de la banda
	ld l,a			;4615
	xor a			;4616
	ld de,00020h		;4617   ; Bajar una fila son 32 casillas
L_461A:
	call 0004dh		;461a   ; BIOS WRTVRM - Writes data in VRAM | Casilla vacia
	add hl,de			;461d
	djnz L_461A		;461e
aparca_los_sprites:
	ld hl,03b00h		;4620   ; El primer atributo de sprite...
	ld a,0d0h		;4623   ; ...con 0xD0 en la y aparca todos los demas
	call 0004dh		;4625   ; BIOS WRTVRM - Writes data in VRAM
	xor a			;4628
	ret			;4629
suma_puntos_en_bcd:
	ld e,000h		;462a   ; DE = lo que se suma
	ld hl,0e04eh		;462c   ; Los puntos del jugador que juega
	ld c,000h		;462f
	ld a,(0e002h)		;4631   ; De quien son los puntos?
	add a,a			;4634
	ret p			;4635
	ld a,(hl)			;4636   ; Las unidades y decenas, en BCD
	add a,e			;4637
	daa			;4638
	ld (hl),a			;4639
	inc l			;463a
	ld a,(hl)			;463b   ; Las centenas, con el acarreo
	adc a,d			;463c
	daa			;463d
	ld (hl),a			;463e
	inc hl			;463f
	ld a,(hl)			;4640   ; Y los millares
	adc a,c			;4641
	daa			;4642
	ld (hl),a			;4643
	jr nc,L_4653		;4644   ; Se paso de 999999?
	ld bc,09999h		;4646   ; Entonces se clava en 999999
	ld (0e048h),bc		;4649
	ld (0e049h),bc		;464d
	jr pinta_los_puntos		;4651
L_4653:
	ex de,hl			;4653
	ld hl,0e057h		;4654   ; El proximo premio
	cp (hl)			;4657   ; Todavia no llega
	jr c,L_4675		;4658
	ld a,(hl)			;465a
	add a,005h		;465b   ; Subir el liston cinco mil...
	daa			;465d
	jr nc,L_4662		;465e
	ld a,0ffh		;4660   ; ...hasta que no cabe mas
L_4662:
	ld (hl),a			;4662
	push de			;4663
	ld hl,0e055h		;4664   ; Una vida de regalo
	ld a,(hl)			;4667
	add a,001h		;4668
	daa			;466a
	ld (hl),a			;466b
	ld a,010h		;466c   ; Y la musica del premio
	call 0c829h		;466e   ; DISCO: al gancho (suena) en vez de `call pide_pieza_si_la_escena_lo_permite`
	call pinta_las_vidas		;4671   ; Repintar las vidas
	pop de			;4674
L_4675:
	ld b,003h		;4675   ; Comparar tres bytes
	ld hl,0e04ah		;4677   ; La mejor marca
	ex de,hl			;467a
	ld c,l			;467b
L_467C:
	ld a,(de)			;467c   ; Byte a byte, del mas alto al mas bajo
	sub (hl)			;467d
	jr c,L_4686		;467e   ; Si es menor, no hay marca nueva
	jr nz,pinta_los_puntos		;4680   ; Si es mayor, ya esta
	dec l			;4682
	dec e			;4683
	djnz L_467C		;4684
L_4686:
	ld l,c			;4686
	ld bc,00003h		;4687   ; Marca nueva: copiar los tres bytes
	ld e,04ah		;468a
	lddr		;468c
	jr pinta_los_puntos		;468e
pinta_el_marcador:
	ld de,0496bh		;4690   ; El armazon del marcador
	call pinta_guion		;4693   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(0e002h)		;4696   ; Con dos jugadores...
	bit 5,a		;4699
	jr z,L_46AF		;469b
	ld hl,03816h		;469d   ; ...ademas el rotulo del segundo
	ld de,04999h		;46a0
	call byte_del_guion		;46a3   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld hl,03836h		;46a6   ; Y limpiar cinco casillas
	ld c,005h		;46a9
	xor a			;46ab
	call rellena_c_bytes_con_filvrm		;46ac
L_46AF:
	call pinta_el_nivel		;46af   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Pintar el nivel
	ld a,(0e002h)		;46b2   ; Con un jugador...
	bit 5,a		;46b5
	jr nz,pinta_los_puntos		;46b7
	call pinta_las_vidas		;46b9   ; ...pintar tambien las vidas
pinta_los_puntos:		; Los cuatro marcadores, cada uno con su direccion de VRAM
	ld de,0e04ah		;46bc   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Los puntos del jugador 1...
	ld hl,0382dh		;46bf   ; ...en la VRAM 0x382D
	call escribe_tres_bytes_de_bcd		;46c2
	ld hl,03823h		;46c5   ; Los del 2, en 0x3823
	ld de,0e050h		;46c8
escribe_tres_bytes_de_bcd:
	ld b,003h		;46cb   ; Tres bytes de BCD
	jr L_46E1		;46cd
pinta_el_nivel:
	ld hl,0381ch		;46cf   ; El nivel va en 0x381C
escribe_el_nivel_donde_diga_hl:
	ld de,0e053h		;46d2   ; Un solo byte
	ld b,001h		;46d5
	jr L_46E1		;46d7
pinta_las_vidas:
	ld hl,0383bh		;46d9   ; Las vidas, en 0x383B
	ld de,0e055h		;46dc
	ld b,001h		;46df
L_46E1:
	call abre_para_escribir		;46e1   ; Preparar el puerto de la VDP
	ld c,000h		;46e4   ; C = 0: de momento se comen los ceros
escribe_en_bcd:		; Nibble alto y bajo por separado, +0x10 para caer en los digitos de la fuente; el `ld c,0xFF` come los ceros a la izquierda y el ultimo byte se pinta entero (0x46F1)
	ld a,(de)			;46e6   ; El byte de BCD
	rra			;46e7   ; El nibble alto...
	rra			;46e8
	rra			;46e9
	rra			;46ea
	and 00fh		;46eb
	jr z,L_46F1		;46ed   ; ...si no es cero, ya no se come ninguno mas
	ld c,0ffh		;46ef
L_46F1:
	dec b			;46f1   ; El ultimo digito se pinta siempre
	jr nz,L_46F6		;46f2
	ld c,0ffh		;46f4
L_46F6:
	inc b			;46f6
	add a,010h		;46f7   ; Los digitos empiezan en la casilla 0x10
	and c			;46f9   ; Con C = 0 sale una casilla vacia
	exx			;46fa
	out (c),a		;46fb   ; Directo al puerto de datos
	exx			;46fd
	ld a,(de)			;46fe   ; Y ahora el nibble bajo
	and 00fh		;46ff
	jr z,L_4705		;4701
	ld c,0ffh		;4703
L_4705:
	add a,010h		;4705
	and c			;4707
	exx			;4708
	out (c),a		;4709
	exx			;470b
	dec de			;470c   ; Los bytes van del mas alto al mas bajo
	djnz escribe_en_bcd		;470d
	ret			;470f
L_4710:
	ret			;4710
L_4711:
	ld c,(hl)			;4711   ; Un byte de aqui...
	ld a,(de)			;4712
	ld (hl),a			;4713   ; ...por otro de alli
	ld a,c			;4714
	ld (de),a			;4715
	inc hl			;4716
	inc de			;4717
	djnz L_4711		;4718
	ret			;471a
copia_los_atributos_del_muneco:
	ld a,(0e107h)		;471b   ; Que modo de juego es
	and 003h		;471e
	dec a			;4720
	ret z			;4721
	ld hl,0e1e0h		;4722   ; Copiar el atributo del muneco
	ld de,0e080h		;4725
	ld bc,00010h		;4728
	ldir		;472b
	ld hl,0e1e4h		;472d   ; Y los tres que le siguen
	ld de,0e084h		;4730
	call copia_el_sprite_si_no_esta_aparcado		;4733
	ld hl,0e1e8h		;4736
	ld de,0e088h		;4739
	call copia_el_sprite_si_no_esta_aparcado		;473c
	ld hl,0e1ech		;473f
	ld de,0e08ch		;4742
copia_el_sprite_si_no_esta_aparcado:
	ld a,(hl)			;4745   ; Este sprite esta aparcado?
	cp 0e0h		;4746
	ret z			;4748
	ld a,(0e1e0h)		;4749   ; La y del muneco...
	sub (hl)			;474c   ; ...menos la de este
	jr nc,L_4751		;474d
	neg		;474f
L_4751:
	cp 010h		;4751   ; A mas de 16 no se solapan
	ret nc			;4753
	ld a,(0e003h)		;4754   ; Un cuadro si y otro no...
	rra			;4757
	ld a,0e0h		;4758   ; ...se aparca, para que parpadee
	jr c,L_475E		;475a
	ld (de),a			;475c
	ret			;475d
L_475E:
	ld (0e080h),a		;475e
	ret			;4761
sube_los_cuatro_primeros_sprites:
	call aparca_los_sprites_si_el_jugador_no_esta		;4762
	ld hl,03b00h		;4765
	ld de,0e080h		;4768
	ld c,010h		;476b
	jr L_477A		;476d
sube_los_demas_sprites:
	call aparca_los_sprites_si_el_jugador_no_esta		;476f
	ld hl,03b10h		;4772
	ld de,0e090h		;4775
	ld c,070h		;4778
L_477A:
	jp vuelca_c_bytes_con_ldirvm		;477a
aparca_los_sprites_si_el_jugador_no_esta:
	ld a,(0e10bh)		;477d   ; El jugador esta a lo suyo?
	cp 002h		;4780
	ret c			;4782
	ld hl,0e080h		;4783   ; Los 0x1C atributos...
	ld de,0e081h		;4786
	ld (hl),0e0h		;4789   ; ...con 0xE0 en la y: aparcados
	ld bc,0001bh		;478b
	ldir		;478e
	ret			;4790
lee_la_entrada_de_la_tabla:
	add a,a			;4791   ; Dos bytes por entrada
	call suma_a_a_hl		;4792   ; Avanzar hasta la que toca
	ld e,(hl)			;4795   ; Y devolverla en DE
	inc hl			;4796
	ld d,(hl)			;4797
	ret			;4798
pinta_los_contadores_de_vidas:
	ld a,(0e002h)		;4799   ; La marca de escena
	bit 5,a		;479c   ; Con un jugador no hay segundo contador
	ret z			;479e
	ld hl,03855h		;479f   ; El contador del jugador 2...
	ld de,0e065h		;47a2   ; ...con sus vidas
	call pinta_un_contador_de_vidas		;47a5
	ld hl,0384ah		;47a8   ; Y el del 1
	ld de,0e055h		;47ab
pinta_un_contador_de_vidas:
	ld a,(de)			;47ae   ; Las vidas
	ld de,047bbh		;47af   ; Las dos casillas
	dec a			;47b2   ; Le queda mas de una?
	dec a			;47b3
	jr nz,L_47B7		;47b4
	inc de			;47b6   ; Si: la otra casilla
L_47B7:
	ld a,(de)			;47b7   ; La que salga
	jp 0004dh		;47b8   ; BIOS WRTVRM - Writes data in VRAM | Y a la VRAM

; ----------------------------------------------------------------------
; DATOS casillas_del_contador_de_vidas: dos: 0x3F si (0xE055) no ha llegado a
;   dos y 0x3E si si; 0x47AF elige una y la escribe con WRTVRM
;   0x47bb..0x47bd  (2 bytes)
DATA_casillas_del_contador_de_vidas:
	defb 03fh,03eh	; 47bb

; ======================================================================
; CODIGO 0x47bd..0x48c8  (267 bytes)
; ======================================================================


limpia_la_pantalla:
	call aparca_los_sprites		;47bd
	ld hl,03800h		;47c0
	ld bc,00300h		;47c3
	xor a			;47c6
	jp 00056h		;47c7   ; BIOS FILVRM - Fills VRAM with value
abre_para_escribir:
	ex af,af'			;47ca
	call 00053h		;47cb   ; BIOS SETWRT - Enables VDP to write
	exx			;47ce
	ld a,(00007h)		;47cf
	ld c,a			;47d2
	exx			;47d3
	ex af,af'			;47d4
	ret			;47d5
L_47D6:
	call 00050h		;47d6   ; BIOS SETRD - Enables VDP to read
	exx			;47d9
	ld a,(00006h)		;47da
	ld c,a			;47dd
	exx			;47de
	ret			;47df
vuelca_c_bytes_con_ldirvm:
	ld b,000h		;47e0
vuelca_con_ldirvm:
	ex de,hl			;47e2
	jp 0005ch		;47e3   ; BIOS LDIRVM - Block transfers to VRAM from memory
rellena_c_bytes_con_filvrm:
	ld b,000h		;47e6
	jp 00056h		;47e8   ; BIOS FILVRM - Fills VRAM with value
L_47EB:
	exx			;47eb
	ld b,003h		;47ec
L_47EE:
	exx			;47ee   ; Guardar la cuenta
	push bc			;47ef
	push de			;47f0
	call vuelca_con_ldirvm		;47f1   ; Volcar
	ld de,00800h		;47f4   ; Y subir un tercio
	add hl,de			;47f7
	pop de			;47f8
	pop bc			;47f9
	exx			;47fa
	djnz L_47EE		;47fb   ; Los tres
	ret			;47fd
rellena_los_tres_bancos:
	ld d,003h		;47fe
L_4800:
	push bc			;4800
	push de			;4801
	call 00056h		;4802   ; BIOS FILVRM - Fills VRAM with value
	ld de,00800h		;4805
	add hl,de			;4808
	pop de			;4809
	pop bc			;480a
	dec d			;480b
	jr nz,L_4800		;480c
	ret			;480e
vuelca_el_guion_en_dos_tercios:
	ld b,002h		;480f   ; Dos veces: los dos primeros tercios
	jr L_4815		;4811
vuelca_el_guion_en_los_tres_tercios:
	ld b,003h		;4813   ; Tres veces: la pantalla entera
L_4815:
	push bc			;4815
	push de			;4816
	call vuelca_el_guion_con_destino_en_hl		;4817   ; Volcar el guion
	ld de,00800h		;481a   ; Y subir un tercio en la VRAM
	add hl,de			;481d
	pop de			;481e
	pop bc			;481f
	djnz L_4815		;4820
	ret			;4822
L_4823:
	ld c,0ffh		;4823   ; Sin borrar, y SIN leer la palabra de destino
	jr byte_del_guion		;4825
pinta_guion:
	ld c,0ffh		;4827   ; C = 0xFF: pintar de verdad
guion_literal:
	ex de,hl			;4829
	ld e,(hl)			;482a   ; La palabra de delante es el destino en la VRAM
	inc hl			;482b
	ld d,(hl)			;482c
	ex de,hl			;482d
	inc de			;482e   ; Y detras van las casillas
byte_del_guion:
	ld a,(de)			;482f   ; Una casilla
	inc de			;4830
	ld b,a			;4831
	inc b			;4832   ; 0xFF cierra el guion
	ret z			;4833
	inc b			;4834
	jr z,guion_literal		;4835   ; 0xFE abre otro tramo, con su destino delante
	and c			;4837   ; Con C = 0 sale un cero: eso es borrar
	call 0004dh		;4838   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;483b
	jr byte_del_guion		;483c
borra_guion:
	ld c,000h		;483e   ; C = 0: todo lo que se escriba sale vacio
	jr guion_literal		;4840
guion_rle:
	ex de,hl			;4842
	ld e,(hl)			;4843   ; El destino, metido en el propio guion
	inc hl			;4844
	ld d,(hl)			;4845
	ex de,hl			;4846
	inc de			;4847
vuelca_el_guion_con_destino_en_hl:
	call abre_para_escribir		;4848   ; Aqui el destino ya viene en HL
orden_del_rle:
	ld a,(de)			;484b   ; Una orden
	and a			;484c
	ret z			;484d   ; 0x00 cierra el guion
	inc de			;484e
	ld b,a			;484f
	and 07fh		;4850   ; Quitarle el bit alto...
	cp b			;4852   ; ...y si no cambia, es una repeticion
	jr z,repite_un_byte		;4853
	and a			;4855
	jr z,guion_rle		;4856   ; El 0x80 pelado abre otro tramo, con otro destino
	ld b,a			;4858   ; Si no, son B bytes seguidos
L_4859:
	ld a,(de)			;4859   ; Uno a uno...
	inc de			;485a
	exx			;485b
	out (c),a		;485c   ; ...directos al puerto de datos
	exx			;485e
	djnz L_4859		;485f
	jr orden_del_rle		;4861
repite_un_byte:
	ld a,(de)			;4863   ; El byte que se repite
	inc de			;4864
L_4865:
	exx			;4865
	out (c),a		;4866   ; B veces al puerto
	exx			;4868
	djnz L_4865		;4869
	jr orden_del_rle		;486b
espeja_sprites:
	call espeja_un_sprite		;486d   ; Espejar un sprite
	ld a,020h		;4870   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Y saltar al siguiente, 32 bytes mas alla
	call suma_a_a_de		;4872
	dec c			;4875   ; Hasta agotar C
	jr nz,espeja_sprites		;4876
	ret			;4878
espeja_un_sprite:
	push de			;4879
L_487A:
	ld b,010h		;487a   ; Media pareja: 16 filas
L_487C:
	call 0004ah		;487c   ; BIOS RDVRM - Reads the content of VRAM | Leer la fila de la izquierda
	call vuelve_los_bits		;487f   ; Darle la vuelta a los ocho bits
	ex de,hl			;4882
	call 0004dh		;4883   ; BIOS WRTVRM - Writes data in VRAM | Y escribirla a la derecha
	ex de,hl			;4886
	inc e			;4887
	inc hl			;4888
	djnz L_487C		;4889
	ld a,e			;488b   ; Volver 32 bytes atras
	sub 020h		;488c
	ld e,a			;488e
	bit 4,e		;488f   ; Si no se ha cruzado el limite, la otra mitad
	jr z,L_487A		;4891
	pop de			;4893
	ret			;4894
vuelve_los_bits:
	push bc			;4895
	ld c,a			;4896   ; El byte a dar la vuelta
	ld b,008h		;4897   ; Ocho bits
L_4899:
	rr c		;4899   ; Sale por abajo...
	rla			;489b   ; ...y entra por arriba
	djnz L_4899		;489c
	pop bc			;489e
	ret			;489f
arranca_la_pantalla:
	ld a,0b8h		;48a0   ; El mezclador del PSG
	call escribe_el_mezclador		;48a2
	ld a,025h		;48a5   ; DISCO: 8 bytes distintos del cartucho, con bytes de mas o de menos (tras arranca_la_pantalla) | Un pitido
	call L_4027		;48a7
	call 0c8d8h		;48aa
	xor a			;48ad   ; Y toda la VRAM...
	ld h,a			;48ae
	ld l,a			;48af
	ld bc,04000h		;48b0   ; ...los 16 KB...
	call 00056h		;48b3   ; BIOS FILVRM - Fills VRAM with value
	ret			;48b6   ; DISCO: al gancho en vez de el cartucho
pon_los_registros_del_vdp:
	ld hl,048c8h		;48b7   ; La tabla de ocho registros
	ld d,008h		;48ba   ; Del 0 al 7
	ld c,000h		;48bc
L_48BE:
	ld b,(hl)			;48be   ; El valor
	call 00047h		;48bf   ; BIOS WRTVDP - Writes data in the VDP-register | Al registro C
	inc hl			;48c2
	inc c			;48c3
	dec d			;48c4
	jr nz,L_48BE		;48c5
	ret			;48c7

; ----------------------------------------------------------------------
; DATOS registros_del_vdp: los ocho bytes de los registros 0 a 7, en orden
;   0x48c8..0x48d0  (8 bytes)
DATA_registros_del_vdp:
	defb 002h,0e2h,00eh,07fh,007h,076h,003h,0e4h	; 48c8  .....v..

; ======================================================================
; CODIGO 0x48d0..0x495a  (138 bytes)
; ======================================================================


pon_el_color_del_borde:
	ld c,007h		;48d0   ; El registro 7, el del borde
	jp L_402D		;48d2   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
lee_los_mandos:
	call lee_el_mando_y_las_teclas_del_2		;48d5   ; Leer el teclado
	call lee_mando_y_teclado		;48d8   ; El mando y las teclas
	ld d,a			;48db
	call lee_las_filas_7_y_8_del_teclado		;48dc   ; El segundo mando
	or d			;48df
mete_estos_mandos:
	ld hl,0e009h		;48e0   ; Donde se guarda lo pulsado
guarda_lo_pulsado_y_lo_recien_pulsado:
	ld c,(hl)			;48e3   ; Lo que habia
	ld (hl),a			;48e4   ; Guardar lo de ahora
	xor c			;48e5   ; Lo que ha cambiado...
	and (hl)			;48e6   ; ...y ademas esta pulsado: eso es "recien pulsado"
	dec hl			;48e7
	ld (hl),a			;48e8   ; Un byte antes queda lo recien pulsado
	ret			;48e9
lee_mando_y_teclado:
	ld e,08fh		;48ea   ; E = 0x8F: el mando 1
lee_un_mando_del_psg:
	ld a,00fh		;48ec   ; El registro 15 del PSG...
	call 00093h		;48ee   ; BIOS WRTPSG - Writes data to PSG-register | ...elige que mando se lee
	ld a,00eh		;48f1   ; Y el 14 trae el estado
	di			;48f3
	call 00096h		;48f4   ; BIOS RDPSG - Reads value from PSG-register
	ei			;48f7
	cpl			;48f8   ; Los bits vienen al reves
	and 03fh		;48f9
	ret			;48fb
lee_las_filas_7_y_8_del_teclado:
	ld a,007h		;48fc   ; La fila 7 del teclado
	call 00141h		;48fe   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	cpl			;4901   ; Los bits vienen al reves
	rrca			;4902
	and 020h		;4903   ; Quedarse con el que interesa
	ld e,a			;4905
	ld a,008h		;4906   ; Y ahora la fila 8
	call 00141h		;4908   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	cpl			;490b
	rrca			;490c
	rrca			;490d
	ld b,a			;490e
	and 004h		;490f
	or e			;4911
	ld c,a			;4912
	ld a,b			;4913
	rrca			;4914
	rrca			;4915
	ld b,a			;4916
	and 018h		;4917
	or c			;4919
	ld c,a			;491a
	ld a,b			;491b
	rrca			;491c
	and 003h		;491d
	or c			;491f
	ret			;4920
lee_el_mando_y_las_teclas_del_2:
	ld e,0cfh		;4921   ; E = 0xCF: el mando 2
	call lee_un_mando_del_psg		;4923   ; Leerlo
	ld d,a			;4926   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call lee_las_teclas_del_segundo_jugador		;4927   ; Y las teclas del segundo
	or d			;492a
	ld hl,0e052h		;492b   ; Todo junto en (0xE052)
	jr guarda_lo_pulsado_y_lo_recien_pulsado		;492e
lee_las_teclas_del_segundo_jugador:
	ld a,006h		;4930   ; La fila 6
	call 00141h		;4932   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	ld b,a			;4935
	ld a,003h		;4936
	call 00141h		;4938   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	ld l,a			;493b
	rra			;493c
	rra			;493d
	push af			;493e
	push hl			;493f
	rra			;4940
	rra			;4941
	rl b		;4942
	ld a,005h		;4944
	call 00141h		;4946   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	rra			;4949
	rl b		;494a
	pop hl			;494c
	ld a,l			;494d
	rra			;494e
	rl b		;494f
	pop af			;4951
	rra			;4952
	rl b		;4953
	ld a,b			;4955
	cpl			;4956
	and 01fh		;4957
	ret			;4959

; ----------------------------------------------------------------------
; DATOS marco_y_rotulo_software: guion RLE de dos tramos: doce casillas 0x5A
;   de marco en 0x394A y "SOFTWARE" en 0x396C
;   0x495a..0x496b  (17 bytes)
DATA_marco_y_rotulo_software:
	defb 04ah,039h,00ch,05ah,080h,06ch,039h,088h,033h,02fh,026h,034h,037h,021h,032h,025h,000h	; 495a  J9.Z.l9.3/&47!2%.

; ----------------------------------------------------------------------
; DATOS rotulos_del_marcador: cuatro tramos: "HI SCORE", "REST", "STAGE" y
;   "SCORE"
;   0x496b..0x498f  (36 bytes)
DATA_rotulos_del_marcador:
	defb 00ch,038h,028h,029h,020h,033h,023h,02fh,032h,025h,0feh,036h,038h,032h,025h,033h,034h,020h,0feh,016h,038h,033h,034h,021h,027h,025h,020h,0feh,004h,038h,033h,023h,02fh,032h,025h,0ffh	; 496b  .8() 3#/2%.682%34 ..834!'% ..83#/2%.

; ----------------------------------------------------------------------
; DATOS rotulo_stage: la palabra STAGE en 0x38EC, fila 7
;   0x498f..0x4997  (8 bytes)
DATA_rotulo_stage:
	defb 0ech,038h,033h,034h,021h,027h,025h,0ffh	; 498f  .834!'%.

; ----------------------------------------------------------------------
; DATOS rotulo_round: ROUND en la misma casilla que STAGE: el mismo sitio,
;   otra palabra
;   0x4997..0x499f  (8 bytes)
DATA_rotulo_round:
	defb 0ech,038h,032h,02fh,035h,02eh,024h,0ffh	; 4997  .82/5.$.

; ----------------------------------------------------------------------
; DATOS rotulos_del_titulo: "(c)KONAMI 1985", "PLAY SELECT" y "1PLAYER"; el
;   ano del cartucho lo dice el propio rotulo
;   0x499f..0x49c6  (39 bytes)
DATA_rotulos_del_titulo:
	defb 08ah,039h,01ah,02bh,02fh,02eh,021h,02dh,029h,000h,011h,019h,018h,015h,0feh,0ebh,039h,030h,02ch,021h,039h,000h,033h,025h,02ch,025h,023h,034h,0feh,04dh,03ah,011h,030h,02ch,021h,039h,025h,032h,0ffh	; 499f  .9.+/.!-).......90,!9.3%,%#4.M:.0,!9%2.

; ----------------------------------------------------------------------
; DATOS rotulo_dos_jugadores: "2PLAYERS", debajo del anterior
;   0x49c6..0x49d1  (11 bytes)
DATA_rotulo_dos_jugadores:
	defb 08dh,03ah,012h,030h,02ch,021h,039h,025h,032h,033h,0ffh	; 49c6  .:.0,!9%23.

; ----------------------------------------------------------------------
; DATOS guion_vacio: tres bytes: una direccion de VRAM y el 0xFF; no escribe
;   nada
;   0x49d1..0x49d4  (3 bytes)
DATA_guion_vacio:
	defb 01bh,01ch,0ffh	; 49d1

; ----------------------------------------------------------------------
; DATOS rotulo_game_over: "GAME  OVER", con los dos espacios
;   0x49d4..0x49e1  (13 bytes)
DATA_rotulo_game_over:
	defb 0ebh,038h,027h,021h,02dh,025h,000h,000h,02fh,036h,025h,032h,0ffh	; 49d4  .8'!-%../6%2.

; ----------------------------------------------------------------------
; DATOS rotulo_gana_el_jugador: "PLAYER 1  WIN!"; el 1 se sobrescribe con el
;   numero del que gana
;   0x49e1..0x49f2  (17 bytes)
DATA_rotulo_gana_el_jugador:
	defb 0e9h,038h,030h,02ch,021h,039h,025h,032h,000h,011h,000h,000h,037h,029h,02eh,03bh,0ffh	; 49e1  .80,!9%2....7)...

; ======================================================================
; CODIGO 0x49f2..0x4a2a  (56 bytes)
; ======================================================================


monta_la_fuente:
	call limpia_la_fuente		;49f2   ; Limpiar la fuente
	ld de,04a2ah		;49f5   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Los patrones de la fuente...
	ld hl,02080h		;49f8   ; ...a 0x2080, y L_48B2 los repite en los tres tercios
	call vuelca_el_guion_en_los_tres_tercios		;49fb
	ld a,0f0h		;49fe   ; Color 0xF0
	ld hl,00080h		;4a00   ; Desde 0x0080...
	ld bc,00160h		;4a03   ; ...0x160 bytes
	jp rellena_los_tres_bancos		;4a06
limpia_la_fuente:
	ld hl,02000h		;4a09   ; El primer patron
	ld bc,00080h		;4a0c   ; 0x80 bytes
	xor a			;4a0f
	call rellena_los_tres_bancos		;4a10   ; A cero
	ld hl,00000h		;4a13   ; La casilla 0
	ld de,00008h		;4a16   ; Ocho bytes por casilla
	ld b,010h		;4a19   ; Dieciseis casillas
L_4A1B:
	push bc			;4a1b
	ld bc,00008h		;4a1c   ; Ocho bytes
	push hl			;4a1f
	call rellena_los_tres_bancos		;4a20   ; Cada una de un color
	pop hl			;4a23
	add hl,de			;4a24   ; La casilla siguiente
	inc a			;4a25   ; Y el color siguiente
	pop bc			;4a26
	djnz L_4A1B		;4a27
	ret			;4a29

; ----------------------------------------------------------------------
; DATOS patrones_de_la_fuente: un guion RLE de 313 B que `monta_la_fuente`
;   (0x4A90 del cartucho) vuelca en 0x2080, o sea en la tabla de PATRONES: en
;   este cartucho los bancos van al reves; 1 guion(es), medidos con
;   tools/formatos.py
;   0x4a2a..0x4b63  (313 bytes)
DATA_patrones_de_la_fuente:
	defb 08ah,01ch,022h,063h,063h,063h,022h,01ch,000h,018h,038h,004h,018h,0c2h,07eh,000h,03eh,063h,003h,00eh,03ch,070h,07fh,000h,03eh,063h,003h,00eh,003h,063h,03eh,000h,00eh,01eh,036h,066h,066h,07fh,006h,000h,07fh,060h,07eh,063h,003h,063h,03eh,000h,03eh,063h,060h,07eh,063h,063h,03eh,000h,07fh,063h,006h,00ch,018h,018h,018h,000h,03eh,063h,063h,03eh,063h,063h,03eh,000h,03eh,063h,063h,03fh,003h,063h,03eh,000h,08bh,03ch,042h,099h,0a1h,0a1h,099h,042h,03ch,000h,00fh,01fh,004h,0ffh,089h,00fh,000h,000h,0feh,0e0h,0e0h,0c0h,0c0h,080h,018h,000h,003h,000h,001h,07eh,004h,000h,0c1h,01ch,036h,063h,063h,07fh,063h,063h,000h,07eh,063h,063h,07eh,063h,063h,07eh,000h,03eh,063h,060h,060h,060h,063h,03eh,000h,07ch,066h,063h,063h,063h,066h,07ch,000h,07fh,060h,060h,07eh,060h,060h,07fh,000h,07fh,060h,060h,07eh,060h,060h,060h,000h,03eh,063h,060h,067h,063h,063h,03fh,000h,063h,063h,063h,07fh,063h,063h,063h,000h,03ch,005h,018h,083h,03ch,000h,01fh,004h,006h,08bh,066h,03ch,000h,063h,066h,06ch,078h,07ch,06eh,067h,000h,006h,060h,093h,07fh,000h,063h,077h,07fh,07fh,06bh,063h,063h,000h,063h,073h,07bh,07fh,06fh,067h,063h,000h,03eh,005h,063h,0a3h,03eh,000h,07eh,063h,063h,063h,07eh,060h,060h,000h,03eh,063h,063h,063h,06fh,066h,03dh,000h,07eh,063h,063h,062h,07ch,066h,063h,000h,03eh,063h,060h,03eh,003h,063h,03eh,000h,07eh,006h,018h,001h,000h,006h,063h,082h,03eh,000h,004h,063h,0a4h,036h,01ch,008h,000h,063h,063h,06bh,06bh,07fh,077h,022h,000h,063h,076h,03ch,01ch,01eh,037h,063h,000h,066h,066h,07eh,03ch,018h,018h,018h,000h,07fh,007h,00eh,01ch,038h,070h,07fh,000h,005h,018h,083h,000h,018h,000h,000h	; 4a2a  .."ccc"...8...~.>c..<p..>c...c>...6ff....`~c.c>.>c`~cc>..c......>cc>cc>.>cc?.c>..<B....B<....................~....6cc.cc.~cc~cc~.>c```c>.|fcccf|..``~``...``~```.>c`gcc?.ccc.ccc.<...<.....f<.cflx|ng..`...cw..kcc.cs{.ogc.>.c.>.~ccc~``.>cccof=.~ccb|fc.>c`>.c>.~.....c.>..c.6...cckk.w".cv<..7c.ff~<........8p.........

; ======================================================================
; CODIGO 0x4b63..0x4bb7  (84 bytes)
; ======================================================================


arranca_la_presentacion:
	ld a,00eh		;4b63
	ld (0e00ah),a		;4b65
	ld hl,03aaah		;4b68
	ld (0e00eh),hl		;4b6b
	jp L_402A		;4b6e   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
monta_el_cartel:
	ld de,04bb7h		;4b71   ; Los patrones del cartel...
	ld hl,02200h		;4b74   ; ...a 0x2200, repetidos en los tres tercios
	call vuelca_el_guion_en_los_tres_tercios		;4b77
	ld hl,00200h		;4b7a   ; Y su color, desde 0x0200
	ld bc,000d8h		;4b7d
	ld a,0f0h		;4b80
	jp rellena_los_tres_bancos		;4b82
baja_un_paso:
	ld hl,(0e00eh)		;4b85   ; Por donde va el rotulo
	ld de,0ffe0h		;4b88   ; Menos 0x20: baja una fila
	add hl,de			;4b8b
	ld (0e00eh),hl		;4b8c
	ld a,040h		;4b8f   ; La casilla del rotulo
	ld b,003h		;4b91   ; Tres seguidas
	call escribe_seguidas_subiendo		;4b93
	ld bc,00b0ch		;4b96   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Y luego doce
	call escribe_seguidas_subiendo		;4b99
	ld b,c			;4b9c
	call escribe_seguidas_subiendo		;4b9d
	xor a			;4ba0
	call 00056h		;4ba1   ; BIOS FILVRM - Fills VRAM with value
	ld hl,0e00ah		;4ba4
	dec (hl)			;4ba7
	ret			;4ba8
escribe_seguidas_subiendo:
	push hl			;4ba9
L_4BAA:
	call 0004dh		;4baa   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;4bad
	inc a			;4bae
	djnz L_4BAA		;4baf
	pop de			;4bb1
	ld hl,00020h		;4bb2
	add hl,de			;4bb5
	ret			;4bb6

; ----------------------------------------------------------------------
; DATOS guion_del_cartel: un guion RLE; lo pinta `monta_el_cartel` (0x4C0C del
;   cartucho); 1 guion(es), medidos con tools/formatos.py
;   0x4bb7..0x4c4e  (151 bytes)
DATA_guion_del_cartel:
	defb 00fh,000h,001h,001h,006h,000h,082h,0ffh,0feh,008h,00fh,084h,0c3h,0c7h,0cfh,0dfh,003h,0ffh,089h,0feh,0fch,0f8h,0f0h,0e0h,0c0h,080h,007h,007h,005h,000h,083h,003h,0cfh,0dfh,005h,000h,083h,0e1h,0f9h,07dh,005h,000h,083h,0efh,0ffh,0f7h,005h,000h,083h,007h,08fh,09eh,005h,000h,083h,0f0h,0f8h,078h,005h,000h,083h,0f7h,0ffh,0fbh,005h,000h,08bh,08fh,0dfh,0f7h,00ch,01eh,01eh,00ch,000h,01eh,09eh,09eh,008h,00fh,090h,0ffh,0ffh,0dfh,0cfh,0c7h,0c3h,0c1h,0c0h,007h,087h,0c7h,0efh,0ffh,0ffh,0ffh,0fch,004h,0deh,084h,09eh,09fh,00fh,003h,005h,03dh,083h,07dh,0f9h,0e1h,008h,0e3h,090h,0dch,0c0h,0c7h,0deh,0dch,0deh,0cfh,0c3h,03ch,07ch,0fch,03ch,03ch,07ch,0fch,0deh,008h,0f1h,008h,0e3h,008h,0deh,088h,038h,044h,0bah,0aah,0b2h,0aah,044h,038h,003h,000h,001h,0ffh,004h,000h,000h	; 4bb7  .......................................}.................x...............................................=.}.............<|.<<|.........8D....D8.......

; ======================================================================
; CODIGO 0x4c4e..0x4ca8  (90 bytes)
; ======================================================================


monta_el_titulo:
	ld b,0e0h		;4c4e   ; El borde, negro
	call pon_el_color_del_borde		;4c50
	call limpia_la_pantalla		;4c53   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Limpiar la pantalla
	call monta_la_fuente		;4c56   ; Y subir la fuente
	ld de,04ca8h		;4c59   ; Los patrones del logotipo...
	ld hl,02400h		;4c5c   ; ...a 0x2400, y L_48AE los repite en 0x2C00
	call vuelca_el_guion_en_dos_tercios		;4c5f
	ld de,04eb3h		;4c62   ; Y su color, a 0x0400 y 0x0C00
	ld hl,00400h		;4c65
	jp vuelca_el_guion_en_dos_tercios		;4c68
monta_la_pantalla_del_titulo:
	call monta_el_titulo		;4c6b   ; Montar el titulo
	ld bc,00704h		;4c6e   ; Fila 4, columna 7: C va a 0xE170 -la fila- y B a 0xE171 -la columna-, y 0x6660 baja una menos, asi que aterriza en la fila 3
	ld (0e170h),bc		;4c71
	ld de,04ec4h		;4c75   ; La figura del logotipo
	call pinta_figura_sin_sprites		;4c78   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld de,0499fh		;4c7b   ; Y los dos rotulos de debajo
	call pinta_guion		;4c7e
	jp pinta_guion		;4c81
L_4C84:
	ld hl,0e004h		;4c84
	bit 3,(hl)		;4c87
	ld c,0ffh		;4c89
	jr nz,L_4C8E		;4c8b
	inc c			;4c8d
L_4C8E:
	ld hl,03a4ah		;4c8e   ; La casilla del cursor de un jugador...
	ld de,03a8ah		;4c91   ; ...y la de dos
	ld a,(0e047h)		;4c94   ; Cual esta elegido
	or a			;4c97
	jr z,L_4C9B		;4c98
	ex de,hl			;4c9a   ; Cambiarlas si toca
L_4C9B:
	push de			;4c9b
	call pinta_el_cursor_donde_diga_hl		;4c9c   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	pop hl			;4c9f
	ld c,000h		;4ca0
pinta_el_cursor_donde_diga_hl:
	ld de,049d1h		;4ca2
	jp byte_del_guion		;4ca5

; ----------------------------------------------------------------------
; DATOS patrones_del_logotipo: un guion RLE de 544 bytes de VRAM -68
;   patrones-; 0x4CF4 del cartucho lo suelta en 0x2400 y L_48AE lo repite en
;   0x2C00; 1 guion(es), medidos con tools/formatos.py
;   0x4ca8..0x4eb3  (523 bytes)
DATA_patrones_del_logotipo:
	defb 098h,000h,048h,0c9h,0d8h,071h,033h,066h,0c4h,000h,080h,080h,010h,028h,070h,040h,030h,000h,008h,01ch,034h,024h,0fdh,049h,049h,003h,000h,0a2h,080h,0e1h,081h,003h,002h,000h,049h,0dbh,0b2h,0e6h,0c4h,066h,023h,000h,022h,026h,066h,06eh,0cbh,0dbh,091h,000h,047h,049h,0d8h,097h,0b2h,036h,01ch,000h,000h,080h,019h,026h,004h,000h,091h,01eh,018h,030h,07dh,021h,061h,040h,000h,048h,0c8h,098h,098h,030h,0b0h,0e0h,000h,07fh,005h,036h,0d1h,07fh,000h,000h,0ffh,000h,000h,0beh,0a2h,0aah,000h,000h,0ffh,000h,000h,0fbh,08ah,0aah,0bah,082h,0feh,000h,000h,0ffh,000h,000h,0bah,082h,0feh,000h,000h,0ffh,000h,030h,0bah,082h,0feh,000h,000h,0ffh,000h,0c0h,000h,000h,014h,00eh,00ch,001h,000h,000h,020h,018h,088h,001h,097h,05fh,03fh,03fh,000h,001h,012h,040h,068h,0fch,0fch,0fah,07fh,03fh,0ffh,07fh,03fh,03fh,09fh,01fh,0feh,0fch,0feh,0fch,0f8h,0fch,0fch,0f2h,005h,000h,096h,001h,007h,01fh,00fh,01fh,03eh,07ch,0f8h,0f0h,0e0h,0e0h,08ah,010h,002h,020h,000h,000h,008h,000h,0b0h,050h,000h,003h,00fh,002h,000h,083h,073h,071h,070h,003h,0ffh,002h,0e1h,083h,060h,0b0h,000h,005h,0c0h,002h,000h,002h,007h,0c1h,006h,007h,006h,007h,03ch,078h,0ffh,0ffh,001h,0ffh,001h,0ffh,000h,00fh,08fh,081h,081h,09fh,09fh,09ch,038h,0ffh,0ffh,0c7h,0c7h,0ffh,0ffh,038h,000h,0e0h,0e0h,001h,003h,0f3h,0f7h,077h,000h,03fh,0ffh,0ffh,0ceh,08eh,00eh,01ch,000h,083h,0e1h,0f0h,070h,038h,03bh,03bh,08eh,0c7h,0ffh,09fh,001h,019h,0d9h,0d9h,039h,070h,0fdh,0fch,0c0h,003h,0cch,093h,0feh,0cch,0feh,000h,0fch,0cch,0fch,0cch,0feh,0c0h,0feh,03eh,0c0h,0fch,0feh,0c0h,0ffh,07dh,031h,005h,001h,003h,0e3h,005h,0e0h,003h,0ffh,005h,000h,090h,0e0h,0e1h,0e1h,003h,007h,01fh,00eh,004h,0e1h,0c1h,0c1h,083h,0a3h,03fh,03fh,01fh,003h,0c7h,002h,0c0h,002h,080h,09ch,000h,0c0h,0cfh,0cfh,000h,007h,000h,01fh,01fh,000h,0ffh,0ffh,078h,0ffh,078h,0ffh,0ffh,01ch,0dfh,0c7h,007h,087h,007h,0e7h,0e0h,038h,0ffh,0ffh,004h,039h,0bch,038h,076h,0f6h,0c6h,0c7h,0c3h,0c3h,0c1h,000h,01ch,01ch,038h,078h,0f0h,0e7h,0c3h,003h,03bh,038h,038h,078h,0f1h,0f7h,0e3h,081h,0dfh,0dfh,0c1h,0cfh,0c7h,0e6h,0bfh,01fh,0fch,0fch,0c0h,0c1h,080h,001h,0feh,0fch,0fch,0cch,003h,0ffh,03dh,0f9h,07eh,0f8h,0feh,07fh,080h,0ffh,09ch,0f8h,0ffh,03eh,000h,000h,0f8h,005h,020h,002h,000h,002h,088h,081h,0f8h,003h,088h,002h,000h,0a1h,0f8h,080h,0f0h,080h,080h,0f8h,000h,000h,088h,0d8h,0f8h,0a8h,088h,088h,000h,000h,0f0h,088h,088h,0f0h,080h,080h,000h,000h,0f0h,088h,088h,0f0h,090h,088h,000h,000h,070h,004h,088h,086h,070h,000h,000h,088h,088h,070h,003h,020h,002h,000h,081h,070h,004h,020h,09eh,070h,000h,000h,0f8h,080h,0f0h,083h,080h,0f8h,000h,000h,00fh,010h,010h,093h,011h,00fh,000h,000h,00eh,011h,011h,01fh,011h,011h,000h,000h,011h,011h,01fh,003h,011h,000h	; 4ca8  ..H..q3f.....(p@0...4$.II.........I....f#."&fn....GI...6.....&.....0}!a@.H...0.....6.................................0................ ...._??...@h....?..??..................>|....... .....P......sqp.....`.............<x..............8......8.......w.?..........p8..........9p.................>.....}1........................??....................x.x..........8...9.8v.........8x.....88x........................=.~........>.... ...........................................p...p....p. ...p. .p................................

; ----------------------------------------------------------------------
; DATOS colores_del_logotipo: el mismo tamano de VRAM en 17 bytes, que es lo
;   que se comprime un color plano; 0x4CFD del cartucho lo suelta en 0x0400 y
;   0x0C00
;   0x4eb3..0x4ec4  (17 bytes)
DATA_colores_del_logotipo:
	defb 058h,0f0h,01fh,0a0h,081h,080h,007h,0a0h,07fh,080h,07fh,080h,07fh,080h,024h,080h,000h	; 4eb3  X.............$..

; ----------------------------------------------------------------------
; DATOS casillas_del_logotipo: la figura de 7x18 que coloca esos patrones en
;   la pantalla; 0x4C75 la pinta con L_675D en (0xE170) = 0x0704, o sea fila 7
;   y columna 4; 1 figura(s), medida con tools/formatos.py
;   0x4ec4..0x4efe  (58 bytes)
DATA_casillas_del_logotipo:
	defb 007h,012h,0e4h,000h,0fbh,080h,0e4h,000h,090h,0efh,000h,000h,08bh,08ch,091h,092h,08bh,08ch,08bh,08ch,08bh,08ch,08bh,08ch,08bh,08ch,08bh,08ch,08bh,08ch,08dh,08dh,093h,094h,0ech,08dh,08eh,08fh,0f6h,095h,000h,0ffh,09bh,0aah,0abh,0a8h,0feh,0ach,000h,0f3h,0b9h,0b9h,0bch,0bdh,0bch,000h,0f6h,0beh	; 4ec4  ..........................................................

; ======================================================================
; CODIGO 0x4efe..0x4fbb  (189 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ---------------------------------------------------------------------
; Preparar el marcador antes de una ronda.
; ----------------------------------------------------------------------
prepara_el_marcador:
	ld hl,0e100h		;4efe   ; Los diez bytes del marcador...
	ld de,0e101h		;4f01
	ld bc,0000ah		;4f04
	ld (hl),000h		;4f07   ; ...a cero
	ldir		;4f09
	ld a,024h		;4f0b   ; La casilla vacia del marcador
	ld hl,0e100h		;4f0d
	ld b,004h		;4f10   ; Las cuatro primeras
L_4F12:
	ld (hl),a			;4f12
	inc hl			;4f13
	djnz L_4F12		;4f14
	call el_escenario_de_la_ronda		;4f16   ; El escenario de esta ronda
	srl a		;4f19   ; Partido por dos: cada decorado sirve para dos escenarios
	ld (0e2e0h),a		;4f1b   ; Ese es el decorado
	ld a,(0e002h)		;4f1e   ; Con dos jugadores...
	bit 5,a		;4f21
	jr z,L_4F2A		;4f23
	ld a,003h		;4f25   ; ...el modo de juego es el 3
	ld (0e060h),a		;4f27
L_4F2A:
	jp elige_el_modo_de_juego		;4f2a   ; Y pasarlo a (0xE107)

; ----------------------------------------------------------------------
; ---------------------------------------------------------------------
; Partida nueva: se borra toda la RAM del combate y se colocan los dos
; munecos en su sitio de salida.
; ----------------------------------------------------------------------
prepara_la_partida:
	ld hl,0e10bh		;4f2d   ; De 0xE10B en adelante...
	ld de,0e10ch		;4f30
	ld bc,00194h		;4f33   ; ...0x194 bytes...
	ld (hl),000h		;4f36   ; ...a cero
	ldir		;4f38
	ld bc,0d087h		;4f3a   ; El jugador arranca en 0x87, 0xD0
	ld (0e112h),bc		;4f3d
	ld bc,00411h		;4f41   ; Y el enemigo en 0x11, 0x04
	ld (0e132h),bc		;4f44
	ld (0e151h),bc		;4f48   ; Que es tambien su posicion "vieja"
	ld a,018h		;4f4c   ; 0x18 cuadros de espera
	ld (0e154h),a		;4f4e
	xor a			;4f51
	ld (0e003h),a		;4f52   ; El contador de cuadros, a cero
	inc a			;4f55
	ld (0e114h),a		;4f56   ; Los dos mirando al mismo lado...
	ld (0e118h),a		;4f59   ; ...y los dos en el fotograma 1
	ld (0e138h),a		;4f5c
	ld (0e153h),a		;4f5f
	ld a,(0e06ah)		;4f62   ; Que vuelta es
	ld hl,04fbbh		;4f65   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Los ajustes de esa vuelta...
	call lee_la_entrada_de_la_tabla		;4f68
	ex de,hl			;4f6b
	ld de,0e160h		;4f6c   ; ...los diez bytes van a 0xE160
	ld bc,0000ah		;4f6f
	ldir		;4f72
	ld hl,0e080h		;4f74   ; Los 0x80 bytes de atributos de sprite...
	ld a,0e0h		;4f77   ; ...con 0xE0 en la y: aparcados
	ld b,080h		;4f79
L_4F7B:
	ld (hl),a			;4f7b
	inc hl			;4f7c
	djnz L_4F7B		;4f7d
	ld hl,0e1e0h		;4f7f   ; Y los 16 de la copia de al lado, igual
	ld b,010h		;4f82
L_4F84:
	ld (hl),a			;4f84
	inc hl			;4f85
	djnz L_4F84		;4f86
	ld a,(0e066h)		;4f88   ; La ronda
	add a,a			;4f8b
	ld hl,04fdfh		;4f8c   ; Sus dos bytes...
	ld de,0e300h		;4f8f   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | ...a 0xE300
	call suma_a_a_hl		;4f92
	ld a,(hl)			;4f95
	ld (de),a			;4f96
	inc hl			;4f97
	inc de			;4f98
	ld a,(hl)			;4f99
	ld (de),a			;4f9a
	call elige_el_modo_de_juego		;4f9b   ; Poner el modo de juego
	and 003h		;4f9e   ; Es el modo 3?
	cp 003h		;4fa0
	ld a,001h		;4fa2
	jr nz,L_4FA9		;4fa4
	ld (0e187h),a		;4fa6   ; Entonces hay que marcar esto
L_4FA9:
	ld (0e159h),a		;4fa9   ; Y el jugador 1 empieza vivo
	ret			;4fac
elige_el_modo_de_juego:
	ld de,04fefh		;4fad   ; Los cuatro modos
	ld a,(0e060h)		;4fb0   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | El que este elegido
	call suma_a_a_de		;4fb3
	ld a,(de)			;4fb6
	ld (0e107h),a		;4fb7   ; Queda en (0xE107)
	ret			;4fba

; ----------------------------------------------------------------------
; DATOS tabla_de_los_ajustes: tres punteros; cierra en 0x4FC1, su entrada mas
;   baja (con sus punteros recolocados)
;   0x4fbb..0x4fc1  (6 bytes)
DATA_tabla_de_los_ajustes:
	defb 0c1h,04fh,0cbh,04fh,0d5h,04fh	; 4fbb

; ----------------------------------------------------------------------
; DATOS ajustes_de_la_partida: tres tiras de diez bytes; 0x4F65 elige con
;   (0xE06A) y las copia con ldir a 0xE160
;   0x4fc1..0x4fdf  (30 bytes)
DATA_ajustes_de_la_partida:
	defb 000h,019h,055h,0b1h,001h,021h,011h,012h,000h,055h	; 4fc1  ..U..!...U
	defb 0ffh,0eeh,0ffh,0eeh,0ffh,0aah,0afh,000h,055h,0a0h	; 4fcb  ........U.
	defb 0ffh,0eeh,0ffh,0eeh,0ffh,0aah,0afh,0feh,0efh,0ffh	; 4fd5  ..........

; ----------------------------------------------------------------------
; DATOS el_sitio_de_la_sopa_por_ronda: ocho parejas [y][x], una por ronda;
;   0x4F8C entra con 2*(0xE066) y copia la que salga a 0xE300. Es EL SITIO
;   DONDE SALE LA SOPA: 0x7367 mira si la caja del golpe del jugador cae
;   dentro de la ventana de 11x11 que empieza dos mas alla de esa pareja. Las
;   ocho: (0x7E,0x80) (0x8E,0xE0) (0x68,0xD8) (0x8E,0x03) (0x9E,0x90)
;   (0x68,0x10) (0x68,0x80) y (0x8E,0x80)
;   0x4fdf..0x4fef  (16 bytes)
DATA_el_sitio_de_la_sopa_por_ronda:
	defb 07eh,080h	; 4fdf
	defb 08eh,0e0h	; 4fe1
	defb 068h,0d8h	; 4fe3
	defb 08eh,003h	; 4fe5
	defb 09eh,090h	; 4fe7
	defb 068h,010h	; 4fe9
	defb 068h,080h	; 4feb
	defb 08eh,080h	; 4fed

; ----------------------------------------------------------------------
; DATOS cuatro_por_0xe060: 0x4FAD los indexa con (0xE060) y deja el que salga
;   en (0xE107)
;   0x4fef..0x4ff3  (4 bytes)
DATA_cuatro_por_0xe060:
	defb 006h,012h,00ah,003h	; 4fef

; ======================================================================
; CODIGO 0x4ff3..0x5002  (15 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ======================================================================
; EL BUCLE DEL COMBATE
; ======================================================================
; Es la escena 5, y va por tres subescenas: montar, pelear y recoger.
; ----------------------------------------------------------------------
el_combate:
	call pinta_la_barra_de_fase		;4ff3   ; El reloj
	call pinta_el_marcador_de_vidas		;4ff6   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Los golpes en marcha
	call pinta_el_indicador_que_parpadea		;4ff9   ; El indicador
	ld a,(0e104h)		;4ffc   ; Y repartir por la subescena
	call reparte_por_tabla		;4fff

; ----------------------------------------------------------------------
; DATOS tabla_de_saltos_5002: Tabla de saltos de la despachadora 0x403A tras
;   el call de 0x4FFF: 3 punteros a rutinas (0x5008, 0x5046, 0x505B)
;   0x5002..0x5008  (6 bytes)
DATA_tabla_de_saltos_5002:
	defb 008h,050h,046h,050h,05bh,050h	; 5002

; ======================================================================
; CODIGO 0x5008..0x5108  (256 bytes)
; ======================================================================


L_5008:
	call prepara_la_partida		;5008   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Poner la RAM del combate a cero
	ld de,0e10ah		;500b   ; El paso de la coreografia
	ld a,(de)			;500e
	and a			;500f   ; Venia a mitad de tira?
	jr z,L_501E		;5010
	ld hl,0e061h		;5012   ; Entonces una tanda mas...
	inc (hl)			;5015
	ld a,(hl)			;5016
	cp 008h		;5017   ; ...sin pasar de la octava
	jr c,L_501E		;5019
	ld a,006h		;501b
	ld (hl),a			;501d
L_501E:
	xor a			;501e   ; Y el paso, a cero
	ld (de),a			;501f
	ld a,(0e107h)		;5020   ; El modo de juego
	and 003h		;5023
	cp 003h		;5025   ; En el modo 3...
	jr nz,L_503B		;5027
	call pon_el_suelo_de_la_ronda		;5029   ; ...el suelo lo pone la ronda
	call sube_el_guion_del_pozo_de_la_ronda		;502c   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(0e101h)		;502f   ; Si ya se ha llegado lejos...
	cp 00dh		;5032
	jr c,L_503B		;5034
	ld a,095h		;5036   ; ...suena otra musica
	call 0c829h		;5038   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
L_503B:
	call monta_el_decorado_o_la_oleada		;503b   ; Montar el decorado
	call guarda_las_casillas_que_tapa_el_marcador		;503e   ; Y guardar las casillas que tapa el marcador
L_5041:
	ld hl,0e104h		;5041   ; Subescena siguiente
	inc (hl)			;5044
	ret			;5045
L_5046:
	call haz_un_cuadro_del_jugador_y_del_enemigo		;5046   ; Un cuadro de combate
	ld a,(0e187h)		;5049   ; Se acabo?
	and a			;504c
	ret nz			;504d
	ld a,(0e113h)		;504e   ; Donde esta el enemigo
	cp 025h		;5051   ; Todavia no ha llegado al borde
	ret nc			;5053
	ld a,020h		;5054   ; 0x20 cuadros y a recoger
	ld (0e004h),a		;5056
	jr L_5041		;5059
L_505B:
	call barre_la_pantalla_desde_la_fila_5		;505b   ; Bajar la cortina
	ret p			;505e   ; Todavia no ha acabado
	ld hl,0e060h		;505f   ; Una fase mas
	inc (hl)			;5062
	xor a			;5063   ; Y vuelta a la primera subescena
	ld (0e104h),a		;5064
	ret			;5067
haz_un_cuadro_del_jugador_y_del_enemigo:
	call pinta_las_barras		;5068   ; Los golpes del jugador
	call mira_si_alguna_barra_llego_a_cero		;506b   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | El reloj
	call anima_el_destello		;506e
	ld a,(0e003h)		;5071   ; Un cuadro si y otro no
	and 001h		;5074
	jr z,L_5083		;5076
	call reparte_la_subescena_del_enemigo		;5078   ; Los cuadros pares: el jugador
	call monta_al_jugador		;507b   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Montarlo
	call sube_los_demas_sprites		;507e   ; Y subir sus sprites
	jr L_50A8		;5081
L_5083:
	ld a,(0e107h)		;5083   ; Los impares: segun el modo...
	and 003h		;5086
	jr z,L_50A8		;5088
	call reparte_la_subescena_de_0xe130		;508a   ; ...mover lo que haya
	ld a,(0e107h)		;508d
	and 003h		;5090
	dec a			;5092   ; Modo 1: nada mas
	jr z,L_50A8		;5093
	dec a			;5095
	jr nz,L_509D		;5096
	call limpia_la_ultima_banda_y_repasa_las_ranuras		;5098   ; Modo 2: los seis enemigos de golpe
	jr L_50A8		;509b   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
L_509D:
	call mueve_al_enemigo		;509d   ; Y si no, el enemigo del escenario
	call el_escenario_de_la_ronda		;50a0   ; En el escenario 0...
	cp 000h		;50a3
	call z,pinta_el_agarre_en_la_ultima_fila		;50a5   ; ...hay ademas algo que mover
L_50A8:
	call haz_lo_que_solo_hay_con_un_jugador		;50a8   ; Los proyectiles
	call el_escenario_de_la_ronda		;50ab   ; En el escenario 3...
	cp 003h		;50ae
	call z,haz_lo_del_escenario_que_toque		;50b0   ; ...tambien
	call copia_los_atributos_del_muneco		;50b3   ; Aparcar los sprites que se solapen
	call sube_los_cuatro_primeros_sprites		;50b6   ; Y subirlo todo a la VRAM
	jp L_5166		;50b9
guarda_las_casillas_que_tapa_el_marcador:
	ld bc,00403h		;50bc   ; Tres filas de cuatro casillas
	ld (0e460h),bc		;50bf
	ld de,0e462h		;50c3   ; Donde se guardan
	ld hl,038aeh		;50c6   ; Y de donde se leen
	ld b,003h		;50c9
L_50CB:
	push bc			;50cb
	ld b,004h		;50cc
L_50CE:
	call 0004ah		;50ce   ; BIOS RDVRM - Reads the content of VRAM | Leer la casilla...
	ld (de),a			;50d1   ; ...y guardarla
	inc hl			;50d2
	inc de			;50d3
	djnz L_50CE		;50d4
	ld a,01ch		;50d6   ; Saltar al principio de la fila siguiente
	call suma_a_a_hl		;50d8
	pop bc			;50db
	djnz L_50CB		;50dc
	ret			;50de
pinta_la_barra_de_fase:
	ld a,(0e002h)		;50df   ; Con dos jugadores no hay barra
	bit 5,a		;50e2
	ret nz			;50e4
	ld hl,03af3h		;50e5   ; Donde va la barra
	ld c,008h		;50e8   ; Ocho casillas
	ld de,05108h		;50ea
	call vuelca_c_bytes_con_ldirvm		;50ed   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(0e003h)		;50f0   ; El bit 2 del cuadro...
	bit 2,a		;50f3
	ret nz			;50f5   ; ...la hace parpadear
	ld hl,03aech		;50f6   ; El principio de la barra
	ld a,(0e060h)		;50f9   ; La fase por la que va
	ld b,a			;50fc
	ld a,007h		;50fd   ; Al reves: se llena de derecha a izquierda
	sub b			;50ff
	add a,a			;5100   ; Dos casillas por fase
	add a,l			;5101
	ld l,a			;5102
	ld a,082h		;5103   ; La casilla del tope
	jp 0004dh		;5105   ; BIOS WRTVRM - Writes data in VRAM

; ----------------------------------------------------------------------
; DATOS casillas_de_la_barra: ocho que 0x50EA vuelca en la VRAM 0x3AF3
;   0x5108..0x5110  (8 bytes)
DATA_casillas_de_la_barra:
	defb 081h,0f8h,080h,0f8h,080h,0f8h,080h,0f8h	; 5108  ........

; ======================================================================
; CODIGO 0x5110..0x512e  (30 bytes)
; ======================================================================


pinta_el_indicador_que_parpadea:
	ld a,(0e107h)		;5110   ; Con dos jugadores no hay indicador
	cp 003h		;5113
	ret z			;5115
	ld de,0e098h		;5116   ; El atributo del sprite
	ld hl,0512eh		;5119   ; Los tres primeros bytes
	ld bc,00003h		;511c
	ldir		;511f
	ld a,(0e003h)		;5121   ; El bit 2 del cuadro elige el color...
	bit 2,a		;5124
	ld a,00ah		;5126   ; ...0x0A...
	jr z,L_512C		;5128
	ld a,006h		;512a   ; ...o 0x06: parpadea
L_512C:
	ld (de),a			;512c
	ret			;512d

; ----------------------------------------------------------------------
; DATOS atributo_del_indicador: los tres primeros bytes del atributo de sprite
;   que 0x5119 copia a 0xE098; el cuarto -el color- lo pone 0x512C, 0x0A o
;   0x06 segun el bit 2 de (0xE003), o sea parpadea
;   0x512e..0x5131  (3 bytes)
DATA_atributo_del_indicador:
	defb 0ach,070h,0d8h	; 512e

; ----------------------------------------------------------------------
; DATOS guiones_de_los_iconos: dos guiones RLE de 40 casillas cada uno; los
;   pinta 0x59AE del cartucho/0x59B7 del cartucho y 0x5119; 2 guion(es),
;   medidos con tools/formatos.py
;   0x5131..0x5166  (53 bytes)
DATA_guiones_de_los_iconos:
	defb 006h,000h,0a2h,080h,0ffh,000h,018h,03ch,03ch,03ch,018h,080h,0ffh,000h,018h,03ch,03ch,03ch,018h,001h,0ffh,03ch,042h,07eh,05eh,05eh,07eh,05eh,03ch,00eh,034h,02eh,046h,05ch,030h,020h,010h,000h	; 5131  .......<<<.....<<<...<B~^^~^<.4.F\0 ..
	defb 008h,0f0h,006h,080h,002h,0f0h,006h,050h,009h,0f0h,081h,0e0h,008h,0a0h,000h	; 5157  .......P.......

; ======================================================================
; CODIGO 0x5166..0x5177  (17 bytes)
; ======================================================================


L_5166:
	ld bc,(0e10bh)		;5166   ; La escena y la subescena del jugador
	ld a,c			;516a
	push bc			;516b
	and a			;516c   ; Si no es la cero...
	ld b,0e0h		;516d   ; ...el borde se pone negro
	call nz,pon_el_color_del_borde		;516f
	pop bc			;5172   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,c			;5173   ; Y repartir por la subescena
	call reparte_por_tabla		;5174

; ----------------------------------------------------------------------
; DATOS tabla_de_saltos_5177: Tabla de saltos de la despachadora 0x403A tras
;   el call de 0x5174: 4 punteros a rutinas (0x517F, 0x51F9, 0x5263, 0x52C3)
;   0x5177..0x517f  (8 bytes)
DATA_tabla_de_saltos_5177:
	defb 07fh,051h,0f9h,051h,063h,052h,0c3h,052h	; 5177  .Q.QcR.R

; ======================================================================
; CODIGO 0x517f..0x568f  (1296 bytes)
; ======================================================================


L_517F:
	ld a,(0e100h)		;517f   ; Esta el jugador en pie?
	and a			;5182
	ret z			;5183
	ld a,(0e102h)		;5184   ; Y de una pieza?
	and a			;5187
	ret z			;5188
	ld a,(0e107h)		;5189   ; El modo de juego
	and 003h		;518c
	dec a			;518e
	dec a			;518f
	jp z,L_53CA		;5190   ; El modo 2 va por otro lado
	call alcanza_el_enemigo		;5193   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Leer lo que se pide
	call mira_si_el_enemigo_esta_tocado		;5196   ; Y moverlo
	call el_escenario_de_la_ronda		;5199   ; En que escenario
	cp 003h		;519c   ; El 3 tiene lo suyo
	jp z,L_54ED		;519e
	cp 000h		;51a1   ; Los escenarios 0, 6 y 7...
	jr z,L_51B3		;51a3
	cp 006h		;51a5
	jr z,L_51B3		;51a7
	cp 007h		;51a9
	jr z,L_51B3		;51ab
	call mira_el_toque_de_lo_que_vuela		;51ad   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | ...no llegan aqui: mirar los choques
	call mueve_las_tres_cosas_que_vuelan		;51b0   ; Y el agarre
L_51B3:
	ld hl,0e181h		;51b3   ; Le queda agarre?
	ld a,(hl)			;51b6
	and a			;51b7
	ret z			;51b8   ; No
	call forcejea_para_soltarse		;51b9   ; Bajarlo un punto
	ld a,001h		;51bc   ; Y apuntar si sigue
	jr nz,L_51C1		;51be
	dec a			;51c0
L_51C1:
	ld (0e110h),a		;51c1
	ret			;51c4
mira_si_esta_agarrado:
	ld hl,0e181h		;51c5   ; La cuenta del agarre
	ld a,(hl)			;51c8
	and a			;51c9
	ret z			;51ca
forcejea_para_soltarse:
	ld a,(0e008h)		;51cb   ; Se esta pulsando el disparo?
	and 010h		;51ce
	jr z,L_51D8		;51d0
	dec (hl)			;51d2   ; Forcejeando se suelta cuatro veces mas rapido
	ret z			;51d3
	dec (hl)			;51d4
	ret z			;51d5
	dec (hl)			;51d6
	ret z			;51d7
L_51D8:
	dec (hl)			;51d8   ; Si no, de uno en uno
	ret			;51d9
L_51DA:
	ld hl,0e10bh		;51da   ; Una escena mas del jugador...
	inc (hl)			;51dd
	xor a			;51de   ; ...y la subescena a cero
	ld (0e10ch),a		;51df
	ret			;51e2
L_51E3:
	ld hl,0e10ch		;51e3   ; Una subescena mas
	inc (hl)			;51e6
	ret			;51e7
L_51E8:
	xor a			;51e8
L_51E9:
	ld (0e10bh),a		;51e9
	ret			;51ec
pon_la_espera:
	ld (0e004h),a		;51ed
pon_las_escenas_del_jugador_y_del_enemigo:
	ld a,b			;51f0
	ld (0e110h),a		;51f1
	ld a,c			;51f4
	ld (0e130h),a		;51f5
	ret			;51f8

; ----------------------------------------------------------------------
; ---------------------------------------------------------------------
; El jugador ha encajado un golpe: se le quita energia y se le pone a
; levantarse. Lo que se quita depende de la ronda y del modo.
; ----------------------------------------------------------------------
encaja_el_golpe:
	call mira_si_esta_agarrado		;51f9   ; Ir gastando el agarre
	ld hl,0e004h		;51fc   ; La espera
	dec (hl)			;51ff
	ret nz			;5200
	ld hl,0e102h		;5201   ; La barra que se toca
	ld a,(0e116h)		;5204   ; Que tipo de golpe fue
	cp 001h		;5207   ; El del tipo 1 va contra la otra barra
	jr nz,L_5223		;5209
	ld a,(0e265h)		;520b   ; Salvo que ya estuviera tocado
	and a			;520e
	jr nz,L_5236		;520f
	ld hl,0e100h		;5211   ; La otra barra
	ld b,008h		;5214   ; Ocho de castigo
	ld a,(0e066h)		;5216   ; Segun la ronda...
	cp 005h		;5219   ; ...de la quinta en adelante, ocho
	jr nc,L_5225		;521b
	ld b,006h		;521d   ; De la tercera a la cuarta, seis
	cp 003h		;521f
	jr nc,L_5225		;5221
L_5223:
	ld b,004h		;5223   ; Y antes, cuatro
L_5225:
	ld a,(0e107h)		;5225   ; El modo de juego
	and 003h		;5228
	cp 003h		;522a   ; Fuera del modo 3...
	jr z,L_5230		;522c
	ld b,002h		;522e   ; ...solo dos
L_5230:
	ld a,(hl)			;5230
	sub b			;5231   ; Restarlo de la barra...
	jr nc,L_5235		;5232
	xor a			;5234   ; ...sin bajar de cero
L_5235:
	ld (hl),a			;5235
L_5236:
	xor a			;5236
	ld b,a			;5237
	ld c,a			;5238
	call pon_las_escenas_del_jugador_y_del_enemigo		;5239   ; A levantarse
	ld a,001h		;523c   ; Y los dos contadores de golpe...
	ld (0e117h),a		;523e
	ld (0e137h),a		;5241   ; ...a uno
	call devuelve_al_jugador_a_su_sitio		;5244   ; Repintar la barra
	ld a,(0e002h)		;5247   ; Con un jugador...
	bit 5,a		;524a
	jr nz,L_525E		;524c
	ld a,(0e110h)		;524e   ; ...y si no queda de pie...
	dec a			;5251
	jr z,L_51E8		;5252
	ld a,(0e185h)		;5254   ; ...mirar si hay ordenes pendientes
	ld hl,0e184h		;5257
	or (hl)			;525a
	and a			;525b
	jr nz,L_5261		;525c
L_525E:
	call acerca_al_enemigo_al_jugador		;525e   ; Pasar el turno
L_5261:
	jr L_51E8		;5261
L_5263:
	djnz L_5271		;5263   ; Reparto por subescena
	ld hl,0e004h		;5265   ; La espera
	dec (hl)			;5268
	ret nz			;5269
	ld a,085h		;526a   ; El fotograma de caer
	ld bc,00302h		;526c   ; Y su duracion
	jr L_52BD		;526f
L_5271:
	djnz L_527C		;5271
	ld hl,0e004h		;5273
	dec (hl)			;5276
	ret nz			;5277
	ld a,005h		;5278   ; El fotograma de estar en el suelo
	jr L_52BA		;527a
L_527C:
	djnz L_5293		;527c
	ld hl,0e004h		;527e
	dec (hl)			;5281
	ret nz			;5282
	ld a,(0e100h)		;5283   ; La barra esta llena?
	cp 024h		;5286
	ld a,001h		;5288   ; Entonces se levanta entero
	jr z,L_528D		;528a
	xor a			;528c   ; Si no, tocado
L_528D:
	ld (0e10dh),a		;528d   ; Queda apuntado
	jp L_51E3		;5290   ; Y a la subescena siguiente
L_5293:
	djnz L_529F		;5293   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call descuenta_la_barra_a_tanteo		;5295   ; Levantarse
	ret nz			;5298   ; Todavia no
	call mira_si_la_fase_fue_perfecta		;5299   ; Ya de pie
	jp L_51E3		;529c
L_529F:
	djnz L_52AB		;529f
	ld hl,0e004h		;52a1   ; La espera
	dec (hl)			;52a4
	ret nz			;52a5
	xor a			;52a6   ; El jugador deja de estar vivo
	ld (0e069h),a		;52a7
	ret			;52aa
L_52AB:
	ld a,05ch		;52ab   ; El pitido de levantarse
	call 0c86ch		;52ad   ; DISCO: al gancho (suena_2) en vez de `call pide_pieza`
	xor a			;52b0   ; Ya no hay nadie agarrado
	ld (0e1d7h),a		;52b1
	inc a			;52b4   ; Y el contador de golpe a uno
	ld (0e117h),a		;52b5
	ld a,030h		;52b8   ; 0x30 cuadros
L_52BA:
	ld bc,00402h		;52ba   ; El fotograma y su duracion
L_52BD:
	call pon_la_espera		;52bd   ; Ponerlos
	jp L_51E3		;52c0   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
L_52C3:
	djnz L_52D6		;52c3   ; Reparto
	ld hl,0e004h		;52c5   ; La espera
	dec (hl)			;52c8
	ret nz			;52c9
	ld a,00eh		;52ca   ; La musica de caerse
	call 0c829h		;52cc   ; DISCO: al gancho (suena) en vez de `call pide_pieza_si_la_escena_lo_permite`
	ld a,070h		;52cf   ; El fotograma 0x70
	ld bc,00203h		;52d1
	jr L_52BD		;52d4
L_52D6:
	djnz L_52E4		;52d6   ; Reparto por subescena
	ld hl,0e004h		;52d8   ; La espera
	dec (hl)			;52db
	ret nz			;52dc
	ld a,010h		;52dd   ; El fotograma 0x10 y su duracion
	ld bc,00200h		;52df
	jr L_52BD		;52e2
L_52E4:
	djnz L_52F0		;52e4   ; Reparto
	ld hl,0e004h		;52e6
	dec (hl)			;52e9
	ret nz			;52ea
	xor a			;52eb   ; El jugador deja de estar vivo
	ld (0e059h),a		;52ec
	ret			;52ef
L_52F0:
	call apunta_a_las_casillas_guardadas		;52f0   ; Aparcar los sprites
	ld a,05ch		;52f3   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | El pitido
	call 0c86ch		;52f5
	ld a,030h		;52f8   ; Y el fotograma 0x30
	ld bc,00500h		;52fa
	jr L_52BD		;52fd

; ----------------------------------------------------------------------
; ---------------------------------------------------------------------
; Mirar si el golpe del ENEMIGO alcanza al jugador, y al reves.
; ----------------------------------------------------------------------
alcanza_el_enemigo:
	ld de,0e157h		;52ff   ; La marca de "tocado" del jugador
	ld a,(0e112h)		;5302   ; Donde esta el jugador
	cp 077h		;5305   ; Muy a la izquierda: no llega
	jr c,L_5356		;5307
	cp 086h		;5309   ; De 0x86 en adelante siempre puede
	jr c,L_5318		;530b
	ld a,(0e117h)		;530d   ; Si no, mirar por que fotograma va
	cp 003h		;5310
	jr c,L_5356		;5312   ; Antes del tercero no hay golpe
	cp 006h		;5314   ; Y del sexto en adelante, tampoco
	jr nc,L_5356		;5316
L_5318:
	ld ix,0e12ch		;5318   ; La caja del golpe
	ld hl,0e140h		;531c   ; Y la del jugador
	ld a,002h		;531f   ; Dos, la altura de la caja
	ld (ix+002h),a		;5321
	call se_tocan		;5324   ; Se tocan?
	ld de,0e157h		;5327
	jr z,L_5356		;532a   ; No
	ld a,(de)			;532c   ; Ya estaba tocado?
	and a			;532d
	ret nz			;532e
	inc a			;532f   ; Marcarlo
	ld (de),a			;5330
	ld bc,00401h		;5331   ; El fotograma de encajar y su duracion
	call pon_las_escenas_del_jugador_y_del_enemigo		;5334
	call da_tres_puntos_de_tanteo		;5337   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Restar la energia
	ld a,001h		;533a
	call elige_la_caja_del_que_toca		;533c   ; Y sumar el tanteo
	call el_escenario_de_la_ronda		;533f   ; En el escenario 3...
	cp 003h		;5342
	jr nz,L_534A		;5344
	xor a			;5346   ; ...ademas se suelta lo que hubiera agarrado
	ld (0e1c6h),a		;5347
L_534A:
	ld a,003h		;534a   ; Tres cuadros de aturdimiento
	ld (0e159h),a		;534c
	ld (0e154h),a		;534f
	ld a,00bh		;5352   ; El pitido del golpe
	jr L_53B9		;5354
L_5356:
	xor a			;5356
	ld (de),a			;5357   ; No hay toque: limpiar la marca
	ret			;5358
mira_si_el_enemigo_esta_tocado:
	ld a,(0e29eh)		;5359   ; Con la sopa, el golpe del jugador no cuenta
	and a			;535c
	ret nz			;535d
	ld a,(0e10bh)		;535e   ; El jugador esta a lo suyo?
	and a			;5361
	ret nz			;5362
	ld de,0e158h		;5363   ; La marca de "tocado" del enemigo
	call el_escenario_de_la_ronda		;5366   ; En el escenario 3...
	cp 003h		;5369
	jr nz,L_5373		;536b
	ld a,(0e1c6h)		;536d   ; ...manda otra cosa
	and a			;5370
	jr nz,L_537E		;5371
L_5373:
	ld a,(0e137h)		;5373   ; Por que fotograma va el golpe
	cp 003h		;5376   ; Antes del tercero no hace dano
	jr c,L_53AD		;5378
	cp 007h		;537a   ; Y del septimo en adelante, tampoco
	jr nc,L_53AD		;537c
L_537E:
	ld ix,0e14ch		;537e   ; La caja del golpe del jugador
	ld hl,0e120h		;5382   ; Y la del enemigo
	ld a,002h		;5385
	ld (ix+002h),a		;5387   ; Altura dos
	call se_tocan		;538a   ; Se tocan?
	ld b,000h		;538d
L_538F:
	ld de,0e158h		;538f   ; La marca del enemigo
	and a			;5392
	jr z,L_53AD		;5393   ; No hay toque
	ld a,(de)			;5395
	and a			;5396   ; Ya estaba tocado?
	ret nz			;5397
	push bc			;5398
	inc a			;5399
	ld (de),a			;539a   ; Marcarlo
L_539B:
	ld bc,00104h		;539b   ; El fotograma de encajar
	call pon_las_escenas_del_jugador_y_del_enemigo		;539e
	pop bc			;53a1   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,b			;53a2   ; Si viene del camino corto...
	and a			;53a3
	jr nz,L_53A9		;53a4
	call elige_la_caja_del_que_toca		;53a6   ; ...sumar el tanteo
L_53A9:
	ld a,00ch		;53a9   ; El pitido de acertar
	jr L_53B9		;53ab
L_53AD:
	xor a			;53ad
	ld (de),a			;53ae   ; Sin toque, limpiar la marca
	ret			;53af
L_53B0:
	ld b,000h		;53b0   ; Sin tanteo
	jr L_53B6		;53b2
L_53B4:
	ld b,001h		;53b4   ; Con tanteo
L_53B6:
	push bc			;53b6
	jr L_539B		;53b7
L_53B9:
	call 0c86ch		;53b9   ; DISCO: al gancho (suena_2) en vez de `call pide_pieza` | Sonar
L_53BC:
	ld a,018h		;53bc   ; 0x18 cuadros
	ld (0e004h),a		;53be
	ld a,(0e110h)		;53c1   ; Y apuntar de que tipo fue el golpe
	ld (0e116h),a		;53c4
	jp L_51DA		;53c7   ; A la escena siguiente del jugador
L_53CA:
	call recorre_las_cinco_ranuras		;53ca   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Mover la tanda entera
	ld b,005h		;53cd   ; Las seis ranuras...
	ld iy,0e200h		;53cf   ; ...que empiezan en 0xE200
L_53D3:
	push bc			;53d3
	call monta_la_caja_en_0xe140		;53d4
	ld de,0000ch		;53d7   ; Cada una son doce bytes
	add iy,de		;53da
	pop bc			;53dc
	djnz L_53D3		;53dd
	ld iy,0e20ch		;53df
monta_la_caja_en_0xe140:
	ld a,(iy+002h)		;53e3   ; Por donde va este
	cp 01fh		;53e6   ; Ya paso de largo
	ret nc			;53e8
	ld a,(iy+000h)		;53e9   ; Esta ocupada?
	dec a			;53ec
	ret nz			;53ed
	ld de,0e140h		;53ee   ; Su caja
	ld a,(iy+001h)		;53f1   ; La fila...
	add a,a			;53f4   ; ...por ocho, que es lo que mide una casilla
	add a,a			;53f5
	add a,a			;53f6
	sub 004h		;53f7
	ld (de),a			;53f9
	inc de			;53fa
	ld a,(iy+002h)		;53fb
	add a,a			;53fe
	add a,a			;53ff
	add a,a			;5400
	sub 004h		;5401
	ld (de),a			;5403
	inc de			;5404
	ld a,008h		;5405
	ld (de),a			;5407
	inc de			;5408
	ld (de),a			;5409
	ld ix,0e12ch		;540a
	ld hl,0e140h		;540e
	ld a,002h		;5411
	ld (ix+002h),a		;5413
	call se_tocan		;5416
	ret z			;5419
	ld a,002h		;541a
	ld (iy+000h),a		;541c
	ld a,(iy+00ah)		;541f
	and a			;5422
	jr z,L_5443		;5423
	ld hl,0e1a4h		;5425
	call suma_a_a_hl		;5428
	inc (hl)			;542b
	ld a,(hl)			;542c
	cp 003h		;542d
	jr nz,L_5443		;542f
	ld hl,0e2f0h		;5431
	inc (hl)			;5434
	ld a,(hl)			;5435
	cp 005h		;5436
	jr c,L_5443		;5438
	xor a			;543a
	ld (hl),a			;543b
	inc hl			;543c
	ld a,(hl)			;543d
	cp 003h		;543e
	jr nc,L_5443		;5440
	inc (hl)			;5442
L_5443:
	ld a,003h		;5443
	ld (0e117h),a		;5445
	ld d,001h		;5448
	jp L_5529		;544a
recorre_las_cinco_ranuras:
	ld hl,0e201h		;544d   ; La primera ranura
	ld iy,0e200h		;5450   ; Y su cabecera
	ld b,005h		;5454   ; Cinco de las seis
L_5456:
	push bc			;5456
	push hl			;5457
	call monta_la_caja_en_0xe14c		;5458
	pop hl			;545b
	ld de,0000ch		;545c   ; Doce bytes por ranura
	add hl,de			;545f
	add iy,de		;5460
	pop bc			;5462
	djnz L_5456		;5463
monta_la_caja_en_0xe14c:
	ld a,(iy+000h)		;5465   ; Esta ranura vale?
	dec a			;5468
	ret nz			;5469
	ld de,0e14ch		;546a   ; La caja de este
	ld a,(hl)			;546d   ; Su columna...
	add a,a			;546e   ; ...por ocho
	add a,a			;546f
	add a,a			;5470
	ld (de),a			;5471
	inc hl			;5472
	inc de			;5473
	ld a,(hl)			;5474   ; Y su fila
	cp 020h		;5475   ; De la 32 para abajo no hay nada que mirar
	ret nc			;5477
	add a,a			;5478
	add a,a			;5479
	add a,a			;547a
	add a,008h		;547b   ; Media casilla de ajuste
	ld b,a			;547d
	inc hl			;547e
	ld a,(hl)			;547f   ; Por que lado mira
	and a			;5480
	ld a,b			;5481
	jr z,L_5486		;5482
	sub 010h		;5484   ; Al reves, media casilla menos
L_5486:
	ld (de),a			;5486
	ld ix,0e14ch		;5487   ; La caja de este...
	ld hl,0e120h		;548b   ; ...contra la del jugador
	ld a,003h		;548e   ; Altura tres
	call se_tocan		;5490   ; Se tocan?
	push af			;5493
	jr z,L_54AF		;5494
	ld a,(iy+009h)		;5496   ; Ya estaba tocado?
	and a			;5499
	jr nz,L_54B3		;549a
	inc a			;549c
	ld (iy+009h),a		;549d   ; Marcarlo
	ld (iy+008h),a		;54a0
	ld a,003h		;54a3   ; Y a la escena 3: cayendose
	ld (iy+000h),a		;54a5
	pop af			;54a8
	ld b,000h		;54a9   ; Sin tanteo
	push bc			;54ab
	jp L_539B		;54ac   ; Al camino de encajar
L_54AF:
	xor a			;54af
	ld (iy+009h),a		;54b0   ; No hay toque: limpiar su marca
L_54B3:
	xor a			;54b3
	ld (0e158h),a		;54b4   ; Y la del enemigo
	pop af			;54b7
	ret			;54b8
mira_el_toque_de_la_coordenada_siguiente:
	push hl			;54b9
	inc hl			;54ba   ; La coordenada siguiente
	ld c,000h		;54bb
	call monta_la_caja_de_altura_dos		;54bd   ; Montar la caja
	call se_tocan		;54c0   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Y mirar el toque
	pop hl			;54c3
	ret			;54c4
monta_la_caja_de_altura_dos:
	ld b,002h		;54c5   ; Altura dos
monta_la_caja_en_0xe19d:
	ld ix,0e19dh		;54c7   ; Donde se monta la caja
	ld a,(hl)			;54cb   ; La columna...
	add a,008h		;54cc   ; ...mas media casilla
	ld (ix+000h),a		;54ce
	ld a,c			;54d1
	and a			;54d2
	jr nz,L_54D6		;54d3
	inc hl			;54d5
L_54D6:
	inc hl			;54d6   ; Y la fila, igual
	ld a,(hl)			;54d7
	add a,008h		;54d8
	ld (ix+001h),a		;54da
	ld hl,0e120h		;54dd   ; Contra la caja del jugador
	ld (ix+002h),b		;54e0   ; Y la altura que se pidio
	ret			;54e3
mira_si_la_coordenada_esta_a_tiro:
	push hl			;54e4
	inc hl			;54e5   ; La coordenada
	ld d,(hl)			;54e6
	inc hl			;54e7
	call mira_si_esta_dentro_de_la_caja_de_once		;54e8   ; Mirar si esta a tiro
	pop hl			;54eb
	ret			;54ec
L_54ED:
	ld a,(0e29eh)		;54ed   ; Con la sopa, el enemigo no lanza nada
	and a			;54f0
	ret nz			;54f1
	ld a,(0e1b0h)		;54f2   ; Ya hay cuatro cosas volando?
	cp 004h		;54f5
	ret nc			;54f7
	call lanza_lo_que_sale_del_enemigo		;54f8   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Lanzar
	ld hl,0e1b1h		;54fb   ; La coordenada del proyectil
	call mira_el_toque_de_la_coordenada_siguiente		;54fe   ; Toca al jugador?
	ret z			;5501   ; No
	ld hl,0e1b2h		;5502   ; La caja del proyectil
	ld de,0e14ch		;5505
	ld a,(hl)			;5508
	add a,006h		;5509   ; Seis de ajuste
	ld (de),a			;550b
	inc hl			;550c
	inc hl			;550d
	inc de			;550e
	ld a,(hl)			;550f
	add a,006h		;5510   ; Y la fila igual
	ld (de),a			;5512
	jp L_53B0		;5513   ; Al camino de encajar, sin tanteo
lanza_lo_que_sale_del_enemigo:
	ld hl,0e1b1h		;5516   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call mira_si_la_coordenada_esta_a_tiro		;5519   ; Esta a tiro?
	ret z			;551c
	ld a,004h		;551d   ; Cuatro cuadros
	ld (0e1b0h),a		;551f
	ld a,010h		;5522   ; Y el sentido en el que sale
	ld (0e1c4h),a		;5524
	ld d,010h		;5527
L_5529:
	call suma_puntos_en_bcd		;5529   ; Sumar el tanteo
	ld a,00bh		;552c   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Y el pitido
	jp 0c86ch		;552e
mira_el_toque_de_lo_que_vuela:
	ld a,(0e10bh)		;5531   ; El jugador esta a lo suyo?
	and a			;5534
	ret nz			;5535
	call mira_si_toca_algo_de_lo_que_vuela		;5536   ; Mirar el toque
	ld b,001h		;5539
	ld c,a			;553b
	call el_escenario_de_la_ronda		;553c   ; En el escenario 2...
	cp 002h		;553f
	ld a,c			;5541
	jp nz,L_538F		;5542
	and a			;5545
	ret z			;5546
	ld a,0b0h		;5547   ; ...el agarre dura 0xB0 cuadros
	ld (0e181h),a		;5549
devuelve_al_jugador_a_su_sitio:
	xor a			;554c   ; El salto, a cero
	ld (0e11ch),a		;554d
	ld (0e11dh),a		;5550
	ld a,087h		;5553   ; Y el jugador vuelve a 0x87
	ld (0e112h),a		;5555
	jp L_6AD2		;5558
elige_la_caja_del_que_toca:
	ld hl,0e12ch		;555b   ; La caja del jugador
	ld b,00fh		;555e   ; 0x0F de ancho
	and a			;5560   ; De quien es
	jr nz,L_5568		;5561
	ld hl,0e14ch		;5563   ; La del enemigo, 0x0D
	ld b,00dh		;5566
L_5568:
	ld (0e180h),a		;5568   ; De quien fue el tanteo
	ld de,0e1e0h		;556b   ; Los atributos del numerito
	ld a,(hl)			;556e   ; Su fila...
	sub 006h		;556f   ; ...seis mas arriba
	ld (de),a			;5571
	inc hl			;5572
	inc de			;5573
	ld a,(hl)			;5574   ; Y su columna, igual
	sub 006h		;5575
	ld (de),a			;5577
	inc de			;5578
	ld a,0c4h		;5579
	ld (de),a			;557b
	inc de			;557c
	ld a,b			;557d
	ld (de),a			;557e
	ld a,03ah		;557f
	ld (0e183h),a		;5581
	ret			;5584
da_tres_puntos_de_tanteo:
	ld a,(0e002h)		;5585   ; Con dos jugadores no hay tanteo aqui
	bit 5,a		;5588
	ret nz			;558a
	ld d,003h		;558b   ; Tres puntos
	jp suma_puntos_en_bcd		;558d
mira_si_toca_algo_de_lo_que_vuela:
	ld b,000h		;5590   ; B = 0: todavia no ha tocado nada
	ld c,b			;5592
	ld a,(0e158h)		;5593   ; El enemigo ya esta tocado?
	and a			;5596
	jr nz,L_55EE		;5597
	ld hl,0e1e4h		;5599   ; La primera de las tres cosas que vuelan
	ld de,0e1a7h		;559c   ; Su estado
	ld iy,0e1b2h		;559f   ; Y donde se apunta
	call mira_el_toque_de_una_de_las_que_vuelan		;55a3   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld hl,0e1e8h		;55a6   ; La segunda
	ld de,0e1a8h		;55a9
	ld iy,0e1b5h		;55ac
	call mira_el_toque_de_una_de_las_que_vuelan		;55b0
	ld hl,0e1ech		;55b3   ; Y la tercera
	ld de,0e1a9h		;55b6
	ld iy,0e1b8h		;55b9
mira_el_toque_de_una_de_las_que_vuelan:
	push bc			;55bd   ; DISCO: 6 bytes distintos del cartucho, con bytes de mas o de menos (tras mueve_una_de_las_que_vuelan)
	ld c,001h		;55be   ; Con la coordenada de al lado
	call monta_la_caja_de_altura_dos		;55c0   ; Montar la caja
	pop bc			;55c3
	ld a,(de)			;55c4   ; En que estado esta
	cp 001h		;55c5   ; Solo cuentan las que estan sueltas
	jr nz,L_55EE		;55c7
	push de			;55c9
	push bc			;55ca
	call se_tocan		;55cb   ; Toca al jugador?
	pop bc			;55ce
	pop de			;55cf
	ld c,a			;55d0
	and a			;55d1
	jr z,L_55EE		;55d2   ; No
	ld a,(0e29eh)		;55d4   ; Con la sopa, lo que vuela se queda agarrado en vez de tocar
	and a			;55d7
	jr z,L_55E1		;55d8
	ld a,002h		;55da   ; Entonces pasa al estado 2: agarrada
	ld (de),a			;55dc
	xor a			;55dd
	ld c,a			;55de
	jr L_55EE		;55df
L_55E1:
	ld a,00ch		;55e1   ; El pitido
	call 0c86ch		;55e3   ; DISCO: al gancho (suena_2) en vez de `call pide_pieza`
	ld a,003h		;55e6   ; Estado 3, y once cuadros
	ld b,00bh		;55e8
L_55EA:
	ld (de),a			;55ea
	ld (iy+000h),b		;55eb
L_55EE:
	ld a,c			;55ee   ; Juntar lo de esta con lo de las de antes
	or b			;55ef
	ld b,a			;55f0
	ret			;55f1
mueve_las_tres_cosas_que_vuelan:
	ld hl,0e1e4h		;55f2   ; La primera
	ld de,0e1a7h		;55f5
	ld iy,0e1b2h		;55f8
	call mueve_una_de_las_que_vuelan		;55fc   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld hl,0e1e8h		;55ff   ; La segunda
	ld de,0e1a8h		;5602
	ld iy,0e1b5h		;5605
	call mueve_una_de_las_que_vuelan		;5609
	ld hl,0e1ech		;560c   ; Y la tercera
	ld de,0e1a9h		;560f
	ld iy,0e1b8h		;5612
mueve_una_de_las_que_vuelan:
	ld a,(de)			;5616   ; DISCO: 7 bytes distintos del cartucho, con bytes de mas o de menos (tras mira_el_toque_de_una_de_las_que_vuelan) | Solo las sueltas
	cp 001h		;5617
	ret nz			;5619
	push de			;561a
	call mira_si_llego_a_su_sitio		;561b   ; Ha llegado a su sitio?
	pop de			;561e
	and a			;561f
	ret z			;5620   ; Todavia no
	ld a,(0e002h)		;5621   ; Con un jugador...
	bit 5,a		;5624
	jr nz,L_562F		;5626
	push de			;5628
	ld d,001h		;5629   ; ...un punto de tanteo
	call suma_puntos_en_bcd		;562b
	pop de			;562e   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
L_562F:
	ld a,00bh		;562f   ; El pitido
	call 0c86ch		;5631
	ld a,006h		;5634   ; Estado 6, y 0x13 cuadros
	ld b,013h		;5636
	jr L_55EA		;5638
descuenta_la_barra_a_tanteo:
	ld a,(0e002h)		;563a   ; Con dos jugadores no hay recuento
	bit 5,a		;563d
	jr nz,L_565C		;563f
	ld hl,0e100h		;5641   ; La barra
	ld a,(0e003h)		;5644   ; Uno de cada cuatro cuadros
	and 006h		;5647
	ret nz			;5649
	ld a,(hl)			;564a   ; Queda algo que descontar?
	and a			;564b
	jr z,L_565C		;564c
	dec (hl)			;564e   ; Un punto menos de barra...
	ld d,002h		;564f   ; ...y dos de tanteo
	call suma_puntos_en_bcd		;5651
	ld a,00fh		;5654   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | El pitido de la cuenta
	call 0c829h		;5656
	or 001h		;5659   ; Devolver "todavia queda"
	ret			;565b
L_565C:
	and 000h		;565c   ; Devolver "se acabo"
	ret			;565e
mira_si_la_fase_fue_perfecta:
	ld a,(0e002h)		;565f   ; Con dos jugadores no hay perfecto
	bit 5,a		;5662
	jr nz,L_5689		;5664
	ld a,(0e10dh)		;5666   ; Se acabo la fase sin un rasguno?
	and a			;5669
	jr z,L_5689		;566a
	ld hl,03880h		;566c   ; Limpiar la fila
	ld c,020h		;566f
	xor a			;5671
	call rellena_c_bytes_con_filvrm		;5672
	ld de,0568fh		;5675   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Y pintar "PERFECT 5000"
	call pinta_guion		;5678
	ld a,012h		;567b   ; La musica del perfecto
	call 0c829h		;567d
	ld d,050h		;5680   ; 0x50 de tanteo, que son los 5000
	call suma_puntos_en_bcd		;5682
	ld a,050h		;5685   ; Y 0x50 cuadros para leerlo
	jr L_568B		;5687
L_5689:
	ld a,010h		;5689   ; Sin perfecto, solo 0x10
L_568B:
	ld (0e004h),a		;568b
	ret			;568e

; ----------------------------------------------------------------------
; DATOS rotulo_del_perfecto: un guion literal que dice "PERFECT 5000" en la
;   VRAM 0x388A; lo pinta 0x5710 del cartucho, y solo cuando (0xE10D) no es
;   cero -que 0x528D pone al acabar la fase con la barra llena, comparandola
;   contra 0x24-; 1 guion(es), medidos con tools/formatos.py
;   0x568f..0x569e  (15 bytes)
DATA_rotulo_del_perfecto:
	defb 08ah,038h,030h,025h,032h,026h,025h,023h,034h,000h,015h,010h,010h,010h,0ffh	; 568f  .80%2&%#4......

; ======================================================================
; CODIGO 0x569e..0x5749  (171 bytes)
; ======================================================================


acerca_al_enemigo_al_jugador:
	call mide_la_distancia		;569e   ; A que distancia esta
	ld a,b			;56a1
	cp 004h		;56a2   ; De cerca no se acerca mas
	ret nc			;56a4
	ld hl,0e156h		;56a5   ; La x del jugador
	ld b,(hl)			;56a8
	ld de,0e113h		;56a9   ; Y la del enemigo
	ld a,(de)			;56ac
	cp b			;56ad   ; Quien esta a la derecha
	ld b,008h		;56ae   ; Ocho de paso
	ld c,0ffh		;56b0
	jr nc,L_56BC		;56b2
	ld a,b			;56b4   ; Y si esta al otro lado, al reves
	neg		;56b5
	ld b,a			;56b7
	ld a,c			;56b8
	neg		;56b9
	ld c,a			;56bb
L_56BC:
	ld a,(0e002h)		;56bc   ; Con dos jugadores...
	bit 5,a		;56bf
	jr z,L_56CE		;56c1
	ld a,(de)			;56c3   ; ...mover tambien al enemigo
	add a,b			;56c4
	cp 0ddh		;56c5   ; Sin pasar de 0xDD...
	jr nc,L_56CE		;56c7
	cp 023h		;56c9   ; ...ni bajar de 0x23
	jr c,L_56CE		;56cb
	ld (de),a			;56cd
L_56CE:
	ld hl,0e133h		;56ce   ; La fila del enemigo
	ld a,(hl)			;56d1
	add a,c			;56d2   ; Mas lo que se pidio
	cp 01ch		;56d3   ; Sin pasar de 0x1C...
	ret nc			;56d5
	cp 005h		;56d6   ; ...ni bajar de 5
	ret c			;56d8
	ld (hl),a			;56d9
	ret			;56da
monta_la_partida_de_la_demostracion:
	ld hl,00100h		;56db   ; El reloj a 0x0100
	ld (0e00bh),hl		;56de
	ld a,000h		;56e1   ; La ronda, a cero
	ld (0e066h),a		;56e3
	ld (0e2c0h),a		;56e6   ; Y el primer escenario, tambien
	xor a			;56e9
	ld (0e06ah),a		;56ea   ; La vuelta...
	ld (0e06ch),a		;56ed   ; ...y el paso de la demostracion
	ld a,001h		;56f0   ; El jugador 1 empieza vivo
	ld (0e059h),a		;56f2
	ld hl,0e002h		;56f5   ; La marca de escena...
	ld a,(hl)			;56f8
	and 0dfh		;56f9   ; ...pierde el bit 5 -un jugador- y gana el 0
	or 001h		;56fb
	ld (hl),a			;56fd
	ld a,003h		;56fe   ; Modo 3
	ld (0e060h),a		;5700
	call prepara_el_marcador		;5703   ; Preparar el marcador
	call sube_los_sprites_del_muneco		;5706   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Subir los sprites
	call sube_el_guion_de_sprite_suelto		;5709   ; Montar el decorado
	call monta_la_pantalla_de_combate		;570c   ; La pantalla de combate
	call pinta_la_fila_3_y_los_dos_nombres		;570f   ; La fila del decorado
	jp pinta_el_marcador		;5712   ; Y el marcador
haz_un_cuadro_de_combate:
	call el_combate		;5715
	ret			;5718
lee_la_orden_grabada_de_la_demostracion:
	ld a,(0e10bh)		;5719   ; El jugador esta a lo suyo?
	dec a			;571c
	ret z			;571d
	ld hl,0e00ch		;571e   ; La cuenta de la orden grabada
	dec (hl)			;5721
	jr nz,L_5736		;5722   ; Todavia dura
	push hl			;5724
	ld de,0576bh		;5725   ; La tira de duraciones
	ld hl,0e06ch		;5728   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Por que orden va
	ld a,(hl)			;572b
	call suma_a_a_de		;572c
	ld a,(de)			;572f   ; Su duracion
	inc (hl)			;5730   ; Una orden mas
	pop hl			;5731
	ld (hl),a			;5732   ; Guardada
	dec hl			;5733
	inc (hl)			;5734   ; Y una posicion mas en la tira de mandos
	inc hl			;5735
L_5736:
	dec hl			;5736   ; Por que mando va
	ld a,(hl)			;5737
	ld hl,05749h		;5738   ; La tira de mandos grabados
	call suma_a_a_hl		;573b   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(hl)			;573e
	cp 0ffh		;573f   ; El 0xFF cierra la demostracion
	jp nz,mete_estos_mandos		;5741   ; Si no, meterlo como si se hubiera pulsado
	xor a			;5744
	ld (0e059h),a		;5745   ; Se acabo: el jugador deja de estar vivo
	ret			;5748

; ----------------------------------------------------------------------
; DATOS los_mandos_grabados: la partida grabada de la demostracion: 33
;   pulsaciones y el 0xFF que 0x57DA del cartucho busca para pararla
;   0x5749..0x576b  (34 bytes)
DATA_los_mandos_grabados:
	defb 000h,004h,000h,001h,008h,000h,004h,011h,000h,010h,005h,006h,008h,000h,011h,008h,004h,000h,004h,000h,001h,000h,001h,000h,001h,000h,011h,00ah,010h,004h,011h,000h,010h,0ffh	; 5749  ..................................

; ----------------------------------------------------------------------
; DATOS la_otra_tira_de_la_demostracion: otros 32 bytes, los que carga 0x5725
;   0x576b..0x578b  (32 bytes)
DATA_la_otra_tira_de_la_demostracion:
	defb 040h,008h,03ah,030h,008h,00ah,025h,002h,018h,028h,007h,010h,008h,038h,006h,002h,020h,02dh,020h,040h,020h,040h,020h,040h,00ah,03ah,008h,010h,028h,002h,030h,010h	; 576b  @.:0..%..(...8.. - @ @ @.:..(.0.

; ======================================================================
; CODIGO 0x578b..0x5799  (14 bytes)
; ======================================================================


haz_un_cuadro_del_final:
	call monta_al_jugador		;578b   ; Montar al muneco
	call sube_los_demas_sprites		;578e   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Y subir sus sprites
	ld bc,(0e178h)		;5791   ; La escena y la subescena del final
	ld a,c			;5795
	call reparte_por_tabla		;5796   ; Repartir

; ----------------------------------------------------------------------
; DATOS tabla_de_saltos_5799: Tabla de saltos de la despachadora 0x403A tras
;   el call de 0x5796: 5 punteros a rutinas (0x57A3, 0x57D3, 0x5805, 0x5824,
;   0x5836)
;   0x5799..0x57a3  (10 bytes)
DATA_tabla_de_saltos_5799:
	defb 0a3h,057h,0d3h,057h,005h,058h,024h,058h,036h,058h	; 5799  .W.W.X$X6X

; ======================================================================
; CODIGO 0x57a3..0x5854  (177 bytes)
; ======================================================================


L_57A3:
	djnz L_57C4		;57a3   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call barre_la_pantalla_entera		;57a5   ; Bajar la cortina
	ret p			;57a8   ; Todavia no
	ld bc,0e077h		;57a9   ; El muneco, en 0x77
	ld (0e112h),bc		;57ac
	xor a			;57b0
	ld (0e133h),a		;57b1   ; Y el enemigo, en la fila 0
	ld (0e156h),a		;57b4
	ld (0e10eh),a		;57b7
	call monta_la_fuente		;57ba   ; Subir la fuente
	call sube_los_cuatro_primeros_sprites		;57bd   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Y los sprites
	ld a,030h		;57c0   ; 0x30 cuadros
	jr L_57F3		;57c2
L_57C4:
	ld a,0c0h		;57c4   ; Si no, el muneco a 0xC0
	ld (0e112h),a		;57c6
	ld a,020h		;57c9
L_57CB:
	ld (0e004h),a		;57cb   ; La espera que traiga A
L_57CE:
	ld hl,0e179h		;57ce   ; Y a la subescena siguiente
	inc (hl)			;57d1
	ret			;57d2
L_57D3:
	ld a,(0e003h)		;57d3   ; Un cuadro de cada dos
	and 001h		;57d6
	ret nz			;57d8
	push bc			;57d9
	call pinta_o_borra_las_cuatro_casillas		;57da   ; Parpadear las cuatro casillas
	pop bc			;57dd
	djnz L_57FE		;57de
	ld a,004h		;57e0   ; El fotograma 4
	ld (0e11dh),a		;57e2
	call arranca_la_orden_pedida		;57e5   ; Andar
	ld a,(0e113h)		;57e8   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Donde va el otro
	cp 0a0h		;57eb   ; Todavia no ha llegado
	ret nc			;57ed
	call pinta_las_cuatro_casillas		;57ee   ; Pintar las cuatro casillas fijas
	ld a,040h		;57f1   ; 0x40 cuadros
L_57F3:
	ld (0e004h),a		;57f3   ; La espera
	ld hl,0e178h		;57f6   ; Una escena mas...
	inc (hl)			;57f9
	xor a			;57fa   ; ...y la subescena a cero
	inc hl			;57fb
	ld (hl),a			;57fc
	ret			;57fd
L_57FE:
	ld hl,0e004h		;57fe
	dec (hl)			;5801   ; La espera
	ret nz			;5802
	jr L_57CE		;5803
L_5805:
	djnz L_5810		;5805
	ld hl,0e004h		;5807
	dec (hl)			;580a
	ret nz			;580b
	ld a,080h		;580c   ; 0x80 cuadros
	jr L_57F3		;580e
L_5810:
	ld hl,0e004h		;5810
	dec (hl)			;5813
	ret nz			;5814
	ld de,0585eh		;5815   ; Los rotulos del final
	call pinta_guion		;5818   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,011h		;581b   ; Y la musica
	call 0c829h		;581d
	ld a,050h		;5820   ; 0x50 cuadros
	jr L_57CB		;5822
L_5824:
	ld a,(0e003h)		;5824
	and 001h		;5827
	ret nz			;5829
	call avanza_la_caida_del_jugador		;582a   ; Animar
	ld hl,0e004h		;582d
	dec (hl)			;5830
	ret nz			;5831
	ld a,040h		;5832   ; 0x40 cuadros
	jr L_57F3		;5834
L_5836:
	ld hl,0e004h		;5836
	dec (hl)			;5839
	ret nz			;583a
	ld a,001h		;583b   ; Y marcar que se acabo
	ld (0e17ah),a		;583d
	ret			;5840
pinta_o_borra_las_cuatro_casillas:
	ld de,05854h		;5841   ; Las cuatro casillas
	ld a,(0e003h)		;5844   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	bit 2,a		;5847   ; El bit 2 del cuadro...
	jp nz,borra_guion		;5849   ; ...las borra...
L_584C:
	jp pinta_guion		;584c   ; ...o las pinta: parpadean
pinta_las_cuatro_casillas:
	ld de,05854h		;584f   ; Aqui siempre se pintan
	jr L_584C		;5852

; ----------------------------------------------------------------------
; DATOS guion_de_las_cuatro_casillas: dos tramos de dos casillas en la tabla
;   de nombres, 0x3A2F y 0x3A4F: filas 17 y 18, columnas 15 y 16, o sea un
;   bloque de 2x2 en el centro. 0x5841 lo pinta y lo borra segun el bit 2 de
;   (0xE003), asi que parpadea; 1 guion(es), medidos con tools/formatos.py
;   0x5854..0x585e  (10 bytes)
DATA_guion_de_las_cuatro_casillas:
	defb 02fh,03ah,07dh,0f5h,0feh,04fh,03ah,07eh,0f6h,0ffh	; 5854  /:}..O:~..

; ----------------------------------------------------------------------
; DATOS rotulos_del_final: cuatro tramos que 0x5815 pinta de una vez, con el
;   alfabeto de la casa (la letra es el ASCII menos 0x20): "CONGRATULATIONS!"
;   en 0x3888, "THANK YOU" en 0x38CB, "FOR" en 0x390E y "YOUR BRAVERY!!" en
;   0x3949; 1 guion(es), medidos con tools/formatos.py
;   0x585e..0x5894  (54 bytes)
DATA_rotulos_del_final:
	defb 088h,038h,023h,02fh,02eh,027h,032h,021h,034h,035h,02ch,021h,034h,029h,02fh,02eh,033h,03bh,0feh,0cbh,038h,034h,028h,021h,02eh,02bh,000h,039h,02fh,035h,0feh,00eh,039h,026h,02fh,032h,0feh,049h,039h,039h,02fh,035h,032h,000h,022h,032h,021h,036h,025h,032h,039h,03bh,03bh,0ffh	; 585e  .8#/.'2!45,!4)/.3...84(!.+.9/5..9&/2.I99/52."2!6%29...

; ----------------------------------------------------------------------
; DATOS tabla_de_patrones_del_suelo_5894: parte (0x592F-0x597F del cartucho)
;   de tabla_de_patrones_del_suelo: ocho punteros; los carga 0x5AAC del
;   cartucho y van a la VRAM de patrones 0x3080 (con sus punteros recolocados)
;   0x5894..0x58e4  (80 bytes)
DATA_tabla_de_patrones_del_suelo_5894:
	defb 02ah,094h,076h,097h,0b4h,09ah,0bah,09ch,0cch,09eh,018h,0a1h,03fh,099h,007h,0a3h	; 5894  *.v.........?...
	defb 0cbh,096h,0beh,098h,059h,09ch,073h,09eh,091h,0a0h,069h,0a2h,095h,09ah,0e6h,0a3h	; 58a4  ....Y.s...i.....
	defb 062h,0a9h,0d5h,0a9h,07fh,0aah,03ch,0aah,0a3h,0a9h,027h,0aah,089h,0abh,07ch,0aah	; 58b4  b.....<...'...|.
	defb 0beh,0abh,06eh,0afh,07eh,0b3h,0a1h,0b1h,0eeh,0adh,06bh,0b1h,0e4h,0b5h,0f7h,0b2h	; 58c4  ..n.~.....k.....
	defb 0cch,0b6h,0ffh,0b6h,06bh,0b7h,028h,0b7h,0eeh,0b6h,025h,0b7h,07dh,0b7h,05dh,0b7h	; 58d4  ....k.(...%.}.].

; ======================================================================
; CODIGO 0x58e4..0x5a57  (371 bytes)
; ======================================================================


monta_la_pantalla_de_combate:
	ld hl,001f0h		;58e4   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Los colores del marco, en el primer tercio
	ld de,093a2h		;58e7   ; El mismo guion se usa dos veces: por eso se guarda
	push de			;58ea
	call vuelca_el_guion_con_destino_en_hl		;58eb   ; Volcar con el destino ya en HL
	ld hl,004f0h		;58ee   ; Y otra vez, medio tercio mas abajo
	pop de			;58f1
	call vuelca_el_guion_con_destino_en_hl		;58f2
	ld hl,021f0h		;58f5   ; Ahora los patrones del marco, mismo offset pero banco de 0x2000
	ld de,0934bh		;58f8
	call vuelca_el_guion_con_destino_en_hl		;58fb
	ld hl,00480h		;58fe   ; El segundo trozo del marco: color...
	ld de,09417h		;5901
	call vuelca_el_guion_con_destino_en_hl		;5904
	ld hl,02480h		;5907   ; ...y patron
	ld de,093cbh		;590a
	call vuelca_el_guion_con_destino_en_hl		;590d
	ld hl,01400h		;5910   ; Los iconos, dos veces en color
	ld de,05157h		;5913
	call vuelca_el_guion_con_destino_en_hl		;5916
	ld hl,017c0h		;5919
	ld de,05157h		;591c
	call vuelca_el_guion_con_destino_en_hl		;591f
	ld hl,03400h		;5922   ; Y una en patron
	ld de,05131h		;5925
	call vuelca_el_guion_con_destino_en_hl		;5928
	ld a,(0e2e0h)		;592b   ; El escenario que toca; se usa cinco veces, de ahi el `push`
	push af			;592e
	ld hl,058bch		;592f   ; Colores de la banda de arriba
L_5932:
	call lee_la_entrada_de_la_tabla		;5932
	push de			;5935
	ld hl,00260h		;5936   ; Van a 0x0260...
	call vuelca_el_guion_con_destino_en_hl		;5939
	pop de			;593c
	ld hl,00560h		;593d   ; ...y a 0x0560, que es donde caera el espejo
	call vuelca_el_guion_con_destino_en_hl		;5940
	pop af			;5943
	push af			;5944
	ld hl,058b4h		;5945   ; Patrones de la banda de arriba
	call lee_la_entrada_de_la_tabla		;5948
	ld hl,02260h		;594b   ; Solo una vez: al reflejo lo copia 0x59B2
	call vuelca_el_guion_con_destino_en_hl		;594e
	pop af			;5951
	push af			;5952
	ld hl,058cch		;5953   ; Colores de la banda del medio
	call lee_la_entrada_de_la_tabla		;5956
	push de			;5959
	ld hl,00880h		;595a   ; 0x0880 y 0x0C40: la misma distancia que la copia, 0x3C0
	call vuelca_el_guion_con_destino_en_hl		;595d
	pop de			;5960
	ld hl,00c40h		;5961
	call vuelca_el_guion_con_destino_en_hl		;5964
	pop af			;5967
	push af			;5968
	ld hl,058c4h		;5969   ; Patrones de la banda del medio
	call lee_la_entrada_de_la_tabla		;596c
	ld hl,02880h		;596f
	call vuelca_el_guion_con_destino_en_hl		;5972
	pop af			;5975
	push af			;5976
	ld hl,058dch		;5977   ; Colores de la banda de abajo
	call lee_la_entrada_de_la_tabla		;597a
	push de			;597d
	ld hl,013c0h		;597e   ; 0x13C0 y 0x1780, otra vez 0x3C0
	call vuelca_el_guion_con_destino_en_hl		;5981
	pop de			;5984
	ld hl,01780h		;5985
	call vuelca_el_guion_con_destino_en_hl		;5988
	pop af			;598b
	ld hl,058d4h		;598c   ; Patrones de la banda de abajo
	call lee_la_entrada_de_la_tabla		;598f
	ld hl,033c0h		;5992
	call vuelca_el_guion_con_destino_en_hl		;5995
	ld de,0b7ffh		;5998   ; El suelo de serie; 0x59F8 lo cambia por el de la ronda
	push de			;599b
	ld hl,01080h		;599c   ; Su color, las dos veces
	call vuelca_el_guion_con_destino_en_hl		;599f
	pop de			;59a2
	ld hl,01440h		;59a3
	call vuelca_el_guion_con_destino_en_hl		;59a6
	ld de,0b780h		;59a9   ; Y su patron, una
	ld hl,03080h		;59ac
	call vuelca_el_guion_con_destino_en_hl		;59af

; ----------------------------------------------------------------------
; ---------------------------------------------------------------------
; EL ESPEJO. Tres tramos de la tabla de patrones copiados sobre si
; mismos con los ocho bits del reves. No se refleja la pantalla: se
; reflejan los PATRONES, y los guiones de nombres usan esas copias
; donde les hace falta. El decorado NO es simetrico: pixel a pixel, en
; las filas 5-23 difieren 119, 102, 40 y 128 parejas de casillas de
; 304 en los cuatro decorados.
; ---------------------------------------------------------------------
; ---------------------------------------------------------------------
; ----------------------------------------------------------------------
espeja_el_decorado:
	ld hl,02200h		;59b2   ; La banda de arriba: 0x2200 -> 0x2500
	ld de,02500h		;59b5
	ld bc,00300h		;59b8   ; 0x300 bytes, o sea 96 patrones
	call copia_dando_la_vuelta		;59bb   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld hl,02880h		;59be   ; La del medio: 0x2880 -> 0x2C40
	ld de,02c40h		;59c1
	ld bc,003c0h		;59c4
	call copia_dando_la_vuelta		;59c7   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
L_59CA:
	ld hl,03080h		;59ca   ; Y el suelo: 0x3080 -> 0x3440
	ld de,03440h		;59cd
	ld bc,003c0h		;59d0
	call copia_dando_la_vuelta		;59d3   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,(0e002h)		;59d6   ; Con dos jugadores no hay nada mas que hacer
	bit 5,a		;59d9
	ret nz			;59db
	call el_escenario_de_la_ronda		;59dc   ; Escenario 3: ademas hay que poner el marcador de fase
	cp 003h		;59df
	ret nz			;59e1
	jp L_7BDB		;59e2
copia_dando_la_vuelta:
	call 0004ah		;59e5   ; BIOS RDVRM - Reads the content of VRAM | Leer el patron de origen
	call vuelve_los_bits		;59e8   ; Darle la vuelta a los ocho bits
	ex de,hl			;59eb
	call 0004dh		;59ec   ; BIOS WRTVRM - Writes data in VRAM | Y escribirlo en el destino
	ex de,hl			;59ef
	inc hl			;59f0
	inc de			;59f1
	dec bc			;59f2   ; Hasta agotar BC
	ld a,b			;59f3
	or c			;59f4
	jr nz,copia_dando_la_vuelta		;59f5
	ret			;59f7
pon_el_suelo_de_la_ronda:
	call el_escenario_de_la_ronda		;59f8   ; A = el escenario de esta ronda
	push af			;59fb   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld hl,058a4h		;59fc   ; Su suelo en color...
	call lee_la_entrada_de_la_tabla		;59ff
	push de			;5a02
	ld hl,01080h		;5a03   ; ...a 0x1080 y a 0x1440
	call vuelca_el_guion_con_destino_en_hl		;5a06
	pop de			;5a09
	ld hl,01440h		;5a0a
	call vuelca_el_guion_con_destino_en_hl		;5a0d
	pop af			;5a10
	ld hl,05894h		;5a11   ; ...y en patron
	call lee_la_entrada_de_la_tabla		;5a14
	ld hl,03080h		;5a17   ; A 0x3080, que 0x59CA reflejara a 0x3440
	call vuelca_el_guion_con_destino_en_hl		;5a1a
	jr L_59CA		;5a1d   ; Y a reflejar
sube_los_sprites_del_muneco:
	ld b,010h		;5a1f   ; Los dieciseis guiones de sprite
L_5A21:
	push bc			;5a21
	ld hl,05a67h		;5a22   ; La tabla de guiones...
	ld a,b			;5a25
	dec a			;5a26   ; ...que va de 0 a 15
	call lee_la_entrada_de_la_tabla		;5a27
	push de			;5a2a
	ld hl,05a87h		;5a2b   ; Y la de destinos, en paralelo
	ld a,b			;5a2e
	dec a			;5a2f
	call lee_la_entrada_de_la_tabla		;5a30
	ex de,hl			;5a33
	pop de			;5a34
	call vuelca_el_guion_con_destino_en_hl		;5a35   ; Volcar con el destino en HL
	pop bc			;5a38
	djnz L_5A21		;5a39
	ld hl,01a00h		;5a3b   ; Los patrones de 0x1A00...
	ld de,01910h		;5a3e   ; ...se espejan sobre 0x1910
	ld c,030h		;5a41   ; 0x30 sprites
	jp espeja_sprites		;5a43
sube_el_guion_de_sprite_suelto:
	ld de,0a738h		;5a46   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | El guion suelto, el que no pasa por tabla
	jr L_5A54		;5a49
sube_el_guion_del_pozo_de_la_ronda:
	call el_escenario_de_la_ronda		;5a4b   ; El escenario de la ronda...
	ld hl,05a57h		;5a4e   ; ...elige uno de los siete del pozo
	call lee_la_entrada_de_la_tabla		;5a51
L_5A54:
	jp guion_rle		;5a54   ; Se vuelca con el destino metido dentro

; ----------------------------------------------------------------------
; DATOS tabla_de_guiones_del_pozo_5A57: parte (0x5AF2-0x5B22 del cartucho) de
;   tabla_de_guiones_del_pozo: ocho punteros a los guiones de 0xA7E5 en
;   adelante; los carga 0x5AE9 del cartucho (con sus punteros recolocados)
;   0x5a57..0x5a87  (48 bytes)
DATA_tabla_de_guiones_del_pozo_5A57:
	defb 0e5h,0a7h,0e5h,0a7h,043h,0a8h,023h,0a9h,075h,0a8h,022h,0a8h,0a6h,0a8h,0eah,0a8h	; 5a57  ....C.#.u.".....
	defb 0f7h,0a3h,00eh,0a4h,028h,0a4h,03ch,0a4h,089h,0a4h,0d2h,0a4h,0eah,0a4h,0f4h,0a4h	; 5a67  ....(.<.........
	defb 03fh,0a5h,058h,0a5h,0ach,0a5h,015h,0a6h,063h,0a6h,0bah,0a6h,0c9h,0a6h,003h,0a7h	; 5a77  ?.X.....c.......

; ----------------------------------------------------------------------
; DATOS destinos_de_los_sprites: las dieciseis direcciones de VRAM, de 0x1A00
;   a 0x1EE0, todas dentro de los patrones de sprite (0x1800 por el registro
;   6)
;   0x5a87..0x5aa7  (32 bytes)
DATA_destinos_de_los_sprites:
	defw 01a00h,01a20h,01a40h,01a80h,01b00h,01b60h,01b80h,01ba0h	; 5a87
	defw 01c20h,01c40h,01ca0h,01d40h,01de0h,01e60h,01ea0h,01ee0h	; 5a97

; ======================================================================
; CODIGO 0x5aa7..0x5b49  (162 bytes)
; ======================================================================


pinta_la_fila_3_y_los_dos_nombres:
	ld de,05f6bh		;5aa7   ; La fila 3 del decorado
	call guion_rle		;5aaa   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	call pinta_los_contadores_de_vidas		;5aad   ; El contador de vidas
	jp L_43BF		;5ab0   ; Y los nombres de los dos que pelean
monta_el_decorado_o_la_oleada:
	ld a,(0e107h)		;5ab3   ; El modo de juego
	and 003h		;5ab6
	cp 003h		;5ab8
	ld a,(0e2e0h)		;5aba   ; El decorado que toca
	jr nz,monta_la_oleada		;5abd   ; Fuera del modo 3 son las oleadas
	push af			;5abf
	ld hl,05f63h		;5ac0   ; El decorado de arriba
	call lee_la_entrada_de_la_tabla		;5ac3   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld hl,038a0h		;5ac6   ; De la fila 5 para abajo
	call vuelca_el_guion_con_destino_en_hl		;5ac9
	pop af			;5acc
	and a			;5acd   ; Los decorados 0 y 3...
	jr z,L_5B3A		;5ace
	cp 003h		;5ad0
	jr z,L_5B3A		;5ad2   ; ...llevan ademas las dos filas de abajo
	ret			;5ad4

; ----------------------------------------------------------------------
; ---------------------------------------------------------------------
; UNA PANTALLA DE OLEADAS SON CUATRO BYTES. La tira de 0x5BE8 del cartucho trae ocho
; nibbles, cada nibble elige una figura de las treinta de 0x5BC9, y las
; ocho se pintan en fila de cuatro en cuatro columnas. Cada figura es
; una tira vertical de paisaje de cuatro casillas de ancho, hecha con
; las casillas del propio combate; las ocho seguidas hacen la pantalla.
; ----------------------------------------------------------------------
monta_la_oleada:
	push af			;5ad5
	ld hl,05b4dh		;5ad6   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Las cuatro tiras
	call lee_la_entrada_de_la_tabla		;5ad9   ; La que toque por decorado
	ld a,(0e060h)		;5adc   ; La fase...
	add a,a			;5adf   ; ...por cuatro: cada fase son cuatro bytes
	add a,a			;5ae0
	call suma_a_a_de		;5ae1
	pop af			;5ae4
	push af			;5ae5
	push de			;5ae6
	ld hl,05b85h		;5ae7   ; Y la tabla de figuras
	call lee_la_entrada_de_la_tabla		;5aea
	ex de,hl			;5aed
	pop de			;5aee
	pop af			;5aef
	push af			;5af0
	cp 002h		;5af1   ; El decorado 2...
	ld a,007h		;5af3   ; ...pinta en la fila 6 en vez de la 7
	jr nz,L_5AF9		;5af5
	ld a,006h		;5af7
L_5AF9:
	ld (0e170h),a		;5af9   ; Ahi va la fila
	ld c,000h		;5afc   ; Empezando por la columna 0
	ld b,008h		;5afe   ; Ocho figuras
L_5B00:
	push hl			;5b00
	push bc			;5b01
	push de			;5b02
	ld a,(de)			;5b03   ; El byte de la tira
	bit 0,b		;5b04   ; B cuenta de 8 a 1: con B par -la primera de cada pareja- se lee el nibble ALTO...
	jr nz,L_5B0C		;5b06
	rra			;5b08   ; ...y con B impar el bajo, tal cual
	rra			;5b09
	rra			;5b0a
	rra			;5b0b
L_5B0C:
	and 00fh		;5b0c   ; Ese nibble elige la figura
	call lee_la_entrada_de_la_tabla		;5b0e
	ld a,c			;5b11   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld (0e171h),a		;5b12   ; La columna
	call pinta_figura_sin_sprites		;5b15   ; Y a pintarla
	pop de			;5b18
	pop bc			;5b19
	bit 0,b		;5b1a   ; Cada dos figuras...
	jr z,L_5B1F		;5b1c
	inc de			;5b1e   ; ...se gasta un byte de la tira
L_5B1F:
	ld a,004h		;5b1f   ; Cuatro columnas de separacion
	add a,c			;5b21
	ld c,a			;5b22
	pop hl			;5b23
	djnz L_5B00		;5b24
	pop af			;5b26
	cp 002h		;5b27   ; En el decorado 2 no hay mas
	jr z,L_5B3A		;5b29
	ld hl,05b49h		;5b2b   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Y si no, la cabecera de la oleada
	call suma_a_a_hl		;5b2e
	ld a,(hl)			;5b31
	ld hl,038a0h		;5b32
	ld c,020h		;5b35
	call rellena_c_bytes_con_filvrm		;5b37
L_5B3A:
	ld hl,05e9dh		;5b3a   ; DISCO: cambia en monta_la_oleada; en el cartucho, `ld hl,05f38h / ld a,(0e2e0h) / call lee_la_entrada_de_la_tabla`
	ld a,(0e2e0h)		;5b3d
	call lee_la_entrada_de_la_tabla		;5b40
	ld hl,03aa0h		;5b43
	jp vuelca_el_guion_con_destino_en_hl		;5b46

; ----------------------------------------------------------------------
; DATOS cabecera_de_las_oleadas_5B49: parte (0x5BE4-0x5BF0 del cartucho) de
;   cabecera_de_las_oleadas: cuatro bytes que carga 0x5B2B (con sus punteros
;   recolocados)
;   0x5b49..0x5b55  (12 bytes)
DATA_cabecera_de_las_oleadas_5B49:
	defb 009h,006h,000h,04ch,055h,05bh,061h,05bh,079h,05bh,06dh,05bh	; 5b49  ...LU[a[y[m[

; ----------------------------------------------------------------------
; DATOS las_cuatro_tiras: doce bytes cada una: tres posiciones de cuatro
;   bytes, y cada byte son dos objetos
;   0x5b55..0x5b85  (48 bytes)
DATA_las_cuatro_tiras:
	defb 054h,044h,054h,067h,055h,054h,045h,056h,045h,045h,045h,045h	; 5b55  TDTgUTEVEEEE
	defb 023h,045h,001h,067h,001h,023h,045h,067h,045h,001h,067h,023h	; 5b61  #E.g.#EgE.g#
	defb 023h,054h,056h,077h,021h,023h,054h,056h,001h,021h,023h,054h	; 5b6d  #TVw!#TV.!#T
	defb 001h,023h,001h,023h,034h,050h,012h,033h,045h,001h,023h,045h	; 5b79  .#.#4P.3E.#E

; ----------------------------------------------------------------------
; DATOS tablas_de_figuras: cinco tablas seguidas: una de 4 punteros a las
;   otras y luego las de 8, 8, 8 y 6 figuras; las 34 entradas ocupan justo
;   hasta 0x5BC9, donde empieza la primera figura (con 54 bytes distintos del
;   cartucho)
;   0x5b85..0x5bc9  (68 bytes)
DATA_tablas_de_figuras:
	defb 08dh,05bh,09dh,05bh,0bdh,05bh,0adh,05bh,0c9h,05bh,0edh,05bh,013h,05ch,039h,05ch	; 5b85  .[.[.[.[.[.[.\9\	DISCO: datos distintos del cartucho (datos tablas_de_figuras) (desde 0x5B85, 8 bytes)
	defb 057h,05ch,077h,05ch,09dh,05ch,0c2h,05ch,0e7h,05ch,0f3h,05ch,001h,05dh,00dh,05dh	; 5b95  W\w\.\.\.\.\.].]
	defb 01eh,05dh,02ch,05dh,03bh,05dh,04eh,05dh,05eh,05dh,083h,05dh,09fh,05dh,0b8h,05dh	; 5ba5  .],].]N]^].].].]
	defb 0d9h,05dh,0f5h,05dh,011h,05eh,02bh,05eh,043h,05eh,05bh,05eh,06ch,05eh,07ch,05eh	; 5bb5  .].].^+^C^[^l^|^
	defb 082h,05eh,096h,05eh	; 5bc5

; ----------------------------------------------------------------------
; DATOS las_treinta_figuras: las figuras que se pintan en las oleadas, en el
;   formato de 0x675A: alto, ancho y las casillas con dos ordenes de RLE
;   -repetir y SECUENCIA ASCENDENTE-. Las treinta encajan una detras de otra y
;   la ultima acaba justo en 0x5F38 del cartucho, que es la siguiente
;   direccion que el codigo carga (desde 0x5BD5 del cartucho)
;   0x5bc9..0x5e9d  (724 bytes)
DATA_las_treinta_figuras:
	defb 00ah,004h,0e4h,04ch,0b0h,04fh,050h,051h,000h,010h,011h,018h,022h,023h,023h,022h,023h,028h,029h,028h,02fh,02dh,02fh,02fh,03bh,031h,02fh,031h,0e4h,049h,0e4h,000h,05ah,05ah,05bh,000h	; 5bc9  ...L.OPQ...."##"#()(/-//.1/1.I..ZZ[.
	defb 00ah,004h,0e4h,04ch,0b3h,04dh,04dh,053h,017h,016h,015h,016h,023h,010h,022h,000h,029h,022h,029h,028h,030h,031h,02fh,031h,02fh,031h,03dh,005h,0e4h,049h,000h,000h,053h,000h,000h,05ah,05ch,05ah	; 5bed  ...L.MMS....#.".)")(01/1/1=..I..S..Z\Z
	defb 00ah,004h,0e4h,04ch,0b3h,051h,0b1h,04dh,0f4h,017h,000h,022h,024h,024h,022h,029h,022h,02bh,031h,031h,034h,034h,005h,062h,042h,005h,049h,04ah,060h,049h,000h,056h,055h,056h,000h,05bh,05dh,0d3h	; 5c13  ...L.Q.M..."$$")"+1144.bB.IJ`I.VUV.[].
	defb 00ah,004h,0e4h,04ch,0e4h,04dh,0f3h,01fh,092h,000h,025h,026h,09ch,0e4h,02bh,038h,039h,0b0h,035h,043h,0bbh,005h,005h,0e4h,049h,0e5h,000h,05ah,0d2h,0d3h	; 5c39  ...L.M....%&..+89.5C....I..Z..
	defb 00ah,004h,0e4h,04ch,0e4h,04dh,01bh,08eh,01dh,01eh,089h,000h,089h,000h,0e4h,02bh,0f3h,035h,036h,0e3h,005h,043h,0e4h,049h,000h,000h,0cbh,000h,000h,0d2h,0d4h,0d2h	; 5c57  ...L.M.........+.56..C.I........
	defb 00ah,004h,0e4h,04ch,051h,0b1h,053h,0b1h,091h,090h,08fh,090h,09ch,000h,09ch,000h,0e4h,02bh,0ach,0afh,0aeh,0afh,0bbh,0bah,005h,005h,061h,0d8h,04ah,049h,0ceh,0cdh,0cch,000h,05bh,0d5h,0d2h,000h	; 5c77  ...LQ.S..........+........a.JI....[...
	defb 00ah,004h,0e4h,04ch,051h,0b1h,04dh,04dh,091h,090h,08dh,090h,089h,023h,022h,023h,029h,022h,028h,022h,0a9h,0a9h,02fh,02fh,0bbh,005h,031h,02fh,0e4h,049h,0cbh,0e3h,000h,0d4h,0d2h,0d3h,000h	; 5c9d  ...LQ.MM.....#"#)"("..//..1/.I.......
	defb 00ah,004h,0e4h,04ch,04dh,0b0h,0b3h,04dh,01dh,089h,08eh,08dh,023h,022h,010h,023h,029h,028h,0a1h,023h,02fh,02fh,0a5h,03ah,0a8h,0f4h,046h,049h,051h,052h,0e3h,000h,0c6h,000h,0d2h,0d2h,0d3h	; 5cc2  ...LM..M....#".#)(.#//.:..FIQR.......
	defb 005h,004h,0e8h,006h,05dh,0e6h,006h,088h,061h,05eh,062h,055h	; 5ce7  ....]...a^bU
	defb 005h,004h,0e9h,006h,063h,010h,092h,061h,0ceh,055h,000h,062h,0e3h,000h	; 5cf3  ....c..a.U.b..
	defb 003h,004h,0e4h,006h,053h,0aeh,0afh,056h,047h,043h,042h,0bfh	; 5d01  ....S..VGCB.
	defb 004h,004h,0e3h,006h,0aeh,04eh,0afh,0bbh,052h,042h,047h,017h,033h,000h,000h,055h,000h	; 5d0d  .....N..RBG.3..U.
	defb 003h,004h,056h,0bbh,006h,006h,052h,008h,053h,0aeh,097h,0bfh,039h,017h	; 5d1e  ..V...R.S...9.
	defb 004h,004h,006h,006h,058h,0e5h,006h,089h,061h,01ah,006h,0bfh,042h,0bfh,060h	; 5d2c  ....X...a...B.`
	defb 005h,004h,006h,006h,058h,0e5h,006h,011h,01ah,061h,012h,0abh,040h,043h,0bbh,000h,055h,000h,000h	; 5d3b  ....X....a..@C..U..
	defb 004h,004h,0e4h,006h,04fh,04eh,056h,0bbh,0b1h,033h,000h,0aah,0bfh,055h,000h,058h	; 5d4e  ....ONV..3...U.X
	defb 00ah,004h,0e4h,050h,051h,053h,055h,055h,013h,000h,045h,004h,016h,015h,019h,026h,02eh,02eh,02dh,02eh,091h,023h,017h,000h,033h,015h,015h,023h,0e3h,000h,019h,03dh,03dh,0e4h,000h,03dh,000h	; 5d5e  ...PQSUU..E....&..-..#..3..#...==..=.
	defb 00ah,004h,0e4h,050h,0e4h,055h,0e4h,004h,0e4h,027h,046h,029h,029h,02ah,0e4h,000h,017h,0e3h,000h,023h,024h,091h,015h,0e5h,000h,03dh,03eh,000h	; 5d83  ...P.U...'F))*.....#$....=>.
	defb 00ah,004h,0e4h,050h,0e4h,055h,0e4h,004h,0e4h,027h,000h,047h,0bfh,0a2h,0e9h,000h,091h,017h,016h,0e4h,000h,03dh,03eh,03dh,000h	; 5d9f  ...P.U...'.G.........=>=.
	defb 009h,004h,0e4h,050h,055h,055h,0b3h,0b1h,004h,0bdh,000h,000h,09eh,019h,000h,08fh,0a1h,0a0h,02eh,02dh,0e3h,000h,03dh,000h,016h,016h,08fh,019h,015h,015h,0e4h,000h,03dh	; 5db8  ...PUU.............-..=.........=
	defb 00ah,004h,056h,0b6h,050h,050h,000h,000h,04dh,0e5h,000h,03ah,015h,03ah,019h,02ch,02dh,02ch,02dh,0eah,000h,03eh,03dh,0e4h,000h,03dh,0e3h,000h	; 5dd9  ..V.PP..M..:.:.,-,-..>=..=..
	defb 009h,004h,050h,056h,0b6h,050h,051h,000h,000h,04dh,0e4h,000h,03ah,015h,091h,016h,02ch,02bh,02dh,02eh,000h,03dh,0e8h,000h,03dh,0e4h,000h,03dh	; 5df5  ..PV.PQ..M..:...,+-..=..=..=
	defb 009h,004h,0e4h,050h,051h,053h,055h,055h,000h,000h,045h,004h,015h,019h,091h,026h,02eh,02dh,02ch,02eh,0ebh,000h,03dh,03dh,0e3h,000h	; 5e11  ...PQSUU..E....&.-,...==..
	defb 009h,004h,0e4h,050h,0e4h,055h,0e4h,004h,0e4h,027h,0a0h,0e3h,048h,03dh,0e3h,03eh,0e4h,000h,03eh,0e4h,000h,03dh,000h,000h	; 5e2b  ...P.U...'..H=.>..>..=..
	defb 006h,004h,0f3h,064h,064h,064h,06ah,0cah,06bh,064h,065h,0cch,06fh,0d9h,0dah,0dbh,064h,064h,061h,067h,063h,0e3h,064h,060h	; 5e43  ...dddj.kde.o...ddagc.d`
	defb 006h,003h,067h,064h,064h,0f3h,06ch,0e3h,064h,065h,0ddh,0deh,068h,0d9h,061h,0e3h,064h	; 5e5b  ..gdd.l.de..h.a.d
	defb 006h,004h,0e8h,064h,06eh,067h,0cah,064h,064h,0ddh,064h,064h,0deh,062h,0e6h,064h	; 5e6c  ...dng.dd.dd.b.d
	defb 006h,003h,0e9h,064h,0e9h,064h	; 5e7c
	defb 006h,004h,064h,068h,069h,0c9h,064h,064h,070h,0d0h,064h,064h,071h,0d1h,064h,064h,05fh,0d7h,0e8h,064h	; 5e82  ..dhi.ddp.ddq.dd_..d
	defb 006h,003h,0c8h,0e8h,064h,0e9h,064h	; 5e96

; ----------------------------------------------------------------------
; DATOS tabla_de_las_dos_filas_de_abajo: cuatro punteros; la tabla cierra
;   justo en 0x5EA5, su entrada mas baja (con sus punteros recolocados)
;   0x5e9d..0x5ea5  (8 bytes)
DATA_tabla_de_las_dos_filas_de_abajo:
	defb 0a5h,05eh,0e7h,05eh,05eh,05fh,01ch,05fh	; 5e9d  .^.^^_._

; ----------------------------------------------------------------------
; DATOS guiones_de_las_dos_filas_de_abajo: los cuatro, en orden de direccion;
;   los cuatro vuelcan 64 casillas, o sea dos filas enteras; 4 guion(es),
;   medidos con tools/formatos.py
;   0x5ea5..0x5f63  (190 bytes)
DATA_guiones_de_las_dos_filas_de_abajo:
	defb 0c0h,078h,079h,078h,079h,078h,079h,078h,079h,078h,079h,078h,079h,078h,079h,078h,079h,078h,079h,078h,079h,078h,079h,078h,079h,078h,079h,078h,079h,078h,079h,078h,079h,07ah,07bh,07ah,07bh,07ah,07bh,07ah,07bh,07ah,07bh,07ah,07bh,07ah,07bh,07ah,07bh,07ah,07bh,07ah,07bh,07ah,07bh,07ah,07bh,07ah,07bh,07ah,07bh,07ah,07bh,07ah,07bh,000h	; 5ea5  .xyxyxyxyxyxyxyxyxyxyxyxyxyxyxyxyz{z{z{z{z{z{z{z{z{z{z{z{z{z{z{z{.
	defb 0a6h,006h,078h,079h,078h,078h,07ah,079h,078h,078h,078h,0f1h,006h,078h,006h,078h,079h,0f2h,078h,078h,006h,078h,078h,006h,006h,078h,079h,078h,006h,006h,006h,079h,078h,006h,006h,006h,07ah,07bh,07ch,00ch,006h,088h,07ah,006h,006h,006h,07ah,07bh,07ch,0f2h,006h,006h,000h	; 5ee7  ..xyxxzyxxx..x.xy.xx.xx..xyx...yx...z{|...z...z{|....
	defb 0c0h,078h,0f0h,079h,079h,0f0h,078h,0f0h,079h,079h,0f0h,078h,0f0h,079h,079h,0f0h,078h,0f0h,079h,079h,0f0h,078h,0f0h,079h,079h,0f0h,078h,0f0h,079h,079h,0f0h,078h,0f0h,07ah,07bh,07ch,0f4h,0f3h,07ah,07bh,07ch,0f4h,0f3h,07ah,07bh,07ch,0f4h,0f3h,07ah,07bh,07ch,0f4h,0f3h,07ah,07bh,07ch,0f4h,0f3h,07ah,07bh,07ch,0f4h,0f3h,07ah,07bh,000h	; 5f1c  .x.yy.x.yy.x.yy.x.yy.x.yy.x.yy.x.z{|..z{|..z{|..z{|..z{|..z{|..z{.
	defb 020h,078h,020h,079h,000h	; 5f5e

; ----------------------------------------------------------------------
; DATOS tabla_del_decorado_de_arriba: cuatro punteros; cierra en 0x5F6B... que
;   no es su entrada mas baja sino el guion que carga 0x5AA7, pegado delante
;   de las cuatro (con sus punteros recolocados)
;   0x5f63..0x5f6b  (8 bytes)
DATA_tabla_del_decorado_de_arriba:
	defb 07fh,05fh,07fh,060h,08dh,062h,095h,061h	; 5f63  ._.`.b.a

; ----------------------------------------------------------------------
; DATOS guion_de_la_fila_3: una fila entera de 32 casillas en 0x3860; lo
;   suelta 0x5AA7 con guion_rle, o sea con el destino metido dentro; 1
;   guion(es), medidos con tools/formatos.py
;   0x5f6b..0x5f7f  (20 bytes)
DATA_guion_de_la_fila_3:
	defb 060h,038h,004h,000h,081h,042h,009h,04bh,084h,006h,040h,041h,006h,009h,04bh,081h,0a2h,004h,000h,000h	; 5f6b  `8...B.K..@A..K.....

; ----------------------------------------------------------------------
; DATOS guiones_del_decorado_de_arriba: los cuatro de 0x5FFE del cartucho, en
;   orden de direccion; vuelcan 352, 352, 512 y 352 casillas y la cadena acaba
;   al byte en 0x63C9; 4 guion(es), medidos con tools/formatos.py
;   0x5f7f..0x63c9  (1098 bytes)
DATA_guiones_del_decorado_de_arriba:
	defb 020h,009h,020h,04ch,08bh,0b0h,04fh,050h,051h,0b3h,04dh,04dh,053h,0b3h,051h,0b1h,009h,04dh,086h,051h,0b1h,053h,0b1h,051h,0b1h,003h,04dh,0aah,0b0h,0b3h,04dh,000h,010h,011h,018h,017h,016h,015h,016h,017h,018h,019h,01ah,01bh,08eh,01dh,01eh,01fh,020h,021h,092h,091h,090h,08fh,090h,091h,090h,08dh,090h,01dh,089h,08eh,08dh,022h,023h,023h,022h,023h,010h,022h,003h,000h,002h,024h,09ch,000h,024h,011h,011h,000h,025h,026h,09ch,09ch,000h,09ch,000h,089h,023h,022h,023h,023h,022h,010h,023h,023h,028h,029h,028h,029h,022h,029h,028h,00fh,02bh,002h,029h,0a1h,022h,028h,022h,029h,028h,029h,023h,02fh,02dh,02fh,02fh,030h,031h,02fh,031h,031h,033h,034h,034h,035h,036h,037h,036h,038h,039h,0b0h,035h,0ach,037h,0aeh,0afh,0a9h,0a9h,004h,02fh,0a2h,0a5h,03ah,03bh,031h,02fh,031h,02fh,031h,03dh,03eh,03fh,040h,041h,042h,043h,005h,044h,045h,045h,0bch,005h,043h,0bbh,0bah,005h,005h,0bbh,005h,031h,02fh,0a8h,046h,047h,048h,00ah,049h,08dh,04ah,04bh,049h,04ch,04dh,04eh,0c6h,0c5h,0c4h,0c1h,04fh,0c3h,0c2h,007h,0c1h,082h,051h,052h,008h,000h,091h,053h,000h,054h,055h,056h,057h,058h,059h,0d1h,0d0h,0cfh,000h,0ceh,0cdh,0cch,000h,0cbh,006h,000h,09ah,050h,05ah,05ah,05bh,05ah,000h,05bh,05ah,05ah,05ch,000h,05bh,05dh,0d3h,05eh,05fh,000h,000h,0d7h,0d6h,0d3h,05bh,0d5h,05bh,0d2h,0d4h,003h,0d2h,084h,000h,0d2h,0d2h,0d3h,000h	; 5f7f   . L..OPQ.MMS.Q..M.Q.S.Q..M...M................. !............."##"#."...$..$...%&......#"##".##()()")(.+.)."(")()#/-//01/11344567689.5.7...../..:.1/1/1=>?@ABC.DEE..C......1/.FGH.I.JKILMN....O.....QR...S.TUVWXY............PZZ[Z.[ZZ\.[].^_.....[.[..........
	defb 024h,006h,094h,04dh,006h,006h,04eh,0aeh,04fh,050h,04fh,04eh,051h,0b1h,0aeh,04fh,0b1h,051h,008h,0b1h,0aeh,04fh,04eh,009h,006h,08fh,04dh,006h,006h,04eh,050h,051h,052h,008h,008h,053h,008h,008h,052h,008h,054h,003h,008h,08ch,0b2h,0b4h,008h,0b2h,008h,0b1h,0aeh,0b0h,0aeh,006h,006h,0adh,003h,006h,084h,010h,011h,008h,012h,003h,008h,0b3h,014h,015h,014h,008h,017h,014h,018h,019h,091h,090h,08ch,08fh,008h,08ch,08dh,008h,08ch,012h,008h,089h,088h,01ah,092h,089h,01ah,008h,008h,01ch,0bah,01eh,008h,008h,01fh,020h,021h,022h,023h,024h,025h,026h,027h,09dh,09ch,09bh,09ah,099h,098h,097h,008h,08ch,094h,007h,008h,09ah,03fh,000h,029h,029h,008h,03fh,02ah,02bh,02ch,02dh,02eh,02fh,030h,000h,000h,0a8h,0a7h,0a6h,0a5h,0a4h,0a3h,0a2h,0b7h,008h,0a1h,0b7h,005h,008h,08dh,031h,000h,0b2h,033h,034h,035h,033h,038h,037h,038h,039h,03ah,03bh,004h,000h,08bh,0b3h,0b2h,0b1h,0b0h,0afh,0b0h,0abh,0adh,034h,0aah,032h,004h,008h,08ch,03ch,000h,032h,03dh,03eh,03fh,040h,041h,042h,043h,000h,0bdh,006h,000h,08ah,045h,04dh,0bbh,0bah,0b9h,0b8h,0b7h,0b6h,046h,047h,004h,008h,08dh,0bfh,000h,0aah,03dh,048h,03ch,049h,051h,000h,04ch,000h,000h,04ch,004h,000h,081h,0c4h,003h,000h,094h,04dh,051h,0c1h,0b4h,0c0h,0b5h,0b8h,0a9h,008h,008h,031h,000h,000h,032h,049h,049h,051h,000h,0c5h,0c5h,00ch,000h,092h,052h,000h,04dh,0c9h,0c1h,0c1h,0b1h,047h,008h,031h,000h,0c4h,0bdh,058h,055h,056h,0cah,04ch,011h,000h,086h,0c4h,058h,059h,055h,045h,05bh,000h	; 607f  $..M..N.OPONQ..O.Q...ON...M..NPQR..S..R.T.......................................................... !"#$%&'.............?.)).?*+,-./0................1..34538789:............4.2...<.2=>?@ABC.....EM......FG......=H<IQ.L..L.......MQ........1..2IIQ......R.M....G.1...XUV.L....XYUE[.
	defb 020h,04ch,085h,001h,04dh,0afh,04fh,0afh,008h,050h,082h,04fh,0afh,004h,050h,084h,04fh,04dh,04dh,0afh,009h,050h,006h,001h,086h,04dh,051h,051h,0b1h,051h,0b1h,003h,001h,002h,051h,082h,0b1h,04dh,004h,001h,002h,051h,082h,053h,054h,005h,055h,016h,001h,086h,012h,001h,001h,015h,010h,043h,004h,004h,002h,015h,084h,017h,012h,018h,011h,006h,001h,091h,016h,001h,001h,08fh,001h,015h,001h,019h,001h,019h,091h,016h,015h,019h,091h,015h,026h,003h,027h,003h,001h,0a2h,017h,01bh,01ch,015h,012h,015h,016h,017h,01dh,08fh,015h,016h,015h,019h,001h,02bh,02ch,02ch,02bh,02dh,02eh,02eh,02dh,02ch,02eh,028h,029h,02ah,001h,001h,09bh,09bh,001h,015h,003h,001h,092h,015h,001h,017h,016h,030h,0a8h,030h,0a8h,030h,0a8h,030h,0a8h,030h,0a8h,030h,091h,023h,017h,006h,001h,083h,031h,032h,034h,003h,031h,096h,034h,031h,032h,035h,036h,037h,038h,039h,0b1h,039h,0b1h,039h,0b1h,039h,0b1h,039h,0b1h,033h,015h,091h,08eh,017h,004h,001h,083h,03ah,03bh,001h,003h,03ah,086h,001h,03ah,03bh,03ah,001h,03ch,003h,001h,088h,03dh,001h,03dh,03eh,03dh,001h,001h,03dh,003h,001h,084h,017h,08eh,012h,091h,006h,001h,082h,040h,041h,005h,001h,081h,03dh,005h,001h,081h,03dh,005h,001h,002h,03dh,003h,001h,084h,017h,091h,016h,012h,005h,001h,081h,042h,017h,001h,083h,017h,001h,017h,050h,001h,050h,001h,000h	; 6195   L..M.O..P.O..P.OMM..P...MQQ.Q....Q..M...Q.ST.U........C............................&.'..................+,,+-..-,.()*.............0.0.0.0.0.0.#....124.1.41256789.9.9.9.9.3.......:...:..:.:.<...=.=>=..=..........@A...=...=...=..........B......P.P..
	defb 002h,000h,084h,04ch,000h,04ch,000h,007h,04dh,086h,04eh,04fh,050h,051h,052h,053h,007h,04dh,084h,000h,0ach,000h,0ach,003h,000h,087h,054h,04ch,0b4h,04ch,000h,005h,055h,004h,056h,088h,057h,058h,059h,05ah,0bah,05bh,0b8h,05ch,004h,056h,090h,0b5h,005h,000h,0ach,054h,0ach,0b4h,000h,000h,05dh,04ch,0bdh,04ch,000h,005h,063h,003h,000h,08ah,05eh,05fh,005h,060h,061h,0c1h,062h,005h,0bfh,0beh,003h,000h,090h,0c3h,005h,000h,0ach,05dh,0ach,0bdh,000h,000h,010h,05dh,088h,05dh,000h,005h,05eh,003h,000h,08ah,011h,005h,012h,013h,014h,015h,016h,017h,005h,089h,003h,000h,087h,0d6h,005h,000h,0d5h,010h,0d5h,088h,003h,000h,09ch,05dh,000h,05dh,000h,005h,05eh,018h,019h,091h,01ah,01bh,01ch,01dh,01eh,01fh,020h,021h,005h,092h,019h,091h,090h,0d6h,005h,000h,0d5h,000h,0d5h,004h,000h,0fch,05dh,000h,05dh,000h,005h,022h,023h,024h,025h,026h,027h,028h,029h,02ah,02bh,02ch,02dh,005h,09eh,024h,025h,09bh,09ah,005h,000h,0d5h,000h,0d5h,000h,000h,02eh,02eh,05dh,02eh,05dh,02eh,02fh,030h,031h,032h,0aah,026h,033h,034h,035h,036h,037h,038h,039h,005h,09eh,032h,0aah,030h,031h,02fh,02eh,0d5h,02eh,0d5h,02eh,02eh,03ah,03ah,05dh,03ah,03bh,03ch,03dh,03eh,03fh,040h,0b8h,041h,042h,043h,044h,045h,046h,047h,048h,049h,04ah,040h,0b8h,03eh,03fh,03dh,0b4h,0b3h,03ah,0d5h,03ah,03ah,000h,000h,05dh,000h,000h,04bh,04ch,04dh,04eh,040h,0b8h,04fh,050h,051h,052h,053h,054h,055h,056h,057h,0c7h,040h,0b8h,04dh,04eh,04ch,0c3h,000h,000h,0d5h,004h,000h,089h,05dh,000h,03ch,005h,058h,005h,005h,059h,05ah,00ah,005h,090h,059h,05ah,005h,005h,058h,005h,0b4h,000h,0d5h,000h,000h,03ah,03ah,03bh,000h,05bh,016h,05ch,085h,0d3h,000h,0b3h,03ah,03ah,000h	; 628d  ...L.L..M.NOPQRS.M........TL.L..U.V.WXYZ.[.\.V.....T....]L.L..c...^_.`a.b..........].....].]..^..........................].]..^......... !..............].].."#$%&'()*+,-..$%...........].]./012.&3456789..2.01/......::]:.<=>?@.ABCDEFGHIJ@.>?=..:.::..]..KLMN@.OPQRSTUVW.@.MNL.......].<.X..YZ...YZ..X......::..[.\....::.

; ======================================================================
; CODIGO 0x63c9..0x63d1  (8 bytes)
; ======================================================================


reparte_la_subescena_del_enemigo:
	ld bc,(0e110h)		;63c9   ; La escena y la subescena del enemigo
	ld a,c			;63cd
	call reparte_por_tabla		;63ce   ; Repartir

; ----------------------------------------------------------------------
; DATOS tabla_de_subescenas_646c: 6 entradas, tras el `call reparte_por_tabla`
;   de 0x63CE; detras sigue la primera, 0x6478 del cartucho
;   0x63d1..0x63dd  (12 bytes)
DATA_tabla_de_subescenas_646c:
	defb 0ddh,063h,0e5h,063h,0f3h,063h,001h,064h,022h,064h,029h,064h	; 63d1  .c.c.c.d"d)d	DISCO: datos distintos del cartucho (datos tabla_de_subescenas_646c) (desde 0x63D1, 2 bytes)

; ======================================================================
; CODIGO 0x63dd..0x6423  (70 bytes)
; ======================================================================


L_63DD:
	ld a,(0e181h)		;63dd   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Esta agarrado?
	and a			;63e0
	ret nz			;63e1
	jp lee_lo_que_pide		;63e2   ; No: a lo suyo
L_63E5:
	ld hl,0e113h		;63e5   ; Su columna
L_63E8:
	ld a,(0e003h)		;63e8   ; El bit 1 del cuadro...
	bit 1,a		;63eb
	jr z,L_63F1		;63ed
	inc (hl)			;63ef   ; ...lo mueve a un lado...
	ret			;63f0
L_63F1:
	dec (hl)			;63f1   ; ...o al otro: tiembla
	ret			;63f2
L_63F3:
	ld hl,0e003h		;63f3   ; El contador de cuadros
	ld a,(hl)			;63f6
	bit 3,a		;63f7   ; Su bit 3 elige el fotograma
	ld b,010h		;63f9
	jr z,$+56		;63fb
	ld b,012h		;63fd
	jr $+52		;63ff
avanza_la_caida_del_jugador:
	ld a,(0e117h)		;6401   ; Hay un golpe en marcha?
	and a			;6404
	jp nz,arranca_la_orden_pedida		;6405
	ld hl,0e10eh		;6408   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Por que paso va la caida
	ld a,(hl)			;640b
	cp 006h		;640c   ; Pasado el sexto se acabo
	jp nc,L_6935		;640e
	ld de,06423h		;6411   ; Los seis fotogramas
	ld a,(hl)			;6414
	call suma_a_a_de		;6415
	ld a,(de)			;6418   ; El que toque
	ld (0e11dh),a		;6419
	ld a,009h		;641c   ; Nueve cuadros
	ld (0e117h),a		;641e
	inc (hl)			;6421   ; Y un paso mas
L_6422:
	ret			;6422

; ----------------------------------------------------------------------
; DATOS seis_por_0xe10e: 0x64AC del cartucho los indexa con (0xE10E), que va
;   de 0 a 5, y el que sale acaba en (0xE11D)
;   0x6423..0x6429  (6 bytes)
DATA_seis_por_0xe10e:
	defb 018h,006h,009h,014h,00ah,005h	; 6423

; ======================================================================
; CODIGO 0x6429..0x6442  (25 bytes)
; ======================================================================


L_6429:
	call aparca_los_dieciseis_sprites_si_no_vuela_nada		;6429   ; Aparcar los sprites
	ld a,087h		;642c   ; El muneco vuelve a 0x87
	ld (0e112h),a		;642e
	ld b,010h		;6431
L_6433:
	call elige_el_fotograma_segun_el_lado		;6433   ; Que fotograma le toca
	ld (0e118h),a		;6436
	ret			;6439
reparte_la_subescena_de_0xe130:
	ld bc,(0e130h)		;643a   ; La escena y la subescena
	ld a,c			;643e
	call reparte_por_tabla		;643f   ; Repartir

; ----------------------------------------------------------------------
; DATOS tabla_de_subescenas_64dd: 5 entradas, tras el `call reparte_por_tabla`
;   de 0x643F; detras sigue la primera, 0x644C
;   0x6442..0x644c  (10 bytes)
DATA_tabla_de_subescenas_64dd:
	defb 04ch,064h,05ch,064h,062h,064h,078h,064h,0aeh,064h	; 6442  Ld\dbdxd.d	DISCO: datos distintos del cartucho (datos tabla_de_subescenas_64dd) (desde 0x6444, 2 bytes)

; ======================================================================
; CODIGO 0x644c..0x64a8  (92 bytes)
; ======================================================================


L_644C:
	ld a,(0e107h)		;644c   ; El modo de juego
	and 003h		;644f
	dec a			;6451
	dec a			;6452
	jp z,decide_el_siguiente		;6453   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | El modo 2: la coreografia
	call mueve_lo_agarrado_o_reparte		;6456   ; Si no, mover al enemigo
	jp L_7EF2		;6459
L_645C:
	ld hl,0e133h		;645c   ; Su fila
	jp L_63E8		;645f   ; Y hacerla temblar
L_6462:
	ld a,014h		;6462   ; El fotograma 0x14
	ld (0e138h),a		;6464
aparca_los_dieciseis_sprites_si_no_vuela_nada:
	ld a,(0e180h)		;6467   ; Hay algo volando?
	and a			;646a
	ret nz			;646b
	ld a,0e0h		;646c   ; Entonces aparcar los sprites...
	ld hl,0e1e0h		;646e
	ld b,010h		;6471   ; ...los dieciseis
escribe_seguidas:		; B bytes iguales a A, seguidos desde (HL)
	ld (hl),a			;6473   ; Un byte
	inc hl			;6474
	djnz escribe_seguidas		;6475
	ret			;6477
L_6478:
	ld a,(0e137h)		;6478   ; Hay golpe en marcha?
	and a			;647b
	jp nz,L_7CA5		;647c   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Si: seguirlo
	ld hl,0e10fh		;647f   ; Por que paso va
	ld a,(hl)			;6482
	cp 006h		;6483   ; Pasado el sexto...
	jr c,L_6490		;6485
	ld a,(0e11fh)		;6487   ; ...manda el lado
	ld (0e134h),a		;648a
	jp L_7D49		;648d   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
L_6490:
	ld de,064a8h		;6490   ; Los seis pares
	ld a,(hl)			;6493   ; El que toque
	call suma_a_a_de		;6494
	ld a,(de)			;6497
	and 0f0h		;6498   ; El nibble alto...
	jr z,L_649D		;649a
	inc a			;649c   ; ...mas uno si no es cero
L_649D:
	ld (0e134h),a		;649d   ; Es la orden
	ld a,(de)			;64a0   ; Y el nibble bajo...
	and 00fh		;64a1
	call arranca_el_golpe_de_siete_cuadros		;64a3   ; ...la mueve
	inc (hl)			;64a6   ; Un paso mas
	ret			;64a7

; ----------------------------------------------------------------------
; DATOS seis_pares_de_nibbles: 0x652B del cartucho los indexa; del byte que
;   saca, el nibble alto va a (0xE134) y el bajo se usa aparte
;   0x64a8..0x64ae  (6 bytes)
DATA_seis_pares_de_nibbles:
	defb 014h,005h,013h,004h,015h,003h	; 64a8

; ======================================================================
; CODIGO 0x64ae..0x65c9  (283 bytes)
; ======================================================================


L_64AE:
	ld a,001h		;64ae   ; Arrancar el golpe
	ld (0e137h),a		;64b0
	ret			;64b3

; ----------------------------------------------------------------------
; ---------------------------------------------------------------------
; SE TOCAN DOS CAJAS? IX trae la caja que ataca -x, y y su radio- y HL
; la lista de hasta TRES cajas del otro. Cada caja son cuatro bytes:
; alto, algo, ancho y algo. Devuelve cero si no hay toque.
; ----------------------------------------------------------------------
se_tocan:
	ld a,(0e10bh)		;64b4   ; Hay algo que lo impida?
	and a			;64b7
	jr nz,L_6502		;64b8
	ld a,(0e100h)		;64ba   ; El jugador esta en pie?
	and a			;64bd
	jr z,L_6502		;64be
	ld b,003h		;64c0   ; Tres cajas
L_64C2:
	push hl			;64c2
	push bc			;64c3
	ld b,(hl)			;64c4   ; El alto de esta
	ld a,(hl)			;64c5
	inc hl			;64c6
	inc hl			;64c7
	and a			;64c8   ; Un cero quiere decir "no hay caja"
	jr z,L_64FA		;64c9
	add a,(hl)			;64cb   ; Mas el ancho: el borde derecho
	ld c,a			;64cc
	dec hl			;64cd
	ld d,(hl)			;64ce   ; Y lo mismo por el otro eje
	ld a,(hl)			;64cf
	inc hl			;64d0
	inc hl			;64d1
	add a,(hl)			;64d2
	ld e,a			;64d3
	ld a,(ix+000h)		;64d4   ; La x de la caja que ataca...
	sub (ix+002h)		;64d7   ; ...menos su radio
	jr c,L_64FA		;64da   ; Se sale por abajo: no toca
	cp c			;64dc   ; Y por arriba tampoco
	jr nc,L_64FA		;64dd
	add a,(ix+002h)		;64df   ; Dos radios: el otro borde
	add a,(ix+002h)		;64e2
	cp b			;64e5   ; Comparado con el alto
	jr c,L_64FA		;64e6
	ld a,(ix+001h)		;64e8   ; Ahora el otro eje
	sub (ix+002h)		;64eb
	cp e			;64ee
	jr nc,L_64FA		;64ef
	add a,(ix+002h)		;64f1
	add a,(ix+002h)		;64f4
	cp d			;64f7
	jr nc,L_6505		;64f8   ; Todo cuadra: hay toque
L_64FA:
	pop bc			;64fa
	pop hl			;64fb
	inc hl			;64fc   ; La caja siguiente, cuatro bytes mas alla
	inc hl			;64fd
	inc hl			;64fe
	inc hl			;64ff
	djnz L_64C2		;6500
L_6502:
	and 000h		;6502   ; Devolver cero: no hay toque
	ret			;6504
L_6505:
	pop bc			;6505
	pop hl			;6506
L_6507:
	or 001h		;6507
	ret			;6509
mira_si_llego_a_su_sitio:
	ld d,(hl)			;650a
mira_si_esta_dentro_de_la_caja_de_once:
	inc hl			;650b   ; La otra coordenada
	ld e,(hl)			;650c
	ld a,(0e10bh)		;650d   ; Hay algo que lo impida?
	cp 001h		;6510
	jr z,L_6502		;6512
	ld a,d			;6514   ; Dos de margen por arriba...
	add a,002h		;6515
	ld d,a			;6517
	add a,00bh		;6518   ; ...y once de ancho
	ld h,a			;651a
	ld a,e			;651b   ; Lo mismo por el otro eje
	add a,002h		;651c
	ld e,a			;651e
	add a,00bh		;651f
	ld l,a			;6521
	push hl			;6522
	ld hl,0e12ch		;6523   ; La coordenada del jugador
	ld b,(hl)			;6526
	inc hl			;6527
	ld c,(hl)			;6528
	pop hl			;6529
	ld a,b			;652a   ; Vale cero?
	and a			;652b
	jr z,L_6502		;652c
	cp d			;652e   ; Se sale por un lado...
	jr c,L_6502		;652f
	cp h			;6531   ; ...o por el otro
	jr nc,L_6502		;6532
	ld a,c			;6534   ; Y ahora el otro eje
	cp e			;6535
	jr c,L_6502		;6536
	cp l			;6538
	jr nc,L_6502		;6539
	jr L_6507		;653b   ; Dentro: si toca

; ----------------------------------------------------------------------
; ---------------------------------------------------------------------
; LAS DOS BARRAS DE ENERGIA. Cada una son nueve casillas y cada casilla
; cuatro puntos, de ahi el `sub 4` repetido de 0x6582. Se pintan una
; hacia un lado y la otra hacia el otro, y el bit 0 de B es lo que
; decide cual.
; ----------------------------------------------------------------------
pinta_las_barras:
	ld de,0e101h		;653d   ; La barra del jugador 1
	ld hl,0e108h		;6540   ; Y su aviso
	call pita_si_queda_poca_barra		;6543   ; Pitar si esta a punto de acabarse
	ld hl,0e100h		;6546   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Lo que hay que pintar
	call recorta_la_barra_al_tope		;6549   ; Ha cambiado?
	jr c,L_6556		;654c   ; No: nada que hacer
	ld hl,03872h		;654e   ; Donde va la barra
	ld b,000h		;6551   ; B = 0: hacia un lado
	call elige_las_casillas_de_la_barra		;6553
L_6556:
	ld de,0e103h		;6556   ; La del jugador 2
	ld hl,0e109h		;6559
	ld a,(0e002h)		;655c   ; Solo si hay dos jugadores
	bit 5,a		;655f
	jr z,L_6566		;6561
	call pita_si_queda_poca_barra		;6563
L_6566:
	ld hl,0e102h		;6566   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	call recorta_la_barra_al_tope		;6569
	ret c			;656c
	ld b,001h		;656d   ; B = 1: hacia el otro
	ld hl,0386dh		;656f   ; Y en otra fila
elige_las_casillas_de_la_barra:
	cp 00dh		;6572   ; Menos de 13 puntos...
	ld de,065ceh		;6574   ; ...casillas de cifra alta...
	jr nc,L_657C		;6577   ; DISCO: al gancho en vez de `jr nc,L_6617`
	ld de,065c9h		;6579   ; ...o de cifra baja
L_657C:
	ld c,000h		;657c   ; C = cuantas casillas llenas
L_657E:
	cp 004h		;657e   ; Cuatro puntos por casilla
	jr c,L_6587		;6580
	sub 004h		;6582   ; Uno menos...
	inc c			;6584   ; ...y una casilla mas
	jr L_657E		;6585
L_6587:
	push af			;6587
	ld a,c			;6588
	and a			;6589   ; Ninguna llena?
	jr z,L_659A		;658a
	push bc			;658c
	bit 0,b		;658d   ; Si la barra va al reves...
	jr z,L_6595		;658f
	ld a,l			;6591   ; ...restar en vez de sumar
	sub c			;6592
	inc a			;6593
	ld l,a			;6594
L_6595:
	ld a,(de)			;6595   ; La casilla de "lleno"
	call rellena_c_bytes_con_filvrm		;6596   ; C veces
	pop bc			;6599
L_659A:
	pop af			;659a
	and a			;659b   ; Lo que sobra
	jr nz,L_65A0		;659c
	ld a,004h		;659e   ; Cero cuenta como cuatro
L_65A0:
	call suma_a_a_de		;65a0   ; Y elige la casilla del resto
	ld a,c			;65a3
	cp 009h		;65a4   ; Con nueve llenas se acabo
	ret z			;65a6
	and a			;65a7
	jr z,L_65B1		;65a8
	inc a			;65aa   ; Ajustar la posicion...
	bit 0,b		;65ab   ; ...segun el lado
	call z,suma_a_a_hl		;65ad
	dec l			;65b0
L_65B1:
	ld a,(de)			;65b1
	bit 0,b		;65b2
	jr z,L_65B8		;65b4
	add a,060h		;65b6   ; En el lado de la derecha las casillas van 0x60 mas alla
L_65B8:
	jp 0004dh		;65b8   ; BIOS WRTVRM - Writes data in VRAM | Escribirla
recorta_la_barra_al_tope:
	ld a,(de)			;65bb   ; La barra
	cp 024h		;65bc   ; El tope son 0x24 puntos
	jr c,L_65C3		;65be
	ld a,024h		;65c0
	ld (de),a			;65c2
L_65C3:
	cp (hl)			;65c3   ; Ya esta donde tiene que estar?
	ret c			;65c4
	ret z			;65c5
	dec a			;65c6   ; Si no, acercarla de uno en uno
	ld (de),a			;65c7
	ret			;65c8

; ----------------------------------------------------------------------
; DATOS casillas_de_una_cifra_baja: cinco; 0x6614 del cartucho las elige
;   cuando el numero no llega a 13
;   0x65c9..0x65ce  (5 bytes)
DATA_casillas_de_una_cifra_baja:
	defb 047h,044h,045h,046h,043h	; 65c9

; ----------------------------------------------------------------------
; DATOS casillas_de_una_cifra_alta: las otras cinco, desde 0x6574
;   0x65ce..0x65d3  (5 bytes)
DATA_casillas_de_una_cifra_alta:
	defb 04bh,048h,049h,04ah,043h	; 65ce

; ======================================================================
; CODIGO 0x65d3..0x6887  (692 bytes)
; ======================================================================


pita_si_queda_poca_barra:
	ld a,(de)			;65d3   ; Le queda poca?
	cp 00dh		;65d4
	ret nc			;65d6   ; Todavia no
	ld a,(hl)			;65d7   ; Ya avisado?
	and a			;65d8
	ret nz			;65d9
	ld a,(0e10bh)		;65da   ; Hay algo que lo impida?
	and a			;65dd
	ret nz			;65de
	ld a,097h		;65df   ; Marcar que ya se aviso
	ld (hl),a			;65e1
	jp 0c829h		;65e2   ; DISCO: al gancho (suena) en vez de `jp pide_pieza_si_la_escena_lo_permite` | Y pitar
mira_si_alguna_barra_llego_a_cero:
	ld a,(0e10bh)		;65e5   ; Hay algo que lo impida?
	and a			;65e8
	ret nz			;65e9
	ld de,0e101h		;65ea   ; La barra del jugador 1
	ld b,003h		;65ed   ; Su escena de "muerto"
	call tira_al_suelo_si_la_barra_esta_a_cero		;65ef
	ld de,0e103h		;65f2   ; La del 2
	ld b,002h		;65f5
tira_al_suelo_si_la_barra_esta_a_cero:
	ld a,(de)			;65f7   ; Le queda algo?
	and a			;65f8
	ret nz			;65f9   ; Si: sigue vivo
	ld a,b			;65fa
	jp L_51E9		;65fb   ; Y si no, a la escena de caerse
anima_el_destello:
	ld hl,0e183h		;65fe   ; La cuenta del destello
	ld a,(hl)			;6601
	and a			;6602   ; No hay
	jr z,L_660B		;6603
	dec (hl)			;6605   ; Una menos
	cp 020h		;6606   ; Por debajo de 0x20 hay que animarlo
	jr c,L_6611		;6608
	ret			;660a
L_660B:
	ld a,0e0h		;660b   ; Se acabo: aparcar su sprite
	ld (0e1e0h),a		;660d
	ret			;6610
L_6611:
	ld a,(0e002h)		;6611   ; Con dos jugadores no
	bit 5,a		;6614
	jr nz,L_6624		;6616
	ld a,(0e102h)		;6618   ; Le queda barra al otro?
	and a			;661b
	jr z,L_6624		;661c
	ld a,(0e180h)		;661e   ; Y de quien es el tanteo?
	and a			;6621
	jr nz,L_6627		;6622
L_6624:
	xor a			;6624   ; Nada que hacer
	ld (hl),a			;6625
	ret			;6626
L_6627:
	ld hl,0e1e0h		;6627   ; Los atributos del destello
	ld a,(0e155h)		;662a   ; La columna del jugador...
	sub 010h		;662d   ; ...dieciseis a la izquierda
	ld (hl),a			;662f
	inc hl			;6630
	inc hl			;6631
	ld a,0cch		;6632   ; Casilla 0xCC
	ld (hl),a			;6634
	inc hl			;6635
	ld a,00fh		;6636   ; Y color 0x0F
	ld (hl),a			;6638
	ret			;6639

; ----------------------------------------------------------------------
; ======================================================================
; PINTAR UNA FIGURA DE CASILLAS
; ======================================================================
; Entra con DE en la figura y la posicion ya puesta en (0xE170) fila y
; (0xE171) columna. La figura se descomprime entera a 0xE480 y de ahi
; se sube a la tabla de nombres fila a fila, recortando lo que se salga
; por los lados.
; (0xE176) dice si esto pinta o BORRA: con 0xFF sube el dibujo con
; LDIRVM, y con 0 rellena de unos con FILVRM.
; ======================================================================
; ======================================================================
; ----------------------------------------------------------------------
borra_la_figura:
	xor a			;663a   ; A = 0: la marca de borrar
	jr L_663F		;663b
pinta_la_figura:
	ld a,0ffh		;663d   ; A = 0xFF: la de pintar
L_663F:
	ld (0e176h),a		;663f   ; Queda apuntado para 0x6698
	push ix		;6642
	call monta_las_cuatro_cajas		;6644   ; Monta las cuatro cajas y deja DE en el alto
	pop ix		;6647
	ld a,(de)			;6649   ; B = el alto
	ld b,a			;664a
	inc de			;664b
	ld a,(de)			;664c   ; C = el ancho
	ld c,a			;664d
	ld (0e172h),bc		;664e   ; (0xE172) = ancho y (0xE173) = alto, por el orden del `ld (nn),bc`
	inc de			;6652   ; DE ya apunta a las ordenes de la figura
	call descomprime_la_figura		;6653   ; Descomprimirla a 0xE480
pon_la_figura_en_la_pantalla:
	ld hl,0e170h		;6656   ; La fila
	ld a,(hl)			;6659
	and a			;665a
	ld hl,03800h		;665b   ; El principio de la tabla de nombres
	jr z,L_6669		;665e   ; Fila 0: no hay que bajar nada -y es la excepcion, porque el `dec a` de abajo hace que las demas caigan UNA FILA MAS ARRIBA de la pedida-
	dec a			;6660
	ld b,a			;6661
L_6662:
	ld a,020h		;6662   ; Bajar una fila son 32 casillas
	call suma_a_a_hl		;6664
	djnz L_6662		;6667
L_6669:
	ld a,(0e171h)		;6669   ; Ahora la columna
	ld b,a			;666c
	and a			;666d   ; Si es negativa, la figura asoma por la izquierda
	jp p,L_667D		;666e
	add a,c			;6671   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Lo que queda dentro es ancho + columna
	ret nc			;6672   ; Si no queda nada, no se pinta
	ret z			;6673
	ld b,a			;6674   ; B = las casillas que se ven
	ld a,c			;6675
	sub b			;6676
	call suma_a_a_de		;6677   ; Saltarse en la figura las que se salen
	ld c,b			;667a   ; C = el ancho recortado
	jr vuelca_una_fila		;667b
L_667D:
	cp 020h		;667d   ; Columna 32 o mas: fuera de la pantalla
	ret nc			;667f
	add a,c			;6680   ; Se sale por la derecha?
	sub 020h		;6681
	jr nc,L_668B		;6683
	ld a,b			;6685   ; No: la fila entera, desplazada
	call suma_a_a_hl		;6686
	jr vuelca_una_fila		;6689
L_668B:
	sub c			;668b   ; Si: solo hasta el borde
	neg		;668c
	ld c,a			;668e
	ld a,b			;668f   ; Y desplazar HL a la columna
	call suma_a_a_hl		;6690
vuelca_una_fila:
	ld (0e174h),de		;6693   ; Guardar por donde va la figura
	push bc			;6697
	ld a,(0e176h)		;6698   ; Pintar o borrar?
	and a			;669b
	jr z,L_66A3		;669c
	call vuelca_c_bytes_con_ldirvm		;669e   ; Pintar: subir C casillas con LDIRVM
	jr L_66A8		;66a1   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
L_66A3:
	ld a,001h		;66a3   ; Borrar: rellenar de unos con FILVRM
	call rellena_c_bytes_con_filvrm		;66a5
L_66A8:
	pop bc			;66a8
	ld a,(0e173h)		;66a9   ; Una fila menos
	dec a			;66ac
	ld (0e173h),a		;66ad
	ret z			;66b0   ; Cuando se agotan, listo
	ld a,(0e172h)		;66b1   ; Avanzar la figura el ancho SIN recortar
	ld de,(0e174h)		;66b4
	call suma_a_a_de		;66b8
	ld a,020h		;66bb   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Y bajar una fila en la pantalla
	call suma_a_a_hl		;66bd
	jr vuelca_una_fila		;66c0
pinta_figura_sin_sprites:
	ld a,0ffh		;66c2   ; Siempre pinta; esta no borra nunca
	ld (0e176h),a		;66c4
	ld a,(de)			;66c7   ; B = el alto
	ld b,a			;66c8
	inc de			;66c9
	ld a,(de)			;66ca   ; C = el ancho
	ld c,a			;66cb
	ld (0e172h),bc		;66cc
	inc de			;66d0   ; DE, en las ordenes
	ld hl,0e480h		;66d1   ; El descomprimido va a 0xE480
	push bc			;66d4
	push hl			;66d5
	call cuenta_las_casillas_y_lee_repitiendo		;66d6   ; Con el lector que REPITE el byte, no el que pone ceros
	pop de			;66d9   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	pop bc			;66da
	jp pon_la_figura_en_la_pantalla		;66db   ; Y a pintar por el camino de siempre

; ----------------------------------------------------------------------
; La remision del fotograma impar: si el indice es impar, lo que hay en
; (HL) no es el dibujo sino un puntero al de al lado.
; ----------------------------------------------------------------------
sigue_la_remision:
	ld a,(ix+000h)		;66de   ; El indice del fotograma
	bit 0,a		;66e1   ; Par: no hay remision que seguir
	ret z			;66e3
	ld e,(hl)			;66e4   ; Impar: la palabra es la direccion del dibujo bueno
	inc hl			;66e5
	ld d,(hl)			;66e6
	ex de,hl			;66e7
	ret			;66e8
descomprime_la_figura:
	push bc			;66e9
	ld hl,0e480h		;66ea   ; El buffer de la figura
	call cuenta_las_casillas_y_lee_a_ceros		;66ed   ; Descomprimir alto*ancho casillas
	pop bc			;66f0
	push bc			;66f1
	ld a,(ix+000h)		;66f2   ; Otra vez el indice
	bit 0,a		;66f5   ; Si es impar hay que darle la vuelta
	ld de,0e480h		;66f7
	ld hl,0e500h		;66fa
	jr z,L_6705		;66fd
	call espeja_la_figura		;66ff   ; Espejarla en 0xE500
	ld de,0e500h		;6702   ; Y pintar la espejada
L_6705:
	pop bc			;6705
	ret			;6706
cuenta_las_casillas_y_lee_a_ceros:
	xor a			;6707
L_6708:
	add a,c			;6708
	djnz L_6708		;6709
	ld b,a			;670b

; ----------------------------------------------------------------------
; ---------------------------------------------------------------------
; EL LECTOR DE FIGURAS DE LOS ENEMIGOS. B trae alto*ancho y el bucle
; corta en cuanto lo agota, aunque sea a media orden. Su hermano de
; y ocupa dos, y aqui escribe CEROS y ocupa uno.
; ----------------------------------------------------------------------
lee_figura_a_ceros:
	ld a,(de)			;670c   ; La orden
	cp 0f0h		;670d   ; 0xF0..0xFF: secuencia ascendente
	jr c,L_6721		;670f
	and 00fh		;6711   ; Cuantas
	ld c,a			;6713
	inc de			;6714
	ld a,(de)			;6715   ; Y desde que casilla
L_6716:
	ld (hl),a			;6716   ; Escribirla
	inc hl			;6717
	inc a			;6718   ; La siguiente es una mas
	dec b			;6719   ; Una casilla menos del total
	ret z			;671a   ; Se acabo la figura
	dec c			;671b   ; Y una menos de la orden
	jr nz,L_6716		;671c
	inc de			;671e   ; Saltarse el byte del valor
	jr lee_figura_a_ceros		;671f
L_6721:
	cp 0e0h		;6721   ; 0xE0..0xEF: ceros
	jr c,L_6733		;6723
	and 00fh		;6725
	ld c,a			;6727
L_6728:
	ld (hl),000h		;6728   ; Un cero
	inc hl			;672a
	dec b			;672b   ; Una casilla menos
	ret z			;672c   ; Se acabo
	dec c			;672d   ; Y una menos de la orden
	jr nz,L_6728		;672e
	inc de			;6730   ; Esta orden NO gasta byte de valor
	jr lee_figura_a_ceros		;6731
L_6733:
	ld a,(de)			;6733   ; Y si no, una casilla suelta
	ld (hl),a			;6734
	inc de			;6735
	inc hl			;6736
	djnz lee_figura_a_ceros		;6737   ; Hasta agotar el total
	ret			;6739
espeja_la_figura:
	ld a,c			;673a   ; Al final de la fila
	dec a			;673b
	call suma_a_a_de		;673c   ; Retroceder hasta ahi
	push de			;673f
	push bc			;6740
L_6741:
	ld a,(de)			;6741   ; La casilla de origen
	cp 010h		;6742   ; Las casillas por debajo de 0x10 no se espejan
	jr c,L_674E		;6744
	cp 088h		;6746   ; Y de 0x88 en adelante...
	jr c,L_674C		;6748
	add a,010h		;674a   ; ...llevan 0x10 mas
L_674C:
	add a,078h		;674c   ; El espejo de una casilla esta 0x78 mas alla
L_674E:
	ld (hl),a			;674e   ; Escribirla
	inc hl			;674f
	dec de			;6750   ; Leyendo del reves
	dec c			;6751   ; Toda la fila
	jr nz,L_6741		;6752
	pop bc			;6754
	pop de			;6755
	inc de			;6756   ; Y a la fila siguiente
	djnz espeja_la_figura		;6757   ; Todas
	ret			;6759

; ----------------------------------------------------------------------
; es igual salvo en el 0xE0..0xEF: alli repite el byte de detras
; ----------------------------------------------------------------------
cuenta_las_casillas_y_lee_repitiendo:
	xor a			;675a
L_675B:
	add a,c			;675b
	djnz L_675B		;675c
	ld b,a			;675e
lee_figura_repitiendo:
	ld a,(de)			;675f   ; La orden
	cp 0f0h		;6760   ; 0xF0..0xFF: secuencia ascendente
	jr c,L_6774		;6762
	and 00fh		;6764   ; Cuantas
	ld c,a			;6766
	inc de			;6767
	ld a,(de)			;6768   ; Y desde que casilla
L_6769:
	ld (hl),a			;6769   ; Escribirla
	inc hl			;676a
	inc a			;676b   ; La siguiente es una mas
	dec b			;676c   ; Una casilla menos del total
	ret z			;676d   ; Se acabo
	dec c			;676e
	jr nz,L_6769		;676f
	inc de			;6771   ; Saltarse el byte del valor
	jr lee_figura_repitiendo		;6772
L_6774:
	cp 0e0h		;6774   ; 0xE0..0xEF: repetir
	jr c,L_6787		;6776
	and 00fh		;6778   ; Cuantas veces
	ld c,a			;677a
	inc de			;677b
	ld a,(de)			;677c   ; Y que byte: AQUI SI hay valor
L_677D:
	ld (hl),a			;677d   ; Escribirlo
	inc hl			;677e
	dec b			;677f   ; Una menos
	ret z			;6780   ; Se acabo
	dec c			;6781
	jr nz,L_677D		;6782
	inc de			;6784   ; Saltarse el valor
	jr lee_figura_repitiendo		;6785
L_6787:
	ld a,(de)			;6787   ; Y si no, una casilla suelta
	ld (hl),a			;6788
	inc de			;6789
	inc hl			;678a
	djnz lee_figura_repitiendo		;678b   ; Hasta agotar el total
	ret			;678d

; ----------------------------------------------------------------------
; ======================================================================
; LAS CUATRO CAJAS DE GOLPE DE UN FOTOGRAMA
; ======================================================================
; Delante de cada dibujo van cuatro entradas. Las tres primeras son
; [y][x][alto][ancho] y la CUARTA solo [y][x]: el `cp 1` de 0x67DF sale
; del bucle antes de leerle los dos ultimos bytes. Un 0x80 en el sitio
; del [y] significa "aqui no hay caja" y ocupa un solo byte.
; Si el fotograma es IMPAR la x se NIEGA: es el mismo dibujo mirando al
; otro lado.
; Y NO SON SPRITES, aunque lo parezcan por el formato. Van a parar a
; 0xE120 -el jugador- y 0xE140 -el enemigo-, y la tabla de atributos de
; sprite en RAM es 0xE080..0xE0FF, los 0x80 bytes que 0x4F74 aparca con
; 0xE0 en la y: 0xE120 cae FUERA. Quien las lee es el codigo de choques:
; se_tocan (0x64B4) recorre TRES cajas de cuatro bytes -doce, que es
; justo lo que ocupan las tres primeras entradas- y suma el tercer byte
; al primero y el cuarto al segundo para sacar los dos bordes.
; ----------------------------------------------------------------------
monta_las_cuatro_cajas:
	ld a,(0e176h)		;678e   ; Pintando o borrando?
	and a			;6791
	jr nz,L_67A1		;6792
	ld hl,0e190h		;6794   ; Borrando: los atributos de la copia vieja
	ld ix,0e190h		;6797
	ld iy,0e191h		;679b
	jr L_67AC		;679f
L_67A1:
	ld hl,0e140h		;67a1   ; Pintando: los de la nueva
	ld ix,0e155h		;67a4
	ld iy,0e141h		;67a8
L_67AC:
	ld a,(0e138h)		;67ac   ; El fotograma manda
monta_las_cajas_con_a:
	ld (0e15eh),a		;67af   ; Queda apuntado: su bit 0 decide el espejo
	ld b,004h		;67b2   ; Cuatro entradas, ni una mas
L_67B4:
	push bc			;67b4
	ld c,(ix+000h)		;67b5   ; C = la coordenada de referencia
	ld b,(ix+001h)		;67b8   ; B = la otra
	ld a,(de)			;67bb   ; 0x80 en el primer byte...
	cp 080h		;67bc
	jr nz,L_67CB		;67be   ; ...si no, es un sprite de verdad
	xor a			;67c0   ; ...quiere decir sprite vacio: y y x a cero
	ld (hl),a			;67c1
	inc hl			;67c2
	ld (hl),a			;67c3
	inc hl			;67c4
	inc hl			;67c5   ; Y saltarse su patron y su color
	inc hl			;67c6
	inc de			;67c7   ; Solo ha gastado UN byte
	pop bc			;67c8
	jr L_67EB		;67c9
L_67CB:
	add a,c			;67cb   ; La y del sprite, relativa a la del muneco
	ld (hl),a			;67cc
	inc hl			;67cd
	inc de			;67ce
	ld a,(0e15eh)		;67cf   ; El fotograma otra vez
	bit 0,a		;67d2   ; Impar quiere decir "mirando al otro lado"...
	ld a,(de)			;67d4
	jr z,L_67D9		;67d5
	neg		;67d7   ; ...y entonces la x va cambiada de signo
L_67D9:
	add a,b			;67d9   ; La x, relativa a la del muneco
	ld (hl),a			;67da
	inc hl			;67db
	inc de			;67dc
	pop bc			;67dd   ; B vuelve a ser la cuenta del bucle
	ld a,b			;67de
	cp 001h		;67df   ; El cuarto sprite no lleva patron ni color
	jr z,corrige_las_x_al_espejar		;67e1
	ld a,(de)			;67e3   ; El patron
	ld (hl),a			;67e4
	inc hl			;67e5
	inc de			;67e6
	ld a,(de)			;67e7   ; Y el color
	ld (hl),a			;67e8
	inc hl			;67e9
	inc de			;67ea
L_67EB:
	djnz L_67B4		;67eb   ; A por el siguiente
corrige_las_x_al_espejar:
	ld a,(0e15eh)		;67ed   ; Solo si se ha espejado
	bit 0,a		;67f0
	ret z			;67f2
	ld b,003h		;67f3   ; Los tres sprites de detras del primero
L_67F5:
	ld a,(iy+000h)		;67f5   ; La x de este...
	sub (iy+002h)		;67f8   ; ...menos la de dos mas alla
	ld (iy+000h),a		;67fb
	inc iy		;67fe   ; Cuatro bytes por atributo
	inc iy		;6800
	inc iy		;6802
	inc iy		;6804
	djnz L_67F5		;6806
	ret			;6808

; ----------------------------------------------------------------------
; ======================================================================
; MOVER AL ENEMIGO
; ======================================================================
; Primero lo borra donde estaba -con el fotograma y la posicion VIEJOS,
; que guarda en 0xE151 y 0xE153- y luego lo pinta donde toca. Los dos
; dibujos salen del bloque que le corresponda al escenario.
; ----------------------------------------------------------------------
mueve_al_enemigo:
	call el_escenario_de_la_ronda		;6809   ; El escenario de la ronda
	push af			;680c   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld hl,06887h		;680d   ; Su bloque de fotogramas
	call lee_la_entrada_de_la_tabla		;6810
	ex de,hl			;6813
	pop af			;6814
	push hl			;6815   ; Hara falta otra vez para pintar
	cp 000h		;6816   ; En el escenario 0 el enemigo es especial
	jr nz,borralo_donde_estaba		;6818
	ld a,(0e1d7h)		;681a   ; Si ya esta puesto, no hay nada que hacer
	and a			;681d
	jr z,L_6822		;681e
	pop hl			;6820
	ret			;6821
L_6822:
	ld hl,03a00h		;6822   ; Si no, limpiar la ultima banda de la pantalla
	ld c,0a0h		;6825
	xor a			;6827
	call rellena_c_bytes_con_filvrm		;6828   ; 0xA0 casillas a cero
	jr ahora_pintalo_donde_toca		;682b
borralo_donde_estaba:
	ld ix,0e153h		;682d   ; El fotograma VIEJO
	ld a,(ix+000h)		;6831
	call lee_la_entrada_de_la_tabla		;6834   ; Su entrada en el bloque
	ld hl,0e152h		;6837
	ex de,hl			;683a
	ld a,(de)			;683b   ; La columna vieja...
	add a,(hl)			;683c   ; ...mas el dy de la entrada
	ld (0e171h),a		;683d
	inc hl			;6840
	call sigue_la_remision		;6841   ; Si el fotograma era impar, saltar al dibujo bueno
	ld de,0e151h		;6844
	ld a,(de)			;6847
	add a,(hl)			;6848   ; Y la fila, igual
	ld (0e170h),a		;6849
	inc hl			;684c
	ex de,hl			;684d
	call borra_la_figura		;684e   ; A borrarlo
ahora_pintalo_donde_toca:
	ld hl,0e132h		;6851   ; La posicion nueva pasa a ser la vieja
	ld de,0e151h		;6854
	ld bc,00002h		;6857
	ldir		;685a
	ld a,(0e138h)		;685c   ; Y el fotograma nuevo, tambien
	ld (0e153h),a		;685f
	pop hl			;6862   ; El bloque que se habia guardado
	ld ix,0e138h		;6863   ; Ahora se indexa por el fotograma NUEVO
	ld a,(ix+000h)		;6867
	call lee_la_entrada_de_la_tabla		;686a
	ld hl,0e133h		;686d
	ex de,hl			;6870
	ld a,(de)			;6871
	add a,(hl)			;6872   ; La columna nueva mas su dy
	ld (0e171h),a		;6873
	inc hl			;6876
	call sigue_la_remision		;6877   ; Otra vez la remision si toca
	ld de,0e132h		;687a
	ld a,(de)			;687d
	add a,(hl)			;687e   ; Y la fila
	ld (0e170h),a		;687f
	inc hl			;6882
	ex de,hl			;6883
	jp pinta_la_figura		;6884

; ----------------------------------------------------------------------
; DATOS tabla_de_los_enemigos: ocho punteros a los ocho bloques de fotogramas;
;   los carga 0x68A8 del cartucho con el escenario (con 11 bytes distintos del
;   cartucho)
;   0x6887..0x6897  (16 bytes)
DATA_tabla_de_los_enemigos:
	defb 0a9h,080h,004h,083h,02eh,087h,05ah,089h,016h,08bh,013h,08dh,0e2h,084h,0dbh,08eh	; 6887  ......Z.........

; ======================================================================
; CODIGO 0x6897..0x68f5  (94 bytes)
; ======================================================================


lee_lo_que_pide:
	ld a,(0e117h)		;6897   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Hay algo en marcha?
	and a			;689a
	jr nz,arranca_la_orden_pedida		;689b
	call guarda_lo_pulsado_del_cuadro		;689d   ; Apuntar lo que se pide
	ld hl,0e11dh		;68a0   ; Lo que se acaba de pedir
	ld a,(hl)			;68a3
	and a			;68a4   ; Nada
	jr z,arranca_la_orden_pedida		;68a5
	cp 002h		;68a7   ; Las cuatro direcciones solas...
	jr z,arranca_la_orden_pedida		;68a9
	cp 004h		;68ab
	jr z,arranca_la_orden_pedida		;68ad
	cp 008h		;68af
	jr z,arranca_la_orden_pedida		;68b1   ; ...no interrumpen lo que haya
	inc hl			;68b3
	xor (hl)			;68b4   ; Lo mismo que antes?
	jr nz,arranca_la_orden_pedida		;68b5
	ld (0e117h),a		;68b7   ; Entonces se para
	ld (0e115h),a		;68ba
	ret			;68bd
guarda_lo_pulsado_del_cuadro:
	ld hl,0e11dh		;68be   ; Lo que se pedia
	ld a,(hl)			;68c1
	inc hl			;68c2
	ld (hl),a			;68c3   ; Se guarda como "lo de antes"
	ld a,(0e009h)		;68c4   ; El mando, con sus cinco bits
	and 01fh		;68c7
	dec hl			;68c9
	ld (hl),a			;68ca   ; Guardado
	and a			;68cb   ; Sin pulsar nada...
	jr nz,L_68D1		;68cc
	inc a			;68ce   ; ...un cuadro
	jr L_68D3		;68cf
L_68D1:
	ld a,009h		;68d1   ; Pulsando algo, nueve
L_68D3:
	ld (0e117h),a		;68d3   ; Es lo que dura la orden
	xor a			;68d6
	ld (0e11ch),a		;68d7   ; Y el paso, a cero
	ret			;68da
arranca_la_orden_pedida:
	xor a			;68db   ; Ya no se pide nada nuevo
	ld (0e115h),a		;68dc
	ld a,(0e117h)		;68df
	cp 008h		;68e2   ; La orden 8 -el salto- ...
	jr nz,L_68EB		;68e4
	ld a,009h		;68e6   ; ...suena
	call 0c86ch		;68e8   ; DISCO: al gancho (suena_2) en vez de `call pide_pieza`
L_68EB:
	ld a,(0e11dh)		;68eb   ; La orden en marcha
	ld hl,0e117h		;68ee
	dec (hl)			;68f1   ; Un cuadro menos
	call reparte_por_tabla		;68f2   ; Y a la orden que sea

; ----------------------------------------------------------------------
; DATOS tabla_de_subescenas_6990 (tramo): 32 entradas, tras el `call
;   reparte_por_tabla` de 0x68F2; detras sigue la primera, 0x69D0 del cartucho
;   0x68f5..0x6921  (44 bytes)  de 0x68f5..0x6935 (64 bytes)
DATA_tabla_de_subescenas_6990:
	defb 035h,069h,03dh,069h,071h,069h,035h,069h,0ach,069h,08eh,06ah,099h,06ah,035h,069h	; 68f5  5i=iqi5i.i.j.j5i	DISCO: datos distintos del cartucho (datos tabla_de_subescenas_6990) (desde 0x68F5, 2 bytes)
	defb 077h,069h,08bh,06ah,096h,06ah,035h,069h,035h,069h,035h,069h,035h,069h,035h,069h	; 6905  wi.j.j5i5i5i5i5i	DISCO: datos distintos del cartucho (datos tabla_de_subescenas_6990) (desde 0x690B, 10 bytes)
	defb 0a1h,06ah,0d2h,069h,071h,069h,035h,069h,083h,06ah,0d2h,069h	; 6915  .j.iqi5i.j.i	DISCO: datos distintos del cartucho (datos tabla_de_subescenas_6990) (desde 0x691B, 2 bytes)

; ======================================================================
; CODIGO 0x6921..0x6956  (53 bytes)
; ======================================================================


L_6921:
	ld (hl),c			;6921
	ld l,c			;6922
	dec (hl)			;6923   ; DISCO: cambia en datos tabla_de_subescenas_6990; en el cartucho, `xor a / ld (0e11ah),a / ld b,a`
	ld l,c			;6924
	add a,b			;6925
	ld l,d			;6926
	jp nc,L_7169		;6927
	ld l,c			;692a
	dec (hl)			;692b   ; DISCO: cambia en datos tabla_de_subescenas_6990; en el cartucho, `xor a / ld (0e11ah),a / ld b,a`
	ld l,c			;692c
	dec (hl)			;692d
	ld l,c			;692e
	dec (hl)			;692f
	ld l,c			;6930
	dec (hl)			;6931
	ld l,c			;6932
	dec (hl)			;6933
	ld l,c			;6934
L_6935:
	xor a			;6935   ; Se acabo el salto...
	ld (0e11ah),a		;6936
	ld b,a			;6939   ; ...y el fotograma es el 0
	jp L_6AA9		;693a
L_693D:
	ld hl,0e11ch		;693d   ; Por que paso va
	ld a,(hl)			;6940
	cp 002h		;6941   ; En los dos primeros...
	jr nc,L_6951		;6943
	ld a,(0e009h)		;6945   ; ...si ademas se pulsa disparo...
	bit 4,a		;6948
	jr z,L_6951		;694a
	ld a,011h		;694c   ; ...la orden pasa a ser la 0x11
	ld (0e11dh),a		;694e
L_6951:
	ld c,001h		;6951   ; C = 1: salto en el sitio
	jp L_69D4		;6953

; ----------------------------------------------------------------------
; DATOS la_curva_del_salto: veintiseis desplazamientos y el 0xA0 que la
;   cierra; van de 0xFC a 0x04, o sea suben cuatro y bajan cuatro. 0x6AA3 del
;   cartucho entra con (0xE11C)
;   0x6956..0x6971  (27 bytes)
DATA_la_curva_del_salto:
	defb 0fch,0fch,0fch,0fch,0fch,0fch,0fdh,0fdh,0fdh,0fdh,0feh,0feh,0ffh,001h,002h,002h,003h,003h,003h,003h,004h,004h,004h,004h,004h,004h,0a0h	; 6956  ...........................

; ======================================================================
; CODIGO 0x6971..0x6bb6  (581 bytes)
; ======================================================================


L_6971:
	xor a			;6971   ; Fotograma 8, quieto
	ld b,008h		;6972
	jp L_6AA9		;6974
L_6977:
	xor a			;6977   ; Deja de mirar a un lado
	ld (0e114h),a		;6978
	ld (0e117h),a		;697b
	ld hl,0e113h		;697e   ; Donde esta
	ld a,(hl)			;6981
	cp 0ddh		;6982   ; Pegado al borde derecho: no se mueve mas
	jp nc,L_6935		;6984   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	push hl			;6987
	call mide_la_distancia		;6988   ; A que distancia queda el otro
	pop hl			;698b
	and a			;698c
	jr z,L_6994		;698d
	ld a,b			;698f   ; Si esta pegado, tampoco
	dec a			;6990
	jp z,L_6935		;6991
L_6994:
	inc (hl)			;6994   ; Dos columnas a la derecha
	inc (hl)			;6995
	jr L_69CC		;6996
alterna_las_dos_piernas_al_andar:
	ld hl,0e119h		;6998   ; El fotograma de andar
	ld a,(0e003h)		;699b   ; Cada cuatro cuadros...
	and 006h		;699e
	ld a,(hl)			;69a0
	jr nz,L_69AA		;69a1
	and a			;69a3   ; ...alterna entre el 0 y el 0x0E: las dos piernas
	ld a,00eh		;69a4
	jr z,L_69A9		;69a6
	xor a			;69a8
L_69A9:
	ld (hl),a			;69a9
L_69AA:
	ld b,a			;69aa
	ret			;69ab
L_69AC:
	xor a			;69ac   ; Nada en marcha
	ld (0e117h),a		;69ad
	inc a			;69b0
	ld (0e114h),a		;69b1   ; Mirando al otro lado
	ld hl,0e113h		;69b4
	ld a,(hl)			;69b7
	cp 023h		;69b8   ; Pegado al borde izquierdo
	jp c,L_6935		;69ba   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	push hl			;69bd
	call mide_la_distancia		;69be   ; O al otro muneco
	pop hl			;69c1
	and a			;69c2
	jr nz,L_69CA		;69c3
	ld a,b			;69c5
	dec a			;69c6
	jp z,L_6935		;69c7
L_69CA:
	dec (hl)			;69ca   ; Dos columnas a la izquierda
	dec (hl)			;69cb
L_69CC:
	call alterna_las_dos_piernas_al_andar		;69cc
	jp L_6AAC		;69cf
L_69D2:
	ld c,000h		;69d2   ; C = 0: salto con carrera
L_69D4:
	ld a,(0e009h)		;69d4   ; El mando
	and 010h		;69d7   ; Se suelta el disparo?
	jr nz,L_69E1		;69d9
	inc a			;69db
	ld (0e11bh),a		;69dc   ; Marcar que se solto
	jr L_6A04		;69df
L_69E1:
	ld hl,0e11ah		;69e1   ; Ya se esta pegando en el aire?
	ld a,(hl)			;69e4
	and a			;69e5
	jr nz,L_6A04		;69e6
	inc hl			;69e8   ; Se ha soltado alguna vez?
	ld a,(hl)			;69e9
	and a			;69ea
	jr z,L_6A04		;69eb
	ld b,00bh		;69ed   ; Con carrera, a partir del paso 11
	ld a,c			;69ef
	and a			;69f0
	jr z,L_69F5		;69f1
	ld b,003h		;69f3   ; En el sitio, del 3
L_69F5:
	ld a,(0e11ch)		;69f5
	cp b			;69f8   ; Todavia es pronto
	jr c,L_6A04		;69f9
	ld a,009h		;69fb   ; Empezar la patada del salto
	dec hl			;69fd
	ld (hl),a			;69fe
	ld a,008h		;69ff
	call 0c86ch		;6a01   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Y sonar
L_6A04:
	ld hl,0e11ch		;6a04
	ld a,(hl)			;6a07   ; Por que paso va el salto
	ld de,06956h		;6a08   ; La curva
	call suma_a_a_de		;6a0b
	ld a,(de)			;6a0e
	cp 0a0h		;6a0f   ; El 0xA0 la cierra
	jp nz,L_6A1E		;6a11
	xor a			;6a14
	ld (0e11ah),a		;6a15   ; Se acabo el salto
	ld (0e11bh),a		;6a18
	jp L_6935		;6a1b   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
L_6A1E:
	inc (hl)			;6a1e   ; Un paso mas
	ld hl,0e112h		;6a1f   ; Y sumar el desplazamiento a la columna
	add a,(hl)			;6a22
	ld (hl),a			;6a23
	ld a,001h		;6a24   ; Un cuadro de la orden
	ld (0e117h),a		;6a26
	ld a,(0e11ch)		;6a29   ; Por que paso va
	cp 003h		;6a2c   ; Antes del tercero no se avanza
	jr c,L_6A7B		;6a2e
L_6A30:
	ld de,0e113h		;6a30   ; La columna
	ld hl,0e114h		;6a33   ; Y el lado al que mira
	ld a,(hl)			;6a36
	and a			;6a37
	jr z,L_6A53		;6a38   ; Mirando a la derecha
	ld b,001h		;6a3a   ; B = 1: se llego al borde
	ld a,c			;6a3c   ; Salto en el sitio: no se mueve
	and a			;6a3d
	jr nz,L_6A4A		;6a3e
	ld a,(de)			;6a40   ; Cuatro columnas a la izquierda
	sub 004h		;6a41
	cp 022h		;6a43   ; Del 0x22 no se pasa
	ld b,000h		;6a45
	jr c,L_6A50		;6a47
	ld (de),a			;6a49
L_6A4A:
	ld a,005h		;6a4a   ; Fotograma 5
	ld c,00bh		;6a4c   ; Y 0x0B si esta pegando
	jr L_6A67		;6a4e
L_6A50:
	ld (hl),b			;6a50   ; Al llegar al borde, dar la vuelta
	jr L_6A30		;6a51
L_6A53:
	ld b,000h		;6a53
	ld a,c			;6a55   ; Salto en el sitio
	and a			;6a56
	jr nz,L_6A63		;6a57
	ld a,(de)			;6a59
	add a,004h		;6a5a   ; Cuatro columnas a la derecha
	cp 0e0h		;6a5c   ; Sin pasar de 0xE0
	ld b,001h		;6a5e
	jr nc,L_6A50		;6a60
	ld (de),a			;6a62
L_6A63:
	ld a,004h		;6a63   ; Fotograma 4
	ld c,00ah		;6a65   ; Y 0x0A pegando
L_6A67:
	ld b,a			;6a67
	ld hl,0e11ah		;6a68   ; Esta pegando en el aire?
	ld a,(hl)			;6a6b
	cp 002h		;6a6c
	jr c,L_6A77		;6a6e
	dec (hl)			;6a70   ; Un cuadro menos
	ld b,c			;6a71   ; El fotograma de la patada
	ld a,005h		;6a72   ; Y la orden 5
	ld (0e115h),a		;6a74
L_6A77:
	ld a,b			;6a77
	jp L_6ADA		;6a78   ; Poner el fotograma
L_6A7B:
	ld b,004h		;6a7b   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Fotograma 4: cayendo
	jp L_6AAC		;6a7d
L_6A80:
	xor a			;6a80   ; Mirando a la izquierda
	jr L_6A85		;6a81
L_6A83:
	ld a,001h		;6a83   ; Mirando a la derecha
L_6A85:
	ld c,001h		;6a85   ; El golpe 1
	ld b,002h		;6a87   ; Y su fotograma
	jr L_6AB9		;6a89
L_6A8B:
	xor a			;6a8b   ; A la izquierda
	jr L_6A90		;6a8c
L_6A8E:
	ld a,001h		;6a8e   ; A la derecha
L_6A90:
	ld c,002h		;6a90   ; El golpe 2
	ld b,006h		;6a92
	jr L_6AB9		;6a94
L_6A96:
	xor a			;6a96   ; A la izquierda
	jr L_6A9B		;6a97
L_6A99:
	ld a,001h		;6a99   ; A la derecha
L_6A9B:
	ld c,003h		;6a9b   ; El golpe 3
	ld b,00ch		;6a9d
	jr L_6AB9		;6a9f
L_6AA1:
	ld a,(0e114h)		;6aa1   ; Hacia donde mira ya
	and a			;6aa4
	jr z,L_6A80		;6aa5
	jr L_6A83		;6aa7
L_6AA9:
	ld (0e117h),a		;6aa9   ; La orden
L_6AAC:
	call elige_el_fotograma_segun_el_lado		;6aac   ; Y el fotograma que le toca
	jr L_6ADA		;6aaf
elige_el_fotograma_segun_el_lado:
	ld a,(0e114h)		;6ab1   ; Mirando a un lado o al otro
	and a			;6ab4
	ld a,b			;6ab5   ; B es el de base...
	ret z			;6ab6
	inc a			;6ab7   ; ...y el de al lado es el espejado
	ret			;6ab8
L_6AB9:
	ld (0e114h),a		;6ab9   ; Poner el lado
	ld a,c			;6abc   ; Y el tipo de golpe
	ld (0e115h),a		;6abd
	call elige_el_fotograma_segun_el_lado		;6ac0
	ld b,a			;6ac3
	ld a,(0e117h)		;6ac4
	cp 007h		;6ac7
	jr nc,L_6AD2		;6ac9
	cp 002h		;6acb
	jr c,L_6AD2		;6acd
	ld a,b			;6acf
	jr L_6ADA		;6ad0
L_6AD2:
	ld a,(0e114h)		;6ad2
	and a			;6ad5
	jr z,L_6ADA		;6ad6
	ld a,001h		;6ad8
L_6ADA:
	ld (0e118h),a		;6ada
	ret			;6add

; ----------------------------------------------------------------------
; ======================================================================
; MONTAR AL JUGADOR
; ======================================================================
; El muneco son ocho sprites y se arma entero en RAM, en la copia de
; atributos de 0xE09C; el volcado a la VRAM lo hace otro. El fotograma
; (0xE118) elige la entrada en el bloque de 0x6C83 del cartucho.
; (0xE114) parte la rutina en dos caminos que se parecen mucho: con el
; a cero los trios llevan patron, y con el a uno hay que seguir antes
; una remision y la x sale al reves.
; ----------------------------------------------------------------------
monta_al_jugador:
	ld de,06be0h		;6ade   ; Los ocho numeros de patron
	ld hl,0e09eh		;6ae1   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Al tercer byte de cada atributo
	call reparte_de_cuatro_en_cuatro		;6ae4
	ld bc,(0e112h)		;6ae7   ; BC = la posicion del muneco
	ld a,(0e118h)		;6aeb   ; El fotograma
	ld hl,06be8h		;6aee   ; Su entrada en el bloque
	add a,a			;6af1   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Punteros de dos bytes
	call suma_a_a_hl		;6af2
	ld e,(hl)			;6af5
	inc hl			;6af6
	ld d,(hl)			;6af7
	ex de,hl			;6af8
	ld a,(0e114h)		;6af9   ; Mirando a la derecha o a la izquierda?
	and a			;6afc
	jr z,monta_al_jugador_mirando_al_otro_lado		;6afd
	ld e,(hl)			;6aff   ; Seguir la remision: aqui la entrada es un puntero
	inc hl			;6b00
	ld d,(hl)			;6b01
	ex de,hl			;6b02
	call monta_las_cajas_del_jugador		;6b03   ; Las cuatro cajas de golpe de delante
	call pon_los_colores_del_fotograma		;6b06   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Y el byte de la paleta
	ld de,0e09ch		;6b09   ; La copia de atributos en RAM
trios_con_patron:
	ld a,(hl)			;6b0c   ; El nibble alto a 8 cierra la lista...
	and 0f0h		;6b0d
	cp 080h		;6b0f
	jr z,cierra_la_lista_de_sprites		;6b11
	ld a,(hl)			;6b13   ; La y, relativa a la del muneco
	add a,c			;6b14
	ld (de),a			;6b15
	inc hl			;6b16
	inc de			;6b17
	ld a,010h		;6b18   ; La x va del reves: 0x10 + x, cambiada de signo
	add a,(hl)			;6b1a
	neg		;6b1b
	add a,b			;6b1d
	ld (de),a			;6b1e   ; Guardada
	inc hl			;6b1f
	inc de			;6b20
	ld a,(hl)			;6b21   ; Y el patron, que aqui SI viene en el trio
	ld (de),a			;6b22
	inc de			;6b23   ; El color se queda como estaba
	inc de			;6b24
	inc hl			;6b25
	jr trios_con_patron		;6b26   ; A por el siguiente
cierra_la_lista_de_sprites:
	ld a,0d0h		;6b28   ; 0xD0 en la y: el VDP deja de mirar de aqui para abajo
	ld (de),a			;6b2a
	ret			;6b2b
monta_al_jugador_mirando_al_otro_lado:
	call monta_las_cajas_del_jugador		;6b2c   ; Las cuatro cajas de golpe
	call pon_los_colores_del_fotograma		;6b2f   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | La paleta
	ld de,0e09ch		;6b32
trios_sin_negar_la_x:
	ld a,(hl)			;6b35   ; Mismo terminador
	and 0f0h		;6b36
	cp 080h		;6b38
	jr z,sube_los_patrones_del_fotograma		;6b3a
	ld a,(hl)			;6b3c   ; La y
	add a,c			;6b3d
	ld (de),a			;6b3e
	inc hl			;6b3f
	inc de			;6b40
	ld a,(hl)			;6b41   ; Y la x, esta vez tal cual
	add a,b			;6b42
	ld (de),a			;6b43
	inc hl			;6b44   ; El patron de este trio se salta
	inc hl			;6b45
	inc de			;6b46
	inc de			;6b47
	inc de			;6b48
	jr trios_sin_negar_la_x		;6b49
sube_los_patrones_del_fotograma:
	ld a,0d0h		;6b4b   ; Cerrar la lista de sprites
	ld (de),a			;6b4d
	ld a,(hl)			;6b4e   ; Y el nibble BAJO del terminador...
	and 00fh		;6b4f   ; ...dice cuantos guiones vienen detras
	ret z			;6b51   ; Ninguno: no hay nada que subir
	ld b,a			;6b52
	inc hl			;6b53
sube_un_guion:
	ld e,(hl)			;6b54   ; La direccion del guion
	inc hl			;6b55
	ld d,(hl)			;6b56
	inc hl			;6b57
	push bc			;6b58
	push hl			;6b59
	call guion_rle		;6b5a   ; Se vuelca con el destino metido dentro
	pop hl			;6b5d
	pop bc			;6b5e
	djnz sube_un_guion		;6b5f   ; Hasta agotar la cuenta
	ret			;6b61
monta_las_cajas_del_jugador:
	push bc			;6b62
	ex de,hl			;6b63
	ld hl,0e120h		;6b64   ; Las cajas de golpe de este muneco
	ld ix,0e112h		;6b67   ; La posicion de referencia
	ld iy,0e121h		;6b6b
	ld a,(0e114h)		;6b6f   ; El bit 0 decide el espejo
	call monta_las_cajas_con_a		;6b72
	ex de,hl			;6b75
	pop bc			;6b76
	ret			;6b77
pon_los_colores_del_fotograma:
	push bc			;6b78
	push hl			;6b79
	ld a,(hl)			;6b7a   ; El byte de la paleta, que va delante de los trios
	push af			;6b7b
	ld a,(0e10bh)		;6b7c   ; Solo parpadea si el jugador esta en pie
	cp 002h		;6b7f
	jr nc,L_6B99		;6b81
	ld a,(0e29eh)		;6b83   ; La sopa hace parpadear al muneco...
	and a			;6b86
	jr nz,L_6B8F		;6b87
	ld a,(0e265h)		;6b89
	and a			;6b8c
	jr z,L_6B99		;6b8d
L_6B8F:
	ld a,(0e003h)		;6b8f   ; El bit 1 del contador de cuadros...
	bit 1,a		;6b92
	ld hl,06bcbh		;6b94   ; ...alterna entre los dos juegos de colores: eso es el parpadeo
	jr z,L_6B9C		;6b97   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
L_6B99:
	ld hl,06bb6h		;6b99   ; Sin parpadeo, siempre los mismos
L_6B9C:
	pop af			;6b9c
	call lee_la_entrada_de_la_tabla		;6b9d   ; La tira de ocho que toque
	ld hl,0e09fh		;6ba0   ; Al cuarto byte de cada atributo
	call reparte_de_cuatro_en_cuatro		;6ba3
	pop hl			;6ba6
	inc hl			;6ba7   ; Y dejar HL en el primer trio
	pop bc			;6ba8
	ret			;6ba9
reparte_de_cuatro_en_cuatro:
	ld b,008h		;6baa   ; Ocho sprites
L_6BAC:
	ld a,(de)			;6bac   ; Un byte de la tira...
	ld (hl),a			;6bad   ; ...a este atributo
	inc hl			;6bae   ; Y saltar al mismo campo del siguiente
	inc hl			;6baf
	inc hl			;6bb0
	inc hl			;6bb1
	inc de			;6bb2
	djnz L_6BAC		;6bb3
	ret			;6bb5

; ----------------------------------------------------------------------
; DATOS tabla_de_los_colores_a: tres punteros a las tiras de colores de
;   detras; 0x6C34 del cartucho la elige cuando 0x6B78 no tiene por que
;   parpadear (con sus punteros recolocados)
;   0x6bb6..0x6bbc  (6 bytes)
DATA_tabla_de_los_colores_a:
	defb 0c3h,06bh,0bch,06bh,0bdh,06bh	; 6bb6

; ----------------------------------------------------------------------
; DATOS colores_a: tres tiras de ocho colores, SOLAPADAS: empiezan en 0x6BBC,
;   0x6BBD y 0x6BC3, y la ultima acaba justo en 0x6C66 del cartucho. Ocho
;   porque L_6C45 copia ocho, de cuatro en cuatro, sobre el cuarto byte de los
;   atributos de sprite (0xE09F)
;   0x6bbc..0x6bcb  (15 bytes)
DATA_colores_a:
	defb 006h,00bh,00bh,004h,004h,004h,004h,006h,00bh,00bh,00bh,004h,004h,004h,004h	; 6bbc  ...............

; ----------------------------------------------------------------------
; DATOS tabla_de_los_colores_b: los otros tres; 0x6B94 la elige, y 0x6B92
;   alterna entre las dos con el bit 1 de (0xE003): eso es el parpadeo (con
;   sus punteros recolocados)
;   0x6bcb..0x6bd1  (6 bytes)
DATA_tabla_de_los_colores_b:
	defb 0d8h,06bh,0d1h,06bh,0d2h,06bh	; 6bcb

; ----------------------------------------------------------------------
; DATOS colores_b: otras tres tiras de ocho solapadas, en 0x6BD1, 0x6BD2 y
;   0x6BD8; la ultima acaba en 0x6BE0
;   0x6bd1..0x6be0  (15 bytes)
DATA_colores_b:
	defb 006h,00bh,00bh,008h,008h,008h,008h,006h,00bh,00bh,00bh,008h,008h,008h,008h	; 6bd1  ...............

; ----------------------------------------------------------------------
; DATOS patrones_del_jugador: los ocho numeros de patron, de 4 en 4 porque los
;   sprites son de 16x16; 0x6ADE los copia sobre el tercer byte de los
;   atributos (0xE09E)
;   0x6be0..0x6be8  (8 bytes)
DATA_patrones_del_jugador:
	defb 000h,004h,008h,00ch,010h,014h,018h,01ch	; 6be0  ........

; ----------------------------------------------------------------------
; DATOS fotogramas_del_jugador: veinte punteros -la tabla cierra en 0x6C10- y
;   los veinte tramos: diez dibujos y diez remisiones de dos bytes al dibujo
;   de delante (con 95 bytes distintos del cartucho)
;   0x6be8..0x6d82  (410 bytes)
DATA_fotogramas_del_jugador:
	defb 010h,06ch,03ch,06ch,03eh,06ch,06bh,06ch,06dh,06ch,091h,06ch,093h,06ch,0b7h,06ch	; 6be8  .l<l>lklml.l.l.l
	defb 0b9h,06ch,0ddh,06ch,0dfh,06ch,001h,06dh,003h,06dh,028h,06dh,02ah,06dh,050h,06dh	; 6bf8  .l.l.l.m.m(m*mPm
	defb 052h,06dh,068h,06dh,06ah,06dh,080h,06dh,000h,0f8h,017h,00ch,017h,0f6h,009h,018h	; 6c08  Rmhmjm.m........
	defb 080h,080h,000h,0f7h,0f8h,020h,0fbh,0f8h,024h,0f9h,006h,028h,00eh,0ffh,02ch,009h	; 6c18  ..... ..$..(..,.
	defb 0f4h,030h,007h,004h,034h,019h,0f6h,038h,017h,004h,03ch,084h,0f5h,0a3h,00ch,0a4h	; 6c28  .0..4..8..<.....
	defb 026h,0a4h,03ah,0a4h,010h,06ch,000h,001h,019h,00bh,018h,0f8h,008h,00eh,018h,00ch	; 6c38  &.:..l..........
	defb 008h,008h,00dh,018h,001h,0f7h,002h,020h,0fbh,002h,04ch,00bh,014h,050h,009h,0f4h	; 6c48  ....... ..L..P..
	defb 054h,009h,004h,058h,019h,0f8h,05ch,019h,00bh,060h,084h,0f5h,0a3h,0d0h,0a4h,0e8h	; 6c58  T..X..\..`......
	defb 0a4h,0f2h,0a4h,03eh,06ch,003h,0f6h,015h,012h,080h,080h,080h,000h,0f7h,0f9h,020h	; 6c68  ...>l..........
	defb 0fbh,0f9h,024h,0f7h,005h,088h,00bh,0f4h,08ch,007h,0f1h,090h,007h,001h,094h,017h	; 6c78  ..$.............
	defb 0f9h,098h,083h,0f5h,0a3h,00ch,0a4h,013h,0a6h,06dh,06ch,0fbh,0feh,025h,00ch,080h	; 6c88  .........ml..%..
	defb 080h,001h,01eh,001h,0f2h,000h,020h,0f5h,000h,064h,00ch,005h,050h,002h,000h,068h	; 6c98  ...... ..d..P..h
	defb 002h,010h,06ch,012h,000h,070h,084h,0f5h,0a3h,03dh,0a5h,0e8h,0a4h,056h,0a5h,093h	; 6ca8  ..l..p...=...V..
	defb 06ch,00ch,0f6h,014h,012h,080h,080h,080h,000h,0ffh,0f9h,020h,003h,0f9h,024h,0ffh	; 6cb8  l.......... ..$.
	defb 005h,088h,013h,0f4h,08ch,00fh,0f1h,090h,00fh,001h,094h,01fh,0f9h,098h,083h,0f5h	; 6cc8  ................
	defb 0a3h,00ch,0a4h,013h,0a6h,0b9h,06ch,000h,0f8h,01ah,010h,080h,080h,015h,016h,001h	; 6cd8  ......l.........
	defb 0f7h,0f9h,020h,0fbh,0f9h,024h,00bh,001h,09ch,007h,0f8h,0a0h,007h,008h,0a4h,017h	; 6ce8  .. ..$..........
	defb 0f8h,0a8h,083h,0f5h,0a3h,00ch,0a4h,061h,0a6h,0dfh,06ch,000h,0feh,020h,00eh,080h	; 6cf8  .......a..l.. ..
	defb 080h,01ah,01eh,001h,0f7h,000h,020h,0fah,000h,064h,00ch,0f9h,074h,007h,0fbh,078h	; 6d08  ...... ..d..t..x
	defb 007h,00bh,07ch,017h,000h,080h,017h,010h,084h,083h,0f5h,0a3h,03dh,0a5h,0aah,0a5h	; 6d18  ..|.........=...
	defb 003h,06dh,000h,0f6h,020h,010h,080h,080h,080h,000h,0f7h,0f8h,020h,0fbh,0f8h,024h	; 6d28  .m.. ....... ..$
	defb 0f9h,006h,028h,00eh,0ffh,02ch,009h,0f4h,040h,007h,004h,044h,017h,0f8h,048h,084h	; 6d38  ..(..,..@..D..H.
	defb 0f5h,0a3h,00ch,0a4h,026h,0a4h,087h,0a4h,02ah,06dh,080h,080h,080h,080h,002h,01dh	; 6d48  ....&...*m......
	defb 0ech,0ach,01dh,00ch,0b0h,010h,0f1h,0b4h,010h,001h,0b8h,082h,0b8h,0a6h,0c7h,0a6h	; 6d58  ................
	defb 052h,06dh,080h,080h,080h,080h,002h,01dh,0ech,0ach,01dh,00ch,0b0h,010h,0f1h,0bch	; 6d68  Rm..............
	defb 010h,001h,0c0h,082h,0b8h,0a6h,001h,0a7h,06ah,06dh	; 6d78  ........jm

; ======================================================================
; CODIGO 0x6d82..0x6dc4  (66 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ======================================================================
; A QUE DISTANCIA ESTA EL JUGADOR
; ======================================================================
; De aqui sale todo el comportamiento del enemigo. Se resta una x de la
; otra y lo que salga se mete en uno de SIETE tramos; ese numero es el
; indice con el que 0x7FD8 del cartucho entra en la tabla del escenario.
; Tres de los seis cortes son fijos -0x13, 0x40 y 0x48- y los otros tres
; salen de la tira de 0x6E5F del cartucho, o sea que cada escenario tiene su alcance.
; ----------------------------------------------------------------------
mide_la_distancia:
	ld a,(0e156h)		;6d82   ; La x del jugador
	ld hl,0e113h		;6d85   ; Y la del enemigo
	ld c,001h		;6d88   ; C = 1: el jugador queda a la derecha
	cp (hl)			;6d8a   ; Quien esta mas a la derecha?
	jr nc,L_6D93		;6d8b
	dec c			;6d8d   ; C = 0: queda a la izquierda
	ld b,a			;6d8e
	ld a,(hl)			;6d8f
	sub b			;6d90   ; La distancia, siempre positiva
	jr clasifica_la_distancia		;6d91
L_6D93:
	sub (hl)			;6d93   ; Y por el otro lado igual
clasifica_la_distancia:
	push af			;6d94
	call el_escenario_de_la_ronda		;6d95   ; El escenario de la ronda
	ld hl,06dc4h		;6d98   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Su tira de tres cortes
	call lee_la_entrada_de_la_tabla		;6d9b
	ex de,hl			;6d9e
	pop af			;6d9f
	ld b,000h		;6da0   ; B = el tramo, de 0 a 6
	cp 013h		;6da2   ; Pegado: menos de 0x13
	jr c,apunta_el_lado		;6da4
	inc b			;6da6
	cp (hl)			;6da7   ; Primer corte del escenario
	jr c,apunta_el_lado		;6da8
	inc b			;6daa
	inc hl			;6dab
	cp (hl)			;6dac   ; Segundo corte
	inc hl			;6dad
	jr c,apunta_el_lado		;6dae
	inc b			;6db0
	cp 040h		;6db1   ; Corte fijo en 0x40
	jr c,apunta_el_lado		;6db3
	inc b			;6db5
	cp 048h		;6db6   ; Y en 0x48
	jr c,apunta_el_lado		;6db8
	inc b			;6dba
	cp (hl)			;6dbb   ; Tercer corte del escenario
	jr c,apunta_el_lado		;6dbc
	inc b			;6dbe
apunta_el_lado:
	ld a,c			;6dbf
	ld (0e11fh),a		;6dc0   ; De que lado ha quedado; el TRAMO se lo lleva quien llamo, en B
	ret			;6dc3

; ----------------------------------------------------------------------
; DATOS tabla_del_alcance: ocho punteros, uno por escenario -el sexto repite
;   el cuarto-; los carga 0x6E33 del cartucho (con sus punteros recolocados)
;   0x6dc4..0x6dd4  (16 bytes)
DATA_tabla_del_alcance:
	defb 0d4h,06dh,0d7h,06dh,0dah,06dh,0ddh,06dh,0e0h,06dh,0ddh,06dh,0e3h,06dh,0e6h,06dh	; 6dc4  .m.m.m.m.m.m.m.m

; ----------------------------------------------------------------------
; DATOS tiras_del_alcance: siete tiras de tres bytes, las que apunta la tabla
;   de arriba; 0x6DA7 compara contra ellas
;   0x6dd4..0x6de9  (21 bytes)
DATA_tiras_del_alcance:
	defb 01dh,028h,068h	; 6dd4
	defb 01dh,028h,088h	; 6dd7
	defb 020h,02ah,088h	; 6dda
	defb 020h,028h,088h	; 6ddd
	defb 020h,028h,068h	; 6de0
	defb 020h,028h,090h	; 6de3
	defb 020h,02ah,080h	; 6de6

; ======================================================================
; CODIGO 0x6de9..0x6e17  (46 bytes)
; ======================================================================


L_6DE9:
	ld a,(0e135h)		;6de9   ; Cual de los tres golpes
	call lee_la_entrada_de_la_tabla		;6dec   ; Su tira de fotogramas
	ld b,000h		;6def
	ld hl,0e137h		;6df1   ; Por que cuadro va
	dec (hl)			;6df4   ; Uno menos
	ld a,(hl)			;6df5
	ld hl,06e17h		;6df6   ; Los tres umbrales
	cp (hl)			;6df9   ; Comparar con el primero
	jr nc,L_6E07		;6dfa
	inc b			;6dfc
	inc hl			;6dfd
	cp (hl)			;6dfe
	jr nc,L_6E07		;6dff
	inc b			;6e01
	inc hl			;6e02
	cp (hl)			;6e03
	jr nc,L_6E07		;6e04
	inc b			;6e06
L_6E07:
	ld a,b			;6e07   ; El tramo que salio
	call suma_a_a_de		;6e08
	ld a,(0e134h)		;6e0b   ; De que lado viene
	and a			;6e0e
	ld a,(de)			;6e0f   ; El fotograma de la tira
	jr nz,L_6E13		;6e10
	inc a			;6e12   ; El del otro lado es el de al lado
L_6E13:
	ld (0e138h),a		;6e13   ; Ahi va
	ret			;6e16

; ----------------------------------------------------------------------
; DATOS umbrales_del_golpe: los tres que 0x6DF9 compara contra (0xE137) para
;   saber por que fotograma va: 0x0E, 0x07 y 0x01
;   0x6e17..0x6e1a  (3 bytes)
DATA_umbrales_del_golpe:
	defb 00eh,007h,001h	; 6e17

; ======================================================================
; CODIGO 0x6e1a..0x6e35  (27 bytes)
; ======================================================================


L_6E1A:
	ld b,000h		;6e1a
	jr L_6E29		;6e1c
L_6E1E:
	ld a,(0e003h)		;6e1e   ; El contador de cuadros
	bit 3,a		;6e21   ; Su bit 3 alterna el fotograma
	ld b,000h		;6e23
	jr z,L_6E29		;6e25
	ld b,002h		;6e27
L_6E29:
	ld a,(0e134h)		;6e29   ; Y el lado suma otro
	and a			;6e2c
	jr nz,L_6E30		;6e2d
	inc b			;6e2f
L_6E30:
	ld a,b			;6e30
	ld (0e138h),a		;6e31   ; Ese es el fotograma del enemigo
	ret			;6e34

; ----------------------------------------------------------------------
; DATOS tres_variables: 0xE1A7, 0xE1A8 y 0xE1A9; son punteros a RAM, no a ROM,
;   y 0x6E5A elige con (0xE135)
;   0x6e35..0x6e3b  (6 bytes)
DATA_tres_variables:
	defw 0e1a7h,0e1a8h,0e1a9h	; 6e35

; ======================================================================
; CODIGO 0x6e3b..0x6efa  (191 bytes)
; ======================================================================


lanza_algo_si_el_escenario_lo_lleva:
	call el_escenario_de_la_ronda		;6e3b   ; En que escenario
	cp 001h		;6e3e
	jr z,L_6E4D		;6e40
	cp 002h		;6e42
	jr z,L_6E4D		;6e44
	cp 004h		;6e46
	jr z,L_6E4D		;6e48
	cp 005h		;6e4a
	ret nz			;6e4c   ; Solo los escenarios 1, 2, 4 y 5 lanzan cosas
L_6E4D:
	ld a,(0e137h)		;6e4d   ; Por que fotograma va el golpe
	cp 006h		;6e50   ; Solo en el sexto se suelta
	ret nz			;6e52
	ld a,(0e135h)		;6e53   ; Cual de las tres
	cp 003h		;6e56   ; Ya estan las tres fuera
	ret nc			;6e58
	ld b,a			;6e59
	ld hl,06e35h		;6e5a   ; Su estado
	call lee_la_entrada_de_la_tabla		;6e5d   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(de)			;6e60   ; Ocupada?
	and a			;6e61
	ret nz			;6e62
	ld a,b			;6e63
	ld hl,0e1a3h		;6e64   ; Apuntar cual sale
	ld (hl),a			;6e67
	ld a,(0e1a3h)		;6e68
	push af			;6e6b
	ld hl,06f00h		;6e6c   ; Su sitio
	call lee_la_entrada_de_la_tabla		;6e6f   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ex de,hl			;6e72
	pop af			;6e73
	ld de,06f06h		;6e74   ; Y su casilla
	call suma_a_a_de		;6e77
	ld a,(de)			;6e7a
	ld (hl),a			;6e7b
	push hl			;6e7c
	ld a,(0e1a3h)		;6e7d
	ld hl,0e1a4h		;6e80
	ld de,0e1a7h		;6e83
	and a			;6e86
	jr z,L_6E90		;6e87
	inc hl			;6e89
	inc de			;6e8a
	dec a			;6e8b
	jr z,L_6E90		;6e8c
	inc hl			;6e8e
	inc de			;6e8f
L_6E90:
	ld a,(0e134h)		;6e90
	ld (hl),a			;6e93   ; El lado al que sale
	ld a,001h		;6e94
	ld (de),a			;6e96   ; Y estado 1: suelta
	ld a,(0e156h)		;6e97   ; Donde esta el jugador
	ld b,a			;6e9a
	ld a,(hl)			;6e9b
	and a			;6e9c
	ld a,009h		;6e9d   ; Nueve columnas a la derecha...
	jr z,L_6EA3		;6e9f
	ld a,0e7h		;6ea1   ; ...o a la izquierda
L_6EA3:
	add a,b			;6ea3
	pop hl			;6ea4
	inc hl			;6ea5
	ld (hl),a			;6ea6   ; Ahi arranca
	call el_escenario_de_la_ronda		;6ea7   ; Segun el escenario...
	cp 005h		;6eaa
	jr z,L_6EC2		;6eac
	cp 002h		;6eae
	jr z,L_6ECD		;6eb0
	cp 001h		;6eb2
	jr z,L_6EBC		;6eb4
	ld a,0f0h		;6eb6   ; ...sale a una altura y a una velocidad
	ld b,006h		;6eb8
	jr L_6EE0		;6eba
L_6EBC:
	ld a,0f0h		;6ebc
	ld b,00fh		;6ebe
	jr L_6EE0		;6ec0
L_6EC2:
	ld a,046h		;6ec2
	call 0c86ch		;6ec4   ; DISCO: al gancho (suena_2) en vez de `call pide_pieza` | En el escenario 5, ademas, suena
	ld b,0f4h		;6ec7
	ld c,0f0h		;6ec9
	jr L_6ED6		;6ecb
L_6ECD:
	ld a,047h		;6ecd
	call 0c86ch		;6ecf   ; DISCO: al gancho (suena_2) en vez de `call pide_pieza`
	ld b,0f0h		;6ed2
	ld c,0f4h		;6ed4
L_6ED6:
	ld a,(0e134h)		;6ed6
	and a			;6ed9
	ld a,b			;6eda
	jr z,L_6EDE		;6edb
	ld a,c			;6edd
L_6EDE:
	ld b,00fh		;6ede
L_6EE0:
	inc hl			;6ee0   ; La casilla
	ld (hl),a			;6ee1
	inc hl			;6ee2
	ld (hl),b			;6ee3   ; Y el ancho
	call el_escenario_de_la_ronda		;6ee4
	cp 004h		;6ee7
	ret nz			;6ee9
	ld a,(0e1a3h)		;6eea
	ld hl,06efah		;6eed
	call lee_la_entrada_de_la_tabla		;6ef0   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,006h		;6ef3
	ld (de),a			;6ef5
	xor a			;6ef6
	inc de			;6ef7
	ld (de),a			;6ef8
	ret			;6ef9

; ----------------------------------------------------------------------
; DATOS mas_tres_variables: 0xE1AB, 0xE1AD y 0xE1AF, desde 0x6EED con (0xE1A3)
;   0x6efa..0x6f00  (6 bytes)
DATA_mas_tres_variables:
	defw 0e1abh,0e1adh,0e1afh	; 6efa

; ----------------------------------------------------------------------
; DATOS y_otras_tres: 0xE1E4, 0xE1E8 y 0xE1EC, desde 0x6E6C
;   0x6f00..0x6f06  (6 bytes)
DATA_y_otras_tres:
	defw 0e1e4h,0e1e8h,0e1ech	; 6f00

; ----------------------------------------------------------------------
; DATOS tres_casillas: 0x7E, 0x8E y 0x9E; 0x6F0F del cartucho las indexa con
;   el mismo (0xE1A3)
;   0x6f06..0x6f09  (3 bytes)
DATA_tres_casillas:
	defb 07eh,08eh,09eh	; 6f06

; ======================================================================
; CODIGO 0x6f09..0x7026  (285 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ======================================================================
; LAS TRES COSAS QUE VUELAN
; ======================================================================
; Cada escenario lanza lo suyo, pero las tres ranuras se mueven con el
; mismo codigo: el estado (0xE1A7..0xE1A9) reparte, y de ahi salen la
; casilla, el color y lo que avanza.
; ----------------------------------------------------------------------
mueve_lo_que_vuela:
	call el_escenario_de_la_ronda		;6f09   ; En que escenario
	cp 007h		;6f0c   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	jp z,L_784F		;6f0e   ; El 7 tiene lo suyo
	cp 006h		;6f11
	jp z,L_7550		;6f13   ; Y el 6, tambien
	cp 000h		;6f16
	ret z			;6f18   ; Los escenarios 0 y 3 no lanzan nada
	cp 003h		;6f19
	ret z			;6f1b
	ld hl,0e1e5h		;6f1c   ; La primera de las tres
	ld a,(0e1a4h)		;6f1f   ; Su cuenta
	ld de,0e1a7h		;6f22   ; Su estado
	ld ix,0e1abh		;6f25   ; Su sitio
	ld iy,0e1b1h		;6f29   ; Y su coordenada
	call baja_la_espera_de_lo_que_vuela		;6f2d
	ld hl,0e1e9h		;6f30   ; La segunda
	ld a,(0e1a5h)		;6f33
	ld de,0e1a8h		;6f36
	ld ix,0e1adh		;6f39
	ld iy,0e1b4h		;6f3d
	call baja_la_espera_de_lo_que_vuela		;6f41
	ld hl,0e1edh		;6f44   ; Y la tercera
	ld a,(0e1a6h)		;6f47
	ld de,0e1a9h		;6f4a
	ld ix,0e1afh		;6f4d
	ld iy,0e1b7h		;6f51
baja_la_espera_de_lo_que_vuela:
	ld b,a			;6f55
	ld a,(iy+001h)		;6f56   ; La espera
	and a			;6f59
	jr z,L_6F5D		;6f5a   ; Ya esta a cero
	dec a			;6f5c   ; Una menos
L_6F5D:
	ld (iy+001h),a		;6f5d
	ld a,(de)			;6f60   ; El estado
	and a			;6f61
	ret z			;6f62   ; Cero: no hay nada volando
	dec a			;6f63   ; Estado 1: volando
	jr z,L_6FA8		;6f64
	dec a			;6f66   ; Estado 2: se apaga
	jr z,L_6F9A		;6f67
	dec a			;6f69   ; Estado 3
	jr z,L_6F7A		;6f6a
	dec a			;6f6c   ; Estado 4: se apaga tambien
	jr z,L_6F9A		;6f6d
	dec a			;6f6f   ; Estado 5
	jr z,L_6F82		;6f70
	ld b,008h		;6f72   ; Y si no, la casilla 0xD4
	ld c,007h		;6f74
	ld a,0d4h		;6f76
	jr L_6F8C		;6f78
L_6F7A:
	ld b,001h		;6f7a   ; Estado 3: casilla 0xC4 y color 0x0D
	ld c,00dh		;6f7c
	ld a,0c4h		;6f7e
	jr L_6F8C		;6f80
L_6F82:
	ld b,001h		;6f82   ; Estado 5: casilla 0xC8, color 0x0F...
	ld c,00fh		;6f84
	ld a,0c8h		;6f86
	dec hl			;6f88
	ld (hl),06fh		;6f89   ; ...y la de al lado a 0x6F
	inc hl			;6f8b
L_6F8C:
	inc hl			;6f8c
	ld (hl),a			;6f8d   ; Poner la casilla
	inc hl			;6f8e
	ld a,c			;6f8f
	ld (hl),a			;6f90   ; Y el color
	ld a,(iy+001h)		;6f91
	cp b			;6f94   ; Todavia no le toca cambiar
	ret nc			;6f95
	ex de,hl			;6f96
	dec (hl)			;6f97   ; Un estado menos
	ex de,hl			;6f98
	ret			;6f99
L_6F9A:
	xor a			;6f9a   ; Apagarlo todo: casilla...
	ld (hl),a			;6f9b
	ld (de),a			;6f9c   ; ...estado...
	ld (iy+000h),a		;6f9d   ; ...sitio y cuenta
	ld (iy+002h),a		;6fa0
	dec hl			;6fa3
	ld a,0e0h		;6fa4   ; Y aparcar su sprite
	ld (hl),a			;6fa6
	ret			;6fa7
L_6FA8:
	call el_escenario_de_la_ronda		;6fa8   ; En que escenario
	cp 004h		;6fab   ; El 4 va por otro lado
	jr z,$+129		;6fad
	cp 001h		;6faf
	push af			;6fb1
	call z,sube_o_baja_una_fila		;6fb2   ; En el 1, ademas, ondea
	pop af			;6fb5
	cp 005h		;6fb6   ; El escenario 5 va mas deprisa
	push af			;6fb8
	ld a,b			;6fb9   ; Hacia que lado va
	and a			;6fba
	ld a,(0e06ah)		;6fbb   ; Y en que vuelta
	jr nz,L_6FD2		;6fbe
	and a			;6fc0
	jr z,L_6FC4		;6fc1   ; A la derecha: cuatro columnas...
	inc (hl)			;6fc3   ; ...o cinco en la segunda vuelta
L_6FC4:
	inc (hl)			;6fc4
	inc (hl)			;6fc5
	inc (hl)			;6fc6
	pop af			;6fc7
	jr nz,L_6FCC		;6fc8
	inc (hl)			;6fca   ; Y dos mas en el escenario 5
	inc (hl)			;6fcb
L_6FCC:
	ld a,(hl)			;6fcc
	cp 0f8h		;6fcd   ; Pasado 0xF8 se acabo
	ret c			;6fcf
	jr L_6FE2		;6fd0
L_6FD2:
	and a			;6fd2
	jr z,L_6FD6		;6fd3
	dec (hl)			;6fd5   ; A la izquierda, igual pero restando
L_6FD6:
	dec (hl)			;6fd6   ; Tres columnas a la izquierda
	dec (hl)			;6fd7
	dec (hl)			;6fd8
	pop af			;6fd9
	jr nz,L_6FDE		;6fda   ; En el escenario 5...
	dec (hl)			;6fdc   ; ...dos mas
	dec (hl)			;6fdd
L_6FDE:
	ld a,(hl)			;6fde
	cp 008h		;6fdf   ; Y por debajo de 8 se acabo
	ret nc			;6fe1
L_6FE2:
	jr L_6F9A		;6fe2
sube_o_baja_una_fila:
	dec hl			;6fe4   ; La fila
	ld a,(iy+000h)		;6fe5   ; Hacia arriba o hacia abajo?
	and a			;6fe8
	jr nz,L_6FEE		;6fe9
	dec (hl)			;6feb   ; Una fila arriba...
	jr L_6FEF		;6fec
L_6FEE:
	inc (hl)			;6fee   ; ...o abajo
L_6FEF:
	inc (iy+002h)		;6fef   ; Un paso mas de la onda
	ld a,(iy+002h)		;6ff2
	cp 010h		;6ff5   ; A los dieciseis...
	jr c,L_7005		;6ff7
	xor a			;6ff9
	ld (iy+002h),a		;6ffa   ; ...vuelta a empezar...
	ld a,(iy+000h)		;6ffd
	xor 001h		;7000   ; ...y cambia el sentido: eso es lo que la hace ondear
	ld (iy+000h),a		;7002
L_7005:
	inc hl			;7005
	inc hl			;7006
	ld a,(0e003h)		;7007   ; Uno de cada ocho cuadros...
	and 00eh		;700a
	jr nz,L_7013		;700c
	ld b,042h		;700e   ; ...suena el silbido
	call pide_la_pieza_si_nada_lo_impide		;7010
L_7013:
	ld a,(0e003h)		;7013   ; El contador de cuadros...
	rra			;7016
	rra			;7017
	and 003h		;7018   ; ...da dos bits...
	push de			;701a
	ld de,07026h		;701b   ; ...que eligen la casilla: gira
	call suma_a_a_de		;701e   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(de)			;7021
	pop de			;7022
	ld (hl),a			;7023
	dec hl			;7024
	ret			;7025

; ----------------------------------------------------------------------
; DATOS cuatro_casillas_a: 0x701B las indexa con dos bits de una cuenta
;   0x7026..0x702a  (4 bytes)
DATA_cuatro_casillas_a:
	defb 0f0h,0f4h,0f8h,0fch	; 7026

; ----------------------------------------------------------------------
; DATOS cuatro_casillas_b: las mismas cuatro, desde 0x7043, que ademas pone un
;   6 detras
;   0x702a..0x702e  (4 bytes)
DATA_cuatro_casillas_b:
	defb 0f0h,0f4h,0f8h,0fch	; 702a

; ======================================================================
; CODIGO 0x702e..0x7153  (293 bytes)
; ======================================================================


L_702E:
	inc hl			;702e   ; La casilla
	ld a,(0e003h)		;702f
	and 00eh		;7032
	jr nz,L_703B		;7034
	ld b,043h		;7036   ; Otro silbido
	call pide_la_pieza_si_nada_lo_impide		;7038
L_703B:
	ld a,(0e003h)		;703b
	rra			;703e
	rra			;703f
	and 003h		;7040
	push de			;7042
	ld de,0702ah		;7043
	call suma_a_a_de		;7046   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(de)			;7049
	pop de			;704a
	ld (hl),a			;704b
	inc hl			;704c
	ld a,006h		;704d   ; Color 6
	ld (hl),a			;704f
	dec hl			;7050
	dec hl			;7051
	ld a,(ix+001h)		;7052   ; La parte de abajo de la velocidad
	sub 020h		;7055   ; Restarle 0x20: eso es la gravedad
	ld (ix+001h),a		;7057
	jr nc,$+4		;705a   ; Si se pasa...
	dec (ix+000h)		;705c   ; ...se lleva una a la parte de arriba
	ld a,(ix+000h)		;705f   ; La velocidad entera
	sub 000h		;7062
	and a			;7064   ; Sube o baja?
	jp p,L_7074		;7065
	neg		;7068   ; Subiendo: en positivo
	cp 006h		;706a   ; El tope son seis
	jr c,L_7070		;706c
	ld a,006h		;706e
L_7070:
	neg		;7070   ; Y otra vez en negativo
	jr L_707A		;7072
L_7074:
	cp 006h		;7074   ; Bajando: mismo tope
	jr c,L_707A		;7076
	ld a,006h		;7078
L_707A:
	ld (ix+000h),a		;707a   ; Guardar la velocidad recortada
	ld a,b			;707d   ; Hacia que lado va
	and a			;707e
	jr nz,L_70B5		;707f
	ld a,(ix+000h)		;7081   ; Sube o baja?
	and a			;7084
	jp p,L_709E		;7085
	ld a,(hl)			;7088   ; La fila
	dec hl			;7089
	cp 0efh		;708a   ; Entre 0xE0 y 0xEF esta tapando algo...
	jr nc,L_709B		;708c
	cp 0e0h		;708e
	jr c,L_709B		;7090
	ld a,(hl)			;7092   ; ...y si lo que hay debajo es 0xC0...
	cp 0c0h		;7093
	jr nz,L_709B		;7095
	ld a,(iy+000h)		;7097   ; ...se devuelve la casilla que se habia guardado
	ld (hl),a			;709a
L_709B:
	inc hl			;709b
	jr L_70AF		;709c
L_709E:
	ld a,(hl)			;709e   ; Bajando: de 0xF0 en adelante
	dec hl			;709f
	cp 0f0h		;70a0
	jr c,L_70AE		;70a2
	ld a,(hl)			;70a4
	cp 0c0h		;70a5   ; Ya esta tapado?
	jr z,L_70AE		;70a7
	ld (iy+000h),a		;70a9   ; Guardar la casilla de debajo...
	ld (hl),0c0h		;70ac   ; ...y poner la de tapar
L_70AE:
	inc hl			;70ae
L_70AF:
	ld a,(ix+000h)		;70af   ; Sumar la velocidad a la fila
	add a,(hl)			;70b2
	jr L_70E8		;70b3
L_70B5:
	ld a,(ix+000h)		;70b5   ; Por el otro lado igual...
	and a			;70b8
	jp m,L_70CF		;70b9
	ld a,(hl)			;70bc   ; ...pero mirando el borde de arriba
	dec hl			;70bd
	cp 010h		;70be
	jr nc,L_70CC		;70c0
	ld a,(hl)			;70c2
	cp 0c0h		;70c3
	jr z,L_70CC		;70c5
	ld (iy+000h),a		;70c7
	ld (hl),0c0h		;70ca
L_70CC:
	inc hl			;70cc
	jr L_70E3		;70cd
L_70CF:
	ld a,(hl)			;70cf   ; La fila
	dec hl			;70d0
	cp 011h		;70d1   ; Entre 0x11 y 0x20 esta tapando algo
	jr c,L_70E2		;70d3
	cp 020h		;70d5
	jr nc,L_70E2		;70d7
	ld a,(hl)			;70d9   ; Lo que hay debajo es la casilla de tapar?
	cp 0c0h		;70da
	jr nz,L_70E2		;70dc
	ld a,(iy+000h)		;70de   ; Entonces devolver la que se habia guardado
	ld (hl),a			;70e1
L_70E2:
	inc hl			;70e2
L_70E3:
	ld c,(ix+000h)		;70e3   ; Aqui se resta en vez de sumar
	ld a,(hl)			;70e6
	sub c			;70e7
L_70E8:
	ld (hl),a			;70e8   ; La fila nueva
	add a,008h		;70e9   ; Ocho de margen
	ld c,a			;70eb
	ld a,(0e134h)		;70ec   ; De que lado viene
	ld b,00dh		;70ef   ; Trece de alcance...
	and a			;70f1
	jr z,L_70F6		;70f2
	ld b,006h		;70f4   ; ...o seis
L_70F6:
	ld a,(0e156h)		;70f6   ; Donde esta el jugador
	sub b			;70f9
	cp c			;70fa
	ret nc			;70fb   ; Se ha pasado
	add a,013h		;70fc   ; Y por el otro lado
	cp c			;70fe
	ret c			;70ff
	ld a,0e0h		;7100   ; Ha llegado: aparcar el sprite...
	dec hl			;7102
	ld (hl),a			;7103
	xor a			;7104   ; ...y apagar el estado
	ld (de),a			;7105
	ret			;7106
pide_la_pieza_si_nada_lo_impide:
	ld a,(0e10bh)		;7107   ; Hay algo que lo impida?
	and a			;710a
	ret nz			;710b
	ld a,b			;710c   ; Y pedir la pieza
	jp 0c86ch		;710d   ; DISCO: al gancho (suena_2) en vez de `jp pide_pieza`
suelta_una_de_las_tres_del_escenario_0:
	call el_escenario_de_la_ronda		;7110   ; En que escenario
	cp 000h		;7113
	ret nz			;7115   ; Solo el 0
	ld a,(0e137h)		;7116   ; Por que fotograma va el golpe
	cp 006h		;7119
	ret nz			;711b   ; Solo el sexto
	ld a,(0e135h)		;711c   ; Cual de las tres
	cp 003h		;711f
	ret nc			;7121   ; Ya estan las tres fuera
	ld de,07153h		;7122   ; Las tres casillas
	call suma_a_a_de		;7125   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(de)			;7128
	ld (0e1d0h),a		;7129   ; La que toque
	ld hl,0e1d5h		;712c   ; Su lado
	ld de,0e1d7h		;712f   ; Y su estado
	ld a,(0e134h)		;7132
	ld (hl),a			;7135   ; El lado del que sale
	ld a,001h		;7136
	ld (de),a			;7138   ; Estado 1: suelta
	ld a,(0e133h)		;7139   ; La fila del enemigo
	ld b,a			;713c
	ld a,(hl)			;713d
	and a			;713e
	ld a,001h		;713f   ; Una mas...
	jr z,L_7145		;7141
	ld a,0fdh		;7143   ; ...o tres menos, segun el lado
L_7145:
	add a,b			;7145
	ld (0e1d1h),a		;7146   ; Ahi arranca
	ld a,012h		;7149   ; 0x12 cuadros
	ld (0e1d6h),a		;714b
	ld a,045h		;714e   ; Y el pitido
	jp 0c86ch		;7150   ; DISCO: al gancho (suena_2) en vez de `jp pide_pieza`

; ----------------------------------------------------------------------
; DATOS tres_por_0xe135: 0x12, 0x13 y 0x14; 0x7122 las indexa y deja el que
;   salga en (0xE1D0)
;   0x7153..0x7156  (3 bytes)
DATA_tres_por_0xe135:
	defb 012h,013h,014h	; 7153

; ======================================================================
; CODIGO 0x7156..0x71d8  (130 bytes)
; ======================================================================


L_7156:
	ld hl,0e1d6h		;7156
	ld a,(hl)			;7159   ; Le queda tiempo?
	and a			;715a
	jr nz,L_7169		;715b
	ld (0e1d7h),a		;715d   ; Se acabo: apagarlo
	ld (0e1d8h),a		;7160
	ld a,003h		;7163
	ld (0e137h),a		;7165
	ret			;7168
L_7169:
	dec a			;7169   ; Un cuadro menos
	ld (hl),a			;716a
	ld a,(0e1d5h)		;716b   ; De que lado viene
	and a			;716e
	ld b,000h		;716f   ; Sin ajuste...
	jr nz,L_7175		;7171
	ld b,002h		;7173   ; ...o dos
L_7175:
	ld a,(hl)			;7175
	cp 008h		;7176   ; Por debajo de 8 se acabo
	jr nc,L_717B		;7178
	inc b			;717a
L_717B:
	cp 007h		;717b   ; El fotograma 7 va aparte
	jr z,L_71A2		;717d
	ld hl,0e1d1h		;717f   ; La columna
	ld a,b			;7182
	ld c,a			;7183
	and a			;7184   ; Segun el lado...
	ld a,(hl)			;7185
	jr z,L_718E		;7186
	dec c			;7188   ; ...se ajusta de una manera o de otra
	jr z,L_7192		;7189
	dec c			;718b
	jr z,L_7192		;718c
L_718E:
	sub 001h		;718e
	jr L_7194		;7190
L_7192:
	add a,001h		;7192
L_7194:
	ld (hl),a			;7194
	jr c,L_719B		;7195
	cp 01eh		;7197
	jr nz,L_71A2		;7199
L_719B:
	ld hl,0e1d8h		;719b
	ld a,(hl)			;719e
	xor 001h		;719f
	ld (hl),a			;71a1
L_71A2:
	push bc			;71a2   ; La columna...
	ld a,(0e1d1h)		;71a3
	add a,a			;71a6   ; ...por ocho, que es lo que mide una casilla
	add a,a			;71a7
	add a,a			;71a8
	ld b,a			;71a9
	ld a,(0e1d5h)		;71aa   ; De que lado viene
	and a			;71ad
	ld a,b			;71ae
	jr nz,L_71B3		;71af
	add a,00eh		;71b1
L_71B3:
	ld (0e14dh),a		;71b3   ; Ahi va la columna
	ld a,(0e1d8h)		;71b6   ; Hay ajuste?
	and a			;71b9
	jr nz,L_71C2		;71ba
	ld a,(0e1d0h)		;71bc   ; La fila, por ocho
	add a,a			;71bf
	add a,a			;71c0
	add a,a			;71c1
L_71C2:
	ld (0e14ch),a		;71c2   ; Ahi va la fila
	ld bc,(0e1d0h)		;71c5   ; La posicion entera
	ld (0e170h),bc		;71c9
	pop bc			;71cd
	ld hl,071d8h		;71ce   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | La tabla de figuras
	ld a,b			;71d1
	call lee_la_entrada_de_la_tabla		;71d2   ; La que toque
	jp pinta_figura_sin_sprites		;71d5   ; Y a pintarla

; ----------------------------------------------------------------------
; DATOS tabla_de_las_cuatro_figuras: cuatro punteros; cierra en 0x71E0 (con
;   sus punteros recolocados)
;   0x71d8..0x71e0  (8 bytes)
DATA_tabla_de_las_cuatro_figuras:
	defb 0e0h,071h,0e4h,071h,0e8h,071h,0ech,071h	; 71d8  .q.q.q.q

; ----------------------------------------------------------------------
; DATOS cuatro_figuras: las cuatro que apunta, de cuatro bytes cada una;
;   0x71CE elige con B y las pinta con L_675D; 4 figura(s), medidas con
;   tools/formatos.py
;   0x71e0..0x71f0  (16 bytes)
DATA_cuatro_figuras:
	defb 001h,002h,0cah,0c9h	; 71e0
	defb 001h,002h,000h,0cah	; 71e4
	defb 001h,002h,051h,052h	; 71e8
	defb 001h,002h,052h,000h	; 71ec

; ======================================================================
; CODIGO 0x71f0..0x7264  (116 bytes)
; ======================================================================


avanza_el_paso_del_agarre:
	ld a,(0e138h)		;71f0   ; El fotograma
	cp 004h		;71f3
	ret nc			;71f5   ; De 4 en adelante, nada
	ld de,0e1d3h		;71f6   ; La espera
	ld hl,0e1d2h		;71f9   ; Y el paso
	ld a,(de)			;71fc
	and a			;71fd   ; Todavia espera
	jr nz,L_7209		;71fe
	inc (hl)			;7200   ; Un paso mas
	ld a,(hl)			;7201
	cp 005h		;7202
	ret nz			;7204
	ld a,001h		;7205
	ld (de),a			;7207
	ret			;7208
L_7209:
	dec (hl)			;7209   ; Una menos
	ld a,(hl)			;720a
	and a			;720b
	ret nz			;720c   ; Todavia dura
	ld (de),a			;720d   ; Se acabo
	ret			;720e
mueve_el_agarre:
	ld b,000h		;720f   ; B = 0
	ld hl,0e138h		;7211   ; El fotograma
	ld a,(hl)			;7214
	and a			;7215
	jr z,L_7225		;7216   ; Los fotogramas 0 y 1 no llevan ajuste
	dec a			;7218
	jr z,L_7225		;7219
	ld a,(hl)			;721b
	bit 0,a		;721c   ; Y su bit 0 lo elige
	ld a,001h		;721e
	jr nz,L_7224		;7220
	ld a,0ffh		;7222
L_7224:
	ld b,a			;7224
L_7225:
	ld a,(0e133h)		;7225
	add a,b			;7228
	ld (0e1d4h),a		;7229
	ret			;722c
pinta_el_agarre_en_la_ultima_fila:
	call mueve_el_agarre		;722d   ; Mover el agarre
	ld a,(0e137h)		;7230   ; Hay golpe en marcha?
	and a			;7233
	ret nz			;7234
	ld a,(0e138h)		;7235   ; El fotograma
	cp 012h		;7238   ; De 0x12 en adelante, nada
	ret nc			;723a
	ld hl,03a00h		;723b   ; Limpiar la ultima fila
	ld c,020h		;723e
	xor a			;7240
	call rellena_c_bytes_con_filvrm		;7241
	ld de,0e1d2h		;7244   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ld a,(de)			;7247
	ld hl,07264h		;7248
	call suma_a_a_hl		;724b
	ld a,(0e1d4h)		;724e
	add a,(hl)			;7251
	ld (0e171h),a		;7252
	ld a,011h		;7255
	ld (0e170h),a		;7257
	ld hl,0726ah		;725a   ; DISCO: cambia en pinta_el_agarre_en_la_ultima_fila; en el cartucho, `ld hl,07305h / ld a,(de) / call lee_la_entrada_de_la_tabla`
	ld a,(de)			;725d
	call lee_la_entrada_de_la_tabla		;725e
	jp pinta_figura_sin_sprites		;7261

; ----------------------------------------------------------------------
; DATOS ajustes_de_fila_7264: parte (0x72FF-0x7311 del cartucho) de
;   ajustes_de_fila: seis: 0xFC, 0xFD, 0xFE y tres ceros; 0x72E3 del cartucho
;   los indexa con (0xE1D2) y los suma a (0xE1D4) (con sus punteros
;   recolocados)
;   0x7264..0x7276  (18 bytes)
DATA_ajustes_de_fila_7264:
	defb 0fch,0fdh,0feh,000h,000h,000h,076h,072h,07ch,072h,081h,072h,085h,072h,089h,072h	; 7264  ......vr|r.r.r.r
	defb 08eh,072h	; 7274

; ----------------------------------------------------------------------
; DATOS seis_figuras: las que apunta, y cierran al byte en 0x7294; 6
;   figura(s), medidas con tools/formatos.py
;   0x7276..0x7294  (30 bytes)
DATA_seis_figuras:
	defb 001h,004h,0cah,0c9h,0c9h,0c9h	; 7276
	defb 001h,003h,0cah,0c9h,0c9h	; 727c
	defb 001h,002h,0cah,0c9h	; 7281
	defb 001h,002h,051h,052h	; 7285
	defb 001h,003h,051h,051h,052h	; 7289
	defb 001h,004h,051h,051h,051h,052h	; 728e

; ======================================================================
; CODIGO 0x7294..0x7356  (194 bytes)
; ======================================================================


haz_lo_que_solo_hay_con_un_jugador:
	ld a,(0e002h)		;7294   ; Con dos jugadores no hay nada de esto
	bit 5,a		;7297
	ret nz			;7299
	ld a,(0e10bh)		;729a   ; El jugador esta a lo suyo?
	cp 002h		;729d
	ret nc			;729f
	call cuenta_el_descanso_entre_asaltos		;72a0   ; El descanso entre asaltos
	ld a,(0e107h)		;72a3   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Solo en el modo 3...
	cp 003h		;72a6
	ret nz			;72a8
	call reparte_la_subescena_de_la_sopa		;72a9   ; ...hay bicho volando...
	call el_extra_del_cartucho_vecino		;72ac   ; ...y premio del cartucho hermano
	jp L_7492		;72af   ; Y subir sus atributos
cuenta_el_descanso_entre_asaltos:
	ld hl,0e265h		;72b2   ; La cuenta del descanso
	ld a,(hl)			;72b5
	and a			;72b6   ; No hay descanso
	jr z,L_72DA		;72b7
	dec (hl)			;72b9   ; Una menos
	ret nz			;72ba
	ld a,024h		;72bb   ; La barra del jugador, llena otra vez -y su copia pintada-
	ld (0e100h),a		;72bd
	ld (0e101h),a		;72c0
	xor a			;72c3   ; Y el aviso, apagado
	ld (0e108h),a		;72c4
	ld de,0e266h		;72c7   ; De quien era el turno
	ld a,(de)			;72ca
	and a			;72cb
	jr nz,L_72D2		;72cc   ; Del jugador
	ld hl,0e2f1h		;72ce   ; Del otro: una vida suya menos
	dec (hl)			;72d1
L_72D2:
	xor a			;72d2
	ld (de),a			;72d3   ; Limpiar el turno
	ld bc,00000h		;72d4   ; Y a la escena 0
	jp pon_las_escenas_del_jugador_y_del_enemigo		;72d7
L_72DA:
	ld a,(0e100h)		;72da   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Le queda barra al jugador?
	and a			;72dd
	ret z			;72de
	ld a,(0e102h)		;72df   ; Y al otro?
	and a			;72e2
	ret z			;72e3
	ld a,(0e2f1h)		;72e4   ; Le quedan vidas al otro?
	and a			;72e7
	ret z			;72e8
	ld a,(0e008h)		;72e9   ; Se pulso la tecla de rendirse?
	and 020h		;72ec
	ret z			;72ee
	ld b,000h		;72ef   ; B = 0: se rinde el jugador
L_72F1:
	ld a,010h		;72f1   ; 0x10 cuadros de descanso
	ld (0e265h),a		;72f3
	ld a,b			;72f6   ; Y de quien fue
	ld (0e266h),a		;72f7
	ld bc,00404h		;72fa   ; El fotograma de caerse
	call pon_las_escenas_del_jugador_y_del_enemigo		;72fd
	ld hl,0e108h		;7300   ; Es la primera vez?
	ld a,(hl)			;7303
	and a			;7304
	jr z,L_7317		;7305
	ld a,(0e107h)		;7307   ; El modo de juego...
	and 003h		;730a
	cp 003h		;730c
	ld a,093h		;730e   ; ...elige la musica de despues
	jr nz,L_7314		;7310
	ld a,095h		;7312
L_7314:
	ld (0e041h),a		;7314   ; Queda en cola
L_7317:
	ld a,011h		;7317   ; Y suena la de ahora
	jp 0c829h		;7319   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
pinta_el_marcador_de_vidas:
	ld hl,03ae0h		;731c   ; La fila del marcador de vidas
	ld c,010h		;731f   ; Dieciseis casillas...
	xor a			;7321
	call rellena_c_bytes_con_filvrm		;7322   ; ...a cero
	ld a,(0e2f0h)		;7325   ; Las vidas del jugador
	and a			;7328
	jr z,L_7334		;7329   ; Ninguna
	ld c,a			;732b
	ld hl,03ae7h		;732c   ; Se pintan desde 0x3AE7...
	ld a,084h		;732f   ; ...con la casilla 0x84
	call rellena_c_bytes_con_filvrm		;7331
L_7334:
	ld a,(0e003h)		;7334   ; El bit 2 del cuadro...
	bit 2,a		;7337
	ret nz			;7339   ; ...las hace parpadear
	ld a,(0e2f1h)		;733a   ; Las del otro
	and a			;733d
	ret z			;733e
	ld c,a			;733f
	ld hl,03ae3h		;7340   ; Desde 0x3AE3...
	ld a,083h		;7343   ; ...con la 0x83
	jp rellena_c_bytes_con_filvrm		;7345

; ----------------------------------------------------------------------
; ======================================================================
; LA SOPA: SEIS ESCENAS, Y UN SITIO DISTINTO EN CADA RONDA
; ======================================================================
; El cuenco humeante que deja invulnerable un rato. Solo lo hay en la
; FASE 3 de la ronda -0x733E del cartucho exige (0xE107) = 3, que es lo que la tabla
; de 0x4FEF da para (0xE060) = 3- y con UN SOLO jugador (0x7294).
;
; COMO SALE. Al empezar la ronda, 0x4F8C copia a 0xE300 la pareja que le
; toca de `el_sitio_de_la_sopa_por_ronda` (0x4FDF). Aqui, un cuadro de
; cada dos, la escena 0 (0x7362) pregunta por esa pareja: la caja del
; GOLPE del jugador -0xE12C, la CUARTA de las cuatro que monta 0x67AF-
; tiene que caer dentro de una ventana de 11x11 que empieza dos mas alla.
; Y esa cuarta caja NO existe en todos los fotogramas: de los diez
; dibujos de 0x6C83 del cartucho solo la llevan el 1, el 3, el 5 y el 6, que son los
; cuatro ATAQUES. En los demas sale [y][x] = 0 y el `and a` de 0x652B la
; tumba. O sea que no basta con ponerse ahi: hay que PEGAR ahi.
;
; LAS SEIS ESCENAS (la tabla de 0x73F1 del cartucho):
; 0  0x7362  mira el sitio, y si encaja suelta el cuenco arriba
; 1  0x738C  lo baja 0x62 cuadros
; 2  0x73BD  quieto y parpadeando: si lo toca, (0xE29E) = 0xA8
; 3  0x73E8  el destello de 0x20 cuadros, y a aparcar el sprite
; 4  0x73F4  gastar la invulnerabilidad, y (0xE261) = 1
; 5  0x7401  aparcar y volver a la 0
;
; LO QUE DA. (0xE29E) = 0xA8, que baja de uno en uno un cuadro de cada
; dos: 168/25 = SEIS SEGUNDOS Y MEDIO en una maquina de 50 Hz. Mientras
; no valga cero: el golpe del jugador no cuenta (0x5359), el enemigo no
; lanza nada (0x54ED), lo que ya volaba se queda agarrado en vez de
; tocar (0x55D4), no se rompen las ranuras (0x7699), nada toca al
; jugador (0x78F1) y el muneco parpadea (0x6B83). Ademas `coge_el_premio`
; suma 5 al byte de centenas del tanteo: 500 puntos.
;
; Y UNA SOLA VEZ POR RONDA: al agotarse, la escena 4 deja (0xE261) = 1 y
; la escena 0 se planta ahi. Solo el borrado de 0x4F2D -0xE10B en
; adelante, 0x194 bytes- lo devuelve a cero.
; ----------------------------------------------------------------------
reparte_la_subescena_de_la_sopa:
	ld a,(0e003h)		;7348   ; Un cuadro de cada dos
	and 001h		;734b
	ret nz			;734d
	ld bc,(0e262h)		;734e   ; La escena y la subescena de la sopa
	ld a,c			;7352
	call reparte_por_tabla		;7353   ; Repartir

; ----------------------------------------------------------------------
; DATOS tabla_de_subescenas_73f1: 6 entradas, tras el `call reparte_por_tabla`
;   de 0x7353; detras sigue la primera, 0x7362
;   0x7356..0x7362  (12 bytes)
DATA_tabla_de_subescenas_73f1:
	defb 062h,073h,08ch,073h,0bdh,073h,0e8h,073h,0f4h,073h,001h,074h	; 7356  bs.s.s.s.s.t

; ======================================================================
; CODIGO 0x7362..0x7456  (244 bytes)
; ======================================================================


L_7362:
	ld a,(0e261h)		;7362   ; Ya hay uno fuera?
	and a			;7365
	ret nz			;7366
	ld hl,0e300h		;7367   ; Esta pegando en el sitio de esta ronda?
	call mira_si_llego_a_su_sitio		;736a
	ret z			;736d   ; No
	ld de,0e250h		;736e   ; Su atributo
	ld a,028h		;7371   ; Fila 0x28
	ld (de),a			;7373
	ld a,(0e003h)		;7374   ; El contador de cuadros...
	srl a		;7377
	ld c,a			;7379
	srl a		;737a
	add a,c			;737c
	add a,020h		;737d   ; ...por 1,5 y mas 0x20: por ahi sale
	inc de			;737f
	ld (de),a			;7380
	inc de			;7381
	ld a,0dch		;7382   ; El patron 0xDC: el cuenco humeante
	ld (de),a			;7384
	inc de			;7385
	ld a,00fh		;7386   ; Y color 0x0F
	ld (de),a			;7388
	jp L_73D3		;7389   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
L_738C:
	ld hl,0e250h		;738c   ; Su atributo
	ld de,0e262h		;738f   ; Y su escena
	ld ix,0e260h		;7392
	ld b,062h		;7396   ; 0x62 cuadros de vida
	call mira_si_el_jugador_esta_en_lo_suyo		;7398   ; Sigue valiendo?
	jr z,L_73A1		;739b
	ld a,005h		;739d   ; No: a la escena 5
	ld (de),a			;739f
	ret			;73a0
L_73A1:
	inc (hl)			;73a1   ; Un cuadro mas
	ld a,(hl)			;73a2
	cp b			;73a3   ; Se le acabo?
	ret c			;73a4
	ld a,0b0h		;73a5   ; Entonces 0xB0 de espera...
	ld (ix+000h),a		;73a7
	ex de,hl			;73aa
	inc (hl)			;73ab   ; ...y a la escena siguiente
	ret			;73ac
mira_si_el_jugador_esta_en_lo_suyo:
	ld a,(0e10bh)		;73ad   ; En que anda el jugador
	dec a			;73b0
	dec a			;73b1
	jr z,L_73BA		;73b2
	dec a			;73b4
	jr z,L_73BA		;73b5
	and 000h		;73b7
	ret			;73b9
L_73BA:
	or 001h		;73ba   ; Devolver "vale"
	ret			;73bc
L_73BD:
	ld hl,0e253h		;73bd   ; La coordenada de la sopa
	call alterna_el_color_del_premio		;73c0   ; Toca al jugador?
	jr z,L_73D8		;73c3
	ld a,0a8h		;73c5   ; 0xA8 de invulnerabilidad
	ld (0e29eh),a		;73c7
	ld de,0e260h		;73ca
	ld hl,0e252h		;73cd
	call coge_el_premio		;73d0   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Sonar y apagarlo
L_73D3:
	ld hl,0e262h		;73d3   ; Una escena mas
	inc (hl)			;73d6
	ret			;73d7
L_73D8:
	call mira_si_el_jugador_esta_en_lo_suyo		;73d8   ; Sigue valiendo?
	jr nz,L_73E2		;73db
	ld hl,0e260h		;73dd   ; La cuenta
	dec (hl)			;73e0
	ret nz			;73e1
L_73E2:
	ld a,005h		;73e2   ; Escena 5
L_73E4:
	ld (0e262h),a		;73e4
	ret			;73e7
L_73E8:
	ld hl,0e260h		;73e8   ; La cuenta
	dec (hl)			;73eb
	ret nz			;73ec
	ld a,0e0h		;73ed
	ld (0e250h),a		;73ef
	jr L_73D3		;73f2
L_73F4:
	ld hl,0e29eh		;73f4
	dec (hl)			;73f7
	ret nz			;73f8
	ld a,001h		;73f9
	ld (0e261h),a		;73fb
L_73FE:
	xor a			;73fe
	jr L_73E4		;73ff
L_7401:
	ld a,0e0h		;7401
	ld (0e250h),a		;7403
	jr L_73FE		;7406

; ----------------------------------------------------------------------
; ======================================================================
; EL PREMIO DE TENER EL YIE AR KUNG-FU I EN LA OTRA RANURA
; ======================================================================
; 0xBED3 rastrea las cuatro ranuras al arrancar y compara dos sumas de
; 16 bytes contra las dos parejas de 0xBF40, que son las de las DOS
; compilaciones del RC-725. Si lo encuentra, deja (0xE450) = 1, y este
; es el UNICO sitio de todo el cartucho que mira esa marca.
;
; NO ES LA SOPA, Y NO LA CAMBIA EN NADA. Es una pieza APARTE, con su
; propio sprite -el patron 0xE0, los cuatro bytes de 0x7456- y su
; propio cartel, la figura de 4x3 casillas de 0x748A que 0x7480 pone en
; la fila 6, columna 14. La sopa vive en 0xE250 y esta en 0xE254: son
; los dos sprites que 0x7492 sube juntos.
;
; CUANDO SALE. Con el cartucho hermano puesto, en la fase 3 y con un
; solo jugador (0x7294), del NIVEL 3 en adelante (0xE053), y con las
; DOS barras bajo minimos: la del jugador por debajo de 9 y la del
; rival por debajo de 13, de 0x24 que es el tope.
;
; QUE DA. Cogerla salta a 0x72F1 con B = 1: 0x10 cuadros de descanso, y
; al agotarse 0x72BB pone la barra DEL JUGADOR a 0x24 otra vez. La del
; rival no se toca, y como (0xE266) queda a 1 nadie pierde una vida.
; Medido en openMSX: las barras pasan de (0x08, 0x0C) a (0x24, 0x0C).
; ----------------------------------------------------------------------
el_extra_del_cartucho_vecino:		; Lo unico que mira 0xE450; ademas pide ronda >= 3
	ld a,(0e450h)		;7408   ; La marca del cartucho vecino
	and a			;740b
	ret z			;740c   ; Sin el, no hay premio
	ld a,(0e053h)		;740d   ; El nivel
	cp 003h		;7410
	ret c			;7412   ; Antes del tercero, tampoco
	ld a,(0e003h)		;7413   ; Un cuadro de cada dos
	and 001h		;7416
	ret nz			;7418
	ld de,0e254h		;7419   ; El atributo donde va
	ld a,(0e271h)		;741c   ; Ya se cogio?
	and a			;741f
	jr nz,L_7449		;7420
	ld a,(0e100h)		;7422   ; La barra del jugador...
	cp 009h		;7425   ; ...tiene que estar por debajo de 9, de 0x24 que es el tope
	jr nc,L_7449		;7427
	ld a,(0e102h)		;7429   ; Y la del rival, por debajo de 13
	cp 00dh		;742c
	jr nc,L_7449		;742e
	ld a,(0e272h)		;7430   ; Por que paso va
	dec a			;7433
	jr z,$+38		;7434
	dec a			;7436
	jr z,$+50		;7437
	ld hl,07456h		;7439   ; Los cuatro bytes del atributo
	ld bc,00004h		;743c   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ldir		;743f   ; Copiados
	call pinta_la_figura_del_premio		;7441   ; Pintar la figura
	ld hl,0e272h		;7444
	inc (hl)			;7447   ; Y un paso mas
	ret			;7448
L_7449:
	ld a,0e0h		;7449   ; Aparcar el sprite
	ld (de),a			;744b
	xor a			;744c
	ld (0e272h),a		;744d   ; Y el paso, a cero
	ret			;7450
apunta_a_las_casillas_guardadas:
	ld de,0e460h		;7451
	jr $+44		;7454

; ----------------------------------------------------------------------
; DATOS los_cuatro_del_extra: 38 78 e0 0f; 0x7439 los copia con ldir y llama a
;   0x7518 del cartucho. Es el premio de haber encontrado el Yie Ar Kung-Fu I
;   en la otra ranura
;   0x7456..0x745a  (4 bytes)
DATA_los_cuatro_del_extra:
	defb 038h,078h,0e0h,00fh	; 7456

; ======================================================================
; CODIGO 0x745a..0x748a  (48 bytes)
; ======================================================================


L_745A:
	ld hl,0e254h		;745a   ; El atributo del premio
	ld de,0e272h		;745d   ; Y su cuenta
	ld ix,0e273h		;7460
	ld b,072h		;7464   ; 0x72 cuadros
	jp L_73A1		;7466
L_7469:
	ld hl,0e257h		;7469   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | La coordenada del premio
	call alterna_el_color_del_premio		;746c   ; Lo ha cogido el jugador?
	ret z			;746f
	xor a			;7470
	ld (0e272h),a		;7471   ; El paso, a cero
	inc a			;7474
	ld (0e271h),a		;7475   ; Y marcarlo como cogido
	ld b,001h		;7478
	jp L_72F1		;747a
pinta_la_figura_del_premio:
	ld de,0748ah		;747d   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | La figura del premio
L_7480:
	ld bc,00e06h		;7480   ; En la fila 6, columna 14
	ld (0e170h),bc		;7483
	jp pinta_figura_sin_sprites		;7487

; ----------------------------------------------------------------------
; DATOS figura_del_extra: la figura de 3x4 que 0x7518 del cartucho pinta en
;   (0xE170) = 0x0E06; 1 figura(s), medida con tools/formatos.py
;   0x748a..0x7492  (8 bytes)
DATA_figura_del_extra:
	defb 003h,004h,001h,0f3h,090h,001h,0f7h,093h	; 748a  ........

; ======================================================================
; CODIGO 0x7492..0x7548  (182 bytes)
; ======================================================================


L_7492:
	ld hl,0e250h		;7492   ; Los ocho bytes del premio...
	ld de,0e090h		;7495
	ld bc,00008h		;7498   ; ...a los atributos de sprite
	ldir		;749b
	ret			;749d
alterna_el_color_del_premio:
	ld a,(0e003h)		;749e   ; El contador de cuadros
	bit 1,a		;74a1   ; Su bit 1 alterna el color...
	ld a,00fh		;74a3
	jr z,L_74A9		;74a5
	ld a,00dh		;74a7
L_74A9:
	ld (hl),a			;74a9   ; ...entre 0x0F y 0x0D: parpadea
	dec hl			;74aa
	dec hl			;74ab
	dec hl			;74ac
	ld a,(0e110h)		;74ad   ; El jugador esta a lo suyo?
	and a			;74b0
	jr nz,L_74BD		;74b1
	ld c,001h		;74b3   ; Montar su caja
	ld b,003h		;74b5
	call monta_la_caja_en_0xe19d		;74b7
	jp se_tocan		;74ba   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Y mirar el toque
L_74BD:
	and 000h		;74bd   ; Sin toque
	ret			;74bf
coge_el_premio:
	ld a,011h		;74c0   ; El pitido del premio
	call 0c829h		;74c2
	ld a,020h		;74c5   ; El sprite, aparcado
	ld (de),a			;74c7
	ld a,0d0h		;74c8   ; Y la coordenada fuera
	ld (hl),a			;74ca
	inc hl			;74cb
	ld a,00fh		;74cc
	ld (hl),a			;74ce
	ld d,005h		;74cf   ; Cinco puntos de tanteo
	jp suma_puntos_en_bcd		;74d1
suelta_una_de_las_tres_del_escenario_6:
	call el_escenario_de_la_ronda		;74d4   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | En que escenario
	cp 006h		;74d7
	ret nz			;74d9   ; Solo el 6
	ld a,(0e137h)		;74da   ; Por que fotograma va el golpe
	cp 006h		;74dd
	ret nz			;74df   ; Solo el sexto
	ld a,(0e135h)		;74e0   ; Cual de las tres
	cp 003h		;74e3
	ret nc			;74e5   ; Ya estan las tres fuera
	ld hl,0e1c0h		;74e6   ; Cual de las dos ranuras toca
	ld a,(hl)			;74e9
	and a			;74ea   ; Ocupada?
	jr z,L_74F3		;74eb
	ld de,0e1b0h		;74ed   ; Entonces la otra
	xor a			;74f0
	jr L_74F8		;74f1
L_74F3:
	ld de,0e1a0h		;74f3   ; La primera
	ld a,001h		;74f6
L_74F8:
	ld (hl),a			;74f8   ; Y apuntar cual queda para la vez siguiente
	ld a,(de)			;74f9
	and a			;74fa   ; Ya estaba fuera?
	ret nz			;74fb
	ld a,001h		;74fc   ; Estado 1: suelta
	ld (de),a			;74fe
	inc de			;74ff
	inc de			;7500
	ld a,087h		;7501   ; Fila 0x87
	ld (de),a			;7503
	inc de			;7504
	inc de			;7505
	ld a,(0e156h)		;7506   ; Donde esta el jugador
	ld b,a			;7509
	ld a,(0e134h)		;750a   ; Por que lado sale
	and a			;750d
	ld a,010h		;750e   ; Dieciseis a un lado...
	jr z,L_7516		;7510
	neg		;7512   ; ...o veinticuatro al otro
	sub 008h		;7514
L_7516:
	add a,b			;7516   ; Sumado a la columna del jugador
	ld (de),a			;7517
	inc de			;7518
	ld a,000h		;7519   ; Sin desplazamiento
	ld (de),a			;751b
	ld a,006h		;751c   ; Casilla 6
	inc de			;751e
	ld (de),a			;751f
	ld a,0f0h		;7520   ; Color 0xF0
	inc de			;7522
	ld (de),a			;7523
	ld a,007h		;7524   ; Y ancho 7
	inc de			;7526
	ld (de),a			;7527
	ld a,(0e134h)		;7528   ; El lado
	inc de			;752b
	ld (de),a			;752c
	ld hl,07548h		;752d   ; Las cuatro velocidades
	ld a,(0e003h)		;7530   ; El contador de cuadros...
	rra			;7533
	rra			;7534
	rra			;7535
	rra			;7536
	rra			;7537
	rra			;7538
	and 003h		;7539   ; ...da dos bits...
	add a,a			;753b   ; ...y cada velocidad son dos bytes
	call suma_a_a_hl		;753c
	ld a,(hl)			;753f
	inc de			;7540
	inc de			;7541
	ld (de),a			;7542   ; La parte de arriba
	inc hl			;7543
	ld a,(hl)			;7544
	inc de			;7545
	ld (de),a			;7546   ; Y la de abajo
	ret			;7547

; ----------------------------------------------------------------------
; DATOS cuatro_palabras: 0x0400, 0x0360, 0x0250 y 0x0080; 0x752D las indexa
;   con dos bits de (0xE003)
;   0x7548..0x7550  (8 bytes)
DATA_cuatro_palabras:
	defw 00400h,00360h,00250h,00080h	; 7548

; ======================================================================
; CODIGO 0x7550..0x7715  (453 bytes)
; ======================================================================


L_7550:
	call mira_los_toques_y_repasa_las_dos_ranuras		;7550   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Mover lo del escenario 6
	ld ix,0e1a0h		;7553   ; La primera ranura
	ld hl,0e1abh		;7557
	ld de,0e1a3h		;755a
	call reparte_por_el_estado_de_la_ranura		;755d   ; Moverla
	call sube_los_atributos_de_las_dos_ranuras		;7560   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Y subir sus sprites
	ld ix,0e1b0h		;7563   ; La segunda
	ld hl,0e1bbh		;7567
	ld de,0e1b3h		;756a
	call reparte_por_el_estado_de_la_ranura		;756d
	jp sube_los_atributos_de_las_dos_ranuras		;7570   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Y sus sprites
reparte_por_el_estado_de_la_ranura:
	ld a,(0e10bh)		;7573   ; El jugador esta a lo suyo?
	cp 002h		;7576
	ret nc			;7578
	ld a,(ix+000h)		;7579   ; En que estado esta
	and a			;757c
	ret z			;757d   ; Apagada
	dec a			;757e   ; Estado 1
	jr z,L_75D2		;757f
	dec a			;7581   ; Estado 2
	jp z,L_76D0		;7582
	dec a			;7585   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Estado 3
	jp z,L_76D4		;7586
	dec a			;7589   ; Estado 4
	jp z,L_76D8		;758a
	dec a			;758d   ; Estado 5
	jp z,L_75C8		;758e
	dec a			;7591   ; Estado 6
	jp z,L_75B7		;7592
	dec a			;7595   ; Estado 7
	jp z,L_759F		;7596
	ld a,0e0h		;7599   ; Y si no, aparcar el sprite
	dec de			;759b
	ld (de),a			;759c
	jr L_75CD		;759d
L_759F:
	ld a,0c8h		;759f   ; Casilla 0xC8...
	ld b,00fh		;75a1   ; ...y color 0x0F
	call pon_la_casilla_y_el_color_y_descuenta		;75a3
	ret nz			;75a6   ; Todavia no ha acabado
	inc (ix+000h)		;75a7   ; Un estado mas
	ret			;75aa
pon_la_casilla_y_el_color_y_descuenta:
	inc de			;75ab
	inc de			;75ac
	inc de			;75ad
	inc de			;75ae
	ld (de),a			;75af   ; La casilla
	ld a,b			;75b0
	inc de			;75b1
	ld (de),a			;75b2   ; Y el color
	inc hl			;75b3
	inc hl			;75b4
	dec (hl)			;75b5   ; Y una cuenta menos
	ret			;75b6
L_75B7:
	ld a,0d4h		;75b7   ; Casilla 0xD4
	ld b,007h		;75b9   ; Y color 7
	call pon_la_casilla_y_el_color_y_descuenta		;75bb
	ret nz			;75be   ; Todavia no
	ld a,007h		;75bf   ; Estado 7
	ld (ix+000h),a		;75c1
	ld a,010h		;75c4   ; Y 0x10 de cuenta
	ld (hl),a			;75c6
	ret			;75c7
L_75C8:
	ld a,0e0h		;75c8   ; Aparcar el sprite
	ld (ix+002h),a		;75ca
L_75CD:
	xor a			;75cd
	ld (ix+000h),a		;75ce   ; Y el estado, a cero
	ret			;75d1
L_75D2:
	ld a,(ix+009h)		;75d2   ; Hacia que lado va
	and a			;75d5
	jr nz,L_75E6		;75d6
	ld a,(de)			;75d8   ; A la derecha: sumar la parte de abajo...
	add a,(hl)			;75d9
	ld (de),a			;75da
	inc hl			;75db
	inc de			;75dc
	ld a,(de)			;75dd
	adc a,(hl)			;75de   ; ...y la de arriba con el acarreo
	ld (de),a			;75df
	cp 0f0h		;75e0   ; Pasado 0xF0 hay que dar la vuelta
	jr nc,L_75F2		;75e2
	jr L_75FA		;75e4
L_75E6:
	ld a,(de)			;75e6   ; A la izquierda: restar
	sub (hl)			;75e7
	ld (de),a			;75e8
	inc hl			;75e9
	inc de			;75ea
	ld a,(de)			;75eb
	sbc a,(hl)			;75ec
	ld (de),a			;75ed
	cp 010h		;75ee   ; Y por debajo de 0x10, igual
	jr nc,L_75FA		;75f0
L_75F2:
	ld a,(ix+009h)		;75f2
	xor 001h		;75f5   ; Cambiar de sentido
	ld (ix+009h),a		;75f7
L_75FA:
	ex de,hl			;75fa
	inc hl			;75fb   ; La velocidad de caida
	ld a,(hl)			;75fc
	sub 060h		;75fd   ; Menos 0x60: la gravedad
	ld (hl),a			;75ff
	inc hl			;7600
	ld a,(hl)			;7601   ; Con el acarreo a la parte de arriba
	sbc a,000h		;7602
	ld (hl),a			;7604
	ld a,(ix+002h)		;7605   ; La fila...
	sub (hl)			;7608   ; ...menos lo que cae
	ld (ix+002h),a		;7609
	cp 0a0h		;760c   ; Por encima de 0xA0 sigue en el aire
	ret c			;760e
	dec hl			;760f
	dec hl			;7610
	ld a,(hl)			;7611   ; Ha tocado suelo: guardar el rebote
	ld (ix+00eh),a		;7612
	dec hl			;7615
	dec hl			;7616
	ld a,002h		;7617   ; Estado 2
	dec hl			;7619
	dec hl			;761a
	ld (hl),a			;761b
	ld a,010h		;761c   ; Y 0x10 de cuenta
	inc de			;761e
	ld (de),a			;761f
	ld (ix+007h),0f4h		;7620   ; Casilla 0xF4...
	ld (ix+008h),00fh		;7624   ; ...y color 0x0F
	xor a			;7628
	ld (ix+00fh),a		;7629   ; Sin rebotes todavia
	ld a,044h		;762c   ; El pitido del golpe contra el suelo
	jp 0c86ch		;762e   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
mira_los_toques_y_repasa_las_dos_ranuras:
	call mira_si_el_jugador_rompe_alguna_ranura		;7631   ; Mirar si le da al enemigo
	call mira_si_las_dos_le_dan_al_enemigo		;7634   ; Y si le da al jugador
	ld iy,0e1a0h		;7637   ; La primera ranura
	ld de,0e1a0h		;763b
	ld hl,0e1a2h		;763e
	call tumba_al_jugador_si_esta_le_toca		;7641   ; Mirarla
	ld iy,0e1b0h		;7644   ; Y la segunda
	ld de,0e1b0h		;7648
	ld hl,0e1b2h		;764b
tumba_al_jugador_si_esta_le_toca:
	ld a,(de)			;764e   ; Esta suelta?
	dec a			;764f
	ret nz			;7650
	call monta_la_caja_de_dos_y_mira_el_toque		;7651   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Toca al jugador?
	ret z			;7654
	xor a			;7655   ; Si: limpiar sus cuentas...
	ld (iy+00bh),a		;7656
	ld (iy+00ch),a		;7659
	jp devuelve_al_jugador_a_su_sitio		;765c   ; ...y tumbarlo
monta_la_caja_de_dos_y_mira_el_toque:
	ld c,000h		;765f   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Montar la caja...
	call monta_la_caja_de_altura_dos		;7661   ; ...de dos de alto...
	jp se_tocan		;7664   ; ...y mirar el toque
mira_si_las_dos_le_dan_al_enemigo:
	ld hl,0e1a2h		;7667   ; La coordenada de la primera
	ld de,0e1a0h		;766a
	call mira_si_lo_lanzado_le_da_al_enemigo		;766d
	ld hl,0e1b2h		;7670   ; Y la de la segunda
	ld de,0e1b0h		;7673
mira_si_lo_lanzado_le_da_al_enemigo:
	ld a,(de)			;7676   ; Esta suelta?
	dec a			;7677
	ret nz			;7678
	push de			;7679
	ld d,(hl)			;767a   ; Su coordenada
	inc hl			;767b
	call mira_si_esta_dentro_de_la_caja_de_once		;767c   ; Le da al enemigo?
	pop de			;767f   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	ret z			;7680   ; No
	push de			;7681
	ld d,001h		;7682   ; Un punto de tanteo
	call suma_puntos_en_bcd		;7684
	ld a,00bh		;7687   ; El pitido
	call 0c86ch		;7689
	pop de			;768c
	ld a,006h		;768d   ; Estado 6
	ld (de),a			;768f
	ld a,00dh		;7690   ; Y trece bytes mas alla...
	call suma_a_a_de		;7692
	ld a,005h		;7695   ; ...un 5
	ld (de),a			;7697
	ret			;7698
mira_si_el_jugador_rompe_alguna_ranura:
	ld a,(0e29eh)		;7699   ; Con la sopa no se rompen las ranuras
	and a			;769c
	ret nz			;769d
	ld iy,0e1a0h		;769e   ; La primera
	ld hl,0e1a2h		;76a2
	call mira_si_el_jugador_rompe_esta_ranura		;76a5
	ld iy,0e1b0h		;76a8   ; Y la segunda
	ld hl,0e1b2h		;76ac
mira_si_el_jugador_rompe_esta_ranura:
	ld a,(iy+000h)		;76af   ; En que estado esta
	cp 002h		;76b2
	ret c			;76b4   ; Antes del 2 no se puede golpear
	cp 005h		;76b5
	ret nc			;76b7   ; Y del 5 en adelante, tampoco
	ld c,000h		;76b8
	ld b,008h		;76ba   ; Caja de ocho de alto
	call monta_la_caja_en_0xe19d		;76bc
	call se_tocan		;76bf   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Le da el jugador?
	ret z			;76c2   ; No
	call manda_al_enemigo_a_la_escena_4		;76c3   ; Sumar el tanteo
	ld a,005h		;76c6   ; Estado 5: rota
	ld (iy+000h),a		;76c8
	ld a,00ch		;76cb   ; Y el pitido de romperla
	jp 0c86ch		;76cd   ; DISCO: al gancho (suena_2) en vez de `jp pide_pieza`
L_76D0:
	ld b,00fh		;76d0   ; Color 0x0F
	jr L_76DA		;76d2
L_76D4:
	ld b,007h		;76d4   ; Color 7
	jr L_76DA		;76d6
L_76D8:
	ld b,004h		;76d8   ; Color 4
L_76DA:
	ld (ix+007h),0f4h		;76da   ; Casilla 0xF4
	ld (ix+008h),b		;76de
	ld a,(ix+00fh)		;76e1   ; Por que rebote va
	add a,a			;76e4   ; Dos bytes por rebote
	ld hl,07715h		;76e5
	call suma_a_a_hl		;76e8   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(hl)			;76eb
	add a,09ah		;76ec   ; La fila del rebote, mas 0x9A
	ld (ix+002h),a		;76ee
	inc hl			;76f1
	ld a,(ix+00eh)		;76f2
	add a,(hl)			;76f5   ; Y la columna
	ld (ix+004h),a		;76f6
	ld a,(ix+00fh)		;76f9
	inc a			;76fc
	cp 00ah		;76fd
	jr c,L_7702		;76ff
	xor a			;7701
L_7702:
	ld (ix+00fh),a		;7702   ; Guardar el rebote
	dec (ix+00dh)		;7705   ; Un cuadro menos
	ld a,(ix+00dh)		;7708
	ret nz			;770b   ; Todavia dura
	ld a,005h		;770c   ; Cinco cuadros
	ld (ix+00dh),a		;770e
	inc (ix+000h)		;7711   ; Y un estado mas
	ret			;7714

; ----------------------------------------------------------------------
; DATOS diez_parejas: 0x76E5 entra con 2*(ix+15): del primer byte saca (ix+2)
;   sumandole 0x9A, y del segundo (ix+4) sumandole (ix+14)
;   0x7715..0x7729  (20 bytes)
DATA_diez_parejas:
	defb 0fch,006h	; 7715
	defb 0f8h,0f8h	; 7717
	defb 000h,008h	; 7719
	defb 0f6h,0fch	; 771b
	defb 0f8h,00bh	; 771d
	defb 0fah,0feh	; 771f
	defb 0fah,002h	; 7721
	defb 000h,0f4h	; 7723
	defb 0fch,008h	; 7725
	defb 000h,000h	; 7727

; ======================================================================
; CODIGO 0x7729..0x7843  (282 bytes)
; ======================================================================


sube_los_atributos_de_las_dos_ranuras:
	ld de,0e1e4h		;7729   ; Los atributos que se van a subir
	ld hl,0e1a2h		;772c   ; La primera ranura
	call monta_el_atributo_de_una_ranura		;772f
	ld hl,0e1b2h		;7732   ; Y la segunda
monta_el_atributo_de_una_ranura:
	ld a,(hl)			;7735   ; La fila
	ld (de),a			;7736
	inc de			;7737
	inc hl			;7738
	inc hl			;7739
	ld a,(hl)			;773a   ; La columna
	ld (de),a			;773b
	inc de			;773c
	inc hl			;773d
	inc hl			;773e
	inc hl			;773f
	ld a,(hl)			;7740   ; La casilla
	ld (de),a			;7741
	inc de			;7742
	inc hl			;7743
	ld a,(hl)			;7744   ; Y el color
	ld (de),a			;7745
	inc de			;7746
	ret			;7747
suelta_las_tres_a_la_vez_del_escenario_7:
	call el_escenario_de_la_ronda		;7748   ; En que escenario
	cp 007h		;774b
	ret nz			;774d   ; Solo el 7
	ld a,(0e137h)		;774e   ; Por que fotograma va el golpe
	cp 006h		;7751
	ret nz			;7753   ; Solo el sexto
	ld a,(0e135h)		;7754   ; Cual de las tres
	cp 003h		;7757
	ret nc			;7759   ; Ya estan las tres fuera
	ld a,003h		;775a   ; Tres a la vez
	ld (0e1d2h),a		;775c
	ret			;775f
cuenta_la_espera_entre_una_y_otra:
	ld a,(0e10bh)		;7760   ; El jugador esta a lo suyo?
	cp 002h		;7763
	ret nc			;7765
	call el_escenario_de_la_ronda		;7766   ; En que escenario
	cp 007h		;7769
	ret nz			;776b   ; Solo el 7
	ld hl,0e1d3h		;776c   ; La espera entre una y otra
	ld a,(hl)			;776f
	and a			;7770   ; Ya se agoto
	jr z,L_7775		;7771
	dec (hl)			;7773   ; Una menos
	ret			;7774
L_7775:
	ld hl,0e1d2h		;7775   ; Cuantas quedan por soltar
	ld a,(hl)			;7778
	and a			;7779
	ret z			;777a   ; Ninguna
	dec a			;777b
	ld ix,0e1a0h		;777c   ; La primera ranura
	ld de,0e1a0h		;7780
	jr z,L_7798		;7783
	ld ix,0e1b0h		;7785   ; La segunda
	ld de,0e1b0h		;7789
	dec a			;778c
	jr z,L_7798		;778d
	ld ix,0e1c0h		;778f   ; Y la tercera
	ld de,0e1c0h		;7793
	dec a			;7796
	ret nz			;7797
L_7798:
	ld a,(de)			;7798   ; Ocupada?
	and a			;7799
	ret nz			;779a
	ld b,009h		;779b   ; Nueve cuadros de espera
	ld a,(0e102h)		;779d   ; La barra del jugador
	cp 01bh		;77a0   ; Cuanto mas llena...
	jr nc,L_77AC		;77a2
	ld b,006h		;77a4   ; ...mas espera: seis...
	cp 012h		;77a6
	jr nc,L_77AC		;77a8
	ld b,003h		;77aa   ; ...o tres
L_77AC:
	ld a,(0e06ah)		;77ac   ; En que vuelta
	and a			;77af
	jr z,L_77BF		;77b0
	dec a			;77b2
	jr z,L_77B9		;77b3
	ld b,003h		;77b5   ; De la tercera en adelante, tres fijos
	jr L_77BF		;77b7
L_77B9:
	ld a,b			;77b9
	sub 003h		;77ba   ; En la segunda, tres menos
	jr z,L_77BF		;77bc
	ld b,a			;77be
L_77BF:
	ld a,b			;77bf
	ld (0e1d3h),a		;77c0   ; Ahi queda la espera
	dec (hl)			;77c3   ; Una menos por soltar
	ld a,001h		;77c4
	ld (de),a			;77c6   ; Estado 1: suelta
	ld a,020h		;77c7
	inc de			;77c9
	inc de			;77ca
	ld (de),a			;77cb   ; Fila 0x20
	ld a,(0e113h)		;77cc   ; La columna del enemigo
	ld b,a			;77cf
	ld a,(0e003h)		;77d0
	bit 5,a		;77d3   ; El bit 5 del cuadro...
	jr nz,L_77E6		;77d5
	bit 2,a		;77d7   ; ...y el 2 deciden si se desplaza
	ld c,020h		;77d9   ; 0x20 columnas
	jr z,L_77E1		;77db
L_77DD:
	ld a,b			;77dd
	sub c			;77de
	jr nc,L_77E5		;77df
L_77E1:
	ld a,b			;77e1
	add a,c			;77e2
	jr c,L_77DD		;77e3
L_77E5:
	ld b,a			;77e5
L_77E6:
	ld a,(0e003h)		;77e6
	rra			;77e9   ; El contador de cuadros...
	rra			;77ea
	and 003h		;77eb   ; ...da dos bits
	push af			;77ed
	add a,a			;77ee
	push af			;77ef
	ld a,000h		;77f0
	inc de			;77f2
	inc de			;77f3
	inc de			;77f4
	ld (de),a			;77f5   ; Sin desplazamiento
	inc de			;77f6
	ld a,005h		;77f7   ; Ancho 5
	ld (de),a			;77f9
	inc de			;77fa
	pop af			;77fb
	ld hl,07843h		;77fc   ; Las cuatro parejas
	call suma_a_a_hl		;77ff   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(hl)			;7802
	ld (de),a			;7803   ; La casilla
	inc hl			;7804
	inc de			;7805
	ld a,(hl)			;7806   ; Y el color
	ld (de),a			;7807
	pop af			;7808
	ld hl,0784bh		;7809   ; Y las dos de la otra tabla
	call suma_a_a_hl		;780c   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(0e003h)		;780f
	bit 1,a		;7812   ; El bit 1 del cuadro elige el sentido
	ld a,(hl)			;7814
	ld c,a			;7815
	jr nz,L_7822		;7816
L_7818:
	ld a,b			;7818
	sub c			;7819   ; A la izquierda, si cabe
	jr c,L_7822		;781a
	ld b,a			;781c
	xor a			;781d   ; Sentido 0 y casilla 0xF4
	ld c,0f4h		;781e
	jr L_782B		;7820
L_7822:
	ld a,b			;7822
	add a,c			;7823   ; A la derecha
	jr c,L_7818		;7824
	ld b,a			;7826
	ld a,001h		;7827   ; Sentido 1 y casilla 0xF0
	ld c,0f0h		;7829
L_782B:
	ld (ix+00bh),a		;782b   ; El sentido
	ld (ix+004h),b		;782e   ; La columna
	ld (ix+009h),c		;7831   ; Y la casilla
	ld a,002h		;7834   ; Dos cosas mas por soltar
	ld (0e1d1h),a		;7836
	ld b,0eeh		;7839   ; El borde se pone claro: eso es el fogonazo
	call pon_el_color_del_borde		;783b
	ld a,04ah		;783e   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Y suena
	jp 0c86ch		;7840

; ----------------------------------------------------------------------
; DATOS cuatro_parejas_a: 0x77FC las indexa y copia las dos mitades seguidas
;   0x7843..0x784b  (8 bytes)
DATA_cuatro_parejas_a:
	defb 000h,005h	; 7843
	defb 000h,001h	; 7845
	defb 080h,002h	; 7847
	defb 000h,000h	; 7849

; ----------------------------------------------------------------------
; DATOS dos_parejas_b: las que carga 0x7809 justo despues
;   0x784b..0x784f  (4 bytes)
DATA_dos_parejas_b:
	defb 070h,020h	; 784b
	defb 038h,000h	; 784d

; ======================================================================
; CODIGO 0x784f..0x786e  (31 bytes)
; ======================================================================


L_784F:
	ld a,(0e10bh)		;784f   ; El jugador esta a lo suyo?
	cp 002h		;7852
	jr nc,L_7860		;7854
	ld hl,0e1d1h		;7856   ; Queda fogonazo?
	ld a,(hl)			;7859
	and a			;785a
	jr z,L_7860		;785b
	dec (hl)			;785d   ; Uno menos
	jr L_7865		;785e
L_7860:
	ld b,0e0h		;7860   ; Se acabo: el borde, negro otra vez
	call pon_el_color_del_borde		;7862
L_7865:
	call sube_los_atributos_de_las_tres_ranuras		;7865   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Subir los atributos
	ld a,(0e1d0h)		;7868   ; Y repartir por el estado
	call reparte_por_tabla		;786b

; ----------------------------------------------------------------------
; DATOS tabla_de_saltos_786e: Tabla de saltos de la despachadora 0x403A tras
;   el call de 0x786B: 2 punteros a rutinas (0x7872, 0x792D)
;   0x786e..0x7872  (4 bytes)
DATA_tabla_de_saltos_786e:
	defb 072h,078h,02dh,079h	; 786e

; ======================================================================
; CODIGO 0x7872..0x79c6  (340 bytes)
; ======================================================================


L_7872:
	call mira_si_alguna_toca_al_jugador		;7872   ; Mirar si le da al jugador
	ld ix,0e1a0h		;7875   ; La primera de las tres
	ld de,0e1a0h		;7879
	ld hl,0e1a5h		;787c
	call hazle_caer_o_apagala		;787f
	ld ix,0e1b0h		;7882   ; La segunda
	ld de,0e1b0h		;7886
	ld hl,0e1b5h		;7889
	call hazle_caer_o_apagala		;788c
	ld ix,0e1c0h		;788f   ; Y la tercera
	ld de,0e1c0h		;7893
	ld hl,0e1c5h		;7896
hazle_caer_o_apagala:
	ld a,(0e10bh)		;7899   ; El jugador esta a lo suyo?
	cp 002h		;789c
	ret nc			;789e
	ld a,(de)			;789f   ; En que estado esta
	and a			;78a0
	ret z			;78a1   ; Apagada
	dec a			;78a2   ; Estado 1: cayendo
	jr z,L_78AD		;78a3
	xor a			;78a5   ; Y si no, apagarla...
	ld (de),a			;78a6
	ld a,0e0h		;78a7   ; ...y aparcar su sprite
	inc de			;78a9
	inc de			;78aa
	ld (de),a			;78ab
	ret			;78ac
L_78AD:
	inc de			;78ad
	ld a,(de)			;78ae   ; La fila, parte de abajo...
	add a,(hl)			;78af
	ld (de),a			;78b0
	inc de			;78b1
	inc hl			;78b2
	ld a,(de)			;78b3   ; ...y de arriba, con el acarreo
	adc a,(hl)			;78b4
	ld (de),a			;78b5
	cp 0a0h		;78b6   ; Pasado 0xA0 se acabo
	jr nc,L_78DC		;78b8
	inc de			;78ba
	inc hl			;78bb
	ld a,(ix+00bh)		;78bc   ; Hacia que lado va
	and a			;78bf
	jr nz,L_78D0		;78c0
	ld a,(de)			;78c2   ; A la derecha: sumar la columna
	add a,(hl)			;78c3
	ld (de),a			;78c4
	inc de			;78c5
	inc hl			;78c6
	ld a,(de)			;78c7
	adc a,(hl)			;78c8
	ld (de),a			;78c9
	cp 0f0h		;78ca   ; Sin pasar de 0xF0
	jr nc,L_78DC		;78cc
	jr L_78E2		;78ce
L_78D0:
	ld a,(de)			;78d0   ; A la izquierda: restar
	sub (hl)			;78d1
	ld (de),a			;78d2
	inc de			;78d3
	inc hl			;78d4
	ld a,(de)			;78d5
	sbc a,(hl)			;78d6
	ld (de),a			;78d7
	cp 010h		;78d8   ; Sin bajar de 0x10
	jr nc,L_78E2		;78da
L_78DC:
	ld a,002h		;78dc   ; Estado 2: se apaga
	ld (ix+000h),a		;78de
	ret			;78e1
L_78E2:
	ld a,(0e003h)		;78e2   ; El bit 1 del cuadro...
	bit 1,a		;78e5
	ld a,00fh		;78e7   ; ...alterna el color entre 0x0F...
	jr z,L_78ED		;78e9
	ld a,006h		;78eb   ; ...y 6: destella
L_78ED:
	inc hl			;78ed
	inc hl			;78ee
	ld (hl),a			;78ef   ; Ahi va el color
	ret			;78f0
mira_si_alguna_toca_al_jugador:
	ld a,(0e29eh)		;78f1   ; Con la sopa no toca nada al jugador
	and a			;78f4
	ret nz			;78f5
	ld iy,0e1a0h		;78f6   ; La primera
	ld de,0e1a0h		;78fa
	ld hl,0e1a2h		;78fd
	call enciende_el_rayo_si_esta_toca		;7900
	ld iy,0e1b0h		;7903   ; La segunda
	ld de,0e1b0h		;7907
	ld hl,0e1b2h		;790a
	call enciende_el_rayo_si_esta_toca		;790d
	ld iy,0e1c0h		;7910   ; Y la tercera
	ld de,0e1c0h		;7914
	ld hl,0e1c2h		;7917
enciende_el_rayo_si_esta_toca:
	call monta_la_caja_de_dos_y_mira_el_toque		;791a   ; Toca al jugador?
	ret z			;791d   ; No
	ld a,001h		;791e
	ld (0e1d0h),a		;7920   ; Estado 1 del rayo
	ld a,002h		;7923
	ld (iy+000h),a		;7925   ; Y esta, apagandose
	ld a,00ch		;7928   ; El pitido
	jp 0c86ch		;792a   ; DISCO: al gancho (suena_2) en vez de `jp pide_pieza`
L_792D:
	xor a			;792d   ; Apagar el rayo
	ld (0e1d0h),a		;792e
manda_al_enemigo_a_la_escena_4:
	ld a,004h		;7931   ; El enemigo pasa a la escena 4
	ld (0e130h),a		;7933
	xor a			;7936
	ld (0e10bh),a		;7937   ; Y el jugador queda a lo suyo...
	inc a			;793a
	ld (0e110h),a		;793b   ; ...con la escena 1
	jp L_53BC		;793e
sube_los_atributos_de_las_tres_ranuras:
	ld hl,0e1a2h		;7941   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Los tres atributos...
	ld de,0e1e4h		;7944   ; ...a la copia que se sube
	call monta_el_atributo_de_una_de_las_tres		;7947
	ld hl,0e1b2h		;794a
	call monta_el_atributo_de_una_de_las_tres		;794d
	ld hl,0e1c2h		;7950
monta_el_atributo_de_una_de_las_tres:
	ld a,(hl)			;7953   ; La fila
	ld (de),a			;7954
	inc de			;7955
	inc hl			;7956
	inc hl			;7957
	ld a,(hl)			;7958   ; La columna
	ld (de),a			;7959
	inc de			;795a
	inc hl			;795b
	inc hl			;795c
	inc hl			;795d
	inc hl			;795e
	inc hl			;795f
	ld a,(hl)			;7960   ; La casilla
	ld (de),a			;7961
	inc de			;7962
	inc hl			;7963
	ld a,(hl)			;7964   ; Y el color
	ld (de),a			;7965
	inc de			;7966
	ret			;7967
suelta_una_de_las_tres_del_escenario_3:
	call el_escenario_de_la_ronda		;7968   ; En que escenario
	cp 003h		;796b
	ret nz			;796d   ; Solo el 3
	ld a,(0e137h)		;796e   ; Por que fotograma va el golpe
	cp 006h		;7971
	ret nz			;7973   ; Solo el sexto
	ld a,(0e135h)		;7974   ; Cual de las tres
	cp 003h		;7977
	ret nc			;7979   ; Ya estan las tres fuera
	ld hl,0e1b0h		;797a   ; La segunda ranura
	ld a,001h		;797d
	ld (hl),a			;797f   ; Estado 1
	inc hl			;7980
	inc hl			;7981
	ld a,(0e155h)		;7982   ; La fila del enemigo
	ld (hl),a			;7985
	inc hl			;7986
	inc hl			;7987
	ld a,(0e156h)		;7988   ; Y su columna
	ld (hl),a			;798b
	ld a,0f0h		;798c   ; Casilla 0xF0
	ld (0e1b9h),a		;798e
	ld a,00fh		;7991
	ld (0e1bah),a		;7993
	ld a,04dh		;7996
	call 0c86ch		;7998   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	jp L_7BE3		;799b
haz_lo_del_escenario_que_toque:
	call elige_el_color_que_parpadea		;799e
	jp L_7B92		;79a1
elige_el_color_que_parpadea:
	ld hl,0e003h		;79a4   ; Casilla 0xF0
	ld a,(hl)			;79a7
	bit 2,a		;79a8
	ld b,00fh		;79aa
	jr z,L_79B0		;79ac
	ld b,001h		;79ae
L_79B0:
	ld a,(hl)			;79b0
	bit 3,a		;79b1
	ld a,0f0h		;79b3
	jr z,L_79B9		;79b5
	ld a,0f4h		;79b7
L_79B9:
	ld hl,0e1b9h		;79b9   ; La casilla...
	ld (hl),a			;79bc
	inc hl			;79bd
	ld (hl),b			;79be   ; ...y el color
	ld hl,0e1b0h		;79bf   ; El estado
	ld a,(hl)			;79c2
	call reparte_por_tabla		;79c3   ; Y a el

; ----------------------------------------------------------------------
; DATOS tabla_de_subescenas_7a61: 7 entradas, tras el `call reparte_por_tabla`
;   de 0x79C3; detras sigue la primera, 0x79D4
;   0x79c6..0x79d4  (14 bytes)
DATA_tabla_de_subescenas_7a61:
	defb 0d4h,079h,0dah,079h,029h,07ah,0cdh,07ah,04fh,07bh,066h,07bh,071h,07bh	; 79c6  .y.y)z.zO{f{q{

; ======================================================================
; CODIGO 0x79d4..0x7abd  (233 bytes)
; ======================================================================


L_79D4:
	ld a,0e0h		;79d4
	ld (0e1b2h),a		;79d6
	ret			;79d9
L_79DA:
	ld hl,0e1b1h		;79da   ; La columna, parte de abajo
	ld a,(hl)			;79dd
	sub 0a0h		;79de   ; Menos 0xA0
	ld (hl),a			;79e0
	inc hl			;79e1
	ld a,(hl)			;79e2   ; Y la de arriba, con el acarreo
	sbc a,002h		;79e3
	ld (hl),a			;79e5
	cp 030h		;79e6   ; Todavia no ha llegado a 0x30
	ret nc			;79e8
	ld hl,0e1b5h		;79e9   ; La velocidad
	xor a			;79ec
	ld (hl),a			;79ed
	inc hl			;79ee
	ld (hl),a			;79ef
	inc hl			;79f0
	ld a,000h		;79f1
	ld (hl),a			;79f3
	inc hl			;79f4
	ld a,015h		;79f5   ; 0x15 a lo ancho
	ld (hl),a			;79f7
	inc hl			;79f8
	inc hl			;79f9
	inc hl			;79fa
	xor a			;79fb
	ld (hl),a			;79fc
	inc hl			;79fd
	ld a,040h		;79fe   ; 0x40 de referencia
	ld (0e1c0h),a		;7a00
	ld b,a			;7a03
	ld a,(0e1b2h)		;7a04   ; La columna de ahora...
	sub b			;7a07   ; ...menos esa referencia
	ld (hl),a			;7a08
	ld a,(0e1b4h)		;7a09   ; Y la fila
	inc hl			;7a0c
	ld (hl),a			;7a0d
	ld b,a			;7a0e
	inc hl			;7a0f
	xor a			;7a10
	ld (hl),a			;7a11
	inc hl			;7a12
	ld a,(0e1b4h)		;7a13   ; La misma fila...
	sub b			;7a16   ; ...menos ella misma: cero
	ld (hl),a			;7a17
	inc hl			;7a18
	inc hl			;7a19
	ld a,007h		;7a1a   ; Siete de ancho...
	ld (hl),a			;7a1c
	inc hl			;7a1d
	ld (hl),a			;7a1e   ; ...y siete de alto
	ld a,020h		;7a1f   ; 0x20 de espera
	ld (0e1c5h),a		;7a21
L_7A24:
	ld hl,0e1b0h		;7a24
	inc (hl)			;7a27   ; Un estado mas
	ret			;7a28
L_7A29:
	call pide_el_zumbido_si_no_suena_ya		;7a29   ; Mover lo que hay
	ld hl,0e1bdh		;7a2c   ; El desplazamiento
	ld a,(hl)			;7a2f
	cp 080h		;7a30   ; Ya esta en 0x80?
	jr z,L_7A39		;7a32
	inc (hl)			;7a34   ; Subirlo...
	ret c			;7a35
	dec (hl)			;7a36   ; ...y si se paso, dos atras
	dec (hl)			;7a37
	ret			;7a38
L_7A39:
	ld hl,0e1c5h		;7a39   ; La espera
	ld a,(hl)			;7a3c
	and a			;7a3d
	jr z,L_7A42		;7a3e
	dec (hl)			;7a40   ; Una menos
	ret			;7a41
L_7A42:
	ld a,(0e1b2h)		;7a42   ; La columna
	cp 032h		;7a45   ; Todavia no ha llegado
	ret nc			;7a47
	ld a,(0e003h)		;7a48   ; El contador de cuadros...
	rra			;7a4b
	rra			;7a4c
	push af			;7a4d
	and 003h		;7a4e   ; ...da dos bits para la velocidad...
	ld (0e1c3h),a		;7a50
	pop af			;7a53
	rra			;7a54   ; ...y otro para el sentido
	rra			;7a55
	and 001h		;7a56
	ld (0e1c4h),a		;7a58
	ld a,032h		;7a5b   ; La columna vuelve a 0x32
	ld (0e1b2h),a		;7a5d
	ld hl,0e1b5h		;7a60   ; La velocidad
	xor a			;7a63
	ld (hl),a			;7a64
	inc hl			;7a65
	ld a,003h		;7a66   ; Tres
	ld (hl),a			;7a68
	inc hl			;7a69
	ld a,(0e1c3h)		;7a6a   ; La velocidad elegida
	add a,a			;7a6d
	ld de,07abdh		;7a6e   ; Sus dos bytes
	call suma_a_a_de		;7a71   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(0e1c4h)		;7a74   ; Y el sentido...
	and a			;7a77
	ld a,(de)			;7a78
	jr z,L_7A7D		;7a79
	neg		;7a7b   ; ...la cambia de signo
L_7A7D:
	ld (hl),a			;7a7d   ; Ahi va
	inc de			;7a7e
	inc hl			;7a7f
	ld a,(0e1c4h)		;7a80   ; Lo mismo con el segundo byte
	and a			;7a83
	ld a,(de)			;7a84
	jr z,L_7A89		;7a85
	neg		;7a87
L_7A89:
	ld (hl),a			;7a89
	inc hl			;7a8a
	inc hl			;7a8b
	inc hl			;7a8c
	xor a			;7a8d
	ld (hl),a			;7a8e
	inc hl			;7a8f
	ld a,(0e1b2h)		;7a90   ; La columna...
	sub 064h		;7a93   ; ...menos 0x64
	ld (hl),a			;7a95
	ld a,(0e1b4h)		;7a96   ; Y la fila
	inc hl			;7a99
	ld (hl),a			;7a9a
	ld b,a			;7a9b
	inc hl			;7a9c
	xor a			;7a9d
	ld (hl),a			;7a9e
	inc hl			;7a9f
	ld a,(0e1b4h)		;7aa0   ; La misma fila menos ella: cero
	sub b			;7aa3
	ld (hl),a			;7aa4
	inc hl			;7aa5
	ld a,064h		;7aa6   ; 0x64 de referencia
	ld (hl),a			;7aa8
	inc hl			;7aa9
	ld a,(0e1c3h)		;7aaa   ; La velocidad otra vez
	add a,a			;7aad
	ld de,07ac5h		;7aae   ; Su tamano
	call suma_a_a_de		;7ab1   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(de)			;7ab4
	ld (hl),a			;7ab5   ; Ancho...
	inc de			;7ab6
	inc hl			;7ab7
	ld a,(de)			;7ab8
	ld (hl),a			;7ab9   ; ...y alto
	jp L_7A24		;7aba

; ----------------------------------------------------------------------
; DATOS cuatro_por_0xe1c3: 0x7A6E entra con 2*(0xE1C3) y NIEGA el valor si
;   (0xE1C4) no es cero
;   0x7abd..0x7ac5  (8 bytes)
DATA_cuatro_por_0xe1c3:
	defb 000h,06ah	; 7abd
	defb 000h,040h	; 7abf
	defb 000h,050h	; 7ac1
	defb 000h,059h	; 7ac3

; ----------------------------------------------------------------------
; DATOS ocho_mas: los que carga 0x7AAE
;   0x7ac5..0x7acd  (8 bytes)
DATA_ocho_mas:
	defb 001h,005h,004h,007h,005h,005h,002h,008h	; 7ac5  ........

; ======================================================================
; CODIGO 0x7acd..0x7c0c  (319 bytes)
; ======================================================================


L_7ACD:
	call pide_el_zumbido_si_no_suena_ya		;7acd   ; Mover lo que hay
	ld a,(0e1b2h)		;7ad0   ; La columna
	cp 032h		;7ad3
	ret nc			;7ad5   ; Todavia no
	ld a,001h		;7ad6
	ld (0e1b0h),a		;7ad8   ; Estado 1
	ret			;7adb
pide_el_zumbido_si_no_suena_ya:
	ld a,(0e032h)		;7adc   ; Ya esta sonando?
	and a			;7adf
	jr nz,L_7AEE		;7ae0
	ld a,(0e10bh)		;7ae2   ; El jugador esta a lo suyo?
	cp 002h		;7ae5
	jr nc,L_7AEE		;7ae7
	ld a,041h		;7ae9   ; El zumbido
	call 0c86ch		;7aeb   ; DISCO: al gancho (suena_2) en vez de `call pide_pieza`
L_7AEE:
	ld a,(0e1c1h)		;7aee   ; La velocidad angular
	ld b,a			;7af1
	ld hl,(0e1bbh)		;7af2   ; La posicion de ahora
	ld de,(0e1b5h)		;7af5   ; Y la velocidad
	call gira_un_paso		;7af9   ; Girarla
	ld (0e1bbh),hl		;7afc   ; Guardar la posicion...
	ld (0e1b5h),de		;7aff   ; ...y la velocidad
	ld a,(0e1c0h)		;7b03   ; La referencia...
	add a,h			;7b06   ; ...sumada a la parte alta
	ld h,a			;7b07
	ld (0e1b1h),hl		;7b08
	ld a,(0e1c2h)		;7b0b
	ld b,a			;7b0e
	ld hl,(0e1beh)		;7b0f
	ld de,(0e1b7h)		;7b12
	call gira_un_paso		;7b16
	ld (0e1beh),hl		;7b19
	ld (0e1b7h),de		;7b1c
	ld a,(0e1bdh)		;7b20
	add a,h			;7b23
	ld h,a			;7b24
	ld (0e1b3h),hl		;7b25
	ret			;7b28

; ----------------------------------------------------------------------
; ---------------------------------------------------------------------
; Un giro hecho a base de sumas: HL y DE son las dos componentes y B
; dice cuantos pasos se dan. Cada paso suma a una lo que vale la otra
; partido por 128, que es como se aproxima un seno sin tablas.
; ----------------------------------------------------------------------
gira_un_paso:
	ld a,d			;7b29   ; La otra componente
	ld c,h			;7b2a   ; Guardar la parte alta
	add a,a			;7b2b   ; Por dos, mirando el signo
	jr nc,L_7B2F		;7b2c
	dec h			;7b2e   ; Negativa: bajar la parte alta
L_7B2F:
	add a,l			;7b2f   ; Sumarla a esta componente
	ld l,a			;7b30
	ld a,000h		;7b31
	adc a,h			;7b33
	cp 080h		;7b34   ; Se desbordo?
	jr nz,L_7B39		;7b36
	ld a,c			;7b38   ; Entonces se deja como estaba
L_7B39:
	ld h,a			;7b39
	ld c,d			;7b3a
	neg		;7b3b   ; Y ahora la otra, cambiada de signo
	add a,a			;7b3d
	jr nc,L_7B41		;7b3e
	dec d			;7b40
L_7B41:
	add a,e			;7b41   ; Sumar a la otra componente
	ld e,a			;7b42
	ld a,000h		;7b43
	adc a,d			;7b45
	cp 080h		;7b46   ; Se desbordo?
	jr nz,L_7B4B		;7b48
	ld a,c			;7b4a   ; Se deja como estaba
L_7B4B:
	ld d,a			;7b4b
	djnz gira_un_paso		;7b4c   ; Tantos pasos como diga B
	ret			;7b4e
L_7B4F:
	ld a,0c4h		;7b4f   ; Casilla 0xC4
	ld hl,0e1b9h		;7b51
	ld (hl),a			;7b54
	inc hl			;7b55
	ld a,006h		;7b56   ; Y color 6
	ld (hl),a			;7b58
	ld hl,0e1c4h		;7b59   ; La cuenta
	dec (hl)			;7b5c
	ret nz			;7b5d   ; Todavia dura
	ld a,0f0h		;7b5e   ; Se acabo: casilla 0xF0
	ld (0e1b9h),a		;7b60
	jp L_7A24		;7b63   ; Y un estado mas
L_7B66:
	ld hl,0e1b2h		;7b66   ; La columna
	inc (hl)			;7b69   ; Una mas
	ld a,(hl)			;7b6a
	cp 098h		;7b6b   ; Hasta 0x98
	ret c			;7b6d
	jp L_7A24		;7b6e   ; Ahi se acaba
L_7B71:
	ld hl,0e1b4h		;7b71   ; La fila
	ld de,0e156h		;7b74   ; Donde esta el jugador
	ld a,(de)			;7b77
	sub 008h		;7b78   ; Ocho por arriba...
	ld b,a			;7b7a
	ld a,(de)			;7b7b
	add a,008h		;7b7c   ; ...y ocho por abajo
	ld c,a			;7b7e
	ld a,(hl)			;7b7f
	ld d,a			;7b80
	add a,010h		;7b81   ; Dieciseis de alto
	cp b			;7b83
	ret c			;7b84   ; Se sale por abajo
	ld a,d			;7b85
	cp c			;7b86   ; Y por arriba
	ret nc			;7b87
	xor a			;7b88   ; Le ha dado: apagarlo...
	ld (0e1b0h),a		;7b89
	ld (0e1c6h),a		;7b8c   ; ...y soltar lo que llevara agarrado
	jp L_7BDB		;7b8f   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Y a repintar el marcador
L_7B92:
	ld hl,0e1b2h		;7b92   ; La coordenada
	ld de,0e1e4h		;7b95   ; Y donde se copia
	ld a,(hl)			;7b98   ; La fila
	ld (de),a			;7b99
	inc de			;7b9a
	inc hl			;7b9b
	inc hl			;7b9c
	ld a,(hl)			;7b9d   ; La columna
	ld (de),a			;7b9e
	inc de			;7b9f
	ld a,005h		;7ba0
	call suma_a_a_hl		;7ba2   ; Cinco bytes mas alla...
	ld a,(hl)			;7ba5   ; ...la casilla
	ld (de),a			;7ba6
	inc de			;7ba7
	inc hl			;7ba8
	ld a,(hl)			;7ba9   ; Y el color
	ld (de),a			;7baa
	ret			;7bab
mueve_lo_agarrado_del_escenario_3:
	call el_escenario_de_la_ronda		;7bac   ; En que escenario
	cp 003h		;7baf
	ret nz			;7bb1   ; Solo el 3
	ld a,(0e1c6h)		;7bb2   ; Hay algo agarrado?
	and a			;7bb5
	ret z			;7bb6   ; No
	ld a,(0e003h)		;7bb7   ; Uno de cada dos cuadros...
	and 002h		;7bba
	jr z,L_7BC0		;7bbc
	pop hl			;7bbe   ; ...se salta el retorno: eso frena al enemigo
	ret			;7bbf
L_7BC0:
	ld hl,0e134h		;7bc0   ; El lado al que mira
	ld a,(0e156h)		;7bc3   ; La columna del jugador
	ld b,a			;7bc6
	ld a,(0e1b4h)		;7bc7   ; Y la de lo agarrado
	cp b			;7bca
	ld a,001h		;7bcb   ; A la derecha: 1
	jr c,L_7BD0		;7bcd
	dec a			;7bcf   ; A la izquierda: 0
L_7BD0:
	ld (hl),a			;7bd0   ; Ahi va el lado
	ld c,a			;7bd1
	ld a,(0e003h)		;7bd2   ; El bit 2 del cuadro decide el fotograma
	bit 2,a		;7bd5
	pop hl			;7bd7
	jp L_8082		;7bd8
L_7BDB:
	ld de,07c56h		;7bdb   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | El rotulo de la fase, en color...
	ld hl,07c0ch		;7bde   ; ...y en patrones
	jr L_7BE9		;7be1
L_7BE3:
	ld de,07c6bh		;7be3   ; La version corta: color...
	ld hl,07c32h		;7be6   ; ...y patrones
L_7BE9:
	push hl			;7be9
	push de			;7bea
	ld hl,012d8h		;7beb   ; El color va a 0x12D8...
	call vuelca_el_guion_con_destino_en_hl		;7bee
	pop de			;7bf1
	ld hl,01698h		;7bf2   ; ...y a 0x1698
	call vuelca_el_guion_con_destino_en_hl		;7bf5
	pop hl			;7bf8
	ex de,hl			;7bf9
	ld hl,032d8h		;7bfa   ; Y el patron a 0x32D8
	call vuelca_el_guion_con_destino_en_hl		;7bfd
	ld hl,032d8h		;7c00   ; Que se espeja sobre 0x3698
	ld de,03698h		;7c03
	ld bc,00028h		;7c06   ; 0x28 patrones
	jp copia_dando_la_vuelta		;7c09   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)

; ----------------------------------------------------------------------
; DATOS guiones_del_marcador_de_fase: cuatro guiones; 0x7C76 del cartucho,
;   0x7C79 del cartucho, 0x7C7E del cartucho y 0x7C81 del cartucho cargan los
;   cuatro; 4 guion(es), medidos con tools/formatos.py
;   0x7c0c..0x7c7c  (112 bytes)
DATA_guiones_del_marcador_de_fase:
	defb 005h,000h,08fh,002h,009h,005h,00fh,01fh,00fh,03fh,016h,04eh,0f0h,03fh,01fh,00fh,007h,087h,004h,0ffh,090h,00fh,01fh,00fh,03fh,016h,04eh,0f0h,03fh,0c0h,0e0h,0f0h,0f0h,0f0h,01ch,03eh,080h,000h	; 7c0c  .........?.N.?..........?.N.?......>..
	defb 008h,000h,0a0h,007h,00bh,007h,01eh,00dh,01fh,07fh,0ffh,0e0h,0f0h,0f8h,078h,078h,0ffh,0ffh,0ffh,00fh,017h,00fh,03ch,01ah,032h,003h,007h,0c0h,0e0h,0f0h,0f0h,0f0h,01ch,03eh,080h,000h	; 7c32  ..............xx......<.2........>..
	defb 00eh,0f0h,082h,0fah,0a0h,005h,009h,003h,0a0h,006h,0f0h,082h,0fah,0a0h,005h,090h,083h,0a0h,0a0h,09ah,000h	; 7c56  .....................
	defb 008h,000h,005h,090h,003h,0a0h,005h,090h,003h,0a0h,00dh,090h,083h,0a0h,0a0h,09ah,000h	; 7c6b  .................

; ======================================================================
; CODIGO 0x7c7c..0x7d09  (141 bytes)
; ======================================================================


mueve_lo_agarrado_o_reparte:
	call el_escenario_de_la_ronda		;7c7c   ; En que escenario
	cp 000h		;7c7f
	jr nz,L_7C8A		;7c81
	ld a,(0e1d7h)		;7c83   ; En el 0, si hay algo agarrado...
	and a			;7c86
	jp nz,L_7156		;7c87   ; ...se mueve eso
L_7C8A:
	call suelta_una_de_las_tres_del_escenario_3		;7c8a   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Lo del escenario 3
	call cuenta_la_espera_entre_una_y_otra		;7c8d   ; Lo del 7
	call mueve_lo_que_vuela		;7c90   ; Y lo de los demas
	ld a,(0e137h)		;7c93   ; Hay golpe en marcha?
	and a			;7c96
	jr z,L_7CAB		;7c97
	call lanza_algo_si_el_escenario_lo_lleva		;7c99   ; Si: seguirlo por cada escenario
	call suelta_una_de_las_tres_del_escenario_0		;7c9c   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio)
	call suelta_las_tres_a_la_vez_del_escenario_7		;7c9f
	call suelta_una_de_las_tres_del_escenario_6		;7ca2
L_7CA5:
	ld hl,0823fh		;7ca5   ; Y sacar el fotograma de la tabla
	jp L_6DE9		;7ca8
L_7CAB:
	call el_escenario_de_la_ronda		;7cab   ; En que escenario
	cp 000h		;7cae
	call z,avanza_el_paso_del_agarre		;7cb0   ; En el 0 hay ademas que agarrar
	ld a,(0e118h)		;7cb3   ; Por que fotograma va el jugador
	cp 010h		;7cb6   ; De 0x10 en adelante no se hace nada
	jp nc,L_7D49		;7cb8
	ld a,(0e002h)		;7cbb   ; El modo de juego
	and 003h		;7cbe
	dec a			;7cc0
	jp z,lo_maneja_la_maquina		;7cc1   ; Modo 1: lo maneja la maquina
	call mide_la_distancia		;7cc4   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | A que distancia esta
	ld a,b			;7cc7
	cp 004h		;7cc8   ; De lejos vale cualquier orden
	ld de,0e052h		;7cca   ; El mando del segundo
	jr nc,L_7CE5		;7ccd
	ld a,(de)			;7ccf   ; De cerca, las ordenes 0x11, 0x12...
	and 01fh		;7cd0
	cp 011h		;7cd2
	jr z,L_7CE2		;7cd4
	cp 012h		;7cd6
	jr z,L_7CE2		;7cd8
	cp 014h		;7cda   ; ...0x14 y 0x18...
	jr z,L_7CE2		;7cdc
	cp 018h		;7cde
	jr nz,L_7CE5		;7ce0
L_7CE2:
	ld a,010h		;7ce2   ; ...se cambian por el 0x10 pelado
	ld (de),a			;7ce4
L_7CE5:
	ld hl,0e13dh		;7ce5   ; Lo que se pedia
	ld a,(hl)			;7ce8
	inc hl			;7ce9
	ld (hl),a			;7cea   ; Se guarda como "lo de antes"
	dec hl			;7ceb
	ld a,(de)			;7cec   ; Y lo de ahora, con sus cinco bits
	and 01fh		;7ced
	ld (hl),a			;7cef
	and a			;7cf0   ; Nada
	jr z,L_7D03		;7cf1
	cp 002h		;7cf3   ; Las cuatro direcciones solas...
	jr z,L_7D03		;7cf5
	cp 004h		;7cf7
	jr z,L_7D03		;7cf9
	cp 008h		;7cfb
	jr z,L_7D03		;7cfd   ; ...no interrumpen lo que haya
	inc hl			;7cff
	xor (hl)			;7d00   ; Lo mismo que antes?
	jr z,L_7D06		;7d01   ; DISCO: 75 bytes distintos del cartucho, con bytes de mas o de menos (tras mueve_lo_agarrado_o_reparte)
L_7D03:
	ld a,(de)			;7d03   ; Entonces vale la orden entera
	and 01fh		;7d04
L_7D06:
	call reparte_por_tabla		;7d06   ; Y a la que sea

; ----------------------------------------------------------------------
; DATOS tabla_de_saltos_7d09: Tabla de saltos de la despachadora 0x403A tras
;   el call de 0x7D06: 32 punteros a rutinas (0x7D49, 0x7D49, 0x7D5D, 0x7D49,
;   0x7D92, 0x7D4E, 0x7D64, 0x7D49, 0x7D6D, 0x7D52, 0x7D61, 0x7D49, 0x7D49,
;   0x7D49, 0x7D49, 0x7D49, 0x7DBB, 0x7D5A, 0x7DBF, 0x7D49, 0x7DC6, 0x7D4E,
;   0x7D64, 0x7D49, 0x7DC3, 0x7D52, 0x7D61, 0x7D49, 0x7D49, 0x7D49, 0x7D49,
;   0x7D49)
;   0x7d09..0x7d49  (64 bytes)
DATA_tabla_de_saltos_7d09:
	defb 049h,07dh,049h,07dh,05dh,07dh,049h,07dh,092h,07dh,04eh,07dh,064h,07dh,049h,07dh	; 7d09  I}I}]}I}.}N}d}I}
	defb 06dh,07dh,052h,07dh,061h,07dh,049h,07dh,049h,07dh,049h,07dh,049h,07dh,049h,07dh	; 7d19  m}R}a}I}I}I}I}I}
	defb 0bbh,07dh,05ah,07dh,0bfh,07dh,049h,07dh,0c6h,07dh,04eh,07dh,064h,07dh,049h,07dh	; 7d29  .}Z}.}I}.}N}d}I}
	defb 0c3h,07dh,052h,07dh,061h,07dh,049h,07dh,049h,07dh,049h,07dh,049h,07dh,049h,07dh	; 7d39  .}R}a}I}I}I}I}I}

; ======================================================================
; CODIGO 0x7d49..0x7df7  (174 bytes)
; ======================================================================


L_7D49:
	ld b,000h		;7d49   ; Fotograma 0: quieto
L_7D4B:
	jp L_6E29		;7d4b
L_7D4E:
	ld a,001h		;7d4e   ; Mirando a la derecha
	jr L_7D53		;7d50
L_7D52:
	xor a			;7d52   ; Mirando a la izquierda
L_7D53:
	ld (0e134h),a		;7d53   ; El lado
	ld a,003h		;7d56   ; Golpe 3
	jr arranca_el_golpe_de_siete_cuadros		;7d58
L_7D5A:
	xor a			;7d5a   ; Golpe 0
	jr arranca_el_golpe_de_siete_cuadros		;7d5b
L_7D5D:
	ld b,012h		;7d5d   ; Fotograma 0x12
	jr L_7D4B		;7d5f
L_7D61:
	xor a			;7d61   ; A la izquierda
	jr L_7D66		;7d62
L_7D64:
	ld a,001h		;7d64   ; A la derecha
L_7D66:
	ld (0e134h),a		;7d66   ; El lado
	ld a,005h		;7d69   ; Y golpe 5
	jr arranca_el_golpe_de_siete_cuadros		;7d6b
L_7D6D:
	ld a,(0e003h)		;7d6d   ; Uno de cada cuatro cuadros
	and 006h		;7d70
	jr nz,L_7DB8		;7d72
	ld hl,0e133h		;7d74   ; La fila
	ld a,(hl)			;7d77
	cp 01ch		;7d78   ; De 0x1C no pasa...
	jr c,L_7D81		;7d7a
	ld a,005h		;7d7c   ; ...y ahi se queda en 5
	ld (hl),a			;7d7e
	jr L_7D8F		;7d7f
L_7D81:
	push hl			;7d81
	call mide_la_distancia		;7d82   ; A que distancia esta
	pop hl			;7d85   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	and a			;7d86
	jr nz,L_7D8E		;7d87
	ld a,b			;7d89
	dec a			;7d8a   ; Pegado: no se acerca mas
	jp z,L_7D8F		;7d8b
L_7D8E:
	inc (hl)			;7d8e   ; Una fila mas
L_7D8F:
	xor a			;7d8f
	jr L_7DB5		;7d90
L_7D92:
	ld a,(0e003h)		;7d92   ; Uno de cada cuatro
	and 006h		;7d95
	jr nz,L_7DB8		;7d97
	ld hl,0e133h		;7d99   ; La fila
	ld a,(hl)			;7d9c
	cp 005h		;7d9d   ; Por debajo de 5...
	jr nc,L_7DA6		;7d9f
	ld a,01bh		;7da1   ; ...da la vuelta a 0x1B
	ld (hl),a			;7da3
	jr L_7DB3		;7da4
L_7DA6:
	push hl			;7da6
	call mide_la_distancia		;7da7   ; A que distancia
	pop hl			;7daa
	and a			;7dab
	jr z,L_7DB2		;7dac
	ld a,b			;7dae
	dec a			;7daf
	jr z,L_7DB3		;7db0
L_7DB2:
	dec (hl)			;7db2   ; Una fila menos
L_7DB3:
	ld a,001h		;7db3   ; Y mirando al otro lado
L_7DB5:
	ld (0e134h),a		;7db5   ; El lado
L_7DB8:
	jp L_6E1E		;7db8   ; Poner el fotograma
L_7DBB:
	ld a,004h		;7dbb   ; Golpe 4
	jr arranca_el_golpe_de_siete_cuadros		;7dbd
L_7DBF:
	ld a,002h		;7dbf   ; Golpe 2
	jr arranca_el_golpe_de_siete_cuadros		;7dc1
L_7DC3:
	xor a			;7dc3   ; A la izquierda
	jr L_7DC8		;7dc4
L_7DC6:
	ld a,001h		;7dc6   ; A la derecha
L_7DC8:
	ld (0e134h),a		;7dc8   ; El lado
	call el_escenario_de_la_ronda		;7dcb   ; En que escenario
	cp 001h		;7dce   ; El 1 usa el golpe 2...
	ld a,001h		;7dd0
	jr nz,arranca_el_golpe_de_siete_cuadros		;7dd2
	inc a			;7dd4   ; ...y los demas el 1
arranca_el_golpe_de_siete_cuadros:
	call pon_el_tipo_de_golpe		;7dd5   ; Arrancar el golpe
	ld a,007h		;7dd8   ; Siete cuadros
	jr L_7DE1		;7dda
pon_el_tipo_de_golpe:
	ld (0e135h),a		;7ddc   ; El tipo de golpe
	ld a,010h		;7ddf   ; Y dieciseis cuadros
L_7DE1:
	ld (0e137h),a		;7de1
	ret			;7de4

; ----------------------------------------------------------------------
; ======================================================================
; CUANDO LO MANEJA LA MAQUINA
; ======================================================================
; Aqui no hay mando: el escenario elige una de las ocho rutinas de
; apuntadas que se van gastando.
; ----------------------------------------------------------------------
lo_maneja_la_maquina:
	call corrige_el_lado_segun_la_fila		;7de5   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Corregir la fila si se salio
	call saca_lo_siguiente_de_la_cola_del_lado		;7de8   ; Gastar la cola de un lado
	call saca_lo_siguiente_de_la_otra_cola		;7deb   ; Y la del otro
	call mueve_lo_agarrado_del_escenario_3		;7dee   ; Lo del escenario 3
	call el_escenario_de_la_ronda		;7df1   ; El escenario de la ronda
	call reparte_por_tabla		;7df4   ; Y a su rutina

; ----------------------------------------------------------------------
; DATOS tabla_de_saltos_7df7: Tabla de saltos de la despachadora 0x403A tras
;   el call de 0x7DF4: 8 punteros a rutinas (0x7F0A, 0x8264, 0x8632, 0x8865,
;   0x8A99, 0x8C92, 0x8444, 0x8E4E)
;   0x7df7..0x7e07  (16 bytes)
DATA_tabla_de_saltos_7df7:
	defb 00ah,07fh,064h,082h,032h,086h,065h,088h,099h,08ah,092h,08ch,044h,084h,04eh,08eh	; 7df7  ..d.2.e.....D.N.	DISCO: datos distintos del cartucho (datos tabla_de_subescenas_7e90) (desde 0x7DFB, 11 bytes)

; ======================================================================
; CODIGO 0x7e07..0x7f42  (315 bytes)
; ======================================================================


el_escenario_de_la_ronda:
	push hl			;7e07   ; La tira de escenarios
	ld hl,0e2c0h		;7e08
	ld a,(0e066h)		;7e0b   ; Indexada por la ronda
	call suma_a_a_hl		;7e0e
	ld a,(hl)			;7e11   ; Ese es el escenario
	pop hl			;7e12
	ret			;7e13
saca_dos_bits_del_azar:
	ld b,002h		;7e14   ; Dos veces
L_7E16:
	push bc			;7e16
	ld hl,0e169h		;7e17   ; El ultimo byte del registro
	push hl			;7e1a
	ld a,(hl)			;7e1b
	srl a		;7e1c   ; Sale un bit por arriba...
	dec hl			;7e1e
	ld b,009h		;7e1f
L_7E21:
	rr (hl)		;7e21   ; ...y va bajando por los diez bytes
	dec hl			;7e23
	djnz L_7E21		;7e24
	pop hl			;7e26
	rr (hl)		;7e27   ; ...hasta volver al primero
	pop bc			;7e29
	djnz L_7E16		;7e2a
	ld a,(0e160h)		;7e2c   ; Y los dos bits bajos son el resultado
	and 003h		;7e2f
	ret			;7e31
saca_lo_siguiente_de_la_otra_cola:
	ld hl,0e184h		;7e32   ; La cola de este lado
	ld a,(hl)			;7e35
	and a			;7e36
	ret z			;7e37   ; Vacia
	ld a,(0e003h)		;7e38   ; Uno de cada dos cuadros...
	and 002h		;7e3b
	jr z,L_7E41		;7e3d
	pop de			;7e3f   ; ...se salta el retorno
	ret			;7e40
L_7E41:
	dec (hl)			;7e41   ; Una orden menos
	ld a,001h		;7e42   ; Un cuadro de espera
	ld (0e154h),a		;7e44
	ld (0e159h),a		;7e47
	ld a,(0e134h)		;7e4a   ; El lado, cambiado
	xor 001h		;7e4d
	ld c,a			;7e4f
	ld a,(0e003h)		;7e50   ; Y el bit 2 del cuadro elige el fotograma
	bit 2,a		;7e53
	pop hl			;7e55
	jp L_8082		;7e56
corrige_el_lado_segun_la_fila:
	ld hl,0e133h		;7e59   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | La fila del enemigo
	call el_escenario_de_la_ronda		;7e5c   ; En que escenario
	cp 007h		;7e5f   ; El 7 tiene sus limites
	jr z,L_7E81		;7e61
	ld a,(0e134h)		;7e63   ; De que lado viene
	ld b,a			;7e66
	ld a,(hl)			;7e67
	cp 003h		;7e68   ; Por encima de la fila 3...
	jr c,L_7E70		;7e6a
	dec b			;7e6c
	cp 01dh		;7e6d   ; ...y por debajo de la 0x1D, no hay que corregir
	ret c			;7e6f
L_7E70:
	ld hl,0e185h		;7e70   ; La cola de un lado...
	ld de,0e184h		;7e73   ; ...y la del otro
	ld a,b			;7e76
	and a			;7e77   ; Se elige por el lado
	jr z,L_7E7B		;7e78
	ex de,hl			;7e7a
L_7E7B:
	ld a,010h		;7e7b   ; 0x10 ordenes en una...
	ld (hl),a			;7e7d
	xor a			;7e7e   ; ...y ninguna en la otra
	ld (de),a			;7e7f
	ret			;7e80
L_7E81:
	ld a,(hl)			;7e81   ; La fila
	ld b,a			;7e82
	cp 002h		;7e83   ; En la 2...
	jr nz,L_7E89		;7e85
	ld b,01ch		;7e87   ; ...se pasa a la 0x1C
L_7E89:
	cp 01dh		;7e89   ; Y de la 0x1D...
	jr c,L_7E8F		;7e8b
	ld b,003h		;7e8d   ; ...a la 3: el escenario 7 da la vuelta
L_7E8F:
	ld (hl),b			;7e8f
	ret			;7e90
saca_lo_siguiente_de_la_cola_del_lado:
	ld hl,0e185h		;7e91   ; La cola de este lado
	ld a,(hl)			;7e94
	and a			;7e95
	jr z,L_7EED		;7e96   ; Vacia
	call el_escenario_de_la_ronda		;7e98   ; En que escenario
	dec (hl)			;7e9b   ; Una menos
	cp 007h		;7e9c   ; El 7 va aparte
	jr z,L_7EE0		;7e9e
	inc (hl)			;7ea0   ; Devolverla
	ld a,(0e003h)		;7ea1   ; Uno de cada dos cuadros
	and 002h		;7ea4
	jr z,L_7EAA		;7ea6
L_7EA8:
	pop hl			;7ea8
	ret			;7ea9
L_7EAA:
	dec (hl)			;7eaa   ; Una orden menos
	ld a,001h		;7eab   ; Un cuadro de espera
	ld (0e154h),a		;7ead
	ld (0e159h),a		;7eb0
	call mide_la_distancia		;7eb3   ; A que distancia esta
	ld hl,0e15ch		;7eb6
	ld a,b			;7eb9   ; Pegado?
	and a			;7eba
	jr nz,L_7EC2		;7ebb
	ld a,001h		;7ebd   ; Marcarlo
	ld (hl),a			;7ebf
	jr L_7EE0		;7ec0
L_7EC2:
	ld a,(hl)			;7ec2   ; Ya estaba pegado?
	and a			;7ec3
	jr z,L_7ECC		;7ec4
	xor a			;7ec6   ; Entonces vaciar la cola
	ld (0e185h),a		;7ec7
	jr L_7EA8		;7eca
L_7ECC:
	call pon_la_subescena		;7ecc   ; Poner la subescena
	and a			;7ecf   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	jr z,L_7EE0		;7ed0
	call el_escenario_de_la_ronda		;7ed2
	cp 003h		;7ed5
	ld a,003h		;7ed7
	jr nz,L_7EDD		;7ed9
	ld a,005h		;7edb
L_7EDD:
	jp L_8022		;7edd
L_7EE0:
	ld a,(0e134h)		;7ee0   ; Poner la subescena
	ld c,a			;7ee3
	ld a,(0e003h)		;7ee4
	bit 2,a		;7ee7
	pop hl			;7ee9
	jp L_8082		;7eea
L_7EED:
	xor a			;7eed
	ld (0e15ch),a		;7eee
	ret			;7ef1
L_7EF2:
	ld hl,0e132h		;7ef2
	ld de,0e155h		;7ef5
	ld b,002h		;7ef8
L_7EFA:
	ld a,(hl)			;7efa   ; La coordenada...
	add a,a			;7efb
	add a,a			;7efc
	add a,a			;7efd   ; ...por ocho
	ld (de),a			;7efe
	inc hl			;7eff
	inc de			;7f00
	djnz L_7EFA		;7f01   ; Todas
	dec de			;7f03
	dec de			;7f04
	ld a,(de)			;7f05
	sub 009h		;7f06
	ld (de),a			;7f08
	ret			;7f09
L_7F0A:
	ld b,018h		;7f0a
	ld c,003h		;7f0c
L_7F0E:
	push bc			;7f0e   ; Medir la distancia
	call mide_la_distancia		;7f0f
	call copia_el_lado		;7f12   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Y copiar el lado
	pop bc			;7f15
	ld hl,0e15ah		;7f16   ; La cuenta del agarre
	ld a,(hl)			;7f19
	and a			;7f1a
	jr z,decide_que_hace_el_enemigo		;7f1b   ; A cero: lo de siempre
	dec (hl)			;7f1d   ; Una menos
	dec a			;7f1e
	ld a,b			;7f1f
	ld (0e154h),a		;7f20
	jr nz,L_7F2A		;7f23
	ld b,005h		;7f25
	jp apunta_la_orden		;7f27
L_7F2A:
	ld a,c			;7f2a   ; DISCO: cambia en saca_lo_siguiente_de_la_cola_del_lado; en el cartucho, `ld a,c / jp L_80BB / call copia_el_lado`
	jp L_8022		;7f2b
decide_que_hace_el_enemigo:
	call copia_el_lado		;7f2e   ; Copiar el lado en el que esta el jugador
	call mide_la_distancia		;7f31   ; Medir la distancia; deja el tramo en B
	call el_escenario_de_la_ronda		;7f34   ; El escenario de la ronda...
	ld hl,07f42h		;7f37   ; ...elige una de las ocho tablas
	call lee_la_entrada_de_la_tabla		;7f3a
	ex de,hl			;7f3d
	ld a,b			;7f3e   ; Y el tramo de distancia, la entrada
	jp reparte_por_tabla_en_hl		;7f3f   ; A la reaccion que toque

; ----------------------------------------------------------------------
; DATOS tabla_de_las_reacciones_7F42: parte (0x7FDB-0x7FF9 del cartucho) de
;   tabla_de_las_reacciones: ocho punteros a las ocho tablas de reacciones;
;   los carga 0x7FD0 del cartucho con el escenario, y luego 0x7FD8 del
;   cartucho entra en la que salga con el TRAMO DE DISTANCIA en B, el que
;   acaba de medir 0x6D82 (con 25 bytes distintos del cartucho)
;   0x7f42..0x7f60  (30 bytes)
DATA_tabla_de_las_reacciones_7F42:
	defb 052h,07fh,06bh,082h,05dh,086h,09eh,088h,0a0h,08ah,099h,08ch,04bh,084h,051h,08eh	; 7f42  R.k.].......K.Q.
	defb 067h,07fh,0a2h,07fh,0a2h,07fh,09ah,07fh,09ah,07fh,055h,080h,06fh,080h	; 7f52  g.........U.o.

; ======================================================================
; CODIGO 0x7f60..0x7fa8  (72 bytes)
; ======================================================================


copia_el_lado:
	ld a,(0e11fh)		;7f60   ; El lado que dejo 0x6DBF
	ld (0e134h),a		;7f63   ; Es lo que mira medio cartucho
	ret			;7f66
empuja_si_esta_al_borde:
	ld a,(0e112h)		;7f67   ; La x del enemigo
	cp 07dh		;7f6a   ; Todavia no ha llegado al borde
	ret c			;7f6c
	ld b,005h		;7f6d   ; Al borde: la orden 5
apunta_la_orden:
	ld a,(0e156h)		;7f6f   ; Por donde anda el jugador
	cp 080h		;7f72   ; De la mitad para aca?
	ld a,(0e134h)		;7f74   ; El lado
	jr c,L_7F7B		;7f77
	xor 001h		;7f79   ; Si esta al otro lado, al reves
L_7F7B:
	and a			;7f7b
	ld hl,0e184h		;7f7c   ; La cola de ordenes de un lado...
	jr nz,L_7F85		;7f7f
	ld hl,0e185h		;7f81   ; ...o la del otro
	inc b			;7f84
L_7F85:
	ld (hl),b			;7f85   ; Y ahi se deja la orden
	ret			;7f86
pon_la_subescena:
	ld a,(0e115h)		;7f87   ; En que va el enemigo
	and a			;7f8a
	ret z			;7f8b   ; Quieto: subescena 0
	cp 005h		;7f8c   ; La 5 se queda como esta
	ret z			;7f8e
	ld a,(0e117h)		;7f8f   ; Y si el cuadro va muy avanzado...
	cp 005h		;7f92
	ld a,(0e115h)		;7f94
	ret nc			;7f97   ; ...tambien vale
	xor a			;7f98   ; Si no, la 0
	ret			;7f99
espera_y_reparte:
	ld a,(0e003h)		;7f9a   ; Uno de cada 32 cuadros...
	and 03eh		;7f9d
	jp z,L_8076		;7f9f   ; ...se salta el reparto
reparte_la_subescena:
	call pon_la_subescena		;7fa2   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Que subescena toca
	call reparte_por_tabla		;7fa5   ; Y a ella; la tabla va justo detras

; ----------------------------------------------------------------------
; DATOS tabla_de_saltos_7fa8: Tabla de saltos de la despachadora 0x403A tras
;   el call de 0x7FA5: 6 punteros a rutinas (0x7FC4, 0x8004, 0x802B, 0x8045,
;   0x7FC4, 0x803D)
;   0x7fa8..0x7fb4  (12 bytes)
DATA_tabla_de_saltos_7fa8:
	defb 0c4h,07fh,004h,080h,02bh,080h,045h,080h,0c4h,07fh,03dh,080h	; 7fa8  ....+.E...=.

; ======================================================================
; CODIGO 0x7fb4..0x80a9  (245 bytes)
; ======================================================================


cuenta_atras:
	ld hl,0e154h		;7fb4   ; La espera del enemigo
	dec (hl)			;7fb7   ; Un cuadro menos
	ld a,(hl)			;7fb8
	and a			;7fb9
	ret			;7fba
dos_bits_del_cuadro:
	ld a,(0e003h)		;7fbb   ; El contador de cuadros...
	rra			;7fbe
	rra			;7fbf
	rra			;7fc0
	and 003h		;7fc1   ; ...partido por ocho y quedandose con dos bits
	ret			;7fc3

; ----------------------------------------------------------------------
; ======================================================================
; LAS REACCIONES DEL ESCENARIO 0
; ======================================================================
; Cada una de las seis entradas de 0x8041 del cartucho es lo que hace el enemigo a
; una distancia. Lo que casi todas acaban haciendo es apuntar una orden
; en la cola de 0xE184 o arrancar un golpe.
; ----------------------------------------------------------------------
reacciona_de_lejos:
	call cuenta_atras		;7fc4   ; La espera
	ret nz			;7fc7   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Todavia no le toca
	call dos_bits_del_cuadro		;7fc8   ; Dos bits del contador de cuadros
	jr z,L_7FEC		;7fcb   ; A cero: esperar
	dec a			;7fcd   ; A uno: acercarse
	jr z,L_7FD5		;7fce
	dec a			;7fd0   ; Y si no, la orden 3
	jr z,L_7FE8		;7fd1
	jr L_7FE8		;7fd3
L_7FD5:
	ld a,003h		;7fd5   ; Tres pasos
L_7FD7:
	ld b,a			;7fd7
	ld a,(0e06ah)		;7fd8   ; En que vuelta
	and a			;7fdb
	jr z,L_7FE3		;7fdc
	inc b			;7fde   ; Uno mas por vuelta...
	dec a			;7fdf
	jr z,L_7FE3		;7fe0
	inc b			;7fe2   ; ...hasta dos mas
L_7FE3:
	ld a,b			;7fe3
	ld (0e15ah),a		;7fe4   ; Ahi va lo que anda
	ret			;7fe7
L_7FE8:
	ld a,003h		;7fe8   ; Orden 3
	jr L_8012		;7fea
L_7FEC:
	ld a,020h		;7fec   ; 0x20 cuadros de espera
L_7FEE:
	ld (0e154h),a		;7fee   ; Ahi va la espera
	ld hl,0e135h		;7ff1   ; El tipo de golpe
	ld a,(hl)			;7ff4
	inc a			;7ff5   ; Uno mas
	cp 003h		;7ff6   ; Los golpes 0, 1 y 2...
	jr c,L_7FFE		;7ff8
	cp 006h		;7ffa   ; ...y del 3 al 5
	jr c,L_8000		;7ffc
L_7FFE:
	ld a,003h		;7ffe   ; Fuera de rango, se queda en 3
L_8000:
	ld (hl),a			;8000
arranca_el_golpe:
	jp pon_el_tipo_de_golpe		;8001   ; Arrancarlo
L_8004:
	call saca_dos_bits_del_azar		;8004   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Dos bits del registro
	dec a			;8007   ; A uno: la orden 6
	jr z,L_801A		;8008
	dec a			;800a   ; A dos: acercarse
	jr z,L_801E		;800b
	dec a			;800d   ; A tres: la orden 4
	jr z,L_8020		;800e
L_8010:
	ld a,006h		;8010   ; Y si no, la 6
L_8012:
	ld (0e184h),a		;8012   ; Ahi queda apuntada
	ret			;8015
L_8016:
	ld a,004h		;8016   ; Orden 4
	jr L_8012		;8018
L_801A:
	ld a,006h		;801a   ; Orden 6
	jr L_8022		;801c
L_801E:
	jr reacciona_de_lejos		;801e   ; Y a la de lejos
L_8020:
	ld a,004h		;8020   ; Orden 4
L_8022:
	call arranca_el_golpe		;8022   ; Arrancar el golpe
	ld a,006h		;8025   ; Y ponerlo en el sexto cuadro
	ld (0e137h),a		;8027
	ret			;802a
L_802B:
	call saca_dos_bits_del_azar		;802b   ; Dos bits del registro
	dec a			;802e
	jr z,L_8037		;802f
	dec a			;8031
	jr z,L_8039		;8032
	dec a			;8034
	jr z,L_801A		;8035
L_8037:
	jr reacciona_de_lejos		;8037
L_8039:
	ld a,005h		;8039   ; Orden 5
	jr L_8022		;803b
L_803D:
	call saca_dos_bits_del_azar		;803d   ; Dos bits del registro
	dec a			;8040   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	jr z,L_8051		;8041
	jr L_7FE8		;8043
L_8045:
	call saca_dos_bits_del_azar		;8045   ; Dos bits del registro
	dec a			;8048
	jr z,L_8010		;8049   ; A uno: la orden 6
	dec a			;804b
	jr z,L_8020		;804c   ; A dos: la 4
	dec a			;804e
	jr z,L_8039		;804f   ; A tres: la 5
L_8051:
	ld a,003h		;8051   ; Orden 3
	jr L_8022		;8053
L_8055:
	ld hl,0e159h		;8055   ; La espera
	dec (hl)			;8058
	ret nz			;8059   ; Todavia dura
	ld a,010h		;805a   ; 0x10 cuadros
	ld (hl),a			;805c
	ld hl,0e135h		;805d   ; El tipo de golpe
	ld a,(0e003h)		;8060   ; Dos bits del contador de cuadros
	rra			;8063
	and 003h		;8064
	cp 003h		;8066   ; El 3 se cambia por el 0
	jr nz,L_806B		;8068
	xor a			;806a
L_806B:
	ld (hl),a			;806b   ; Ahi va
	jp pon_el_tipo_de_golpe		;806c   ; Y a arrancarlo
L_806F:
	ld a,(0e003h)		;806f   ; El contador de cuadros
	bit 6,a		;8072   ; Su bit 6 decide
	jr nz,L_8055		;8074
L_8076:
	call copia_el_lado		;8076   ; Copiar el lado
	ld hl,0e003h		;8079
	ld a,(hl)			;807c
	and 00eh		;807d   ; Uno de cada ocho cuadros
	ret nz			;807f
	bit 4,(hl)		;8080   ; Y su bit 4 elige el fotograma
L_8082:
	ld b,000h		;8082   ; Fotograma 0...
	jr nz,L_8088		;8084
	ld b,002h		;8086   ; ...o 2
L_8088:
	ld a,(0e134h)		;8088   ; El lado...
	and a			;808b
	ld a,b			;808c
	jr nz,L_8090		;808d
	inc a			;808f   ; ...suma uno
L_8090:
	ld hl,0e133h		;8090   ; La fila
	ld (0e138h),a		;8093   ; Ahi va el fotograma
	bit 0,c		;8096   ; Hacia arriba o hacia abajo?
	jr nz,L_80A2		;8098
	ld a,(hl)			;809a
	cp 01dh		;809b   ; Sin pasar de la fila 0x1D...
	jr nc,L_80A0		;809d
	inc a			;809f   ; ...una mas
L_80A0:
	ld (hl),a			;80a0
	ret			;80a1
L_80A2:
	ld a,(hl)			;80a2
	and a			;80a3   ; Y por el otro lado, sin bajar de cero
	jr z,L_80A7		;80a4
	dec a			;80a6
L_80A7:
	ld (hl),a			;80a7
	ret			;80a8

; ----------------------------------------------------------------------
; DATOS fotogramas_del_enemigo_0_80A9: parte (0x8142-0x82FD del cartucho) de
;   fotogramas_del_enemigo_0: el enemigo del escenario 0, desde 0x6922 del
;   cartucho[0]. Delante, 22 punteros que cierran la tabla justo en 0x80D5;
;   detras, 22 tramos (11 dibujos y 11 remisiones) que teselan el bloque sin
;   un hueco ni un solape; medidos con formatos.entrada_del_enemigo (con sus
;   punteros recolocados)
;   0x80a9..0x8264  (443 bytes)
DATA_fotogramas_del_enemigo_0_80A9:
	defb 0d5h,080h,0f3h,080h,0f6h,080h,011h,081h,014h,081h,035h,081h,038h,081h,05ah,081h	; 80a9  ..........5.8.Z.
	defb 05dh,081h,07bh,081h,07eh,081h,098h,081h,09bh,081h,0b6h,081h,0b9h,081h,0ddh,081h	; 80b9  ].{.~...........
	defb 0e0h,081h,004h,082h,007h,082h,024h,082h,027h,082h,03ch,082h,0fdh,000h,008h,0f9h	; 80c9  ......$.'.<.....
	defb 018h,00fh,020h,0f2h,008h,01eh,080h,080h,005h,006h,0e3h,051h,052h,0e2h,0f4h,010h	; 80d9  .. ........QR...
	defb 000h,0f6h,014h,000h,0f4h,01ah,0e2h,0f4h,01eh,000h,0fdh,0d6h,080h,0fch,000h,008h	; 80e9  ................
	defb 0f1h,020h,00fh,080h,080h,080h,005h,006h,0e3h,051h,052h,0e2h,0f4h,010h,000h,0f6h	; 80f9  . .......QR.....
	defb 014h,000h,0f4h,022h,0e3h,0f3h,026h,000h,0feh,0f7h,080h,0feh,000h,008h,000h,018h	; 8109  ..."..&.........
	defb 00ch,020h,0f2h,008h,01eh,080h,080h,005h,006h,0e3h,051h,052h,0e2h,0f3h,010h,088h	; 8119  . ........QR....
	defb 000h,014h,0f4h,029h,08ch,0f4h,02dh,09ah,000h,0f4h,01eh,0e2h,0fch,015h,081h,0fdh	; 8129  ...)..-.........
	defb 001h,00ah,0f9h,016h,00fh,020h,0f2h,008h,01eh,080h,00dh,0eah,004h,006h,0cah,0c9h	; 8139  ..... ..........
	defb 031h,032h,013h,000h,014h,015h,033h,034h,018h,019h,000h,0f4h,01ah,0e2h,0f4h,01eh	; 8149  12....34........
	defb 000h,0fdh,039h,081h,0fdh,002h,014h,0f8h,00ch,010h,020h,0f2h,008h,020h,080h,015h	; 8159  ..9....... .. ..
	defb 0eah,003h,006h,0cah,0c9h,031h,032h,013h,000h,014h,015h,033h,034h,018h,019h,000h	; 8169  .....12....34...
	defb 0f5h,035h,0fdh,05eh,081h,0fdh,001h,01ah,0f4h,00eh,014h,080h,080h,01dh,0eah,004h	; 8179  .5.^............
	defb 006h,0e3h,03ah,03bh,000h,014h,0f5h,03ch,0cah,0f5h,042h,000h,0f4h,047h,000h,0fdh	; 8189  ..:....<..B..G..
	defb 07fh,081h,0fbh,000h,008h,0f0h,018h,010h,020h,0f8h,008h,00eh,080h,00eh,0deh,005h	; 8199  ........ .......
	defb 006h,0e4h,0f8h,051h,000h,0f5h,059h,000h,0f5h,05eh,0e2h,0f4h,063h,0ffh,09ch,081h	; 81a9  ...Q..Y..^..c...
	defb 0fah,001h,018h,0f0h,010h,014h,080h,080h,012h,0dah,004h,008h,0e3h,067h,0b2h,0e3h	; 81b9  .............g..
	defb 0f3h,068h,0b7h,0b6h,0b5h,0b4h,08ch,0e2h,0beh,0bdh,0bch,0bbh,0bah,052h,0e3h,0c2h	; 81c9  .h...........R..
	defb 0c1h,0c0h,0bfh,000h,0feh,0bah,081h,0fbh,000h,008h,0f0h,020h,010h,080h,080h,022h	; 81d9  ........... ..."
	defb 0deh,005h,007h,0e4h,051h,052h,0e3h,0f3h,010h,088h,0e2h,014h,0f4h,029h,08ch,000h	; 81e9  ....QR.......)..
	defb 06bh,0f3h,02eh,09ah,000h,06ch,06dh,01fh,020h,021h,0e2h,0feh,0e1h,081h,0fdh,002h	; 81f9  k....lm. !......
	defb 014h,0f8h,00ch,010h,020h,0f2h,008h,020h,080h,080h,003h,006h,000h,0cah,031h,032h	; 8209  .... .. ......12
	defb 013h,000h,014h,015h,033h,034h,018h,019h,000h,0f5h,035h,0fdh,008h,082h,0fdh,002h	; 8219  ....34....5.....
	defb 080h,080h,080h,080h,003h,005h,000h,04bh,000h,0c3h,0e2h,04ch,04dh,0c4h,000h,0f3h	; 8229  .......K...LM...
	defb 04eh,0c7h,0c6h,0feh,028h,082h,04dh,082h,050h,082h,053h,082h,056h,082h,059h,082h	; 8239  N...(.M.P.S.V.Y.
	defb 05ch,082h,060h,082h,000h,004h,006h,000h,004h,008h,000h,004h,00ah,000h,002h,00ch	; 8249  \.`.............
	defb 000h,002h,00eh,000h,002h,010h,000h,012h,012h,012h,000h	; 8259  ...........

; ======================================================================
; CODIGO 0x8264..0x826b  (7 bytes)
; ======================================================================


L_8264:
	ld b,030h		;8264
	ld c,003h		;8266
	jp L_7F0E		;8268

; ----------------------------------------------------------------------
; DATOS reacciones_del_escenario_1_826B: parte (0x8304-0x832C del cartucho) de
;   reacciones_del_escenario_1: 7 entradas, desde 0x7FDB del cartucho[1];
;   detras sigue 0x8312 del cartucho (con 31 bytes distintos del cartucho)
;   0x826b..0x8293  (40 bytes)
DATA_reacciones_del_escenario_1_826B:
	defb 067h,07fh,081h,082h,081h,082h,079h,082h,079h,082h,0e4h,082h,0fah,082h,03ah,003h	; 826b  g.....y.y.....:.	DISCO: datos distintos del cartucho (datos reacciones_del_escenario_1) (desde 0x826D, 8 bytes)
	defb 0e0h,0e6h,03eh,0cah,076h,080h,0cdh,087h,07fh,0cdh,03ah,040h,093h,082h,0abh,082h	; 827b  ..>.v.....:@....
	defb 0bch,082h,0d0h,082h,093h,082h,0cdh,082h	; 828b  ........

; ======================================================================
; CODIGO 0x8293..0x8304  (113 bytes)
; ======================================================================


L_8293:
	call cuenta_atras		;8293   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | La espera
	ret nz			;8296   ; Todavia no
	call dos_bits_del_cuadro		;8297   ; Dos bits del cuadro
	jr z,L_82A6		;829a   ; A cero: parar
	dec a			;829c
	jr z,L_82A1		;829d   ; A uno: acercarse
	jr L_82CD		;829f   ; Y si no, la orden 3
L_82A1:
	ld a,004h		;82a1   ; Cuatro pasos
	jp L_7FD7		;82a3
L_82A6:
	ld a,030h		;82a6   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | 0x30 cuadros de espera
	jp L_7FEE		;82a8
L_82AB:
	call saca_dos_bits_del_azar		;82ab   ; Dos bits del registro
	dec a			;82ae   ; A uno: la orden 6
	jr z,L_82CA		;82af
	dec a			;82b1
	jr z,L_82CD		;82b2   ; A dos: la 3
	dec a			;82b4
	jr z,L_82B9		;82b5   ; A tres: la 5
	jr L_8293		;82b7   ; Y si no, esperar
L_82B9:
	jp L_8039		;82b9
L_82BC:
	call saca_dos_bits_del_azar		;82bc   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Dos bits del registro
	dec a			;82bf
	jr z,L_82C8		;82c0
	dec a			;82c2
	jr z,L_82CA		;82c3
	dec a			;82c5
	jr z,L_82CD		;82c6
L_82C8:
	jr L_8293		;82c8   ; Esperar
L_82CA:
	jp L_801A		;82ca   ; Orden 6
L_82CD:
	jp L_7FE8		;82cd   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Orden 3
L_82D0:
	call saca_dos_bits_del_azar		;82d0   ; Dos bits del registro
	dec a			;82d3
	jr z,L_82B9		;82d4   ; A uno: la orden 5
	dec a			;82d6
	jr z,L_82DE		;82d7   ; A dos: la 4
	dec a			;82d9
	jr z,L_82E1		;82da   ; Y a tres: la 3 con golpe
	jr L_82CD		;82dc
L_82DE:
	jp L_8020		;82de
L_82E1:
	jp L_8051		;82e1   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
L_82E4:
	ld hl,0e159h		;82e4   ; La espera
	dec (hl)			;82e7
	ret nz			;82e8   ; Todavia dura
	ld a,010h		;82e9   ; 0x10 cuadros
	ld (hl),a			;82eb
	ld hl,0e135h		;82ec   ; El tipo de golpe
	ld a,(hl)			;82ef
	and a			;82f0
	ld a,002h		;82f1   ; Alterna entre el 0...
	jr z,L_82F6		;82f3
	xor a			;82f5   ; ...y el 2
L_82F6:
	ld (hl),a			;82f6   ; Ahi va
	jp pon_el_tipo_de_golpe		;82f7   ; Y a arrancarlo
L_82FA:
	ld a,(0e003h)		;82fa   ; El contador de cuadros
	bit 6,a		;82fd   ; Su bit 6 decide
	jr nz,L_82E4		;82ff
	jp L_8076		;8301   ; Y si no, el camino de siempre

; ----------------------------------------------------------------------
; DATOS fotogramas_del_enemigo_1_8304 (tramo): parte (0x839D-0x851B del
;   cartucho) de fotogramas_del_enemigo_1: el enemigo del escenario 1, desde
;   0x6922 del cartucho[1]. Delante, 22 punteros que cierran la tabla justo en
;   0x8330; detras, 20 tramos (10 dibujos y 10 remisiones) que teselan el
;   bloque sin un hueco ni un solape; medidos con formatos.entrada_del_enemigo
;   (con 81 bytes distintos del cartucho)
;   0x8304..0x8444  (320 bytes)  de 0x8304..0x8482 (382 bytes)
DATA_fotogramas_del_enemigo_1_8304:
	defb 030h,083h,041h,083h,044h,083h,058h,083h,05bh,083h,071h,083h,074h,083h,090h,083h	; 8304  0.A.D.X.[.q.t...
	defb 093h,083h,0afh,083h,0b2h,083h,0cah,083h,0cdh,083h,0eah,083h,0edh,083h,00ch,084h	; 8314  ................
	defb 00fh,084h,02eh,084h,0b2h,083h,0cah,083h,031h,084h,041h,084h,0ffh,000h,008h,0fdh	; 8324  ........1.A.....
	defb 020h,00eh,080h,080h,080h,005h,003h,000h,0f7h,010h,08dh,0f6h,017h,0feh,031h,083h	; 8334   .............1.
	defb 0feh,000h,008h,0f5h,020h,00eh,080h,080h,080h,005h,003h,000h,0f7h,010h,08dh,0f3h	; 8344  .... ...........
	defb 017h,01dh,01eh,01ch,0ffh,045h,083h,000h,000h,008h,004h,020h,00eh,080h,080h,080h	; 8354  .....E..... ....
	defb 005h,003h,000h,0f6h,010h,08eh,08dh,01fh,090h,08fh,020h,093h,092h,0fdh,05ch,083h	; 8364  .......... ...\.
	defb 0feh,000h,008h,0fch,020h,00eh,080h,080h,080h,005h,004h,0e2h,010h,011h,021h,022h	; 8374  .... .........!"
	defb 013h,014h,023h,024h,016h,025h,000h,0f3h,026h,000h,0f3h,01ah,0feh,075h,083h,0feh	; 8384  ..#$.%..&....u..
	defb 000h,008h,0fdh,020h,00eh,080h,080h,080h,005h,004h,0e2h,010h,011h,000h,0f3h,012h	; 8394  ... ............
	defb 029h,02ah,016h,025h,000h,02bh,027h,028h,000h,0f3h,01ah,0feh,094h,083h,0feh,001h	; 83a4  )*.%.+'(........
	defb 012h,0fdh,016h,00eh,080h,080h,080h,004h,004h,0e2h,010h,011h,000h,0f3h,012h,029h	; 83b4  ...............)
	defb 02ah,016h,025h,000h,0f3h,02bh,0feh,0b3h,083h,0fch,000h,008h,0edh,020h,00eh,080h	; 83c4  *.%..+....... ..
	defb 080h,011h,0e0h,005h,004h,0e2h,010h,011h,021h,022h,013h,014h,023h,024h,016h,025h	; 83d4  ........!"..#$.%
	defb 000h,0f3h,026h,000h,0f3h,01ah,000h,0ceh,083h,0fbh,000h,008h,0edh,020h,00eh,080h	; 83e4  ..&.......... ..
	defb 080h,014h,0deh,005h,005h,0e3h,010h,011h,0e2h,0f3h,012h,0f3h,034h,016h,025h,000h	; 83f4  ............4.%.
	defb 037h,038h,031h,028h,0e2h,032h,033h,01ch,000h,0eeh,083h,0fbh,000h,008h,0edh,020h	; 8404  781(.23........
	defb 00eh,080h,080h,023h,0deh,005h,005h,0e3h,010h,011h,0e2h,0f3h,012h,0e2h,015h,016h	; 8414  ...#............
	defb 025h,000h,0f3h,02fh,028h,02eh,000h,032h,033h,01ch,000h,010h,084h,0fdh,002h,080h	; 8424  %../(..23.......
	defb 080h,080h,080h,003h,005h,0e3h,010h,011h,0e2h,0f3h,012h,0f5h,039h,0feh,032h,084h	; 8434  ............9.2.

; ======================================================================
; CODIGO 0x8444..0x844b  (7 bytes)
; ======================================================================


L_8444:
	ld b,008h		;8444   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Ocho de un lado...
	ld c,003h		;8446   ; ...y tres del otro
	jp L_7F0E		;8448   ; A la reaccion comun

; ----------------------------------------------------------------------
; DATOS fotogramas_del_enemigo_1_8304 (tramo): parte (0x839D-0x851B del
;   cartucho) de fotogramas_del_enemigo_1: el enemigo del escenario 1, desde
;   0x6922 del cartucho[1]. Delante, 22 punteros que cierran la tabla justo en
;   0x8330; detras, 20 tramos (10 dibujos y 10 remisiones) que teselan el
;   bloque sin un hueco ni un solape; medidos con formatos.entrada_del_enemigo
;   (con 81 bytes distintos del cartucho)
;   0x844b..0x8482  (55 bytes)  de 0x8304..0x8482 (382 bytes)
DATA_fotogramas_del_enemigo_1_8304_844B:
	defb 067h,07fh,061h,084h,061h,084h,059h,084h,06fh,080h,055h,080h,06fh,080h,03ah,003h	; 844b  g.a.a.Y.o.U.o.:.	DISCO: datos distintos del cartucho (datos reacciones_del_escenario_6) (desde 0x844D, 6 bytes)
	defb 0e0h,0e6h,03eh,0cah,076h,080h,0cdh,087h,07fh,0cdh,03ah,040h,073h,084h,0a2h,084h	; 845b  ..>.v.....:@s...
	defb 0bah,084h,0d7h,084h,073h,084h,0c9h,084h,0cdh,0b4h,07fh,0c0h,0cdh,0bbh,07fh,028h	; 846b  ....s..........(	DISCO: datos distintos del cartucho (datos tabla_de_subescenas_8500) (desde 0x846F, 9 bytes)
	defb 00eh,03dh,028h,003h,03dh,028h,005h	; 847b

; ======================================================================
; CODIGO 0x8482..0x84e2  (96 bytes)
; ======================================================================


L_8482:
	ld a,004h		;8482   ; Cuatro pasos
	jp L_7FD7		;8484
L_8487:
	jp L_8016		;8487   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Orden 4
L_848A:
	ld a,020h		;848a   ; 0x20 cuadros de espera
	ld (0e154h),a		;848c
	ld hl,0e135h		;848f   ; El tipo de golpe
	ld a,(hl)			;8492
	inc a			;8493   ; Uno mas
	cp 002h		;8494   ; De 2 a 5
	jr c,L_849C		;8496
	cp 006h		;8498
	jr c,L_849E		;849a
L_849C:
	ld a,002h		;849c   ; Fuera de rango, se queda en 2
L_849E:
	ld (hl),a			;849e   ; Ahi va
	jp pon_el_tipo_de_golpe		;849f   ; Y a arrancarlo
L_84A2:
	call saca_dos_bits_del_azar		;84a2   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Dos bits del registro
	dec a			;84a5   ; A uno: la orden 5
	jr z,L_84B1		;84a6
	dec a			;84a8
	jr z,L_84B4		;84a9   ; A dos: la 3 con golpe
	dec a			;84ab
	jr z,L_84B7		;84ac   ; A tres: la 4
L_84AE:
	jp L_7FE8		;84ae   ; Y si no, la orden 3
L_84B1:
	jp L_8039		;84b1   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
L_84B4:
	jp L_8051		;84b4
L_84B7:
	jp L_8020		;84b7
L_84BA:
	call saca_dos_bits_del_azar		;84ba   ; Dos bits del registro
	dec a			;84bd
	jr z,L_84B7		;84be
	dec a			;84c0
	jr z,L_84B1		;84c1
	dec a			;84c3
	jr z,L_84B7		;84c4
	jp L_801A		;84c6   ; Y si no, la orden 6
L_84C9:
	call saca_dos_bits_del_azar		;84c9   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Dos bits del registro
	dec a			;84cc
	jr z,L_84B4		;84cd
	dec a			;84cf
	jr z,L_84AE		;84d0
	dec a			;84d2
	jr z,L_84B4		;84d3
	jr L_84AE		;84d5
L_84D7:
	call saca_dos_bits_del_azar		;84d7   ; Dos bits del registro
	dec a			;84da
	jr z,L_84B7		;84db
	dec a			;84dd
	jr z,L_84B1		;84de
	jr L_84B4		;84e0

; ----------------------------------------------------------------------
; DATOS fotogramas_del_enemigo_6_84E2 (tramo): parte (0x857B-0x871E del
;   cartucho) de fotogramas_del_enemigo_6: el enemigo del escenario 6, desde
;   0x6922 del cartucho[6]. Delante, 22 punteros que cierran la tabla justo en
;   0x850E; detras, 18 tramos (9 dibujos y 9 remisiones) que teselan el bloque
;   sin un hueco ni un solape; medidos con formatos.entrada_del_enemigo (con
;   82 bytes distintos del cartucho)
;   0x84e2..0x8632  (336 bytes)  de 0x84e2..0x8685 (419 bytes)
DATA_fotogramas_del_enemigo_6_84E2:
	defb 00eh,085h,028h,085h,02bh,085h,044h,085h,047h,085h,061h,085h,064h,085h,082h,085h	; 84e2  ..(.+.D.G.a.d...
	defb 064h,085h,082h,085h,064h,085h,082h,085h,085h,085h,0a9h,085h,0ach,085h,0d1h,085h	; 84f2  d...d...........
	defb 0d4h,085h,0f4h,085h,0f7h,085h,016h,086h,019h,086h,02fh,086h,0fdh,001h,008h,0f8h	; 8502  ........../.....
	defb 018h,00eh,020h,0f2h,008h,01bh,080h,080h,004h,005h,000h,0f3h,010h,088h,0f5h,013h	; 8512  .. .............
	defb 000h,0f4h,018h,000h,0f4h,01ch,0feh,00fh,085h,0fch,001h,008h,0f0h,020h,00eh,080h	; 8522  ............. ..
	defb 080h,080h,004h,005h,000h,0f3h,010h,088h,0f5h,013h,000h,0f4h,018h,000h,020h,021h	; 8532  .............. !
	defb 006h,022h,0ffh,02ch,085h,0ffh,001h,008h,000h,018h,00eh,020h,0fah,008h,01bh,080h	; 8542  .".,....... ....
	defb 080h,004h,004h,0f3h,010h,088h,08fh,023h,024h,017h,093h,025h,026h,0f5h,01bh,0fdh	; 8552  .......#$..%&...
	defb 048h,085h,0fdh,001h,008h,0f8h,018h,00eh,020h,0f2h,008h,01bh,080h,080h,004h,005h	; 8562  H....... .......
	defb 013h,027h,011h,012h,088h,000h,028h,0f3h,015h,000h,03dh,0f3h,019h,000h,0f4h,01ch	; 8572  .'....(...=.....
	defb 0feh,065h,085h,0fbh,001h,008h,0f0h,018h,00eh,020h,0f0h,008h,015h,080h,010h,0dbh	; 8582  .e....... ......
	defb 004h,006h,0e2h,0f3h,010h,088h,0f3h,029h,015h,024h,017h,000h,02ch,006h,019h,026h	; 8592  .......).$..,..&
	defb 01bh,000h,02dh,02eh,021h,006h,01fh,0ffh,086h,085h,0fbh,001h,008h,0e8h,018h,00eh	; 85a2  ..-.!...........
	defb 020h,0e8h,008h,016h,080h,014h,0dbh,004h,006h,000h,02fh,011h,012h,088h,000h,0f3h	; 85b2   ........./.....
	defb 030h,08dh,08ch,08bh,000h,01ch,033h,091h,090h,0e2h,034h,096h,095h,094h,000h,0ffh	; 85c2  0.....3...4.....
	defb 0adh,085h,0fbh,002h,010h,0e8h,010h,00eh,020h,0e2h,008h,022h,080h,01bh,0dbh,003h	; 85d2  ........ .."....
	defb 006h,000h,02fh,011h,012h,088h,000h,0f3h,030h,035h,08ch,08bh,000h,01ch,033h,099h	; 85e2  ../.....05....3.
	defb 036h,037h,0ffh,0d5h,085h,0fdh,002h,010h,0f8h,010h,00eh,020h,0f2h,008h,022h,080h	; 85f2  67......... ..".
	defb 080h,003h,006h,000h,02fh,011h,012h,088h,000h,0f3h,030h,035h,08ch,08bh,000h,01ch	; 8602  ..../.....05....
	defb 033h,099h,036h,037h,0fdh,0f8h,085h,0feh,002h,080h,080h,080h,080h,003h,005h,000h	; 8612  3.67............
	defb 038h,000h,0b0h,0e2h,039h,03ah,0b1h,000h,03bh,03ch,006h,0b4h,0b3h,0fdh,01ah,086h	; 8622  8...9:...<......

; ======================================================================
; CODIGO 0x8632..0x865d  (43 bytes)
; ======================================================================


L_8632:
	call mide_la_distancia		;8632   ; DISCO: la misma instruccion que en la ROM, con otra direccion (lo apuntado se movio o cambio) | Medir la distancia
	call copia_el_lado		;8635   ; Y copiar el lado
	ld a,(0e181h)		;8638   ; Esta agarrado?
	and a			;863b
	jp nz,L_8717		;863c
	ld hl,0e15ah		;863f   ; La cuenta del agarre
	ld a,(hl)			;8642
	and a			;8643
	jp z,decide_que_hace_el_enemigo		;8644   ; A cero: lo de siempre
	dec (hl)			;8647   ; Una menos
	dec a			;8648
	ld a,018h		;8649   ; 0x18 cuadros de espera
	ld (0e154h),a		;864b
	jr nz,L_8655		;864e
	ld b,005h		;8650   ; Se acabo: la orden 5
	jp apunta_la_orden		;8652
L_8655:
	ld a,(hl)			;8655   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | La cuenta...
	and 001h		;8656   ; ...alterna entre 4 y 5
	add a,004h		;8658
	jp L_8022		;865a

; ----------------------------------------------------------------------
; DATOS fotogramas_del_enemigo_6_84E2 (tramo): parte (0x857B-0x871E del
;   cartucho) de fotogramas_del_enemigo_6: el enemigo del escenario 6, desde
;   0x6922 del cartucho[6]. Delante, 22 punteros que cierran la tabla justo en
;   0x850E; detras, 18 tramos (9 dibujos y 9 remisiones) que teselan el bloque
;   sin un hueco ni un solape; medidos con formatos.entrada_del_enemigo (con
;   82 bytes distintos del cartucho)
;   0x865d..0x8685  (40 bytes)  de 0x84e2..0x8685 (419 bytes)
DATA_fotogramas_del_enemigo_6_84E2_865D:
	defb 067h,07fh,073h,086h,073h,086h,06bh,086h,076h,080h,00dh,087h,00dh,087h,03ah,003h	; 865d  g.s.s.k.v.....:.	DISCO: datos distintos del cartucho (datos reacciones_del_escenario_2) (desde 0x865F, 6 bytes)
	defb 0e0h,0e6h,03eh,0cah,076h,080h,0cdh,087h,07fh,0cdh,03ah,040h,085h,086h,09eh,086h	; 866d  ..>.v.....:@....
	defb 0b4h,086h,0d1h,086h,085h,086h,0c3h,086h	; 867d  ........

; ======================================================================
; CODIGO 0x8685..0x872e  (169 bytes)
; ======================================================================


L_8685:
	call cuenta_atras		;8685   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | La espera
	ret nz			;8688   ; Todavia no
	call dos_bits_del_cuadro		;8689   ; Dos bits del cuadro
	jr z,L_8699		;868c   ; A cero: golpear
	dec a			;868e
	jr z,L_8696		;868f   ; A uno: la orden 4
	ld a,005h		;8691   ; Y si no, cinco pasos
	jp L_7FD7		;8693
L_8696:
	jp L_8016		;8696   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Orden 4
L_8699:
	ld a,028h		;8699   ; 0x28 cuadros de espera
	jp L_7FEE		;869b
L_869E:
	call saca_dos_bits_del_azar		;869e   ; Dos bits del registro
	dec a			;86a1
	jr z,L_86AC		;86a2
	dec a			;86a4
	jr z,L_86AE		;86a5
	dec a			;86a7
	jr z,L_86B1		;86a8
	jr L_8685		;86aa
L_86AC:
	jr L_8696		;86ac   ; Orden 4
L_86AE:
	jp L_8051		;86ae   ; Orden 3 con golpe
L_86B1:
	jp L_8039		;86b1   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Orden 5
L_86B4:
	call saca_dos_bits_del_azar		;86b4   ; Dos bits del registro
	dec a			;86b7
	jr z,L_86AE		;86b8
	dec a			;86ba
	jr z,L_86C0		;86bb
	dec a			;86bd
	jr z,L_86B1		;86be
L_86C0:
	jp L_801A		;86c0   ; Orden 6
L_86C3:
	call saca_dos_bits_del_azar		;86c3   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Dos bits del registro
	dec a			;86c6
	jr z,L_86AE		;86c7
	dec a			;86c9
	jr z,L_86CE		;86ca
	jr L_86AC		;86cc
L_86CE:
	jp L_7FE8		;86ce   ; Orden 3
L_86D1:
	call saca_dos_bits_del_azar		;86d1   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Dos bits del registro
	dec a			;86d4
	dec a			;86d5
	jr z,L_86AC		;86d6   ; A dos: la orden 4
	jr L_86B1		;86d8   ; Y si no, la 5
L_86DA:
	ld hl,0e15bh		;86da   ; La cuenta de lo que se lanza
	ld a,(hl)			;86dd
	and a			;86de
	jr z,L_86F8		;86df   ; A cero: hay que recargar
	dec (hl)			;86e1   ; Una menos
	ld b,003h		;86e2   ; Las tres ranuras
	ld hl,0e1a7h		;86e4   ; La primera
L_86E7:
	ld a,(hl)			;86e7   ; Ocupada?
	and a			;86e8
	jr z,L_86EF		;86e9
	inc hl			;86eb   ; La siguiente
	djnz L_86E7		;86ec
	ret			;86ee   ; Las tres llenas: nada
L_86EF:
	ld a,003h		;86ef   ; Cual ha quedado libre
	sub b			;86f1
	ld (0e135h),a		;86f2   ; Esa se lanza
	jp pon_el_tipo_de_golpe		;86f5   ; Y arrancar el golpe
L_86F8:
	ld hl,0e159h		;86f8   ; La espera
	dec (hl)			;86fb
	ret nz			;86fc   ; Todavia dura
	ld a,00bh		;86fd   ; Once cuadros
	ld (hl),a			;86ff
	ld a,(0e003h)		;8700   ; El contador de cuadros...
	rra			;8703
	and 003h		;8704   ; ...da dos bits...
	jr nz,L_8709		;8706
	inc a			;8708   ; ...y el cero se cambia por uno
L_8709:
	ld (0e15bh),a		;8709   ; Esas son las que se lanzan
	ret			;870c
L_870D:
	ld a,(0e003h)		;870d   ; El contador de cuadros
	bit 6,a		;8710   ; Su bit 6 decide
	jr nz,L_86DA		;8712
	jp L_8076		;8714   ; Y si no, el camino de siempre
L_8717:
	call mide_la_distancia		;8717   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Medir la distancia
	ld a,b			;871a
	cp 003h		;871b   ; De lejos...
	push hl			;871d
	jp nc,L_7EE0		;871e   ; ...se suelta lo agarrado
	pop hl			;8721
	ld hl,0e154h		;8722   ; La espera
	dec (hl)			;8725
	ld a,(hl)			;8726
	and a			;8727
	ret nz			;8728
	ld a,006h		;8729
	jp L_7FEE		;872b

; ----------------------------------------------------------------------
; DATOS fotogramas_del_enemigo_2_872E (tramo): parte (0x87C7-0x8933 del
;   cartucho) de fotogramas_del_enemigo_2: el enemigo del escenario 2, desde
;   0x6922 del cartucho[2]. Delante, 22 punteros que cierran la tabla justo en
;   0x875A; detras, 18 tramos (9 dibujos y 9 remisiones) que teselan el bloque
;   sin un hueco ni un solape; medidos con formatos.entrada_del_enemigo (con
;   sus punteros recolocados)
;   0x872e..0x8865  (311 bytes)  de 0x872e..0x889a (364 bytes)
DATA_fotogramas_del_enemigo_2_872E:
	defb 05ah,087h,06fh,087h,072h,087h,088h,087h,08bh,087h,0a7h,087h,0aah,087h,0c0h,087h	; 872e  Z.o.r...........
	defb 0aah,087h,0c0h,087h,0c3h,087h,0dah,087h,0ddh,087h,0feh,087h,001h,088h,024h,088h	; 873e  ..............$.
	defb 027h,088h,049h,088h,0c3h,087h,0dah,087h,04ch,088h,062h,088h,0feh,000h,008h,0f8h	; 874e  '.I.....L.b.....
	defb 018h,010h,020h,0f0h,008h,01fh,080h,080h,005h,004h,0e2h,010h,000h,0fah,011h,0f6h	; 875e  .. .............
	defb 01ah,0feh,05bh,087h,0fdh,000h,008h,0f0h,020h,010h,080h,080h,080h,005h,004h,0e2h	; 876e  ..[..... .......
	defb 010h,000h,0f8h,011h,020h,01ah,01ah,0f4h,021h,000h,0ffh,073h,087h,0ffh,000h,008h	; 877e  .... ...!..s....
	defb 000h,020h,010h,080h,080h,080h,005h,004h,000h,088h,0e2h,08ch,08bh,08ah,089h,090h	; 878e  . ..............
	defb 08fh,08eh,08dh,020h,01ah,01ah,0f4h,021h,000h,0fdh,08ch,087h,0ffh,001h,012h,0ffh	; 879e  ... ...!........
	defb 016h,00dh,080h,080h,080h,004h,005h,000h,025h,026h,010h,000h,0f4h,027h,000h,0f8h	; 87ae  ........%&...'..
	defb 02bh,0e2h,0fch,0abh,087h,0ffh,002h,018h,0feh,010h,010h,080h,080h,080h,003h,005h	; 87be  +...............
	defb 000h,025h,026h,010h,000h,0f4h,027h,000h,037h,038h,0f3h,02dh,0fch,0c4h,087h,0fbh	; 87ce  .%&...'.78.-....
	defb 000h,008h,0e8h,018h,010h,020h,0e0h,008h,01fh,080h,00ch,0dch,005h,005h,0e3h,010h	; 87de  ..... ..........
	defb 000h,0f3h,039h,013h,014h,000h,0f4h,015h,000h,019h,01ah,01ah,01bh,000h,0f4h,01ch	; 87ee  ..9.............
	defb 000h,0deh,087h,0fbh,000h,008h,0e8h,018h,010h,020h,0e0h,008h,01fh,080h,00eh,0dch	; 87fe  ......... ......
	defb 005h,005h,0e3h,010h,000h,03ch,03dh,03bh,03eh,0e2h,03fh,016h,017h,040h,000h,019h	; 880e  .....<=.>.?..@..
	defb 01ah,01ah,041h,000h,0f4h,01ch,000h,002h,088h,0fbh,000h,008h,0f2h,020h,010h,020h	; 881e  ..A.......... .
	defb 0f4h,008h,00ch,080h,025h,0deh,005h,006h,0e4h,010h,0e2h,0f3h,039h,013h,014h,0e2h	; 882e  ....%.......9...
	defb 042h,0f3h,016h,000h,0f3h,043h,01ah,0f5h,046h,094h,000h,0ffh,028h,088h,0fdh,002h	; 883e  B....C..F...(...
	defb 080h,080h,080h,080h,003h,005h,000h,04dh,000h,0c5h,0e2h,04eh,04fh,0c6h,000h,050h	; 884e  .......M...NO..P
	defb 051h,006h,0c9h,0c8h,0feh,04dh,088h	; 885e

; ======================================================================
; CODIGO 0x8865..0x889e  (57 bytes)
; ======================================================================


L_8865:
	call mide_la_distancia		;8865   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Medir la distancia
	call copia_el_lado		;8868   ; Y copiar el lado
	ld hl,0e15ah		;886b   ; La cuenta del agarre
	ld a,(hl)			;886e
	and a			;886f
	jr z,L_8888		;8870   ; A cero: lo de siempre
	dec (hl)			;8872   ; Una menos
	dec a			;8873
	ld a,010h		;8874   ; 0x10 cuadros de espera
	ld (0e154h),a		;8876
	jr nz,L_8880		;8879   ; Se acabo: la orden 5
	ld b,005h		;887b
	jp apunta_la_orden		;887d
L_8880:
	ld a,(hl)			;8880   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | La cuenta...
	and 001h		;8881   ; ...alterna entre 4 y 5
	add a,004h		;8883
	jp L_8022		;8885
L_8888:
	call mide_la_distancia		;8888   ; Medir otra vez
	call copia_el_lado		;888b   ; Y copiar el lado
	ld a,(0e1b0h)		;888e   ; En que estado esta lo que gira
	cp 006h		;8891   ; En el 6...
	jr nz,L_889A		;8893
	ld a,001h		;8895   ; ...se marca que ha agarrado
	ld (0e1c6h),a		;8897
L_889A:
	ld a,b			;889a   ; El tramo de distancia
	call reparte_por_tabla		;889b   ; Y a la reaccion que toque

; ----------------------------------------------------------------------
; DATOS reacciones_del_escenario_3: 7 entradas. Llega por dos caminos: el
;   `call reparte_por_tabla` de 0x889B y, como las otras siete, 0x7FDB del
;   cartucho[3]; detras sigue la primera, 0x8945 del cartucho
;   0x889e..0x88ac  (14 bytes)
DATA_reacciones_del_escenario_3:
	defb 067h,07fh,0b4h,088h,0b4h,088h,0ach,088h,076h,080h,050h,089h,050h,089h	; 889e  g.......v.P.P.	DISCO: datos distintos del cartucho (datos reacciones_del_escenario_3) (desde 0x88A0, 6 bytes)

; ======================================================================
; CODIGO 0x88ac..0x88ba  (14 bytes)
; ======================================================================


L_88AC:
	ld a,(0e003h)		;88ac   ; DISCO: cambia en arranca_el_golpe; en el cartucho, `ld a,(0e003h) / and 03eh / jp z,L_810F` | El contador de cuadros
	and 03eh		;88af
	jp z,L_8076		;88b1   ; Uno de cada 32 se salta el reparto
L_88B4:
	call pon_la_subescena		;88b4   ; Poner la subescena
	call reparte_por_tabla		;88b7   ; Y a ella

; ----------------------------------------------------------------------
; DATOS tabla_de_saltos_88ba: Tabla de saltos de la despachadora 0x403A tras
;   el call de 0x88B7: 6 punteros a rutinas (0x88C6, 0x8902, 0x8919, 0x8932,
;   0x88C6, 0x892A)
;   0x88ba..0x88c6  (12 bytes)
DATA_tabla_de_saltos_88ba:
	defb 0c6h,088h,002h,089h,019h,089h,032h,089h,0c6h,088h,02ah,089h	; 88ba  ......2...*.

; ======================================================================
; CODIGO 0x88c6..0x895a  (148 bytes)
; ======================================================================


L_88C6:
	call cuenta_atras		;88c6   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | La espera
	ret nz			;88c9   ; Todavia no
	call dos_bits_del_cuadro		;88ca   ; Dos bits del cuadro
	jr z,L_88DA		;88cd   ; A cero: golpear
	dec a			;88cf
	jr z,L_88D5		;88d0   ; A uno: acercarse
	dec a			;88d2
	jr z,L_88DA		;88d3   ; Y a dos, golpear tambien
L_88D5:
	ld a,004h		;88d5   ; Cuatro pasos
	jp L_7FD7		;88d7
L_88DA:
	ld a,(0e1b0h)		;88da   ; Hay algo girando?
	and a			;88dd
	jr z,L_88FF		;88de   ; No: la orden 3
	ld a,020h		;88e0   ; 0x20 cuadros de espera
	ld (0e154h),a		;88e2
	ld hl,0e135h		;88e5   ; El tipo de golpe
	ld a,(hl)			;88e8
	inc a			;88e9   ; Uno mas
	cp 003h		;88ea   ; De 3 a 5
	jr c,L_88F2		;88ec
	cp 006h		;88ee
	jr c,L_88FB		;88f0
L_88F2:
	ld a,(0e1b0h)		;88f2   ; Fuera de rango: 3 si hay algo girando...
	and a			;88f5
	ld a,003h		;88f6
	jr nz,L_88FB		;88f8
	dec a			;88fa   ; ...y 2 si no
L_88FB:
	ld (hl),a			;88fb   ; Ahi va
	jp pon_el_tipo_de_golpe		;88fc   ; Y a arrancarlo
L_88FF:
	jp L_7FE8		;88ff   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Orden 3
L_8902:
	call saca_dos_bits_del_azar		;8902   ; Dos bits del registro
	dec a			;8905
	jr z,L_8910		;8906
	dec a			;8908
	jr z,L_8913		;8909
	dec a			;890b
	jr z,L_8916		;890c
	jr L_8916		;890e
L_8910:
	jp L_8020		;8910   ; Orden 4 con golpe
L_8913:
	jp L_8039		;8913   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Orden 5
L_8916:
	jp L_8051		;8916   ; Orden 3 con golpe
L_8919:
	call saca_dos_bits_del_azar		;8919   ; Dos bits del registro
	dec a			;891c
	jr z,L_8928		;891d
	dec a			;891f
	jr z,L_8925		;8920
	dec a			;8922
	jr z,L_8910		;8923
L_8925:
	jp L_801A		;8925   ; Orden 6
L_8928:
	jr L_88FF		;8928   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Y a la orden 3
L_892A:
	call saca_dos_bits_del_azar		;892a   ; Dos bits del registro
	and a			;892d   ; A cero: la orden 3
	jr z,L_8928		;892e
	jr L_8916		;8930   ; Y si no, la 3 con golpe
L_8932:
	call saca_dos_bits_del_azar		;8932   ; Dos bits del registro
	dec a			;8935
	jr z,L_8913		;8936
	dec a			;8938
	jr z,L_8913		;8939
	jr L_8910		;893b   ; Y si no, la orden 4
L_893D:
	ld a,(0e1b0h)		;893d   ; Hay algo girando?
	and a			;8940
	ret nz			;8941   ; Si: nada que hacer
	ld a,(0e003h)		;8942   ; Uno de cada dieciseis cuadros
	and 01eh		;8945
	ret nz			;8947
	ld a,002h		;8948   ; El golpe 2
	ld (0e135h),a		;894a
	jp pon_el_tipo_de_golpe		;894d   ; Arrancarlo
L_8950:
	ld a,(0e003h)		;8950   ; El contador de cuadros
	bit 6,a		;8953   ; Su bit 6 decide
	jr nz,L_893D		;8955
	jp L_8076		;8957   ; Y si no, el camino de siempre

; ----------------------------------------------------------------------
; DATOS fotogramas_del_enemigo_3_895A (tramo): parte (0x89F3-0x8B76 del
;   cartucho) de fotogramas_del_enemigo_3: el enemigo del escenario 3, desde
;   0x6922 del cartucho[3]. Delante, 22 punteros que cierran la tabla justo en
;   0x8986; detras, 18 tramos (9 dibujos y 9 remisiones) que teselan el bloque
;   sin un hueco ni un solape; medidos con formatos.entrada_del_enemigo (con
;   90 bytes distintos del cartucho)
;   0x895a..0x8a99  (319 bytes)  de 0x895a..0x8add (387 bytes)
DATA_fotogramas_del_enemigo_3_895A:
	defb 086h,089h,09bh,089h,09eh,089h,0b7h,089h,0bah,089h,0dah,089h,0ddh,089h,0f6h,089h	; 895a  ................
	defb 0ddh,089h,0f6h,089h,0ddh,089h,0f6h,089h,0f9h,089h,01ch,08ah,01fh,08ah,03eh,08ah	; 896a  ..............>.
	defb 041h,08ah,05eh,08ah,061h,08ah,07dh,08ah,080h,08ah,096h,08ah,0feh,000h,008h,0f8h	; 897a  A.^.a.}.........
	defb 018h,010h,020h,0f4h,008h,01ch,080h,080h,005h,004h,000h,05bh,0e3h,05ch,05dh,0fdh	; 898a  .. ........[.\].
	defb 010h,0feh,087h,089h,0fdh,000h,008h,0f0h,020h,010h,080h,080h,080h,005h,004h,000h	; 899a  ........ .......
	defb 05bh,0e3h,05ch,05dh,0f5h,010h,01dh,01eh,017h,01fh,000h,0f3h,020h,0ffh,09fh,089h	; 89aa  [.\]........ ...
	defb 0ffh,000h,008h,000h,018h,010h,020h,00ch,008h,00ch,080h,080h,005h,004h,000h,05bh	; 89ba  ...... ........[
	defb 0e2h,023h,024h,05dh,010h,025h,0f3h,012h,026h,027h,017h,018h,028h,000h,01bh,01ch	; 89ca  .#$].%..&'..(...
	defb 0fdh,0bbh,089h,0feh,001h,008h,0f8h,020h,010h,080h,080h,080h,004h,004h,043h,05ch	; 89da  ....... ......C\
	defb 05dh,010h,044h,0f3h,012h,000h,045h,017h,01fh,000h,0f3h,020h,0feh,0deh,089h,0fbh	; 89ea  ].D...E.... ....
	defb 000h,008h,0e8h,018h,010h,020h,0e4h,008h,01ah,080h,00eh,0deh,005h,005h,0e2h,05bh	; 89fa  ..... .........[
	defb 0e2h,029h,02ah,05eh,05fh,0e3h,0f3h,02bh,000h,02eh,036h,00ah,02fh,000h,019h,01ah	; 8a0a  .)*^_..+..6./...
	defb 030h,031h,000h,0fah,089h,0fbh,000h,008h,0e8h,020h,010h,080h,080h,00eh,0dbh,005h	; 8a1a  01....... ......
	defb 005h,0e2h,05bh,0e2h,032h,000h,05eh,05fh,000h,0f3h,033h,02ch,037h,000h,0f3h,038h	; 8a2a  ..[.2.^_..3,7..8
	defb 0e3h,03bh,03ch,000h,000h,020h,08ah,0fbh,001h,010h,0f0h,018h,010h,080h,080h,024h	; 8a3a  ..<.. .........$
	defb 0ddh,004h,006h,0e3h,05bh,0e3h,029h,02ah,05eh,05fh,0e3h,03dh,02bh,02ch,037h,0f3h	; 8a4a  ....[.)*^_.=+,7.
	defb 03eh,039h,041h,042h,0ffh,042h,08ah,0fbh,001h,010h,0f0h,018h,010h,080h,080h,080h	; 8a5a  >9AB.B..........
	defb 004h,006h,0e3h,05bh,0e3h,029h,02ah,05eh,05fh,0e3h,03dh,02bh,02ch,037h,0f3h,03eh	; 8a6a  ...[.)*^_.=+,7.>
	defb 039h,041h,042h,0ffh,062h,08ah,0feh,002h,080h,080h,080h,080h,003h,005h,000h,048h	; 8a7a  9AB.b..........H
	defb 000h,0c0h,0e2h,049h,04ah,0c1h,000h,04bh,04ch,00ah,0c4h,0c3h,0fdh,081h,08ah	; 8a8a  ...IJ..KL......

; ======================================================================
; CODIGO 0x8a99..0x8aa0  (7 bytes)
; ======================================================================


L_8A99:
	ld b,028h		;8a99   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | 0x28 de un lado...
	ld c,004h		;8a9b   ; ...y cuatro del otro
	jp L_7F0E		;8a9d   ; A la reaccion comun

; ----------------------------------------------------------------------
; DATOS fotogramas_del_enemigo_3_895A (tramo): parte (0x89F3-0x8B76 del
;   cartucho) de fotogramas_del_enemigo_3: el enemigo del escenario 3, desde
;   0x6922 del cartucho[3]. Delante, 22 punteros que cierran la tabla justo en
;   0x8986; detras, 18 tramos (9 dibujos y 9 remisiones) que teselan el bloque
;   sin un hueco ni un solape; medidos con formatos.entrada_del_enemigo (con
;   90 bytes distintos del cartucho)
;   0x8aa0..0x8add  (61 bytes)  de 0x895a..0x8add (387 bytes)
DATA_fotogramas_del_enemigo_3_895A_8AA0:
	defb 067h,07fh,0b6h,08ah,0b6h,08ah,0aeh,08ah,0aeh,08ah,0dah,086h,00dh,087h,03ah,003h	; 8aa0  g.............:.	DISCO: datos distintos del cartucho (datos reacciones_del_escenario_4) (desde 0x8AA2, 8 bytes)
	defb 0e0h,0e6h,07eh,0cah,076h,080h,0cdh,087h,07fh,0cdh,03ah,040h,0c8h,08ah,0e0h,08ah	; 8ab0  ..~.v.....:@....
	defb 0f4h,08ah,00eh,08bh,0c8h,08ah,006h,08bh,0cdh,0b4h,07fh,0c0h,0cdh,0bbh,07fh,0cah	; 8ac0  ................	DISCO: datos distintos del cartucho (datos tabla_de_subescenas_8b55) (desde 0x8AC2, 14 bytes)
	defb 0ech,07fh,03dh,028h,008h,03dh,028h,005h,03eh,004h,0c3h,0d7h,07fh	; 8ad0  ..=(.=(.>....

; ======================================================================
; CODIGO 0x8add..0x8b16  (57 bytes)
; ======================================================================


L_8ADD:
	jp L_8016		;8add   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Orden 4
L_8AE0:
	call saca_dos_bits_del_azar		;8ae0   ; Dos bits del registro
	dec a			;8ae3
	jr z,L_8AEC		;8ae4
	dec a			;8ae6
	jr z,L_8AEE		;8ae7
	dec a			;8ae9
	jr z,L_8AF1		;8aea
L_8AEC:
	jr L_8ADD		;8aec   ; Orden 4
L_8AEE:
	jp L_8039		;8aee   ; Orden 5
L_8AF1:
	jp L_8051		;8af1   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Orden 3 con golpe
L_8AF4:
	call saca_dos_bits_del_azar		;8af4   ; Dos bits del registro
	dec a			;8af7
	jr z,L_8AEE		;8af8
	dec a			;8afa
	jr z,L_8B03		;8afb
	dec a			;8afd
	jr z,L_8B03		;8afe
	jp L_801A		;8b00   ; Orden 6
L_8B03:
	jp L_8020		;8b03   ; DISCO: cambia en arranca_el_golpe; en el cartucho, `jp L_80B9 / call saca_dos_bits_del_azar / dec a` | Orden 4 con golpe
L_8B06:
	call saca_dos_bits_del_azar		;8b06   ; Dos bits del registro
	dec a			;8b09
	jr z,L_8AF1		;8b0a   ; A uno: la orden 3 con golpe
	jr L_8AEC		;8b0c   ; Y si no, la 4
L_8B0E:
	call saca_dos_bits_del_azar		;8b0e   ; Dos bits del registro
	and a			;8b11
	jr nz,L_8B03		;8b12   ; A cero: la orden 4
	jr L_8AEC		;8b14   ; Y si no, la 4 con golpe

; ----------------------------------------------------------------------
; DATOS fotogramas_del_enemigo_4_8B16 (tramo): parte (0x8BAF-0x8D69 del
;   cartucho) de fotogramas_del_enemigo_4: el enemigo del escenario 4, desde
;   0x6922 del cartucho[4]. Delante, 22 punteros que cierran la tabla justo en
;   0x8B42; detras, 20 tramos (10 dibujos y 10 remisiones) que teselan el
;   bloque sin un hueco ni un solape; medidos con formatos.entrada_del_enemigo
;   (con 85 bytes distintos del cartucho)
;   0x8b16..0x8c92  (380 bytes)  de 0x8b16..0x8cd0 (442 bytes)
DATA_fotogramas_del_enemigo_4_8B16:
	defb 042h,08bh,058h,08bh,05bh,08bh,073h,08bh,076h,08bh,094h,08bh,097h,08bh,0bdh,08bh	; 8b16  B.X.[.s.v.......
	defb 0c0h,08bh,0e5h,08bh,0e8h,08bh,004h,08ch,007h,08ch,02dh,08ch,030h,08ch,052h,08ch	; 8b26  ..........-.0.R.
	defb 055h,08ch,076h,08ch,0e8h,08bh,004h,08ch,079h,08ch,08fh,08ch,0feh,000h,008h,0f8h	; 8b36  U.v.....y.......
	defb 018h,010h,020h,0f3h,008h,018h,080h,080h,005h,004h,000h,010h,011h,000h,0f8h,012h	; 8b46  .. .............
	defb 0f8h,01ah,0feh,043h,08bh,0fdh,000h,008h,0f0h,020h,010h,080h,080h,080h,005h,004h	; 8b56  ...C..... ......
	defb 000h,010h,011h,000h,0f8h,012h,000h,01bh,01ch,022h,000h,0f3h,023h,0ffh,05ch,08bh	; 8b66  ........."..#.\.
	defb 0ffh,000h,008h,000h,018h,010h,020h,000h,008h,014h,080h,080h,005h,004h,000h,010h	; 8b76  ...... .........
	defb 011h,000h,0f4h,012h,026h,017h,018h,027h,0f4h,01ah,028h,029h,020h,021h,0fdh,077h	; 8b86  ....&..'..() !.w
	defb 08bh,0fdh,000h,008h,0f8h,018h,010h,020h,0f3h,008h,019h,080h,080h,005h,005h,0e2h	; 8b96  ....... ........
	defb 010h,011h,000h,048h,02bh,02ch,014h,015h,000h,02dh,02eh,03dh,019h,000h,01ah,02fh	; 8ba6  ...H+,...-.=.../
	defb 01ch,01dh,000h,01eh,01fh,030h,031h,0feh,098h,08bh,0fdh,000h,008h,0f8h,018h,010h	; 8bb6  .....01.........
	defb 020h,0f3h,008h,019h,080h,080h,005h,005h,0e2h,010h,011h,0e2h,049h,04ah,014h,015h	; 8bc6   ...........IJ..
	defb 048h,04bh,02eh,03dh,019h,000h,01ah,02fh,01ch,01dh,000h,01eh,01fh,030h,031h,0feh	; 8bd6  HK.=.../.....01.
	defb 0c1h,08bh,0fch,001h,014h,0f8h,00ch,010h,020h,0f0h,008h,018h,080h,080h,004h,006h	; 8be6  ........ .......
	defb 0e3h,010h,011h,0e3h,0f4h,012h,0e2h,0f4h,016h,0f3h,04ch,01bh,01ch,04fh,0feh,0e9h	; 8bf6  ..........L..O..
	defb 08bh,0fbh,000h,008h,0e8h,018h,010h,020h,0e3h,008h,019h,080h,00ch,0dch,005h,005h	; 8c06  ....... ........
	defb 0e2h,010h,011h,000h,0f3h,02ah,014h,015h,000h,02dh,02eh,03dh,019h,000h,01ah,02fh	; 8c16  .....*...-.=.../
	defb 01ch,01dh,000h,01eh,01fh,030h,031h,000h,008h,08ch,0fbh,000h,008h,0e8h,014h,010h	; 8c26  .....01.........
	defb 020h,0fch,008h,008h,080h,012h,0deh,005h,006h,0e3h,010h,011h,0e3h,032h,033h,014h	; 8c36   ............23.
	defb 015h,0f4h,034h,00bh,038h,0e2h,0f3h,039h,01dh,0e4h,03ch,096h,0ffh,031h,08ch,0fch	; 8c46  ..4.8..9..<..1..
	defb 000h,008h,0f0h,020h,010h,080h,080h,022h,0dfh,005h,005h,0e2h,010h,011h,0e2h,032h	; 8c56  ... ...".......2
	defb 033h,014h,015h,000h,03eh,037h,00bh,03fh,0f3h,040h,01ch,0f3h,043h,01eh,01fh,000h	; 8c66  3...>7.?.@..C...
	defb 0ffh,056h,08ch,0fdh,002h,080h,080h,080h,080h,003h,005h,000h,050h,000h,0c8h,0e2h	; 8c76  .V..........P...
	defb 051h,052h,0c9h,000h,053h,054h,002h,0cch,0cbh,0feh,07ah,08ch	; 8c86  QR..ST....z.

; ======================================================================
; CODIGO 0x8c92..0x8c99  (7 bytes)
; ======================================================================


L_8C92:
	ld b,028h		;8c92   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | 0x28 de un lado...
	ld c,004h		;8c94   ; ...y cuatro del otro
	jp L_7F0E		;8c96   ; A la reaccion comun

; ----------------------------------------------------------------------
; DATOS fotogramas_del_enemigo_4_8B16 (tramo): parte (0x8BAF-0x8D69 del
;   cartucho) de fotogramas_del_enemigo_4: el enemigo del escenario 4, desde
;   0x6922 del cartucho[4]. Delante, 22 punteros que cierran la tabla justo en
;   0x8B42; detras, 20 tramos (10 dibujos y 10 remisiones) que teselan el
;   bloque sin un hueco ni un solape; medidos con formatos.entrada_del_enemigo
;   (con 85 bytes distintos del cartucho)
;   0x8c99..0x8cd0  (55 bytes)  de 0x8b16..0x8cd0 (442 bytes)
DATA_fotogramas_del_enemigo_4_8B16_8C99:
	defb 067h,07fh,0afh,08ch,0afh,08ch,0a7h,08ch,0a7h,08ch,0dah,086h,00dh,087h,03ah,003h	; 8c99  g.............:.	DISCO: datos distintos del cartucho (datos reacciones_del_escenario_5) (desde 0x8C9B, 8 bytes)
	defb 0e0h,0e6h,07eh,0cah,076h,080h,0cdh,087h,07fh,0cdh,03ah,040h,0c1h,08ch,0d8h,08ch	; 8ca9  ..~.v.....:@....
	defb 0efh,08ch,00ah,08dh,0c1h,08ch,0fch,08ch,0cdh,0b4h,07fh,0c0h,0cdh,0bbh,07fh,0cah	; 8cb9  ................	DISCO: datos distintos del cartucho (datos tabla_de_subescenas_8d4e) (desde 0x8CBD, 12 bytes)
	defb 0ech,07fh,03dh,028h,002h,018h,005h	; 8cc9

; ======================================================================
; CODIGO 0x8cd0..0x8d13  (67 bytes)
; ======================================================================


L_8CD0:
	ld a,004h		;8cd0   ; Cuatro pasos
	jp L_7FD7		;8cd2
L_8CD5:
	jp L_8016		;8cd5   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Orden 4
L_8CD8:
	call saca_dos_bits_del_azar		;8cd8   ; Dos bits del registro
	dec a			;8cdb
	jr z,L_8CE7		;8cdc
	dec a			;8cde
	jr z,L_8CE9		;8cdf
	dec a			;8ce1
	jr z,L_8CEC		;8ce2
L_8CE4:
	jp L_8039		;8ce4   ; Orden 5
L_8CE7:
	jr L_8CD5		;8ce7   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Orden 4
L_8CE9:
	jp L_8020		;8ce9   ; Orden 4 con golpe
L_8CEC:
	jp L_8051		;8cec   ; Orden 3 con golpe
L_8CEF:
	call saca_dos_bits_del_azar		;8cef   ; Dos bits del registro
	dec a			;8cf2
	dec a			;8cf3
	jr z,L_8CE4		;8cf4   ; A dos: la orden 5
	dec a			;8cf6
	jr z,L_8CE9		;8cf7   ; A tres: la 4 con golpe
	jp L_801A		;8cf9   ; Y si no, la 6
L_8CFC:
	call saca_dos_bits_del_azar		;8cfc   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Dos bits del registro
	dec a			;8cff
	jr z,L_8CE9		;8d00
	dec a			;8d02
	jr z,L_8D08		;8d03
	dec a			;8d05
	jr z,L_8CE9		;8d06
L_8D08:
	jr L_8CE7		;8d08   ; Orden 4
L_8D0A:
	call saca_dos_bits_del_azar		;8d0a   ; Dos bits del registro
	dec a			;8d0d   ; DISCO: la misma instruccion que en la ROM, con el destino recolocado (el disco lleva el codigo en otro orden): `jr z,$-40` -> `jr z,L_8CE7`; `jr $-40` -> `jr L_8CE9`
	dec a			;8d0e
	jr z,L_8CE7		;8d0f   ; A dos: la orden 4
	jr L_8CE9		;8d11   ; Y si no, la 4 con golpe

; ----------------------------------------------------------------------
; DATOS fotogramas_del_enemigo_5_8D13 (tramo): parte (0x8DAC-0x8F0A del
;   cartucho) de fotogramas_del_enemigo_5: el enemigo del escenario 5, desde
;   0x6922 del cartucho[5]. Delante, 22 punteros que cierran la tabla justo en
;   0x8D3F; detras, 20 tramos (10 dibujos y 10 remisiones) que teselan el
;   bloque sin un hueco ni un solape; medidos con formatos.entrada_del_enemigo
;   (con 79 bytes distintos del cartucho)
;   0x8d13..0x8e4e  (315 bytes)  de 0x8d13..0x8e71 (350 bytes)
DATA_fotogramas_del_enemigo_5_8D13:
	defb 03fh,08dh,056h,08dh,059h,08dh,069h,08dh,06ch,08dh,084h,08dh,087h,08dh,0a5h,08dh	; 8d13  ?.V.Y.i.l.......
	defb 0a8h,08dh,0c5h,08dh,0c8h,08dh,0deh,08dh,0e1h,08dh,0fbh,08dh,0feh,08dh,01bh,08eh	; 8d23  ................
	defb 01eh,08eh,03ah,08eh,0c8h,08dh,0deh,08dh,03dh,08eh,04bh,08eh,0feh,001h,008h,0fah	; 8d33  ..:.....=.K.....
	defb 018h,00eh,020h,0f3h,008h,019h,080h,080h,004h,004h,000h,0f3h,010h,000h,0f3h,013h	; 8d43  .. .............
	defb 000h,0f7h,016h,0feh,040h,08dh,0feh,001h,008h,0f2h,020h,00eh,080h,080h,080h,004h	; 8d53  ....@..... .....
	defb 003h,0f7h,010h,0f4h,01dh,000h,0ffh,05ah,08dh,0ffh,001h,008h,003h,018h,00eh,020h	; 8d63  .......Z.......
	defb 0fbh,008h,019h,080h,080h,004h,004h,000h,0f3h,010h,000h,021h,014h,015h,000h,0f7h	; 8d73  ...........!....
	defb 016h,0fdh,06dh,08dh,0feh,001h,008h,0fah,018h,00eh,020h,0f3h,008h,012h,080h,080h	; 8d83  ..m....... .....
	defb 004h,004h,022h,023h,011h,012h,000h,021h,014h,03eh,000h,016h,01dh,024h,019h,01ah	; 8d93  .."#...!.>...$..
	defb 020h,000h,0feh,088h,08dh,0feh,001h,008h,0fah,018h,00eh,020h,0f3h,008h,012h,080h	; 8da3   .......... ....
	defb 080h,004h,004h,000h,0f3h,010h,025h,026h,014h,03eh,000h,016h,01dh,024h,019h,01ah	; 8db3  ......%&.>...$..
	defb 020h,000h,0feh,0a9h,08dh,0feh,002h,010h,0fah,018h,00eh,080h,080h,080h,003h,004h	; 8dc3   ...............
	defb 000h,0f3h,010h,025h,026h,014h,03eh,000h,016h,027h,024h,0feh,0c9h,08dh,0fch,001h	; 8dd3  ...%&.>..'$.....
	defb 008h,0eah,018h,00eh,020h,0e3h,008h,019h,080h,00dh,0e2h,004h,004h,028h,029h,011h	; 8de3  .... ........().
	defb 012h,000h,02ah,014h,015h,000h,0f7h,016h,000h,0e2h,08dh,0fbh,001h,008h,0e9h,018h	; 8df3  ..*.............
	defb 00dh,020h,0f4h,008h,010h,080h,00eh,0dch,004h,005h,02bh,022h,023h,011h,012h,0f5h	; 8e03  . ........+"#...
	defb 02ch,000h,031h,032h,08eh,0e4h,092h,091h,000h,0ffh,08dh,0fch,001h,008h,0ebh,018h	; 8e13  ,.12............
	defb 00dh,020h,0f0h,008h,008h,080h,01eh,0e0h,004h,004h,000h,0f3h,010h,025h,026h,014h	; 8e23  . ...........%&.
	defb 03eh,0f3h,033h,024h,0e2h,020h,000h,000h,01fh,08eh,0fdh,003h,080h,080h,080h,080h	; 8e33  >.3$. ..........
	defb 002h,006h,0e3h,036h,037h,000h,0f6h,038h,0fdh,03eh,08eh	; 8e43  ...67..8.>.

; ======================================================================
; CODIGO 0x8e4e..0x8e51  (3 bytes)
; ======================================================================


L_8E4E:
	jp decide_que_hace_el_enemigo		;8e4e   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Lo de siempre

; ----------------------------------------------------------------------
; DATOS fotogramas_del_enemigo_5_8D13 (tramo): parte (0x8DAC-0x8F0A del
;   cartucho) de fotogramas_del_enemigo_5: el enemigo del escenario 5, desde
;   0x6922 del cartucho[5]. Delante, 22 punteros que cierran la tabla justo en
;   0x8D3F; detras, 20 tramos (10 dibujos y 10 remisiones) que teselan el
;   bloque sin un hueco ni un solape; medidos con formatos.entrada_del_enemigo
;   (con 79 bytes distintos del cartucho)
;   0x8e51..0x8e71  (32 bytes)  de 0x8d13..0x8e71 (350 bytes)
DATA_fotogramas_del_enemigo_5_8D13_8E51:
	defb 067h,07fh,05fh,08eh,05fh,08eh,05fh,08eh,0b8h,08eh,0b8h,08eh,0d1h,08eh,0cdh,087h	; 8e51  g._._._.........	DISCO: datos distintos del cartucho (datos reacciones_del_escenario_7) (desde 0x8E53, 6 bytes)
	defb 07fh,0cdh,03ah,040h,071h,08eh,08fh,08eh,098h,08eh,0b0h,08eh,071h,08eh,0a1h,08eh	; 8e61  ..:@q.......q...

; ======================================================================
; CODIGO 0x8e71..0x8edb  (106 bytes)
; ======================================================================


L_8E71:
	call cuenta_atras		;8e71   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | La espera
	ret nz			;8e74   ; Todavia no
	call dos_bits_del_cuadro		;8e75   ; Dos bits del cuadro
	jr z,L_8E83		;8e78   ; A cero: golpear
	dec a			;8e7a
	jr z,L_8E80		;8e7b   ; A uno: la orden 4
	dec a			;8e7d
	jr z,L_8E83		;8e7e   ; A dos: golpear tambien
L_8E80:
	jp L_8016		;8e80   ; Orden 4
L_8E83:
	ld a,006h		;8e83   ; Seis cuadros de espera
	ld (0e154h),a		;8e85
	xor a			;8e88   ; El golpe 0
	ld (0e135h),a		;8e89
	jp pon_el_tipo_de_golpe		;8e8c   ; Y a arrancarlo
L_8E8F:
	call saca_dos_bits_del_azar		;8e8f   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Dos bits del registro
	and a			;8e92   ; A cero: esperar
	jr z,L_8E71		;8e93
L_8E95:
	jp L_7FE8		;8e95   ; Orden 3
L_8E98:
	call saca_dos_bits_del_azar		;8e98   ; Dos bits del registro
	and a			;8e9b
	jr z,L_8E95		;8e9c
	jp L_801A		;8e9e   ; Y si no, la orden 6
L_8EA1:
	call saca_dos_bits_del_azar		;8ea1   ; Dos bits del registro
	dec a			;8ea4
	jr z,L_8EAC		;8ea5
	dec a			;8ea7
	jr z,L_8EAC		;8ea8
	jr L_8E95		;8eaa   ; Y si no, la orden 3
L_8EAC:
	xor a			;8eac   ; El golpe 0, arrancado
	jp L_8022		;8ead
L_8EB0:
	call saca_dos_bits_del_azar		;8eb0   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Dos bits del registro
	and a			;8eb3
	jr z,L_8EAC		;8eb4
	jr L_8E95		;8eb6   ; Y si no, la orden 3
L_8EB8:
	ld hl,0e159h		;8eb8   ; La espera
	dec (hl)			;8ebb
	ret nz			;8ebc   ; Todavia dura
	ld b,008h		;8ebd   ; Ocho cuadros
	ld a,(0e102h)		;8ebf   ; La barra del jugador...
	cp 012h		;8ec2
	jr nc,L_8EC8		;8ec4   ; ...si va baja, solo cuatro
	ld b,004h		;8ec6
L_8EC8:
	ld a,b			;8ec8
	ld (hl),a			;8ec9   ; Ahi va la espera
	xor a			;8eca
	ld (0e135h),a		;8ecb   ; El golpe 0
	jp pon_el_tipo_de_golpe		;8ece   ; Y a arrancarlo
L_8ED1:
	ld a,(0e003h)		;8ed1   ; El contador de cuadros
	bit 6,a		;8ed4   ; Su bit 6 decide
	jr nz,L_8EB8		;8ed6
	jp L_8076		;8ed8   ; Y si no, el camino de siempre

; ----------------------------------------------------------------------
; DATOS fotogramas_del_enemigo_7: el enemigo del escenario 7, desde 0x6922 del
;   cartucho[7]. Delante, 22 punteros que cierran la tabla justo en 0x8F07;
;   detras, 8 tramos (4 dibujos y 4 remisiones) que teselan el bloque sin un
;   hueco ni un solape; medidos con formatos.entrada_del_enemigo (con sus
;   punteros recolocados)
;   0x8edb..0x8f83  (168 bytes)
DATA_fotogramas_del_enemigo_7:
	defb 007h,08fh,022h,08fh,007h,08fh,022h,08fh,007h,08fh,022h,08fh,025h,08fh,046h,08fh	; 8edb  .."..."...".%.F.
	defb 025h,08fh,046h,08fh,025h,08fh,046h,08fh,025h,08fh,046h,08fh,025h,08fh,046h,08fh	; 8eeb  %.F.%.F.%.F.%.F.
	defb 025h,08fh,046h,08fh,049h,08fh,061h,08fh,064h,08fh,080h,08fh,0ffh,000h,000h,0feh	; 8efb  %.F.I.a.d.......
	defb 028h,00ch,080h,080h,080h,005h,004h,0f3h,010h,001h,0f3h,013h,001h,016h,00fh,017h	; 8f0b  (...............
	defb 001h,018h,00fh,019h,001h,0f4h,01ah,0fdh,008h,08fh,0fdh,000h,000h,0f6h,028h,00ch	; 8f1b  ..............(.
	defb 080h,080h,080h,005h,005h,01eh,01fh,011h,012h,001h,0f3h,020h,015h,001h,023h,024h	; 8f2b  ........... ..#$
	defb 00fh,017h,001h,001h,018h,00fh,019h,001h,001h,0f4h,01ah,0feh,026h,08fh,0feh,002h	; 8f3b  ............&...
	defb 010h,0fch,018h,010h,080h,080h,080h,003h,005h,001h,0f3h,010h,001h,025h,0f3h,013h	; 8f4b  .............%..
	defb 09dh,026h,027h,00fh,017h,09eh,0fdh,04ah,08fh,0fdh,002h,080h,080h,080h,080h,003h	; 8f5b  .&'....J........
	defb 007h,001h,001h,028h,001h,0a0h,001h,001h,001h,001h,029h,02ah,0a1h,001h,001h,0f3h	; 8f6b  ...(......)*....
	defb 02bh,00fh,0a5h,0a4h,0a3h,0fch,065h,08fh	; 8f7b  +.....e.

; ======================================================================
; CODIGO 0x8f83..0x90bb  (312 bytes)
; ======================================================================


decide_el_siguiente:
	ld a,(0e1a0h)		;8f83   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Hay uno a medio salir?
	and a			;8f86
	jp nz,mete_al_que_toque		;8f87
	ld a,(0e1a1h)		;8f8a   ; Todavia queda espera?
	and a			;8f8d
	jp nz,L_909C		;8f8e
	ld hl,091ddh		;8f91   ; La tabla de las rondas
	ld a,(0e066h)		;8f94   ; La ronda...
	call lee_la_entrada_de_la_tabla		;8f97   ; ...da la tanda
	ex de,hl			;8f9a
	ld a,(0e061h)		;8f9b   ; Y (0xE061), la tira de parejas
	call lee_la_entrada_de_la_tabla		;8f9e
	ld hl,0e10ah		;8fa1   ; El paso dentro de la tira
	ld a,(hl)			;8fa4
	add a,a			;8fa5   ; Las parejas ocupan dos bytes
	call suma_a_a_de		;8fa6
	ld a,(de)			;8fa9   ; El primer byte: lo que sale
	ld (0e1a3h),a		;8faa
	push af			;8fad
	push hl			;8fae
	push de			;8faf
	ld a,(0e06ah)		;8fb0   ; Cuantos jugadores hay
	and a			;8fb3
	ld de,00306h		;8fb4   ; Uno: los cortes son 3 y 6
	jr z,elige_el_ritmo		;8fb7
	dec a			;8fb9
	ld de,00105h		;8fba   ; Dos: 1 y 5
	jr z,elige_el_ritmo		;8fbd
	ld de,00104h		;8fbf   ; Y si no, 1 y 4
elige_el_ritmo:
	ld a,(0e061h)		;8fc2   ; Por que tanda va la cosa
	cp d			;8fc5   ; Antes del primer corte: lo suave
	ld b,000h		;8fc6
	ld c,007h		;8fc8
	ld h,070h		;8fca
	jr c,apunta_el_ritmo		;8fcc
	cp e			;8fce   ; Antes del segundo: lo de en medio
	ld b,004h		;8fcf
	ld c,005h		;8fd1
	ld h,080h		;8fd3
	jr c,apunta_el_ritmo		;8fd5
	ld b,008h		;8fd7   ; Y del segundo en adelante, lo bravo
	ld c,004h		;8fd9
	ld h,0a0h		;8fdb
apunta_el_ritmo:
	ld a,c			;8fdd
	ld (0e1a9h),a		;8fde   ; Lo que aguanta
	ld a,h			;8fe1
	ld (0e1aah),a		;8fe2   ; Y lo que corre
	pop de			;8fe5
	pop hl			;8fe6
	inc (hl)			;8fe7   ; Un paso mas en la tira
	ld a,(hl)			;8fe8
	cp 008h		;8fe9   ; A los ocho pasos se agota
	jr c,apunta_la_espera		;8feb
	xor a			;8fed   ; Vuelta a empezar la tira...
	ld (hl),a			;8fee
	ld hl,0e061h		;8fef   ; ...y a la tanda siguiente
	inc (hl)			;8ff2
	ld a,(hl)			;8ff3
	cp 008h		;8ff4   ; Pasada la octava tanda...
	jr c,apunta_la_espera		;8ff6
	ld a,006h		;8ff8   ; ...se queda en la sexta: la coreografia no acaba nunca
	ld (hl),a			;8ffa
apunta_la_espera:
	inc de			;8ffb   ; El segundo byte de la pareja
	ld a,(de)			;8ffc
	cp 010h		;8ffd   ; Los valores altos llevan descuento
	jr c,L_9002		;8fff
	sub b			;9001   ; ...el del ritmo de esta tanda
L_9002:
	ld (0e1a1h),a		;9002   ; La cuenta atras hasta el siguiente
	pop af			;9005   ; Recuperar lo que sale
	bit 3,a		;9006   ; El bit 3 marca a los que salen de dos en dos
	jr z,L_9017		;9008
	ld hl,0e1a7h		;900a   ; Alternar el lado por el que asoma
	ld a,(hl)			;900d
	xor 001h		;900e
	ld (hl),a			;9010
	inc a			;9011
	ld b,a			;9012
	ld a,003h		;9013   ; Tres cuadros de aviso
	jr apunta_el_aviso		;9015
L_9017:
	ld a,001h		;9017   ; Los normales, uno solo
	ld b,000h		;9019
apunta_el_aviso:
	ld (0e1a0h),a		;901b   ; Lo que falta para que aparezca
	ld a,b			;901e
	ld (0e1a8h),a		;901f   ; Y por que lado
	and a			;9022   ; Si no viene por ningun lado, nada mas
	jr z,mete_al_que_toque		;9023
	ld hl,0e1a4h		;9025
	call suma_a_a_hl		;9028   ; Poner a cero la espera de ese lado
	xor a			;902b
	ld (hl),a			;902c
mete_al_que_toque:
	ld hl,0e1a4h		;902d
	ld a,(hl)			;9030   ; Todavia no le toca
	and a			;9031
	jr nz,L_909B		;9032
	ld hl,0e1a0h		;9034
	dec (hl)			;9037   ; Un cuadro menos de aviso
	ld hl,0e200h		;9038   ; Las seis ranuras de enemigo
	ld b,006h		;903b
L_903D:
	ld a,(hl)			;903d   ; Esta ocupada?
	and a			;903e
	jr z,ocupa_la_ranura		;903f
	ld de,0000ch		;9041   ; Cada ranura son doce bytes
	add hl,de			;9044
	djnz L_903D		;9045
	xor a			;9047   ; No cabe ninguno mas
	ld (0e1a4h),a		;9048
	jr L_90A0		;904b
ocupa_la_ranura:
	ld a,001h		;904d   ; Marcarla como usada
	ld (hl),a			;904f
	ld de,0e1a3h		;9050
	ld a,(de)			;9053   ; Lo que sale
	bit 3,a		;9054   ; El bit 3 otra vez: los de dos en dos...
	ld a,(0e1a9h)		;9056   ; ...esperan lo que diga el ritmo
	jr nz,L_905C		;9059
	xor a			;905b   ; Los demas no esperan nada
L_905C:
	ld (0e1a4h),a		;905c
	ld a,(de)			;905f   ; El bit 2 dice por que lado entra
	bit 2,a		;9060
	ld a,0feh		;9062   ; Por la derecha: 0xFE
	ld b,000h		;9064
	jr nz,L_906B		;9066
	ld a,022h		;9068   ; Por la izquierda: 0x22
	inc b			;906a
L_906B:
	inc hl			;906b
	inc hl			;906c
	ld (hl),a			;906d   ; La columna de entrada
	inc hl			;906e
	ld (hl),b			;906f   ; Y el sentido en el que anda
	ld a,(de)			;9070   ; Los dos bits bajos...
	and 003h		;9071
	push af			;9073
	ld de,091d5h		;9074   ; ...eligen el campo 1
	call suma_a_a_de		;9077   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(de)			;907a
	dec hl			;907b
	dec hl			;907c
	ld (hl),a			;907d
	pop af			;907e
	ld de,091d9h		;907f
	call suma_a_a_de		;9082
	ld a,(de)			;9085
	inc hl			;9086
	inc hl			;9087
	inc hl			;9088
	inc hl			;9089
	ld (hl),a			;908a
	xor a			;908b
	inc hl			;908c
	inc hl			;908d
	ld (hl),a			;908e
	inc hl			;908f
	inc hl			;9090
	inc hl			;9091
	ld a,(0e1a8h)		;9092
	ld (hl),a			;9095
	xor a			;9096
	inc hl			;9097
	ld (hl),a			;9098
	jr L_909C		;9099
L_909B:
	dec (hl)			;909b
L_909C:
	ld hl,0e1a1h		;909c
	dec (hl)			;909f
L_90A0:
	ld ix,0e200h		;90a0
	ld b,005h		;90a4

; ----------------------------------------------------------------------
; ---------------------------------------------------------------------
; Mover las seis ranuras de la oleada. Cada una son doce bytes y su
; primer byte es la escena, que reparte por la tabla de 0x9154 del cartucho.
; ----------------------------------------------------------------------
mueve_las_seis_ranuras:
	push bc			;90a6
	call reparte_la_escena_de_la_ranura		;90a7   ; Mover esta
	ld de,0000ch		;90aa   ; Doce bytes por ranura
	add ix,de		;90ad
	pop bc			;90af
	djnz mueve_las_seis_ranuras		;90b0   ; Las seis
reparte_la_escena_de_la_ranura:
	ld a,(ix+000h)		;90b2   ; La escena de esta
	and a			;90b5
	ret z			;90b6   ; Vacia
	dec a			;90b7
	call reparte_por_tabla		;90b8   ; Y a la que sea

; ----------------------------------------------------------------------
; DATOS tabla_de_subescenas_9154: 3 entradas, tras el `call reparte_por_tabla`
;   de 0x90B8; detras sigue la primera, 0x90C1
;   0x90bb..0x90c1  (6 bytes)
DATA_tabla_de_subescenas_9154:
	defb 0c1h,090h,0e2h,090h,0f0h,090h	; 90bb

; ======================================================================
; CODIGO 0x90c1..0x916d  (172 bytes)
; ======================================================================


L_90C1:
	ld a,(0e110h)		;90c1
	cp 005h		;90c4
	jr nz,L_90CD		;90c6
	ld a,080h		;90c8
	ld (ix+002h),a		;90ca
L_90CD:
	ld a,(ix+005h)		;90cd   ; La subescena
	dec a			;90d0
	jp z,borra_el_paso_y_corre_la_columna		;90d1   ; A uno: caer
	dec a			;90d4   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	jp z,L_9179		;90d5   ; A dos: andar
	call baja_por_la_curva		;90d8   ; Y si no, bajar por la curva
	ret nz			;90db   ; Todavia baja
	ld a,014h		;90dc   ; Ya abajo: fotograma 0x14
	ld (ix+001h),a		;90de
	ret			;90e1
L_90E2:
	ld a,003h		;90e2   ; Fotograma 3
	ld (ix+004h),a		;90e4
	ld a,004h		;90e7   ; Cuatro cuadros
	ld (ix+008h),a		;90e9
	inc (ix+000h)		;90ec   ; Y una escena mas
	ret			;90ef
L_90F0:
	dec (ix+008h)		;90f0   ; Un cuadro menos
	ld a,(ix+008h)		;90f3
	and a			;90f6
	ret nz			;90f7   ; Todavia dura
	ld a,080h		;90f8   ; Se acabo: aparcar el sprite...
	ld (ix+002h),a		;90fa
	xor a			;90fd
	ld (ix+000h),a		;90fe   ; ...y vaciar la ranura
	ret			;9101
corre_la_columna_hacia_su_lado:
	ld a,(ix+003h)		;9102   ; Hacia que lado va
	and a			;9105
	ld a,(0e1aah)		;9106   ; Lo que corre
	ld b,a			;9109
	ld a,(ix+00bh)		;910a   ; La parte de abajo de la columna
	jr z,L_9121		;910d
	sub b			;910f   ; A la izquierda: restar...
	ld (ix+00bh),a		;9110
	jr nc,L_9118		;9113
	dec (ix+002h)		;9115   ; ...con el acarreo a la parte de arriba
L_9118:
	ld a,(ix+002h)		;9118   ; La columna entera
	cp 080h		;911b
	jr nc,L_9135		;911d
	jr L_913C		;911f
L_9121:
	add a,b			;9121
	ld (ix+00bh),a		;9122
	jr nc,L_912A		;9125
	inc (ix+002h)		;9127
L_912A:
	ld a,(ix+002h)		;912a
	cp 080h		;912d
	jr nc,L_913C		;912f
	cp 021h		;9131
	jr c,L_913C		;9133
L_9135:
	xor a			;9135
	ld (ix+000h),a		;9136
	and 000h		;9139
	ret			;913b
L_913C:
	or 001h		;913c
	ret			;913e
borra_el_paso_y_corre_la_columna:
	xor a			;913f
	ld (ix+004h),a		;9140
	jp corre_la_columna_hacia_su_lado		;9143
baja_por_la_curva:
	call borra_el_paso_y_corre_la_columna		;9146   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Bajar por la curva
	ld a,(0e003h)		;9149   ; Uno de cada dos cuadros
	and 002h		;914c
	ret nz			;914e
	ld a,(ix+007h)		;914f   ; Por que paso va
	inc (ix+007h)		;9152   ; Uno mas
	ld hl,0916dh		;9155   ; La curva
	call suma_a_a_hl		;9158   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld a,(hl)			;915b
	cp 0a0h		;915c   ; El 0xA0 la cierra
	jr z,L_9168		;915e
	ld a,(ix+001h)		;9160   ; Y su valor se suma a la fila
	add a,(hl)			;9163
	ld (ix+001h),a		;9164
	ret			;9167
L_9168:
	xor a			;9168
	ld (ix+007h),a		;9169
	ret			;916c

; ----------------------------------------------------------------------
; DATOS la_curva_del_enemigo: la misma idea en once bytes y el 0xA0: 0xFF,
;   0x00 y 0x01. 0x9155 entra con (ix+7), que va incrementando
;   0x916d..0x9179  (12 bytes)
DATA_la_curva_del_enemigo:
	defb 0ffh,0ffh,000h,0ffh,000h,000h,000h,001h,000h,001h,001h,0a0h	; 916d  ............

; ======================================================================
; CODIGO 0x9179..0x91d5  (92 bytes)
; ======================================================================


L_9179:
	call corre_la_columna_hacia_su_lado		;9179   ; Andar
	ld a,(0e003h)		;917c   ; Uno de cada dos cuadros
	and 002h		;917f
	ret nz			;9181
	ld a,(ix+004h)		;9182   ; El fotograma
	cp 001h		;9185   ; Alterna entre 1...
	jr nz,L_918C		;9187
	inc a			;9189
	jr L_918E		;918a
L_918C:
	ld a,001h		;918c   ; ...y 2: las dos piernas
L_918E:
	ld (ix+004h),a		;918e
	ret			;9191
limpia_la_ultima_banda_y_repasa_las_ranuras:
	ld hl,03a00h		;9192   ; La ultima banda de la pantalla...
	ld c,0a0h		;9195   ; ...0xA0 casillas...
	xor a			;9197
	call rellena_c_bytes_con_filvrm		;9198   ; ...a cero
	ld hl,0e200h		;919b   ; Las seis ranuras
	ld b,005h		;919e
L_91A0:
	push bc			;91a0
	push hl			;91a1
	call pinta_la_figura_de_la_ranura		;91a2   ; Pintar esta
	ld de,0000ch		;91a5   ; Doce bytes por ranura
	pop hl			;91a8
	add hl,de			;91a9
	pop bc			;91aa
	djnz L_91A0		;91ab
pinta_la_figura_de_la_ranura:
	ld a,(hl)			;91ad   ; Esta ocupada?
	and a			;91ae
	ret z			;91af
	inc hl			;91b0
	inc hl			;91b1
	inc hl			;91b2
	inc hl			;91b3
	ld a,(hl)			;91b4   ; El fotograma...
	add a,a			;91b5   ; ...por dos
	ld b,a			;91b6
	dec hl			;91b7
	ld a,(hl)			;91b8   ; Y el lado suma uno
	and a			;91b9
	jr z,L_91BD		;91ba
	inc b			;91bc
L_91BD:
	ld a,b			;91bd
	push hl			;91be
	ld hl,0930dh		;91bf   ; La tabla de figuras
	call lee_la_entrada_de_la_tabla		;91c2   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	pop hl			;91c5
	dec hl			;91c6
	dec hl			;91c7
	ld c,(hl)			;91c8   ; La fila, que es lo que C lleva a 0xE170...
	ld a,(de)			;91c9   ; ...mas el ajuste de la figura...
	inc hl			;91ca
	add a,(hl)			;91cb   ; ...y la columna, que B lleva a 0xE171
	ld b,a			;91cc
	ld (0e170h),bc		;91cd
	inc de			;91d1
	jp pinta_figura_sin_sprites		;91d2

; ----------------------------------------------------------------------
; DATOS valores_del_campo_1: cuatro, indexados por los dos bits bajos de
;   (0xE1A3); 0x9074 los mete en el campo 1 de la ranura del enemigo
;   0x91d5..0x91d9  (4 bytes)
DATA_valores_del_campo_1:
	defb 011h,013h,014h,014h	; 91d5

; ----------------------------------------------------------------------
; DATOS valores_del_campo_4: los otros cuatro, mismo indice, desde 0x9118 del
;   cartucho
;   0x91d9..0x91dd  (4 bytes)
DATA_valores_del_campo_4:
	defb 001h,001h,002h,003h	; 91d9

; ----------------------------------------------------------------------
; DATOS tabla_de_las_rondas_91DD: parte (0x9276-0x9306 del cartucho) de
;   tabla_de_las_rondas: ocho punteros a las ocho tiras de 0x9286 del
;   cartucho; los carga 0x902A del cartucho con (0xE066) (con 138 bytes
;   distintos del cartucho)
;   0x91dd..0x926d  (144 bytes)
DATA_tabla_de_las_rondas_91DD:
	defb 0edh,091h,0fdh,091h,00dh,092h,01dh,092h,02dh,092h,03dh,092h,04dh,092h,05dh,092h	; 91dd  ........-.=.M.].	DISCO: datos distintos del cartucho (datos tabla_de_las_rondas) (desde 0x91DD, 16 bytes)
	defb 06dh,092h,06dh,092h,06dh,092h,07dh,092h,08dh,092h,0adh,092h,07dh,092h,0ddh,092h	; 91ed  m.m.m.}.....}...
	defb 07dh,092h,09dh,092h,09dh,092h,0adh,092h,07dh,092h,0bdh,092h,0cdh,092h,0ddh,092h	; 91fd  }.......}.......
	defb 09dh,092h,0cdh,092h,08dh,092h,0ddh,092h,0adh,092h,06dh,092h,0cdh,092h,0ddh,092h	; 920d  ..........m.....
	defb 0cdh,092h,09dh,092h,0cdh,092h,06dh,092h,0edh,092h,0bdh,092h,07dh,092h,0bdh,092h	; 921d  ......m.....}...
	defb 0ddh,092h,0cdh,092h,09dh,092h,0ddh,092h,0cdh,092h,0edh,092h,0fdh,092h,0edh,092h	; 922d  ................
	defb 0bdh,092h,0ddh,092h,0fdh,092h,0edh,092h,07dh,092h,0cdh,092h,0fdh,092h,0adh,092h	; 923d  ........}.......
	defb 0fdh,092h,0edh,092h,0ddh,092h,0fdh,092h,0bdh,092h,0cdh,092h,0edh,092h,0fdh,092h	; 924d  ................
	defb 0ddh,092h,0fdh,092h,0cdh,092h,09dh,092h,0fdh,092h,0edh,092h,08dh,092h,0edh,092h	; 925d  ................

; ----------------------------------------------------------------------
; DATOS parejas_de_lo_que_sale: diez tiras de ocho parejas (que sale, cuanto
;   se espera); 0x903F del cartucho entra con (0xE10A)
;   0x926d..0x930d  (160 bytes)
DATA_parejas_de_lo_que_sale:
	defb 005h,030h,005h,030h,004h,030h,005h,050h,004h,030h,006h,030h,00ch,030h,005h,090h	; 926d  .0.0.0.P.0.0.0..
	defb 004h,02dh,006h,02dh,005h,02dh,00dh,050h,00eh,02dh,006h,02dh,004h,02dh,004h,090h	; 927d  .-.-.-.P.-.-.-..
	defb 005h,027h,00eh,027h,000h,027h,006h,030h,006h,027h,004h,027h,002h,027h,00dh,090h	; 928d  .'.'.'.0.'.'.'..
	defb 005h,023h,000h,023h,00dh,023h,000h,030h,000h,023h,001h,023h,002h,023h,007h,090h	; 929d  .#.#.#.0.#.#.#..
	defb 006h,020h,004h,020h,00ah,020h,000h,030h,008h,028h,005h,023h,00fh,020h,005h,090h	; 92ad  . . . .0.(.#. ..
	defb 004h,00ah,005h,00ah,006h,020h,00fh,048h,002h,010h,001h,00ah,000h,020h,00bh,090h	; 92bd  ..... .H..... ..
	defb 004h,010h,001h,010h,004h,010h,002h,030h,001h,010h,004h,010h,002h,010h,004h,090h	; 92cd  .......0........
	defb 004h,010h,009h,020h,004h,020h,002h,030h,005h,006h,004h,006h,006h,006h,004h,090h	; 92dd  ... . .0........
	defb 005h,038h,00bh,018h,003h,010h,003h,030h,000h,018h,00eh,040h,000h,018h,00dh,090h	; 92ed  .8.....0...@....
	defb 007h,010h,003h,030h,002h,00ah,004h,00ah,002h,00ah,004h,010h,004h,018h,007h,090h	; 92fd  ...0............

; ----------------------------------------------------------------------
; DATOS tabla_de_figuras_del_enemigo: ocho punteros que 0x91BF carga con
;   2*(campo 4) + (1 si el campo 3 no es cero); la ultima figura sale dos
;   veces (con sus punteros recolocados)
;   0x930d..0x931d  (16 bytes)
DATA_tabla_de_figuras_del_enemigo:
	defb 01dh,093h,025h,093h,02eh,093h,033h,093h,03ah,093h,03fh,093h,046h,093h,046h,093h	; 930d  ..%...3.:.?.F.F.

; ----------------------------------------------------------------------
; DATOS figuras_del_enemigo: siete figuras de casillas, y cierran al byte en
;   0x934B. Delante de cada una hay un byte que NO es del formato: 0x91C9 lo
;   suma a la fila antes de pintar, o sea es un ajuste con signo (0xFF = una
;   fila arriba, 0xFE = dos); 7 figura(s), medidas con tools/formatos.py
;   0x931d..0x934b  (46 bytes)
DATA_figuras_del_enemigo:
	defb 0ffh,002h,003h,010h,011h,000h,0f3h,012h	; 931d  ........
	defb 0feh,002h,003h,000h,089h,088h,08ch,08bh,08ah	; 9325  .........
	defb 0ffh,002h,002h,0f4h,015h	; 932e
	defb 0ffh,002h,002h,08eh,08dh,090h,08fh	; 9333
	defb 0ffh,002h,002h,0f4h,019h	; 933a
	defb 0ffh,002h,002h,092h,091h,094h,093h	; 933f
	defb 0ffh,002h,002h,0f4h,01dh	; 9346

; ----------------------------------------------------------------------
; DATOS guiones_del_decorado: cuatro guiones RLE que 0x5982 del
;   cartucho..0x59A5 del cartucho vuelca en 0x21F0, 0x2480, 0x01F0 y 0x0480:
;   patrones y colores del decorado; 4 guion(es), medidos con
;   tools/formatos.py
;   0x934b..0x942a  (223 bytes)
DATA_guiones_del_decorado:
	defb 082h,03ch,042h,004h,081h,084h,042h,03ch,03ch,07eh,004h,0ffh,08ch,07eh,03ch,000h,067h,06eh,07ch,07ch,06eh,067h,000h,000h,03eh,004h,063h,083h,03eh,000h,001h,005h,003h,083h,001h,000h,0ffh,005h,000h,083h,0ffh,000h,0ffh,005h,0c0h,083h,0ffh,000h,0ffh,005h,0f0h,083h,0ffh,000h,0ffh,005h,0fch,082h,0ffh,000h,007h,0ffh,082h,000h,0ffh,005h,0c0h,083h,0ffh,000h,0ffh,005h,0f0h,083h,0ffh,000h,0ffh,005h,0fch,082h,0ffh,000h,007h,0ffh,081h,000h,000h	; 934b  .<B...B<<~...~<.gn||ng..>.c.>..........................................................
	defb 008h,0f0h,008h,080h,010h,0f6h,011h,0f0h,005h,060h,003h,0f0h,005h,060h,003h,0f0h,005h,060h,003h,0f0h,005h,060h,003h,0f0h,005h,050h,003h,0f0h,005h,050h,003h,0f0h,005h,050h,003h,0f0h,005h,050h,002h,0f0h,000h	; 93a2  .........`...`...`...`...P...P...P...P...
	defb 083h,007h,01fh,03fh,003h,07fh,084h,0ffh,0fch,0f0h,0fch,006h,0ffh,004h,000h,081h,080h,003h,0c0h,090h,0f0h,0e3h,040h,040h,0bch,0fch,0ffh,03fh,0ceh,09ch,000h,000h,0cfh,0cfh,0ffh,0dfh,003h,0c0h,002h,040h,002h,0c0h,003h,000h,084h,001h,007h,01fh,01fh,003h,03fh,097h,01fh,0deh,0efh,0f7h,0fbh,0fch,0ffh,0efh,0ceh,0deh,01dh,0fbh,0f7h,00fh,0ffh,000h,000h,080h,0e0h,0f0h,0f0h,0f8h,0f8h,000h	; 93cb  ...?..................@@...?...........@..........?.........................
	defb 007h,060h,081h,06bh,010h,060h,004h,06bh,004h,0b0h,004h,06bh,004h,0b0h,003h,060h,025h,0b0h,000h	; 9417  .`.k.`.k...k...`%..

; ----------------------------------------------------------------------
; DATOS guiones_de_los_suelos: los dieciseis guiones de las dos tablas de
;   0x592F del cartucho y 0x593F del cartucho: ocho suelos, cada uno en
;   patrones y en color. Emparejados como los ordenan las tablas, los dos de
;   cada pareja vuelcan lo mismo -752, 368, 528, 489, 552, 376, 368 y 240
;   bytes-, y eso es lo que los cierra, no que la cadena termine donde
;   termina; 16 guion(es), medidos con tools/formatos.py
;   0x942a..0xa3f5  (4043 bytes)
DATA_guiones_de_los_suelos:
	defb 005h,000h,093h,001h,003h,007h,007h,00fh,017h,01ah,03fh,03ah,017h,00dh,0c0h,0e0h,070h,0f0h,0f8h,0f8h,070h,0e0h,004h,000h,084h,0c0h,0f0h,0fch,0feh,004h,000h,088h,007h,009h,003h,000h,007h,009h,01eh,07fh,003h,0ffh,08bh,07fh,0f8h,0ffh,0fch,0e3h,06fh,06bh,06fh,06bh,07fh,03fh,003h,0ffh,08fh,0f7h,0ffh,0f7h,0f9h,0f7h,0eeh,0ddh,0dfh,0dfh,0efh,0efh,000h,080h,000h,0c0h,004h,0e0h,081h,03eh,003h,000h,095h,001h,003h,007h,007h,06fh,075h,037h,06dh,0efh,0dbh,0bfh,0b7h,0ffh,0f7h,0ffh,0f7h,0ffh,0efh,0ffh,0dfh,0f3h,004h,0fch,083h,0f8h,0c0h,0b0h,005h,00fh,083h,007h,00fh,03fh,007h,07fh,081h,000h,007h,0ffh,08ah,000h,0f8h,0fch,0fch,0feh,0feh,0ffh,0f0h,03fh,03eh,007h,000h,091h,06fh,06dh,02fh,01bh,07fh,0f7h,0dfh,0ffh,0ffh,0f7h,0ffh,0f7h,0ffh,0efh,0bfh,0ffh,0f3h,005h,0fch,002h,0f8h,088h,0ffh,0f7h,06fh,02fh,00fh,00fh,003h,00fh,006h,0ffh,086h,03fh,0cch,0f0h,0e0h,0c0h,0c0h,003h,080h,095h,000h,007h,00bh,01ah,07ah,0fch,0fdh,0fdh,07bh,0f8h,0fch,003h,0ffh,0ffh,0beh,0ffh,07dh,07fh,03fh,0ffh,0feh,004h,0fdh,084h,0e0h,090h,078h,0feh,003h,0ffh,081h,0feh,004h,000h,0c6h,001h,003h,007h,007h,03bh,007h,017h,077h,0efh,0dfh,0bfh,0bfh,0ffh,07dh,0ffh,0fbh,0ffh,0f7h,0ffh,0efh,0ffh,0ffh,0feh,0feh,0fch,0fch,0c8h,0b0h,000h,000h,007h,00fh,01fh,007h,003h,007h,000h,000h,0c0h,0e0h,0f0h,0f0h,0f8h,0f8h,0e8h,0e4h,0f0h,0fch,060h,06dh,06fh,06dh,04fh,08fh,01fh,07fh,0ffh,0f7h,0ffh,0f7h,010h,00fh,01fh,01fh,03fh,03fh,01eh,0feh,037h,0cfh,005h,0ffh,094h,07fh,0ffh,0efh,0ffh,0efh,0ffh,0fbh,0ffh,0ffh,0f3h,0f0h,0efh,0f7h,0f7h,0ffh,0ffh,0fch,0c0h,000h,080h,004h,0c0h,081h,080h,006h,000h,082h,01fh,07fh,003h,000h,085h,010h,030h,030h,070h,0f8h,004h,000h,091h,0c0h,0fch,0f3h,0efh,000h,003h,007h,008h,007h,03fh,0bfh,07fh,001h,0feh,0ffh,001h,0feh,003h,0ffh,090h,0feh,03fh,0dfh,0ffh,03fh,0c1h,0deh,0dfh,000h,000h,080h,080h,0c0h,0c0h,000h,0e0h,008h,000h,0aah,0feh,07eh,07dh,03dh,00dh,0eeh,0ffh,0ddh,0ffh,0ffh,0f8h,0f0h,0e0h,0f8h,0fch,0f8h,0ffh,0ffh,03fh,01fh,00fh,00fh,007h,007h,0dfh,0efh,0efh,0f7h,0fbh,0fch,0fbh,0f7h,0f8h,0f8h,0fch,0f0h,0c0h,000h,0c0h,080h,005h,00eh,003h,00fh,087h,007h,00fh,03fh,0e8h,0e4h,0f0h,0fch,003h,0ffh,08eh,000h,04fh,08fh,01fh,07fh,0ffh,0feh,080h,000h,0cfh,03fh,0feh,0f8h,0e0h,009h,000h,08ah,0fch,03ch,03ch,07eh,07eh,07fh,0bfh,0beh,0dfh,0efh,005h,000h,097h,042h,0bdh,0c3h,000h,000h,03ch,04eh,00eh,01fh,01fh,00fh,0f7h,0f9h,0feh,0ffh,0ffh,07fh,07fh,0bfh,0ffh,0ffh,07eh,081h,004h,0ffh,005h,000h,083h,077h,0ffh,0bbh,003h,000h,085h,002h,03ah,07eh,0fch,070h,004h,000h,084h,00ch,00fh,007h,003h,005h,000h,083h,074h,0fbh,0fdh,005h,000h,093h,001h,007h,0e0h,007h,00fh,01bh,017h,0ffh,07fh,0bfh,07fh,0c0h,0e0h,0f0h,0f0h,0fch,0feh,0ffh,0ffh,006h,000h,002h,080h,088h,0fdh,07dh,07dh,03eh,03eh,01fh,02fh,023h,005h,0ffh,086h,07fh,0bfh,0cfh,01fh,0efh,0f7h,00bh,0ffh,002h,0feh,081h,080h,003h,0c0h,004h,0e0h,098h,020h,030h,010h,018h,00ch,006h,003h,001h,073h,03ch,01fh,00fh,003h,000h,000h,0c0h,0ffh,0ffh,01fh,0e3h,0fch,0ffh,07fh,01fh,004h,0ffh,090h,03fh,0cfh,0f3h,0fch,040h,040h,080h,080h,0c0h,0c0h,0e0h,0e0h,070h,01ch,007h,001h,004h,000h,098h,007h,000h,000h,0e0h,03eh,003h,000h,000h,0ffh,0ffh,01fh,01fh,00fh,0f3h,00ch,000h,070h,0b0h,0b0h,0d0h,0d0h,0e0h,0f0h,0fch,007h,000h,083h,01fh,000h,000h,003h,001h,003h,000h,081h,007h,003h,01fh,002h,00fh,08ah,007h,003h,000h,0deh,0bdh,0fdh,0fbh,0fbh,0f8h,007h,004h,000h,088h,003h,00fh,01fh,02fh,008h,00fh,007h,003h,004h,000h,088h,077h,0f7h,0fbh,0fdh,07eh,03ch,000h,000h,000h	; 942a  ..........?:....p...p...........................okok.?.....................>.......ou7m........................?...............?>...om/.....................o/.......?............z...{.......}.?.......x...............w.....}..................................`momO...........??..7.....................................00p.............?...........?..?...............~}=..............?............................?........O........?.......<<~~........B....<N..............~......w......:~.p..........t..............................}}>>./#.................... 0......s<.................?...@@......p..........>...........p......................................../.......w...~<...
	defb 008h,050h,004h,0b0h,004h,0b5h,004h,0b0h,004h,0b5h,008h,050h,008h,0b0h,008h,050h,081h,05bh,007h,050h,081h,05bh,013h,050h,003h,0b0h,027h,050h,002h,0f0h,016h,050h,082h,05fh,0f0h,026h,050h,002h,0f0h,006h,050h,082h,05fh,0f0h,010h,050h,081h,05bh,007h,050h,081h,05bh,02fh,050h,004h,0b0h,084h,0b5h,0b9h,0b8h,0b6h,004h,0b0h,004h,0b5h,004h,05bh,004h,050h,004h,05bh,00ah,050h,002h,0f0h,017h,050h,081h,05fh,004h,050h,004h,0f0h,008h,050h,007h,0f0h,036h,050h,083h,090h,080h,060h,005h,05bh,083h,09bh,08bh,06bh,008h,05bh,008h,050h,003h,05bh,00bh,050h,002h,0f0h,002h,05bh,082h,00bh,05bh,004h,050h,002h,05bh,082h,00bh,05bh,00ch,050h,008h,0f0h,010h,050h,004h,0b0h,014h,050h,006h,090h,082h,080h,060h,005h,090h,002h,080h,081h,060h,008h,0f0h,010h,050h,004h,0b0h,004h,050h,004h,0b0h,07ah,050h,002h,0f0h,008h,050h,008h,0f0h,081h,050h,003h,05fh,014h,050h,008h,0f0h,008h,050h,000h	; 96cb  .P.........P...P.[.P.[.P..'P...P._.&P...P._..P.[.P.[/P............[.P.[.P...P._.P...P..6P...`.[...k.[.P.[.P...[..[.P.[..[.P...P...P....`.....`...P...P..zP...P...P._.P...P.
	defb 006h,000h,082h,073h,099h,006h,000h,0ach,080h,0c0h,002h,007h,002h,001h,002h,001h,001h,003h,081h,07eh,0c7h,048h,0b6h,001h,021h,07ch,0c0h,0c0h,080h,0c0h,040h,080h,080h,0c0h,003h,007h,007h,00dh,00eh,00fh,00fh,007h,092h,046h,06dh,0abh,042h,085h,085h,005h,001h,001h,004h,003h,002h,007h,004h,00bh,086h,0ffh,080h,0d3h,093h,000h,040h,004h,060h,082h,0e0h,0f0h,007h,007h,0a3h,00fh,099h,098h,08ch,0cch,0c6h,0ffh,0ffh,07fh,0f0h,0f0h,0f8h,078h,03ch,0fch,0feh,0ffh,006h,006h,002h,002h,001h,001h,000h,001h,099h,098h,08ch,0cch,0c6h,0ffh,0e6h,0cch,000h,002h,004h,006h,083h,007h,002h,000h,004h,001h,002h,003h,081h,00fh,006h,000h,0a4h,003h,03fh,002h,007h,002h,001h,002h,001h,0e0h,0f0h,0c0h,0e0h,01fh,01fh,00fh,00fh,007h,000h,0f0h,0f0h,0f8h,0f8h,0fch,001h,000h,000h,0c0h,0e0h,0e0h,0bch,07eh,0efh,0f7h,078h,001h,001h,004h,003h,002h,007h,08ah,000h,0c5h,012h,054h,097h,0d3h,093h,093h,080h,0c0h,005h,0e0h,081h,0f0h,004h,000h,089h,007h,00fh,001h,000h,003h,007h,007h,00fh,0fch,003h,0ffh,002h,0feh,002h,0fch,002h,003h,002h,007h,093h,000h,0c5h,012h,054h,097h,0d3h,093h,0c8h,080h,0c0h,0e0h,0ech,0eeh,001h,001h,003h,003h,007h,00ch,008h,000h,088h,001h,007h,01fh,07fh,0f8h,003h,01fh,0ffh,003h,080h,092h,0c0h,0bfh,000h,0e3h,0edh,0f2h,0f4h,0f3h,0f9h,0fdh,0bfh,0dfh,05fh,06fh,037h,01bh,00ch,003h,004h,0fch,003h,0ffh,087h,01fh,000h,000h,00ch,007h,003h,001h,006h,000h,08eh,0c0h,078h,07fh,03fh,003h,007h,007h,00dh,00eh,00fh,007h,0ffh,00fh,003h,006h,000h,003h,0ffh,003h,07fh,002h,0bfh,005h,000h,0a3h,003h,00eh,03ch,000h,007h,01fh,07ch,0fbh,0f7h,00eh,01eh,0f8h,0f0h,0f0h,0f4h,0f3h,0f0h,0f8h,003h,08fh,0e0h,0c0h,080h,000h,080h,043h,0f0h,0c0h,0e0h,080h,060h,070h,078h,0feh,0ffh,000h	; 9776  ...s...............~.H..!|....@............Fm.B.................@.`..................x<.....................................?............................~..x..........T....................................T........................................._o7...................x.?.......................<...|..................C....`px...
	defb 007h,060h,081h,067h,008h,060h,003h,0f0h,082h,060h,0f0h,005h,060h,089h,06bh,07bh,0b0h,06bh,06bh,0b0h,060h,060h,0a0h,005h,060h,003h,020h,004h,0f0h,081h,0e0h,004h,02fh,004h,0efh,008h,0d0h,004h,0efh,081h,0e0h,011h,0d0h,002h,0f0h,017h,0d0h,081h,0f0h,006h,0d0h,002h,0fdh,010h,0d0h,00bh,0f0h,087h,060h,0f0h,060h,0f2h,0f2h,0bfh,0bfh,006h,0f0h,005h,0f2h,006h,020h,005h,0f0h,018h,0d0h,008h,0b0h,004h,020h,004h,0f2h,004h,0fdh,011h,0d0h,003h,0fdh,010h,0f0h,003h,0d0h,004h,0fdh,019h,0d0h,010h,0f0h,003h,020h,003h,0f0h,082h,0fdh,0d0h,008h,0f0h,00eh,0d0h,002h,0f0h,006h,0d0h,002h,0fdh,007h,0d2h,081h,0fdh,007h,02fh,081h,020h,003h,0f0h,081h,020h,004h,0f0h,000h	; 98be  .`.g.`...`..`.k{.kk.``..`. ...../.........................`.`......... ....... ................... ..................../. ... ...
	defb 006h,000h,096h,003h,007h,007h,00fh,03fh,00bh,01dh,0dfh,0dfh,0ffh,0e0h,0f0h,0fch,018h,018h,0fbh,0f7h,0f7h,000h,006h,009h,003h,004h,000h,099h,007h,00bh,0ddh,0edh,0edh,0fdh,0fdh,07dh,0ffh,0f7h,0f8h,0fdh,0ddh,0e0h,0fbh,0fbh,0e7h,0cfh,01fh,0fdh,0ddh,03bh,0e7h,0dfh,0e0h,007h,0f0h,085h,03dh,01dh,002h,007h,00fh,003h,01fh,088h,0dbh,0e0h,0fbh,0fbh,0bbh,0c0h,0f7h,0f7h,003h,03fh,08ah,0dfh,0a0h,07fh,0ffh,0ffh,0e0h,0e0h,0c0h,000h,0e0h,003h,0f0h,007h,03fh,091h,07fh,077h,080h,0f7h,0f7h,077h,080h,0f7h,0f7h,0bfh,07fh,0ffh,0ffh,0bfh,07fh,0ffh,0ffh,008h,0f8h,002h,01fh,092h,01dh,00dh,00eh,007h,007h,004h,06ch,083h,0dfh,0beh,031h,08fh,07fh,0ffh,0f0h,0f0h,0e0h,0c0h,003h,080h,0a5h,000h,0ffh,0f7h,0b8h,0ddh,0e5h,0f8h,0feh,0feh,0e7h,0cfh,01fh,0fdh,0f3h,08fh,08fh,0efh,0feh,0feh,0f9h,003h,0b7h,0c0h,0f7h,0f7h,0efh,0efh,0f7h,0f8h,0bfh,07fh,0ffh,0ffh,000h,0c0h,0f0h,0f8h,003h,0ffh,002h,07fh,08ch,03bh,03dh,01dh,00dh,005h,001h,001h,0e7h,07bh,03bh,00bh,003h,003h,001h,084h,000h,0c0h,0f8h,0fdh,003h,0feh,08bh,0ffh,005h,00eh,00eh,0c9h,0f5h,0edh,0edh,0eeh,0ffh,0ffh,003h,07fh,002h,03fh,085h,01fh,00fh,00fh,007h,003h,003h,001h,089h,000h,0ffh,0ffh,0fdh,0fdh,0feh,0ffh,0ffh,0fch,005h,000h,086h,001h,01fh,0ffh,007h,03fh,03fh,003h,01fh,095h,00fh,001h,0ffh,0ffh,0fbh,0fdh,0fdh,0f0h,0efh,0dfh,0ffh,0f7h,0f8h,0ffh,0f9h,03eh,0dfh,0efh,0efh,0f7h,0f7h,005h,0ffh,09dh,067h,05bh,03bh,03bh,0e1h,011h,011h,00ch,0e7h,0cfh,01fh,0bdh,0dbh,007h,0efh,0f7h,0beh,0d1h,0cfh,0d7h,0d7h,0bbh,0fbh,0fch,000h,0c0h,0f0h,0f8h,0f8h,003h,0fch,005h,000h,08bh,0e0h,03ch,01ch,018h,02eh,06eh,077h,0f9h,0feh,0ffh,0ffh,004h,000h,084h,042h,03ch,081h,0ffh,003h,000h,092h,002h,00eh,01eh,03fh,03fh,07fh,0bfh,05fh,067h,0bfh,0cfh,071h,09fh,001h,001h,002h,007h,00fh,003h,01fh,000h	; 993f  .......?...........................}....................=................?..............?..w...w......................l...1.....................................................=......{...........................?.........................??..................>........g[.................................<...nw.......B<........??.._g..q.........
	defb 00bh,060h,002h,0b0h,006h,060h,002h,0b0h,003h,060h,008h,0f0h,030h,060h,003h,06fh,052h,060h,005h,06fh,058h,060h,003h,06fh,059h,060h,002h,06fh,010h,060h,000h	; 9a95  .`...`...`..0`.oR`.oX`.oY`.o.`.
	defb 002h,000h,09eh,002h,004h,006h,033h,06fh,0c6h,007h,005h,0e7h,0f1h,078h,07fh,07dh,078h,00fh,0dfh,0b7h,02fh,07fh,0ffh,07fh,03fh,0c0h,0e0h,070h,0b0h,078h,0feh,0ffh,0ffh,006h,000h,08ah,080h,0c0h,07dh,03ah,03dh,01fh,007h,007h,00fh,00fh,003h,0c0h,081h,080h,004h,0ffh,08ah,0c3h,0bdh,05ah,07eh,05ah,066h,0bdh,0c3h,0e0h,0e0h,006h,0f0h,08bh,007h,009h,00eh,01fh,03fh,03fh,07fh,07fh,0ffh,0ffh,000h,005h,0ffh,083h,0e0h,0c0h,020h,005h,0f0h,004h,07fh,089h,03fh,01fh,00fh,03fh,0ffh,0fch,0e0h,080h,080h,003h,000h,085h,0feh,000h,07fh,01fh,003h,003h,000h,08bh,0e0h,0f8h,0fch,0feh,0feh,01eh,01eh,038h,007h,001h,006h,005h,00fh,084h,0e0h,0c0h,000h,080h,003h,0c0h,085h,000h,007h,007h,003h,001h,004h,000h,090h,0ffh,0feh,0f9h,0fdh,07eh,03eh,01ch,07ch,0fbh,007h,0feh,0f8h,0f0h,070h,070h,0e0h,006h,000h,082h,01fh,07fh,006h,000h,086h,0e0h,0fch,001h,003h,007h,007h,004h,00fh,085h,0fch,0f3h,0efh,0dfh,0dfh,003h,0bfh,091h,007h,00fh,01bh,017h,01bh,01fh,00fh,077h,0f0h,0f8h,074h,0ach,0feh,0eeh,0eeh,0fch,00fh,003h,007h,003h,003h,081h,001h,003h,0bfh,002h,0dfh,09bh,0e7h,0f9h,0feh,0fch,0feh,0ffh,0ffh,07fh,07fh,01fh,080h,0f8h,000h,038h,0f9h,0f9h,0e3h,0f8h,0e0h,000h,080h,0b8h,0f8h,0f8h,0e0h,000h,000h,006h,001h,002h,000h,002h,0feh,08ah,0fdh,0f3h,0ceh,0ceh,0c6h,0e3h,080h,0fch,0f8h,0e0h,024h,000h,002h,00fh,086h,007h,003h,003h,007h,006h,007h,003h,0bfh,002h,0dfh,083h,067h,0b9h,0feh,003h,000h,085h,01ch,01fh,01fh,003h,001h,004h,000h,08ch,0e0h,0ffh,0fdh,0f8h,00fh,01fh,037h,02fh,07fh,000h,080h,0c0h,004h,000h,084h,003h,03fh,03fh,039h,003h,000h,002h,077h,093h,0b4h,07bh,07fh,0c0h,0e0h,070h,0b0h,078h,0f8h,0fch,0feh,078h,07dh,07ah,03dh,01fh,007h,00fh,00fh,004h,000h,006h,080h,094h,000h,080h,0c0h,0c0h,0e0h,0e0h,07dh,03ah,03dh,01fh,007h,007h,001h,03eh,000h,003h,00fh,01fh,03fh,07fh,006h,0ffh,002h,0dfh,084h,0efh,0f3h,007h,0f8h,006h,0ffh,082h,0e0h,0c0h,006h,000h,088h,001h,000h,003h,007h,00fh,00ch,000h,000h,003h,0ffh,082h,0feh,070h,003h,000h,082h,0f8h,0e0h,006h,000h,085h,01fh,007h,003h,001h,001h,019h,000h,08ah,0fch,03ch,03ch,07eh,0ffh,0ffh,0e1h,0deh,0ffh,0ffh,006h,000h,082h,081h,0c3h,005h,000h,083h,087h,0dfh,07fh,006h,0ffh,082h,07fh,03fh,000h	; 9ab4  ......3o.....x.}x.../...?..p.x........}:=..............Z~Zf...........??.......... .....?..?.......................8.........................~>.|.....pp.................................w..t..............................8..............................$...............g...................7/........??9...w..{...p.x...x}z=...............}:=....>....?..............................p.................<<~.....................?.
	defb 008h,060h,00dh,0b0h,003h,06bh,005h,0b0h,00bh,060h,005h,0b0h,003h,060h,004h,0b6h,032h,060h,002h,0f0h,015h,060h,003h,0f0h,01eh,060h,002h,0f0h,005h,060h,003h,0f0h,020h,060h,008h,0b6h,007h,0b0h,081h,0b6h,010h,060h,007h,0b6h,081h,006h,006h,0b6h,002h,060h,008h,0b0h,003h,060h,005h,0f0h,004h,060h,004h,0f0h,02ch,060h,004h,0f0h,008h,060h,015h,0b0h,003h,0b6h,015h,0b0h,003h,060h,005h,0b0h,013h,060h,005h,0b0h,024h,060h,007h,0f0h,028h,060h,008h,0f0h,010h,060h,008h,0b0h,006h,060h,002h,06bh,000h	; 9c59  .`...k...`...`..2`...`...`...`.. `.......`.......`...`...`..,`...`.......`...`..$`..(`...`...`.k.
	defb 006h,000h,086h,0c0h,0f0h,000h,003h,007h,01fh,003h,0c0h,081h,01fh,003h,0ffh,085h,07fh,0bfh,0bfh,0deh,0c1h,006h,0ffh,084h,000h,0ffh,0f8h,0fah,003h,0fbh,090h,003h,0efh,0eeh,007h,000h,000h,001h,003h,003h,007h,007h,0dfh,00fh,077h,0f7h,0f7h,003h,0fbh,002h,0ffh,081h,0f8h,005h,0ffh,088h,0c0h,000h,0d0h,0ech,0f6h,0f6h,0fbh,0fbh,004h,007h,08fh,003h,001h,003h,00fh,0f8h,0ffh,0f8h,0e0h,0e0h,0c0h,0e0h,0e0h,000h,007h,001h,005h,000h,089h,003h,0ffh,0ffh,0feh,07ch,038h,07ch,07fh,007h,007h,000h,085h,0dfh,00fh,037h,077h,077h,003h,0fbh,086h,0c0h,000h,0c0h,0e0h,0f0h,0f0h,003h,0f8h,002h,07fh,092h,03fh,00fh,007h,00fh,03fh,000h,0e7h,09fh,0bfh,0bfh,038h,0bch,0bfh,000h,0f0h,0f0h,0e0h,080h,007h,000h,082h,001h,003h,003h,00fh,089h,01fh,00fh,0e0h,0d0h,0e0h,0f8h,01fh,01ch,01bh,003h,01fh,083h,008h,007h,01fh,005h,03fh,002h,01fh,083h,00fh,0efh,0efh,003h,0f7h,083h,07bh,01bh,003h,003h,00eh,082h,01ch,038h,008h,000h,002h,007h,081h,006h,003h,000h,087h,00fh,07fh,0ffh,0ffh,0f9h,030h,00fh,003h,0c0h,08bh,01fh,0afh,0b0h,0cfh,0f7h,0f7h,0fbh,0fbh,0f3h,0c8h,03fh,003h,080h,002h,0c0h,083h,040h,0c0h,0c0h,003h,000h,097h,001h,003h,003h,007h,007h,0c0h,000h,0c0h,0e0h,0f0h,0f0h,0f8h,0f8h,000h,01fh,00fh,007h,001h,000h,000h,001h,000h,0f8h,003h,0fch,083h,038h,07ch,0fch,005h,000h,082h,0f0h,0f8h,003h,03fh,083h,01fh,00fh,003h,003h,000h,081h,0f8h,003h,0ffh,086h,0fch,0f3h,00eh,01eh,020h,01fh,003h,0c0h,088h,01fh,0afh,0b0h,01fh,00fh,077h,0f7h,0f7h,003h,0fbh,081h,000h,007h,080h,084h,00eh,006h,003h,001h,004h,000h,08bh,0f9h,0f7h,06fh,0efh,0dfh,0dfh,05fh,04fh,0ffh,0ceh,0f6h,003h,0fbh,08ch,0fdh,0f9h,01fh,01fh,00fh,007h,001h,000h,000h,001h,0f1h,0f8h,003h,0fch,083h,038h,07ch,0fch,005h,000h,088h,003h,00eh,0deh,000h,000h,003h,00fh,01fh,003h,000h,082h,01fh,07fh,003h,0ffh,08bh,03fh,007h,000h,06eh,0f6h,0fbh,0fdh,0feh,0feh,0e0h,000h,003h,0ffh,085h,0feh,0e1h,0dfh,0ffh,0ffh,005h,000h,098h,0c0h,0f0h,0f8h,080h,080h,0c0h,0d0h,060h,0f0h,0fbh,0f7h,0f7h,07fh,07fh,03fh,01fh,00fh,001h,000h,01fh,00fh,037h,077h,077h,003h,0fbh,084h,0b0h,060h,0e0h,0e0h,003h,0c0h,085h,080h,0ffh,0ffh,03fh,00fh,00ah,000h,08ah,0feh,03eh,03ch,07eh,0ffh,0ffh,0e1h,0deh,0ffh,0ffh,006h,000h,08ah,081h,0c3h,000h,000h,03ch,04eh,00eh,01fh,01fh,00fh,005h,0ffh,002h,07fh,082h,09fh,000h,000h	; 9cba  ............................................w............................................|8|.......7ww..............?...?.....8...............................?.........{......8..............0..............?.....@...............................8|.......?............... .........w..................o..._O.....................8|....................?..n.........................`......?......7ww....`........?.....><~.............<N............
	defb 00ch,0a0h,003h,09ah,03fh,0a0h,002h,0f0h,006h,0a0h,002h,0f0h,00eh,0a0h,002h,0f0h,01eh,0a0h,002h,0f0h,006h,0a0h,002h,0f0h,008h,0a0h,005h,090h,003h,0a0h,003h,0f0h,003h,09fh,081h,0fah,01ah,0a0h,007h,0f0h,008h,090h,00ah,0a0h,003h,09ah,02ah,0a0h,081h,0f0h,006h,0a0h,009h,0f0h,013h,0a0h,003h,09ah,032h,0a0h,081h,0f0h,006h,0a0h,002h,0f0h,008h,0a0h,008h,0f0h,018h,0a0h,008h,0f0h,005h,090h,023h,0a0h,008h,0f0h,010h,0a0h,004h,090h,00ch,0a0h,081h,000h,000h	; 9e73  ....?.........................................*...........2.................#............
	defb 005h,000h,083h,001h,003h,001h,005h,000h,088h,0c0h,0f4h,0f8h,000h,01ch,006h,007h,00fh,003h,01fh,090h,007h,00fh,007h,01fh,00fh,08fh,0ffh,0ffh,0e0h,0f0h,078h,0b8h,0bch,07eh,0ffh,0ffh,006h,000h,08ah,080h,0c0h,01fh,01fh,00fh,007h,001h,076h,0beh,01eh,005h,0ffh,082h,03fh,0dfh,005h,0ffh,002h,0fbh,002h,0f7h,081h,0c0h,006h,0e0h,081h,0c0h,003h,000h,087h,003h,007h,007h,00fh,00fh,0ffh,07fh,00eh,0ffh,085h,0c0h,080h,0c0h,0e0h,0e0h,003h,0f0h,004h,00fh,094h,007h,003h,007h,01fh,0ffh,0feh,0f8h,0e0h,0c0h,000h,080h,080h,0fdh,003h,01fh,007h,007h,001h,003h,003h,003h,0f0h,089h,0e0h,0c0h,080h,0c0h,0f0h,0c0h,080h,080h,0c0h,004h,0e0h,002h,07fh,08ch,03fh,01fh,027h,078h,079h,0e7h,0feh,081h,0dfh,0efh,0eeh,0f8h,004h,0c0h,081h,080h,005h,000h,002h,01fh,083h,00fh,007h,001h,003h,000h,08bh,0f3h,0fbh,0fdh,0feh,0feh,0efh,0dfh,0ceh,00fh,007h,003h,005h,000h,087h,0ffh,0e0h,0f8h,0fch,01ch,018h,070h,005h,000h,084h,007h,01fh,01fh,01ch,003h,000h,089h,079h,0ffh,0ffh,0feh,07dh,007h,00fh,007h,0dfh,003h,0efh,084h,0f7h,00dh,001h,001h,005h,000h,08ah,0f8h,0f7h,0f7h,0fbh,0fbh,07bh,07ch,03fh,07fh,07fh,006h,0ffh,085h,0fdh,003h,03fh,01fh,007h,003h,000h,088h,0e0h,0c0h,0f0h,0f8h,0f8h,038h,038h,070h,005h,000h,08eh,070h,07ch,01fh,007h,00fh,007h,01fh,00fh,00fh,0ffh,0ffh,01eh,00fh,007h,005h,000h,081h,07eh,003h,0ffh,089h,07fh,01fh,003h,000h,01fh,0e0h,0f0h,0f8h,0feh,007h,0ffh,08eh,0f9h,006h,0c0h,0e0h,0c0h,0e0h,0e0h,0a0h,0a8h,06ch,06fh,043h,01fh,003h,006h,000h,088h,0f0h,0feh,0ffh,07fh,01fh,007h,001h,000h,007h,0ffh,08ch,07fh,03fh,01fh,00fh,007h,003h,000h,001h,001h,0e7h,05fh,0bfh,003h,0ffh,092h,0f9h,007h,01fh,01fh,00fh,007h,001h,000h,001h,007h,0c0h,0e0h,0e0h,0a0h,0a0h,060h,060h,040h,003h,000h,096h,003h,007h,00fh,00fh,01fh,01fh,05fh,0bfh,0bfh,0dfh,0ffh,0ffh,0feh,0f0h,0feh,0ffh,0bfh,0c7h,0fbh,0e7h,00fh,0c0h,006h,080h,084h,000h,01fh,07ch,0f8h,005h,000h,081h,0e0h,01ah,000h,084h,008h,025h,01fh,007h,007h,000h,092h,003h,007h,007h,00fh,007h,01fh,00fh,0efh,0efh,0f7h,00dh,00dh,01dh,07eh,0feh,0ffh,0fch,0f0h,005h,000h,087h,003h,007h,01eh,003h,00fh,03fh,07fh,003h,0ffh,084h,07eh,0ffh,0ffh,0bfh,003h,07fh,084h,0bfh,007h,0c0h,080h,003h,0c0h,083h,0e0h,0f0h,070h,006h,000h,087h,0fch,03ch,03ch,07eh,0ffh,0e1h,0deh,003h,0ffh,006h,000h,082h,081h,0c3h,005h,000h,083h,087h,0dfh,07fh,005h,0ffh,002h,07fh,081h,01fh,000h	; 9ecc  ..............................x..~............v.....?.........................................................................?.'xy..........................................p..........y...}...................{|?.......?..........88p...p|...............~........................loC.................?........_...................``@........._....................|.........%..................~............?....~...............p....<<~.......................
	defb 006h,060h,082h,080h,090h,006h,060h,082h,080h,090h,040h,0b0h,008h,020h,002h,0f0h,006h,020h,002h,0f0h,006h,020h,002h,0f0h,00bh,020h,003h,0f0h,006h,020h,002h,0f0h,005h,020h,003h,0f0h,005h,020h,005h,0f0h,00bh,020h,003h,0f0h,006h,020h,002h,0f0h,008h,020h,010h,0b0h,00ch,020h,004h,0f0h,028h,0b0h,002h,0f0h,013h,020h,003h,0f0h,010h,0b0h,008h,0f0h,008h,020h,081h,0b0h,007h,02bh,006h,0b0h,002h,02bh,008h,0b0h,008h,020h,002h,02fh,006h,020h,002h,0f0h,00ch,020h,002h,0f0h,00eh,0b0h,002h,020h,008h,0b0h,010h,020h,002h,02fh,006h,020h,002h,0f0h,007h,020h,007h,0f0h,008h,020h,010h,000h,020h,0b0h,008h,0f0h,010h,020h,002h,0f0h,002h,020h,00ch,0f0h,010h,020h,008h,0b0h,005h,020h,003h,02bh,000h	; a091  .`....`...@.. ... ... ... ... ... ... ... ... ... ... ..(.... ....... ...+...+... ./. ... ..... ... ./. ... ... .. .... ... ... ... .+.
	defb 08ah,007h,01fh,01fh,005h,005h,00fh,007h,003h,0e0h,0f0h,003h,0f8h,083h,0e6h,0dfh,01fh,004h,000h,085h,010h,060h,0e0h,0e0h,003h,003h,007h,09ch,0cfh,0feh,03ch,000h,0e7h,0f8h,0ffh,0ffh,0f0h,0cfh,03fh,07fh,0c0h,0c0h,0e0h,060h,0e0h,0c0h,080h,0c0h,000h,001h,003h,007h,00fh,01fh,03fh,03ch,004h,0ffh,08ah,0c0h,0e1h,00fh,00fh,0c0h,0c0h,0e0h,0c0h,080h,080h,007h,000h,08eh,001h,007h,01eh,078h,070h,0f0h,0e0h,0c0h,080h,080h,000h,00fh,00fh,003h,006h,000h,087h,080h,0c0h,0e0h,070h,030h,060h,0c0h,004h,0ffh,089h,0c0h,0e1h,01eh,07ch,0c0h,0c0h,0e0h,0c0h,080h,003h,000h,08bh,01ch,00eh,00eh,006h,006h,003h,003h,00eh,078h,070h,070h,003h,030h,083h,060h,0c0h,00fh,003h,007h,081h,003h,003h,000h,085h,00ch,002h,003h,001h,001h,003h,000h,08dh,007h,01fh,01fh,085h,0e5h,0f3h,07ch,03fh,0c0h,0c0h,0e0h,0c0h,080h,009h,000h,08ah,003h,004h,003h,007h,007h,00fh,03fh,0feh,0f0h,000h,004h,0ffh,084h,0e0h,0fbh,03bh,0e6h,004h,000h,091h,03eh,037h,003h,001h,007h,01fh,01fh,005h,005h,0c3h,0fch,0ffh,07fh,01fh,00fh,003h,003h,007h,000h,086h,060h,038h,01ch,00fh,007h,003h,006h,000h,089h,0c0h,0f0h,078h,03eh,01fh,00fh,007h,003h,01fh,003h,03fh,085h,0cfh,0f3h,0fch,0ffh,0f7h,003h,007h,087h,0f0h,0e0h,0c0h,000h,07ch,0f2h,0c0h,005h,000h,082h,003h,001h,006h,000h,003h,0ffh,083h,07fh,01fh,003h,004h,000h,087h,003h,00fh,01fh,03ch,0f0h,000h,01fh,003h,0ffh,081h,080h,003h,000h,002h,0ffh,002h,080h,002h,01fh,082h,03eh,07ch,007h,000h,089h,003h,000h,040h,080h,0e0h,0f0h,0f0h,06eh,01fh,006h,000h,082h,003h,00fh,004h,000h,08fh,003h,01fh,0c0h,0c0h,003h,00fh,01fh,03fh,0bdh,0beh,027h,01eh,0cfh,0f7h,0f9h,003h,080h,08bh,0c0h,0f0h,0cfh,0f7h,0fbh,0fbh,0fdh,0fch,0fch,0f8h,000h,004h,080h,08bh,0c0h,0e0h,0e0h,0c0h,0c0h,0e0h,078h,01ch,002h,080h,0c0h,000h	; a118  .....................`........<.......?....`..........?<...................xp...............p0`.......|................xpp.0.`.......................|?..............?.............>7..................`8.........x>......?.............|.....................<................>|.....@....n................?..'...........................x.....
	defb 003h,080h,005h,0b0h,012h,080h,006h,0b0h,009h,080h,005h,0b0h,005h,080h,005h,0b0h,004h,080h,002h,0b8h,002h,0b0h,005h,080h,003h,0b0h,006h,0f0h,002h,080h,004h,0b0h,002h,0f0h,002h,080h,00bh,0b0h,002h,0f0h,007h,080h,002h,0b8h,002h,0b0h,008h,080h,003h,0b0h,002h,0f0h,003h,080h,003h,0b0h,002h,0f0h,003h,080h,002h,0b0h,006h,080h,008h,0b0h,003h,080h,005h,0b0h,008h,080h,008h,0b0h,002h,080h,006h,0b0h,004h,080h,084h,0b8h,0f0h,080h,080h,008h,0b0h,003h,080h,007h,0b0h,00ch,080h,081h,0f0h,00eh,0b0h,003h,080h,081h,0b0h,008h,080h,003h,0b8h,004h,080h,008h,0b0h,00ch,080h,008h,0b0h,081h,0f0h,003h,080h,008h,0b0h,002h,080h,002h,0b8h,081h,080h,003h,0b0h,018h,080h,006h,0b0h,002h,0fbh,081h,080h,005h,0b0h,002h,08bh,003h,080h,005h,0f8h,005h,080h,003h,08bh,005h,080h,003h,0b0h,081h,080h,005h,0b0h,002h,080h,000h	; a269  ..............................................................................................................................................................
	defb 003h,000h,0afh,001h,007h,00eh,01eh,006h,03eh,07fh,0dfh,077h,077h,0afh,0feh,08eh,000h,000h,080h,0b0h,0b8h,078h,07ch,0f0h,00bh,03dh,07eh,07bh,0fdh,085h,079h,0e4h,004h,020h,000h,001h,082h,086h,0cch,003h,0c8h,03ch,0feh,0feh,07fh,09fh,0e7h,07bh,0deh,0bdh,003h,0fdh,002h,07dh,082h,0fdh,0bbh,003h,0ddh,081h,0feh,003h,0ffh,008h,0fdh,002h,0feh,002h,0fdh,002h,0fbh,002h,0f6h,003h,0fdh,085h,07dh,07ch,078h,07ah,027h,003h,0ffh,08ah,0feh,0f9h,0ffh,0ffh,03fh,0edh,0ddh,03bh,0fbh,0f7h,003h,0ffh,002h,000h,002h,080h,002h,0c0h,08ah,0e0h,0f8h,020h,01ah,005h,00dh,001h,005h,005h,004h,003h,000h,085h,081h,087h,0ceh,0deh,0e6h,008h,004h,092h,0ebh,0edh,0eeh,0f3h,0fch,0f1h,0eeh,0f3h,024h,020h,020h,001h,082h,086h,0cch,003h,004h,006h,003h,002h,085h,003h,001h,001h,0fah,0f9h,003h,0fdh,002h,07dh,086h,0fdh,000h,003h,00fh,01fh,01eh,004h,03eh,002h,02eh,087h,01eh,03eh,03eh,07eh,0feh,0deh,0bdh,003h,0fdh,003h,07dh,08ah,0e0h,03ch,01ch,00ch,01eh,03fh,07fh,07fh,071h,07eh,003h,0bfh,08ah,0cfh,0f0h,07fh,000h,0c3h,03ch,081h,0e7h,0ffh,0ffh,007h,000h,087h,002h,00dh,000h,000h,003h,01fh,07fh,003h,0ffh,088h,07fh,0bfh,05fh,067h,0bfh,04fh,071h,09fh,000h	; a307  ........>..ww........x|..=~{..y.. .......<.....{.....}......................}|xz'.......?................ ..........................$  ..................}........>....>>~......}..<...?..q~........<..................._g.Oq..
	defb 008h,0f1h,008h,0b1h,011h,0f1h,081h,0b1h,06fh,0f1h,002h,081h,05dh,0f1h,000h	; a3e6  ........o...]..

; ----------------------------------------------------------------------
; DATOS guiones_de_los_sprites: los dieciseis guiones RLE del bucle de 0x5ABA
;   del cartucho. La palabra NO es una cola: va DELANTE de cada guion y es su
;   destino en VRAM, que es lo que lee guion_rle (0x4842) antes de entrar en
;   0x4848. Por eso el bloque empieza dos bytes antes de lo que hace pensar la
;   tabla de 0x5B02 del cartucho, que apunta a los datos ya sin cabecera. Los
;   dieciseis destinos embebidos caen entre 0x1800 y 0x1880, todos multiplos
;   de 32: sprites de 16x16
;   0xa3f5..0xa738  (835 bytes)
DATA_guiones_de_los_sprites:
	defb 000h,018h,009h,000h,087h,03fh,0ffh,07fh,0feh,078h,020h,020h,009h,000h,087h,080h,0c0h,060h,020h,020h,000h,000h,000h	; a3f5  .....?...x  .....`  ...
	defb 020h,018h,008h,000h,088h,001h,007h,05ah,05ah,03fh,01eh,00dh,007h,007h,000h,089h,080h,0c0h,0c0h,0e0h,0e0h,0c0h,0c0h,080h,000h,000h	; a40c   ......ZZ?................
	defb 040h,018h,00bh,000h,085h,01ch,072h,0e8h,060h,020h,010h,000h,084h,01ch,0fch,0fch,0e0h,01ch,000h,000h	; a426  @.....r.` ..........
	defb 080h,018h,082h,00ch,01eh,005h,03fh,002h,01fh,08dh,00dh,01eh,027h,05bh,0bbh,0bbh,0bdh,007h,00fh,01fh,0efh,0abh,0c4h,003h,0e0h,002h,0fbh,08ch,007h,0f7h,081h,0f7h,0f7h,060h,0f0h,0fch,0fch,0f8h,0f8h,0f0h,004h,000h,085h,080h,000h,0b0h,0dch,0deh,010h,000h,087h,0f8h,07eh,07eh,0feh,0c7h,070h,07ch,019h,000h,083h,0deh,0bfh,07fh,003h,03fh,083h,006h,007h,003h,00fh,000h,081h,080h,007h,000h,000h	; a43a  ......?.....'[...................`..................~~..p|.......?...........
	defb 080h,018h,082h,00ch,01eh,005h,03fh,002h,01fh,08dh,00dh,01eh,027h,04fh,09fh,09fh,0dfh,007h,00fh,01fh,0efh,0abh,0c4h,003h,0e0h,002h,0fbh,08ch,007h,0f7h,081h,0f7h,0f7h,060h,0f0h,0fch,0fch,0f8h,0f8h,0f0h,004h,000h,085h,080h,000h,0a0h,0d0h,0d0h,012h,000h,087h,0e0h,0feh,07fh,09fh,0feh,070h,078h,007h,000h,089h,00dh,00bh,007h,0ffh,07eh,07ch,078h,0e0h,0f8h,007h,000h,000h	; a487  ......?.....'O...................`......................px.......~|x.....
	defb 020h,018h,008h,000h,086h,001h,007h,05ah,05ah,03fh,01eh,009h,000h,089h,080h,0c0h,0c0h,0e0h,0e0h,0c0h,0c0h,000h,000h,000h	; a4d0   ......ZZ?..............
	defb 040h,018h,084h,0e0h,0f8h,0f8h,038h,01ch,000h,000h	; a4e8  @.....8...
	defb 060h,018h,00eh,000h,086h,001h,000h,001h,003h,007h,00fh,004h,00bh,003h,007h,085h,01fh,03ch,0e3h,09fh,00fh,007h,0ffh,08ah,0fch,0fbh,0ffh,0feh,0fdh,0fdh,078h,07eh,07eh,0f0h,005h,0ffh,091h,09fh,000h,080h,000h,080h,060h,070h,0b0h,0b8h,0b8h,007h,01fh,07fh,0ffh,0e7h,0e3h,070h,009h,000h,085h,0f8h,0fch,0f8h,0f0h,0c0h,00bh,000h,081h,03ch,003h,0fch,083h,030h,078h,07eh,019h,000h,000h	; a4f2  `................<............x~~.........`p.........p...........<...0x~...
	defb 020h,018h,009h,000h,087h,001h,007h,05ah,05ah,03fh,00eh,001h,007h,000h,089h,006h,08ch,0cch,0c6h,0eeh,0eeh,0c6h,0c0h,080h,000h	; a53d   ......ZZ?...............
	defb 060h,018h,083h,000h,030h,07eh,003h,0ffh,09dh,0feh,0ffh,0ffh,078h,070h,070h,030h,058h,087h,0afh,018h,01fh,01fh,0e6h,0f9h,0e7h,0dfh,03fh,0bfh,0bfh,07fh,03fh,03fh,03ch,0f8h,0f0h,001h,00fh,03fh,003h,0ffh,002h,0dfh,084h,0ech,0f0h,0e0h,080h,004h,000h,087h,0c7h,0dfh,0dch,0e0h,0f0h,0f0h,0c0h,009h,000h,083h,0dfh,01fh,01fh,004h,03fh,002h,07fh,08dh,018h,01ch,01ch,018h,030h,000h,000h,0e0h,0e0h,0c0h,0c0h,080h,080h,00ah,000h,000h	; a556  `...0~......xpp0X.........?...??<....?..........................?.......0...........
	defb 040h,018h,084h,038h,06ch,0f4h,0f0h,01dh,000h,0a8h,007h,01fh,07fh,0ffh,01fh,00fh,00fh,01eh,099h,070h,000h,000h,001h,002h,004h,000h,080h,0f0h,0f9h,0f6h,0fdh,0ffh,0feh,07dh,0fdh,0fdh,0fbh,0f7h,08fh,07fh,03fh,0c0h,0f8h,0f0h,060h,080h,040h,000h,0e0h,0feh,004h,0ffh,002h,0feh,081h,003h,009h,000h,090h,080h,0e0h,0f8h,03ch,0feh,0ffh,0ffh,0fbh,007h,00fh,00fh,01fh,03fh,006h,00fh,00fh,007h,000h,089h,0d8h,0f0h,0f0h,0e0h,0c0h,080h,000h,000h,0c0h,007h,000h,084h,01fh,007h,003h,001h,00ch,000h,085h,0c0h,0bch,03eh,04fh,087h,00bh,000h,000h	; a5aa  @..8l..............p.............}......?...`.@...............<........?...........................>O....
	defb 040h,018h,00bh,000h,085h,0e0h,0f8h,0ech,00eh,03eh,010h,000h,002h,0e0h,081h,0c0h,01dh,000h,084h,00fh,03fh,07fh,0c7h,003h,083h,0a3h,0c7h,07fh,018h,017h,037h,067h,032h,01ch,000h,000h,080h,0c0h,0e0h,0f1h,0feh,0edh,0c1h,03eh,0ffh,0ffh,09fh,07fh,0ffh,0ffh,080h,03fh,03fh,07fh,0ffh,0ffh,0feh,0b8h,008h,0f0h,07ch,004h,0beh,082h,07ch,0f8h,003h,0f0h,082h,0e0h,080h,00bh,000h,081h,0f7h,01fh,000h,000h	; a613  @........>..........?.........7g2..........>.......??.......|...|.............
	defb 040h,018h,084h,01ch,0fch,0fch,0e0h,00ch,000h,083h,070h,07ch,01ch,00eh,000h,084h,040h,0e0h,0f0h,0f8h,003h,0ffh,0a0h,07fh,01fh,06fh,0d0h,0bbh,0bbh,0bch,03fh,01fh,01fh,03fh,076h,060h,081h,081h,08eh,0aeh,0adh,0b5h,070h,0efh,00fh,0fah,0fch,000h,0c0h,0f0h,0f8h,0c0h,000h,060h,0fch,003h,0ffh,084h,03fh,0dfh,03fh,007h,009h,000h,08ch,080h,0e0h,0f8h,0f6h,0ffh,0cfh,0ceh,09ch,03fh,01fh,00fh,003h,00ch,000h,084h,0feh,0fch,0f8h,0e0h,00ch,000h,000h	; a661  @.........p|....@........o....?..?v`......p..........`....?.?............?.............
	defb 000h,018h,083h,080h,0d8h,078h,01dh,000h,083h,001h,01bh,01eh,01dh,000h,000h	; a6b8  .....x.........
	defb 040h,018h,088h,01fh,007h,003h,00fh,00fh,01fh,01ch,01bh,005h,01fh,002h,0efh,08bh,0f3h,080h,080h,000h,0e0h,0c0h,0c0h,040h,080h,0e0h,0f0h,006h,0ffh,002h,007h,088h,003h,01fh,00fh,00fh,008h,007h,01fh,03fh,006h,0ffh,088h,0e0h,080h,000h,0c0h,0c0h,0e0h,0e0h,060h,005h,0e0h,002h,0dch,081h,03ch,000h	; a6c7  @......................@...............?..........`.....<.
	defb 040h,018h,088h,001h,000h,000h,003h,003h,007h,00ch,00bh,005h,01fh,002h,0efh,08bh,0f3h,0e0h,078h,078h,0e0h,0f8h,0f8h,070h,0a0h,0c0h,0f0h,006h,0ffh,08ah,01eh,078h,078h,01fh,07fh,07fh,038h,017h,00fh,03fh,006h,0ffh,005h,000h,083h,080h,0c0h,040h,005h,0e0h,002h,0dch,081h,03ch,000h	; a701  @.................xx...p.......xx...8..?.......@.....<.

; ----------------------------------------------------------------------
; DATOS guion_de_sprites_suelto: el unico que 0x5AE1 del cartucho carga a
;   mano, sin pasar por tabla; 288 bytes de VRAM, o sea nueve sprites
;   0xa738..0xa7e5  (173 bytes)
DATA_guion_de_sprites_suelto:
	defb 020h,01eh,003h,000h,08ah,004h,016h,00fh,00fh,03fh,00fh,01fh,02fh,00ah,002h,006h,000h,089h,080h,0b0h,0e0h,0c0h,0f8h,0e0h,0e0h,0d0h,080h,004h,000h,081h,091h,005h,0aah,081h,091h,00ah,000h,005h,080h,00ah,000h,087h,0c4h,02ah,02ah,0cah,02ah,02ah,0c4h,009h,000h,081h,040h,005h,0a0h,081h,040h,009h,000h,087h,0e4h,08ah,08ah,0cah,02ah,02ah,0c4h,009h,000h,081h,040h,005h,0a0h,081h,040h,00ch,000h,089h,008h,004h,000h,000h,018h,000h,000h,004h,008h,006h,000h,08bh,080h,088h,010h,000h,000h,00ch,000h,000h,010h,088h,080h,003h,000h,089h,008h,018h,03fh,07fh,0ffh,07fh,03fh,018h,008h,009h,000h,005h,0fch,00ah,000h,09eh,008h,000h,008h,0c4h,068h,030h,01fh,039h,044h,03fh,024h,01fh,00fh,003h,000h,000h,088h,000h,088h,044h,088h,000h,0f0h,0ech,002h,0fch,094h,0f8h,0f0h,0c0h,005h,000h,088h,003h,004h,007h,005h,005h,007h,005h,003h,008h,000h,082h,0c0h,020h,005h,0e0h,081h,0c0h,004h,000h,000h	; a738   ........?../..............................**.**....@...@.......**....@...@...............................?...?.............h0.9D?$........D......................... .......

; ----------------------------------------------------------------------
; DATOS guiones_del_pozo_de_sprites: los siete de la tabla de 0x5AF2 del
;   cartucho, estos con la direccion de VRAM metida en el propio guion; los
;   siete van a 0x1F80, el final del pozo
;   0xa7e5..0xa962  (381 bytes)
DATA_guiones_del_pozo_de_sprites:
	defb 080h,01fh,007h,000h,081h,001h,00bh,000h,085h,00ch,01eh,033h,07dh,0ffh,010h,000h,081h,001h,00fh,000h,085h,0ffh,07dh,033h,01eh,00ch,00ah,000h,089h,001h,0ffh,0bfh,0ffh,0bfh,07fh,05fh,035h,00fh,007h,000h,002h,080h,007h,000h,089h,00fh,035h,05fh,07fh,0bfh,0ffh,0bfh,0ffh,001h,00eh,000h,002h,080h,007h,000h,000h	; a7e5  ...........3}.........}3..........._5.........5_.............
	defb 080h,01fh,007h,000h,082h,003h,00fh,00ch,000h,086h,018h,010h,0ffh,0feh,010h,018h,00ah,000h,086h,018h,008h,0ffh,07fh,008h,018h,00ch,000h,082h,0c0h,0f0h,007h,000h,000h	; a822  .................................
	defb 080h,01fh,082h,000h,003h,003h,000h,082h,01fh,007h,009h,000h,08bh,008h,000h,076h,0ffh,07fh,0feh,0ffh,0ffh,06eh,010h,0c0h,005h,000h,08bh,010h,000h,03eh,0ffh,0feh,07fh,0ffh,0ffh,076h,008h,003h,006h,000h,081h,0c0h,003h,000h,082h,0f8h,0e0h,009h,000h,000h	; a843  ...............v.....n.......>.....v..............
	defb 080h,01fh,015h,000h,086h,030h,00ch,007h,00eh,01ch,030h,009h,000h,084h,007h,01fh,078h,0c0h,00dh,000h,083h,0c0h,0f0h,018h,00dh,000h,086h,00ch,030h,0e0h,070h,038h,00ch,01dh,000h,084h,0c0h,078h,01fh,007h,00ch,000h,083h,018h,0f0h,0c0h,005h,000h,000h	; a875  .....0....0.....x...........0.p8.....x...........
	defb 080h,01fh,0c0h,001h,001h,004h,000h,001h,001h,001h,000h,003h,007h,00fh,00fh,00fh,00fh,007h,003h,010h,020h,008h,0d0h,080h,000h,000h,080h,0c0h,0e0h,0b0h,0d0h,0d0h,0f0h,0a0h,0c0h,000h,01dh,039h,00fh,03fh,0ffh,07dh,0fbh,0f3h,07bh,03dh,07fh,03fh,03dh,01dh,006h,0c0h,0e0h,0cch,0eeh,0ffh,0feh,0ffh,0f7h,0fah,0f8h,0b1h,0c6h,0ffh,0ffh,0ech,060h,000h	; a8a6  .................... ................9.?.}..{=.?=.................`.
	defb 080h,01fh,092h,000h,001h,001h,003h,002h,006h,006h,00fh,00fh,001h,001h,001h,003h,002h,006h,004h,080h,080h,005h,000h,084h,0c0h,0c0h,080h,080h,005h,000h,002h,001h,005h,000h,002h,003h,002h,001h,006h,000h,08fh,080h,080h,0c0h,040h,060h,060h,0f0h,0f0h,080h,080h,080h,0c0h,040h,060h,020h,000h	; a8ea  ............................................@``......@` .
	defb 080h,01fh,08eh,000h,000h,002h,002h,003h,005h,005h,006h,003h,004h,000h,002h,001h,001h,004h,000h,002h,020h,08ah,0e0h,0d0h,0d0h,0b0h,0e0h,090h,000h,020h,0c0h,0c0h,004h,000h,002h,002h,089h,003h,005h,005h,006h,003h,000h,002h,001h,001h,005h,000h,002h,020h,089h,0e0h,0d0h,0d0h,0b0h,0e0h,080h,020h,0c0h,0c0h,003h,000h,000h	; a923  .................... ........ ................... ....... .....

; ----------------------------------------------------------------------
; DATOS guiones_de_las_bandas: los veinticuatro guiones de las seis tablas de
;   0x594F del cartucho a 0x597E del cartucho: tres bandas x cuatro escenarios
;   x (patrones y color). Las doce parejas vuelcan lo mismo las doce: 112,
;   128, 304, 88, 672, 672, 712, 456, 32, 40, 56 y 16 bytes; 24 guion(es),
;   medidos con tools/formatos.py
;   0xa962..0xb780  (3614 bytes)
DATA_guiones_de_las_bandas:
	defb 01ch,0ffh,081h,038h,003h,000h,005h,0ffh,083h,01fh,003h,001h,004h,0ffh,081h,0feh,003h,0fch,00dh,0ffh,093h,0fch,0f8h,0f0h,0feh,0f8h,0f8h,0feh,0feh,0f8h,0f8h,0feh,0feh,0f8h,0f8h,0feh,0feh,0e0h,0e0h,0feh,005h,0ffh,083h,0feh,0fch,0fch,006h,0ffh,082h,0fch,0e0h,003h,0ffh,088h,0feh,0f0h,080h,000h,000h,0ffh,0f8h,0c0h,005h,000h,000h	; a962  ...8.............................................................
	defb 002h,090h,081h,080h,003h,090h,088h,080h,090h,090h,080h,090h,080h,080h,090h,00ah,080h,083h,090h,080h,090h,005h,080h,08eh,090h,080h,090h,080h,080h,090h,080h,080h,090h,080h,090h,080h,080h,090h,00ah,080h,086h,090h,080h,090h,080h,080h,090h,032h,080h,000h	; a9a3  ...............................................2..
	defb 009h,0ffh,085h,0feh,0fdh,0f3h,007h,01fh,005h,0ffh,083h,078h,001h,01fh,003h,0ffh,002h,0fch,086h,0f8h,0f0h,0e0h,000h,000h,0ffh,003h,07fh,086h,03fh,07fh,07eh,07eh,0f8h,0e0h,006h,000h,004h,0ffh,087h,0f8h,081h,08fh,01fh,07eh,07eh,03ch,003h,01ch,002h,000h,084h,0ffh,0c7h,0bfh,07fh,00dh,0ffh,081h,0feh,004h,0fah,082h,07ah,072h,00bh,0bbh,083h,09fh,0d7h,0c7h,012h,0cfh,088h,0efh,0e8h,0ceh,0dch,0e0h,0d8h,038h,003h,000h	; a9d5  ...........x................?.~~...........~~<................zr...............8..
	defb 014h,060h,004h,080h,008h,068h,005h,060h,00bh,068h,008h,081h,008h,068h,008h,080h,037h,060h,081h,080h,000h	; aa27  .`...h.`.h...h..7`...
	defb 089h,0ffh,000h,000h,0ffh,000h,000h,0ffh,000h,0ffh,00fh,000h,093h,0ffh,000h,000h,0ffh,000h,0f0h,000h,000h,0ffh,000h,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,003h,00dh,000h,08bh,0ffh,000h,0ffh,0ffh,03fh,00fh,007h,003h,0ffh,000h,0ffh,003h,0f7h,084h,0e3h,0c1h,0ffh,000h,007h,0ffh,002h,000h,085h,0ffh,000h,0ffh,000h,0c0h,000h	; aa3c  .......................................?........................
	defb 058h,041h,000h	; aa7c
	defb 008h,0fbh,002h,0ffh,006h,000h,002h,0ffh,002h,000h,0a4h,0feh,0f8h,0e0h,000h,0ffh,0e3h,0c1h,08eh,01bh,035h,06eh,0dfh,0ffh,0fch,0f3h,0cfh,01fh,038h,027h,05fh,0ffh,03fh,0cfh,0f3h,0f9h,01dh,0e6h,0f9h,0ffh,0dfh,08fh,077h,0dbh,0adh,076h,0fbh,007h,0ffh,08ch,01fh,001h,000h,003h,00bh,00bh,000h,01bh,01bh,000h,000h,03fh,005h,020h,002h,000h,081h,0ffh,008h,000h,08ah,001h,007h,00ch,01bh,037h,007h,01ch,073h,0cfh,03fh,003h,0ffh,0a2h,0b8h,070h,0e0h,0c0h,080h,081h,003h,002h,0bfh,070h,067h,01fh,02eh,063h,07dh,062h,0fdh,0feh,07fh,07fh,03fh,0bfh,0dfh,05fh,000h,000h,07fh,080h,0e0h,030h,0d8h,0ech,01bh,000h,003h,03bh,090h,000h,03bh,03bh,000h,000h,001h,003h,007h,006h,00dh,00dh,06fh,0dfh,0bfh,07fh,07fh,003h,0ffh,002h,002h,081h,003h,003h,001h,08dh,080h,000h,07eh,07eh,03dh,0b8h,0bbh,09ch,0cfh,033h,05fh,05fh,0dfh,003h,0bfh,082h,07fh,0ffh,008h,020h,006h,07eh,003h,000h,087h,004h,026h,070h,07eh,07eh,000h,000h,003h,070h,003h,078h,002h,000h,088h,006h,000h,022h,042h,070h,07eh,000h,000h,003h,07eh,08ah,07ah,078h,07ch,000h,000h,07ah,07ah,07ch,070h,070h,003h,000h,003h,07eh,082h,070h,040h,003h,000h,002h,00eh,004h,006h,002h,000h,003h,07eh,08bh,070h,000h,00eh,000h,000h,040h,078h,060h,000h,01ch,07eh,003h,000h,08fh,040h,000h,060h,006h,070h,000h,000h,008h,000h,002h,006h,01eh,01eh,000h,000h,006h,056h,002h,000h,003h,056h,085h,000h,056h,056h,000h,000h,000h	; aa7f  ....................5n......8'_.?.........w..v...............?. ...........7..s.?....p.......pg..c}b....?.._.....0..................o...............~~=....3__....... .~....&p~~...p.x....."Bp~...~.zx|..zz|pp...~.p@.........~.p....@x`..~...@.`.p...........V...V..VV...
	defb 008h,06bh,00ch,0d5h,004h,050h,002h,0d0h,006h,050h,002h,0d0h,005h,040h,083h,050h,0d0h,0d0h,006h,050h,002h,0d0h,006h,050h,002h,0d0h,006h,050h,008h,0f0h,029h,050h,002h,040h,015h,050h,008h,0f0h,018h,050h,081h,040h,006h,050h,081h,040h,010h,050h,060h,0f0h,010h,0b0h,000h	; ab89  .k...P...P...@.P...P...P...P..)P.@.P...P.@.P.@.P`....
	defb 005h,000h,088h,0c0h,087h,03eh,008h,004h,004h,002h,002h,01bh,000h,08dh,07fh,03fh,0bfh,05fh,06fh,02fh,027h,026h,0e0h,0e0h,0c0h,0c0h,080h,003h,000h,002h,007h,088h,013h,01bh,009h,00ch,006h,006h,0f8h,0f8h,003h,0f0h,08fh,070h,060h,020h,01fh,05fh,05fh,02fh,02fh,02eh,02eh,024h,0ffh,0dfh,08fh,02fh,003h,017h,087h,01bh,0ffh,0f8h,0f0h,0c0h,0c0h,080h,00ah,000h,090h,0ffh,0feh,0fch,0f8h,0f8h,070h,070h,020h,0ffh,09fh,00fh,007h,007h,003h,001h,000h,006h,0ffh,082h,0f1h,0e0h,007h,0ffh,081h,0e0h,008h,0ffh,003h,000h,08dh,037h,03ch,008h,09fh,09eh,018h,03ch,00fh,0e0h,071h,0e7h,078h,00fh,003h,004h,002h,006h,003h,002h,08eh,07fh,03fh,019h,092h,044h,060h,020h,020h,01fh,0f8h,0f0h,0c0h,000h,020h,00ah,000h,090h,0cfh,05ch,0a4h,0aeh,079h,0eah,0eeh,0dah,003h,060h,0fch,087h,03ch,0c7h,075h,0eeh,00eh,000h,00ah,0ffh,088h,01fh,0c3h,0cfh,0f8h,0c3h,087h,0ceh,07fh,008h,000h,096h,02ch,08eh,029h,0dbh,08dh,037h,041h,05ah,01ah,0f7h,0dch,099h,0cdh,0feh,039h,099h,0ffh,08bh,0f7h,0e3h,0c0h,080h,00ah,000h,08ch,0cfh,08fh,007h,0fdh,0fbh,0f7h,0efh,0dfh,0e3h,0c3h,0c0h,080h,004h,000h,002h,0ffh,082h,07fh,01eh,004h,000h,083h,0ffh,0fch,0f0h,005h,000h,002h,01fh,082h,00fh,007h,004h,000h,082h,0feh,07ch,006h,000h,098h,080h,001h,0ffh,09bh,0ffh,0f7h,0ffh,0ffh,058h,0e6h,0fch,0a9h,04ch,0fbh,02ch,03fh,0f0h,0e0h,0c1h,01ch,027h,00fh,02fh,05fh,009h,0ffh,08ch,010h,0afh,0dfh,0ffh,080h,0ffh,02fh,0ffh,03fh,087h,0e0h,0f8h,005h,0ffh,08bh,0feh,000h,000h,0fbh,0f7h,004h,0bfh,07fh,0ffh,000h,000h,004h,0ffh,08ch,0fch,0e1h,007h,01fh,0ffh,0f0h,0feh,060h,0f8h,0e0h,0bfh,046h,003h,0dfh,002h,0ffh,081h,0f8h,003h,0ffh,082h,000h,0ffh,003h,0f8h,085h,0f9h,0f0h,0e0h,0c0h,080h,005h,0ffh,003h,000h,098h,053h,09ah,0efh,0feh,0a4h,081h,030h,0fch,054h,0a6h,06ah,01fh,0cfh,0cfh,027h,003h,01fh,0c1h,0f0h,0f8h,08dh,035h,075h,06bh,004h,0ffh,0f8h,07fh,000h,07fh,000h,03fh,0f8h,000h,000h,07fh,000h,07fh,000h,0f8h,0ddh,0d9h,0c7h,0b0h,020h,0b0h,010h,07eh,03ch,0b0h,040h,061h,01eh,07fh,000h,020h,020h,040h,080h,004h,050h,009h,0bah,000h,000h,001h,00ah,014h,080h,020h,080h,000h,007h,03eh,01fh,0feh,000h,0feh,000h,088h,043h,024h,008h,004h,001h,000h,000h,07ch,0d9h,0e6h,0f0h,0f8h,003h,0feh,001h,0a6h,035h,0ffh,07fh,0e0h,00fh,084h,040h,000h,008h,02ch,016h,000h,01ch,004h,00ch,000h,000h,03ah,0cch,0a3h,00ah,0c4h,000h,030h,032h,030h,055h,058h,050h,090h,0a8h,000h,000h,0e0h,09eh,054h,049h,003h,000h,006h,006h,007h,006h,004h,004h,006h,002h,000h,000h,063h,09ch,004h,005h,002h,000h,08eh,0a0h,046h,018h,020h,000h,040h,000h,000h,038h,056h,08ah,057h,003h,006h,004h,000h,085h,008h,000h,0a4h,051h,000h,003h,008h,0ach,000h,01ch,00ch,00ch,068h,058h,048h,02ch,024h,004h,006h,003h,007h,005h,001h,002h,002h,006h,006h,004h,005h,006h,006h,002h,0cfh,003h,005h,004h,0f8h,022h,026h,038h,0b0h,030h,0b0h,030h,0ffh,0f8h,0c1h,0e0h,07fh,0ffh,07fh,0ffh,006h,000h,086h,0f0h,0ffh,0f8h,0f0h,0e0h,0c0h,004h,000h,000h	; abbe  .....>.........?._o/'&.....................p` .__//..$.../..................pp ......................7<....<..q.x.........?..D`  ..... ....\..y....`..<.u.................,.)..7AZ......9..............................................|...........X...L.,?....'./_........./.?...........................`...F........................S.....0.T.j...'......5uk.......?............ ..~<.@a...  @..P........ ...>......C$.....|........5.....@..,.......:.....020UXP......TI............c.......F. .@..8V.W........Q........hXH,$...................."&8.0.0....................
	defb 007h,0b0h,081h,030h,021h,080h,08ah,060h,080h,060h,060h,080h,060h,060h,080h,060h,080h,005h,060h,083h,080h,060h,080h,005h,060h,09dh,080h,060h,080h,060h,060h,080h,060h,060h,080h,060h,080h,060h,060h,080h,060h,060h,080h,060h,080h,060h,060h,080h,060h,060h,080h,060h,080h,060h,060h,00ch,080h,0a7h,060h,080h,060h,060h,080h,060h,060h,080h,060h,080h,060h,060h,080h,060h,060h,080h,060h,080h,060h,060h,080h,060h,060h,080h,060h,080h,060h,060h,080h,060h,06ah,080h,060h,080h,060h,060h,080h,060h,060h,003h,000h,08dh,0b0h,030h,050h,0b0h,03bh,0b0h,0b0h,030h,0b0h,030h,0b0h,030h,030h,005h,060h,005h,090h,081h,0a0h,005h,090h,081h,06ah,00fh,090h,088h,0b0h,020h,0a0h,0cbh,0cbh,0cah,084h,0c4h,003h,0b0h,085h,03bh,030h,030h,02bh,02bh,018h,040h,087h,080h,030h,0c8h,0c0h,0b0h,0c0h,0c8h,009h,0c0h,08fh,0c5h,039h,023h,0a8h,059h,0cah,035h,0a5h,0c5h,050h,05bh,05ch,058h,050h,0c0h,003h,05bh,002h,056h,00ch,0c5h,003h,045h,005h,050h,028h,045h,008h,059h,087h,080h,090h,020h,018h,029h,028h,0a8h,012h,050h,087h,0c5h,058h,058h,050h,0c4h,050h,058h,005h,050h,002h,040h,006h,050h,002h,040h,081h,045h,005h,050h,002h,040h,007h,050h,08ah,0a5h,025h,0a5h,035h,025h,050h,035h,025h,0c0h,050h,008h,054h,081h,059h,00bh,050h,004h,090h,098h,025h,028h,020h,080h,0a2h,080h,080h,020h,0a5h,08ah,028h,050h,020h,0a0h,020h,0a0h,030h,080h,020h,050h,0a8h,028h,035h,0a8h,004h,050h,096h,090h,000h,0e0h,000h,035h,0c5h,055h,055h,090h,000h,0e0h,000h,0c5h,026h,0c6h,056h,069h,060h,06eh,060h,059h,050h,004h,090h,002h,0e0h,083h,060h,090h,060h,00dh,090h,003h,025h,085h,0c5h,090h,000h,0e0h,000h,008h,060h,08dh,0a5h,020h,0a0h,050h,096h,060h,0e0h,060h,0a3h,089h,090h,050h,039h,00bh,0e0h,003h,030h,002h,020h,003h,0c0h,084h,060h,030h,060h,0c0h,004h,060h,003h,020h,082h,0c0h,020h,003h,0c0h,018h,060h,004h,030h,081h,020h,003h,0c0h,008h,080h,008h,0e0h,018h,060h,088h,025h,063h,062h,065h,069h,060h,06eh,060h,003h,053h,085h,052h,090h,000h,0e0h,000h,007h,0a5h,084h,020h,080h,060h,080h,005h,060h,000h	; adee  ...0!..`.``.``.`..`..`..`..`.``.``.`.``.``.`.``.``.`.``...`.``.``.`.``.``.`.``.``.`.``.`j.`.``.``....0P....0.0.00.`.......j.... ..........00++.@..0.........9#.Y.5..P[\XP..[.V...E.P(E.Y... .)(..P..XXP.PX.P.@.P.@.E.P.@.P..%.5%P5%.P.T.Y.P...%( .... ..(P . .0. P.(5..P.....5.UU.....&.Vi`n`YP.....`.`...%.......`.. .P.`.`...P9...0. ...`0`..`. .. ...`.0. .......`.%cbei`n`.S.R....... .`..`.
	defb 093h,0f7h,017h,073h,033h,007h,01bh,01ch,0c0h,0ffh,0fch,0fch,0f8h,0f0h,0e0h,000h,000h,07eh,07eh,03ch,003h,038h,00ah,000h,004h,0ffh,084h,0f8h,081h,08fh,01fh,007h,0ffh,081h,0fch,00dh,0ffh,088h,0e7h,003h,003h,0ffh,0ffh,0e0h,007h,07fh,009h,0ffh,082h,0e0h,000h,003h,0ffh,083h,078h,001h,01fh,00eh,0ffh,082h,0f8h,0c0h,00ah,000h,003h,0c7h,003h,0cfh,002h,0dfh,002h,0ffh,0bbh,0fdh,0e3h,0c1h,081h,001h,000h,0e0h,0e1h,0c3h,0cfh,0dfh,0feh,0d8h,0d0h,0ffh,0ffh,0fch,0bch,09ch,01ah,018h,009h,0c0h,080h,003h,03fh,0ffh,0ffh,0fch,0f1h,003h,001h,060h,087h,037h,0e7h,0dfh,09fh,03fh,07ch,078h,0e0h,0e1h,0e0h,0c1h,083h,0c0h,007h,06fh,0f9h,0d9h,098h,010h,010h,000h,00dh,053h,0f0h,080h,004h,000h,086h,0c0h,0ech,01ah,011h,001h,001h,009h,000h,08bh,00fh,010h,06fh,01fh,07fh,0bfh,0ffh,0ffh,09ch,01ch,03eh,003h,07fh,002h,0ffh,09bh,038h,030h,0c1h,0c3h,083h,097h,016h,035h,0c3h,0c7h,0bfh,07fh,07fh,0fdh,0ffh,0ffh,0f8h,0f0h,0c1h,0c3h,087h,097h,017h,037h,0ffh,0feh,0f8h,003h,0e0h,08bh,0c0h,0c2h,003h,006h,038h,098h,0b0h,0c0h,080h,0c0h,020h,003h,040h,085h,060h,0a0h,000h,000h,0fch,003h,0f8h,002h,0f0h,092h,0e0h,0c0h,0c2h,0c2h,082h,086h,085h,005h,00dh,00bh,0f6h,0f4h,0f5h,0e5h,0e5h,0e3h,083h,007h,006h,0ffh,089h,0c7h,083h,0ffh,0ffh,03fh,04fh,047h,090h,0d0h,009h,0c4h,0a4h,049h,05bh,05bh,05fh,00fh,00bh,02bh,02bh,0f6h,0eeh,0edh,0f1h,0f0h,0f9h,0f8h,0fah,02fh,02fh,067h,077h,063h,063h,02bh,028h,0c2h,0c2h,0c6h,0c3h,0c0h,080h,080h,000h,080h,080h,0c0h,080h,004h,000h,002h,0f0h,002h,0f8h,003h,0fch,082h,0f8h,0cfh,003h,0dfh,081h,0cfh,003h,0efh,006h,006h,08eh,08fh,0c6h,0e7h,0ech,0cch,0d8h,0d8h,0e8h,0f9h,0f9h,01bh,01bh,03bh,039h,003h,03dh,081h,0beh,003h,0f0h,089h,0f4h,0f6h,0fah,0fbh,0fbh,0f7h,033h,019h,018h,004h,000h,084h,0f8h,0fch,0fch,0e0h,00eh,000h,08eh,004h,006h,002h,006h,000h,000h,0a0h,0a0h,0d0h,0f8h,0fch,0feh,0ffh,0ffh,003h,007h,002h,003h,003h,000h,081h,0f9h,003h,0fbh,004h,0ffh,088h,07fh,03fh,0bfh,0beh,03eh,0beh,0beh,00fh,010h,000h,08bh,010h,030h,020h,060h,060h,0f4h,000h,000h,010h,038h,028h,003h,02ch,086h,006h,047h,0d8h,0d8h,0dch,09ch,003h,0bch,081h,07dh,010h,0ffh,087h,0f8h,0fch,0fch,0feh,0feh,07fh,038h,003h,000h,085h,03ch,04eh,0bfh,003h,001h,011h,008h,083h,08eh,09eh,0ceh,003h,0c0h,002h,000h,083h,038h,0f8h,078h,00dh,000h,083h,010h,011h,01ah,005h,000h,086h,041h,049h,053h,002h,002h,003h,00ah,000h,086h,037h,01bh,01bh,00dh,00eh,006h,00ah,003h,003h,0bbh,08ch,09fh,0d7h,0c7h,0cfh,0cfh,0efh,0e8h,0ceh,0dch,0e0h,0d8h,038h,009h,000h,08ah,0ffh,03fh,03fh,01fh,00fh,00eh,000h,000h,0ffh,0feh,004h,0fah,085h,07ah,072h,07eh,07eh,03ch,003h,01ch,002h,000h,082h,0f8h,0e0h,006h,000h,000h	; af6e  ...s3............~~<.8................................x...........................................?......`.7...?|x.......o.......S................o.......>.....80.....5...............7..........8..... .@.`..................................?OG.....I[[_..++........//gwcc+(.............................................9.=...........3........................................?..>.......0 ``....8(.,..G.......}.........8...<N..............8.x.........AIS......7.....................8....??..........zr~~<..........
	defb 007h,060h,081h,080h,010h,068h,038h,080h,004h,060h,052h,080h,002h,060h,081h,080h,017h,060h,038h,080h,010h,060h,018h,080h,008h,08bh,030h,080h,008h,060h,010h,080h,082h,08bh,06bh,004h,0fbh,002h,08bh,028h,080h,010h,060h,030h,080h,008h,060h,078h,080h,038h,060h,008h,068h,000h	; b16b  .`...h8..`R..`...`8..`....0..`....k....(..`0..`x.8`.h.
	defb 084h,0f7h,0e3h,080h,063h,004h,000h,088h,020h,050h,098h,020h,056h,001h,0beh,0d7h,004h,000h,084h,080h,040h,015h,006h,010h,000h,085h,040h,002h,010h,0a0h,002h,004h,000h,08ah,080h,000h,044h,008h,092h,000h,001h,000h,010h,005h,007h,000h,08bh,001h,003h,007h,00eh,01ch,03ah,020h,004h,000h,000h,092h,00bh,000h,083h,00ch,0adh,014h,005h,000h,085h,0b6h,0eeh,026h,056h,001h,003h,000h,086h,084h,010h,07ch,0eeh,07ch,06ch,02bh,000h,087h,001h,000h,022h,010h,049h,000h,080h,004h,000h,094h,080h,040h,015h,006h,084h,010h,040h,010h,040h,080h,000h,000h,0ffh,07fh,01fh,00fh,007h,007h,003h,003h,009h,0ffh,081h,0f3h,003h,0ffh,088h,0fch,0c0h,000h,0ffh,00eh,0ffh,018h,0c0h,003h,000h,083h,0ffh,0f8h,0c0h,005h,000h,081h,0ffh,007h,000h,083h,0ffh,0abh,040h,005h,000h,08fh,0ffh,0abh,040h,000h,000h,0ffh,000h,000h,0ffh,0ffh,000h,0ffh,000h,001h,000h,009h,0f8h,09eh,05ah,000h,0ffh,029h,003h,00ch,010h,020h,018h,000h,004h,000h,040h,015h,080h,07fh,0e0h,0e0h,040h,000h,080h,012h,030h,0c8h,000h,000h,040h,000h,000h,058h,004h,000h,09bh,040h,000h,008h,000h,000h,0fdh,018h,000h,044h,001h,012h,008h,07fh,000h,000h,004h,010h,004h,001h,07ch,000h,000h,008h,084h,030h,008h,0e0h,004h,000h,084h,021h,08ch,013h,008h,003h,000h,085h,090h,084h,031h,0c8h,010h,006h,000h,081h,07fh,003h,000h,081h,018h,003h,000h,081h,088h,003h,0c0h,083h,000h,008h,0e0h,008h,000h,082h,018h,0c3h,004h,000h,086h,0c3h,000h,018h,081h,000h,01dh,00dh,000h,085h,001h,00fh,006h,001h,0fch,003h,000h,08dh,0f8h,03ch,080h,0f8h,090h,0c8h,060h,0c0h,020h,080h,010h,000h,000h,004h,0ffh,099h,03fh,00fh,007h,003h,000h,000h,040h,000h,000h,058h,000h,000h,0ffh,03fh,01fh,00fh,007h,007h,003h,003h,0ffh,00eh,0ffh,0ffh,007h,003h,000h,082h,03fh,003h,006h,000h,088h,0ffh,00eh,0ffh,018h,0ffh,0e0h,0ffh,00fh,000h	; b1a1  ....c... P. V.......@.....@.........D...............: ...............&V......|.|l+....".I......@....@.@.........................................@.....@...............Z..)... ....@.....@...0...@..X...@.......D..........|....0.....!........1..............................................<....`. .......?.....@..X...?..............?.............
	defb 008h,041h,07fh,0a1h,029h,0a1h,002h,041h,08eh,0d1h,041h,041h,0d1h,041h,0d1h,041h,041h,0d1h,041h,041h,0d1h,041h,0d1h,005h,04dh,003h,041h,004h,04dh,005h,041h,081h,0d1h,00fh,041h,081h,04bh,006h,0b1h,088h,041h,04bh,0b1h,011h,011h,041h,011h,011h,010h,041h,084h,091h,011h,0a1h,021h,004h,0a1h,081h,0f1h,006h,0a1h,081h,081h,004h,021h,003h,0a1h,081h,081h,007h,0a1h,082h,081h,0f1h,005h,0a1h,002h,081h,004h,0a1h,004h,081h,003h,0a1h,005h,081h,003h,0a1h,005h,081h,008h,0b1h,081h,041h,007h,0b1h,007h,091h,081h,0f1h,004h,091h,004h,031h,008h,091h,018h,041h,007h,0b1h,081h,04bh,006h,0b1h,002h,0b4h,008h,0b1h,008h,041h,008h,0b1h,008h,040h,002h,04dh,006h,040h,008h,0d0h,004h,04dh,004h,040h,000h	; b2f7  .A..)..A..AA.A.AA.AA.A..M.A.M.A...A.K...AK...A...A....!.........!............................A.........1...A...K.......A...@.M.@...M.@.
	defb 082h,03bh,000h,003h,03bh,003h,000h,003h,01bh,005h,037h,0a8h,0f8h,0f0h,0e0h,0c0h,080h,001h,001h,002h,007h,01bh,03dh,07ch,0feh,0e0h,08ah,0aah,0f4h,0fbh,0fch,0cch,002h,001h,0bfh,05fh,02fh,0dfh,03fh,0f1h,0ffh,0f0h,0e3h,0cfh,007h,001h,0cch,0deh,0bfh,0bbh,0b7h,031h,004h,0ffh,002h,07fh,082h,03fh,0bfh,005h,000h,083h,030h,0d0h,0e8h,006h,000h,082h,007h,01fh,008h,06fh,002h,0feh,002h,0fch,004h,0f8h,083h,003h,007h,007h,005h,00fh,08bh,056h,05bh,04fh,07eh,07eh,03fh,03fh,01fh,06fh,02fh,06fh,003h,0efh,003h,0dfh,083h,0bfh,0ffh,0bfh,003h,0beh,08ch,0feh,033h,077h,067h,067h,06fh,06fh,0ech,0ebh,0bfh,09fh,0dfh,003h,0cfh,097h,08fh,0efh,000h,018h,00ch,004h,020h,030h,012h,00ah,0d8h,070h,020h,08ch,0ceh,05ch,058h,088h,03fh,06fh,07fh,0dfh,0dfh,003h,0ffh,083h,0fch,0feh,0feh,005h,0ffh,008h,0dfh,008h,0f8h,003h,01eh,0adh,01ch,019h,03bh,033h,037h,03fh,03fh,07fh,0ffh,0feh,0feh,0fch,0fch,0bfh,07eh,079h,047h,00fh,03fh,01fh,00fh,0fch,0dch,0e0h,0f0h,0f9h,0f9h,0fbh,0f3h,0c3h,0c7h,0c7h,0cfh,0cdh,0cbh,096h,08dh,087h,0c7h,0e7h,0c7h,087h,003h,0e3h,0fbh,006h,000h,082h,0ffh,000h,007h,0ffh,099h,000h,008h,0a0h,0d2h,06bh,033h,019h,004h,007h,0c4h,08ch,019h,033h,024h,0a8h,040h,0e0h,07fh,07fh,03fh,01fh,000h,007h,001h,000h,004h,0fch,081h,0feh,003h,0ffh,003h,03fh,002h,01fh,0abh,00fh,007h,000h,0f8h,070h,060h,0dfh,0dfh,0bfh,03fh,03fh,083h,0e0h,07ch,07fh,03fh,01fh,007h,000h,0e7h,087h,00eh,0feh,0fdh,0f3h,0c7h,01fh,01fh,03fh,07fh,0ffh,0fbh,0f3h,0e7h,08fh,0c1h,0e1h,0f1h,0c9h,0c1h,023h,083h,083h,006h,000h,002h,0ffh,007h,0fbh,096h,07eh,000h,000h,001h,001h,003h,003h,007h,007h,040h,008h,000h,010h,030h,038h,038h,010h,0f8h,0e0h,0e0h,0c4h,0c0h,003h,0c8h,083h,01fh,007h,007h,005h,003h,008h,0feh,085h,0dfh,06fh,06fh,06ch,06ch,003h,068h,0b8h,0f0h,0c0h,000h,007h,03fh,07fh,00fh,01fh,000h,000h,03fh,001h,01fh,0ffh,0efh,0dfh,01fh,01bh,03ch,0fch,0ffh,0e0h,0f0h,0feh,0feh,0f9h,0c3h,01fh,0ffh,0ffh,038h,007h,03bh,023h,007h,00fh,0f8h,007h,0ffh,03fh,080h,055h,055h,0aah,001h,0ffh,03fh,0ffh,0fbh,070h,037h,0cfh,03fh,00fh,0ffh,0f9h,003h,0ffh,086h,00fh,0c3h,0e1h,0f0h,0f8h,0fbh,006h,0f6h,089h,076h,00fh,00fh,01fh,01fh,03fh,03fh,07fh,07fh,008h,0e7h,003h,0c0h,002h,0e0h,083h,0f0h,0f8h,0fch,003h,003h,002h,007h,083h,00fh,01fh,03fh,004h,0b4h,002h,0dah,09ch,0edh,0f0h,03bh,03ch,01eh,00fh,003h,07fh,01fh,000h,0e0h,0feh,038h,0feh,0f9h,0e7h,01fh,000h,0ffh,0ffh,0f8h,0f7h,0efh,09fh,0ffh,000h,01fh,03fh,003h,07fh,0a3h,0bfh,0dfh,000h,0ffh,07fh,01fh,0feh,07fh,087h,0f8h,000h,0ffh,0ffh,01fh,03fh,0c7h,0f8h,0ffh,000h,0feh,0fch,0e1h,007h,000h,07fh,08fh,000h,0bch,0dch,0d8h,0b0h,000h,0feh,0f8h,000h,003h,0e7h,087h,066h,000h,081h,0e7h,0ffh,0feh,0feh,003h,0fch,003h,0ffh,002h,07fh,003h,03fh,003h,0ffh,002h,00fh,003h,01fh,083h,000h,01fh,01fh,005h,0ffh,083h,000h,0ffh,0ffh,008h,0fbh,008h,020h,082h,030h,078h,004h,07eh,002h,000h,002h,002h,006h,000h,086h,006h,000h,022h,042h,070h,07eh,003h,000h,089h,040h,000h,060h,006h,070h,000h,000h,00eh,00eh,004h,006h,002h,000h,006h,07eh,002h,000h,003h,07eh,082h,070h,040h,004h,000h,08fh,004h,026h,070h,07eh,07eh,000h,000h,008h,000h,002h,006h,01eh,01eh,000h,000h,003h,07eh,085h,070h,000h,00eh,000h,000h,000h	; b37e  ..........7...........=|..........._/.?............1.....?....0........o.............V[O~~??.o/o............3wggoo.............. 0...p ..\X.?o.....................37??.......~yG.?......................................k3......3$.@...?............?.......p`...??..|.?............?...........#.........~........@...088..................ooll.h.....?.....?.......<...........8..#.....?.UU...?..p7.?...............v....??...................?........<........8..............?.................?.......................f.............?................... .0x.~........."Bp~...@.`.p.........~...~.p@....&p~~...........~.p.....
	defb 008h,0f0h,00dh,050h,009h,040h,002h,050h,003h,040h,003h,045h,002h,050h,003h,040h,015h,054h,008h,0b0h,007h,060h,081h,0a0h,010h,050h,008h,040h,010h,050h,018h,054h,002h,0b0h,002h,030h,002h,0b0h,08ah,030h,0c0h,0b0h,0b0h,0c0h,0b0h,0b0h,030h,0c0h,0c0h,005h,0a0h,081h,060h,007h,0a0h,083h,060h,0a0h,0a0h,010h,050h,008h,040h,004h,050h,004h,054h,004h,050h,01ch,054h,008h,060h,008h,050h,083h,0c0h,0b0h,0b0h,004h,0c0h,084h,070h,0b0h,0c0h,0b0h,004h,0c0h,081h,070h,003h,0a0h,005h,060h,008h,050h,008h,040h,003h,054h,005h,040h,020h,054h,008h,040h,007h,06bh,081h,060h,008h,050h,006h,095h,002h,065h,081h,050h,007h,057h,081h,050h,007h,057h,008h,056h,00bh,050h,003h,040h,002h,054h,003h,040h,005h,054h,003h,040h,003h,054h,002h,050h,008h,040h,004h,054h,003h,040h,082h,054h,040h,003h,050h,002h,040h,002h,054h,005h,040h,00bh,054h,010h,050h,008h,05fh,005h,057h,003h,047h,008h,057h,008h,050h,005h,054h,003h,040h,003h,054h,015h,040h,003h,054h,005h,040h,003h,054h,005h,040h,005h,054h,003h,040h,005h,054h,003h,040h,003h,05fh,004h,05ah,086h,050h,056h,050h,056h,046h,046h,003h,050h,082h,056h,050h,006h,056h,006h,050h,002h,040h,003h,055h,003h,050h,002h,040h,008h,06bh,008h,050h,050h,0f0h,000h	; b5e4  ...P.@.P.@.E.P.@.T...`...P.@.P.T...0...0......0.....`...`...P.@.P.T.P.T.`.P.......p......p...`.P.@.T.@ T.@.k.`.P...e.P.W.P.W.V.P.@.T.@.T.@.T.P.@.T.@.T@.P.@.T.@.T.P._.W.G.W.P.T.@.T.@.T.@.T.@.T.@.T.@._.Z.PVPVFF.P.VP.V.P.@.U.P.@.k.PP..
	defb 0a0h,0fbh,0fbh,0fbh,000h,0ffh,0ffh,07eh,081h,0ffh,0ffh,0ffh,066h,099h,0bdh,03ch,0bdh,0ffh,0ffh,07eh,081h,0ffh,0ffh,07eh,000h,0a5h,099h,03ch,0bdh,0a5h,099h,03ch,018h,000h	; b6cc  .......~....f..<...~...~...<...<..
	defb 083h,0f0h,0e0h,0e0h,006h,0f0h,003h,0e0h,007h,0f0h,005h,0e0h,005h,0f0h,003h,0e0h,000h	; b6ee  .................
	defb 082h,0c1h,0e7h,006h,0ffh,087h,09fh,0ffh,0fbh,0f1h,0e4h,084h,02eh,004h,0ffh,095h,0cfh,0b7h,010h,0ffh,0ffh,0fch,0f1h,0c7h,0d7h,0d7h,0b3h,0b3h,0ffh,07fh,00fh,047h,06bh,081h,0b1h,0a5h,0ffh,000h	; b6ff  ...............................Gk.....
	defb 028h,060h,000h	; b725
	defb 004h,0ffh,084h,000h,0ffh,0ffh,0efh,004h,0ffh,081h,000h,003h,0ffh,081h,0feh,003h,0fch,004h,0fdh,0a0h,07fh,03fh,01fh,00fh,007h,003h,001h,000h,000h,080h,0c0h,0e0h,0f0h,0f8h,0fch,0feh,03fh,01fh,00fh,035h,06fh,0ffh,012h,076h,07fh,07fh,03fh,03fh,01fh,01fh,00fh,007h,000h	; b728  .....................?..............?..5o..v..??.....
	defb 028h,0e1h,088h,080h,080h,040h,080h,080h,080h,0e8h,0e8h,008h,0e0h,000h	; b75d  (....@........
	defb 090h,0ffh,000h,0ffh,000h,000h,0ffh,000h,000h,000h,0ffh,000h,000h,000h,0ffh,000h,000h,000h	; b76b  ..................
	defb 010h,080h,000h	; b77d

; ----------------------------------------------------------------------
; DATOS guiones_del_suelo: dos guiones RLE; 0x5A33 del cartucho y 0x5A44 del
;   cartucho los vuelcan en 0x1080/0x1440 y 0x3080; 2 guion(es), medidos con
;   tools/formatos.py
;   0xb780..0xb83a  (186 bytes)
DATA_guiones_del_suelo:
	defb 093h,01fh,03fh,03dh,03fh,03fh,01fh,03fh,079h,0c0h,0f8h,060h,0e0h,060h,058h,0bch,0feh,07eh,039h,007h,003h,01fh,08ch,00fh,000h,0f0h,0c0h,0f8h,0c0h,060h,080h,000h,000h,0e0h,080h,00ah,000h,084h,00fh,01fh,01fh,027h,004h,000h,086h,0e0h,0fch,050h,0f0h,079h,0feh,003h,0ffh,08bh,0f8h,07eh,01fh,0f0h,020h,0d0h,0e8h,0f4h,0f4h,0fah,03dh,004h,000h,084h,0b8h,05fh,02fh,02fh,004h,000h,094h,0f8h,07eh,01fh,0ffh,017h,00bh,004h,00fh,00fh,00ah,03fh,007h,0ffh,0ffh,07fh,09eh,0e4h,0f8h,0f8h,0f0h,003h,000h,085h,001h,011h,008h,000h,030h,003h,000h,08bh,040h,044h,008h,000h,00ch,000h,010h,020h,000h,002h,004h,004h,000h,086h,008h,004h,040h,040h,000h,000h,000h	; b780  ..?=??.?y..`.`X..~9..........`...........'.....P.y.....~.. .....=...._//....~........?................0...@D..... ........@@...
	defb 002h,060h,006h,0b0h,002h,060h,009h,0b0h,005h,060h,002h,0b6h,002h,060h,00ch,0f0h,006h,060h,002h,0b0h,006h,060h,007h,0b0h,08ah,0b6h,060h,060h,0b0h,0b0h,060h,0b0h,0b0h,060h,060h,006h,0f0h,002h,060h,081h,0b0h,006h,060h,084h,0b6h,0b0h,0b0h,060h,004h,0b0h,002h,060h,006h,0b0h,002h,060h,020h,0f0h,000h	; b7ff  .`...`...`...`...`...`....``..`..``...`...`....`...`...` ..

; ======================================================================
; CODIGO 0xb83a..0xbade  (676 bytes)
; ======================================================================


pide_pieza_si_la_escena_lo_permite:
	di			;b83a   ; Nada de interrupciones tocando la RAM del sonido
	push hl			;b83b
	ld hl,0e002h		;b83c   ; La marca de escena
	bit 6,(hl)		;b83f   ; Con el bit 6 puesto no suena nada
	jr z,L_B8AF		;b841
	jr L_B847		;b843
pide_pieza:
	di			;b845   ; Aqui se pide siempre, mire quien mire
	push hl			;b846
L_B847:
	push de			;b847
	push bc			;b848
	push af			;b849
L_B84A:
	ld c,a			;b84a   ; C = la pieza que se pide
	ld b,002h		;b84b   ; Dos voces
	ld d,03fh		;b84d   ; D = 0x3F: la mascara de la pieza
	ld hl,0e012h		;b84f   ; La voz 0
	and d			;b852
	cp 013h		;b853   ; Las piezas por debajo de 0x13...
	jr c,L_B85E		;b855
	cp 019h		;b857   ; ...y de 0x19 son cortas
	jr c,L_B874		;b859
	inc b			;b85b   ; Las demas ocupan tres voces
	jr L_B874		;b85c
L_B85E:
	cp 011h		;b85e   ; La pieza 0x11 es especial
	jr nz,L_B871		;b860
	ld a,(hl)			;b862   ; Que suena ahora
	ld e,a			;b863
	ld a,(0e041h)		;b864   ; Y que sono antes
	or a			;b867
	jr z,L_B871		;b868
	cp e			;b86a   ; Si es la misma, se deja
	jr z,L_B871		;b86b
	ld a,019h		;b86d   ; Si no, se cambia por la 0x19
	jr L_B84A		;b86f
L_B871:
	ld l,032h		;b871   ; La voz de los efectos
	dec b			;b873
L_B874:
	ld a,(hl)			;b874   ; La pieza que esta sonando
	and d			;b875
	ld e,a			;b876
	cp 013h		;b877   ; Es corta?
	jr c,L_B881		;b879
	ld a,c			;b87b   ; Y la que se pide?
	and d			;b87c
	cp 013h		;b87d
	jr nc,L_B886		;b87f
L_B881:
	ld a,c			;b881
	and d			;b882   ; Solo entra la de numero mas alto
	cp e			;b883
	jr c,L_B8AC		;b884   ; Si no, se descarta
L_B886:
	add a,a			;b886   ; Dos bytes por pieza
	ld de,0bb41h		;b887   ; La tabla de piezas
	call suma_a_a_de		;b88a   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	dec hl			;b88d
	dec hl			;b88e
arranca_una_voz:
	ld (hl),001h		;b88f   ; Marcar la voz como ocupada
	inc hl			;b891
	ld (hl),001h		;b892
	inc hl			;b894
	ld (hl),c			;b895   ; Que pieza es
	inc hl			;b896
	ld a,(de)			;b897   ; Y donde empieza su guion
	ld (hl),a			;b898
	inc hl			;b899
	inc de			;b89a
	ld a,(de)			;b89b
	ld (hl),a			;b89c
	ld a,005h		;b89d   ; Cinco bytes mas alla...
	call suma_a_a_hl		;b89f
	xor a			;b8a2   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld (hl),a			;b8a3   ; ...el paso, a cero
	ld a,007h		;b8a4   ; Y siete mas, la voz siguiente
	call suma_a_a_hl		;b8a6
	inc de			;b8a9
	djnz arranca_una_voz		;b8aa   ; Todas las voces de la pieza
L_B8AC:
	pop af			;b8ac
	pop bc			;b8ad
	pop de			;b8ae
L_B8AF:
	pop hl			;b8af
	ei			;b8b0   ; Y a dejar sonar
	ret			;b8b1
repite_un_trozo:
	inc hl			;b8b2   ; El limite del bucle
	ld a,(ix+009h)		;b8b3   ; Cuantas vueltas lleva
	inc a			;b8b6
	cp (hl)			;b8b7   ; Ya son las que pedia?
	jr z,L_B8CD		;b8b8
	jp m,L_B8BE		;b8ba
	dec a			;b8bd
L_B8BE:
	ld (ix+009h),a		;b8be   ; Una mas
	inc hl			;b8c1
	ld a,(hl)			;b8c2   ; Y volver al principio del trozo
	ld (ix+003h),a		;b8c3
	inc hl			;b8c6
	ld a,(hl)			;b8c7
	ld (ix+004h),a		;b8c8
	jr L_B8D6		;b8cb
L_B8CD:
	inc hl			;b8cd
	inc hl			;b8ce
	xor a			;b8cf   ; Se acabo el bucle: la cuenta a cero
	ld (ix+009h),a		;b8d0
	call avanza_el_guion		;b8d3   ; Y seguir con el guion
L_B8D6:
	inc (ix+000h)		;b8d6   ; Un paso mas
	jr L_B929		;b8d9
mezclador:
	ld a,(0e040h)		;b8db   ; El mezclador
	ld e,a			;b8de
	ld a,c			;b8df   ; Que voz
	cp 001h		;b8e0
	jr z,L_B8E5		;b8e2
	dec a			;b8e4
L_B8E5:
	rlca			;b8e5   ; El bit del ruido va tres posiciones mas alla
	rlca			;b8e6
	rlca			;b8e7
	dec d			;b8e8   ; Encender o apagar?
	jr z,L_B8EF		;b8e9
	cpl			;b8eb   ; Apagar: quitar el bit
	and e			;b8ec
	jr escribe_el_mezclador		;b8ed
L_B8EF:
	or e			;b8ef   ; Encender: ponerlo
escribe_el_mezclador:
	ld (0e040h),a		;b8f0   ; Queda apuntado
	ld e,a			;b8f3
	ld a,007h		;b8f4   ; El registro 7 del PSG
	jp 00093h		;b8f6   ; BIOS WRTPSG - Writes data to PSG-register
suena_el_cuadro:
	ld a,(0e040h)		;b8f9   ; El mezclador de siempre
	call escribe_el_mezclador		;b8fc
	ld c,001h		;b8ff   ; Empezando por la voz 1
	ld ix,0e010h		;b901   ; Y por la primera de las tres
	exx			;b905
	ld b,003h		;b906   ; Las tres voces
	ld de,00010h		;b908   ; Dieciseis bytes cada una
L_B90B:
	exx			;b90b
	ld a,(ix+002h)		;b90c   ; Esta voz suena?
	or a			;b90f
	jr nz,L_B917		;b910
	call apaga_la_voz_y_dejala_libre		;b912   ; No: callarla
	jr L_B91A		;b915   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
L_B917:
	call calla_la_voz_si_lo_pide_la_orden		;b917   ; Si: un paso de su guion
L_B91A:
	inc c			;b91a   ; La voz siguiente
	inc c			;b91b
	exx			;b91c
	add ix,de		;b91d
	djnz L_B90B		;b91f
	ret			;b921
calla_la_voz_si_lo_pide_la_orden:
	bit 6,a		;b922   ; El bit 6 de la orden
	ld d,001h		;b924   ; D = 1: apagar
	call z,mezclador		;b926   ; Callar la voz
L_B929:
	ld a,(ix+002h)		;b929   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Que pieza lleva esta voz
	or a			;b92c
	jp m,L_B9B9		;b92d   ; El bit 7 marca las piezas largas
	ld (ix+00bh),000h		;b930   ; El destello, a cero
	dec (ix+000h)		;b934   ; Un cuadro menos de nota
	ret nz			;b937   ; Todavia dura
L_B938:
	ld l,(ix+003h)		;b938   ; Por donde va el guion
	ld h,(ix+004h)		;b93b
	ld a,(hl)			;b93e   ; La orden
	cp 0feh		;b93f   ; 0xFE abre un bucle
	jp z,repite_un_trozo		;b941
	jr nc,apaga_la_voz_y_dejala_libre		;b944   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	bit 7,(ix+002h)		;b946   ; Pieza larga?
	jp nz,orden_larga		;b94a
	and 0f0h		;b94d   ; El nibble alto a 2...
	cp 020h		;b94f
	ld a,(hl)			;b951
	jr nz,L_B95B		;b952
	and 00fh		;b954   ; ...trae la duracion de la nota
	ld (ix+001h),a		;b956
	inc hl			;b959
L_B95A:
	ld a,(hl)			;b95a
L_B95B:
	and 0f0h		;b95b   ; A 1...
	cp 010h		;b95d
	jr nz,L_B972		;b95f
	ld a,(hl)			;b961   ; ...trae el ruido
	and 00fh		;b962
	add a,a			;b964   ; Por dos: el registro 6 del PSG
	ld e,a			;b965
	ld a,006h		;b966
	call 00093h		;b968   ; BIOS WRTPSG - Writes data to PSG-register | Escribirlo
	ld d,000h		;b96b   ; Y encender el ruido en el mezclador
	call mezclador		;b96d
	inc hl			;b970
	ld a,(hl)			;b971
L_B972:
	or a			;b972   ; Un cero es un silencio
	jr nz,toca_la_nota		;b973
	ld b,a			;b975   ; Sin nota, sin volumen y sin periodo
	ld d,a			;b976
	ld e,a			;b977
	jr L_B988		;b978
toca_la_nota:
	and 0f0h		;b97a   ; El nibble alto es el volumen
	ld b,a			;b97c
	xor (hl)			;b97d   ; Y el bajo, la octava
	ld d,a			;b97e
	inc hl			;b97f
	ld e,(hl)			;b980   ; Detras va la nota
	ld a,(ix+00bh)		;b981   ; Hay destello en marcha?
	or a			;b984
	jp nz,L_BACF		;b985
L_B988:
	call avanza_el_guion		;b988   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Avanzar el guion
L_B98B:
	ex de,hl			;b98b
	call escribe_las_dos_mitades_del_tono		;b98c   ; El periodo de esa nota
	ld a,b			;b98f
	rrca			;b990   ; El volumen, al nibble bajo
	rrca			;b991
	rrca			;b992
	rrca			;b993
arranca_la_cuenta_de_la_nota:
	ld h,a			;b994
	ld a,(ix+00bh)		;b995   ; Con destello no se toca la envolvente
	or a			;b998
	jr nz,escribe_el_volumen		;b999
	ld e,(ix+001h)		;b99b   ; La duracion de la nota...
	ld (ix+000h),e		;b99e   ; ...arranca la cuenta
	ld a,(ix+00eh)		;b9a1   ; Y el ataque...
	add a,e			;b9a4
	ld (ix+008h),a		;b9a5   ; ...marca cuando empieza a bajar
	jr escribe_el_volumen		;b9a8
apaga_la_voz_y_dejala_libre:
	ld d,001h		;b9aa   ; D = 1: apagar
	call mezclador		;b9ac
	xor a			;b9af   ; La voz queda libre
	ld (ix+002h),a		;b9b0
	ld (ix+00bh),a		;b9b3
	ld h,a			;b9b6
	jr escribe_el_volumen		;b9b7
L_B9B9:
	dec (ix+000h)		;b9b9   ; Un cuadro menos
	jp z,L_B938		;b9bc   ; Se agoto: a por la orden siguiente
	ld a,(ix+00bh)		;b9bf   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Con destello no hay envolvente
	or a			;b9c2
	jp nz,L_BAC1		;b9c3
	dec (ix+008h)		;b9c6   ; Bajar el volumen
	ld a,(ix+008h)		;b9c9
	cp (ix+000h)		;b9cc   ; Ha llegado al final de la nota?
	jr nz,L_B9DA		;b9cf
	ld e,a			;b9d1
	ld a,(ix+00fh)		;b9d2   ; El suelo de la envolvente
	cp e			;b9d5   ; Por debajo no se baja
	ld a,e			;b9d6
	jr nc,L_B9DD		;b9d7
	ret			;b9d9
L_B9DA:
	dec (ix+008h)		;b9da   ; Si no, bajar dos
L_B9DD:
	ld a,(ix+007h)		;b9dd   ; El volumen de ahora
	dec a			;b9e0
	ret m			;b9e1   ; Ya esta a cero
	ld (ix+007h),a		;b9e2
	ld h,a			;b9e5
escribe_el_volumen:
	ld a,c			;b9e6   ; La voz...
	rrca			;b9e7
	add a,088h		;b9e8   ; ...da el registro de volumen del PSG
	ld e,h			;b9ea
	call 00093h		;b9eb   ; BIOS WRTPSG - Writes data to PSG-register | Escribirlo
	ld a,c			;b9ee
	cp 005h		;b9ef   ; Solo tras la ultima voz
	ret nz			;b9f1
	ld a,(0e041h)		;b9f2   ; Hay una pieza en cola?
	or a			;b9f5
	ret z			;b9f6
	ld b,a			;b9f7
	ld a,(ix+002h)		;b9f8
	cp 019h		;b9fb   ; Si es la 0x19, se deja
	ret z			;b9fd
	xor a			;b9fe
	ld (0e041h),a		;b9ff   ; Sacarla de la cola...
	ld a,b			;ba02
	jp 0c86ch		;ba03   ; DISCO: al gancho (suena_2) en vez de `jp pide_pieza` | ...y pedirla
orden_larga:
	ld a,(hl)			;ba06   ; La orden
	and 0f0h		;ba07
	cp 0d0h		;ba09   ; Nibble alto a 0xD...
	ld a,(hl)			;ba0b
	jr nz,L_BA15		;ba0c
	and 00fh		;ba0e   ; ...trae el destello
	ld (ix+00ah),a		;ba10
	inc hl			;ba13
	ld a,(hl)			;ba14
L_BA15:
	cp 0f0h		;ba15   ; Y a 0xF...
	jr c,L_BA31		;ba17
	and 00fh		;ba19   ; ...la envolvente
	ld (ix+006h),a		;ba1b
	inc hl			;ba1e
	ld a,(hl)			;ba1f
	and 0f0h		;ba20
	rrca			;ba22
	rrca			;ba23
	rrca			;ba24
	rrca			;ba25
	ld (ix+00eh),a		;ba26
	ld a,(hl)			;ba29
	and 00fh		;ba2a
	ld (ix+00fh),a		;ba2c
	inc hl			;ba2f
	ld a,(hl)			;ba30
L_BA31:
	cp 0e0h		;ba31   ; 0xE0..0xEF: el destello
	jr c,L_BA50		;ba33
	and 00fh		;ba35   ; Su nibble bajo
	bit 3,a		;ba37   ; El bit 3 lo enciende
	jr z,L_BA4B		;ba39
	bit 0,a		;ba3b   ; Y el bit 0...
	jr nz,L_BA44		;ba3d
	ld (ix+00bh),a		;ba3f   ; ...dice si es de subida...
	jr L_BA4E		;ba42
L_BA44:
	xor a			;ba44   ; ...o de bajada
	ld (ix+00bh),a		;ba45
	inc hl			;ba48
	jr orden_larga		;ba49
L_BA4B:
	ld (ix+005h),a		;ba4b
L_BA4E:
	inc hl			;ba4e
	ld a,(hl)			;ba4f
L_BA50:
	and 00fh		;ba50
	ld b,a			;ba52
	ld a,(ix+00ah)		;ba53
	jr z,L_BA5D		;ba56
L_BA58:
	add a,(ix+00ah)		;ba58
	djnz L_BA58		;ba5b
L_BA5D:
	ld (ix+001h),a		;ba5d   ; La duracion de la nota
	ld a,(hl)			;ba60
	call avanza_el_guion		;ba61   ; Avanzar el guion
	and 0f0h		;ba64   ; El nibble alto...
	rrca			;ba66   ; ...bajado a las unidades: el volumen
	rrca			;ba67
	rrca			;ba68
	rrca			;ba69
	ld b,a			;ba6a
	ld a,(ix+00bh)		;ba6b   ; Hay destello en marcha?
	or a			;ba6e
	jr z,L_BA8C		;ba6f
	ld a,(ix+001h)		;ba71
	ld (ix+000h),a		;ba74
	ld a,b			;ba77
	add a,a			;ba78
	ld hl,0baeah		;ba79
	call suma_a_a_hl		;ba7c   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	ld e,(hl)			;ba7f
	ld (ix+00ch),e		;ba80
	inc hl			;ba83
	ld d,(hl)			;ba84
	ld (ix+00dh),d		;ba85
	ex de,hl			;ba88
	jp L_B95A		;ba89
L_BA8C:
	ld a,b			;ba8c
	sub 00ch		;ba8d
	jr z,L_BA94		;ba8f
	ld a,(ix+006h)		;ba91
L_BA94:
	ld (ix+007h),a		;ba94
	call arranca_la_cuenta_de_la_nota		;ba97
	ld a,b			;ba9a   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
pon_el_periodo:
	ld hl,0badeh		;ba9b   ; La tabla de doce periodos
	call suma_a_a_hl		;ba9e   ; La nota que toca
	ld l,(hl)			;baa1   ; Su periodo
	ld h,000h		;baa2
	ld a,(ix+005h)		;baa4   ; La octava
	or a			;baa7
	jr z,escribe_las_dos_mitades_del_tono		;baa8   ; La cero es la de la tabla
	ld b,a			;baaa
L_BAAB:
	add hl,hl			;baab   ; Cada octava mas es doblar el periodo
	djnz L_BAAB		;baac
escribe_las_dos_mitades_del_tono:
	ld a,c			;baae
	ld e,h			;baaf
	call 00093h		;bab0   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,c			;bab3
	dec a			;bab4
	ld e,l			;bab5
	jp 00093h		;bab6   ; BIOS WRTPSG - Writes data to PSG-register
avanza_el_guion:
	inc hl			;bab9
	ld (ix+003h),l		;baba
	ld (ix+004h),h		;babd
	ret			;bac0
L_BAC1:
	ld l,(ix+00ch)		;bac1   ; Por donde va el guion del destello
	ld h,(ix+00dh)		;bac4
	ld a,(hl)			;bac7
	cp 0ffh		;bac8   ; El 0xFF lo cierra
	jr z,L_BAD9		;baca
	jp L_B95A		;bacc   ; Y si no, seguir
L_BACF:
	inc hl			;bacf   ; Un paso mas
	ld (ix+00ch),l		;bad0
	ld (ix+00dh),h		;bad3
	jp L_B98B		;bad6
L_BAD9:
	ld h,000h		;bad9   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio)
	jp escribe_el_volumen		;badb

; ----------------------------------------------------------------------
; DATOS periodos_de_las_doce_notas: la octava mas alta; `pon_el_periodo`
;   (0xBB34 del cartucho) indexa por nota y luego duplica el valor una vez por
;   octava con `add hl,hl`
;   0xbade..0xbaea  (12 bytes)
DATA_periodos_de_las_doce_notas:
	defb 06bh,065h,05fh,05ah,055h,050h,04ch,047h,043h,040h,03ch,039h	; bade  ke_ZUPLGC@<9

; ----------------------------------------------------------------------
; DATOS tabla_de_envolventes: cuatro punteros, indexados por 0xBA79 (con sus
;   punteros recolocados)
;   0xbaea..0xbaf2  (8 bytes)
DATA_tabla_de_envolventes:
	defb 0f2h,0bah,0f6h,0bah,00fh,0bbh,024h,0bbh	; baea  ......$.

; ----------------------------------------------------------------------
; DATOS las_cuatro_envolventes: parejas de (volumen y canal, tiempo) cerradas
;   con 0xFF
;   0xbaf2..0xbb43  (81 bytes)
DATA_las_cuatro_envolventes:
	defb 010h,0d0h,000h,0ffh,0b1h,000h,0a1h,00ah	; baf2  ........
	defb 091h,015h,081h,020h,081h,02ah,081h,035h	; bafa  ... .*.5
	defb 081h,040h,081h,04ah,081h,055h,081h,060h	; bb02  .@.J.U.`
	defb 081h,06ah,081h,075h,0ffh,0b1h,095h,0a1h	; bb0a  .j.u....
	defb 08ah,091h,080h,081h,075h,081h,06ah,081h	; bb12  ....u.j.
	defb 060h,081h,055h,081h,04ah,081h,040h,081h	; bb1a  `.U.J.@.
	defb 035h,0ffh,0b2h,000h,0a2h,00ah,092h,015h	; bb22  5.......
	defb 082h,020h,082h,02ah,082h,035h,082h,040h	; bb2a  . .*.5.@
	defb 082h,04ah,082h,055h,082h,060h,082h,06ah	; bb32  .J.U.`.j
	defb 082h,075h,082h,080h,082h,08ah,082h,095h	; bb3a  .u......
	defb 0ffh	; bb42

; ----------------------------------------------------------------------
; DATOS tabla_de_piezas: 39 punteros; `arranca_una_voz` entra aqui con el
;   numero de pieza por dos (0xB887) (con sus punteros recolocados)
;   0xbb43..0xbb91  (78 bytes)
DATA_tabla_de_piezas:
	defb 091h,0bbh,0aeh,0bbh,0cdh,0bbh,0e3h,0bbh,005h,0bch,014h,0bch,01eh,0bch,028h,0bch	; bb43  ..............(.
	defb 037h,0bch,048h,0bch,05fh,0bch,064h,0bch,069h,0bch,086h,0bch,095h,0bch,098h,0bch	; bb53  7.H._.d.i.......
	defb 0a6h,0bch,0c7h,0bch,0d3h,0bch,0e9h,0bch,011h,0bdh,085h,0bdh,0fah,0bdh,021h,0beh	; bb63  ..............!.
	defb 0d2h,0beh,0d2h,0beh,0a6h,0bch,0d2h,0beh,0d2h,0beh,053h,0beh,05dh,0beh,070h,0beh	; bb73  ..........S.].p.
	defb 083h,0beh,096h,0beh,0aah,0beh,0bfh,0beh,0d2h,0beh,0d2h,0beh,0d2h,0beh	; bb83  ..............

; ----------------------------------------------------------------------
; DATOS las_treinta_y_nueve_piezas: la musica y los efectos, uno detras de
;   otro; el ultimo acaba justo en 0xBED3, donde vuelve a haber codigo
;   0xbb91..0xbed3  (834 bytes)
DATA_las_treinta_y_nueve_piezas:
	defb 023h,014h,050h,001h,000h,060h,001h,000h,070h,001h,000h,080h,001h,000h,090h,001h	; bb91  #.P..`..p.......
	defb 000h,0a0h,001h,000h,0b0h,001h,000h,0c0h,001h,000h,026h,000h,0ffh,018h,080h,000h	; bba1  ..........&.....
	defb 01ch,0a0h,000h,013h,0e0h,000h,01ah,080h,000h,022h,000h,021h,011h,080h,000h,01ah	; bbb1  .........".!....
	defb 0a0h,000h,013h,0b0h,000h,01ch,090h,000h,017h,080h,000h,0ffh,01fh,091h,070h,018h	; bbc1  ..............p.
	defb 0a1h,045h,010h,0c1h,000h,022h,012h,0b1h,018h,015h,0a1h,030h,01fh,091h,050h,081h	; bbd1  .E...".....0..P.
	defb 080h,0ffh,0d7h,033h,022h,000h,021h,010h,0f2h,055h,01fh,0f3h,055h,01dh,0f4h,055h	; bbe1  ...3".!..U..U..U
	defb 01ah,0d5h,055h,022h,01fh,0b5h,055h,0a5h,055h,095h,055h,021h,0c0h,000h,000h,0feh	; bbf1  ..U"..U.U.U!....
	defb 007h,0fch,0bbh,0ffh,022h,010h,0e0h,005h,015h,0b0h,005h,019h,0b0h,000h,0feh,007h	; bc01  ...."...........
	defb 005h,0bch,0ffh,010h,0b0h,000h,012h,0f0h,000h,010h,0c0h,000h,0ffh,010h,0f0h,005h	; bc11  ................
	defb 01fh,0f2h,055h,000h,0f2h,005h,0ffh,080h,08ah,0a0h,091h,0c0h,08dh,023h,000h,021h	; bc21  ..U..........#.!
	defb 0e0h,075h,0d0h,077h,0d0h,07ah,0c0h,07fh,0c0h,084h,0b0h,08ch,0b0h,093h,0a0h,09bh	; bc31  .u.w.z..........
	defb 0a0h,0a5h,090h,0b0h,090h,0c0h,0ffh,01fh,0f0h,000h,000h,01ch,0f0h,000h,000h,019h	; bc41  ................
	defb 0f0h,000h,000h,016h,0f0h,000h,013h,0f0h,000h,023h,010h,0f0h,000h,0ffh,0f2h,0e8h	; bc51  .........#......
	defb 0a1h,000h,0ffh,0f3h,030h,0a1h,030h,0ffh,023h,012h,0f0h,021h,000h,0e0h,021h,000h	; bc61  ....0.0.#..!..!.
	defb 0c0h,021h,000h,0a0h,021h,000h,090h,021h,000h,080h,021h,000h,070h,021h,000h,060h	; bc71  .!..!..!..!.p!.`
	defb 021h,000h,050h,021h,0ffh,021h,0b0h,050h,022h,000h,021h,0a0h,05dh,02dh,000h,0feh	; bc81  !.P!.!.P".!.]-..
	defb 008h,086h,0bch,0ffh,0a0h,050h,0ffh,024h,091h,01dh,090h,0d5h,090h,0a9h,090h,08eh	; bc91  .....P.$........
	defb 0feh,002h,098h,0bch,0ffh,024h,082h,000h,0f1h,000h,0e0h,07fh,000h,0d1h,000h,0c0h	; bca1  .....$..........
	defb 07fh,000h,0b1h,000h,0a0h,07fh,000h,091h,000h,080h,07fh,000h,071h,000h,060h,07fh	; bcb1  ............q.`.
	defb 000h,051h,000h,027h,000h,0ffh,023h,090h,087h,080h,078h,090h,06dh,0feh,003h,0c7h	; bcc1  .Q.'..#...x.m...
	defb 0bch,0ffh,0d8h,0e8h,001h,000h,000h,013h,001h,000h,000h,023h,001h,000h,000h,013h	; bcd1  ...........#....
	defb 001h,031h,031h,031h,0feh,0ffh,0d3h,0bch,0d8h,0fdh,033h,0e3h,021h,000h,021h,0e4h	; bce1  .111......3.!.!.
	defb 070h,080h,090h,0c3h,0e3h,007h,0c9h,0d2h,0fch,033h,0e0h,020h,0c2h,020h,0c2h,0d8h	; bcf1  p........3. . ..
	defb 0fdh,033h,0e3h,021h,0cdh,001h,0c7h,0e4h,091h,0e3h,001h,011h,0feh,0ffh,0e9h,0bch	; bd01  .3.!............
	defb 0e9h,0d7h,0fbh,023h,0e1h,090h,070h,092h,020h,040h,070h,020h,040h,020h,000h,0e2h	; bd11  ...#..p. @p @ ..
	defb 091h,0e1h,001h,041h,020h,000h,0e2h,091h,0e1h,041h,020h,000h,0e2h,091h,091h,040h	; bd21  ...A ....A ....@
	defb 070h,093h,071h,097h,090h,0e1h,000h,023h,001h,045h,041h,071h,095h,0e0h,001h,0e1h	; bd31  p.q....#.EAq....
	defb 072h,090h,042h,070h,020h,040h,020h,000h,021h,041h,073h,041h,071h,095h,0e0h,001h	; bd41  r.Bp @ .!AsAq...
	defb 022h,040h,002h,020h,020h,000h,0e1h,090h,0e0h,000h,0e1h,071h,040h,070h,097h,0e8h	; bd51  "@.  ......q@p..
	defb 000h,000h,000h,000h,013h,000h,000h,000h,000h,033h,000h,000h,000h,000h,023h,000h	; bd61  .........3....#.
	defb 000h,000h,000h,033h,0e9h,0fah,022h,0e3h,09fh,0e2h,00fh,0e3h,0bdh,040h,070h,09fh	; bd71  ...3.."......@p.
	defb 0feh,0ffh,011h,0bdh,0d7h,0fbh,033h,0e1h,040h,020h,042h,0e2h,090h,0b0h,0e1h,020h	; bd81  ......3.@ B....
	defb 0e2h,090h,0b0h,090h,070h,041h,001h,0e3h,041h,0e2h,041h,021h,001h,0e3h,001h,0e2h	; bd91  ....pA..A.A!....
	defb 001h,0e3h,091h,071h,0e4h,091h,0e3h,091h,041h,091h,0feh,002h,0a5h,0bdh,0e4h,071h	; bda1  ...q....A......q
	defb 0e3h,071h,021h,071h,0e4h,091h,0e3h,091h,041h,091h,0feh,003h,0b5h,0bdh,0e4h,071h	; bdb1  .q!q....A......q
	defb 0e3h,071h,021h,071h,0e4h,091h,0e3h,091h,041h,091h,0e4h,051h,0e3h,051h,001h,051h	; bdc1  .q!q....A..Q.Q.Q
	defb 0e4h,071h,0e3h,071h,021h,0e2h,001h,0e4h,091h,0e3h,091h,041h,091h,0feh,002h,0d8h	; bdd1  .q.q!......A....
	defb 0bdh,0fdh,033h,0e4h,091h,090h,090h,0e3h,021h,001h,0e4h,091h,090h,090h,0e3h,041h	; bde1  ..3.....!......A
	defb 021h,0feh,006h,0e2h,0bdh,0feh,0ffh,085h,0bdh,0e9h,0d3h,0fah,000h,0e0h,090h,0c0h	; bdf1  !...............	DISCO: datos distintos del cartucho (datos las_treinta_y_nueve_piezas) (desde 0xBDF6, 2 bytes)
	defb 0feh,00ch,0fah,0bdh,0c0h,0d5h,0f9h,024h,0e2h,0c5h,021h,020h,000h,0feh,018h,00bh	; be01  .......$..! ....
	defb 0beh,041h,040h,020h,0feh,007h,012h,0beh,040h,070h,040h,030h,0feh,0ffh,00bh,0beh	; be11  .A@ ....@p@0....	DISCO: datos distintos del cartucho (datos las_treinta_y_nueve_piezas) (desde 0xBE12, 13 bytes)
	defb 0d3h,0fah,000h,0e0h,0c1h,0feh,00ch,021h,0beh,0c0h,0dah,0fch,022h,0e4h,090h,0e3h	; be21  .......!...."...
	defb 000h,010h,020h,0c1h,000h,0c8h,0feh,003h,02bh,0beh,0e4h,090h,0e3h,000h,020h,040h	; be31  .. .....+..... @
	defb 0c1h,020h,0c3h,0d5h,0fbh,037h,0e4h,071h,070h,060h,071h,070h,060h,071h,0feh,0ffh	; be41  . ...7.qp`qp`q..
	defb 02bh,0beh,021h,013h,0e1h,055h,022h,000h,015h,0e1h,088h,0ffh,0e9h,0d8h,0fbh,033h	; be51  +.!..U"........3
	defb 0e1h,090h,070h,092h,020h,040h,070h,020h,040h,020h,000h,0e2h,094h,0c3h,0ffh,0d8h	; be61  ..p. @p @ ......
	defb 0fbh,033h,0e1h,040h,020h,042h,0e2h,090h,0b0h,0e1h,020h,0e2h,090h,0b0h,090h,070h	; be71  .3.@ B.... ....p
	defb 044h,0ffh,0d1h,0fah,033h,0e2h,0c0h,0d8h,090h,070h,092h,020h,040h,070h,020h,040h	; be81  D...3....p. @p @
	defb 020h,000h,0e3h,094h,0ffh,0e9h,0d8h,0fbh,033h,0e1h,090h,070h,092h,020h,040h,070h	; be91   .......3..p. @p
	defb 0d9h,020h,040h,0dah,020h,000h,0e2h,094h,0ffh,0d8h,0fbh,033h,0e1h,040h,020h,042h	; bea1  . @. ......3.@ B
	defb 0e2h,090h,0b0h,0e1h,020h,0d9h,0e2h,090h,0b0h,0dah,090h,070h,044h,0ffh,0d8h,0fch	; beb1  .... ......pD...
	defb 033h,0e4h,091h,0e3h,091h,020h,041h,070h,0d9h,020h,040h,0dah,020h,000h,0e4h,094h	; bec1  3.... Ap. @. ...
	defb 0ffh,0ffh	; bed1

; ======================================================================
; CODIGO 0xbed3..0xbf40  (109 bytes)
; ======================================================================


prepara_y_vuelve_a_mi_ranura:		; Rastrea las ranuras y deja la pagina 1 como estaba
	call busca_el_yie_ar_kung_fu_i		;bed3   ; Buscar el cartucho hermano
	ld a,(0e451h)		;bed6   ; La ranura de este cartucho, guardada por INIT
	ld h,040h		;bed9   ; H = 0x40: la pagina 1
	jp 00024h		;bedb   ; BIOS ENASLT - Switches to specified slot and page definitively | Y volver a dejarla como estaba
busca_el_yie_ar_kung_fu_i:		; Recorre las cuatro ranuras primarias y sus subranuras
	xor a			;bede   ; De entrada, no esta
	ld (0e450h),a		;bedf
	ld hl,0fcc1h		;bee2   ; La tabla de subranuras de la BIOS
	ld b,004h		;bee5   ; Las cuatro ranuras primarias
	ld c,000h		;bee7   ; Empezando por la 0
L_BEE9:
	push hl			;bee9
	push bc			;beea
	ld a,(hl)			;beeb   ; Que hay en esta
	and a			;beec
	jp m,L_BEF6		;beed   ; Con el bit 7 puesto hay subranuras
	ld a,c			;bef0   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | Sin subranuras: mirarla y ya
	call mira_esta_ranura		;bef1
	jr L_BF06		;bef4
L_BEF6:
	and 080h		;bef6   ; Con subranuras: quedarse el bit de expandida
	or c			;bef8
	ld b,004h		;bef9   ; Y mirar las cuatro
L_BEFB:
	push bc			;befb
	push af			;befc
	call mira_esta_ranura		;befd
	pop af			;bf00
	add a,004h		;bf01   ; La subranura siguiente va cuatro mas alla
	pop bc			;bf03
	djnz L_BEFB		;bf04
L_BF06:
	pop bc			;bf06
	inc c			;bf07   ; La ranura siguiente
	pop hl			;bf08
	inc hl			;bf09
	djnz L_BEE9		;bf0a
	ret			;bf0c
mira_esta_ranura:		; Conmuta la pagina 1 a esa ranura y le toma las dos sumas
	ld h,040h		;bf0d   ; H = 0x40: la pagina 1
	call 00024h		;bf0f   ; BIOS ENASLT - Switches to specified slot and page definitively | Conmutarla a esa ranura
	ld hl,05300h		;bf12   ; La suma de 16 bytes desde 0x5300...
	call suma_dieciseis_bytes		;bf15
	ld d,a			;bf18   ; DISCO: como en el cartucho; cambia la direccion (lo apuntado se movio) | ...en D
	ld hl,06700h		;bf19   ; Y la de 0x6700...
	call suma_dieciseis_bytes		;bf1c
	ld e,a			;bf1f   ; ...en E
	ld b,002h		;bf20   ; Las dos compilaciones conocidas
	ld hl,0bf40h		;bf22   ; Sus dos parejas de sumas
L_BF25:
	ld a,(hl)			;bf25   ; La primera suma de esta pareja
	inc hl			;bf26
	cp d			;bf27   ; Cuadra?
	jr nz,L_BF34		;bf28
	ld a,(hl)			;bf2a   ; Y la segunda?
	cp e			;bf2b
	jr nz,L_BF34		;bf2c
	ld a,001h		;bf2e   ; Las dos: esta el cartucho hermano
	ld (0e450h),a		;bf30
	ret			;bf33
L_BF34:
	inc hl			;bf34   ; La pareja siguiente
	djnz L_BF25		;bf35
	ret			;bf37
suma_dieciseis_bytes:		; A = suma de los 16 bytes desde (HL)
	ld b,010h		;bf38   ; Dieciseis bytes
	xor a			;bf3a   ; Empezando en cero
L_BF3B:
	add a,(hl)			;bf3b   ; Sumar sin acarreo: da igual, solo hace de firma
	inc hl			;bf3c
	djnz L_BF3B		;bf3d
	ret			;bf3f

; ----------------------------------------------------------------------
; DATOS firmas_del_yie_ar_kung_fu_i: dos parejas de sumas: 5A 47 la
;   compilacion facil, 23 70 la dificil
;   0xbf40..0xbf44  (4 bytes)
DATA_firmas_del_yie_ar_kung_fu_i:
	defb 05ah,047h	; bf40
	defb 023h,070h	; bf42

; ----------------------------------------------------------------------
; DATOS restos_de_knightmare: 173 bytes que el cartucho no trae y que nada
;   apunta: son, byte a byte, los de 0x7F44-0x7FF0 de la imagen de Knightmare
;   de este mismo disco (restos de otra imagen en el ultimo sector)
;   0xbf44..0xbff1  (173 bytes)
DATA_restos_de_knightmare:
	defb 009h,0c3h,072h,07eh,0cdh,07dh,079h,006h,01ah,0c3h,0feh,07ch,05ch,07fh,01ch,079h	; bf44  ..r~.}y....|\..y	DISCO: datos distintos del cartucho (datos relleno_hasta_la_marca) (desde 0xBF44, 173 bytes)
	defb 0ebh,07bh,001h,07ch,017h,07ch,066h,07ch,0cdh,0d5h,079h,0ddh,036h,00ah,005h,03ah	; bf54  .{.|.|f|..y.6..:
	defb 003h,0e0h,01fh,01fh,0e6h,003h,021h,077h,07fh,0cdh,035h,040h,06eh,0cdh,05dh,084h	; bf64  ......!w..5@n.].
	defb 0c3h,0f0h,07fh,0b0h,090h,070h,050h,08bh,07fh,0bbh,07fh,0edh,07fh,00bh,080h,0ebh	; bf74  .....pP.........
	defb 07bh,001h,07ch,017h,07ch,066h,07ch,0cdh,0d5h,079h,0ddh,036h,006h,080h,0ddh,036h	; bf84  {.|.|f|..y.6...6
	defb 00ah,01ch,0ddh,036h,00ch,010h,0ddh,036h,012h,000h,0ddh,07eh,005h,0feh,080h,03eh	; bf94  ...6...6...~...>
	defb 010h,001h,000h,001h,038h,005h,03eh,0f0h,001h,000h,0ffh,0ddh,077h,005h,0ddh,071h	; bfa4  ....8.>.....w..q
	defb 008h,0ddh,070h,009h,0c3h,072h,07eh,0cdh,0a9h,079h,0cdh,00bh,080h,0ddh,07eh,012h	; bfb4  ..p..r~..y....~.
	defb 0c6h,020h,0ddh,077h,012h,030h,003h,0ddh,034h,00ch,0ddh,07eh,003h,0feh,060h,0d0h	; bfc4  . .w.0..4..~..`.
	defb 0ddh,07eh,005h,0feh,018h,030h,005h,001h,000h,001h,018h,006h,0feh,0e8h,0d8h,001h	; bfd4  .~...0..........
	defb 000h,0ffh,0ddh,071h,008h,0ddh,070h,009h,0c9h,0cdh,057h,084h,0cdh	; bfe4  ...q..p...W..

; ----------------------------------------------------------------------
; DATOS marca_oculta_de_konami: el titulo en katakana del reves, su longitud
;   (0x0C, doce), el 0x37 de RC-737 y el 0xAA que cierra
;   0xbff1..0xc000  (15 bytes)
DATA_marca_oculta_de_konami:
	defb 032h,000h,0bah,09bh,0ach,085h,0b9h,0a8h,080h,0b9h,0bah,081h,00ch,037h,0aah	; bff1  2............7.
