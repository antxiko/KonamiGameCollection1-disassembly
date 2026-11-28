; ==========================================================================
; Konami Game Collection - vol1_d1 - scc_j3 (se ejecuta en 0x4000)
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x04000


; ======================================================================
; CODIGO 0x4000..0x400c  (12 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; =====  La imagen del cartucho de sonido de Yie Ar Kung-Fu II (sectores 0x200-0x23F, bancos 0-3 en 0x4000)  =====
; ----------------------------------------------------------------------
entrada_inicio:		; tabla de entradas: 0x4000 arranque, 0x4003 orden de sonido, 0x4006 un cuadro, 0x4009 la otra orden (aqui la misma)
	jp L_400D		;4000
entrada_suena:		; -> suena (A = el sonido); la llama el gancho (suena_scc)
	jp pide_efecto		;4003
entrada_cuadro:		; -> cuadro; la llama el gancho cada cuadro (motor_scc)
	jp cuadro		;4006
entrada_suena_2:		; -> suena, igual que 0x4003
	jp pide_efecto_ya		;4009

; ----------------------------------------------------------------------
; DATOS ret_suelto: un `ret` al que no se llega (ni el trazado ni la
;   ejecucion), entre la tabla de entradas y el arranque (0x400D)
;   0x400c..0x400d  (1 bytes)
DATA_ret_suelto:
	defb 0c9h	; 400c

; ======================================================================
; CODIGO 0x400d..0x427b  (622 bytes)
; ======================================================================


L_400D:
	ld a,0ffh		;400d   ; 0xFF
	ld hl,0d2a0h		;400f   ; en 0xD2A0...
	ld (hl),a			;4012
	inc hl			;4013
	ld (hl),a			;4014   ; ...y 0xD2A1
	inc hl			;4015
	ld de,0d2a3h		;4016
	ld (hl),001h		;4019   ; ...a 1
	ld bc,0000eh		;401b   ; 14 bytes mas
	ldir		;401e
	call escribe_marcados		;4020   ; el SCC
	ld e,0bfh		;4023   ; PSG: tonos y ruidos apagados salvo el tono del canal C (0xBF)
	ld a,007h		;4025   ; registro 7
	jp 00093h		;4027   ; BIOS WRTPSG - Writes data to PSG-register
cuadro:		; un cuadro: los efectos por el PSG; si hay una musica pedida (0xD2BC), la empieza; y la musica por el SCC
	call efectos		;402a   ; los efectos del PSG
	ld a,(0d2bch)		;402d   ; 0xD2BC: hay musica pedida?
	or a			;4030
	jp z,L_403E		;4031   ; no
	xor a			;4034   ; se atiende...
	ld (0d2bch),a		;4035   ; ...0xD2BC a cero
	ld a,(0d2bdh)		;4038   ; la musica pedida (0xD2BD)
	call empieza_musica		;403b   ; la empieza
L_403E:
	jp L_448D		;403e   ; la musica, un cuadro

; ----------------------------------------------------------------------
; -----  Los efectos por el PSG (3 canales de 14 bytes en 0xE010; registro 7 en 0xE040)  -----
; ----------------------------------------------------------------------
repite:		; orden 0xFE: repite el tramo (ix+9 cuenta las vueltas; el byte siguiente, cuantas; detras, la direccion)
	inc hl			;4041   ; El limite del bucle
	ld a,(ix+009h)		;4042   ; las dadas
	inc a			;4045   ; una mas
	cp (hl)			;4046   ; ya estan todas
	jr z,L_405C		;4047
	jp m,L_404D		;4049   ; con 0: para siempre
	dec a			;404c
L_404D:
	ld (ix+009h),a		;404d   ; guardada
	inc hl			;4050
	ld a,(hl)			;4051   ; la direccion a la que se vuelve
	ld (ix+003h),a		;4052   ; +3
	inc hl			;4055
	ld a,(hl)			;4056
	ld (ix+004h),a		;4057   ; +4
	jr L_4065		;405a
L_405C:
	inc hl			;405c   ; se salta la direccion
	inc hl			;405d
	xor a			;405e   ; las vueltas a cero
	ld (ix+009h),a		;405f
	call avanza		;4062   ; y se sigue detras
L_4065:
	inc (ix+000h)		;4065   ; cuenta + 1, para leer ya
	jr L_40B8		;4068
mezclador:		; el bit del canal (C) en el registro 7 del PSG: D = 0 lo enciende (lo pone a 0), D = 1 lo apaga
	ld a,(0e040h)		;406a   ; el registro 7 como esta
	ld e,a			;406d
	ld a,c			;406e   ; C = el registro de tono alto (1, 3, 5)
	cp 001h		;406f
	jr z,L_4074		;4071
	dec a			;4073   ; el numero del canal (0, 2, 4)
L_4074:
	rlca			;4074   ; tres mas alla: el bit del ruido
	rlca			;4075
	rlca			;4076
	dec d			;4077   ; D = 1?
	jr z,L_407E		;4078
	cpl			;407a   ; D = 0: el bit a cero
	and e			;407b
	jr pon_mezclador		;407c
L_407E:
	or e			;407e   ; D = 1: el bit a uno
pon_mezclador:		; el registro 7 = A (y su copia en 0xE040)
	ld (0e040h),a		;407f   ; Queda apuntado
	ld e,a			;4082
	ld a,007h		;4083   ; registro 7
	jp 00093h		;4085   ; BIOS WRTPSG - Writes data to PSG-register
efectos:		; una vez por cuadro: los tres canales de efectos
	ld a,(0e040h)		;4088   ; el registro 7, otra vez
	call pon_mezclador		;408b
	ld c,001h		;408e   ; C = 1: el tono alto del canal A
	ld ix,0e010h		;4090   ; el canal A
	exx			;4094   ; los de recambio: B y DE
	ld b,003h		;4095   ; 3 canales
	ld de,00010h		;4097   ; Dieciseis bytes cada una
L_409A:
	exx			;409a
	ld a,(ix+002h)		;409b   ; +2: el efecto
	or a			;409e   ; 0: nada
	jr nz,L_40A6		;409f
	call apaga_la_voz_y_dejala_libre		;40a1   ; calla
	jr L_40A9		;40a4
L_40A6:
	call canal		;40a6   ; lo hace sonar
L_40A9:
	inc c			;40a9   ; el registro del canal siguiente
	inc c			;40aa
	exx			;40ab
	add ix,de		;40ac   ; IX + 14
	djnz L_409A		;40ae   ; los 3
	ret			;40b0
canal:		; un canal: bit 6 del efecto a cero, el tono encendido; luego como canal_sigue
	bit 6,a		;40b1   ; El bit 6 dice que ese canal es el del ruido
	ld d,001h		;40b3   ; D = 1: apagar (el bit del ruido)
	call z,mezclador		;40b5   ; Callar la voz
L_40B8:
	ld a,(ix+002h)		;40b8   ; Que pieza lleva esta voz
	or a			;40bb
	jp m,L_414F		;40bc   ; bit 7: con caida
	ld (ix+00bh),000h		;40bf   ; El destello, a cero
	dec (ix+000h)		;40c3   ; la cuenta
	ret nz			;40c6   ; aun suena la nota
lee_orden:		; la orden siguiente del canal: 0xFE repite, 0xFF fin, 0x20 envolvente, 0x2x duracion, 0x1x ruido, el resto nota
	ld l,(ix+003h)		;40c7   ; la posicion
	ld h,(ix+004h)		;40ca
	ld a,(hl)			;40cd   ; la orden
	cp 0feh		;40ce   ; 0xFE: repetir
	jp z,repite		;40d0
	jr nc,apaga_la_voz_y_dejala_libre		;40d3
	bit 7,(ix+002h)		;40d5   ; Con el bit 7 del estado, las ordenes son las de 0x419D
	jp nz,orden_caida		;40d9
	and 0f0h		;40dc   ; el nibble alto
	cp 020h		;40de   ; 0x2N: N es lo que dura la nota
	ld a,(hl)			;40e0
	jr nz,L_40EA		;40e1
	and 00fh		;40e3   ; x
	ld (ix+001h),a		;40e5   ; +1
	inc hl			;40e8   ; la orden siguiente
L_40E9:
	ld a,(hl)			;40e9
L_40EA:
	and 0f0h		;40ea   ; A 1...
	cp 010h		;40ec   ; 0x1x: ruido
	jr nz,L_4101		;40ee
	ld a,(hl)			;40f0   ; x...
	and 00fh		;40f1
	add a,a			;40f3   ; ...por 2
	ld e,a			;40f4
	ld a,006h		;40f5   ; registro 6: el periodo del ruido
	call 00093h		;40f7   ; BIOS WRTPSG - Writes data to PSG-register | Escribirlo
	ld d,000h		;40fa   ; D = 0: el ruido encendido
	call mezclador		;40fc   ; Y el ruido abre su canal
	inc hl			;40ff
	ld a,(hl)			;4100   ; la orden siguiente
L_4101:
	or a			;4101   ; 0: silencio
	jr nz,toca_la_nota		;4102
	ld b,a			;4104   ; volumen y periodo a cero
	ld d,a			;4105
	ld e,a			;4106
	jr L_4117		;4107
toca_la_nota:
	and 0f0h		;4109   ; la nota: nibble alto el volumen...
	ld b,a			;410b
	xor (hl)			;410c   ; ...nibble bajo el periodo alto
	ld d,a			;410d
	inc hl			;410e
	ld e,(hl)			;410f   ; y el periodo bajo
	ld a,(ix+00bh)		;4110   ; Hay destello en marcha?
	or a			;4113
	jp nz,L_426C		;4114
L_4117:
	call avanza		;4117   ; guarda la posicion
L_411A:
	ex de,hl			;411a   ; HL = el periodo
	call escribe_el_tono		;411b   ; al PSG
	ld a,b			;411e   ; el volumen...
	rrca			;411f   ; el volumen baja a los cuatro bits de abajo
	rrca			;4120
	rrca			;4121
	rrca			;4122
GUARDA_LA_DURACION:		; Deja lo que dura la nota en el contador, y tres mas en la cuenta del apagado
	ld h,a			;4123   ; H = el volumen
	ld a,(ix+00bh)		;4124   ; Con destello no se toca la envolvente
	or a			;4127
	jr nz,volumen_0		;4128
	ld e,(ix+001h)		;412a   ; La duracion de la nota...
	ld (ix+000h),e		;412d   ; ...arranca la cuenta
	ld a,(ix+00eh)		;4130   ; Y el ataque...
	add a,e			;4133
	ld (ix+008h),a		;4134   ; ...marca cuando empieza a bajar
	ld a,(ix+002h)		;4137
	or a			;413a
	jp m,volumen_0		;413b
	jr pon_volumen		;413e
apaga_la_voz_y_dejala_libre:
	ld d,001h		;4140   ; D = 1: apagar
	call mezclador		;4142
	xor a			;4145   ; La voz queda libre
	ld (ix+002h),a		;4146
	ld (ix+00bh),a		;4149
	ld h,a			;414c
	jr pon_volumen		;414d
L_414F:
	dec (ix+000h)		;414f   ; Un cuadro menos
	jp z,lee_orden		;4152   ; Se agoto: a por la orden siguiente
	ld a,(ix+00bh)		;4155   ; Con destello no hay envolvente
	or a			;4158
	jp nz,L_425E		;4159
	dec (ix+008h)		;415c   ; Bajar el volumen
	ld a,(ix+008h)		;415f
	cp (ix+000h)		;4162   ; Ha llegado al final de la nota?
	jr nz,L_4170		;4165
	ld e,a			;4167
	ld a,(ix+00fh)		;4168   ; El suelo de la envolvente
	cp e			;416b   ; Por debajo no se baja
	ld a,e			;416c
	jr nc,L_4173		;416d
	ret			;416f   ; ...no baja
L_4170:
	dec (ix+008h)		;4170   ; otra menos
L_4173:
	ld a,(ix+007h)		;4173   ; el volumen
	dec a			;4176   ; uno menos
	ret m			;4177   ; por debajo de 0: nada
	ld (ix+007h),a		;4178   ; guardado
volumen_0:		; volumen 0
	xor a			;417b
	ld h,a			;417c
pon_volumen:		; el volumen H al canal (registro 8 + el canal)
	ld a,c			;417d   ; el canal (1, 3, 5)...
	rrca			;417e   ; ...a 0, 1, 2
	add a,088h		;417f   ; + 8: el registro de volumen
	ld e,h			;4181   ; el volumen
	call 00093h		;4182   ; BIOS WRTPSG - Writes data to PSG-register | Escribirlo
	ld a,c			;4185
	cp 005h		;4186   ; Solo tras la ultima voz
	ret nz			;4188
	ld a,(0e041h)		;4189   ; Hay una pieza en cola?
	or a			;418c
	ret z			;418d
	ld b,a			;418e
	ld a,(ix+002h)		;418f
	cp 019h		;4192   ; Si es la 0x19, se deja
	ret z			;4194
	xor a			;4195
	ld (0e041h),a		;4196   ; Sacarla de la cola...
	ld a,b			;4199
	jp pide_efecto_ya		;419a   ; ...y pedirla
orden_caida:		; las ordenes de los efectos con caida: 0xDx la unidad de duracion, 0xFx el volumen, 0xEx (bit 3) desafina o la octava, y la nota
	ld a,(hl)			;419d   ; La orden
	and 0f0h		;419e
	cp 0d0h		;41a0   ; 0xDx: la unidad de duracion
	ld a,(hl)			;41a2
	jr nz,L_41AC		;41a3
	and 00fh		;41a5   ; x
	ld (ix+00ah),a		;41a7   ; +10
	inc hl			;41aa   ; la orden siguiente
	ld a,(hl)			;41ab
L_41AC:
	cp 0f0h		;41ac   ; 0xFx: el volumen
	jr c,L_41C8		;41ae
	and 00fh		;41b0   ; ...la envolvente
	ld (ix+006h),a		;41b2   ; +6
	inc hl			;41b5
	ld a,(hl)			;41b6
	and 0f0h		;41b7
	rrca			;41b9
	rrca			;41ba
	rrca			;41bb
	rrca			;41bc
	ld (ix+00eh),a		;41bd
	ld a,(hl)			;41c0
	and 00fh		;41c1
	ld (ix+00fh),a		;41c3
	inc hl			;41c6
	ld a,(hl)			;41c7
L_41C8:
	cp 0e0h		;41c8
	jr c,L_41E7		;41ca
	and 00fh		;41cc   ; Su nibble bajo
	bit 3,a		;41ce   ; El bit 3 lo enciende
	jr z,L_41E2		;41d0
	bit 0,a		;41d2   ; Y el bit 0...
	jr nz,L_41DB		;41d4
	ld (ix+00bh),a		;41d6   ; ...dice si es de subida...
	jr L_41E5		;41d9
L_41DB:
	xor a			;41db   ; ...o de bajada
	ld (ix+00bh),a		;41dc
	inc hl			;41df
	jr orden_caida		;41e0   ; otra orden
L_41E2:
	ld (ix+005h),a		;41e2   ; si no, +5: la octava
L_41E5:
	inc hl			;41e5
	ld a,(hl)			;41e6
L_41E7:
	and 00fh		;41e7   ; la nota: nibble bajo, cuantas unidades dura
	ld b,a			;41e9
	ld a,(ix+00ah)		;41ea   ; la unidad
	jr z,L_41F4		;41ed   ; 0: una
L_41EF:
	add a,(ix+00ah)		;41ef   ; por n
	djnz L_41EF		;41f2
L_41F4:
	ld (ix+001h),a		;41f4   ; +1: la duracion
	ld a,(hl)			;41f7
	call avanza		;41f8   ; guarda la posicion
	and 0f0h		;41fb   ; nibble alto: la nota (0-11; 12 silencio)
	rrca			;41fd   ; ...bajado a las unidades: el volumen
	rrca			;41fe
	rrca			;41ff
	rrca			;4200
	ld b,a			;4201
	ld a,(ix+00bh)		;4202   ; Hay destello en marcha?
	or a			;4205
	jr z,L_4226		;4206
	ld a,(ix+001h)		;4208
	ld (ix+000h),a		;420b
	ld a,b			;420e
	add a,a			;420f
	ld hl,04287h		;4210   ; la tabla de 0x4287
	add a,l			;4213   ; + 2 x A
	ld l,a			;4214
	jp nc,L_4219		;4215
	inc h			;4218
L_4219:
	ld e,(hl)			;4219   ; el puntero de la tabla...
	ld (ix+00ch),e		;421a   ; ...al +12 y +13 del canal
	inc hl			;421d
	ld d,(hl)			;421e
	ld (ix+00dh),d		;421f
	ex de,hl			;4222   ; y se sigue desde alli
	jp L_40E9		;4223
L_4226:
	ld a,b			;4226
	sub 00ch		;4227   ; 12: silencio, volumen 0
	jr z,L_422E		;4229
	ld a,(ix+006h)		;422b   ; si no, el volumen
L_422E:
	ld (ix+007h),a		;422e   ; +7: el de ahora
arma_la_nota:
	call GUARDA_LA_DURACION		;4231   ; la duracion y el volumen al PSG
	ld a,b			;4234
pon_el_periodo:
	ld hl,0427bh		;4235   ; el periodo de la nota (0x427B)
	add a,l			;4238
	ld l,a			;4239
	jp nc,L_423E		;423a
	inc h			;423d
L_423E:
	ld l,(hl)			;423e   ; ...a HL
	ld h,000h		;423f
	ld a,(ix+005h)		;4241   ; la octava
	or a			;4244   ; 0: la mas alta
	jr z,escribe_el_tono		;4245   ; La cero es la de la tabla
	ld b,a			;4247
baja_una_octava:
	add hl,hl			;4248   ; el periodo por 2, una vez por octava
	djnz baja_una_octava		;4249
escribe_el_tono:		; Escribe HL en el par de registros de tono del canal, el alto primero y el bajo despues.
	ld a,c			;424b   ; el registro alto
	ld e,h			;424c
	call 00093h		;424d   ; BIOS WRTPSG - Writes data to PSG-register | el byte alto del tono
	ld a,c			;4250   ; el registro bajo
	dec a			;4251
	ld e,l			;4252
	jp 00093h		;4253   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG
avanza:		; guarda HL + 1 como la posicion del canal (+3 y +4)
	inc hl			;4256
	ld (ix+003h),l		;4257
	ld (ix+004h),h		;425a
	ret			;425d
L_425E:
	ld l,(ix+00ch)		;425e   ; Por donde va el guion del destello
	ld h,(ix+00dh)		;4261
	ld a,(hl)			;4264
	cp 0ffh		;4265   ; El 0xFF lo cierra
	jr z,L_4276		;4267
	jp L_40E9		;4269   ; Y si no, seguir
L_426C:
	inc hl			;426c   ; Un paso mas
	ld (ix+00ch),l		;426d
	ld (ix+00dh),h		;4270
	jp L_411A		;4273
L_4276:
	ld h,000h		;4276
	jp pon_volumen		;4278

; ----------------------------------------------------------------------
; DATOS periodos_de_las_doce_notas: la octava mas alta; `pon_el_periodo`
;   (0x4235) indexa por nota y luego duplica el valor una vez por octava con
;   `add hl,hl`
;   0x427b..0x4287  (12 bytes)
DATA_periodos_de_las_doce_notas:
	defb 06bh,065h,05fh,05ah,055h,050h,04ch,047h,043h,040h,03ch,039h	; 427b  ke_ZUPLGC@<9

; ----------------------------------------------------------------------
; DATOS guiones_del_destello: cuatro punteros (0x428F, 0x4293, 0x42AC, 0x42C1)
;   que 0x4210 indexa, y los guiones de volumen a los que apuntan (los recorre
;   0x425E hasta su 0xFF)
;   0x4287..0x42e0  (89 bytes)
DATA_guiones_del_destello:
	defw 0428fh,04293h,042ach,042c1h	; 4287
	defw 0d010h,0ff00h,000b1h,00aa1h	; 428f
	defw 01591h,02081h,02a81h,03581h	; 4297
	defw 04081h,04a81h,05581h,06081h	; 429f
	defw 06a81h,07581h,0b1ffh,0a195h	; 42a7
	defw 0918ah,08180h,08175h,0816ah	; 42af
	defw 08160h,08155h,0814ah,08140h	; 42b7
	defw 0ff35h,000b2h,00aa2h,01592h	; 42bf
	defw 02082h,02a82h,03582h,04082h	; 42c7
	defw 04a82h,05582h,06082h,06a82h	; 42cf
	defw 07582h,08082h,08a82h,09582h	; 42d7
	defb 0ffh	; 42df

; ======================================================================
; CODIGO 0x42e0..0x4451  (369 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; -----  La orden de sonido  -----
; ----------------------------------------------------------------------
pide_efecto:		; la orden de sonido de efectos: con el bit 6 de 0xE002 a cero no hace nada; si no, a pide_efecto_a
	di			;42e0
	push hl			;42e1   ; HL se guarda
	ld hl,0e002h		;42e2   ; 0xE002, bit 6:
	bit 6,(hl)		;42e5   ; puesto por el juego
	jp z,L_4382		;42e7   ; a cero: nada
	jr pide_efecto_a		;42ea   ; puesto: el efecto
pide_efecto_ya:		; la misma peticion, sin mirar 0xE002
	di			;42ec
	push hl			;42ed
pide_efecto_a:		; guarda los registros
	push de			;42ee
	push bc			;42ef
	push af			;42f0
elige_el_canal:		; C = el efecto: por debajo del 0x13 una voz (0xE032), del 0x13 al 0x18 dos (0xE012), desde el 0x19 tres; el 0x11 se cambia por el 0x19 si 0xE041 lleva otro numero
	ld c,a			;42f1   ; C = el numero pedido
	ld b,002h		;42f2   ; B = 2 voces
	ld d,03fh		;42f4   ; 0x3F: seis bits
	ld hl,0e012h		;42f6   ; desde el canal de 0xE012
	and d			;42f9
	cp 013h		;42fa   ; por debajo del 0x13...
	jr c,efecto_de_una_voz		;42fc   ; ...a L_4305
	cp 019h		;42fe   ; del 0x13 al 0x18, dos voces
	jr c,mira_si_se_cuela		;4300
	inc b			;4302   ; desde el 0x19, tres
	jr mira_si_se_cuela		;4303
efecto_de_una_voz:		; por debajo del 0x13: una voz en 0xE032; el 0x11 con 0xE041 distinto de cero y del que suena pasa a ser el 0x19
	cp 011h		;4305   ; el 0x11...
	jr nz,L_4318		;4307
	ld a,(hl)			;4309   ; el que suena en 0xE012
	ld e,a			;430a
	ld a,(0e041h)		;430b   ; 0xE041
	or a			;430e   ; a cero: el 0x11 tal cual
	jr z,L_4318		;430f
	cp e			;4311   ; igual al que suena: tal cual
	jr z,L_4318		;4312
	ld a,019h		;4314   ; si no, el 0x19...
	jr elige_el_canal		;4316   ; ...y se elige otra vez
L_4318:
	ld l,032h		;4318   ; el canal de 0xE032
	dec b			;431a   ; una voz
mira_si_se_cuela:		; un efecto del 0x13 en adelante entra encima de uno menor; si no, solo si su numero no es menor que el que suena
	ld a,(hl)			;431b   ; el que suena en el canal
	and d			;431c   ; seis bits
	ld e,a			;431d
	cp 013h		;431e   ; el que suena es del 0x13 en adelante?
	jr c,L_4328		;4320   ; no: a comparar
	ld a,c			;4322   ; si, y el pedido...
	and d			;4323
	cp 013h		;4324   ; ...tambien lo es...
	jr nc,L_432D		;4326   ; ...entra
L_4328:
	ld a,c			;4328   ; el pedido
	and d			;4329   ; seis bits
	cp e			;432a   ; menor que el que suena...
	jr c,L_437F		;432b   ; ...no suena
L_432D:
	add a,a			;432d   ; 2 bytes por canal
	ld de,064dah		;432e   ; la tabla de los efectos
	add a,e			;4331
	ld e,a			;4332
	jp nc,L_4337		;4333
	inc d			;4336
L_4337:
	dec hl			;4337   ; HL = +0 del canal
	dec hl			;4338
L_4339:
	ld (hl),001h		;4339   ; +0: cuenta 1 (empieza ya)
	inc hl			;433b
	ld (hl),001h		;433c   ; +1: duracion 1
	inc hl			;433e
	ld (hl),c			;433f   ; +2: el sonido
	inc hl			;4340
	ld a,(de)			;4341   ; +3 y +4: la direccion de sus ordenes
	ld (hl),a			;4342
	inc hl			;4343
	inc de			;4344
	ld a,(de)			;4345
	ld (hl),a			;4346
	ld a,005h		;4347   ; +9...
	add a,l			;4349
	ld l,a			;434a
	jp nc,L_434F		;434b
	inc h			;434e
L_434F:
	xor a			;434f   ; ...a cero: las vueltas
	ld (hl),a			;4350
	ld a,007h		;4351
	add a,l			;4353
	ld l,a			;4354
	jp nc,L_4359		;4355
	inc h			;4358
L_4359:
	inc de			;4359   ; la entrada siguiente
	djnz L_4339		;435a   ; los canales del efecto
	ld a,c			;435c   ; el sonido
	cp 019h		;435d
	jp nz,L_4364		;435f
	ld a,025h		;4362
L_4364:
	cp 05ch		;4364
	jp nz,L_436B		;4366
	ld a,025h		;4369
L_436B:
	cp 025h		;436b
	jp z,L_4377		;436d
	bit 7,a		;4370   ; bit 7: musica
	jp z,L_437F		;4372   ; si no, ya esta
	and 07fh		;4375   ; el numero de la musica
L_4377:
	ld (0d2bdh),a		;4377   ; 0xD2BD
	ld a,001h		;437a   ; 0xD2BC = 1: pedida
	ld (0d2bch),a		;437c
L_437F:
	pop af			;437f
	pop bc			;4380
	pop de			;4381
L_4382:
	pop hl			;4382
	ei			;4383   ; interrupciones abiertas
	ret			;4384
empieza_musica:		; A = la musica: copia su cabecera (18 bytes, tabla 0x5568) a 0xD282 y pone en marcha los canales que marca su primer byte (bit 7 el canal 0xD000 ... bit 0 el 0xD1C0)
	ld c,a			;4385
	ld hl,0d281h		;4386   ; 0xD281: la musica
	ld (hl),c			;4389   ; el sonido que arranca
	ld hl,05568h		;438a   ; la tabla de las musicas
	ld a,c			;438d   ; 2 bytes por musica
	add a,c			;438e
	ld e,a			;438f
	ld d,000h		;4390
	add hl,de			;4392
	ld e,(hl)			;4393   ; la direccion de su cabecera
	inc hl			;4394
	ld d,(hl)			;4395
	ex de,hl			;4396   ; HL = la cabecera
	ld de,0d282h		;4397   ; a 0xD282
	ld bc,00012h		;439a   ; 18 bytes: los canales, la prioridad y 8 direcciones
	ldir		;439d
	ld ix,0d284h		;439f   ; IX = la primera direccion
	ld hl,0d282h		;43a3   ; bit 7: el canal 0xD000
	bit 7,(hl)		;43a6   ; bit 7: el canal 1 (0xD000)
	jr z,L_43B6		;43a8
	inc hl			;43aa   ; la prioridad
	ld a,(hl)			;43ab
	ld hl,0d001h		;43ac   ; el canal
	call pon_canal		;43af   ; lo pone en marcha
	inc ix		;43b2   ; la direccion siguiente
	inc ix		;43b4
L_43B6:
	ld hl,0d282h		;43b6   ; bit 6: el canal 0xD040
	bit 6,(hl)		;43b9   ; bit 6: el canal 2 (0xD040)
	jr z,L_43C9		;43bb
	inc hl			;43bd
	ld a,(hl)			;43be
	ld hl,0d041h		;43bf
	call pon_canal		;43c2   ; canal_nuevo: si la prioridad A no es menor que la del canal (HL), el canal toma el sonido: su prioridad, su numero, la partitura de IX y los 60 bytes de arranque de 0x4451
	inc ix		;43c5
	inc ix		;43c7
L_43C9:
	ld hl,0d282h		;43c9   ; bit 5: el canal 0xD080
	bit 5,(hl)		;43cc
	jr z,L_43DC		;43ce
	inc hl			;43d0
	ld a,(hl)			;43d1
	ld hl,0d081h		;43d2
	call pon_canal		;43d5   ; canal_nuevo: si la prioridad A no es menor que la del canal (HL), el canal toma el sonido: su prioridad, su numero, la partitura de IX y los 60 bytes de arranque de 0x4451
	inc ix		;43d8
	inc ix		;43da
L_43DC:
	ld hl,0d282h		;43dc   ; bit 4: el canal 0xD0C0
	bit 4,(hl)		;43df   ; bit 4: el canal 4 (0xD0C0)
	jr z,L_43EF		;43e1
	inc hl			;43e3
	ld a,(hl)			;43e4
	ld hl,0d0c1h		;43e5
	call pon_canal		;43e8   ; canal_nuevo: si la prioridad A no es menor que la del canal (HL), el canal toma el sonido: su prioridad, su numero, la partitura de IX y los 60 bytes de arranque de 0x4451
	inc ix		;43eb
	inc ix		;43ed
L_43EF:
	ld hl,0d282h		;43ef   ; bit 3: el canal 0xD100
	bit 3,(hl)		;43f2   ; bit 3: el canal 5 (0xD100)
	jr z,L_4402		;43f4
	inc hl			;43f6
	ld a,(hl)			;43f7
	ld hl,0d101h		;43f8
	call pon_canal		;43fb   ; canal_nuevo: si la prioridad A no es menor que la del canal (HL), el canal toma el sonido: su prioridad, su numero, la partitura de IX y los 60 bytes de arranque de 0x4451
	inc ix		;43fe
	inc ix		;4400
L_4402:
	ld hl,0d282h		;4402   ; bit 2: el canal 0xD140
	bit 2,(hl)		;4405
	jr z,L_4415		;4407
	inc hl			;4409
	ld a,(hl)			;440a
	ld hl,0d141h		;440b
	call pon_canal		;440e   ; canal_nuevo: si la prioridad A no es menor que la del canal (HL), el canal toma el sonido: su prioridad, su numero, la partitura de IX y los 60 bytes de arranque de 0x4451
	inc ix		;4411
	inc ix		;4413
L_4415:
	ld hl,0d282h		;4415   ; bit 1: el canal 0xD180
	bit 1,(hl)		;4418
	jr z,L_4428		;441a
	inc hl			;441c
	ld a,(hl)			;441d
	ld hl,0d181h		;441e
	call pon_canal		;4421   ; canal_nuevo: si la prioridad A no es menor que la del canal (HL), el canal toma el sonido: su prioridad, su numero, la partitura de IX y los 60 bytes de arranque de 0x4451
	inc ix		;4424
	inc ix		;4426
L_4428:
	ld hl,0d282h		;4428   ; bit 0: el canal 0xD1C0
	bit 0,(hl)		;442b
	ret z			;442d
	inc hl			;442e
	ld a,(hl)			;442f
	ld hl,0d1c1h		;4430
pon_canal:		; el canal HL (+1) con la prioridad A: si la que tiene es mayor, nada; si no, la musica, la prioridad, la direccion (IX) y el resto como en 0x4451
	ld b,(hl)			;4433   ; la prioridad de ahora
	ex de,hl			;4434   ; DE = el canal + 1
	ld (de),a			;4435   ; +1: la prioridad
	dec de			;4436   ; el byte de antes...
	ld hl,0d281h		;4437   ; la musica...
	ld a,(hl)			;443a   ; ...el numero de sonido
	ld (de),a			;443b   ; ...+0
	inc de			;443c   ; el canal + 2
	inc de			;443d
	ld a,(ix+000h)		;443e   ; +2 y +3: la direccion de sus notas
	ld (de),a			;4441
	inc de			;4442
	ld a,(ix+001h)		;4443   ; alto
	ld (de),a			;4446
	inc de			;4447
	ld hl,04451h		;4448   ; el resto del canal...
	ld bc,0003ch		;444b   ; ...60 bytes
	ldir		;444e
	ret			;4450

; ----------------------------------------------------------------------
; DATOS canal_inicial: como empieza un canal: los 60 bytes de +4 a +0x3F
;   0x4451..0x448d  (60 bytes)
DATA_canal_inicial:
	defb 001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 4451  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 4461  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 4471  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 4481  ............

; ======================================================================
; CODIGO 0x448d..0x45ba  (301 bytes)
; ======================================================================


L_448D:
	ld hl,0d280h		;448d   ; 0xD280: como va la musica
	bit 1,(hl)		;4490   ; bit 1: solo un canal
	jp nz,solo_un_canal		;4492
	ld a,(0d280h)		;4495   ; en pausa...
	bit 0,a		;4498   ; bit 0...
	call nz,L_4C4E		;449a   ; ...0x4C4E
	ld a,001h		;449d   ; el canal 1...
	ld (0d299h),a		;449f   ; guarda el bit del canal que se esta tocando
	ld ix,0d000h		;44a2   ; ...0xD000
	call canal_nada		;44a6   ; (los tres primeros no hacen nada: 0x4509 es un ret)
	ld a,002h		;44a9   ; el canal 2: 0xD040
	ld (0d299h),a		;44ab   ; guarda el bit del canal que se esta tocando
	ld ix,0d040h		;44ae
	call canal_nada		;44b2   ; canal_del_cuadro: si el canal suena, un paso (0x4522)
	ld a,004h		;44b5   ; el canal 4: 0xD080
	ld (0d299h),a		;44b7   ; guarda el bit del canal que se esta tocando
	ld ix,0d080h		;44ba
	call canal_nada		;44be   ; canal_del_cuadro: si el canal suena, un paso (0x4522)
	ld a,008h		;44c1   ; el canal 8: 0xD0C0, el primero del SCC
	ld (0d299h),a		;44c3   ; guarda el bit del canal que se esta tocando
	ld ix,0d0c0h		;44c6
	call canal_musica		;44ca   ; un cuadro del canal
	ld a,010h		;44cd   ; 0x10: 0xD100
	ld (0d299h),a		;44cf   ; guarda el bit del canal que se esta tocando
	ld ix,0d100h		;44d2
	call canal_musica		;44d6   ; canal_del_cuadro: si el canal suena, un paso (0x4522)
	ld a,020h		;44d9   ; 0x20: 0xD140
	ld (0d299h),a		;44db   ; guarda el bit del canal que se esta tocando
	ld ix,0d140h		;44de
	call canal_musica		;44e2   ; canal_del_cuadro: si el canal suena, un paso (0x4522)
	ld a,040h		;44e5   ; 0x40: 0xD180
	ld (0d299h),a		;44e7   ; guarda el bit del canal que se esta tocando
	ld ix,0d180h		;44ea
	call canal_musica		;44ee   ; canal_del_cuadro: si el canal suena, un paso (0x4522)
	ld a,080h		;44f1   ; 0x80: 0xD1C0
	ld (0d299h),a		;44f3   ; guarda el bit del canal que se esta tocando
	ld ix,0d1c0h		;44f6
	call canal_musica		;44fa   ; canal_del_cuadro: si el canal suena, un paso (0x4522)
	call L_5147		;44fd   ; todo al SCC
	ret			;4500
canal_musica:		; si el canal tiene musica (+0), un cuadro suyo
	ld a,(ix+000h)		;4501   ; lee el sonido del canal (0: callado; 0x443B)
	or a			;4504   ; 0: parado
	call nz,cuadro_canal		;4505
	ret			;4508
canal_nada:		; `ret`: los canales 0xD000, 0xD040 y 0xD080 no suenan en esta imagen
	ret			;4509
solo_un_canal:		; 0xD280 con el bit 1: solo el canal 0xD0C0, el registro de canales del SCC a 0xBF y la salida
	ld a,008h		;450a   ; el canal 8
	ld (0d299h),a		;450c   ; guarda el bit del canal que se esta tocando
	ld ix,0d0c0h		;450f
	call canal_musica		;4513   ; canal_del_cuadro: si el canal suena, un paso (0x4522)
	ld a,0bfh		;4516   ; 0xBF
	ld (0d298h),a		;4518   ; a 0xD298
	call L_4DF2		;451b   ; sin_envolvente_psg: 0xD29C = 0 y el canal sin envolvente
	call L_5147		;451e   ; todo al SCC
	ret			;4521
cuadro_canal:		; la cuenta de la nota (+4); al acabar, lee las ordenes desde +2/+3
	dec (ix+004h)		;4522   ; la cuenta
	jp nz,efectos_nota		;4525   ; aun suena: los efectos de la nota
	ld l,(ix+002h)		;4528   ; la posicion
	ld h,(ix+003h)		;452b   ; lee por donde va la partitura (alto)
lee_musica:		; 0xFF fin, 0xD0-0xFE una orden (tablas 0x4D20 y 0x4FEA); si no, la nota segun el modo (+9: bit 0 normal, bit 1, bits 2-4)
	ld a,(hl)			;452e   ; el byte de la partitura
	cp 0ffh		;452f   ; 0xFF: fin
	jp z,para_canal		;4531   ; calla_canal: calla el canal IX
	cp 0d0h		;4534   ; 0xD0 en adelante: orden
	jr c,L_453F		;4536
	call orden		;4538
	inc hl			;453b   ; la siguiente
	jp lee_musica		;453c
L_453F:
	bit 0,(ix+009h)		;453f   ; +9 bit 0
	jp nz,nota		;4543   ; bit 0: el PSG con la nota en la cifra alta
	bit 1,(ix+009h)		;4546   ; +9 bit 1
	jp nz,nota_modo_1		;454a   ; nota_scc: la nota del SCC segun IX+0D: 0 un silencio, 1 solo el volumen, 2 nota y volumen, 3 nota sola
	ld a,(ix+009h)		;454d   ; +9 bits 2-4
	and 01ch		;4550
	jp nz,nota_bateria		;4552   ; nota_bateria: la bateria: su guion segun la octava (0x4677) y su primera nota
	ret			;4555   ; ninguno: no lee
nota:		; nibble bajo: la duracion en unidades (+0x14); nibble alto: la nota (0-11), o 12 en adelante silencio
	ld a,(hl)			;4556   ; la cifra baja: la duracion
	and 00fh		;4557
	ld b,a			;4559
	ld a,(ix+014h)		;455a   ; la unidad
	jr z,L_4563		;455d   ; 0: una
	ld e,a			;455f   ; duracion x tempo, con el acarreo al byte alto
L_4560:
	add a,e			;4560   ; por n
	djnz L_4560		;4561
L_4563:
	ld (ix+004h),a		;4563   ; +4: la cuenta
	ld a,(hl)			;4566   ; la cifra alta: la nota
	and 0f0h		;4567   ; la nota...
	rrca			;4569
	rrca			;456a
	rrca			;456b
	rrca			;456c
	call avanza_m		;456d   ; guarda la posicion
	bit 7,(ix+009h)		;4570   ; +9 bit 7: solo la duracion
	ret nz			;4574   ; con el bit 7 (una lista) no hay periodo
	cp 00ch		;4575   ; 12 en adelante: silencio
	jr nc,silencio		;4577
	ld hl,045bah		;4579   ; el periodo de la nota (0x45BA)
	ld e,a			;457c   ; la nota en la tabla
	ld d,000h		;457d
	add hl,de			;457f
	ld l,(hl)			;4580   ; a HL
	ld h,000h		;4581   ; HL = el periodo de la octava mas alta
	ld a,(ix+016h)		;4583   ; +0x16: la octava
	or a			;4586   ; la octava 0: tal cual
	jr z,L_458D		;4587   ; 0: la mas alta
	ld b,a			;4589
L_458A:
	add hl,hl			;458a   ; por 2, una vez por octava
	djnz L_458A		;458b
L_458D:
	ld (ix+010h),l		;458d   ; +0x10 y +0x11: el periodo
	ld (ix+011h),h		;4590   ; guarda el divisor de la nota (alto)
	ld e,(ix+015h)		;4593   ; +0x15: el volumen
	ld a,(0d280h)		;4596   ; 0xD280 bits 0 y 4...
	and 011h		;4599
	call nz,baja_por_fundido		;459b   ; ...0x4CAE lo cambia
	ld (ix+012h),e		;459e   ; +0x12: el volumen de la nota
	ld a,(ix+00dh)		;45a1   ; +0x0D: los bits 0-3 a cero...
	and 0f0h		;45a4
	ld (ix+00dh),a		;45a6   ; guarda las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
	set 1,(ix+00dh)		;45a9   ; ...y el bit 1: nota
	call empieza_nota		;45ad   ; la nota empieza
	ret			;45b0
silencio:		; +0x0D: los bits 0-3 a cero
	ld a,(ix+00dh)		;45b1   ; lee las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
	and 0f0h		;45b4
	ld (ix+00dh),a		;45b6   ; guarda las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
	ret			;45b9

; ----------------------------------------------------------------------
; DATOS notas_scc: el periodo de las 12 notas de la octava mas alta en el SCC
;   (y uno mas)
;   0x45ba..0x45c7  (13 bytes)
DATA_notas_scc:
	defb 06ah,064h,05eh,059h,054h,04fh,04ah,046h,042h,03fh,03bh,038h,035h	; 45ba  jd^YTOJFB?.85

; ======================================================================
; CODIGO 0x45c7..0x4b4f  (1416 bytes)
; ======================================================================


nota_modo_1:		; +9 bit 1: segun +0x0D bits 0-1 (0 solo la duracion; 1 volumen en el nibble bajo; 2-3 con periodo de 12 bits, o solo el bajo, o volumen y periodo alto, segun +0x0E bits 5-6)
	ld a,(ix+00dh)		;45c7   ; el SCC: IX+0D & 3
	and 003h		;45ca   ; +0x0D bits 0-1
	jr z,L_4631		;45cc   ; 0: solo la duracion
	cp 001h		;45ce   ; 1: volumen
	jr z,L_4608		;45d0
	ld a,(hl)			;45d2   ; el byte de la nota
	bit 6,(ix+00eh)		;45d3   ; +0x0E bit 6: el byte es el periodo bajo
	jr nz,L_45F4		;45d7
	bit 5,(ix+00eh)		;45d9   ; +0x0E bit 5: volumen y periodo alto
	jr nz,L_45F9		;45dd
	and 0f0h		;45df   ; nibble alto: el volumen; bajo: el periodo alto
	ld b,a			;45e1
	xor (hl)			;45e2   ; ...la baja el periodo alto
	ld d,a			;45e3
	inc hl			;45e4   ; el periodo bajo
	ld a,(hl)			;45e5   ; y el byte siguiente, el bajo
	ld (ix+010h),a		;45e6   ; +0x10
	ld (ix+011h),d		;45e9   ; +0x11
	ld a,b			;45ec   ; el volumen...
	rrca			;45ed
	rrca			;45ee
	rrca			;45ef
	rrca			;45f0
	ld b,a			;45f1   ; ...a B
	jr L_460C		;45f2
L_45F4:
	ld (ix+010h),a		;45f4   ; +0x10
	jr L_4620		;45f7
L_45F9:
	and 0f0h		;45f9   ; el volumen...
	rrca			;45fb
	rrca			;45fc
	rrca			;45fd
	rrca			;45fe
	ld b,a			;45ff
	ld a,(hl)			;4600   ; el periodo alto...
	and 00fh		;4601
	ld (ix+011h),a		;4603   ; ...+0x11
	jr L_460C		;4606
L_4608:
	ld a,(hl)			;4608   ; el volumen, nibble bajo
	and 00fh		;4609
	ld b,a			;460b
L_460C:
	ld a,(0d299h)		;460c   ; el canal de turno
	cp 008h		;460f   ; los del PSG (1, 2, 4)...
	jr nc,L_461B		;4611
	bit 2,(ix+00dh)		;4613   ; ...con +0x0D bit 2...
	jr z,L_461B		;4617
	ld b,010h		;4619   ; ...volumen 16 (envolvente)
L_461B:
	inc b			;461b   ; + 2
	inc b			;461c
	ld (ix+012h),b		;461d   ; +0x12: el volumen de la nota
L_4620:
	ld e,(ix+012h)		;4620   ; el volumen
	ld a,(0d280h)		;4623   ; 0xD280 bits 0 y 4...
	and 011h		;4626
	call nz,baja_por_fundido		;4628   ; ...0x4CAE lo cambia
	ld (ix+012h),e		;462b   ; guarda el volumen de la nota
	call empieza_nota		;462e   ; la nota empieza
L_4631:
	bit 7,(ix+009h)		;4631   ; +9 bit 7: solo la duracion
	ret nz			;4635
	call avanza_m		;4636   ; guarda la posicion
	ld a,(ix+013h)		;4639   ; +0x13: la duracion...
	ld (ix+004h),a		;463c   ; ...a la cuenta
	ret			;463f
nota_bateria:		; +9 bits 2-4: la nota elige una secuencia de la tabla de 0x4677; se lee como musica (+9 bit 1) y se vuelve detras (+0x17/+0x18)
	set 7,(ix+009h)		;4640   ; +9 bit 7: solo la duracion
	call nota		;4644   ; la duracion y la nota
	ld b,a			;4647   ; B = la nota
	call tabla_bateria		;4648   ; HL = la tabla
	ld a,b			;464b   ; 2 bytes por nota
	add a,a			;464c
	ld e,a			;464d
	ld d,000h		;464e
	add hl,de			;4650
	ld e,(hl)			;4651   ; la direccion de su secuencia
	inc hl			;4652
	ld d,(hl)			;4653
	ex de,hl			;4654   ; HL = el guion
	ld a,(hl)			;4655   ; su primer byte
L_4656:
	set 1,(ix+009h)		;4656   ; +9 bit 1: se lee como musica
	call lee_musica		;465a   ; la lee
	res 1,(ix+009h)		;465d   ; fuera el bit 1...
	res 7,(ix+009h)		;4661   ; ...y el 7
	ld a,(ix+013h)		;4665   ; la duracion...
	ld (ix+019h),a		;4668   ; ...+0x19
	inc hl			;466b   ; por donde va el guion
	ld (ix+017h),l		;466c   ; +0x17/+0x18: donde se sigue
	ld (ix+018h),h		;466f   ; guarda por donde va el guion de bateria (alto)
	set 0,(ix+00eh)		;4672   ; +0x0E bit 0: dentro de una secuencia
	ret			;4676
tabla_bateria:		; HL = la tabla de secuencias: por +9 (bit 2, 3 o 4) y +0x29 (0 o 1)
	bit 2,(ix+009h)		;4677   ; +9 bit 2
	jp nz,L_468C		;467b
	bit 3,(ix+009h)		;467e   ; +9 bit 3
	jp nz,tabla_b3		;4682
	bit 4,(ix+009h)		;4685   ; +9 bit 4
	jp nz,tabla_b4		;4689
L_468C:
	ld a,(ix+029h)		;468c   ; +0x29
	cp 000h		;468f   ; la octava 0
	jp z,tabla_b2_0		;4691
	cp 001h		;4694   ; la 1
	jp z,tabla_b2_1		;4696
tabla_b2_0:		; 0x55FC
	ld hl,055fch		;4699
	ret			;469c
tabla_b2_1:		; 0x56E3
	ld hl,056e3h		;469d
	ret			;46a0
tabla_b3:		; +9 bit 3, por +0x29
	ld a,(ix+029h)		;46a1   ; lee la octava, para elegir el guion de bateria
	cp 000h		;46a4   ; la octava 0
	jp z,tabla_b3_0		;46a6
	cp 001h		;46a9   ; la 1
	jp z,tabla_b3_1		;46ab
tabla_b3_0:		; 0x57D1
	ld hl,057d1h		;46ae
	ret			;46b1
tabla_b3_1:		; 0x57EA
	ld hl,057eah		;46b2
	ret			;46b5
tabla_b4:		; +9 bit 4, por +0x29
	ld a,(ix+029h)		;46b6   ; lee la octava, para elegir el guion de bateria
	cp 000h		;46b9   ; la octava 0
	jp z,tabla_b4_0		;46bb
	cp 001h		;46be   ; la 1
	jp z,tabla_b4_1		;46c0
tabla_b4_0:		; 0x5803
	ld hl,05803h		;46c3
	ret			;46c6
tabla_b4_1:		; 0x5803 (la misma)
	ld hl,05803h		;46c7
	ret			;46ca
avanza_m:		; guarda HL + 1 como la posicion (+2 y +3)
	inc hl			;46cb
	ld (ix+002h),l		;46cc   ; guarda por donde va la partitura (bajo)
	ld (ix+003h),h		;46cf   ; guarda por donde va la partitura (alto)
	ret			;46d2
empieza_nota:		; pone a cero los efectos de la nota (+0x1D, +0x1E, +0x1F, +0x20, +0x31, +0x33 y varios bits de +0x0E, +0x0F, +0x30, +0x3C) y el volumen (+0x0C)
	call periodo_actual		;46d3   ; la forma de onda
	res 4,(ix+00eh)		;46d6   ; +0x0E bit 4 fuera
	bit 4,(ix+03ch)		;46da   ; +0x3C bit 4...
	jp z,L_46E5		;46de
	set 6,(ix+03ch)		;46e1   ; ...pasa a bit 6
L_46E5:
	res 5,(ix+03ch)		;46e5   ; +0x3C bit 5 fuera
	ld a,(ix+00fh)		;46e9   ; +0x0F: fuera los bits 3 y 5
	and 0d7h		;46ec
	ld (ix+00fh),a		;46ee   ; guarda las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	xor a			;46f1   ; A = 0
	ld (ix+01dh),a		;46f2   ; +0x1D
	ld (ix+01eh),a		;46f5   ; +0x1E
	ld (ix+031h),a		;46f8   ; +0x31
	ld (ix+033h),a		;46fb   ; +0x33
	res 6,(ix+030h)		;46fe   ; +0x30 bit 6
	res 7,(ix+030h)		;4702   ; +0x30 bit 7
	res 7,(ix+00dh)		;4706   ; +0x0D bit 7
	res 5,(ix+030h)		;470a   ; +0x30 bit 5
	res 3,(ix+030h)		;470e   ; +0x30 bit 3
	ld (ix+01fh),a		;4712   ; +0x1F
	ld (ix+020h),a		;4715   ; +0x20
	set 2,(ix+00fh)		;4718   ; +0x0F bit 2
	ld a,(ix+012h)		;471c   ; el volumen de la nota
	bit 7,(ix+00eh)		;471f   ; +0x0E bit 7: menos +0x15
	jr z,L_472C		;4723
	ld e,(ix+015h)		;4725
	sub e			;4728
	call m,cero		;4729   ; si sale negativo, 0
L_472C:
	ld (ix+00ch),a		;472c   ; +0x0C: el volumen
	set 1,(ix+030h)		;472f   ; +0x30 bit 1
	ld a,(0d299h)		;4733   ; el canal de turno
	cp 008h		;4736   ; los del PSG...
	jr nc,L_473F		;4738
	bit 2,(ix+00dh)		;473a   ; ...con envolvente: ya esta
	ret nz			;473e   ; ...no
L_473F:
	bit 0,(ix+030h)		;473f   ; +0x30 bit 0
	jr z,L_4752		;4743
	res 2,(ix+030h)		;4745   ; fuera +0x30 bits 2 y 1...
	res 1,(ix+030h)		;4749   ; pone a cero el bit 1 de las marcas IX+30 (la envolvente: ataque, bajada, segunda envolvente)
	res 2,(ix+00fh)		;474d   ; ...y +0x0F bit 2
	ret			;4751
L_4752:
	bit 1,(ix+00fh)		;4752   ; +0x0F bit 1
	ret z			;4756
	ld a,(ix+025h)		;4757   ; +0x25...
	ld (ix+00ch),a		;475a   ; ...al volumen
	res 2,(ix+00fh)		;475d   ; +0x0F bit 2 fuera
	ret			;4761
cero:		; A = 0
	xor a			;4762
	ret			;4763
efectos_nota:		; mientras suena la nota, cada cuadro: dentro de una secuencia, su paso; si no, segun los bits: +0x3C bit 4 deslizamiento, +0x0E bit 2 vibrato, +0x0F bit 0 y bit 6 el volumen, +0x0D bit 6 0x4AF1
	bit 0,(ix+00eh)		;4764   ; +0x0E bit 0: secuencia
	jp nz,paso_secuencia		;4768   ; golpe_de_bateria: la bateria: al acabar la cuenta del golpe, el siguiente del guion
	bit 4,(ix+03ch)		;476b   ; +0x3C bit 4
	call nz,deslizamiento		;476f   ; deslizamiento
	bit 2,(ix+00eh)		;4772   ; +0x0E bit 2
	call nz,vibrato		;4776   ; vibrato
	bit 0,(ix+00fh)		;4779   ; +0x0F bit 0
	call nz,envolvente		;477d   ; volumen (envolvente)
	bit 6,(ix+00fh)		;4780   ; +0x0F bit 6
	call nz,envolvente_2		;4784   ; volumen (la otra envolvente)
	bit 6,(ix+00dh)		;4787   ; +0x0D bit 6
	call nz,cambia_onda		;478b
	ret			;478e
paso_secuencia:		; la cuenta de la secuencia (+0x19); al acabar, la nota siguiente de la secuencia (+0x17/+0x18); con 0xFF, fin
	dec (ix+019h)		;478f   ; la cuenta
	ret nz			;4792   ; aun no
	ld l,(ix+017h)		;4793   ; la posicion en la secuencia
	ld h,(ix+018h)		;4796   ; lee por donde va el guion de bateria (alto)
	ld a,(hl)			;4799   ; el byte
	cp 0ffh		;479a   ; 0xFF: fin
	jr z,fin_secuencia		;479c
	set 7,(ix+009h)		;479e   ; +9 bit 7: solo la duracion
	call L_4656		;47a2   ; la nota siguiente
	ret			;47a5
fin_secuencia:		; fuera de la secuencia: volumen 0 y +0x0D bits 0-3 a cero
	res 0,(ix+00eh)		;47a6   ; +0x0E bit 0 fuera
	xor a			;47aa   ; volumen y modo a 0
	ld (ix+00ch),a		;47ab   ; volumen 0
	ld a,(ix+00dh)		;47ae   ; +0x0D bits 0-3...
	and 0f0h		;47b1
	ld (ix+00dh),a		;47b3   ; ...a cero
	ret			;47b6
periodo_actual:		; +0x0A/+0x0B = el periodo (+0x10/+0x11), mas +0x26 si +0x0E bit 1
	ld e,(ix+010h)		;47b7   ; el periodo
	ld d,(ix+011h)		;47ba   ; lee el divisor de la nota (alto)
	bit 1,(ix+00eh)		;47bd   ; +0x0E bit 1: desplazado
	jr z,L_47CB		;47c1
	ld a,(ix+026h)		;47c3   ; + 0x26
	add a,e			;47c6
	ld e,a			;47c7
	jr nc,L_47CB		;47c8
	inc d			;47ca
L_47CB:
	ld (ix+00ah),e		;47cb   ; al de ahora
	ld (ix+00bh),d		;47ce   ; guarda el periodo (alto)
	ret			;47d1
vibrato:		; +0x1E cuenta cuadros: la primera vez espera +0x1A (si +0x0E bit 3), luego cada +0x1B cuadros suma y resta por turnos +0x1C al periodo de ahora
	inc (ix+01eh)		;47d2   ; un cuadro mas
	ld a,(ix+01eh)		;47d5   ; lee la cuenta del vibrato
	ld b,(ix+00eh)		;47d8   ; +0x0E
	bit 4,b		;47db   ; bit 4: ya paso la espera
	jr nz,L_47F1		;47dd
	bit 3,b		;47df   ; bit 3: con espera
	jr z,L_47F1		;47e1
	cp (ix+01ah)		;47e3   ; la espera
	ret nz			;47e6
	ld (ix+01eh),000h		;47e7   ; a cero
	set 4,(ix+00eh)		;47eb   ; espera pasada
	jr L_47F5		;47ef
L_47F1:
	cp (ix+01bh)		;47f1   ; cada +0x1B cuadros
	ret nz			;47f4
L_47F5:
	ld e,(ix+00ah)		;47f5   ; el periodo de ahora
	ld d,(ix+00bh)		;47f8   ; lee el periodo (alto)
	ld b,(ix+01ch)		;47fb   ; cuanto
	ld a,(ix+01dh)		;47fe   ; +0x1D: arriba o abajo, por turnos
	cpl			;4801   ; el vibrato va y viene
	ld (ix+01dh),a		;4802   ; guarda hacia donde va el vibrato
	and a			;4805
	ld a,e			;4806   ; sube o baja el periodo
	jr nz,L_4810		;4807
	add a,b			;4809   ; suma
	ld e,a			;480a
	jr nc,L_4815		;480b
	inc d			;480d
	jr L_4815		;480e
L_4810:
	sub b			;4810   ; resta
	ld e,a			;4811
	jr nc,L_4815		;4812
	dec d			;4814
L_4815:
	ld (ix+00ah),e		;4815   ; guardado
	ld (ix+00bh),d		;4818   ; guarda el periodo (alto)
	ld (ix+01eh),000h		;481b   ; la cuenta a cero
	ret			;481f
envolvente:		; el volumen de ahora (+0x0C) por la envolvente; los canales del PSG con envolvente del PSG no
	ld a,(0d299h)		;4820   ; el canal de turno
	cp 008h		;4823   ; los del PSG...
	jr nc,L_482C		;4825
	bit 2,(ix+00dh)		;4827   ; ...con envolvente
	ret nz			;482b   ; los del PSG, si no llevan envolvente
L_482C:
	call paso_envolvente		;482c   ; la envolvente
	ld (ix+00ch),e		;482f   ; el volumen nuevo
	ret			;4832
paso_envolvente:		; E = el volumen; +0x1F cuenta los cuadros de la fase; las fases por +0x0F (bits 2, 3, 4, 5) y +0x30 (bits 1, 2)
	ld e,(ix+00ch)		;4833   ; el volumen de ahora
	inc (ix+01fh)		;4836   ; un cuadro mas
	ld b,(ix+01fh)		;4839   ; B = los de la fase
	ld a,(ix+024h)		;483c   ; +0x24: cuando se suelta
	cp (ix+004h)		;483f   ; comparado con lo que queda de nota
	call nc,a_suelta		;4842   ; a la fase final
	bit 5,(ix+00fh)		;4845   ; +0x0F bit 5: fase final
	jp nz,suelta		;4849
	bit 3,(ix+00fh)		;484c   ; +0x0F bit 3
	jr nz,sostiene		;4850
	bit 2,(ix+00fh)		;4852   ; +0x0F bit 2
	jr nz,baja		;4856
	bit 1,(ix+030h)		;4858   ; +0x30 bit 1: subida
	jr nz,sube		;485c
	bit 2,(ix+030h)		;485e   ; +0x30 bit 2
	jr nz,sube_a		;4862
	ld a,(ix+035h)		;4864   ; baja +0x35...
	ld d,a			;4867
	ld a,e			;4868   ; ...del volumen
	sub d			;4869
	jp c,L_4873		;486a   ; no por debajo de +0x34
	cp (ix+034h)		;486d
	jp nc,L_4876		;4870
L_4873:
	ld a,(ix+034h)		;4873   ; el minimo
L_4876:
	ld e,a			;4876   ; E = el volumen
	ld a,b			;4877   ; a los +0x25 cuadros...
	cp (ix+025h)		;4878
	ret nz			;487b
	set 2,(ix+030h)		;487c   ; ...+0x30 bit 2
	ret			;4880
sube_a:		; sube de uno en uno hasta +0x12 - +0x36; luego +0x0F bit 2
	ld a,(ix+012h)		;4881   ; el volumen de la nota
	sub (ix+036h)		;4884   ; menos +0x36
	ld c,a			;4887
	ld a,e			;4888   ; uno mas
	inc a			;4889   ; sube uno
	ld e,a			;488a
	cp c			;488b   ; llego?
	ret c			;488c   ; aun no ha llegado
	set 2,(ix+00fh)		;488d   ; si: la fase siguiente
	ld (ix+01fh),000h		;4891   ; la cuenta a cero
	ld e,c			;4895   ; el tope
	ret			;4896
sube:		; sube de uno en uno hasta +0x12; luego +0x0F bit 2
	ld a,e			;4897   ; el ataque: sube 1...
	inc a			;4898   ; uno mas
	ld e,a			;4899
	cp (ix+012h)		;489a   ; llego?
	ret c			;489d
	set 2,(ix+00fh)		;489e   ; si: la fase siguiente
	ld e,(ix+012h)		;48a2   ; el tope
	ld (ix+01fh),000h		;48a5   ; la cuenta a cero
	ret			;48a9
baja:		; baja de uno en uno sin pasar de +0x34; a los +0x21 cuadros, +0x0F bit 3
	ld a,e			;48aa   ; baja 1...
	dec a			;48ab   ; uno menos
	jp m,L_48B8		;48ac   ; por debajo de 0...
	cp (ix+034h)		;48af   ; ...o de +0x34...
	jp c,L_48B8		;48b2
	ld e,a			;48b5   ; bien
	jr L_48BC		;48b6
L_48B8:
	ld a,(ix+034h)		;48b8   ; ...el minimo
	ld e,a			;48bb
L_48BC:
	ld a,b			;48bc   ; los cuadros de la fase
	cp (ix+021h)		;48bd   ; +0x21
	ret c			;48c0
	ld (ix+01fh),000h		;48c1   ; la cuenta a cero
	set 3,(ix+00fh)		;48c5   ; la fase siguiente
	ret			;48c9
sostiene:		; cada +0x22 cuadros uno menos (sin pasar de +0x34), +0x23 veces; luego +0x0F bit 5
	bit 4,(ix+00fh)		;48ca   ; +0x0F bit 4: otra forma
	jp nz,sostiene_2		;48ce
	ld a,b			;48d1   ; cada +0x22 cuadros
	cp (ix+022h)		;48d2
	ret nz			;48d5
	ld a,e			;48d6   ; ...baja 1
	dec a			;48d7   ; uno menos
	jp m,L_48F4		;48d8
	cp (ix+034h)		;48db
	jr c,L_48F4		;48de
	ld e,a			;48e0   ; E = el volumen
	inc (ix+020h)		;48e1   ; una vez mas
	ld a,(ix+020h)		;48e4   ; lee la segunda cuenta de la envolvente
	cp (ix+023h)		;48e7   ; +0x23 veces
	ld (ix+01fh),000h		;48ea   ; la cuenta a cero
	ret nz			;48ee
	set 5,(ix+00fh)		;48ef   ; a la fase final
	ret			;48f3
L_48F4:
	ld a,(ix+034h)		;48f4   ; el minimo
	ld e,a			;48f7
	ret			;48f8
sostiene_2:		; baja +0x22 cada cuadro (sin pasar de +0x34); a los +0x23 cuadros, la fase final
	ld a,(ix+022h)		;48f9   ; de golpe: el volumen menos IX+22, sin pasar de IX+34; a los IX+23 cuadros, la caida final
	ld d,a			;48fc   ; D = lo que baja
	ld a,e			;48fd   ; menos +0x22
	sub d			;48fe   ; el volumen menos D, sin pasar del minimo
	jp c,L_4908		;48ff
	cp (ix+034h)		;4902
	jp nc,L_490B		;4905
L_4908:
	ld a,(ix+034h)		;4908   ; el minimo
L_490B:
	ld e,a			;490b   ; E = el volumen
	ld a,b			;490c   ; a los +0x23 cuadros...
	cp (ix+023h)		;490d
	ret nz			;4910
	set 5,(ix+00fh)		;4911   ; ...la fase final
	ret			;4915
suelta:		; fase final: cuando lo que queda de nota es +0x24 o menos, baja de uno en uno (sin pasar de +0x34)
	ld a,(ix+024h)		;4916   ; la caida: cuando la nota llega a IX+24...
	cp (ix+004h)		;4919   ; lo que queda de nota
	jr nc,L_491F		;491c   ; aun no
	ret			;491e
L_491F:
	ld a,e			;491f   ; baja uno, sin pasar del minimo
	dec a			;4920   ; uno menos
	jp m,L_492B		;4921
	cp (ix+034h)		;4924   ; sin pasar de +0x34
	jr c,L_492B		;4927
	jr L_492E		;4929
L_492B:
	ld a,(ix+034h)		;492b   ; el minimo
L_492E:
	ld e,a			;492e
	ret			;492f
a_suelta:		; +0x0F bit 5: la fase final
	set 5,(ix+00fh)		;4930   ; pone a uno el bit 5 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ret			;4934
deslizamiento:		; +0x3C bit 6: el periodo va hacia el de la nota en +0x3A pasos de +0x39 (bit 7 hacia abajo, bit 5 ya empezado)
	bit 6,(ix+03ch)		;4935   ; +0x3C bit 6: en marcha
	ret z			;4939
	bit 7,(ix+03ch)		;493a   ; bit 7: hacia abajo
	jp nz,desliza_abajo		;493e
	bit 5,(ix+03ch)		;4941   ; bit 5: ya empezado
	jp nz,L_4961		;4945
	ld l,(ix+010h)		;4948   ; el periodo de la nota
	ld h,(ix+011h)		;494b   ; lee el divisor de la nota (alto)
	ld b,(ix+03ah)		;494e   ; +0x3A pasos
L_4951:
	ld d,000h		;4951   ; el periodo mas el paso, B veces
	ld e,(ix+039h)		;4953   ; de +0x39
	add hl,de			;4956   ; suma...
	jp nc,L_495C		;4957   ; si da la vuelta, se deshace
	sbc hl,de		;495a   ; ...no
L_495C:
	djnz L_4951		;495c   ; los pasos
	jp desliza_empieza		;495e
L_4961:
	ld a,(ix+00ah)		;4961   ; el de ahora...
	ld d,(ix+00bh)		;4964   ; lee el periodo (alto)
	sbc a,(ix+039h)		;4967   ; ...menos el paso
	ld e,a			;496a   ; el periodo menos el paso
	jp nc,L_4978		;496b   ; sin pasar de 0...
	ld a,d			;496e   ; sin bajar de 1
	or a			;496f
	jr nz,L_4977		;4970
	ld de,00001h		;4972   ; ...1
	jr L_4978		;4975
L_4977:
	dec d			;4977
L_4978:
	ld (ix+00ah),e		;4978   ; guardado
	ld (ix+00bh),d		;497b   ; guarda el periodo (alto)
	dec (ix+03ah)		;497e   ; un paso menos
	ld a,(ix+03ah)		;4981   ; lee la cuenta del deslizamiento
	or a			;4984
	ret nz			;4985   ; aun quedan
	jp desliza_fin		;4986   ; acabado
desliza_abajo:		; como deslizamiento, al reves
	bit 5,(ix+03ch)		;4989   ; bit 7: al reves, desde el divisor - IX+39 x IX+3A y subiendo IX+39 cada cuadro
	jp nz,desliza_paso		;498d
	ld l,(ix+010h)		;4990   ; el periodo de la nota
	ld h,(ix+011h)		;4993   ; lee el divisor de la nota (alto)
	ld b,(ix+03ah)		;4996   ; +0x3A pasos
L_4999:
	ld d,000h		;4999   ; el periodo menos el paso, B veces
	ld e,(ix+039h)		;499b
	sbc hl,de		;499e   ; resta...
	jp nc,L_49A4		;49a0   ; ...sin pasar de 0
	add hl,de			;49a3
L_49A4:
	djnz L_4999		;49a4   ; los pasos
desliza_empieza:		; el periodo de salida; +0x3C bit 5
	ld (ix+00ah),l		;49a6   ; el de ahora
	ld (ix+00bh),h		;49a9   ; guarda el periodo (alto)
	set 5,(ix+03ch)		;49ac   ; empezado
	ret			;49b0
desliza_paso:		; un paso hacia arriba
	ld l,(ix+00ah)		;49b1   ; el de ahora
	ld h,(ix+00bh)		;49b4   ; lee el periodo (alto)
	ld d,000h		;49b7
	ld e,(ix+039h)		;49b9   ; + el paso
	add hl,de			;49bc
	ld (ix+00ah),l		;49bd   ; guardado
	ld (ix+00bh),h		;49c0   ; guarda el periodo (alto)
	dec (ix+03ah)		;49c3   ; un paso menos
	ld a,(ix+03ah)		;49c6   ; lee la cuenta del deslizamiento
	or a			;49c9
	ret nz			;49ca   ; aun quedan
desliza_fin:		; fuera +0x3C bit 6, el periodo de la nota y los pasos otra vez de +0x3B
	res 6,(ix+03ch)		;49cb   ; parado
	ld e,(ix+010h)		;49cf   ; el periodo de la nota...
	ld d,(ix+011h)		;49d2   ; lee el divisor de la nota (alto)
	ld (ix+00ah),e		;49d5   ; ...el de ahora
	ld (ix+00bh),d		;49d8   ; guarda el periodo (alto)
	ld a,(ix+03bh)		;49db   ; +0x3B...
	ld (ix+03ah),a		;49de   ; ...los pasos
	ret			;49e1
envolvente_2:		; como envolvente, con paso_envolvente_2
	ld a,(0d299h)		;49e2   ; el canal de turno
	cp 008h		;49e5   ; los del PSG...
	jr nc,L_49EE		;49e7
	bit 2,(ix+00dh)		;49e9   ; ...con envolvente
	ret nz			;49ed
L_49EE:
	call paso_envolvente_2		;49ee   ; sube (0x4897) y baja (0x48AA) como la primera; despues, con decimales
	ld (ix+00ch),e		;49f1   ; el volumen nuevo
	ret			;49f4
paso_envolvente_2:		; +0x0F bit 3 sostiene; bit 2 baja; si no, sube
	ld e,(ix+00ch)		;49f5   ; el volumen de ahora
	inc (ix+01fh)		;49f8   ; un cuadro mas
	ld b,(ix+01fh)		;49fb   ; lee la cuenta de la envolvente
	bit 3,(ix+00fh)		;49fe   ; +0x0F bit 3
	jr nz,L_4A0E		;4a02
	bit 2,(ix+00fh)		;4a04   ; +0x0F bit 2
	jp nz,baja		;4a08
	jp sube		;4a0b   ; si no, sube
L_4A0E:
	bit 3,(ix+030h)		;4a0e   ; +0x30 bit 3: acabada
	ret nz			;4a12
	bit 5,(ix+00fh)		;4a13   ; +0x0F bit 5: sube
	jp nz,sube_fino		;4a17
baja_fino:		; baja con fraccion (+0x37, 4 bits de fraccion) +0x23 cada cuadro, desde el volumen menos +0x38, sin pasar de +0x34; a los +0x22 cuadros sube
	ld a,(ix+023h)		;4a1a   ; el paso
	ld d,a			;4a1d   ; D = el sosten
	bit 5,(ix+030h)		;4a1e   ; +0x30 bit 5: ya empezado
	ld a,(ix+037h)		;4a22   ; la fraccion de ahora
	jr nz,L_4A41		;4a25
	set 5,(ix+030h)		;4a27   ; empieza
	ld a,e			;4a2b   ; el volumen menos +0x38...
	sub (ix+038h)		;4a2c   ; el volumen menos ix+0x38, sin pasar del minimo
	jr c,L_4A36		;4a2f   ; ...sin pasar de +0x34...
	cp (ix+034h)		;4a31
	jr nc,L_4A39		;4a34
L_4A36:
	ld a,(ix+034h)		;4a36   ; ...el minimo
L_4A39:
	ld (ix+020h),a		;4a39   ; +0x20: hasta donde sube luego
	ld a,e			;4a3c   ; el volumen con su fraccion (x 16)
	rlca			;4a3d
	rlca			;4a3e
	rlca			;4a3f
	rlca			;4a40
L_4A41:
	sub d			;4a41   ; menos el paso
	jp c,bajada_minimo		;4a42   ; por debajo de 0
	ld (ix+037h),a		;4a45   ; la fraccion nueva
	rrca			;4a48   ; el volumen entero
	rrca			;4a49
	rrca			;4a4a
	rrca			;4a4b
	and 00fh		;4a4c   ; la parte entera, contra el minimo
	cp (ix+034h)		;4a4e   ; por debajo de +0x34
	jp c,bajada_minimo		;4a51
	ld a,(ix+037h)		;4a54   ; redondea...
	bit 3,a		;4a57
	jr z,L_4A5D		;4a59
	add a,010h		;4a5b   ; ...media unidad arriba
L_4A5D:
	rrca			;4a5d
	rrca			;4a5e
	rrca			;4a5f
	rrca			;4a60
	and 00fh		;4a61   ; E = el volumen
	ld e,a			;4a63   ; el volumen
	cp (ix+034h)		;4a64   ; llego al minimo
	jr nz,fin_bajada		;4a67
en_minimo:		; +0x30 bit 4
	set 4,(ix+030h)		;4a69   ; pone a uno el bit 4 de las marcas IX+30 (la envolvente: ataque, bajada, segunda envolvente)
fin_bajada:		; a los +0x22 cuadros: a subir (+0x0F bit 5), cuenta a cero
	ld a,b			;4a6d   ; los cuadros
	cp (ix+022h)		;4a6e
	ret nz			;4a71
	set 5,(ix+00fh)		;4a72   ; a subir
	res 5,(ix+030h)		;4a76   ; de nuevas
	ld (ix+01fh),000h		;4a7a   ; la cuenta a cero
	ret			;4a7e
bajada_minimo:		; el minimo, con su fraccion
	ld a,(ix+034h)		;4a7f   ; el minimo...
	rlca			;4a82   ; el minimo con fraccion
	rlca			;4a83
	rlca			;4a84
	rlca			;4a85
	ld (ix+037h),a		;4a86   ; ...x 16
	ld a,(ix+034h)		;4a89
	ld e,a			;4a8c
	jr en_minimo		;4a8d
sube_fino:		; sube con fraccion +0x24 cada cuadro hasta +0x20 (si +0x30 bit 4) o 15; a los +0x22 cuadros, a bajar
	ld a,(ix+024h)		;4a8f   ; el paso
	ld d,a			;4a92   ; D = el paso del final
	bit 5,(ix+030h)		;4a93   ; ya empezado
	ld a,(ix+037h)		;4a97   ; la fraccion de ahora
	jr nz,L_4AB0		;4a9a
	set 5,(ix+030h)		;4a9c   ; empieza
	ld a,e			;4aa0   ; el volumen
	bit 4,(ix+030h)		;4aa1   ; +0x30 bit 4: con tope +0x20
	jr z,L_4AAC		;4aa5
	cp (ix+020h)		;4aa7   ; ya esta arriba
	jr nc,arriba		;4aaa
L_4AAC:
	rlca			;4aac   ; x 16
	rlca			;4aad
	rlca			;4aae
	rlca			;4aaf
L_4AB0:
	add a,d			;4ab0   ; mas el paso
	ld (ix+037h),a		;4ab1   ; la fraccion nueva
	jp c,tope_15		;4ab4   ; se pasa de 15
	bit 3,a		;4ab7   ; redondea
	jr z,L_4ABF		;4ab9
	add a,010h		;4abb
	jr c,tope_15		;4abd
L_4ABF:
	rrca			;4abf   ; el volumen entero
	rrca			;4ac0
	rrca			;4ac1
	rrca			;4ac2
	and 00fh		;4ac3
pon_subida:		; E = el volumen; con tope +0x20 o a los +0x22 cuadros, a bajar
	ld e,a			;4ac5   ; E = el volumen
	bit 4,(ix+030h)		;4ac6   ; con tope?
	jr z,L_4AD1		;4aca
	cp (ix+020h)		;4acc   ; llego al tope
	jr nc,a_bajar		;4acf
L_4AD1:
	ld a,b			;4ad1   ; los cuadros
	cp (ix+022h)		;4ad2
	ret nz			;4ad5
a_bajar:		; +0x0F bit 5 y +0x30 bit 5 fuera, la cuenta a cero
	res 5,(ix+00fh)		;4ad6   ; pone a cero el bit 5 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	res 5,(ix+030h)		;4ada   ; pone a cero el bit 5 de las marcas IX+30 (la envolvente: ataque, bajada, segunda envolvente)
	ld (ix+01fh),000h		;4ade   ; la cuenta de la envolvente = 0x00
	ret			;4ae2
tope_15:		; volumen 15
	ld (ix+037h),0f0h		;4ae3   ; el volumen con decimales de la segunda envolvente = 0xF0
	ld a,00fh		;4ae7
	jr pon_subida		;4ae9
arriba:		; +0x30 bit 3: acabada
	set 3,(ix+030h)		;4aeb   ; pone a uno el bit 3 de las marcas IX+30 (la envolvente: ataque, bajada, segunda envolvente)
	jr a_bajar		;4aef
cambia_onda:		; +0x0D bit 6: cambia la forma de onda (+0x27/+0x28) segun +0x0D bits 4-5, con la cuenta +0x31 (paso +0x32 en +0x33)
	bit 7,(ix+030h)		;4af1   ; +0x30 bit 7: acabado
	ret nz			;4af5
	bit 7,(ix+00dh)		;4af6   ; +0x0D bit 7: ya empezado
	jr nz,L_4B08		;4afa
	ld (ix+033h),010h		;4afc   ; empieza: +0x33 = 0x10
	res 6,(ix+030h)		;4b00   ; +0x30 bit 6 fuera
	set 7,(ix+00dh)		;4b04   ; empezado
L_4B08:
	ld a,(ix+00dh)		;4b08   ; +0x0D bits 4-5: la forma
	and 030h		;4b0b   ; los bits 4 y 5 de ix+0x0D
	jr z,$+82		;4b0d   ; 0: tabla 0x4B94 hasta la 14
	cp 010h		;4b0f
	jr z,$+90		;4b11   ; 0x10: tabla 0x4B94 hasta la 8
	cp 020h		;4b13
	jr z,$+81		;4b15   ; 0x20: tabla 0x4BB3 hasta la 8
	ld e,(ix+032h)		;4b17   ; 0x30: el paso
	ld a,(ix+033h)		;4b1a   ; la fraccion
	add a,e			;4b1d   ; mas el paso
	jr nc,L_4B24		;4b1e
	set 6,(ix+030h)		;4b20   ; se paso: +0x30 bit 6
L_4B24:
	ld (ix+033h),a		;4b24   ; guardada
	and 0f0h		;4b27   ; la parte entera...
	rrca			;4b29
	rrca			;4b2a
	rrca			;4b2b
	rrca			;4b2c
	bit 6,(ix+030h)		;4b2d   ; se paso?
	jr z,pon_cuenta_onda		;4b31
	bit 4,(ix+031h)		;4b33   ; +0x31 bit 4
	jr z,L_4B41		;4b37
	res 6,(ix+030h)		;4b39   ; sin pasarse
	and 00fh		;4b3d
	jr pon_cuenta_onda		;4b3f
L_4B41:
	add a,010h		;4b41   ; 16 mas
pon_cuenta_onda:		; +0x31 = A, sin pasar de 0x1F
	ld (ix+031h),a		;4b43   ; guarda por donde va la onda que cambia (0-0x1F)
	cp 020h		;4b46   ; menos de 0x20: vale
	ret c			;4b48
	and 01fh		;4b49   ; si no, los 5 bits
	ld (ix+031h),a		;4b4b   ; guarda por donde va la onda que cambia (0-0x1F)
	ret			;4b4e

; ----------------------------------------------------------------------
; DATOS suelto: `ld a,(ix+0x31) / cp 8` (el mismo trozo que en el Vol. 2): ni
;   el trazado ni la ejecucion pasan por aqui
;   0x4b4f..0x4b54  (5 bytes)
DATA_suelto:
	defb 0ddh,07eh,031h,0feh,008h	; 4b4f

; ======================================================================
; CODIGO 0x4b54..0x4b94  (64 bytes)
; ======================================================================


onda_de_tabla:		; DE = 0x4B94; con la cuenta en la ultima, a cero
	ld de,04b94h		;4b54
	jr nz,lee_onda		;4b57   ; no es la ultima
	xor a			;4b59   ; vuelta a la 0
	ld (ix+031h),a		;4b5a
	jr lee_onda		;4b5d
onda_14:		; +0x0D bits 4-5 = 0: tabla 0x4B94, 14 pasos
	ld a,(ix+031h)		;4b5f   ; la cuenta
	cp 00eh		;4b62   ; la 14?
	jr onda_de_tabla		;4b64
onda_b07:		; tabla 0x4BB3, 8 pasos
	ld de,04bb3h		;4b66
	jr onda_8		;4b69
onda_ae8:		; tabla 0x4B94, 8 pasos
	ld de,04b94h		;4b6b
onda_8:		; la cuenta; en la 8, acabado
	ld a,(ix+031h)		;4b6e
	cp 008h		;4b71   ; la 8: acabado
	jr z,onda_acabada		;4b73
lee_onda:		; la cuenta elige un numero de la tabla, y ese numero una direccion de forma de onda (0x4B94 + 2n) a +0x27/+0x28
	add a,e			;4b75   ; tabla + la cuenta
	ld e,a			;4b76
	jr nc,L_4B7A		;4b77
	inc d			;4b79
L_4B7A:
	ld a,(de)			;4b7a   ; el numero...
	add a,a			;4b7b   ; ...x 2
	add a,e			;4b7c
	ld e,a			;4b7d
	jr nc,L_4B81		;4b7e
	inc d			;4b80
L_4B81:
	ld a,(de)			;4b81   ; la direccion de la forma de onda
	ld (ix+027h),a		;4b82   ; +0x27
	inc de			;4b85
	ld a,(de)			;4b86
	ld (ix+028h),a		;4b87   ; +0x28
	ld (ix+030h),000h		;4b8a   ; +0x30 a cero
	ret			;4b8e
onda_acabada:		; +0x30 bit 7
	set 7,(ix+030h)		;4b8f
	ret			;4b93

; ----------------------------------------------------------------------
; DATOS tablas_onda: las tablas de cambio de forma de onda (0x4B94, 0x4BB3) y
;   sus direcciones
;   0x4b94..0x4c4e  (186 bytes)
DATA_tablas_onda:
	defb 000h,000h,000h,000h,000h,000h,001h,001h,001h,001h,001h,001h,001h,002h,002h,002h	; 4b94  ................
	defb 002h,002h,002h,003h,003h,003h,003h,003h,003h,003h,003h,004h,004h,004h,004h,000h	; 4ba4  ................
	defb 001h,001h,002h,002h,003h,003h,004h,004h,005h,005h,006h,006h,007h,007h,008h,008h	; 4bb4  ................
	defb 009h,009h,00ah,00ah,00bh,00bh,00ch,00ch,00dh,00dh,00eh,00eh,00fh,00fh,001h,003h	; 4bc4  ................
	defb 004h,006h,007h,009h,00ah,00ch,00dh,00fh,010h,012h,013h,015h,016h,018h,019h,01bh	; 4bd4  ................
	defb 01ch,01eh,01fh,001h,002h,004h,005h,007h,008h,00ah,00bh,00dh,00eh,002h,004h,006h	; 4be4  ................
	defb 008h,00ah,00ch,00eh,010h,012h,014h,016h,018h,01ah,01ch,000h,002h,004h,006h,008h	; 4bf4  ................
	defb 00ah,00ch,00eh,010h,012h,014h,016h,018h,01ah,01ch,01eh,000h,002h,005h,007h,00ah	; 4c04  ................
	defb 00ch,00fh,011h,014h,016h,019h,01bh,01eh,000h,002h,005h,007h,00ah,00ch,00fh,011h	; 4c14  ................
	defb 014h,016h,019h,01bh,01eh,000h,002h,005h,007h,00ah,00ch,003h,006h,009h,00ch,00fh	; 4c24  ................
	defb 012h,015h,018h,01bh,01eh,001h,004h,007h,00ah,00dh,010h,013h,016h,019h,01ch,01fh	; 4c34  ................
	defb 002h,005h,008h,00bh,00eh,011h,014h,017h,01ah,01dh	; 4c44  ..........

; ======================================================================
; CODIGO 0x4c4e..0x4d20  (210 bytes)
; ======================================================================


L_4C4E:
	ld de,0d294h		;4c4e   ; 0xD294: cada cuantos cuadros
	ld a,(de)			;4c51   ; B = cuadros por paso
	ld b,a			;4c52
	inc de			;4c53
	ld a,(de)			;4c54
	ld c,a			;4c55   ; C = pasos
	ld hl,0d296h		;4c56   ; la cuenta de cuadros
	inc (hl)			;4c59   ; uno mas
	ld a,(hl)			;4c5a
	cp b			;4c5b   ; aun no
	ret nz			;4c5c   ; aun no
	ld (hl),000h		;4c5d   ; a cero
	inc hl			;4c5f   ; la cuenta de veces: 0xD297
	inc (hl)			;4c60
	ld a,(hl)			;4c61
	cp c			;4c62   ; todos: se acaba
	ret nz			;4c63   ; aun no
	ld hl,0d280h		;4c64   ; acabado
	res 0,(hl)		;4c67
	xor a			;4c69   ; las dos cuentas a cero
	ld hl,0d296h		;4c6a   ; apunta a la cuenta del fundido (y 0xD297, los pasos dados)
	ld (hl),a			;4c6d
	inc hl			;4c6e
	ld (hl),a			;4c6f
	ld a,(0d040h)		;4c70   ; la musica del canal 0xD040...
	ld e,a			;4c73
	ld a,(0d080h)		;4c74   ; ...y la del 0xD080
	cp e			;4c77
	jr nz,L_4C88		;4c78   ; distintas: no se paran esos dos
	ld ix,0d080h		;4c7a   ; para el 0xD080...
	call para_canal		;4c7e   ; acaba el canal: todo a 0
	ld ix,0d0c0h		;4c81   ; ...y el 0xD0C0
	call para_canal		;4c85   ; acaba el canal: todo a 0
L_4C88:
	ld de,00040h		;4c88   ; 0x40 bytes por canal
	ld ix,0d000h		;4c8b   ; para el 0xD000...
	call para_canal		;4c8f   ; acaba el canal: todo a 0
	add ix,de		;4c92   ; ...el 0xD040
	call para_canal		;4c94   ; acaba el canal: todo a 0
	ld ix,0d100h		;4c97   ; el 0xD100...
	call para_canal		;4c9b   ; acaba el canal: todo a 0
	add ix,de		;4c9e   ; ...0xD140...
	call para_canal		;4ca0   ; acaba el canal: todo a 0
	add ix,de		;4ca3   ; ...0xD180...
	call para_canal		;4ca5   ; acaba el canal: todo a 0
	add ix,de		;4ca8   ; ...y 0xD1C0
	call para_canal		;4caa   ; acaba el canal: todo a 0
	ret			;4cad
baja_por_fundido:		; E = el volumen menos 0xD297 (el fundido), o 0
	ld a,(0d040h)		;4cae   ; si los canales 0xD040 y 0xD080 llevan la misma musica...
	ld b,a			;4cb1
	ld a,(0d080h)		;4cb2
	cp b			;4cb5   ; ...distinto del del 3...
	jr z,L_4CBE		;4cb6
	ld a,(0d299h)		;4cb8   ; ...o el de turno no es el 4 ni el 8: nada
	and 0f3h		;4cbb   ; ...los efectos (canales 3 y 4) no bajan con el fundido
	ret z			;4cbd
L_4CBE:
	bit 2,(ix+00dh)		;4cbe   ; +0x0D bit 2: callado
	jr nz,callado		;4cc2   ; con envolvente, el volumen a 0
	ld a,(0d297h)		;4cc4   ; la cuenta del fundido
	ld b,a			;4cc7
	ld a,e			;4cc8   ; el volumen menos la cuenta
	sub b			;4cc9
	ld e,000h		;4cca
	ret m			;4ccc   ; negativo: 0
	ld e,a			;4ccd
	ret			;4cce
callado:		; E = 0
	ld e,000h		;4ccf
	ret			;4cd1
para_canal:		; el canal a cero (+0, +1, +5, +6, +0x0A-+0x0F); en los del PSG, los bits de 0xD29C
	xor a			;4cd2   ; acaba el canal: todo a 0
	ld (ix+000h),a		;4cd3   ; +0: sin musica
	ld (ix+001h),a		;4cd6   ; +1: sin prioridad
	ld (ix+005h),a		;4cd9
	ld (ix+006h),a		;4cdc
	ld (ix+00ah),a		;4cdf   ; guarda el periodo (bajo)
	ld (ix+00bh),a		;4ce2   ; guarda el periodo (alto)
	ld (ix+00ch),a		;4ce5   ; guarda el volumen de ahora
	ld (ix+00dh),a		;4ce8
	ld (ix+00eh),a		;4ceb   ; guarda las banderas de los efectos del canal
	ld (ix+00fh),a		;4cee   ; guarda las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ld a,(0d299h)		;4cf1   ; el canal de turno
	cp 008h		;4cf4   ; los del SCC: ya esta
	ret nc			;4cf6
	cp 001h		;4cf7   ; el canal 1
	ld hl,0d29ch		;4cf9   ; 0xD29C: el ruido
	jr nz,para_canal_2		;4cfc
	res 1,(hl)		;4cfe   ; fuera el bit 1
	bit 3,(hl)		;4d00   ; bit 3...
	ret z			;4d02
	res 3,(hl)		;4d03   ; ...pasa a bit 2
	set 2,(hl)		;4d05
	ret			;4d07
para_canal_2:		; 0xD29C bit 3 fuera
	res 3,(hl)		;4d08
	ret			;4d0a
orden:		; 0xD0-0xDF a la tabla corta (0x4FDA); 0xE0-0xFE, la tabla 0x4D20 por los 5 bits bajos
	cp 0e0h		;4d0b   ; menos de 0xE0
	jp c,L_4FDA		;4d0d
	and 01fh		;4d10   ; los 5 bits
	push hl			;4d12   ; la partitura se guarda en la pila
	ld hl,04d20h		;4d13   ; la tabla de ordenes
	add a,a			;4d16   ; 2 bytes por orden
	ld e,a			;4d17
	ld d,000h		;4d18
	add hl,de			;4d1a
	ld e,(hl)			;4d1b   ; la direccion
	inc hl			;4d1c
	ld d,(hl)			;4d1d
	ex de,hl			;4d1e   ; a la orden, con el puntero de la partitura en la pila
	jp (hl)			;4d1f   ; salta alli (el destino saca HL de la pila)

; ----------------------------------------------------------------------
; DATOS tabla_ordenes: las ordenes 0xE0-0xFE (31)
;   0x4d20..0x4d5e  (62 bytes)
DATA_tabla_ordenes:
	defb 05eh,04dh,074h,04dh,05eh,04dh,074h,04dh,091h,04dh,0bbh,04dh,0cfh,04dh,0dfh,04dh	; 4d20  ^MtM^MtM.M.M.M.M
	defb 0f1h,04dh,002h,04eh,009h,04eh,028h,04eh,07bh,04eh,085h,04eh,0a8h,04eh,0b3h,04eh	; 4d30  .M.N.N(N{N.N.N.N
	defb 0b9h,04eh,0c3h,04eh,0deh,04eh,0edh,04eh,0f3h,04eh,0f5h,04eh,0f7h,04eh,0f9h,04eh	; 4d40  .N.N.N.N.N.N.N.N
	defb 0fbh,04eh,05fh,04fh,06ah,04fh,072h,04fh,08ch,04fh,0a1h,04fh,0a4h,04fh	; 4d50  .N_OjOrO.O.O.O

; ======================================================================
; CODIGO 0x4d5e..0x4fea  (652 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; -----  Las ordenes de la partitura (0xD0-0xFE): cada una saca de la pila el puntero de la partitura (HL)  -----
; ----------------------------------------------------------------------
orden_E0_E2:		; 0xE0, 0xE2: tono y ruido (IX+0D bits 0-1) y la duracion fija (IX+13)
	pop hl			;4d5e
L_4D5F:
	res 7,(ix+00eh)		;4d5f   ; pone a cero el bit 7 de las marcas IX+0E (bateria, desafinado, vibrato, periodo del SCC, volumen restado)
	ld a,(hl)			;4d63   ; la clase: bits 0-1
	and 003h		;4d64
	ld (ix+00dh),a		;4d66   ; guarda las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
	ld b,a			;4d69
	inc hl			;4d6a   ; la duracion fija
	ld a,(hl)			;4d6b
	ld (ix+013h),a		;4d6c
	ld a,b			;4d6f   ; con clase 0, la duracion es de la nota
	or a			;4d70
	ret nz			;4d71
	dec hl			;4d72
	ret			;4d73
orden_E1_E3:		; 0xE1, 0xE3: lo mismo, con el ruido del canal en 0xD29C
	pop hl			;4d74   ; HL en la orden
	ld a,(0d299h)		;4d75   ; lee el bit del canal que se esta tocando
	cp 001h		;4d78
	ld a,(0d29ch)		;4d7a   ; lee que hay que mandar al PSG: bits 0-3 el ruido, 5-7 la envolvente
	jr nz,L_4D88		;4d7d
	set 0,a		;4d7f   ; el ruido de los efectos
	res 1,a		;4d81
	ld (0d29ch),a		;4d83   ; guarda que hay que mandar al PSG: bits 0-3 el ruido, 5-7 la envolvente
	jr L_4D5F		;4d86
L_4D88:
	set 2,a		;4d88   ; el ruido de la musica
	res 3,a		;4d8a
	ld (0d29ch),a		;4d8c   ; guarda que hay que mandar al PSG: bits 0-3 el ruido, 5-7 la envolvente
	jr L_4D5F		;4d8f
orden_E4:		; 0xE4: el periodo del ruido (0xD29A en el canal 3, 0xD29B en los demas)
	pop hl			;4d91   ; el periodo del ruido
	inc hl			;4d92
	ld a,(hl)			;4d93
	and 01fh		;4d94   ; 5 bits
	ld b,a			;4d96
	ld a,(0d299h)		;4d97   ; lee el bit del canal que se esta tocando
	cp 001h		;4d9a
	ld a,b			;4d9c
	jr nz,L_4DAD		;4d9d
	ld (0d29ah),a		;4d9f   ; ...a 0xD29A, con el bit 0 de 0xD29C y sin el 1
	ld a,(0d29ch)		;4da2   ; lee que hay que mandar al PSG: bits 0-3 el ruido, 5-7 la envolvente
	set 0,a		;4da5   ; se manda
	res 1,a		;4da7
	ld (0d29ch),a		;4da9   ; guarda que hay que mandar al PSG: bits 0-3 el ruido, 5-7 la envolvente
	ret			;4dac
L_4DAD:
	ld (0d29bh),a		;4dad   ; en los demas, a 0xD29B...
	ld a,(0d29ch)		;4db0   ; ...con el bit 2 de 0xD29C y sin el 3
	set 2,a		;4db3
	res 3,a		;4db5
	ld (0d29ch),a		;4db7   ; guarda que hay que mandar al PSG: bits 0-3 el ruido, 5-7 la envolvente
	ret			;4dba
orden_E5:		; 0xE5: la envolvente del PSG: la forma (0xD29D) y su periodo (0xD29F y 0xD29E)
	pop hl			;4dbb
	inc hl			;4dbc   ; el byte siguiente
	res 3,(ix+00dh)		;4dbd   ; pone a cero el bit 3 de las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
	ld a,(hl)			;4dc1
	ld (0d29dh),a		;4dc2   ; guarda la forma de la envolvente del PSG (registro 13)
	ld de,0d29ch		;4dc5   ; apunta a que hay que mandar al PSG: bits 0-3 el ruido, 5-7 la envolvente
	ld a,(de)			;4dc8   ; se manda la forma
	set 5,a		;4dc9
	ld (de),a			;4dcb
	jp L_4DD0		;4dcc
orden_E6:		; 0xE6: el periodo de la envolvente del PSG, dos bytes: el alto (0xD29F, se manda con 0xD29C bit 6) y sigue como la 0xE7 con el bajo
	pop hl			;4dcf
L_4DD0:
	inc hl			;4dd0   ; un byte del periodo de la envolvente (0xD29F)...
	ld a,(hl)			;4dd1   ; el byte siguiente
	ld (0d29fh),a		;4dd2   ; guarda el periodo de la envolvente del PSG, alto (registro 12)
	ld de,0d29ch		;4dd5   ; ...con el bit 6 de 0xD29C
	ld a,(de)			;4dd8   ; se manda el periodo alto
	set 6,a		;4dd9
	ld (de),a			;4ddb
	jp L_4DE0		;4ddc   ; y el otro (0x4DE0)
orden_E7:		; 0xE7: el periodo bajo de la envolvente del PSG (0xD29E, se manda con 0xD29C bit 7) y el canal con envolvente (IX+0D bit 2)
	pop hl			;4ddf
L_4DE0:
	inc hl			;4de0
	ld a,(hl)			;4de1   ; el byte siguiente
	ld (0d29eh),a		;4de2   ; guarda el periodo de la envolvente del PSG, bajo (registro 11)
	ld de,0d29ch		;4de5   ; apunta a que hay que mandar al PSG: bits 0-3 el ruido, 5-7 la envolvente
	ld a,(de)			;4de8   ; se manda el periodo bajo
	set 7,a		;4de9
	ld (de),a			;4deb
	set 2,(ix+00dh)		;4dec   ; pone a uno el bit 2 de las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
	ret			;4df0
orden_E8:		; 0xE8: sin ruido ni envolvente del PSG
	pop hl			;4df1
L_4DF2:
	ld de,0d29ch		;4df2   ; apunta a que hay que mandar al PSG: bits 0-3 el ruido, 5-7 la envolvente
	ld a,(de)			;4df5
	and 01fh		;4df6
	ld (de),a			;4df8
	ld a,(ix+00dh)		;4df9   ; IX+0D bits 2-3 a cero
	and 0f3h		;4dfc
	ld (ix+00dh),a		;4dfe
	ret			;4e01
orden_E9:		; 0xE9: la unidad de duracion
	pop hl			;4e02
	inc hl			;4e03   ; el tempo
	ld a,(hl)			;4e04
	ld (ix+014h),a		;4e05
	ret			;4e08
orden_EA:		; 0xEA: el volumen (cifra baja) y lo que queda por debajo (cifra alta, IX+36)
	pop hl			;4e09
	inc hl			;4e0a
	ld a,(hl)			;4e0b   ; el nibble alto: con el, ataque
	and 0f0h		;4e0c
	jr z,L_4E1D		;4e0e
	rrca			;4e10
	rrca			;4e11
	rrca			;4e12
	rrca			;4e13
	ld (ix+036h),a		;4e14   ; lo que sube en el ataque
	set 0,(ix+030h)		;4e17   ; pone a uno el bit 0 de las marcas IX+30 (la envolvente: ataque, bajada, segunda envolvente)
	jr L_4E21		;4e1b
L_4E1D:
	res 0,(ix+030h)		;4e1d   ; pone a cero el bit 0 de las marcas IX+30 (la envolvente: ataque, bajada, segunda envolvente)
L_4E21:
	ld a,(hl)			;4e21   ; el nibble bajo: el volumen
	and 00fh		;4e22
	ld (ix+015h),a		;4e24
	ret			;4e27
orden_EB:		; 0xEB: la primera envolvente: ataque, paso, cuanto baja y la caida final
	pop hl			;4e28
	inc hl			;4e29   ; el byte siguiente
	ld a,(ix+00fh)		;4e2a   ; lee las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	and 080h		;4e2d
	ld (ix+00fh),a		;4e2f   ; guarda las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ld a,(hl)			;4e32   ; el ataque, nibble alto
	and 0f0h		;4e33
	rrca			;4e35
	rrca			;4e36
	rrca			;4e37
	rrca			;4e38
	cp 008h		;4e39   ; 8 o mas: subiendo
	jp nc,L_4E42		;4e3b
	set 2,(ix+00fh)		;4e3e   ; pone a uno el bit 2 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
L_4E42:
	res 3,a		;4e42   ; los 3 bits + 1
	inc a			;4e44
	bit 2,(ix+00fh)		;4e45   ; mira el bit 2 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	jp nz,L_4E50		;4e49
	set 1,(ix+00fh)		;4e4c   ; pone a uno el bit 1 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
L_4E50:
	ld (ix+021h),a		;4e50
	ld a,(hl)			;4e53   ; la caida, nibble bajo
	and 00fh		;4e54
	cp 008h		;4e56
	jp c,L_4E5F		;4e58
	set 4,(ix+00fh)		;4e5b   ; pone a uno el bit 4 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
L_4E5F:
	res 3,a		;4e5f   ; los 3 bits + 1
	inc a			;4e61
	ld (ix+022h),a		;4e62
	inc hl			;4e65
	ld a,(hl)			;4e66   ; el sosten y el final
	and 0f0h		;4e67
	rrca			;4e69
	rrca			;4e6a
	rrca			;4e6b
	rrca			;4e6c
	ld (ix+023h),a		;4e6d
	ld a,(hl)			;4e70
	and 00fh		;4e71
	ld (ix+024h),a		;4e73
	set 0,(ix+00fh)		;4e76   ; pone a uno el bit 0 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ret			;4e7a
orden_EC:		; 0xEC: sin envolvente
	pop hl			;4e7b
	ld a,(ix+00fh)		;4e7c   ; lee las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	and 080h		;4e7f
	ld (ix+00fh),a		;4e81   ; guarda las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ret			;4e84
orden_ED:		; 0xED: el volumen de arranque (cifra baja) y cuanto baja (alta, IX+35)
	pop hl			;4e85
	inc hl			;4e86
	ld a,(hl)			;4e87
	and 0f0h		;4e88
	rrca			;4e8a
	rrca			;4e8b
	rrca			;4e8c
	rrca			;4e8d
	jp z,L_4E9F		;4e8e
	ld (ix+035h),a		;4e91   ; con el, el bit 0 de ix+0x30
	ld a,(hl)			;4e94   ; el bajo: ix+0x25
	and 00fh		;4e95
	ld (ix+025h),a		;4e97
	set 0,(ix+030h)		;4e9a   ; pone a uno el bit 0 de las marcas IX+30 (la envolvente: ataque, bajada, segunda envolvente)
	ret			;4e9e
L_4E9F:
	res 0,(ix+030h)		;4e9f   ; pone a cero el bit 0 de las marcas IX+30 (la envolvente: ataque, bajada, segunda envolvente)
	ld a,(hl)			;4ea3
	ld (ix+025h),a		;4ea4
	ret			;4ea7
orden_EE:		; 0xEE: lo que se suma al periodo
	pop hl			;4ea8
	inc hl			;4ea9
	ld a,(hl)			;4eaa   ; el ajuste
	ld (ix+026h),a		;4eab
	set 1,(ix+00eh)		;4eae   ; pone a uno el bit 1 de las marcas IX+0E (bateria, desafinado, vibrato, periodo del SCC, volumen restado)
	ret			;4eb2
orden_EF:		; 0xEF: sin sumar
	pop hl			;4eb3
	res 1,(ix+00eh)		;4eb4   ; pone a cero el bit 1 de las marcas IX+0E (bateria, desafinado, vibrato, periodo del SCC, volumen restado)
	ret			;4eb8
orden_F0:		; 0xF0: sin vibrato
	pop hl			;4eb9
	ld a,(ix+00eh)		;4eba   ; lee las marcas IX+0E (bateria, desafinado, vibrato, periodo del SCC, volumen restado)
	and 0e2h		;4ebd
	ld (ix+00eh),a		;4ebf   ; guarda las marcas IX+0E (bateria, desafinado, vibrato, periodo del SCC, volumen restado)
	ret			;4ec2
orden_F1:		; 0xF1: el vibrato: el paso (cifra alta) y cuanto mueve (baja)
	pop hl			;4ec3
	inc hl			;4ec4
	ld a,(ix+00eh)		;4ec5   ; lee las marcas IX+0E (bateria, desafinado, vibrato, periodo del SCC, volumen restado)
	or 014h		;4ec8
	ld (ix+00eh),a		;4eca   ; guarda las marcas IX+0E (bateria, desafinado, vibrato, periodo del SCC, volumen restado)
	ld a,(hl)			;4ecd   ; la amplitud, nibble bajo
	and 00fh		;4ece
	ld (ix+01ch),a		;4ed0
	ld a,(hl)			;4ed3   ; la velocidad, nibble alto
	and 0f0h		;4ed4
	rrca			;4ed6
	rrca			;4ed7
	rrca			;4ed8
	rrca			;4ed9
	ld (ix+01bh),a		;4eda
	ret			;4edd
orden_F2:		; 0xF2: la espera del vibrato
	pop hl			;4ede
	inc hl			;4edf
	ld a,(hl)			;4ee0   ; el retardo
	ld (ix+01ah),a		;4ee1
	ld a,(ix+00eh)		;4ee4   ; lee las marcas IX+0E (bateria, desafinado, vibrato, periodo del SCC, volumen restado)
	or 00ch		;4ee7
	ld (ix+00eh),a		;4ee9   ; guarda las marcas IX+0E (bateria, desafinado, vibrato, periodo del SCC, volumen restado)
	ret			;4eec
orden_F3:		; 0xF3: IX+0E bit 3 a cero
	pop hl			;4eed
	res 3,(ix+00eh)		;4eee   ; pone a cero el bit 3 de las marcas IX+0E (bateria, desafinado, vibrato, periodo del SCC, volumen restado)
	ret			;4ef2
orden_F4:		; 0xF4: nada (pop hl / ret), igual que en Nemesis 3
	pop hl			;4ef3
	ret			;4ef4
orden_F5:		; 0xF5: nada (pop hl / ret); en Nemesis 3 es el volumen y el periodo alto en una cifra cada uno (IX+0E bit 5)
	pop hl			;4ef5
	ret			;4ef6
orden_F6:		; 0xF6: nada (pop hl / ret); en Nemesis 3 quita lo de la 0xF5 (IX+0E bits 5 y 6)
	pop hl			;4ef7
	ret			;4ef8
orden_F7:		; 0xF7: nada (pop hl / ret); en Nemesis 3 resta IX+2F al volumen
	pop hl			;4ef9
	ret			;4efa
orden_F8:		; 0xF8: la forma de onda del SCC (tabla 0x581C); con el bit 7, la onda que cambia y su velocidad
	pop hl			;4efb
	inc hl			;4efc
	ld a,(hl)			;4efd
	bit 7,a		;4efe
	jr nz,L_4F25		;4f00
	set 7,(ix+00fh)		;4f02   ; pone a uno el bit 7 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	res 7,(ix+00dh)		;4f06   ; pone a cero el bit 7 de las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
	res 6,(ix+00dh)		;4f0a   ; pone a cero el bit 6 de las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
	res 3,(ix+03ch)		;4f0e   ; pone a cero el bit 3 de las marcas del deslizamiento (bit 6 en marcha, 7 hacia arriba)
L_4F12:
	ld de,0581ch		;4f12   ; la entrada A de la tabla de 0x581C (2 bytes)
	add a,a			;4f15   ; 2 bytes por forma
	add a,e			;4f16
	ld e,a			;4f17
	jr nc,L_4F1B		;4f18
	inc d			;4f1a
L_4F1B:
	ld a,(de)			;4f1b   ; la direccion de la forma de onda
	ld (ix+027h),a		;4f1c
	inc de			;4f1f
	ld a,(de)			;4f20
	ld (ix+028h),a		;4f21   ; guarda la forma de onda del SCC (alta)
	ret			;4f24
L_4F25:
	set 7,(ix+00fh)		;4f25   ; pone a uno el bit 7 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	set 6,(ix+00dh)		;4f29   ; pone a uno el bit 6 de las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
	set 7,(ix+00dh)		;4f2d   ; pone a uno el bit 7 de las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
	res 3,(ix+03ch)		;4f31   ; pone a cero el bit 3 de las marcas del deslizamiento (bit 6 en marcha, 7 hacia arriba)
	ld a,(hl)			;4f35
	and 07fh		;4f36
	call L_4F12		;4f38   ; la entrada A de la tabla de 0x581C (2 bytes)
	inc hl			;4f3b
	ld a,(hl)			;4f3c
	bit 7,a		;4f3d
	jr nz,L_4F47		;4f3f
	res 4,(ix+00dh)		;4f41   ; pone a cero el bit 4 de las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
	jr L_4F4B		;4f45
L_4F47:
	set 4,(ix+00dh)		;4f47   ; pone a uno el bit 4 de las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
L_4F4B:
	bit 6,a		;4f4b   ; el bit 6: el bit 5 de ix+0x0D
	jr nz,L_4F55		;4f4d
	res 5,(ix+00dh)		;4f4f   ; pone a cero el bit 5 de las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
	jr L_4F59		;4f53
L_4F55:
	set 5,(ix+00dh)		;4f55   ; pone a uno el bit 5 de las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
L_4F59:
	and 03fh		;4f59
	ld (ix+032h),a		;4f5b
	ret			;4f5e
orden_F9:		; 0xF9: salta y guarda la vuelta (IX+7/8)
	pop hl			;4f5f
	call L_4F7E		;4f60   ; salta_partitura: HL = la direccion de detras - 1
	ld (ix+007h),e		;4f63
	ld (ix+008h),d		;4f66
	ret			;4f69
orden_FA:		; 0xFA: vuelve alli
	pop hl			;4f6a
	ld l,(ix+007h)		;4f6b
	ld h,(ix+008h)		;4f6e
	ret			;4f71
orden_FB:		; 0xFB: repite: las veces y la direccion (cuenta en IX+5)
	pop hl			;4f72
	inc hl			;4f73   ; el byte siguiente: cuantas vueltas
	ld a,(ix+005h)		;4f74
	inc a			;4f77   ; una vuelta mas
	cp (hl)			;4f78
	jr z,L_4F85		;4f79   ; ya estan todas: sigue
	ld (ix+005h),a		;4f7b
L_4F7E:
	inc hl			;4f7e   ; la direccion de la vuelta (2 bytes)...
	ld e,(hl)			;4f7f
	inc hl			;4f80
	ld d,(hl)			;4f81
	ex de,hl			;4f82   ; ...a HL, uno antes (se suma al leer)
	dec hl			;4f83
	ret			;4f84
L_4F85:
	inc hl			;4f85
	inc hl			;4f86
	ld (ix+005h),000h		;4f87
	ret			;4f8b
orden_FC:		; 0xFC: otro bucle (cuenta en IX+6)
	pop hl			;4f8c
	inc hl			;4f8d
	ld a,(ix+006h)		;4f8e
	inc a			;4f91   ; una vuelta mas
	cp (hl)			;4f92
	jr z,L_4F9A		;4f93   ; ya estan todas: sigue detras
	ld (ix+006h),a		;4f95
	jr L_4F7E		;4f98
L_4F9A:
	inc hl			;4f9a   ; sigue detras de la direccion
	inc hl			;4f9b
	ld (ix+006h),000h		;4f9c
	ret			;4fa0
orden_FD:		; 0xFD: salta
	pop hl			;4fa1
	jr L_4F7E		;4fa2
orden_FE:		; 0xFE: el modo del canal; al pasar al 1 guarda IX+0E/0F y al salir los devuelve
	pop hl			;4fa4
	inc hl			;4fa5   ; el byte siguiente: la clase
	ld b,(ix+009h)		;4fa6
	ld a,(hl)			;4fa9
	ld (ix+009h),a		;4faa
	cp 001h		;4fad   ; a la clase 1: se guardan las banderas
	ld a,b			;4faf
	jp z,L_4FCA		;4fb0
	cp 001h		;4fb3   ; de la clase 1: se devuelven
	ret nz			;4fb5
	ld a,(ix+00eh)		;4fb6   ; lee las marcas IX+0E (bateria, desafinado, vibrato, periodo del SCC, volumen restado)
	ld (ix+02ah),a		;4fb9
	ld a,(ix+00fh)		;4fbc   ; lee las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ld (ix+02bh),a		;4fbf
	xor a			;4fc2   ; los efectos a 0
	ld (ix+00eh),a		;4fc3   ; guarda las marcas IX+0E (bateria, desafinado, vibrato, periodo del SCC, volumen restado)
	ld (ix+00fh),a		;4fc6   ; guarda las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ret			;4fc9
L_4FCA:
	cp 001h		;4fca
	ret z			;4fcc
	ld a,(ix+02ah)		;4fcd
	ld (ix+00eh),a		;4fd0   ; guarda las marcas IX+0E (bateria, desafinado, vibrato, periodo del SCC, volumen restado)
	ld a,(ix+02bh)		;4fd3
	ld (ix+00fh),a		;4fd6   ; guarda las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ret			;4fd9
L_4FDA:
	and 00fh		;4fda   ; el numero de la orden
	push hl			;4fdc
	ld hl,04feah		;4fdd   ; su manejador
	add a,a			;4fe0   ; x 2: su palabra
	ld e,a			;4fe1
	ld d,000h		;4fe2
	add hl,de			;4fe4
	ld e,(hl)			;4fe5
	inc hl			;4fe6
	ld d,(hl)			;4fe7
	ex de,hl			;4fe8   ; HL = el destino
	jp (hl)			;4fe9   ; la orden

; ----------------------------------------------------------------------
; DATOS tabla_ordenes_D0: las ordenes 0xD0-0xDF (16): la rutina de cada una,
;   que 0x4FDA toma con (orden and 0x0F) x 2
;   0x4fea..0x500a  (32 bytes)
DATA_tabla_ordenes_D0:
	defw 0500ah,0500ah,0500ah,0500ah,0500ah,0500ah,05015h,05030h	; 4fea
	defw 05047h,05051h,05053h,05055h,0505ch,05062h,05145h,05145h	; 4ffa

; ======================================================================
; CODIGO 0x500a..0x5218  (526 bytes)
; ======================================================================


orden_D0_D5:		; 0xD0-0xD5: la octava (y su copia en IX+29)
	pop hl			;500a
	ld a,(hl)			;500b   ; el nibble bajo de la orden: la octava
	and 00fh		;500c
	ld (ix+016h),a		;500e
	ld (ix+029h),a		;5011   ; guarda la octava, para elegir el guion de bateria
	ret			;5014
orden_D6:		; 0xD6: el deslizamiento: IX+39 el paso, IX+3A los cuadros
	pop hl			;5015
	ld a,(ix+03ch)		;5016   ; lee las marcas del deslizamiento (bit 6 en marcha, 7 hacia arriba)
	or 050h		;5019
	ld (ix+03ch),a		;501b   ; guarda las marcas del deslizamiento (bit 6 en marcha, 7 hacia arriba)
	res 7,(ix+03ch)		;501e   ; pone a cero el bit 7 de las marcas del deslizamiento (bit 6 en marcha, 7 hacia arriba)
	inc hl			;5022
	ld a,(hl)			;5023
	ld (ix+039h),a		;5024
	inc hl			;5027
	ld a,(hl)			;5028
	ld (ix+03ah),a		;5029   ; guarda la cuenta del deslizamiento
	ld (ix+03bh),a		;502c   ; guarda los cuadros del deslizamiento
	ret			;502f
orden_D7:		; 0xD7: lo mismo hacia el otro lado (IX+3C bit 7)
	pop hl			;5030   ; HL en la orden
	ld a,(ix+03ch)		;5031   ; lee las marcas del deslizamiento (bit 6 en marcha, 7 hacia arriba)
	or 0d0h		;5034
	ld (ix+03ch),a		;5036   ; guarda las marcas del deslizamiento (bit 6 en marcha, 7 hacia arriba)
	inc hl			;5039   ; el paso del deslizamiento
	ld a,(hl)			;503a
	ld (ix+039h),a		;503b
	inc hl			;503e
	ld a,(hl)			;503f   ; cuantos pasos
	ld (ix+03ah),a		;5040   ; guarda la cuenta del deslizamiento
	ld (ix+03bh),a		;5043   ; guarda los cuadros del deslizamiento
	ret			;5046
orden_D8:		; 0xD8: sin deslizamiento
	pop hl			;5047
	ld a,(ix+03ch)		;5048   ; lee las marcas del deslizamiento (bit 6 en marcha, 7 hacia arriba)
	and 00fh		;504b   ; sin las banderas de deslizamiento
	ld (ix+03ch),a		;504d   ; guarda las marcas del deslizamiento (bit 6 en marcha, 7 hacia arriba)
	ret			;5050
orden_D9:		; 0xD9: nada (pop hl / ret), igual que en Nemesis 3
	pop hl			;5051
	ret			;5052
orden_DA:		; 0xDA: nada (pop hl / ret), igual que en Nemesis 3
	pop hl			;5053
	ret			;5054
orden_DB:		; 0xDB: el volumen minimo
	pop hl			;5055
	inc hl			;5056
	ld a,(hl)			;5057   ; el volumen minimo
	ld (ix+034h),a		;5058
	ret			;505b
orden_DC:		; 0xDC: sin volumen minimo
	pop hl			;505c
	xor a			;505d
	ld (ix+034h),a		;505e
	ret			;5061
orden_DD:		; 0xDD: la segunda envolvente: ataque y paso de la cifra alta y baja; las bajadas del byte siguiente, en dieciseisavos (divididas por IX+22)
	pop hl			;5062
	inc hl			;5063   ; el byte siguiente
	ld a,(ix+00fh)		;5064   ; lee las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	and 080h		;5067
	ld (ix+00fh),a		;5069   ; guarda las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ld a,(hl)			;506c   ; el ataque
	and 0f0h		;506d
	rrca			;506f
	rrca			;5070
	rrca			;5071
	rrca			;5072
	cp 008h		;5073   ; 8 o mas: subiendo
	jp nc,L_507C		;5075
	set 2,(ix+00fh)		;5078   ; pone a uno el bit 2 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
L_507C:
	res 3,a		;507c   ; los 3 bits + 1
	inc a			;507e
	bit 2,(ix+00fh)		;507f   ; mira el bit 2 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	jp nz,L_508A		;5083
	set 1,(ix+00fh)		;5086   ; pone a uno el bit 1 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
L_508A:
	ld (ix+021h),a		;508a
	ld a,(hl)			;508d   ; la caida
	and 00fh		;508e
	ld (ix+022h),a		;5090
	inc hl			;5093
	ld a,(hl)			;5094   ; el sosten y el final
	and 0f0h		;5095
	rrca			;5097
	rrca			;5098
	rrca			;5099
	rrca			;509a
	ld (ix+023h),a		;509b
	ld a,(hl)			;509e
	and 00fh		;509f
	ld (ix+024h),a		;50a1
	ld b,a			;50a4
	ld a,(ix+023h)		;50a5
	sub b			;50a8   ; lo que baja entre el sosten y el final
	ld (ix+038h),a		;50a9
	ld e,000h		;50ac   ; D:E = el sosten / la caida, con fraccion
	ld d,000h		;50ae
	ld b,(ix+022h)		;50b0
	ld a,(ix+023h)		;50b3
L_50B6:
	sub b			;50b6   ; la parte entera
	jr c,L_50C2		;50b7
	inc d			;50b9
	ld (ix+023h),a		;50ba
	or a			;50bd
	jr z,L_50DF		;50be
	jr L_50B6		;50c0
L_50C2:
	ld a,b			;50c2   ; la fraccion, de 16 en 16
	ld b,(ix+023h)		;50c3
	sub b			;50c6
	rlca			;50c7
	rlca			;50c8
	rlca			;50c9
	rlca			;50ca
	and 0f0h		;50cb
	ld (ix+023h),a		;50cd
	ld b,(ix+022h)		;50d0
divide_bajada_1:		; orden 0xDD: E = cuantas veces cabe B (IX+22) en A, restando; lo que queda, en IX+23
	sub b			;50d3   ; resta una vez
	jr c,L_50DF		;50d4   ; no cabe: acabado
	inc e			;50d6   ; una mas
	ld (ix+023h),a		;50d7   ; lo que queda, en IX+23
	or a			;50da   ; exacto?
	jr z,L_50DF		;50db   ; si: acabado
	jr divide_bajada_1		;50dd   ; otra vuelta
L_50DF:
	ld a,e			;50df   ; la fraccion (complemento)
	or a			;50e0
	jr z,L_50E6		;50e1
	cpl			;50e3
	and 00fh		;50e4
L_50E6:
	ld (ix+023h),a		;50e6
	ld a,d			;50e9   ; la parte entera en el nibble alto
	rlca			;50ea
	rlca			;50eb
	rlca			;50ec
	rlca			;50ed
	and 0f0h		;50ee
	or (ix+023h)		;50f0
	ld (ix+023h),a		;50f3
	ld e,000h		;50f6   ; lo mismo con el final
	ld d,000h		;50f8
	ld b,(ix+022h)		;50fa
	ld a,(ix+024h)		;50fd
L_5100:
	sub b			;5100   ; la parte entera
	jr c,L_510C		;5101
	inc d			;5103
	ld (ix+024h),a		;5104
	or a			;5107
	jr z,L_5129		;5108
	jr L_5100		;510a
L_510C:
	ld a,b			;510c   ; la fraccion
	ld b,(ix+024h)		;510d
	sub b			;5110
	rlca			;5111
	rlca			;5112
	rlca			;5113
	rlca			;5114
	and 0f0h		;5115
	ld (ix+024h),a		;5117
	ld b,(ix+022h)		;511a
divide_bajada_2:		; lo mismo con la segunda bajada: E veces, lo que queda en IX+24
	sub b			;511d   ; resta una vez
	jr c,L_5129		;511e   ; no cabe: acabado
	inc e			;5120   ; una mas
	ld (ix+024h),a		;5121   ; lo que queda, en IX+24
	or a			;5124   ; exacto?
	jr z,L_5129		;5125   ; si: acabado
	jr divide_bajada_2		;5127   ; otra vuelta
L_5129:
	ld a,e			;5129   ; la fraccion (complemento)
	or a			;512a
	jr z,L_5130		;512b
	cpl			;512d
	and 00fh		;512e
L_5130:
	ld (ix+024h),a		;5130
	ld a,d			;5133   ; la parte entera en el nibble alto
	rlca			;5134
	rlca			;5135
	rlca			;5136
	rlca			;5137
	and 0f0h		;5138
	or (ix+024h)		;513a
	ld (ix+024h),a		;513d
	set 6,(ix+00fh)		;5140   ; pone a uno el bit 6 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ret			;5144
orden_DE_DF:		; 0xDE, 0xDF: nada (pop hl / ret); en Nemesis 3 la 0xDE tampoco, pero la 0xDF si hace algo
	pop hl			;5145
	ret			;5146
L_5147:
	call registros_scc		;5147   ; registros_scc: los periodos que cambian, los volumenes, los canales y las ondas nuevas al SCC
	ret			;514a

; ----------------------------------------------------------------------
; -----  La salida al PSG de los canales de musica 1-3: NADIE LA LLAMA (ni call, ni jp, ni puntero en los modulos del disco; no se ejecuta con el motor sonando). Queda del motor de cartucho: aqui solo se escribe en el SCC  -----
; ----------------------------------------------------------------------
salida_psg_sin_llamar:		; los tres canales del PSG por WRTPSG (periodos y volumenes, el ruido, la envolvente y el mezclador): nadie la llama
	call psg_tres_canales		;514b   ; periodos y volumenes
	call psg_ruido		;514e   ; el ruido
	call psg_envolvente		;5151   ; la envolvente
	call psg_mezclador		;5154   ; el mezclador
	ret			;5157
psg_tres_canales:		; los registros 0-5 y 8-10 desde +0x0A, +0x0B y +0x0C de cada canal
	ld b,000h		;5158   ; registro 0...
	ld c,008h		;515a   ; ...y el volumen en el 8
	ld hl,0d00ah		;515c   ; el canal 1
	call psg_un_canal		;515f   ; el periodo bajo
	ld hl,0d04ah		;5162   ; el 2
	call psg_un_canal		;5165   ; el periodo bajo
	ld hl,0d08ah		;5168   ; el 3
	call psg_un_canal		;516b   ; el periodo bajo
	ret			;516e
psg_un_canal:		; el periodo (registros B y B+1) y el volumen (registro C); el volumen no va si +0x0D bit 3 (envolvente ya puesta), y con el bit 2 lo marca
	ld e,(hl)			;516f   ; periodo bajo
	ld a,b			;5170
	call 00093h		;5171   ; BIOS WRTPSG - Writes data to PSG-register
	inc hl			;5174
	inc b			;5175
	ld e,(hl)			;5176   ; periodo alto
	ld a,b			;5177
	call 00093h		;5178   ; BIOS WRTPSG - Writes data to PSG-register
	inc hl			;517b
	ld e,(hl)			;517c   ; el volumen
	ld a,c			;517d
	inc b			;517e
	inc c			;517f
	inc hl			;5180
	bit 3,(hl)		;5181   ; con la envolvente ya puesta, nada
	ret nz			;5183   ; ...no se escribe
	call 00093h		;5184   ; BIOS WRTPSG - Writes data to PSG-register | el volumen
	bit 2,(hl)		;5187   ; con envolvente...
	ret z			;5189
	set 3,(hl)		;518a   ; ...queda puesta
	ret			;518c
psg_ruido:		; el periodo del ruido al registro 6: 0xD29A (0xD29C bit 0) o 0xD29B (bit 2)
	ld hl,0d29ch		;518d   ; que hay que mandar
	bit 0,(hl)		;5190   ; el de 0xD29A?
	jr z,L_51A2		;5192
	res 0,(hl)		;5194   ; atendido; pasa al bit 1
	set 1,(hl)		;5196
	ld a,(0d29ah)		;5198   ; 0xD29A
	ld e,a			;519b
	ld a,006h		;519c   ; registro 6
	call 00093h		;519e   ; BIOS WRTPSG - Writes data to PSG-register
	ret			;51a1
L_51A2:
	bit 1,(hl)		;51a2   ; con el bit 1 puesto, el otro no
	ret nz			;51a4
	bit 2,(hl)		;51a5   ; el de 0xD29B?
	ret z			;51a7
	res 2,(hl)		;51a8   ; ...pasa al 3...
	set 3,(hl)		;51aa
	ld a,(0d29bh)		;51ac   ; 0xD29B
	ld e,a			;51af
	ld a,006h		;51b0   ; registro 6
	call 00093h		;51b2   ; BIOS WRTPSG - Writes data to PSG-register
	ret			;51b5
psg_envolvente:		; registros 11 (0xD29E, bit 7 de 0xD29C), 12 (0xD29F, bit 6) y 13 (0xD29D, bit 5)
	ld hl,0d29ch		;51b6   ; la envolvente del PSG: bit 7?
	bit 7,(hl)		;51b9   ; el bajo?
	ret z			;51bb
	res 7,(hl)		;51bc
	ld a,(0d29eh)		;51be   ; el periodo bajo (0xD29E)...
	ld e,a			;51c1
	ld a,00bh		;51c2   ; registro 11
	call 00093h		;51c4   ; BIOS WRTPSG - Writes data to PSG-register
	bit 6,(hl)		;51c7   ; el alto?
	ret z			;51c9
	res 6,(hl)		;51ca
	ld a,(0d29fh)		;51cc   ; ...el alto (0xD29F) al 12
	ld e,a			;51cf
	ld a,00ch		;51d0   ; registro 12
	call 00093h		;51d2   ; BIOS WRTPSG - Writes data to PSG-register
	bit 5,(hl)		;51d5   ; la forma?
	ret z			;51d7
	res 5,(hl)		;51d8
	ld a,(0d29dh)		;51da   ; ...la forma (0xD29D) al 13
	ld e,a			;51dd
	ld a,00dh		;51de   ; registro 13
	call 00093h		;51e0   ; BIOS WRTPSG - Writes data to PSG-register
	ret			;51e3
psg_mezclador:		; el registro 7 con la clase de cada canal (+0x0D bits 0-1) por las tablas de 0x5218; copia en 0xD298
	ld hl,0d00dh		;51e4   ; la clase del canal 1
	ld a,(hl)			;51e7
	ld hl,05218h		;51e8   ; su tabla
	call suma_clase		;51eb
	ld b,(hl)			;51ee   ; B
	ld hl,0d04dh		;51ef   ; la del 2
	ld a,(hl)			;51f2
	ld hl,0521ch		;51f3
	call suma_clase		;51f6
	ld c,(hl)			;51f9   ; C
	ld hl,0d08dh		;51fa   ; la del 3
	ld a,(hl)			;51fd
	ld hl,05220h		;51fe
	call suma_clase		;5201
	ld a,(hl)			;5204   ; los tres juntos
	or b			;5205   ; todos juntos
	or c			;5206
	ld e,a			;5207   ; en E
	ld (0d298h),a		;5208   ; la copia
	ld a,007h		;520b   ; registro 7
	call 00093h		;520d   ; BIOS WRTPSG - Writes data to PSG-register
	ret			;5210
suma_clase:		; HL + (A and 3)
	and 003h		;5211   ; IX+0D & 3...
	ld e,a			;5213
	ld d,000h		;5214
	add hl,de			;5216   ; ...en la tabla HL
	ret			;5217

; ----------------------------------------------------------------------
; DATOS mezclador_por_clase: el registro 7 por clase (un bit a 1 apaga: 0
;   nada, 1 solo ruido, 2 solo tono, 3 los dos; el bit 7, el puerto B de
;   salida), 4 bytes por canal: 0x89 0x81 0x88 0x80 / 0x92 0x82 0x90 0x80 /
;   0xA4 0x84 0xA0 0x80
;   0x5218..0x5224  (12 bytes)
DATA_mezclador_por_clase:
	defb 089h,081h,088h,080h	; 5218
	defb 092h,082h,090h,080h	; 521c
	defb 0a4h,084h,0a0h,080h	; 5220

; ======================================================================
; CODIGO 0x5224..0x556a  (838 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; -----  La salida al SCC: copia de sus 16 registros (0xD2A2-0xD2B1) y, de cada uno, una marca de si cambio (0xD2A0-0xD2A1)  -----
; -----  La salida al SCC: copia de sus registros y, de cada uno, una marca de si cambio  -----
; ----------------------------------------------------------------------
registros_scc:		; al SCC: marca los periodos y volumenes que cambian, los canales que suenan, los registros marcados y las ondas nuevas
	call marca_cambios		;5224   ; los periodos y volumenes que cambian
	call canales_que_suenan		;5227   ; los canales que suenan (0xB8AF)
	call escribe_marcados		;522a   ; los registros marcados, al SCC
	call ondas_nuevas		;522d   ; las ondas nuevas
	ret			;5230
marca_cambios:		; de cada canal del SCC (0xD0C0, 0xD100, 0xD140, 0xD180, 0xD1C0) el periodo (+0x0A, +0x0B) y el volumen (+0x0C) contra la copia: si cambia, copia nueva y su marca (0xD2A0 bits 0-7 y 0xD2A1 bits 0-1 los periodos; 0xD2A1 bits 2-6 los volumenes)
	ld ix,0d2a0h		;5231   ; las marcas
	ld bc,0d2ach		;5235   ; las copias de los volumenes
	ld de,0d2a2h		;5238   ; las copias de los periodos
	ld hl,0d0cah		;523b   ; el canal 1 del SCC (0xD0C0): su periodo, bajo
	ld a,(de)			;523e   ; la copia
	res 0,(ix+000h)		;523f   ; sin marca...
	cp (hl)			;5243   ; igual?
	jr z,L_524C		;5244
	set 0,(ix+000h)		;5246   ; no: la marca...
	ld a,(hl)			;524a   ; ...y la copia nueva
	ld (de),a			;524b
L_524C:
	inc de			;524c   ; el periodo, alto
	inc hl			;524d
	ld a,(de)			;524e
	res 1,(ix+000h)		;524f   ; sin marca
	cp (hl)			;5253   ; igual?
	jr z,L_525C		;5254
	set 1,(ix+000h)		;5256   ; no: marca y copia
	ld a,(hl)			;525a
	ld (de),a			;525b
L_525C:
	inc de			;525c   ; el volumen
	inc hl			;525d
	res 2,(ix+001h)		;525e   ; sin marca (0xD2A1 bit 2)
	ld a,(bc)			;5262   ; la copia del volumen: igual?
	cp (hl)			;5263
	jr z,L_526C		;5264
	set 2,(ix+001h)		;5266   ; no: marca y copia
	ld a,(hl)			;526a
	ld (bc),a			;526b
L_526C:
	inc bc			;526c   ; el canal 2 (0xD100): igual, con los bits 2-3 y el 3 de 0xD2A1
	ld hl,0d10ah		;526d
	ld a,(de)			;5270
	res 2,(ix+000h)		;5271   ; igual?
	cp (hl)			;5275
	jr z,L_527E		;5276
	set 2,(ix+000h)		;5278   ; no: marca y copia
	ld a,(hl)			;527c
	ld (de),a			;527d
L_527E:
	inc de			;527e   ; el siguiente
	inc hl			;527f
	ld a,(de)			;5280   ; el periodo alto del canal 5: distinto de la copia?
	res 3,(ix+000h)		;5281   ; igual?
	cp (hl)			;5285
	jr z,L_528E		;5286
	set 3,(ix+000h)		;5288   ; si: la marca (0xD2A0 bit 3)...
	ld a,(hl)			;528c   ; ...y la copia nueva
	ld (de),a			;528d
L_528E:
	inc de			;528e   ; el siguiente
	inc hl			;528f
	res 3,(ix+001h)		;5290   ; el volumen: 0xD2A1 bit 3
	ld a,(bc)			;5294   ; distinto?
	cp (hl)			;5295
	jr z,L_529E		;5296
	set 3,(ix+001h)		;5298   ; no: marca y copia
	ld a,(hl)			;529c   ; la copia nueva
	ld (bc),a			;529d
L_529E:
	inc bc			;529e   ; el canal 3 (0xD140): bits 4-5 y el 4 de 0xD2A1
	ld hl,0d14ah		;529f
	ld a,(de)			;52a2
	res 4,(ix+000h)		;52a3   ; igual?
	cp (hl)			;52a7
	jr z,L_52B0		;52a8
	set 4,(ix+000h)		;52aa   ; no: marca y copia
	ld a,(hl)			;52ae
	ld (de),a			;52af
L_52B0:
	inc de			;52b0
	inc hl			;52b1
	ld a,(de)			;52b2   ; el periodo alto del canal 6: distinto?
	res 5,(ix+000h)		;52b3
	cp (hl)			;52b7
	jr z,L_52C0		;52b8
	set 5,(ix+000h)		;52ba   ; la marca (0xD2A0 bit 5)...
	ld a,(hl)			;52be   ; ...y la copia nueva
	ld (de),a			;52bf
L_52C0:
	inc de			;52c0
	inc hl			;52c1
	res 4,(ix+001h)		;52c2   ; el volumen: 0xD2A1 bit 4
	ld a,(bc)			;52c6   ; distinto?
	cp (hl)			;52c7
	jr z,L_52D0		;52c8
	set 4,(ix+001h)		;52ca
	ld a,(hl)			;52ce   ; la copia nueva
	ld (bc),a			;52cf
L_52D0:
	inc bc			;52d0   ; el canal 4 (0xD180): bits 6-7 y el 5 de 0xD2A1
	ld hl,0d18ah		;52d1
	ld a,(de)			;52d4
	res 6,(ix+000h)		;52d5   ; igual?
	cp (hl)			;52d9
	jr z,L_52E2		;52da
	set 6,(ix+000h)		;52dc   ; no: marca y copia
	ld a,(hl)			;52e0
	ld (de),a			;52e1
L_52E2:
	inc de			;52e2
	inc hl			;52e3
	ld a,(de)			;52e4   ; el periodo alto del canal 7: distinto?
	res 7,(ix+000h)		;52e5
	cp (hl)			;52e9
	jr z,L_52F2		;52ea
	set 7,(ix+000h)		;52ec   ; la marca (0xD2A0 bit 7)...
	ld a,(hl)			;52f0   ; ...y la copia nueva
	ld (de),a			;52f1
L_52F2:
	inc de			;52f2
	inc hl			;52f3
	res 5,(ix+001h)		;52f4   ; el volumen: 0xD2A1 bit 5
	ld a,(bc)			;52f8   ; distinto?
	cp (hl)			;52f9
	jr z,L_5302		;52fa
	set 5,(ix+001h)		;52fc
	ld a,(hl)			;5300   ; la copia nueva
	ld (bc),a			;5301
L_5302:
	inc bc			;5302   ; el canal 5 (0xD1C0): 0xD2A1 bits 0-1 y el 6
	ld hl,0d1cah		;5303
	ld a,(de)			;5306
	res 0,(ix+001h)		;5307   ; igual?
	cp (hl)			;530b
	jr z,L_5314		;530c
	set 0,(ix+001h)		;530e   ; no: marca y copia
	ld a,(hl)			;5312
	ld (de),a			;5313
L_5314:
	inc de			;5314
	inc hl			;5315
	ld a,(de)			;5316   ; el periodo alto del canal 8: distinto?
	res 1,(ix+001h)		;5317
	cp (hl)			;531b
	jr z,L_5324		;531c
	set 1,(ix+001h)		;531e   ; la marca (0xD2A1 bit 1)...
	ld a,(hl)			;5322   ; ...y la copia nueva
	ld (de),a			;5323
L_5324:
	inc de			;5324
	inc hl			;5325
	res 6,(ix+001h)		;5326   ; el volumen: 0xD2A1 bit 6
	ld a,(bc)			;532a   ; distinto?
	cp (hl)			;532b
	jr z,L_5334		;532c
	set 6,(ix+001h)		;532e
	ld a,(hl)			;5332   ; la copia nueva
	ld (bc),a			;5333
L_5334:
	inc bc			;5334
	ret			;5335
canales_que_suenan:		; E = un bit por canal del SCC con algo puesto en +0x0D; si no es lo de la copia (0xD2B1), copia nueva y 0xD2A1 bit 7
	ld e,000h		;5336   ; ninguno
	ld hl,0d0cdh		;5338   ; el canal 1 (0xD0CD)
	ld c,001h		;533b   ; su bit
	ld a,(hl)			;533d   ; algo puesto?
	or a			;533e
	jr z,L_5342		;533f
	ld a,c			;5341   ; si: su bit a E
L_5342:
	or e			;5342
	ld e,a			;5343
	ld hl,0d10dh		;5344   ; el 2 (0xD10D)
	sla c		;5347   ; el bit siguiente
	ld a,(hl)			;5349
	or a			;534a
	jr z,L_534E		;534b
	ld a,c			;534d
L_534E:
	or e			;534e
	ld e,a			;534f
	ld hl,0d14dh		;5350   ; el modo del canal 6 (0xD14D)
	sla c		;5353   ; su bit
	ld a,(hl)			;5355
	or a			;5356
	jr z,L_535A		;5357
	ld a,c			;5359
L_535A:
	or e			;535a
	ld e,a			;535b
	ld hl,0d18dh		;535c   ; el del 7 (0xD18D)
	sla c		;535f   ; su bit
	ld a,(hl)			;5361
	or a			;5362
	jr z,L_5366		;5363
	ld a,c			;5365
L_5366:
	or e			;5366
	ld e,a			;5367
	ld hl,0d1cdh		;5368   ; el del 8 (0xD1CD)
	sla c		;536b   ; su bit
	ld a,(hl)			;536d
	or a			;536e
	jr z,L_5372		;536f
	ld a,c			;5371
L_5372:
	or e			;5372
	ld e,a			;5373
	ld hl,0d2b1h		;5374   ; la copia
	ld a,(hl)			;5377
	cp e			;5378   ; igual?
	jr z,L_5382		;5379
	ld (hl),e			;537b   ; no: la nueva...
	ld hl,0d2a1h		;537c   ; ...y su marca (0xD2A1 bit 7)
	set 7,(hl)		;537f
	ret			;5381
L_5382:
	ld hl,0d2a1h		;5382   ; igual: sin marca
	res 7,(hl)		;5385
	ret			;5387
escribe_marcados:		; los 16 registros 0xB8A0-0xB8AF: el que tenga la marca puesta, de la copia al SCC
	ld ix,0d2a0h		;5388   ; las marcas
	ld hl,0d2a2h		;538c   ; las copias
	ld de,0b8a0h		;538f   ; el primer registro: el periodo del canal 1 (0xB8A0)
	bit 0,(ix+000h)		;5392   ; cambio?
	jr z,L_539B		;5396
	call escribe_registro		;5398   ; si: lo escribe
L_539B:
	inc hl			;539b   ; el siguiente
	inc de			;539c
	bit 1,(ix+000h)		;539d   ; y asi con los 16 (bits de 0xD2A0 y luego 0xD2A1)
	jr z,L_53A6		;53a1
	call escribe_registro		;53a3
L_53A6:
	inc hl			;53a6
	inc de			;53a7
	bit 2,(ix+000h)		;53a8
	jr z,L_53B1		;53ac
	call escribe_registro		;53ae
L_53B1:
	inc hl			;53b1
	inc de			;53b2
	bit 3,(ix+000h)		;53b3
	jr z,L_53BC		;53b7
	call escribe_registro		;53b9
L_53BC:
	inc hl			;53bc
	inc de			;53bd
	bit 4,(ix+000h)		;53be
	jr z,L_53C7		;53c2
	call escribe_registro		;53c4
L_53C7:
	inc hl			;53c7
	inc de			;53c8
	bit 5,(ix+000h)		;53c9
	jr z,L_53D2		;53cd
	call escribe_registro		;53cf
L_53D2:
	inc hl			;53d2
	inc de			;53d3
	bit 6,(ix+000h)		;53d4
	jr z,L_53DD		;53d8
	call escribe_registro		;53da
L_53DD:
	inc hl			;53dd
	inc de			;53de
	bit 7,(ix+000h)		;53df
	jr z,L_53E8		;53e3
	call escribe_registro		;53e5
L_53E8:
	inc hl			;53e8
	inc de			;53e9
	bit 0,(ix+001h)		;53ea
	jr z,L_53F3		;53ee
	call escribe_registro		;53f0
L_53F3:
	inc hl			;53f3
	inc de			;53f4
	bit 1,(ix+001h)		;53f5
	jr z,L_53FE		;53f9
	call escribe_registro		;53fb
L_53FE:
	inc hl			;53fe
	inc de			;53ff
	bit 2,(ix+001h)		;5400
	jr z,L_5409		;5404
	call escribe_registro		;5406
L_5409:
	inc hl			;5409
	inc de			;540a
	bit 3,(ix+001h)		;540b
	jr z,L_5414		;540f
	call escribe_registro		;5411
L_5414:
	inc hl			;5414
	inc de			;5415
	bit 4,(ix+001h)		;5416
	jr z,L_541F		;541a
	call escribe_registro		;541c
L_541F:
	inc hl			;541f
	inc de			;5420
	bit 5,(ix+001h)		;5421
	jr z,L_542A		;5425
	call escribe_registro		;5427
L_542A:
	inc hl			;542a
	inc de			;542b
	bit 6,(ix+001h)		;542c
	jr z,L_5435		;5430
	call escribe_registro		;5432
L_5435:
	inc hl			;5435
	inc de			;5436
	bit 7,(ix+001h)		;5437   ; el ultimo, 0xB8AF (los que suenan)
	ret z			;543b
	call escribe_registro		;543c   ; ...lo escribe
	ret			;543f
escribe_registro:		; (DE) = (HL) en el SCC: 0x80 en 0xB000 abre sus registros en 0xB800 y 3 vuelve a poner el banco 3 de RAM
	ld a,080h		;5440   ; 0x80...
	ld (0b000h),a		;5442   ; ...en el banco de 0xB000: los registros del SCC
	ld a,(hl)			;5445   ; la copia
	ld (de),a			;5446   ; al registro
	ld a,003h		;5447   ; y el banco 3 de RAM otra vez
	ld (0b000h),a		;5449
	ret			;544c
ondas_nuevas:		; canal a canal del SCC: con +0x0F bit 7 (onda nueva) copia la onda de +0x27-+0x28 a sus 32 bytes (0xB800, 0xB820... 0xB880); con +0x0D bit 6 (la que cambia) la marca sigue puesta y se copia saltando +0x31
	ld ix,0d0c0h		;544d   ; el canal 1
	bit 7,(ix+00fh)		;5451   ; onda nueva?
	jr z,L_547C		;5455
	res 7,(ix+00fh)		;5457   ; ya se atiende
	ld e,(ix+027h)		;545b   ; la onda
	ld d,(ix+028h)		;545e
	bit 6,(ix+00dh)		;5461   ; la que cambia?
	jr z,L_5475		;5465
	set 7,(ix+00fh)		;5467   ; si: se volvera a copiar el cuadro siguiente
	ex de,hl			;546b
	ld de,0b800h		;546c   ; la onda del canal 1
	call onda_que_cambia_al_scc		;546f   ; onda_que_cambia_al_scc: la onda que cambia: 32 bytes de HL saltando IX+31
	jp L_547C		;5472
L_5475:
	ex de,hl			;5475   ; no: la onda tal cual
	ld de,0b800h		;5476
	call onda_al_scc		;5479   ; copia entera
L_547C:
	ld ix,0d100h		;547c   ; el canal 2, igual (0xB820)
	bit 7,(ix+00fh)		;5480   ; mira el bit 7 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	jr z,L_54AB		;5484
	res 7,(ix+00fh)		;5486   ; pone a cero el bit 7 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ld e,(ix+027h)		;548a
	ld d,(ix+028h)		;548d
	bit 6,(ix+00dh)		;5490   ; con la onda que cambia (IX+0D bit 6), saltando IX+31 entre muestras, y otra vez al cuadro siguiente
	jr z,L_54A4		;5494
	set 7,(ix+00fh)		;5496   ; pone a uno el bit 7 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ex de,hl			;549a
	ld de,0b820h		;549b
	call onda_que_cambia_al_scc		;549e   ; copia 32 muestras avanzando IX+31 cada vez
	jp L_54AB		;54a1
L_54A4:
	ex de,hl			;54a4
	ld de,0b820h		;54a5
	call onda_al_scc		;54a8
L_54AB:
	ld ix,0d140h		;54ab   ; el 3 (0xB840)
	bit 7,(ix+00fh)		;54af   ; mira el bit 7 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	jr z,L_54DA		;54b3
	res 7,(ix+00fh)		;54b5   ; pone a cero el bit 7 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ld e,(ix+027h)		;54b9
	ld d,(ix+028h)		;54bc
	bit 6,(ix+00dh)		;54bf   ; mira el bit 6 de las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
	jr z,L_54D3		;54c3
	set 7,(ix+00fh)		;54c5   ; pone a uno el bit 7 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ex de,hl			;54c9
	ld de,0b840h		;54ca
	call onda_que_cambia_al_scc		;54cd   ; copia 32 muestras avanzando IX+31 cada vez
	jp L_54DA		;54d0
L_54D3:
	ex de,hl			;54d3
	ld de,0b840h		;54d4
	call onda_al_scc		;54d7   ; onda_al_scc: los 32 bytes de la onda de HL al canal DE del SCC, con los canales apagados mientras
L_54DA:
	ld ix,0d180h		;54da   ; el 4 (0xB860)
	bit 7,(ix+00fh)		;54de   ; mira el bit 7 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	jr z,L_5509		;54e2
	res 7,(ix+00fh)		;54e4   ; pone a cero el bit 7 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ld e,(ix+027h)		;54e8
	ld d,(ix+028h)		;54eb
	bit 6,(ix+00dh)		;54ee   ; mira el bit 6 de las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
	jr z,L_5502		;54f2
	set 7,(ix+00fh)		;54f4   ; pone a uno el bit 7 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ex de,hl			;54f8
	ld de,0b860h		;54f9
	call onda_que_cambia_al_scc		;54fc   ; copia 32 muestras avanzando IX+31 cada vez
	jp L_5509		;54ff
L_5502:
	ex de,hl			;5502
	ld de,0b860h		;5503
	call onda_al_scc		;5506   ; onda_al_scc: los 32 bytes de la onda de HL al canal DE del SCC, con los canales apagados mientras
L_5509:
	ld ix,0d1c0h		;5509   ; el 5 (0xB880: en este modo tiene onda propia)
	bit 7,(ix+00fh)		;550d   ; mira el bit 7 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ret z			;5511
	res 7,(ix+00fh)		;5512   ; pone a cero el bit 7 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ld e,(ix+027h)		;5516
	ld d,(ix+028h)		;5519
	bit 6,(ix+00dh)		;551c   ; mira el bit 6 de las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
	jr z,L_552D		;5520
	set 7,(ix+00fh)		;5522   ; pone a uno el bit 7 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ex de,hl			;5526
	ld de,0b880h		;5527
	jp onda_que_cambia_al_scc		;552a   ; onda_que_cambia_al_scc: la onda que cambia: 32 bytes de HL saltando IX+31
L_552D:
	ex de,hl			;552d
	ld de,0b880h		;552e
onda_al_scc:		; los 32 bytes de HL al SCC en DE, con los canales callados mientras (0xB8AF = 0) y luego los de la copia 0xD2B1
	ld a,080h		;5531   ; 0x80...
	ld (0b000h),a		;5533   ; ...en 0xB000: los registros del SCC
	xor a			;5536   ; ninguno suena...
	ld (0b8afh),a		;5537   ; ...mientras se cambia la onda
	ld b,020h		;553a   ; 32 bytes
L_553C:
	ld a,(hl)			;553c   ; uno
	ld (de),a			;553d
	inc hl			;553e
	inc de			;553f
	djnz L_553C		;5540   ; los 32
	ld hl,0b8afh		;5542   ; los que suenan...
	ld de,0d2b1h		;5545   ; ...los de la copia
	ld a,(de)			;5548
	ld (hl),a			;5549
	ld a,003h		;554a   ; y el banco 3 de RAM
	ld (0b000h),a		;554c
	ret			;554f
onda_que_cambia_al_scc:		; 32 bytes de HL al SCC en DE, sumando +0x31 a L tras cada uno
	ld a,080h		;5550   ; 0x80...
	ld (0b000h),a		;5552   ; ...en 0xB000: los registros del SCC
	ld b,020h		;5555   ; 32 bytes
L_5557:
	ld a,(hl)			;5557   ; uno
	ld (de),a			;5558
	ld a,l			;5559   ; el siguiente: +0x31 mas alla
	add a,(ix+031h)		;555a
	ld l,a			;555d
	jr nc,L_5561		;555e   ; con acarreo
	inc h			;5560
L_5561:
	inc de			;5561
	djnz L_5557		;5562   ; los 32
	ld a,003h		;5564   ; el banco 3 de RAM
	ld (0b000h),a		;5566
	ret			;5569

; ----------------------------------------------------------------------
; DATOS tabla_musicas (tramo): 38 punteros, uno por musica (A and 0x7F), a su
;   cabecera; la entrada 0 no se pide; leidos 74 de 76 bytes con todas las
;   piezas y efectos que pide el juego (tools/lee_datos_scc.py)
;   0x556a..0x55b4  (74 bytes)  de 0x5568..0x55b4 (76 bytes)
DATA_tabla_musicas_556A:
	defw 055b4h,055b4h,055b4h,055b4h,055b4h,055b4h,055b4h,055b4h	; 556a
	defw 055b4h,055b4h,055b4h,055b4h,055b4h,055b4h,055b4h,055b4h	; 557a
	defw 055b4h,055b4h,055b4h,055f0h,055c0h,055f0h,055cch,055f0h	; 558a
	defw 055d8h,055f0h,055f0h,055d8h,055f0h,055f0h,055d8h,055f0h	; 559a
	defw 055f0h,055e4h,055f0h,055f0h,055f0h	; 55aa

; ----------------------------------------------------------------------
; DATOS cabeceras_musicas: las cabeceras: empieza_musica (0x4385) copia 18
;   bytes de cada una (canales, prioridad y una direccion por canal); se
;   solapan y la ultima sigue en las envolventes; leidos 72 de 72 bytes con
;   todas las piezas y efectos que pide el juego (tools/lee_datos_scc.py)
;   0x55b4..0x55fc  (72 bytes)
DATA_cabeceras_musicas:
	defb 01fh,010h,06fh,068h,0e2h,068h,00ah,069h,066h,069h,0f0h,069h,01fh,010h,07bh,06ah	; 55b4  ..oh.h.ifi.i..{j
	defb 028h,06bh,004h,06ch,0b8h,06ch,0afh,06dh,01fh,010h,043h,06eh,0d2h,06eh,04dh,06fh	; 55c4  (k.l.l.m..Cn.nMo
	defb 07eh,06fh,001h,070h,01fh,010h,034h,070h,05dh,070h,085h,070h,0a1h,070h,0c8h,070h	; 55d4  ~o.p..4p]p.p.p.p
	defb 01fh,010h,0eeh,070h,01fh,071h,049h,071h,06eh,071h,09bh,071h,01fh,010h,0c3h,071h	; 55e4  ...p.qIqnq.q...q
	defb 0c3h,071h,0c3h,071h,0c3h,071h,0c3h,071h	; 55f4  .q.q.q.q

; ----------------------------------------------------------------------
; DATOS envolventes: las tablas de envolventes de volumen (tabla_b2_0 a
;   tabla_b4, segun +9 bits 2-4) y sus pasos; leidos 209 de 544 bytes con
;   todas las piezas y efectos que pide el juego (tools/lee_datos_scc.py)
;   0x55fc..0x581c  (544 bytes)
DATA_envolventes:
	defb 010h,056h,017h,056h,024h,056h,039h,056h,052h,056h,06ah,056h,083h,056h,09ch,056h	; 55fc  .V.V$V9VRVjV.V.V
	defb 0b7h,056h,0d4h,056h,0e1h,001h,0e4h,000h,007h,005h,0ffh,0e3h,001h,0e4h,000h,08ah	; 560c  .V.V............
	defb 000h,0e1h,004h,006h,005h,004h,003h,0ffh,0e1h,001h,0e4h,014h,007h,0e2h,001h,072h	; 561c  ...............r
	defb 000h,0e1h,002h,0e4h,010h,003h,002h,0e1h,001h,0e4h,006h,002h,0ffh,0e2h,001h,0e5h	; 562c  ................
	defb 00ah,000h,042h,0c1h,0b0h,0e8h,0e1h,001h,0e4h,008h,008h,007h,006h,005h,004h,003h	; 563c  ..B.............
	defb 002h,002h,001h,001h,000h,0ffh,0e2h,002h,0e5h,009h,000h,0d0h,0a2h,080h,0e1h,002h	; 564c  ................
	defb 0e4h,007h,006h,0e1h,001h,0e4h,003h,005h,004h,003h,002h,001h,000h,0ffh,0e2h,001h	; 565c  ................
	defb 0a1h,02ah,091h,04ah,081h,055h,071h,060h,061h,06ah,051h,075h,041h,080h,031h,08ah	; 566c  .*.J.Uq`ajQuA.1.
	defb 021h,095h,011h,0a0h,001h,0b0h,0ffh,0e2h,001h,0b1h,05ah,091h,080h,081h,08ah,071h	; 567c  !.........Z....q
	defb 095h,061h,0a0h,051h,0aah,041h,0b5h,031h,0c0h,021h,0cah,011h,0d5h,001h,0e0h,0ffh	; 568c  .a.Q.A.1.!......
	defb 0e2h,001h,0b1h,095h,0a1h,0c0h,091h,0cah,0b1h,0d5h,071h,0e0h,061h,0eah,051h,0f5h	; 569c  ..........q.a.Q.
	defb 042h,000h,032h,00ah,022h,015h,012h,020h,002h,030h,0ffh,0e2h,001h,0c1h,0e0h,0b2h	; 56ac  B.2.".. .0......
	defb 010h,0a2h,01ah,092h,025h,082h,030h,072h,03ah,062h,045h,052h,050h,042h,05ah,032h	; 56bc  ....%.0r:bERPBZ2
	defb 065h,022h,070h,012h,07ah,002h,085h,0ffh,0e2h,001h,0e5h,009h,001h,0a0h,094h,050h	; 56cc  e"p.z..........P
	defb 096h,000h,097h,000h,098h,000h,0ffh,0f7h,056h,0feh,056h,00fh,057h,01eh,057h,036h	; 56dc  ........V.V.W.W6
	defb 057h,04dh,057h,065h,057h,07eh,057h,099h,057h,0b0h,057h,0e1h,001h,0e4h,000h,007h	; 56ec  WMWeW~W.W.W.....
	defb 005h,0ffh,0e3h,001h,0e4h,000h,098h,000h,0e1h,003h,007h,006h,005h,004h,003h,002h	; 56fc  ................
	defb 001h,000h,0ffh,0e2h,001h,0e5h,009h,003h,000h,093h,0d0h,096h,000h,097h,000h,098h	; 570c  ................
	defb 000h,0ffh,0e2h,002h,0e5h,009h,001h,020h,0a3h,000h,0e1h,002h,0e4h,007h,006h,0e1h	; 571c  ....... ........
	defb 001h,0e4h,003h,005h,004h,003h,002h,001h,000h,0ffh,0e3h,001h,0e4h,008h,0a2h,000h	; 572c  ................
	defb 0e4h,000h,0e2h,001h,082h,0a0h,0e0h,005h,0e1h,001h,006h,005h,004h,003h,002h,001h	; 573c  ................
	defb 0ffh,0e2h,002h,0e5h,009h,000h,090h,0a2h,080h,0e1h,002h,0e4h,007h,006h,0e1h,001h	; 574c  ................
	defb 0e4h,003h,005h,004h,003h,002h,001h,000h,0ffh,0e2h,001h,0a1h,02ah,091h,04ah,081h	; 575c  ............*.J.
	defb 055h,071h,060h,061h,06ah,051h,075h,041h,080h,031h,08ah,021h,095h,011h,0a0h,001h	; 576c  Uq`ajQuA.1.!....
	defb 0b0h,0ffh,0e2h,001h,0a1h,000h,091h,00ah,081h,015h,071h,020h,071h,02ah,071h,035h	; 577c  ..........q q*q5
	defb 071h,040h,071h,04ah,071h,055h,071h,060h,071h,06ah,071h,075h,0ffh,0e2h,001h,0c1h	; 578c  q@qJqUq`qjqu....
	defb 095h,0b1h,08ah,0a1h,080h,091h,075h,091h,06ah,091h,060h,091h,055h,091h,04ah,091h	; 579c  ......u.j.`.U.J.
	defb 040h,081h,035h,0ffh,0e2h,001h,0c2h,000h,0c2h,00ah,0b2h,015h,0a2h,020h,0a2h,02ah	; 57ac  @.5.......... .*
	defb 0a2h,035h,0a2h,040h,0a2h,04ah,0a2h,055h,0a2h,060h,0a2h,06ah,0a2h,075h,0a2h,080h	; 57bc  .5.@.J.U.`.j.u..
	defb 0a2h,08ah,092h,095h,0ffh,0e9h,057h,0e9h,057h,0e9h,057h,0e9h,057h,0e9h,057h,0e9h	; 57cc  ......W.W.W.W.W.
	defb 057h,0e9h,057h,0e9h,057h,0e9h,057h,0e9h,057h,0e9h,057h,0e9h,057h,0ffh,002h,058h	; 57dc  W.W.W.W.W.W.W..X
	defb 002h,058h,002h,058h,002h,058h,002h,058h,002h,058h,002h,058h,002h,058h,002h,058h	; 57ec  .X.X.X.X.X.X.X.X
	defb 002h,058h,002h,058h,002h,058h,0ffh,01bh,058h,01bh,058h,01bh,058h,01bh,058h,01bh	; 57fc  .X.X.X..X.X.X.X.
	defb 058h,01bh,058h,01bh,058h,01bh,058h,01bh,058h,01bh,058h,01bh,058h,01bh,058h,0ffh	; 580c  X.X.X.X.X.X.X.X.

; ----------------------------------------------------------------------
; DATOS tabla_ondas: 140 punteros a las ondas (orden 0xF8); leidos 24 de 280
;   bytes con todas las piezas y efectos que pide el juego
;   (tools/lee_datos_scc.py)
;   0x581c..0x5934  (280 bytes)
DATA_tabla_ondas:
	defw 05e5ch,05e7ch,05e9ch,05ebch,05edch,05efch,05f1ch,05f3ch	; 581c
	defw 05f5ch,05f7ch,05f9ch,05fbch,05fdch,05ffch,0601ch,0603ch	; 582c
	defw 0605ch,0607ch,0609ch,060bch,060dch,060fch,0611ch,0613ch	; 583c
	defw 0615ch,0617ch,0619ch,061bch,061dch,061fch,0621ch,0623ch	; 584c
	defw 0625ch,0627ch,0629ch,062bch,062dch,062fch,0631ch,0633ch	; 585c
	defw 0635ch,0637ch,0639ch,063bch,063dch,063fch,0641ch,0643ch	; 586c
	defw 0645ch,0647ch,0649ch,064bch,064bch,064bch,064bch,064bch	; 587c
	defw 064bch,064bch,064bch,064bch,064bch,064bch,064bch,064bch	; 588c
	defw 05934h,05954h,05974h,05994h,059b4h,059d4h,059f4h,05a14h	; 589c
	defw 05a34h,05a54h,05a74h,05a94h,05ab4h,05ad4h,05af4h,05b14h	; 58ac
	defw 05b34h,05b54h,05b74h,05b94h,05bb4h,05bd4h,05bf4h,05c14h	; 58bc
	defw 05c34h,05c54h,05c74h,05c94h,05cb4h,05cd4h,05cf4h,05d14h	; 58cc
	defw 05d34h,05d54h,05d74h,05d94h,05db4h,05dd4h,05934h,05954h	; 58dc
	defw 05974h,05994h,059b4h,059d4h,059f4h,05a14h,05a34h,05a54h	; 58ec
	defw 05a74h,05a94h,05ab4h,05ad4h,05af4h,05b14h,05b34h,05b54h	; 58fc
	defw 05b74h,05b94h,05bb4h,05bd4h,05bf4h,05c14h,05c34h,05c54h	; 590c
	defw 05c74h,05c94h,05cb4h,05cd4h,05cf4h,05d14h,05d34h,05d54h	; 591c
	defw 05d74h,05d94h,05db4h,05dd4h	; 592c

; ----------------------------------------------------------------------
; DATOS ondas: las formas de onda del SCC: 32 muestras desde cada puntero (los
;   punteros van de 32 en 32 y alguno se solapa); leidos 384 de 2984 bytes con
;   todas las piezas y efectos que pide el juego (tools/lee_datos_scc.py)
;   0x5934..0x64dc  (2984 bytes)
DATA_ondas:
	defb 000h,07fh,070h,070h,060h,060h,040h,020h,000h,0e0h,0c0h,0a0h,0a0h,090h,090h,080h	; 5934  ..pp``@ ........
	defb 000h,07fh,070h,070h,060h,060h,040h,020h,000h,0e0h,0c0h,0a0h,0a0h,090h,090h,000h	; 5944  ..pp``@ ........
	defb 080h,07fh,080h,070h,080h,060h,080h,050h,080h,040h,080h,030h,080h,020h,080h,010h	; 5954  ...p.`.P.@.0. ..
	defb 080h,000h,080h,0f0h,080h,0e0h,080h,0d0h,080h,0c0h,080h,0b0h,080h,0a0h,080h,090h	; 5964  ................
	defb 080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh	; 5974  ................
	defb 080h,07fh,080h,060h,080h,040h,080h,010h,080h,0f0h,080h,0d0h,080h,0b0h,080h,090h	; 5984  ...`.@..........
	defb 000h,080h,020h,080h,040h,080h,060h,080h,07fh,080h,060h,080h,040h,080h,020h,080h	; 5994  .. .@.`...`.@. .
	defb 000h,080h,0e0h,080h,0c0h,080h,0a0h,080h,0a0h,080h,0c0h,080h,0e0h,080h,000h,080h	; 59a4  ................
	defb 080h,080h,080h,080h,080h,080h,010h,080h,080h,080h,080h,080h,080h,080h,080h,07fh	; 59b4  ................
	defb 090h,060h,090h,040h,080h,020h,080h,0f0h,080h,0d0h,080h,0b0h,080h,090h,080h,080h	; 59c4  .`.@. ..........
	defb 000h,07fh,000h,080h,020h,0d0h,080h,0b0h,080h,088h,0a0h,0e0h,020h,048h,060h,070h	; 59d4  .... ....... H`p
	defb 07fh,070h,060h,048h,020h,0e0h,0a0h,088h,080h,0b0h,080h,0d0h,020h,080h,000h,07fh	; 59e4  .p`H ....... ...
	defb 000h,07fh,07ah,072h,06ah,060h,052h,042h,030h,010h,0f0h,0c0h,0a8h,098h,08ah,084h	; 59f4  ..zrj`RB0.......
	defb 080h,07fh,000h,080h,060h,000h,080h,030h,0e0h,080h,000h,0c0h,080h,0d0h,0b0h,080h	; 5a04  ....`..0........
	defb 080h,000h,07fh,07dh,07ah,077h,075h,072h,070h,000h,080h,082h,085h,087h,08ah,08ch	; 5a14  ...}zwurp.......
	defb 090h,050h,090h,0a0h,090h,0c0h,000h,030h,060h,070h,07fh,050h,020h,0f0h,0c0h,090h	; 5a24  .P.....0`p.P ...
	defb 080h,080h,080h,080h,080h,080h,080h,010h,080h,080h,080h,080h,080h,080h,080h,080h	; 5a34  ................
	defb 070h,080h,050h,080h,028h,080h,008h,080h,0e8h,080h,0c8h,080h,0a8h,080h,088h,080h	; 5a44  p.P.(...........
	defb 080h,080h,080h,080h,080h,080h,080h,080h,07fh,080h,080h,080h,080h,080h,080h,080h	; 5a54  ................
	defb 080h,090h,080h,0b8h,080h,0e0h,080h,008h,080h,008h,080h,0e0h,080h,0b8h,080h,090h	; 5a64  ................
	defb 080h,098h,0b8h,0e0h,020h,050h,068h,07fh,068h,050h,020h,0f0h,0d0h,0b8h,0a8h,090h	; 5a74  .... Ph.hP .....
	defb 090h,0b8h,080h,000h,080h,040h,080h,07fh,080h,040h,080h,000h,080h,0c0h,090h,090h	; 5a84  .....@...@......
	defb 080h,000h,07fh,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,088h	; 5a94  ................
	defb 0a0h,0b8h,0e0h,010h,030h,044h,05ah,06ah,078h,07fh,080h,080h,080h,080h,080h,080h	; 5aa4  ....0DZjx.......
	defb 080h,080h,080h,080h,07fh,080h,090h,0c0h,0e8h,010h,030h,010h,0e8h,0c0h,090h,080h	; 5ab4  ..........0.....
	defb 07fh,080h,07fh,080h,07fh,080h,040h,080h,010h,080h,0d0h,080h,0a0h,080h,080h,080h	; 5ac4  ......@.........
	defb 080h,07fh,080h,060h,080h,038h,080h,018h,080h,0f8h,080h,0d0h,080h,0b0h,080h,090h	; 5ad4  ...`.8..........
	defb 080h,084h,08ah,09ah,0b2h,0e0h,000h,018h,020h,018h,080h,080h,080h,080h,080h,080h	; 5ae4  ........ .......
	defb 080h,0f0h,070h,000h,080h,0d0h,028h,0d0h,080h,0b0h,0e0h,0b0h,080h,090h,0a0h,090h	; 5af4  ..p...(.........
	defb 080h,086h,090h,0a0h,0c0h,0e8h,008h,01ah,020h,01ah,008h,0e8h,0c0h,0a0h,090h,086h	; 5b04  ........ .......
	defb 000h,010h,020h,02ch,038h,044h,050h,058h,060h,050h,040h,034h,028h,01ch,010h,008h	; 5b14  .. ,8DPX`P@4(...
	defb 000h,0f0h,0e0h,0d4h,0c8h,0bch,0b0h,0a8h,0a0h,0b0h,0c0h,0cch,0d8h,0e4h,0f0h,0f8h	; 5b24  ................
	defb 080h,060h,050h,024h,00ch,018h,000h,0d0h,0dah,0e0h,0c4h,0c0h,0c0h,0bah,0e6h,0f0h	; 5b34  .`P$............
	defb 0e6h,0c4h,0b0h,0bah,0dah,0e0h,0d0h,0dah,0c4h,0bah,0c4h,0bah,092h,090h,0a0h,090h	; 5b44  ................
	defb 080h,0b0h,0f0h,005h,0bah,0c0h,030h,013h,0d0h,0b0h,050h,0f4h,010h,040h,05ch,060h	; 5b54  ......0...P..@\`
	defb 090h,0b0h,0f8h,008h,0e4h,0b2h,036h,01ah,0b2h,020h,05ah,0f8h,020h,0f8h,040h,060h	; 5b64  ......6.. Z. .@`
	defb 080h,0d0h,020h,07fh,040h,000h,0c0h,080h,0d0h,020h,07fh,030h,0d0h,080h,0d0h,030h	; 5b74  .. .@.... .0...0
	defb 07fh,030h,0d0h,080h,0b0h,0e0h,018h,0e0h,0b0h,080h,090h,0a0h,0b0h,0a0h,090h,080h	; 5b84  .0..............
	defb 0a0h,090h,0a0h,0ach,0f0h,00ah,016h,000h,090h,000h,020h,040h,060h,050h,038h,01ch	; 5b94  .......... @`P8.
	defb 0f2h,0e2h,0d6h,0d0h,0d0h,0dah,0dch,0e0h,0e2h,0e2h,0e2h,0e0h,0dch,0d8h,0d0h,0b0h	; 5ba4  ................
	defb 080h,0aah,0c8h,000h,024h,040h,05ch,070h,07fh,06ah,04ah,026h,000h,0d0h,0a8h,08ch	; 5bb4  ....$@\p.jJ&....
	defb 080h,0aah,0c8h,000h,024h,040h,05ch,070h,07fh,06ah,04ah,026h,000h,0d0h,0a8h,08ch	; 5bc4  ....$@\p.jJ&....
	defb 080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh	; 5bd4  ................
	defb 080h,070h,080h,050h,080h,030h,080h,010h,080h,0f0h,080h,0d0h,080h,0b0h,080h,090h	; 5be4  .p.P.0..........
	defb 080h,07fh,080h,090h,0a6h,0c8h,0e2h,000h,01ah,030h,042h,054h,062h,06ch,076h,07ch	; 5bf4  .........0BTblv|
	defb 07fh,07ch,076h,06ch,062h,054h,042h,030h,01ah,000h,0e2h,0c8h,0a6h,090h,08ch,084h	; 5c04  .|vlbTB0........
	defb 080h,0c8h,020h,07fh,030h,0c8h,080h,090h,0a8h,0c0h,0e0h,000h,020h,038h,050h,060h	; 5c14  .. .0....... 8P`
	defb 070h,078h,07ch,07fh,07ch,078h,070h,060h,050h,038h,020h,000h,0e0h,0c0h,0a8h,090h	; 5c24  px|.|xp`P8 .....
	defb 080h,0c8h,010h,000h,0fah,0fch,0f0h,000h,0e0h,0a0h,0f0h,002h,012h,026h,020h,012h	; 5c34  .............& .
	defb 010h,008h,006h,000h,0fah,0f5h,0f2h,0f5h,00ch,002h,0fch,0f5h,0e5h,0dah,0d0h,09ah	; 5c44  ................
	defb 000h,068h,040h,004h,000h,026h,040h,0f5h,010h,040h,020h,0d0h,0f0h,000h,0c0h,080h	; 5c54  .h@..&@..@ .....
	defb 0d0h,030h,0c0h,0a0h,0b0h,0c0h,080h,0d0h,0f0h,040h,010h,0c0h,0d4h,000h,0c0h,0e0h	; 5c64  .0.......@......
	defb 080h,000h,000h,000h,070h,070h,000h,000h,080h,080h,080h,000h,000h,000h,000h,070h	; 5c74  ....pp.........p
	defb 070h,070h,080h,07fh,080h,080h,0c0h,000h,020h,034h,040h,034h,020h,000h,0c0h,080h	; 5c84  pp...... 4@4 ...
	defb 040h,070h,040h,018h,048h,050h,0e8h,0c8h,0e8h,000h,000h,0c8h,0d8h,0e0h,0c0h,096h	; 5c94  @p@.HP..........
	defb 0c0h,018h,0c0h,0b0h,0b4h,0b0h,098h,088h,060h,07fh,060h,018h,030h,050h,030h,038h	; 5ca4  ........`.`.0P08
	defb 090h,088h,090h,09ch,0b0h,0c0h,0e0h,026h,070h,07ch,070h,056h,040h,020h,010h,0fch	; 5cb4  .......&p|pV@ ..
	defb 0e0h,0fch,010h,024h,040h,054h,072h,07fh,070h,026h,0e0h,0c0h,0b0h,09ch,090h,088h	; 5cc4  ...$@Tr.p&......
	defb 090h,0d0h,020h,00ch,0bch,0aah,0e6h,0dch,0bch,0e3h,040h,030h,0e0h,0d0h,010h,006h	; 5cd4  .. .......@0....
	defb 0e4h,00ch,070h,050h,0e0h,0d0h,010h,000h,0d0h,0f0h,040h,020h,0c4h,0c0h,0f0h,090h	; 5ce4  ..pP......@ ....
	defb 080h,000h,060h,070h,05ch,050h,040h,042h,032h,012h,0f6h,010h,000h,0c0h,0b4h,0ach	; 5cf4  ..`p\P@B2.......
	defb 0bch,0d3h,0f0h,002h,000h,0f0h,0c3h,09ch,0bch,0bch,09ch,098h,0a0h,0ach,0b4h,094h	; 5d04  ................
	defb 080h,000h,070h,023h,0f2h,0e0h,0dch,0cch,0c4h,0c4h,0d0h,0d4h,0e0h,0f0h,0f4h,0feh	; 5d14  ..p#............
	defb 010h,01ah,026h,034h,030h,034h,034h,02ch,03ch,022h,014h,0fch,0ech,0cch,0b0h,090h	; 5d24  ..&4044,<"......
	defb 080h,0c4h,0c0h,0c0h,006h,0e4h,030h,01ah,070h,03ah,040h,040h,0fch,016h,0c0h,090h	; 5d34  ......0.p:@@....
	defb 0c4h,0c0h,0c0h,004h,0e8h,030h,018h,070h,03ch,040h,040h,0feh,013h,0e0h,0a0h,090h	; 5d44  .....0.p<@@.....
	defb 080h,0a0h,0c0h,0cch,0c0h,0bch,0c0h,0c4h,0e0h,024h,0f0h,058h,04ch,04ah,03ch,050h	; 5d54  .........$.XLJ<P
	defb 07fh,060h,040h,030h,040h,046h,040h,046h,03ch,020h,0c6h,0f2h,0a4h,0b4h,0b6h,0a0h	; 5d64  .`@0@F@F< ......
	defb 000h,000h,000h,000h,000h,000h,000h,000h,040h,07fh,07fh,07fh,040h,000h,000h,000h	; 5d74  ........@...@...
	defb 0c0h,080h,080h,080h,080h,080h,0c0h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5d84  ................
	defb 000h,07fh,07ah,078h,06ch,05ch,03ch,024h,000h,0e0h,0c6h,0a8h,092h,08ah,084h,080h	; 5d94  ..zxl\<$........
	defb 000h,07fh,07fh,07fh,07fh,07fh,07fh,07fh,000h,080h,080h,080h,080h,080h,080h,080h	; 5da4  ................
	defb 080h,080h,0e8h,018h,038h,066h,078h,07fh,080h,080h,080h,080h,080h,080h,080h,09ch	; 5db4  ....8fx.........
	defb 080h,0dch,080h,020h,0d0h,080h,07fh,080h,0d0h,020h,080h,0dch,080h,09ch,080h,088h	; 5dc4  ... ..... ......
	defb 080h,07fh,050h,0f0h,0a2h,0a0h,0a6h,0d0h,0f4h,022h,020h,044h,044h,010h,024h,022h	; 5dd4  ..P......" DD.$"
	defb 0e0h,0e2h,0fch,0dch,0e0h,00ch,014h,03ch,05ch,070h,060h,030h,0f0h,090h,0f0h,0a0h	; 5de4  .......<\p`0....
	defb 05ch,05eh,07ch,05eh,09ch,05eh,0bch,05eh,0dch,05eh,0fch,05eh,01ch,05fh,03ch,05fh	; 5df4  \^|^.^.^.^.^._<_
	defb 05ch,05fh,07ch,05fh,09ch,05fh,0bch,05fh,0dch,05fh,0fch,05fh,01ch,060h,03ch,060h	; 5e04  \_|_._._._._.`<`
	defb 05ch,060h,07ch,060h,09ch,060h,0bch,060h,0dch,060h,0fch,060h,01ch,061h,03ch,061h	; 5e14  \`|`.`.`.`.`.a<a
	defb 05ch,061h,07ch,061h,09ch,061h,0bch,061h,0dch,061h,0fch,061h,01ch,062h,03ch,062h	; 5e24  \a|a.a.a.a.a.b<b
	defb 05ch,062h,07ch,062h,09ch,062h,0bch,062h,0dch,062h,0fch,062h,01ch,063h,03ch,063h	; 5e34  \b|b.b.b.b.b.c<c
	defb 05ch,063h,07ch,063h,09ch,063h,0bch,063h,0dch,063h,0fch,063h,01ch,064h,03ch,064h	; 5e44  \c|c.c.c.c.c.d<d
	defb 05ch,064h,07ch,064h,09ch,064h,0bch,064h,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh	; 5e54  \d|d.d.d........
	defb 07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,080h,080h,080h,080h,080h,080h,080h,080h	; 5e64  ................
	defb 080h,080h,080h,080h,080h,080h,080h,000h,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh	; 5e74  ................
	defb 080h,080h,080h,080h,080h,080h,080h,080h,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh	; 5e84  ................
	defb 080h,080h,080h,080h,080h,080h,080h,080h,000h,0f8h,0f0h,0e8h,0e0h,0d8h,0d0h,0c8h	; 5e94  ................
	defb 0c0h,0b8h,0b0h,0a8h,0a0h,098h,090h,088h,080h,078h,070h,068h,060h,058h,050h,048h	; 5ea4  .........xph`XPH
	defb 040h,038h,030h,028h,020h,018h,010h,008h,000h,0f0h,0e0h,0d0h,0c0h,0b0h,0a0h,090h	; 5eb4  @80( ...........
	defb 080h,070h,060h,050h,040h,030h,020h,010h,000h,0f0h,0e0h,0d0h,0c0h,0b0h,0a0h,090h	; 5ec4  .p`P@0 .........
	defb 080h,070h,060h,050h,040h,030h,020h,010h,000h,04eh,062h,06dh,075h,07ah,07dh,07eh	; 5ed4  .p`P@0 ..Nbmuz}~
	defb 07fh,07eh,07dh,07ah,075h,06dh,062h,04eh,000h,0b1h,09dh,092h,08ah,085h,082h,081h	; 5ee4  .~}zumbN........
	defb 080h,081h,082h,085h,08ah,092h,09dh,0b1h,000h,019h,031h,047h,05ah,06ah,075h,07dh	; 5ef4  ..........1GZju}
	defb 07fh,07dh,075h,06ah,05ah,047h,031h,019h,000h,0e7h,0cfh,0b9h,0a6h,096h,08bh,083h	; 5f04  .}ujZG1.........
	defb 080h,083h,08bh,096h,0a6h,0b9h,0cfh,0e7h,000h,0f0h,0e0h,0d0h,0c0h,0b0h,0a0h,090h	; 5f14  ................
	defb 080h,090h,0a0h,0b0h,0c0h,0d0h,0e0h,0f0h,000h,010h,020h,030h,040h,050h,060h,070h	; 5f24  .......... 0@P`p
	defb 07fh,070h,060h,050h,040h,030h,020h,010h,000h,0e0h,0c0h,0a0h,080h,0a0h,0c0h,0e0h	; 5f34  .p`P@0 .........
	defb 000h,020h,040h,060h,07fh,060h,040h,020h,000h,0e0h,0c0h,0a0h,080h,0a0h,0c0h,0e0h	; 5f44  . @`.`@ ........
	defb 000h,020h,040h,060h,07fh,060h,040h,020h,000h,019h,031h,047h,05ah,06ah,075h,07dh	; 5f54  . @`.`@ ..1GZju}
	defb 07fh,07dh,075h,06ah,05ah,047h,031h,019h,000h,0f0h,0e0h,0d0h,0c0h,0b0h,0a0h,090h	; 5f64  .}ujZG1.........
	defb 080h,090h,0a0h,0b0h,0c0h,0d0h,0e0h,0f0h,000h,019h,031h,047h,05ah,06ah,075h,07dh	; 5f74  ..........1GZju}
	defb 07fh,07dh,075h,06ah,05ah,047h,031h,019h,000h,0e0h,0c0h,0a0h,080h,0a0h,0c0h,0e0h	; 5f84  .}ujZG1.........
	defb 000h,020h,040h,060h,07fh,060h,040h,020h,000h,019h,031h,047h,05ah,06ah,075h,07dh	; 5f94  . @`.`@ ..1GZju}
	defb 07fh,07dh,075h,06ah,05ah,047h,031h,019h,080h,090h,0a0h,0b0h,0c0h,0d0h,0e0h,0f0h	; 5fa4  .}ujZG1.........
	defb 000h,010h,020h,030h,040h,050h,060h,070h,000h,019h,031h,047h,05ah,06ah,075h,07dh	; 5fb4  .. 0@P`p..1GZju}
	defb 07fh,07dh,075h,06ah,05ah,047h,031h,019h,080h,0a0h,0c0h,0e0h,000h,020h,040h,060h	; 5fc4  .}ujZG1...... @`
	defb 080h,0a0h,0c0h,0e0h,000h,020h,040h,060h,001h,02ah,040h,050h,05ch,068h,070h,078h	; 5fd4  ..... @`.*@P\hpx
	defb 07fh,078h,070h,068h,05ch,050h,040h,02ah,0ffh,0d6h,0c0h,0b0h,0a4h,098h,090h,088h	; 5fe4  .xph\P@*........
	defb 081h,088h,090h,098h,0a4h,0b0h,0c0h,0d6h,000h,040h,07fh,040h,001h,0c0h,081h,0c0h	; 5ff4  .........@.@....
	defb 001h,040h,07fh,040h,001h,0c0h,001h,040h,001h,0e0h,001h,020h,001h,0f0h,001h,010h	; 6004  .@.@...@... ....
	defb 001h,0ffh,0ffh,0ffh,0ffh,040h,040h,040h,078h,070h,068h,060h,058h,050h,048h,040h	; 6014  .....@@@xph`XPH@
	defb 038h,030h,028h,020h,018h,010h,008h,000h,078h,070h,068h,060h,058h,050h,048h,040h	; 6024  80( ....xph`XPH@
	defb 038h,030h,028h,020h,018h,010h,008h,000h,080h,080h,080h,080h,080h,080h,080h,080h	; 6034  80( ............
	defb 080h,080h,080h,080h,080h,080h,080h,080h,000h,000h,000h,000h,000h,000h,000h,000h	; 6044  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,040h,07fh,040h,001h,010h,020h,02dh	; 6054  .........@.@.. -
	defb 037h,044h,04eh,059h,063h,06ch,073h,078h,07ch,07fh,07ch,078h,073h,06ch,059h,04eh	; 6064  7DNYclsx|.|xslYN
	defb 044h,037h,02dh,020h,010h,003h,002h,001h,000h,040h,07fh,040h,010h,001h,0eah,0d6h	; 6074  D7- .....@.@....
	defb 0c3h,0b9h,0afh,0a4h,09ch,095h,08fh,08ah,086h,083h,081h,083h,086h,08ah,08fh,095h	; 6084  ................
	defb 09ch,0a4h,0afh,0b9h,0c3h,0d6h,0eah,0ffh,000h,040h,07fh,040h,000h,0c0h,0ffh,0c0h	; 6094  .........@.@....
	defb 005h,0ebh,0d6h,0c3h,0b9h,0afh,0a4h,09ch,095h,08fh,089h,084h,081h,084h,089h,08fh	; 60a4  ................
	defb 095h,09ch,0a4h,0afh,0b9h,0c3h,0d6h,0eah,000h,0f0h,0e0h,0d0h,0c0h,0b0h,0a0h,090h	; 60b4  ................
	defb 080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h	; 60c4  ................
	defb 07fh,070h,060h,050h,040h,030h,020h,010h,000h,030h,050h,060h,070h,060h,050h,030h	; 60d4  .p`P@0 ..0P`p`P0
	defb 000h,0d0h,0b0h,0a0h,090h,0a0h,0b0h,0d0h,000h,040h,060h,070h,060h,040h,000h,0c0h	; 60e4  .........@`p`@..
	defb 0a0h,090h,0a0h,0c0h,000h,070h,000h,090h,030h,050h,050h,030h,000h,000h,010h,040h	; 60f4  .....p..0PP0...@
	defb 060h,070h,060h,030h,0f0h,0e0h,0e0h,000h,020h,020h,010h,0c0h,0a0h,090h,0a0h,0c0h	; 6104  `p`0....  ......
	defb 000h,000h,0d0h,0b0h,0b0h,0d0h,000h,000h,0a0h,090h,090h,0a0h,0a0h,0b0h,0b0h,0b0h	; 6114  ................
	defb 0c0h,0c0h,0d0h,0d0h,0e0h,0e0h,0f0h,0f0h,000h,000h,010h,010h,020h,020h,030h,030h	; 6124  ............  00
	defb 040h,040h,050h,050h,060h,060h,060h,050h,000h,07fh,000h,080h,0a0h,0c0h,0d8h,0f0h	; 6134  @@PP```P........
	defb 008h,020h,030h,040h,050h,060h,070h,078h,07ch,07fh,07ch,078h,070h,060h,050h,040h	; 6144  . 0@P`px|.|xp`P@
	defb 030h,020h,008h,0f0h,0d8h,0c0h,0a0h,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h	; 6154  0 ..............
	defb 07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h	; 6164  ................
	defb 07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h	; 6174  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6184  ................
	defb 07fh,080h,07fh,080h,07fh,080h,07fh,080h,000h,000h,000h,000h,000h,000h,000h,000h	; 6194  ................
	defb 07fh,080h,07fh,080h,07fh,080h,07fh,080h,000h,000h,000h,000h,000h,000h,000h,000h	; 61a4  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 61b4  ................
	defb 07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h	; 61c4  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,080h,08eh,0a0h,0c0h,0e0h,000h,020h,03fh	; 61d4  .............. ?
	defb 03eh,03ch,03ah,037h,031h,029h,020h,01ch,010h,000h,0e6h,0c0h,0d0h,000h,020h,03fh	; 61e4  ><:71) ....... ?
	defb 010h,0e0h,080h,0c0h,000h,020h,000h,090h,000h,070h,050h,020h,050h,070h,030h,000h	; 61f4  ..... ...pP Pp0.
	defb 050h,07fh,060h,010h,030h,040h,000h,0b0h,010h,060h,000h,0e0h,0f0h,000h,0b0h,090h	; 6204  P.`.0@...`......
	defb 0c0h,010h,0e0h,0a0h,0c0h,0f0h,0c0h,0a0h,080h,088h,090h,098h,0a0h,0b0h,0b0h,0b8h	; 6214  ................
	defb 0c0h,0c8h,0d0h,0d8h,0e0h,0e8h,0f0h,0f8h,000h,008h,010h,018h,020h,028h,030h,038h	; 6224  ............ (08
	defb 040h,048h,050h,058h,060h,068h,070h,078h,000h,020h,030h,040h,050h,060h,068h,070h	; 6234  @HPX`hpx. 0@P`hp
	defb 078h,070h,068h,060h,050h,040h,030h,020h,000h,0e0h,0d0h,0c0h,0b0h,0a0h,098h,090h	; 6244  xph`P@0 ........
	defb 088h,090h,098h,0a0h,0b0h,0c0h,0d0h,0e0h,000h,000h,000h,000h,000h,078h,078h,000h	; 6254  .............xx.
	defb 000h,080h,080h,080h,000h,000h,000h,000h,078h,078h,078h,000h,080h,080h,000h,000h	; 6264  ........xxx.....
	defb 000h,000h,078h,078h,000h,000h,080h,080h,078h,078h,078h,078h,080h,080h,080h,080h	; 6274  ..xx....xxxx....
	defb 080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h	; 6284  ................
	defb 080h,080h,080h,080h,080h,080h,080h,080h,078h,078h,078h,078h,078h,078h,078h,078h	; 6294  ........xxxxxxxx
	defb 080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h	; 62a4  ................
	defb 080h,080h,080h,080h,080h,080h,080h,080h,080h,0b0h,0c0h,010h,01ah,02ah,02ch,01ah	; 62b4  .............*,.
	defb 000h,0e0h,0d0h,0e0h,022h,053h,070h,075h,070h,031h,0eah,080h,088h,08ah,08ch,08eh	; 62c4  ...."Spup1......
	defb 000h,07fh,075h,073h,062h,000h,0c0h,090h,000h,020h,030h,040h,050h,058h,060h,068h	; 62d4  ..usb.... 0@PX`h
	defb 070h,068h,060h,058h,050h,040h,030h,020h,000h,0e0h,0d0h,0c0h,0b0h,0a0h,098h,090h	; 62e4  ph`XP@0 ........
	defb 088h,090h,098h,0a0h,0b0h,0c0h,0d0h,0e0h,000h,000h,000h,000h,000h,070h,070h,000h	; 62f4  .............pp.
	defb 000h,080h,080h,080h,000h,000h,000h,000h,070h,070h,070h,000h,080h,080h,000h,000h	; 6304  ........ppp.....
	defb 000h,000h,070h,070h,000h,000h,080h,080h,000h,000h,000h,080h,000h,070h,070h,070h	; 6314  ..pp.........ppp
	defb 000h,000h,000h,080h,000h,000h,000h,080h,080h,080h,080h,000h,080h,000h,000h,000h	; 6324  ................
	defb 000h,080h,080h,080h,000h,080h,080h,080h,000h,030h,0f0h,030h,040h,050h,060h,060h	; 6334  .........0.0@P``
	defb 070h,079h,070h,078h,040h,000h,000h,00eh,070h,083h,060h,050h,000h,000h,000h,026h	; 6344  pypx@...p.`P...&
	defb 074h,082h,084h,065h,064h,0e4h,093h,084h,070h,070h,070h,070h,070h,070h,070h,070h	; 6354  t..ed...pppppppp
	defb 080h,080h,080h,080h,080h,080h,080h,080h,070h,070h,070h,080h,080h,080h,070h,070h	; 6364  ........ppp...pp
	defb 070h,070h,080h,080h,080h,080h,080h,080h,0a0h,090h,090h,090h,0a0h,0a0h,0b0h,0b0h	; 6374  pp..............
	defb 0c0h,0c0h,0d0h,0d0h,0e0h,0e0h,0f0h,0f0h,000h,000h,010h,010h,020h,020h,030h,030h	; 6384  ............  00
	defb 040h,040h,050h,050h,060h,060h,060h,050h,070h,070h,060h,080h,090h,090h,080h,080h	; 6394  @@PP```Ppp`.....
	defb 040h,040h,030h,080h,090h,090h,080h,080h,020h,020h,010h,080h,090h,090h,080h,080h	; 63a4  @@0.....  ......
	defb 000h,000h,0f0h,080h,090h,090h,080h,080h,000h,0f8h,0f0h,0e8h,0e0h,0d8h,0d0h,0c8h	; 63b4  ................
	defb 0c0h,0b8h,0b0h,0a8h,0a0h,098h,090h,088h,080h,088h,090h,098h,0a0h,0a8h,0b0h,0b8h	; 63c4  ................
	defb 0c0h,0c8h,0d0h,0d8h,0e0h,0e8h,0f0h,0f8h,078h,070h,068h,060h,058h,050h,040h,040h	; 63d4  ........xph`XP@@
	defb 038h,030h,028h,020h,018h,010h,008h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 63e4  80( ............
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0f8h,0f0h,0e8h,0e0h,0d8h,0d0h,0c8h,0c0h	; 63f4  ................
	defb 0b8h,0b0h,0a8h,0a0h,098h,090h,088h,080h,078h,070h,068h,060h,058h,050h,048h,040h	; 6404  ........xph`XPH@
	defb 038h,030h,028h,020h,018h,010h,008h,000h,000h,005h,00ah,010h,015h,01ah,020h,025h	; 6414  80( .......... %
	defb 030h,035h,03ah,040h,045h,04ah,050h,055h,060h,065h,06ah,065h,06ah,070h,075h,07ah	; 6424  05:@EJPU`ejejpuz
	defb 07fh,070h,060h,050h,040h,030h,020h,010h,080h,080h,080h,080h,080h,080h,080h,080h	; 6434  .p`P@0 .........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,080h,080h,080h,080h,080h,080h,080h,080h	; 6444  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,00ah,015h,020h,02ah,035h,040h,04ah	; 6454  ........... *5@J
	defb 055h,060h,06ah,075h,07fh,060h,040h,020h,000h,0e0h,0c0h,0a0h,080h,08ah,095h,0a0h	; 6464  U`ju.`@ ........
	defb 0aah,0b5h,0c0h,0cah,0d5h,0e0h,0eah,0f5h,080h,080h,080h,080h,080h,080h,080h,080h	; 6474  ................
	defb 080h,080h,080h,080h,080h,080h,080h,080h,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh	; 6484  ................
	defb 07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh	; 6494  ................
	defb 080h,080h,080h,080h,080h,080h,080h,080h,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh	; 64a4  ................
	defb 080h,080h,080h,080h,080h,080h,080h,080h,000h,07fh,000h,080h,0a0h,0c0h,0d8h,0f0h	; 64b4  ................
	defb 008h,020h,030h,040h,050h,060h,070h,078h,07ch,07fh,07ch,078h,070h,060h,050h,040h	; 64c4  . 0@P`px|.|xp`P@
	defb 030h,020h,008h,0f0h,0d8h,0c0h,0a0h,080h	; 64d4  0 ......

; ----------------------------------------------------------------------
; DATOS efectos_64DC: datos de los efectos del cartucho (los lee su motor de
;   efectos por el PSG: tabla de sonidos y guiones); leidos 728 de 915 bytes
;   con todas las piezas y efectos que pide el juego (tools/lee_datos_scc.py)
;   0x64dc..0x686f  (915 bytes)
DATA_efectos_64DC:
	defb 02ah,065h,047h,065h,066h,065h,07ch,065h,09eh,065h,0adh,065h,0b7h,065h,0c1h,065h	; 64dc  *eGefe|e.e.e.e.e
	defb 0d0h,065h,0e1h,065h,0f8h,065h,0fdh,065h,002h,066h,01fh,066h,02eh,066h,031h,066h	; 64ec  .e.e.e.e.f.f.f1f
	defb 03fh,066h,060h,066h,06ch,066h,082h,066h,0aah,066h,01eh,067h,093h,067h,0bah,067h	; 64fc  ?f`flf.f.f.g.g.g
	defb 06eh,068h,06eh,068h,03fh,066h,06eh,068h,06eh,068h,0ech,067h,0f6h,067h,00ah,068h	; 650c  nhnh?fnhnh.g.g.h
	defb 01eh,068h,032h,068h,046h,068h,05bh,068h,06eh,068h,06eh,068h,06eh,068h,023h,014h	; 651c  .h2hFh[hnhnhnh#.
	defb 050h,001h,000h,060h,001h,000h,070h,001h,000h,080h,001h,000h,090h,001h,000h,0a0h	; 652c  P..`..p.........
	defb 001h,000h,0b0h,001h,000h,0c0h,001h,000h,026h,000h,0ffh,018h,080h,000h,01ch,0a0h	; 653c  ........&.......
	defb 000h,013h,0e0h,000h,01ah,080h,000h,022h,000h,021h,011h,080h,000h,01ah,0a0h,000h	; 654c  .......".!......
	defb 013h,0b0h,000h,01ch,090h,000h,017h,080h,000h,0ffh,01fh,091h,070h,018h,0a1h,045h	; 655c  ............p..E
	defb 010h,0c1h,000h,022h,012h,0b1h,018h,015h,0a1h,030h,01fh,091h,050h,081h,080h,0ffh	; 656c  ...".....0..P...
	defb 0d7h,033h,022h,000h,021h,010h,0f2h,055h,01fh,0f3h,055h,01dh,0f4h,055h,01ah,0d5h	; 657c  .3".!..U..U..U..
	defb 055h,022h,01fh,0b5h,055h,0a5h,055h,095h,055h,021h,0c0h,000h,000h,0feh,007h,095h	; 658c  U"..U.U.U!......
	defb 065h,0ffh,022h,010h,0e0h,005h,015h,0b0h,005h,019h,0b0h,000h,0feh,007h,09eh,065h	; 659c  e."............e
	defb 0ffh,010h,0b0h,000h,012h,0f0h,000h,010h,0c0h,000h,0ffh,010h,0f0h,005h,01fh,0f2h	; 65ac  ................
	defb 055h,000h,0f2h,005h,0ffh,080h,08ah,0a0h,091h,0c0h,08dh,023h,000h,021h,0e0h,075h	; 65bc  U..........#.!.u
	defb 0d0h,077h,0d0h,07ah,0c0h,07fh,0c0h,084h,0b0h,08ch,0b0h,093h,0a0h,09bh,0a0h,0a5h	; 65cc  .w.z............
	defb 090h,0b0h,090h,0c0h,0ffh,01fh,0f0h,000h,000h,01ch,0f0h,000h,000h,019h,0f0h,000h	; 65dc  ................
	defb 000h,016h,0f0h,000h,013h,0f0h,000h,023h,010h,0f0h,000h,0ffh,0f2h,0e8h,0a1h,000h	; 65ec  .......#........
	defb 0ffh,0f3h,030h,0a1h,030h,0ffh,023h,012h,0f0h,021h,000h,0e0h,021h,000h,0c0h,021h	; 65fc  ..0.0.#..!..!..!
	defb 000h,0a0h,021h,000h,090h,021h,000h,080h,021h,000h,070h,021h,000h,060h,021h,000h	; 660c  ..!..!..!.p!.`!.
	defb 050h,021h,0ffh,021h,0b0h,050h,022h,000h,021h,0a0h,05dh,02dh,000h,0feh,008h,01fh	; 661c  P!.!.P".!.]-....
	defb 066h,0ffh,0a0h,050h,0ffh,024h,091h,01dh,090h,0d5h,090h,0a9h,090h,08eh,0feh,002h	; 662c  f..P.$..........
	defb 031h,066h,0ffh,024h,082h,000h,0f1h,000h,0e0h,07fh,000h,0d1h,000h,0c0h,07fh,000h	; 663c  1f.$............
	defb 0b1h,000h,0a0h,07fh,000h,091h,000h,080h,07fh,000h,071h,000h,060h,07fh,000h,051h	; 664c  ..........q.`..Q
	defb 000h,027h,000h,0ffh,023h,090h,087h,080h,078h,090h,06dh,0feh,003h,060h,066h,0ffh	; 665c  .'..#...x.m..`f.
	defb 0d8h,0e8h,001h,000h,000h,013h,001h,000h,000h,023h,001h,000h,000h,013h,001h,031h	; 666c  .........#.....1
	defb 031h,031h,0feh,0ffh,06ch,066h,0d8h,0fdh,033h,0e3h,021h,000h,021h,0e4h,070h,080h	; 667c  11..lf..3.!.!.p.
	defb 090h,0c3h,0e3h,007h,0c9h,0d2h,0fch,033h,0e0h,020h,0c2h,020h,0c2h,0d8h,0fdh,033h	; 668c  .......3. . ...3
	defb 0e3h,021h,0cdh,001h,0c7h,0e4h,091h,0e3h,001h,011h,0feh,0ffh,082h,066h,0e9h,0d7h	; 669c  .!...........f..
	defb 0fbh,023h,0e1h,090h,070h,092h,020h,040h,070h,020h,040h,020h,000h,0e2h,091h,0e1h	; 66ac  .#..p. @p @ ....
	defb 001h,041h,020h,000h,0e2h,091h,0e1h,041h,020h,000h,0e2h,091h,091h,040h,070h,093h	; 66bc  .A ....A ....@p.
	defb 071h,097h,090h,0e1h,000h,023h,001h,045h,041h,071h,095h,0e0h,001h,0e1h,072h,090h	; 66cc  q....#.EAq....r.
	defb 042h,070h,020h,040h,020h,000h,021h,041h,073h,041h,071h,095h,0e0h,001h,022h,040h	; 66dc  Bp @ .!AsAq..."@
	defb 002h,020h,020h,000h,0e1h,090h,0e0h,000h,0e1h,071h,040h,070h,097h,0e8h,000h,000h	; 66ec  .  ......q@p....
	defb 000h,000h,013h,000h,000h,000h,000h,033h,000h,000h,000h,000h,023h,000h,000h,000h	; 66fc  .......3....#...
	defb 000h,033h,0e9h,0fah,022h,0e3h,09fh,0e2h,00fh,0e3h,0bdh,040h,070h,09fh,0feh,0ffh	; 670c  .3.."......@p...
	defb 0aah,066h,0d7h,0fbh,033h,0e1h,040h,020h,042h,0e2h,090h,0b0h,0e1h,020h,0e2h,090h	; 671c  .f..3.@ B.... ..
	defb 0b0h,090h,070h,041h,001h,0e3h,041h,0e2h,041h,021h,001h,0e3h,001h,0e2h,001h,0e3h	; 672c  ..pA..A.A!......
	defb 091h,071h,0e4h,091h,0e3h,091h,041h,091h,0feh,002h,03eh,067h,0e4h,071h,0e3h,071h	; 673c  .q....A...>g.q.q
	defb 021h,071h,0e4h,091h,0e3h,091h,041h,091h,0feh,003h,04eh,067h,0e4h,071h,0e3h,071h	; 674c  !q....A...Ng.q.q
	defb 021h,071h,0e4h,091h,0e3h,091h,041h,091h,0e4h,051h,0e3h,051h,001h,051h,0e4h,071h	; 675c  !q....A..Q.Q.Q.q
	defb 0e3h,071h,021h,0e2h,001h,0e4h,091h,0e3h,091h,041h,091h,0feh,002h,071h,067h,0fdh	; 676c  .q!......A...qg.
	defb 033h,0e4h,091h,090h,090h,0e3h,021h,001h,0e4h,091h,090h,090h,0e3h,041h,021h,0feh	; 677c  3.....!......A!.
	defb 006h,07bh,067h,0feh,0ffh,01eh,067h,0e9h,0d3h,0fah,000h,0e0h,090h,0c0h,0feh,00ch	; 678c  .{g...g.........
	defb 093h,067h,0c0h,0d5h,0f9h,024h,0e2h,0c5h,021h,020h,000h,0feh,018h,0a4h,067h,041h	; 679c  .g...$..! ....gA
	defb 040h,020h,0feh,007h,0abh,067h,040h,070h,040h,030h,0feh,0ffh,0a4h,067h,0d3h,0fah	; 67ac  @ ...g@p@0...g..
	defb 000h,0e0h,0c1h,0feh,00ch,0bah,067h,0c0h,0dah,0fch,022h,0e4h,090h,0e3h,000h,010h	; 67bc  ......g...".....
	defb 020h,0c1h,000h,0c8h,0feh,003h,0c4h,067h,0e4h,090h,0e3h,000h,020h,040h,0c1h,020h	; 67cc   ......g.... @.
	defb 0c3h,0d5h,0fbh,037h,0e4h,071h,070h,060h,071h,070h,060h,071h,0feh,0ffh,0c4h,067h	; 67dc  ...7.qp`qp`q...g
	defb 021h,013h,0e1h,055h,022h,000h,015h,0e1h,088h,0ffh,0e9h,0d8h,0fbh,033h,0e1h,090h	; 67ec  !..U"........3..
	defb 070h,092h,020h,040h,070h,020h,040h,020h,000h,0e2h,094h,0c3h,0c3h,0ffh,0d8h,0fbh	; 67fc  p. @p @ ........
	defb 033h,0e1h,040h,020h,042h,0e2h,090h,0b0h,0e1h,020h,0e2h,090h,0b0h,090h,070h,044h	; 680c  3.@ B.... ....pD
	defb 0c7h,0ffh,0d1h,0fah,033h,0e2h,0c0h,0d8h,090h,070h,092h,020h,040h,070h,020h,040h	; 681c  ....3....p. @p @
	defb 020h,000h,0e3h,094h,0c7h,0ffh,0e9h,0d8h,0fbh,033h,0e1h,090h,070h,092h,020h,040h	; 682c   ........3..p. @
	defb 070h,0d9h,020h,040h,0dah,020h,000h,0e2h,094h,0ffh,0d8h,0fbh,033h,0e1h,040h,020h	; 683c  p. @. ......3.@
	defb 042h,0e2h,090h,0b0h,0e1h,020h,0d9h,0e2h,090h,0b0h,0dah,090h,070h,044h,0ffh,0d8h	; 684c  B.... ......pD..
	defb 0fch,033h,0e4h,091h,0e3h,091h,020h,041h,070h,0d9h,020h,040h,0dah,020h,000h,0e4h	; 685c  .3.... Ap. @. ..
	defb 094h,0ffh,0ffh	; 686c

; ----------------------------------------------------------------------
; DATOS partituras_686F: partituras de la musica SCC (las leen las rutinas del
;   motor SCC): hasta el ultimo byte que lee con todas las musicas de su tabla
;   y todos los efectos que pide el juego (tools/lee_datos_scc.py)
;   0x686f..0x71c4  (2389 bytes)
DATA_partituras_686F:
	defb 0feh,001h,0f8h,023h,0e9h,008h,0eah,00dh,0dbh,002h,0ebh,031h,080h,0d3h,021h,000h	; 686f  ...#.......1..!.
	defb 021h,0d4h,070h,080h,090h,0ech,0eah,002h,091h,0eah,00dh,0c1h,0ebh,002h,070h,0d3h	; 687f  !.p...........p.
	defb 007h,0ech,0eah,001h,005h,0e9h,002h,0f8h,005h,0eah,002h,0d4h,0b0h,0a0h,090h,080h	; 688f  ................
	defb 0eah,003h,070h,060h,050h,040h,030h,020h,010h,000h,0eah,004h,0d5h,0b0h,0a0h,090h	; 689f  ..p`P@0 ........
	defb 080h,070h,060h,050h,040h,030h,020h,010h,000h,0e9h,008h,0eah,00dh,0f8h,023h,0ebh	; 68af  .p`P@0 .......#.
	defb 021h,080h,0d3h,021h,0ech,0eah,001h,021h,0eah,00dh,0ebh,021h,080h,0cbh,001h,0ech	; 68bf  !..!...!...!....
	defb 0eah,001h,001h,0eah,00dh,0dbh,003h,0ebh,021h,080h,0c5h,0d4h,091h,0d3h,001h,011h	; 68cf  ........!.......
	defb 0fdh,06fh,068h,0feh,004h,0f8h,005h,0e9h,008h,0d0h,081h,080h,080h,0feh,004h,0d1h	; 68df  .oh.............
	defb 073h,0feh,004h,0d0h,081h,080h,080h,0feh,004h,0d1h,083h,0feh,004h,0d0h,081h,080h	; 68ef  s...............
	defb 080h,0feh,004h,0d1h,075h,091h,091h,091h,0fdh,0e2h,068h,0feh,001h,0f8h,00bh,0e9h	; 68ff  ....u.....h.....
	defb 008h,0eah,00ah,0dbh,002h,0ebh,031h,080h,0d2h,021h,000h,021h,0d3h,070h,080h,090h	; 690f  ......1..!.!.p..
	defb 0ech,0eah,001h,091h,0eah,00ah,0c1h,0ebh,002h,070h,0d2h,007h,0ech,0eah,001h,003h	; 691f  .........p......
	defb 0c5h,0e9h,002h,0f8h,01dh,0eah,009h,0ddh,034h,032h,0d2h,093h,093h,0e9h,008h,0eah	; 692f  ........42......
	defb 00ah,0f8h,00bh,0ebh,021h,080h,0d2h,021h,0ech,0eah,001h,021h,0eah,00ah,0ebh,021h	; 693f  ....!..!...!...!
	defb 080h,0cbh,001h,0ech,0eah,001h,001h,0eah,00ah,0dbh,003h,0ebh,031h,080h,0c5h,0d3h	; 694f  ............1...
	defb 091h,0d2h,001h,011h,0fdh,00ah,069h,0feh,001h,0f8h,00bh,0e9h,008h,0eah,00ah,0dbh	; 695f  ......i.........
	defb 002h,0ebh,031h,080h,0d3h,091h,090h,091h,020h,030h,040h,0ech,0eah,001h,041h,0eah	; 696f  ..1..... 0@...A.
	defb 00ah,0c1h,0ebh,002h,070h,077h,0ech,0eah,001h,071h,0ddh,027h,032h,0d6h,005h,004h	; 697f  ....pw...q.'2...
	defb 0eah,008h,020h,030h,043h,0d6h,009h,007h,071h,0e9h,002h,0f8h,01dh,0d8h,0eah,009h	; 698f  .. 0C...q.......
	defb 0ddh,034h,032h,0d1h,023h,023h,0e9h,008h,0eah,00ah,0f8h,00bh,0d6h,005h,003h,0ebh	; 699f  .42.##..........
	defb 021h,080h,0d3h,091h,0ech,0eah,001h,091h,0f8h,00dh,0eah,008h,0ebh,061h,080h,0c1h	; 69af  !............a..
	defb 0d3h,090h,090h,0ech,0eah,001h,091h,0c5h,0f8h,00bh,0eah,00ah,0ebh,021h,080h,071h	; 69bf  .............!.q
	defb 0ech,0eah,001h,071h,0f8h,00dh,0eah,008h,0ebh,061h,080h,0c1h,0d3h,070h,070h,0c1h	; 69cf  ...q.....a...pp.
	defb 0d8h,0f8h,00bh,0eah,00ah,0dbh,003h,0ebh,021h,080h,0d3h,041h,071h,081h,0fdh,066h	; 69df  ........!..Aq..f
	defb 069h,0feh,001h,0eeh,001h,0f8h,00bh,0e9h,008h,0eah,003h,0dbh,003h,0ebh,001h,010h	; 69ef  i...............
	defb 0d2h,022h,000h,021h,0d3h,070h,080h,0eah,001h,0c4h,0d2h,006h,0c1h,0efh,0dbh,002h	; 69ff  .".!.p..........
	defb 0ddh,037h,032h,0d6h,005h,004h,0f8h,00dh,0eah,009h,0d3h,070h,080h,093h,0d6h,009h	; 6a0f  .72........p....
	defb 007h,0d2h,003h,0eah,009h,0ebh,061h,080h,0d6h,009h,004h,0d2h,021h,0ech,0eah,002h	; 6a1f  ......a.....!...
	defb 0e9h,002h,010h,000h,0d3h,0b0h,0a0h,090h,080h,070h,060h,0e9h,008h,0ebh,061h,080h	; 6a2f  .........p`...a.
	defb 0eah,009h,0c1h,0d3h,020h,020h,0ech,0eah,001h,021h,0ebh,061h,080h,0c5h,0eah,009h	; 6a3f  ....  ...!.a....
	defb 0d2h,001h,0ech,0eah,002h,0e9h,002h,0d3h,0b0h,0a0h,090h,080h,070h,060h,050h,040h	; 6a4f  ............p`P@
	defb 0e9h,008h,0ebh,061h,080h,0eah,009h,0c1h,0d3h,000h,000h,0eah,00ah,0dch,0d8h,0dbh	; 6a5f  ...a............
	defb 003h,0ebh,031h,080h,0d3h,0c1h,041h,041h,041h,0fdh,0f0h,069h,0feh,001h,0eeh,001h	; 6a6f  ..1...AAA..i....
	defb 0f8h,00bh,0e9h,007h,0eah,006h,0edh,005h,0ebh,081h,010h,0d2h,041h,020h,042h,0d3h	; 6a7f  ............A B.
	defb 090h,0b0h,0d2h,040h,0d3h,090h,0b0h,090h,070h,041h,070h,0feh,004h,0f8h,005h,0d0h	; 6a8f  ...@....pAp.....
	defb 050h,050h,050h,050h,081h,050h,050h,050h,050h,081h,081h,081h,0feh,001h,0f8h,00dh	; 6a9f  PPPP.PPPP.......
	defb 0eah,006h,0dbh,001h,0ebh,031h,070h,0d3h,091h,090h,090h,0d2h,001h,0d3h,091h,0fbh	; 6aaf  .....1p.........
	defb 002h,0b6h,06ah,071h,070h,070h,0b1h,071h,0fbh,002h,0c2h,06ah,091h,090h,090h,0d2h	; 6abf  ..jqpp.q...j....
	defb 001h,0d3h,091h,0fbh,002h,0cbh,06ah,071h,070h,070h,0b1h,071h,091h,090h,090h,0d2h	; 6acf  ......jqpp.q....
	defb 001h,0d3h,091h,051h,050h,050h,091h,051h,071h,070h,070h,0b1h,071h,091h,090h,090h	; 6adf  ...QPP.Qqpp.q...
	defb 0d2h,001h,0d3h,091h,0fbh,002h,0ech,06ah,0feh,004h,0e9h,007h,0f8h,005h,081h,080h	; 6aef  .......j........
	defb 080h,053h,081h,080h,080h,073h,081h,080h,080h,063h,081h,080h,080h,073h,0feh,001h	; 6aff  .S...s...c...s..
	defb 0d6h,008h,003h,0f8h,003h,0eah,009h,0edh,003h,0ebh,082h,050h,0d3h,04fh,07fh,07fh	; 6b0f  ...........P.O..
	defb 04bh,0ech,0d8h,0eah,002h,043h,0fdh,07bh,06ah,0feh,001h,0f8h,00bh,0f2h,020h,0f1h	; 6b1f  K....C.{j..... .
	defb 052h,0e9h,007h,0eah,00ah,0dbh,002h,0ebh,011h,032h,0d6h,003h,001h,0d2h,090h,070h	; 6b2f  R........2.....p
	defb 092h,0d6h,003h,002h,020h,040h,070h,020h,040h,020h,000h,0d3h,091h,0d2h,001h,041h	; 6b3f  .... @p @ .....A
	defb 020h,000h,0d3h,091h,0d2h,041h,020h,000h,0d3h,091h,091h,040h,070h,0d6h,002h,002h	; 6b4f   ....A ....@p...
	defb 0ebh,011h,050h,093h,071h,095h,0ech,0eah,002h,091h,0ebh,011h,050h,0eah,00ah,090h	; 6b5f  ..P.q.......P...
	defb 0d2h,000h,023h,001h,045h,041h,071h,095h,0d1h,001h,0d2h,072h,090h,042h,070h,020h	; 6b6f  ..#.EAq....r.Bp
	defb 040h,020h,000h,021h,041h,073h,041h,071h,095h,0d1h,001h,022h,040h,002h,020h,020h	; 6b7f  @ .!AsAq..."@.
	defb 000h,0d2h,090h,0d1h,000h,0d2h,071h,040h,070h,095h,0ech,0eah,002h,091h,0feh,001h	; 6b8f  ......q@p.......
	defb 0e9h,007h,0f8h,007h,0eah,007h,0d6h,008h,002h,0ebh,002h,023h,0d2h,041h,020h,000h	; 6b9f  ...........#.A .
	defb 021h,000h,0d3h,090h,0d2h,001h,0d3h,090h,070h,090h,070h,041h,0fbh,002h,0a3h,06bh	; 6baf  !.......p.pA...k
	defb 0f8h,003h,0edh,003h,0ebh,082h,050h,0eah,00ah,0d6h,006h,003h,0d3h,09fh,0d2h,00fh	; 6bbf  ......P.........
	defb 0d3h,0bdh,040h,070h,09bh,0e9h,001h,0f8h,00ah,0ebh,001h,010h,0eah,004h,0d2h,090h	; 6bcf  ..@p............
	defb 080h,070h,060h,050h,040h,030h,020h,010h,000h,0d3h,0b0h,0a0h,090h,080h,0eah,005h	; 6bdf  .p`P@0 .........
	defb 070h,060h,050h,040h,030h,020h,010h,0eah,006h,000h,0d4h,0b0h,0a0h,090h,080h,070h	; 6bef  p`P@0 .........p
	defb 060h,0d8h,0fdh,028h,06bh,0feh,001h,0f8h,05ch,0e9h,007h,0eah,00fh,0dbh,001h,0ebh	; 6bff  `..(k...\.......
	defb 061h,071h,0d4h,0c7h,0c7h,040h,041h,041h,0d5h,090h,0d4h,020h,040h,001h,0d3h,001h	; 6c0f  aq...@AA... @...
	defb 0d4h,0b1h,0d3h,0b1h,0d4h,090h,090h,0c0h,090h,0c0h,020h,040h,070h,090h,090h,0c0h	; 6c1f  .......... @p...
	defb 0d3h,020h,0c0h,000h,0d4h,090h,040h,070h,070h,0c0h,070h,0c0h,020h,040h,070h,070h	; 6c2f  . ....@pp.p. @pp
	defb 070h,0c0h,0d3h,020h,0c0h,000h,0d4h,0b0h,070h,090h,090h,0c0h,090h,0c0h,020h,040h	; 6c3f  p.. ....p..... @
	defb 070h,0fbh,002h,048h,06ch,070h,070h,0c0h,070h,0c0h,020h,040h,070h,090h,090h,0c0h	; 6c4f  p..Hlpp.p. @p...
	defb 090h,0c0h,040h,070h,090h,050h,050h,0c0h,050h,0c0h,000h,050h,090h,070h,070h,0c0h	; 6c5f  ..@p.PP.P..P.pp.
	defb 070h,0c0h,020h,070h,0b0h,090h,090h,0c0h,090h,0c0h,020h,040h,070h,090h,090h,0c0h	; 6c6f  p. p...... @p...
	defb 0d3h,020h,0c0h,000h,0d4h,0b0h,070h,0feh,001h,0f8h,023h,0eah,00dh,0ebh,051h,070h	; 6c7f  . ....p...#...Qp
	defb 0e9h,007h,0d5h,090h,090h,0ech,0eah,003h,090h,0ebh,051h,070h,0eah,00dh,090h,0d4h	; 6c8f  ..........Qp....
	defb 021h,001h,0d5h,090h,090h,0ech,0eah,003h,090h,0ebh,051h,070h,0eah,00dh,090h,0d4h	; 6c9f  !.........Qp....
	defb 041h,021h,0fbh,006h,091h,06ch,0fdh,004h,06ch,0feh,001h,0f8h,00bh,0e9h,007h,0eah	; 6caf  A!...l..l.......
	defb 009h,0dbh,002h,0ebh,011h,032h,0d2h,0d6h,002h,003h,040h,020h,042h,0d3h,090h,0b0h	; 6cbf  .....2....@ B...
	defb 0d2h,040h,0d3h,090h,0b0h,090h,070h,041h,071h,0b1h,090h,070h,041h,0f8h,002h,0b1h	; 6ccf  .@....pAq..pA...
	defb 090h,070h,041h,0f8h,00bh,041h,0d4h,0b0h,0d3h,020h,0f8h,00bh,0eah,00ah,0ebh,011h	; 6cdf  .pA..A... ......
	defb 050h,043h,021h,045h,0ech,0eah,001h,041h,0eah,00ah,0ebh,011h,050h,040h,070h,093h	; 6cef  PC!E...A....P@p.
	defb 071h,0b5h,091h,0d2h,021h,045h,071h,0d2h,022h,0d2h,040h,0d3h,0b2h,0d2h,020h,0d3h	; 6cff  q...!Eq.".@... .
	defb 090h,0b0h,090h,070h,091h,0b1h,0d2h,023h,0d3h,0b1h,0d2h,021h,045h,071h,092h,0b0h	; 6d0f  ...p...#...!Eq..
	defb 072h,090h,090h,070h,040h,070h,041h,0d3h,0b0h,0d2h,020h,045h,0ech,0eah,001h,041h	; 6d1f  r..p@pA... E...A
	defb 0feh,001h,0e9h,007h,0eeh,001h,0f8h,007h,0eah,004h,0c0h,0ebh,007h,040h,0d2h,041h	; 6d2f  .............@.A
	defb 020h,000h,021h,000h,0d3h,090h,0d2h,001h,0d3h,090h,070h,090h,070h,041h,0d2h,041h	; 6d3f   .!.......p.pA.A
	defb 020h,000h,021h,000h,0d3h,090h,0d2h,001h,0d3h,090h,070h,090h,070h,040h,0eah,008h	; 6d4f   .!.......p.p@..
	defb 0d6h,008h,002h,0ddh,026h,032h,0d2h,091h,070h,040h,071h,040h,020h,041h,020h,000h	; 6d5f  ....&2..p@q@ A .
	defb 020h,000h,0d3h,091h,0fbh,003h,065h,06dh,0d2h,091h,070h,040h,071h,040h,020h,041h	; 6d6f   .....em..p@q@ A
	defb 020h,000h,0e9h,001h,0eah,004h,0ebh,001h,010h,0d2h,020h,010h,000h,0d3h,0b0h,0a0h	; 6d7f   ......... .....
	defb 090h,080h,070h,060h,050h,040h,030h,020h,010h,0eah,005h,000h,0d4h,0b0h,0a0h,090h	; 6d8f  ..p`P@0 ........
	defb 080h,070h,060h,0eah,006h,050h,040h,030h,020h,010h,000h,0d4h,0b0h,0fdh,0b8h,06ch	; 6d9f  .p`..P@0 ......l
	defb 0feh,001h,0eeh,001h,0f8h,00bh,0f2h,020h,0f1h,052h,0e9h,007h,0eah,006h,0edh,005h	; 6daf  ....... .R......
	defb 0ebh,081h,010h,0d2h,091h,070h,092h,020h,040h,070h,020h,040h,020h,000h,0d3h,091h	; 6dbf  .....p. @p @ ...
	defb 0d2h,001h,041h,020h,000h,0d3h,091h,0d2h,041h,020h,000h,0d3h,091h,091h,040h,070h	; 6dcf  ..A ....A ....@p
	defb 093h,071h,097h,090h,0d2h,000h,023h,001h,045h,041h,071h,095h,0d1h,001h,0d2h,072h	; 6ddf  .q....#.EAq....r
	defb 090h,042h,070h,020h,040h,020h,000h,021h,041h,073h,041h,071h,095h,0d1h,001h,022h	; 6def  .Bp @ .!AsAq..."
	defb 040h,002h,020h,020h,000h,0d2h,090h,0d1h,000h,0d2h,071h,040h,070h,093h,0ech,0eah	; 6dff  @.  ......q@p...
	defb 001h,092h,0feh,001h,0f8h,05ch,0eah,00ch,0ebh,051h,070h,0e9h,007h,0d4h,090h,090h	; 6e0f  .....\...Qp.....
	defb 0ech,0eah,003h,090h,0ebh,051h,070h,0eah,00ch,090h,0d3h,021h,001h,0d4h,090h,090h	; 6e1f  .....Qp....!....
	defb 0ech,0eah,003h,090h,0ebh,051h,070h,0eah,00ch,090h,0d3h,041h,021h,0fbh,006h,01ch	; 6e2f  .....Qp....A!...
	defb 06eh,0fdh,0afh,06dh,0feh,001h,0f8h,023h,0e9h,006h,0eah,00dh,0ebh,041h,080h,0d5h	; 6e3f  n..m...#.....A..
	defb 091h,0d4h,001h,011h,021h,0ech,0eah,001h,021h,0ebh,031h,080h,0eah,00dh,0c1h,001h	; 6e4f  ....!...!.1.....
	defb 0ddh,006h,032h,0f8h,00ah,0eah,005h,0d2h,020h,0d1h,020h,020h,0d2h,020h,0eah,006h	; 6e5f  ..2..... .  . ..
	defb 0d2h,020h,0d1h,020h,020h,0d2h,020h,0eah,007h,0d2h,020h,0d1h,020h,020h,0d2h,020h	; 6e6f  . .  . ... .  .
	defb 0eah,008h,0d2h,020h,0d1h,020h,020h,0d2h,020h,0d1h,021h,0fbh,002h,043h,06eh,0eah	; 6e7f  ... .  . .!..Cn.
	defb 00dh,0f8h,023h,0ebh,041h,080h,0d5h,091h,0d4h,001h,021h,041h,0ech,0eah,001h,041h	; 6e8f  ..#.A.....!A...A
	defb 0ebh,031h,080h,0eah,00dh,0c1h,021h,0f8h,00ah,0ddh,006h,032h,0eah,005h,0d2h,040h	; 6e9f  .1....!....2...@
	defb 0d1h,040h,040h,0d2h,040h,0eah,007h,0d2h,040h,0d1h,040h,040h,0d2h,040h,0eah,00dh	; 6eaf  .@@.@...@.@@.@..
	defb 0dbh,002h,0ebh,009h,082h,0f8h,023h,0d5h,071h,070h,060h,071h,070h,060h,071h,0d8h	; 6ebf  ......#.qp`qp`q.
	defb 0fdh,043h,06eh,0feh,001h,0f8h,05ch,0e9h,006h,0eah,00bh,0ebh,041h,080h,0d4h,091h	; 6ecf  .Cn...\.....A...
	defb 0d3h,001h,011h,021h,0ech,0eah,001h,021h,0ebh,031h,080h,0eah,00bh,0c1h,0d3h,001h	; 6edf  ...!...!.1......
	defb 0ech,0eah,001h,001h,0cbh,0f8h,005h,0e9h,001h,0eah,003h,0d3h,090h,080h,070h,060h	; 6eef  ..............p`
	defb 050h,040h,030h,020h,010h,000h,0eah,004h,0d4h,0b0h,0a0h,090h,080h,070h,060h,050h	; 6eff  P@0 .........p`P
	defb 040h,030h,020h,010h,000h,0d5h,0b0h,0a0h,0fbh,002h,0d2h,06eh,0f8h,05ch,0e9h,006h	; 6f0f  @0 ........n.\..
	defb 0eah,00bh,0ebh,041h,080h,0d4h,091h,0d3h,001h,021h,041h,0ech,0eah,001h,041h,0eah	; 6f1f  ...A.....!A...A.
	defb 00bh,0ebh,031h,080h,0c1h,021h,0ech,0eah,001h,021h,0eah,00dh,0dbh,002h,0ebh,009h	; 6f2f  ..1..!...!......
	defb 096h,0c5h,0d4h,071h,070h,060h,071h,070h,060h,071h,0d8h,0fdh,0d2h,06eh,0feh,001h	; 6f3f  ...qp`qp`q...n..
	defb 0e9h,006h,0eah,007h,0ebh,000h,0f0h,0f8h,011h,0d2h,0c5h,0feh,001h,0f8h,00bh,0e9h	; 6f4f  ................
	defb 006h,0d6h,002h,002h,0eah,009h,0ddh,025h,042h,0d2h,021h,020h,000h,0fbh,010h,068h	; 6f5f  .......%B.! ...h
	defb 06fh,041h,040h,020h,0fbh,007h,070h,06fh,040h,070h,040h,030h,0fdh,05ah,06fh,0feh	; 6f6f  oA@ ..po@p@0.Zo.
	defb 001h,0f8h,017h,0e9h,006h,0c5h,0d6h,014h,004h,0f1h,011h,0eah,005h,0ebh,003h,020h	; 6f7f  ...............
	defb 0d2h,0c3h,002h,0ech,0eah,003h,021h,0d8h,0eah,003h,021h,0eah,004h,023h,0eah,005h	; 6f8f  ......!...!..#..
	defb 021h,0eah,006h,021h,0eah,005h,021h,0eah,003h,021h,0eah,002h,023h,0eah,001h,024h	; 6f9f  !..!..!..!..#..$
	defb 0c3h,0eah,005h,0d6h,014h,004h,0ebh,003h,020h,0d2h,002h,0ech,0eah,003h,021h,0d8h	; 6faf  ........ .....!.
	defb 0eah,003h,021h,0eah,004h,023h,0eah,005h,021h,0eah,006h,021h,0eah,005h,021h,0eah	; 6fbf  ..!..#..!..!..!.
	defb 003h,021h,0eah,002h,023h,0eah,001h,024h,0c3h,0eah,005h,0d6h,014h,004h,0ebh,003h	; 6fcf  .!..#..$........
	defb 020h,022h,0ech,0eah,003h,041h,0d8h,0eah,003h,041h,0eah,004h,043h,0eah,005h,041h	; 6fdf   "...A...A..C..A
	defb 0eah,006h,041h,0eah,005h,041h,0eah,003h,041h,0eah,002h,043h,0eah,001h,044h,0fdh	; 6fef  ..A..A..A..C..D.
	defb 085h,06fh,0feh,001h,0e9h,006h,0eah,007h,0ebh,000h,0f0h,0f8h,011h,0d2h,0c5h,0feh	; 6fff  .o..............
	defb 001h,0f8h,00dh,0e9h,006h,0d6h,002h,002h,0eah,009h,0ddh,025h,042h,0d3h,091h,090h	; 700f  ...........%B...
	defb 070h,0fbh,010h,01ch,070h,0b1h,0b0h,090h,0fbh,007h,024h,070h,0b0h,0d2h,020h,0d3h	; 701f  p...p.....$p.. .
	defb 0b0h,0b0h,0fdh,00eh,070h,0feh,001h,0f8h,00bh,0f2h,015h,0f1h,053h,0e9h,008h,0eah	; 702f  ....p.......S...
	defb 00bh,0ddh,046h,032h,0d6h,002h,004h,0d2h,090h,070h,092h,020h,040h,070h,020h,040h	; 703f  ..F2.....p. @p @
	defb 020h,000h,0ebh,017h,090h,0d3h,094h,0ech,0d8h,0eah,001h,091h,0c1h,0ffh,0feh,001h	; 704f   ...............
	defb 0eeh,001h,0f8h,00bh,0f2h,015h,0f1h,052h,0e9h,008h,0eah,007h,0ebh,001h,010h,0d2h	; 705f  .......R........
	defb 091h,070h,092h,020h,040h,070h,020h,040h,020h,000h,0ebh,017h,090h,0d3h,093h,0ech	; 706f  .p. @p @ .......
	defb 0d8h,0eah,001h,091h,0c1h,0ffh,0feh,001h,0f8h,023h,0e9h,008h,0eah,00bh,0ebh,025h	; 707f  .........#.....%
	defb 000h,0d4h,090h,070h,092h,020h,040h,070h,020h,040h,020h,000h,0eah,00ch,0d5h,096h	; 708f  ...p. @p @ .....
	defb 0c1h,0ffh,0feh,001h,0f8h,002h,0e9h,008h,0eah,00ah,0ddh,046h,032h,0d6h,002h,003h	; 709f  ...........F2...
	defb 0d2h,040h,020h,042h,0d3h,090h,0b0h,0d2h,020h,0d3h,090h,0b0h,090h,070h,0ebh,017h	; 70af  .@ B.... ....p..
	defb 090h,044h,0ech,0d8h,0eah,001h,041h,0c1h,0ffh,0feh,001h,0eeh,001h,0f8h,002h,0e9h	; 70bf  .D....A.........
	defb 008h,0eah,005h,0ebh,001h,010h,0d2h,041h,020h,042h,0d3h,090h,0b0h,0d2h,020h,0d3h	; 70cf  .......A B.... .
	defb 090h,0b0h,090h,070h,0ebh,017h,090h,043h,0ech,0d8h,0eah,001h,041h,0c1h,0ffh,0feh	; 70df  ...p...C....A...
	defb 001h,0f8h,00bh,0f2h,015h,0f1h,053h,0e9h,008h,0eah,00bh,0ddh,046h,032h,0d6h,002h	; 70ef  ......S.....F2..
	defb 004h,0d2h,090h,070h,092h,020h,040h,070h,0e9h,009h,020h,040h,0e9h,00ah,020h,000h	; 70ff  ...p. @p.. @.. .
	defb 0edh,009h,0ebh,087h,090h,0d6h,018h,004h,0d3h,093h,0ech,0d8h,0eah,001h,091h,0ffh	; 710f  ................
	defb 0feh,001h,0eeh,001h,0f8h,00bh,0f2h,015h,0f1h,053h,0e9h,008h,0eah,006h,0ebh,001h	; 711f  .........S......
	defb 010h,0d2h,091h,070h,092h,020h,040h,070h,0e9h,009h,020h,040h,0e9h,00ah,020h,000h	; 712f  ...p. @p.. @.. .
	defb 0d3h,093h,0e9h,00ch,0ech,0d8h,0eah,001h,090h,0ffh,0feh,001h,0f8h,023h,0e9h,008h	; 713f  .............#..
	defb 0eah,00ch,0ebh,022h,050h,0d5h,091h,0d4h,091h,020h,041h,070h,0e9h,009h,020h,040h	; 714f  ..."P.... Ap.. @
	defb 0e9h,00ah,020h,000h,0d6h,030h,004h,0d5h,093h,0ech,0d8h,0eah,001h,091h,0ffh,0feh	; 715f  .. ..0..........
	defb 001h,0f8h,002h,0e9h,008h,0eah,00ah,0ddh,046h,032h,0d6h,002h,003h,0d2h,040h,020h	; 716f  ........F2....@
	defb 042h,0d3h,090h,0b0h,0d2h,020h,0e9h,009h,0d3h,090h,0b0h,0e9h,00ah,090h,070h,0ebh	; 717f  B.... ........p.
	defb 017h,090h,0d6h,010h,004h,043h,0ech,0d8h,0eah,001h,041h,0ffh,0feh,001h,0eeh,001h	; 718f  .....C....A.....
	defb 0f8h,002h,0e9h,008h,0eah,006h,0ebh,001h,010h,0d2h,041h,020h,042h,0d3h,090h,0b0h	; 719f  ..........A B...
	defb 0d2h,020h,0e9h,009h,0d3h,090h,0b0h,0e9h,00ah,090h,070h,043h,0e9h,00ch,0ech,0d8h	; 71af  . ........pC....
	defb 0eah,001h,040h,0ffh,0ffh	; 71bf

; ----------------------------------------------------------------------
; DATOS restos: 3564 bytes que el motor no lee (con todas las musicas de su
;   tabla y todos los efectos que pide el juego), iguales byte a byte a los de
;   las de las otras tres imagenes de este disco en el mismo sitio: lo que
;   quedaba del grabado de otra imagen
;   0x71c4..0x7fb0  (3564 bytes)
DATA_restos:
	defb 0eah,005h,070h,0eah,006h,070h,0eah,007h,070h,0eah,008h,070h,0eah,009h,070h,0eah	; 71c4  ..p..p..p..p..p.
	defb 001h,071h,0eah,007h,070h,0eah,001h,071h,0eah,005h,070h,0eah,001h,071h,0f8h,00bh	; 71d4  .q..p..q..p..q..
	defb 0eah,009h,0ebh,002h,080h,0d1h,000h,0d2h,080h,0ech,0eah,003h,080h,0f8h,015h,0eah	; 71e4  ................
	defb 006h,0d1h,000h,0d2h,080h,0eah,002h,0d1h,000h,0d2h,080h,0eah,001h,080h,0fbh,002h	; 71f4  ................
	defb 0e2h,071h,0f8h,00bh,0ebh,002h,070h,0eah,009h,0d1h,030h,020h,000h,0eah,004h,000h	; 7204  .q....p...0 ....
	defb 0f8h,015h,0eah,005h,030h,020h,000h,0d2h,0a0h,0f8h,00bh,0eah,009h,0d1h,030h,020h	; 7214  ....0 ........0
	defb 000h,0eah,004h,000h,0f8h,015h,0eah,005h,030h,020h,000h,0d2h,0a0h,0f8h,00bh,0eah	; 7224  ........0 ......
	defb 009h,0edh,005h,0d6h,008h,004h,0ebh,087h,030h,0d1h,03dh,0d8h,0ech,0eah,003h,031h	; 7234  ........0.=....1
	defb 0fdh,02dh,071h,0feh,001h,0e9h,006h,0f8h,00bh,0dbh,002h,0eah,00ah,0ebh,031h,080h	; 7244  .-q...........1.
	defb 0d2h,031h,000h,0eah,001h,000h,0eah,00ah,0c1h,0f8h,01dh,0eah,009h,0d1h,001h,0d2h	; 7254  .1..............
	defb 071h,0eah,003h,071h,0f8h,002h,0ebh,031h,080h,0dbh,003h,0eah,009h,0d3h,050h,070h	; 7264  q..q...1......Pp
	defb 080h,0a0h,0d2h,000h,0eah,003h,000h,0eah,00ah,0d3h,080h,0d2h,000h,0d3h,020h,030h	; 7274  .............. 0
	defb 050h,030h,020h,0eah,003h,020h,0eah,009h,0d4h,0a0h,0d3h,020h,050h,020h,0a0h,050h	; 7284  P0 .. ..... P .P
	defb 0ebh,003h,070h,0d2h,004h,0eah,003h,000h,0dbh,003h,0eah,009h,0ebh,021h,080h,020h	; 7294  ..p..........!.
	defb 030h,021h,003h,0d3h,070h,0a0h,0d2h,002h,020h,030h,050h,070h,050h,030h,020h,002h	; 72a4  0!..p... 0PpP0 .
	defb 0eah,003h,000h,0eah,009h,0d3h,070h,0a0h,0fbh,002h,047h,072h,0feh,001h,0e9h,006h	; 72b4  ......p...Gr....
	defb 0f8h,01dh,0eah,002h,0ech,0d2h,000h,0eah,003h,000h,0eah,004h,000h,0eah,005h,000h	; 72c4  ................
	defb 0eah,006h,000h,0eah,007h,000h,0eah,008h,000h,0eah,009h,000h,0eah,001h,001h,0eah	; 72d4  ................
	defb 007h,000h,0eah,001h,001h,0eah,005h,000h,0eah,001h,001h,0f8h,01dh,0eah,00ah,0ebh	; 72e4  ................
	defb 002h,080h,030h,000h,0ech,0eah,003h,000h,0eah,006h,0f8h,05ch,030h,000h,0eah,002h	; 72f4  ..0........\0...
	defb 030h,000h,0eah,001h,000h,0fbh,002h,0efh,072h,0f8h,01dh,0ebh,002h,070h,0eah,00ah	; 7304  0.......r....p..
	defb 070h,050h,030h,0eah,004h,030h,0f8h,05ch,0eah,005h,070h,050h,030h,020h,0f8h,01dh	; 7314  pP0..0.\..pP0 ..
	defb 0eah,00ah,080h,070h,050h,0eah,004h,050h,0f8h,05ch,0eah,005h,080h,070h,050h,0a0h	; 7324  ...pP..P.\...pP.
	defb 0f8h,01dh,0eah,00ah,0edh,005h,0d6h,008h,004h,0ebh,087h,030h,0d1h,00bh,0feh,001h	; 7334  ...........0....
	defb 0e9h,002h,0d8h,0f8h,01ah,0eah,00ah,0ebh,031h,080h,0d0h,000h,0d1h,0b0h,0a0h,090h	; 7344  ........1.......
	defb 080h,070h,060h,0eah,009h,050h,040h,030h,020h,010h,0fdh,047h,072h,0feh,001h,0e9h	; 7354  .p`..P@0 ..Gr...
	defb 007h,0f2h,020h,0f1h,042h,0f8h,01dh,0eah,00ah,0dbh,004h,0ebh,031h,060h,0d2h,000h	; 7364  .. .B.......1`..
	defb 020h,030h,070h,0d1h,001h,0d2h,071h,0ebh,011h,070h,063h,0eah,004h,061h,0eah,00ah	; 7374   0p...q..pc..a..
	defb 061h,053h,0eah,004h,051h,0eah,00ah,031h,003h,0eah,004h,000h,0ebh,031h,060h,0eah	; 7384  aS..Q..1.....1`.
	defb 00ah,0d3h,0b0h,0a0h,0b0h,0d2h,000h,020h,030h,070h,0d1h,001h,0d2h,071h,063h,0eah	; 7394  ....... 0p...qc.
	defb 004h,061h,0eah,00ah,061h,053h,070h,050h,030h,010h,003h,0dch,0ech,0eah,002h,003h	; 73a4  .a..aSpP0.......
	defb 0feh,001h,0e9h,007h,0f2h,020h,0f1h,042h,0f8h,01dh,0eah,00ah,0dbh,004h,0ebh,041h	; 73b4  ..... .B.......A
	defb 050h,0d2h,030h,070h,0fbh,004h,0c5h,073h,060h,090h,0fbh,004h,0cch,073h,050h,080h	; 73c4  P.0p...s`....sP.
	defb 0fbh,003h,0d2h,073h,0d1h,010h,050h,0ebh,001h,070h,031h,000h,0d2h,072h,0eah,004h	; 73d4  ...s..P..p1..r..
	defb 071h,0ebh,041h,050h,0eah,00ah,030h,070h,0fbh,004h,0eah,073h,060h,090h,0fbh,004h	; 73e4  q.AP..0p...s`...
	defb 0f0h,073h,050h,080h,0fbh,003h,0f6h,073h,0d1h,010h,050h,030h,000h,0d2h,0b0h,080h	; 73f4  .sP....s..P0....
	defb 070h,050h,030h,020h,0fdh,061h,073h,0feh,001h,0e9h,007h,0f2h,020h,0f1h,041h,0f8h	; 7404  pP0 .as..... .A.
	defb 015h,0eah,00ch,0dbh,004h,0ebh,031h,060h,0d1h,000h,020h,030h,070h,0d0h,001h,0d1h	; 7414  ......1`.. 0p...
	defb 071h,0ebh,011h,070h,063h,0eah,004h,061h,0eah,00ch,061h,053h,0eah,004h,051h,0eah	; 7424  q..pc..a..aS..Q.
	defb 00ch,031h,003h,0eah,004h,000h,0ebh,031h,060h,0eah,00ch,0d2h,0b0h,0a0h,0b0h,0d1h	; 7434  .1.....1`.......
	defb 000h,020h,030h,070h,0d0h,001h,0d1h,071h,063h,0eah,004h,061h,0eah,00ch,061h,053h	; 7444  . 0p...qc..a..aS
	defb 070h,050h,030h,010h,003h,0dch,0ech,0eah,002h,003h,0feh,001h,0e9h,007h,0f2h,020h	; 7454  pP0............
	defb 0f1h,041h,0f8h,05ch,0eah,00bh,0dbh,004h,0ebh,041h,050h,0d1h,030h,070h,0fbh,004h	; 7464  .A.\.....AP.0p..
	defb 06fh,074h,060h,090h,0fbh,004h,076h,074h,050h,080h,0fbh,003h,07ch,074h,0d0h,010h	; 7474  ot`...vtP...|t..
	defb 050h,0ebh,001h,070h,031h,000h,0d1h,072h,0eah,004h,071h,0ebh,041h,050h,0eah,00bh	; 7484  P..p1..r..q.AP..
	defb 030h,070h,0fbh,004h,094h,074h,060h,090h,0fbh,004h,09ah,074h,050h,080h,0fbh,003h	; 7494  0p...t`....tP...
	defb 0a0h,074h,0d0h,010h,050h,030h,000h,0d1h,0b0h,080h,070h,050h,030h,020h,0fdh,00bh	; 74a4  .t..P0....pP0 ..
	defb 074h,0feh,001h,0e9h,007h,0f8h,023h,0eah,00bh,0ebh,051h,080h,0dbh,005h,0d3h,000h	; 74b4  t.....#...Q.....
	defb 030h,0d4h,070h,0d3h,030h,0fbh,002h,0b5h,074h,0d3h,020h,060h,0d4h,090h,0d3h,060h	; 74c4  0.p.0...t. `...`
	defb 0fbh,002h,0cdh,074h,010h,050h,0d4h,080h,0d3h,050h,0fbh,002h,0d8h,074h,000h,030h	; 74d4  ...t.P...P...t.0
	defb 0d4h,070h,0d3h,030h,000h,0d4h,0b0h,0a0h,0b0h,0d3h,000h,030h,0d4h,070h,0d3h,030h	; 74e4  .p.0.......0.p.0
	defb 0fbh,002h,0edh,074h,0d3h,020h,060h,0d4h,090h,0d3h,060h,0fbh,002h,0f8h,074h,0d3h	; 74f4  ...t. `...`...t.
	defb 020h,050h,0d4h,080h,0d3h,050h,0fbh,002h,003h,075h,000h,030h,0d4h,070h,0d3h,030h	; 7504   P...P...u.0.p.0
	defb 0fbh,003h,00eh,075h,000h,0d4h,0b0h,0d3h,000h,010h,020h,060h,0d4h,090h,0d3h,060h	; 7514  ...u...... `...`
	defb 0fbh,002h,01eh,075h,010h,050h,0d4h,080h,0d3h,050h,0fbh,002h,028h,075h,000h,0d2h	; 7524  ...u.P...P..(u..
	defb 000h,0d3h,0b0h,080h,070h,050h,030h,020h,0fdh,0b5h,074h,0feh,001h,0eeh,001h,0e9h	; 7534  ....pP0 ..t.....
	defb 007h,0f2h,020h,0f1h,042h,0f8h,015h,0eah,006h,0ebh,007h,010h,0d1h,001h,020h,030h	; 7544  .. .B......... 0
	defb 070h,0d0h,001h,0d1h,071h,065h,061h,055h,031h,004h,0d2h,0b0h,0a0h,0b0h,0d1h,000h	; 7554  p...qeaU1.......
	defb 020h,030h,070h,0d0h,001h,0d1h,071h,065h,061h,053h,070h,050h,030h,010h,004h,0ech	; 7564   0p...qeaSpP0...
	defb 0eah,002h,001h,0efh,0feh,001h,0e9h,007h,0f2h,020h,0f1h,041h,0f8h,002h,0eah,005h	; 7574  ......... .A....
	defb 0ebh,001h,010h,0c0h,0d1h,030h,070h,0fbh,004h,088h,075h,060h,090h,0fbh,004h,08fh	; 7584  .....0p...u`....
	defb 075h,050h,080h,0fbh,003h,095h,075h,0d0h,010h,050h,0eeh,001h,031h,000h,0d1h,072h	; 7594  uP....u..P..1..r
	defb 0eah,003h,071h,0eah,004h,0efh,030h,070h,0fbh,004h,0aah,075h,060h,090h,0fbh,004h	; 75a4  ..q...0p...u`...
	defb 0b0h,075h,050h,080h,0fbh,003h,0b6h,075h,0d0h,010h,050h,0eah,005h,030h,000h,0d1h	; 75b4  .uP....u..P..0..
	defb 0b0h,080h,070h,050h,030h,0fdh,03fh,075h,0feh,001h,0e9h,007h,0f2h,020h,0f1h,041h	; 75c4  ..pP0.?u..... .A
	defb 0f8h,015h,0eah,00ah,0dbh,004h,0ebh,031h,060h,0d2h,070h,0a0h,0d1h,000h,030h,071h	; 75d4  .......1`.p...0q
	defb 001h,0ebh,011h,070h,023h,0eah,004h,021h,0eah,00ah,021h,023h,0eah,004h,021h,0eah	; 75e4  ...p#..!..!#..!.
	defb 00ah,001h,0d2h,073h,0eah,004h,070h,0ebh,031h,060h,0eah,00ah,0d2h,070h,070h,070h	; 75f4  ...s..p.1`...ppp
	defb 0d2h,070h,0a0h,0d1h,000h,030h,071h,001h,023h,0eah,004h,021h,0eah,00ah,021h,023h	; 7604  .p...0q.#..!..!#
	defb 010h,010h,0d2h,0a0h,080h,075h,0dch,0ech,0eah,002h,071h,0feh,001h,0e9h,007h,0f2h	; 7614  .....u....q.....
	defb 020h,0f1h,041h,0f8h,009h,0eah,00ah,0dbh,004h,0ebh,041h,050h,0d1h,000h,030h,0fbh	; 7624   .A.......AP..0.
	defb 004h,030h,076h,020h,060h,0fbh,004h,037h,076h,010h,050h,0fbh,003h,03dh,076h,080h	; 7634  .0v `..7v.P..=v.
	defb 0d0h,010h,0ebh,001h,070h,001h,0d1h,070h,032h,0eah,004h,031h,0ebh,041h,050h,0eah	; 7644  ....p..p2..1.AP.
	defb 00ah,000h,030h,0fbh,004h,055h,076h,020h,060h,0fbh,004h,05bh,076h,010h,050h,0fbh	; 7654  ..0..Uv `..[v.P.
	defb 003h,061h,076h,080h,0d0h,010h,000h,0d1h,070h,060h,050h,000h,0d2h,0a0h,080h,070h	; 7664  .av.....p`P....p
	defb 0fdh,0cch,075h,0feh,001h,0f8h,023h,0e9h,008h,0eah,00dh,0dbh,004h,0ebh,009h,077h	; 7674  ..u...#........w
	defb 0c1h,0d4h,070h,040h,010h,0d5h,0a0h,0fbh,004h,085h,076h,060h,030h,000h,0d5h,090h	; 7684  ..p@......v`0...
	defb 0fbh,004h,08fh,076h,0d5h,0a0h,0d4h,010h,040h,070h,040h,070h,0a0h,070h,030h,060h	; 7694  ...v....@p@p.p0`
	defb 090h,0d3h,000h,0d4h,090h,0d3h,000h,030h,000h,0fbh,002h,098h,076h,0fdh,085h,076h	; 76a4  .......0....v..v
	defb 0feh,001h,0f8h,015h,0e9h,008h,0eah,007h,0ebh,001h,010h,0c2h,0d2h,070h,040h,010h	; 76b4  .............p@.
	defb 0d3h,0a0h,0fbh,004h,0c0h,076h,060h,030h,000h,0d3h,090h,0fbh,004h,0cah,076h,0eah	; 76c4  .....v`0......v.
	defb 008h,0d3h,0a0h,0d2h,010h,040h,070h,040h,070h,0a0h,070h,030h,060h,090h,0d1h,000h	; 76d4  .....@p@p.p0`...
	defb 0d2h,090h,0d1h,000h,030h,000h,0fbh,002h,0d3h,076h,0fdh,0c0h,076h,0feh,001h,0f8h	; 76e4  ....0....v..v...
	defb 01ah,0e9h,008h,0dbh,003h,0eah,008h,0ebh,031h,080h,0c1h,0d2h,070h,040h,010h,0d3h	; 76f4  ........1...p@..
	defb 0a0h,0fbh,004h,0ffh,076h,060h,030h,000h,0d3h,090h,0fbh,004h,009h,077h,0d3h,0a0h	; 7704  ....v`0......w..
	defb 0d2h,010h,040h,070h,040h,070h,0a0h,070h,030h,060h,090h,0d1h,000h,0d2h,090h,0d1h	; 7714  ..@p@p.p0`......
	defb 000h,030h,000h,0fbh,002h,012h,077h,0fdh,0ffh,076h,0feh,001h,0f8h,015h,0e9h,008h	; 7724  .0....w..v......
	defb 0eah,00bh,0dbh,003h,0ebh,051h,070h,0c1h,0d2h,070h,040h,010h,0d3h,0a0h,0fbh,004h	; 7734  .....Qp..p@.....
	defb 03ch,077h,060h,030h,000h,0d3h,090h,0fbh,004h,046h,077h,0ebh,021h,070h,0d3h,0a0h	; 7744  <w`0.....Fw.!p..
	defb 0d2h,010h,040h,070h,040h,070h,0a0h,070h,030h,060h,090h,0d1h,000h,0d2h,090h,0d1h	; 7754  ..@p@p.p0`......
	defb 000h,030h,000h,0fbh,002h,04fh,077h,0fdh,03ch,077h,0feh,001h,0f8h,015h,0e9h,008h	; 7764  .0...Ow.<w......
	defb 0eah,00ah,0dbh,003h,0ebh,021h,070h,0c1h,0d2h,040h,010h,0d3h,0a0h,070h,0fbh,004h	; 7774  .....!p..@...p..
	defb 07ch,077h,0d3h,030h,000h,090h,060h,0fbh,004h,086h,077h,0d3h,070h,0a0h,0d2h,010h	; 7784  |w.0..`...w.p...
	defb 040h,010h,040h,070h,040h,000h,030h,060h,090h,060h,090h,0d1h,000h,0d2h,090h,0fbh	; 7794  @.@p@.0`.`......
	defb 002h,08fh,077h,0fdh,07ch,077h,0feh,001h,0e9h,00ah,0f8h,023h,0d6h,010h,002h,0eah	; 77a4  ..w.|w.....#....
	defb 00ah,0edh,007h,0ebh,081h,040h,0c0h,0d3h,00bh,01bh,03bh,0d4h,0bbh,0d3h,01bh,04bh	; 77b4  .....@.........K
	defb 01bh,0fdh,0bbh,077h,0feh,001h,0e9h,00ah,0f8h,023h,0d6h,030h,002h,0eah,00dh,0edh	; 77c4  ...w.....#.0....
	defb 00ah,0ebh,081h,050h,0c0h,0d4h,00bh,01bh,03bh,0d5h,0bbh,0d4h,01bh,04bh,01bh,0fdh	; 77d4  ...P.........K..
	defb 0d9h,077h,0feh,001h,0e9h,002h,0d6h,002h,001h,0f8h,00bh,0eah,00ah,0ebh,003h,080h	; 77e4  .w..............
	defb 0c4h,0eah,00ah,0d2h,070h,0eah,002h,070h,0eah,00ah,070h,0eah,002h,070h,0eah,00ah	; 77f4  ....p..p..p..p..
	defb 070h,0eah,002h,070h,0eah,00ah,070h,0eah,002h,070h,0eah,00ah,070h,0eah,002h,070h	; 7804  p..p..p..p..p..p
	defb 0eah,00ah,0d1h,000h,0eah,002h,000h,0eah,00ah,000h,0eah,002h,000h,0eah,00ah,000h	; 7814  ................
	defb 0eah,002h,000h,0eah,00ah,000h,0eah,002h,000h,0eah,00ah,000h,0eah,002h,000h,0eah	; 7824  ................
	defb 00ah,0d2h,0b0h,0eah,002h,0b0h,0eah,00ah,0b0h,0eah,002h,0b0h,0eah,00ah,0b0h,0eah	; 7834  ................
	defb 002h,0b0h,0eah,00ah,0b0h,0eah,002h,0b0h,0eah,00ah,0b0h,0eah,002h,0b0h,0fbh,00ah	; 7844  ................
	defb 0f5h,077h,0feh,001h,0e9h,002h,0d6h,002h,001h,0f8h,00bh,0eah,00ah,0ebh,003h,080h	; 7854  .w..............
	defb 0eah,00ah,0d2h,070h,0eah,002h,070h,0eah,00ah,070h,0eah,002h,070h,0eah,00ah,070h	; 7864  ...p..p..p..p..p
	defb 0eah,002h,070h,0eah,00ah,070h,0eah,002h,070h,0eah,00ah,070h,0eah,002h,070h,0eah	; 7874  ..p..p..p..p..p.
	defb 00ah,0d1h,010h,0eah,002h,010h,0eah,00ah,010h,0eah,002h,010h,0eah,00ah,010h,0eah	; 7884  ................
	defb 002h,010h,0eah,00ah,010h,0eah,002h,010h,0eah,00ah,010h,0eah,002h,010h,0eah,00ah	; 7894  ................
	defb 0d2h,0a0h,0eah,002h,0a0h,0eah,00ah,0a0h,0eah,002h,0a0h,0eah,00ah,0a0h,0eah,002h	; 78a4  ................
	defb 0a0h,0eah,00ah,0a0h,0eah,002h,0a0h,0eah,00ah,0a0h,0eah,002h,0a0h,0fbh,004h,056h	; 78b4  ...............V
	defb 078h,0fdh,0f5h,077h,0feh,001h,0eeh,002h,0e9h,002h,0eeh,004h,0f8h,05ch,0eah,00ah	; 78c4  x..w.........\..
	defb 0ebh,003h,080h,0c4h,0eah,00ah,0d2h,070h,0eah,002h,070h,0eah,00ah,070h,0eah,002h	; 78d4  .......p..p..p..
	defb 070h,0eah,00ah,070h,0eah,002h,070h,0eah,00ah,070h,0eah,002h,070h,0eah,00ah,070h	; 78e4  p..p..p..p..p..p
	defb 0eah,002h,070h,0eah,00ah,0d1h,000h,0eah,002h,000h,0eah,00ah,000h,0eah,002h,000h	; 78f4  ..p.............
	defb 0eah,00ah,000h,0eah,002h,000h,0eah,00ah,000h,0eah,002h,000h,0eah,00ah,000h,0eah	; 7904  ................
	defb 002h,000h,0eah,00ah,0d2h,0b0h,0eah,002h,0b0h,0eah,00ah,0b0h,0eah,002h,0b0h,0eah	; 7914  ................
	defb 00ah,0b0h,0eah,002h,0b0h,0eah,00ah,0b0h,0eah,002h,0b0h,0eah,00ah,0b0h,0eah,002h	; 7924  ................
	defb 0b0h,0fbh,00ah,0d8h,078h,0feh,001h,0eeh,004h,0e9h,002h,0f8h,05ch,0eah,00ah,0ebh	; 7934  ....x.......\...
	defb 003h,080h,0d2h,0eah,00ah,070h,0eah,002h,070h,0eah,00ah,070h,0eah,002h,070h,0eah	; 7944  .....p..p..p..p.
	defb 00ah,070h,0eah,002h,070h,0eah,00ah,070h,0eah,002h,070h,0eah,00ah,070h,0eah,002h	; 7954  .p..p..p..p..p..
	defb 070h,0eah,00ah,0d1h,010h,0eah,002h,010h,0eah,00ah,010h,0eah,002h,010h,0eah,00ah	; 7964  p...............
	defb 010h,0eah,002h,010h,0eah,00ah,010h,0eah,002h,010h,0eah,00ah,010h,0eah,002h,010h	; 7974  ................
	defb 0eah,00ah,0d2h,0a0h,0eah,002h,0a0h,0eah,00ah,0a0h,0eah,002h,0a0h,0eah,00ah,0a0h	; 7984  ................
	defb 0eah,002h,0a0h,0eah,00ah,0a0h,0eah,002h,0a0h,0eah,00ah,0a0h,0eah,002h,0a0h,0fbh	; 7994  ................
	defb 004h,039h,079h,0fdh,0d8h,078h,0feh,001h,0e9h,002h,0dbh,002h,0f8h,00bh,0eah,019h	; 79a4  .9y..x..........
	defb 0edh,034h,0ebh,007h,080h,0c4h,0d2h,001h,001h,001h,001h,001h,071h,071h,071h,071h	; 79b4  .4..........qqqq
	defb 071h,071h,071h,071h,071h,071h,0fbh,002h,0bah,079h,011h,011h,011h,011h,011h,071h	; 79c4  qqqqqq...y.....q
	defb 071h,071h,071h,071h,071h,071h,071h,071h,071h,0fbh,002h,0ceh,079h,031h,031h,031h	; 79d4  qqqqqqqqq...y111
	defb 031h,031h,071h,071h,071h,071h,071h,071h,071h,071h,071h,071h,0fbh,004h,0e1h,079h	; 79e4  11qqqqqqqqqq...y
	defb 011h,011h,011h,011h,011h,071h,071h,071h,071h,071h,071h,071h,071h,071h,071h,0fbh	; 79f4  .....qqqqqqqqqq.
	defb 002h,0e1h,079h,041h,041h,041h,041h,041h,071h,071h,071h,071h,071h,071h,071h,071h	; 7a04  ..yAAAAAqqqqqqqq
	defb 071h,071h,0fbh,002h,007h,07ah,011h,011h,011h,011h,011h,071h,071h,071h,071h,071h	; 7a14  qq...z.....qqqqq
	defb 071h,071h,071h,071h,071h,0fbh,002h,01ah,07ah,0fdh,0bah,079h,0feh,001h,0f8h,01ch	; 7a24  qqqqq...z..y....
	defb 0e9h,002h,0eah,009h,0ebh,002h,080h,0d2h,000h,0c0h,020h,0c0h,040h,0c0h,060h,0c0h	; 7a34  .......... .@.`.
	defb 080h,0c0h,0a0h,0c0h,0d1h,000h,0c0h,020h,0c0h,0feh,001h,0f8h,002h,0f1h,051h,0e9h	; 7a44  ....... ......Q.
	defb 001h,0ech,0eah,00ah,0d1h,004h,0eah,003h,008h,0eah,00ah,003h,0eah,003h,002h,0e9h	; 7a54  ................
	defb 007h,0eah,009h,023h,0eah,005h,020h,0eah,002h,020h,0eah,001h,020h,0ffh,0feh,001h	; 7a64  ...#.. .. .. ...
	defb 0f8h,023h,0e9h,002h,0eah,009h,0ebh,004h,080h,0d3h,000h,0c0h,020h,0c0h,040h,0c0h	; 7a74  .#.......... .@.
	defb 060h,0c0h,080h,0c0h,0a0h,0c0h,0d2h,000h,0c0h,020h,0c0h,0feh,001h,0f8h,023h,0f1h	; 7a84  `........ ....#.
	defb 051h,0e9h,001h,0ech,0eah,00bh,0d3h,004h,0eah,003h,008h,0eah,00bh,003h,0eah,003h	; 7a94  Q...............
	defb 002h,0e9h,007h,0eah,00ah,023h,0eah,005h,020h,0eah,002h,020h,0eah,001h,020h,0ffh	; 7aa4  .....#.. .. .. .
	defb 0feh,001h,0f8h,015h,0e9h,002h,0eah,005h,0ebh,032h,070h,0d1h,001h,021h,041h,061h	; 7ab4  .........2p..!Aa
	defb 081h,0a1h,0d0h,001h,021h,0feh,001h,0f8h,002h,0f1h,051h,0e9h,001h,0ech,0eah,00ah	; 7ac4  ....!.....Q.....
	defb 0d2h,074h,0eah,002h,078h,0eah,00ah,073h,0eah,002h,072h,0e9h,007h,0eah,009h,073h	; 7ad4  .t..x..s..r....s
	defb 0eah,005h,070h,0eah,002h,070h,0eah,001h,070h,0ffh,0feh,001h,0eeh,001h,0f8h,023h	; 7ae4  ..p..p..p......#
	defb 0e9h,002h,0eah,009h,0ebh,004h,080h,0d2h,000h,0c0h,020h,0c0h,040h,0c0h,060h,0c0h	; 7af4  .......... .@.`.
	defb 080h,0c0h,0a0h,0c0h,0d1h,000h,0c0h,020h,0c0h,0feh,001h,0f8h,002h,0f1h,051h,0e9h	; 7b04  ....... ......Q.
	defb 001h,0ech,0eah,009h,0d2h,044h,0eah,002h,048h,0eah,009h,043h,0eah,002h,042h,0e9h	; 7b14  .....D..H..C..B.
	defb 007h,0eah,008h,0b3h,0eah,005h,0b0h,0eah,002h,0b0h,0eah,001h,0b0h,0ffh,0feh,001h	; 7b24  ................
	defb 0f8h,015h,0e9h,002h,0eah,004h,0ebh,001h,010h,0d1h,003h,021h,041h,061h,081h,0a1h	; 7b34  ...........!Aa..
	defb 0d0h,001h,0feh,001h,0f8h,002h,0f1h,051h,0e9h,001h,0ech,0eah,00ah,0d0h,004h,0eah	; 7b44  .......Q........
	defb 002h,008h,0eah,00ah,003h,0eah,002h,002h,0e9h,007h,0eah,009h,023h,0eah,005h,020h	; 7b54  ............#..
	defb 0eah,002h,020h,0eah,001h,020h,0ffh,0feh,001h,0e9h,00ah,0f2h,020h,0f1h,042h,0f8h	; 7b64  .. .. ...... .B.
	defb 002h,0eah,00ah,0dbh,002h,0ebh,003h,070h,0d1h,0c3h,012h,0d2h,095h,090h,0d1h,020h	; 7b74  .......p.......
	defb 010h,012h,0d2h,093h,050h,070h,090h,0b0h,0d1h,020h,042h,0d2h,070h,0d1h,000h,040h	; 7b84  ....Pp... B.p..@
	defb 022h,0d2h,072h,0d1h,042h,070h,050h,040h,022h,072h,0dbh,002h,0ebh,001h,070h,090h	; 7b94  ".r.BpP@"r....p.
	defb 090h,090h,090h,050h,090h,0b0h,0b0h,0b0h,070h,090h,0b0h,0eah,00bh,0ebh,003h,060h	; 7ba4  ...P....p......`
	defb 0f1h,041h,099h,0ech,0eah,001h,091h,0ffh,0feh,001h,0eeh,002h,0e9h,00ah,0f8h,002h	; 7bb4  .A..............
	defb 0eah,00ah,0dbh,002h,0ebh,003h,070h,0d1h,0c3h,012h,0d2h,092h,055h,092h,042h,022h	; 7bc4  ......p.....U.B"
	defb 0ebh,001h,010h,0eah,006h,091h,0b0h,0efh,0ebh,003h,070h,0eah,00ah,0d2h,072h,000h	; 7bd4  ..........p...r.
	defb 040h,070h,072h,0d3h,0b2h,0d2h,002h,040h,020h,000h,0d3h,0b2h,0d2h,022h,0ebh,001h	; 7be4  @pr....@ ...."..
	defb 080h,050h,000h,050h,050h,000h,050h,070h,020h,070h,0eah,009h,0d2h,070h,090h,0b0h	; 7bf4  .P.PP.Pp p...p..
	defb 0f8h,015h,0d1h,010h,0d2h,090h,020h,0ebh,003h,070h,015h,0ech,0eah,001h,011h,0ffh	; 7c04  ...... ..p......
	defb 0feh,001h,0e9h,00ah,0eah,00bh,0dbh,003h,0ebh,031h,080h,0f8h,023h,0d4h,0c3h,092h	; 7c14  .........1..#...
	defb 090h,0d3h,040h,090h,0d4h,092h,090h,090h,090h,092h,090h,0d3h,040h,090h,050h,020h	; 7c24  ..@.........@.P
	defb 040h,050h,070h,0b0h,002h,000h,000h,000h,0d4h,072h,070h,0d3h,020h,070h,002h,002h	; 7c34  @Pp......rp. p..
	defb 0d4h,072h,072h,050h,050h,0d3h,000h,052h,0d4h,070h,070h,0d3h,020h,072h,0d4h,090h	; 7c44  .rrPP..R.pp. r..
	defb 090h,0d3h,040h,095h,0ech,0eah,001h,091h,0ffh,0feh,001h,0eeh,001h,0e9h,00ah,0f2h	; 7c54  ..@.............
	defb 020h,0f1h,041h,0f8h,002h,0eah,006h,0ebh,001h,010h,0d1h,0c3h,013h,0d2h,095h,090h	; 7c64   .A.............
	defb 0d1h,020h,010h,012h,0d2h,093h,050h,070h,090h,0b0h,0d1h,020h,042h,0d2h,070h,0d1h	; 7c74  . ....Pp... B.p.
	defb 000h,040h,022h,0d2h,072h,0d1h,042h,070h,050h,040h,022h,072h,090h,090h,090h,090h	; 7c84  .@".r.BpP@"r....
	defb 050h,090h,0b0h,0b0h,0b0h,070h,090h,0eah,009h,0f8h,017h,0ebh,003h,060h,0d1h,019h	; 7c94  P....p.......`..
	defb 0ech,0eah,001h,011h,0ffh,0feh,001h,0eeh,001h,0e9h,00ah,0f2h,020h,0f1h,042h,0f8h	; 7ca4  ............ .B.
	defb 017h,0eah,00ah,0dbh,002h,0ebh,003h,070h,0d2h,0c3h,092h,042h,0d3h,092h,0d2h,010h	; 7cb4  .......p...B....
	defb 090h,090h,042h,013h,020h,040h,050h,070h,0b0h,0d1h,002h,0d2h,040h,070h,0d1h,000h	; 7cc4  ..B. @Pp....@p..
	defb 0d2h,0b2h,022h,0d2h,072h,0d1h,000h,0d2h,070h,070h,072h,0b2h,0dbh,002h,0ebh,001h	; 7cd4  ..".r...ppr.....
	defb 070h,0d1h,000h,000h,000h,000h,0d2h,090h,0d1h,000h,020h,020h,020h,020h,020h,020h	; 7ce4  p.........
	defb 0f8h,015h,0d2h,090h,040h,0d3h,090h,0ebh,003h,070h,095h,0ech,0eah,001h,091h,0ffh	; 7cf4  ....@....p......
	defb 0feh,001h,0f2h,020h,0f1h,042h,0f8h,00bh,0e9h,004h,0eah,00bh,0dbh,003h,0ebh,001h	; 7d04  ... .B..........
	defb 080h,0d1h,041h,0eah,001h,041h,0eah,00bh,0d2h,091h,0d1h,049h,0ebh,011h,080h,011h	; 7d14  ..A..A.....I....
	defb 011h,0d2h,0b1h,091h,0d1h,041h,041h,0d2h,091h,0ebh,002h,081h,0d1h,045h,0d2h,093h	; 7d24  .....AA......E..
	defb 0b3h,0d1h,013h,041h,0eah,002h,041h,0eah,00ah,041h,095h,075h,0ebh,001h,080h,021h	; 7d34  ...A..A..A.u...!
	defb 021h,021h,0ebh,004h,070h,04fh,0dch,0eah,002h,043h,0c3h,0ffh,0feh,001h,0f8h,002h	; 7d44  !!..pO...C......
	defb 0f2h,020h,0f1h,042h,0e9h,004h,0eah,00ah,0dbh,003h,0ebh,001h,080h,0d2h,091h,0eah	; 7d54  . .B............
	defb 002h,091h,0eah,00ah,041h,099h,041h,045h,091h,091h,041h,0ebh,002h,081h,095h,013h	; 7d64  ....A.AE..A.....
	defb 043h,093h,091h,0eah,002h,091h,0eah,00ah,091h,0d1h,045h,005h,0ebh,001h,080h,0d2h	; 7d74  C.........E.....
	defb 091h,091h,091h,0ebh,004h,070h,08fh,0dch,0eah,002h,083h,0c3h,0ffh,0feh,001h,0f8h	; 7d84  .....p..........
	defb 028h,0e9h,004h,0eah,00bh,0dbh,003h,0ebh,021h,050h,0d5h,09fh,0ech,0eah,002h,091h	; 7d94  (.......!P......
	defb 0eah,00bh,0ebh,051h,080h,091h,091h,091h,073h,071h,071h,041h,071h,073h,073h,073h	; 7da4  ...Q....sqqAqsss
	defb 05bh,055h,051h,051h,051h,04fh,0ech,0eah,001h,043h,0c3h,0ffh,0feh,001h,0eeh,001h	; 7db4  [UQQQO...C......
	defb 0f2h,020h,0f1h,042h,0f8h,00bh,0e9h,004h,0eah,006h,0ebh,001h,010h,0d1h,043h,0eah	; 7dc4  . .B..........C.
	defb 001h,041h,0eah,006h,0d2h,091h,0d1h,049h,011h,011h,0d2h,0b1h,091h,0d1h,041h,041h	; 7dd4  .A.....I......AA
	defb 0d2h,091h,0d1h,045h,0d2h,093h,0b3h,0d1h,013h,041h,0eah,002h,041h,0eah,006h,041h	; 7de4  ...E.....A..A..A
	defb 095h,075h,021h,021h,021h,04dh,0dch,0eah,002h,043h,0c3h,0ffh,0feh,001h,0f8h,002h	; 7df4  .u!!!M...C......
	defb 0f2h,020h,0f1h,042h,0e9h,004h,0eah,00ah,0dbh,002h,0ebh,001h,080h,0d1h,011h,0eah	; 7e04  . .B............
	defb 002h,011h,0eah,00ah,0d2h,011h,0d1h,019h,0ebh,001h,080h,0d2h,091h,0eeh,001h,041h	; 7e14  ...............A
	defb 041h,041h,0efh,0d1h,011h,011h,0d2h,011h,0ebh,002h,081h,0d1h,015h,0d2h,043h,013h	; 7e24  AA............C.
	defb 043h,051h,0eah,002h,051h,0eah,00ah,051h,0d1h,005h,0d2h,095h,0ebh,001h,080h,051h	; 7e34  CQ..Q..Q.......Q
	defb 051h,051h,0ebh,004h,070h,0bfh,0dch,0eah,002h,0b3h,0c3h,0ffh,0feh,001h,0f8h,015h	; 7e44  QQ..p...........
	defb 0f2h,020h,0f1h,042h,0e9h,009h,0eah,00ch,0dbh,001h,0ddh,026h,032h,0d1h,043h,000h	; 7e54  . .B.......&2.C.
	defb 040h,073h,050h,040h,052h,002h,002h,0e9h,00ah,0d2h,0a0h,050h,020h,045h,0ech,0eah	; 7e64  @sP@R......P E..
	defb 001h,041h,0ffh,0feh,001h,0f8h,059h,0f2h,020h,0f1h,042h,0e9h,009h,0eah,009h,0dbh	; 7e74  .A....Y. .B.....
	defb 001h,0ebh,005h,070h,0ddh,016h,032h,0d2h,073h,040h,070h,0a3h,0a0h,0a0h,092h,052h	; 7e84  ...p..2.s@p....R
	defb 032h,0e9h,00ah,050h,020h,0d3h,0a0h,0d3h,005h,0ech,0eah,001h,001h,0ffh,0feh,001h	; 7e94  2..P ...........
	defb 0e9h,009h,0f8h,023h,0eah,00ch,0dbh,002h,0ddh,014h,032h,0d4h,000h,000h,000h,0ebh	; 7ea4  ...#......2.....
	defb 025h,060h,0eah,00ah,0d3h,001h,0ech,0eah,003h,000h,0ddh,014h,032h,0eah,00ch,0d5h	; 7eb4  %`..........2...
	defb 0a0h,0a0h,0a0h,0ebh,025h,060h,0eah,00ah,0d4h,0a1h,0ech,0eah,003h,0a0h,0ddh,014h	; 7ec4  ....%`..........
	defb 032h,0eah,00ch,0d5h,090h,090h,090h,0ddh,006h,042h,0d4h,092h,082h,0e9h,00ah,0a2h	; 7ed4  2........B......
	defb 0ebh,005h,070h,0eah,00ah,0d4h,075h,0ech,0eah,001h,071h,0ffh,0feh,001h,0f8h,01dh	; 7ee4  ..p...u...q.....
	defb 0f2h,020h,0f1h,041h,0e9h,009h,0eah,009h,0dbh,002h,0ddh,016h,032h,0d2h,043h,000h	; 7ef4  . .A........2.C.
	defb 040h,073h,050h,040h,052h,0eah,008h,002h,002h,0e9h,00ah,0eah,009h,0d3h,0a0h,050h	; 7f04  @sP@R..........P
	defb 020h,045h,0ech,0eah,001h,041h,0ffh,0feh,001h,0f8h,015h,0f2h,020h,0f1h,042h,0e9h	; 7f14   E...A...... .B.
	defb 009h,0eah,00ah,0dbh,002h,0ebh,005h,070h,0d1h,003h,0d2h,070h,0d1h,000h,043h,020h	; 7f24  .......p...p..C
	defb 020h,002h,0d2h,092h,082h,0e9h,00ah,0d2h,020h,0d3h,0a0h,050h,0d3h,075h,0ech,0eah	; 7f34   ....... ..P.u..
	defb 001h,071h,0ffh,000h,000h,000h,000h,000h,000h,000h,000h,000h,0ffh,0ffh,0ffh,0ffh	; 7f44  .q..............
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,000h,000h,000h,000h	; 7f54  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0ffh,0ffh,0ffh,0ffh	; 7f64  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 7f74  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,000h,000h,000h,000h	; 7f84  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0ffh,0ffh,0ffh,0ffh	; 7f94  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 7fa4  ............

; ----------------------------------------------------------------------
; DATOS banda: ceros y una banda de dieciseis 0xFF (0x7FD0-0x7FDF), como al
;   final de las otras imagenes
;   0x7fb0..0x8000  (80 bytes)
DATA_banda:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7fb0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7fc0  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 7fd0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7fe0  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 7ff0  ................

; ----------------------------------------------------------------------
; DATOS copia: la mitad alta (bancos 2 y 3 del cartucho de sonido): la mitad
;   baja de la imagen de Yie Ar Kung-Fu (j2), byte a byte (16.384 de 16.384);
;   el motor no lee nada de aqui
;   0x8000..0xc000  (16384 bytes)
DATA_copia:
	defb 0c3h,00dh,040h,0c3h,0ebh,041h,0c3h,02eh,040h,0c3h,0ebh,041h,0c9h,03eh,0ffh,021h	; 8000  ..@..A..@..A.>.!
	defb 0a0h,0d2h,077h,023h,077h,023h,011h,0a3h,0d2h,036h,001h,001h,00eh,000h,0edh,0b0h	; 8010  ..w#w#...6......
	defb 0cdh,05dh,052h,03eh,0bfh,032h,098h,0d2h,05fh,03eh,007h,0c3h,093h,000h,0cdh,084h	; 8020  .]R>.2.._>......
	defb 040h,03ah,0bch,0d2h,0b7h,0cah,042h,040h,0afh,032h,0bch,0d2h,03ah,0bdh,0d2h,0cdh	; 8030  @:....B@.2..:...
	defb 05ah,042h,0c3h,062h,043h,023h,0ddh,07eh,009h,03ch,0beh,0cah,01dh,041h,0fah,052h	; 8040  ZB.bC#.~.<...A.R
	defb 040h,03dh,008h,0ddh,07eh,002h,0b7h,0fah,061h,040h,0c5h,016h,001h,0cdh,0fbh,041h	; 8050  @=..~...a@.....A
	defb 0c1h,008h,0ddh,077h,009h,0c9h,03ah,03ch,0e0h,05fh,079h,0feh,001h,028h,001h,03dh	; 8060  ...w..:<._y..(.=
	defb 007h,007h,007h,015h,028h,004h,02fh,0a3h,018h,001h,0b3h,032h,03ch,0e0h,05fh,03eh	; 8070  ....(./....2<._>
	defb 007h,0c3h,093h,000h,03ah,03ch,0e0h,0cdh,07bh,040h,00eh,001h,0ddh,021h,018h,0e0h	; 8080  ....:<..{@...!..
	defb 0d9h,006h,003h,011h,00ch,000h,0d9h,0ddh,07eh,002h,0b7h,0c4h,0a6h,040h,00ch,00ch	; 8090  ........~....@..
	defb 0d9h,0ddh,019h,010h,0f1h,0c9h,0cbh,077h,016h,001h,0cch,066h,040h,0ddh,07eh,002h	; 80a0  .......w...f@.~.
	defb 0b7h,0fah,02dh,041h,0ddh,035h,000h,0c0h,0ddh,06eh,003h,0ddh,066h,004h,07eh,0feh	; 80b0  ..-A.5...n..f.~.
	defb 0feh,0cah,045h,040h,030h,057h,0ddh,0cbh,002h,07eh,0c2h,058h,041h,0e6h,0f0h,0feh	; 80c0  ..E@0W...~.XA...
	defb 020h,020h,007h,07eh,0e6h,00fh,0ddh,077h,001h,023h,07eh,0e6h,0f0h,0feh,010h,020h	; 80d0    .~...w.#~....
	defb 00fh,07eh,0e6h,01fh,05fh,03eh,006h,0cdh,093h,000h,016h,000h,0cdh,066h,040h,023h	; 80e0  .~.._>.......f@#
	defb 07eh,0e6h,0f0h,047h,0aeh,057h,023h,05eh,023h,0ddh,075h,003h,0ddh,074h,004h,0ebh	; 80f0  ~..G.W#^#.u..t..
	defb 0cdh,0d4h,041h,078h,00fh,00fh,00fh,00fh,067h,0ddh,07eh,001h,0ddh,077h,000h,0c6h	; 8100  ..Ax....g.~..w..
	defb 002h,0ddh,077h,008h,0ddh,07eh,002h,0b7h,0fah,04eh,041h,018h,033h,0afh,0ddh,077h	; 8110  ..w..~...NA.3..w
	defb 009h,016h,001h,0cdh,066h,040h,0afh,0ddh,077h,002h,067h,018h,023h,0ddh,035h,000h	; 8120  ....f@..w.g.#.5.
	defb 0cah,0b8h,040h,0ddh,035h,008h,0ddh,07eh,008h,0ddh,0beh,000h,020h,005h,0feh,005h	; 8130  ..@.5..~.... ...
	defb 038h,004h,0c9h,0ddh,035h,008h,0ddh,07eh,007h,03dh,0f8h,0ddh,077h,007h,0afh,067h	; 8140  8...5..~.=..w..g
	defb 079h,00fh,0c6h,088h,05ch,0c3h,093h,000h,07eh,0e6h,0f0h,0feh,0d0h,07eh,020h,007h	; 8150  y...\...~....~ .
	defb 0e6h,00fh,0ddh,077h,00ah,023h,07eh,0feh,0f0h,038h,007h,0e6h,00fh,0ddh,077h,006h	; 8160  ...w.#~..8....w.
	defb 023h,07eh,0feh,0e0h,038h,011h,0e6h,00fh,0cbh,05fh,028h,006h,0ddh,077h,00bh,023h	; 8170  #~..8...._(..w.#
	defb 018h,0d6h,0ddh,077h,005h,023h,07eh,0e6h,00fh,047h,0ddh,07eh,00ah,028h,005h,0ddh	; 8180  ...w.#~..G.~.(..
	defb 086h,00ah,010h,0fbh,0ddh,077h,001h,07eh,023h,0ddh,075h,003h,0ddh,074h,004h,0e6h	; 8190  .....w.~#.u..t..
	defb 0f0h,00fh,00fh,00fh,00fh,047h,0d6h,00ch,0ddh,077h,007h,028h,006h,0ddh,07eh,006h	; 81a0  .....G...w.(..~.
	defb 0ddh,077h,007h,0cdh,008h,041h,078h,021h,0dfh,041h,085h,06fh,0d2h,0c0h,041h,024h	; 81b0  .w...Ax!.A.o..A$
	defb 06eh,026h,000h,0ddh,07eh,005h,0b7h,028h,00bh,047h,029h,010h,0fdh,0ddh,07eh,00bh	; 81c0  n&..~..(.G)...~.
	defb 0b7h,028h,001h,023h,079h,05ch,0cdh,093h,000h,079h,03dh,05dh,0c3h,093h,000h,06ah	; 81d0  .(.#y\...y=]...j
	defb 064h,05fh,059h,054h,050h,04bh,047h,043h,03fh,03ch,038h,0f3h,0e5h,0d5h,0c5h,0f5h	; 81e0  d_YTPKGC?<8.....
	defb 016h,000h,0cdh,0fbh,041h,0f1h,0c1h,0d1h,0e1h,0fbh,0c9h,04fh,006h,002h,021h,01ah	; 81f0  ....A......O..!.
	defb 0e0h,0e6h,03fh,0feh,008h,038h,007h,0feh,00ch,038h,007h,004h,018h,004h,005h,021h	; 8200  ..?..8...8.....!
	defb 032h,0e0h,015h,028h,00ah,07eh,0e6h,03fh,05fh,079h,0e6h,03fh,0bbh,0d8h,0c8h,0e6h	; 8210  2..(.~.?_y.?....
	defb 03fh,087h,011h,06dh,063h,083h,05fh,0d2h,02bh,042h,014h,02bh,02bh,036h,001h,023h	; 8220  ?..mc._.+B.++6.#
	defb 036h,001h,023h,071h,023h,01ah,077h,023h,013h,01ah,077h,03eh,008h,085h,06fh,013h	; 8230  6.#q#.w#..w>..o.
	defb 010h,0ebh,079h,0feh,04ch,0c2h,04ah,042h,03eh,092h,0cbh,07fh,0cah,059h,042h,0e6h	; 8240  ..y.L.JB>....YB.
	defb 07fh,032h,0bdh,0d2h,03eh,001h,032h,0bch,0d2h,0c9h,04fh,021h,081h,0d2h,071h,021h	; 8250  .2..>.2...O!..q!
	defb 03dh,054h,079h,081h,05fh,016h,000h,019h,05eh,023h,056h,0ebh,011h,082h,0d2h,001h	; 8260  =Ty._...^#V.....
	defb 012h,000h,0edh,0b0h,0ddh,021h,084h,0d2h,021h,082h,0d2h,0cbh,07eh,028h,00ch,023h	; 8270  .....!..!...~(.#
	defb 07eh,021h,001h,0d0h,0cdh,008h,043h,0ddh,023h,0ddh,023h,021h,082h,0d2h,0cbh,076h	; 8280  ~!....C.#.#!...v
	defb 028h,00ch,023h,07eh,021h,041h,0d0h,0cdh,008h,043h,0ddh,023h,0ddh,023h,021h,082h	; 8290  (.#~!A...C.#.#!.
	defb 0d2h,0cbh,06eh,028h,00ch,023h,07eh,021h,081h,0d0h,0cdh,008h,043h,0ddh,023h,0ddh	; 82a0  ..n(.#~!....C.#.
	defb 023h,021h,082h,0d2h,0cbh,066h,028h,00ch,023h,07eh,021h,0c1h,0d0h,0cdh,008h,043h	; 82b0  #!...f(.#~!....C
	defb 0ddh,023h,0ddh,023h,021h,082h,0d2h,0cbh,05eh,028h,00ch,023h,07eh,021h,001h,0d1h	; 82c0  .#.#!...^(.#~!..
	defb 0cdh,008h,043h,0ddh,023h,0ddh,023h,021h,082h,0d2h,0cbh,056h,028h,00ch,023h,07eh	; 82d0  ..C.#.#!...V(.#~
	defb 021h,041h,0d1h,0cdh,008h,043h,0ddh,023h,0ddh,023h,021h,082h,0d2h,0cbh,04eh,028h	; 82e0  !A...C.#.#!...N(
	defb 00ch,023h,07eh,021h,081h,0d1h,0cdh,008h,043h,0ddh,023h,0ddh,023h,021h,082h,0d2h	; 82f0  .#~!....C.#.#!..
	defb 0cbh,046h,0c8h,023h,07eh,021h,0c1h,0d1h,046h,0ebh,012h,01bh,021h,081h,0d2h,07eh	; 8300  .F.#~!..F...!..~
	defb 012h,013h,013h,0ddh,07eh,000h,012h,013h,0ddh,07eh,001h,012h,013h,021h,026h,043h	; 8310  ....~....~...!&C
	defb 001h,03ch,000h,0edh,0b0h,0c9h,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8320  .<..............
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8330  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8340  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8350  ................
	defb 000h,000h,021h,080h,0d2h,0cbh,04eh,0c2h,0dfh,043h,03ah,080h,0d2h,0cbh,047h,0c4h	; 8360  ..!...N..C:...G.
	defb 023h,04bh,03eh,001h,032h,099h,0d2h,0ddh,021h,000h,0d0h,0cdh,0deh,043h,03eh,002h	; 8370  #K>.2...!....C>.
	defb 032h,099h,0d2h,0ddh,021h,040h,0d0h,0cdh,0deh,043h,03eh,004h,032h,099h,0d2h,0ddh	; 8380  2...!@...C>.2...
	defb 021h,080h,0d0h,0cdh,0deh,043h,03eh,008h,032h,099h,0d2h,0ddh,021h,0c0h,0d0h,0cdh	; 8390  !....C>.2...!...
	defb 0d6h,043h,03eh,010h,032h,099h,0d2h,0ddh,021h,000h,0d1h,0cdh,0d6h,043h,03eh,020h	; 83a0  .C>.2...!....C>
	defb 032h,099h,0d2h,0ddh,021h,040h,0d1h,0cdh,0d6h,043h,03eh,040h,032h,099h,0d2h,0ddh	; 83b0  2...!@...C>@2...
	defb 021h,080h,0d1h,0cdh,0d6h,043h,03eh,080h,032h,099h,0d2h,0ddh,021h,0c0h,0d1h,0cdh	; 83c0  !....C>.2...!...
	defb 0d6h,043h,0cdh,01ch,050h,0c9h,0ddh,07eh,000h,0b7h,0c4h,0f7h,043h,0c9h,0c9h,03eh	; 83d0  .C..P..~....C..>
	defb 008h,032h,099h,0d2h,0ddh,021h,0c0h,0d0h,0cdh,0d6h,043h,03eh,0bfh,032h,098h,0d2h	; 83e0  .2...!....C>.2..
	defb 0cdh,0c7h,04ch,0cdh,01ch,050h,0c9h,0ddh,035h,004h,0c2h,039h,046h,0ddh,06eh,002h	; 83f0  ..L..P..5..9F.n.
	defb 0ddh,066h,003h,07eh,0feh,0ffh,0cah,0a7h,04bh,0feh,0d0h,038h,007h,0cdh,0e0h,04bh	; 8400  .f.~....K..8...K
	defb 023h,0c3h,003h,044h,0ddh,0cbh,009h,046h,0c2h,02bh,044h,0ddh,0cbh,009h,04eh,0c2h	; 8410  #..D...F.+D...N.
	defb 09ch,044h,0ddh,07eh,009h,0e6h,01ch,0c2h,015h,045h,0c9h,07eh,0e6h,00fh,047h,0ddh	; 8420  .D.~.....E.~..G.
	defb 07eh,014h,028h,004h,05fh,083h,010h,0fdh,0ddh,077h,004h,07eh,0e6h,0f0h,00fh,00fh	; 8430  ~.(._....w.~....
	defb 00fh,00fh,0cdh,0a0h,045h,0ddh,0cbh,009h,07eh,0c0h,0feh,00ch,030h,038h,021h,08fh	; 8440  ....E...~...08!.
	defb 044h,05fh,016h,000h,019h,06eh,026h,000h,0ddh,07eh,016h,0b7h,028h,004h,047h,029h	; 8450  D_...n&..~..(.G)
	defb 010h,0fdh,0ddh,075h,010h,0ddh,074h,011h,0ddh,05eh,015h,03ah,080h,0d2h,0e6h,011h	; 8460  ...u..t..^.:....
	defb 0c4h,083h,04bh,0ddh,073h,012h,0ddh,07eh,00dh,0e6h,0f0h,0ddh,077h,00dh,0ddh,0cbh	; 8470  ..K.s..~....w...
	defb 00dh,0ceh,0cdh,0a8h,045h,0c9h,0ddh,07eh,00dh,0e6h,0f0h,0ddh,077h,00dh,0c9h,06ah	; 8480  ....E..~....w..j
	defb 064h,05eh,059h,054h,04fh,04ah,046h,042h,03fh,03bh,038h,035h,0ddh,07eh,00dh,0e6h	; 8490  d^YTOJFB?.85.~..
	defb 003h,028h,063h,0feh,001h,028h,036h,07eh,0ddh,0cbh,00eh,076h,020h,01bh,0ddh,0cbh	; 84a0  .(c..(6~...v ...
	defb 00eh,06eh,020h,01ah,0e6h,0f0h,047h,0aeh,057h,023h,07eh,0ddh,077h,010h,0ddh,072h	; 84b0  .n ...G.W#~.w..r
	defb 011h,078h,00fh,00fh,00fh,00fh,047h,018h,018h,0ddh,077h,010h,018h,027h,0e6h,0f0h	; 84c0  .x....G...w..'..
	defb 00fh,00fh,00fh,00fh,047h,07eh,0e6h,00fh,0ddh,077h,011h,018h,004h,07eh,0e6h,00fh	; 84d0  ....G~...w...~..
	defb 047h,03ah,099h,0d2h,0feh,008h,030h,008h,0ddh,0cbh,00dh,056h,028h,002h,006h,010h	; 84e0  G:....0....V(...
	defb 004h,004h,0ddh,070h,012h,0ddh,05eh,012h,03ah,080h,0d2h,0e6h,011h,0c4h,083h,04bh	; 84f0  ...p..^.:......K
	defb 0ddh,073h,012h,0cdh,0a8h,045h,0ddh,0cbh,009h,07eh,0c0h,0cdh,0a0h,045h,0ddh,07eh	; 8500  .s...E...~...E.~
	defb 013h,0ddh,077h,004h,0c9h,0ddh,0cbh,009h,0feh,0cdh,02bh,044h,047h,0cdh,04ch,045h	; 8510  ..w.......+DG.LE
	defb 078h,087h,05fh,016h,000h,019h,05eh,023h,056h,0ebh,07eh,0ddh,0cbh,009h,0ceh,0cdh	; 8520  x._...^#V.~.....
	defb 003h,044h,0ddh,0cbh,009h,08eh,0ddh,0cbh,009h,0beh,0ddh,07eh,013h,0ddh,077h,019h	; 8530  .D.........~..w.
	defb 023h,0ddh,075h,017h,0ddh,074h,018h,0ddh,0cbh,00eh,0c6h,0c9h,0ddh,0cbh,009h,056h	; 8540  #.u..t.........V
	defb 0c2h,061h,045h,0ddh,0cbh,009h,05eh,0c2h,076h,045h,0ddh,0cbh,009h,066h,0c2h,08bh	; 8550  .aE...^.vE...f..
	defb 045h,0ddh,07eh,029h,0feh,000h,0cah,06eh,045h,0feh,001h,0cah,072h,045h,021h,093h	; 8560  E.~)...nE...rE!.
	defb 054h,0c9h,021h,07ah,055h,0c9h,0ddh,07eh,029h,0feh,000h,0cah,083h,045h,0feh,001h	; 8570  T.!zU..~)....E..
	defb 0cah,087h,045h,021h,064h,056h,0c9h,021h,07dh,056h,0c9h,0ddh,07eh,029h,0feh,000h	; 8580  ..E!dV.!}V..~)..
	defb 0cah,098h,045h,0feh,001h,0cah,09ch,045h,021h,096h,056h,0c9h,021h,096h,056h,0c9h	; 8590  ..E....E!.V.!.V.
	defb 023h,0ddh,075h,002h,0ddh,074h,003h,0c9h,0cdh,08ch,046h,0ddh,0cbh,00eh,0a6h,0ddh	; 85a0  #.u..t....F.....
	defb 0cbh,03ch,066h,0cah,0bah,045h,0ddh,0cbh,03ch,0f6h,0ddh,0cbh,03ch,0aeh,0ddh,07eh	; 85b0  .<f..E..<...<..~
	defb 00fh,0e6h,0d7h,0ddh,077h,00fh,0afh,0ddh,077h,01dh,0ddh,077h,01eh,0ddh,077h,031h	; 85c0  ....w...w..w..w1
	defb 0ddh,077h,033h,0ddh,0cbh,030h,0b6h,0ddh,0cbh,030h,0beh,0ddh,0cbh,00dh,0beh,0ddh	; 85d0  .w3..0...0......
	defb 0cbh,030h,0aeh,0ddh,0cbh,030h,09eh,0ddh,077h,01fh,0ddh,077h,020h,0ddh,0cbh,00fh	; 85e0  .0...0..w..w ...
	defb 0d6h,0ddh,07eh,012h,0ddh,0cbh,00eh,07eh,028h,007h,0ddh,05eh,015h,093h,0fch,037h	; 85f0  ..~....~(..^...7
	defb 046h,0ddh,077h,00ch,0ddh,0cbh,030h,0ceh,03ah,099h,0d2h,0feh,008h,030h,005h,0ddh	; 8600  F.w...0.:....0..
	defb 0cbh,00dh,056h,0c0h,0ddh,0cbh,030h,046h,028h,00dh,0ddh,0cbh,030h,096h,0ddh,0cbh	; 8610  ..V...0F(...0...
	defb 030h,08eh,0ddh,0cbh,00fh,096h,0c9h,0ddh,0cbh,00fh,04eh,0c8h,0ddh,07eh,025h,0ddh	; 8620  0.........N..~%.
	defb 077h,00ch,0ddh,0cbh,00fh,096h,0c9h,0afh,0c9h,0ddh,0cbh,00eh,046h,0c2h,064h,046h	; 8630  w...........F.dF
	defb 0ddh,0cbh,03ch,066h,0c4h,00ah,048h,0ddh,0cbh,00eh,056h,0c4h,0a7h,046h,0ddh,0cbh	; 8640  ..<f..H...V..F..
	defb 00fh,046h,0c4h,0f5h,046h,0ddh,0cbh,00fh,076h,0c4h,0b7h,048h,0ddh,0cbh,00dh,076h	; 8650  .F..F...v..H...v
	defb 0c4h,0c6h,049h,0c9h,0ddh,035h,019h,0c0h,0ddh,06eh,017h,0ddh,066h,018h,07eh,0feh	; 8660  ..I..5...n..f.~.
	defb 0ffh,028h,008h,0ddh,0cbh,009h,0feh,0cdh,02bh,045h,0c9h,0ddh,0cbh,00eh,086h,0afh	; 8670  .(......+E......
	defb 0ddh,077h,00ch,0ddh,07eh,00dh,0e6h,0f0h,0ddh,077h,00dh,0c9h,0ddh,05eh,010h,0ddh	; 8680  .w..~....w...^..
	defb 056h,011h,0ddh,0cbh,00eh,04eh,028h,008h,0ddh,07eh,026h,083h,05fh,030h,001h,014h	; 8690  V....N(..~&._0..
	defb 0ddh,073h,00ah,0ddh,072h,00bh,0c9h,0ddh,034h,01eh,0ddh,07eh,01eh,0ddh,046h,00eh	; 86a0  .s..r...4..~..F.
	defb 0cbh,060h,020h,012h,0cbh,058h,028h,00eh,0ddh,0beh,01ah,0c0h,0ddh,036h,01eh,000h	; 86b0  .` ..X(......6..
	defb 0ddh,0cbh,00eh,0e6h,018h,004h,0ddh,0beh,01bh,0c0h,0ddh,05eh,00ah,0ddh,056h,00bh	; 86c0  ...........^..V.
	defb 0ddh,046h,01ch,0ddh,07eh,01dh,02fh,0ddh,077h,01dh,0a7h,07bh,020h,007h,080h,05fh	; 86d0  .F..~./.w..{ .._
	defb 030h,008h,014h,018h,005h,090h,05fh,030h,001h,015h,0ddh,073h,00ah,0ddh,072h,00bh	; 86e0  0....._0...s..r.
	defb 0ddh,036h,01eh,000h,0c9h,03ah,099h,0d2h,0feh,008h,030h,005h,0ddh,0cbh,00dh,056h	; 86f0  .6...:....0....V
	defb 0c0h,0cdh,008h,047h,0ddh,073h,00ch,0c9h,0ddh,05eh,00ch,0ddh,034h,01fh,0ddh,046h	; 8700  ...G.s...^..4..F
	defb 01fh,0ddh,07eh,024h,0ddh,0beh,004h,0d4h,005h,048h,0ddh,0cbh,00fh,06eh,0c2h,0ebh	; 8710  ..~$.....H...n..
	defb 047h,0ddh,0cbh,00fh,05eh,020h,078h,0ddh,0cbh,00fh,056h,020h,052h,0ddh,0cbh,030h	; 8720  G...^ x...V R..0
	defb 04eh,020h,039h,0ddh,0cbh,030h,056h,020h,01dh,0ddh,07eh,035h,057h,07bh,092h,0dah	; 8730  N 9..0V ..~5W{..
	defb 048h,047h,0ddh,0beh,034h,0d2h,04bh,047h,0ddh,07eh,034h,05fh,078h,0ddh,0beh,025h	; 8740  HG..4.KG.~4_x..%
	defb 0c0h,0ddh,0cbh,030h,0d6h,0c9h,0ddh,07eh,012h,0ddh,096h,036h,04fh,07bh,03ch,05fh	; 8750  ...0...~...6O{<_
	defb 0b9h,0d8h,0ddh,0cbh,00fh,0d6h,0ddh,036h,01fh,000h,059h,0c9h,07bh,03ch,05fh,0ddh	; 8760  .......6..Y.{<_.
	defb 0beh,012h,0d8h,0ddh,0cbh,00fh,0d6h,0ddh,05eh,012h,0ddh,036h,01fh,000h,0c9h,07bh	; 8770  ........^..6...{
	defb 03dh,0fah,08dh,047h,0ddh,0beh,034h,0dah,08dh,047h,05fh,018h,004h,0ddh,07eh,034h	; 8780  =..G..4..G_...~4
	defb 05fh,078h,0ddh,0beh,021h,0d8h,0ddh,036h,01fh,000h,0ddh,0cbh,00fh,0deh,0c9h,0ddh	; 8790  _x..!..6........
	defb 0cbh,00fh,066h,0c2h,0ceh,047h,078h,0ddh,0beh,022h,0c0h,07bh,03dh,0fah,0c9h,047h	; 87a0  ..f..Gx..".{=..G
	defb 0ddh,0beh,034h,038h,014h,05fh,0ddh,034h,020h,0ddh,07eh,020h,0ddh,0beh,023h,0ddh	; 87b0  ..48._.4 .~ ..#.
	defb 036h,01fh,000h,0c0h,0ddh,0cbh,00fh,0eeh,0c9h,0ddh,07eh,034h,05fh,0c9h,0ddh,07eh	; 87c0  6.........~4_..~
	defb 022h,057h,07bh,092h,0dah,0ddh,047h,0ddh,0beh,034h,0d2h,0e0h,047h,0ddh,07eh,034h	; 87d0  "W{...G..4..G.~4
	defb 05fh,078h,0ddh,0beh,023h,0c0h,0ddh,0cbh,00fh,0eeh,0c9h,0ddh,07eh,024h,0ddh,0beh	; 87e0  _x..#.......~$..
	defb 004h,030h,001h,0c9h,07bh,03dh,0fah,000h,048h,0ddh,0beh,034h,038h,002h,018h,003h	; 87f0  .0..{=..H..48...
	defb 0ddh,07eh,034h,05fh,0c9h,0ddh,0cbh,00fh,0eeh,0c9h,0ddh,0cbh,03ch,076h,0c8h,0ddh	; 8800  .~4_........<v..
	defb 0cbh,03ch,07eh,0c2h,05eh,048h,0ddh,0cbh,03ch,06eh,0c2h,036h,048h,0ddh,06eh,010h	; 8810  .<~.^H..<n.6H.n.
	defb 0ddh,066h,011h,0ddh,046h,03ah,016h,000h,0ddh,05eh,039h,019h,0d2h,031h,048h,0edh	; 8820  .f..F:...^9..1H.
	defb 052h,010h,0f3h,0c3h,07bh,048h,0ddh,07eh,00ah,0ddh,056h,00bh,0ddh,09eh,039h,05fh	; 8830  R...{H.~..V...9_
	defb 0d2h,04dh,048h,07ah,0b7h,020h,005h,011h,001h,000h,018h,001h,015h,0ddh,073h,00ah	; 8840  .MHz. ........s.
	defb 0ddh,072h,00bh,0ddh,035h,03ah,0ddh,07eh,03ah,0b7h,0c0h,0c3h,0a0h,048h,0ddh,0cbh	; 8850  .r..5:.~:....H..
	defb 03ch,06eh,0c2h,086h,048h,0ddh,06eh,010h,0ddh,066h,011h,0ddh,046h,03ah,016h,000h	; 8860  <n..H.n..f..F:..
	defb 0ddh,05eh,039h,0edh,052h,0d2h,079h,048h,019h,010h,0f3h,0ddh,075h,00ah,0ddh,074h	; 8870  .^9.R.yH....u..t
	defb 00bh,0ddh,0cbh,03ch,0eeh,0c9h,0ddh,06eh,00ah,0ddh,066h,00bh,016h,000h,0ddh,05eh	; 8880  ...<...n..f....^
	defb 039h,019h,0ddh,075h,00ah,0ddh,074h,00bh,0ddh,035h,03ah,0ddh,07eh,03ah,0b7h,0c0h	; 8890  9..u..t..5:.~:..
	defb 0ddh,0cbh,03ch,0b6h,0ddh,05eh,010h,0ddh,056h,011h,0ddh,073h,00ah,0ddh,072h,00bh	; 88a0  ..<..^..V..s..r.
	defb 0ddh,07eh,03bh,0ddh,077h,03ah,0c9h,03ah,099h,0d2h,0feh,008h,030h,005h,0ddh,0cbh	; 88b0  .~..w:.:....0...
	defb 00dh,056h,0c0h,0cdh,0cah,048h,0ddh,073h,00ch,0c9h,0ddh,05eh,00ch,0ddh,034h,01fh	; 88c0  .V...H.s...^..4.
	defb 0ddh,046h,01fh,0ddh,0cbh,00fh,05eh,020h,00ah,0ddh,0cbh,00fh,056h,0c2h,07fh,047h	; 88d0  .F....^ ....V..G
	defb 0c3h,06ch,047h,0ddh,0cbh,030h,05eh,0c0h,0ddh,0cbh,00fh,06eh,0c2h,064h,049h,0ddh	; 88e0  .lG..0^....n.dI.
	defb 07eh,023h,057h,0ddh,0cbh,030h,06eh,0ddh,07eh,037h,020h,01ah,0ddh,0cbh,030h,0eeh	; 88f0  ~#W..0n.~7 ...0.
	defb 07bh,0ddh,096h,038h,038h,005h,0ddh,0beh,034h,030h,003h,0ddh,07eh,034h,0ddh,077h	; 8900  {..88...40..~4.w
	defb 020h,07bh,007h,007h,007h,007h,092h,0dah,054h,049h,0ddh,077h,037h,00fh,00fh,00fh	; 8910   {......TI.w7...
	defb 00fh,0e6h,00fh,0ddh,0beh,034h,0dah,054h,049h,0ddh,07eh,037h,0cbh,05fh,028h,002h	; 8920  .....4.TI.~7._(.
	defb 0c6h,010h,00fh,00fh,00fh,00fh,0e6h,00fh,05fh,0ddh,0beh,034h,020h,004h,0ddh,0cbh	; 8930  ........_..4 ...
	defb 030h,0e6h,078h,0ddh,0beh,022h,0c0h,0ddh,0cbh,00fh,0eeh,0ddh,0cbh,030h,0aeh,0ddh	; 8940  0.x..".......0..
	defb 036h,01fh,000h,0c9h,0ddh,07eh,034h,007h,007h,007h,007h,0ddh,077h,037h,0ddh,07eh	; 8950  6....~4.....w7.~
	defb 034h,05fh,018h,0dah,0ddh,07eh,024h,057h,0ddh,0cbh,030h,06eh,0ddh,07eh,037h,020h	; 8960  4_...~$W..0n.~7
	defb 014h,0ddh,0cbh,030h,0eeh,07bh,0ddh,0cbh,030h,066h,028h,005h,0ddh,0beh,020h,030h	; 8970  ...0.{..0f(... 0
	defb 03fh,007h,007h,007h,007h,082h,0ddh,077h,037h,0dah,0b8h,049h,0cbh,05fh,028h,004h	; 8980  ?......w7..I._(.
	defb 0c6h,010h,038h,024h,00fh,00fh,00fh,00fh,0e6h,00fh,05fh,0ddh,0cbh,030h,066h,028h	; 8990  ..8$......_..0f(
	defb 005h,0ddh,0beh,020h,030h,005h,078h,0ddh,0beh,022h,0c0h,0ddh,0cbh,00fh,0aeh,0ddh	; 89a0  ... 0.x.."......
	defb 0cbh,030h,0aeh,0ddh,036h,01fh,000h,0c9h,0ddh,036h,037h,0f0h,03eh,00fh,018h,0dah	; 89b0  .0..6....67.>...
	defb 0ddh,0cbh,030h,0deh,018h,0e5h,0ddh,0cbh,030h,07eh,0c0h,0ddh,0cbh,00dh,07eh,020h	; 89c0  ..0.....0~....~
	defb 00ch,0ddh,036h,033h,010h,0ddh,0cbh,030h,0b6h,0ddh,0cbh,00dh,0feh,0ddh,07eh,00dh	; 89d0  ..63...0......~.
	defb 0e6h,030h,028h,050h,0feh,010h,028h,058h,0feh,020h,028h,04fh,0ddh,05eh,032h,0ddh	; 89e0  .0(P..(X. (O.^2.
	defb 07eh,033h,083h,030h,004h,0ddh,0cbh,030h,0f6h,0ddh,077h,033h,0e6h,0f0h,00fh,00fh	; 89f0  ~3.0...0..w3....
	defb 00fh,00fh,0ddh,0cbh,030h,076h,028h,010h,0ddh,0cbh,031h,066h,028h,008h,0ddh,0cbh	; 8a00  ....0v(...1f(...
	defb 030h,0b6h,0e6h,00fh,018h,002h,0c6h,010h,0ddh,077h,031h,0feh,020h,0d8h,0e6h,01fh	; 8a10  0........w1. ...
	defb 0ddh,077h,031h,0c9h,0ddh,07eh,031h,0feh,008h,011h,069h,04ah,020h,01ch,0afh,0ddh	; 8a20  .w1..~1...iJ ...
	defb 077h,031h,018h,016h,0ddh,07eh,031h,0feh,00eh,018h,0eeh,011h,088h,04ah,018h,003h	; 8a30  w1...~1......J..
	defb 011h,069h,04ah,0ddh,07eh,031h,0feh,008h,028h,01ah,083h,05fh,030h,001h,014h,01ah	; 8a40  .iJ.~1..(.._0...
	defb 087h,083h,05fh,030h,001h,014h,01ah,0ddh,077h,027h,013h,01ah,0ddh,077h,028h,0ddh	; 8a50  .._0....w'...w(.
	defb 036h,030h,000h,0c9h,0ddh,0cbh,030h,0feh,0c9h,000h,000h,000h,000h,000h,000h,001h	; 8a60  60....0.........
	defb 001h,001h,001h,001h,001h,001h,002h,002h,002h,002h,002h,002h,003h,003h,003h,003h	; 8a70  ................
	defb 003h,003h,003h,003h,004h,004h,004h,004h,000h,001h,001h,002h,002h,003h,003h,004h	; 8a80  ................
	defb 004h,005h,005h,006h,006h,007h,007h,008h,008h,009h,009h,00ah,00ah,00bh,00bh,00ch	; 8a90  ................
	defb 00ch,00dh,00dh,00eh,00eh,00fh,00fh,001h,003h,004h,006h,007h,009h,00ah,00ch,00dh	; 8aa0  ................
	defb 00fh,010h,012h,013h,015h,016h,018h,019h,01bh,01ch,01eh,01fh,001h,002h,004h,005h	; 8ab0  ................
	defb 007h,008h,00ah,00bh,00dh,00eh,002h,004h,006h,008h,00ah,00ch,00eh,010h,012h,014h	; 8ac0  ................
	defb 016h,018h,01ah,01ch,000h,002h,004h,006h,008h,00ah,00ch,00eh,010h,012h,014h,016h	; 8ad0  ................
	defb 018h,01ah,01ch,01eh,000h,002h,005h,007h,00ah,00ch,00fh,011h,014h,016h,019h,01bh	; 8ae0  ................
	defb 01eh,000h,002h,005h,007h,00ah,00ch,00fh,011h,014h,016h,019h,01bh,01eh,000h,002h	; 8af0  ................
	defb 005h,007h,00ah,00ch,003h,006h,009h,00ch,00fh,012h,015h,018h,01bh,01eh,001h,004h	; 8b00  ................
	defb 007h,00ah,00dh,010h,013h,016h,019h,01ch,01fh,002h,005h,008h,00bh,00eh,011h,014h	; 8b10  ................
	defb 017h,01ah,01dh,011h,094h,0d2h,01ah,047h,013h,01ah,04fh,021h,096h,0d2h,034h,07eh	; 8b20  .......G..O!..4~
	defb 0b8h,0c0h,036h,000h,023h,034h,07eh,0b9h,0c0h,021h,080h,0d2h,0cbh,086h,0afh,021h	; 8b30  ..6.#4~..!.....!
	defb 096h,0d2h,077h,023h,077h,03ah,040h,0d0h,05fh,03ah,080h,0d0h,0bbh,020h,00eh,0ddh	; 8b40  ..w#w:@._:... ..
	defb 021h,080h,0d0h,0cdh,0a7h,04bh,0ddh,021h,0c0h,0d0h,0cdh,0a7h,04bh,011h,040h,000h	; 8b50  !....K.!....K.@.
	defb 0ddh,021h,000h,0d0h,0cdh,0a7h,04bh,0ddh,019h,0cdh,0a7h,04bh,0ddh,021h,000h,0d1h	; 8b60  .!....K....K.!..
	defb 0cdh,0a7h,04bh,0ddh,019h,0cdh,0a7h,04bh,0ddh,019h,0cdh,0a7h,04bh,0ddh,019h,0cdh	; 8b70  ..K....K....K...
	defb 0a7h,04bh,0c9h,03ah,040h,0d0h,047h,03ah,080h,0d0h,0b8h,028h,006h,03ah,099h,0d2h	; 8b80  .K.:@.G:...(.:..
	defb 0e6h,0f3h,0c8h,0ddh,0cbh,00dh,056h,020h,00bh,03ah,097h,0d2h,047h,07bh,090h,01eh	; 8b90  ......V .:..G{..
	defb 000h,0f8h,05fh,0c9h,01eh,000h,0c9h,0afh,0ddh,077h,000h,0ddh,077h,001h,0ddh,077h	; 8ba0  .._......w..w..w
	defb 005h,0ddh,077h,006h,0ddh,077h,00ah,0ddh,077h,00bh,0ddh,077h,00ch,0ddh,077h,00dh	; 8bb0  ..w..w..w..w..w.
	defb 0ddh,077h,00eh,0ddh,077h,00fh,03ah,099h,0d2h,0feh,008h,0d0h,0feh,001h,021h,09ch	; 8bc0  .w..w.:.......!.
	defb 0d2h,020h,00ah,0cbh,08eh,0cbh,05eh,0c8h,0cbh,09eh,0cbh,0d6h,0c9h,0cbh,09eh,0c9h	; 8bd0  . ....^.........
	defb 0feh,0e0h,0dah,0afh,04eh,0e6h,01fh,0e5h,021h,0f5h,04bh,087h,05fh,016h,000h,019h	; 8be0  ....N...!.K._...
	defb 05eh,023h,056h,0ebh,0e9h,033h,04ch,049h,04ch,033h,04ch,049h,04ch,066h,04ch,090h	; 8bf0  ^#V..3LIL3LILfL.
	defb 04ch,0a4h,04ch,0b4h,04ch,0c6h,04ch,0d7h,04ch,0deh,04ch,0fdh,04ch,050h,04dh,05ah	; 8c00  L.L.L.L.L.L.LPMZ
	defb 04dh,07dh,04dh,088h,04dh,08eh,04dh,098h,04dh,0b3h,04dh,0c2h,04dh,0c8h,04dh,0cah	; 8c10  M}M.M.M.M.M.M.M.
	defb 04dh,0cch,04dh,0ceh,04dh,0d0h,04dh,034h,04eh,03fh,04eh,047h,04eh,061h,04eh,076h	; 8c20  M.M.M.M4N?NGNaNv
	defb 04eh,079h,04eh,0e1h,0ddh,0cbh,00eh,0beh,07eh,0e6h,003h,0ddh,077h,00dh,047h,023h	; 8c30  NyN.....~...w.G#
	defb 07eh,0ddh,077h,013h,078h,0b7h,0c0h,02bh,0c9h,0e1h,03ah,099h,0d2h,0feh,001h,03ah	; 8c40  ~.w.x..+..:....:
	defb 09ch,0d2h,020h,009h,0cbh,0c7h,0cbh,08fh,032h,09ch,0d2h,018h,0d7h,0cbh,0d7h,0cbh	; 8c50  .. .....2.......
	defb 09fh,032h,09ch,0d2h,018h,0ceh,0e1h,023h,07eh,0e6h,01fh,047h,03ah,099h,0d2h,0feh	; 8c60  .2.....#~..G:...
	defb 001h,078h,020h,00eh,032h,09ah,0d2h,03ah,09ch,0d2h,0cbh,0c7h,0cbh,08fh,032h,09ch	; 8c70  .x .2..:......2.
	defb 0d2h,0c9h,032h,09bh,0d2h,03ah,09ch,0d2h,0cbh,0d7h,0cbh,09fh,032h,09ch,0d2h,0c9h	; 8c80  ..2..:......2...
	defb 0e1h,023h,0ddh,0cbh,00dh,09eh,07eh,032h,09dh,0d2h,011h,09ch,0d2h,01ah,0cbh,0efh	; 8c90  .#....~2........
	defb 012h,0c3h,0a5h,04ch,0e1h,023h,07eh,032h,09fh,0d2h,011h,09ch,0d2h,01ah,0cbh,0f7h	; 8ca0  ...L.#~2........
	defb 012h,0c3h,0b5h,04ch,0e1h,023h,07eh,032h,09eh,0d2h,011h,09ch,0d2h,01ah,0cbh,0ffh	; 8cb0  ...L.#~2........
	defb 012h,0ddh,0cbh,00dh,0d6h,0c9h,0e1h,011h,09ch,0d2h,01ah,0e6h,01fh,012h,0ddh,07eh	; 8cc0  ...............~
	defb 00dh,0e6h,0f3h,0ddh,077h,00dh,0c9h,0e1h,023h,07eh,0ddh,077h,014h,0c9h,0e1h,023h	; 8cd0  ....w...#~.w...#
	defb 07eh,0e6h,0f0h,028h,00dh,00fh,00fh,00fh,00fh,0ddh,077h,036h,0ddh,0cbh,030h,0c6h	; 8ce0  ~..(......w6..0.
	defb 018h,004h,0ddh,0cbh,030h,086h,07eh,0e6h,00fh,0ddh,077h,015h,0c9h,0e1h,023h,0ddh	; 8cf0  ....0.~...w...#.
	defb 07eh,00fh,0e6h,080h,0ddh,077h,00fh,07eh,0e6h,0f0h,00fh,00fh,00fh,00fh,0feh,008h	; 8d00  ~....w.~........
	defb 0d2h,017h,04dh,0ddh,0cbh,00fh,0d6h,0cbh,09fh,03ch,0ddh,0cbh,00fh,056h,0c2h,025h	; 8d10  ..M......<...V.%
	defb 04dh,0ddh,0cbh,00fh,0ceh,0ddh,077h,021h,07eh,0e6h,00fh,0feh,008h,0dah,034h,04dh	; 8d20  M.....w!~.....4M
	defb 0ddh,0cbh,00fh,0e6h,0cbh,09fh,03ch,0ddh,077h,022h,023h,07eh,0e6h,0f0h,00fh,00fh	; 8d30  ......<.w"#~....
	defb 00fh,00fh,0ddh,077h,023h,07eh,0e6h,00fh,0ddh,077h,024h,0ddh,0cbh,00fh,0c6h,0c9h	; 8d40  ...w#~...w$.....
	defb 0e1h,0ddh,07eh,00fh,0e6h,080h,0ddh,077h,00fh,0c9h,0e1h,023h,07eh,0e6h,0f0h,00fh	; 8d50  ..~....w...#~...
	defb 00fh,00fh,00fh,0cah,074h,04dh,0ddh,077h,035h,07eh,0e6h,00fh,0ddh,077h,025h,0ddh	; 8d60  ....tM.w5~...w%.
	defb 0cbh,030h,0c6h,0c9h,0ddh,0cbh,030h,086h,07eh,0ddh,077h,025h,0c9h,0e1h,023h,07eh	; 8d70  .0....0.~.w%..#~
	defb 0ddh,077h,026h,0ddh,0cbh,00eh,0ceh,0c9h,0e1h,0ddh,0cbh,00eh,08eh,0c9h,0e1h,0ddh	; 8d80  .w&.............
	defb 07eh,00eh,0e6h,0e2h,0ddh,077h,00eh,0c9h,0e1h,023h,0ddh,07eh,00eh,0f6h,014h,0ddh	; 8d90  ~....w...#.~....
	defb 077h,00eh,07eh,0e6h,00fh,0ddh,077h,01ch,07eh,0e6h,0f0h,00fh,00fh,00fh,00fh,0ddh	; 8da0  w.~...w.~.......
	defb 077h,01bh,0c9h,0e1h,023h,07eh,0ddh,077h,01ah,0ddh,07eh,00eh,0f6h,00ch,0ddh,077h	; 8db0  w...#~.w..~....w
	defb 00eh,0c9h,0e1h,0ddh,0cbh,00eh,09eh,0c9h,0e1h,0c9h,0e1h,0c9h,0e1h,0c9h,0e1h,0c9h	; 8dc0  ................
	defb 0e1h,023h,07eh,0cbh,07fh,020h,023h,0ddh,0cbh,00fh,0feh,0ddh,0cbh,00dh,0beh,0ddh	; 8dd0  .#~.. #.........
	defb 0cbh,00dh,0b6h,0ddh,0cbh,03ch,09eh,011h,0afh,056h,087h,083h,05fh,030h,001h,014h	; 8de0  .....<...V.._0..
	defb 01ah,0ddh,077h,027h,013h,01ah,0ddh,077h,028h,0c9h,0ddh,0cbh,00fh,0feh,0ddh,0cbh	; 8df0  ..w'...w(.......
	defb 00dh,0f6h,0ddh,0cbh,00dh,0feh,0ddh,0cbh,03ch,09eh,07eh,0e6h,07fh,0cdh,0e7h,04dh	; 8e00  ........<.~....M
	defb 023h,07eh,0cbh,07fh,020h,006h,0ddh,0cbh,00dh,0a6h,018h,004h,0ddh,0cbh,00dh,0e6h	; 8e10  #~.. ...........
	defb 0cbh,077h,020h,006h,0ddh,0cbh,00dh,0aeh,018h,004h,0ddh,0cbh,00dh,0eeh,0e6h,03fh	; 8e20  .w ............?
	defb 0ddh,077h,032h,0c9h,0e1h,0cdh,053h,04eh,0ddh,073h,007h,0ddh,072h,008h,0c9h,0e1h	; 8e30  .w2...SN.s..r...
	defb 0ddh,06eh,007h,0ddh,066h,008h,0c9h,0e1h,023h,0ddh,07eh,005h,03ch,0beh,028h,00ah	; 8e40  .n..f...#.~.<.(.
	defb 0ddh,077h,005h,023h,05eh,023h,056h,0ebh,02bh,0c9h,023h,023h,0ddh,036h,005h,000h	; 8e50  .w.#^#V.+.##.6..
	defb 0c9h,0e1h,023h,0ddh,07eh,006h,03ch,0beh,028h,005h,0ddh,077h,006h,018h,0e4h,023h	; 8e60  ..#.~.<.(..w...#
	defb 023h,0ddh,036h,006h,000h,0c9h,0e1h,018h,0dah,0e1h,023h,0ddh,046h,009h,07eh,0ddh	; 8e70  #.6.......#.F.~.
	defb 077h,009h,0feh,001h,078h,0cah,09fh,04eh,0feh,001h,0c0h,0ddh,07eh,00eh,0ddh,077h	; 8e80  w...x..N....~..w
	defb 02ah,0ddh,07eh,00fh,0ddh,077h,02bh,0afh,0ddh,077h,00eh,0ddh,077h,00fh,0c9h,0feh	; 8e90  *.~..w+..w..w...
	defb 001h,0c8h,0ddh,07eh,02ah,0ddh,077h,00eh,0ddh,07eh,02bh,0ddh,077h,00fh,0c9h,0e6h	; 8ea0  ...~*.w..~+.w...
	defb 00fh,0e5h,021h,0bfh,04eh,087h,05fh,016h,000h,019h,05eh,023h,056h,0ebh,0e9h,0dfh	; 8eb0  ..!.N._...^#V...
	defb 04eh,0dfh,04eh,0dfh,04eh,0dfh,04eh,0dfh,04eh,0dfh,04eh,0eah,04eh,005h,04fh,01ch	; 8ec0  N.N.N.N.N.N.N.O.
	defb 04fh,026h,04fh,028h,04fh,02ah,04fh,031h,04fh,037h,04fh,01ah,050h,01ah,050h,0e1h	; 8ed0  O&O(O*O1O7O.P.P.
	defb 07eh,0e6h,00fh,0ddh,077h,016h,0ddh,077h,029h,0c9h,0e1h,0ddh,07eh,03ch,0f6h,050h	; 8ee0  ~...w..w)...~<.P
	defb 0ddh,077h,03ch,0ddh,0cbh,03ch,0beh,023h,07eh,0ddh,077h,039h,023h,07eh,0ddh,077h	; 8ef0  .w<..<.#~.w9#~.w
	defb 03ah,0ddh,077h,03bh,0c9h,0e1h,0ddh,07eh,03ch,0f6h,0d0h,0ddh,077h,03ch,023h,07eh	; 8f00  :.w....~<...w<#~
	defb 0ddh,077h,039h,023h,07eh,0ddh,077h,03ah,0ddh,077h,03bh,0c9h,0e1h,0ddh,07eh,03ch	; 8f10  .w9#~.w:.w....~<
	defb 0e6h,00fh,0ddh,077h,03ch,0c9h,0e1h,0c9h,0e1h,0c9h,0e1h,023h,07eh,0ddh,077h,034h	; 8f20  ...w<......#~.w4
	defb 0c9h,0e1h,0afh,0ddh,077h,034h,0c9h,0e1h,023h,0ddh,07eh,00fh,0e6h,080h,0ddh,077h	; 8f30  ....w4..#.~....w
	defb 00fh,07eh,0e6h,0f0h,00fh,00fh,00fh,00fh,0feh,008h,0d2h,051h,04fh,0ddh,0cbh,00fh	; 8f40  .~.........QO...
	defb 0d6h,0cbh,09fh,03ch,0ddh,0cbh,00fh,056h,0c2h,05fh,04fh,0ddh,0cbh,00fh,0ceh,0ddh	; 8f50  ...<...V._O.....
	defb 077h,021h,07eh,0e6h,00fh,0ddh,077h,022h,023h,07eh,0e6h,0f0h,00fh,00fh,00fh,00fh	; 8f60  w!~...w"#~......
	defb 0ddh,077h,023h,07eh,0e6h,00fh,0ddh,077h,024h,047h,0ddh,07eh,023h,090h,0ddh,077h	; 8f70  .w#~...w$G.~#..w
	defb 038h,01eh,000h,016h,000h,0ddh,046h,022h,0ddh,07eh,023h,090h,038h,009h,014h,0ddh	; 8f80  8.....F".~#.8...
	defb 077h,023h,0b7h,028h,01fh,018h,0f4h,078h,0ddh,046h,023h,090h,007h,007h,007h,007h	; 8f90  w#.(...x.F#.....
	defb 0e6h,0f0h,0ddh,077h,023h,0ddh,046h,022h,090h,038h,009h,01ch,0ddh,077h,023h,0b7h	; 8fa0  ...w#.F".8...w#.
	defb 028h,002h,018h,0f4h,07bh,0b7h,028h,003h,02fh,0e6h,00fh,0ddh,077h,023h,07ah,007h	; 8fb0  (...{.(./...w#z.
	defb 007h,007h,007h,0e6h,0f0h,0ddh,0b6h,023h,0ddh,077h,023h,01eh,000h,016h,000h,0ddh	; 8fc0  .......#.w#.....
	defb 046h,022h,0ddh,07eh,024h,090h,038h,009h,014h,0ddh,077h,024h,0b7h,028h,01fh,018h	; 8fd0  F".~$.8...w$.(..
	defb 0f4h,078h,0ddh,046h,024h,090h,007h,007h,007h,007h,0e6h,0f0h,0ddh,077h,024h,0ddh	; 8fe0  .x.F$........w$.
	defb 046h,022h,090h,038h,009h,01ch,0ddh,077h,024h,0b7h,028h,002h,018h,0f4h,07bh,0b7h	; 8ff0  F".8...w$.(...{.
	defb 028h,003h,02fh,0e6h,00fh,0ddh,077h,024h,07ah,007h,007h,007h,007h,0e6h,0f0h,0ddh	; 9000  (./...w$z.......
	defb 0b6h,024h,0ddh,077h,024h,0ddh,0cbh,00fh,0f6h,0c9h,0e1h,0c9h,0cdh,0f9h,050h,0c9h	; 9010  .$.w$.........P.
	defb 0cdh,02dh,050h,0cdh,062h,050h,0cdh,08bh,050h,0cdh,0b9h,050h,0c9h,006h,000h,00eh	; 9020  .-P.bP..P..P....
	defb 008h,021h,00ah,0d0h,0cdh,044h,050h,021h,04ah,0d0h,0cdh,044h,050h,021h,08ah,0d0h	; 9030  .!...DP!J..DP!..
	defb 0cdh,044h,050h,0c9h,05eh,078h,0cdh,093h,000h,023h,004h,05eh,078h,0cdh,093h,000h	; 9040  .DP.^x...#.^x...
	defb 023h,05eh,079h,004h,00ch,023h,0cbh,05eh,0c0h,0cdh,093h,000h,0cbh,056h,0c8h,0cbh	; 9050  #^y..#.^.....V..
	defb 0deh,0c9h,021h,09ch,0d2h,0cbh,046h,028h,00eh,0cbh,086h,0cbh,0ceh,03ah,09ah,0d2h	; 9060  ..!...F(.....:..
	defb 05fh,03eh,006h,0cdh,093h,000h,0c9h,0cbh,04eh,0c0h,0cbh,056h,0c8h,0cbh,096h,0cbh	; 9070  _>......N..V....
	defb 0deh,03ah,09bh,0d2h,05fh,03eh,006h,0cdh,093h,000h,0c9h,021h,09ch,0d2h,0cbh,07eh	; 9080  .:.._>.....!...~
	defb 0c8h,0cbh,0beh,03ah,09eh,0d2h,05fh,03eh,00bh,0cdh,093h,000h,0cbh,076h,0c8h,0cbh	; 9090  ...:.._>.....v..
	defb 0b6h,03ah,09fh,0d2h,05fh,03eh,00ch,0cdh,093h,000h,0cbh,06eh,0c8h,0cbh,0aeh,03ah	; 90a0  .:.._>.....n...:
	defb 09dh,0d2h,05fh,03eh,00dh,0cdh,093h,000h,0c9h,021h,00dh,0d0h,07eh,021h,0edh,050h	; 90b0  .._>.....!..~!.P
	defb 0cdh,0e6h,050h,046h,021h,04dh,0d0h,07eh,021h,0f1h,050h,0cdh,0e6h,050h,04eh,021h	; 90c0  ..PF!M.~!.P..PN!
	defb 08dh,0d0h,07eh,021h,0f5h,050h,0cdh,0e6h,050h,07eh,0b0h,0b1h,05fh,032h,098h,0d2h	; 90d0  ..~!.P..P~.._2..
	defb 03eh,007h,0cdh,093h,000h,0c9h,0e6h,003h,05fh,016h,000h,019h,0c9h,089h,081h,088h	; 90e0  >......._.......
	defb 080h,092h,082h,090h,080h,0a4h,084h,0a0h,080h,0cdh,006h,051h,0cdh,00bh,052h,0cdh	; 90f0  ...........Q..R.
	defb 05dh,052h,0cdh,022h,053h,0c9h,0ddh,021h,0a0h,0d2h,001h,0ach,0d2h,011h,0a2h,0d2h	; 9100  ]R."S..!........
	defb 021h,0cah,0d0h,01ah,0ddh,0cbh,000h,086h,0beh,028h,006h,0ddh,0cbh,000h,0c6h,07eh	; 9110  !........(.....~
	defb 012h,013h,023h,01ah,0ddh,0cbh,000h,08eh,0beh,028h,006h,0ddh,0cbh,000h,0ceh,07eh	; 9120  ..#......(.....~
	defb 012h,013h,023h,0ddh,0cbh,001h,096h,00ah,0beh,028h,006h,0ddh,0cbh,001h,0d6h,07eh	; 9130  ..#......(.....~
	defb 002h,003h,021h,00ah,0d1h,01ah,0ddh,0cbh,000h,096h,0beh,028h,006h,0ddh,0cbh,000h	; 9140  ..!........(....
	defb 0d6h,07eh,012h,013h,023h,01ah,0ddh,0cbh,000h,09eh,0beh,028h,006h,0ddh,0cbh,000h	; 9150  .~..#......(....
	defb 0deh,07eh,012h,013h,023h,0ddh,0cbh,001h,09eh,00ah,0beh,028h,006h,0ddh,0cbh,001h	; 9160  .~..#......(....
	defb 0deh,07eh,002h,003h,021h,04ah,0d1h,01ah,0ddh,0cbh,000h,0a6h,0beh,028h,006h,0ddh	; 9170  .~..!J.......(..
	defb 0cbh,000h,0e6h,07eh,012h,013h,023h,01ah,0ddh,0cbh,000h,0aeh,0beh,028h,006h,0ddh	; 9180  ...~..#......(..
	defb 0cbh,000h,0eeh,07eh,012h,013h,023h,0ddh,0cbh,001h,0a6h,00ah,0beh,028h,006h,0ddh	; 9190  ...~..#......(..
	defb 0cbh,001h,0e6h,07eh,002h,003h,021h,08ah,0d1h,01ah,0ddh,0cbh,000h,0b6h,0beh,028h	; 91a0  ...~..!........(
	defb 006h,0ddh,0cbh,000h,0f6h,07eh,012h,013h,023h,01ah,0ddh,0cbh,000h,0beh,0beh,028h	; 91b0  .....~..#......(
	defb 006h,0ddh,0cbh,000h,0feh,07eh,012h,013h,023h,0ddh,0cbh,001h,0aeh,00ah,0beh,028h	; 91c0  .....~..#......(
	defb 006h,0ddh,0cbh,001h,0eeh,07eh,002h,003h,021h,0cah,0d1h,01ah,0ddh,0cbh,001h,086h	; 91d0  .....~..!.......
	defb 0beh,028h,006h,0ddh,0cbh,001h,0c6h,07eh,012h,013h,023h,01ah,0ddh,0cbh,001h,08eh	; 91e0  .(.....~..#.....
	defb 0beh,028h,006h,0ddh,0cbh,001h,0ceh,07eh,012h,013h,023h,0ddh,0cbh,001h,0b6h,00ah	; 91f0  .(.....~..#.....
	defb 0beh,028h,006h,0ddh,0cbh,001h,0f6h,07eh,002h,003h,0c9h,01eh,000h,021h,0cdh,0d0h	; 9200  .(.....~.....!..
	defb 00eh,001h,07eh,0b7h,028h,001h,079h,0b3h,05fh,021h,00dh,0d1h,0cbh,021h,07eh,0b7h	; 9210  ..~.(.y._!...!~.
	defb 028h,001h,079h,0b3h,05fh,021h,04dh,0d1h,0cbh,021h,07eh,0b7h,028h,001h,079h,0b3h	; 9220  (.y._!M..!~.(.y.
	defb 05fh,021h,08dh,0d1h,0cbh,021h,07eh,0b7h,028h,001h,079h,0b3h,05fh,021h,0cdh,0d1h	; 9230  _!...!~.(.y._!..
	defb 0cbh,021h,07eh,0b7h,028h,001h,079h,0b3h,05fh,021h,0b1h,0d2h,07eh,0bbh,028h,007h	; 9240  .!~.(.y._!..~.(.
	defb 073h,021h,0a1h,0d2h,0cbh,0feh,0c9h,021h,0a1h,0d2h,0cbh,0beh,0c9h,0ddh,021h,0a0h	; 9250  s!.....!......!.
	defb 0d2h,021h,0a2h,0d2h,011h,0a0h,0b8h,0ddh,0cbh,000h,046h,028h,003h,0cdh,015h,053h	; 9260  .!........F(...S
	defb 023h,013h,0ddh,0cbh,000h,04eh,028h,003h,0cdh,015h,053h,023h,013h,0ddh,0cbh,000h	; 9270  #....N(...S#....
	defb 056h,028h,003h,0cdh,015h,053h,023h,013h,0ddh,0cbh,000h,05eh,028h,003h,0cdh,015h	; 9280  V(...S#....^(...
	defb 053h,023h,013h,0ddh,0cbh,000h,066h,028h,003h,0cdh,015h,053h,023h,013h,0ddh,0cbh	; 9290  S#....f(...S#...
	defb 000h,06eh,028h,003h,0cdh,015h,053h,023h,013h,0ddh,0cbh,000h,076h,028h,003h,0cdh	; 92a0  .n(...S#....v(..
	defb 015h,053h,023h,013h,0ddh,0cbh,000h,07eh,028h,003h,0cdh,015h,053h,023h,013h,0ddh	; 92b0  .S#....~(...S#..
	defb 0cbh,001h,046h,028h,003h,0cdh,015h,053h,023h,013h,0ddh,0cbh,001h,04eh,028h,003h	; 92c0  ..F(...S#....N(.
	defb 0cdh,015h,053h,023h,013h,0ddh,0cbh,001h,056h,028h,003h,0cdh,015h,053h,023h,013h	; 92d0  ..S#....V(...S#.
	defb 0ddh,0cbh,001h,05eh,028h,003h,0cdh,015h,053h,023h,013h,0ddh,0cbh,001h,066h,028h	; 92e0  ...^(...S#....f(
	defb 003h,0cdh,015h,053h,023h,013h,0ddh,0cbh,001h,06eh,028h,003h,0cdh,015h,053h,023h	; 92f0  ...S#....n(...S#
	defb 013h,0ddh,0cbh,001h,076h,028h,003h,0cdh,015h,053h,023h,013h,0ddh,0cbh,001h,07eh	; 9300  ....v(...S#....~
	defb 0c8h,0cdh,015h,053h,0c9h,03eh,080h,032h,000h,0b0h,07eh,012h,03eh,003h,032h,000h	; 9310  ...S.>.2..~.>.2.
	defb 0b0h,0c9h,0ddh,021h,0c0h,0d0h,0ddh,0cbh,00fh,07eh,028h,025h,0ddh,0cbh,00fh,0beh	; 9320  ...!.....~(%....
	defb 0ddh,05eh,027h,0ddh,056h,028h,0ddh,0cbh,00dh,076h,028h,00eh,0ddh,0cbh,00fh,0feh	; 9330  .^'.V(...v(.....
	defb 0ebh,011h,000h,0b8h,0cdh,025h,054h,0c3h,051h,053h,0ebh,011h,000h,0b8h,0cdh,006h	; 9340  .....%T.QS......
	defb 054h,0ddh,021h,000h,0d1h,0ddh,0cbh,00fh,07eh,028h,025h,0ddh,0cbh,00fh,0beh,0ddh	; 9350  T.!.....~(%.....
	defb 05eh,027h,0ddh,056h,028h,0ddh,0cbh,00dh,076h,028h,00eh,0ddh,0cbh,00fh,0feh,0ebh	; 9360  ^'.V(...v(......
	defb 011h,020h,0b8h,0cdh,025h,054h,0c3h,080h,053h,0ebh,011h,020h,0b8h,0cdh,006h,054h	; 9370  . ..%T..S.. ...T
	defb 0ddh,021h,040h,0d1h,0ddh,0cbh,00fh,07eh,028h,025h,0ddh,0cbh,00fh,0beh,0ddh,05eh	; 9380  .!@....~(%.....^
	defb 027h,0ddh,056h,028h,0ddh,0cbh,00dh,076h,028h,00eh,0ddh,0cbh,00fh,0feh,0ebh,011h	; 9390  '.V(...v(.......
	defb 040h,0b8h,0cdh,025h,054h,0c3h,0afh,053h,0ebh,011h,040h,0b8h,0cdh,006h,054h,0ddh	; 93a0  @..%T..S..@...T.
	defb 021h,080h,0d1h,0ddh,0cbh,00fh,07eh,028h,025h,0ddh,0cbh,00fh,0beh,0ddh,05eh,027h	; 93b0  !.....~(%.....^'
	defb 0ddh,056h,028h,0ddh,0cbh,00dh,076h,028h,00eh,0ddh,0cbh,00fh,0feh,0ebh,011h,060h	; 93c0  .V(...v(.......`
	defb 0b8h,0cdh,025h,054h,0c3h,0deh,053h,0ebh,011h,060h,0b8h,0cdh,006h,054h,0ddh,021h	; 93d0  ..%T..S..`...T.!
	defb 0c0h,0d1h,0ddh,0cbh,00fh,07eh,0c8h,0ddh,0cbh,00fh,0beh,0ddh,05eh,027h,0ddh,056h	; 93e0  .....~......^'.V
	defb 028h,0ddh,0cbh,00dh,076h,028h,00bh,0ddh,0cbh,00fh,0feh,0ebh,011h,080h,0b8h,0c3h	; 93f0  (...v(..........
	defb 025h,054h,0ebh,011h,080h,0b8h,03eh,080h,032h,000h,0b0h,0afh,032h,0afh,0b8h,006h	; 9400  %T....>.2...2...
	defb 020h,07eh,012h,023h,013h,010h,0fah,021h,0afh,0b8h,011h,0b1h,0d2h,01ah,077h,03eh	; 9410   ~.#...!......w>
	defb 003h,032h,000h,0b0h,0c9h,03eh,080h,032h,000h,0b0h,006h,020h,07eh,012h,07dh,0ddh	; 9420  .2...>.2... ~.}.
	defb 086h,031h,06fh,030h,001h,024h,013h,010h,0f3h,03eh,003h,032h,000h,0b0h,0c9h,063h	; 9430  .1o0.$...>.2...c
	defb 054h,063h,054h,063h,054h,063h,054h,063h,054h,063h,054h,063h,054h,063h,054h,087h	; 9440  TcTcTcTcTcTcTcT.
	defb 054h,06fh,054h,087h,054h,087h,054h,087h,054h,087h,054h,07bh,054h,087h,054h,087h	; 9450  ToT.T.T.T.T{T.T.
	defb 054h,087h,054h,01fh,010h,0a7h,065h,069h,066h,02ah,067h,03fh,068h,02dh,069h,01fh	; 9460  T.T...eif*g?h-i.
	defb 010h,047h,06ah,06bh,06ah,08fh,06ah,0b3h,06ah,0ddh,06ah,01fh,010h,010h,06bh,034h	; 9470  .Gjkj.j.j.j...k4
	defb 06bh,061h,06bh,090h,06bh,0bbh,06bh,01fh,010h,0e8h,06bh,0e8h,06bh,0e8h,06bh,0e8h	; 9480  kak.k.k...k.k.k.
	defb 06bh,0e8h,06bh,0a7h,054h,0aeh,054h,0bbh,054h,0d0h,054h,0e9h,054h,001h,055h,01ah	; 9490  k.k.T.T.T.T.T.U.
	defb 055h,033h,055h,04eh,055h,06bh,055h,0e1h,001h,0e4h,000h,007h,005h,0ffh,0e3h,001h	; 94a0  U3UNUkU.........
	defb 0e4h,000h,08ah,000h,0e1h,004h,006h,005h,004h,003h,0ffh,0e1h,001h,0e4h,014h,007h	; 94b0  ................
	defb 0e2h,001h,072h,000h,0e1h,002h,0e4h,010h,003h,002h,0e1h,001h,0e4h,006h,002h,0ffh	; 94c0  ..r.............
	defb 0e2h,001h,0e5h,00ah,000h,042h,0c1h,0b0h,0e8h,0e1h,001h,0e4h,008h,008h,007h,006h	; 94d0  .....B..........
	defb 005h,004h,003h,002h,002h,001h,001h,000h,0ffh,0e2h,002h,0e5h,009h,000h,0d0h,0a2h	; 94e0  ................
	defb 080h,0e1h,002h,0e4h,007h,006h,0e1h,001h,0e4h,003h,005h,004h,003h,002h,001h,000h	; 94f0  ................
	defb 0ffh,0e2h,001h,0a1h,02ah,091h,04ah,081h,055h,071h,060h,061h,06ah,051h,075h,041h	; 9500  ....*.J.Uq`ajQuA
	defb 080h,031h,08ah,021h,095h,011h,0a0h,001h,0b0h,0ffh,0e2h,001h,0b1h,05ah,091h,080h	; 9510  .1.!.........Z..
	defb 081h,08ah,071h,095h,061h,0a0h,051h,0aah,041h,0b5h,031h,0c0h,021h,0cah,011h,0d5h	; 9520  ..q.a.Q.A.1.!...
	defb 001h,0e0h,0ffh,0e2h,001h,0b1h,095h,0a1h,0c0h,091h,0cah,0b1h,0d5h,071h,0e0h,061h	; 9530  .............q.a
	defb 0eah,051h,0f5h,042h,000h,032h,00ah,022h,015h,012h,020h,002h,030h,0ffh,0e2h,001h	; 9540  .Q.B.2.".. .0...
	defb 0c1h,0e0h,0b2h,010h,0a2h,01ah,092h,025h,082h,030h,072h,03ah,062h,045h,052h,050h	; 9550  .......%.0r:bERP
	defb 042h,05ah,032h,065h,022h,070h,012h,07ah,002h,085h,0ffh,0e2h,001h,0e5h,009h,001h	; 9560  BZ2e"p.z........
	defb 0a0h,094h,050h,096h,000h,097h,000h,098h,000h,0ffh,08eh,055h,095h,055h,0a6h,055h	; 9570  ..P........U.U.U
	defb 0b5h,055h,0cdh,055h,0e4h,055h,0fch,055h,015h,056h,030h,056h,045h,056h,0e1h,001h	; 9580  .U.U.U.U.V0VEV..
	defb 0e4h,000h,007h,005h,0ffh,0e3h,001h,0e4h,000h,098h,000h,0e1h,003h,007h,006h,005h	; 9590  ................
	defb 004h,003h,002h,001h,000h,0ffh,0e2h,001h,0e5h,009h,003h,000h,093h,0d0h,096h,000h	; 95a0  ................
	defb 097h,000h,098h,000h,0ffh,0e2h,002h,0e5h,009h,001h,020h,0a3h,000h,0e1h,002h,0e4h	; 95b0  .......... .....
	defb 007h,006h,0e1h,001h,0e4h,003h,005h,004h,003h,002h,001h,000h,0ffh,0e3h,001h,0e4h	; 95c0  ................
	defb 008h,0a2h,000h,0e4h,000h,0e2h,001h,082h,0a0h,0e0h,005h,0e1h,001h,006h,005h,004h	; 95d0  ................
	defb 003h,002h,001h,0ffh,0e2h,002h,0e5h,009h,000h,090h,0a2h,080h,0e1h,002h,0e4h,007h	; 95e0  ................
	defb 006h,0e1h,001h,0e4h,003h,005h,004h,003h,002h,001h,000h,0ffh,0e2h,001h,0a1h,02ah	; 95f0  ...............*
	defb 091h,04ah,081h,055h,071h,060h,061h,06ah,051h,075h,041h,080h,031h,08ah,021h,095h	; 9600  .J.Uq`ajQuA.1.!.
	defb 011h,0a0h,001h,0b0h,0ffh,0e2h,001h,0a1h,000h,091h,00ah,081h,015h,071h,020h,071h	; 9610  .............q q
	defb 02ah,071h,035h,071h,040h,071h,04ah,071h,055h,071h,060h,071h,06ah,071h,075h,0ffh	; 9620  *q5q@qJqUq`qjqu.
	defb 0c1h,095h,0b1h,08ah,0a1h,080h,091h,075h,091h,06ah,091h,060h,091h,055h,091h,04ah	; 9630  .......u.j.`.U.J
	defb 091h,040h,081h,035h,0ffh,0c2h,000h,0b2h,00ah,0a2h,015h,092h,020h,092h,02ah,092h	; 9640  .@.5........ .*.
	defb 035h,092h,040h,092h,04ah,092h,055h,092h,060h,092h,06ah,092h,075h,092h,080h,092h	; 9650  5.@.J.U.`.j.u...
	defb 08ah,082h,095h,0ffh,07ch,056h,07ch,056h,07ch,056h,07ch,056h,07ch,056h,07ch,056h	; 9660  ....|V|V|V|V|V|V
	defb 07ch,056h,07ch,056h,07ch,056h,07ch,056h,07ch,056h,07ch,056h,0ffh,095h,056h,095h	; 9670  |V|V|V|V|V|V..V.
	defb 056h,095h,056h,095h,056h,095h,056h,095h,056h,095h,056h,095h,056h,095h,056h,095h	; 9680  V.V.V.V.V.V.V.V.
	defb 056h,095h,056h,095h,056h,0ffh,0aeh,056h,0aeh,056h,0aeh,056h,0aeh,056h,0aeh,056h	; 9690  V.V.V..V.V.V.V.V
	defb 0aeh,056h,0aeh,056h,0aeh,056h,0aeh,056h,0aeh,056h,0aeh,056h,0aeh,056h,0ffh,0efh	; 96a0  .V.V.V.V.V.V.V..
	defb 05ch,00fh,05dh,02fh,05dh,04fh,05dh,06fh,05dh,08fh,05dh,0afh,05dh,0cfh,05dh,0efh	; 96b0  \.]/]O]o].].].].
	defb 05dh,00fh,05eh,02fh,05eh,04fh,05eh,06fh,05eh,08fh,05eh,0afh,05eh,0cfh,05eh,0efh	; 96c0  ].^/^O^o^.^.^.^.
	defb 05eh,00fh,05fh,02fh,05fh,04fh,05fh,06fh,05fh,08fh,05fh,0afh,05fh,0cfh,05fh,0efh	; 96d0  ^._/_O_o_._._._.
	defb 05fh,00fh,060h,02fh,060h,04fh,060h,06fh,060h,08fh,060h,0afh,060h,0cfh,060h,0efh	; 96e0  _.`/`O`o`.`.`.`.
	defb 060h,00fh,061h,02fh,061h,04fh,061h,06fh,061h,08fh,061h,0afh,061h,0cfh,061h,0efh	; 96f0  `.a/aOaoa.a.a.a.
	defb 061h,00fh,062h,02fh,062h,04fh,062h,06fh,062h,08fh,062h,0afh,062h,0cfh,062h,0efh	; 9700  a.b/bObob.b.b.b.
	defb 062h,00fh,063h,02fh,063h,04fh,063h,04fh,063h,04fh,063h,04fh,063h,04fh,063h,04fh	; 9710  b.c/cOcOcOcOcOcO
	defb 063h,04fh,063h,04fh,063h,04fh,063h,04fh,063h,04fh,063h,04fh,063h,04fh,063h,0c7h	; 9720  cOcOcOcOcOcOcOc.
	defb 057h,0e7h,057h,007h,058h,027h,058h,047h,058h,067h,058h,087h,058h,0a7h,058h,0c7h	; 9730  W.W.X'XGXgX.X.X.
	defb 058h,0e7h,058h,007h,059h,027h,059h,047h,059h,067h,059h,087h,059h,0a7h,059h,0c7h	; 9740  X.X.Y'YGYgY.Y.Y.
	defb 059h,0e7h,059h,007h,05ah,027h,05ah,047h,05ah,067h,05ah,087h,05ah,0a7h,05ah,0c7h	; 9750  Y.Y.Z'ZGZgZ.Z.Z.
	defb 05ah,0e7h,05ah,007h,05bh,027h,05bh,047h,05bh,067h,05bh,087h,05bh,0a7h,05bh,0c7h	; 9760  Z.Z.['[G[g[.[.[.
	defb 05bh,0e7h,05bh,007h,05ch,027h,05ch,047h,05ch,067h,05ch,0c7h,057h,0e7h,057h,007h	; 9770  [.[.\'\G\g\.W.W.
	defb 058h,027h,058h,047h,058h,067h,058h,087h,058h,0a7h,058h,0c7h,058h,0e7h,058h,007h	; 9780  X'XGXgX.X.X.X.X.
	defb 059h,027h,059h,047h,059h,067h,059h,087h,059h,0a7h,059h,0c7h,059h,0e7h,059h,007h	; 9790  Y'YGYgY.Y.Y.Y.Y.
	defb 05ah,027h,05ah,047h,05ah,067h,05ah,087h,05ah,0a7h,05ah,0c7h,05ah,0e7h,05ah,007h	; 97a0  Z'ZGZgZ.Z.Z.Z.Z.
	defb 05bh,027h,05bh,047h,05bh,067h,05bh,087h,05bh,0a7h,05bh,0c7h,05bh,0e7h,05bh,007h	; 97b0  ['[G[g[.[.[.[.[.
	defb 05ch,027h,05ch,047h,05ch,067h,05ch,000h,07fh,070h,070h,060h,060h,040h,020h,000h	; 97c0  \'\G\g\..pp``@ .
	defb 0e0h,0c0h,0a0h,0a0h,090h,090h,080h,000h,07fh,070h,070h,060h,060h,040h,020h,000h	; 97d0  .........pp``@ .
	defb 0e0h,0c0h,0a0h,0a0h,090h,090h,000h,080h,07fh,080h,070h,080h,060h,080h,050h,080h	; 97e0  ..........p.`.P.
	defb 040h,080h,030h,080h,020h,080h,010h,080h,000h,080h,0f0h,080h,0e0h,080h,0d0h,080h	; 97f0  @.0. ...........
	defb 0c0h,080h,0b0h,080h,0a0h,080h,090h,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h	; 9800  ................
	defb 07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,060h,080h,040h,080h,010h,080h	; 9810  ..........`.@...
	defb 0f0h,080h,0d0h,080h,0b0h,080h,090h,000h,080h,020h,080h,040h,080h,060h,080h,07fh	; 9820  ......... .@.`..
	defb 080h,060h,080h,040h,080h,020h,080h,000h,080h,0e0h,080h,0c0h,080h,0a0h,080h,0a0h	; 9830  .`.@. ..........
	defb 080h,0c0h,080h,0e0h,080h,000h,080h,080h,080h,080h,080h,080h,080h,010h,080h,080h	; 9840  ................
	defb 080h,080h,080h,080h,080h,080h,07fh,090h,060h,090h,040h,080h,020h,080h,0f0h,080h	; 9850  ........`.@. ...
	defb 0d0h,080h,0b0h,080h,090h,080h,080h,000h,07fh,000h,080h,020h,0d0h,080h,0b0h,080h	; 9860  ........... ....
	defb 088h,0a0h,0e0h,020h,048h,060h,070h,07fh,070h,060h,048h,020h,0e0h,0a0h,088h,080h	; 9870  ... H`p.p`H ....
	defb 0b0h,080h,0d0h,020h,080h,000h,07fh,000h,07fh,07ah,072h,06ah,060h,052h,042h,030h	; 9880  ... .....zrj`RB0
	defb 010h,0f0h,0c0h,0a8h,098h,08ah,084h,080h,07fh,000h,080h,060h,000h,080h,030h,0e0h	; 9890  ...........`..0.
	defb 080h,000h,0c0h,080h,0d0h,0b0h,080h,080h,000h,07fh,07dh,07ah,077h,075h,072h,070h	; 98a0  ..........}zwurp
	defb 000h,080h,082h,085h,087h,08ah,08ch,090h,050h,090h,0a0h,090h,0c0h,000h,030h,060h	; 98b0  ........P.....0`
	defb 070h,07fh,050h,020h,0f0h,0c0h,090h,080h,080h,080h,080h,080h,080h,080h,010h,080h	; 98c0  p.P ............
	defb 080h,080h,080h,080h,080h,080h,080h,070h,080h,050h,080h,028h,080h,008h,080h,0e8h	; 98d0  .......p.P.(....
	defb 080h,0c8h,080h,0a8h,080h,088h,080h,080h,080h,080h,080h,080h,080h,080h,080h,07fh	; 98e0  ................
	defb 080h,080h,080h,080h,080h,080h,080h,080h,090h,080h,0b8h,080h,0e0h,080h,008h,080h	; 98f0  ................
	defb 008h,080h,0e0h,080h,0b8h,080h,090h,080h,098h,0b8h,0e0h,020h,050h,068h,07fh,068h	; 9900  ........... Ph.h
	defb 050h,020h,0f0h,0d0h,0b8h,0a8h,090h,090h,0b8h,080h,000h,080h,040h,080h,07fh,080h	; 9910  P ..........@...
	defb 040h,080h,000h,080h,0c0h,090h,090h,080h,000h,07fh,080h,080h,080h,080h,080h,080h	; 9920  @...............
	defb 080h,080h,080h,080h,080h,080h,088h,0a0h,0b8h,0e0h,010h,030h,044h,05ah,06ah,078h	; 9930  ...........0DZjx
	defb 07fh,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,07fh,080h,090h,0c0h,0e8h	; 9940  ................
	defb 010h,030h,010h,0e8h,0c0h,090h,080h,07fh,080h,07fh,080h,07fh,080h,040h,080h,010h	; 9950  .0...........@..
	defb 080h,0d0h,080h,0a0h,080h,080h,080h,080h,07fh,080h,060h,080h,038h,080h,018h,080h	; 9960  ..........`.8...
	defb 0f8h,080h,0d0h,080h,0b0h,080h,090h,080h,084h,08ah,09ah,0b2h,0e0h,000h,018h,020h	; 9970  ...............
	defb 018h,080h,080h,080h,080h,080h,080h,080h,0f0h,070h,000h,080h,0d0h,028h,0d0h,080h	; 9980  .........p...(..
	defb 0b0h,0e0h,0b0h,080h,090h,0a0h,090h,080h,086h,090h,0a0h,0c0h,0e8h,008h,01ah,020h	; 9990  ...............
	defb 01ah,008h,0e8h,0c0h,0a0h,090h,086h,000h,010h,020h,02ch,038h,044h,050h,058h,060h	; 99a0  ......... ,8DPX`
	defb 050h,040h,034h,028h,01ch,010h,008h,000h,0f0h,0e0h,0d4h,0c8h,0bch,0b0h,0a8h,0a0h	; 99b0  P@4(............
	defb 0b0h,0c0h,0cch,0d8h,0e4h,0f0h,0f8h,080h,060h,050h,024h,00ch,018h,000h,0d0h,0dah	; 99c0  ........`P$.....
	defb 0e0h,0c4h,0c0h,0c0h,0bah,0e6h,0f0h,0e6h,0c4h,0b0h,0bah,0dah,0e0h,0d0h,0dah,0c4h	; 99d0  ................
	defb 0bah,0c4h,0bah,092h,090h,0a0h,090h,080h,0b0h,0f0h,005h,0bah,0c0h,030h,013h,0d0h	; 99e0  .............0..
	defb 0b0h,050h,0f4h,010h,040h,05ch,060h,090h,0b0h,0f8h,008h,0e4h,0b2h,036h,01ah,0b2h	; 99f0  .P..@\`......6..
	defb 020h,05ah,0f8h,020h,0f8h,040h,060h,080h,0d0h,020h,07fh,040h,000h,0c0h,080h,0d0h	; 9a00   Z. .@`.. .@....
	defb 020h,07fh,030h,0d0h,080h,0d0h,030h,07fh,030h,0d0h,080h,0b0h,0e0h,018h,0e0h,0b0h	; 9a10   .0...0.0.......
	defb 080h,090h,0a0h,0b0h,0a0h,090h,080h,0a0h,090h,0a0h,0ach,0f0h,00ah,016h,000h,090h	; 9a20  ................
	defb 000h,020h,040h,060h,050h,038h,01ch,0f2h,0e2h,0d6h,0d0h,0d0h,0dah,0dch,0e0h,0e2h	; 9a30  . @`P8..........
	defb 0e2h,0e2h,0e0h,0dch,0d8h,0d0h,0b0h,080h,0aah,0c8h,000h,024h,040h,05ch,070h,07fh	; 9a40  ...........$@\p.
	defb 06ah,04ah,026h,000h,0d0h,0a8h,08ch,080h,0aah,0c8h,000h,024h,040h,05ch,070h,07fh	; 9a50  jJ&........$@\p.
	defb 06ah,04ah,026h,000h,0d0h,0a8h,08ch,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h	; 9a60  jJ&.............
	defb 07fh,080h,07fh,080h,07fh,080h,07fh,080h,070h,080h,050h,080h,030h,080h,010h,080h	; 9a70  ........p.P.0...
	defb 0f0h,080h,0d0h,080h,0b0h,080h,090h,080h,07fh,080h,090h,0a6h,0c8h,0e2h,000h,01ah	; 9a80  ................
	defb 030h,042h,054h,062h,06ch,076h,07ch,07fh,07ch,076h,06ch,062h,054h,042h,030h,01ah	; 9a90  0BTblv|.|vlbTB0.
	defb 000h,0e2h,0c8h,0a6h,090h,08ch,084h,080h,0c8h,020h,07fh,030h,0c8h,080h,090h,0a8h	; 9aa0  ......... .0....
	defb 0c0h,0e0h,000h,020h,038h,050h,060h,070h,078h,07ch,07fh,07ch,078h,070h,060h,050h	; 9ab0  ... 8P`px|.|xp`P
	defb 038h,020h,000h,0e0h,0c0h,0a8h,090h,080h,0c8h,010h,000h,0fah,0fch,0f0h,000h,0e0h	; 9ac0  8 ..............
	defb 0a0h,0f0h,002h,012h,026h,020h,012h,010h,008h,006h,000h,0fah,0f5h,0f2h,0f5h,00ch	; 9ad0  ....& ..........
	defb 002h,0fch,0f5h,0e5h,0dah,0d0h,09ah,000h,068h,040h,004h,000h,026h,040h,0f5h,010h	; 9ae0  ........h@..&@..
	defb 040h,020h,0d0h,0f0h,000h,0c0h,080h,0d0h,030h,0c0h,0a0h,0b0h,0c0h,080h,0d0h,0f0h	; 9af0  @ ......0.......
	defb 040h,010h,0c0h,0d4h,000h,0c0h,0e0h,080h,000h,000h,000h,070h,070h,000h,000h,080h	; 9b00  @..........pp...
	defb 080h,080h,000h,000h,000h,000h,070h,070h,070h,080h,07fh,080h,080h,0c0h,000h,020h	; 9b10  ......ppp......
	defb 034h,040h,034h,020h,000h,0c0h,080h,040h,070h,040h,018h,048h,050h,0e8h,0c8h,0e8h	; 9b20  4@4 ...@p@.HP...
	defb 000h,000h,0c8h,0d8h,0e0h,0c0h,096h,0c0h,018h,0c0h,0b0h,0b4h,0b0h,098h,088h,060h	; 9b30  ...............`
	defb 07fh,060h,018h,030h,050h,030h,038h,090h,088h,090h,09ch,0b0h,0c0h,0e0h,026h,070h	; 9b40  .`.0P08.......&p
	defb 07ch,070h,056h,040h,020h,010h,0fch,0e0h,0fch,010h,024h,040h,054h,072h,07fh,070h	; 9b50  |pV@ .....$@Tr.p
	defb 026h,0e0h,0c0h,0b0h,09ch,090h,088h,090h,0d0h,020h,00ch,0bch,0aah,0e6h,0dch,0bch	; 9b60  &........ ......
	defb 0e3h,040h,030h,0e0h,0d0h,010h,006h,0e4h,00ch,070h,050h,0e0h,0d0h,010h,000h,0d0h	; 9b70  .@0......pP.....
	defb 0f0h,040h,020h,0c4h,0c0h,0f0h,090h,080h,000h,060h,070h,05ch,050h,040h,042h,032h	; 9b80  .@ ......`p\P@B2
	defb 012h,0f6h,010h,000h,0c0h,0b4h,0ach,0bch,0d3h,0f0h,002h,000h,0f0h,0c3h,09ch,0bch	; 9b90  ................
	defb 0bch,09ch,098h,0a0h,0ach,0b4h,094h,080h,000h,070h,023h,0f2h,0e0h,0dch,0cch,0c4h	; 9ba0  .........p#.....
	defb 0c4h,0d0h,0d4h,0e0h,0f0h,0f4h,0feh,010h,01ah,026h,034h,030h,034h,034h,02ch,03ch	; 9bb0  .........&4044,<
	defb 022h,014h,0fch,0ech,0cch,0b0h,090h,080h,0c4h,0c0h,0c0h,006h,0e4h,030h,01ah,070h	; 9bc0  "............0.p
	defb 03ah,040h,040h,0fch,016h,0c0h,090h,0c4h,0c0h,0c0h,004h,0e8h,030h,018h,070h,03ch	; 9bd0  :@@.........0.p<
	defb 040h,040h,0feh,013h,0e0h,0a0h,090h,080h,0a0h,0c0h,0cch,0c0h,0bch,0c0h,0c4h,0e0h	; 9be0  @@..............
	defb 024h,0f0h,058h,04ch,04ah,03ch,050h,07fh,060h,040h,030h,040h,046h,040h,046h,03ch	; 9bf0  $.XLJ<P.`@0@F@F<
	defb 020h,0c6h,0f2h,0a4h,0b4h,0b6h,0a0h,000h,000h,000h,000h,000h,000h,000h,000h,040h	; 9c00   ..............@
	defb 07fh,07fh,07fh,040h,000h,000h,000h,0c0h,080h,080h,080h,080h,080h,0c0h,000h,000h	; 9c10  ...@............
	defb 000h,000h,000h,000h,000h,000h,000h,000h,07fh,07ah,078h,06ch,05ch,03ch,024h,000h	; 9c20  .........zxl\<$.
	defb 0e0h,0c6h,0a8h,092h,08ah,084h,080h,000h,07fh,07fh,07fh,07fh,07fh,07fh,07fh,000h	; 9c30  ................
	defb 080h,080h,080h,080h,080h,080h,080h,080h,080h,0e8h,018h,038h,066h,078h,07fh,080h	; 9c40  ...........8fx..
	defb 080h,080h,080h,080h,080h,080h,09ch,080h,0dch,080h,020h,0d0h,080h,07fh,080h,0d0h	; 9c50  .......... .....
	defb 020h,080h,0dch,080h,09ch,080h,088h,080h,07fh,050h,0f0h,0a2h,0a0h,0a6h,0d0h,0f4h	; 9c60   ........P......
	defb 022h,020h,044h,044h,010h,024h,022h,0e0h,0e2h,0fch,0dch,0e0h,00ch,014h,03ch,05ch	; 9c70  " DD.$".......<\
	defb 070h,060h,030h,0f0h,090h,0f0h,0a0h,0efh,05ch,00fh,05dh,02fh,05dh,04fh,05dh,06fh	; 9c80  p`0.....\.]/]O]o
	defb 05dh,08fh,05dh,0afh,05dh,0cfh,05dh,0efh,05dh,00fh,05eh,02fh,05eh,04fh,05eh,06fh	; 9c90  ].].].].].^/^O^o
	defb 05eh,08fh,05eh,0afh,05eh,0cfh,05eh,0efh,05eh,00fh,05fh,02fh,05fh,04fh,05fh,06fh	; 9ca0  ^.^.^.^.^._/_O_o
	defb 05fh,08fh,05fh,0afh,05fh,0cfh,05fh,0efh,05fh,00fh,060h,02fh,060h,04fh,060h,06fh	; 9cb0  _._._._._.`/`O`o
	defb 060h,08fh,060h,0afh,060h,0cfh,060h,0efh,060h,00fh,061h,02fh,061h,04fh,061h,06fh	; 9cc0  `.`.`.`.`.a/aOao
	defb 061h,08fh,061h,0afh,061h,0cfh,061h,0efh,061h,00fh,062h,02fh,062h,04fh,062h,06fh	; 9cd0  a.a.a.a.a.b/bObo
	defb 062h,08fh,062h,0afh,062h,0cfh,062h,0efh,062h,00fh,063h,02fh,063h,04fh,063h,07fh	; 9ce0  b.b.b.b.b.c/cOc.
	defb 07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,080h	; 9cf0  ................
	defb 080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,000h,07fh	; 9d00  ................
	defb 07fh,07fh,07fh,07fh,07fh,07fh,07fh,080h,080h,080h,080h,080h,080h,080h,080h,07fh	; 9d10  ................
	defb 07fh,07fh,07fh,07fh,07fh,07fh,07fh,080h,080h,080h,080h,080h,080h,080h,080h,000h	; 9d20  ................
	defb 0f8h,0f0h,0e8h,0e0h,0d8h,0d0h,0c8h,0c0h,0b8h,0b0h,0a8h,0a0h,098h,090h,088h,080h	; 9d30  ................
	defb 078h,070h,068h,060h,058h,050h,048h,040h,038h,030h,028h,020h,018h,010h,008h,000h	; 9d40  xph`XPH@80( ....
	defb 0f0h,0e0h,0d0h,0c0h,0b0h,0a0h,090h,080h,070h,060h,050h,040h,030h,020h,010h,000h	; 9d50  ........p`P@0 ..
	defb 0f0h,0e0h,0d0h,0c0h,0b0h,0a0h,090h,080h,070h,060h,050h,040h,030h,020h,010h,000h	; 9d60  ........p`P@0 ..
	defb 04eh,062h,06dh,075h,07ah,07dh,07eh,07fh,07eh,07dh,07ah,075h,06dh,062h,04eh,000h	; 9d70  Nbmuz}~.~}zumbN.
	defb 0b1h,09dh,092h,08ah,085h,082h,081h,080h,081h,082h,085h,08ah,092h,09dh,0b1h,000h	; 9d80  ................
	defb 019h,031h,047h,05ah,06ah,075h,07dh,07fh,07dh,075h,06ah,05ah,047h,031h,019h,000h	; 9d90  .1GZju}.}ujZG1..
	defb 0e7h,0cfh,0b9h,0a6h,096h,08bh,083h,080h,083h,08bh,096h,0a6h,0b9h,0cfh,0e7h,000h	; 9da0  ................
	defb 0f0h,0e0h,0d0h,0c0h,0b0h,0a0h,090h,080h,090h,0a0h,0b0h,0c0h,0d0h,0e0h,0f0h,000h	; 9db0  ................
	defb 010h,020h,030h,040h,050h,060h,070h,07fh,070h,060h,050h,040h,030h,020h,010h,000h	; 9dc0  . 0@P`p.p`P@0 ..
	defb 0e0h,0c0h,0a0h,080h,0a0h,0c0h,0e0h,000h,020h,040h,060h,07fh,060h,040h,020h,000h	; 9dd0  ........ @`.`@ .
	defb 0e0h,0c0h,0a0h,080h,0a0h,0c0h,0e0h,000h,020h,040h,060h,07fh,060h,040h,020h,000h	; 9de0  ........ @`.`@ .
	defb 019h,031h,047h,05ah,06ah,075h,07dh,07fh,07dh,075h,06ah,05ah,047h,031h,019h,000h	; 9df0  .1GZju}.}ujZG1..
	defb 0f0h,0e0h,0d0h,0c0h,0b0h,0a0h,090h,080h,090h,0a0h,0b0h,0c0h,0d0h,0e0h,0f0h,000h	; 9e00  ................
	defb 019h,031h,047h,05ah,06ah,075h,07dh,07fh,07dh,075h,06ah,05ah,047h,031h,019h,000h	; 9e10  .1GZju}.}ujZG1..
	defb 0e0h,0c0h,0a0h,080h,0a0h,0c0h,0e0h,000h,020h,040h,060h,07fh,060h,040h,020h,000h	; 9e20  ........ @`.`@ .
	defb 019h,031h,047h,05ah,06ah,075h,07dh,07fh,07dh,075h,06ah,05ah,047h,031h,019h,080h	; 9e30  .1GZju}.}ujZG1..
	defb 090h,0a0h,0b0h,0c0h,0d0h,0e0h,0f0h,000h,010h,020h,030h,040h,050h,060h,070h,000h	; 9e40  ......... 0@P`p.
	defb 019h,031h,047h,05ah,06ah,075h,07dh,07fh,07dh,075h,06ah,05ah,047h,031h,019h,080h	; 9e50  .1GZju}.}ujZG1..
	defb 0a0h,0c0h,0e0h,000h,020h,040h,060h,080h,0a0h,0c0h,0e0h,000h,020h,040h,060h,001h	; 9e60  .... @`..... @`.
	defb 02ah,040h,050h,05ch,068h,070h,078h,07fh,078h,070h,068h,05ch,050h,040h,02ah,0ffh	; 9e70  *@P\hpx.xph\P@*.
	defb 0d6h,0c0h,0b0h,0a4h,098h,090h,088h,081h,088h,090h,098h,0a4h,0b0h,0c0h,0d6h,000h	; 9e80  ................
	defb 040h,07fh,040h,001h,0c0h,081h,0c0h,001h,040h,07fh,040h,001h,0c0h,001h,040h,001h	; 9e90  @.@.....@.@...@.
	defb 0e0h,001h,020h,001h,0f0h,001h,010h,001h,0ffh,0ffh,0ffh,0ffh,040h,040h,040h,078h	; 9ea0  .. .........@@@x
	defb 070h,068h,060h,058h,050h,048h,040h,038h,030h,028h,020h,018h,010h,008h,000h,078h	; 9eb0  ph`XPH@80( ....x
	defb 070h,068h,060h,058h,050h,048h,040h,038h,030h,028h,020h,018h,010h,008h,000h,080h	; 9ec0  ph`XPH@80( .....
	defb 080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,000h	; 9ed0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9ee0  ................
	defb 040h,07fh,040h,001h,010h,020h,02dh,037h,044h,04eh,059h,063h,06ch,073h,078h,07ch	; 9ef0  @.@.. -7DNYclsx|
	defb 07fh,07ch,078h,073h,06ch,059h,04eh,044h,037h,02dh,020h,010h,003h,002h,001h,000h	; 9f00  .|xslYND7- .....
	defb 040h,07fh,040h,010h,001h,0eah,0d6h,0c3h,0b9h,0afh,0a4h,09ch,095h,08fh,08ah,086h	; 9f10  @.@.............
	defb 083h,081h,083h,086h,08ah,08fh,095h,09ch,0a4h,0afh,0b9h,0c3h,0d6h,0eah,0ffh,000h	; 9f20  ................
	defb 040h,07fh,040h,000h,0c0h,0ffh,0c0h,005h,0ebh,0d6h,0c3h,0b9h,0afh,0a4h,09ch,095h	; 9f30  @.@.............
	defb 08fh,089h,084h,081h,084h,089h,08fh,095h,09ch,0a4h,0afh,0b9h,0c3h,0d6h,0eah,000h	; 9f40  ................
	defb 0f0h,0e0h,0d0h,0c0h,0b0h,0a0h,090h,080h,080h,080h,080h,080h,080h,080h,080h,080h	; 9f50  ................
	defb 080h,080h,080h,080h,080h,080h,080h,07fh,070h,060h,050h,040h,030h,020h,010h,000h	; 9f60  ........p`P@0 ..
	defb 030h,050h,060h,070h,060h,050h,030h,000h,0d0h,0b0h,0a0h,090h,0a0h,0b0h,0d0h,000h	; 9f70  0P`p`P0.........
	defb 040h,060h,070h,060h,040h,000h,0c0h,0a0h,090h,0a0h,0c0h,000h,070h,000h,090h,030h	; 9f80  @`p`@.......p..0
	defb 050h,050h,030h,000h,000h,010h,040h,060h,070h,060h,030h,0f0h,0e0h,0e0h,000h,020h	; 9f90  PP0...@`p`0....
	defb 020h,010h,0c0h,0a0h,090h,0a0h,0c0h,000h,000h,0d0h,0b0h,0b0h,0d0h,000h,000h,0a0h	; 9fa0   ...............
	defb 090h,090h,0a0h,0a0h,0b0h,0b0h,0b0h,0c0h,0c0h,0d0h,0d0h,0e0h,0e0h,0f0h,0f0h,000h	; 9fb0  ................
	defb 000h,010h,010h,020h,020h,030h,030h,040h,040h,050h,050h,060h,060h,060h,050h,000h	; 9fc0  ...  00@@PP```P.
	defb 07fh,000h,080h,0a0h,0c0h,0d8h,0f0h,008h,020h,030h,040h,050h,060h,070h,078h,07ch	; 9fd0  ........ 0@P`px|
	defb 07fh,07ch,078h,070h,060h,050h,040h,030h,020h,008h,0f0h,0d8h,0c0h,0a0h,080h,07fh	; 9fe0  .|xp`P@0 .......
	defb 080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh	; 9ff0  ................
	defb 080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh	; a000  ................
	defb 080h,07fh,080h,07fh,080h,07fh,080h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a010  ................
	defb 000h,000h,000h,000h,000h,000h,000h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,000h	; a020  ................
	defb 000h,000h,000h,000h,000h,000h,000h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,000h	; a030  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a040  ................
	defb 000h,000h,000h,000h,000h,000h,000h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh	; a050  ................
	defb 080h,07fh,080h,07fh,080h,07fh,080h,000h,000h,000h,000h,000h,000h,000h,000h,080h	; a060  ................
	defb 08eh,0a0h,0c0h,0e0h,000h,020h,03fh,03eh,03ch,03ah,037h,031h,029h,020h,01ch,010h	; a070  ..... ?><:71) ..
	defb 000h,0e6h,0c0h,0d0h,000h,020h,03fh,010h,0e0h,080h,0c0h,000h,020h,000h,090h,000h	; a080  ..... ?..... ...
	defb 070h,050h,020h,050h,070h,030h,000h,050h,07fh,060h,010h,030h,040h,000h,0b0h,010h	; a090  pP Pp0.P.`.0@...
	defb 060h,000h,0e0h,0f0h,000h,0b0h,090h,0c0h,010h,0e0h,0a0h,0c0h,0f0h,0c0h,0a0h,080h	; a0a0  `...............
	defb 088h,090h,098h,0a0h,0b0h,0b0h,0b8h,0c0h,0c8h,0d0h,0d8h,0e0h,0e8h,0f0h,0f8h,000h	; a0b0  ................
	defb 008h,010h,018h,020h,028h,030h,038h,040h,048h,050h,058h,060h,068h,070h,078h,000h	; a0c0  ... (08@HPX`hpx.
	defb 020h,030h,040h,050h,060h,068h,070h,078h,070h,068h,060h,050h,040h,030h,020h,000h	; a0d0   0@P`hpxph`P@0 .
	defb 0e0h,0d0h,0c0h,0b0h,0a0h,098h,090h,088h,090h,098h,0a0h,0b0h,0c0h,0d0h,0e0h,000h	; a0e0  ................
	defb 000h,000h,000h,000h,078h,078h,000h,000h,080h,080h,080h,000h,000h,000h,000h,078h	; a0f0  ....xx.........x
	defb 078h,078h,000h,080h,080h,000h,000h,000h,000h,078h,078h,000h,000h,080h,080h,078h	; a100  xx.......xx....x
	defb 078h,078h,078h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h	; a110  xxx.............
	defb 080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,078h	; a120  ...............x
	defb 078h,078h,078h,078h,078h,078h,078h,080h,080h,080h,080h,080h,080h,080h,080h,080h	; a130  xxxxxxx.........
	defb 080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h	; a140  ................
	defb 0b0h,0c0h,010h,01ah,02ah,02ch,01ah,000h,0e0h,0d0h,0e0h,022h,053h,070h,075h,070h	; a150  ....*,....."Spup
	defb 031h,0eah,080h,088h,08ah,08ch,08eh,000h,07fh,075h,073h,062h,000h,0c0h,090h,000h	; a160  1........usb....
	defb 020h,030h,040h,050h,058h,060h,068h,070h,068h,060h,058h,050h,040h,030h,020h,000h	; a170   0@PX`hph`XP@0 .
	defb 0e0h,0d0h,0c0h,0b0h,0a0h,098h,090h,088h,090h,098h,0a0h,0b0h,0c0h,0d0h,0e0h,000h	; a180  ................
	defb 000h,000h,000h,000h,070h,070h,000h,000h,080h,080h,080h,000h,000h,000h,000h,070h	; a190  ....pp.........p
	defb 070h,070h,000h,080h,080h,000h,000h,000h,000h,070h,070h,000h,000h,080h,080h,000h	; a1a0  pp.......pp.....
	defb 000h,000h,080h,000h,070h,070h,070h,000h,000h,000h,080h,000h,000h,000h,080h,080h	; a1b0  ....ppp.........
	defb 080h,080h,000h,080h,000h,000h,000h,000h,080h,080h,080h,000h,080h,080h,080h,000h	; a1c0  ................
	defb 030h,0f0h,030h,040h,050h,060h,060h,070h,079h,070h,078h,040h,000h,000h,00eh,070h	; a1d0  0.0@P``pypx@...p
	defb 083h,060h,050h,000h,000h,000h,026h,074h,082h,084h,065h,064h,0e4h,093h,084h,070h	; a1e0  .`P...&t..ed...p
	defb 070h,070h,070h,070h,070h,070h,070h,080h,080h,080h,080h,080h,080h,080h,080h,070h	; a1f0  ppppppp........p
	defb 070h,070h,080h,080h,080h,070h,070h,070h,070h,080h,080h,080h,080h,080h,080h,0a0h	; a200  pp...pppp.......
	defb 090h,090h,090h,0a0h,0a0h,0b0h,0b0h,0c0h,0c0h,0d0h,0d0h,0e0h,0e0h,0f0h,0f0h,000h	; a210  ................
	defb 000h,010h,010h,020h,020h,030h,030h,040h,040h,050h,050h,060h,060h,060h,050h,070h	; a220  ...  00@@PP```Pp
	defb 070h,060h,080h,090h,090h,080h,080h,040h,040h,030h,080h,090h,090h,080h,080h,020h	; a230  p`.....@@0.....
	defb 020h,010h,080h,090h,090h,080h,080h,000h,000h,0f0h,080h,090h,090h,080h,080h,000h	; a240   ...............
	defb 0f8h,0f0h,0e8h,0e0h,0d8h,0d0h,0c8h,0c0h,0b8h,0b0h,0a8h,0a0h,098h,090h,088h,080h	; a250  ................
	defb 088h,090h,098h,0a0h,0a8h,0b0h,0b8h,0c0h,0c8h,0d0h,0d8h,0e0h,0e8h,0f0h,0f8h,078h	; a260  ...............x
	defb 070h,068h,060h,058h,050h,040h,040h,038h,030h,028h,020h,018h,010h,008h,000h,000h	; a270  ph`XP@@80( .....
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0f8h	; a280  ................
	defb 0f0h,0e8h,0e0h,0d8h,0d0h,0c8h,0c0h,0b8h,0b0h,0a8h,0a0h,098h,090h,088h,080h,078h	; a290  ...............x
	defb 070h,068h,060h,058h,050h,048h,040h,038h,030h,028h,020h,018h,010h,008h,000h,000h	; a2a0  ph`XPH@80( .....
	defb 005h,00ah,010h,015h,01ah,020h,025h,030h,035h,03ah,040h,045h,04ah,050h,055h,060h	; a2b0  ..... %05:@EJPU`
	defb 065h,06ah,065h,06ah,070h,075h,07ah,07fh,070h,060h,050h,040h,030h,020h,010h,080h	; a2c0  ejejpuz.p`P@0 ..
	defb 080h,080h,080h,080h,080h,080h,080h,000h,000h,000h,000h,000h,000h,000h,000h,080h	; a2d0  ................
	defb 080h,080h,080h,080h,080h,080h,080h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a2e0  ................
	defb 00ah,015h,020h,02ah,035h,040h,04ah,055h,060h,06ah,075h,07fh,060h,040h,020h,000h	; a2f0  .. *5@JU`ju.`@ .
	defb 0e0h,0c0h,0a0h,080h,08ah,095h,0a0h,0aah,0b5h,0c0h,0cah,0d5h,0e0h,0eah,0f5h,080h	; a300  ................
	defb 080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,07fh	; a310  ................
	defb 07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh	; a320  ................
	defb 07fh,07fh,07fh,07fh,07fh,07fh,07fh,080h,080h,080h,080h,080h,080h,080h,080h,07fh	; a330  ................
	defb 07fh,07fh,07fh,07fh,07fh,07fh,07fh,080h,080h,080h,080h,080h,080h,080h,080h,000h	; a340  ................
	defb 07fh,000h,080h,0a0h,0c0h,0d8h,0f0h,008h,020h,030h,040h,050h,060h,070h,078h,07ch	; a350  ........ 0@P`px|
	defb 07fh,07ch,078h,070h,060h,050h,040h,030h,020h,008h,0f0h,0d8h,0c0h,0a0h,080h,097h	; a360  .|xp`P@0 .......
	defb 063h,0c1h,063h,0d6h,063h,0ddh,063h,0e7h,063h,0f2h,063h,0f6h,063h,0ffh,063h,08dh	; a370  c.c.c.c.c.c.c.c.
	defb 064h,047h,065h,059h,065h,0cbh,063h,0a6h,065h,0a6h,065h,06dh,065h,080h,065h,095h	; a380  dGeYe.c.e.eme.e.
	defb 065h,0a6h,065h,0a6h,065h,0a6h,065h,021h,080h,08ah,0a0h,091h,0c0h,08dh,0d0h,08fh	; a390  e.e.e.e!........
	defb 023h,000h,000h,021h,0e0h,071h,0d0h,072h,0d0h,074h,0c0h,077h,0d0h,07bh,0b0h,080h	; a3a0  #..!.q.r.t.w.{..
	defb 0c0h,086h,0a0h,08ch,0b0h,093h,090h,09ah,0a0h,0a2h,080h,0ach,090h,0b7h,070h,0c3h	; a3b0  ..............p.
	defb 0ffh,021h,0f2h,0e8h,0d2h,051h,022h,015h,0b2h,0d6h,0ffh,021h,015h,0f1h,055h,022h	; a3c0  .!...Q"....!..U"
	defb 000h,000h,019h,0f1h,088h,0ffh,023h,0b0h,040h,000h,000h,0feh,00ch,021h,0b0h,058h	; a3d0  ......#.@....!.X
	defb 022h,000h,000h,021h,0a0h,064h,0ffh,024h,0b1h,01dh,0b0h,0d5h,0b0h,0a9h,0b0h,08eh	; a3e0  "..!.d.$........
	defb 0feh,002h,021h,0c0h,050h,0ffh,023h,0c0h,087h,0b0h,078h,0c0h,06dh,0feh,003h,0d8h	; a3f0  ..!.P.#...x.m...
	defb 0fbh,0e0h,061h,060h,060h,041h,041h,011h,011h,0e1h,093h,0b0h,0e0h,010h,0e1h,0b0h	; a400  ..a``AA.........
	defb 090h,061h,091h,065h,0c1h,0e2h,01dh,0e3h,091h,0e2h,04fh,01dh,0e3h,091h,0e2h,06fh	; a410  .a.e......O....o
	defb 0e1h,011h,010h,0e2h,0b0h,0e1h,011h,041h,013h,0e2h,093h,0b0h,0e1h,010h,0e2h,0b0h	; a420  .......A........
	defb 090h,061h,091h,0e1h,012h,0e2h,0b0h,0e1h,013h,0c1h,090h,060h,040h,011h,041h,061h	; a430  .a.........`@.Aa
	defb 010h,0e2h,0b0h,0e1h,010h,0e2h,091h,0c0h,0e1h,090h,060h,040h,011h,0e2h,0b0h,0e1h	; a440  ..........`@....
	defb 010h,065h,0c1h,0b2h,0e0h,010h,0e1h,0b0h,090h,060h,090h,060h,090h,060h,040h,021h	; a450  .e.......`.`.`@!
	defb 061h,041h,0e2h,0b0h,0e1h,010h,040h,060h,090h,0b0h,0e0h,012h,0e1h,0b0h,0e0h,013h	; a460  aA....@`........
	defb 0e1h,0b0h,0e0h,010h,0e1h,0b0h,090h,060h,090h,060h,040h,020h,040h,020h,0e2h,090h	; a470  .......`.`@ @ ..
	defb 0e1h,021h,061h,041h,0e2h,0b0h,0e1h,010h,040h,010h,041h,067h,0ffh,0d8h,0fbh,0e0h	; a480  .!aA....@.Ag....
	defb 011h,010h,010h,0e1h,0b1h,0b1h,081h,081h,043h,060h,080h,060h,040h,011h,041h,015h	; a490  ........C`.`@.A.
	defb 0c1h,0e3h,061h,060h,060h,0b1h,0e2h,011h,0e3h,061h,060h,060h,0b1h,0e2h,011h,0e3h	; a4a0  ..a``....a``....
	defb 061h,060h,060h,0b1h,0e2h,011h,0e3h,061h,060h,060h,0b1h,0e2h,011h,0e3h,061h,060h	; a4b0  a``....a``....a`
	defb 060h,0b1h,0e2h,011h,0e3h,061h,060h,060h,0b1h,0e2h,011h,0e3h,061h,060h,060h,0b1h	; a4c0  `....a``....a``.
	defb 0e2h,011h,0e3h,061h,060h,060h,0b1h,0e2h,011h,0e3h,061h,0e2h,061h,011h,061h,0e3h	; a4d0  ...a``....a.a.a.
	defb 061h,0e2h,061h,011h,061h,0e3h,061h,0e2h,061h,011h,061h,0e3h,061h,0e2h,061h,011h	; a4e0  a.a.a.a.a.a.a.a.
	defb 061h,0e3h,091h,0e2h,091h,041h,091h,0e3h,091h,0e2h,091h,041h,091h,0e3h,061h,0e2h	; a4f0  a....A.....A..a.
	defb 061h,011h,061h,0e3h,061h,0e2h,010h,0e3h,0b0h,0e2h,011h,061h,0e4h,0b1h,0e3h,0b1h	; a500  a.a.a......a....
	defb 061h,0b1h,021h,0e2h,021h,0e3h,091h,0e2h,0b1h,0e3h,041h,0e2h,041h,0e3h,0b1h,0e2h	; a510  a.!.!.....A.A...
	defb 041h,0e4h,091h,0e3h,091h,041h,091h,0e4h,0b1h,0e3h,0b1h,061h,0b1h,021h,0e2h,021h	; a520  A....A.....a.!.!
	defb 0e3h,091h,0e2h,021h,0e3h,041h,0e2h,041h,0e3h,0b1h,0e2h,041h,0e3h,061h,0e2h,010h	; a530  ...!.A.A...A.a..
	defb 0e3h,0b0h,0e2h,011h,061h,0feh,0ffh,0d7h,0fch,0e1h,061h,060h,060h,081h,061h,0a1h	; a540  ....a.....a``.a.
	defb 080h,060h,033h,010h,030h,060h,080h,0a4h,0ffh,0d7h,0fch,0e1h,011h,010h,010h,031h	; a550  .`3.0`.........1
	defb 011h,061h,030h,010h,0e2h,0a3h,080h,0a0h,0e1h,010h,030h,064h,0ffh,0d8h,0fbh,0e1h	; a560  .a0.......0d....
	defb 061h,040h,060h,0d9h,011h,0e2h,0b0h,0e1h,010h,041h,0dah,010h,0dbh,040h,065h,0ffh	; a570  a@`......A...@e.
	defb 0d8h,0fch,0e1h,011h,0e2h,0b0h,0e1h,010h,0d9h,0e2h,081h,060h,080h,0b1h,0dah,080h	; a580  ...........`....
	defb 0dbh,0b0h,0e1h,015h,0ffh,0d8h,0fch,0e3h,091h,060h,090h,0d9h,041h,010h,040h,060h	; a590  .........`..A.@`
	defb 040h,0dah,060h,0dbh,080h,095h,0ffh,0feh,001h,0eeh,001h,0f2h,015h,0f1h,042h,0f8h	; a5a0  @.`...........B.
	defb 00bh,0e9h,008h,0eah,005h,0ebh,001h,010h,0d1h,062h,060h,060h,041h,041h,011h,011h	; a5b0  .........b``AA..
	defb 0d2h,093h,0b0h,0d1h,010h,0d2h,0b0h,090h,061h,091h,060h,0f8h,005h,0e9h,002h,0ebh	; a5c0  ........a.`.....
	defb 001h,010h,0eah,008h,070h,060h,050h,040h,0eah,009h,030h,020h,010h,000h,0eah,00ah	; a5d0  ....p`P@..0 ....
	defb 0d3h,0b0h,0a0h,090h,080h,070h,060h,050h,040h,030h,020h,010h,000h,0d4h,0b0h,0a0h	; a5e0  .....p`P@0 .....
	defb 090h,080h,0f8h,023h,0e9h,008h,0ech,0eah,006h,0d2h,010h,01fh,0d3h,091h,0d2h,04fh	; a5f0  ...#...........O
	defb 0d2h,01dh,0d3h,091h,0d2h,06ah,0eah,004h,061h,0feh,001h,0f8h,00dh,0f2h,018h,0f1h	; a600  .....j..a.......
	defb 041h,0e9h,008h,0eah,008h,0ddh,027h,032h,0d6h,003h,001h,0dbh,001h,0d2h,061h,060h	; a610  A.....'2......a`
	defb 060h,0d1h,011h,0d2h,091h,0fbh,004h,01dh,066h,0d2h,091h,090h,090h,0d1h,041h,011h	; a620  `.......f.....A.
	defb 0fbh,002h,029h,066h,0d2h,061h,060h,060h,0d1h,041h,011h,0d2h,061h,0d1h,010h,0d2h	; a630  ..)f.a``.A..a...
	defb 0b0h,0d1h,011h,061h,0d3h,0b2h,0b2h,0b1h,062h,062h,061h,042h,042h,041h,0d3h,092h	; a640  ...a....bbaBBA..
	defb 092h,091h,0d2h,0b1h,0b0h,0b0h,0d1h,061h,021h,021h,020h,020h,091h,061h,0d2h,041h	; a650  .......a!!  .a.A
	defb 040h,040h,080h,040h,081h,097h,0fdh,0a7h,065h,0feh,001h,0f8h,028h,0e9h,008h,0eah	; a660  @@.@....e...(...
	defb 009h,0dbh,003h,0ebh,001h,080h,0d6h,007h,002h,0d3h,061h,060h,060h,041h,041h,011h	; a670  ..........a``AA.
	defb 011h,0d4h,093h,0b0h,0d3h,010h,0d4h,0b0h,090h,061h,091h,065h,0ech,0eah,001h,061h	; a680  .........a.e...a
	defb 0eah,00ah,0d6h,002h,002h,0dbh,002h,0ebh,031h,080h,0d5h,061h,060h,060h,0b1h,0d4h	; a690  ........1..a``..
	defb 011h,0fbh,008h,092h,066h,0feh,001h,0f8h,028h,0e9h,008h,0eah,009h,0dbh,002h,0ebh	; a6a0  ....f...(.......
	defb 021h,080h,0d6h,002h,002h,0d5h,062h,062h,090h,0d4h,011h,0d5h,061h,060h,091h,0d4h	; a6b0  !.....bb....a`..
	defb 011h,0fbh,002h,0b5h,066h,0d5h,092h,092h,0d4h,010h,041h,0d5h,091h,090h,0d4h,011h	; a6c0  ....f.....A.....
	defb 041h,0d5h,062h,062h,0d4h,010h,060h,0d5h,061h,0d4h,010h,0d5h,0b0h,0d4h,011h,061h	; a6d0  A.bb..`.a......a
	defb 0feh,001h,0f8h,028h,0e9h,008h,0eah,00ah,0dbh,002h,0ebh,021h,080h,0d6h,002h,002h	; a6e0  ...(.......!....
	defb 0d5h,0b1h,0b0h,0b0h,0d4h,061h,0d5h,0b1h,0d4h,021h,020h,020h,091h,021h,0d4h,041h	; a6f0  .....a...!  .!.A
	defb 040h,040h,0d4h,041h,0b0h,0d4h,040h,0d5h,091h,090h,0d4h,040h,091h,041h,0d5h,0b2h	; a700  @@.A..@....@.A..
	defb 0b2h,0d4h,060h,0b1h,021h,020h,091h,021h,0d4h,042h,042h,0b0h,0d3h,040h,0d4h,061h	; a710  ..`.! .!.BB..@.a
	defb 0d3h,010h,0d4h,0b0h,0d3h,011h,061h,0fdh,069h,066h,0feh,001h,0f8h,002h,0e9h,008h	; a720  ......a.if......
	defb 0eah,00ah,0dbh,004h,0d6h,001h,001h,0ebh,021h,080h,0d0h,061h,060h,060h,041h,041h	; a730  ........!..a``AA
	defb 011h,011h,0d1h,093h,0b0h,0d0h,010h,0d1h,0b0h,090h,061h,091h,0f8h,002h,0d1h,065h	; a740  ..........a....e
	defb 0ech,0eah,002h,061h,0eah,00ah,0dch,0f8h,023h,0edh,009h,0ebh,084h,030h,0d6h,005h	; a750  ...a....#....0..
	defb 004h,0d2h,01dh,0d3h,091h,0d2h,04dh,0ech,0d8h,0eah,004h,041h,0edh,009h,0ebh,084h	; a760  ......M....A....
	defb 030h,0d6h,005h,004h,0eah,00ah,0d2h,01dh,0d3h,091h,0d2h,06dh,0ech,0d8h,0eah,004h	; a770  0..........m....
	defb 061h,0feh,001h,0f8h,00bh,0f2h,018h,0f1h,042h,0e9h,008h,0eah,00ah,0dbh,003h,0d6h	; a780  a.......B.......
	defb 002h,002h,0ebh,021h,080h,0d1h,011h,010h,0d2h,0b0h,0d1h,011h,041h,013h,0d2h,093h	; a790  ...!........A...
	defb 0d2h,0b0h,0d1h,010h,0d2h,0b0h,090h,061h,091h,0d1h,012h,0d2h,0b0h,0d1h,013h,0d8h	; a7a0  .......a........
	defb 0ech,0eah,001h,011h,0ebh,021h,080h,0d6h,002h,001h,0eah,00ah,090h,060h,040h,011h	; a7b0  .....!.......`@.
	defb 041h,061h,010h,0d2h,0b0h,0d1h,010h,0d2h,092h,0d1h,090h,060h,040h,011h,0d2h,0b0h	; a7c0  Aa.........`@...
	defb 0d1h,010h,0f1h,053h,065h,0ech,0eah,001h,061h,0feh,001h,0f8h,00bh,0f2h,018h,0f1h	; a7d0  ...Se...a.......
	defb 042h,0e9h,008h,0eah,00ah,0dbh,003h,0d6h,001h,002h,0ebh,021h,080h,0d1h,0b2h,0d0h	; a7e0  B..........!....
	defb 010h,0d1h,0b0h,090h,060h,090h,060h,090h,060h,040h,021h,061h,041h,0d2h,0b0h,0d1h	; a7f0  ....`.`.`@!aA...
	defb 010h,040h,060h,090h,0b0h,0d0h,012h,0d1h,0b0h,0d0h,012h,0ech,0d8h,0eah,002h,010h	; a800  .@`.............
	defb 0d6h,001h,002h,0eah,00ah,0ebh,021h,080h,0d1h,0b0h,0d0h,010h,0d6h,002h,002h,0d1h	; a810  ......!.........
	defb 0b0h,090h,060h,090h,060h,040h,020h,040h,020h,0d2h,090h,0d1h,021h,061h,041h,0d2h	; a820  ..`.`@ @ ...!aA.
	defb 0b0h,0d1h,010h,040h,010h,041h,064h,0ech,0d8h,0eah,002h,062h,0fdh,02ah,067h,0feh	; a830  ...@.Ad....b.*g.
	defb 001h,0f8h,00bh,0e9h,008h,0eah,00ah,0dbh,004h,0d6h,003h,001h,0ebh,021h,080h,0d1h	; a840  .............!..
	defb 011h,010h,010h,0d2h,0b1h,0b1h,091h,091h,043h,060h,090h,060h,040h,011h,041h,015h	; a850  ........C`.`@.A.
	defb 0ech,0eah,002h,011h,0dch,0f8h,05ch,0eah,00ah,0edh,009h,0ebh,084h,030h,0d6h,005h	; a860  ......\......0..
	defb 003h,0d3h,09dh,061h,0d2h,01dh,0ech,0d8h,0eah,004h,011h,0fbh,002h,067h,068h,0feh	; a870  ...a.........gh.
	defb 001h,0f8h,00bh,0f2h,018h,0f1h,042h,0e9h,008h,0eah,00ah,0dbh,003h,0d6h,002h,002h	; a880  ......B.........
	defb 0ebh,021h,080h,0d2h,061h,060h,060h,061h,0d1h,011h,0d2h,063h,063h,0d2h,060h,060h	; a890  .!..a``a...cc.``
	defb 060h,060h,011h,061h,062h,060h,063h,0d8h,0ech,0eah,001h,061h,0d6h,002h,001h,0eah	; a8a0  ``.ab`c....a....
	defb 00ah,0ebh,021h,080h,0d1h,040h,010h,010h,0d2h,091h,0d1h,011h,011h,0d2h,090h,040h	; a8b0  ..!..@.........@
	defb 040h,042h,0d1h,010h,010h,010h,0d2h,091h,040h,090h,0d1h,015h,0ech,0eah,001h,011h	; a8c0  @B......@.......
	defb 0feh,001h,0f8h,00bh,0f2h,018h,0f1h,042h,0e9h,008h,0eah,00ah,0dbh,003h,0d6h,002h	; a8d0  .......B........
	defb 002h,0ebh,021h,080h,0d1h,062h,060h,060h,060h,020h,060h,020h,060h,020h,0d2h,0b0h	; a8e0  ..!..b``` ` ` ..
	defb 091h,0d1h,021h,0d2h,0b1h,040h,040h,0d1h,010h,020h,060h,080h,042h,040h,042h,0d8h	; a8f0  ..!..@@.. `.B@B.
	defb 0ech,0eah,002h,040h,0d6h,002h,002h,0ebh,021h,080h,0eah,00ah,060h,060h,060h,060h	; a900  ...@....!...````
	defb 020h,020h,020h,0d2h,0b0h,0b0h,0b0h,0b0h,020h,091h,091h,0b1h,080h,080h,0d1h,010h	; a910     ..... .......
	defb 0d2h,080h,0d1h,011h,014h,0ech,0d8h,0eah,002h,012h,0fdh,03fh,068h,0feh,001h,0f8h	; a920  ...........?h...
	defb 00bh,0e9h,008h,0eah,00ah,0dbh,002h,0d6h,003h,001h,0ebh,021h,080h,0d1h,061h,060h	; a930  ...........!..a`
	defb 060h,041h,041h,011h,011h,0d2h,093h,0b0h,0d1h,010h,0d2h,0b0h,090h,061h,091h,0f8h	; a940  `AA..........a..
	defb 05ch,0d1h,0c1h,0f8h,005h,0ebh,001h,010h,0e9h,002h,0d2h,071h,060h,050h,040h,030h	; a950  \..........q`P@0
	defb 020h,010h,0eah,006h,000h,0d3h,0b0h,0a0h,090h,080h,0eah,007h,070h,060h,050h,040h	; a960   ...........p`P@
	defb 030h,020h,010h,000h,0d4h,0b0h,0a0h,090h,0e9h,008h,0f8h,009h,0ebh,084h,030h,0d6h	; a970  0 ............0.
	defb 005h,004h,0eah,00ah,0edh,009h,0d3h,06dh,011h,09dh,0ech,0d8h,0eah,004h,091h,0fbh	; a980  .......m........
	defb 002h,07ch,069h,0d8h,0feh,001h,0eeh,002h,0f8h,015h,0f2h,018h,0f1h,042h,0e9h,008h	; a990  .|i..........B..
	defb 0eah,009h,0dbh,003h,0ebh,021h,080h,0d1h,011h,010h,0d2h,0b0h,0d1h,011h,041h,013h	; a9a0  .....!........A.
	defb 0d2h,093h,0d2h,0b0h,0d1h,010h,0d2h,0b0h,090h,061h,091h,0d1h,012h,0d2h,0b0h,0d1h	; a9b0  .........a......
	defb 013h,0ech,0eah,001h,011h,0ebh,021h,080h,0eah,00ah,090h,060h,040h,011h,041h,061h	; a9c0  ......!....`@.Aa
	defb 010h,0d2h,0b0h,0d1h,010h,0d2h,092h,0d1h,090h,060h,040h,011h,0d2h,0b0h,0d1h,010h	; a9d0  .........`@.....
	defb 0f1h,053h,065h,0ech,0eah,001h,061h,0feh,001h,0eeh,001h,0f8h,015h,0f2h,018h,0f1h	; a9e0  .Se...a.........
	defb 042h,0e9h,008h,0eah,009h,0dbh,003h,0ebh,021h,080h,0d1h,0b2h,0d0h,010h,0d1h,0b0h	; a9f0  B.......!.......
	defb 090h,060h,090h,060h,090h,060h,040h,021h,061h,041h,0d2h,0b0h,0d1h,010h,040h,060h	; aa00  .`.`.`@!aA....@`
	defb 090h,0b0h,0d0h,012h,0d1h,0b0h,0d0h,012h,0ech,0eah,002h,010h,0eah,009h,0ebh,021h	; aa10  ...............!
	defb 080h,0d1h,0b0h,0d0h,010h,0d1h,0b0h,090h,060h,090h,060h,040h,020h,040h,020h,0d2h	; aa20  ........`.`@ @ .
	defb 090h,0d1h,021h,061h,0eeh,002h,041h,0d2h,0b0h,0d1h,010h,040h,010h,041h,064h,0ech	; aa30  ..!a..A....@.Ad.
	defb 0d8h,0eah,002h,062h,0fdh,02dh,069h,0feh,001h,0f8h,00bh,0d6h,004h,003h,0e9h,007h	; aa40  ...b.-i.........
	defb 0dbh,004h,0ebh,021h,080h,0eah,00bh,0d2h,061h,060h,060h,081h,061h,0a1h,080h,060h	; aa50  ...!....a``.a..`
	defb 033h,010h,030h,060h,080h,0a3h,0ech,0eah,001h,0a1h,0ffh,0feh,001h,0f8h,023h,0d6h	; aa60  3.0`..........#.
	defb 004h,003h,0e9h,007h,0dbh,004h,0ebh,021h,080h,0eah,00ch,0d3h,061h,060h,060h,081h	; aa70  .......!....a``.
	defb 061h,0a1h,080h,060h,033h,010h,030h,060h,080h,0a3h,0ech,0eah,001h,0a1h,0ffh,0feh	; aa80  a..`3.0`........
	defb 001h,0f8h,002h,0d6h,002h,001h,0e9h,007h,0dbh,002h,0ebh,001h,080h,0eah,00ah,0d1h	; aa90  ................
	defb 061h,060h,060h,081h,061h,0a1h,080h,060h,033h,010h,030h,060h,080h,0a3h,0ech,0eah	; aaa0  a``.a..`3.0`....
	defb 001h,0a1h,0ffh,0feh,001h,0f8h,002h,0f2h,017h,0f1h,052h,0d6h,003h,001h,0e9h,007h	; aab0  ..........R.....
	defb 0dbh,002h,0ebh,001h,080h,0eah,00ah,0d1h,011h,010h,010h,031h,011h,061h,030h,010h	; aac0  ...........1.a0.
	defb 0d2h,0a3h,080h,0a0h,0d1h,010h,030h,063h,0ech,0eah,001h,061h,0ffh,0feh,001h,0f8h	; aad0  ......0c...a....
	defb 002h,0f2h,017h,0f1h,051h,0d6h,003h,001h,0e9h,007h,0dbh,002h,0ebh,001h,080h,0eah	; aae0  ....Q...........
	defb 00ah,0d2h,0a1h,0a0h,0a0h,0a1h,0a1h,0eah,006h,0d8h,0f8h,002h,0eeh,001h,0ebh,001h	; aaf0  ................
	defb 010h,0d1h,0a2h,080h,060h,033h,010h,030h,060h,080h,0a2h,0ech,0eah,001h,0a1h,0ffh	; ab00  ....`3.0`.......
	defb 0feh,001h,0f8h,023h,0e9h,008h,0dbh,004h,0eah,00ch,0ebh,002h,080h,0d4h,091h,060h	; ab10  ...#...........`
	defb 090h,0e9h,009h,041h,010h,040h,060h,040h,0e9h,00ah,060h,0e9h,00bh,080h,094h,0ech	; ab20  ...A.@`@..`.....
	defb 0eah,001h,091h,0ffh,0feh,001h,0f8h,017h,0f2h,020h,0f1h,052h,0dbh,005h,0d6h,001h	; ab30  ......... .R....
	defb 002h,0e9h,008h,0eah,00ah,0ebh,001h,050h,0d1h,061h,040h,060h,0e9h,009h,011h,0d2h	; ab40  .......P.a@`....
	defb 0b0h,0d1h,010h,041h,0e9h,00ah,010h,0e9h,00bh,040h,064h,0ech,0d8h,0eah,001h,061h	; ab50  ...A.....@d....a
	defb 0ffh,0feh,001h,0f8h,017h,0f2h,020h,0f1h,052h,0d6h,002h,002h,0dbh,005h,0e9h,008h	; ab60  ...... .R.......
	defb 0eah,00ah,0ebh,001h,050h,0d1h,011h,0d2h,0b0h,0d1h,010h,0e9h,009h,0d2h,081h,060h	; ab70  ....P..........`
	defb 080h,0b1h,0e9h,00ah,080h,0e9h,00bh,0b0h,0d1h,014h,0d8h,0ech,0eah,001h,011h,0ffh	; ab80  ................
	defb 0feh,001h,0f8h,017h,0f2h,020h,0f1h,052h,0dbh,005h,0d6h,001h,002h,0e9h,008h,0eah	; ab90  ..... .R........
	defb 00ah,0ebh,001h,050h,0d2h,091h,080h,090h,0e9h,009h,041h,040h,040h,081h,0e9h,00ah	; aba0  ...P......A@@...
	defb 040h,0e9h,00bh,080h,094h,0ech,0d8h,0eah,001h,091h,0ffh,0feh,001h,0f8h,002h,0f2h	; abb0  @...............
	defb 020h,0f1h,052h,0dbh,005h,0d6h,002h,002h,0e9h,008h,0eah,00ah,0ebh,001h,050h,0d2h	; abc0   .R...........P.
	defb 061h,040h,060h,0e9h,009h,011h,0d3h,0b0h,0d2h,010h,041h,0e9h,00ah,010h,0e9h,00bh	; abd0  a@`.......A.....
	defb 040h,064h,0ech,0d8h,0eah,001h,061h,0ffh,0ffh,0e2h,047h,0ffh,0d9h,0fbh,024h,0e2h	; abe0  @d....a...G...$.
	defb 073h,070h,070h,0a3h,0a0h,0a0h,092h,052h,032h,0dah,050h,020h,0c0h,0e3h,007h,0ffh	; abf0  spp....R2.P ....
	defb 0d9h,0fdh,032h,0e3h,000h,000h,000h,0fbh,024h,0e2h,002h,0fdh,032h,0e4h,0a0h,0a0h	; ac00  ..2.....$...2...
	defb 0a0h,0fbh,024h,0e3h,0a2h,0fdh,032h,0e4h,090h,090h,090h,0fbh,023h,0e3h,092h,082h	; ac10  ..$...2.....#...
	defb 0dah,0a2h,0fbh,034h,0e3h,077h,0ffh,0d4h,0fbh,023h,0e1h,041h,0c1h,0e2h,091h,0e1h	; ac20  ...4.w...#.A....
	defb 049h,011h,011h,0e2h,0b1h,091h,0e1h,041h,041h,0e2h,091h,0e1h,045h,0e2h,093h,0b3h	; ac30  I......AA...E...
	defb 0e1h,013h,041h,0c1h,041h,095h,075h,021h,021h,021h,04fh,0ffh,0ffh,0d4h,0fbh,023h	; ac40  ..A.A.u!!!O....#
	defb 0e2h,091h,0c1h,041h,099h,041h,045h,091h,091h,041h,095h,013h,043h,093h,091h,0c1h	; ac50  ...A.AE..A..C...
	defb 091h,0e1h,045h,005h,0e2h,091h,091h,091h,08fh,0ffh,0d4h,0fch,023h,0e4h,093h,0e3h	; ac60  ..E.........#...
	defb 041h,091h,041h,091h,0feh,002h,06dh,06ch,0e4h,073h,0e3h,041h,091h,041h,091h,0feh	; ac70  A.A...ml.s.A.A..
	defb 002h,078h,06ch,0e4h,053h,0e3h,001h,051h,001h,051h,0feh,002h,083h,06ch,0e4h,04fh	; ac80  .xl.S..Q.Q...l.O
	defb 0c5h,0ffh,0dah,0fch,033h,0e1h,0c3h,012h,0e2h,095h,090h,0e1h,020h,010h,012h,0e2h	; ac90  ....3....... ...
	defb 093h,050h,070h,090h,0b0h,0e1h,020h,042h,0e2h,070h,0e1h,000h,040h,022h,0e2h,072h	; aca0  .Pp... B.p..@".r
	defb 0e1h,042h,070h,050h,040h,022h,072h,090h,090h,090h,090h,050h,090h,0b0h,0b0h,0b0h	; acb0  .BpP@"r....P....
	defb 070h,090h,0b0h,09ah,0ffh,0e8h,0dah,0fch,033h,0e1h,0c3h,012h,0e2h,092h,055h,092h	; acc0  p.......3.....U.
	defb 042h,022h,090h,0b0h,0e1h,020h,042h,0e2h,070h,0e1h,000h,040h,022h,0e2h,072h,002h	; acd0  B"... B.p..@".r.
	defb 040h,020h,000h,0e3h,0b2h,0e2h,022h,050h,000h,050h,050h,000h,050h,070h,020h,070h	; ace0  @ ...."P.PP.Pp p
	defb 0f9h,003h,0e2h,070h,090h,0b0h,0e1h,010h,0e2h,090h,020h,017h,0ffh,0dah,0fch,015h	; acf0  ...p...... .....
	defb 0e4h,0c3h,092h,090h,0e3h,040h,090h,0e4h,092h,090h,090h,090h,092h,090h,0e3h,040h	; ad00  .....@.........@
	defb 090h,050h,020h,040h,050h,070h,0b0h,002h,000h,000h,000h,0e4h,072h,070h,0e3h,020h	; ad10  .P @Pp......rp.
	defb 070h,002h,002h,0e4h,072h,072h,050h,050h,0e3h,000h,052h,0e4h,070h,070h,0e3h,020h	; ad20  p...rrPP..R.pp.
	defb 072h,0e4h,090h,090h,0e3h,040h,097h,0ffh,0ffh,0ffh,0feh,001h,0f8h,015h,0eah,00fh	; ad30  r....@..........
	defb 0e9h,001h,0d1h,0ebh,001h,088h,004h,074h,044h,074h,0ebh,001h,023h,0d0h,009h,0ffh	; ad40  .......tDt..#...
	defb 0feh,001h,0f8h,015h,0e9h,004h,0eah,00bh,0ebh,001h,010h,0d2h,090h,0d1h,030h,070h	; ad50  ..............0p
	defb 090h,0d0h,030h,070h,0d2h,0a0h,0d1h,050h,090h,0a0h,0d0h,050h,090h,0e9h,003h,0d1h	; ad60  ..0p...P...P....
	defb 000h,070h,0b0h,0d0h,000h,070h,0b0h,0eah,002h,0b1h,0e9h,004h,0eah,008h,0b0h,0eah	; ad70  .p...p..........
	defb 002h,0b1h,0eah,008h,0eah,006h,0b0h,0eah,002h,0b1h,0eah,004h,0b0h,0eah,002h,0b1h	; ad80  ................
	defb 0ffh,0feh,001h,0f8h,015h,0e9h,004h,0eah,009h,0ech,0d2h,091h,0d1h,030h,070h,090h	; ad90  .............0p.
	defb 0d0h,030h,070h,0d2h,0a0h,0d1h,050h,090h,0a0h,0d0h,050h,090h,0e9h,003h,0d1h,000h	; ada0  .0p...P...P.....
	defb 070h,0b0h,0d0h,000h,0eah,00bh,0ebh,001h,010h,070h,0eah,002h,071h,0e9h,004h,0eah	; adb0  p........p..q...
	defb 008h,070h,0eah,002h,071h,0eah,006h,0eah,007h,070h,0eah,002h,071h,0eah,004h,070h	; adc0  .p..q....p..q..p
	defb 0eah,002h,071h,0ffh,0feh,001h,0f8h,01dh,0e9h,004h,0eah,009h,0ech,0d3h,090h,0d2h	; add0  ..q.............
	defb 030h,070h,090h,0d1h,030h,070h,0d3h,0a0h,0d2h,050h,090h,0a0h,0d1h,050h,090h,0e9h	; ade0  0p..0p...P...P..
	defb 003h,0d2h,000h,070h,0b0h,0d1h,000h,070h,0b0h,0eah,002h,0b1h,0e9h,004h,0eah,008h	; adf0  ...p...p........
	defb 0b0h,0eah,002h,0b1h,0eah,006h,0eah,007h,0b0h,0eah,002h,0b1h,0eah,004h,0b0h,0eah	; ae00  ................
	defb 002h,0b1h,0ffh,0feh,001h,0f8h,01dh,0e9h,004h,0eah,006h,0ech,0d3h,091h,0d2h,030h	; ae10  ...............0
	defb 070h,090h,0d1h,030h,070h,0d3h,0a0h,0d2h,050h,090h,0a0h,0d1h,050h,090h,0e9h,003h	; ae20  p..0p...P...P...
	defb 0d2h,000h,070h,0b0h,0d1h,000h,0ebh,001h,010h,070h,0eah,002h,071h,0e9h,004h,0eah	; ae30  ..p......p..q...
	defb 008h,070h,0eah,002h,071h,0eah,006h,0eah,007h,070h,0eah,002h,071h,0eah,004h,070h	; ae40  .p..q....p..q..p
	defb 0eah,002h,071h,0ffh,0feh,001h,0f8h,01dh,0e9h,003h,0eah,00ah,0ebh,007h,070h,0d2h	; ae50  ..q...........p.
	defb 071h,0b1h,051h,091h,041h,071h,021h,001h,0eah,009h,0d3h,070h,0eah,007h,050h,0eah	; ae60  q.Q.Aq!....p..P.
	defb 005h,040h,020h,001h,0ffh,0feh,001h,0f8h,059h,0e9h,003h,0eah,00ah,0ebh,007h,070h	; ae70  .@ .....Y......p
	defb 0d3h,071h,0b1h,051h,091h,041h,071h,021h,001h,0eah,009h,0d2h,070h,0eah,007h,050h	; ae80  .q.Q.Aq!....p..P
	defb 0eah,005h,040h,020h,001h,0ffh,0feh,001h,0eeh,001h,0f8h,01dh,0e9h,003h,0eah,006h	; ae90  ..@ ............
	defb 0ebh,001h,010h,0d2h,072h,0b1h,051h,091h,041h,071h,021h,001h,0eah,005h,0d3h,070h	; aea0  ....r.Q.Aq!....p
	defb 0eah,004h,050h,0eah,003h,040h,020h,001h,0ffh,0feh,001h,0f8h,00bh,0e9h,003h,0eah	; aeb0  ..P..@ .........
	defb 00ah,0ebh,007h,070h,0d4h,071h,0b1h,051h,091h,041h,071h,021h,001h,0eah,009h,0d4h	; aec0  ...p.q.Q.Aq!....
	defb 070h,0eah,007h,050h,0eah,005h,040h,020h,001h,0ffh,0feh,001h,0f8h,059h,0e9h,003h	; aed0  p..P..@ .....Y..
	defb 0eah,006h,0ebh,001h,010h,0d3h,073h,0b1h,051h,091h,041h,071h,021h,000h,0eah,005h	; aee0  ......s.Q.Aq!...
	defb 0d2h,070h,0eah,004h,050h,0eah,003h,040h,020h,001h,0ffh,0ffh,0feh,001h,0e9h,006h	; aef0  .p..P..@ .......
	defb 0f2h,015h,0f1h,042h,0f8h,00bh,0eah,008h,0dbh,002h,0ebh,031h,080h,0d2h,071h,030h	; af00  ...B.......1..q0
	defb 0ech,0eah,001h,031h,0ebh,001h,080h,0eah,00ah,0c0h,0f8h,01dh,0d1h,031h,001h,0eah	; af10  ...1.........1..
	defb 004h,001h,0f8h,00bh,0dbh,003h,0eeh,001h,0eah,006h,0ebh,001h,010h,0d2h,051h,070h	; af20  ..............Qp
	defb 080h,0a0h,0eah,002h,0d1h,001h,0eah,006h,0d2h,080h,0d1h,000h,0d2h,020h,030h,050h	; af30  ............. 0P
	defb 030h,0eah,002h,021h,0eah,006h,0d3h,0a0h,0d2h,020h,050h,020h,0a0h,050h,0d1h,005h	; af40  0..!..... P .P..
	defb 020h,030h,021h,003h,0d2h,070h,0a0h,0d1h,002h,020h,030h,050h,070h,050h,030h,020h	; af50   0!..p... 0PpP0
	defb 003h,0d2h,070h,0efh,0fbh,002h,0fch,06eh,0feh,001h,0e9h,006h,0f2h,020h,0f1h,052h	; af60  ..p....n..... .R
	defb 0f8h,01dh,0eah,001h,0ech,0d2h,030h,0eah,002h,030h,0eah,003h,030h,0eah,004h,030h	; af70  ......0..0..0..0
	defb 0eah,005h,030h,0eah,006h,030h,0eah,007h,030h,0eah,008h,030h,0eah,001h,031h,0eah	; af80  ..0..0..0..0..1.
	defb 006h,030h,0eah,001h,031h,0eah,004h,030h,0eah,001h,031h,0f8h,01dh,0eah,00ah,0ebh	; af90  .0..1..0..1.....
	defb 002h,080h,080h,030h,0ech,0eah,003h,030h,0eah,006h,0f8h,015h,080h,030h,0eah,002h	; afa0  ...0...0.....0..
	defb 080h,030h,0eah,001h,030h,0fbh,002h,09bh,06fh,0f8h,00bh,0eeh,001h,0ebh,001h,010h	; afb0  .0..0...o.......
	defb 0eah,006h,0d1h,071h,050h,030h,0eah,003h,030h,0eah,003h,070h,050h,030h,020h,0eah	; afc0  ...qP0..0..pP0 .
	defb 006h,080h,070h,050h,0eah,003h,050h,0eah,003h,080h,070h,050h,0efh,0eah,00ah,0edh	; afd0  ..pP..P...pP....
	defb 005h,0d6h,008h,004h,0ebh,087h,030h,0d1h,07dh,0d8h,0ech,0eah,003h,071h,0fdh,0fch	; afe0  ......0.}....q..
	defb 06eh,0feh,001h,0e9h,006h,0f2h,015h,0f1h,042h,0f8h,00bh,0eah,00ah,0dbh,002h,0ebh	; aff0  n.......B.......
	defb 031h,080h,0d1h,031h,000h,0ech,0eah,001h,001h,0ebh,031h,080h,0eah,00ah,0c0h,0f8h	; b000  1..1......1.....
	defb 046h,0d3h,031h,003h,0f8h,00bh,0dbh,003h,0d2h,050h,070h,080h,0a0h,0d1h,000h,0eah	; b010  F.1......Pp.....
	defb 003h,000h,0eah,00ah,0d2h,080h,0d1h,000h,0d2h,020h,030h,050h,030h,020h,0eah,003h	; b020  ......... 0P0 ..
	defb 020h,0eah,00ah,0d3h,0a0h,0d2h,020h,050h,020h,0a0h,050h,0ebh,003h,070h,0d1h,004h	; b030   ..... P .P..p..
	defb 0eah,004h,000h,0eah,00ah,0dbh,003h,0ebh,021h,080h,020h,030h,021h,003h,0d2h,070h	; b040  ........!. 0!..p
	defb 0a0h,0d1h,002h,020h,030h,050h,070h,050h,030h,020h,002h,0eah,003h,000h,0eah,00ah	; b050  ... 0PpP0 ......
	defb 0d2h,070h,0a0h,0fbh,002h,0f1h,06fh,0feh,001h,0e9h,006h,0f2h,020h,0f1h,052h,0f8h	; b060  .p....o..... .R.
	defb 00bh,0eah,002h,0ech,0d1h,000h,0eah,003h,000h,0eah,004h,000h,0eah,005h,000h,0eah	; b070  ................
	defb 006h,000h,0eah,007h,000h,0eah,008h,000h,0eah,009h,000h,0eah,001h,001h,0eah,007h	; b080  ................
	defb 000h,0eah,001h,001h,0eah,005h,000h,0eah,001h,001h,0f8h,00bh,0eah,00ah,0ebh,002h	; b090  ................
	defb 080h,030h,000h,0ech,0eah,003h,000h,0eah,005h,030h,000h,0eah,003h,030h,000h,0eah	; b0a0  .0.......0...0..
	defb 001h,000h,0fbh,002h,09ah,070h,0ebh,002h,070h,0eah,00ah,070h,050h,030h,0eah,004h	; b0b0  .....p..p..pP0..
	defb 030h,0eah,005h,070h,050h,030h,020h,0eah,00ah,080h,070h,050h,0eah,004h,050h,0eah	; b0c0  0..pP0 ...pP..P.
	defb 005h,080h,070h,050h,0a0h,0eah,00ah,0edh,005h,0d6h,008h,004h,0ebh,087h,030h,0d0h	; b0d0  ..pP..........0.
	defb 00dh,0d8h,0ech,0eah,002h,001h,0fdh,0f1h,06fh,0feh,001h,0e9h,006h,0f8h,028h,0eah	; b0e0  ........o.....(.
	defb 009h,0dbh,001h,0ebh,061h,080h,0d4h,001h,000h,000h,001h,000h,000h,001h,000h,000h	; b0f0  ....a...........
	defb 001h,000h,000h,0d5h,081h,080h,080h,081h,080h,080h,0a1h,0a0h,0a0h,0a1h,0a0h,0a0h	; b100  ................
	defb 0d4h,001h,000h,000h,001h,000h,000h,001h,000h,000h,001h,000h,000h,031h,030h,030h	; b110  .............100
	defb 031h,030h,030h,0d5h,0a1h,0a0h,0a0h,0a1h,0a0h,0a0h,0fdh,0e9h,070h,0feh,001h,0e9h	; b120  100.........p...
	defb 006h,0f2h,015h,0f1h,042h,0f8h,002h,0dbh,002h,0eah,009h,0ebh,031h,080h,0d1h,001h	; b130  ....B.......1...
	defb 0d2h,070h,0ech,0eah,001h,070h,0f8h,028h,0eah,009h,0ebh,031h,080h,0d5h,001h,000h	; b140  .p...p.(...1....
	defb 000h,0d4h,031h,030h,030h,0f8h,00bh,0dbh,003h,0ebh,031h,080h,0eah,009h,0d2h,000h	; b150  ..100.....1.....
	defb 020h,030h,050h,080h,0eah,003h,080h,0eah,009h,030h,080h,0d3h,0a0h,0d2h,000h,020h	; b160   0P......0.....
	defb 000h,0d3h,0a0h,0eah,003h,0a0h,0eah,009h,050h,0a0h,0d2h,020h,0d3h,0a0h,0d2h,050h	; b170  ........P.. ...P
	defb 020h,0ebh,003h,070h,0d2h,074h,0eah,004h,070h,0dbh,003h,0eah,009h,0ebh,021h,080h	; b180   ..p.t..p.....!.
	defb 0a0h,0d1h,000h,0d2h,0a1h,073h,030h,070h,072h,0a0h,0d1h,000h,020h,030h,020h,000h	; b190  .....s0pr... 0 .
	defb 0d2h,0a0h,072h,0eah,003h,070h,0eah,009h,0d2h,030h,070h,0fbh,002h,0e9h,070h,0feh	; b1a0  ..r..p...0p...p.
	defb 001h,0e9h,006h,0f2h,020h,0f1h,052h,0f8h,00bh,0eah,002h,0ech,0d2h,070h,0eah,003h	; b1b0  .... .R......p..
	defb 070h,0eah,004h,070h,0eah,005h,070h,0eah,006h,070h,0eah,007h,070h,0eah,008h,070h	; b1c0  p..p..p..p..p..p
	defb 0eah,009h,070h,0eah,001h,071h,0eah,007h,070h,0eah,001h,071h,0eah,005h,070h,0eah	; b1d0  ..p..q..p..q..p.
	defb 001h,071h,0f8h,00bh,0eah,009h,0ebh,002h,080h,0d1h,000h,0d2h,080h,0ech,0eah,003h	; b1e0  .q..............
	defb 080h,0f8h,015h,0eah,006h,0d1h,000h,0d2h,080h,0eah,002h,0d1h,000h,0d2h,080h,0eah	; b1f0  ................
	defb 001h,080h,0fbh,002h,0e2h,071h,0f8h,00bh,0ebh,002h,070h,0eah,009h,0d1h,030h,020h	; b200  .....q....p...0
	defb 000h,0eah,004h,000h,0f8h,015h,0eah,005h,030h,020h,000h,0d2h,0a0h,0f8h,00bh,0eah	; b210  ........0 ......
	defb 009h,0d1h,030h,020h,000h,0eah,004h,000h,0f8h,015h,0eah,005h,030h,020h,000h,0d2h	; b220  ..0 ........0 ..
	defb 0a0h,0f8h,00bh,0eah,009h,0edh,005h,0d6h,008h,004h,0ebh,087h,030h,0d1h,03dh,0d8h	; b230  ............0.=.
	defb 0ech,0eah,003h,031h,0fdh,02dh,071h,0feh,001h,0e9h,006h,0f8h,00bh,0dbh,002h,0eah	; b240  ...1.-q.........
	defb 00ah,0ebh,031h,080h,0d2h,031h,000h,0eah,001h,000h,0eah,00ah,0c1h,0f8h,01dh,0eah	; b250  ..1..1..........
	defb 009h,0d1h,001h,0d2h,071h,0eah,003h,071h,0f8h,002h,0ebh,031h,080h,0dbh,003h,0eah	; b260  ....q..q...1....
	defb 009h,0d3h,050h,070h,080h,0a0h,0d2h,000h,0eah,003h,000h,0eah,00ah,0d3h,080h,0d2h	; b270  ..Pp............
	defb 000h,0d3h,020h,030h,050h,030h,020h,0eah,003h,020h,0eah,009h,0d4h,0a0h,0d3h,020h	; b280  .. 0P0 .. .....
	defb 050h,020h,0a0h,050h,0ebh,003h,070h,0d2h,004h,0eah,003h,000h,0dbh,003h,0eah,009h	; b290  P .P..p.........
	defb 0ebh,021h,080h,020h,030h,021h,003h,0d3h,070h,0a0h,0d2h,002h,020h,030h,050h,070h	; b2a0  .!. 0!..p... 0Pp
	defb 050h,030h,020h,002h,0eah,003h,000h,0eah,009h,0d3h,070h,0a0h,0fbh,002h,047h,072h	; b2b0  P0 .......p...Gr
	defb 0feh,001h,0e9h,006h,0f8h,01dh,0eah,002h,0ech,0d2h,000h,0eah,003h,000h,0eah,004h	; b2c0  ................
	defb 000h,0eah,005h,000h,0eah,006h,000h,0eah,007h,000h,0eah,008h,000h,0eah,009h,000h	; b2d0  ................
	defb 0eah,001h,001h,0eah,007h,000h,0eah,001h,001h,0eah,005h,000h,0eah,001h,001h,0f8h	; b2e0  ................
	defb 01dh,0eah,00ah,0ebh,002h,080h,030h,000h,0ech,0eah,003h,000h,0eah,006h,0f8h,05ch	; b2f0  ......0........\
	defb 030h,000h,0eah,002h,030h,000h,0eah,001h,000h,0fbh,002h,0efh,072h,0f8h,01dh,0ebh	; b300  0...0.......r...
	defb 002h,070h,0eah,00ah,070h,050h,030h,0eah,004h,030h,0f8h,05ch,0eah,005h,070h,050h	; b310  .p..pP0..0.\..pP
	defb 030h,020h,0f8h,01dh,0eah,00ah,080h,070h,050h,0eah,004h,050h,0f8h,05ch,0eah,005h	; b320  0 .....pP..P.\..
	defb 080h,070h,050h,0a0h,0f8h,01dh,0eah,00ah,0edh,005h,0d6h,008h,004h,0ebh,087h,030h	; b330  .pP............0
	defb 0d1h,00bh,0feh,001h,0e9h,002h,0d8h,0f8h,01ah,0eah,00ah,0ebh,031h,080h,0d0h,000h	; b340  ............1...
	defb 0d1h,0b0h,0a0h,090h,080h,070h,060h,0eah,009h,050h,040h,030h,020h,010h,0fdh,047h	; b350  .....p`..P@0 ..G
	defb 072h,0feh,001h,0e9h,007h,0f2h,020h,0f1h,042h,0f8h,01dh,0eah,00ah,0dbh,004h,0ebh	; b360  r..... .B.......
	defb 031h,060h,0d2h,000h,020h,030h,070h,0d1h,001h,0d2h,071h,0ebh,011h,070h,063h,0eah	; b370  1`.. 0p...q..pc.
	defb 004h,061h,0eah,00ah,061h,053h,0eah,004h,051h,0eah,00ah,031h,003h,0eah,004h,000h	; b380  .a..aS..Q..1....
	defb 0ebh,031h,060h,0eah,00ah,0d3h,0b0h,0a0h,0b0h,0d2h,000h,020h,030h,070h,0d1h,001h	; b390  .1`........ 0p..
	defb 0d2h,071h,063h,0eah,004h,061h,0eah,00ah,061h,053h,070h,050h,030h,010h,003h,0dch	; b3a0  .qc..a..aSpP0...
	defb 0ech,0eah,002h,003h,0feh,001h,0e9h,007h,0f2h,020h,0f1h,042h,0f8h,01dh,0eah,00ah	; b3b0  ......... .B....
	defb 0dbh,004h,0ebh,041h,050h,0d2h,030h,070h,0fbh,004h,0c5h,073h,060h,090h,0fbh,004h	; b3c0  ...AP.0p...s`...
	defb 0cch,073h,050h,080h,0fbh,003h,0d2h,073h,0d1h,010h,050h,0ebh,001h,070h,031h,000h	; b3d0  .sP....s..P..p1.
	defb 0d2h,072h,0eah,004h,071h,0ebh,041h,050h,0eah,00ah,030h,070h,0fbh,004h,0eah,073h	; b3e0  .r..q.AP..0p...s
	defb 060h,090h,0fbh,004h,0f0h,073h,050h,080h,0fbh,003h,0f6h,073h,0d1h,010h,050h,030h	; b3f0  `....sP....s..P0
	defb 000h,0d2h,0b0h,080h,070h,050h,030h,020h,0fdh,061h,073h,0feh,001h,0e9h,007h,0f2h	; b400  ....pP0 .as.....
	defb 020h,0f1h,041h,0f8h,015h,0eah,00ch,0dbh,004h,0ebh,031h,060h,0d1h,000h,020h,030h	; b410   .A.......1`.. 0
	defb 070h,0d0h,001h,0d1h,071h,0ebh,011h,070h,063h,0eah,004h,061h,0eah,00ch,061h,053h	; b420  p...q..pc..a..aS
	defb 0eah,004h,051h,0eah,00ch,031h,003h,0eah,004h,000h,0ebh,031h,060h,0eah,00ch,0d2h	; b430  ..Q..1.....1`...
	defb 0b0h,0a0h,0b0h,0d1h,000h,020h,030h,070h,0d0h,001h,0d1h,071h,063h,0eah,004h,061h	; b440  ..... 0p...qc..a
	defb 0eah,00ch,061h,053h,070h,050h,030h,010h,003h,0dch,0ech,0eah,002h,003h,0feh,001h	; b450  ..aSpP0.........
	defb 0e9h,007h,0f2h,020h,0f1h,041h,0f8h,05ch,0eah,00bh,0dbh,004h,0ebh,041h,050h,0d1h	; b460  ... .A.\.....AP.
	defb 030h,070h,0fbh,004h,06fh,074h,060h,090h,0fbh,004h,076h,074h,050h,080h,0fbh,003h	; b470  0p..ot`...vtP...
	defb 07ch,074h,0d0h,010h,050h,0ebh,001h,070h,031h,000h,0d1h,072h,0eah,004h,071h,0ebh	; b480  |t..P..p1..r..q.
	defb 041h,050h,0eah,00bh,030h,070h,0fbh,004h,094h,074h,060h,090h,0fbh,004h,09ah,074h	; b490  AP..0p...t`....t
	defb 050h,080h,0fbh,003h,0a0h,074h,0d0h,010h,050h,030h,000h,0d1h,0b0h,080h,070h,050h	; b4a0  P....t..P0....pP
	defb 030h,020h,0fdh,00bh,074h,0feh,001h,0e9h,007h,0f8h,023h,0eah,00bh,0ebh,051h,080h	; b4b0  0 ..t.....#...Q.
	defb 0dbh,005h,0d3h,000h,030h,0d4h,070h,0d3h,030h,0fbh,002h,0b5h,074h,0d3h,020h,060h	; b4c0  ....0.p.0...t. `
	defb 0d4h,090h,0d3h,060h,0fbh,002h,0cdh,074h,010h,050h,0d4h,080h,0d3h,050h,0fbh,002h	; b4d0  ...`...t.P...P..
	defb 0d8h,074h,000h,030h,0d4h,070h,0d3h,030h,000h,0d4h,0b0h,0a0h,0b0h,0d3h,000h,030h	; b4e0  .t.0.p.0.......0
	defb 0d4h,070h,0d3h,030h,0fbh,002h,0edh,074h,0d3h,020h,060h,0d4h,090h,0d3h,060h,0fbh	; b4f0  .p.0...t. `...`.
	defb 002h,0f8h,074h,0d3h,020h,050h,0d4h,080h,0d3h,050h,0fbh,002h,003h,075h,000h,030h	; b500  ..t. P...P...u.0
	defb 0d4h,070h,0d3h,030h,0fbh,003h,00eh,075h,000h,0d4h,0b0h,0d3h,000h,010h,020h,060h	; b510  .p.0...u...... `
	defb 0d4h,090h,0d3h,060h,0fbh,002h,01eh,075h,010h,050h,0d4h,080h,0d3h,050h,0fbh,002h	; b520  ...`...u.P...P..
	defb 028h,075h,000h,0d2h,000h,0d3h,0b0h,080h,070h,050h,030h,020h,0fdh,0b5h,074h,0feh	; b530  (u......pP0 ..t.
	defb 001h,0eeh,001h,0e9h,007h,0f2h,020h,0f1h,042h,0f8h,015h,0eah,006h,0ebh,007h,010h	; b540  ...... .B.......
	defb 0d1h,001h,020h,030h,070h,0d0h,001h,0d1h,071h,065h,061h,055h,031h,004h,0d2h,0b0h	; b550  .. 0p...qeaU1...
	defb 0a0h,0b0h,0d1h,000h,020h,030h,070h,0d0h,001h,0d1h,071h,065h,061h,053h,070h,050h	; b560  .... 0p...qeaSpP
	defb 030h,010h,004h,0ech,0eah,002h,001h,0efh,0feh,001h,0e9h,007h,0f2h,020h,0f1h,041h	; b570  0............ .A
	defb 0f8h,002h,0eah,005h,0ebh,001h,010h,0c0h,0d1h,030h,070h,0fbh,004h,088h,075h,060h	; b580  .........0p...u`
	defb 090h,0fbh,004h,08fh,075h,050h,080h,0fbh,003h,095h,075h,0d0h,010h,050h,0eeh,001h	; b590  ....uP....u..P..
	defb 031h,000h,0d1h,072h,0eah,003h,071h,0eah,004h,0efh,030h,070h,0fbh,004h,0aah,075h	; b5a0  1..r..q...0p...u
	defb 060h,090h,0fbh,004h,0b0h,075h,050h,080h,0fbh,003h,0b6h,075h,0d0h,010h,050h,0eah	; b5b0  `....uP....u..P.
	defb 005h,030h,000h,0d1h,0b0h,080h,070h,050h,030h,0fdh,03fh,075h,0feh,001h,0e9h,007h	; b5c0  .0....pP0.?u....
	defb 0f2h,020h,0f1h,041h,0f8h,015h,0eah,00ah,0dbh,004h,0ebh,031h,060h,0d2h,070h,0a0h	; b5d0  . .A.......1`.p.
	defb 0d1h,000h,030h,071h,001h,0ebh,011h,070h,023h,0eah,004h,021h,0eah,00ah,021h,023h	; b5e0  ..0q...p#..!..!#
	defb 0eah,004h,021h,0eah,00ah,001h,0d2h,073h,0eah,004h,070h,0ebh,031h,060h,0eah,00ah	; b5f0  ..!....s..p.1`..
	defb 0d2h,070h,070h,070h,0d2h,070h,0a0h,0d1h,000h,030h,071h,001h,023h,0eah,004h,021h	; b600  .ppp.p...0q.#..!
	defb 0eah,00ah,021h,023h,010h,010h,0d2h,0a0h,080h,075h,0dch,0ech,0eah,002h,071h,0feh	; b610  ..!#.....u....q.
	defb 001h,0e9h,007h,0f2h,020h,0f1h,041h,0f8h,009h,0eah,00ah,0dbh,004h,0ebh,041h,050h	; b620  .... .A.......AP
	defb 0d1h,000h,030h,0fbh,004h,030h,076h,020h,060h,0fbh,004h,037h,076h,010h,050h,0fbh	; b630  ..0..0v `..7v.P.
	defb 003h,03dh,076h,080h,0d0h,010h,0ebh,001h,070h,001h,0d1h,070h,032h,0eah,004h,031h	; b640  .=v.....p..p2..1
	defb 0ebh,041h,050h,0eah,00ah,000h,030h,0fbh,004h,055h,076h,020h,060h,0fbh,004h,05bh	; b650  .AP...0..Uv `..[
	defb 076h,010h,050h,0fbh,003h,061h,076h,080h,0d0h,010h,000h,0d1h,070h,060h,050h,000h	; b660  v.P..av.....p`P.
	defb 0d2h,0a0h,080h,070h,0fdh,0cch,075h,0feh,001h,0f8h,023h,0e9h,008h,0eah,00dh,0dbh	; b670  ...p..u...#.....
	defb 004h,0ebh,009h,077h,0c1h,0d4h,070h,040h,010h,0d5h,0a0h,0fbh,004h,085h,076h,060h	; b680  ...w..p@......v`
	defb 030h,000h,0d5h,090h,0fbh,004h,08fh,076h,0d5h,0a0h,0d4h,010h,040h,070h,040h,070h	; b690  0......v....@p@p
	defb 0a0h,070h,030h,060h,090h,0d3h,000h,0d4h,090h,0d3h,000h,030h,000h,0fbh,002h,098h	; b6a0  .p0`.......0....
	defb 076h,0fdh,085h,076h,0feh,001h,0f8h,015h,0e9h,008h,0eah,007h,0ebh,001h,010h,0c2h	; b6b0  v..v............
	defb 0d2h,070h,040h,010h,0d3h,0a0h,0fbh,004h,0c0h,076h,060h,030h,000h,0d3h,090h,0fbh	; b6c0  .p@......v`0....
	defb 004h,0cah,076h,0eah,008h,0d3h,0a0h,0d2h,010h,040h,070h,040h,070h,0a0h,070h,030h	; b6d0  ..v......@p@p.p0
	defb 060h,090h,0d1h,000h,0d2h,090h,0d1h,000h,030h,000h,0fbh,002h,0d3h,076h,0fdh,0c0h	; b6e0  `.......0....v..
	defb 076h,0feh,001h,0f8h,01ah,0e9h,008h,0dbh,003h,0eah,008h,0ebh,031h,080h,0c1h,0d2h	; b6f0  v...........1...
	defb 070h,040h,010h,0d3h,0a0h,0fbh,004h,0ffh,076h,060h,030h,000h,0d3h,090h,0fbh,004h	; b700  p@......v`0.....
	defb 009h,077h,0d3h,0a0h,0d2h,010h,040h,070h,040h,070h,0a0h,070h,030h,060h,090h,0d1h	; b710  .w....@p@p.p0`..
	defb 000h,0d2h,090h,0d1h,000h,030h,000h,0fbh,002h,012h,077h,0fdh,0ffh,076h,0feh,001h	; b720  .....0....w..v..
	defb 0f8h,015h,0e9h,008h,0eah,00bh,0dbh,003h,0ebh,051h,070h,0c1h,0d2h,070h,040h,010h	; b730  .........Qp..p@.
	defb 0d3h,0a0h,0fbh,004h,03ch,077h,060h,030h,000h,0d3h,090h,0fbh,004h,046h,077h,0ebh	; b740  ....<w`0.....Fw.
	defb 021h,070h,0d3h,0a0h,0d2h,010h,040h,070h,040h,070h,0a0h,070h,030h,060h,090h,0d1h	; b750  !p....@p@p.p0`..
	defb 000h,0d2h,090h,0d1h,000h,030h,000h,0fbh,002h,04fh,077h,0fdh,03ch,077h,0feh,001h	; b760  .....0...Ow.<w..
	defb 0f8h,015h,0e9h,008h,0eah,00ah,0dbh,003h,0ebh,021h,070h,0c1h,0d2h,040h,010h,0d3h	; b770  .........!p..@..
	defb 0a0h,070h,0fbh,004h,07ch,077h,0d3h,030h,000h,090h,060h,0fbh,004h,086h,077h,0d3h	; b780  .p..|w.0..`...w.
	defb 070h,0a0h,0d2h,010h,040h,010h,040h,070h,040h,000h,030h,060h,090h,060h,090h,0d1h	; b790  p...@.@p@.0`.`..
	defb 000h,0d2h,090h,0fbh,002h,08fh,077h,0fdh,07ch,077h,0feh,001h,0e9h,00ah,0f8h,023h	; b7a0  ......w.|w.....#
	defb 0d6h,010h,002h,0eah,00ah,0edh,007h,0ebh,081h,040h,0c0h,0d3h,00bh,01bh,03bh,0d4h	; b7b0  .........@......
	defb 0bbh,0d3h,01bh,04bh,01bh,0fdh,0bbh,077h,0feh,001h,0e9h,00ah,0f8h,023h,0d6h,030h	; b7c0  ...K...w.....#.0
	defb 002h,0eah,00dh,0edh,00ah,0ebh,081h,050h,0c0h,0d4h,00bh,01bh,03bh,0d5h,0bbh,0d4h	; b7d0  .......P........
	defb 01bh,04bh,01bh,0fdh,0d9h,077h,0feh,001h,0e9h,002h,0d6h,002h,001h,0f8h,00bh,0eah	; b7e0  .K...w..........
	defb 00ah,0ebh,003h,080h,0c4h,0eah,00ah,0d2h,070h,0eah,002h,070h,0eah,00ah,070h,0eah	; b7f0  ........p..p..p.
	defb 002h,070h,0eah,00ah,070h,0eah,002h,070h,0eah,00ah,070h,0eah,002h,070h,0eah,00ah	; b800  .p..p..p..p..p..
	defb 070h,0eah,002h,070h,0eah,00ah,0d1h,000h,0eah,002h,000h,0eah,00ah,000h,0eah,002h	; b810  p..p............
	defb 000h,0eah,00ah,000h,0eah,002h,000h,0eah,00ah,000h,0eah,002h,000h,0eah,00ah,000h	; b820  ................
	defb 0eah,002h,000h,0eah,00ah,0d2h,0b0h,0eah,002h,0b0h,0eah,00ah,0b0h,0eah,002h,0b0h	; b830  ................
	defb 0eah,00ah,0b0h,0eah,002h,0b0h,0eah,00ah,0b0h,0eah,002h,0b0h,0eah,00ah,0b0h,0eah	; b840  ................
	defb 002h,0b0h,0fbh,00ah,0f5h,077h,0feh,001h,0e9h,002h,0d6h,002h,001h,0f8h,00bh,0eah	; b850  .....w..........
	defb 00ah,0ebh,003h,080h,0eah,00ah,0d2h,070h,0eah,002h,070h,0eah,00ah,070h,0eah,002h	; b860  .......p..p..p..
	defb 070h,0eah,00ah,070h,0eah,002h,070h,0eah,00ah,070h,0eah,002h,070h,0eah,00ah,070h	; b870  p..p..p..p..p..p
	defb 0eah,002h,070h,0eah,00ah,0d1h,010h,0eah,002h,010h,0eah,00ah,010h,0eah,002h,010h	; b880  ..p.............
	defb 0eah,00ah,010h,0eah,002h,010h,0eah,00ah,010h,0eah,002h,010h,0eah,00ah,010h,0eah	; b890  ................
	defb 002h,010h,0eah,00ah,0d2h,0a0h,0eah,002h,0a0h,0eah,00ah,0a0h,0eah,002h,0a0h,0eah	; b8a0  ................
	defb 00ah,0a0h,0eah,002h,0a0h,0eah,00ah,0a0h,0eah,002h,0a0h,0eah,00ah,0a0h,0eah,002h	; b8b0  ................
	defb 0a0h,0fbh,004h,056h,078h,0fdh,0f5h,077h,0feh,001h,0eeh,002h,0e9h,002h,0eeh,004h	; b8c0  ...Vx..w........
	defb 0f8h,05ch,0eah,00ah,0ebh,003h,080h,0c4h,0eah,00ah,0d2h,070h,0eah,002h,070h,0eah	; b8d0  .\.........p..p.
	defb 00ah,070h,0eah,002h,070h,0eah,00ah,070h,0eah,002h,070h,0eah,00ah,070h,0eah,002h	; b8e0  .p..p..p..p..p..
	defb 070h,0eah,00ah,070h,0eah,002h,070h,0eah,00ah,0d1h,000h,0eah,002h,000h,0eah,00ah	; b8f0  p..p..p.........
	defb 000h,0eah,002h,000h,0eah,00ah,000h,0eah,002h,000h,0eah,00ah,000h,0eah,002h,000h	; b900  ................
	defb 0eah,00ah,000h,0eah,002h,000h,0eah,00ah,0d2h,0b0h,0eah,002h,0b0h,0eah,00ah,0b0h	; b910  ................
	defb 0eah,002h,0b0h,0eah,00ah,0b0h,0eah,002h,0b0h,0eah,00ah,0b0h,0eah,002h,0b0h,0eah	; b920  ................
	defb 00ah,0b0h,0eah,002h,0b0h,0fbh,00ah,0d8h,078h,0feh,001h,0eeh,004h,0e9h,002h,0f8h	; b930  ........x.......
	defb 05ch,0eah,00ah,0ebh,003h,080h,0d2h,0eah,00ah,070h,0eah,002h,070h,0eah,00ah,070h	; b940  \........p..p..p
	defb 0eah,002h,070h,0eah,00ah,070h,0eah,002h,070h,0eah,00ah,070h,0eah,002h,070h,0eah	; b950  ..p..p..p..p..p.
	defb 00ah,070h,0eah,002h,070h,0eah,00ah,0d1h,010h,0eah,002h,010h,0eah,00ah,010h,0eah	; b960  .p..p...........
	defb 002h,010h,0eah,00ah,010h,0eah,002h,010h,0eah,00ah,010h,0eah,002h,010h,0eah,00ah	; b970  ................
	defb 010h,0eah,002h,010h,0eah,00ah,0d2h,0a0h,0eah,002h,0a0h,0eah,00ah,0a0h,0eah,002h	; b980  ................
	defb 0a0h,0eah,00ah,0a0h,0eah,002h,0a0h,0eah,00ah,0a0h,0eah,002h,0a0h,0eah,00ah,0a0h	; b990  ................
	defb 0eah,002h,0a0h,0fbh,004h,039h,079h,0fdh,0d8h,078h,0feh,001h,0e9h,002h,0dbh,002h	; b9a0  .....9y..x......
	defb 0f8h,00bh,0eah,019h,0edh,034h,0ebh,007h,080h,0c4h,0d2h,001h,001h,001h,001h,001h	; b9b0  .....4..........
	defb 071h,071h,071h,071h,071h,071h,071h,071h,071h,071h,0fbh,002h,0bah,079h,011h,011h	; b9c0  qqqqqqqqqq...y..
	defb 011h,011h,011h,071h,071h,071h,071h,071h,071h,071h,071h,071h,071h,0fbh,002h,0ceh	; b9d0  ...qqqqqqqqqq...
	defb 079h,031h,031h,031h,031h,031h,071h,071h,071h,071h,071h,071h,071h,071h,071h,071h	; b9e0  y11111qqqqqqqqqq
	defb 0fbh,004h,0e1h,079h,011h,011h,011h,011h,011h,071h,071h,071h,071h,071h,071h,071h	; b9f0  ...y.....qqqqqqq
	defb 071h,071h,071h,0fbh,002h,0e1h,079h,041h,041h,041h,041h,041h,071h,071h,071h,071h	; ba00  qqq...yAAAAAqqqq
	defb 071h,071h,071h,071h,071h,071h,0fbh,002h,007h,07ah,011h,011h,011h,011h,011h,071h	; ba10  qqqqqq...z.....q
	defb 071h,071h,071h,071h,071h,071h,071h,071h,071h,0fbh,002h,01ah,07ah,0fdh,0bah,079h	; ba20  qqqqqqqqq...z..y
	defb 0feh,001h,0f8h,01ch,0e9h,002h,0eah,009h,0ebh,002h,080h,0d2h,000h,0c0h,020h,0c0h	; ba30  .............. .
	defb 040h,0c0h,060h,0c0h,080h,0c0h,0a0h,0c0h,0d1h,000h,0c0h,020h,0c0h,0feh,001h,0f8h	; ba40  @.`........ ....
	defb 002h,0f1h,051h,0e9h,001h,0ech,0eah,00ah,0d1h,004h,0eah,003h,008h,0eah,00ah,003h	; ba50  ..Q.............
	defb 0eah,003h,002h,0e9h,007h,0eah,009h,023h,0eah,005h,020h,0eah,002h,020h,0eah,001h	; ba60  .......#.. .. ..
	defb 020h,0ffh,0feh,001h,0f8h,023h,0e9h,002h,0eah,009h,0ebh,004h,080h,0d3h,000h,0c0h	; ba70   ....#..........
	defb 020h,0c0h,040h,0c0h,060h,0c0h,080h,0c0h,0a0h,0c0h,0d2h,000h,0c0h,020h,0c0h,0feh	; ba80   .@.`........ ..
	defb 001h,0f8h,023h,0f1h,051h,0e9h,001h,0ech,0eah,00bh,0d3h,004h,0eah,003h,008h,0eah	; ba90  ..#.Q...........
	defb 00bh,003h,0eah,003h,002h,0e9h,007h,0eah,00ah,023h,0eah,005h,020h,0eah,002h,020h	; baa0  .........#.. ..
	defb 0eah,001h,020h,0ffh,0feh,001h,0f8h,015h,0e9h,002h,0eah,005h,0ebh,032h,070h,0d1h	; bab0  .. ..........2p.
	defb 001h,021h,041h,061h,081h,0a1h,0d0h,001h,021h,0feh,001h,0f8h,002h,0f1h,051h,0e9h	; bac0  .!Aa....!.....Q.
	defb 001h,0ech,0eah,00ah,0d2h,074h,0eah,002h,078h,0eah,00ah,073h,0eah,002h,072h,0e9h	; bad0  .....t..x..s..r.
	defb 007h,0eah,009h,073h,0eah,005h,070h,0eah,002h,070h,0eah,001h,070h,0ffh,0feh,001h	; bae0  ...s..p..p..p...
	defb 0eeh,001h,0f8h,023h,0e9h,002h,0eah,009h,0ebh,004h,080h,0d2h,000h,0c0h,020h,0c0h	; baf0  ...#.......... .
	defb 040h,0c0h,060h,0c0h,080h,0c0h,0a0h,0c0h,0d1h,000h,0c0h,020h,0c0h,0feh,001h,0f8h	; bb00  @.`........ ....
	defb 002h,0f1h,051h,0e9h,001h,0ech,0eah,009h,0d2h,044h,0eah,002h,048h,0eah,009h,043h	; bb10  ..Q......D..H..C
	defb 0eah,002h,042h,0e9h,007h,0eah,008h,0b3h,0eah,005h,0b0h,0eah,002h,0b0h,0eah,001h	; bb20  ..B.............
	defb 0b0h,0ffh,0feh,001h,0f8h,015h,0e9h,002h,0eah,004h,0ebh,001h,010h,0d1h,003h,021h	; bb30  ...............!
	defb 041h,061h,081h,0a1h,0d0h,001h,0feh,001h,0f8h,002h,0f1h,051h,0e9h,001h,0ech,0eah	; bb40  Aa.........Q....
	defb 00ah,0d0h,004h,0eah,002h,008h,0eah,00ah,003h,0eah,002h,002h,0e9h,007h,0eah,009h	; bb50  ................
	defb 023h,0eah,005h,020h,0eah,002h,020h,0eah,001h,020h,0ffh,0feh,001h,0e9h,00ah,0f2h	; bb60  #.. .. .. ......
	defb 020h,0f1h,042h,0f8h,002h,0eah,00ah,0dbh,002h,0ebh,003h,070h,0d1h,0c3h,012h,0d2h	; bb70   .B........p....
	defb 095h,090h,0d1h,020h,010h,012h,0d2h,093h,050h,070h,090h,0b0h,0d1h,020h,042h,0d2h	; bb80  ... ....Pp... B.
	defb 070h,0d1h,000h,040h,022h,0d2h,072h,0d1h,042h,070h,050h,040h,022h,072h,0dbh,002h	; bb90  p..@".r.BpP@"r..
	defb 0ebh,001h,070h,090h,090h,090h,090h,050h,090h,0b0h,0b0h,0b0h,070h,090h,0b0h,0eah	; bba0  ..p....P....p...
	defb 00bh,0ebh,003h,060h,0f1h,041h,099h,0ech,0eah,001h,091h,0ffh,0feh,001h,0eeh,002h	; bbb0  ...`.A..........
	defb 0e9h,00ah,0f8h,002h,0eah,00ah,0dbh,002h,0ebh,003h,070h,0d1h,0c3h,012h,0d2h,092h	; bbc0  ..........p.....
	defb 055h,092h,042h,022h,0ebh,001h,010h,0eah,006h,091h,0b0h,0efh,0ebh,003h,070h,0eah	; bbd0  U.B"..........p.
	defb 00ah,0d2h,072h,000h,040h,070h,072h,0d3h,0b2h,0d2h,002h,040h,020h,000h,0d3h,0b2h	; bbe0  ..r.@pr....@ ...
	defb 0d2h,022h,0ebh,001h,080h,050h,000h,050h,050h,000h,050h,070h,020h,070h,0eah,009h	; bbf0  ."...P.PP.Pp p..
	defb 0d2h,070h,090h,0b0h,0f8h,015h,0d1h,010h,0d2h,090h,020h,0ebh,003h,070h,015h,0ech	; bc00  .p........ ..p..
	defb 0eah,001h,011h,0ffh,0feh,001h,0e9h,00ah,0eah,00bh,0dbh,003h,0ebh,031h,080h,0f8h	; bc10  .............1..
	defb 023h,0d4h,0c3h,092h,090h,0d3h,040h,090h,0d4h,092h,090h,090h,090h,092h,090h,0d3h	; bc20  #.....@.........
	defb 040h,090h,050h,020h,040h,050h,070h,0b0h,002h,000h,000h,000h,0d4h,072h,070h,0d3h	; bc30  @.P @Pp......rp.
	defb 020h,070h,002h,002h,0d4h,072h,072h,050h,050h,0d3h,000h,052h,0d4h,070h,070h,0d3h	; bc40   p...rrPP..R.pp.
	defb 020h,072h,0d4h,090h,090h,0d3h,040h,095h,0ech,0eah,001h,091h,0ffh,0feh,001h,0eeh	; bc50   r....@.........
	defb 001h,0e9h,00ah,0f2h,020h,0f1h,041h,0f8h,002h,0eah,006h,0ebh,001h,010h,0d1h,0c3h	; bc60  .... .A.........
	defb 013h,0d2h,095h,090h,0d1h,020h,010h,012h,0d2h,093h,050h,070h,090h,0b0h,0d1h,020h	; bc70  ..... ....Pp...
	defb 042h,0d2h,070h,0d1h,000h,040h,022h,0d2h,072h,0d1h,042h,070h,050h,040h,022h,072h	; bc80  B.p..@".r.BpP@"r
	defb 090h,090h,090h,090h,050h,090h,0b0h,0b0h,0b0h,070h,090h,0eah,009h,0f8h,017h,0ebh	; bc90  ....P....p......
	defb 003h,060h,0d1h,019h,0ech,0eah,001h,011h,0ffh,0feh,001h,0eeh,001h,0e9h,00ah,0f2h	; bca0  .`..............
	defb 020h,0f1h,042h,0f8h,017h,0eah,00ah,0dbh,002h,0ebh,003h,070h,0d2h,0c3h,092h,042h	; bcb0   .B........p...B
	defb 0d3h,092h,0d2h,010h,090h,090h,042h,013h,020h,040h,050h,070h,0b0h,0d1h,002h,0d2h	; bcc0  ......B. @Pp....
	defb 040h,070h,0d1h,000h,0d2h,0b2h,022h,0d2h,072h,0d1h,000h,0d2h,070h,070h,072h,0b2h	; bcd0  @p....".r...ppr.
	defb 0dbh,002h,0ebh,001h,070h,0d1h,000h,000h,000h,000h,0d2h,090h,0d1h,000h,020h,020h	; bce0  ....p.........
	defb 020h,020h,020h,020h,0f8h,015h,0d2h,090h,040h,0d3h,090h,0ebh,003h,070h,095h,0ech	; bcf0      ....@....p..
	defb 0eah,001h,091h,0ffh,0feh,001h,0f2h,020h,0f1h,042h,0f8h,00bh,0e9h,004h,0eah,00bh	; bd00  ....... .B......
	defb 0dbh,003h,0ebh,001h,080h,0d1h,041h,0eah,001h,041h,0eah,00bh,0d2h,091h,0d1h,049h	; bd10  ......A..A.....I
	defb 0ebh,011h,080h,011h,011h,0d2h,0b1h,091h,0d1h,041h,041h,0d2h,091h,0ebh,002h,081h	; bd20  .........AA.....
	defb 0d1h,045h,0d2h,093h,0b3h,0d1h,013h,041h,0eah,002h,041h,0eah,00ah,041h,095h,075h	; bd30  .E.....A..A..A.u
	defb 0ebh,001h,080h,021h,021h,021h,0ebh,004h,070h,04fh,0dch,0eah,002h,043h,0c3h,0ffh	; bd40  ...!!!..pO...C..
	defb 0feh,001h,0f8h,002h,0f2h,020h,0f1h,042h,0e9h,004h,0eah,00ah,0dbh,003h,0ebh,001h	; bd50  ..... .B........
	defb 080h,0d2h,091h,0eah,002h,091h,0eah,00ah,041h,099h,041h,045h,091h,091h,041h,0ebh	; bd60  ........A.AE..A.
	defb 002h,081h,095h,013h,043h,093h,091h,0eah,002h,091h,0eah,00ah,091h,0d1h,045h,005h	; bd70  ....C.........E.
	defb 0ebh,001h,080h,0d2h,091h,091h,091h,0ebh,004h,070h,08fh,0dch,0eah,002h,083h,0c3h	; bd80  .........p......
	defb 0ffh,0feh,001h,0f8h,028h,0e9h,004h,0eah,00bh,0dbh,003h,0ebh,021h,050h,0d5h,09fh	; bd90  ....(.......!P..
	defb 0ech,0eah,002h,091h,0eah,00bh,0ebh,051h,080h,091h,091h,091h,073h,071h,071h,041h	; bda0  .......Q....sqqA
	defb 071h,073h,073h,073h,05bh,055h,051h,051h,051h,04fh,0ech,0eah,001h,043h,0c3h,0ffh	; bdb0  qsss[UQQQO...C..
	defb 0feh,001h,0eeh,001h,0f2h,020h,0f1h,042h,0f8h,00bh,0e9h,004h,0eah,006h,0ebh,001h	; bdc0  ..... .B........
	defb 010h,0d1h,043h,0eah,001h,041h,0eah,006h,0d2h,091h,0d1h,049h,011h,011h,0d2h,0b1h	; bdd0  ..C..A.....I....
	defb 091h,0d1h,041h,041h,0d2h,091h,0d1h,045h,0d2h,093h,0b3h,0d1h,013h,041h,0eah,002h	; bde0  ..AA...E.....A..
	defb 041h,0eah,006h,041h,095h,075h,021h,021h,021h,04dh,0dch,0eah,002h,043h,0c3h,0ffh	; bdf0  A..A.u!!!M...C..
	defb 0feh,001h,0f8h,002h,0f2h,020h,0f1h,042h,0e9h,004h,0eah,00ah,0dbh,002h,0ebh,001h	; be00  ..... .B........
	defb 080h,0d1h,011h,0eah,002h,011h,0eah,00ah,0d2h,011h,0d1h,019h,0ebh,001h,080h,0d2h	; be10  ................
	defb 091h,0eeh,001h,041h,041h,041h,0efh,0d1h,011h,011h,0d2h,011h,0ebh,002h,081h,0d1h	; be20  ...AAA..........
	defb 015h,0d2h,043h,013h,043h,051h,0eah,002h,051h,0eah,00ah,051h,0d1h,005h,0d2h,095h	; be30  ..C.CQ..Q..Q....
	defb 0ebh,001h,080h,051h,051h,051h,0ebh,004h,070h,0bfh,0dch,0eah,002h,0b3h,0c3h,0ffh	; be40  ...QQQ..p.......
	defb 0feh,001h,0f8h,015h,0f2h,020h,0f1h,042h,0e9h,009h,0eah,00ch,0dbh,001h,0ddh,026h	; be50  ..... .B.......&
	defb 032h,0d1h,043h,000h,040h,073h,050h,040h,052h,002h,002h,0e9h,00ah,0d2h,0a0h,050h	; be60  2.C.@sP@R......P
	defb 020h,045h,0ech,0eah,001h,041h,0ffh,0feh,001h,0f8h,059h,0f2h,020h,0f1h,042h,0e9h	; be70   E...A....Y. .B.
	defb 009h,0eah,009h,0dbh,001h,0ebh,005h,070h,0ddh,016h,032h,0d2h,073h,040h,070h,0a3h	; be80  .......p..2.s@p.
	defb 0a0h,0a0h,092h,052h,032h,0e9h,00ah,050h,020h,0d3h,0a0h,0d3h,005h,0ech,0eah,001h	; be90  ...R2..P .......
	defb 001h,0ffh,0feh,001h,0e9h,009h,0f8h,023h,0eah,00ch,0dbh,002h,0ddh,014h,032h,0d4h	; bea0  .......#......2.
	defb 000h,000h,000h,0ebh,025h,060h,0eah,00ah,0d3h,001h,0ech,0eah,003h,000h,0ddh,014h	; beb0  ....%`..........
	defb 032h,0eah,00ch,0d5h,0a0h,0a0h,0a0h,0ebh,025h,060h,0eah,00ah,0d4h,0a1h,0ech,0eah	; bec0  2.......%`......
	defb 003h,0a0h,0ddh,014h,032h,0eah,00ch,0d5h,090h,090h,090h,0ddh,006h,042h,0d4h,092h	; bed0  ....2........B..
	defb 082h,0e9h,00ah,0a2h,0ebh,005h,070h,0eah,00ah,0d4h,075h,0ech,0eah,001h,071h,0ffh	; bee0  ......p...u...q.
	defb 0feh,001h,0f8h,01dh,0f2h,020h,0f1h,041h,0e9h,009h,0eah,009h,0dbh,002h,0ddh,016h	; bef0  ..... .A........
	defb 032h,0d2h,043h,000h,040h,073h,050h,040h,052h,0eah,008h,002h,002h,0e9h,00ah,0eah	; bf00  2.C.@sP@R.......
	defb 009h,0d3h,0a0h,050h,020h,045h,0ech,0eah,001h,041h,0ffh,0feh,001h,0f8h,015h,0f2h	; bf10  ...P E...A......
	defb 020h,0f1h,042h,0e9h,009h,0eah,00ah,0dbh,002h,0ebh,005h,070h,0d1h,003h,0d2h,070h	; bf20   .B........p...p
	defb 0d1h,000h,043h,020h,020h,002h,0d2h,092h,082h,0e9h,00ah,0d2h,020h,0d3h,0a0h,050h	; bf30  ..C  ....... ..P
	defb 0d3h,075h,0ech,0eah,001h,071h,0ffh,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bf40  .u...q..........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bf50  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bf60  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bf70  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bf80  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bf90  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bfa0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bfb0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bfc0  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bfd0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bfe0  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bff0  ................
