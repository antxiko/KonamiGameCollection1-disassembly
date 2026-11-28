; ==========================================================================
; Konami Game Collection - vol1_d1 - scc_j2 (se ejecuta en 0x4000)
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
; =====  La imagen del cartucho de sonido de Yie Ar Kung-Fu (sectores 0x1C0-0x1FF, bancos 0-3 en 0x4000)  =====
; ----------------------------------------------------------------------
entrada_inicio:		; tabla de entradas: 0x4000 arranque, 0x4003 orden de sonido, 0x4006 un cuadro, 0x4009 la otra orden (aqui la misma)
	jp L_400D		;4000
entrada_suena:		; -> suena (A = el sonido); la llama el gancho (suena_scc)
	jp L_41EB		;4003
entrada_cuadro:		; -> cuadro; la llama el gancho cada cuadro (motor_scc)
	jp cuadro		;4006
entrada_suena_2:		; -> suena, igual que 0x4003
	jp L_41EB		;4009

; ----------------------------------------------------------------------
; DATOS ret_suelto: un `ret` al que no se llega (ni el trazado ni la
;   ejecucion), entre la tabla de entradas y el arranque (0x400D)
;   0x400c..0x400d  (1 bytes)
DATA_ret_suelto:
	defb 0c9h	; 400c

; ======================================================================
; CODIGO 0x400d..0x41df  (466 bytes)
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
	ld a,0bfh		;4023
	ld (0d298h),a		;4025
	ld e,a			;4028
	ld a,007h		;4029   ; registro 7
	jp 00093h		;402b   ; BIOS WRTPSG - Writes data to PSG-register
cuadro:		; un cuadro: los efectos por el PSG; si hay una musica pedida (0xD2BC), la empieza; y la musica por el SCC
	call efectos		;402e   ; los efectos del PSG
	ld a,(0d2bch)		;4031   ; 0xD2BC: hay musica pedida?
	or a			;4034
	jp z,L_4042		;4035   ; no
	xor a			;4038   ; se atiende...
	ld (0d2bch),a		;4039   ; ...0xD2BC a cero
	ld a,(0d2bdh)		;403c   ; la musica pedida (0xD2BD)
	call empieza_musica		;403f   ; la empieza
L_4042:
	jp L_4362		;4042   ; la musica, un cuadro

; ----------------------------------------------------------------------
; -----  Los efectos por el PSG (3 canales de 14 bytes en 0xE018; registro 7 en 0xE03C)  -----
; ----------------------------------------------------------------------
repite:		; orden 0xFE: repite el tramo (ix+9 cuenta las vueltas; el byte siguiente, cuantas; detras, la direccion)
	inc hl			;4045
	ld a,(ix+009h)		;4046   ; las dadas
	inc a			;4049   ; una mas
	cp (hl)			;404a   ; ya estan todas
	jp z,calla_el_canal		;404b   ; Si coinciden, la orden de repetir se salta
	jp m,mira_si_toca_cambiar_de_melodia_si_no		;404e   ; Por debajo, se deja como estaba
	dec a			;4051
mira_si_toca_cambiar_de_melodia_si_no:		; Dentro de mira_si_toca_cambiar_de_melodia
	ex af,af'			;4052
	ld a,(ix+002h)		;4053   ; La altura nueva
	or a			;4056
	jp m,L_4061		;4057
	push bc			;405a
	ld d,001h		;405b   ; D = 1: esta vez si se mira la prioridad
	call REPARTE_EL_EFECTO		;405d
	pop bc			;4060
L_4061:
	ex af,af'			;4061
	ld (ix+009h),a		;4062   ; Y se guarda en el canal
	ret			;4065
mezclador:		; el bit del canal (C) en el registro 7 del PSG: D = 0 lo enciende (lo pone a 0), D = 1 lo apaga
	ld a,(0e03ch)		;4066   ; el registro 7 como esta
	ld e,a			;4069
	ld a,c			;406a   ; C = el registro de tono alto (1, 3, 5)
	cp 001h		;406b   ; el canal 1 se queda como esta...
	jr z,enciende_o_apaga_el_tono_si_no		;406d
	dec a			;406f   ; el numero del canal (0, 2, 4)
enciende_o_apaga_el_tono_si_no:		; Dentro de enciende_o_apaga_el_tono
	rlca			;4070   ; tres mas alla: el bit del ruido
	rlca			;4071
	rlca			;4072
	dec d			;4073   ; D = 1?
	jr z,enciende_o_apaga_el_tono_si_no_2		;4074
	cpl			;4076   ; D = 0: el bit a cero
	and e			;4077
	jr pon_mezclador		;4078
enciende_o_apaga_el_tono_si_no_2:		; Dentro de enciende_o_apaga_el_tono
	or e			;407a   ; D = 1: el bit a uno
pon_mezclador:		; el registro 7 = A (y su copia en 0xE03C)
	ld (0e03ch),a		;407b   ; la copia, guardada
	ld e,a			;407e
	ld a,007h		;407f   ; registro 7
	jp 00093h		;4081   ; BIOS WRTPSG - Writes data to PSG-register
efectos:		; una vez por cuadro: los tres canales de efectos
	ld a,(0e03ch)		;4084   ; el registro 7, otra vez
	call pon_mezclador		;4087
	ld c,001h		;408a   ; C = 1: el tono alto del canal A
	ld ix,0e018h		;408c   ; el canal A
	exx			;4090   ; los de recambio: B y DE
	ld b,003h		;4091   ; 3 canales
	ld de,0000ch		;4093   ; doce bytes por canal
VUELTA_DE_UN_CANAL:		; Con el estado a cero, ese canal esta callado
	exx			;4096
	ld a,(ix+002h)		;4097   ; el numero de sonido: cero es canal libre
	or a			;409a
	call nz,canal		;409b   ; con algo, se toca
	inc c			;409e   ; el registro del canal siguiente
	inc c			;409f
	exx			;40a0
	add ix,de		;40a1   ; IX + 14
	djnz VUELTA_DE_UN_CANAL		;40a3   ; los 3
	ret			;40a5
canal:		; un canal: bit 6 del efecto a cero, el tono encendido; luego como canal_sigue
	bit 6,a		;40a6   ; El bit 6 dice que ese canal es el del ruido
	ld d,001h		;40a8   ; D = 1: apagar (el bit del ruido)
	call z,mezclador		;40aa
	ld a,(ix+002h)		;40ad   ; la melodia otra vez
	or a			;40b0
	jp m,caida		;40b1   ; bit 7: con caida
	dec (ix+000h)		;40b4   ; la cuenta
	ret nz			;40b7   ; aun suena la nota
lee_orden:		; la orden siguiente del canal: 0xFE repite, 0xFF fin, 0x20 envolvente, 0x2x duracion, 0x1x ruido, el resto nota
	ld l,(ix+003h)		;40b8   ; la posicion
	ld h,(ix+004h)		;40bb   ; ...y el alto
	ld a,(hl)			;40be   ; la orden
	cp 0feh		;40bf   ; 0xFE: repetir
	jp z,repite		;40c1
	jr nc,calla_el_canal		;40c4   ; y de ahi para arriba, se cierra
	bit 7,(ix+002h)		;40c6   ; Con el bit 7 del estado, las ordenes son las de 0x4158
	jp nz,orden_caida		;40ca
	and 0f0h		;40cd   ; el nibble alto de la orden
	cp 020h		;40cf   ; 0x2N: N es lo que dura la nota
	jr nz,mira_si_hay_envolvente		;40d1
	ld a,(hl)			;40d3
	and 00fh		;40d4
	ld (ix+001h),a		;40d6   ; que se guarda en el +1
	inc hl			;40d9
mira_si_hay_envolvente:		; El 0x1- escribe los cinco bits bajos en el registro 6 del PSG -el del ruido- y enciende el tono
	ld a,(hl)			;40da
	and 0f0h		;40db   ; el nibble alto
	cp 010h		;40dd   ; 0x1N: el registro 6 del PSG, el periodo del ruido
	jr nz,la_nota		;40df
	ld a,(hl)			;40e1
	and 01fh		;40e2   ; ...deja cinco bits...
	ld e,a			;40e4
	ld a,006h		;40e5   ; registro 6: el periodo del ruido
	call 00093h		;40e7   ; BIOS WRTPSG - Writes data to PSG-register
	ld d,000h		;40ea   ; D = 0: el ruido encendido
	call mezclador		;40ec   ; Y el ruido abre su canal
	inc hl			;40ef
la_nota:		; El nibble alto es el volumen y el bajo, con el byte siguiente, la nota. Guarda por donde va y calcula el divisor
	ld a,(hl)			;40f0   ; la orden siguiente
	and 0f0h		;40f1   ; la nota: nibble alto el volumen...
	ld b,a			;40f3
	xor (hl)			;40f4   ; ...nibble bajo el periodo alto
	ld d,a			;40f5
	inc hl			;40f6
	ld e,(hl)			;40f7   ; y el periodo bajo
	inc hl			;40f8
	ld (ix+003h),l		;40f9   ; el puntero, ya adelantado
	ld (ix+004h),h		;40fc
	ex de,hl			;40ff   ; HL = el periodo
	call ESCRIBE_EL_PERIODO		;4100   ; al PSG
	ld a,b			;4103   ; el volumen...
	rrca			;4104   ; el volumen baja a los cuatro bits de abajo
	rrca			;4105
	rrca			;4106
	rrca			;4107
GUARDA_LA_DURACION:		; Deja lo que dura la nota en el contador, y tres mas en la cuenta del apagado
	ld h,a			;4108   ; H = el volumen
	ld a,(ix+001h)		;4109   ; la duracion...
	ld (ix+000h),a		;410c   ; ...a la cuenta
	add a,002h		;410f   ; y dos mas, al volumen
	ld (ix+008h),a		;4111
	ld a,(ix+002h)		;4114   ; con caida?
	or a			;4117
	jp m,volumen_0		;4118
	jr pon_volumen		;411b
calla_el_canal:		; El 0xFF de fin: borra el numero de sonido, con lo que el canal queda libre, y pone el volumen a cero.
	xor a			;411d   ; el canal queda libre
	ld (ix+009h),a		;411e   ; el bucle, a cero
	ld d,001h		;4121   ; D a uno: el canal se cierra
	call mezclador		;4123
	xor a			;4126
	ld (ix+002h),a		;4127   ; Y el estado a cero: el canal queda libre
	ld h,a			;412a   ; volumen 0
	jr pon_volumen		;412b
caida:		; efectos con caida: cuando acaba la nota, la siguiente; si no, baja el volumen uno de cada dos cuadros hasta 3 cuadros del final
	dec (ix+000h)		;412d   ; la cuenta
	jp z,lee_orden		;4130   ; acabo: la siguiente
	dec (ix+008h)		;4133   ; la cuenta de la caida
	ld a,(ix+008h)		;4136
	cp (ix+000h)		;4139   ; llega a la de la nota?
	jr nz,apaga_poco_a_poco_si_no		;413c
	cp 005h		;413e   ; por debajo de 5, no se baja mas
	jr c,baja_el_volumen_de_verdad		;4140
	ret			;4142   ; ...no baja
apaga_poco_a_poco_si_no:		; Dentro de apaga_poco_a_poco
	dec (ix+008h)		;4143   ; otra menos
baja_el_volumen_de_verdad:		; El byte 7 es el volumen que se manda al PSG; con el en negativo ya no se toca
	ld a,(ix+007h)		;4146   ; el volumen
	dec a			;4149   ; uno menos
	ret m			;414a   ; por debajo de 0: nada
	ld (ix+007h),a		;414b   ; guardado
volumen_0:		; volumen 0
	xor a			;414e
	ld h,a			;414f   ; y ese es el que va al PSG
pon_volumen:		; el volumen H al canal (registro 8 + el canal)
	ld a,c			;4150   ; el canal (1, 3, 5)...
	rrca			;4151   ; ...a 0, 1, 2
	add a,088h		;4152   ; + 8: el registro de volumen
	ld e,h			;4154   ; el volumen
	jp 00093h		;4155   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG
orden_caida:		; las ordenes de los efectos con caida: 0xDx la unidad de duracion, 0xFx el volumen, 0xEx (bit 3) desafina o la octava, y la nota
	ld a,(hl)			;4158
	and 0f0h		;4159   ; el nibble alto
	cp 0d0h		;415b   ; 0xDx: la unidad de duracion
	ld a,(hl)			;415d
	jr nz,mira_si_hay_decaimiento		;415e
	and 00fh		;4160   ; x
	ld (ix+00ah),a		;4162   ; +10
	inc hl			;4165   ; la orden siguiente
	ld a,(hl)			;4166
mira_si_hay_decaimiento:		; El 0xF- deja su nibble bajo en el byte 6
	cp 0f0h		;4167   ; 0xFx: el volumen
	jr c,mira_si_hay_octava		;4169
	and 00fh		;416b
	ld (ix+006h),a		;416d   ; +6
	inc hl			;4170
	ld a,(hl)			;4171
mira_si_hay_octava:		; El 0xE- con el bit 3 puesto va al byte 11 y vuelve a empezar; sin el, es la octava y va al byte 5
	cp 0e0h		;4172   ; 0xEx
	jr c,ALTURA_DE_LA_NOTA		;4174
	and 00fh		;4176   ; El nibble bajo de la orden
	bit 3,a		;4178   ; bit 3 a uno...
	jr z,mira_si_hay_octava_si_no		;417a
	ld (ix+00bh),a		;417c   ; ...al byte 11, el medio tono
	inc hl			;417f
	jr orden_caida		;4180   ; otra orden
mira_si_hay_octava_si_no:		; Dentro de mira_si_hay_octava
	ld (ix+005h),a		;4182   ; si no, +5: la octava
	inc hl			;4185
	ld a,(hl)			;4186
ALTURA_DE_LA_NOTA:		; La nota por el desafine, sumandolo tantas veces como diga el nibble bajo
	and 00fh		;4187   ; la nota: nibble bajo, cuantas unidades dura
	ld b,a			;4189   ; las veces
	ld a,(ix+00ah)		;418a   ; la unidad
	jr z,ELIGE_EL_VOLUMEN		;418d   ; 0: una
la_duracion_de_la_nota_otra_vuelta:		; Dentro de la_duracion_de_la_nota
	add a,(ix+00ah)		;418f   ; por n
	djnz la_duracion_de_la_nota_otra_vuelta		;4192
ELIGE_EL_VOLUMEN:		; Guarda la nota, avanza el flujo y saca el volumen: con 0xC0 el de fondo o el del contador
	ld (ix+001h),a		;4194   ; +1: la duracion
la_nota_y_su_volumen:		; El nibble alto del byte siguiente es la nota; menos 0x0c da el volumen de partida, y si no sale cero se usa el decaimiento del byte 6
	ld a,(hl)			;4197
	inc hl			;4198   ; por donde se ha quedado
	ld (ix+003h),l		;4199
	ld (ix+004h),h		;419c
	and 0f0h		;419f   ; nibble alto: la nota (0-11; 12 silencio)
	rrca			;41a1
	rrca			;41a2
	rrca			;41a3
	rrca			;41a4
	ld b,a			;41a5
	sub 00ch		;41a6   ; 12: silencio, volumen 0
	ld (ix+007h),a		;41a8   ; al byte 7, el volumen que va al PSG
	jr z,calcula_el_divisor		;41ab
	ld a,(ix+006h)		;41ad   ; si no, el volumen
PERIODO_DE_LA_NOTA:		; Del indice sale el periodo de 0x41DF, se baja tantas octavas como diga la octava y se escribe en el PSG
	ld (ix+007h),a		;41b0   ; +7: el de ahora
calcula_el_divisor:		; La tabla de 0x41DF da el divisor de la nota mas aguda, y el byte 5 lo DUPLICA una vez por octava. El byte 11, si esta puesto, le suma uno
	call GUARDA_LA_DURACION		;41b3   ; la duracion y el volumen al PSG
	ld a,b			;41b6
	ld hl,041dfh		;41b7   ; el periodo de la nota (0x41DF)
	add a,l			;41ba
	ld l,a			;41bb
	jp nc,L_41C0		;41bc
	inc h			;41bf
L_41C0:
	ld l,(hl)			;41c0   ; ...a HL
	ld h,000h		;41c1
	ld a,(ix+005h)		;41c3   ; la octava
	or a			;41c6   ; 0: la mas alta
	jr z,ESCRIBE_EL_PERIODO		;41c7
	ld b,a			;41c9
BAJA_UNA_OCTAVA:		; Doblar el periodo es bajar una octava
	add hl,hl			;41ca   ; el periodo por 2, una vez por octava
	djnz BAJA_UNA_OCTAVA		;41cb
	ld a,(ix+00bh)		;41cd   ; Y el desafine suma uno al periodo
	or a			;41d0
	jr z,ESCRIBE_EL_PERIODO		;41d1
	inc hl			;41d3   ; periodo + 1
ESCRIBE_EL_PERIODO:		; Los dos registros del canal: primero el alto y luego el bajo
	ld a,c			;41d4   ; el registro alto
	ld e,h			;41d5   ; el byte alto del divisor
	call 00093h		;41d6   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG
	ld a,c			;41d9   ; el registro bajo
	dec a			;41da
	ld e,l			;41db
	jp 00093h		;41dc   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG

; ----------------------------------------------------------------------
; DATOS notas_psg: el periodo de las 12 notas de la octava mas alta (se dobla
;   una vez por octava)
;   0x41df..0x41eb  (12 bytes)
DATA_notas_psg:
	defb 06ah,064h,05fh,059h,054h,050h,04bh,047h,043h,03fh	; 41df  jd_YTPKGC?
	defb 03ch,038h	; 41e9

; ======================================================================
; CODIGO 0x41eb..0x4326  (315 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; -----  La orden de sonido  -----
; ----------------------------------------------------------------------
L_41EB:
	di			;41eb
	push hl			;41ec
	push de			;41ed
	push bc			;41ee
	push af			;41ef
	ld d,000h		;41f0
	call REPARTE_EL_EFECTO		;41f2   ; pide el sonido A
	pop af			;41f5   ; Se recupera todo y se vuelve a abrir
	pop bc			;41f6
	pop de			;41f7
	pop hl			;41f8
	ei			;41f9   ; y otra vez abiertas
	ret			;41fa
REPARTE_EL_EFECTO:		; Segun el numero, el efecto ocupa uno, dos o tres canales, y no pisa a otro de mas peso
	ld c,a			;41fb
	ld b,002h		;41fc   ; Dos canales por defecto
	ld hl,0e01ah		;41fe
	and 03fh		;4201
	cp 008h		;4203
	jr c,L_420E		;4205
	cp 00ch		;4207
	jr c,L_4212		;4209
	inc b			;420b
	jr L_4212		;420c
L_420E:
	dec b			;420e
	ld hl,0e032h		;420f
L_4212:
	dec d			;4212
	jr z,L_421F		;4213
SOLO_SI_PESA_MAS:		; Los seis bits bajos son el peso: si el que suena pesa mas, el nuevo no entra
	ld a,(hl)			;4215
	and 03fh		;4216   ; Los seis bits bajos del que ya suena
	ld e,a			;4218
	ld a,c			;4219
	and 03fh		;421a
	cp e			;421c   ; Si ese pesa mas, el nuevo no entra
	ret c			;421d
	ret z			;421e
L_421F:
	and 03fh		;421f   ; sin los bits 6 y 7
	add a,a			;4221   ; 2 bytes por canal
	ld de,0636dh		;4222   ; la tabla de los efectos
	add a,e			;4225
	ld e,a			;4226
	jp nc,L_422B		;4227
	inc d			;422a
L_422B:
	dec hl			;422b   ; HL = +0 del canal
	dec hl			;422c
MONTA_UN_CANAL:		; Los cinco bytes de arranque de un canal
	ld (hl),001h		;422d   ; +0: cuenta 1 (empieza ya)
	inc hl			;422f
	ld (hl),001h		;4230   ; +1: duracion 1
	inc hl			;4232
	ld (hl),c			;4233   ; +2: el sonido
	inc hl			;4234
	ld a,(de)			;4235   ; +3 y +4: la direccion de sus ordenes
	ld (hl),a			;4236
	inc hl			;4237
	inc de			;4238
	ld a,(de)			;4239
	ld (hl),a			;423a
	ld a,008h		;423b   ; Ocho mas: el primer byte del canal siguiente
	add a,l			;423d
	ld l,a			;423e
	inc de			;423f
	djnz MONTA_UN_CANAL		;4240
	ld a,c			;4242
	cp 04ch		;4243
	jp nz,L_424A		;4245
	ld a,092h		;4248
L_424A:
	bit 7,a		;424a   ; bit 7: musica
	jp z,L_4259		;424c   ; si no, ya esta
	and 07fh		;424f   ; el numero de la musica
	ld (0d2bdh),a		;4251   ; 0xD2BD
	ld a,001h		;4254   ; 0xD2BC = 1: pedida
	ld (0d2bch),a		;4256
L_4259:
	ret			;4259
empieza_musica:		; A = la musica: copia su cabecera (18 bytes, tabla 0x543D) a 0xD282 y pone en marcha los canales que marca su primer byte (bit 7 el canal 0xD000 ... bit 0 el 0xD1C0)
	ld c,a			;425a
	ld hl,0d281h		;425b   ; 0xD281: la musica
	ld (hl),c			;425e   ; el sonido que arranca
	ld hl,0543dh		;425f   ; la tabla de las musicas
	ld a,c			;4262   ; 2 bytes por musica
	add a,c			;4263
	ld e,a			;4264
	ld d,000h		;4265
	add hl,de			;4267
	ld e,(hl)			;4268   ; la direccion de su cabecera
	inc hl			;4269
	ld d,(hl)			;426a
	ex de,hl			;426b   ; HL = la cabecera
	ld de,0d282h		;426c   ; a 0xD282
	ld bc,00012h		;426f   ; 18 bytes: los canales, la prioridad y 8 direcciones
	ldir		;4272
	ld ix,0d284h		;4274   ; IX = la primera direccion
	ld hl,0d282h		;4278   ; bit 7: el canal 0xD000
	bit 7,(hl)		;427b   ; bit 7: el canal 1 (0xD000)
	jr z,L_428B		;427d
	inc hl			;427f   ; la prioridad
	ld a,(hl)			;4280
	ld hl,0d001h		;4281   ; el canal
	call pon_canal		;4284   ; lo pone en marcha
	inc ix		;4287   ; la direccion siguiente
	inc ix		;4289
L_428B:
	ld hl,0d282h		;428b   ; bit 6: el canal 0xD040
	bit 6,(hl)		;428e   ; bit 6: el canal 2 (0xD040)
	jr z,L_429E		;4290
	inc hl			;4292
	ld a,(hl)			;4293
	ld hl,0d041h		;4294
	call pon_canal		;4297   ; canal_nuevo: si la prioridad A no es menor que la del canal (HL), el canal toma el sonido: su prioridad, su numero, la partitura de IX y los 60 bytes de arranque de 0x4326
	inc ix		;429a
	inc ix		;429c
L_429E:
	ld hl,0d282h		;429e   ; bit 5: el canal 0xD080
	bit 5,(hl)		;42a1
	jr z,L_42B1		;42a3
	inc hl			;42a5
	ld a,(hl)			;42a6
	ld hl,0d081h		;42a7
	call pon_canal		;42aa   ; canal_nuevo: si la prioridad A no es menor que la del canal (HL), el canal toma el sonido: su prioridad, su numero, la partitura de IX y los 60 bytes de arranque de 0x4326
	inc ix		;42ad
	inc ix		;42af
L_42B1:
	ld hl,0d282h		;42b1   ; bit 4: el canal 0xD0C0
	bit 4,(hl)		;42b4   ; bit 4: el canal 4 (0xD0C0)
	jr z,L_42C4		;42b6
	inc hl			;42b8
	ld a,(hl)			;42b9
	ld hl,0d0c1h		;42ba
	call pon_canal		;42bd   ; canal_nuevo: si la prioridad A no es menor que la del canal (HL), el canal toma el sonido: su prioridad, su numero, la partitura de IX y los 60 bytes de arranque de 0x4326
	inc ix		;42c0
	inc ix		;42c2
L_42C4:
	ld hl,0d282h		;42c4   ; bit 3: el canal 0xD100
	bit 3,(hl)		;42c7   ; bit 3: el canal 5 (0xD100)
	jr z,L_42D7		;42c9
	inc hl			;42cb
	ld a,(hl)			;42cc
	ld hl,0d101h		;42cd
	call pon_canal		;42d0   ; canal_nuevo: si la prioridad A no es menor que la del canal (HL), el canal toma el sonido: su prioridad, su numero, la partitura de IX y los 60 bytes de arranque de 0x4326
	inc ix		;42d3
	inc ix		;42d5
L_42D7:
	ld hl,0d282h		;42d7   ; bit 2: el canal 0xD140
	bit 2,(hl)		;42da
	jr z,L_42EA		;42dc
	inc hl			;42de
	ld a,(hl)			;42df
	ld hl,0d141h		;42e0
	call pon_canal		;42e3   ; canal_nuevo: si la prioridad A no es menor que la del canal (HL), el canal toma el sonido: su prioridad, su numero, la partitura de IX y los 60 bytes de arranque de 0x4326
	inc ix		;42e6
	inc ix		;42e8
L_42EA:
	ld hl,0d282h		;42ea   ; bit 1: el canal 0xD180
	bit 1,(hl)		;42ed
	jr z,L_42FD		;42ef
	inc hl			;42f1
	ld a,(hl)			;42f2
	ld hl,0d181h		;42f3
	call pon_canal		;42f6   ; canal_nuevo: si la prioridad A no es menor que la del canal (HL), el canal toma el sonido: su prioridad, su numero, la partitura de IX y los 60 bytes de arranque de 0x4326
	inc ix		;42f9
	inc ix		;42fb
L_42FD:
	ld hl,0d282h		;42fd   ; bit 0: el canal 0xD1C0
	bit 0,(hl)		;4300
	ret z			;4302
	inc hl			;4303
	ld a,(hl)			;4304
	ld hl,0d1c1h		;4305
pon_canal:		; el canal HL (+1) con la prioridad A: si la que tiene es mayor, nada; si no, la musica, la prioridad, la direccion (IX) y el resto como en 0x4326
	ld b,(hl)			;4308   ; la prioridad de ahora
	ex de,hl			;4309   ; DE = el canal + 1
	ld (de),a			;430a   ; +1: la prioridad
	dec de			;430b   ; el byte de antes...
	ld hl,0d281h		;430c   ; la musica...
	ld a,(hl)			;430f   ; ...el numero de sonido
	ld (de),a			;4310   ; ...+0
	inc de			;4311   ; el canal + 2
	inc de			;4312
	ld a,(ix+000h)		;4313   ; +2 y +3: la direccion de sus notas
	ld (de),a			;4316
	inc de			;4317
	ld a,(ix+001h)		;4318   ; alto
	ld (de),a			;431b
	inc de			;431c
	ld hl,04326h		;431d   ; el resto del canal...
	ld bc,0003ch		;4320   ; ...60 bytes
	ldir		;4323
	ret			;4325

; ----------------------------------------------------------------------
; DATOS canal_inicial: como empieza un canal: los 60 bytes de +4 a +0x3F
;   0x4326..0x4362  (60 bytes)
DATA_canal_inicial:
	defb 001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 4326  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 4336  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 4346  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 4356  ............

; ======================================================================
; CODIGO 0x4362..0x448f  (301 bytes)
; ======================================================================


L_4362:
	ld hl,0d280h		;4362   ; 0xD280: como va la musica
	bit 1,(hl)		;4365   ; bit 1: solo un canal
	jp nz,solo_un_canal		;4367
	ld a,(0d280h)		;436a   ; en pausa...
	bit 0,a		;436d   ; bit 0...
	call nz,L_4B23		;436f   ; ...0x4B23
	ld a,001h		;4372   ; el canal 1...
	ld (0d299h),a		;4374   ; guarda el bit del canal que se esta tocando
	ld ix,0d000h		;4377   ; ...0xD000
	call canal_nada		;437b   ; (los tres primeros no hacen nada: 0x43DE es un ret)
	ld a,002h		;437e   ; el canal 2: 0xD040
	ld (0d299h),a		;4380   ; guarda el bit del canal que se esta tocando
	ld ix,0d040h		;4383
	call canal_nada		;4387   ; canal_del_cuadro: si el canal suena, un paso (0x43F7)
	ld a,004h		;438a   ; el canal 4: 0xD080
	ld (0d299h),a		;438c   ; guarda el bit del canal que se esta tocando
	ld ix,0d080h		;438f
	call canal_nada		;4393   ; canal_del_cuadro: si el canal suena, un paso (0x43F7)
	ld a,008h		;4396   ; el canal 8: 0xD0C0, el primero del SCC
	ld (0d299h),a		;4398   ; guarda el bit del canal que se esta tocando
	ld ix,0d0c0h		;439b
	call canal_musica		;439f   ; un cuadro del canal
	ld a,010h		;43a2   ; 0x10: 0xD100
	ld (0d299h),a		;43a4   ; guarda el bit del canal que se esta tocando
	ld ix,0d100h		;43a7
	call canal_musica		;43ab   ; canal_del_cuadro: si el canal suena, un paso (0x43F7)
	ld a,020h		;43ae   ; 0x20: 0xD140
	ld (0d299h),a		;43b0   ; guarda el bit del canal que se esta tocando
	ld ix,0d140h		;43b3
	call canal_musica		;43b7   ; canal_del_cuadro: si el canal suena, un paso (0x43F7)
	ld a,040h		;43ba   ; 0x40: 0xD180
	ld (0d299h),a		;43bc   ; guarda el bit del canal que se esta tocando
	ld ix,0d180h		;43bf
	call canal_musica		;43c3   ; canal_del_cuadro: si el canal suena, un paso (0x43F7)
	ld a,080h		;43c6   ; 0x80: 0xD1C0
	ld (0d299h),a		;43c8   ; guarda el bit del canal que se esta tocando
	ld ix,0d1c0h		;43cb
	call canal_musica		;43cf   ; canal_del_cuadro: si el canal suena, un paso (0x43F7)
	call L_501C		;43d2   ; todo al SCC
	ret			;43d5
canal_musica:		; si el canal tiene musica (+0), un cuadro suyo
	ld a,(ix+000h)		;43d6   ; lee el sonido del canal (0: callado; 0x4310)
	or a			;43d9   ; 0: parado
	call nz,cuadro_canal		;43da
	ret			;43dd
canal_nada:		; `ret`: los canales 0xD000, 0xD040 y 0xD080 no suenan en esta imagen
	ret			;43de
solo_un_canal:		; 0xD280 con el bit 1: solo el canal 0xD0C0, el registro de canales del SCC a 0xBF y la salida
	ld a,008h		;43df   ; el canal 8
	ld (0d299h),a		;43e1   ; guarda el bit del canal que se esta tocando
	ld ix,0d0c0h		;43e4
	call canal_musica		;43e8   ; canal_del_cuadro: si el canal suena, un paso (0x43F7)
	ld a,0bfh		;43eb   ; 0xBF
	ld (0d298h),a		;43ed   ; a 0xD298
	call L_4CC7		;43f0   ; sin_envolvente_psg: 0xD29C = 0 y el canal sin envolvente
	call L_501C		;43f3   ; todo al SCC
	ret			;43f6
cuadro_canal:		; la cuenta de la nota (+4); al acabar, lee las ordenes desde +2/+3
	dec (ix+004h)		;43f7   ; la cuenta
	jp nz,efectos_nota		;43fa   ; aun suena: los efectos de la nota
	ld l,(ix+002h)		;43fd   ; la posicion
	ld h,(ix+003h)		;4400   ; lee por donde va la partitura (alto)
lee_musica:		; 0xFF fin, 0xD0-0xFE una orden (tablas 0x4BF5 y 0x4EBF); si no, la nota segun el modo (+9: bit 0 normal, bit 1, bits 2-4)
	ld a,(hl)			;4403   ; el byte de la partitura
	cp 0ffh		;4404   ; 0xFF: fin
	jp z,para_canal		;4406   ; calla_canal: calla el canal IX
	cp 0d0h		;4409   ; 0xD0 en adelante: orden
	jr c,L_4414		;440b
	call orden		;440d
	inc hl			;4410   ; la siguiente
	jp lee_musica		;4411
L_4414:
	bit 0,(ix+009h)		;4414   ; +9 bit 0
	jp nz,nota		;4418   ; bit 0: el PSG con la nota en la cifra alta
	bit 1,(ix+009h)		;441b   ; +9 bit 1
	jp nz,nota_modo_1		;441f   ; nota_scc: la nota del SCC segun IX+0D: 0 un silencio, 1 solo el volumen, 2 nota y volumen, 3 nota sola
	ld a,(ix+009h)		;4422   ; +9 bits 2-4
	and 01ch		;4425
	jp nz,nota_bateria		;4427   ; nota_bateria: la bateria: su guion segun la octava (0x454C) y su primera nota
	ret			;442a   ; ninguno: no lee
nota:		; nibble bajo: la duracion en unidades (+0x14); nibble alto: la nota (0-11), o 12 en adelante silencio
	ld a,(hl)			;442b   ; la cifra baja: la duracion
	and 00fh		;442c
	ld b,a			;442e
	ld a,(ix+014h)		;442f   ; la unidad
	jr z,L_4438		;4432   ; 0: una
	ld e,a			;4434   ; duracion x tempo, con el acarreo al byte alto
L_4435:
	add a,e			;4435   ; por n
	djnz L_4435		;4436
L_4438:
	ld (ix+004h),a		;4438   ; +4: la cuenta
	ld a,(hl)			;443b   ; la cifra alta: la nota
	and 0f0h		;443c   ; la nota...
	rrca			;443e
	rrca			;443f
	rrca			;4440
	rrca			;4441
	call avanza_m		;4442   ; guarda la posicion
	bit 7,(ix+009h)		;4445   ; +9 bit 7: solo la duracion
	ret nz			;4449   ; con el bit 7 (una lista) no hay periodo
	cp 00ch		;444a   ; 12 en adelante: silencio
	jr nc,silencio		;444c
	ld hl,0448fh		;444e   ; el periodo de la nota (0x448F)
	ld e,a			;4451   ; la nota en la tabla
	ld d,000h		;4452
	add hl,de			;4454
	ld l,(hl)			;4455   ; a HL
	ld h,000h		;4456   ; HL = el periodo de la octava mas alta
	ld a,(ix+016h)		;4458   ; +0x16: la octava
	or a			;445b   ; la octava 0: tal cual
	jr z,L_4462		;445c   ; 0: la mas alta
	ld b,a			;445e
L_445F:
	add hl,hl			;445f   ; por 2, una vez por octava
	djnz L_445F		;4460
L_4462:
	ld (ix+010h),l		;4462   ; +0x10 y +0x11: el periodo
	ld (ix+011h),h		;4465   ; guarda el divisor de la nota (alto)
	ld e,(ix+015h)		;4468   ; +0x15: el volumen
	ld a,(0d280h)		;446b   ; 0xD280 bits 0 y 4...
	and 011h		;446e
	call nz,baja_por_fundido		;4470   ; ...0x4B83 lo cambia
	ld (ix+012h),e		;4473   ; +0x12: el volumen de la nota
	ld a,(ix+00dh)		;4476   ; +0x0D: los bits 0-3 a cero...
	and 0f0h		;4479
	ld (ix+00dh),a		;447b   ; guarda las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
	set 1,(ix+00dh)		;447e   ; ...y el bit 1: nota
	call empieza_nota		;4482   ; la nota empieza
	ret			;4485
silencio:		; +0x0D: los bits 0-3 a cero
	ld a,(ix+00dh)		;4486   ; lee las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
	and 0f0h		;4489
	ld (ix+00dh),a		;448b   ; guarda las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
	ret			;448e

; ----------------------------------------------------------------------
; DATOS notas_scc: el periodo de las 12 notas de la octava mas alta en el SCC
;   (y uno mas)
;   0x448f..0x449c  (13 bytes)
DATA_notas_scc:
	defb 06ah,064h,05eh,059h,054h,04fh,04ah,046h,042h,03fh,03bh,038h,035h	; 448f  jd^YTOJFB?.85

; ======================================================================
; CODIGO 0x449c..0x4a24  (1416 bytes)
; ======================================================================


nota_modo_1:		; +9 bit 1: segun +0x0D bits 0-1 (0 solo la duracion; 1 volumen en el nibble bajo; 2-3 con periodo de 12 bits, o solo el bajo, o volumen y periodo alto, segun +0x0E bits 5-6)
	ld a,(ix+00dh)		;449c   ; el SCC: IX+0D & 3
	and 003h		;449f   ; +0x0D bits 0-1
	jr z,L_4506		;44a1   ; 0: solo la duracion
	cp 001h		;44a3   ; 1: volumen
	jr z,L_44DD		;44a5
	ld a,(hl)			;44a7   ; el byte de la nota
	bit 6,(ix+00eh)		;44a8   ; +0x0E bit 6: el byte es el periodo bajo
	jr nz,L_44C9		;44ac
	bit 5,(ix+00eh)		;44ae   ; +0x0E bit 5: volumen y periodo alto
	jr nz,L_44CE		;44b2
	and 0f0h		;44b4   ; nibble alto: el volumen; bajo: el periodo alto
	ld b,a			;44b6
	xor (hl)			;44b7   ; ...la baja el periodo alto
	ld d,a			;44b8
	inc hl			;44b9   ; el periodo bajo
	ld a,(hl)			;44ba   ; y el byte siguiente, el bajo
	ld (ix+010h),a		;44bb   ; +0x10
	ld (ix+011h),d		;44be   ; +0x11
	ld a,b			;44c1   ; el volumen...
	rrca			;44c2
	rrca			;44c3
	rrca			;44c4
	rrca			;44c5
	ld b,a			;44c6   ; ...a B
	jr L_44E1		;44c7
L_44C9:
	ld (ix+010h),a		;44c9   ; +0x10
	jr L_44F5		;44cc
L_44CE:
	and 0f0h		;44ce   ; el volumen...
	rrca			;44d0
	rrca			;44d1
	rrca			;44d2
	rrca			;44d3
	ld b,a			;44d4
	ld a,(hl)			;44d5   ; el periodo alto...
	and 00fh		;44d6
	ld (ix+011h),a		;44d8   ; ...+0x11
	jr L_44E1		;44db
L_44DD:
	ld a,(hl)			;44dd   ; el volumen, nibble bajo
	and 00fh		;44de
	ld b,a			;44e0
L_44E1:
	ld a,(0d299h)		;44e1   ; el canal de turno
	cp 008h		;44e4   ; los del PSG (1, 2, 4)...
	jr nc,L_44F0		;44e6
	bit 2,(ix+00dh)		;44e8   ; ...con +0x0D bit 2...
	jr z,L_44F0		;44ec
	ld b,010h		;44ee   ; ...volumen 16 (envolvente)
L_44F0:
	inc b			;44f0   ; + 2
	inc b			;44f1
	ld (ix+012h),b		;44f2   ; +0x12: el volumen de la nota
L_44F5:
	ld e,(ix+012h)		;44f5   ; el volumen
	ld a,(0d280h)		;44f8   ; 0xD280 bits 0 y 4...
	and 011h		;44fb
	call nz,baja_por_fundido		;44fd   ; ...0x4B83 lo cambia
	ld (ix+012h),e		;4500   ; guarda el volumen de la nota
	call empieza_nota		;4503   ; la nota empieza
L_4506:
	bit 7,(ix+009h)		;4506   ; +9 bit 7: solo la duracion
	ret nz			;450a
	call avanza_m		;450b   ; guarda la posicion
	ld a,(ix+013h)		;450e   ; +0x13: la duracion...
	ld (ix+004h),a		;4511   ; ...a la cuenta
	ret			;4514
nota_bateria:		; +9 bits 2-4: la nota elige una secuencia de la tabla de 0x454C; se lee como musica (+9 bit 1) y se vuelve detras (+0x17/+0x18)
	set 7,(ix+009h)		;4515   ; +9 bit 7: solo la duracion
	call nota		;4519   ; la duracion y la nota
	ld b,a			;451c   ; B = la nota
	call tabla_bateria		;451d   ; HL = la tabla
	ld a,b			;4520   ; 2 bytes por nota
	add a,a			;4521
	ld e,a			;4522
	ld d,000h		;4523
	add hl,de			;4525
	ld e,(hl)			;4526   ; la direccion de su secuencia
	inc hl			;4527
	ld d,(hl)			;4528
	ex de,hl			;4529   ; HL = el guion
	ld a,(hl)			;452a   ; su primer byte
L_452B:
	set 1,(ix+009h)		;452b   ; +9 bit 1: se lee como musica
	call lee_musica		;452f   ; la lee
	res 1,(ix+009h)		;4532   ; fuera el bit 1...
	res 7,(ix+009h)		;4536   ; ...y el 7
	ld a,(ix+013h)		;453a   ; la duracion...
	ld (ix+019h),a		;453d   ; ...+0x19
	inc hl			;4540   ; por donde va el guion
	ld (ix+017h),l		;4541   ; +0x17/+0x18: donde se sigue
	ld (ix+018h),h		;4544   ; guarda por donde va el guion de bateria (alto)
	set 0,(ix+00eh)		;4547   ; +0x0E bit 0: dentro de una secuencia
	ret			;454b
tabla_bateria:		; HL = la tabla de secuencias: por +9 (bit 2, 3 o 4) y +0x29 (0 o 1)
	bit 2,(ix+009h)		;454c   ; +9 bit 2
	jp nz,L_4561		;4550
	bit 3,(ix+009h)		;4553   ; +9 bit 3
	jp nz,tabla_b3		;4557
	bit 4,(ix+009h)		;455a   ; +9 bit 4
	jp nz,tabla_b4		;455e
L_4561:
	ld a,(ix+029h)		;4561   ; +0x29
	cp 000h		;4564   ; la octava 0
	jp z,tabla_b2_0		;4566
	cp 001h		;4569   ; la 1
	jp z,tabla_b2_1		;456b
tabla_b2_0:		; 0x5493
	ld hl,05493h		;456e
	ret			;4571
tabla_b2_1:		; 0x557A
	ld hl,0557ah		;4572
	ret			;4575
tabla_b3:		; +9 bit 3, por +0x29
	ld a,(ix+029h)		;4576   ; lee la octava, para elegir el guion de bateria
	cp 000h		;4579   ; la octava 0
	jp z,tabla_b3_0		;457b
	cp 001h		;457e   ; la 1
	jp z,tabla_b3_1		;4580
tabla_b3_0:		; 0x5664
	ld hl,05664h		;4583
	ret			;4586
tabla_b3_1:		; 0x567D
	ld hl,0567dh		;4587
	ret			;458a
tabla_b4:		; +9 bit 4, por +0x29
	ld a,(ix+029h)		;458b   ; lee la octava, para elegir el guion de bateria
	cp 000h		;458e   ; la octava 0
	jp z,tabla_b4_0		;4590
	cp 001h		;4593   ; la 1
	jp z,tabla_b4_1		;4595
tabla_b4_0:		; 0x5696
	ld hl,05696h		;4598
	ret			;459b
tabla_b4_1:		; 0x5696 (la misma)
	ld hl,05696h		;459c
	ret			;459f
avanza_m:		; guarda HL + 1 como la posicion (+2 y +3)
	inc hl			;45a0
	ld (ix+002h),l		;45a1   ; guarda por donde va la partitura (bajo)
	ld (ix+003h),h		;45a4   ; guarda por donde va la partitura (alto)
	ret			;45a7
empieza_nota:		; pone a cero los efectos de la nota (+0x1D, +0x1E, +0x1F, +0x20, +0x31, +0x33 y varios bits de +0x0E, +0x0F, +0x30, +0x3C) y el volumen (+0x0C)
	call periodo_actual		;45a8   ; la forma de onda
	res 4,(ix+00eh)		;45ab   ; +0x0E bit 4 fuera
	bit 4,(ix+03ch)		;45af   ; +0x3C bit 4...
	jp z,L_45BA		;45b3
	set 6,(ix+03ch)		;45b6   ; ...pasa a bit 6
L_45BA:
	res 5,(ix+03ch)		;45ba   ; +0x3C bit 5 fuera
	ld a,(ix+00fh)		;45be   ; +0x0F: fuera los bits 3 y 5
	and 0d7h		;45c1
	ld (ix+00fh),a		;45c3   ; guarda las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	xor a			;45c6   ; A = 0
	ld (ix+01dh),a		;45c7   ; +0x1D
	ld (ix+01eh),a		;45ca   ; +0x1E
	ld (ix+031h),a		;45cd   ; +0x31
	ld (ix+033h),a		;45d0   ; +0x33
	res 6,(ix+030h)		;45d3   ; +0x30 bit 6
	res 7,(ix+030h)		;45d7   ; +0x30 bit 7
	res 7,(ix+00dh)		;45db   ; +0x0D bit 7
	res 5,(ix+030h)		;45df   ; +0x30 bit 5
	res 3,(ix+030h)		;45e3   ; +0x30 bit 3
	ld (ix+01fh),a		;45e7   ; +0x1F
	ld (ix+020h),a		;45ea   ; +0x20
	set 2,(ix+00fh)		;45ed   ; +0x0F bit 2
	ld a,(ix+012h)		;45f1   ; el volumen de la nota
	bit 7,(ix+00eh)		;45f4   ; +0x0E bit 7: menos +0x15
	jr z,L_4601		;45f8
	ld e,(ix+015h)		;45fa
	sub e			;45fd
	call m,cero		;45fe   ; si sale negativo, 0
L_4601:
	ld (ix+00ch),a		;4601   ; +0x0C: el volumen
	set 1,(ix+030h)		;4604   ; +0x30 bit 1
	ld a,(0d299h)		;4608   ; el canal de turno
	cp 008h		;460b   ; los del PSG...
	jr nc,L_4614		;460d
	bit 2,(ix+00dh)		;460f   ; ...con envolvente: ya esta
	ret nz			;4613   ; ...no
L_4614:
	bit 0,(ix+030h)		;4614   ; +0x30 bit 0
	jr z,L_4627		;4618
	res 2,(ix+030h)		;461a   ; fuera +0x30 bits 2 y 1...
	res 1,(ix+030h)		;461e   ; pone a cero el bit 1 de las marcas IX+30 (la envolvente: ataque, bajada, segunda envolvente)
	res 2,(ix+00fh)		;4622   ; ...y +0x0F bit 2
	ret			;4626
L_4627:
	bit 1,(ix+00fh)		;4627   ; +0x0F bit 1
	ret z			;462b
	ld a,(ix+025h)		;462c   ; +0x25...
	ld (ix+00ch),a		;462f   ; ...al volumen
	res 2,(ix+00fh)		;4632   ; +0x0F bit 2 fuera
	ret			;4636
cero:		; A = 0
	xor a			;4637
	ret			;4638
efectos_nota:		; mientras suena la nota, cada cuadro: dentro de una secuencia, su paso; si no, segun los bits: +0x3C bit 4 deslizamiento, +0x0E bit 2 vibrato, +0x0F bit 0 y bit 6 el volumen, +0x0D bit 6 0x49C6
	bit 0,(ix+00eh)		;4639   ; +0x0E bit 0: secuencia
	jp nz,paso_secuencia		;463d   ; golpe_de_bateria: la bateria: al acabar la cuenta del golpe, el siguiente del guion
	bit 4,(ix+03ch)		;4640   ; +0x3C bit 4
	call nz,deslizamiento		;4644   ; deslizamiento
	bit 2,(ix+00eh)		;4647   ; +0x0E bit 2
	call nz,vibrato		;464b   ; vibrato
	bit 0,(ix+00fh)		;464e   ; +0x0F bit 0
	call nz,envolvente		;4652   ; volumen (envolvente)
	bit 6,(ix+00fh)		;4655   ; +0x0F bit 6
	call nz,envolvente_2		;4659   ; volumen (la otra envolvente)
	bit 6,(ix+00dh)		;465c   ; +0x0D bit 6
	call nz,cambia_onda		;4660
	ret			;4663
paso_secuencia:		; la cuenta de la secuencia (+0x19); al acabar, la nota siguiente de la secuencia (+0x17/+0x18); con 0xFF, fin
	dec (ix+019h)		;4664   ; la cuenta
	ret nz			;4667   ; aun no
	ld l,(ix+017h)		;4668   ; la posicion en la secuencia
	ld h,(ix+018h)		;466b   ; lee por donde va el guion de bateria (alto)
	ld a,(hl)			;466e   ; el byte
	cp 0ffh		;466f   ; 0xFF: fin
	jr z,fin_secuencia		;4671
	set 7,(ix+009h)		;4673   ; +9 bit 7: solo la duracion
	call L_452B		;4677   ; la nota siguiente
	ret			;467a
fin_secuencia:		; fuera de la secuencia: volumen 0 y +0x0D bits 0-3 a cero
	res 0,(ix+00eh)		;467b   ; +0x0E bit 0 fuera
	xor a			;467f   ; volumen y modo a 0
	ld (ix+00ch),a		;4680   ; volumen 0
	ld a,(ix+00dh)		;4683   ; +0x0D bits 0-3...
	and 0f0h		;4686
	ld (ix+00dh),a		;4688   ; ...a cero
	ret			;468b
periodo_actual:		; +0x0A/+0x0B = el periodo (+0x10/+0x11), mas +0x26 si +0x0E bit 1
	ld e,(ix+010h)		;468c   ; el periodo
	ld d,(ix+011h)		;468f   ; lee el divisor de la nota (alto)
	bit 1,(ix+00eh)		;4692   ; +0x0E bit 1: desplazado
	jr z,L_46A0		;4696
	ld a,(ix+026h)		;4698   ; + 0x26
	add a,e			;469b
	ld e,a			;469c
	jr nc,L_46A0		;469d
	inc d			;469f
L_46A0:
	ld (ix+00ah),e		;46a0   ; al de ahora
	ld (ix+00bh),d		;46a3   ; guarda el periodo (alto)
	ret			;46a6
vibrato:		; +0x1E cuenta cuadros: la primera vez espera +0x1A (si +0x0E bit 3), luego cada +0x1B cuadros suma y resta por turnos +0x1C al periodo de ahora
	inc (ix+01eh)		;46a7   ; un cuadro mas
	ld a,(ix+01eh)		;46aa   ; lee la cuenta del vibrato
	ld b,(ix+00eh)		;46ad   ; +0x0E
	bit 4,b		;46b0   ; bit 4: ya paso la espera
	jr nz,L_46C6		;46b2
	bit 3,b		;46b4   ; bit 3: con espera
	jr z,L_46C6		;46b6
	cp (ix+01ah)		;46b8   ; la espera
	ret nz			;46bb
	ld (ix+01eh),000h		;46bc   ; a cero
	set 4,(ix+00eh)		;46c0   ; espera pasada
	jr L_46CA		;46c4
L_46C6:
	cp (ix+01bh)		;46c6   ; cada +0x1B cuadros
	ret nz			;46c9
L_46CA:
	ld e,(ix+00ah)		;46ca   ; el periodo de ahora
	ld d,(ix+00bh)		;46cd   ; lee el periodo (alto)
	ld b,(ix+01ch)		;46d0   ; cuanto
	ld a,(ix+01dh)		;46d3   ; +0x1D: arriba o abajo, por turnos
	cpl			;46d6   ; el vibrato va y viene
	ld (ix+01dh),a		;46d7   ; guarda hacia donde va el vibrato
	and a			;46da
	ld a,e			;46db   ; sube o baja el periodo
	jr nz,L_46E5		;46dc
	add a,b			;46de   ; suma
	ld e,a			;46df
	jr nc,L_46EA		;46e0
	inc d			;46e2
	jr L_46EA		;46e3
L_46E5:
	sub b			;46e5   ; resta
	ld e,a			;46e6
	jr nc,L_46EA		;46e7
	dec d			;46e9
L_46EA:
	ld (ix+00ah),e		;46ea   ; guardado
	ld (ix+00bh),d		;46ed   ; guarda el periodo (alto)
	ld (ix+01eh),000h		;46f0   ; la cuenta a cero
	ret			;46f4
envolvente:		; el volumen de ahora (+0x0C) por la envolvente; los canales del PSG con envolvente del PSG no
	ld a,(0d299h)		;46f5   ; el canal de turno
	cp 008h		;46f8   ; los del PSG...
	jr nc,L_4701		;46fa
	bit 2,(ix+00dh)		;46fc   ; ...con envolvente
	ret nz			;4700   ; los del PSG, si no llevan envolvente
L_4701:
	call paso_envolvente		;4701   ; la envolvente
	ld (ix+00ch),e		;4704   ; el volumen nuevo
	ret			;4707
paso_envolvente:		; E = el volumen; +0x1F cuenta los cuadros de la fase; las fases por +0x0F (bits 2, 3, 4, 5) y +0x30 (bits 1, 2)
	ld e,(ix+00ch)		;4708   ; el volumen de ahora
	inc (ix+01fh)		;470b   ; un cuadro mas
	ld b,(ix+01fh)		;470e   ; B = los de la fase
	ld a,(ix+024h)		;4711   ; +0x24: cuando se suelta
	cp (ix+004h)		;4714   ; comparado con lo que queda de nota
	call nc,a_suelta		;4717   ; a la fase final
	bit 5,(ix+00fh)		;471a   ; +0x0F bit 5: fase final
	jp nz,suelta		;471e
	bit 3,(ix+00fh)		;4721   ; +0x0F bit 3
	jr nz,sostiene		;4725
	bit 2,(ix+00fh)		;4727   ; +0x0F bit 2
	jr nz,baja		;472b
	bit 1,(ix+030h)		;472d   ; +0x30 bit 1: subida
	jr nz,sube		;4731
	bit 2,(ix+030h)		;4733   ; +0x30 bit 2
	jr nz,sube_a		;4737
	ld a,(ix+035h)		;4739   ; baja +0x35...
	ld d,a			;473c
	ld a,e			;473d   ; ...del volumen
	sub d			;473e
	jp c,L_4748		;473f   ; no por debajo de +0x34
	cp (ix+034h)		;4742
	jp nc,L_474B		;4745
L_4748:
	ld a,(ix+034h)		;4748   ; el minimo
L_474B:
	ld e,a			;474b   ; E = el volumen
	ld a,b			;474c   ; a los +0x25 cuadros...
	cp (ix+025h)		;474d
	ret nz			;4750
	set 2,(ix+030h)		;4751   ; ...+0x30 bit 2
	ret			;4755
sube_a:		; sube de uno en uno hasta +0x12 - +0x36; luego +0x0F bit 2
	ld a,(ix+012h)		;4756   ; el volumen de la nota
	sub (ix+036h)		;4759   ; menos +0x36
	ld c,a			;475c
	ld a,e			;475d   ; uno mas
	inc a			;475e   ; sube uno
	ld e,a			;475f
	cp c			;4760   ; llego?
	ret c			;4761   ; aun no ha llegado
	set 2,(ix+00fh)		;4762   ; si: la fase siguiente
	ld (ix+01fh),000h		;4766   ; la cuenta a cero
	ld e,c			;476a   ; el tope
	ret			;476b
sube:		; sube de uno en uno hasta +0x12; luego +0x0F bit 2
	ld a,e			;476c   ; el ataque: sube 1...
	inc a			;476d   ; uno mas
	ld e,a			;476e
	cp (ix+012h)		;476f   ; llego?
	ret c			;4772
	set 2,(ix+00fh)		;4773   ; si: la fase siguiente
	ld e,(ix+012h)		;4777   ; el tope
	ld (ix+01fh),000h		;477a   ; la cuenta a cero
	ret			;477e
baja:		; baja de uno en uno sin pasar de +0x34; a los +0x21 cuadros, +0x0F bit 3
	ld a,e			;477f   ; baja 1...
	dec a			;4780   ; uno menos
	jp m,L_478D		;4781   ; por debajo de 0...
	cp (ix+034h)		;4784   ; ...o de +0x34...
	jp c,L_478D		;4787
	ld e,a			;478a   ; bien
	jr L_4791		;478b
L_478D:
	ld a,(ix+034h)		;478d   ; ...el minimo
	ld e,a			;4790
L_4791:
	ld a,b			;4791   ; los cuadros de la fase
	cp (ix+021h)		;4792   ; +0x21
	ret c			;4795
	ld (ix+01fh),000h		;4796   ; la cuenta a cero
	set 3,(ix+00fh)		;479a   ; la fase siguiente
	ret			;479e
sostiene:		; cada +0x22 cuadros uno menos (sin pasar de +0x34), +0x23 veces; luego +0x0F bit 5
	bit 4,(ix+00fh)		;479f   ; +0x0F bit 4: otra forma
	jp nz,sostiene_2		;47a3
	ld a,b			;47a6   ; cada +0x22 cuadros
	cp (ix+022h)		;47a7
	ret nz			;47aa
	ld a,e			;47ab   ; ...baja 1
	dec a			;47ac   ; uno menos
	jp m,L_47C9		;47ad
	cp (ix+034h)		;47b0
	jr c,L_47C9		;47b3
	ld e,a			;47b5   ; E = el volumen
	inc (ix+020h)		;47b6   ; una vez mas
	ld a,(ix+020h)		;47b9   ; lee la segunda cuenta de la envolvente
	cp (ix+023h)		;47bc   ; +0x23 veces
	ld (ix+01fh),000h		;47bf   ; la cuenta a cero
	ret nz			;47c3
	set 5,(ix+00fh)		;47c4   ; a la fase final
	ret			;47c8
L_47C9:
	ld a,(ix+034h)		;47c9   ; el minimo
	ld e,a			;47cc
	ret			;47cd
sostiene_2:		; baja +0x22 cada cuadro (sin pasar de +0x34); a los +0x23 cuadros, la fase final
	ld a,(ix+022h)		;47ce   ; de golpe: el volumen menos IX+22, sin pasar de IX+34; a los IX+23 cuadros, la caida final
	ld d,a			;47d1   ; D = lo que baja
	ld a,e			;47d2   ; menos +0x22
	sub d			;47d3   ; el volumen menos D, sin pasar del minimo
	jp c,L_47DD		;47d4
	cp (ix+034h)		;47d7
	jp nc,L_47E0		;47da
L_47DD:
	ld a,(ix+034h)		;47dd   ; el minimo
L_47E0:
	ld e,a			;47e0   ; E = el volumen
	ld a,b			;47e1   ; a los +0x23 cuadros...
	cp (ix+023h)		;47e2
	ret nz			;47e5
	set 5,(ix+00fh)		;47e6   ; ...la fase final
	ret			;47ea
suelta:		; fase final: cuando lo que queda de nota es +0x24 o menos, baja de uno en uno (sin pasar de +0x34)
	ld a,(ix+024h)		;47eb   ; la caida: cuando la nota llega a IX+24...
	cp (ix+004h)		;47ee   ; lo que queda de nota
	jr nc,L_47F4		;47f1   ; aun no
	ret			;47f3
L_47F4:
	ld a,e			;47f4   ; baja uno, sin pasar del minimo
	dec a			;47f5   ; uno menos
	jp m,L_4800		;47f6
	cp (ix+034h)		;47f9   ; sin pasar de +0x34
	jr c,L_4800		;47fc
	jr L_4803		;47fe
L_4800:
	ld a,(ix+034h)		;4800   ; el minimo
L_4803:
	ld e,a			;4803
	ret			;4804
a_suelta:		; +0x0F bit 5: la fase final
	set 5,(ix+00fh)		;4805   ; pone a uno el bit 5 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ret			;4809
deslizamiento:		; +0x3C bit 6: el periodo va hacia el de la nota en +0x3A pasos de +0x39 (bit 7 hacia abajo, bit 5 ya empezado)
	bit 6,(ix+03ch)		;480a   ; +0x3C bit 6: en marcha
	ret z			;480e
	bit 7,(ix+03ch)		;480f   ; bit 7: hacia abajo
	jp nz,desliza_abajo		;4813
	bit 5,(ix+03ch)		;4816   ; bit 5: ya empezado
	jp nz,L_4836		;481a
	ld l,(ix+010h)		;481d   ; el periodo de la nota
	ld h,(ix+011h)		;4820   ; lee el divisor de la nota (alto)
	ld b,(ix+03ah)		;4823   ; +0x3A pasos
L_4826:
	ld d,000h		;4826   ; el periodo mas el paso, B veces
	ld e,(ix+039h)		;4828   ; de +0x39
	add hl,de			;482b   ; suma...
	jp nc,L_4831		;482c   ; si da la vuelta, se deshace
	sbc hl,de		;482f   ; ...no
L_4831:
	djnz L_4826		;4831   ; los pasos
	jp desliza_empieza		;4833
L_4836:
	ld a,(ix+00ah)		;4836   ; el de ahora...
	ld d,(ix+00bh)		;4839   ; lee el periodo (alto)
	sbc a,(ix+039h)		;483c   ; ...menos el paso
	ld e,a			;483f   ; el periodo menos el paso
	jp nc,L_484D		;4840   ; sin pasar de 0...
	ld a,d			;4843   ; sin bajar de 1
	or a			;4844
	jr nz,L_484C		;4845
	ld de,00001h		;4847   ; ...1
	jr L_484D		;484a
L_484C:
	dec d			;484c
L_484D:
	ld (ix+00ah),e		;484d   ; guardado
	ld (ix+00bh),d		;4850   ; guarda el periodo (alto)
	dec (ix+03ah)		;4853   ; un paso menos
	ld a,(ix+03ah)		;4856   ; lee la cuenta del deslizamiento
	or a			;4859
	ret nz			;485a   ; aun quedan
	jp desliza_fin		;485b   ; acabado
desliza_abajo:		; como deslizamiento, al reves
	bit 5,(ix+03ch)		;485e   ; bit 7: al reves, desde el divisor - IX+39 x IX+3A y subiendo IX+39 cada cuadro
	jp nz,desliza_paso		;4862
	ld l,(ix+010h)		;4865   ; el periodo de la nota
	ld h,(ix+011h)		;4868   ; lee el divisor de la nota (alto)
	ld b,(ix+03ah)		;486b   ; +0x3A pasos
L_486E:
	ld d,000h		;486e   ; el periodo menos el paso, B veces
	ld e,(ix+039h)		;4870
	sbc hl,de		;4873   ; resta...
	jp nc,L_4879		;4875   ; ...sin pasar de 0
	add hl,de			;4878
L_4879:
	djnz L_486E		;4879   ; los pasos
desliza_empieza:		; el periodo de salida; +0x3C bit 5
	ld (ix+00ah),l		;487b   ; el de ahora
	ld (ix+00bh),h		;487e   ; guarda el periodo (alto)
	set 5,(ix+03ch)		;4881   ; empezado
	ret			;4885
desliza_paso:		; un paso hacia arriba
	ld l,(ix+00ah)		;4886   ; el de ahora
	ld h,(ix+00bh)		;4889   ; lee el periodo (alto)
	ld d,000h		;488c
	ld e,(ix+039h)		;488e   ; + el paso
	add hl,de			;4891
	ld (ix+00ah),l		;4892   ; guardado
	ld (ix+00bh),h		;4895   ; guarda el periodo (alto)
	dec (ix+03ah)		;4898   ; un paso menos
	ld a,(ix+03ah)		;489b   ; lee la cuenta del deslizamiento
	or a			;489e
	ret nz			;489f   ; aun quedan
desliza_fin:		; fuera +0x3C bit 6, el periodo de la nota y los pasos otra vez de +0x3B
	res 6,(ix+03ch)		;48a0   ; parado
	ld e,(ix+010h)		;48a4   ; el periodo de la nota...
	ld d,(ix+011h)		;48a7   ; lee el divisor de la nota (alto)
	ld (ix+00ah),e		;48aa   ; ...el de ahora
	ld (ix+00bh),d		;48ad   ; guarda el periodo (alto)
	ld a,(ix+03bh)		;48b0   ; +0x3B...
	ld (ix+03ah),a		;48b3   ; ...los pasos
	ret			;48b6
envolvente_2:		; como envolvente, con paso_envolvente_2
	ld a,(0d299h)		;48b7   ; el canal de turno
	cp 008h		;48ba   ; los del PSG...
	jr nc,L_48C3		;48bc
	bit 2,(ix+00dh)		;48be   ; ...con envolvente
	ret nz			;48c2
L_48C3:
	call paso_envolvente_2		;48c3   ; sube (0x476C) y baja (0x477F) como la primera; despues, con decimales
	ld (ix+00ch),e		;48c6   ; el volumen nuevo
	ret			;48c9
paso_envolvente_2:		; +0x0F bit 3 sostiene; bit 2 baja; si no, sube
	ld e,(ix+00ch)		;48ca   ; el volumen de ahora
	inc (ix+01fh)		;48cd   ; un cuadro mas
	ld b,(ix+01fh)		;48d0   ; lee la cuenta de la envolvente
	bit 3,(ix+00fh)		;48d3   ; +0x0F bit 3
	jr nz,L_48E3		;48d7
	bit 2,(ix+00fh)		;48d9   ; +0x0F bit 2
	jp nz,baja		;48dd
	jp sube		;48e0   ; si no, sube
L_48E3:
	bit 3,(ix+030h)		;48e3   ; +0x30 bit 3: acabada
	ret nz			;48e7
	bit 5,(ix+00fh)		;48e8   ; +0x0F bit 5: sube
	jp nz,sube_fino		;48ec
baja_fino:		; baja con fraccion (+0x37, 4 bits de fraccion) +0x23 cada cuadro, desde el volumen menos +0x38, sin pasar de +0x34; a los +0x22 cuadros sube
	ld a,(ix+023h)		;48ef   ; el paso
	ld d,a			;48f2   ; D = el sosten
	bit 5,(ix+030h)		;48f3   ; +0x30 bit 5: ya empezado
	ld a,(ix+037h)		;48f7   ; la fraccion de ahora
	jr nz,L_4916		;48fa
	set 5,(ix+030h)		;48fc   ; empieza
	ld a,e			;4900   ; el volumen menos +0x38...
	sub (ix+038h)		;4901   ; el volumen menos ix+0x38, sin pasar del minimo
	jr c,L_490B		;4904   ; ...sin pasar de +0x34...
	cp (ix+034h)		;4906
	jr nc,L_490E		;4909
L_490B:
	ld a,(ix+034h)		;490b   ; ...el minimo
L_490E:
	ld (ix+020h),a		;490e   ; +0x20: hasta donde sube luego
	ld a,e			;4911   ; el volumen con su fraccion (x 16)
	rlca			;4912
	rlca			;4913
	rlca			;4914
	rlca			;4915
L_4916:
	sub d			;4916   ; menos el paso
	jp c,bajada_minimo		;4917   ; por debajo de 0
	ld (ix+037h),a		;491a   ; la fraccion nueva
	rrca			;491d   ; el volumen entero
	rrca			;491e
	rrca			;491f
	rrca			;4920
	and 00fh		;4921   ; la parte entera, contra el minimo
	cp (ix+034h)		;4923   ; por debajo de +0x34
	jp c,bajada_minimo		;4926
	ld a,(ix+037h)		;4929   ; redondea...
	bit 3,a		;492c
	jr z,L_4932		;492e
	add a,010h		;4930   ; ...media unidad arriba
L_4932:
	rrca			;4932
	rrca			;4933
	rrca			;4934
	rrca			;4935
	and 00fh		;4936   ; E = el volumen
	ld e,a			;4938   ; el volumen
	cp (ix+034h)		;4939   ; llego al minimo
	jr nz,fin_bajada		;493c
en_minimo:		; +0x30 bit 4
	set 4,(ix+030h)		;493e   ; pone a uno el bit 4 de las marcas IX+30 (la envolvente: ataque, bajada, segunda envolvente)
fin_bajada:		; a los +0x22 cuadros: a subir (+0x0F bit 5), cuenta a cero
	ld a,b			;4942   ; los cuadros
	cp (ix+022h)		;4943
	ret nz			;4946
	set 5,(ix+00fh)		;4947   ; a subir
	res 5,(ix+030h)		;494b   ; de nuevas
	ld (ix+01fh),000h		;494f   ; la cuenta a cero
	ret			;4953
bajada_minimo:		; el minimo, con su fraccion
	ld a,(ix+034h)		;4954   ; el minimo...
	rlca			;4957   ; el minimo con fraccion
	rlca			;4958
	rlca			;4959
	rlca			;495a
	ld (ix+037h),a		;495b   ; ...x 16
	ld a,(ix+034h)		;495e
	ld e,a			;4961
	jr en_minimo		;4962
sube_fino:		; sube con fraccion +0x24 cada cuadro hasta +0x20 (si +0x30 bit 4) o 15; a los +0x22 cuadros, a bajar
	ld a,(ix+024h)		;4964   ; el paso
	ld d,a			;4967   ; D = el paso del final
	bit 5,(ix+030h)		;4968   ; ya empezado
	ld a,(ix+037h)		;496c   ; la fraccion de ahora
	jr nz,L_4985		;496f
	set 5,(ix+030h)		;4971   ; empieza
	ld a,e			;4975   ; el volumen
	bit 4,(ix+030h)		;4976   ; +0x30 bit 4: con tope +0x20
	jr z,L_4981		;497a
	cp (ix+020h)		;497c   ; ya esta arriba
	jr nc,arriba		;497f
L_4981:
	rlca			;4981   ; x 16
	rlca			;4982
	rlca			;4983
	rlca			;4984
L_4985:
	add a,d			;4985   ; mas el paso
	ld (ix+037h),a		;4986   ; la fraccion nueva
	jp c,tope_15		;4989   ; se pasa de 15
	bit 3,a		;498c   ; redondea
	jr z,L_4994		;498e
	add a,010h		;4990
	jr c,tope_15		;4992
L_4994:
	rrca			;4994   ; el volumen entero
	rrca			;4995
	rrca			;4996
	rrca			;4997
	and 00fh		;4998
pon_subida:		; E = el volumen; con tope +0x20 o a los +0x22 cuadros, a bajar
	ld e,a			;499a   ; E = el volumen
	bit 4,(ix+030h)		;499b   ; con tope?
	jr z,L_49A6		;499f
	cp (ix+020h)		;49a1   ; llego al tope
	jr nc,a_bajar		;49a4
L_49A6:
	ld a,b			;49a6   ; los cuadros
	cp (ix+022h)		;49a7
	ret nz			;49aa
a_bajar:		; +0x0F bit 5 y +0x30 bit 5 fuera, la cuenta a cero
	res 5,(ix+00fh)		;49ab   ; pone a cero el bit 5 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	res 5,(ix+030h)		;49af   ; pone a cero el bit 5 de las marcas IX+30 (la envolvente: ataque, bajada, segunda envolvente)
	ld (ix+01fh),000h		;49b3   ; la cuenta de la envolvente = 0x00
	ret			;49b7
tope_15:		; volumen 15
	ld (ix+037h),0f0h		;49b8   ; el volumen con decimales de la segunda envolvente = 0xF0
	ld a,00fh		;49bc
	jr pon_subida		;49be
arriba:		; +0x30 bit 3: acabada
	set 3,(ix+030h)		;49c0   ; pone a uno el bit 3 de las marcas IX+30 (la envolvente: ataque, bajada, segunda envolvente)
	jr a_bajar		;49c4
cambia_onda:		; +0x0D bit 6: cambia la forma de onda (+0x27/+0x28) segun +0x0D bits 4-5, con la cuenta +0x31 (paso +0x32 en +0x33)
	bit 7,(ix+030h)		;49c6   ; +0x30 bit 7: acabado
	ret nz			;49ca
	bit 7,(ix+00dh)		;49cb   ; +0x0D bit 7: ya empezado
	jr nz,L_49DD		;49cf
	ld (ix+033h),010h		;49d1   ; empieza: +0x33 = 0x10
	res 6,(ix+030h)		;49d5   ; +0x30 bit 6 fuera
	set 7,(ix+00dh)		;49d9   ; empezado
L_49DD:
	ld a,(ix+00dh)		;49dd   ; +0x0D bits 4-5: la forma
	and 030h		;49e0   ; los bits 4 y 5 de ix+0x0D
	jr z,$+82		;49e2   ; 0: tabla 0x4A69 hasta la 14
	cp 010h		;49e4
	jr z,$+90		;49e6   ; 0x10: tabla 0x4A69 hasta la 8
	cp 020h		;49e8
	jr z,$+81		;49ea   ; 0x20: tabla 0x4A88 hasta la 8
	ld e,(ix+032h)		;49ec   ; 0x30: el paso
	ld a,(ix+033h)		;49ef   ; la fraccion
	add a,e			;49f2   ; mas el paso
	jr nc,L_49F9		;49f3
	set 6,(ix+030h)		;49f5   ; se paso: +0x30 bit 6
L_49F9:
	ld (ix+033h),a		;49f9   ; guardada
	and 0f0h		;49fc   ; la parte entera...
	rrca			;49fe
	rrca			;49ff
	rrca			;4a00
	rrca			;4a01
	bit 6,(ix+030h)		;4a02   ; se paso?
	jr z,pon_cuenta_onda		;4a06
	bit 4,(ix+031h)		;4a08   ; +0x31 bit 4
	jr z,L_4A16		;4a0c
	res 6,(ix+030h)		;4a0e   ; sin pasarse
	and 00fh		;4a12
	jr pon_cuenta_onda		;4a14
L_4A16:
	add a,010h		;4a16   ; 16 mas
pon_cuenta_onda:		; +0x31 = A, sin pasar de 0x1F
	ld (ix+031h),a		;4a18   ; guarda por donde va la onda que cambia (0-0x1F)
	cp 020h		;4a1b   ; menos de 0x20: vale
	ret c			;4a1d
	and 01fh		;4a1e   ; si no, los 5 bits
	ld (ix+031h),a		;4a20   ; guarda por donde va la onda que cambia (0-0x1F)
	ret			;4a23

; ----------------------------------------------------------------------
; DATOS suelto: `ld a,(ix+0x31) / cp 8` (el mismo trozo que en el Vol. 2): ni
;   el trazado ni la ejecucion pasan por aqui
;   0x4a24..0x4a29  (5 bytes)
DATA_suelto:
	defb 0ddh,07eh,031h,0feh,008h	; 4a24

; ======================================================================
; CODIGO 0x4a29..0x4a69  (64 bytes)
; ======================================================================


onda_de_tabla:		; DE = 0x4A69; con la cuenta en la ultima, a cero
	ld de,04a69h		;4a29
	jr nz,lee_onda		;4a2c   ; no es la ultima
	xor a			;4a2e   ; vuelta a la 0
	ld (ix+031h),a		;4a2f
	jr lee_onda		;4a32
onda_14:		; +0x0D bits 4-5 = 0: tabla 0x4A69, 14 pasos
	ld a,(ix+031h)		;4a34   ; la cuenta
	cp 00eh		;4a37   ; la 14?
	jr onda_de_tabla		;4a39
onda_b07:		; tabla 0x4A88, 8 pasos
	ld de,04a88h		;4a3b
	jr onda_8		;4a3e
onda_ae8:		; tabla 0x4A69, 8 pasos
	ld de,04a69h		;4a40
onda_8:		; la cuenta; en la 8, acabado
	ld a,(ix+031h)		;4a43
	cp 008h		;4a46   ; la 8: acabado
	jr z,onda_acabada		;4a48
lee_onda:		; la cuenta elige un numero de la tabla, y ese numero una direccion de forma de onda (0x4A69 + 2n) a +0x27/+0x28
	add a,e			;4a4a   ; tabla + la cuenta
	ld e,a			;4a4b
	jr nc,L_4A4F		;4a4c
	inc d			;4a4e
L_4A4F:
	ld a,(de)			;4a4f   ; el numero...
	add a,a			;4a50   ; ...x 2
	add a,e			;4a51
	ld e,a			;4a52
	jr nc,L_4A56		;4a53
	inc d			;4a55
L_4A56:
	ld a,(de)			;4a56   ; la direccion de la forma de onda
	ld (ix+027h),a		;4a57   ; +0x27
	inc de			;4a5a
	ld a,(de)			;4a5b
	ld (ix+028h),a		;4a5c   ; +0x28
	ld (ix+030h),000h		;4a5f   ; +0x30 a cero
	ret			;4a63
onda_acabada:		; +0x30 bit 7
	set 7,(ix+030h)		;4a64
	ret			;4a68

; ----------------------------------------------------------------------
; DATOS tablas_onda: las tablas de cambio de forma de onda (0x4A69, 0x4A88) y
;   sus direcciones
;   0x4a69..0x4b23  (186 bytes)
DATA_tablas_onda:
	defb 000h,000h,000h,000h,000h,000h,001h,001h,001h,001h,001h,001h,001h,002h,002h,002h	; 4a69  ................
	defb 002h,002h,002h,003h,003h,003h,003h,003h,003h,003h,003h,004h,004h,004h,004h,000h	; 4a79  ................
	defb 001h,001h,002h,002h,003h,003h,004h,004h,005h,005h,006h,006h,007h,007h,008h,008h	; 4a89  ................
	defb 009h,009h,00ah,00ah,00bh,00bh,00ch,00ch,00dh,00dh,00eh,00eh,00fh,00fh,001h,003h	; 4a99  ................
	defb 004h,006h,007h,009h,00ah,00ch,00dh,00fh,010h,012h,013h,015h,016h,018h,019h,01bh	; 4aa9  ................
	defb 01ch,01eh,01fh,001h,002h,004h,005h,007h,008h,00ah,00bh,00dh,00eh,002h,004h,006h	; 4ab9  ................
	defb 008h,00ah,00ch,00eh,010h,012h,014h,016h,018h,01ah,01ch,000h,002h,004h,006h,008h	; 4ac9  ................
	defb 00ah,00ch,00eh,010h,012h,014h,016h,018h,01ah,01ch,01eh,000h,002h,005h,007h,00ah	; 4ad9  ................
	defb 00ch,00fh,011h,014h,016h,019h,01bh,01eh,000h,002h,005h,007h,00ah,00ch,00fh,011h	; 4ae9  ................
	defb 014h,016h,019h,01bh,01eh,000h,002h,005h,007h,00ah,00ch,003h,006h,009h,00ch,00fh	; 4af9  ................
	defb 012h,015h,018h,01bh,01eh,001h,004h,007h,00ah,00dh,010h,013h,016h,019h,01ch,01fh	; 4b09  ................
	defb 002h,005h,008h,00bh,00eh,011h,014h,017h,01ah,01dh	; 4b19  ..........

; ======================================================================
; CODIGO 0x4b23..0x4bf5  (210 bytes)
; ======================================================================


L_4B23:
	ld de,0d294h		;4b23   ; 0xD294: cada cuantos cuadros
	ld a,(de)			;4b26   ; B = cuadros por paso
	ld b,a			;4b27
	inc de			;4b28
	ld a,(de)			;4b29
	ld c,a			;4b2a   ; C = pasos
	ld hl,0d296h		;4b2b   ; la cuenta de cuadros
	inc (hl)			;4b2e   ; uno mas
	ld a,(hl)			;4b2f
	cp b			;4b30   ; aun no
	ret nz			;4b31   ; aun no
	ld (hl),000h		;4b32   ; a cero
	inc hl			;4b34   ; la cuenta de veces: 0xD297
	inc (hl)			;4b35
	ld a,(hl)			;4b36
	cp c			;4b37   ; todos: se acaba
	ret nz			;4b38   ; aun no
	ld hl,0d280h		;4b39   ; acabado
	res 0,(hl)		;4b3c
	xor a			;4b3e   ; las dos cuentas a cero
	ld hl,0d296h		;4b3f   ; apunta a la cuenta del fundido (y 0xD297, los pasos dados)
	ld (hl),a			;4b42
	inc hl			;4b43
	ld (hl),a			;4b44
	ld a,(0d040h)		;4b45   ; la musica del canal 0xD040...
	ld e,a			;4b48
	ld a,(0d080h)		;4b49   ; ...y la del 0xD080
	cp e			;4b4c
	jr nz,L_4B5D		;4b4d   ; distintas: no se paran esos dos
	ld ix,0d080h		;4b4f   ; para el 0xD080...
	call para_canal		;4b53   ; acaba el canal: todo a 0
	ld ix,0d0c0h		;4b56   ; ...y el 0xD0C0
	call para_canal		;4b5a   ; acaba el canal: todo a 0
L_4B5D:
	ld de,00040h		;4b5d   ; 0x40 bytes por canal
	ld ix,0d000h		;4b60   ; para el 0xD000...
	call para_canal		;4b64   ; acaba el canal: todo a 0
	add ix,de		;4b67   ; ...el 0xD040
	call para_canal		;4b69   ; acaba el canal: todo a 0
	ld ix,0d100h		;4b6c   ; el 0xD100...
	call para_canal		;4b70   ; acaba el canal: todo a 0
	add ix,de		;4b73   ; ...0xD140...
	call para_canal		;4b75   ; acaba el canal: todo a 0
	add ix,de		;4b78   ; ...0xD180...
	call para_canal		;4b7a   ; acaba el canal: todo a 0
	add ix,de		;4b7d   ; ...y 0xD1C0
	call para_canal		;4b7f   ; acaba el canal: todo a 0
	ret			;4b82
baja_por_fundido:		; E = el volumen menos 0xD297 (el fundido), o 0
	ld a,(0d040h)		;4b83   ; si los canales 0xD040 y 0xD080 llevan la misma musica...
	ld b,a			;4b86
	ld a,(0d080h)		;4b87
	cp b			;4b8a   ; ...distinto del del 3...
	jr z,L_4B93		;4b8b
	ld a,(0d299h)		;4b8d   ; ...o el de turno no es el 4 ni el 8: nada
	and 0f3h		;4b90   ; ...los efectos (canales 3 y 4) no bajan con el fundido
	ret z			;4b92
L_4B93:
	bit 2,(ix+00dh)		;4b93   ; +0x0D bit 2: callado
	jr nz,callado		;4b97   ; con envolvente, el volumen a 0
	ld a,(0d297h)		;4b99   ; la cuenta del fundido
	ld b,a			;4b9c
	ld a,e			;4b9d   ; el volumen menos la cuenta
	sub b			;4b9e
	ld e,000h		;4b9f
	ret m			;4ba1   ; negativo: 0
	ld e,a			;4ba2
	ret			;4ba3
callado:		; E = 0
	ld e,000h		;4ba4
	ret			;4ba6
para_canal:		; el canal a cero (+0, +1, +5, +6, +0x0A-+0x0F); en los del PSG, los bits de 0xD29C
	xor a			;4ba7   ; acaba el canal: todo a 0
	ld (ix+000h),a		;4ba8   ; +0: sin musica
	ld (ix+001h),a		;4bab   ; +1: sin prioridad
	ld (ix+005h),a		;4bae
	ld (ix+006h),a		;4bb1
	ld (ix+00ah),a		;4bb4   ; guarda el periodo (bajo)
	ld (ix+00bh),a		;4bb7   ; guarda el periodo (alto)
	ld (ix+00ch),a		;4bba   ; guarda el volumen de ahora
	ld (ix+00dh),a		;4bbd
	ld (ix+00eh),a		;4bc0   ; guarda las banderas de los efectos del canal
	ld (ix+00fh),a		;4bc3   ; guarda las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ld a,(0d299h)		;4bc6   ; el canal de turno
	cp 008h		;4bc9   ; los del SCC: ya esta
	ret nc			;4bcb
	cp 001h		;4bcc   ; el canal 1
	ld hl,0d29ch		;4bce   ; 0xD29C: el ruido
	jr nz,para_canal_2		;4bd1
	res 1,(hl)		;4bd3   ; fuera el bit 1
	bit 3,(hl)		;4bd5   ; bit 3...
	ret z			;4bd7
	res 3,(hl)		;4bd8   ; ...pasa a bit 2
	set 2,(hl)		;4bda
	ret			;4bdc
para_canal_2:		; 0xD29C bit 3 fuera
	res 3,(hl)		;4bdd
	ret			;4bdf
orden:		; 0xD0-0xDF a la tabla corta (0x4EAF); 0xE0-0xFE, la tabla 0x4BF5 por los 5 bits bajos
	cp 0e0h		;4be0   ; menos de 0xE0
	jp c,L_4EAF		;4be2
	and 01fh		;4be5   ; los 5 bits
	push hl			;4be7   ; la partitura se guarda en la pila
	ld hl,04bf5h		;4be8   ; la tabla de ordenes
	add a,a			;4beb   ; 2 bytes por orden
	ld e,a			;4bec
	ld d,000h		;4bed
	add hl,de			;4bef
	ld e,(hl)			;4bf0   ; la direccion
	inc hl			;4bf1
	ld d,(hl)			;4bf2
	ex de,hl			;4bf3   ; a la orden, con el puntero de la partitura en la pila
	jp (hl)			;4bf4   ; salta alli (el destino saca HL de la pila)

; ----------------------------------------------------------------------
; DATOS tabla_ordenes: las ordenes 0xE0-0xFE (31)
;   0x4bf5..0x4c33  (62 bytes)
DATA_tabla_ordenes:
	defb 033h,04ch,049h,04ch,033h,04ch,049h,04ch,066h,04ch,090h,04ch,0a4h,04ch,0b4h,04ch	; 4bf5  3LIL3LILfL.L.L.L
	defb 0c6h,04ch,0d7h,04ch,0deh,04ch,0fdh,04ch,050h,04dh,05ah,04dh,07dh,04dh,088h,04dh	; 4c05  .L.L.L.LPMZM}M.M
	defb 08eh,04dh,098h,04dh,0b3h,04dh,0c2h,04dh,0c8h,04dh,0cah,04dh,0cch,04dh,0ceh,04dh	; 4c15  .M.M.M.M.M.M.M.M
	defb 0d0h,04dh,034h,04eh,03fh,04eh,047h,04eh,061h,04eh,076h,04eh,079h,04eh	; 4c25  .M4N?NGNaNvNyN

; ======================================================================
; CODIGO 0x4c33..0x4ebf  (652 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; -----  Las ordenes de la partitura (0xD0-0xFE): cada una saca de la pila el puntero de la partitura (HL)  -----
; ----------------------------------------------------------------------
orden_E0_E2:		; 0xE0, 0xE2: tono y ruido (IX+0D bits 0-1) y la duracion fija (IX+13)
	pop hl			;4c33
L_4C34:
	res 7,(ix+00eh)		;4c34   ; pone a cero el bit 7 de las marcas IX+0E (bateria, desafinado, vibrato, periodo del SCC, volumen restado)
	ld a,(hl)			;4c38   ; la clase: bits 0-1
	and 003h		;4c39
	ld (ix+00dh),a		;4c3b   ; guarda las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
	ld b,a			;4c3e
	inc hl			;4c3f   ; la duracion fija
	ld a,(hl)			;4c40
	ld (ix+013h),a		;4c41
	ld a,b			;4c44   ; con clase 0, la duracion es de la nota
	or a			;4c45
	ret nz			;4c46
	dec hl			;4c47
	ret			;4c48
orden_E1_E3:		; 0xE1, 0xE3: lo mismo, con el ruido del canal en 0xD29C
	pop hl			;4c49   ; HL en la orden
	ld a,(0d299h)		;4c4a   ; lee el bit del canal que se esta tocando
	cp 001h		;4c4d
	ld a,(0d29ch)		;4c4f   ; lee que hay que mandar al PSG: bits 0-3 el ruido, 5-7 la envolvente
	jr nz,L_4C5D		;4c52
	set 0,a		;4c54   ; el ruido de los efectos
	res 1,a		;4c56
	ld (0d29ch),a		;4c58   ; guarda que hay que mandar al PSG: bits 0-3 el ruido, 5-7 la envolvente
	jr L_4C34		;4c5b
L_4C5D:
	set 2,a		;4c5d   ; el ruido de la musica
	res 3,a		;4c5f
	ld (0d29ch),a		;4c61   ; guarda que hay que mandar al PSG: bits 0-3 el ruido, 5-7 la envolvente
	jr L_4C34		;4c64
orden_E4:		; 0xE4: el periodo del ruido (0xD29A en el canal 3, 0xD29B en los demas)
	pop hl			;4c66   ; el periodo del ruido
	inc hl			;4c67
	ld a,(hl)			;4c68
	and 01fh		;4c69   ; 5 bits
	ld b,a			;4c6b
	ld a,(0d299h)		;4c6c   ; lee el bit del canal que se esta tocando
	cp 001h		;4c6f
	ld a,b			;4c71
	jr nz,L_4C82		;4c72
	ld (0d29ah),a		;4c74   ; ...a 0xD29A, con el bit 0 de 0xD29C y sin el 1
	ld a,(0d29ch)		;4c77   ; lee que hay que mandar al PSG: bits 0-3 el ruido, 5-7 la envolvente
	set 0,a		;4c7a   ; se manda
	res 1,a		;4c7c
	ld (0d29ch),a		;4c7e   ; guarda que hay que mandar al PSG: bits 0-3 el ruido, 5-7 la envolvente
	ret			;4c81
L_4C82:
	ld (0d29bh),a		;4c82   ; en los demas, a 0xD29B...
	ld a,(0d29ch)		;4c85   ; ...con el bit 2 de 0xD29C y sin el 3
	set 2,a		;4c88
	res 3,a		;4c8a
	ld (0d29ch),a		;4c8c   ; guarda que hay que mandar al PSG: bits 0-3 el ruido, 5-7 la envolvente
	ret			;4c8f
orden_E5:		; 0xE5: la envolvente del PSG: la forma (0xD29D) y su periodo (0xD29F y 0xD29E)
	pop hl			;4c90
	inc hl			;4c91   ; el byte siguiente
	res 3,(ix+00dh)		;4c92   ; pone a cero el bit 3 de las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
	ld a,(hl)			;4c96
	ld (0d29dh),a		;4c97   ; guarda la forma de la envolvente del PSG (registro 13)
	ld de,0d29ch		;4c9a   ; apunta a que hay que mandar al PSG: bits 0-3 el ruido, 5-7 la envolvente
	ld a,(de)			;4c9d   ; se manda la forma
	set 5,a		;4c9e
	ld (de),a			;4ca0
	jp L_4CA5		;4ca1
orden_E6:		; 0xE6: el periodo de la envolvente del PSG, dos bytes: el alto (0xD29F, se manda con 0xD29C bit 6) y sigue como la 0xE7 con el bajo
	pop hl			;4ca4
L_4CA5:
	inc hl			;4ca5   ; un byte del periodo de la envolvente (0xD29F)...
	ld a,(hl)			;4ca6   ; el byte siguiente
	ld (0d29fh),a		;4ca7   ; guarda el periodo de la envolvente del PSG, alto (registro 12)
	ld de,0d29ch		;4caa   ; ...con el bit 6 de 0xD29C
	ld a,(de)			;4cad   ; se manda el periodo alto
	set 6,a		;4cae
	ld (de),a			;4cb0
	jp L_4CB5		;4cb1   ; y el otro (0x4CB5)
orden_E7:		; 0xE7: el periodo bajo de la envolvente del PSG (0xD29E, se manda con 0xD29C bit 7) y el canal con envolvente (IX+0D bit 2)
	pop hl			;4cb4
L_4CB5:
	inc hl			;4cb5
	ld a,(hl)			;4cb6   ; el byte siguiente
	ld (0d29eh),a		;4cb7   ; guarda el periodo de la envolvente del PSG, bajo (registro 11)
	ld de,0d29ch		;4cba   ; apunta a que hay que mandar al PSG: bits 0-3 el ruido, 5-7 la envolvente
	ld a,(de)			;4cbd   ; se manda el periodo bajo
	set 7,a		;4cbe
	ld (de),a			;4cc0
	set 2,(ix+00dh)		;4cc1   ; pone a uno el bit 2 de las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
	ret			;4cc5
orden_E8:		; 0xE8: sin ruido ni envolvente del PSG
	pop hl			;4cc6
L_4CC7:
	ld de,0d29ch		;4cc7   ; apunta a que hay que mandar al PSG: bits 0-3 el ruido, 5-7 la envolvente
	ld a,(de)			;4cca
	and 01fh		;4ccb
	ld (de),a			;4ccd
	ld a,(ix+00dh)		;4cce   ; IX+0D bits 2-3 a cero
	and 0f3h		;4cd1
	ld (ix+00dh),a		;4cd3
	ret			;4cd6
orden_E9:		; 0xE9: la unidad de duracion
	pop hl			;4cd7
	inc hl			;4cd8   ; el tempo
	ld a,(hl)			;4cd9
	ld (ix+014h),a		;4cda
	ret			;4cdd
orden_EA:		; 0xEA: el volumen (cifra baja) y lo que queda por debajo (cifra alta, IX+36)
	pop hl			;4cde
	inc hl			;4cdf
	ld a,(hl)			;4ce0   ; el nibble alto: con el, ataque
	and 0f0h		;4ce1
	jr z,L_4CF2		;4ce3
	rrca			;4ce5
	rrca			;4ce6
	rrca			;4ce7
	rrca			;4ce8
	ld (ix+036h),a		;4ce9   ; lo que sube en el ataque
	set 0,(ix+030h)		;4cec   ; pone a uno el bit 0 de las marcas IX+30 (la envolvente: ataque, bajada, segunda envolvente)
	jr L_4CF6		;4cf0
L_4CF2:
	res 0,(ix+030h)		;4cf2   ; pone a cero el bit 0 de las marcas IX+30 (la envolvente: ataque, bajada, segunda envolvente)
L_4CF6:
	ld a,(hl)			;4cf6   ; el nibble bajo: el volumen
	and 00fh		;4cf7
	ld (ix+015h),a		;4cf9
	ret			;4cfc
orden_EB:		; 0xEB: la primera envolvente: ataque, paso, cuanto baja y la caida final
	pop hl			;4cfd
	inc hl			;4cfe   ; el byte siguiente
	ld a,(ix+00fh)		;4cff   ; lee las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	and 080h		;4d02
	ld (ix+00fh),a		;4d04   ; guarda las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ld a,(hl)			;4d07   ; el ataque, nibble alto
	and 0f0h		;4d08
	rrca			;4d0a
	rrca			;4d0b
	rrca			;4d0c
	rrca			;4d0d
	cp 008h		;4d0e   ; 8 o mas: subiendo
	jp nc,L_4D17		;4d10
	set 2,(ix+00fh)		;4d13   ; pone a uno el bit 2 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
L_4D17:
	res 3,a		;4d17   ; los 3 bits + 1
	inc a			;4d19
	bit 2,(ix+00fh)		;4d1a   ; mira el bit 2 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	jp nz,L_4D25		;4d1e
	set 1,(ix+00fh)		;4d21   ; pone a uno el bit 1 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
L_4D25:
	ld (ix+021h),a		;4d25
	ld a,(hl)			;4d28   ; la caida, nibble bajo
	and 00fh		;4d29
	cp 008h		;4d2b
	jp c,L_4D34		;4d2d
	set 4,(ix+00fh)		;4d30   ; pone a uno el bit 4 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
L_4D34:
	res 3,a		;4d34   ; los 3 bits + 1
	inc a			;4d36
	ld (ix+022h),a		;4d37
	inc hl			;4d3a
	ld a,(hl)			;4d3b   ; el sosten y el final
	and 0f0h		;4d3c
	rrca			;4d3e
	rrca			;4d3f
	rrca			;4d40
	rrca			;4d41
	ld (ix+023h),a		;4d42
	ld a,(hl)			;4d45
	and 00fh		;4d46
	ld (ix+024h),a		;4d48
	set 0,(ix+00fh)		;4d4b   ; pone a uno el bit 0 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ret			;4d4f
orden_EC:		; 0xEC: sin envolvente
	pop hl			;4d50
	ld a,(ix+00fh)		;4d51   ; lee las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	and 080h		;4d54
	ld (ix+00fh),a		;4d56   ; guarda las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ret			;4d59
orden_ED:		; 0xED: el volumen de arranque (cifra baja) y cuanto baja (alta, IX+35)
	pop hl			;4d5a
	inc hl			;4d5b
	ld a,(hl)			;4d5c
	and 0f0h		;4d5d
	rrca			;4d5f
	rrca			;4d60
	rrca			;4d61
	rrca			;4d62
	jp z,L_4D74		;4d63
	ld (ix+035h),a		;4d66   ; con el, el bit 0 de ix+0x30
	ld a,(hl)			;4d69   ; el bajo: ix+0x25
	and 00fh		;4d6a
	ld (ix+025h),a		;4d6c
	set 0,(ix+030h)		;4d6f   ; pone a uno el bit 0 de las marcas IX+30 (la envolvente: ataque, bajada, segunda envolvente)
	ret			;4d73
L_4D74:
	res 0,(ix+030h)		;4d74   ; pone a cero el bit 0 de las marcas IX+30 (la envolvente: ataque, bajada, segunda envolvente)
	ld a,(hl)			;4d78
	ld (ix+025h),a		;4d79
	ret			;4d7c
orden_EE:		; 0xEE: lo que se suma al periodo
	pop hl			;4d7d
	inc hl			;4d7e
	ld a,(hl)			;4d7f   ; el ajuste
	ld (ix+026h),a		;4d80
	set 1,(ix+00eh)		;4d83   ; pone a uno el bit 1 de las marcas IX+0E (bateria, desafinado, vibrato, periodo del SCC, volumen restado)
	ret			;4d87
orden_EF:		; 0xEF: sin sumar
	pop hl			;4d88
	res 1,(ix+00eh)		;4d89   ; pone a cero el bit 1 de las marcas IX+0E (bateria, desafinado, vibrato, periodo del SCC, volumen restado)
	ret			;4d8d
orden_F0:		; 0xF0: sin vibrato
	pop hl			;4d8e
	ld a,(ix+00eh)		;4d8f   ; lee las marcas IX+0E (bateria, desafinado, vibrato, periodo del SCC, volumen restado)
	and 0e2h		;4d92
	ld (ix+00eh),a		;4d94   ; guarda las marcas IX+0E (bateria, desafinado, vibrato, periodo del SCC, volumen restado)
	ret			;4d97
orden_F1:		; 0xF1: el vibrato: el paso (cifra alta) y cuanto mueve (baja)
	pop hl			;4d98
	inc hl			;4d99
	ld a,(ix+00eh)		;4d9a   ; lee las marcas IX+0E (bateria, desafinado, vibrato, periodo del SCC, volumen restado)
	or 014h		;4d9d
	ld (ix+00eh),a		;4d9f   ; guarda las marcas IX+0E (bateria, desafinado, vibrato, periodo del SCC, volumen restado)
	ld a,(hl)			;4da2   ; la amplitud, nibble bajo
	and 00fh		;4da3
	ld (ix+01ch),a		;4da5
	ld a,(hl)			;4da8   ; la velocidad, nibble alto
	and 0f0h		;4da9
	rrca			;4dab
	rrca			;4dac
	rrca			;4dad
	rrca			;4dae
	ld (ix+01bh),a		;4daf
	ret			;4db2
orden_F2:		; 0xF2: la espera del vibrato
	pop hl			;4db3
	inc hl			;4db4
	ld a,(hl)			;4db5   ; el retardo
	ld (ix+01ah),a		;4db6
	ld a,(ix+00eh)		;4db9   ; lee las marcas IX+0E (bateria, desafinado, vibrato, periodo del SCC, volumen restado)
	or 00ch		;4dbc
	ld (ix+00eh),a		;4dbe   ; guarda las marcas IX+0E (bateria, desafinado, vibrato, periodo del SCC, volumen restado)
	ret			;4dc1
orden_F3:		; 0xF3: IX+0E bit 3 a cero
	pop hl			;4dc2
	res 3,(ix+00eh)		;4dc3   ; pone a cero el bit 3 de las marcas IX+0E (bateria, desafinado, vibrato, periodo del SCC, volumen restado)
	ret			;4dc7
orden_F4:		; 0xF4: nada (pop hl / ret), igual que en Nemesis 3
	pop hl			;4dc8
	ret			;4dc9
orden_F5:		; 0xF5: nada (pop hl / ret); en Nemesis 3 es el volumen y el periodo alto en una cifra cada uno (IX+0E bit 5)
	pop hl			;4dca
	ret			;4dcb
orden_F6:		; 0xF6: nada (pop hl / ret); en Nemesis 3 quita lo de la 0xF5 (IX+0E bits 5 y 6)
	pop hl			;4dcc
	ret			;4dcd
orden_F7:		; 0xF7: nada (pop hl / ret); en Nemesis 3 resta IX+2F al volumen
	pop hl			;4dce
	ret			;4dcf
orden_F8:		; 0xF8: la forma de onda del SCC (tabla 0x56AF); con el bit 7, la onda que cambia y su velocidad
	pop hl			;4dd0
	inc hl			;4dd1
	ld a,(hl)			;4dd2
	bit 7,a		;4dd3
	jr nz,L_4DFA		;4dd5
	set 7,(ix+00fh)		;4dd7   ; pone a uno el bit 7 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	res 7,(ix+00dh)		;4ddb   ; pone a cero el bit 7 de las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
	res 6,(ix+00dh)		;4ddf   ; pone a cero el bit 6 de las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
	res 3,(ix+03ch)		;4de3   ; pone a cero el bit 3 de las marcas del deslizamiento (bit 6 en marcha, 7 hacia arriba)
L_4DE7:
	ld de,056afh		;4de7   ; la entrada A de la tabla de 0x56AF (2 bytes)
	add a,a			;4dea   ; 2 bytes por forma
	add a,e			;4deb
	ld e,a			;4dec
	jr nc,L_4DF0		;4ded
	inc d			;4def
L_4DF0:
	ld a,(de)			;4df0   ; la direccion de la forma de onda
	ld (ix+027h),a		;4df1
	inc de			;4df4
	ld a,(de)			;4df5
	ld (ix+028h),a		;4df6   ; guarda la forma de onda del SCC (alta)
	ret			;4df9
L_4DFA:
	set 7,(ix+00fh)		;4dfa   ; pone a uno el bit 7 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	set 6,(ix+00dh)		;4dfe   ; pone a uno el bit 6 de las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
	set 7,(ix+00dh)		;4e02   ; pone a uno el bit 7 de las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
	res 3,(ix+03ch)		;4e06   ; pone a cero el bit 3 de las marcas del deslizamiento (bit 6 en marcha, 7 hacia arriba)
	ld a,(hl)			;4e0a
	and 07fh		;4e0b
	call L_4DE7		;4e0d   ; la entrada A de la tabla de 0x56AF (2 bytes)
	inc hl			;4e10
	ld a,(hl)			;4e11
	bit 7,a		;4e12
	jr nz,L_4E1C		;4e14
	res 4,(ix+00dh)		;4e16   ; pone a cero el bit 4 de las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
	jr L_4E20		;4e1a
L_4E1C:
	set 4,(ix+00dh)		;4e1c   ; pone a uno el bit 4 de las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
L_4E20:
	bit 6,a		;4e20   ; el bit 6: el bit 5 de ix+0x0D
	jr nz,L_4E2A		;4e22
	res 5,(ix+00dh)		;4e24   ; pone a cero el bit 5 de las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
	jr L_4E2E		;4e28
L_4E2A:
	set 5,(ix+00dh)		;4e2a   ; pone a uno el bit 5 de las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
L_4E2E:
	and 03fh		;4e2e
	ld (ix+032h),a		;4e30
	ret			;4e33
orden_F9:		; 0xF9: salta y guarda la vuelta (IX+7/8)
	pop hl			;4e34
	call L_4E53		;4e35   ; salta_partitura: HL = la direccion de detras - 1
	ld (ix+007h),e		;4e38
	ld (ix+008h),d		;4e3b
	ret			;4e3e
orden_FA:		; 0xFA: vuelve alli
	pop hl			;4e3f
	ld l,(ix+007h)		;4e40
	ld h,(ix+008h)		;4e43
	ret			;4e46
orden_FB:		; 0xFB: repite: las veces y la direccion (cuenta en IX+5)
	pop hl			;4e47
	inc hl			;4e48   ; el byte siguiente: cuantas vueltas
	ld a,(ix+005h)		;4e49
	inc a			;4e4c   ; una vuelta mas
	cp (hl)			;4e4d
	jr z,L_4E5A		;4e4e   ; ya estan todas: sigue
	ld (ix+005h),a		;4e50
L_4E53:
	inc hl			;4e53   ; la direccion de la vuelta (2 bytes)...
	ld e,(hl)			;4e54
	inc hl			;4e55
	ld d,(hl)			;4e56
	ex de,hl			;4e57   ; ...a HL, uno antes (se suma al leer)
	dec hl			;4e58
	ret			;4e59
L_4E5A:
	inc hl			;4e5a
	inc hl			;4e5b
	ld (ix+005h),000h		;4e5c
	ret			;4e60
orden_FC:		; 0xFC: otro bucle (cuenta en IX+6)
	pop hl			;4e61
	inc hl			;4e62
	ld a,(ix+006h)		;4e63
	inc a			;4e66   ; una vuelta mas
	cp (hl)			;4e67
	jr z,L_4E6F		;4e68   ; ya estan todas: sigue detras
	ld (ix+006h),a		;4e6a
	jr L_4E53		;4e6d
L_4E6F:
	inc hl			;4e6f   ; sigue detras de la direccion
	inc hl			;4e70
	ld (ix+006h),000h		;4e71
	ret			;4e75
orden_FD:		; 0xFD: salta
	pop hl			;4e76
	jr L_4E53		;4e77
orden_FE:		; 0xFE: el modo del canal; al pasar al 1 guarda IX+0E/0F y al salir los devuelve
	pop hl			;4e79
	inc hl			;4e7a   ; el byte siguiente: la clase
	ld b,(ix+009h)		;4e7b
	ld a,(hl)			;4e7e
	ld (ix+009h),a		;4e7f
	cp 001h		;4e82   ; a la clase 1: se guardan las banderas
	ld a,b			;4e84
	jp z,L_4E9F		;4e85
	cp 001h		;4e88   ; de la clase 1: se devuelven
	ret nz			;4e8a
	ld a,(ix+00eh)		;4e8b   ; lee las marcas IX+0E (bateria, desafinado, vibrato, periodo del SCC, volumen restado)
	ld (ix+02ah),a		;4e8e
	ld a,(ix+00fh)		;4e91   ; lee las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ld (ix+02bh),a		;4e94
	xor a			;4e97   ; los efectos a 0
	ld (ix+00eh),a		;4e98   ; guarda las marcas IX+0E (bateria, desafinado, vibrato, periodo del SCC, volumen restado)
	ld (ix+00fh),a		;4e9b   ; guarda las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ret			;4e9e
L_4E9F:
	cp 001h		;4e9f
	ret z			;4ea1
	ld a,(ix+02ah)		;4ea2
	ld (ix+00eh),a		;4ea5   ; guarda las marcas IX+0E (bateria, desafinado, vibrato, periodo del SCC, volumen restado)
	ld a,(ix+02bh)		;4ea8
	ld (ix+00fh),a		;4eab   ; guarda las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ret			;4eae
L_4EAF:
	and 00fh		;4eaf   ; el numero de la orden
	push hl			;4eb1
	ld hl,04ebfh		;4eb2   ; su manejador
	add a,a			;4eb5   ; x 2: su palabra
	ld e,a			;4eb6
	ld d,000h		;4eb7
	add hl,de			;4eb9
	ld e,(hl)			;4eba
	inc hl			;4ebb
	ld d,(hl)			;4ebc
	ex de,hl			;4ebd   ; HL = el destino
	jp (hl)			;4ebe   ; la orden

; ----------------------------------------------------------------------
; DATOS tabla_ordenes_D0: las ordenes 0xD0-0xDF (16): la rutina de cada una,
;   que 0x4EAF toma con (orden and 0x0F) x 2
;   0x4ebf..0x4edf  (32 bytes)
DATA_tabla_ordenes_D0:
	defw 04edfh,04edfh,04edfh,04edfh,04edfh,04edfh,04eeah,04f05h	; 4ebf
	defw 04f1ch,04f26h,04f28h,04f2ah,04f31h,04f37h,0501ah,0501ah	; 4ecf

; ======================================================================
; CODIGO 0x4edf..0x50ed  (526 bytes)
; ======================================================================


orden_D0_D5:		; 0xD0-0xD5: la octava (y su copia en IX+29)
	pop hl			;4edf
	ld a,(hl)			;4ee0   ; el nibble bajo de la orden: la octava
	and 00fh		;4ee1
	ld (ix+016h),a		;4ee3
	ld (ix+029h),a		;4ee6   ; guarda la octava, para elegir el guion de bateria
	ret			;4ee9
orden_D6:		; 0xD6: el deslizamiento: IX+39 el paso, IX+3A los cuadros
	pop hl			;4eea
	ld a,(ix+03ch)		;4eeb   ; lee las marcas del deslizamiento (bit 6 en marcha, 7 hacia arriba)
	or 050h		;4eee
	ld (ix+03ch),a		;4ef0   ; guarda las marcas del deslizamiento (bit 6 en marcha, 7 hacia arriba)
	res 7,(ix+03ch)		;4ef3   ; pone a cero el bit 7 de las marcas del deslizamiento (bit 6 en marcha, 7 hacia arriba)
	inc hl			;4ef7
	ld a,(hl)			;4ef8
	ld (ix+039h),a		;4ef9
	inc hl			;4efc
	ld a,(hl)			;4efd
	ld (ix+03ah),a		;4efe   ; guarda la cuenta del deslizamiento
	ld (ix+03bh),a		;4f01   ; guarda los cuadros del deslizamiento
	ret			;4f04
orden_D7:		; 0xD7: lo mismo hacia el otro lado (IX+3C bit 7)
	pop hl			;4f05   ; HL en la orden
	ld a,(ix+03ch)		;4f06   ; lee las marcas del deslizamiento (bit 6 en marcha, 7 hacia arriba)
	or 0d0h		;4f09
	ld (ix+03ch),a		;4f0b   ; guarda las marcas del deslizamiento (bit 6 en marcha, 7 hacia arriba)
	inc hl			;4f0e   ; el paso del deslizamiento
	ld a,(hl)			;4f0f
	ld (ix+039h),a		;4f10
	inc hl			;4f13
	ld a,(hl)			;4f14   ; cuantos pasos
	ld (ix+03ah),a		;4f15   ; guarda la cuenta del deslizamiento
	ld (ix+03bh),a		;4f18   ; guarda los cuadros del deslizamiento
	ret			;4f1b
orden_D8:		; 0xD8: sin deslizamiento
	pop hl			;4f1c
	ld a,(ix+03ch)		;4f1d   ; lee las marcas del deslizamiento (bit 6 en marcha, 7 hacia arriba)
	and 00fh		;4f20   ; sin las banderas de deslizamiento
	ld (ix+03ch),a		;4f22   ; guarda las marcas del deslizamiento (bit 6 en marcha, 7 hacia arriba)
	ret			;4f25
orden_D9:		; 0xD9: nada (pop hl / ret), igual que en Nemesis 3
	pop hl			;4f26
	ret			;4f27
orden_DA:		; 0xDA: nada (pop hl / ret), igual que en Nemesis 3
	pop hl			;4f28
	ret			;4f29
orden_DB:		; 0xDB: el volumen minimo
	pop hl			;4f2a
	inc hl			;4f2b
	ld a,(hl)			;4f2c   ; el volumen minimo
	ld (ix+034h),a		;4f2d
	ret			;4f30
orden_DC:		; 0xDC: sin volumen minimo
	pop hl			;4f31
	xor a			;4f32
	ld (ix+034h),a		;4f33
	ret			;4f36
orden_DD:		; 0xDD: la segunda envolvente: ataque y paso de la cifra alta y baja; las bajadas del byte siguiente, en dieciseisavos (divididas por IX+22)
	pop hl			;4f37
	inc hl			;4f38   ; el byte siguiente
	ld a,(ix+00fh)		;4f39   ; lee las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	and 080h		;4f3c
	ld (ix+00fh),a		;4f3e   ; guarda las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ld a,(hl)			;4f41   ; el ataque
	and 0f0h		;4f42
	rrca			;4f44
	rrca			;4f45
	rrca			;4f46
	rrca			;4f47
	cp 008h		;4f48   ; 8 o mas: subiendo
	jp nc,L_4F51		;4f4a
	set 2,(ix+00fh)		;4f4d   ; pone a uno el bit 2 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
L_4F51:
	res 3,a		;4f51   ; los 3 bits + 1
	inc a			;4f53
	bit 2,(ix+00fh)		;4f54   ; mira el bit 2 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	jp nz,L_4F5F		;4f58
	set 1,(ix+00fh)		;4f5b   ; pone a uno el bit 1 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
L_4F5F:
	ld (ix+021h),a		;4f5f
	ld a,(hl)			;4f62   ; la caida
	and 00fh		;4f63
	ld (ix+022h),a		;4f65
	inc hl			;4f68
	ld a,(hl)			;4f69   ; el sosten y el final
	and 0f0h		;4f6a
	rrca			;4f6c
	rrca			;4f6d
	rrca			;4f6e
	rrca			;4f6f
	ld (ix+023h),a		;4f70
	ld a,(hl)			;4f73
	and 00fh		;4f74
	ld (ix+024h),a		;4f76
	ld b,a			;4f79
	ld a,(ix+023h)		;4f7a
	sub b			;4f7d   ; lo que baja entre el sosten y el final
	ld (ix+038h),a		;4f7e
	ld e,000h		;4f81   ; D:E = el sosten / la caida, con fraccion
	ld d,000h		;4f83
	ld b,(ix+022h)		;4f85
	ld a,(ix+023h)		;4f88
L_4F8B:
	sub b			;4f8b   ; la parte entera
	jr c,L_4F97		;4f8c
	inc d			;4f8e
	ld (ix+023h),a		;4f8f
	or a			;4f92
	jr z,L_4FB4		;4f93
	jr L_4F8B		;4f95
L_4F97:
	ld a,b			;4f97   ; la fraccion, de 16 en 16
	ld b,(ix+023h)		;4f98
	sub b			;4f9b
	rlca			;4f9c
	rlca			;4f9d
	rlca			;4f9e
	rlca			;4f9f
	and 0f0h		;4fa0
	ld (ix+023h),a		;4fa2
	ld b,(ix+022h)		;4fa5
divide_bajada_1:		; orden 0xDD: E = cuantas veces cabe B (IX+22) en A, restando; lo que queda, en IX+23
	sub b			;4fa8   ; resta una vez
	jr c,L_4FB4		;4fa9   ; no cabe: acabado
	inc e			;4fab   ; una mas
	ld (ix+023h),a		;4fac   ; lo que queda, en IX+23
	or a			;4faf   ; exacto?
	jr z,L_4FB4		;4fb0   ; si: acabado
	jr divide_bajada_1		;4fb2   ; otra vuelta
L_4FB4:
	ld a,e			;4fb4   ; la fraccion (complemento)
	or a			;4fb5
	jr z,L_4FBB		;4fb6
	cpl			;4fb8
	and 00fh		;4fb9
L_4FBB:
	ld (ix+023h),a		;4fbb
	ld a,d			;4fbe   ; la parte entera en el nibble alto
	rlca			;4fbf
	rlca			;4fc0
	rlca			;4fc1
	rlca			;4fc2
	and 0f0h		;4fc3
	or (ix+023h)		;4fc5
	ld (ix+023h),a		;4fc8
	ld e,000h		;4fcb   ; lo mismo con el final
	ld d,000h		;4fcd
	ld b,(ix+022h)		;4fcf
	ld a,(ix+024h)		;4fd2
L_4FD5:
	sub b			;4fd5   ; la parte entera
	jr c,L_4FE1		;4fd6
	inc d			;4fd8
	ld (ix+024h),a		;4fd9
	or a			;4fdc
	jr z,L_4FFE		;4fdd
	jr L_4FD5		;4fdf
L_4FE1:
	ld a,b			;4fe1   ; la fraccion
	ld b,(ix+024h)		;4fe2
	sub b			;4fe5
	rlca			;4fe6
	rlca			;4fe7
	rlca			;4fe8
	rlca			;4fe9
	and 0f0h		;4fea
	ld (ix+024h),a		;4fec
	ld b,(ix+022h)		;4fef
divide_bajada_2:		; lo mismo con la segunda bajada: E veces, lo que queda en IX+24
	sub b			;4ff2   ; resta una vez
	jr c,L_4FFE		;4ff3   ; no cabe: acabado
	inc e			;4ff5   ; una mas
	ld (ix+024h),a		;4ff6   ; lo que queda, en IX+24
	or a			;4ff9   ; exacto?
	jr z,L_4FFE		;4ffa   ; si: acabado
	jr divide_bajada_2		;4ffc   ; otra vuelta
L_4FFE:
	ld a,e			;4ffe   ; la fraccion (complemento)
	or a			;4fff
	jr z,L_5005		;5000
	cpl			;5002
	and 00fh		;5003
L_5005:
	ld (ix+024h),a		;5005
	ld a,d			;5008   ; la parte entera en el nibble alto
	rlca			;5009
	rlca			;500a
	rlca			;500b
	rlca			;500c
	and 0f0h		;500d
	or (ix+024h)		;500f
	ld (ix+024h),a		;5012
	set 6,(ix+00fh)		;5015   ; pone a uno el bit 6 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ret			;5019
orden_DE_DF:		; 0xDE, 0xDF: nada (pop hl / ret); en Nemesis 3 la 0xDE tampoco, pero la 0xDF si hace algo
	pop hl			;501a
	ret			;501b
L_501C:
	call registros_scc		;501c   ; registros_scc: los periodos que cambian, los volumenes, los canales y las ondas nuevas al SCC
	ret			;501f

; ----------------------------------------------------------------------
; -----  La salida al PSG de los canales de musica 1-3: NADIE LA LLAMA (ni call, ni jp, ni puntero en los modulos del disco; no se ejecuta con el motor sonando). Queda del motor de cartucho: aqui solo se escribe en el SCC  -----
; ----------------------------------------------------------------------
salida_psg_sin_llamar:		; los tres canales del PSG por WRTPSG (periodos y volumenes, el ruido, la envolvente y el mezclador): nadie la llama
	call psg_tres_canales		;5020   ; periodos y volumenes
	call psg_ruido		;5023   ; el ruido
	call psg_envolvente		;5026   ; la envolvente
	call psg_mezclador		;5029   ; el mezclador
	ret			;502c
psg_tres_canales:		; los registros 0-5 y 8-10 desde +0x0A, +0x0B y +0x0C de cada canal
	ld b,000h		;502d   ; registro 0...
	ld c,008h		;502f   ; ...y el volumen en el 8
	ld hl,0d00ah		;5031   ; el canal 1
	call psg_un_canal		;5034   ; el periodo bajo
	ld hl,0d04ah		;5037   ; el 2
	call psg_un_canal		;503a   ; el periodo bajo
	ld hl,0d08ah		;503d   ; el 3
	call psg_un_canal		;5040   ; el periodo bajo
	ret			;5043
psg_un_canal:		; el periodo (registros B y B+1) y el volumen (registro C); el volumen no va si +0x0D bit 3 (envolvente ya puesta), y con el bit 2 lo marca
	ld e,(hl)			;5044   ; periodo bajo
	ld a,b			;5045
	call 00093h		;5046   ; BIOS WRTPSG - Writes data to PSG-register
	inc hl			;5049
	inc b			;504a
	ld e,(hl)			;504b   ; periodo alto
	ld a,b			;504c
	call 00093h		;504d   ; BIOS WRTPSG - Writes data to PSG-register
	inc hl			;5050
	ld e,(hl)			;5051   ; el volumen
	ld a,c			;5052
	inc b			;5053
	inc c			;5054
	inc hl			;5055
	bit 3,(hl)		;5056   ; con la envolvente ya puesta, nada
	ret nz			;5058   ; ...no se escribe
	call 00093h		;5059   ; BIOS WRTPSG - Writes data to PSG-register | el volumen
	bit 2,(hl)		;505c   ; con envolvente...
	ret z			;505e
	set 3,(hl)		;505f   ; ...queda puesta
	ret			;5061
psg_ruido:		; el periodo del ruido al registro 6: 0xD29A (0xD29C bit 0) o 0xD29B (bit 2)
	ld hl,0d29ch		;5062   ; que hay que mandar
	bit 0,(hl)		;5065   ; el de 0xD29A?
	jr z,L_5077		;5067
	res 0,(hl)		;5069   ; atendido; pasa al bit 1
	set 1,(hl)		;506b
	ld a,(0d29ah)		;506d   ; 0xD29A
	ld e,a			;5070
	ld a,006h		;5071   ; registro 6
	call 00093h		;5073   ; BIOS WRTPSG - Writes data to PSG-register
	ret			;5076
L_5077:
	bit 1,(hl)		;5077   ; con el bit 1 puesto, el otro no
	ret nz			;5079
	bit 2,(hl)		;507a   ; el de 0xD29B?
	ret z			;507c
	res 2,(hl)		;507d   ; ...pasa al 3...
	set 3,(hl)		;507f
	ld a,(0d29bh)		;5081   ; 0xD29B
	ld e,a			;5084
	ld a,006h		;5085   ; registro 6
	call 00093h		;5087   ; BIOS WRTPSG - Writes data to PSG-register
	ret			;508a
psg_envolvente:		; registros 11 (0xD29E, bit 7 de 0xD29C), 12 (0xD29F, bit 6) y 13 (0xD29D, bit 5)
	ld hl,0d29ch		;508b   ; la envolvente del PSG: bit 7?
	bit 7,(hl)		;508e   ; el bajo?
	ret z			;5090
	res 7,(hl)		;5091
	ld a,(0d29eh)		;5093   ; el periodo bajo (0xD29E)...
	ld e,a			;5096
	ld a,00bh		;5097   ; registro 11
	call 00093h		;5099   ; BIOS WRTPSG - Writes data to PSG-register
	bit 6,(hl)		;509c   ; el alto?
	ret z			;509e
	res 6,(hl)		;509f
	ld a,(0d29fh)		;50a1   ; ...el alto (0xD29F) al 12
	ld e,a			;50a4
	ld a,00ch		;50a5   ; registro 12
	call 00093h		;50a7   ; BIOS WRTPSG - Writes data to PSG-register
	bit 5,(hl)		;50aa   ; la forma?
	ret z			;50ac
	res 5,(hl)		;50ad
	ld a,(0d29dh)		;50af   ; ...la forma (0xD29D) al 13
	ld e,a			;50b2
	ld a,00dh		;50b3   ; registro 13
	call 00093h		;50b5   ; BIOS WRTPSG - Writes data to PSG-register
	ret			;50b8
psg_mezclador:		; el registro 7 con la clase de cada canal (+0x0D bits 0-1) por las tablas de 0x50ED; copia en 0xD298
	ld hl,0d00dh		;50b9   ; la clase del canal 1
	ld a,(hl)			;50bc
	ld hl,050edh		;50bd   ; su tabla
	call suma_clase		;50c0
	ld b,(hl)			;50c3   ; B
	ld hl,0d04dh		;50c4   ; la del 2
	ld a,(hl)			;50c7
	ld hl,050f1h		;50c8
	call suma_clase		;50cb
	ld c,(hl)			;50ce   ; C
	ld hl,0d08dh		;50cf   ; la del 3
	ld a,(hl)			;50d2
	ld hl,050f5h		;50d3
	call suma_clase		;50d6
	ld a,(hl)			;50d9   ; los tres juntos
	or b			;50da   ; todos juntos
	or c			;50db
	ld e,a			;50dc   ; en E
	ld (0d298h),a		;50dd   ; la copia
	ld a,007h		;50e0   ; registro 7
	call 00093h		;50e2   ; BIOS WRTPSG - Writes data to PSG-register
	ret			;50e5
suma_clase:		; HL + (A and 3)
	and 003h		;50e6   ; IX+0D & 3...
	ld e,a			;50e8
	ld d,000h		;50e9
	add hl,de			;50eb   ; ...en la tabla HL
	ret			;50ec

; ----------------------------------------------------------------------
; DATOS mezclador_por_clase: el registro 7 por clase (un bit a 1 apaga: 0
;   nada, 1 solo ruido, 2 solo tono, 3 los dos; el bit 7, el puerto B de
;   salida), 4 bytes por canal: 0x89 0x81 0x88 0x80 / 0x92 0x82 0x90 0x80 /
;   0xA4 0x84 0xA0 0x80
;   0x50ed..0x50f9  (12 bytes)
DATA_mezclador_por_clase:
	defb 089h,081h,088h,080h	; 50ed
	defb 092h,082h,090h,080h	; 50f1
	defb 0a4h,084h,0a0h,080h	; 50f5

; ======================================================================
; CODIGO 0x50f9..0x543f  (838 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; -----  La salida al SCC: copia de sus 16 registros (0xD2A2-0xD2B1) y, de cada uno, una marca de si cambio (0xD2A0-0xD2A1)  -----
; -----  La salida al SCC: copia de sus registros y, de cada uno, una marca de si cambio  -----
; ----------------------------------------------------------------------
registros_scc:		; al SCC: marca los periodos y volumenes que cambian, los canales que suenan, los registros marcados y las ondas nuevas
	call marca_cambios		;50f9   ; los periodos y volumenes que cambian
	call canales_que_suenan		;50fc   ; los canales que suenan (0xB8AF)
	call escribe_marcados		;50ff   ; los registros marcados, al SCC
	call ondas_nuevas		;5102   ; las ondas nuevas
	ret			;5105
marca_cambios:		; de cada canal del SCC (0xD0C0, 0xD100, 0xD140, 0xD180, 0xD1C0) el periodo (+0x0A, +0x0B) y el volumen (+0x0C) contra la copia: si cambia, copia nueva y su marca (0xD2A0 bits 0-7 y 0xD2A1 bits 0-1 los periodos; 0xD2A1 bits 2-6 los volumenes)
	ld ix,0d2a0h		;5106   ; las marcas
	ld bc,0d2ach		;510a   ; las copias de los volumenes
	ld de,0d2a2h		;510d   ; las copias de los periodos
	ld hl,0d0cah		;5110   ; el canal 1 del SCC (0xD0C0): su periodo, bajo
	ld a,(de)			;5113   ; la copia
	res 0,(ix+000h)		;5114   ; sin marca...
	cp (hl)			;5118   ; igual?
	jr z,L_5121		;5119
	set 0,(ix+000h)		;511b   ; no: la marca...
	ld a,(hl)			;511f   ; ...y la copia nueva
	ld (de),a			;5120
L_5121:
	inc de			;5121   ; el periodo, alto
	inc hl			;5122
	ld a,(de)			;5123
	res 1,(ix+000h)		;5124   ; sin marca
	cp (hl)			;5128   ; igual?
	jr z,L_5131		;5129
	set 1,(ix+000h)		;512b   ; no: marca y copia
	ld a,(hl)			;512f
	ld (de),a			;5130
L_5131:
	inc de			;5131   ; el volumen
	inc hl			;5132
	res 2,(ix+001h)		;5133   ; sin marca (0xD2A1 bit 2)
	ld a,(bc)			;5137   ; la copia del volumen: igual?
	cp (hl)			;5138
	jr z,L_5141		;5139
	set 2,(ix+001h)		;513b   ; no: marca y copia
	ld a,(hl)			;513f
	ld (bc),a			;5140
L_5141:
	inc bc			;5141   ; el canal 2 (0xD100): igual, con los bits 2-3 y el 3 de 0xD2A1
	ld hl,0d10ah		;5142
	ld a,(de)			;5145
	res 2,(ix+000h)		;5146   ; igual?
	cp (hl)			;514a
	jr z,L_5153		;514b
	set 2,(ix+000h)		;514d   ; no: marca y copia
	ld a,(hl)			;5151
	ld (de),a			;5152
L_5153:
	inc de			;5153   ; el siguiente
	inc hl			;5154
	ld a,(de)			;5155   ; el periodo alto del canal 5: distinto de la copia?
	res 3,(ix+000h)		;5156   ; igual?
	cp (hl)			;515a
	jr z,L_5163		;515b
	set 3,(ix+000h)		;515d   ; si: la marca (0xD2A0 bit 3)...
	ld a,(hl)			;5161   ; ...y la copia nueva
	ld (de),a			;5162
L_5163:
	inc de			;5163   ; el siguiente
	inc hl			;5164
	res 3,(ix+001h)		;5165   ; el volumen: 0xD2A1 bit 3
	ld a,(bc)			;5169   ; distinto?
	cp (hl)			;516a
	jr z,L_5173		;516b
	set 3,(ix+001h)		;516d   ; no: marca y copia
	ld a,(hl)			;5171   ; la copia nueva
	ld (bc),a			;5172
L_5173:
	inc bc			;5173   ; el canal 3 (0xD140): bits 4-5 y el 4 de 0xD2A1
	ld hl,0d14ah		;5174
	ld a,(de)			;5177
	res 4,(ix+000h)		;5178   ; igual?
	cp (hl)			;517c
	jr z,L_5185		;517d
	set 4,(ix+000h)		;517f   ; no: marca y copia
	ld a,(hl)			;5183
	ld (de),a			;5184
L_5185:
	inc de			;5185
	inc hl			;5186
	ld a,(de)			;5187   ; el periodo alto del canal 6: distinto?
	res 5,(ix+000h)		;5188
	cp (hl)			;518c
	jr z,L_5195		;518d
	set 5,(ix+000h)		;518f   ; la marca (0xD2A0 bit 5)...
	ld a,(hl)			;5193   ; ...y la copia nueva
	ld (de),a			;5194
L_5195:
	inc de			;5195
	inc hl			;5196
	res 4,(ix+001h)		;5197   ; el volumen: 0xD2A1 bit 4
	ld a,(bc)			;519b   ; distinto?
	cp (hl)			;519c
	jr z,L_51A5		;519d
	set 4,(ix+001h)		;519f
	ld a,(hl)			;51a3   ; la copia nueva
	ld (bc),a			;51a4
L_51A5:
	inc bc			;51a5   ; el canal 4 (0xD180): bits 6-7 y el 5 de 0xD2A1
	ld hl,0d18ah		;51a6
	ld a,(de)			;51a9
	res 6,(ix+000h)		;51aa   ; igual?
	cp (hl)			;51ae
	jr z,L_51B7		;51af
	set 6,(ix+000h)		;51b1   ; no: marca y copia
	ld a,(hl)			;51b5
	ld (de),a			;51b6
L_51B7:
	inc de			;51b7
	inc hl			;51b8
	ld a,(de)			;51b9   ; el periodo alto del canal 7: distinto?
	res 7,(ix+000h)		;51ba
	cp (hl)			;51be
	jr z,L_51C7		;51bf
	set 7,(ix+000h)		;51c1   ; la marca (0xD2A0 bit 7)...
	ld a,(hl)			;51c5   ; ...y la copia nueva
	ld (de),a			;51c6
L_51C7:
	inc de			;51c7
	inc hl			;51c8
	res 5,(ix+001h)		;51c9   ; el volumen: 0xD2A1 bit 5
	ld a,(bc)			;51cd   ; distinto?
	cp (hl)			;51ce
	jr z,L_51D7		;51cf
	set 5,(ix+001h)		;51d1
	ld a,(hl)			;51d5   ; la copia nueva
	ld (bc),a			;51d6
L_51D7:
	inc bc			;51d7   ; el canal 5 (0xD1C0): 0xD2A1 bits 0-1 y el 6
	ld hl,0d1cah		;51d8
	ld a,(de)			;51db
	res 0,(ix+001h)		;51dc   ; igual?
	cp (hl)			;51e0
	jr z,L_51E9		;51e1
	set 0,(ix+001h)		;51e3   ; no: marca y copia
	ld a,(hl)			;51e7
	ld (de),a			;51e8
L_51E9:
	inc de			;51e9
	inc hl			;51ea
	ld a,(de)			;51eb   ; el periodo alto del canal 8: distinto?
	res 1,(ix+001h)		;51ec
	cp (hl)			;51f0
	jr z,L_51F9		;51f1
	set 1,(ix+001h)		;51f3   ; la marca (0xD2A1 bit 1)...
	ld a,(hl)			;51f7   ; ...y la copia nueva
	ld (de),a			;51f8
L_51F9:
	inc de			;51f9
	inc hl			;51fa
	res 6,(ix+001h)		;51fb   ; el volumen: 0xD2A1 bit 6
	ld a,(bc)			;51ff   ; distinto?
	cp (hl)			;5200
	jr z,L_5209		;5201
	set 6,(ix+001h)		;5203
	ld a,(hl)			;5207   ; la copia nueva
	ld (bc),a			;5208
L_5209:
	inc bc			;5209
	ret			;520a
canales_que_suenan:		; E = un bit por canal del SCC con algo puesto en +0x0D; si no es lo de la copia (0xD2B1), copia nueva y 0xD2A1 bit 7
	ld e,000h		;520b   ; ninguno
	ld hl,0d0cdh		;520d   ; el canal 1 (0xD0CD)
	ld c,001h		;5210   ; su bit
	ld a,(hl)			;5212   ; algo puesto?
	or a			;5213
	jr z,L_5217		;5214
	ld a,c			;5216   ; si: su bit a E
L_5217:
	or e			;5217
	ld e,a			;5218
	ld hl,0d10dh		;5219   ; el 2 (0xD10D)
	sla c		;521c   ; el bit siguiente
	ld a,(hl)			;521e
	or a			;521f
	jr z,L_5223		;5220
	ld a,c			;5222
L_5223:
	or e			;5223
	ld e,a			;5224
	ld hl,0d14dh		;5225   ; el modo del canal 6 (0xD14D)
	sla c		;5228   ; su bit
	ld a,(hl)			;522a
	or a			;522b
	jr z,L_522F		;522c
	ld a,c			;522e
L_522F:
	or e			;522f
	ld e,a			;5230
	ld hl,0d18dh		;5231   ; el del 7 (0xD18D)
	sla c		;5234   ; su bit
	ld a,(hl)			;5236
	or a			;5237
	jr z,L_523B		;5238
	ld a,c			;523a
L_523B:
	or e			;523b
	ld e,a			;523c
	ld hl,0d1cdh		;523d   ; el del 8 (0xD1CD)
	sla c		;5240   ; su bit
	ld a,(hl)			;5242
	or a			;5243
	jr z,L_5247		;5244
	ld a,c			;5246
L_5247:
	or e			;5247
	ld e,a			;5248
	ld hl,0d2b1h		;5249   ; la copia
	ld a,(hl)			;524c
	cp e			;524d   ; igual?
	jr z,L_5257		;524e
	ld (hl),e			;5250   ; no: la nueva...
	ld hl,0d2a1h		;5251   ; ...y su marca (0xD2A1 bit 7)
	set 7,(hl)		;5254
	ret			;5256
L_5257:
	ld hl,0d2a1h		;5257   ; igual: sin marca
	res 7,(hl)		;525a
	ret			;525c
escribe_marcados:		; los 16 registros 0xB8A0-0xB8AF: el que tenga la marca puesta, de la copia al SCC
	ld ix,0d2a0h		;525d   ; las marcas
	ld hl,0d2a2h		;5261   ; las copias
	ld de,0b8a0h		;5264   ; el primer registro: el periodo del canal 1 (0xB8A0)
	bit 0,(ix+000h)		;5267   ; cambio?
	jr z,L_5270		;526b
	call escribe_registro		;526d   ; si: lo escribe
L_5270:
	inc hl			;5270   ; el siguiente
	inc de			;5271
	bit 1,(ix+000h)		;5272   ; y asi con los 16 (bits de 0xD2A0 y luego 0xD2A1)
	jr z,L_527B		;5276
	call escribe_registro		;5278
L_527B:
	inc hl			;527b
	inc de			;527c
	bit 2,(ix+000h)		;527d
	jr z,L_5286		;5281
	call escribe_registro		;5283
L_5286:
	inc hl			;5286
	inc de			;5287
	bit 3,(ix+000h)		;5288
	jr z,L_5291		;528c
	call escribe_registro		;528e
L_5291:
	inc hl			;5291
	inc de			;5292
	bit 4,(ix+000h)		;5293
	jr z,L_529C		;5297
	call escribe_registro		;5299
L_529C:
	inc hl			;529c
	inc de			;529d
	bit 5,(ix+000h)		;529e
	jr z,L_52A7		;52a2
	call escribe_registro		;52a4
L_52A7:
	inc hl			;52a7
	inc de			;52a8
	bit 6,(ix+000h)		;52a9
	jr z,L_52B2		;52ad
	call escribe_registro		;52af
L_52B2:
	inc hl			;52b2
	inc de			;52b3
	bit 7,(ix+000h)		;52b4
	jr z,L_52BD		;52b8
	call escribe_registro		;52ba
L_52BD:
	inc hl			;52bd
	inc de			;52be
	bit 0,(ix+001h)		;52bf
	jr z,L_52C8		;52c3
	call escribe_registro		;52c5
L_52C8:
	inc hl			;52c8
	inc de			;52c9
	bit 1,(ix+001h)		;52ca
	jr z,L_52D3		;52ce
	call escribe_registro		;52d0
L_52D3:
	inc hl			;52d3
	inc de			;52d4
	bit 2,(ix+001h)		;52d5
	jr z,L_52DE		;52d9
	call escribe_registro		;52db
L_52DE:
	inc hl			;52de
	inc de			;52df
	bit 3,(ix+001h)		;52e0
	jr z,L_52E9		;52e4
	call escribe_registro		;52e6
L_52E9:
	inc hl			;52e9
	inc de			;52ea
	bit 4,(ix+001h)		;52eb
	jr z,L_52F4		;52ef
	call escribe_registro		;52f1
L_52F4:
	inc hl			;52f4
	inc de			;52f5
	bit 5,(ix+001h)		;52f6
	jr z,L_52FF		;52fa
	call escribe_registro		;52fc
L_52FF:
	inc hl			;52ff
	inc de			;5300
	bit 6,(ix+001h)		;5301
	jr z,L_530A		;5305
	call escribe_registro		;5307
L_530A:
	inc hl			;530a
	inc de			;530b
	bit 7,(ix+001h)		;530c   ; el ultimo, 0xB8AF (los que suenan)
	ret z			;5310
	call escribe_registro		;5311   ; ...lo escribe
	ret			;5314
escribe_registro:		; (DE) = (HL) en el SCC: 0x80 en 0xB000 abre sus registros en 0xB800 y 3 vuelve a poner el banco 3 de RAM
	ld a,080h		;5315   ; 0x80...
	ld (0b000h),a		;5317   ; ...en el banco de 0xB000: los registros del SCC
	ld a,(hl)			;531a   ; la copia
	ld (de),a			;531b   ; al registro
	ld a,003h		;531c   ; y el banco 3 de RAM otra vez
	ld (0b000h),a		;531e
	ret			;5321
ondas_nuevas:		; canal a canal del SCC: con +0x0F bit 7 (onda nueva) copia la onda de +0x27-+0x28 a sus 32 bytes (0xB800, 0xB820... 0xB880); con +0x0D bit 6 (la que cambia) la marca sigue puesta y se copia saltando +0x31
	ld ix,0d0c0h		;5322   ; el canal 1
	bit 7,(ix+00fh)		;5326   ; onda nueva?
	jr z,L_5351		;532a
	res 7,(ix+00fh)		;532c   ; ya se atiende
	ld e,(ix+027h)		;5330   ; la onda
	ld d,(ix+028h)		;5333
	bit 6,(ix+00dh)		;5336   ; la que cambia?
	jr z,L_534A		;533a
	set 7,(ix+00fh)		;533c   ; si: se volvera a copiar el cuadro siguiente
	ex de,hl			;5340
	ld de,0b800h		;5341   ; la onda del canal 1
	call onda_que_cambia_al_scc		;5344   ; onda_que_cambia_al_scc: la onda que cambia: 32 bytes de HL saltando IX+31
	jp L_5351		;5347
L_534A:
	ex de,hl			;534a   ; no: la onda tal cual
	ld de,0b800h		;534b
	call onda_al_scc		;534e   ; copia entera
L_5351:
	ld ix,0d100h		;5351   ; el canal 2, igual (0xB820)
	bit 7,(ix+00fh)		;5355   ; mira el bit 7 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	jr z,L_5380		;5359
	res 7,(ix+00fh)		;535b   ; pone a cero el bit 7 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ld e,(ix+027h)		;535f
	ld d,(ix+028h)		;5362
	bit 6,(ix+00dh)		;5365   ; con la onda que cambia (IX+0D bit 6), saltando IX+31 entre muestras, y otra vez al cuadro siguiente
	jr z,L_5379		;5369
	set 7,(ix+00fh)		;536b   ; pone a uno el bit 7 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ex de,hl			;536f
	ld de,0b820h		;5370
	call onda_que_cambia_al_scc		;5373   ; copia 32 muestras avanzando IX+31 cada vez
	jp L_5380		;5376
L_5379:
	ex de,hl			;5379
	ld de,0b820h		;537a
	call onda_al_scc		;537d
L_5380:
	ld ix,0d140h		;5380   ; el 3 (0xB840)
	bit 7,(ix+00fh)		;5384   ; mira el bit 7 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	jr z,L_53AF		;5388
	res 7,(ix+00fh)		;538a   ; pone a cero el bit 7 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ld e,(ix+027h)		;538e
	ld d,(ix+028h)		;5391
	bit 6,(ix+00dh)		;5394   ; mira el bit 6 de las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
	jr z,L_53A8		;5398
	set 7,(ix+00fh)		;539a   ; pone a uno el bit 7 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ex de,hl			;539e
	ld de,0b840h		;539f
	call onda_que_cambia_al_scc		;53a2   ; copia 32 muestras avanzando IX+31 cada vez
	jp L_53AF		;53a5
L_53A8:
	ex de,hl			;53a8
	ld de,0b840h		;53a9
	call onda_al_scc		;53ac   ; onda_al_scc: los 32 bytes de la onda de HL al canal DE del SCC, con los canales apagados mientras
L_53AF:
	ld ix,0d180h		;53af   ; el 4 (0xB860)
	bit 7,(ix+00fh)		;53b3   ; mira el bit 7 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	jr z,L_53DE		;53b7
	res 7,(ix+00fh)		;53b9   ; pone a cero el bit 7 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ld e,(ix+027h)		;53bd
	ld d,(ix+028h)		;53c0
	bit 6,(ix+00dh)		;53c3   ; mira el bit 6 de las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
	jr z,L_53D7		;53c7
	set 7,(ix+00fh)		;53c9   ; pone a uno el bit 7 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ex de,hl			;53cd
	ld de,0b860h		;53ce
	call onda_que_cambia_al_scc		;53d1   ; copia 32 muestras avanzando IX+31 cada vez
	jp L_53DE		;53d4
L_53D7:
	ex de,hl			;53d7
	ld de,0b860h		;53d8
	call onda_al_scc		;53db   ; onda_al_scc: los 32 bytes de la onda de HL al canal DE del SCC, con los canales apagados mientras
L_53DE:
	ld ix,0d1c0h		;53de   ; el 5 (0xB880: en este modo tiene onda propia)
	bit 7,(ix+00fh)		;53e2   ; mira el bit 7 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ret z			;53e6
	res 7,(ix+00fh)		;53e7   ; pone a cero el bit 7 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ld e,(ix+027h)		;53eb
	ld d,(ix+028h)		;53ee
	bit 6,(ix+00dh)		;53f1   ; mira el bit 6 de las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
	jr z,L_5402		;53f5
	set 7,(ix+00fh)		;53f7   ; pone a uno el bit 7 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ex de,hl			;53fb
	ld de,0b880h		;53fc
	jp onda_que_cambia_al_scc		;53ff   ; onda_que_cambia_al_scc: la onda que cambia: 32 bytes de HL saltando IX+31
L_5402:
	ex de,hl			;5402
	ld de,0b880h		;5403
onda_al_scc:		; los 32 bytes de HL al SCC en DE, con los canales callados mientras (0xB8AF = 0) y luego los de la copia 0xD2B1
	ld a,080h		;5406   ; 0x80...
	ld (0b000h),a		;5408   ; ...en 0xB000: los registros del SCC
	xor a			;540b   ; ninguno suena...
	ld (0b8afh),a		;540c   ; ...mientras se cambia la onda
	ld b,020h		;540f   ; 32 bytes
L_5411:
	ld a,(hl)			;5411   ; uno
	ld (de),a			;5412
	inc hl			;5413
	inc de			;5414
	djnz L_5411		;5415   ; los 32
	ld hl,0b8afh		;5417   ; los que suenan...
	ld de,0d2b1h		;541a   ; ...los de la copia
	ld a,(de)			;541d
	ld (hl),a			;541e
	ld a,003h		;541f   ; y el banco 3 de RAM
	ld (0b000h),a		;5421
	ret			;5424
onda_que_cambia_al_scc:		; 32 bytes de HL al SCC en DE, sumando +0x31 a L tras cada uno
	ld a,080h		;5425   ; 0x80...
	ld (0b000h),a		;5427   ; ...en 0xB000: los registros del SCC
	ld b,020h		;542a   ; 32 bytes
L_542C:
	ld a,(hl)			;542c   ; uno
	ld (de),a			;542d
	ld a,l			;542e   ; el siguiente: +0x31 mas alla
	add a,(ix+031h)		;542f
	ld l,a			;5432
	jr nc,L_5436		;5433   ; con acarreo
	inc h			;5435
L_5436:
	inc de			;5436
	djnz L_542C		;5437   ; los 32
	ld a,003h		;5439   ; el banco 3 de RAM
	ld (0b000h),a		;543b
	ret			;543e

; ----------------------------------------------------------------------
; DATOS tabla_musicas (tramo): 19 punteros, uno por musica (A and 0x7F), a su
;   cabecera; la entrada 0 no se pide; leidos 36 de 38 bytes con todas las
;   piezas y efectos que pide el juego (tools/lee_datos_scc.py)
;   0x543f..0x5463  (36 bytes)  de 0x543d..0x5463 (38 bytes)
DATA_tabla_musicas_543F:
	defw 05463h,05463h,05463h,05463h,05463h,05463h,05463h,05463h	; 543f
	defw 05487h,0546fh,05487h,05487h,05487h,05487h,0547bh,05487h	; 544f
	defw 05487h,05487h	; 545f

; ----------------------------------------------------------------------
; DATOS cabeceras_musicas: las cabeceras: empieza_musica (0x425A) copia 18
;   bytes de cada una (canales, prioridad y una direccion por canal); se
;   solapan y la ultima sigue en las envolventes; leidos 48 de 48 bytes con
;   todas las piezas y efectos que pide el juego (tools/lee_datos_scc.py)
;   0x5463..0x5493  (48 bytes)
DATA_cabeceras_musicas:
	defb 01fh,010h,0a7h,065h,069h,066h,02ah,067h,03fh,068h,02dh,069h,01fh,010h,047h,06ah	; 5463  ...eif*g?h-i..Gj
	defb 06bh,06ah,08fh,06ah,0b3h,06ah,0ddh,06ah,01fh,010h,010h,06bh,034h,06bh,061h,06bh	; 5473  kj.j.j.j...k4kak
	defb 090h,06bh,0bbh,06bh,01fh,010h,0e8h,06bh,0e8h,06bh,0e8h,06bh,0e8h,06bh,0e8h,06bh	; 5483  .k.k...k.k.k.k.k

; ----------------------------------------------------------------------
; DATOS envolventes: las tablas de envolventes de volumen (tabla_b2_0 a
;   tabla_b4, segun +9 bits 2-4) y sus pasos; leidos 6 de 540 bytes con todas
;   las piezas y efectos que pide el juego (tools/lee_datos_scc.py)
;   0x5493..0x56af  (540 bytes)
DATA_envolventes:
	defb 0a7h,054h,0aeh,054h,0bbh,054h,0d0h,054h,0e9h,054h,001h,055h,01ah,055h,033h,055h	; 5493  .T.T.T.T.T.U.U3U
	defb 04eh,055h,06bh,055h,0e1h,001h,0e4h,000h,007h,005h,0ffh,0e3h,001h,0e4h,000h,08ah	; 54a3  NUkU............
	defb 000h,0e1h,004h,006h,005h,004h,003h,0ffh,0e1h,001h,0e4h,014h,007h,0e2h,001h,072h	; 54b3  ...............r
	defb 000h,0e1h,002h,0e4h,010h,003h,002h,0e1h,001h,0e4h,006h,002h,0ffh,0e2h,001h,0e5h	; 54c3  ................
	defb 00ah,000h,042h,0c1h,0b0h,0e8h,0e1h,001h,0e4h,008h,008h,007h,006h,005h,004h,003h	; 54d3  ..B.............
	defb 002h,002h,001h,001h,000h,0ffh,0e2h,002h,0e5h,009h,000h,0d0h,0a2h,080h,0e1h,002h	; 54e3  ................
	defb 0e4h,007h,006h,0e1h,001h,0e4h,003h,005h,004h,003h,002h,001h,000h,0ffh,0e2h,001h	; 54f3  ................
	defb 0a1h,02ah,091h,04ah,081h,055h,071h,060h,061h,06ah,051h,075h,041h,080h,031h,08ah	; 5503  .*.J.Uq`ajQuA.1.
	defb 021h,095h,011h,0a0h,001h,0b0h,0ffh,0e2h,001h,0b1h,05ah,091h,080h,081h,08ah,071h	; 5513  !.........Z....q
	defb 095h,061h,0a0h,051h,0aah,041h,0b5h,031h,0c0h,021h,0cah,011h,0d5h,001h,0e0h,0ffh	; 5523  .a.Q.A.1.!......
	defb 0e2h,001h,0b1h,095h,0a1h,0c0h,091h,0cah,0b1h,0d5h,071h,0e0h,061h,0eah,051h,0f5h	; 5533  ..........q.a.Q.
	defb 042h,000h,032h,00ah,022h,015h,012h,020h,002h,030h,0ffh,0e2h,001h,0c1h,0e0h,0b2h	; 5543  B.2.".. .0......
	defb 010h,0a2h,01ah,092h,025h,082h,030h,072h,03ah,062h,045h,052h,050h,042h,05ah,032h	; 5553  ....%.0r:bERPBZ2
	defb 065h,022h,070h,012h,07ah,002h,085h,0ffh,0e2h,001h,0e5h,009h,001h,0a0h,094h,050h	; 5563  e"p.z..........P
	defb 096h,000h,097h,000h,098h,000h,0ffh,08eh,055h,095h,055h,0a6h,055h,0b5h,055h,0cdh	; 5573  ........U.U.U.U.
	defb 055h,0e4h,055h,0fch,055h,015h,056h,030h,056h,045h,056h,0e1h,001h,0e4h,000h,007h	; 5583  U.U.U.V0VEV.....
	defb 005h,0ffh,0e3h,001h,0e4h,000h,098h,000h,0e1h,003h,007h,006h,005h,004h,003h,002h	; 5593  ................
	defb 001h,000h,0ffh,0e2h,001h,0e5h,009h,003h,000h,093h,0d0h,096h,000h,097h,000h,098h	; 55a3  ................
	defb 000h,0ffh,0e2h,002h,0e5h,009h,001h,020h,0a3h,000h,0e1h,002h,0e4h,007h,006h,0e1h	; 55b3  ....... ........
	defb 001h,0e4h,003h,005h,004h,003h,002h,001h,000h,0ffh,0e3h,001h,0e4h,008h,0a2h,000h	; 55c3  ................
	defb 0e4h,000h,0e2h,001h,082h,0a0h,0e0h,005h,0e1h,001h,006h,005h,004h,003h,002h,001h	; 55d3  ................
	defb 0ffh,0e2h,002h,0e5h,009h,000h,090h,0a2h,080h,0e1h,002h,0e4h,007h,006h,0e1h,001h	; 55e3  ................
	defb 0e4h,003h,005h,004h,003h,002h,001h,000h,0ffh,0e2h,001h,0a1h,02ah,091h,04ah,081h	; 55f3  ............*.J.
	defb 055h,071h,060h,061h,06ah,051h,075h,041h,080h,031h,08ah,021h,095h,011h,0a0h,001h	; 5603  Uq`ajQuA.1.!....
	defb 0b0h,0ffh,0e2h,001h,0a1h,000h,091h,00ah,081h,015h,071h,020h,071h,02ah,071h,035h	; 5613  ..........q q*q5
	defb 071h,040h,071h,04ah,071h,055h,071h,060h,071h,06ah,071h,075h,0ffh,0c1h,095h,0b1h	; 5623  q@qJqUq`qjqu....
	defb 08ah,0a1h,080h,091h,075h,091h,06ah,091h,060h,091h,055h,091h,04ah,091h,040h,081h	; 5633  ....u.j.`.U.J.@.
	defb 035h,0ffh,0c2h,000h,0b2h,00ah,0a2h,015h,092h,020h,092h,02ah,092h,035h,092h,040h	; 5643  5........ .*.5.@
	defb 092h,04ah,092h,055h,092h,060h,092h,06ah,092h,075h,092h,080h,092h,08ah,082h,095h	; 5653  .J.U.`.j.u......
	defb 0ffh,07ch,056h,07ch,056h,07ch,056h,07ch,056h,07ch,056h,07ch,056h,07ch,056h,07ch	; 5663  .|V|V|V|V|V|V|V|
	defb 056h,07ch,056h,07ch,056h,07ch,056h,07ch,056h,0ffh,095h,056h,095h,056h,095h,056h	; 5673  V|V|V|V|V..V.V.V
	defb 095h,056h,095h,056h,095h,056h,095h,056h,095h,056h,095h,056h,095h,056h,095h,056h	; 5683  .V.V.V.V.V.V.V.V
	defb 095h,056h,0ffh,0aeh,056h,0aeh,056h,0aeh,056h,0aeh,056h,0aeh,056h,0aeh,056h,0aeh	; 5693  .V..V.V.V.V.V.V.
	defb 056h,0aeh,056h,0aeh,056h,0aeh,056h,0aeh,056h,0aeh,056h,0ffh	; 56a3  V.V.V.V.V.V.

; ----------------------------------------------------------------------
; DATOS tabla_ondas: 140 punteros a las ondas (orden 0xF8); leidos 20 de 280
;   bytes con todas las piezas y efectos que pide el juego
;   (tools/lee_datos_scc.py)
;   0x56af..0x57c7  (280 bytes)
DATA_tabla_ondas:
	defw 05cefh,05d0fh,05d2fh,05d4fh,05d6fh,05d8fh,05dafh,05dcfh	; 56af
	defw 05defh,05e0fh,05e2fh,05e4fh,05e6fh,05e8fh,05eafh,05ecfh	; 56bf
	defw 05eefh,05f0fh,05f2fh,05f4fh,05f6fh,05f8fh,05fafh,05fcfh	; 56cf
	defw 05fefh,0600fh,0602fh,0604fh,0606fh,0608fh,060afh,060cfh	; 56df
	defw 060efh,0610fh,0612fh,0614fh,0616fh,0618fh,061afh,061cfh	; 56ef
	defw 061efh,0620fh,0622fh,0624fh,0626fh,0628fh,062afh,062cfh	; 56ff
	defw 062efh,0630fh,0632fh,0634fh,0634fh,0634fh,0634fh,0634fh	; 570f
	defw 0634fh,0634fh,0634fh,0634fh,0634fh,0634fh,0634fh,0634fh	; 571f
	defw 057c7h,057e7h,05807h,05827h,05847h,05867h,05887h,058a7h	; 572f
	defw 058c7h,058e7h,05907h,05927h,05947h,05967h,05987h,059a7h	; 573f
	defw 059c7h,059e7h,05a07h,05a27h,05a47h,05a67h,05a87h,05aa7h	; 574f
	defw 05ac7h,05ae7h,05b07h,05b27h,05b47h,05b67h,05b87h,05ba7h	; 575f
	defw 05bc7h,05be7h,05c07h,05c27h,05c47h,05c67h,057c7h,057e7h	; 576f
	defw 05807h,05827h,05847h,05867h,05887h,058a7h,058c7h,058e7h	; 577f
	defw 05907h,05927h,05947h,05967h,05987h,059a7h,059c7h,059e7h	; 578f
	defw 05a07h,05a27h,05a47h,05a67h,05a87h,05aa7h,05ac7h,05ae7h	; 579f
	defw 05b07h,05b27h,05b47h,05b67h,05b87h,05ba7h,05bc7h,05be7h	; 57af
	defw 05c07h,05c27h,05c47h,05c67h	; 57bf

; ----------------------------------------------------------------------
; DATOS ondas: las formas de onda del SCC: 32 muestras desde cada puntero (los
;   punteros van de 32 en 32 y alguno se solapa); leidos 320 de 2984 bytes con
;   todas las piezas y efectos que pide el juego (tools/lee_datos_scc.py)
;   0x57c7..0x636f  (2984 bytes)
DATA_ondas:
	defb 000h,07fh,070h,070h,060h,060h,040h,020h,000h,0e0h,0c0h,0a0h,0a0h,090h,090h,080h	; 57c7  ..pp``@ ........
	defb 000h,07fh,070h,070h,060h,060h,040h,020h,000h,0e0h,0c0h,0a0h,0a0h,090h,090h,000h	; 57d7  ..pp``@ ........
	defb 080h,07fh,080h,070h,080h,060h,080h,050h,080h,040h,080h,030h,080h,020h,080h,010h	; 57e7  ...p.`.P.@.0. ..
	defb 080h,000h,080h,0f0h,080h,0e0h,080h,0d0h,080h,0c0h,080h,0b0h,080h,0a0h,080h,090h	; 57f7  ................
	defb 080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh	; 5807  ................
	defb 080h,07fh,080h,060h,080h,040h,080h,010h,080h,0f0h,080h,0d0h,080h,0b0h,080h,090h	; 5817  ...`.@..........
	defb 000h,080h,020h,080h,040h,080h,060h,080h,07fh,080h,060h,080h,040h,080h,020h,080h	; 5827  .. .@.`...`.@. .
	defb 000h,080h,0e0h,080h,0c0h,080h,0a0h,080h,0a0h,080h,0c0h,080h,0e0h,080h,000h,080h	; 5837  ................
	defb 080h,080h,080h,080h,080h,080h,010h,080h,080h,080h,080h,080h,080h,080h,080h,07fh	; 5847  ................
	defb 090h,060h,090h,040h,080h,020h,080h,0f0h,080h,0d0h,080h,0b0h,080h,090h,080h,080h	; 5857  .`.@. ..........
	defb 000h,07fh,000h,080h,020h,0d0h,080h,0b0h,080h,088h,0a0h,0e0h,020h,048h,060h,070h	; 5867  .... ....... H`p
	defb 07fh,070h,060h,048h,020h,0e0h,0a0h,088h,080h,0b0h,080h,0d0h,020h,080h,000h,07fh	; 5877  .p`H ....... ...
	defb 000h,07fh,07ah,072h,06ah,060h,052h,042h,030h,010h,0f0h,0c0h,0a8h,098h,08ah,084h	; 5887  ..zrj`RB0.......
	defb 080h,07fh,000h,080h,060h,000h,080h,030h,0e0h,080h,000h,0c0h,080h,0d0h,0b0h,080h	; 5897  ....`..0........
	defb 080h,000h,07fh,07dh,07ah,077h,075h,072h,070h,000h,080h,082h,085h,087h,08ah,08ch	; 58a7  ...}zwurp.......
	defb 090h,050h,090h,0a0h,090h,0c0h,000h,030h,060h,070h,07fh,050h,020h,0f0h,0c0h,090h	; 58b7  .P.....0`p.P ...
	defb 080h,080h,080h,080h,080h,080h,080h,010h,080h,080h,080h,080h,080h,080h,080h,080h	; 58c7  ................
	defb 070h,080h,050h,080h,028h,080h,008h,080h,0e8h,080h,0c8h,080h,0a8h,080h,088h,080h	; 58d7  p.P.(...........
	defb 080h,080h,080h,080h,080h,080h,080h,080h,07fh,080h,080h,080h,080h,080h,080h,080h	; 58e7  ................
	defb 080h,090h,080h,0b8h,080h,0e0h,080h,008h,080h,008h,080h,0e0h,080h,0b8h,080h,090h	; 58f7  ................
	defb 080h,098h,0b8h,0e0h,020h,050h,068h,07fh,068h,050h,020h,0f0h,0d0h,0b8h,0a8h,090h	; 5907  .... Ph.hP .....
	defb 090h,0b8h,080h,000h,080h,040h,080h,07fh,080h,040h,080h,000h,080h,0c0h,090h,090h	; 5917  .....@...@......
	defb 080h,000h,07fh,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,088h	; 5927  ................
	defb 0a0h,0b8h,0e0h,010h,030h,044h,05ah,06ah,078h,07fh,080h,080h,080h,080h,080h,080h	; 5937  ....0DZjx.......
	defb 080h,080h,080h,080h,07fh,080h,090h,0c0h,0e8h,010h,030h,010h,0e8h,0c0h,090h,080h	; 5947  ..........0.....
	defb 07fh,080h,07fh,080h,07fh,080h,040h,080h,010h,080h,0d0h,080h,0a0h,080h,080h,080h	; 5957  ......@.........
	defb 080h,07fh,080h,060h,080h,038h,080h,018h,080h,0f8h,080h,0d0h,080h,0b0h,080h,090h	; 5967  ...`.8..........
	defb 080h,084h,08ah,09ah,0b2h,0e0h,000h,018h,020h,018h,080h,080h,080h,080h,080h,080h	; 5977  ........ .......
	defb 080h,0f0h,070h,000h,080h,0d0h,028h,0d0h,080h,0b0h,0e0h,0b0h,080h,090h,0a0h,090h	; 5987  ..p...(.........
	defb 080h,086h,090h,0a0h,0c0h,0e8h,008h,01ah,020h,01ah,008h,0e8h,0c0h,0a0h,090h,086h	; 5997  ........ .......
	defb 000h,010h,020h,02ch,038h,044h,050h,058h,060h,050h,040h,034h,028h,01ch,010h,008h	; 59a7  .. ,8DPX`P@4(...
	defb 000h,0f0h,0e0h,0d4h,0c8h,0bch,0b0h,0a8h,0a0h,0b0h,0c0h,0cch,0d8h,0e4h,0f0h,0f8h	; 59b7  ................
	defb 080h,060h,050h,024h,00ch,018h,000h,0d0h,0dah,0e0h,0c4h,0c0h,0c0h,0bah,0e6h,0f0h	; 59c7  .`P$............
	defb 0e6h,0c4h,0b0h,0bah,0dah,0e0h,0d0h,0dah,0c4h,0bah,0c4h,0bah,092h,090h,0a0h,090h	; 59d7  ................
	defb 080h,0b0h,0f0h,005h,0bah,0c0h,030h,013h,0d0h,0b0h,050h,0f4h,010h,040h,05ch,060h	; 59e7  ......0...P..@\`
	defb 090h,0b0h,0f8h,008h,0e4h,0b2h,036h,01ah,0b2h,020h,05ah,0f8h,020h,0f8h,040h,060h	; 59f7  ......6.. Z. .@`
	defb 080h,0d0h,020h,07fh,040h,000h,0c0h,080h,0d0h,020h,07fh,030h,0d0h,080h,0d0h,030h	; 5a07  .. .@.... .0...0
	defb 07fh,030h,0d0h,080h,0b0h,0e0h,018h,0e0h,0b0h,080h,090h,0a0h,0b0h,0a0h,090h,080h	; 5a17  .0..............
	defb 0a0h,090h,0a0h,0ach,0f0h,00ah,016h,000h,090h,000h,020h,040h,060h,050h,038h,01ch	; 5a27  .......... @`P8.
	defb 0f2h,0e2h,0d6h,0d0h,0d0h,0dah,0dch,0e0h,0e2h,0e2h,0e2h,0e0h,0dch,0d8h,0d0h,0b0h	; 5a37  ................
	defb 080h,0aah,0c8h,000h,024h,040h,05ch,070h,07fh,06ah,04ah,026h,000h,0d0h,0a8h,08ch	; 5a47  ....$@\p.jJ&....
	defb 080h,0aah,0c8h,000h,024h,040h,05ch,070h,07fh,06ah,04ah,026h,000h,0d0h,0a8h,08ch	; 5a57  ....$@\p.jJ&....
	defb 080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh	; 5a67  ................
	defb 080h,070h,080h,050h,080h,030h,080h,010h,080h,0f0h,080h,0d0h,080h,0b0h,080h,090h	; 5a77  .p.P.0..........
	defb 080h,07fh,080h,090h,0a6h,0c8h,0e2h,000h,01ah,030h,042h,054h,062h,06ch,076h,07ch	; 5a87  .........0BTblv|
	defb 07fh,07ch,076h,06ch,062h,054h,042h,030h,01ah,000h,0e2h,0c8h,0a6h,090h,08ch,084h	; 5a97  .|vlbTB0........
	defb 080h,0c8h,020h,07fh,030h,0c8h,080h,090h,0a8h,0c0h,0e0h,000h,020h,038h,050h,060h	; 5aa7  .. .0....... 8P`
	defb 070h,078h,07ch,07fh,07ch,078h,070h,060h,050h,038h,020h,000h,0e0h,0c0h,0a8h,090h	; 5ab7  px|.|xp`P8 .....
	defb 080h,0c8h,010h,000h,0fah,0fch,0f0h,000h,0e0h,0a0h,0f0h,002h,012h,026h,020h,012h	; 5ac7  .............& .
	defb 010h,008h,006h,000h,0fah,0f5h,0f2h,0f5h,00ch,002h,0fch,0f5h,0e5h,0dah,0d0h,09ah	; 5ad7  ................
	defb 000h,068h,040h,004h,000h,026h,040h,0f5h,010h,040h,020h,0d0h,0f0h,000h,0c0h,080h	; 5ae7  .h@..&@..@ .....
	defb 0d0h,030h,0c0h,0a0h,0b0h,0c0h,080h,0d0h,0f0h,040h,010h,0c0h,0d4h,000h,0c0h,0e0h	; 5af7  .0.......@......
	defb 080h,000h,000h,000h,070h,070h,000h,000h,080h,080h,080h,000h,000h,000h,000h,070h	; 5b07  ....pp.........p
	defb 070h,070h,080h,07fh,080h,080h,0c0h,000h,020h,034h,040h,034h,020h,000h,0c0h,080h	; 5b17  pp...... 4@4 ...
	defb 040h,070h,040h,018h,048h,050h,0e8h,0c8h,0e8h,000h,000h,0c8h,0d8h,0e0h,0c0h,096h	; 5b27  @p@.HP..........
	defb 0c0h,018h,0c0h,0b0h,0b4h,0b0h,098h,088h,060h,07fh,060h,018h,030h,050h,030h,038h	; 5b37  ........`.`.0P08
	defb 090h,088h,090h,09ch,0b0h,0c0h,0e0h,026h,070h,07ch,070h,056h,040h,020h,010h,0fch	; 5b47  .......&p|pV@ ..
	defb 0e0h,0fch,010h,024h,040h,054h,072h,07fh,070h,026h,0e0h,0c0h,0b0h,09ch,090h,088h	; 5b57  ...$@Tr.p&......
	defb 090h,0d0h,020h,00ch,0bch,0aah,0e6h,0dch,0bch,0e3h,040h,030h,0e0h,0d0h,010h,006h	; 5b67  .. .......@0....
	defb 0e4h,00ch,070h,050h,0e0h,0d0h,010h,000h,0d0h,0f0h,040h,020h,0c4h,0c0h,0f0h,090h	; 5b77  ..pP......@ ....
	defb 080h,000h,060h,070h,05ch,050h,040h,042h,032h,012h,0f6h,010h,000h,0c0h,0b4h,0ach	; 5b87  ..`p\P@B2.......
	defb 0bch,0d3h,0f0h,002h,000h,0f0h,0c3h,09ch,0bch,0bch,09ch,098h,0a0h,0ach,0b4h,094h	; 5b97  ................
	defb 080h,000h,070h,023h,0f2h,0e0h,0dch,0cch,0c4h,0c4h,0d0h,0d4h,0e0h,0f0h,0f4h,0feh	; 5ba7  ..p#............
	defb 010h,01ah,026h,034h,030h,034h,034h,02ch,03ch,022h,014h,0fch,0ech,0cch,0b0h,090h	; 5bb7  ..&4044,<"......
	defb 080h,0c4h,0c0h,0c0h,006h,0e4h,030h,01ah,070h,03ah,040h,040h,0fch,016h,0c0h,090h	; 5bc7  ......0.p:@@....
	defb 0c4h,0c0h,0c0h,004h,0e8h,030h,018h,070h,03ch,040h,040h,0feh,013h,0e0h,0a0h,090h	; 5bd7  .....0.p<@@.....
	defb 080h,0a0h,0c0h,0cch,0c0h,0bch,0c0h,0c4h,0e0h,024h,0f0h,058h,04ch,04ah,03ch,050h	; 5be7  .........$.XLJ<P
	defb 07fh,060h,040h,030h,040h,046h,040h,046h,03ch,020h,0c6h,0f2h,0a4h,0b4h,0b6h,0a0h	; 5bf7  .`@0@F@F< ......
	defb 000h,000h,000h,000h,000h,000h,000h,000h,040h,07fh,07fh,07fh,040h,000h,000h,000h	; 5c07  ........@...@...
	defb 0c0h,080h,080h,080h,080h,080h,0c0h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5c17  ................
	defb 000h,07fh,07ah,078h,06ch,05ch,03ch,024h,000h,0e0h,0c6h,0a8h,092h,08ah,084h,080h	; 5c27  ..zxl\<$........
	defb 000h,07fh,07fh,07fh,07fh,07fh,07fh,07fh,000h,080h,080h,080h,080h,080h,080h,080h	; 5c37  ................
	defb 080h,080h,0e8h,018h,038h,066h,078h,07fh,080h,080h,080h,080h,080h,080h,080h,09ch	; 5c47  ....8fx.........
	defb 080h,0dch,080h,020h,0d0h,080h,07fh,080h,0d0h,020h,080h,0dch,080h,09ch,080h,088h	; 5c57  ... ..... ......
	defb 080h,07fh,050h,0f0h,0a2h,0a0h,0a6h,0d0h,0f4h,022h,020h,044h,044h,010h,024h,022h	; 5c67  ..P......" DD.$"
	defb 0e0h,0e2h,0fch,0dch,0e0h,00ch,014h,03ch,05ch,070h,060h,030h,0f0h,090h,0f0h,0a0h	; 5c77  .......<\p`0....
	defb 0efh,05ch,00fh,05dh,02fh,05dh,04fh,05dh,06fh,05dh,08fh,05dh,0afh,05dh,0cfh,05dh	; 5c87  .\.]/]O]o].].].]
	defb 0efh,05dh,00fh,05eh,02fh,05eh,04fh,05eh,06fh,05eh,08fh,05eh,0afh,05eh,0cfh,05eh	; 5c97  .].^/^O^o^.^.^.^
	defb 0efh,05eh,00fh,05fh,02fh,05fh,04fh,05fh,06fh,05fh,08fh,05fh,0afh,05fh,0cfh,05fh	; 5ca7  .^._/_O_o_._._._
	defb 0efh,05fh,00fh,060h,02fh,060h,04fh,060h,06fh,060h,08fh,060h,0afh,060h,0cfh,060h	; 5cb7  ._.`/`O`o`.`.`.`
	defb 0efh,060h,00fh,061h,02fh,061h,04fh,061h,06fh,061h,08fh,061h,0afh,061h,0cfh,061h	; 5cc7  .`.a/aOaoa.a.a.a
	defb 0efh,061h,00fh,062h,02fh,062h,04fh,062h,06fh,062h,08fh,062h,0afh,062h,0cfh,062h	; 5cd7  .a.b/bObob.b.b.b
	defb 0efh,062h,00fh,063h,02fh,063h,04fh,063h,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh	; 5ce7  .b.c/cOc........
	defb 07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,080h,080h,080h,080h,080h,080h,080h,080h	; 5cf7  ................
	defb 080h,080h,080h,080h,080h,080h,080h,000h,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh	; 5d07  ................
	defb 080h,080h,080h,080h,080h,080h,080h,080h,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh	; 5d17  ................
	defb 080h,080h,080h,080h,080h,080h,080h,080h,000h,0f8h,0f0h,0e8h,0e0h,0d8h,0d0h,0c8h	; 5d27  ................
	defb 0c0h,0b8h,0b0h,0a8h,0a0h,098h,090h,088h,080h,078h,070h,068h,060h,058h,050h,048h	; 5d37  .........xph`XPH
	defb 040h,038h,030h,028h,020h,018h,010h,008h,000h,0f0h,0e0h,0d0h,0c0h,0b0h,0a0h,090h	; 5d47  @80( ...........
	defb 080h,070h,060h,050h,040h,030h,020h,010h,000h,0f0h,0e0h,0d0h,0c0h,0b0h,0a0h,090h	; 5d57  .p`P@0 .........
	defb 080h,070h,060h,050h,040h,030h,020h,010h,000h,04eh,062h,06dh,075h,07ah,07dh,07eh	; 5d67  .p`P@0 ..Nbmuz}~
	defb 07fh,07eh,07dh,07ah,075h,06dh,062h,04eh,000h,0b1h,09dh,092h,08ah,085h,082h,081h	; 5d77  .~}zumbN........
	defb 080h,081h,082h,085h,08ah,092h,09dh,0b1h,000h,019h,031h,047h,05ah,06ah,075h,07dh	; 5d87  ..........1GZju}
	defb 07fh,07dh,075h,06ah,05ah,047h,031h,019h,000h,0e7h,0cfh,0b9h,0a6h,096h,08bh,083h	; 5d97  .}ujZG1.........
	defb 080h,083h,08bh,096h,0a6h,0b9h,0cfh,0e7h,000h,0f0h,0e0h,0d0h,0c0h,0b0h,0a0h,090h	; 5da7  ................
	defb 080h,090h,0a0h,0b0h,0c0h,0d0h,0e0h,0f0h,000h,010h,020h,030h,040h,050h,060h,070h	; 5db7  .......... 0@P`p
	defb 07fh,070h,060h,050h,040h,030h,020h,010h,000h,0e0h,0c0h,0a0h,080h,0a0h,0c0h,0e0h	; 5dc7  .p`P@0 .........
	defb 000h,020h,040h,060h,07fh,060h,040h,020h,000h,0e0h,0c0h,0a0h,080h,0a0h,0c0h,0e0h	; 5dd7  . @`.`@ ........
	defb 000h,020h,040h,060h,07fh,060h,040h,020h,000h,019h,031h,047h,05ah,06ah,075h,07dh	; 5de7  . @`.`@ ..1GZju}
	defb 07fh,07dh,075h,06ah,05ah,047h,031h,019h,000h,0f0h,0e0h,0d0h,0c0h,0b0h,0a0h,090h	; 5df7  .}ujZG1.........
	defb 080h,090h,0a0h,0b0h,0c0h,0d0h,0e0h,0f0h,000h,019h,031h,047h,05ah,06ah,075h,07dh	; 5e07  ..........1GZju}
	defb 07fh,07dh,075h,06ah,05ah,047h,031h,019h,000h,0e0h,0c0h,0a0h,080h,0a0h,0c0h,0e0h	; 5e17  .}ujZG1.........
	defb 000h,020h,040h,060h,07fh,060h,040h,020h,000h,019h,031h,047h,05ah,06ah,075h,07dh	; 5e27  . @`.`@ ..1GZju}
	defb 07fh,07dh,075h,06ah,05ah,047h,031h,019h,080h,090h,0a0h,0b0h,0c0h,0d0h,0e0h,0f0h	; 5e37  .}ujZG1.........
	defb 000h,010h,020h,030h,040h,050h,060h,070h,000h,019h,031h,047h,05ah,06ah,075h,07dh	; 5e47  .. 0@P`p..1GZju}
	defb 07fh,07dh,075h,06ah,05ah,047h,031h,019h,080h,0a0h,0c0h,0e0h,000h,020h,040h,060h	; 5e57  .}ujZG1...... @`
	defb 080h,0a0h,0c0h,0e0h,000h,020h,040h,060h,001h,02ah,040h,050h,05ch,068h,070h,078h	; 5e67  ..... @`.*@P\hpx
	defb 07fh,078h,070h,068h,05ch,050h,040h,02ah,0ffh,0d6h,0c0h,0b0h,0a4h,098h,090h,088h	; 5e77  .xph\P@*........
	defb 081h,088h,090h,098h,0a4h,0b0h,0c0h,0d6h,000h,040h,07fh,040h,001h,0c0h,081h,0c0h	; 5e87  .........@.@....
	defb 001h,040h,07fh,040h,001h,0c0h,001h,040h,001h,0e0h,001h,020h,001h,0f0h,001h,010h	; 5e97  .@.@...@... ....
	defb 001h,0ffh,0ffh,0ffh,0ffh,040h,040h,040h,078h,070h,068h,060h,058h,050h,048h,040h	; 5ea7  .....@@@xph`XPH@
	defb 038h,030h,028h,020h,018h,010h,008h,000h,078h,070h,068h,060h,058h,050h,048h,040h	; 5eb7  80( ....xph`XPH@
	defb 038h,030h,028h,020h,018h,010h,008h,000h,080h,080h,080h,080h,080h,080h,080h,080h	; 5ec7  80( ............
	defb 080h,080h,080h,080h,080h,080h,080h,080h,000h,000h,000h,000h,000h,000h,000h,000h	; 5ed7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,040h,07fh,040h,001h,010h,020h,02dh	; 5ee7  .........@.@.. -
	defb 037h,044h,04eh,059h,063h,06ch,073h,078h,07ch,07fh,07ch,078h,073h,06ch,059h,04eh	; 5ef7  7DNYclsx|.|xslYN
	defb 044h,037h,02dh,020h,010h,003h,002h,001h,000h,040h,07fh,040h,010h,001h,0eah,0d6h	; 5f07  D7- .....@.@....
	defb 0c3h,0b9h,0afh,0a4h,09ch,095h,08fh,08ah,086h,083h,081h,083h,086h,08ah,08fh,095h	; 5f17  ................
	defb 09ch,0a4h,0afh,0b9h,0c3h,0d6h,0eah,0ffh,000h,040h,07fh,040h,000h,0c0h,0ffh,0c0h	; 5f27  .........@.@....
	defb 005h,0ebh,0d6h,0c3h,0b9h,0afh,0a4h,09ch,095h,08fh,089h,084h,081h,084h,089h,08fh	; 5f37  ................
	defb 095h,09ch,0a4h,0afh,0b9h,0c3h,0d6h,0eah,000h,0f0h,0e0h,0d0h,0c0h,0b0h,0a0h,090h	; 5f47  ................
	defb 080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h	; 5f57  ................
	defb 07fh,070h,060h,050h,040h,030h,020h,010h,000h,030h,050h,060h,070h,060h,050h,030h	; 5f67  .p`P@0 ..0P`p`P0
	defb 000h,0d0h,0b0h,0a0h,090h,0a0h,0b0h,0d0h,000h,040h,060h,070h,060h,040h,000h,0c0h	; 5f77  .........@`p`@..
	defb 0a0h,090h,0a0h,0c0h,000h,070h,000h,090h,030h,050h,050h,030h,000h,000h,010h,040h	; 5f87  .....p..0PP0...@
	defb 060h,070h,060h,030h,0f0h,0e0h,0e0h,000h,020h,020h,010h,0c0h,0a0h,090h,0a0h,0c0h	; 5f97  `p`0....  ......
	defb 000h,000h,0d0h,0b0h,0b0h,0d0h,000h,000h,0a0h,090h,090h,0a0h,0a0h,0b0h,0b0h,0b0h	; 5fa7  ................
	defb 0c0h,0c0h,0d0h,0d0h,0e0h,0e0h,0f0h,0f0h,000h,000h,010h,010h,020h,020h,030h,030h	; 5fb7  ............  00
	defb 040h,040h,050h,050h,060h,060h,060h,050h,000h,07fh,000h,080h,0a0h,0c0h,0d8h,0f0h	; 5fc7  @@PP```P........
	defb 008h,020h,030h,040h,050h,060h,070h,078h,07ch,07fh,07ch,078h,070h,060h,050h,040h	; 5fd7  . 0@P`px|.|xp`P@
	defb 030h,020h,008h,0f0h,0d8h,0c0h,0a0h,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h	; 5fe7  0 ..............
	defb 07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h	; 5ff7  ................
	defb 07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h	; 6007  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6017  ................
	defb 07fh,080h,07fh,080h,07fh,080h,07fh,080h,000h,000h,000h,000h,000h,000h,000h,000h	; 6027  ................
	defb 07fh,080h,07fh,080h,07fh,080h,07fh,080h,000h,000h,000h,000h,000h,000h,000h,000h	; 6037  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6047  ................
	defb 07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h	; 6057  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,080h,08eh,0a0h,0c0h,0e0h,000h,020h,03fh	; 6067  .............. ?
	defb 03eh,03ch,03ah,037h,031h,029h,020h,01ch,010h,000h,0e6h,0c0h,0d0h,000h,020h,03fh	; 6077  ><:71) ....... ?
	defb 010h,0e0h,080h,0c0h,000h,020h,000h,090h,000h,070h,050h,020h,050h,070h,030h,000h	; 6087  ..... ...pP Pp0.
	defb 050h,07fh,060h,010h,030h,040h,000h,0b0h,010h,060h,000h,0e0h,0f0h,000h,0b0h,090h	; 6097  P.`.0@...`......
	defb 0c0h,010h,0e0h,0a0h,0c0h,0f0h,0c0h,0a0h,080h,088h,090h,098h,0a0h,0b0h,0b0h,0b8h	; 60a7  ................
	defb 0c0h,0c8h,0d0h,0d8h,0e0h,0e8h,0f0h,0f8h,000h,008h,010h,018h,020h,028h,030h,038h	; 60b7  ............ (08
	defb 040h,048h,050h,058h,060h,068h,070h,078h,000h,020h,030h,040h,050h,060h,068h,070h	; 60c7  @HPX`hpx. 0@P`hp
	defb 078h,070h,068h,060h,050h,040h,030h,020h,000h,0e0h,0d0h,0c0h,0b0h,0a0h,098h,090h	; 60d7  xph`P@0 ........
	defb 088h,090h,098h,0a0h,0b0h,0c0h,0d0h,0e0h,000h,000h,000h,000h,000h,078h,078h,000h	; 60e7  .............xx.
	defb 000h,080h,080h,080h,000h,000h,000h,000h,078h,078h,078h,000h,080h,080h,000h,000h	; 60f7  ........xxx.....
	defb 000h,000h,078h,078h,000h,000h,080h,080h,078h,078h,078h,078h,080h,080h,080h,080h	; 6107  ..xx....xxxx....
	defb 080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h	; 6117  ................
	defb 080h,080h,080h,080h,080h,080h,080h,080h,078h,078h,078h,078h,078h,078h,078h,078h	; 6127  ........xxxxxxxx
	defb 080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h	; 6137  ................
	defb 080h,080h,080h,080h,080h,080h,080h,080h,080h,0b0h,0c0h,010h,01ah,02ah,02ch,01ah	; 6147  .............*,.
	defb 000h,0e0h,0d0h,0e0h,022h,053h,070h,075h,070h,031h,0eah,080h,088h,08ah,08ch,08eh	; 6157  ...."Spup1......
	defb 000h,07fh,075h,073h,062h,000h,0c0h,090h,000h,020h,030h,040h,050h,058h,060h,068h	; 6167  ..usb.... 0@PX`h
	defb 070h,068h,060h,058h,050h,040h,030h,020h,000h,0e0h,0d0h,0c0h,0b0h,0a0h,098h,090h	; 6177  ph`XP@0 ........
	defb 088h,090h,098h,0a0h,0b0h,0c0h,0d0h,0e0h,000h,000h,000h,000h,000h,070h,070h,000h	; 6187  .............pp.
	defb 000h,080h,080h,080h,000h,000h,000h,000h,070h,070h,070h,000h,080h,080h,000h,000h	; 6197  ........ppp.....
	defb 000h,000h,070h,070h,000h,000h,080h,080h,000h,000h,000h,080h,000h,070h,070h,070h	; 61a7  ..pp.........ppp
	defb 000h,000h,000h,080h,000h,000h,000h,080h,080h,080h,080h,000h,080h,000h,000h,000h	; 61b7  ................
	defb 000h,080h,080h,080h,000h,080h,080h,080h,000h,030h,0f0h,030h,040h,050h,060h,060h	; 61c7  .........0.0@P``
	defb 070h,079h,070h,078h,040h,000h,000h,00eh,070h,083h,060h,050h,000h,000h,000h,026h	; 61d7  pypx@...p.`P...&
	defb 074h,082h,084h,065h,064h,0e4h,093h,084h,070h,070h,070h,070h,070h,070h,070h,070h	; 61e7  t..ed...pppppppp
	defb 080h,080h,080h,080h,080h,080h,080h,080h,070h,070h,070h,080h,080h,080h,070h,070h	; 61f7  ........ppp...pp
	defb 070h,070h,080h,080h,080h,080h,080h,080h,0a0h,090h,090h,090h,0a0h,0a0h,0b0h,0b0h	; 6207  pp..............
	defb 0c0h,0c0h,0d0h,0d0h,0e0h,0e0h,0f0h,0f0h,000h,000h,010h,010h,020h,020h,030h,030h	; 6217  ............  00
	defb 040h,040h,050h,050h,060h,060h,060h,050h,070h,070h,060h,080h,090h,090h,080h,080h	; 6227  @@PP```Ppp`.....
	defb 040h,040h,030h,080h,090h,090h,080h,080h,020h,020h,010h,080h,090h,090h,080h,080h	; 6237  @@0.....  ......
	defb 000h,000h,0f0h,080h,090h,090h,080h,080h,000h,0f8h,0f0h,0e8h,0e0h,0d8h,0d0h,0c8h	; 6247  ................
	defb 0c0h,0b8h,0b0h,0a8h,0a0h,098h,090h,088h,080h,088h,090h,098h,0a0h,0a8h,0b0h,0b8h	; 6257  ................
	defb 0c0h,0c8h,0d0h,0d8h,0e0h,0e8h,0f0h,0f8h,078h,070h,068h,060h,058h,050h,040h,040h	; 6267  ........xph`XP@@
	defb 038h,030h,028h,020h,018h,010h,008h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6277  80( ............
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0f8h,0f0h,0e8h,0e0h,0d8h,0d0h,0c8h,0c0h	; 6287  ................
	defb 0b8h,0b0h,0a8h,0a0h,098h,090h,088h,080h,078h,070h,068h,060h,058h,050h,048h,040h	; 6297  ........xph`XPH@
	defb 038h,030h,028h,020h,018h,010h,008h,000h,000h,005h,00ah,010h,015h,01ah,020h,025h	; 62a7  80( .......... %
	defb 030h,035h,03ah,040h,045h,04ah,050h,055h,060h,065h,06ah,065h,06ah,070h,075h,07ah	; 62b7  05:@EJPU`ejejpuz
	defb 07fh,070h,060h,050h,040h,030h,020h,010h,080h,080h,080h,080h,080h,080h,080h,080h	; 62c7  .p`P@0 .........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,080h,080h,080h,080h,080h,080h,080h,080h	; 62d7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,00ah,015h,020h,02ah,035h,040h,04ah	; 62e7  ........... *5@J
	defb 055h,060h,06ah,075h,07fh,060h,040h,020h,000h,0e0h,0c0h,0a0h,080h,08ah,095h,0a0h	; 62f7  U`ju.`@ ........
	defb 0aah,0b5h,0c0h,0cah,0d5h,0e0h,0eah,0f5h,080h,080h,080h,080h,080h,080h,080h,080h	; 6307  ................
	defb 080h,080h,080h,080h,080h,080h,080h,080h,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh	; 6317  ................
	defb 07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh	; 6327  ................
	defb 080h,080h,080h,080h,080h,080h,080h,080h,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh	; 6337  ................
	defb 080h,080h,080h,080h,080h,080h,080h,080h,000h,07fh,000h,080h,0a0h,0c0h,0d8h,0f0h	; 6347  ................
	defb 008h,020h,030h,040h,050h,060h,070h,078h,07ch,07fh,07ch,078h,070h,060h,050h,040h	; 6357  . 0@P`px|.|xp`P@
	defb 030h,020h,008h,0f0h,0d8h,0c0h,0a0h,080h	; 6367  0 ......

; ----------------------------------------------------------------------
; DATOS efectos_636F: datos de los efectos del cartucho (los lee su motor de
;   efectos por el PSG: tabla de sonidos y guiones); leidos 545 de 568 bytes
;   con todas las piezas y efectos que pide el juego (tools/lee_datos_scc.py)
;   0x636f..0x65a7  (568 bytes)
DATA_efectos_636F:
	defb 097h,063h,0c1h,063h,0d6h,063h,0ddh,063h,0e7h,063h,0f2h,063h,0f6h,063h,0ffh,063h	; 636f  .c.c.c.c.c.c.c.c
	defb 08dh,064h,047h,065h,059h,065h,0cbh,063h,0a6h,065h,0a6h,065h,06dh,065h,080h,065h	; 637f  .dGeYe.c.e.eme.e
	defb 095h,065h,0a6h,065h,0a6h,065h,0a6h,065h,021h,080h,08ah,0a0h,091h,0c0h,08dh,0d0h	; 638f  .e.e.e.e!.......
	defb 08fh,023h,000h,000h,021h,0e0h,071h,0d0h,072h,0d0h,074h,0c0h,077h,0d0h,07bh,0b0h	; 639f  .#..!.q.r.t.w.{.
	defb 080h,0c0h,086h,0a0h,08ch,0b0h,093h,090h,09ah,0a0h,0a2h,080h,0ach,090h,0b7h,070h	; 63af  ...............p
	defb 0c3h,0ffh,021h,0f2h,0e8h,0d2h,051h,022h,015h,0b2h,0d6h,0ffh,021h,015h,0f1h,055h	; 63bf  ..!...Q"....!..U
	defb 022h,000h,000h,019h,0f1h,088h,0ffh,023h,0b0h,040h,000h,000h,0feh,00ch,021h,0b0h	; 63cf  "......#.@....!.
	defb 058h,022h,000h,000h,021h,0a0h,064h,0ffh,024h,0b1h,01dh,0b0h,0d5h,0b0h,0a9h,0b0h	; 63df  X"..!.d.$.......
	defb 08eh,0feh,002h,021h,0c0h,050h,0ffh,023h,0c0h,087h,0b0h,078h,0c0h,06dh,0feh,003h	; 63ef  ...!.P.#...x.m..
	defb 0d8h,0fbh,0e0h,061h,060h,060h,041h,041h,011h,011h,0e1h,093h,0b0h,0e0h,010h,0e1h	; 63ff  ...a``AA........
	defb 0b0h,090h,061h,091h,065h,0c1h,0e2h,01dh,0e3h,091h,0e2h,04fh,01dh,0e3h,091h,0e2h	; 640f  ..a.e......O....
	defb 06fh,0e1h,011h,010h,0e2h,0b0h,0e1h,011h,041h,013h,0e2h,093h,0b0h,0e1h,010h,0e2h	; 641f  o.......A.......
	defb 0b0h,090h,061h,091h,0e1h,012h,0e2h,0b0h,0e1h,013h,0c1h,090h,060h,040h,011h,041h	; 642f  ..a.........`@.A
	defb 061h,010h,0e2h,0b0h,0e1h,010h,0e2h,091h,0c0h,0e1h,090h,060h,040h,011h,0e2h,0b0h	; 643f  a..........`@...
	defb 0e1h,010h,065h,0c1h,0b2h,0e0h,010h,0e1h,0b0h,090h,060h,090h,060h,090h,060h,040h	; 644f  ..e.......`.`.`@
	defb 021h,061h,041h,0e2h,0b0h,0e1h,010h,040h,060h,090h,0b0h,0e0h,012h,0e1h,0b0h,0e0h	; 645f  !aA....@`.......
	defb 013h,0e1h,0b0h,0e0h,010h,0e1h,0b0h,090h,060h,090h,060h,040h,020h,040h,020h,0e2h	; 646f  ........`.`@ @ .
	defb 090h,0e1h,021h,061h,041h,0e2h,0b0h,0e1h,010h,040h,010h,041h,067h,0ffh,0d8h,0fbh	; 647f  ..!aA....@.Ag...
	defb 0e0h,011h,010h,010h,0e1h,0b1h,0b1h,081h,081h,043h,060h,080h,060h,040h,011h,041h	; 648f  .........C`.`@.A
	defb 015h,0c1h,0e3h,061h,060h,060h,0b1h,0e2h,011h,0e3h,061h,060h,060h,0b1h,0e2h,011h	; 649f  ...a``....a``...
	defb 0e3h,061h,060h,060h,0b1h,0e2h,011h,0e3h,061h,060h,060h,0b1h,0e2h,011h,0e3h,061h	; 64af  .a``....a``....a
	defb 060h,060h,0b1h,0e2h,011h,0e3h,061h,060h,060h,0b1h,0e2h,011h,0e3h,061h,060h,060h	; 64bf  ``....a``....a``
	defb 0b1h,0e2h,011h,0e3h,061h,060h,060h,0b1h,0e2h,011h,0e3h,061h,0e2h,061h,011h,061h	; 64cf  ....a``....a.a.a
	defb 0e3h,061h,0e2h,061h,011h,061h,0e3h,061h,0e2h,061h,011h,061h,0e3h,061h,0e2h,061h	; 64df  .a.a.a.a.a.a.a.a
	defb 011h,061h,0e3h,091h,0e2h,091h,041h,091h,0e3h,091h,0e2h,091h,041h,091h,0e3h,061h	; 64ef  .a....A.....A..a
	defb 0e2h,061h,011h,061h,0e3h,061h,0e2h,010h,0e3h,0b0h,0e2h,011h,061h,0e4h,0b1h,0e3h	; 64ff  .a.a.a......a...
	defb 0b1h,061h,0b1h,021h,0e2h,021h,0e3h,091h,0e2h,0b1h,0e3h,041h,0e2h,041h,0e3h,0b1h	; 650f  .a.!.!.....A.A..
	defb 0e2h,041h,0e4h,091h,0e3h,091h,041h,091h,0e4h,0b1h,0e3h,0b1h,061h,0b1h,021h,0e2h	; 651f  .A....A.....a.!.
	defb 021h,0e3h,091h,0e2h,021h,0e3h,041h,0e2h,041h,0e3h,0b1h,0e2h,041h,0e3h,061h,0e2h	; 652f  !...!.A.A...A.a.
	defb 010h,0e3h,0b0h,0e2h,011h,061h,0feh,0ffh,0d7h,0fch,0e1h,061h,060h,060h,081h,061h	; 653f  .....a.....a``.a
	defb 0a1h,080h,060h,033h,010h,030h,060h,080h,0a4h,0ffh,0d7h,0fch,0e1h,011h,010h,010h	; 654f  ..`3.0`.........
	defb 031h,011h,061h,030h,010h,0e2h,0a3h,080h,0a0h,0e1h,010h,030h,064h,0ffh,0d8h,0fbh	; 655f  1.a0.......0d...
	defb 0e1h,061h,040h,060h,0d9h,011h,0e2h,0b0h,0e1h,010h,041h,0dah,010h,0dbh,040h,065h	; 656f  .a@`......A...@e
	defb 0ffh,0d8h,0fch,0e1h,011h,0e2h,0b0h,0e1h,010h,0d9h,0e2h,081h,060h,080h,0b1h,0dah	; 657f  ............`...
	defb 080h,0dbh,0b0h,0e1h,015h,0ffh,0d8h,0fch,0e3h,091h,060h,090h,0d9h,041h,010h,040h	; 658f  ..........`..A.@
	defb 060h,040h,0dah,060h,0dbh,080h,095h,0ffh	; 659f  `@.`....

; ----------------------------------------------------------------------
; DATOS partituras_65A7: partituras de la musica SCC (las leen las rutinas del
;   motor SCC): hasta el ultimo byte que lee con todas las musicas de su tabla
;   y todos los efectos que pide el juego (tools/lee_datos_scc.py)
;   0x65a7..0x6be9  (1602 bytes)
DATA_partituras_65A7:
	defb 0feh,001h,0eeh,001h,0f2h,015h,0f1h,042h,0f8h,00bh,0e9h,008h,0eah,005h,0ebh,001h	; 65a7  .......B........
	defb 010h,0d1h,062h,060h,060h,041h,041h,011h,011h,0d2h,093h,0b0h,0d1h,010h,0d2h,0b0h	; 65b7  ..b``AA.........
	defb 090h,061h,091h,060h,0f8h,005h,0e9h,002h,0ebh,001h,010h,0eah,008h,070h,060h,050h	; 65c7  .a.`.........p`P
	defb 040h,0eah,009h,030h,020h,010h,000h,0eah,00ah,0d3h,0b0h,0a0h,090h,080h,070h,060h	; 65d7  @..0 .........p`
	defb 050h,040h,030h,020h,010h,000h,0d4h,0b0h,0a0h,090h,080h,0f8h,023h,0e9h,008h,0ech	; 65e7  P@0 ........#...
	defb 0eah,006h,0d2h,010h,01fh,0d3h,091h,0d2h,04fh,0d2h,01dh,0d3h,091h,0d2h,06ah,0eah	; 65f7  ........O.....j.
	defb 004h,061h,0feh,001h,0f8h,00dh,0f2h,018h,0f1h,041h,0e9h,008h,0eah,008h,0ddh,027h	; 6607  .a.......A.....'
	defb 032h,0d6h,003h,001h,0dbh,001h,0d2h,061h,060h,060h,0d1h,011h,0d2h,091h,0fbh,004h	; 6617  2......a``......
	defb 01dh,066h,0d2h,091h,090h,090h,0d1h,041h,011h,0fbh,002h,029h,066h,0d2h,061h,060h	; 6627  .f.....A...)f.a`
	defb 060h,0d1h,041h,011h,0d2h,061h,0d1h,010h,0d2h,0b0h,0d1h,011h,061h,0d3h,0b2h,0b2h	; 6637  `.A..a......a...
	defb 0b1h,062h,062h,061h,042h,042h,041h,0d3h,092h,092h,091h,0d2h,0b1h,0b0h,0b0h,0d1h	; 6647  .bbaBBA.........
	defb 061h,021h,021h,020h,020h,091h,061h,0d2h,041h,040h,040h,080h,040h,081h,097h,0fdh	; 6657  a!!  .a.A@@.@...
	defb 0a7h,065h,0feh,001h,0f8h,028h,0e9h,008h,0eah,009h,0dbh,003h,0ebh,001h,080h,0d6h	; 6667  .e...(..........
	defb 007h,002h,0d3h,061h,060h,060h,041h,041h,011h,011h,0d4h,093h,0b0h,0d3h,010h,0d4h	; 6677  ...a``AA........
	defb 0b0h,090h,061h,091h,065h,0ech,0eah,001h,061h,0eah,00ah,0d6h,002h,002h,0dbh,002h	; 6687  ..a.e...a.......
	defb 0ebh,031h,080h,0d5h,061h,060h,060h,0b1h,0d4h,011h,0fbh,008h,092h,066h,0feh,001h	; 6697  .1..a``......f..
	defb 0f8h,028h,0e9h,008h,0eah,009h,0dbh,002h,0ebh,021h,080h,0d6h,002h,002h,0d5h,062h	; 66a7  .(.......!.....b
	defb 062h,090h,0d4h,011h,0d5h,061h,060h,091h,0d4h,011h,0fbh,002h,0b5h,066h,0d5h,092h	; 66b7  b....a`......f..
	defb 092h,0d4h,010h,041h,0d5h,091h,090h,0d4h,011h,041h,0d5h,062h,062h,0d4h,010h,060h	; 66c7  ...A.....A.bb..`
	defb 0d5h,061h,0d4h,010h,0d5h,0b0h,0d4h,011h,061h,0feh,001h,0f8h,028h,0e9h,008h,0eah	; 66d7  .a......a...(...
	defb 00ah,0dbh,002h,0ebh,021h,080h,0d6h,002h,002h,0d5h,0b1h,0b0h,0b0h,0d4h,061h,0d5h	; 66e7  ....!.........a.
	defb 0b1h,0d4h,021h,020h,020h,091h,021h,0d4h,041h,040h,040h,0d4h,041h,0b0h,0d4h,040h	; 66f7  ..!  .!.A@@.A..@
	defb 0d5h,091h,090h,0d4h,040h,091h,041h,0d5h,0b2h,0b2h,0d4h,060h,0b1h,021h,020h,091h	; 6707  ....@.A....`.! .
	defb 021h,0d4h,042h,042h,0b0h,0d3h,040h,0d4h,061h,0d3h,010h,0d4h,0b0h,0d3h,011h,061h	; 6717  !.BB..@.a......a
	defb 0fdh,069h,066h,0feh,001h,0f8h,002h,0e9h,008h,0eah,00ah,0dbh,004h,0d6h,001h,001h	; 6727  .if.............
	defb 0ebh,021h,080h,0d0h,061h,060h,060h,041h,041h,011h,011h,0d1h,093h,0b0h,0d0h,010h	; 6737  .!..a``AA.......
	defb 0d1h,0b0h,090h,061h,091h,0f8h,002h,0d1h,065h,0ech,0eah,002h,061h,0eah,00ah,0dch	; 6747  ...a....e...a...
	defb 0f8h,023h,0edh,009h,0ebh,084h,030h,0d6h,005h,004h,0d2h,01dh,0d3h,091h,0d2h,04dh	; 6757  .#....0........M
	defb 0ech,0d8h,0eah,004h,041h,0edh,009h,0ebh,084h,030h,0d6h,005h,004h,0eah,00ah,0d2h	; 6767  ....A....0......
	defb 01dh,0d3h,091h,0d2h,06dh,0ech,0d8h,0eah,004h,061h,0feh,001h,0f8h,00bh,0f2h,018h	; 6777  ....m....a......
	defb 0f1h,042h,0e9h,008h,0eah,00ah,0dbh,003h,0d6h,002h,002h,0ebh,021h,080h,0d1h,011h	; 6787  .B..........!...
	defb 010h,0d2h,0b0h,0d1h,011h,041h,013h,0d2h,093h,0d2h,0b0h,0d1h,010h,0d2h,0b0h,090h	; 6797  .....A..........
	defb 061h,091h,0d1h,012h,0d2h,0b0h,0d1h,013h,0d8h,0ech,0eah,001h,011h,0ebh,021h,080h	; 67a7  a.............!.
	defb 0d6h,002h,001h,0eah,00ah,090h,060h,040h,011h,041h,061h,010h,0d2h,0b0h,0d1h,010h	; 67b7  ......`@.Aa.....
	defb 0d2h,092h,0d1h,090h,060h,040h,011h,0d2h,0b0h,0d1h,010h,0f1h,053h,065h,0ech,0eah	; 67c7  ....`@......Se..
	defb 001h,061h,0feh,001h,0f8h,00bh,0f2h,018h,0f1h,042h,0e9h,008h,0eah,00ah,0dbh,003h	; 67d7  .a.......B......
	defb 0d6h,001h,002h,0ebh,021h,080h,0d1h,0b2h,0d0h,010h,0d1h,0b0h,090h,060h,090h,060h	; 67e7  ....!........`.`
	defb 090h,060h,040h,021h,061h,041h,0d2h,0b0h,0d1h,010h,040h,060h,090h,0b0h,0d0h,012h	; 67f7  .`@!aA....@`....
	defb 0d1h,0b0h,0d0h,012h,0ech,0d8h,0eah,002h,010h,0d6h,001h,002h,0eah,00ah,0ebh,021h	; 6807  ...............!
	defb 080h,0d1h,0b0h,0d0h,010h,0d6h,002h,002h,0d1h,0b0h,090h,060h,090h,060h,040h,020h	; 6817  ...........`.`@
	defb 040h,020h,0d2h,090h,0d1h,021h,061h,041h,0d2h,0b0h,0d1h,010h,040h,010h,041h,064h	; 6827  @ ...!aA....@.Ad
	defb 0ech,0d8h,0eah,002h,062h,0fdh,02ah,067h,0feh,001h,0f8h,00bh,0e9h,008h,0eah,00ah	; 6837  ....b.*g........
	defb 0dbh,004h,0d6h,003h,001h,0ebh,021h,080h,0d1h,011h,010h,010h,0d2h,0b1h,0b1h,091h	; 6847  ......!.........
	defb 091h,043h,060h,090h,060h,040h,011h,041h,015h,0ech,0eah,002h,011h,0dch,0f8h,05ch	; 6857  .C`.`@.A.......\
	defb 0eah,00ah,0edh,009h,0ebh,084h,030h,0d6h,005h,003h,0d3h,09dh,061h,0d2h,01dh,0ech	; 6867  ......0.....a...
	defb 0d8h,0eah,004h,011h,0fbh,002h,067h,068h,0feh,001h,0f8h,00bh,0f2h,018h,0f1h,042h	; 6877  ......gh.......B
	defb 0e9h,008h,0eah,00ah,0dbh,003h,0d6h,002h,002h,0ebh,021h,080h,0d2h,061h,060h,060h	; 6887  ..........!..a``
	defb 061h,0d1h,011h,0d2h,063h,063h,0d2h,060h,060h,060h,060h,011h,061h,062h,060h,063h	; 6897  a...cc.````.ab`c
	defb 0d8h,0ech,0eah,001h,061h,0d6h,002h,001h,0eah,00ah,0ebh,021h,080h,0d1h,040h,010h	; 68a7  ....a......!..@.
	defb 010h,0d2h,091h,0d1h,011h,011h,0d2h,090h,040h,040h,042h,0d1h,010h,010h,010h,0d2h	; 68b7  ........@@B.....
	defb 091h,040h,090h,0d1h,015h,0ech,0eah,001h,011h,0feh,001h,0f8h,00bh,0f2h,018h,0f1h	; 68c7  .@..............
	defb 042h,0e9h,008h,0eah,00ah,0dbh,003h,0d6h,002h,002h,0ebh,021h,080h,0d1h,062h,060h	; 68d7  B..........!..b`
	defb 060h,060h,020h,060h,020h,060h,020h,0d2h,0b0h,091h,0d1h,021h,0d2h,0b1h,040h,040h	; 68e7  `` ` ` ....!..@@
	defb 0d1h,010h,020h,060h,080h,042h,040h,042h,0d8h,0ech,0eah,002h,040h,0d6h,002h,002h	; 68f7  .. `.B@B....@...
	defb 0ebh,021h,080h,0eah,00ah,060h,060h,060h,060h,020h,020h,020h,0d2h,0b0h,0b0h,0b0h	; 6907  .!...````   ....
	defb 0b0h,020h,091h,091h,0b1h,080h,080h,0d1h,010h,0d2h,080h,0d1h,011h,014h,0ech,0d8h	; 6917  . ..............
	defb 0eah,002h,012h,0fdh,03fh,068h,0feh,001h,0f8h,00bh,0e9h,008h,0eah,00ah,0dbh,002h	; 6927  ....?h..........
	defb 0d6h,003h,001h,0ebh,021h,080h,0d1h,061h,060h,060h,041h,041h,011h,011h,0d2h,093h	; 6937  ....!..a``AA....
	defb 0b0h,0d1h,010h,0d2h,0b0h,090h,061h,091h,0f8h,05ch,0d1h,0c1h,0f8h,005h,0ebh,001h	; 6947  ......a..\......
	defb 010h,0e9h,002h,0d2h,071h,060h,050h,040h,030h,020h,010h,0eah,006h,000h,0d3h,0b0h	; 6957  ....q`P@0 ......
	defb 0a0h,090h,080h,0eah,007h,070h,060h,050h,040h,030h,020h,010h,000h,0d4h,0b0h,0a0h	; 6967  .....p`P@0 .....
	defb 090h,0e9h,008h,0f8h,009h,0ebh,084h,030h,0d6h,005h,004h,0eah,00ah,0edh,009h,0d3h	; 6977  .......0........
	defb 06dh,011h,09dh,0ech,0d8h,0eah,004h,091h,0fbh,002h,07ch,069h,0d8h,0feh,001h,0eeh	; 6987  m.........|i....
	defb 002h,0f8h,015h,0f2h,018h,0f1h,042h,0e9h,008h,0eah,009h,0dbh,003h,0ebh,021h,080h	; 6997  ......B.......!.
	defb 0d1h,011h,010h,0d2h,0b0h,0d1h,011h,041h,013h,0d2h,093h,0d2h,0b0h,0d1h,010h,0d2h	; 69a7  .......A........
	defb 0b0h,090h,061h,091h,0d1h,012h,0d2h,0b0h,0d1h,013h,0ech,0eah,001h,011h,0ebh,021h	; 69b7  ..a............!
	defb 080h,0eah,00ah,090h,060h,040h,011h,041h,061h,010h,0d2h,0b0h,0d1h,010h,0d2h,092h	; 69c7  ....`@.Aa.......
	defb 0d1h,090h,060h,040h,011h,0d2h,0b0h,0d1h,010h,0f1h,053h,065h,0ech,0eah,001h,061h	; 69d7  ..`@......Se...a
	defb 0feh,001h,0eeh,001h,0f8h,015h,0f2h,018h,0f1h,042h,0e9h,008h,0eah,009h,0dbh,003h	; 69e7  .........B......
	defb 0ebh,021h,080h,0d1h,0b2h,0d0h,010h,0d1h,0b0h,090h,060h,090h,060h,090h,060h,040h	; 69f7  .!........`.`.`@
	defb 021h,061h,041h,0d2h,0b0h,0d1h,010h,040h,060h,090h,0b0h,0d0h,012h,0d1h,0b0h,0d0h	; 6a07  !aA....@`.......
	defb 012h,0ech,0eah,002h,010h,0eah,009h,0ebh,021h,080h,0d1h,0b0h,0d0h,010h,0d1h,0b0h	; 6a17  ........!.......
	defb 090h,060h,090h,060h,040h,020h,040h,020h,0d2h,090h,0d1h,021h,061h,0eeh,002h,041h	; 6a27  .`.`@ @ ...!a..A
	defb 0d2h,0b0h,0d1h,010h,040h,010h,041h,064h,0ech,0d8h,0eah,002h,062h,0fdh,02dh,069h	; 6a37  ....@.Ad....b.-i
	defb 0feh,001h,0f8h,00bh,0d6h,004h,003h,0e9h,007h,0dbh,004h,0ebh,021h,080h,0eah,00bh	; 6a47  ............!...
	defb 0d2h,061h,060h,060h,081h,061h,0a1h,080h,060h,033h,010h,030h,060h,080h,0a3h,0ech	; 6a57  .a``.a..`3.0`...
	defb 0eah,001h,0a1h,0ffh,0feh,001h,0f8h,023h,0d6h,004h,003h,0e9h,007h,0dbh,004h,0ebh	; 6a67  .......#........
	defb 021h,080h,0eah,00ch,0d3h,061h,060h,060h,081h,061h,0a1h,080h,060h,033h,010h,030h	; 6a77  !....a``.a..`3.0
	defb 060h,080h,0a3h,0ech,0eah,001h,0a1h,0ffh,0feh,001h,0f8h,002h,0d6h,002h,001h,0e9h	; 6a87  `...............
	defb 007h,0dbh,002h,0ebh,001h,080h,0eah,00ah,0d1h,061h,060h,060h,081h,061h,0a1h,080h	; 6a97  .........a``.a..
	defb 060h,033h,010h,030h,060h,080h,0a3h,0ech,0eah,001h,0a1h,0ffh,0feh,001h,0f8h,002h	; 6aa7  `3.0`...........
	defb 0f2h,017h,0f1h,052h,0d6h,003h,001h,0e9h,007h,0dbh,002h,0ebh,001h,080h,0eah,00ah	; 6ab7  ...R............
	defb 0d1h,011h,010h,010h,031h,011h,061h,030h,010h,0d2h,0a3h,080h,0a0h,0d1h,010h,030h	; 6ac7  ....1.a0.......0
	defb 063h,0ech,0eah,001h,061h,0ffh,0feh,001h,0f8h,002h,0f2h,017h,0f1h,051h,0d6h,003h	; 6ad7  c...a........Q..
	defb 001h,0e9h,007h,0dbh,002h,0ebh,001h,080h,0eah,00ah,0d2h,0a1h,0a0h,0a0h,0a1h,0a1h	; 6ae7  ................
	defb 0eah,006h,0d8h,0f8h,002h,0eeh,001h,0ebh,001h,010h,0d1h,0a2h,080h,060h,033h,010h	; 6af7  .............`3.
	defb 030h,060h,080h,0a2h,0ech,0eah,001h,0a1h,0ffh,0feh,001h,0f8h,023h,0e9h,008h,0dbh	; 6b07  0`..........#...
	defb 004h,0eah,00ch,0ebh,002h,080h,0d4h,091h,060h,090h,0e9h,009h,041h,010h,040h,060h	; 6b17  ........`...A.@`
	defb 040h,0e9h,00ah,060h,0e9h,00bh,080h,094h,0ech,0eah,001h,091h,0ffh,0feh,001h,0f8h	; 6b27  @..`............
	defb 017h,0f2h,020h,0f1h,052h,0dbh,005h,0d6h,001h,002h,0e9h,008h,0eah,00ah,0ebh,001h	; 6b37  .. .R...........
	defb 050h,0d1h,061h,040h,060h,0e9h,009h,011h,0d2h,0b0h,0d1h,010h,041h,0e9h,00ah,010h	; 6b47  P.a@`.......A...
	defb 0e9h,00bh,040h,064h,0ech,0d8h,0eah,001h,061h,0ffh,0feh,001h,0f8h,017h,0f2h,020h	; 6b57  ..@d....a......
	defb 0f1h,052h,0d6h,002h,002h,0dbh,005h,0e9h,008h,0eah,00ah,0ebh,001h,050h,0d1h,011h	; 6b67  .R...........P..
	defb 0d2h,0b0h,0d1h,010h,0e9h,009h,0d2h,081h,060h,080h,0b1h,0e9h,00ah,080h,0e9h,00bh	; 6b77  ........`.......
	defb 0b0h,0d1h,014h,0d8h,0ech,0eah,001h,011h,0ffh,0feh,001h,0f8h,017h,0f2h,020h,0f1h	; 6b87  .............. .
	defb 052h,0dbh,005h,0d6h,001h,002h,0e9h,008h,0eah,00ah,0ebh,001h,050h,0d2h,091h,080h	; 6b97  R...........P...
	defb 090h,0e9h,009h,041h,040h,040h,081h,0e9h,00ah,040h,0e9h,00bh,080h,094h,0ech,0d8h	; 6ba7  ...A@@...@......
	defb 0eah,001h,091h,0ffh,0feh,001h,0f8h,002h,0f2h,020h,0f1h,052h,0dbh,005h,0d6h,002h	; 6bb7  ......... .R....
	defb 002h,0e9h,008h,0eah,00ah,0ebh,001h,050h,0d2h,061h,040h,060h,0e9h,009h,011h,0d3h	; 6bc7  .......P.a@`....
	defb 0b0h,0d2h,010h,041h,0e9h,00ah,010h,0e9h,00bh,040h,064h,0ech,0d8h,0eah,001h,061h	; 6bd7  ...A.....@d....a
	defb 0ffh,0ffh	; 6be7

; ----------------------------------------------------------------------
; DATOS restos: 5063 bytes que el motor no lee (con todas las musicas de su
;   tabla y todos los efectos que pide el juego), iguales byte a byte a los de
;   la de Knightmare (j0) en el mismo sitio: lo que quedaba del grabado de
;   otra imagen
;   0x6be9..0x7fb0  (5063 bytes)
DATA_restos:
	defb 0e2h,047h,0ffh,0d9h,0fbh,024h,0e2h,073h,070h,070h,0a3h,0a0h,0a0h,092h,052h,032h	; 6be9  .G...$.spp....R2
	defb 0dah,050h,020h,0c0h,0e3h,007h,0ffh,0d9h,0fdh,032h,0e3h,000h,000h,000h,0fbh,024h	; 6bf9  .P ......2.....$
	defb 0e2h,002h,0fdh,032h,0e4h,0a0h,0a0h,0a0h,0fbh,024h,0e3h,0a2h,0fdh,032h,0e4h,090h	; 6c09  ...2.....$...2..
	defb 090h,090h,0fbh,023h,0e3h,092h,082h,0dah,0a2h,0fbh,034h,0e3h,077h,0ffh,0d4h,0fbh	; 6c19  ...#......4.w...
	defb 023h,0e1h,041h,0c1h,0e2h,091h,0e1h,049h,011h,011h,0e2h,0b1h,091h,0e1h,041h,041h	; 6c29  #.A....I......AA
	defb 0e2h,091h,0e1h,045h,0e2h,093h,0b3h,0e1h,013h,041h,0c1h,041h,095h,075h,021h,021h	; 6c39  ...E.....A.A.u!!
	defb 021h,04fh,0ffh,0ffh,0d4h,0fbh,023h,0e2h,091h,0c1h,041h,099h,041h,045h,091h,091h	; 6c49  !O....#...A.AE..
	defb 041h,095h,013h,043h,093h,091h,0c1h,091h,0e1h,045h,005h,0e2h,091h,091h,091h,08fh	; 6c59  A..C.....E......
	defb 0ffh,0d4h,0fch,023h,0e4h,093h,0e3h,041h,091h,041h,091h,0feh,002h,06dh,06ch,0e4h	; 6c69  ...#...A.A...ml.
	defb 073h,0e3h,041h,091h,041h,091h,0feh,002h,078h,06ch,0e4h,053h,0e3h,001h,051h,001h	; 6c79  s.A.A...xl.S..Q.
	defb 051h,0feh,002h,083h,06ch,0e4h,04fh,0c5h,0ffh,0dah,0fch,033h,0e1h,0c3h,012h,0e2h	; 6c89  Q...l.O....3....
	defb 095h,090h,0e1h,020h,010h,012h,0e2h,093h,050h,070h,090h,0b0h,0e1h,020h,042h,0e2h	; 6c99  ... ....Pp... B.
	defb 070h,0e1h,000h,040h,022h,0e2h,072h,0e1h,042h,070h,050h,040h,022h,072h,090h,090h	; 6ca9  p..@".r.BpP@"r..
	defb 090h,090h,050h,090h,0b0h,0b0h,0b0h,070h,090h,0b0h,09ah,0ffh,0e8h,0dah,0fch,033h	; 6cb9  ..P....p.......3
	defb 0e1h,0c3h,012h,0e2h,092h,055h,092h,042h,022h,090h,0b0h,0e1h,020h,042h,0e2h,070h	; 6cc9  .....U.B"... B.p
	defb 0e1h,000h,040h,022h,0e2h,072h,002h,040h,020h,000h,0e3h,0b2h,0e2h,022h,050h,000h	; 6cd9  ..@".r.@ ...."P.
	defb 050h,050h,000h,050h,070h,020h,070h,0f9h,003h,0e2h,070h,090h,0b0h,0e1h,010h,0e2h	; 6ce9  PP.Pp p...p.....
	defb 090h,020h,017h,0ffh,0dah,0fch,015h,0e4h,0c3h,092h,090h,0e3h,040h,090h,0e4h,092h	; 6cf9  . ..........@...
	defb 090h,090h,090h,092h,090h,0e3h,040h,090h,050h,020h,040h,050h,070h,0b0h,002h,000h	; 6d09  ......@.P @Pp...
	defb 000h,000h,0e4h,072h,070h,0e3h,020h,070h,002h,002h,0e4h,072h,072h,050h,050h,0e3h	; 6d19  ...rp. p...rrPP.
	defb 000h,052h,0e4h,070h,070h,0e3h,020h,072h,0e4h,090h,090h,0e3h,040h,097h,0ffh,0ffh	; 6d29  .R.pp. r....@...
	defb 0ffh,0feh,001h,0f8h,015h,0eah,00fh,0e9h,001h,0d1h,0ebh,001h,088h,004h,074h,044h	; 6d39  ..............tD
	defb 074h,0ebh,001h,023h,0d0h,009h,0ffh,0feh,001h,0f8h,015h,0e9h,004h,0eah,00bh,0ebh	; 6d49  t..#............
	defb 001h,010h,0d2h,090h,0d1h,030h,070h,090h,0d0h,030h,070h,0d2h,0a0h,0d1h,050h,090h	; 6d59  .....0p..0p...P.
	defb 0a0h,0d0h,050h,090h,0e9h,003h,0d1h,000h,070h,0b0h,0d0h,000h,070h,0b0h,0eah,002h	; 6d69  ..P.....p...p...
	defb 0b1h,0e9h,004h,0eah,008h,0b0h,0eah,002h,0b1h,0eah,008h,0eah,006h,0b0h,0eah,002h	; 6d79  ................
	defb 0b1h,0eah,004h,0b0h,0eah,002h,0b1h,0ffh,0feh,001h,0f8h,015h,0e9h,004h,0eah,009h	; 6d89  ................
	defb 0ech,0d2h,091h,0d1h,030h,070h,090h,0d0h,030h,070h,0d2h,0a0h,0d1h,050h,090h,0a0h	; 6d99  ....0p..0p...P..
	defb 0d0h,050h,090h,0e9h,003h,0d1h,000h,070h,0b0h,0d0h,000h,0eah,00bh,0ebh,001h,010h	; 6da9  .P.....p........
	defb 070h,0eah,002h,071h,0e9h,004h,0eah,008h,070h,0eah,002h,071h,0eah,006h,0eah,007h	; 6db9  p..q....p..q....
	defb 070h,0eah,002h,071h,0eah,004h,070h,0eah,002h,071h,0ffh,0feh,001h,0f8h,01dh,0e9h	; 6dc9  p..q..p..q......
	defb 004h,0eah,009h,0ech,0d3h,090h,0d2h,030h,070h,090h,0d1h,030h,070h,0d3h,0a0h,0d2h	; 6dd9  .......0p..0p...
	defb 050h,090h,0a0h,0d1h,050h,090h,0e9h,003h,0d2h,000h,070h,0b0h,0d1h,000h,070h,0b0h	; 6de9  P...P.....p...p.
	defb 0eah,002h,0b1h,0e9h,004h,0eah,008h,0b0h,0eah,002h,0b1h,0eah,006h,0eah,007h,0b0h	; 6df9  ................
	defb 0eah,002h,0b1h,0eah,004h,0b0h,0eah,002h,0b1h,0ffh,0feh,001h,0f8h,01dh,0e9h,004h	; 6e09  ................
	defb 0eah,006h,0ech,0d3h,091h,0d2h,030h,070h,090h,0d1h,030h,070h,0d3h,0a0h,0d2h,050h	; 6e19  ......0p..0p...P
	defb 090h,0a0h,0d1h,050h,090h,0e9h,003h,0d2h,000h,070h,0b0h,0d1h,000h,0ebh,001h,010h	; 6e29  ...P.....p......
	defb 070h,0eah,002h,071h,0e9h,004h,0eah,008h,070h,0eah,002h,071h,0eah,006h,0eah,007h	; 6e39  p..q....p..q....
	defb 070h,0eah,002h,071h,0eah,004h,070h,0eah,002h,071h,0ffh,0feh,001h,0f8h,01dh,0e9h	; 6e49  p..q..p..q......
	defb 003h,0eah,00ah,0ebh,007h,070h,0d2h,071h,0b1h,051h,091h,041h,071h,021h,001h,0eah	; 6e59  .....p.q.Q.Aq!..
	defb 009h,0d3h,070h,0eah,007h,050h,0eah,005h,040h,020h,001h,0ffh,0feh,001h,0f8h,059h	; 6e69  ..p..P..@ .....Y
	defb 0e9h,003h,0eah,00ah,0ebh,007h,070h,0d3h,071h,0b1h,051h,091h,041h,071h,021h,001h	; 6e79  ......p.q.Q.Aq!.
	defb 0eah,009h,0d2h,070h,0eah,007h,050h,0eah,005h,040h,020h,001h,0ffh,0feh,001h,0eeh	; 6e89  ...p..P..@ .....
	defb 001h,0f8h,01dh,0e9h,003h,0eah,006h,0ebh,001h,010h,0d2h,072h,0b1h,051h,091h,041h	; 6e99  ...........r.Q.A
	defb 071h,021h,001h,0eah,005h,0d3h,070h,0eah,004h,050h,0eah,003h,040h,020h,001h,0ffh	; 6ea9  q!....p..P..@ ..
	defb 0feh,001h,0f8h,00bh,0e9h,003h,0eah,00ah,0ebh,007h,070h,0d4h,071h,0b1h,051h,091h	; 6eb9  ..........p.q.Q.
	defb 041h,071h,021h,001h,0eah,009h,0d4h,070h,0eah,007h,050h,0eah,005h,040h,020h,001h	; 6ec9  Aq!....p..P..@ .
	defb 0ffh,0feh,001h,0f8h,059h,0e9h,003h,0eah,006h,0ebh,001h,010h,0d3h,073h,0b1h,051h	; 6ed9  ....Y........s.Q
	defb 091h,041h,071h,021h,000h,0eah,005h,0d2h,070h,0eah,004h,050h,0eah,003h,040h,020h	; 6ee9  .Aq!....p..P..@
	defb 001h,0ffh,0ffh,0feh,001h,0e9h,006h,0f2h,015h,0f1h,042h,0f8h,00bh,0eah,008h,0dbh	; 6ef9  ..........B.....
	defb 002h,0ebh,031h,080h,0d2h,071h,030h,0ech,0eah,001h,031h,0ebh,001h,080h,0eah,00ah	; 6f09  ..1..q0...1.....
	defb 0c0h,0f8h,01dh,0d1h,031h,001h,0eah,004h,001h,0f8h,00bh,0dbh,003h,0eeh,001h,0eah	; 6f19  ....1...........
	defb 006h,0ebh,001h,010h,0d2h,051h,070h,080h,0a0h,0eah,002h,0d1h,001h,0eah,006h,0d2h	; 6f29  .....Qp.........
	defb 080h,0d1h,000h,0d2h,020h,030h,050h,030h,0eah,002h,021h,0eah,006h,0d3h,0a0h,0d2h	; 6f39  .... 0P0..!.....
	defb 020h,050h,020h,0a0h,050h,0d1h,005h,020h,030h,021h,003h,0d2h,070h,0a0h,0d1h,002h	; 6f49   P .P.. 0!..p...
	defb 020h,030h,050h,070h,050h,030h,020h,003h,0d2h,070h,0efh,0fbh,002h,0fch,06eh,0feh	; 6f59   0PpP0 ..p....n.
	defb 001h,0e9h,006h,0f2h,020h,0f1h,052h,0f8h,01dh,0eah,001h,0ech,0d2h,030h,0eah,002h	; 6f69  .... .R......0..
	defb 030h,0eah,003h,030h,0eah,004h,030h,0eah,005h,030h,0eah,006h,030h,0eah,007h,030h	; 6f79  0..0..0..0..0..0
	defb 0eah,008h,030h,0eah,001h,031h,0eah,006h,030h,0eah,001h,031h,0eah,004h,030h,0eah	; 6f89  ..0..1..0..1..0.
	defb 001h,031h,0f8h,01dh,0eah,00ah,0ebh,002h,080h,080h,030h,0ech,0eah,003h,030h,0eah	; 6f99  .1........0...0.
	defb 006h,0f8h,015h,080h,030h,0eah,002h,080h,030h,0eah,001h,030h,0fbh,002h,09bh,06fh	; 6fa9  ....0...0..0...o
	defb 0f8h,00bh,0eeh,001h,0ebh,001h,010h,0eah,006h,0d1h,071h,050h,030h,0eah,003h,030h	; 6fb9  ..........qP0..0
	defb 0eah,003h,070h,050h,030h,020h,0eah,006h,080h,070h,050h,0eah,003h,050h,0eah,003h	; 6fc9  ..pP0 ...pP..P..
	defb 080h,070h,050h,0efh,0eah,00ah,0edh,005h,0d6h,008h,004h,0ebh,087h,030h,0d1h,07dh	; 6fd9  .pP..........0.}
	defb 0d8h,0ech,0eah,003h,071h,0fdh,0fch,06eh,0feh,001h,0e9h,006h,0f2h,015h,0f1h,042h	; 6fe9  ....q..n.......B
	defb 0f8h,00bh,0eah,00ah,0dbh,002h,0ebh,031h,080h,0d1h,031h,000h,0ech,0eah,001h,001h	; 6ff9  .......1..1.....
	defb 0ebh,031h,080h,0eah,00ah,0c0h,0f8h,046h,0d3h,031h,003h,0f8h,00bh,0dbh,003h,0d2h	; 7009  .1.....F.1......
	defb 050h,070h,080h,0a0h,0d1h,000h,0eah,003h,000h,0eah,00ah,0d2h,080h,0d1h,000h,0d2h	; 7019  Pp..............
	defb 020h,030h,050h,030h,020h,0eah,003h,020h,0eah,00ah,0d3h,0a0h,0d2h,020h,050h,020h	; 7029   0P0 .. ..... P
	defb 0a0h,050h,0ebh,003h,070h,0d1h,004h,0eah,004h,000h,0eah,00ah,0dbh,003h,0ebh,021h	; 7039  .P..p..........!
	defb 080h,020h,030h,021h,003h,0d2h,070h,0a0h,0d1h,002h,020h,030h,050h,070h,050h,030h	; 7049  . 0!..p... 0PpP0
	defb 020h,002h,0eah,003h,000h,0eah,00ah,0d2h,070h,0a0h,0fbh,002h,0f1h,06fh,0feh,001h	; 7059   .......p....o..
	defb 0e9h,006h,0f2h,020h,0f1h,052h,0f8h,00bh,0eah,002h,0ech,0d1h,000h,0eah,003h,000h	; 7069  ... .R..........
	defb 0eah,004h,000h,0eah,005h,000h,0eah,006h,000h,0eah,007h,000h,0eah,008h,000h,0eah	; 7079  ................
	defb 009h,000h,0eah,001h,001h,0eah,007h,000h,0eah,001h,001h,0eah,005h,000h,0eah,001h	; 7089  ................
	defb 001h,0f8h,00bh,0eah,00ah,0ebh,002h,080h,030h,000h,0ech,0eah,003h,000h,0eah,005h	; 7099  ........0.......
	defb 030h,000h,0eah,003h,030h,000h,0eah,001h,000h,0fbh,002h,09ah,070h,0ebh,002h,070h	; 70a9  0...0.......p..p
	defb 0eah,00ah,070h,050h,030h,0eah,004h,030h,0eah,005h,070h,050h,030h,020h,0eah,00ah	; 70b9  ..pP0..0..pP0 ..
	defb 080h,070h,050h,0eah,004h,050h,0eah,005h,080h,070h,050h,0a0h,0eah,00ah,0edh,005h	; 70c9  .pP..P...pP.....
	defb 0d6h,008h,004h,0ebh,087h,030h,0d0h,00dh,0d8h,0ech,0eah,002h,001h,0fdh,0f1h,06fh	; 70d9  .....0.........o
	defb 0feh,001h,0e9h,006h,0f8h,028h,0eah,009h,0dbh,001h,0ebh,061h,080h,0d4h,001h,000h	; 70e9  .....(.....a....
	defb 000h,001h,000h,000h,001h,000h,000h,001h,000h,000h,0d5h,081h,080h,080h,081h,080h	; 70f9  ................
	defb 080h,0a1h,0a0h,0a0h,0a1h,0a0h,0a0h,0d4h,001h,000h,000h,001h,000h,000h,001h,000h	; 7109  ................
	defb 000h,001h,000h,000h,031h,030h,030h,031h,030h,030h,0d5h,0a1h,0a0h,0a0h,0a1h,0a0h	; 7119  ....100100......
	defb 0a0h,0fdh,0e9h,070h,0feh,001h,0e9h,006h,0f2h,015h,0f1h,042h,0f8h,002h,0dbh,002h	; 7129  ...p.......B....
	defb 0eah,009h,0ebh,031h,080h,0d1h,001h,0d2h,070h,0ech,0eah,001h,070h,0f8h,028h,0eah	; 7139  ...1....p...p.(.
	defb 009h,0ebh,031h,080h,0d5h,001h,000h,000h,0d4h,031h,030h,030h,0f8h,00bh,0dbh,003h	; 7149  ..1......100....
	defb 0ebh,031h,080h,0eah,009h,0d2h,000h,020h,030h,050h,080h,0eah,003h,080h,0eah,009h	; 7159  .1..... 0P......
	defb 030h,080h,0d3h,0a0h,0d2h,000h,020h,000h,0d3h,0a0h,0eah,003h,0a0h,0eah,009h,050h	; 7169  0..... ........P
	defb 0a0h,0d2h,020h,0d3h,0a0h,0d2h,050h,020h,0ebh,003h,070h,0d2h,074h,0eah,004h,070h	; 7179  .. ...P ..p.t..p
	defb 0dbh,003h,0eah,009h,0ebh,021h,080h,0a0h,0d1h,000h,0d2h,0a1h,073h,030h,070h,072h	; 7189  .....!......s0pr
	defb 0a0h,0d1h,000h,020h,030h,020h,000h,0d2h,0a0h,072h,0eah,003h,070h,0eah,009h,0d2h	; 7199  ... 0 ...r..p...
	defb 030h,070h,0fbh,002h,0e9h,070h,0feh,001h,0e9h,006h,0f2h,020h,0f1h,052h,0f8h,00bh	; 71a9  0p...p..... .R..
	defb 0eah,002h,0ech,0d2h,070h,0eah,003h,070h,0eah,004h,070h,0eah,005h,070h,0eah,006h	; 71b9  ....p..p..p..p..
	defb 070h,0eah,007h,070h,0eah,008h,070h,0eah,009h,070h,0eah,001h,071h,0eah,007h,070h	; 71c9  p..p..p..p..q..p
	defb 0eah,001h,071h,0eah,005h,070h,0eah,001h,071h,0f8h,00bh,0eah,009h,0ebh,002h,080h	; 71d9  ..q..p..q.......
	defb 0d1h,000h,0d2h,080h,0ech,0eah,003h,080h,0f8h,015h,0eah,006h,0d1h,000h,0d2h,080h	; 71e9  ................
	defb 0eah,002h,0d1h,000h,0d2h,080h,0eah,001h,080h,0fbh,002h,0e2h,071h,0f8h,00bh,0ebh	; 71f9  ............q...
	defb 002h,070h,0eah,009h,0d1h,030h,020h,000h,0eah,004h,000h,0f8h,015h,0eah,005h,030h	; 7209  .p...0 ........0
	defb 020h,000h,0d2h,0a0h,0f8h,00bh,0eah,009h,0d1h,030h,020h,000h,0eah,004h,000h,0f8h	; 7219   ........0 .....
	defb 015h,0eah,005h,030h,020h,000h,0d2h,0a0h,0f8h,00bh,0eah,009h,0edh,005h,0d6h,008h	; 7229  ...0 ...........
	defb 004h,0ebh,087h,030h,0d1h,03dh,0d8h,0ech,0eah,003h,031h,0fdh,02dh,071h,0feh,001h	; 7239  ...0.=....1.-q..
	defb 0e9h,006h,0f8h,00bh,0dbh,002h,0eah,00ah,0ebh,031h,080h,0d2h,031h,000h,0eah,001h	; 7249  .........1..1...
	defb 000h,0eah,00ah,0c1h,0f8h,01dh,0eah,009h,0d1h,001h,0d2h,071h,0eah,003h,071h,0f8h	; 7259  ...........q..q.
	defb 002h,0ebh,031h,080h,0dbh,003h,0eah,009h,0d3h,050h,070h,080h,0a0h,0d2h,000h,0eah	; 7269  ..1......Pp.....
	defb 003h,000h,0eah,00ah,0d3h,080h,0d2h,000h,0d3h,020h,030h,050h,030h,020h,0eah,003h	; 7279  ......... 0P0 ..
	defb 020h,0eah,009h,0d4h,0a0h,0d3h,020h,050h,020h,0a0h,050h,0ebh,003h,070h,0d2h,004h	; 7289   ..... P .P..p..
	defb 0eah,003h,000h,0dbh,003h,0eah,009h,0ebh,021h,080h,020h,030h,021h,003h,0d3h,070h	; 7299  ........!. 0!..p
	defb 0a0h,0d2h,002h,020h,030h,050h,070h,050h,030h,020h,002h,0eah,003h,000h,0eah,009h	; 72a9  ... 0PpP0 ......
	defb 0d3h,070h,0a0h,0fbh,002h,047h,072h,0feh,001h,0e9h,006h,0f8h,01dh,0eah,002h,0ech	; 72b9  .p...Gr.........
	defb 0d2h,000h,0eah,003h,000h,0eah,004h,000h,0eah,005h,000h,0eah,006h,000h,0eah,007h	; 72c9  ................
	defb 000h,0eah,008h,000h,0eah,009h,000h,0eah,001h,001h,0eah,007h,000h,0eah,001h,001h	; 72d9  ................
	defb 0eah,005h,000h,0eah,001h,001h,0f8h,01dh,0eah,00ah,0ebh,002h,080h,030h,000h,0ech	; 72e9  .............0..
	defb 0eah,003h,000h,0eah,006h,0f8h,05ch,030h,000h,0eah,002h,030h,000h,0eah,001h,000h	; 72f9  ......\0...0....
	defb 0fbh,002h,0efh,072h,0f8h,01dh,0ebh,002h,070h,0eah,00ah,070h,050h,030h,0eah,004h	; 7309  ...r....p..pP0..
	defb 030h,0f8h,05ch,0eah,005h,070h,050h,030h,020h,0f8h,01dh,0eah,00ah,080h,070h,050h	; 7319  0.\..pP0 .....pP
	defb 0eah,004h,050h,0f8h,05ch,0eah,005h,080h,070h,050h,0a0h,0f8h,01dh,0eah,00ah,0edh	; 7329  ..P.\...pP......
	defb 005h,0d6h,008h,004h,0ebh,087h,030h,0d1h,00bh,0feh,001h,0e9h,002h,0d8h,0f8h,01ah	; 7339  ......0.........
	defb 0eah,00ah,0ebh,031h,080h,0d0h,000h,0d1h,0b0h,0a0h,090h,080h,070h,060h,0eah,009h	; 7349  ...1........p`..
	defb 050h,040h,030h,020h,010h,0fdh,047h,072h,0feh,001h,0e9h,007h,0f2h,020h,0f1h,042h	; 7359  P@0 ..Gr..... .B
	defb 0f8h,01dh,0eah,00ah,0dbh,004h,0ebh,031h,060h,0d2h,000h,020h,030h,070h,0d1h,001h	; 7369  .......1`.. 0p..
	defb 0d2h,071h,0ebh,011h,070h,063h,0eah,004h,061h,0eah,00ah,061h,053h,0eah,004h,051h	; 7379  .q..pc..a..aS..Q
	defb 0eah,00ah,031h,003h,0eah,004h,000h,0ebh,031h,060h,0eah,00ah,0d3h,0b0h,0a0h,0b0h	; 7389  ..1.....1`......
	defb 0d2h,000h,020h,030h,070h,0d1h,001h,0d2h,071h,063h,0eah,004h,061h,0eah,00ah,061h	; 7399  .. 0p...qc..a..a
	defb 053h,070h,050h,030h,010h,003h,0dch,0ech,0eah,002h,003h,0feh,001h,0e9h,007h,0f2h	; 73a9  SpP0............
	defb 020h,0f1h,042h,0f8h,01dh,0eah,00ah,0dbh,004h,0ebh,041h,050h,0d2h,030h,070h,0fbh	; 73b9   .B.......AP.0p.
	defb 004h,0c5h,073h,060h,090h,0fbh,004h,0cch,073h,050h,080h,0fbh,003h,0d2h,073h,0d1h	; 73c9  ..s`....sP....s.
	defb 010h,050h,0ebh,001h,070h,031h,000h,0d2h,072h,0eah,004h,071h,0ebh,041h,050h,0eah	; 73d9  .P..p1..r..q.AP.
	defb 00ah,030h,070h,0fbh,004h,0eah,073h,060h,090h,0fbh,004h,0f0h,073h,050h,080h,0fbh	; 73e9  .0p...s`....sP..
	defb 003h,0f6h,073h,0d1h,010h,050h,030h,000h,0d2h,0b0h,080h,070h,050h,030h,020h,0fdh	; 73f9  ..s..P0....pP0 .
	defb 061h,073h,0feh,001h,0e9h,007h,0f2h,020h,0f1h,041h,0f8h,015h,0eah,00ch,0dbh,004h	; 7409  as..... .A......
	defb 0ebh,031h,060h,0d1h,000h,020h,030h,070h,0d0h,001h,0d1h,071h,0ebh,011h,070h,063h	; 7419  .1`.. 0p...q..pc
	defb 0eah,004h,061h,0eah,00ch,061h,053h,0eah,004h,051h,0eah,00ch,031h,003h,0eah,004h	; 7429  ..a..aS..Q..1...
	defb 000h,0ebh,031h,060h,0eah,00ch,0d2h,0b0h,0a0h,0b0h,0d1h,000h,020h,030h,070h,0d0h	; 7439  ..1`........ 0p.
	defb 001h,0d1h,071h,063h,0eah,004h,061h,0eah,00ch,061h,053h,070h,050h,030h,010h,003h	; 7449  ..qc..a..aSpP0..
	defb 0dch,0ech,0eah,002h,003h,0feh,001h,0e9h,007h,0f2h,020h,0f1h,041h,0f8h,05ch,0eah	; 7459  .......... .A.\.
	defb 00bh,0dbh,004h,0ebh,041h,050h,0d1h,030h,070h,0fbh,004h,06fh,074h,060h,090h,0fbh	; 7469  ....AP.0p..ot`..
	defb 004h,076h,074h,050h,080h,0fbh,003h,07ch,074h,0d0h,010h,050h,0ebh,001h,070h,031h	; 7479  .vtP...|t..P..p1
	defb 000h,0d1h,072h,0eah,004h,071h,0ebh,041h,050h,0eah,00bh,030h,070h,0fbh,004h,094h	; 7489  ..r..q.AP..0p...
	defb 074h,060h,090h,0fbh,004h,09ah,074h,050h,080h,0fbh,003h,0a0h,074h,0d0h,010h,050h	; 7499  t`....tP....t..P
	defb 030h,000h,0d1h,0b0h,080h,070h,050h,030h,020h,0fdh,00bh,074h,0feh,001h,0e9h,007h	; 74a9  0....pP0 ..t....
	defb 0f8h,023h,0eah,00bh,0ebh,051h,080h,0dbh,005h,0d3h,000h,030h,0d4h,070h,0d3h,030h	; 74b9  .#...Q.....0.p.0
	defb 0fbh,002h,0b5h,074h,0d3h,020h,060h,0d4h,090h,0d3h,060h,0fbh,002h,0cdh,074h,010h	; 74c9  ...t. `...`...t.
	defb 050h,0d4h,080h,0d3h,050h,0fbh,002h,0d8h,074h,000h,030h,0d4h,070h,0d3h,030h,000h	; 74d9  P...P...t.0.p.0.
	defb 0d4h,0b0h,0a0h,0b0h,0d3h,000h,030h,0d4h,070h,0d3h,030h,0fbh,002h,0edh,074h,0d3h	; 74e9  ......0.p.0...t.
	defb 020h,060h,0d4h,090h,0d3h,060h,0fbh,002h,0f8h,074h,0d3h,020h,050h,0d4h,080h,0d3h	; 74f9   `...`...t. P...
	defb 050h,0fbh,002h,003h,075h,000h,030h,0d4h,070h,0d3h,030h,0fbh,003h,00eh,075h,000h	; 7509  P...u.0.p.0...u.
	defb 0d4h,0b0h,0d3h,000h,010h,020h,060h,0d4h,090h,0d3h,060h,0fbh,002h,01eh,075h,010h	; 7519  ..... `...`...u.
	defb 050h,0d4h,080h,0d3h,050h,0fbh,002h,028h,075h,000h,0d2h,000h,0d3h,0b0h,080h,070h	; 7529  P...P..(u......p
	defb 050h,030h,020h,0fdh,0b5h,074h,0feh,001h,0eeh,001h,0e9h,007h,0f2h,020h,0f1h,042h	; 7539  P0 ..t....... .B
	defb 0f8h,015h,0eah,006h,0ebh,007h,010h,0d1h,001h,020h,030h,070h,0d0h,001h,0d1h,071h	; 7549  ......... 0p...q
	defb 065h,061h,055h,031h,004h,0d2h,0b0h,0a0h,0b0h,0d1h,000h,020h,030h,070h,0d0h,001h	; 7559  eaU1....... 0p..
	defb 0d1h,071h,065h,061h,053h,070h,050h,030h,010h,004h,0ech,0eah,002h,001h,0efh,0feh	; 7569  .qeaSpP0........
	defb 001h,0e9h,007h,0f2h,020h,0f1h,041h,0f8h,002h,0eah,005h,0ebh,001h,010h,0c0h,0d1h	; 7579  .... .A.........
	defb 030h,070h,0fbh,004h,088h,075h,060h,090h,0fbh,004h,08fh,075h,050h,080h,0fbh,003h	; 7589  0p...u`....uP...
	defb 095h,075h,0d0h,010h,050h,0eeh,001h,031h,000h,0d1h,072h,0eah,003h,071h,0eah,004h	; 7599  .u..P..1..r..q..
	defb 0efh,030h,070h,0fbh,004h,0aah,075h,060h,090h,0fbh,004h,0b0h,075h,050h,080h,0fbh	; 75a9  .0p...u`....uP..
	defb 003h,0b6h,075h,0d0h,010h,050h,0eah,005h,030h,000h,0d1h,0b0h,080h,070h,050h,030h	; 75b9  ..u..P..0....pP0
	defb 0fdh,03fh,075h,0feh,001h,0e9h,007h,0f2h,020h,0f1h,041h,0f8h,015h,0eah,00ah,0dbh	; 75c9  .?u..... .A.....
	defb 004h,0ebh,031h,060h,0d2h,070h,0a0h,0d1h,000h,030h,071h,001h,0ebh,011h,070h,023h	; 75d9  ..1`.p...0q...p#
	defb 0eah,004h,021h,0eah,00ah,021h,023h,0eah,004h,021h,0eah,00ah,001h,0d2h,073h,0eah	; 75e9  ..!..!#..!....s.
	defb 004h,070h,0ebh,031h,060h,0eah,00ah,0d2h,070h,070h,070h,0d2h,070h,0a0h,0d1h,000h	; 75f9  .p.1`...ppp.p...
	defb 030h,071h,001h,023h,0eah,004h,021h,0eah,00ah,021h,023h,010h,010h,0d2h,0a0h,080h	; 7609  0q.#..!..!#.....
	defb 075h,0dch,0ech,0eah,002h,071h,0feh,001h,0e9h,007h,0f2h,020h,0f1h,041h,0f8h,009h	; 7619  u....q..... .A..
	defb 0eah,00ah,0dbh,004h,0ebh,041h,050h,0d1h,000h,030h,0fbh,004h,030h,076h,020h,060h	; 7629  .....AP..0..0v `
	defb 0fbh,004h,037h,076h,010h,050h,0fbh,003h,03dh,076h,080h,0d0h,010h,0ebh,001h,070h	; 7639  ..7v.P..=v.....p
	defb 001h,0d1h,070h,032h,0eah,004h,031h,0ebh,041h,050h,0eah,00ah,000h,030h,0fbh,004h	; 7649  ..p2..1.AP...0..
	defb 055h,076h,020h,060h,0fbh,004h,05bh,076h,010h,050h,0fbh,003h,061h,076h,080h,0d0h	; 7659  Uv `..[v.P..av..
	defb 010h,000h,0d1h,070h,060h,050h,000h,0d2h,0a0h,080h,070h,0fdh,0cch,075h,0feh,001h	; 7669  ...p`P....p..u..
	defb 0f8h,023h,0e9h,008h,0eah,00dh,0dbh,004h,0ebh,009h,077h,0c1h,0d4h,070h,040h,010h	; 7679  .#........w..p@.
	defb 0d5h,0a0h,0fbh,004h,085h,076h,060h,030h,000h,0d5h,090h,0fbh,004h,08fh,076h,0d5h	; 7689  .....v`0......v.
	defb 0a0h,0d4h,010h,040h,070h,040h,070h,0a0h,070h,030h,060h,090h,0d3h,000h,0d4h,090h	; 7699  ...@p@p.p0`.....
	defb 0d3h,000h,030h,000h,0fbh,002h,098h,076h,0fdh,085h,076h,0feh,001h,0f8h,015h,0e9h	; 76a9  ..0....v..v.....
	defb 008h,0eah,007h,0ebh,001h,010h,0c2h,0d2h,070h,040h,010h,0d3h,0a0h,0fbh,004h,0c0h	; 76b9  ........p@......
	defb 076h,060h,030h,000h,0d3h,090h,0fbh,004h,0cah,076h,0eah,008h,0d3h,0a0h,0d2h,010h	; 76c9  v`0......v......
	defb 040h,070h,040h,070h,0a0h,070h,030h,060h,090h,0d1h,000h,0d2h,090h,0d1h,000h,030h	; 76d9  @p@p.p0`.......0
	defb 000h,0fbh,002h,0d3h,076h,0fdh,0c0h,076h,0feh,001h,0f8h,01ah,0e9h,008h,0dbh,003h	; 76e9  ....v..v........
	defb 0eah,008h,0ebh,031h,080h,0c1h,0d2h,070h,040h,010h,0d3h,0a0h,0fbh,004h,0ffh,076h	; 76f9  ...1...p@......v
	defb 060h,030h,000h,0d3h,090h,0fbh,004h,009h,077h,0d3h,0a0h,0d2h,010h,040h,070h,040h	; 7709  `0......w....@p@
	defb 070h,0a0h,070h,030h,060h,090h,0d1h,000h,0d2h,090h,0d1h,000h,030h,000h,0fbh,002h	; 7719  p.p0`.......0...
	defb 012h,077h,0fdh,0ffh,076h,0feh,001h,0f8h,015h,0e9h,008h,0eah,00bh,0dbh,003h,0ebh	; 7729  .w..v...........
	defb 051h,070h,0c1h,0d2h,070h,040h,010h,0d3h,0a0h,0fbh,004h,03ch,077h,060h,030h,000h	; 7739  Qp..p@.....<w`0.
	defb 0d3h,090h,0fbh,004h,046h,077h,0ebh,021h,070h,0d3h,0a0h,0d2h,010h,040h,070h,040h	; 7749  ....Fw.!p....@p@
	defb 070h,0a0h,070h,030h,060h,090h,0d1h,000h,0d2h,090h,0d1h,000h,030h,000h,0fbh,002h	; 7759  p.p0`.......0...
	defb 04fh,077h,0fdh,03ch,077h,0feh,001h,0f8h,015h,0e9h,008h,0eah,00ah,0dbh,003h,0ebh	; 7769  Ow.<w...........
	defb 021h,070h,0c1h,0d2h,040h,010h,0d3h,0a0h,070h,0fbh,004h,07ch,077h,0d3h,030h,000h	; 7779  !p..@...p..|w.0.
	defb 090h,060h,0fbh,004h,086h,077h,0d3h,070h,0a0h,0d2h,010h,040h,010h,040h,070h,040h	; 7789  .`...w.p...@.@p@
	defb 000h,030h,060h,090h,060h,090h,0d1h,000h,0d2h,090h,0fbh,002h,08fh,077h,0fdh,07ch	; 7799  .0`.`........w.|
	defb 077h,0feh,001h,0e9h,00ah,0f8h,023h,0d6h,010h,002h,0eah,00ah,0edh,007h,0ebh,081h	; 77a9  w.....#.........
	defb 040h,0c0h,0d3h,00bh,01bh,03bh,0d4h,0bbh,0d3h,01bh,04bh,01bh,0fdh,0bbh,077h,0feh	; 77b9  @.........K...w.
	defb 001h,0e9h,00ah,0f8h,023h,0d6h,030h,002h,0eah,00dh,0edh,00ah,0ebh,081h,050h,0c0h	; 77c9  ....#.0.......P.
	defb 0d4h,00bh,01bh,03bh,0d5h,0bbh,0d4h,01bh,04bh,01bh,0fdh,0d9h,077h,0feh,001h,0e9h	; 77d9  ........K...w...
	defb 002h,0d6h,002h,001h,0f8h,00bh,0eah,00ah,0ebh,003h,080h,0c4h,0eah,00ah,0d2h,070h	; 77e9  ...............p
	defb 0eah,002h,070h,0eah,00ah,070h,0eah,002h,070h,0eah,00ah,070h,0eah,002h,070h,0eah	; 77f9  ..p..p..p..p..p.
	defb 00ah,070h,0eah,002h,070h,0eah,00ah,070h,0eah,002h,070h,0eah,00ah,0d1h,000h,0eah	; 7809  .p..p..p..p.....
	defb 002h,000h,0eah,00ah,000h,0eah,002h,000h,0eah,00ah,000h,0eah,002h,000h,0eah,00ah	; 7819  ................
	defb 000h,0eah,002h,000h,0eah,00ah,000h,0eah,002h,000h,0eah,00ah,0d2h,0b0h,0eah,002h	; 7829  ................
	defb 0b0h,0eah,00ah,0b0h,0eah,002h,0b0h,0eah,00ah,0b0h,0eah,002h,0b0h,0eah,00ah,0b0h	; 7839  ................
	defb 0eah,002h,0b0h,0eah,00ah,0b0h,0eah,002h,0b0h,0fbh,00ah,0f5h,077h,0feh,001h,0e9h	; 7849  ............w...
	defb 002h,0d6h,002h,001h,0f8h,00bh,0eah,00ah,0ebh,003h,080h,0eah,00ah,0d2h,070h,0eah	; 7859  ..............p.
	defb 002h,070h,0eah,00ah,070h,0eah,002h,070h,0eah,00ah,070h,0eah,002h,070h,0eah,00ah	; 7869  .p..p..p..p..p..
	defb 070h,0eah,002h,070h,0eah,00ah,070h,0eah,002h,070h,0eah,00ah,0d1h,010h,0eah,002h	; 7879  p..p..p..p......
	defb 010h,0eah,00ah,010h,0eah,002h,010h,0eah,00ah,010h,0eah,002h,010h,0eah,00ah,010h	; 7889  ................
	defb 0eah,002h,010h,0eah,00ah,010h,0eah,002h,010h,0eah,00ah,0d2h,0a0h,0eah,002h,0a0h	; 7899  ................
	defb 0eah,00ah,0a0h,0eah,002h,0a0h,0eah,00ah,0a0h,0eah,002h,0a0h,0eah,00ah,0a0h,0eah	; 78a9  ................
	defb 002h,0a0h,0eah,00ah,0a0h,0eah,002h,0a0h,0fbh,004h,056h,078h,0fdh,0f5h,077h,0feh	; 78b9  ..........Vx..w.
	defb 001h,0eeh,002h,0e9h,002h,0eeh,004h,0f8h,05ch,0eah,00ah,0ebh,003h,080h,0c4h,0eah	; 78c9  ........\.......
	defb 00ah,0d2h,070h,0eah,002h,070h,0eah,00ah,070h,0eah,002h,070h,0eah,00ah,070h,0eah	; 78d9  ..p..p..p..p..p.
	defb 002h,070h,0eah,00ah,070h,0eah,002h,070h,0eah,00ah,070h,0eah,002h,070h,0eah,00ah	; 78e9  .p..p..p..p..p..
	defb 0d1h,000h,0eah,002h,000h,0eah,00ah,000h,0eah,002h,000h,0eah,00ah,000h,0eah,002h	; 78f9  ................
	defb 000h,0eah,00ah,000h,0eah,002h,000h,0eah,00ah,000h,0eah,002h,000h,0eah,00ah,0d2h	; 7909  ................
	defb 0b0h,0eah,002h,0b0h,0eah,00ah,0b0h,0eah,002h,0b0h,0eah,00ah,0b0h,0eah,002h,0b0h	; 7919  ................
	defb 0eah,00ah,0b0h,0eah,002h,0b0h,0eah,00ah,0b0h,0eah,002h,0b0h,0fbh,00ah,0d8h,078h	; 7929  ...............x
	defb 0feh,001h,0eeh,004h,0e9h,002h,0f8h,05ch,0eah,00ah,0ebh,003h,080h,0d2h,0eah,00ah	; 7939  .......\........
	defb 070h,0eah,002h,070h,0eah,00ah,070h,0eah,002h,070h,0eah,00ah,070h,0eah,002h,070h	; 7949  p..p..p..p..p..p
	defb 0eah,00ah,070h,0eah,002h,070h,0eah,00ah,070h,0eah,002h,070h,0eah,00ah,0d1h,010h	; 7959  ..p..p..p..p....
	defb 0eah,002h,010h,0eah,00ah,010h,0eah,002h,010h,0eah,00ah,010h,0eah,002h,010h,0eah	; 7969  ................
	defb 00ah,010h,0eah,002h,010h,0eah,00ah,010h,0eah,002h,010h,0eah,00ah,0d2h,0a0h,0eah	; 7979  ................
	defb 002h,0a0h,0eah,00ah,0a0h,0eah,002h,0a0h,0eah,00ah,0a0h,0eah,002h,0a0h,0eah,00ah	; 7989  ................
	defb 0a0h,0eah,002h,0a0h,0eah,00ah,0a0h,0eah,002h,0a0h,0fbh,004h,039h,079h,0fdh,0d8h	; 7999  ............9y..
	defb 078h,0feh,001h,0e9h,002h,0dbh,002h,0f8h,00bh,0eah,019h,0edh,034h,0ebh,007h,080h	; 79a9  x...........4...
	defb 0c4h,0d2h,001h,001h,001h,001h,001h,071h,071h,071h,071h,071h,071h,071h,071h,071h	; 79b9  .......qqqqqqqqq
	defb 071h,0fbh,002h,0bah,079h,011h,011h,011h,011h,011h,071h,071h,071h,071h,071h,071h	; 79c9  q...y.....qqqqqq
	defb 071h,071h,071h,071h,0fbh,002h,0ceh,079h,031h,031h,031h,031h,031h,071h,071h,071h	; 79d9  qqqq...y11111qqq
	defb 071h,071h,071h,071h,071h,071h,071h,0fbh,004h,0e1h,079h,011h,011h,011h,011h,011h	; 79e9  qqqqqqq...y.....
	defb 071h,071h,071h,071h,071h,071h,071h,071h,071h,071h,0fbh,002h,0e1h,079h,041h,041h	; 79f9  qqqqqqqqqq...yAA
	defb 041h,041h,041h,071h,071h,071h,071h,071h,071h,071h,071h,071h,071h,0fbh,002h,007h	; 7a09  AAAqqqqqqqqqq...
	defb 07ah,011h,011h,011h,011h,011h,071h,071h,071h,071h,071h,071h,071h,071h,071h,071h	; 7a19  z.....qqqqqqqqqq
	defb 0fbh,002h,01ah,07ah,0fdh,0bah,079h,0feh,001h,0f8h,01ch,0e9h,002h,0eah,009h,0ebh	; 7a29  ...z..y.........
	defb 002h,080h,0d2h,000h,0c0h,020h,0c0h,040h,0c0h,060h,0c0h,080h,0c0h,0a0h,0c0h,0d1h	; 7a39  ..... .@.`......
	defb 000h,0c0h,020h,0c0h,0feh,001h,0f8h,002h,0f1h,051h,0e9h,001h,0ech,0eah,00ah,0d1h	; 7a49  .. ......Q......
	defb 004h,0eah,003h,008h,0eah,00ah,003h,0eah,003h,002h,0e9h,007h,0eah,009h,023h,0eah	; 7a59  ..............#.
	defb 005h,020h,0eah,002h,020h,0eah,001h,020h,0ffh,0feh,001h,0f8h,023h,0e9h,002h,0eah	; 7a69  . .. .. ....#...
	defb 009h,0ebh,004h,080h,0d3h,000h,0c0h,020h,0c0h,040h,0c0h,060h,0c0h,080h,0c0h,0a0h	; 7a79  ....... .@.`....
	defb 0c0h,0d2h,000h,0c0h,020h,0c0h,0feh,001h,0f8h,023h,0f1h,051h,0e9h,001h,0ech,0eah	; 7a89  .... ....#.Q....
	defb 00bh,0d3h,004h,0eah,003h,008h,0eah,00bh,003h,0eah,003h,002h,0e9h,007h,0eah,00ah	; 7a99  ................
	defb 023h,0eah,005h,020h,0eah,002h,020h,0eah,001h,020h,0ffh,0feh,001h,0f8h,015h,0e9h	; 7aa9  #.. .. .. ......
	defb 002h,0eah,005h,0ebh,032h,070h,0d1h,001h,021h,041h,061h,081h,0a1h,0d0h,001h,021h	; 7ab9  ....2p..!Aa....!
	defb 0feh,001h,0f8h,002h,0f1h,051h,0e9h,001h,0ech,0eah,00ah,0d2h,074h,0eah,002h,078h	; 7ac9  .....Q......t..x
	defb 0eah,00ah,073h,0eah,002h,072h,0e9h,007h,0eah,009h,073h,0eah,005h,070h,0eah,002h	; 7ad9  ..s..r....s..p..
	defb 070h,0eah,001h,070h,0ffh,0feh,001h,0eeh,001h,0f8h,023h,0e9h,002h,0eah,009h,0ebh	; 7ae9  p..p......#.....
	defb 004h,080h,0d2h,000h,0c0h,020h,0c0h,040h,0c0h,060h,0c0h,080h,0c0h,0a0h,0c0h,0d1h	; 7af9  ..... .@.`......
	defb 000h,0c0h,020h,0c0h,0feh,001h,0f8h,002h,0f1h,051h,0e9h,001h,0ech,0eah,009h,0d2h	; 7b09  .. ......Q......
	defb 044h,0eah,002h,048h,0eah,009h,043h,0eah,002h,042h,0e9h,007h,0eah,008h,0b3h,0eah	; 7b19  D..H..C..B......
	defb 005h,0b0h,0eah,002h,0b0h,0eah,001h,0b0h,0ffh,0feh,001h,0f8h,015h,0e9h,002h,0eah	; 7b29  ................
	defb 004h,0ebh,001h,010h,0d1h,003h,021h,041h,061h,081h,0a1h,0d0h,001h,0feh,001h,0f8h	; 7b39  ......!Aa.......
	defb 002h,0f1h,051h,0e9h,001h,0ech,0eah,00ah,0d0h,004h,0eah,002h,008h,0eah,00ah,003h	; 7b49  ..Q.............
	defb 0eah,002h,002h,0e9h,007h,0eah,009h,023h,0eah,005h,020h,0eah,002h,020h,0eah,001h	; 7b59  .......#.. .. ..
	defb 020h,0ffh,0feh,001h,0e9h,00ah,0f2h,020h,0f1h,042h,0f8h,002h,0eah,00ah,0dbh,002h	; 7b69   ...... .B......
	defb 0ebh,003h,070h,0d1h,0c3h,012h,0d2h,095h,090h,0d1h,020h,010h,012h,0d2h,093h,050h	; 7b79  ..p....... ....P
	defb 070h,090h,0b0h,0d1h,020h,042h,0d2h,070h,0d1h,000h,040h,022h,0d2h,072h,0d1h,042h	; 7b89  p... B.p..@".r.B
	defb 070h,050h,040h,022h,072h,0dbh,002h,0ebh,001h,070h,090h,090h,090h,090h,050h,090h	; 7b99  pP@"r....p....P.
	defb 0b0h,0b0h,0b0h,070h,090h,0b0h,0eah,00bh,0ebh,003h,060h,0f1h,041h,099h,0ech,0eah	; 7ba9  ...p......`.A...
	defb 001h,091h,0ffh,0feh,001h,0eeh,002h,0e9h,00ah,0f8h,002h,0eah,00ah,0dbh,002h,0ebh	; 7bb9  ................
	defb 003h,070h,0d1h,0c3h,012h,0d2h,092h,055h,092h,042h,022h,0ebh,001h,010h,0eah,006h	; 7bc9  .p.....U.B".....
	defb 091h,0b0h,0efh,0ebh,003h,070h,0eah,00ah,0d2h,072h,000h,040h,070h,072h,0d3h,0b2h	; 7bd9  .....p...r.@pr..
	defb 0d2h,002h,040h,020h,000h,0d3h,0b2h,0d2h,022h,0ebh,001h,080h,050h,000h,050h,050h	; 7be9  ..@ ...."...P.PP
	defb 000h,050h,070h,020h,070h,0eah,009h,0d2h,070h,090h,0b0h,0f8h,015h,0d1h,010h,0d2h	; 7bf9  .Pp p...p.......
	defb 090h,020h,0ebh,003h,070h,015h,0ech,0eah,001h,011h,0ffh,0feh,001h,0e9h,00ah,0eah	; 7c09  . ..p...........
	defb 00bh,0dbh,003h,0ebh,031h,080h,0f8h,023h,0d4h,0c3h,092h,090h,0d3h,040h,090h,0d4h	; 7c19  ....1..#.....@..
	defb 092h,090h,090h,090h,092h,090h,0d3h,040h,090h,050h,020h,040h,050h,070h,0b0h,002h	; 7c29  .......@.P @Pp..
	defb 000h,000h,000h,0d4h,072h,070h,0d3h,020h,070h,002h,002h,0d4h,072h,072h,050h,050h	; 7c39  ....rp. p...rrPP
	defb 0d3h,000h,052h,0d4h,070h,070h,0d3h,020h,072h,0d4h,090h,090h,0d3h,040h,095h,0ech	; 7c49  ..R.pp. r....@..
	defb 0eah,001h,091h,0ffh,0feh,001h,0eeh,001h,0e9h,00ah,0f2h,020h,0f1h,041h,0f8h,002h	; 7c59  ........... .A..
	defb 0eah,006h,0ebh,001h,010h,0d1h,0c3h,013h,0d2h,095h,090h,0d1h,020h,010h,012h,0d2h	; 7c69  ............ ...
	defb 093h,050h,070h,090h,0b0h,0d1h,020h,042h,0d2h,070h,0d1h,000h,040h,022h,0d2h,072h	; 7c79  .Pp... B.p..@".r
	defb 0d1h,042h,070h,050h,040h,022h,072h,090h,090h,090h,090h,050h,090h,0b0h,0b0h,0b0h	; 7c89  .BpP@"r....P....
	defb 070h,090h,0eah,009h,0f8h,017h,0ebh,003h,060h,0d1h,019h,0ech,0eah,001h,011h,0ffh	; 7c99  p.......`.......
	defb 0feh,001h,0eeh,001h,0e9h,00ah,0f2h,020h,0f1h,042h,0f8h,017h,0eah,00ah,0dbh,002h	; 7ca9  ....... .B......
	defb 0ebh,003h,070h,0d2h,0c3h,092h,042h,0d3h,092h,0d2h,010h,090h,090h,042h,013h,020h	; 7cb9  ..p...B......B.
	defb 040h,050h,070h,0b0h,0d1h,002h,0d2h,040h,070h,0d1h,000h,0d2h,0b2h,022h,0d2h,072h	; 7cc9  @Pp....@p....".r
	defb 0d1h,000h,0d2h,070h,070h,072h,0b2h,0dbh,002h,0ebh,001h,070h,0d1h,000h,000h,000h	; 7cd9  ...ppr.....p....
	defb 000h,0d2h,090h,0d1h,000h,020h,020h,020h,020h,020h,020h,0f8h,015h,0d2h,090h,040h	; 7ce9  .....      ....@
	defb 0d3h,090h,0ebh,003h,070h,095h,0ech,0eah,001h,091h,0ffh,0feh,001h,0f2h,020h,0f1h	; 7cf9  ....p......... .
	defb 042h,0f8h,00bh,0e9h,004h,0eah,00bh,0dbh,003h,0ebh,001h,080h,0d1h,041h,0eah,001h	; 7d09  B............A..
	defb 041h,0eah,00bh,0d2h,091h,0d1h,049h,0ebh,011h,080h,011h,011h,0d2h,0b1h,091h,0d1h	; 7d19  A.....I.........
	defb 041h,041h,0d2h,091h,0ebh,002h,081h,0d1h,045h,0d2h,093h,0b3h,0d1h,013h,041h,0eah	; 7d29  AA......E.....A.
	defb 002h,041h,0eah,00ah,041h,095h,075h,0ebh,001h,080h,021h,021h,021h,0ebh,004h,070h	; 7d39  .A..A.u...!!!..p
	defb 04fh,0dch,0eah,002h,043h,0c3h,0ffh,0feh,001h,0f8h,002h,0f2h,020h,0f1h,042h,0e9h	; 7d49  O...C....... .B.
	defb 004h,0eah,00ah,0dbh,003h,0ebh,001h,080h,0d2h,091h,0eah,002h,091h,0eah,00ah,041h	; 7d59  ...............A
	defb 099h,041h,045h,091h,091h,041h,0ebh,002h,081h,095h,013h,043h,093h,091h,0eah,002h	; 7d69  .AE..A.....C....
	defb 091h,0eah,00ah,091h,0d1h,045h,005h,0ebh,001h,080h,0d2h,091h,091h,091h,0ebh,004h	; 7d79  .....E..........
	defb 070h,08fh,0dch,0eah,002h,083h,0c3h,0ffh,0feh,001h,0f8h,028h,0e9h,004h,0eah,00bh	; 7d89  p..........(....
	defb 0dbh,003h,0ebh,021h,050h,0d5h,09fh,0ech,0eah,002h,091h,0eah,00bh,0ebh,051h,080h	; 7d99  ...!P.........Q.
	defb 091h,091h,091h,073h,071h,071h,041h,071h,073h,073h,073h,05bh,055h,051h,051h,051h	; 7da9  ...sqqAqsss[UQQQ
	defb 04fh,0ech,0eah,001h,043h,0c3h,0ffh,0feh,001h,0eeh,001h,0f2h,020h,0f1h,042h,0f8h	; 7db9  O...C....... .B.
	defb 00bh,0e9h,004h,0eah,006h,0ebh,001h,010h,0d1h,043h,0eah,001h,041h,0eah,006h,0d2h	; 7dc9  .........C..A...
	defb 091h,0d1h,049h,011h,011h,0d2h,0b1h,091h,0d1h,041h,041h,0d2h,091h,0d1h,045h,0d2h	; 7dd9  ..I......AA...E.
	defb 093h,0b3h,0d1h,013h,041h,0eah,002h,041h,0eah,006h,041h,095h,075h,021h,021h,021h	; 7de9  ....A..A..A.u!!!
	defb 04dh,0dch,0eah,002h,043h,0c3h,0ffh,0feh,001h,0f8h,002h,0f2h,020h,0f1h,042h,0e9h	; 7df9  M...C....... .B.
	defb 004h,0eah,00ah,0dbh,002h,0ebh,001h,080h,0d1h,011h,0eah,002h,011h,0eah,00ah,0d2h	; 7e09  ................
	defb 011h,0d1h,019h,0ebh,001h,080h,0d2h,091h,0eeh,001h,041h,041h,041h,0efh,0d1h,011h	; 7e19  ..........AAA...
	defb 011h,0d2h,011h,0ebh,002h,081h,0d1h,015h,0d2h,043h,013h,043h,051h,0eah,002h,051h	; 7e29  .........C.CQ..Q
	defb 0eah,00ah,051h,0d1h,005h,0d2h,095h,0ebh,001h,080h,051h,051h,051h,0ebh,004h,070h	; 7e39  ..Q.......QQQ..p
	defb 0bfh,0dch,0eah,002h,0b3h,0c3h,0ffh,0feh,001h,0f8h,015h,0f2h,020h,0f1h,042h,0e9h	; 7e49  ............ .B.
	defb 009h,0eah,00ch,0dbh,001h,0ddh,026h,032h,0d1h,043h,000h,040h,073h,050h,040h,052h	; 7e59  ......&2.C.@sP@R
	defb 002h,002h,0e9h,00ah,0d2h,0a0h,050h,020h,045h,0ech,0eah,001h,041h,0ffh,0feh,001h	; 7e69  ......P E...A...
	defb 0f8h,059h,0f2h,020h,0f1h,042h,0e9h,009h,0eah,009h,0dbh,001h,0ebh,005h,070h,0ddh	; 7e79  .Y. .B........p.
	defb 016h,032h,0d2h,073h,040h,070h,0a3h,0a0h,0a0h,092h,052h,032h,0e9h,00ah,050h,020h	; 7e89  .2.s@p....R2..P
	defb 0d3h,0a0h,0d3h,005h,0ech,0eah,001h,001h,0ffh,0feh,001h,0e9h,009h,0f8h,023h,0eah	; 7e99  ..............#.
	defb 00ch,0dbh,002h,0ddh,014h,032h,0d4h,000h,000h,000h,0ebh,025h,060h,0eah,00ah,0d3h	; 7ea9  .....2.....%`...
	defb 001h,0ech,0eah,003h,000h,0ddh,014h,032h,0eah,00ch,0d5h,0a0h,0a0h,0a0h,0ebh,025h	; 7eb9  .......2.......%
	defb 060h,0eah,00ah,0d4h,0a1h,0ech,0eah,003h,0a0h,0ddh,014h,032h,0eah,00ch,0d5h,090h	; 7ec9  `..........2....
	defb 090h,090h,0ddh,006h,042h,0d4h,092h,082h,0e9h,00ah,0a2h,0ebh,005h,070h,0eah,00ah	; 7ed9  ....B........p..
	defb 0d4h,075h,0ech,0eah,001h,071h,0ffh,0feh,001h,0f8h,01dh,0f2h,020h,0f1h,041h,0e9h	; 7ee9  .u...q...... .A.
	defb 009h,0eah,009h,0dbh,002h,0ddh,016h,032h,0d2h,043h,000h,040h,073h,050h,040h,052h	; 7ef9  .......2.C.@sP@R
	defb 0eah,008h,002h,002h,0e9h,00ah,0eah,009h,0d3h,0a0h,050h,020h,045h,0ech,0eah,001h	; 7f09  ..........P E...
	defb 041h,0ffh,0feh,001h,0f8h,015h,0f2h,020h,0f1h,042h,0e9h,009h,0eah,00ah,0dbh,002h	; 7f19  A...... .B......
	defb 0ebh,005h,070h,0d1h,003h,0d2h,070h,0d1h,000h,043h,020h,020h,002h,0d2h,092h,082h	; 7f29  ..p...p..C  ....
	defb 0e9h,00ah,0d2h,020h,0d3h,0a0h,050h,0d3h,075h,0ech,0eah,001h,071h,0ffh,000h,000h	; 7f39  ... ..P.u...q...
	defb 000h,000h,000h,000h,000h,000h,000h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 7f49  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7f59  ................
	defb 000h,000h,000h,000h,000h,000h,000h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 7f69  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 7f79  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7f89  ................
	defb 000h,000h,000h,000h,000h,000h,000h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 7f99  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 7fa9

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
; DATOS copia: la mitad alta (bancos 2 y 3 del cartucho de sonido): su propia
;   mitad baja (0x4000-0x7FFF) repetida, byte a byte (16.384 de 16.384); el
;   motor no lee nada de aqui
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
