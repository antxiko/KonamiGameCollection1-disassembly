; ==========================================================================
; Konami Game Collection - vol1_d1 - scc_j1 (se ejecuta en 0x4000)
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
; =====  La imagen del cartucho de sonido de Antarctic Adventure (sectores 0x180-0x1BF, bancos 0-3 en 0x4000)  =====
; ----------------------------------------------------------------------
entrada_inicio:		; tabla de entradas: 0x4000 arranque, 0x4003 orden de sonido, 0x4006 un cuadro, 0x4009 la otra orden (aqui la misma)
	jp L_400D		;4000
entrada_suena:		; -> suena (A = el sonido); la llama el gancho (suena_scc)
	jp pide_efecto_di		;4003
entrada_cuadro:		; -> cuadro; la llama el gancho cada cuadro (motor_scc)
	jp cuadro		;4006
entrada_suena_2:		; -> suena, igual que 0x4003
	jp pide_efecto_di		;4009

; ----------------------------------------------------------------------
; DATOS ret_suelto: un `ret` al que no se llega (ni el trazado ni la
;   ejecucion), entre la tabla de entradas y el arranque (0x400D)
;   0x400c..0x400d  (1 bytes)
DATA_ret_suelto:
	defb 0c9h	; 400c

; ======================================================================
; CODIGO 0x400d..0x4175  (360 bytes)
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
	call ATIENDE_SONIDO		;402a   ; los efectos del PSG
	ld a,(0d2bch)		;402d   ; 0xD2BC: hay musica pedida?
	or a			;4030
	jp z,L_403E		;4031   ; no
	xor a			;4034   ; se atiende...
	ld (0d2bch),a		;4035   ; ...0xD2BC a cero
	ld a,(0d2bdh)		;4038   ; la musica pedida (0xD2BD)
	call empieza_musica		;403b   ; la empieza
L_403E:
	jp L_42E9		;403e   ; la musica, un cuadro
repite:		; orden 0xFE: repite el tramo (ix+9 cuenta las vueltas; el byte siguiente, cuantas; detras, la direccion)
	inc hl			;4041   ; el byte de las vueltas
	ld a,(hl)			;4042   ; cuantas pide el guion
	inc a			;4043   ; 0xFF + 1 = 0...
	jr z,efecto_otra_vez		;4044   ; ...para siempre: otra vez
	inc (ix+009h)		;4046   ; una vuelta mas en el +9
	dec a			;4049   ; las pedidas...
	cp (ix+009h)		;404a   ; ...contra las hechas
	jr nz,efecto_otra_vez		;404d   ; aun faltan: otra vez
	xor a			;404f   ; Cumplidas las vueltas, el +9 a cero y el canal calla
	ld (ix+009h),a		;4050
	jp calla_el_canal		;4053
efecto_otra_vez:		; orden 0xFE de un efecto: lo vuelve a pedir con su numero (+2), salvo con el bit 7 puesto
	ld a,(ix+002h)		;4056   ; el numero del efecto
	or a			;4059
	ret m			;405a   ; con el bit 7, nada
	push bc			;405b
	call L_4190		;405c   ; lo pide otra vez
	pop bc			;405f
	ret			;4060
ATIENDE_SONIDO:		; Un paso de los tres canales; la llama la interrupcion
	ld a,007h		;4061   ; el registro 7 del PSG, el mezclador
	call 00096h		;4063   ; BIOS RDPSG - Reads value from PSG-register | Respeta el mezclador y solo se queda con los bits que le importan
	and 0b8h		;4066   ; se quedan el ruido (bits 3-5) y el bit 7; el tono (bits 0-2) a cero: tono en los tres canales
	ld e,a			;4068
	ld a,007h		;4069   ; y se vuelve a escribir
	call 00093h		;406b   ; BIOS WRTPSG - Writes data to PSG-register
toca_el_sonido:		; El paso del driver en cada interrupcion: tres canales de 9 bytes desde 0xE010, con 0xFD para los parametros, 0xFE para repetir y 0xFF de fin
	ld c,001h		;406e   ; C es el registro alto del par de tono del canal A
	ld ix,0e010h		;4070   ; el primer canal
	exx			;4074
	ld b,003h		;4075   ; los tres
	ld de,0000ah		;4077
paso_del_canal_siguiente:
	exx			;407a
	ld a,(ix+002h)		;407b   ; el numero de sonido: cero es canal libre
	or a			;407e
	call nz,paso_de_un_canal		;407f
	inc c			;4082   ; los registros de tono van de dos en dos
	inc c			;4083
	exx			;4084
	add ix,de		;4085   ; y el canal, de nueve en nueve
	djnz paso_del_canal_siguiente		;4087   ; los 3
	exx			;4089
	ret			;408a
paso_de_un_canal:		; Un cuadro de un canal: si el numero de sonido lleva el bit 7 es musica y pasa por la envolvente (0x40E9); si no, es un efecto y solo cuenta la duracion.
	jp m,decae_el_volumen		;408b   ; el bit 7 del numero separa la musica de los efectos
	dec (ix+000h)		;408e   ; la cuenta
	ret nz			;4091   ; aun suena la nota
lee_orden:		; la orden siguiente del canal: 0xFE repite, 0xFF fin, 0x20 envolvente, 0x2x duracion, 0x1x ruido, el resto nota
	ld l,(ix+003h)		;4092   ; la posicion
	ld h,(ix+004h)		;4095
	ld a,(hl)			;4098   ; la orden
	cp 0feh		;4099   ; 0xFE: repetir
	jr z,repite		;409b
	jr nc,calla_el_canal		;409d
	bit 7,(ix+002h)		;409f   ; y el modo musica va por otro lado
	jp nz,nota_del_modo_musica		;40a3
	and 0f0h		;40a6   ; el nibble alto de la orden
	cp 020h		;40a8   ; 0x20: la orden trae duracion nueva
	jr nz,lee_el_tono_y_el_volumen		;40aa
	ld a,(hl)			;40ac
	and 00fh		;40ad
	ld (ix+001h),a		;40af   ; que se guarda en el +1
	inc hl			;40b2
lee_el_tono_y_el_volumen:
	ld a,(hl)			;40b3   ; el nibble alto es el volumen
	and 0f0h		;40b4   ; la nota: nibble alto el volumen...
	ld b,a			;40b6
	xor (hl)			;40b7   ; ...nibble bajo el periodo alto
	ld d,a			;40b8
	inc hl			;40b9
	ld e,(hl)			;40ba   ; y el periodo bajo
	inc hl			;40bb
	ld (ix+003h),l		;40bc   ; el puntero, ya adelantado
	ld (ix+004h),h		;40bf
	ex de,hl			;40c2   ; HL = el periodo
	call escribe_el_tono		;40c3   ; al PSG
	ld a,b			;40c6   ; el volumen...
	rrca			;40c7   ; el volumen baja a los cuatro bits de abajo
	rrca			;40c8
	rrca			;40c9
	rrca			;40ca
	and 00fh		;40cb
pon_volumen_y_duracion:		; Recarga el contador de la nota (+0), arma la cuenta de la envolvente (+8) y escribe el volumen. El registro de volumen sale de rotar C -que vale 1, 3 o 5- y sumarle 0x88: da 8, 9 y 10, que son justo los tres registros de volumen del PSG.
	ld h,a			;40cd   ; H = el volumen
	ld a,(ix+001h)		;40ce   ; la duracion...
	ld (ix+000h),a		;40d1   ; ...a la cuenta
	add a,003h		;40d4   ; + 3: la cuenta de la caida
	ld (ix+008h),a		;40d6
	ld a,(ix+002h)		;40d9   ; con caida?
	or a			;40dc
	jp m,volumen_0		;40dd
	jr pon_volumen		;40e0
calla_el_canal:		; El 0xFF de fin: borra el numero de sonido, con lo que el canal queda libre, y pone el volumen a cero.
	xor a			;40e2   ; el canal queda libre
	ld (ix+002h),a		;40e3
	ld h,a			;40e6   ; y a volumen cero
	jr pon_volumen		;40e7
decae_el_volumen:		; La envolvente por programa del modo musica: mientras dura la nota, va bajando el volumen de uno en uno a un ritmo que sale de comparar los dos contadores.
	dec (ix+000h)		;40e9   ; la nota en curso
	jr z,lee_orden		;40ec   ; agotada: a por la siguiente
	dec (ix+008h)		;40ee   ; la cuenta de la caida
	ld a,(ix+008h)		;40f1
	cp (ix+000h)		;40f4   ; llega a la de la nota?
	jr nz,adelanta_la_envolvente		;40f7
	cp 001h		;40f9
	jr c,baja_el_volumen_una_unidad		;40fb
	ret			;40fd   ; ...no baja
adelanta_la_envolvente:
	dec (ix+008h)		;40fe   ; otra menos
baja_el_volumen_una_unidad:
	ld a,(ix+007h)		;4101   ; el volumen
	dec a			;4104   ; uno menos
	ret m			;4105   ; por debajo de 0: nada
	ld (ix+007h),a		;4106   ; guardado
volumen_0:		; volumen 0
	xor a			;4109
	ld h,a			;410a
pon_volumen:		; el volumen H al canal (registro 8 + el canal)
	ld a,c			;410b   ; el canal (1, 3, 5)...
	rrca			;410c   ; ...a 0, 1, 2
	add a,088h		;410d   ; + 8: el registro de volumen
	ld e,h			;410f   ; el volumen
	jp 00093h		;4110   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG
nota_del_modo_musica:		; Una orden del modo musica: el 0xFD trae parametros -la octava en los tres bits de abajo y el volumen en los de arriba-, y una nota normal trae la duracion en el nibble alto y el semitono en el bajo, con el 12 haciendo de silencio.
	cp 0fdh		;4113   ; 0xFD: la orden trae parametros
	jr nz,lee_la_duracion_y_el_semitono		;4115
	inc hl			;4117
	ld a,(hl)			;4118
	and 007h		;4119   ; los tres bits de abajo: cuantas octavas se baja
	ld (ix+005h),a		;411b
	xor (hl)			;411e
	rrca			;411f
	rrca			;4120
	rrca			;4121
	ld (ix+006h),a		;4122   ; y los de arriba, el volumen de ataque
	inc hl			;4125
	ld a,(hl)			;4126
lee_la_duracion_y_el_semitono:
	and 00fh		;4127   ; el nibble bajo: el semitono
	ld b,a			;4129
	xor (hl)			;412a   ; y el alto, la duracion
	inc hl			;412b
	ld (ix+003h),l		;412c
	ld (ix+004h),h		;412f
	rrca			;4132   ; Cuatro rotaciones bajan el nibble alto: el indice en la tabla de duraciones de 0x6308
	rrca			;4133
	rrca			;4134
	rrca			;4135
	ld hl,06308h		;4136   ; la tabla de las ocho duraciones
	call L_4170		;4139
	ld a,(hl)			;413c
	ld (ix+001h),a		;413d
	ld a,b			;4140
	sub 00ch		;4141   ; Restar 12 mira si la nota era el silencio y de paso deja el volumen a CERO, que es justo lo que toca si lo era; si no, 0x4148 lo repone del +6
	ld (ix+007h),a		;4143
	jr z,NOTA_PERIODO		;4146
	ld a,(ix+006h)		;4148   ; si no, el volumen
	ld (ix+007h),a		;414b   ; +7: el de ahora
NOTA_PERIODO:
	call pon_volumen_y_duracion		;414e   ; la duracion y el volumen al PSG
	ld a,b			;4151
	ld hl,04176h		;4152   ; el periodo de la nota (0x4176)
	call L_4170		;4155
	ld l,(hl)			;4158   ; ...a HL
	ld h,000h		;4159
	ld a,(ix+005h)		;415b   ; la octava
	or a			;415e   ; 0: la mas alta
	jr z,escribe_el_tono		;415f
	ld b,a			;4161
baja_una_octava:
	add hl,hl			;4162   ; el periodo por 2, una vez por octava
	djnz baja_una_octava		;4163
escribe_el_tono:		; Escribe HL en el par de registros de tono del canal, el alto primero y el bajo despues.
	ld a,c			;4165   ; el registro alto
	ld e,h			;4166
	call 00093h		;4167   ; BIOS WRTPSG - Writes data to PSG-register | el byte alto del tono
	ld a,c			;416a   ; el registro bajo
	dec a			;416b
	ld e,l			;416c
	jp 00093h		;416d   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG
L_4170:
	add a,l			;4170
	ld l,a			;4171
	ret nc			;4172
	inc h			;4173
	ret			;4174

; ----------------------------------------------------------------------
; DATOS relleno: un 0xFF tras el `ret` de 0x4174
;   0x4175..0x4176  (1 bytes)
DATA_relleno:
	defb 0ffh	; 4175

; ----------------------------------------------------------------------
; DATOS notas_psg: el periodo de las 12 notas de la octava mas alta (se dobla
;   una vez por octava)
;   0x4176..0x4182  (12 bytes)
DATA_notas_psg:
	defb 06ah,064h,05fh,059h,054h,050h,04bh,047h,043h,03fh,03ch,038h	; 4176  jd_YTPKGC?<8

; ======================================================================
; CODIGO 0x4182..0x42ad  (299 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; -----  La orden de sonido  -----
; ----------------------------------------------------------------------
pide_efecto_di:		; pide_efecto con las interrupciones cerradas y los registros guardados
	di			;4182   ; sin interrupciones
	push hl			;4183
	push de			;4184
	push bc			;4185
	push af			;4186
	call L_4190		;4187   ; pide el sonido A
	pop af			;418a   ; Se recupera todo y se vuelve a abrir
	pop bc			;418b
	pop de			;418c
	pop hl			;418d
	ei			;418e   ; y otra vez abiertas
	ret			;418f
L_4190:
	ld b,002h		;4190   ; dos canales...
	ld hl,0e012h		;4192   ; ...desde el 1 (0xE010 + 2)
	cp 08ah		;4195
	jr c,L_41A0		;4197
	cp 08ch		;4199
	jr c,L_41A4		;419b
	inc b			;419d   ; si no, los tres
	jr L_41A4		;419e
L_41A0:
	dec b			;41a0   ; uno solo...
	ld hl,0e026h		;41a1
L_41A4:
	cp (hl)			;41a4   ; el que suena es de numero mayor?
	jr c,L_41E0		;41a5   ; si: no lo quita
	ld c,a			;41a7   ; el sonido
	and 03fh		;41a8   ; sin los bits 6 y 7
	add a,a			;41aa   ; 2 bytes por canal
	ld de,06316h		;41ab   ; la tabla de los efectos
	add a,e			;41ae
	ld e,a			;41af
	jp nc,L_41B4		;41b0
	inc d			;41b3
L_41B4:
	dec hl			;41b4   ; HL = +0 del canal
	dec hl			;41b5
	ld (hl),001h		;41b6   ; +0: cuenta 1 (empieza ya)
	inc hl			;41b8
	ld (hl),001h		;41b9   ; +1: duracion 1
	inc hl			;41bb
	ld a,c			;41bc
	ld (hl),a			;41bd
	inc hl			;41be
	ld a,(de)			;41bf   ; +3 y +4: la direccion de sus ordenes
	ld (hl),a			;41c0
	inc hl			;41c1
	inc de			;41c2
	ld a,(de)			;41c3
	ld (hl),a			;41c4
	ld a,008h		;41c5   ; Ocho mas: el primer byte del canal siguiente
	add a,l			;41c7
	ld l,a			;41c8
	jp nc,L_41CD		;41c9
	inc h			;41cc
L_41CD:
	inc de			;41cd   ; la entrada siguiente
	djnz L_41B4		;41ce   ; los canales del efecto
	ld a,c			;41d0   ; el sonido
	bit 7,a		;41d1   ; bit 7: musica
	jp z,L_41E0		;41d3   ; si no, ya esta
	and 07fh		;41d6   ; el numero de la musica
	ld (0d2bdh),a		;41d8   ; 0xD2BD
	ld a,001h		;41db   ; 0xD2BC = 1: pedida
	ld (0d2bch),a		;41dd
L_41E0:
	ret			;41e0
empieza_musica:		; A = la musica: copia su cabecera (18 bytes, tabla 0x53C4) a 0xD282 y pone en marcha los canales que marca su primer byte (bit 7 el canal 0xD000 ... bit 0 el 0xD1C0)
	ld c,a			;41e1
	ld hl,0d281h		;41e2   ; 0xD281: la musica
	ld (hl),c			;41e5   ; el sonido que arranca
	ld hl,053c4h		;41e6   ; la tabla de las musicas
	ld a,c			;41e9   ; 2 bytes por musica
	add a,c			;41ea
	ld e,a			;41eb
	ld d,000h		;41ec
	add hl,de			;41ee
	ld e,(hl)			;41ef   ; la direccion de su cabecera
	inc hl			;41f0
	ld d,(hl)			;41f1
	ex de,hl			;41f2   ; HL = la cabecera
	ld de,0d282h		;41f3   ; a 0xD282
	ld bc,00012h		;41f6   ; 18 bytes: los canales, la prioridad y 8 direcciones
	ldir		;41f9
	ld ix,0d284h		;41fb   ; IX = la primera direccion
	ld hl,0d282h		;41ff   ; bit 7: el canal 0xD000
	bit 7,(hl)		;4202   ; bit 7: el canal 1 (0xD000)
	jr z,L_4212		;4204
	inc hl			;4206   ; la prioridad
	ld a,(hl)			;4207
	ld hl,0d001h		;4208   ; el canal
	call pon_canal		;420b   ; lo pone en marcha
	inc ix		;420e   ; la direccion siguiente
	inc ix		;4210
L_4212:
	ld hl,0d282h		;4212   ; bit 6: el canal 0xD040
	bit 6,(hl)		;4215   ; bit 6: el canal 2 (0xD040)
	jr z,L_4225		;4217
	inc hl			;4219
	ld a,(hl)			;421a
	ld hl,0d041h		;421b
	call pon_canal		;421e   ; canal_nuevo: si la prioridad A no es menor que la del canal (HL), el canal toma el sonido: su prioridad, su numero, la partitura de IX y los 60 bytes de arranque de 0x42AD
	inc ix		;4221
	inc ix		;4223
L_4225:
	ld hl,0d282h		;4225   ; bit 5: el canal 0xD080
	bit 5,(hl)		;4228
	jr z,L_4238		;422a
	inc hl			;422c
	ld a,(hl)			;422d
	ld hl,0d081h		;422e
	call pon_canal		;4231   ; canal_nuevo: si la prioridad A no es menor que la del canal (HL), el canal toma el sonido: su prioridad, su numero, la partitura de IX y los 60 bytes de arranque de 0x42AD
	inc ix		;4234
	inc ix		;4236
L_4238:
	ld hl,0d282h		;4238   ; bit 4: el canal 0xD0C0
	bit 4,(hl)		;423b   ; bit 4: el canal 4 (0xD0C0)
	jr z,L_424B		;423d
	inc hl			;423f
	ld a,(hl)			;4240
	ld hl,0d0c1h		;4241
	call pon_canal		;4244   ; canal_nuevo: si la prioridad A no es menor que la del canal (HL), el canal toma el sonido: su prioridad, su numero, la partitura de IX y los 60 bytes de arranque de 0x42AD
	inc ix		;4247
	inc ix		;4249
L_424B:
	ld hl,0d282h		;424b   ; bit 3: el canal 0xD100
	bit 3,(hl)		;424e   ; bit 3: el canal 5 (0xD100)
	jr z,L_425E		;4250
	inc hl			;4252
	ld a,(hl)			;4253
	ld hl,0d101h		;4254
	call pon_canal		;4257   ; canal_nuevo: si la prioridad A no es menor que la del canal (HL), el canal toma el sonido: su prioridad, su numero, la partitura de IX y los 60 bytes de arranque de 0x42AD
	inc ix		;425a
	inc ix		;425c
L_425E:
	ld hl,0d282h		;425e   ; bit 2: el canal 0xD140
	bit 2,(hl)		;4261
	jr z,L_4271		;4263
	inc hl			;4265
	ld a,(hl)			;4266
	ld hl,0d141h		;4267
	call pon_canal		;426a   ; canal_nuevo: si la prioridad A no es menor que la del canal (HL), el canal toma el sonido: su prioridad, su numero, la partitura de IX y los 60 bytes de arranque de 0x42AD
	inc ix		;426d
	inc ix		;426f
L_4271:
	ld hl,0d282h		;4271   ; bit 1: el canal 0xD180
	bit 1,(hl)		;4274
	jr z,L_4284		;4276
	inc hl			;4278
	ld a,(hl)			;4279
	ld hl,0d181h		;427a
	call pon_canal		;427d   ; canal_nuevo: si la prioridad A no es menor que la del canal (HL), el canal toma el sonido: su prioridad, su numero, la partitura de IX y los 60 bytes de arranque de 0x42AD
	inc ix		;4280
	inc ix		;4282
L_4284:
	ld hl,0d282h		;4284   ; bit 0: el canal 0xD1C0
	bit 0,(hl)		;4287
	ret z			;4289
	inc hl			;428a
	ld a,(hl)			;428b
	ld hl,0d1c1h		;428c
pon_canal:		; el canal HL (+1) con la prioridad A: si la que tiene es mayor, nada; si no, la musica, la prioridad, la direccion (IX) y el resto como en 0x42AD
	ld b,(hl)			;428f   ; la prioridad de ahora
	ex de,hl			;4290   ; DE = el canal + 1
	ld (de),a			;4291   ; +1: la prioridad
	dec de			;4292   ; el byte de antes...
	ld hl,0d281h		;4293   ; la musica...
	ld a,(hl)			;4296   ; ...el numero de sonido
	ld (de),a			;4297   ; ...+0
	inc de			;4298   ; el canal + 2
	inc de			;4299
	ld a,(ix+000h)		;429a   ; +2 y +3: la direccion de sus notas
	ld (de),a			;429d
	inc de			;429e
	ld a,(ix+001h)		;429f   ; alto
	ld (de),a			;42a2
	inc de			;42a3
	ld hl,042adh		;42a4   ; el resto del canal...
	ld bc,0003ch		;42a7   ; ...60 bytes
	ldir		;42aa
	ret			;42ac

; ----------------------------------------------------------------------
; DATOS canal_inicial: como empieza un canal: los 60 bytes de +4 a +0x3F
;   0x42ad..0x42e9  (60 bytes)
DATA_canal_inicial:
	defb 001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 42ad  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 42bd  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 42cd  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 42dd  ............

; ======================================================================
; CODIGO 0x42e9..0x4416  (301 bytes)
; ======================================================================


L_42E9:
	ld hl,0d280h		;42e9   ; 0xD280: como va la musica
	bit 1,(hl)		;42ec   ; bit 1: solo un canal
	jp nz,solo_un_canal		;42ee
	ld a,(0d280h)		;42f1   ; en pausa...
	bit 0,a		;42f4   ; bit 0...
	call nz,L_4AAA		;42f6   ; ...0x4AAA
	ld a,001h		;42f9   ; el canal 1...
	ld (0d299h),a		;42fb   ; guarda el bit del canal que se esta tocando
	ld ix,0d000h		;42fe   ; ...0xD000
	call canal_nada		;4302   ; (los tres primeros no hacen nada: 0x4365 es un ret)
	ld a,002h		;4305   ; el canal 2: 0xD040
	ld (0d299h),a		;4307   ; guarda el bit del canal que se esta tocando
	ld ix,0d040h		;430a
	call canal_nada		;430e   ; canal_del_cuadro: si el canal suena, un paso (0x437E)
	ld a,004h		;4311   ; el canal 4: 0xD080
	ld (0d299h),a		;4313   ; guarda el bit del canal que se esta tocando
	ld ix,0d080h		;4316
	call canal_nada		;431a   ; canal_del_cuadro: si el canal suena, un paso (0x437E)
	ld a,008h		;431d   ; el canal 8: 0xD0C0, el primero del SCC
	ld (0d299h),a		;431f   ; guarda el bit del canal que se esta tocando
	ld ix,0d0c0h		;4322
	call canal_musica		;4326   ; un cuadro del canal
	ld a,010h		;4329   ; 0x10: 0xD100
	ld (0d299h),a		;432b   ; guarda el bit del canal que se esta tocando
	ld ix,0d100h		;432e
	call canal_musica		;4332   ; canal_del_cuadro: si el canal suena, un paso (0x437E)
	ld a,020h		;4335   ; 0x20: 0xD140
	ld (0d299h),a		;4337   ; guarda el bit del canal que se esta tocando
	ld ix,0d140h		;433a
	call canal_musica		;433e   ; canal_del_cuadro: si el canal suena, un paso (0x437E)
	ld a,040h		;4341   ; 0x40: 0xD180
	ld (0d299h),a		;4343   ; guarda el bit del canal que se esta tocando
	ld ix,0d180h		;4346
	call canal_musica		;434a   ; canal_del_cuadro: si el canal suena, un paso (0x437E)
	ld a,080h		;434d   ; 0x80: 0xD1C0
	ld (0d299h),a		;434f   ; guarda el bit del canal que se esta tocando
	ld ix,0d1c0h		;4352
	call canal_musica		;4356   ; canal_del_cuadro: si el canal suena, un paso (0x437E)
	call L_4FA3		;4359   ; todo al SCC
	ret			;435c
canal_musica:		; si el canal tiene musica (+0), un cuadro suyo
	ld a,(ix+000h)		;435d   ; lee el sonido del canal (0: callado; 0x4297)
	or a			;4360   ; 0: parado
	call nz,cuadro_canal		;4361
	ret			;4364
canal_nada:		; `ret`: los canales 0xD000, 0xD040 y 0xD080 no suenan en esta imagen
	ret			;4365
solo_un_canal:		; 0xD280 con el bit 1: solo el canal 0xD0C0, el registro de canales del SCC a 0xBF y la salida
	ld a,008h		;4366   ; el canal 8
	ld (0d299h),a		;4368   ; guarda el bit del canal que se esta tocando
	ld ix,0d0c0h		;436b
	call canal_musica		;436f   ; canal_del_cuadro: si el canal suena, un paso (0x437E)
	ld a,0bfh		;4372   ; 0xBF
	ld (0d298h),a		;4374   ; a 0xD298
	call L_4C4E		;4377   ; sin_envolvente_psg: 0xD29C = 0 y el canal sin envolvente
	call L_4FA3		;437a   ; todo al SCC
	ret			;437d
cuadro_canal:		; la cuenta de la nota (+4); al acabar, lee las ordenes desde +2/+3
	dec (ix+004h)		;437e   ; la cuenta
	jp nz,efectos_nota		;4381   ; aun suena: los efectos de la nota
	ld l,(ix+002h)		;4384   ; la posicion
	ld h,(ix+003h)		;4387   ; lee por donde va la partitura (alto)
lee_musica:		; 0xFF fin, 0xD0-0xFE una orden (tablas 0x4B7C y 0x4E46); si no, la nota segun el modo (+9: bit 0 normal, bit 1, bits 2-4)
	ld a,(hl)			;438a   ; el byte de la partitura
	cp 0ffh		;438b   ; 0xFF: fin
	jp z,para_canal		;438d   ; calla_canal: calla el canal IX
	cp 0d0h		;4390   ; 0xD0 en adelante: orden
	jr c,L_439B		;4392
	call orden		;4394
	inc hl			;4397   ; la siguiente
	jp lee_musica		;4398
L_439B:
	bit 0,(ix+009h)		;439b   ; +9 bit 0
	jp nz,nota		;439f   ; bit 0: el PSG con la nota en la cifra alta
	bit 1,(ix+009h)		;43a2   ; +9 bit 1
	jp nz,nota_modo_1		;43a6   ; nota_scc: la nota del SCC segun IX+0D: 0 un silencio, 1 solo el volumen, 2 nota y volumen, 3 nota sola
	ld a,(ix+009h)		;43a9   ; +9 bits 2-4
	and 01ch		;43ac
	jp nz,nota_bateria		;43ae   ; nota_bateria: la bateria: su guion segun la octava (0x44D3) y su primera nota
	ret			;43b1   ; ninguno: no lee
nota:		; nibble bajo: la duracion en unidades (+0x14); nibble alto: la nota (0-11), o 12 en adelante silencio
	ld a,(hl)			;43b2   ; la cifra baja: la duracion
	and 00fh		;43b3
	ld b,a			;43b5
	ld a,(ix+014h)		;43b6   ; la unidad
	jr z,L_43BF		;43b9   ; 0: una
	ld e,a			;43bb   ; duracion x tempo, con el acarreo al byte alto
L_43BC:
	add a,e			;43bc   ; por n
	djnz L_43BC		;43bd
L_43BF:
	ld (ix+004h),a		;43bf   ; +4: la cuenta
	ld a,(hl)			;43c2   ; la cifra alta: la nota
	and 0f0h		;43c3   ; la nota...
	rrca			;43c5
	rrca			;43c6
	rrca			;43c7
	rrca			;43c8
	call avanza_m		;43c9   ; guarda la posicion
	bit 7,(ix+009h)		;43cc   ; +9 bit 7: solo la duracion
	ret nz			;43d0   ; con el bit 7 (una lista) no hay periodo
	cp 00ch		;43d1   ; 12 en adelante: silencio
	jr nc,silencio		;43d3
	ld hl,04416h		;43d5   ; el periodo de la nota (0x4416)
	ld e,a			;43d8   ; la nota en la tabla
	ld d,000h		;43d9
	add hl,de			;43db
	ld l,(hl)			;43dc   ; a HL
	ld h,000h		;43dd   ; HL = el periodo de la octava mas alta
	ld a,(ix+016h)		;43df   ; +0x16: la octava
	or a			;43e2   ; la octava 0: tal cual
	jr z,L_43E9		;43e3   ; 0: la mas alta
	ld b,a			;43e5
L_43E6:
	add hl,hl			;43e6   ; por 2, una vez por octava
	djnz L_43E6		;43e7
L_43E9:
	ld (ix+010h),l		;43e9   ; +0x10 y +0x11: el periodo
	ld (ix+011h),h		;43ec   ; guarda el divisor de la nota (alto)
	ld e,(ix+015h)		;43ef   ; +0x15: el volumen
	ld a,(0d280h)		;43f2   ; 0xD280 bits 0 y 4...
	and 011h		;43f5
	call nz,baja_por_fundido		;43f7   ; ...0x4B0A lo cambia
	ld (ix+012h),e		;43fa   ; +0x12: el volumen de la nota
	ld a,(ix+00dh)		;43fd   ; +0x0D: los bits 0-3 a cero...
	and 0f0h		;4400
	ld (ix+00dh),a		;4402   ; guarda las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
	set 1,(ix+00dh)		;4405   ; ...y el bit 1: nota
	call empieza_nota		;4409   ; la nota empieza
	ret			;440c
silencio:		; +0x0D: los bits 0-3 a cero
	ld a,(ix+00dh)		;440d   ; lee las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
	and 0f0h		;4410
	ld (ix+00dh),a		;4412   ; guarda las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
	ret			;4415

; ----------------------------------------------------------------------
; DATOS notas_scc: el periodo de las 12 notas de la octava mas alta en el SCC
;   (y uno mas)
;   0x4416..0x4423  (13 bytes)
DATA_notas_scc:
	defb 06ah,064h,05eh,059h,054h,04fh,04ah,046h,042h,03fh,03bh,038h,035h	; 4416  jd^YTOJFB?.85

; ======================================================================
; CODIGO 0x4423..0x49ab  (1416 bytes)
; ======================================================================


nota_modo_1:		; +9 bit 1: segun +0x0D bits 0-1 (0 solo la duracion; 1 volumen en el nibble bajo; 2-3 con periodo de 12 bits, o solo el bajo, o volumen y periodo alto, segun +0x0E bits 5-6)
	ld a,(ix+00dh)		;4423   ; el SCC: IX+0D & 3
	and 003h		;4426   ; +0x0D bits 0-1
	jr z,L_448D		;4428   ; 0: solo la duracion
	cp 001h		;442a   ; 1: volumen
	jr z,L_4464		;442c
	ld a,(hl)			;442e   ; el byte de la nota
	bit 6,(ix+00eh)		;442f   ; +0x0E bit 6: el byte es el periodo bajo
	jr nz,L_4450		;4433
	bit 5,(ix+00eh)		;4435   ; +0x0E bit 5: volumen y periodo alto
	jr nz,L_4455		;4439
	and 0f0h		;443b   ; nibble alto: el volumen; bajo: el periodo alto
	ld b,a			;443d
	xor (hl)			;443e   ; ...la baja el periodo alto
	ld d,a			;443f
	inc hl			;4440   ; el periodo bajo
	ld a,(hl)			;4441   ; y el byte siguiente, el bajo
	ld (ix+010h),a		;4442   ; +0x10
	ld (ix+011h),d		;4445   ; +0x11
	ld a,b			;4448   ; el volumen...
	rrca			;4449
	rrca			;444a
	rrca			;444b
	rrca			;444c
	ld b,a			;444d   ; ...a B
	jr L_4468		;444e
L_4450:
	ld (ix+010h),a		;4450   ; +0x10
	jr L_447C		;4453
L_4455:
	and 0f0h		;4455   ; el volumen...
	rrca			;4457
	rrca			;4458
	rrca			;4459
	rrca			;445a
	ld b,a			;445b
	ld a,(hl)			;445c   ; el periodo alto...
	and 00fh		;445d
	ld (ix+011h),a		;445f   ; ...+0x11
	jr L_4468		;4462
L_4464:
	ld a,(hl)			;4464   ; el volumen, nibble bajo
	and 00fh		;4465
	ld b,a			;4467
L_4468:
	ld a,(0d299h)		;4468   ; el canal de turno
	cp 008h		;446b   ; los del PSG (1, 2, 4)...
	jr nc,L_4477		;446d
	bit 2,(ix+00dh)		;446f   ; ...con +0x0D bit 2...
	jr z,L_4477		;4473
	ld b,010h		;4475   ; ...volumen 16 (envolvente)
L_4477:
	inc b			;4477   ; + 2
	inc b			;4478
	ld (ix+012h),b		;4479   ; +0x12: el volumen de la nota
L_447C:
	ld e,(ix+012h)		;447c   ; el volumen
	ld a,(0d280h)		;447f   ; 0xD280 bits 0 y 4...
	and 011h		;4482
	call nz,baja_por_fundido		;4484   ; ...0x4B0A lo cambia
	ld (ix+012h),e		;4487   ; guarda el volumen de la nota
	call empieza_nota		;448a   ; la nota empieza
L_448D:
	bit 7,(ix+009h)		;448d   ; +9 bit 7: solo la duracion
	ret nz			;4491
	call avanza_m		;4492   ; guarda la posicion
	ld a,(ix+013h)		;4495   ; +0x13: la duracion...
	ld (ix+004h),a		;4498   ; ...a la cuenta
	ret			;449b
nota_bateria:		; +9 bits 2-4: la nota elige una secuencia de la tabla de 0x44D3; se lee como musica (+9 bit 1) y se vuelve detras (+0x17/+0x18)
	set 7,(ix+009h)		;449c   ; +9 bit 7: solo la duracion
	call nota		;44a0   ; la duracion y la nota
	ld b,a			;44a3   ; B = la nota
	call tabla_bateria		;44a4   ; HL = la tabla
	ld a,b			;44a7   ; 2 bytes por nota
	add a,a			;44a8
	ld e,a			;44a9
	ld d,000h		;44aa
	add hl,de			;44ac
	ld e,(hl)			;44ad   ; la direccion de su secuencia
	inc hl			;44ae
	ld d,(hl)			;44af
	ex de,hl			;44b0   ; HL = el guion
	ld a,(hl)			;44b1   ; su primer byte
L_44B2:
	set 1,(ix+009h)		;44b2   ; +9 bit 1: se lee como musica
	call lee_musica		;44b6   ; la lee
	res 1,(ix+009h)		;44b9   ; fuera el bit 1...
	res 7,(ix+009h)		;44bd   ; ...y el 7
	ld a,(ix+013h)		;44c1   ; la duracion...
	ld (ix+019h),a		;44c4   ; ...+0x19
	inc hl			;44c7   ; por donde va el guion
	ld (ix+017h),l		;44c8   ; +0x17/+0x18: donde se sigue
	ld (ix+018h),h		;44cb   ; guarda por donde va el guion de bateria (alto)
	set 0,(ix+00eh)		;44ce   ; +0x0E bit 0: dentro de una secuencia
	ret			;44d2
tabla_bateria:		; HL = la tabla de secuencias: por +9 (bit 2, 3 o 4) y +0x29 (0 o 1)
	bit 2,(ix+009h)		;44d3   ; +9 bit 2
	jp nz,L_44E8		;44d7
	bit 3,(ix+009h)		;44da   ; +9 bit 3
	jp nz,tabla_b3		;44de
	bit 4,(ix+009h)		;44e1   ; +9 bit 4
	jp nz,tabla_b4		;44e5
L_44E8:
	ld a,(ix+029h)		;44e8   ; +0x29
	cp 000h		;44eb   ; la octava 0
	jp z,tabla_b2_0		;44ed
	cp 001h		;44f0   ; la 1
	jp z,tabla_b2_1		;44f2
tabla_b2_0:		; 0x542C
	ld hl,0542ch		;44f5
	ret			;44f8
tabla_b2_1:		; 0x5513
	ld hl,05513h		;44f9
	ret			;44fc
tabla_b3:		; +9 bit 3, por +0x29
	ld a,(ix+029h)		;44fd   ; lee la octava, para elegir el guion de bateria
	cp 000h		;4500   ; la octava 0
	jp z,tabla_b3_0		;4502
	cp 001h		;4505   ; la 1
	jp z,tabla_b3_1		;4507
tabla_b3_0:		; 0x55FD
	ld hl,055fdh		;450a
	ret			;450d
tabla_b3_1:		; 0x5616
	ld hl,05616h		;450e
	ret			;4511
tabla_b4:		; +9 bit 4, por +0x29
	ld a,(ix+029h)		;4512   ; lee la octava, para elegir el guion de bateria
	cp 000h		;4515   ; la octava 0
	jp z,tabla_b4_0		;4517
	cp 001h		;451a   ; la 1
	jp z,tabla_b4_1		;451c
tabla_b4_0:		; 0x562F
	ld hl,0562fh		;451f
	ret			;4522
tabla_b4_1:		; 0x562F (la misma)
	ld hl,0562fh		;4523
	ret			;4526
avanza_m:		; guarda HL + 1 como la posicion (+2 y +3)
	inc hl			;4527
	ld (ix+002h),l		;4528   ; guarda por donde va la partitura (bajo)
	ld (ix+003h),h		;452b   ; guarda por donde va la partitura (alto)
	ret			;452e
empieza_nota:		; pone a cero los efectos de la nota (+0x1D, +0x1E, +0x1F, +0x20, +0x31, +0x33 y varios bits de +0x0E, +0x0F, +0x30, +0x3C) y el volumen (+0x0C)
	call periodo_actual		;452f   ; la forma de onda
	res 4,(ix+00eh)		;4532   ; +0x0E bit 4 fuera
	bit 4,(ix+03ch)		;4536   ; +0x3C bit 4...
	jp z,L_4541		;453a
	set 6,(ix+03ch)		;453d   ; ...pasa a bit 6
L_4541:
	res 5,(ix+03ch)		;4541   ; +0x3C bit 5 fuera
	ld a,(ix+00fh)		;4545   ; +0x0F: fuera los bits 3 y 5
	and 0d7h		;4548
	ld (ix+00fh),a		;454a   ; guarda las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	xor a			;454d   ; A = 0
	ld (ix+01dh),a		;454e   ; +0x1D
	ld (ix+01eh),a		;4551   ; +0x1E
	ld (ix+031h),a		;4554   ; +0x31
	ld (ix+033h),a		;4557   ; +0x33
	res 6,(ix+030h)		;455a   ; +0x30 bit 6
	res 7,(ix+030h)		;455e   ; +0x30 bit 7
	res 7,(ix+00dh)		;4562   ; +0x0D bit 7
	res 5,(ix+030h)		;4566   ; +0x30 bit 5
	res 3,(ix+030h)		;456a   ; +0x30 bit 3
	ld (ix+01fh),a		;456e   ; +0x1F
	ld (ix+020h),a		;4571   ; +0x20
	set 2,(ix+00fh)		;4574   ; +0x0F bit 2
	ld a,(ix+012h)		;4578   ; el volumen de la nota
	bit 7,(ix+00eh)		;457b   ; +0x0E bit 7: menos +0x15
	jr z,L_4588		;457f
	ld e,(ix+015h)		;4581
	sub e			;4584
	call m,cero		;4585   ; si sale negativo, 0
L_4588:
	ld (ix+00ch),a		;4588   ; +0x0C: el volumen
	set 1,(ix+030h)		;458b   ; +0x30 bit 1
	ld a,(0d299h)		;458f   ; el canal de turno
	cp 008h		;4592   ; los del PSG...
	jr nc,L_459B		;4594
	bit 2,(ix+00dh)		;4596   ; ...con envolvente: ya esta
	ret nz			;459a   ; ...no
L_459B:
	bit 0,(ix+030h)		;459b   ; +0x30 bit 0
	jr z,L_45AE		;459f
	res 2,(ix+030h)		;45a1   ; fuera +0x30 bits 2 y 1...
	res 1,(ix+030h)		;45a5   ; pone a cero el bit 1 de las marcas IX+30 (la envolvente: ataque, bajada, segunda envolvente)
	res 2,(ix+00fh)		;45a9   ; ...y +0x0F bit 2
	ret			;45ad
L_45AE:
	bit 1,(ix+00fh)		;45ae   ; +0x0F bit 1
	ret z			;45b2
	ld a,(ix+025h)		;45b3   ; +0x25...
	ld (ix+00ch),a		;45b6   ; ...al volumen
	res 2,(ix+00fh)		;45b9   ; +0x0F bit 2 fuera
	ret			;45bd
cero:		; A = 0
	xor a			;45be
	ret			;45bf
efectos_nota:		; mientras suena la nota, cada cuadro: dentro de una secuencia, su paso; si no, segun los bits: +0x3C bit 4 deslizamiento, +0x0E bit 2 vibrato, +0x0F bit 0 y bit 6 el volumen, +0x0D bit 6 0x494D
	bit 0,(ix+00eh)		;45c0   ; +0x0E bit 0: secuencia
	jp nz,paso_secuencia		;45c4   ; golpe_de_bateria: la bateria: al acabar la cuenta del golpe, el siguiente del guion
	bit 4,(ix+03ch)		;45c7   ; +0x3C bit 4
	call nz,deslizamiento		;45cb   ; deslizamiento
	bit 2,(ix+00eh)		;45ce   ; +0x0E bit 2
	call nz,vibrato		;45d2   ; vibrato
	bit 0,(ix+00fh)		;45d5   ; +0x0F bit 0
	call nz,envolvente		;45d9   ; volumen (envolvente)
	bit 6,(ix+00fh)		;45dc   ; +0x0F bit 6
	call nz,envolvente_2		;45e0   ; volumen (la otra envolvente)
	bit 6,(ix+00dh)		;45e3   ; +0x0D bit 6
	call nz,cambia_onda		;45e7
	ret			;45ea
paso_secuencia:		; la cuenta de la secuencia (+0x19); al acabar, la nota siguiente de la secuencia (+0x17/+0x18); con 0xFF, fin
	dec (ix+019h)		;45eb   ; la cuenta
	ret nz			;45ee   ; aun no
	ld l,(ix+017h)		;45ef   ; la posicion en la secuencia
	ld h,(ix+018h)		;45f2   ; lee por donde va el guion de bateria (alto)
	ld a,(hl)			;45f5   ; el byte
	cp 0ffh		;45f6   ; 0xFF: fin
	jr z,fin_secuencia		;45f8
	set 7,(ix+009h)		;45fa   ; +9 bit 7: solo la duracion
	call L_44B2		;45fe   ; la nota siguiente
	ret			;4601
fin_secuencia:		; fuera de la secuencia: volumen 0 y +0x0D bits 0-3 a cero
	res 0,(ix+00eh)		;4602   ; +0x0E bit 0 fuera
	xor a			;4606   ; volumen y modo a 0
	ld (ix+00ch),a		;4607   ; volumen 0
	ld a,(ix+00dh)		;460a   ; +0x0D bits 0-3...
	and 0f0h		;460d
	ld (ix+00dh),a		;460f   ; ...a cero
	ret			;4612
periodo_actual:		; +0x0A/+0x0B = el periodo (+0x10/+0x11), mas +0x26 si +0x0E bit 1
	ld e,(ix+010h)		;4613   ; el periodo
	ld d,(ix+011h)		;4616   ; lee el divisor de la nota (alto)
	bit 1,(ix+00eh)		;4619   ; +0x0E bit 1: desplazado
	jr z,L_4627		;461d
	ld a,(ix+026h)		;461f   ; + 0x26
	add a,e			;4622
	ld e,a			;4623
	jr nc,L_4627		;4624
	inc d			;4626
L_4627:
	ld (ix+00ah),e		;4627   ; al de ahora
	ld (ix+00bh),d		;462a   ; guarda el periodo (alto)
	ret			;462d
vibrato:		; +0x1E cuenta cuadros: la primera vez espera +0x1A (si +0x0E bit 3), luego cada +0x1B cuadros suma y resta por turnos +0x1C al periodo de ahora
	inc (ix+01eh)		;462e   ; un cuadro mas
	ld a,(ix+01eh)		;4631   ; lee la cuenta del vibrato
	ld b,(ix+00eh)		;4634   ; +0x0E
	bit 4,b		;4637   ; bit 4: ya paso la espera
	jr nz,L_464D		;4639
	bit 3,b		;463b   ; bit 3: con espera
	jr z,L_464D		;463d
	cp (ix+01ah)		;463f   ; la espera
	ret nz			;4642
	ld (ix+01eh),000h		;4643   ; a cero
	set 4,(ix+00eh)		;4647   ; espera pasada
	jr L_4651		;464b
L_464D:
	cp (ix+01bh)		;464d   ; cada +0x1B cuadros
	ret nz			;4650
L_4651:
	ld e,(ix+00ah)		;4651   ; el periodo de ahora
	ld d,(ix+00bh)		;4654   ; lee el periodo (alto)
	ld b,(ix+01ch)		;4657   ; cuanto
	ld a,(ix+01dh)		;465a   ; +0x1D: arriba o abajo, por turnos
	cpl			;465d   ; el vibrato va y viene
	ld (ix+01dh),a		;465e   ; guarda hacia donde va el vibrato
	and a			;4661
	ld a,e			;4662   ; sube o baja el periodo
	jr nz,L_466C		;4663
	add a,b			;4665   ; suma
	ld e,a			;4666
	jr nc,L_4671		;4667
	inc d			;4669
	jr L_4671		;466a
L_466C:
	sub b			;466c   ; resta
	ld e,a			;466d
	jr nc,L_4671		;466e
	dec d			;4670
L_4671:
	ld (ix+00ah),e		;4671   ; guardado
	ld (ix+00bh),d		;4674   ; guarda el periodo (alto)
	ld (ix+01eh),000h		;4677   ; la cuenta a cero
	ret			;467b
envolvente:		; el volumen de ahora (+0x0C) por la envolvente; los canales del PSG con envolvente del PSG no
	ld a,(0d299h)		;467c   ; el canal de turno
	cp 008h		;467f   ; los del PSG...
	jr nc,L_4688		;4681
	bit 2,(ix+00dh)		;4683   ; ...con envolvente
	ret nz			;4687   ; los del PSG, si no llevan envolvente
L_4688:
	call paso_envolvente		;4688   ; la envolvente
	ld (ix+00ch),e		;468b   ; el volumen nuevo
	ret			;468e
paso_envolvente:		; E = el volumen; +0x1F cuenta los cuadros de la fase; las fases por +0x0F (bits 2, 3, 4, 5) y +0x30 (bits 1, 2)
	ld e,(ix+00ch)		;468f   ; el volumen de ahora
	inc (ix+01fh)		;4692   ; un cuadro mas
	ld b,(ix+01fh)		;4695   ; B = los de la fase
	ld a,(ix+024h)		;4698   ; +0x24: cuando se suelta
	cp (ix+004h)		;469b   ; comparado con lo que queda de nota
	call nc,a_suelta		;469e   ; a la fase final
	bit 5,(ix+00fh)		;46a1   ; +0x0F bit 5: fase final
	jp nz,suelta		;46a5
	bit 3,(ix+00fh)		;46a8   ; +0x0F bit 3
	jr nz,sostiene		;46ac
	bit 2,(ix+00fh)		;46ae   ; +0x0F bit 2
	jr nz,baja		;46b2
	bit 1,(ix+030h)		;46b4   ; +0x30 bit 1: subida
	jr nz,sube		;46b8
	bit 2,(ix+030h)		;46ba   ; +0x30 bit 2
	jr nz,sube_a		;46be
	ld a,(ix+035h)		;46c0   ; baja +0x35...
	ld d,a			;46c3
	ld a,e			;46c4   ; ...del volumen
	sub d			;46c5
	jp c,L_46CF		;46c6   ; no por debajo de +0x34
	cp (ix+034h)		;46c9
	jp nc,L_46D2		;46cc
L_46CF:
	ld a,(ix+034h)		;46cf   ; el minimo
L_46D2:
	ld e,a			;46d2   ; E = el volumen
	ld a,b			;46d3   ; a los +0x25 cuadros...
	cp (ix+025h)		;46d4
	ret nz			;46d7
	set 2,(ix+030h)		;46d8   ; ...+0x30 bit 2
	ret			;46dc
sube_a:		; sube de uno en uno hasta +0x12 - +0x36; luego +0x0F bit 2
	ld a,(ix+012h)		;46dd   ; el volumen de la nota
	sub (ix+036h)		;46e0   ; menos +0x36
	ld c,a			;46e3
	ld a,e			;46e4   ; uno mas
	inc a			;46e5   ; sube uno
	ld e,a			;46e6
	cp c			;46e7   ; llego?
	ret c			;46e8   ; aun no ha llegado
	set 2,(ix+00fh)		;46e9   ; si: la fase siguiente
	ld (ix+01fh),000h		;46ed   ; la cuenta a cero
	ld e,c			;46f1   ; el tope
	ret			;46f2
sube:		; sube de uno en uno hasta +0x12; luego +0x0F bit 2
	ld a,e			;46f3   ; el ataque: sube 1...
	inc a			;46f4   ; uno mas
	ld e,a			;46f5
	cp (ix+012h)		;46f6   ; llego?
	ret c			;46f9
	set 2,(ix+00fh)		;46fa   ; si: la fase siguiente
	ld e,(ix+012h)		;46fe   ; el tope
	ld (ix+01fh),000h		;4701   ; la cuenta a cero
	ret			;4705
baja:		; baja de uno en uno sin pasar de +0x34; a los +0x21 cuadros, +0x0F bit 3
	ld a,e			;4706   ; baja 1...
	dec a			;4707   ; uno menos
	jp m,L_4714		;4708   ; por debajo de 0...
	cp (ix+034h)		;470b   ; ...o de +0x34...
	jp c,L_4714		;470e
	ld e,a			;4711   ; bien
	jr L_4718		;4712
L_4714:
	ld a,(ix+034h)		;4714   ; ...el minimo
	ld e,a			;4717
L_4718:
	ld a,b			;4718   ; los cuadros de la fase
	cp (ix+021h)		;4719   ; +0x21
	ret c			;471c
	ld (ix+01fh),000h		;471d   ; la cuenta a cero
	set 3,(ix+00fh)		;4721   ; la fase siguiente
	ret			;4725
sostiene:		; cada +0x22 cuadros uno menos (sin pasar de +0x34), +0x23 veces; luego +0x0F bit 5
	bit 4,(ix+00fh)		;4726   ; +0x0F bit 4: otra forma
	jp nz,sostiene_2		;472a
	ld a,b			;472d   ; cada +0x22 cuadros
	cp (ix+022h)		;472e
	ret nz			;4731
	ld a,e			;4732   ; ...baja 1
	dec a			;4733   ; uno menos
	jp m,L_4750		;4734
	cp (ix+034h)		;4737
	jr c,L_4750		;473a
	ld e,a			;473c   ; E = el volumen
	inc (ix+020h)		;473d   ; una vez mas
	ld a,(ix+020h)		;4740   ; lee la segunda cuenta de la envolvente
	cp (ix+023h)		;4743   ; +0x23 veces
	ld (ix+01fh),000h		;4746   ; la cuenta a cero
	ret nz			;474a
	set 5,(ix+00fh)		;474b   ; a la fase final
	ret			;474f
L_4750:
	ld a,(ix+034h)		;4750   ; el minimo
	ld e,a			;4753
	ret			;4754
sostiene_2:		; baja +0x22 cada cuadro (sin pasar de +0x34); a los +0x23 cuadros, la fase final
	ld a,(ix+022h)		;4755   ; de golpe: el volumen menos IX+22, sin pasar de IX+34; a los IX+23 cuadros, la caida final
	ld d,a			;4758   ; D = lo que baja
	ld a,e			;4759   ; menos +0x22
	sub d			;475a   ; el volumen menos D, sin pasar del minimo
	jp c,L_4764		;475b
	cp (ix+034h)		;475e
	jp nc,L_4767		;4761
L_4764:
	ld a,(ix+034h)		;4764   ; el minimo
L_4767:
	ld e,a			;4767   ; E = el volumen
	ld a,b			;4768   ; a los +0x23 cuadros...
	cp (ix+023h)		;4769
	ret nz			;476c
	set 5,(ix+00fh)		;476d   ; ...la fase final
	ret			;4771
suelta:		; fase final: cuando lo que queda de nota es +0x24 o menos, baja de uno en uno (sin pasar de +0x34)
	ld a,(ix+024h)		;4772   ; la caida: cuando la nota llega a IX+24...
	cp (ix+004h)		;4775   ; lo que queda de nota
	jr nc,L_477B		;4778   ; aun no
	ret			;477a
L_477B:
	ld a,e			;477b   ; baja uno, sin pasar del minimo
	dec a			;477c   ; uno menos
	jp m,L_4787		;477d
	cp (ix+034h)		;4780   ; sin pasar de +0x34
	jr c,L_4787		;4783
	jr L_478A		;4785
L_4787:
	ld a,(ix+034h)		;4787   ; el minimo
L_478A:
	ld e,a			;478a
	ret			;478b
a_suelta:		; +0x0F bit 5: la fase final
	set 5,(ix+00fh)		;478c   ; pone a uno el bit 5 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ret			;4790
deslizamiento:		; +0x3C bit 6: el periodo va hacia el de la nota en +0x3A pasos de +0x39 (bit 7 hacia abajo, bit 5 ya empezado)
	bit 6,(ix+03ch)		;4791   ; +0x3C bit 6: en marcha
	ret z			;4795
	bit 7,(ix+03ch)		;4796   ; bit 7: hacia abajo
	jp nz,desliza_abajo		;479a
	bit 5,(ix+03ch)		;479d   ; bit 5: ya empezado
	jp nz,L_47BD		;47a1
	ld l,(ix+010h)		;47a4   ; el periodo de la nota
	ld h,(ix+011h)		;47a7   ; lee el divisor de la nota (alto)
	ld b,(ix+03ah)		;47aa   ; +0x3A pasos
L_47AD:
	ld d,000h		;47ad   ; el periodo mas el paso, B veces
	ld e,(ix+039h)		;47af   ; de +0x39
	add hl,de			;47b2   ; suma...
	jp nc,L_47B8		;47b3   ; si da la vuelta, se deshace
	sbc hl,de		;47b6   ; ...no
L_47B8:
	djnz L_47AD		;47b8   ; los pasos
	jp desliza_empieza		;47ba
L_47BD:
	ld a,(ix+00ah)		;47bd   ; el de ahora...
	ld d,(ix+00bh)		;47c0   ; lee el periodo (alto)
	sbc a,(ix+039h)		;47c3   ; ...menos el paso
	ld e,a			;47c6   ; el periodo menos el paso
	jp nc,L_47D4		;47c7   ; sin pasar de 0...
	ld a,d			;47ca   ; sin bajar de 1
	or a			;47cb
	jr nz,L_47D3		;47cc
	ld de,00001h		;47ce   ; ...1
	jr L_47D4		;47d1
L_47D3:
	dec d			;47d3
L_47D4:
	ld (ix+00ah),e		;47d4   ; guardado
	ld (ix+00bh),d		;47d7   ; guarda el periodo (alto)
	dec (ix+03ah)		;47da   ; un paso menos
	ld a,(ix+03ah)		;47dd   ; lee la cuenta del deslizamiento
	or a			;47e0
	ret nz			;47e1   ; aun quedan
	jp desliza_fin		;47e2   ; acabado
desliza_abajo:		; como deslizamiento, al reves
	bit 5,(ix+03ch)		;47e5   ; bit 7: al reves, desde el divisor - IX+39 x IX+3A y subiendo IX+39 cada cuadro
	jp nz,desliza_paso		;47e9
	ld l,(ix+010h)		;47ec   ; el periodo de la nota
	ld h,(ix+011h)		;47ef   ; lee el divisor de la nota (alto)
	ld b,(ix+03ah)		;47f2   ; +0x3A pasos
L_47F5:
	ld d,000h		;47f5   ; el periodo menos el paso, B veces
	ld e,(ix+039h)		;47f7
	sbc hl,de		;47fa   ; resta...
	jp nc,L_4800		;47fc   ; ...sin pasar de 0
	add hl,de			;47ff
L_4800:
	djnz L_47F5		;4800   ; los pasos
desliza_empieza:		; el periodo de salida; +0x3C bit 5
	ld (ix+00ah),l		;4802   ; el de ahora
	ld (ix+00bh),h		;4805   ; guarda el periodo (alto)
	set 5,(ix+03ch)		;4808   ; empezado
	ret			;480c
desliza_paso:		; un paso hacia arriba
	ld l,(ix+00ah)		;480d   ; el de ahora
	ld h,(ix+00bh)		;4810   ; lee el periodo (alto)
	ld d,000h		;4813
	ld e,(ix+039h)		;4815   ; + el paso
	add hl,de			;4818
	ld (ix+00ah),l		;4819   ; guardado
	ld (ix+00bh),h		;481c   ; guarda el periodo (alto)
	dec (ix+03ah)		;481f   ; un paso menos
	ld a,(ix+03ah)		;4822   ; lee la cuenta del deslizamiento
	or a			;4825
	ret nz			;4826   ; aun quedan
desliza_fin:		; fuera +0x3C bit 6, el periodo de la nota y los pasos otra vez de +0x3B
	res 6,(ix+03ch)		;4827   ; parado
	ld e,(ix+010h)		;482b   ; el periodo de la nota...
	ld d,(ix+011h)		;482e   ; lee el divisor de la nota (alto)
	ld (ix+00ah),e		;4831   ; ...el de ahora
	ld (ix+00bh),d		;4834   ; guarda el periodo (alto)
	ld a,(ix+03bh)		;4837   ; +0x3B...
	ld (ix+03ah),a		;483a   ; ...los pasos
	ret			;483d
envolvente_2:		; como envolvente, con paso_envolvente_2
	ld a,(0d299h)		;483e   ; el canal de turno
	cp 008h		;4841   ; los del PSG...
	jr nc,L_484A		;4843
	bit 2,(ix+00dh)		;4845   ; ...con envolvente
	ret nz			;4849
L_484A:
	call paso_envolvente_2		;484a   ; sube (0x46F3) y baja (0x4706) como la primera; despues, con decimales
	ld (ix+00ch),e		;484d   ; el volumen nuevo
	ret			;4850
paso_envolvente_2:		; +0x0F bit 3 sostiene; bit 2 baja; si no, sube
	ld e,(ix+00ch)		;4851   ; el volumen de ahora
	inc (ix+01fh)		;4854   ; un cuadro mas
	ld b,(ix+01fh)		;4857   ; lee la cuenta de la envolvente
	bit 3,(ix+00fh)		;485a   ; +0x0F bit 3
	jr nz,L_486A		;485e
	bit 2,(ix+00fh)		;4860   ; +0x0F bit 2
	jp nz,baja		;4864
	jp sube		;4867   ; si no, sube
L_486A:
	bit 3,(ix+030h)		;486a   ; +0x30 bit 3: acabada
	ret nz			;486e
	bit 5,(ix+00fh)		;486f   ; +0x0F bit 5: sube
	jp nz,sube_fino		;4873
baja_fino:		; baja con fraccion (+0x37, 4 bits de fraccion) +0x23 cada cuadro, desde el volumen menos +0x38, sin pasar de +0x34; a los +0x22 cuadros sube
	ld a,(ix+023h)		;4876   ; el paso
	ld d,a			;4879   ; D = el sosten
	bit 5,(ix+030h)		;487a   ; +0x30 bit 5: ya empezado
	ld a,(ix+037h)		;487e   ; la fraccion de ahora
	jr nz,L_489D		;4881
	set 5,(ix+030h)		;4883   ; empieza
	ld a,e			;4887   ; el volumen menos +0x38...
	sub (ix+038h)		;4888   ; el volumen menos ix+0x38, sin pasar del minimo
	jr c,L_4892		;488b   ; ...sin pasar de +0x34...
	cp (ix+034h)		;488d
	jr nc,L_4895		;4890
L_4892:
	ld a,(ix+034h)		;4892   ; ...el minimo
L_4895:
	ld (ix+020h),a		;4895   ; +0x20: hasta donde sube luego
	ld a,e			;4898   ; el volumen con su fraccion (x 16)
	rlca			;4899
	rlca			;489a
	rlca			;489b
	rlca			;489c
L_489D:
	sub d			;489d   ; menos el paso
	jp c,bajada_minimo		;489e   ; por debajo de 0
	ld (ix+037h),a		;48a1   ; la fraccion nueva
	rrca			;48a4   ; el volumen entero
	rrca			;48a5
	rrca			;48a6
	rrca			;48a7
	and 00fh		;48a8   ; la parte entera, contra el minimo
	cp (ix+034h)		;48aa   ; por debajo de +0x34
	jp c,bajada_minimo		;48ad
	ld a,(ix+037h)		;48b0   ; redondea...
	bit 3,a		;48b3
	jr z,L_48B9		;48b5
	add a,010h		;48b7   ; ...media unidad arriba
L_48B9:
	rrca			;48b9
	rrca			;48ba
	rrca			;48bb
	rrca			;48bc
	and 00fh		;48bd   ; E = el volumen
	ld e,a			;48bf   ; el volumen
	cp (ix+034h)		;48c0   ; llego al minimo
	jr nz,fin_bajada		;48c3
en_minimo:		; +0x30 bit 4
	set 4,(ix+030h)		;48c5   ; pone a uno el bit 4 de las marcas IX+30 (la envolvente: ataque, bajada, segunda envolvente)
fin_bajada:		; a los +0x22 cuadros: a subir (+0x0F bit 5), cuenta a cero
	ld a,b			;48c9   ; los cuadros
	cp (ix+022h)		;48ca
	ret nz			;48cd
	set 5,(ix+00fh)		;48ce   ; a subir
	res 5,(ix+030h)		;48d2   ; de nuevas
	ld (ix+01fh),000h		;48d6   ; la cuenta a cero
	ret			;48da
bajada_minimo:		; el minimo, con su fraccion
	ld a,(ix+034h)		;48db   ; el minimo...
	rlca			;48de   ; el minimo con fraccion
	rlca			;48df
	rlca			;48e0
	rlca			;48e1
	ld (ix+037h),a		;48e2   ; ...x 16
	ld a,(ix+034h)		;48e5
	ld e,a			;48e8
	jr en_minimo		;48e9
sube_fino:		; sube con fraccion +0x24 cada cuadro hasta +0x20 (si +0x30 bit 4) o 15; a los +0x22 cuadros, a bajar
	ld a,(ix+024h)		;48eb   ; el paso
	ld d,a			;48ee   ; D = el paso del final
	bit 5,(ix+030h)		;48ef   ; ya empezado
	ld a,(ix+037h)		;48f3   ; la fraccion de ahora
	jr nz,L_490C		;48f6
	set 5,(ix+030h)		;48f8   ; empieza
	ld a,e			;48fc   ; el volumen
	bit 4,(ix+030h)		;48fd   ; +0x30 bit 4: con tope +0x20
	jr z,L_4908		;4901
	cp (ix+020h)		;4903   ; ya esta arriba
	jr nc,arriba		;4906
L_4908:
	rlca			;4908   ; x 16
	rlca			;4909
	rlca			;490a
	rlca			;490b
L_490C:
	add a,d			;490c   ; mas el paso
	ld (ix+037h),a		;490d   ; la fraccion nueva
	jp c,tope_15		;4910   ; se pasa de 15
	bit 3,a		;4913   ; redondea
	jr z,L_491B		;4915
	add a,010h		;4917
	jr c,tope_15		;4919
L_491B:
	rrca			;491b   ; el volumen entero
	rrca			;491c
	rrca			;491d
	rrca			;491e
	and 00fh		;491f
pon_subida:		; E = el volumen; con tope +0x20 o a los +0x22 cuadros, a bajar
	ld e,a			;4921   ; E = el volumen
	bit 4,(ix+030h)		;4922   ; con tope?
	jr z,L_492D		;4926
	cp (ix+020h)		;4928   ; llego al tope
	jr nc,a_bajar		;492b
L_492D:
	ld a,b			;492d   ; los cuadros
	cp (ix+022h)		;492e
	ret nz			;4931
a_bajar:		; +0x0F bit 5 y +0x30 bit 5 fuera, la cuenta a cero
	res 5,(ix+00fh)		;4932   ; pone a cero el bit 5 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	res 5,(ix+030h)		;4936   ; pone a cero el bit 5 de las marcas IX+30 (la envolvente: ataque, bajada, segunda envolvente)
	ld (ix+01fh),000h		;493a   ; la cuenta de la envolvente = 0x00
	ret			;493e
tope_15:		; volumen 15
	ld (ix+037h),0f0h		;493f   ; el volumen con decimales de la segunda envolvente = 0xF0
	ld a,00fh		;4943
	jr pon_subida		;4945
arriba:		; +0x30 bit 3: acabada
	set 3,(ix+030h)		;4947   ; pone a uno el bit 3 de las marcas IX+30 (la envolvente: ataque, bajada, segunda envolvente)
	jr a_bajar		;494b
cambia_onda:		; +0x0D bit 6: cambia la forma de onda (+0x27/+0x28) segun +0x0D bits 4-5, con la cuenta +0x31 (paso +0x32 en +0x33)
	bit 7,(ix+030h)		;494d   ; +0x30 bit 7: acabado
	ret nz			;4951
	bit 7,(ix+00dh)		;4952   ; +0x0D bit 7: ya empezado
	jr nz,L_4964		;4956
	ld (ix+033h),010h		;4958   ; empieza: +0x33 = 0x10
	res 6,(ix+030h)		;495c   ; +0x30 bit 6 fuera
	set 7,(ix+00dh)		;4960   ; empezado
L_4964:
	ld a,(ix+00dh)		;4964   ; +0x0D bits 4-5: la forma
	and 030h		;4967   ; los bits 4 y 5 de ix+0x0D
	jr z,$+82		;4969   ; 0: tabla 0x49F0 hasta la 14
	cp 010h		;496b
	jr z,$+90		;496d   ; 0x10: tabla 0x49F0 hasta la 8
	cp 020h		;496f
	jr z,$+81		;4971   ; 0x20: tabla 0x4A0F hasta la 8
	ld e,(ix+032h)		;4973   ; 0x30: el paso
	ld a,(ix+033h)		;4976   ; la fraccion
	add a,e			;4979   ; mas el paso
	jr nc,L_4980		;497a
	set 6,(ix+030h)		;497c   ; se paso: +0x30 bit 6
L_4980:
	ld (ix+033h),a		;4980   ; guardada
	and 0f0h		;4983   ; la parte entera...
	rrca			;4985
	rrca			;4986
	rrca			;4987
	rrca			;4988
	bit 6,(ix+030h)		;4989   ; se paso?
	jr z,pon_cuenta_onda		;498d
	bit 4,(ix+031h)		;498f   ; +0x31 bit 4
	jr z,L_499D		;4993
	res 6,(ix+030h)		;4995   ; sin pasarse
	and 00fh		;4999
	jr pon_cuenta_onda		;499b
L_499D:
	add a,010h		;499d   ; 16 mas
pon_cuenta_onda:		; +0x31 = A, sin pasar de 0x1F
	ld (ix+031h),a		;499f   ; guarda por donde va la onda que cambia (0-0x1F)
	cp 020h		;49a2   ; menos de 0x20: vale
	ret c			;49a4
	and 01fh		;49a5   ; si no, los 5 bits
	ld (ix+031h),a		;49a7   ; guarda por donde va la onda que cambia (0-0x1F)
	ret			;49aa

; ----------------------------------------------------------------------
; DATOS suelto: `ld a,(ix+0x31) / cp 8` (el mismo trozo que en el Vol. 2): ni
;   el trazado ni la ejecucion pasan por aqui
;   0x49ab..0x49b0  (5 bytes)
DATA_suelto:
	defb 0ddh,07eh,031h,0feh,008h	; 49ab

; ======================================================================
; CODIGO 0x49b0..0x49f0  (64 bytes)
; ======================================================================


onda_de_tabla:		; DE = 0x49F0; con la cuenta en la ultima, a cero
	ld de,049f0h		;49b0
	jr nz,lee_onda		;49b3   ; no es la ultima
	xor a			;49b5   ; vuelta a la 0
	ld (ix+031h),a		;49b6
	jr lee_onda		;49b9
onda_14:		; +0x0D bits 4-5 = 0: tabla 0x49F0, 14 pasos
	ld a,(ix+031h)		;49bb   ; la cuenta
	cp 00eh		;49be   ; la 14?
	jr onda_de_tabla		;49c0
onda_b07:		; tabla 0x4A0F, 8 pasos
	ld de,04a0fh		;49c2
	jr onda_8		;49c5
onda_ae8:		; tabla 0x49F0, 8 pasos
	ld de,049f0h		;49c7
onda_8:		; la cuenta; en la 8, acabado
	ld a,(ix+031h)		;49ca
	cp 008h		;49cd   ; la 8: acabado
	jr z,onda_acabada		;49cf
lee_onda:		; la cuenta elige un numero de la tabla, y ese numero una direccion de forma de onda (0x49F0 + 2n) a +0x27/+0x28
	add a,e			;49d1   ; tabla + la cuenta
	ld e,a			;49d2
	jr nc,L_49D6		;49d3
	inc d			;49d5
L_49D6:
	ld a,(de)			;49d6   ; el numero...
	add a,a			;49d7   ; ...x 2
	add a,e			;49d8
	ld e,a			;49d9
	jr nc,L_49DD		;49da
	inc d			;49dc
L_49DD:
	ld a,(de)			;49dd   ; la direccion de la forma de onda
	ld (ix+027h),a		;49de   ; +0x27
	inc de			;49e1
	ld a,(de)			;49e2
	ld (ix+028h),a		;49e3   ; +0x28
	ld (ix+030h),000h		;49e6   ; +0x30 a cero
	ret			;49ea
onda_acabada:		; +0x30 bit 7
	set 7,(ix+030h)		;49eb
	ret			;49ef

; ----------------------------------------------------------------------
; DATOS tablas_onda: las tablas de cambio de forma de onda (0x49F0, 0x4A0F) y
;   sus direcciones
;   0x49f0..0x4aaa  (186 bytes)
DATA_tablas_onda:
	defb 000h,000h,000h,000h,000h,000h,001h,001h,001h,001h,001h,001h,001h,002h,002h,002h	; 49f0  ................
	defb 002h,002h,002h,003h,003h,003h,003h,003h,003h,003h,003h,004h,004h,004h,004h,000h	; 4a00  ................
	defb 001h,001h,002h,002h,003h,003h,004h,004h,005h,005h,006h,006h,007h,007h,008h,008h	; 4a10  ................
	defb 009h,009h,00ah,00ah,00bh,00bh,00ch,00ch,00dh,00dh,00eh,00eh,00fh,00fh,001h,003h	; 4a20  ................
	defb 004h,006h,007h,009h,00ah,00ch,00dh,00fh,010h,012h,013h,015h,016h,018h,019h,01bh	; 4a30  ................
	defb 01ch,01eh,01fh,001h,002h,004h,005h,007h,008h,00ah,00bh,00dh,00eh,002h,004h,006h	; 4a40  ................
	defb 008h,00ah,00ch,00eh,010h,012h,014h,016h,018h,01ah,01ch,000h,002h,004h,006h,008h	; 4a50  ................
	defb 00ah,00ch,00eh,010h,012h,014h,016h,018h,01ah,01ch,01eh,000h,002h,005h,007h,00ah	; 4a60  ................
	defb 00ch,00fh,011h,014h,016h,019h,01bh,01eh,000h,002h,005h,007h,00ah,00ch,00fh,011h	; 4a70  ................
	defb 014h,016h,019h,01bh,01eh,000h,002h,005h,007h,00ah,00ch,003h,006h,009h,00ch,00fh	; 4a80  ................
	defb 012h,015h,018h,01bh,01eh,001h,004h,007h,00ah,00dh,010h,013h,016h,019h,01ch,01fh	; 4a90  ................
	defb 002h,005h,008h,00bh,00eh,011h,014h,017h,01ah,01dh	; 4aa0  ..........

; ======================================================================
; CODIGO 0x4aaa..0x4b7c  (210 bytes)
; ======================================================================


L_4AAA:
	ld de,0d294h		;4aaa   ; 0xD294: cada cuantos cuadros
	ld a,(de)			;4aad   ; B = cuadros por paso
	ld b,a			;4aae
	inc de			;4aaf
	ld a,(de)			;4ab0
	ld c,a			;4ab1   ; C = pasos
	ld hl,0d296h		;4ab2   ; la cuenta de cuadros
	inc (hl)			;4ab5   ; uno mas
	ld a,(hl)			;4ab6
	cp b			;4ab7   ; aun no
	ret nz			;4ab8   ; aun no
	ld (hl),000h		;4ab9   ; a cero
	inc hl			;4abb   ; la cuenta de veces: 0xD297
	inc (hl)			;4abc
	ld a,(hl)			;4abd
	cp c			;4abe   ; todos: se acaba
	ret nz			;4abf   ; aun no
	ld hl,0d280h		;4ac0   ; acabado
	res 0,(hl)		;4ac3
	xor a			;4ac5   ; las dos cuentas a cero
	ld hl,0d296h		;4ac6   ; apunta a la cuenta del fundido (y 0xD297, los pasos dados)
	ld (hl),a			;4ac9
	inc hl			;4aca
	ld (hl),a			;4acb
	ld a,(0d040h)		;4acc   ; la musica del canal 0xD040...
	ld e,a			;4acf
	ld a,(0d080h)		;4ad0   ; ...y la del 0xD080
	cp e			;4ad3
	jr nz,L_4AE4		;4ad4   ; distintas: no se paran esos dos
	ld ix,0d080h		;4ad6   ; para el 0xD080...
	call para_canal		;4ada   ; acaba el canal: todo a 0
	ld ix,0d0c0h		;4add   ; ...y el 0xD0C0
	call para_canal		;4ae1   ; acaba el canal: todo a 0
L_4AE4:
	ld de,00040h		;4ae4   ; 0x40 bytes por canal
	ld ix,0d000h		;4ae7   ; para el 0xD000...
	call para_canal		;4aeb   ; acaba el canal: todo a 0
	add ix,de		;4aee   ; ...el 0xD040
	call para_canal		;4af0   ; acaba el canal: todo a 0
	ld ix,0d100h		;4af3   ; el 0xD100...
	call para_canal		;4af7   ; acaba el canal: todo a 0
	add ix,de		;4afa   ; ...0xD140...
	call para_canal		;4afc   ; acaba el canal: todo a 0
	add ix,de		;4aff   ; ...0xD180...
	call para_canal		;4b01   ; acaba el canal: todo a 0
	add ix,de		;4b04   ; ...y 0xD1C0
	call para_canal		;4b06   ; acaba el canal: todo a 0
	ret			;4b09
baja_por_fundido:		; E = el volumen menos 0xD297 (el fundido), o 0
	ld a,(0d040h)		;4b0a   ; si los canales 0xD040 y 0xD080 llevan la misma musica...
	ld b,a			;4b0d
	ld a,(0d080h)		;4b0e
	cp b			;4b11   ; ...distinto del del 3...
	jr z,L_4B1A		;4b12
	ld a,(0d299h)		;4b14   ; ...o el de turno no es el 4 ni el 8: nada
	and 0f3h		;4b17   ; ...los efectos (canales 3 y 4) no bajan con el fundido
	ret z			;4b19
L_4B1A:
	bit 2,(ix+00dh)		;4b1a   ; +0x0D bit 2: callado
	jr nz,callado		;4b1e   ; con envolvente, el volumen a 0
	ld a,(0d297h)		;4b20   ; la cuenta del fundido
	ld b,a			;4b23
	ld a,e			;4b24   ; el volumen menos la cuenta
	sub b			;4b25
	ld e,000h		;4b26
	ret m			;4b28   ; negativo: 0
	ld e,a			;4b29
	ret			;4b2a
callado:		; E = 0
	ld e,000h		;4b2b
	ret			;4b2d
para_canal:		; el canal a cero (+0, +1, +5, +6, +0x0A-+0x0F); en los del PSG, los bits de 0xD29C
	xor a			;4b2e   ; acaba el canal: todo a 0
	ld (ix+000h),a		;4b2f   ; +0: sin musica
	ld (ix+001h),a		;4b32   ; +1: sin prioridad
	ld (ix+005h),a		;4b35
	ld (ix+006h),a		;4b38
	ld (ix+00ah),a		;4b3b   ; guarda el periodo (bajo)
	ld (ix+00bh),a		;4b3e   ; guarda el periodo (alto)
	ld (ix+00ch),a		;4b41   ; guarda el volumen de ahora
	ld (ix+00dh),a		;4b44
	ld (ix+00eh),a		;4b47   ; guarda las banderas de los efectos del canal
	ld (ix+00fh),a		;4b4a   ; guarda las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ld a,(0d299h)		;4b4d   ; el canal de turno
	cp 008h		;4b50   ; los del SCC: ya esta
	ret nc			;4b52
	cp 001h		;4b53   ; el canal 1
	ld hl,0d29ch		;4b55   ; 0xD29C: el ruido
	jr nz,para_canal_2		;4b58
	res 1,(hl)		;4b5a   ; fuera el bit 1
	bit 3,(hl)		;4b5c   ; bit 3...
	ret z			;4b5e
	res 3,(hl)		;4b5f   ; ...pasa a bit 2
	set 2,(hl)		;4b61
	ret			;4b63
para_canal_2:		; 0xD29C bit 3 fuera
	res 3,(hl)		;4b64
	ret			;4b66
orden:		; 0xD0-0xDF a la tabla corta (0x4E36); 0xE0-0xFE, la tabla 0x4B7C por los 5 bits bajos
	cp 0e0h		;4b67   ; menos de 0xE0
	jp c,L_4E36		;4b69
	and 01fh		;4b6c   ; los 5 bits
	push hl			;4b6e   ; la partitura se guarda en la pila
	ld hl,04b7ch		;4b6f   ; la tabla de ordenes
	add a,a			;4b72   ; 2 bytes por orden
	ld e,a			;4b73
	ld d,000h		;4b74
	add hl,de			;4b76
	ld e,(hl)			;4b77   ; la direccion
	inc hl			;4b78
	ld d,(hl)			;4b79
	ex de,hl			;4b7a   ; a la orden, con el puntero de la partitura en la pila
	jp (hl)			;4b7b   ; salta alli (el destino saca HL de la pila)

; ----------------------------------------------------------------------
; DATOS tabla_ordenes: las ordenes 0xE0-0xFE (31)
;   0x4b7c..0x4bba  (62 bytes)
DATA_tabla_ordenes:
	defb 0bah,04bh,0d0h,04bh,0bah,04bh,0d0h,04bh,0edh,04bh,017h,04ch,02bh,04ch,03bh,04ch	; 4b7c  .K.K.K.K.K.L+L.L
	defb 04dh,04ch,05eh,04ch,065h,04ch,084h,04ch,0d7h,04ch,0e1h,04ch,004h,04dh,00fh,04dh	; 4b8c  ML^LeL.L.L.L.M.M
	defb 015h,04dh,01fh,04dh,03ah,04dh,049h,04dh,04fh,04dh,051h,04dh,053h,04dh,055h,04dh	; 4b9c  .M.M:MIMOMQMSMUM
	defb 057h,04dh,0bbh,04dh,0c6h,04dh,0ceh,04dh,0e8h,04dh,0fdh,04dh,000h,04eh	; 4bac  WM.M.M.M.M.M.N

; ======================================================================
; CODIGO 0x4bba..0x4e46  (652 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; -----  Las ordenes de la partitura (0xD0-0xFE): cada una saca de la pila el puntero de la partitura (HL)  -----
; ----------------------------------------------------------------------
orden_E0_E2:		; 0xE0, 0xE2: tono y ruido (IX+0D bits 0-1) y la duracion fija (IX+13)
	pop hl			;4bba
L_4BBB:
	res 7,(ix+00eh)		;4bbb   ; pone a cero el bit 7 de las marcas IX+0E (bateria, desafinado, vibrato, periodo del SCC, volumen restado)
	ld a,(hl)			;4bbf   ; la clase: bits 0-1
	and 003h		;4bc0
	ld (ix+00dh),a		;4bc2   ; guarda las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
	ld b,a			;4bc5
	inc hl			;4bc6   ; la duracion fija
	ld a,(hl)			;4bc7
	ld (ix+013h),a		;4bc8
	ld a,b			;4bcb   ; con clase 0, la duracion es de la nota
	or a			;4bcc
	ret nz			;4bcd
	dec hl			;4bce
	ret			;4bcf
orden_E1_E3:		; 0xE1, 0xE3: lo mismo, con el ruido del canal en 0xD29C
	pop hl			;4bd0   ; HL en la orden
	ld a,(0d299h)		;4bd1   ; lee el bit del canal que se esta tocando
	cp 001h		;4bd4
	ld a,(0d29ch)		;4bd6   ; lee que hay que mandar al PSG: bits 0-3 el ruido, 5-7 la envolvente
	jr nz,L_4BE4		;4bd9
	set 0,a		;4bdb   ; el ruido de los efectos
	res 1,a		;4bdd
	ld (0d29ch),a		;4bdf   ; guarda que hay que mandar al PSG: bits 0-3 el ruido, 5-7 la envolvente
	jr L_4BBB		;4be2
L_4BE4:
	set 2,a		;4be4   ; el ruido de la musica
	res 3,a		;4be6
	ld (0d29ch),a		;4be8   ; guarda que hay que mandar al PSG: bits 0-3 el ruido, 5-7 la envolvente
	jr L_4BBB		;4beb
orden_E4:		; 0xE4: el periodo del ruido (0xD29A en el canal 3, 0xD29B en los demas)
	pop hl			;4bed   ; el periodo del ruido
	inc hl			;4bee
	ld a,(hl)			;4bef
	and 01fh		;4bf0   ; 5 bits
	ld b,a			;4bf2
	ld a,(0d299h)		;4bf3   ; lee el bit del canal que se esta tocando
	cp 001h		;4bf6
	ld a,b			;4bf8
	jr nz,L_4C09		;4bf9
	ld (0d29ah),a		;4bfb   ; ...a 0xD29A, con el bit 0 de 0xD29C y sin el 1
	ld a,(0d29ch)		;4bfe   ; lee que hay que mandar al PSG: bits 0-3 el ruido, 5-7 la envolvente
	set 0,a		;4c01   ; se manda
	res 1,a		;4c03
	ld (0d29ch),a		;4c05   ; guarda que hay que mandar al PSG: bits 0-3 el ruido, 5-7 la envolvente
	ret			;4c08
L_4C09:
	ld (0d29bh),a		;4c09   ; en los demas, a 0xD29B...
	ld a,(0d29ch)		;4c0c   ; ...con el bit 2 de 0xD29C y sin el 3
	set 2,a		;4c0f
	res 3,a		;4c11
	ld (0d29ch),a		;4c13   ; guarda que hay que mandar al PSG: bits 0-3 el ruido, 5-7 la envolvente
	ret			;4c16
orden_E5:		; 0xE5: la envolvente del PSG: la forma (0xD29D) y su periodo (0xD29F y 0xD29E)
	pop hl			;4c17
	inc hl			;4c18   ; el byte siguiente
	res 3,(ix+00dh)		;4c19   ; pone a cero el bit 3 de las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
	ld a,(hl)			;4c1d
	ld (0d29dh),a		;4c1e   ; guarda la forma de la envolvente del PSG (registro 13)
	ld de,0d29ch		;4c21   ; apunta a que hay que mandar al PSG: bits 0-3 el ruido, 5-7 la envolvente
	ld a,(de)			;4c24   ; se manda la forma
	set 5,a		;4c25
	ld (de),a			;4c27
	jp L_4C2C		;4c28
orden_E6:		; 0xE6: el periodo de la envolvente del PSG, dos bytes: el alto (0xD29F, se manda con 0xD29C bit 6) y sigue como la 0xE7 con el bajo
	pop hl			;4c2b
L_4C2C:
	inc hl			;4c2c   ; un byte del periodo de la envolvente (0xD29F)...
	ld a,(hl)			;4c2d   ; el byte siguiente
	ld (0d29fh),a		;4c2e   ; guarda el periodo de la envolvente del PSG, alto (registro 12)
	ld de,0d29ch		;4c31   ; ...con el bit 6 de 0xD29C
	ld a,(de)			;4c34   ; se manda el periodo alto
	set 6,a		;4c35
	ld (de),a			;4c37
	jp L_4C3C		;4c38   ; y el otro (0x4C3C)
orden_E7:		; 0xE7: el periodo bajo de la envolvente del PSG (0xD29E, se manda con 0xD29C bit 7) y el canal con envolvente (IX+0D bit 2)
	pop hl			;4c3b
L_4C3C:
	inc hl			;4c3c
	ld a,(hl)			;4c3d   ; el byte siguiente
	ld (0d29eh),a		;4c3e   ; guarda el periodo de la envolvente del PSG, bajo (registro 11)
	ld de,0d29ch		;4c41   ; apunta a que hay que mandar al PSG: bits 0-3 el ruido, 5-7 la envolvente
	ld a,(de)			;4c44   ; se manda el periodo bajo
	set 7,a		;4c45
	ld (de),a			;4c47
	set 2,(ix+00dh)		;4c48   ; pone a uno el bit 2 de las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
	ret			;4c4c
orden_E8:		; 0xE8: sin ruido ni envolvente del PSG
	pop hl			;4c4d
L_4C4E:
	ld de,0d29ch		;4c4e   ; apunta a que hay que mandar al PSG: bits 0-3 el ruido, 5-7 la envolvente
	ld a,(de)			;4c51
	and 01fh		;4c52
	ld (de),a			;4c54
	ld a,(ix+00dh)		;4c55   ; IX+0D bits 2-3 a cero
	and 0f3h		;4c58
	ld (ix+00dh),a		;4c5a
	ret			;4c5d
orden_E9:		; 0xE9: la unidad de duracion
	pop hl			;4c5e
	inc hl			;4c5f   ; el tempo
	ld a,(hl)			;4c60
	ld (ix+014h),a		;4c61
	ret			;4c64
orden_EA:		; 0xEA: el volumen (cifra baja) y lo que queda por debajo (cifra alta, IX+36)
	pop hl			;4c65
	inc hl			;4c66
	ld a,(hl)			;4c67   ; el nibble alto: con el, ataque
	and 0f0h		;4c68
	jr z,L_4C79		;4c6a
	rrca			;4c6c
	rrca			;4c6d
	rrca			;4c6e
	rrca			;4c6f
	ld (ix+036h),a		;4c70   ; lo que sube en el ataque
	set 0,(ix+030h)		;4c73   ; pone a uno el bit 0 de las marcas IX+30 (la envolvente: ataque, bajada, segunda envolvente)
	jr L_4C7D		;4c77
L_4C79:
	res 0,(ix+030h)		;4c79   ; pone a cero el bit 0 de las marcas IX+30 (la envolvente: ataque, bajada, segunda envolvente)
L_4C7D:
	ld a,(hl)			;4c7d   ; el nibble bajo: el volumen
	and 00fh		;4c7e
	ld (ix+015h),a		;4c80
	ret			;4c83
orden_EB:		; 0xEB: la primera envolvente: ataque, paso, cuanto baja y la caida final
	pop hl			;4c84
	inc hl			;4c85   ; el byte siguiente
	ld a,(ix+00fh)		;4c86   ; lee las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	and 080h		;4c89
	ld (ix+00fh),a		;4c8b   ; guarda las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ld a,(hl)			;4c8e   ; el ataque, nibble alto
	and 0f0h		;4c8f
	rrca			;4c91
	rrca			;4c92
	rrca			;4c93
	rrca			;4c94
	cp 008h		;4c95   ; 8 o mas: subiendo
	jp nc,L_4C9E		;4c97
	set 2,(ix+00fh)		;4c9a   ; pone a uno el bit 2 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
L_4C9E:
	res 3,a		;4c9e   ; los 3 bits + 1
	inc a			;4ca0
	bit 2,(ix+00fh)		;4ca1   ; mira el bit 2 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	jp nz,L_4CAC		;4ca5
	set 1,(ix+00fh)		;4ca8   ; pone a uno el bit 1 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
L_4CAC:
	ld (ix+021h),a		;4cac
	ld a,(hl)			;4caf   ; la caida, nibble bajo
	and 00fh		;4cb0
	cp 008h		;4cb2
	jp c,L_4CBB		;4cb4
	set 4,(ix+00fh)		;4cb7   ; pone a uno el bit 4 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
L_4CBB:
	res 3,a		;4cbb   ; los 3 bits + 1
	inc a			;4cbd
	ld (ix+022h),a		;4cbe
	inc hl			;4cc1
	ld a,(hl)			;4cc2   ; el sosten y el final
	and 0f0h		;4cc3
	rrca			;4cc5
	rrca			;4cc6
	rrca			;4cc7
	rrca			;4cc8
	ld (ix+023h),a		;4cc9
	ld a,(hl)			;4ccc
	and 00fh		;4ccd
	ld (ix+024h),a		;4ccf
	set 0,(ix+00fh)		;4cd2   ; pone a uno el bit 0 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ret			;4cd6
orden_EC:		; 0xEC: sin envolvente
	pop hl			;4cd7
	ld a,(ix+00fh)		;4cd8   ; lee las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	and 080h		;4cdb
	ld (ix+00fh),a		;4cdd   ; guarda las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ret			;4ce0
orden_ED:		; 0xED: el volumen de arranque (cifra baja) y cuanto baja (alta, IX+35)
	pop hl			;4ce1
	inc hl			;4ce2
	ld a,(hl)			;4ce3
	and 0f0h		;4ce4
	rrca			;4ce6
	rrca			;4ce7
	rrca			;4ce8
	rrca			;4ce9
	jp z,L_4CFB		;4cea
	ld (ix+035h),a		;4ced   ; con el, el bit 0 de ix+0x30
	ld a,(hl)			;4cf0   ; el bajo: ix+0x25
	and 00fh		;4cf1
	ld (ix+025h),a		;4cf3
	set 0,(ix+030h)		;4cf6   ; pone a uno el bit 0 de las marcas IX+30 (la envolvente: ataque, bajada, segunda envolvente)
	ret			;4cfa
L_4CFB:
	res 0,(ix+030h)		;4cfb   ; pone a cero el bit 0 de las marcas IX+30 (la envolvente: ataque, bajada, segunda envolvente)
	ld a,(hl)			;4cff
	ld (ix+025h),a		;4d00
	ret			;4d03
orden_EE:		; 0xEE: lo que se suma al periodo
	pop hl			;4d04
	inc hl			;4d05
	ld a,(hl)			;4d06   ; el ajuste
	ld (ix+026h),a		;4d07
	set 1,(ix+00eh)		;4d0a   ; pone a uno el bit 1 de las marcas IX+0E (bateria, desafinado, vibrato, periodo del SCC, volumen restado)
	ret			;4d0e
orden_EF:		; 0xEF: sin sumar
	pop hl			;4d0f
	res 1,(ix+00eh)		;4d10   ; pone a cero el bit 1 de las marcas IX+0E (bateria, desafinado, vibrato, periodo del SCC, volumen restado)
	ret			;4d14
orden_F0:		; 0xF0: sin vibrato
	pop hl			;4d15
	ld a,(ix+00eh)		;4d16   ; lee las marcas IX+0E (bateria, desafinado, vibrato, periodo del SCC, volumen restado)
	and 0e2h		;4d19
	ld (ix+00eh),a		;4d1b   ; guarda las marcas IX+0E (bateria, desafinado, vibrato, periodo del SCC, volumen restado)
	ret			;4d1e
orden_F1:		; 0xF1: el vibrato: el paso (cifra alta) y cuanto mueve (baja)
	pop hl			;4d1f
	inc hl			;4d20
	ld a,(ix+00eh)		;4d21   ; lee las marcas IX+0E (bateria, desafinado, vibrato, periodo del SCC, volumen restado)
	or 014h		;4d24
	ld (ix+00eh),a		;4d26   ; guarda las marcas IX+0E (bateria, desafinado, vibrato, periodo del SCC, volumen restado)
	ld a,(hl)			;4d29   ; la amplitud, nibble bajo
	and 00fh		;4d2a
	ld (ix+01ch),a		;4d2c
	ld a,(hl)			;4d2f   ; la velocidad, nibble alto
	and 0f0h		;4d30
	rrca			;4d32
	rrca			;4d33
	rrca			;4d34
	rrca			;4d35
	ld (ix+01bh),a		;4d36
	ret			;4d39
orden_F2:		; 0xF2: la espera del vibrato
	pop hl			;4d3a
	inc hl			;4d3b
	ld a,(hl)			;4d3c   ; el retardo
	ld (ix+01ah),a		;4d3d
	ld a,(ix+00eh)		;4d40   ; lee las marcas IX+0E (bateria, desafinado, vibrato, periodo del SCC, volumen restado)
	or 00ch		;4d43
	ld (ix+00eh),a		;4d45   ; guarda las marcas IX+0E (bateria, desafinado, vibrato, periodo del SCC, volumen restado)
	ret			;4d48
orden_F3:		; 0xF3: IX+0E bit 3 a cero
	pop hl			;4d49
	res 3,(ix+00eh)		;4d4a   ; pone a cero el bit 3 de las marcas IX+0E (bateria, desafinado, vibrato, periodo del SCC, volumen restado)
	ret			;4d4e
orden_F4:		; 0xF4: nada (pop hl / ret), igual que en Nemesis 3
	pop hl			;4d4f
	ret			;4d50
orden_F5:		; 0xF5: nada (pop hl / ret); en Nemesis 3 es el volumen y el periodo alto en una cifra cada uno (IX+0E bit 5)
	pop hl			;4d51
	ret			;4d52
orden_F6:		; 0xF6: nada (pop hl / ret); en Nemesis 3 quita lo de la 0xF5 (IX+0E bits 5 y 6)
	pop hl			;4d53
	ret			;4d54
orden_F7:		; 0xF7: nada (pop hl / ret); en Nemesis 3 resta IX+2F al volumen
	pop hl			;4d55
	ret			;4d56
orden_F8:		; 0xF8: la forma de onda del SCC (tabla 0x5648); con el bit 7, la onda que cambia y su velocidad
	pop hl			;4d57
	inc hl			;4d58
	ld a,(hl)			;4d59
	bit 7,a		;4d5a
	jr nz,L_4D81		;4d5c
	set 7,(ix+00fh)		;4d5e   ; pone a uno el bit 7 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	res 7,(ix+00dh)		;4d62   ; pone a cero el bit 7 de las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
	res 6,(ix+00dh)		;4d66   ; pone a cero el bit 6 de las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
	res 3,(ix+03ch)		;4d6a   ; pone a cero el bit 3 de las marcas del deslizamiento (bit 6 en marcha, 7 hacia arriba)
L_4D6E:
	ld de,05648h		;4d6e   ; la entrada A de la tabla de 0x5648 (2 bytes)
	add a,a			;4d71   ; 2 bytes por forma
	add a,e			;4d72
	ld e,a			;4d73
	jr nc,L_4D77		;4d74
	inc d			;4d76
L_4D77:
	ld a,(de)			;4d77   ; la direccion de la forma de onda
	ld (ix+027h),a		;4d78
	inc de			;4d7b
	ld a,(de)			;4d7c
	ld (ix+028h),a		;4d7d   ; guarda la forma de onda del SCC (alta)
	ret			;4d80
L_4D81:
	set 7,(ix+00fh)		;4d81   ; pone a uno el bit 7 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	set 6,(ix+00dh)		;4d85   ; pone a uno el bit 6 de las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
	set 7,(ix+00dh)		;4d89   ; pone a uno el bit 7 de las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
	res 3,(ix+03ch)		;4d8d   ; pone a cero el bit 3 de las marcas del deslizamiento (bit 6 en marcha, 7 hacia arriba)
	ld a,(hl)			;4d91
	and 07fh		;4d92
	call L_4D6E		;4d94   ; la entrada A de la tabla de 0x5648 (2 bytes)
	inc hl			;4d97
	ld a,(hl)			;4d98
	bit 7,a		;4d99
	jr nz,L_4DA3		;4d9b
	res 4,(ix+00dh)		;4d9d   ; pone a cero el bit 4 de las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
	jr L_4DA7		;4da1
L_4DA3:
	set 4,(ix+00dh)		;4da3   ; pone a uno el bit 4 de las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
L_4DA7:
	bit 6,a		;4da7   ; el bit 6: el bit 5 de ix+0x0D
	jr nz,L_4DB1		;4da9
	res 5,(ix+00dh)		;4dab   ; pone a cero el bit 5 de las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
	jr L_4DB5		;4daf
L_4DB1:
	set 5,(ix+00dh)		;4db1   ; pone a uno el bit 5 de las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
L_4DB5:
	and 03fh		;4db5
	ld (ix+032h),a		;4db7
	ret			;4dba
orden_F9:		; 0xF9: salta y guarda la vuelta (IX+7/8)
	pop hl			;4dbb
	call L_4DDA		;4dbc   ; salta_partitura: HL = la direccion de detras - 1
	ld (ix+007h),e		;4dbf
	ld (ix+008h),d		;4dc2
	ret			;4dc5
orden_FA:		; 0xFA: vuelve alli
	pop hl			;4dc6
	ld l,(ix+007h)		;4dc7
	ld h,(ix+008h)		;4dca
	ret			;4dcd
orden_FB:		; 0xFB: repite: las veces y la direccion (cuenta en IX+5)
	pop hl			;4dce
	inc hl			;4dcf   ; el byte siguiente: cuantas vueltas
	ld a,(ix+005h)		;4dd0
	inc a			;4dd3   ; una vuelta mas
	cp (hl)			;4dd4
	jr z,L_4DE1		;4dd5   ; ya estan todas: sigue
	ld (ix+005h),a		;4dd7
L_4DDA:
	inc hl			;4dda   ; la direccion de la vuelta (2 bytes)...
	ld e,(hl)			;4ddb
	inc hl			;4ddc
	ld d,(hl)			;4ddd
	ex de,hl			;4dde   ; ...a HL, uno antes (se suma al leer)
	dec hl			;4ddf
	ret			;4de0
L_4DE1:
	inc hl			;4de1
	inc hl			;4de2
	ld (ix+005h),000h		;4de3
	ret			;4de7
orden_FC:		; 0xFC: otro bucle (cuenta en IX+6)
	pop hl			;4de8
	inc hl			;4de9
	ld a,(ix+006h)		;4dea
	inc a			;4ded   ; una vuelta mas
	cp (hl)			;4dee
	jr z,L_4DF6		;4def   ; ya estan todas: sigue detras
	ld (ix+006h),a		;4df1
	jr L_4DDA		;4df4
L_4DF6:
	inc hl			;4df6   ; sigue detras de la direccion
	inc hl			;4df7
	ld (ix+006h),000h		;4df8
	ret			;4dfc
orden_FD:		; 0xFD: salta
	pop hl			;4dfd
	jr L_4DDA		;4dfe
orden_FE:		; 0xFE: el modo del canal; al pasar al 1 guarda IX+0E/0F y al salir los devuelve
	pop hl			;4e00
	inc hl			;4e01   ; el byte siguiente: la clase
	ld b,(ix+009h)		;4e02
	ld a,(hl)			;4e05
	ld (ix+009h),a		;4e06
	cp 001h		;4e09   ; a la clase 1: se guardan las banderas
	ld a,b			;4e0b
	jp z,L_4E26		;4e0c
	cp 001h		;4e0f   ; de la clase 1: se devuelven
	ret nz			;4e11
	ld a,(ix+00eh)		;4e12   ; lee las marcas IX+0E (bateria, desafinado, vibrato, periodo del SCC, volumen restado)
	ld (ix+02ah),a		;4e15
	ld a,(ix+00fh)		;4e18   ; lee las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ld (ix+02bh),a		;4e1b
	xor a			;4e1e   ; los efectos a 0
	ld (ix+00eh),a		;4e1f   ; guarda las marcas IX+0E (bateria, desafinado, vibrato, periodo del SCC, volumen restado)
	ld (ix+00fh),a		;4e22   ; guarda las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ret			;4e25
L_4E26:
	cp 001h		;4e26
	ret z			;4e28
	ld a,(ix+02ah)		;4e29
	ld (ix+00eh),a		;4e2c   ; guarda las marcas IX+0E (bateria, desafinado, vibrato, periodo del SCC, volumen restado)
	ld a,(ix+02bh)		;4e2f
	ld (ix+00fh),a		;4e32   ; guarda las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ret			;4e35
L_4E36:
	and 00fh		;4e36   ; el numero de la orden
	push hl			;4e38
	ld hl,04e46h		;4e39   ; su manejador
	add a,a			;4e3c   ; x 2: su palabra
	ld e,a			;4e3d
	ld d,000h		;4e3e
	add hl,de			;4e40
	ld e,(hl)			;4e41
	inc hl			;4e42
	ld d,(hl)			;4e43
	ex de,hl			;4e44   ; HL = el destino
	jp (hl)			;4e45   ; la orden

; ----------------------------------------------------------------------
; DATOS tabla_ordenes_D0: las ordenes 0xD0-0xDF (16): la rutina de cada una,
;   que 0x4E36 toma con (orden and 0x0F) x 2
;   0x4e46..0x4e66  (32 bytes)
DATA_tabla_ordenes_D0:
	defw 04e66h,04e66h,04e66h,04e66h,04e66h,04e66h,04e71h,04e8ch	; 4e46
	defw 04ea3h,04eadh,04eafh,04eb1h,04eb8h,04ebeh,04fa1h,04fa1h	; 4e56

; ======================================================================
; CODIGO 0x4e66..0x5074  (526 bytes)
; ======================================================================


orden_D0_D5:		; 0xD0-0xD5: la octava (y su copia en IX+29)
	pop hl			;4e66
	ld a,(hl)			;4e67   ; el nibble bajo de la orden: la octava
	and 00fh		;4e68
	ld (ix+016h),a		;4e6a
	ld (ix+029h),a		;4e6d   ; guarda la octava, para elegir el guion de bateria
	ret			;4e70
orden_D6:		; 0xD6: el deslizamiento: IX+39 el paso, IX+3A los cuadros
	pop hl			;4e71
	ld a,(ix+03ch)		;4e72   ; lee las marcas del deslizamiento (bit 6 en marcha, 7 hacia arriba)
	or 050h		;4e75
	ld (ix+03ch),a		;4e77   ; guarda las marcas del deslizamiento (bit 6 en marcha, 7 hacia arriba)
	res 7,(ix+03ch)		;4e7a   ; pone a cero el bit 7 de las marcas del deslizamiento (bit 6 en marcha, 7 hacia arriba)
	inc hl			;4e7e
	ld a,(hl)			;4e7f
	ld (ix+039h),a		;4e80
	inc hl			;4e83
	ld a,(hl)			;4e84
	ld (ix+03ah),a		;4e85   ; guarda la cuenta del deslizamiento
	ld (ix+03bh),a		;4e88   ; guarda los cuadros del deslizamiento
	ret			;4e8b
orden_D7:		; 0xD7: lo mismo hacia el otro lado (IX+3C bit 7)
	pop hl			;4e8c   ; HL en la orden
	ld a,(ix+03ch)		;4e8d   ; lee las marcas del deslizamiento (bit 6 en marcha, 7 hacia arriba)
	or 0d0h		;4e90
	ld (ix+03ch),a		;4e92   ; guarda las marcas del deslizamiento (bit 6 en marcha, 7 hacia arriba)
	inc hl			;4e95   ; el paso del deslizamiento
	ld a,(hl)			;4e96
	ld (ix+039h),a		;4e97
	inc hl			;4e9a
	ld a,(hl)			;4e9b   ; cuantos pasos
	ld (ix+03ah),a		;4e9c   ; guarda la cuenta del deslizamiento
	ld (ix+03bh),a		;4e9f   ; guarda los cuadros del deslizamiento
	ret			;4ea2
orden_D8:		; 0xD8: sin deslizamiento
	pop hl			;4ea3
	ld a,(ix+03ch)		;4ea4   ; lee las marcas del deslizamiento (bit 6 en marcha, 7 hacia arriba)
	and 00fh		;4ea7   ; sin las banderas de deslizamiento
	ld (ix+03ch),a		;4ea9   ; guarda las marcas del deslizamiento (bit 6 en marcha, 7 hacia arriba)
	ret			;4eac
orden_D9:		; 0xD9: nada (pop hl / ret), igual que en Nemesis 3
	pop hl			;4ead
	ret			;4eae
orden_DA:		; 0xDA: nada (pop hl / ret), igual que en Nemesis 3
	pop hl			;4eaf
	ret			;4eb0
orden_DB:		; 0xDB: el volumen minimo
	pop hl			;4eb1
	inc hl			;4eb2
	ld a,(hl)			;4eb3   ; el volumen minimo
	ld (ix+034h),a		;4eb4
	ret			;4eb7
orden_DC:		; 0xDC: sin volumen minimo
	pop hl			;4eb8
	xor a			;4eb9
	ld (ix+034h),a		;4eba
	ret			;4ebd
orden_DD:		; 0xDD: la segunda envolvente: ataque y paso de la cifra alta y baja; las bajadas del byte siguiente, en dieciseisavos (divididas por IX+22)
	pop hl			;4ebe
	inc hl			;4ebf   ; el byte siguiente
	ld a,(ix+00fh)		;4ec0   ; lee las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	and 080h		;4ec3
	ld (ix+00fh),a		;4ec5   ; guarda las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ld a,(hl)			;4ec8   ; el ataque
	and 0f0h		;4ec9
	rrca			;4ecb
	rrca			;4ecc
	rrca			;4ecd
	rrca			;4ece
	cp 008h		;4ecf   ; 8 o mas: subiendo
	jp nc,L_4ED8		;4ed1
	set 2,(ix+00fh)		;4ed4   ; pone a uno el bit 2 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
L_4ED8:
	res 3,a		;4ed8   ; los 3 bits + 1
	inc a			;4eda
	bit 2,(ix+00fh)		;4edb   ; mira el bit 2 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	jp nz,L_4EE6		;4edf
	set 1,(ix+00fh)		;4ee2   ; pone a uno el bit 1 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
L_4EE6:
	ld (ix+021h),a		;4ee6
	ld a,(hl)			;4ee9   ; la caida
	and 00fh		;4eea
	ld (ix+022h),a		;4eec
	inc hl			;4eef
	ld a,(hl)			;4ef0   ; el sosten y el final
	and 0f0h		;4ef1
	rrca			;4ef3
	rrca			;4ef4
	rrca			;4ef5
	rrca			;4ef6
	ld (ix+023h),a		;4ef7
	ld a,(hl)			;4efa
	and 00fh		;4efb
	ld (ix+024h),a		;4efd
	ld b,a			;4f00
	ld a,(ix+023h)		;4f01
	sub b			;4f04   ; lo que baja entre el sosten y el final
	ld (ix+038h),a		;4f05
	ld e,000h		;4f08   ; D:E = el sosten / la caida, con fraccion
	ld d,000h		;4f0a
	ld b,(ix+022h)		;4f0c
	ld a,(ix+023h)		;4f0f
L_4F12:
	sub b			;4f12   ; la parte entera
	jr c,L_4F1E		;4f13
	inc d			;4f15
	ld (ix+023h),a		;4f16
	or a			;4f19
	jr z,L_4F3B		;4f1a
	jr L_4F12		;4f1c
L_4F1E:
	ld a,b			;4f1e   ; la fraccion, de 16 en 16
	ld b,(ix+023h)		;4f1f
	sub b			;4f22
	rlca			;4f23
	rlca			;4f24
	rlca			;4f25
	rlca			;4f26
	and 0f0h		;4f27
	ld (ix+023h),a		;4f29
	ld b,(ix+022h)		;4f2c
divide_bajada_1:		; orden 0xDD: E = cuantas veces cabe B (IX+22) en A, restando; lo que queda, en IX+23
	sub b			;4f2f   ; resta una vez
	jr c,L_4F3B		;4f30   ; no cabe: acabado
	inc e			;4f32   ; una mas
	ld (ix+023h),a		;4f33   ; lo que queda, en IX+23
	or a			;4f36   ; exacto?
	jr z,L_4F3B		;4f37   ; si: acabado
	jr divide_bajada_1		;4f39   ; otra vuelta
L_4F3B:
	ld a,e			;4f3b   ; la fraccion (complemento)
	or a			;4f3c
	jr z,L_4F42		;4f3d
	cpl			;4f3f
	and 00fh		;4f40
L_4F42:
	ld (ix+023h),a		;4f42
	ld a,d			;4f45   ; la parte entera en el nibble alto
	rlca			;4f46
	rlca			;4f47
	rlca			;4f48
	rlca			;4f49
	and 0f0h		;4f4a
	or (ix+023h)		;4f4c
	ld (ix+023h),a		;4f4f
	ld e,000h		;4f52   ; lo mismo con el final
	ld d,000h		;4f54
	ld b,(ix+022h)		;4f56
	ld a,(ix+024h)		;4f59
L_4F5C:
	sub b			;4f5c   ; la parte entera
	jr c,L_4F68		;4f5d
	inc d			;4f5f
	ld (ix+024h),a		;4f60
	or a			;4f63
	jr z,L_4F85		;4f64
	jr L_4F5C		;4f66
L_4F68:
	ld a,b			;4f68   ; la fraccion
	ld b,(ix+024h)		;4f69
	sub b			;4f6c
	rlca			;4f6d
	rlca			;4f6e
	rlca			;4f6f
	rlca			;4f70
	and 0f0h		;4f71
	ld (ix+024h),a		;4f73
	ld b,(ix+022h)		;4f76
divide_bajada_2:		; lo mismo con la segunda bajada: E veces, lo que queda en IX+24
	sub b			;4f79   ; resta una vez
	jr c,L_4F85		;4f7a   ; no cabe: acabado
	inc e			;4f7c   ; una mas
	ld (ix+024h),a		;4f7d   ; lo que queda, en IX+24
	or a			;4f80   ; exacto?
	jr z,L_4F85		;4f81   ; si: acabado
	jr divide_bajada_2		;4f83   ; otra vuelta
L_4F85:
	ld a,e			;4f85   ; la fraccion (complemento)
	or a			;4f86
	jr z,L_4F8C		;4f87
	cpl			;4f89
	and 00fh		;4f8a
L_4F8C:
	ld (ix+024h),a		;4f8c
	ld a,d			;4f8f   ; la parte entera en el nibble alto
	rlca			;4f90
	rlca			;4f91
	rlca			;4f92
	rlca			;4f93
	and 0f0h		;4f94
	or (ix+024h)		;4f96
	ld (ix+024h),a		;4f99
	set 6,(ix+00fh)		;4f9c   ; pone a uno el bit 6 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ret			;4fa0
orden_DE_DF:		; 0xDE, 0xDF: nada (pop hl / ret); en Nemesis 3 la 0xDE tampoco, pero la 0xDF si hace algo
	pop hl			;4fa1
	ret			;4fa2
L_4FA3:
	call registros_scc		;4fa3   ; registros_scc: los periodos que cambian, los volumenes, los canales y las ondas nuevas al SCC
	ret			;4fa6

; ----------------------------------------------------------------------
; -----  La salida al PSG de los canales de musica 1-3: NADIE LA LLAMA (ni call, ni jp, ni puntero en los modulos del disco; no se ejecuta con el motor sonando). Queda del motor de cartucho: aqui solo se escribe en el SCC  -----
; ----------------------------------------------------------------------
salida_psg_sin_llamar:		; los tres canales del PSG por WRTPSG (periodos y volumenes, el ruido, la envolvente y el mezclador): nadie la llama
	call psg_tres_canales		;4fa7   ; periodos y volumenes
	call psg_ruido		;4faa   ; el ruido
	call psg_envolvente		;4fad   ; la envolvente
	call psg_mezclador		;4fb0   ; el mezclador
	ret			;4fb3
psg_tres_canales:		; los registros 0-5 y 8-10 desde +0x0A, +0x0B y +0x0C de cada canal
	ld b,000h		;4fb4   ; registro 0...
	ld c,008h		;4fb6   ; ...y el volumen en el 8
	ld hl,0d00ah		;4fb8   ; el canal 1
	call psg_un_canal		;4fbb   ; el periodo bajo
	ld hl,0d04ah		;4fbe   ; el 2
	call psg_un_canal		;4fc1   ; el periodo bajo
	ld hl,0d08ah		;4fc4   ; el 3
	call psg_un_canal		;4fc7   ; el periodo bajo
	ret			;4fca
psg_un_canal:		; el periodo (registros B y B+1) y el volumen (registro C); el volumen no va si +0x0D bit 3 (envolvente ya puesta), y con el bit 2 lo marca
	ld e,(hl)			;4fcb   ; periodo bajo
	ld a,b			;4fcc
	call 00093h		;4fcd   ; BIOS WRTPSG - Writes data to PSG-register
	inc hl			;4fd0
	inc b			;4fd1
	ld e,(hl)			;4fd2   ; periodo alto
	ld a,b			;4fd3
	call 00093h		;4fd4   ; BIOS WRTPSG - Writes data to PSG-register
	inc hl			;4fd7
	ld e,(hl)			;4fd8   ; el volumen
	ld a,c			;4fd9
	inc b			;4fda
	inc c			;4fdb
	inc hl			;4fdc
	bit 3,(hl)		;4fdd   ; con la envolvente ya puesta, nada
	ret nz			;4fdf   ; ...no se escribe
	call 00093h		;4fe0   ; BIOS WRTPSG - Writes data to PSG-register | el volumen
	bit 2,(hl)		;4fe3   ; con envolvente...
	ret z			;4fe5
	set 3,(hl)		;4fe6   ; ...queda puesta
	ret			;4fe8
psg_ruido:		; el periodo del ruido al registro 6: 0xD29A (0xD29C bit 0) o 0xD29B (bit 2)
	ld hl,0d29ch		;4fe9   ; que hay que mandar
	bit 0,(hl)		;4fec   ; el de 0xD29A?
	jr z,L_4FFE		;4fee
	res 0,(hl)		;4ff0   ; atendido; pasa al bit 1
	set 1,(hl)		;4ff2
	ld a,(0d29ah)		;4ff4   ; 0xD29A
	ld e,a			;4ff7
	ld a,006h		;4ff8   ; registro 6
	call 00093h		;4ffa   ; BIOS WRTPSG - Writes data to PSG-register
	ret			;4ffd
L_4FFE:
	bit 1,(hl)		;4ffe   ; con el bit 1 puesto, el otro no
	ret nz			;5000
	bit 2,(hl)		;5001   ; el de 0xD29B?
	ret z			;5003
	res 2,(hl)		;5004   ; ...pasa al 3...
	set 3,(hl)		;5006
	ld a,(0d29bh)		;5008   ; 0xD29B
	ld e,a			;500b
	ld a,006h		;500c   ; registro 6
	call 00093h		;500e   ; BIOS WRTPSG - Writes data to PSG-register
	ret			;5011
psg_envolvente:		; registros 11 (0xD29E, bit 7 de 0xD29C), 12 (0xD29F, bit 6) y 13 (0xD29D, bit 5)
	ld hl,0d29ch		;5012   ; la envolvente del PSG: bit 7?
	bit 7,(hl)		;5015   ; el bajo?
	ret z			;5017
	res 7,(hl)		;5018
	ld a,(0d29eh)		;501a   ; el periodo bajo (0xD29E)...
	ld e,a			;501d
	ld a,00bh		;501e   ; registro 11
	call 00093h		;5020   ; BIOS WRTPSG - Writes data to PSG-register
	bit 6,(hl)		;5023   ; el alto?
	ret z			;5025
	res 6,(hl)		;5026
	ld a,(0d29fh)		;5028   ; ...el alto (0xD29F) al 12
	ld e,a			;502b
	ld a,00ch		;502c   ; registro 12
	call 00093h		;502e   ; BIOS WRTPSG - Writes data to PSG-register
	bit 5,(hl)		;5031   ; la forma?
	ret z			;5033
	res 5,(hl)		;5034
	ld a,(0d29dh)		;5036   ; ...la forma (0xD29D) al 13
	ld e,a			;5039
	ld a,00dh		;503a   ; registro 13
	call 00093h		;503c   ; BIOS WRTPSG - Writes data to PSG-register
	ret			;503f
psg_mezclador:		; el registro 7 con la clase de cada canal (+0x0D bits 0-1) por las tablas de 0x5074; copia en 0xD298
	ld hl,0d00dh		;5040   ; la clase del canal 1
	ld a,(hl)			;5043
	ld hl,05074h		;5044   ; su tabla
	call suma_clase		;5047
	ld b,(hl)			;504a   ; B
	ld hl,0d04dh		;504b   ; la del 2
	ld a,(hl)			;504e
	ld hl,05078h		;504f
	call suma_clase		;5052
	ld c,(hl)			;5055   ; C
	ld hl,0d08dh		;5056   ; la del 3
	ld a,(hl)			;5059
	ld hl,0507ch		;505a
	call suma_clase		;505d
	ld a,(hl)			;5060   ; los tres juntos
	or b			;5061   ; todos juntos
	or c			;5062
	ld e,a			;5063   ; en E
	ld (0d298h),a		;5064   ; la copia
	ld a,007h		;5067   ; registro 7
	call 00093h		;5069   ; BIOS WRTPSG - Writes data to PSG-register
	ret			;506c
suma_clase:		; HL + (A and 3)
	and 003h		;506d   ; IX+0D & 3...
	ld e,a			;506f
	ld d,000h		;5070
	add hl,de			;5072   ; ...en la tabla HL
	ret			;5073

; ----------------------------------------------------------------------
; DATOS mezclador_por_clase: el registro 7 por clase (un bit a 1 apaga: 0
;   nada, 1 solo ruido, 2 solo tono, 3 los dos; el bit 7, el puerto B de
;   salida), 4 bytes por canal: 0x89 0x81 0x88 0x80 / 0x92 0x82 0x90 0x80 /
;   0xA4 0x84 0xA0 0x80
;   0x5074..0x5080  (12 bytes)
DATA_mezclador_por_clase:
	defb 089h,081h,088h,080h	; 5074
	defb 092h,082h,090h,080h	; 5078
	defb 0a4h,084h,0a0h,080h	; 507c

; ======================================================================
; CODIGO 0x5080..0x53c6  (838 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; -----  La salida al SCC: copia de sus 16 registros (0xD2A2-0xD2B1) y, de cada uno, una marca de si cambio (0xD2A0-0xD2A1)  -----
; -----  La salida al SCC: copia de sus registros y, de cada uno, una marca de si cambio  -----
; ----------------------------------------------------------------------
registros_scc:		; al SCC: marca los periodos y volumenes que cambian, los canales que suenan, los registros marcados y las ondas nuevas
	call marca_cambios		;5080   ; los periodos y volumenes que cambian
	call canales_que_suenan		;5083   ; los canales que suenan (0xB8AF)
	call escribe_marcados		;5086   ; los registros marcados, al SCC
	call ondas_nuevas		;5089   ; las ondas nuevas
	ret			;508c
marca_cambios:		; de cada canal del SCC (0xD0C0, 0xD100, 0xD140, 0xD180, 0xD1C0) el periodo (+0x0A, +0x0B) y el volumen (+0x0C) contra la copia: si cambia, copia nueva y su marca (0xD2A0 bits 0-7 y 0xD2A1 bits 0-1 los periodos; 0xD2A1 bits 2-6 los volumenes)
	ld ix,0d2a0h		;508d   ; las marcas
	ld bc,0d2ach		;5091   ; las copias de los volumenes
	ld de,0d2a2h		;5094   ; las copias de los periodos
	ld hl,0d0cah		;5097   ; el canal 1 del SCC (0xD0C0): su periodo, bajo
	ld a,(de)			;509a   ; la copia
	res 0,(ix+000h)		;509b   ; sin marca...
	cp (hl)			;509f   ; igual?
	jr z,L_50A8		;50a0
	set 0,(ix+000h)		;50a2   ; no: la marca...
	ld a,(hl)			;50a6   ; ...y la copia nueva
	ld (de),a			;50a7
L_50A8:
	inc de			;50a8   ; el periodo, alto
	inc hl			;50a9
	ld a,(de)			;50aa
	res 1,(ix+000h)		;50ab   ; sin marca
	cp (hl)			;50af   ; igual?
	jr z,L_50B8		;50b0
	set 1,(ix+000h)		;50b2   ; no: marca y copia
	ld a,(hl)			;50b6
	ld (de),a			;50b7
L_50B8:
	inc de			;50b8   ; el volumen
	inc hl			;50b9
	res 2,(ix+001h)		;50ba   ; sin marca (0xD2A1 bit 2)
	ld a,(bc)			;50be   ; la copia del volumen: igual?
	cp (hl)			;50bf
	jr z,L_50C8		;50c0
	set 2,(ix+001h)		;50c2   ; no: marca y copia
	ld a,(hl)			;50c6
	ld (bc),a			;50c7
L_50C8:
	inc bc			;50c8   ; el canal 2 (0xD100): igual, con los bits 2-3 y el 3 de 0xD2A1
	ld hl,0d10ah		;50c9
	ld a,(de)			;50cc
	res 2,(ix+000h)		;50cd   ; igual?
	cp (hl)			;50d1
	jr z,L_50DA		;50d2
	set 2,(ix+000h)		;50d4   ; no: marca y copia
	ld a,(hl)			;50d8
	ld (de),a			;50d9
L_50DA:
	inc de			;50da   ; el siguiente
	inc hl			;50db
	ld a,(de)			;50dc   ; el periodo alto del canal 5: distinto de la copia?
	res 3,(ix+000h)		;50dd   ; igual?
	cp (hl)			;50e1
	jr z,L_50EA		;50e2
	set 3,(ix+000h)		;50e4   ; si: la marca (0xD2A0 bit 3)...
	ld a,(hl)			;50e8   ; ...y la copia nueva
	ld (de),a			;50e9
L_50EA:
	inc de			;50ea   ; el siguiente
	inc hl			;50eb
	res 3,(ix+001h)		;50ec   ; el volumen: 0xD2A1 bit 3
	ld a,(bc)			;50f0   ; distinto?
	cp (hl)			;50f1
	jr z,L_50FA		;50f2
	set 3,(ix+001h)		;50f4   ; no: marca y copia
	ld a,(hl)			;50f8   ; la copia nueva
	ld (bc),a			;50f9
L_50FA:
	inc bc			;50fa   ; el canal 3 (0xD140): bits 4-5 y el 4 de 0xD2A1
	ld hl,0d14ah		;50fb
	ld a,(de)			;50fe
	res 4,(ix+000h)		;50ff   ; igual?
	cp (hl)			;5103
	jr z,L_510C		;5104
	set 4,(ix+000h)		;5106   ; no: marca y copia
	ld a,(hl)			;510a
	ld (de),a			;510b
L_510C:
	inc de			;510c
	inc hl			;510d
	ld a,(de)			;510e   ; el periodo alto del canal 6: distinto?
	res 5,(ix+000h)		;510f
	cp (hl)			;5113
	jr z,L_511C		;5114
	set 5,(ix+000h)		;5116   ; la marca (0xD2A0 bit 5)...
	ld a,(hl)			;511a   ; ...y la copia nueva
	ld (de),a			;511b
L_511C:
	inc de			;511c
	inc hl			;511d
	res 4,(ix+001h)		;511e   ; el volumen: 0xD2A1 bit 4
	ld a,(bc)			;5122   ; distinto?
	cp (hl)			;5123
	jr z,L_512C		;5124
	set 4,(ix+001h)		;5126
	ld a,(hl)			;512a   ; la copia nueva
	ld (bc),a			;512b
L_512C:
	inc bc			;512c   ; el canal 4 (0xD180): bits 6-7 y el 5 de 0xD2A1
	ld hl,0d18ah		;512d
	ld a,(de)			;5130
	res 6,(ix+000h)		;5131   ; igual?
	cp (hl)			;5135
	jr z,L_513E		;5136
	set 6,(ix+000h)		;5138   ; no: marca y copia
	ld a,(hl)			;513c
	ld (de),a			;513d
L_513E:
	inc de			;513e
	inc hl			;513f
	ld a,(de)			;5140   ; el periodo alto del canal 7: distinto?
	res 7,(ix+000h)		;5141
	cp (hl)			;5145
	jr z,L_514E		;5146
	set 7,(ix+000h)		;5148   ; la marca (0xD2A0 bit 7)...
	ld a,(hl)			;514c   ; ...y la copia nueva
	ld (de),a			;514d
L_514E:
	inc de			;514e
	inc hl			;514f
	res 5,(ix+001h)		;5150   ; el volumen: 0xD2A1 bit 5
	ld a,(bc)			;5154   ; distinto?
	cp (hl)			;5155
	jr z,L_515E		;5156
	set 5,(ix+001h)		;5158
	ld a,(hl)			;515c   ; la copia nueva
	ld (bc),a			;515d
L_515E:
	inc bc			;515e   ; el canal 5 (0xD1C0): 0xD2A1 bits 0-1 y el 6
	ld hl,0d1cah		;515f
	ld a,(de)			;5162
	res 0,(ix+001h)		;5163   ; igual?
	cp (hl)			;5167
	jr z,L_5170		;5168
	set 0,(ix+001h)		;516a   ; no: marca y copia
	ld a,(hl)			;516e
	ld (de),a			;516f
L_5170:
	inc de			;5170
	inc hl			;5171
	ld a,(de)			;5172   ; el periodo alto del canal 8: distinto?
	res 1,(ix+001h)		;5173
	cp (hl)			;5177
	jr z,L_5180		;5178
	set 1,(ix+001h)		;517a   ; la marca (0xD2A1 bit 1)...
	ld a,(hl)			;517e   ; ...y la copia nueva
	ld (de),a			;517f
L_5180:
	inc de			;5180
	inc hl			;5181
	res 6,(ix+001h)		;5182   ; el volumen: 0xD2A1 bit 6
	ld a,(bc)			;5186   ; distinto?
	cp (hl)			;5187
	jr z,L_5190		;5188
	set 6,(ix+001h)		;518a
	ld a,(hl)			;518e   ; la copia nueva
	ld (bc),a			;518f
L_5190:
	inc bc			;5190
	ret			;5191
canales_que_suenan:		; E = un bit por canal del SCC con algo puesto en +0x0D; si no es lo de la copia (0xD2B1), copia nueva y 0xD2A1 bit 7
	ld e,000h		;5192   ; ninguno
	ld hl,0d0cdh		;5194   ; el canal 1 (0xD0CD)
	ld c,001h		;5197   ; su bit
	ld a,(hl)			;5199   ; algo puesto?
	or a			;519a
	jr z,L_519E		;519b
	ld a,c			;519d   ; si: su bit a E
L_519E:
	or e			;519e
	ld e,a			;519f
	ld hl,0d10dh		;51a0   ; el 2 (0xD10D)
	sla c		;51a3   ; el bit siguiente
	ld a,(hl)			;51a5
	or a			;51a6
	jr z,L_51AA		;51a7
	ld a,c			;51a9
L_51AA:
	or e			;51aa
	ld e,a			;51ab
	ld hl,0d14dh		;51ac   ; el modo del canal 6 (0xD14D)
	sla c		;51af   ; su bit
	ld a,(hl)			;51b1
	or a			;51b2
	jr z,L_51B6		;51b3
	ld a,c			;51b5
L_51B6:
	or e			;51b6
	ld e,a			;51b7
	ld hl,0d18dh		;51b8   ; el del 7 (0xD18D)
	sla c		;51bb   ; su bit
	ld a,(hl)			;51bd
	or a			;51be
	jr z,L_51C2		;51bf
	ld a,c			;51c1
L_51C2:
	or e			;51c2
	ld e,a			;51c3
	ld hl,0d1cdh		;51c4   ; el del 8 (0xD1CD)
	sla c		;51c7   ; su bit
	ld a,(hl)			;51c9
	or a			;51ca
	jr z,L_51CE		;51cb
	ld a,c			;51cd
L_51CE:
	or e			;51ce
	ld e,a			;51cf
	ld hl,0d2b1h		;51d0   ; la copia
	ld a,(hl)			;51d3
	cp e			;51d4   ; igual?
	jr z,L_51DE		;51d5
	ld (hl),e			;51d7   ; no: la nueva...
	ld hl,0d2a1h		;51d8   ; ...y su marca (0xD2A1 bit 7)
	set 7,(hl)		;51db
	ret			;51dd
L_51DE:
	ld hl,0d2a1h		;51de   ; igual: sin marca
	res 7,(hl)		;51e1
	ret			;51e3
escribe_marcados:		; los 16 registros 0xB8A0-0xB8AF: el que tenga la marca puesta, de la copia al SCC
	ld ix,0d2a0h		;51e4   ; las marcas
	ld hl,0d2a2h		;51e8   ; las copias
	ld de,0b8a0h		;51eb   ; el primer registro: el periodo del canal 1 (0xB8A0)
	bit 0,(ix+000h)		;51ee   ; cambio?
	jr z,L_51F7		;51f2
	call escribe_registro		;51f4   ; si: lo escribe
L_51F7:
	inc hl			;51f7   ; el siguiente
	inc de			;51f8
	bit 1,(ix+000h)		;51f9   ; y asi con los 16 (bits de 0xD2A0 y luego 0xD2A1)
	jr z,L_5202		;51fd
	call escribe_registro		;51ff
L_5202:
	inc hl			;5202
	inc de			;5203
	bit 2,(ix+000h)		;5204
	jr z,L_520D		;5208
	call escribe_registro		;520a
L_520D:
	inc hl			;520d
	inc de			;520e
	bit 3,(ix+000h)		;520f
	jr z,L_5218		;5213
	call escribe_registro		;5215
L_5218:
	inc hl			;5218
	inc de			;5219
	bit 4,(ix+000h)		;521a
	jr z,L_5223		;521e
	call escribe_registro		;5220
L_5223:
	inc hl			;5223
	inc de			;5224
	bit 5,(ix+000h)		;5225
	jr z,L_522E		;5229
	call escribe_registro		;522b
L_522E:
	inc hl			;522e
	inc de			;522f
	bit 6,(ix+000h)		;5230
	jr z,L_5239		;5234
	call escribe_registro		;5236
L_5239:
	inc hl			;5239
	inc de			;523a
	bit 7,(ix+000h)		;523b
	jr z,L_5244		;523f
	call escribe_registro		;5241
L_5244:
	inc hl			;5244
	inc de			;5245
	bit 0,(ix+001h)		;5246
	jr z,L_524F		;524a
	call escribe_registro		;524c
L_524F:
	inc hl			;524f
	inc de			;5250
	bit 1,(ix+001h)		;5251
	jr z,L_525A		;5255
	call escribe_registro		;5257
L_525A:
	inc hl			;525a
	inc de			;525b
	bit 2,(ix+001h)		;525c
	jr z,L_5265		;5260
	call escribe_registro		;5262
L_5265:
	inc hl			;5265
	inc de			;5266
	bit 3,(ix+001h)		;5267
	jr z,L_5270		;526b
	call escribe_registro		;526d
L_5270:
	inc hl			;5270
	inc de			;5271
	bit 4,(ix+001h)		;5272
	jr z,L_527B		;5276
	call escribe_registro		;5278
L_527B:
	inc hl			;527b
	inc de			;527c
	bit 5,(ix+001h)		;527d
	jr z,L_5286		;5281
	call escribe_registro		;5283
L_5286:
	inc hl			;5286
	inc de			;5287
	bit 6,(ix+001h)		;5288
	jr z,L_5291		;528c
	call escribe_registro		;528e
L_5291:
	inc hl			;5291
	inc de			;5292
	bit 7,(ix+001h)		;5293   ; el ultimo, 0xB8AF (los que suenan)
	ret z			;5297
	call escribe_registro		;5298   ; ...lo escribe
	ret			;529b
escribe_registro:		; (DE) = (HL) en el SCC: 0x80 en 0xB000 abre sus registros en 0xB800 y 3 vuelve a poner el banco 3 de RAM
	ld a,080h		;529c   ; 0x80...
	ld (0b000h),a		;529e   ; ...en el banco de 0xB000: los registros del SCC
	ld a,(hl)			;52a1   ; la copia
	ld (de),a			;52a2   ; al registro
	ld a,003h		;52a3   ; y el banco 3 de RAM otra vez
	ld (0b000h),a		;52a5
	ret			;52a8
ondas_nuevas:		; canal a canal del SCC: con +0x0F bit 7 (onda nueva) copia la onda de +0x27-+0x28 a sus 32 bytes (0xB800, 0xB820... 0xB880); con +0x0D bit 6 (la que cambia) la marca sigue puesta y se copia saltando +0x31
	ld ix,0d0c0h		;52a9   ; el canal 1
	bit 7,(ix+00fh)		;52ad   ; onda nueva?
	jr z,L_52D8		;52b1
	res 7,(ix+00fh)		;52b3   ; ya se atiende
	ld e,(ix+027h)		;52b7   ; la onda
	ld d,(ix+028h)		;52ba
	bit 6,(ix+00dh)		;52bd   ; la que cambia?
	jr z,L_52D1		;52c1
	set 7,(ix+00fh)		;52c3   ; si: se volvera a copiar el cuadro siguiente
	ex de,hl			;52c7
	ld de,0b800h		;52c8   ; la onda del canal 1
	call onda_que_cambia_al_scc		;52cb   ; onda_que_cambia_al_scc: la onda que cambia: 32 bytes de HL saltando IX+31
	jp L_52D8		;52ce
L_52D1:
	ex de,hl			;52d1   ; no: la onda tal cual
	ld de,0b800h		;52d2
	call onda_al_scc		;52d5   ; copia entera
L_52D8:
	ld ix,0d100h		;52d8   ; el canal 2, igual (0xB820)
	bit 7,(ix+00fh)		;52dc   ; mira el bit 7 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	jr z,L_5307		;52e0
	res 7,(ix+00fh)		;52e2   ; pone a cero el bit 7 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ld e,(ix+027h)		;52e6
	ld d,(ix+028h)		;52e9
	bit 6,(ix+00dh)		;52ec   ; con la onda que cambia (IX+0D bit 6), saltando IX+31 entre muestras, y otra vez al cuadro siguiente
	jr z,L_5300		;52f0
	set 7,(ix+00fh)		;52f2   ; pone a uno el bit 7 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ex de,hl			;52f6
	ld de,0b820h		;52f7
	call onda_que_cambia_al_scc		;52fa   ; copia 32 muestras avanzando IX+31 cada vez
	jp L_5307		;52fd
L_5300:
	ex de,hl			;5300
	ld de,0b820h		;5301
	call onda_al_scc		;5304
L_5307:
	ld ix,0d140h		;5307   ; el 3 (0xB840)
	bit 7,(ix+00fh)		;530b   ; mira el bit 7 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	jr z,L_5336		;530f
	res 7,(ix+00fh)		;5311   ; pone a cero el bit 7 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ld e,(ix+027h)		;5315
	ld d,(ix+028h)		;5318
	bit 6,(ix+00dh)		;531b   ; mira el bit 6 de las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
	jr z,L_532F		;531f
	set 7,(ix+00fh)		;5321   ; pone a uno el bit 7 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ex de,hl			;5325
	ld de,0b840h		;5326
	call onda_que_cambia_al_scc		;5329   ; copia 32 muestras avanzando IX+31 cada vez
	jp L_5336		;532c
L_532F:
	ex de,hl			;532f
	ld de,0b840h		;5330
	call onda_al_scc		;5333   ; onda_al_scc: los 32 bytes de la onda de HL al canal DE del SCC, con los canales apagados mientras
L_5336:
	ld ix,0d180h		;5336   ; el 4 (0xB860)
	bit 7,(ix+00fh)		;533a   ; mira el bit 7 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	jr z,L_5365		;533e
	res 7,(ix+00fh)		;5340   ; pone a cero el bit 7 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ld e,(ix+027h)		;5344
	ld d,(ix+028h)		;5347
	bit 6,(ix+00dh)		;534a   ; mira el bit 6 de las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
	jr z,L_535E		;534e
	set 7,(ix+00fh)		;5350   ; pone a uno el bit 7 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ex de,hl			;5354
	ld de,0b860h		;5355
	call onda_que_cambia_al_scc		;5358   ; copia 32 muestras avanzando IX+31 cada vez
	jp L_5365		;535b
L_535E:
	ex de,hl			;535e
	ld de,0b860h		;535f
	call onda_al_scc		;5362   ; onda_al_scc: los 32 bytes de la onda de HL al canal DE del SCC, con los canales apagados mientras
L_5365:
	ld ix,0d1c0h		;5365   ; el 5 (0xB880: en este modo tiene onda propia)
	bit 7,(ix+00fh)		;5369   ; mira el bit 7 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ret z			;536d
	res 7,(ix+00fh)		;536e   ; pone a cero el bit 7 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ld e,(ix+027h)		;5372
	ld d,(ix+028h)		;5375
	bit 6,(ix+00dh)		;5378   ; mira el bit 6 de las marcas IX+0D (bits 0-1 tono y ruido, 2-3 la envolvente del PSG, 4-7 la onda que cambia)
	jr z,L_5389		;537c
	set 7,(ix+00fh)		;537e   ; pone a uno el bit 7 de las marcas IX+0F (la envolvente de volumen; bit 7: onda nueva al SCC)
	ex de,hl			;5382
	ld de,0b880h		;5383
	jp onda_que_cambia_al_scc		;5386   ; onda_que_cambia_al_scc: la onda que cambia: 32 bytes de HL saltando IX+31
L_5389:
	ex de,hl			;5389
	ld de,0b880h		;538a
onda_al_scc:		; los 32 bytes de HL al SCC en DE, con los canales callados mientras (0xB8AF = 0) y luego los de la copia 0xD2B1
	ld a,080h		;538d   ; 0x80...
	ld (0b000h),a		;538f   ; ...en 0xB000: los registros del SCC
	xor a			;5392   ; ninguno suena...
	ld (0b8afh),a		;5393   ; ...mientras se cambia la onda
	ld b,020h		;5396   ; 32 bytes
L_5398:
	ld a,(hl)			;5398   ; uno
	ld (de),a			;5399
	inc hl			;539a
	inc de			;539b
	djnz L_5398		;539c   ; los 32
	ld hl,0b8afh		;539e   ; los que suenan...
	ld de,0d2b1h		;53a1   ; ...los de la copia
	ld a,(de)			;53a4
	ld (hl),a			;53a5
	ld a,003h		;53a6   ; y el banco 3 de RAM
	ld (0b000h),a		;53a8
	ret			;53ab
onda_que_cambia_al_scc:		; 32 bytes de HL al SCC en DE, sumando +0x31 a L tras cada uno
	ld a,080h		;53ac   ; 0x80...
	ld (0b000h),a		;53ae   ; ...en 0xB000: los registros del SCC
	ld b,020h		;53b1   ; 32 bytes
L_53B3:
	ld a,(hl)			;53b3   ; uno
	ld (de),a			;53b4
	ld a,l			;53b5   ; el siguiente: +0x31 mas alla
	add a,(ix+031h)		;53b6
	ld l,a			;53b9
	jr nc,L_53BD		;53ba   ; con acarreo
	inc h			;53bc
L_53BD:
	inc de			;53bd
	djnz L_53B3		;53be   ; los 32
	ld a,003h		;53c0   ; el banco 3 de RAM
	ld (0b000h),a		;53c2
	ret			;53c5

; ----------------------------------------------------------------------
; DATOS tabla_musicas (tramo): 22 punteros, uno por musica (A and 0x7F), a su
;   cabecera; la entrada 0 no se pide; leidos 42 de 44 bytes con todas las
;   piezas y efectos que pide el juego (tools/lee_datos_scc.py)
;   0x53c6..0x53f0  (42 bytes)  de 0x53c4..0x53f0 (44 bytes)
DATA_tabla_musicas_53C6:
	defw 053f0h,053f0h,053f0h,053f0h,053f0h,053f0h,053f0h,053f0h	; 53c6
	defw 053f0h,053f0h,05420h,053fch,05420h,05420h,05408h,05420h	; 53d6
	defw 05420h,05414h,05420h,05420h,05420h	; 53e6

; ----------------------------------------------------------------------
; DATOS cabeceras_musicas: las cabeceras: empieza_musica (0x41E1) copia 18
;   bytes de cada una (canales, prioridad y una direccion por canal); se
;   solapan y la ultima sigue en las envolventes; leidos 60 de 60 bytes con
;   todas las piezas y efectos que pide el juego (tools/lee_datos_scc.py)
;   0x53f0..0x542c  (60 bytes)
DATA_cabeceras_musicas:
	defb 01fh,010h,051h,066h,013h,067h,0c9h,067h,0a7h,068h,06eh,069h,01fh,010h,055h,06ch	; 53f0  ..Qf.g.g.hni..Ul
	defb 07ah,06ch,0a7h,06ch,0d3h,06ch,002h,06dh,01fh,010h,054h,06bh,08eh,06bh,0b9h,06bh	; 5400  zl.l.l.m..Tk.k.k
	defb 0e4h,06bh,028h,06ch,01fh,010h,042h,06ah,06ah,06ah,0a4h,06ah,0e5h,06ah,018h,06bh	; 5410  .k(l..Bjjj.j.j.k
	defb 01fh,010h,029h,06dh,029h,06dh,029h,06dh,029h,06dh,029h,06dh	; 5420  ..)m)m)m)m)m

; ----------------------------------------------------------------------
; DATOS envolventes: las tablas de envolventes de volumen (tabla_b2_0 a
;   tabla_b4, segun +9 bits 2-4) y sus pasos; leidos 6 de 540 bytes con todas
;   las piezas y efectos que pide el juego (tools/lee_datos_scc.py)
;   0x542c..0x5648  (540 bytes)
DATA_envolventes:
	defb 040h,054h,047h,054h,054h,054h,069h,054h,082h,054h,09ah,054h,0b3h,054h,0cch,054h	; 542c  @TGTTTiT.T.T.T.T
	defb 0e7h,054h,004h,055h,0e1h,001h,0e4h,000h,007h,005h,0ffh,0e3h,001h,0e4h,000h,08ah	; 543c  .T.U............
	defb 000h,0e1h,004h,006h,005h,004h,003h,0ffh,0e1h,001h,0e4h,014h,007h,0e2h,001h,072h	; 544c  ...............r
	defb 000h,0e1h,002h,0e4h,010h,003h,002h,0e1h,001h,0e4h,006h,002h,0ffh,0e2h,001h,0e5h	; 545c  ................
	defb 00ah,000h,042h,0c1h,0b0h,0e8h,0e1h,001h,0e4h,008h,008h,007h,006h,005h,004h,003h	; 546c  ..B.............
	defb 002h,002h,001h,001h,000h,0ffh,0e2h,002h,0e5h,009h,000h,0d0h,0a2h,080h,0e1h,002h	; 547c  ................
	defb 0e4h,007h,006h,0e1h,001h,0e4h,003h,005h,004h,003h,002h,001h,000h,0ffh,0e2h,001h	; 548c  ................
	defb 0a1h,02ah,091h,04ah,081h,055h,071h,060h,061h,06ah,051h,075h,041h,080h,031h,08ah	; 549c  .*.J.Uq`ajQuA.1.
	defb 021h,095h,011h,0a0h,001h,0b0h,0ffh,0e2h,001h,0b1h,05ah,091h,080h,081h,08ah,071h	; 54ac  !.........Z....q
	defb 095h,061h,0a0h,051h,0aah,041h,0b5h,031h,0c0h,021h,0cah,011h,0d5h,001h,0e0h,0ffh	; 54bc  .a.Q.A.1.!......
	defb 0e2h,001h,0b1h,095h,0a1h,0c0h,091h,0cah,0b1h,0d5h,071h,0e0h,061h,0eah,051h,0f5h	; 54cc  ..........q.a.Q.
	defb 042h,000h,032h,00ah,022h,015h,012h,020h,002h,030h,0ffh,0e2h,001h,0c1h,0e0h,0b2h	; 54dc  B.2.".. .0......
	defb 010h,0a2h,01ah,092h,025h,082h,030h,072h,03ah,062h,045h,052h,050h,042h,05ah,032h	; 54ec  ....%.0r:bERPBZ2
	defb 065h,022h,070h,012h,07ah,002h,085h,0ffh,0e2h,001h,0e5h,009h,001h,0a0h,094h,050h	; 54fc  e"p.z..........P
	defb 096h,000h,097h,000h,098h,000h,0ffh,027h,055h,02eh,055h,03fh,055h,04eh,055h,066h	; 550c  .......'U.U?UNUf
	defb 055h,07dh,055h,095h,055h,0aeh,055h,0c9h,055h,0deh,055h,0e1h,001h,0e4h,000h,007h	; 551c  U}U.U.U.U.U.....
	defb 005h,0ffh,0e3h,001h,0e4h,000h,098h,000h,0e1h,003h,007h,006h,005h,004h,003h,002h	; 552c  ................
	defb 001h,000h,0ffh,0e2h,001h,0e5h,009h,003h,000h,093h,0d0h,096h,000h,097h,000h,098h	; 553c  ................
	defb 000h,0ffh,0e2h,002h,0e5h,009h,001h,020h,0a3h,000h,0e1h,002h,0e4h,007h,006h,0e1h	; 554c  ....... ........
	defb 001h,0e4h,003h,005h,004h,003h,002h,001h,000h,0ffh,0e3h,001h,0e4h,008h,0a2h,000h	; 555c  ................
	defb 0e4h,000h,0e2h,001h,082h,0a0h,0e0h,005h,0e1h,001h,006h,005h,004h,003h,002h,001h	; 556c  ................
	defb 0ffh,0e2h,002h,0e5h,009h,000h,090h,0a2h,080h,0e1h,002h,0e4h,007h,006h,0e1h,001h	; 557c  ................
	defb 0e4h,003h,005h,004h,003h,002h,001h,000h,0ffh,0e2h,001h,0a1h,02ah,091h,04ah,081h	; 558c  ............*.J.
	defb 055h,071h,060h,061h,06ah,051h,075h,041h,080h,031h,08ah,021h,095h,011h,0a0h,001h	; 559c  Uq`ajQuA.1.!....
	defb 0b0h,0ffh,0e2h,001h,0a1h,000h,091h,00ah,081h,015h,071h,020h,071h,02ah,071h,035h	; 55ac  ..........q q*q5
	defb 071h,040h,071h,04ah,071h,055h,071h,060h,071h,06ah,071h,075h,0ffh,0c1h,095h,0b1h	; 55bc  q@qJqUq`qjqu....
	defb 08ah,0a1h,080h,091h,075h,091h,06ah,091h,060h,091h,055h,091h,04ah,091h,040h,081h	; 55cc  ....u.j.`.U.J.@.
	defb 035h,0ffh,0c2h,000h,0b2h,00ah,0a2h,015h,092h,020h,092h,02ah,092h,035h,092h,040h	; 55dc  5........ .*.5.@
	defb 092h,04ah,092h,055h,092h,060h,092h,06ah,092h,075h,092h,080h,092h,08ah,082h,095h	; 55ec  .J.U.`.j.u......
	defb 0ffh,015h,056h,015h,056h,015h,056h,015h,056h,015h,056h,015h,056h,015h,056h,015h	; 55fc  ..V.V.V.V.V.V.V.
	defb 056h,015h,056h,015h,056h,015h,056h,015h,056h,0ffh,02eh,056h,02eh,056h,02eh,056h	; 560c  V.V.V.V.V..V.V.V
	defb 02eh,056h,02eh,056h,02eh,056h,02eh,056h,02eh,056h,02eh,056h,02eh,056h,02eh,056h	; 561c  .V.V.V.V.V.V.V.V
	defb 02eh,056h,0ffh,047h,056h,047h,056h,047h,056h,047h,056h,047h,056h,047h,056h,047h	; 562c  .V.GVGVGVGVGVGVG
	defb 056h,047h,056h,047h,056h,047h,056h,047h,056h,047h,056h,0ffh	; 563c  VGVGVGVGVGV.

; ----------------------------------------------------------------------
; DATOS tabla_ondas: 140 punteros a las ondas (orden 0xF8); leidos 20 de 280
;   bytes con todas las piezas y efectos que pide el juego
;   (tools/lee_datos_scc.py)
;   0x5648..0x5760  (280 bytes)
DATA_tabla_ondas:
	defw 05c88h,05ca8h,05cc8h,05ce8h,05d08h,05d28h,05d48h,05d68h	; 5648
	defw 05d88h,05da8h,05dc8h,05de8h,05e08h,05e28h,05e48h,05e68h	; 5658
	defw 05e88h,05ea8h,05ec8h,05ee8h,05f08h,05f28h,05f48h,05f68h	; 5668
	defw 05f88h,05fa8h,05fc8h,05fe8h,06008h,06028h,06048h,06068h	; 5678
	defw 06088h,060a8h,060c8h,060e8h,06108h,06128h,06148h,06168h	; 5688
	defw 06188h,061a8h,061c8h,061e8h,06208h,06228h,06248h,06268h	; 5698
	defw 06288h,062a8h,062c8h,062e8h,062e8h,062e8h,062e8h,062e8h	; 56a8
	defw 062e8h,062e8h,062e8h,062e8h,062e8h,062e8h,062e8h,062e8h	; 56b8
	defw 05760h,05780h,057a0h,057c0h,057e0h,05800h,05820h,05840h	; 56c8
	defw 05860h,05880h,058a0h,058c0h,058e0h,05900h,05920h,05940h	; 56d8
	defw 05960h,05980h,059a0h,059c0h,059e0h,05a00h,05a20h,05a40h	; 56e8
	defw 05a60h,05a80h,05aa0h,05ac0h,05ae0h,05b00h,05b20h,05b40h	; 56f8
	defw 05b60h,05b80h,05ba0h,05bc0h,05be0h,05c00h,05760h,05780h	; 5708
	defw 057a0h,057c0h,057e0h,05800h,05820h,05840h,05860h,05880h	; 5718
	defw 058a0h,058c0h,058e0h,05900h,05920h,05940h,05960h,05980h	; 5728
	defw 059a0h,059c0h,059e0h,05a00h,05a20h,05a40h,05a60h,05a80h	; 5738
	defw 05aa0h,05ac0h,05ae0h,05b00h,05b20h,05b40h,05b60h,05b80h	; 5748
	defw 05ba0h,05bc0h,05be0h,05c00h	; 5758

; ----------------------------------------------------------------------
; DATOS ondas: las formas de onda del SCC: 32 muestras desde cada puntero (los
;   punteros van de 32 en 32 y alguno se solapa); leidos 320 de 2984 bytes con
;   todas las piezas y efectos que pide el juego (tools/lee_datos_scc.py)
;   0x5760..0x6308  (2984 bytes)
DATA_ondas:
	defb 000h,07fh,070h,070h,060h,060h,040h,020h,000h,0e0h,0c0h,0a0h,0a0h,090h,090h,080h	; 5760  ..pp``@ ........
	defb 000h,07fh,070h,070h,060h,060h,040h,020h,000h,0e0h,0c0h,0a0h,0a0h,090h,090h,000h	; 5770  ..pp``@ ........
	defb 080h,07fh,080h,070h,080h,060h,080h,050h,080h,040h,080h,030h,080h,020h,080h,010h	; 5780  ...p.`.P.@.0. ..
	defb 080h,000h,080h,0f0h,080h,0e0h,080h,0d0h,080h,0c0h,080h,0b0h,080h,0a0h,080h,090h	; 5790  ................
	defb 080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh	; 57a0  ................
	defb 080h,07fh,080h,060h,080h,040h,080h,010h,080h,0f0h,080h,0d0h,080h,0b0h,080h,090h	; 57b0  ...`.@..........
	defb 000h,080h,020h,080h,040h,080h,060h,080h,07fh,080h,060h,080h,040h,080h,020h,080h	; 57c0  .. .@.`...`.@. .
	defb 000h,080h,0e0h,080h,0c0h,080h,0a0h,080h,0a0h,080h,0c0h,080h,0e0h,080h,000h,080h	; 57d0  ................
	defb 080h,080h,080h,080h,080h,080h,010h,080h,080h,080h,080h,080h,080h,080h,080h,07fh	; 57e0  ................
	defb 090h,060h,090h,040h,080h,020h,080h,0f0h,080h,0d0h,080h,0b0h,080h,090h,080h,080h	; 57f0  .`.@. ..........
	defb 000h,07fh,000h,080h,020h,0d0h,080h,0b0h,080h,088h,0a0h,0e0h,020h,048h,060h,070h	; 5800  .... ....... H`p
	defb 07fh,070h,060h,048h,020h,0e0h,0a0h,088h,080h,0b0h,080h,0d0h,020h,080h,000h,07fh	; 5810  .p`H ....... ...
	defb 000h,07fh,07ah,072h,06ah,060h,052h,042h,030h,010h,0f0h,0c0h,0a8h,098h,08ah,084h	; 5820  ..zrj`RB0.......
	defb 080h,07fh,000h,080h,060h,000h,080h,030h,0e0h,080h,000h,0c0h,080h,0d0h,0b0h,080h	; 5830  ....`..0........
	defb 080h,000h,07fh,07dh,07ah,077h,075h,072h,070h,000h,080h,082h,085h,087h,08ah,08ch	; 5840  ...}zwurp.......
	defb 090h,050h,090h,0a0h,090h,0c0h,000h,030h,060h,070h,07fh,050h,020h,0f0h,0c0h,090h	; 5850  .P.....0`p.P ...
	defb 080h,080h,080h,080h,080h,080h,080h,010h,080h,080h,080h,080h,080h,080h,080h,080h	; 5860  ................
	defb 070h,080h,050h,080h,028h,080h,008h,080h,0e8h,080h,0c8h,080h,0a8h,080h,088h,080h	; 5870  p.P.(...........
	defb 080h,080h,080h,080h,080h,080h,080h,080h,07fh,080h,080h,080h,080h,080h,080h,080h	; 5880  ................
	defb 080h,090h,080h,0b8h,080h,0e0h,080h,008h,080h,008h,080h,0e0h,080h,0b8h,080h,090h	; 5890  ................
	defb 080h,098h,0b8h,0e0h,020h,050h,068h,07fh,068h,050h,020h,0f0h,0d0h,0b8h,0a8h,090h	; 58a0  .... Ph.hP .....
	defb 090h,0b8h,080h,000h,080h,040h,080h,07fh,080h,040h,080h,000h,080h,0c0h,090h,090h	; 58b0  .....@...@......
	defb 080h,000h,07fh,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,088h	; 58c0  ................
	defb 0a0h,0b8h,0e0h,010h,030h,044h,05ah,06ah,078h,07fh,080h,080h,080h,080h,080h,080h	; 58d0  ....0DZjx.......
	defb 080h,080h,080h,080h,07fh,080h,090h,0c0h,0e8h,010h,030h,010h,0e8h,0c0h,090h,080h	; 58e0  ..........0.....
	defb 07fh,080h,07fh,080h,07fh,080h,040h,080h,010h,080h,0d0h,080h,0a0h,080h,080h,080h	; 58f0  ......@.........
	defb 080h,07fh,080h,060h,080h,038h,080h,018h,080h,0f8h,080h,0d0h,080h,0b0h,080h,090h	; 5900  ...`.8..........
	defb 080h,084h,08ah,09ah,0b2h,0e0h,000h,018h,020h,018h,080h,080h,080h,080h,080h,080h	; 5910  ........ .......
	defb 080h,0f0h,070h,000h,080h,0d0h,028h,0d0h,080h,0b0h,0e0h,0b0h,080h,090h,0a0h,090h	; 5920  ..p...(.........
	defb 080h,086h,090h,0a0h,0c0h,0e8h,008h,01ah,020h,01ah,008h,0e8h,0c0h,0a0h,090h,086h	; 5930  ........ .......
	defb 000h,010h,020h,02ch,038h,044h,050h,058h,060h,050h,040h,034h,028h,01ch,010h,008h	; 5940  .. ,8DPX`P@4(...
	defb 000h,0f0h,0e0h,0d4h,0c8h,0bch,0b0h,0a8h,0a0h,0b0h,0c0h,0cch,0d8h,0e4h,0f0h,0f8h	; 5950  ................
	defb 080h,060h,050h,024h,00ch,018h,000h,0d0h,0dah,0e0h,0c4h,0c0h,0c0h,0bah,0e6h,0f0h	; 5960  .`P$............
	defb 0e6h,0c4h,0b0h,0bah,0dah,0e0h,0d0h,0dah,0c4h,0bah,0c4h,0bah,092h,090h,0a0h,090h	; 5970  ................
	defb 080h,0b0h,0f0h,005h,0bah,0c0h,030h,013h,0d0h,0b0h,050h,0f4h,010h,040h,05ch,060h	; 5980  ......0...P..@\`
	defb 090h,0b0h,0f8h,008h,0e4h,0b2h,036h,01ah,0b2h,020h,05ah,0f8h,020h,0f8h,040h,060h	; 5990  ......6.. Z. .@`
	defb 080h,0d0h,020h,07fh,040h,000h,0c0h,080h,0d0h,020h,07fh,030h,0d0h,080h,0d0h,030h	; 59a0  .. .@.... .0...0
	defb 07fh,030h,0d0h,080h,0b0h,0e0h,018h,0e0h,0b0h,080h,090h,0a0h,0b0h,0a0h,090h,080h	; 59b0  .0..............
	defb 0a0h,090h,0a0h,0ach,0f0h,00ah,016h,000h,090h,000h,020h,040h,060h,050h,038h,01ch	; 59c0  .......... @`P8.
	defb 0f2h,0e2h,0d6h,0d0h,0d0h,0dah,0dch,0e0h,0e2h,0e2h,0e2h,0e0h,0dch,0d8h,0d0h,0b0h	; 59d0  ................
	defb 080h,0aah,0c8h,000h,024h,040h,05ch,070h,07fh,06ah,04ah,026h,000h,0d0h,0a8h,08ch	; 59e0  ....$@\p.jJ&....
	defb 080h,0aah,0c8h,000h,024h,040h,05ch,070h,07fh,06ah,04ah,026h,000h,0d0h,0a8h,08ch	; 59f0  ....$@\p.jJ&....
	defb 080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh	; 5a00  ................
	defb 080h,070h,080h,050h,080h,030h,080h,010h,080h,0f0h,080h,0d0h,080h,0b0h,080h,090h	; 5a10  .p.P.0..........
	defb 080h,07fh,080h,090h,0a6h,0c8h,0e2h,000h,01ah,030h,042h,054h,062h,06ch,076h,07ch	; 5a20  .........0BTblv|
	defb 07fh,07ch,076h,06ch,062h,054h,042h,030h,01ah,000h,0e2h,0c8h,0a6h,090h,08ch,084h	; 5a30  .|vlbTB0........
	defb 080h,0c8h,020h,07fh,030h,0c8h,080h,090h,0a8h,0c0h,0e0h,000h,020h,038h,050h,060h	; 5a40  .. .0....... 8P`
	defb 070h,078h,07ch,07fh,07ch,078h,070h,060h,050h,038h,020h,000h,0e0h,0c0h,0a8h,090h	; 5a50  px|.|xp`P8 .....
	defb 080h,0c8h,010h,000h,0fah,0fch,0f0h,000h,0e0h,0a0h,0f0h,002h,012h,026h,020h,012h	; 5a60  .............& .
	defb 010h,008h,006h,000h,0fah,0f5h,0f2h,0f5h,00ch,002h,0fch,0f5h,0e5h,0dah,0d0h,09ah	; 5a70  ................
	defb 000h,068h,040h,004h,000h,026h,040h,0f5h,010h,040h,020h,0d0h,0f0h,000h,0c0h,080h	; 5a80  .h@..&@..@ .....
	defb 0d0h,030h,0c0h,0a0h,0b0h,0c0h,080h,0d0h,0f0h,040h,010h,0c0h,0d4h,000h,0c0h,0e0h	; 5a90  .0.......@......
	defb 080h,000h,000h,000h,070h,070h,000h,000h,080h,080h,080h,000h,000h,000h,000h,070h	; 5aa0  ....pp.........p
	defb 070h,070h,080h,07fh,080h,080h,0c0h,000h,020h,034h,040h,034h,020h,000h,0c0h,080h	; 5ab0  pp...... 4@4 ...
	defb 040h,070h,040h,018h,048h,050h,0e8h,0c8h,0e8h,000h,000h,0c8h,0d8h,0e0h,0c0h,096h	; 5ac0  @p@.HP..........
	defb 0c0h,018h,0c0h,0b0h,0b4h,0b0h,098h,088h,060h,07fh,060h,018h,030h,050h,030h,038h	; 5ad0  ........`.`.0P08
	defb 090h,088h,090h,09ch,0b0h,0c0h,0e0h,026h,070h,07ch,070h,056h,040h,020h,010h,0fch	; 5ae0  .......&p|pV@ ..
	defb 0e0h,0fch,010h,024h,040h,054h,072h,07fh,070h,026h,0e0h,0c0h,0b0h,09ch,090h,088h	; 5af0  ...$@Tr.p&......
	defb 090h,0d0h,020h,00ch,0bch,0aah,0e6h,0dch,0bch,0e3h,040h,030h,0e0h,0d0h,010h,006h	; 5b00  .. .......@0....
	defb 0e4h,00ch,070h,050h,0e0h,0d0h,010h,000h,0d0h,0f0h,040h,020h,0c4h,0c0h,0f0h,090h	; 5b10  ..pP......@ ....
	defb 080h,000h,060h,070h,05ch,050h,040h,042h,032h,012h,0f6h,010h,000h,0c0h,0b4h,0ach	; 5b20  ..`p\P@B2.......
	defb 0bch,0d3h,0f0h,002h,000h,0f0h,0c3h,09ch,0bch,0bch,09ch,098h,0a0h,0ach,0b4h,094h	; 5b30  ................
	defb 080h,000h,070h,023h,0f2h,0e0h,0dch,0cch,0c4h,0c4h,0d0h,0d4h,0e0h,0f0h,0f4h,0feh	; 5b40  ..p#............
	defb 010h,01ah,026h,034h,030h,034h,034h,02ch,03ch,022h,014h,0fch,0ech,0cch,0b0h,090h	; 5b50  ..&4044,<"......
	defb 080h,0c4h,0c0h,0c0h,006h,0e4h,030h,01ah,070h,03ah,040h,040h,0fch,016h,0c0h,090h	; 5b60  ......0.p:@@....
	defb 0c4h,0c0h,0c0h,004h,0e8h,030h,018h,070h,03ch,040h,040h,0feh,013h,0e0h,0a0h,090h	; 5b70  .....0.p<@@.....
	defb 080h,0a0h,0c0h,0cch,0c0h,0bch,0c0h,0c4h,0e0h,024h,0f0h,058h,04ch,04ah,03ch,050h	; 5b80  .........$.XLJ<P
	defb 07fh,060h,040h,030h,040h,046h,040h,046h,03ch,020h,0c6h,0f2h,0a4h,0b4h,0b6h,0a0h	; 5b90  .`@0@F@F< ......
	defb 000h,000h,000h,000h,000h,000h,000h,000h,040h,07fh,07fh,07fh,040h,000h,000h,000h	; 5ba0  ........@...@...
	defb 0c0h,080h,080h,080h,080h,080h,0c0h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5bb0  ................
	defb 000h,07fh,07ah,078h,06ch,05ch,03ch,024h,000h,0e0h,0c6h,0a8h,092h,08ah,084h,080h	; 5bc0  ..zxl\<$........
	defb 000h,07fh,07fh,07fh,07fh,07fh,07fh,07fh,000h,080h,080h,080h,080h,080h,080h,080h	; 5bd0  ................
	defb 080h,080h,0e8h,018h,038h,066h,078h,07fh,080h,080h,080h,080h,080h,080h,080h,09ch	; 5be0  ....8fx.........
	defb 080h,0dch,080h,020h,0d0h,080h,07fh,080h,0d0h,020h,080h,0dch,080h,09ch,080h,088h	; 5bf0  ... ..... ......
	defb 080h,07fh,050h,0f0h,0a2h,0a0h,0a6h,0d0h,0f4h,022h,020h,044h,044h,010h,024h,022h	; 5c00  ..P......" DD.$"
	defb 0e0h,0e2h,0fch,0dch,0e0h,00ch,014h,03ch,05ch,070h,060h,030h,0f0h,090h,0f0h,0a0h	; 5c10  .......<\p`0....
	defb 088h,05ch,0a8h,05ch,0c8h,05ch,0e8h,05ch,008h,05dh,028h,05dh,048h,05dh,068h,05dh	; 5c20  .\.\.\.\.](]H]h]
	defb 088h,05dh,0a8h,05dh,0c8h,05dh,0e8h,05dh,008h,05eh,028h,05eh,048h,05eh,068h,05eh	; 5c30  .].].].].^(^H^h^
	defb 088h,05eh,0a8h,05eh,0c8h,05eh,0e8h,05eh,008h,05fh,028h,05fh,048h,05fh,068h,05fh	; 5c40  .^.^.^.^._(_H_h_
	defb 088h,05fh,0a8h,05fh,0c8h,05fh,0e8h,05fh,008h,060h,028h,060h,048h,060h,068h,060h	; 5c50  ._._._._.`(`H`h`
	defb 088h,060h,0a8h,060h,0c8h,060h,0e8h,060h,008h,061h,028h,061h,048h,061h,068h,061h	; 5c60  .`.`.`.`.a(aHaha
	defb 088h,061h,0a8h,061h,0c8h,061h,0e8h,061h,008h,062h,028h,062h,048h,062h,068h,062h	; 5c70  .a.a.a.a.b(bHbhb
	defb 088h,062h,0a8h,062h,0c8h,062h,0e8h,062h,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh	; 5c80  .b.b.b.b........
	defb 07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,080h,080h,080h,080h,080h,080h,080h,080h	; 5c90  ................
	defb 080h,080h,080h,080h,080h,080h,080h,000h,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh	; 5ca0  ................
	defb 080h,080h,080h,080h,080h,080h,080h,080h,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh	; 5cb0  ................
	defb 080h,080h,080h,080h,080h,080h,080h,080h,000h,0f8h,0f0h,0e8h,0e0h,0d8h,0d0h,0c8h	; 5cc0  ................
	defb 0c0h,0b8h,0b0h,0a8h,0a0h,098h,090h,088h,080h,078h,070h,068h,060h,058h,050h,048h	; 5cd0  .........xph`XPH
	defb 040h,038h,030h,028h,020h,018h,010h,008h,000h,0f0h,0e0h,0d0h,0c0h,0b0h,0a0h,090h	; 5ce0  @80( ...........
	defb 080h,070h,060h,050h,040h,030h,020h,010h,000h,0f0h,0e0h,0d0h,0c0h,0b0h,0a0h,090h	; 5cf0  .p`P@0 .........
	defb 080h,070h,060h,050h,040h,030h,020h,010h,000h,04eh,062h,06dh,075h,07ah,07dh,07eh	; 5d00  .p`P@0 ..Nbmuz}~
	defb 07fh,07eh,07dh,07ah,075h,06dh,062h,04eh,000h,0b1h,09dh,092h,08ah,085h,082h,081h	; 5d10  .~}zumbN........
	defb 080h,081h,082h,085h,08ah,092h,09dh,0b1h,000h,019h,031h,047h,05ah,06ah,075h,07dh	; 5d20  ..........1GZju}
	defb 07fh,07dh,075h,06ah,05ah,047h,031h,019h,000h,0e7h,0cfh,0b9h,0a6h,096h,08bh,083h	; 5d30  .}ujZG1.........
	defb 080h,083h,08bh,096h,0a6h,0b9h,0cfh,0e7h,000h,0f0h,0e0h,0d0h,0c0h,0b0h,0a0h,090h	; 5d40  ................
	defb 080h,090h,0a0h,0b0h,0c0h,0d0h,0e0h,0f0h,000h,010h,020h,030h,040h,050h,060h,070h	; 5d50  .......... 0@P`p
	defb 07fh,070h,060h,050h,040h,030h,020h,010h,000h,0e0h,0c0h,0a0h,080h,0a0h,0c0h,0e0h	; 5d60  .p`P@0 .........
	defb 000h,020h,040h,060h,07fh,060h,040h,020h,000h,0e0h,0c0h,0a0h,080h,0a0h,0c0h,0e0h	; 5d70  . @`.`@ ........
	defb 000h,020h,040h,060h,07fh,060h,040h,020h,000h,019h,031h,047h,05ah,06ah,075h,07dh	; 5d80  . @`.`@ ..1GZju}
	defb 07fh,07dh,075h,06ah,05ah,047h,031h,019h,000h,0f0h,0e0h,0d0h,0c0h,0b0h,0a0h,090h	; 5d90  .}ujZG1.........
	defb 080h,090h,0a0h,0b0h,0c0h,0d0h,0e0h,0f0h,000h,019h,031h,047h,05ah,06ah,075h,07dh	; 5da0  ..........1GZju}
	defb 07fh,07dh,075h,06ah,05ah,047h,031h,019h,000h,0e0h,0c0h,0a0h,080h,0a0h,0c0h,0e0h	; 5db0  .}ujZG1.........
	defb 000h,020h,040h,060h,07fh,060h,040h,020h,000h,019h,031h,047h,05ah,06ah,075h,07dh	; 5dc0  . @`.`@ ..1GZju}
	defb 07fh,07dh,075h,06ah,05ah,047h,031h,019h,080h,090h,0a0h,0b0h,0c0h,0d0h,0e0h,0f0h	; 5dd0  .}ujZG1.........
	defb 000h,010h,020h,030h,040h,050h,060h,070h,000h,019h,031h,047h,05ah,06ah,075h,07dh	; 5de0  .. 0@P`p..1GZju}
	defb 07fh,07dh,075h,06ah,05ah,047h,031h,019h,080h,0a0h,0c0h,0e0h,000h,020h,040h,060h	; 5df0  .}ujZG1...... @`
	defb 080h,0a0h,0c0h,0e0h,000h,020h,040h,060h,001h,02ah,040h,050h,05ch,068h,070h,078h	; 5e00  ..... @`.*@P\hpx
	defb 07fh,078h,070h,068h,05ch,050h,040h,02ah,0ffh,0d6h,0c0h,0b0h,0a4h,098h,090h,088h	; 5e10  .xph\P@*........
	defb 081h,088h,090h,098h,0a4h,0b0h,0c0h,0d6h,000h,040h,07fh,040h,001h,0c0h,081h,0c0h	; 5e20  .........@.@....
	defb 001h,040h,07fh,040h,001h,0c0h,001h,040h,001h,0e0h,001h,020h,001h,0f0h,001h,010h	; 5e30  .@.@...@... ....
	defb 001h,0ffh,0ffh,0ffh,0ffh,040h,040h,040h,078h,070h,068h,060h,058h,050h,048h,040h	; 5e40  .....@@@xph`XPH@
	defb 038h,030h,028h,020h,018h,010h,008h,000h,078h,070h,068h,060h,058h,050h,048h,040h	; 5e50  80( ....xph`XPH@
	defb 038h,030h,028h,020h,018h,010h,008h,000h,080h,080h,080h,080h,080h,080h,080h,080h	; 5e60  80( ............
	defb 080h,080h,080h,080h,080h,080h,080h,080h,000h,000h,000h,000h,000h,000h,000h,000h	; 5e70  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,040h,07fh,040h,001h,010h,020h,02dh	; 5e80  .........@.@.. -
	defb 037h,044h,04eh,059h,063h,06ch,073h,078h,07ch,07fh,07ch,078h,073h,06ch,059h,04eh	; 5e90  7DNYclsx|.|xslYN
	defb 044h,037h,02dh,020h,010h,003h,002h,001h,000h,040h,07fh,040h,010h,001h,0eah,0d6h	; 5ea0  D7- .....@.@....
	defb 0c3h,0b9h,0afh,0a4h,09ch,095h,08fh,08ah,086h,083h,081h,083h,086h,08ah,08fh,095h	; 5eb0  ................
	defb 09ch,0a4h,0afh,0b9h,0c3h,0d6h,0eah,0ffh,000h,040h,07fh,040h,000h,0c0h,0ffh,0c0h	; 5ec0  .........@.@....
	defb 005h,0ebh,0d6h,0c3h,0b9h,0afh,0a4h,09ch,095h,08fh,089h,084h,081h,084h,089h,08fh	; 5ed0  ................
	defb 095h,09ch,0a4h,0afh,0b9h,0c3h,0d6h,0eah,000h,0f0h,0e0h,0d0h,0c0h,0b0h,0a0h,090h	; 5ee0  ................
	defb 080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h	; 5ef0  ................
	defb 07fh,070h,060h,050h,040h,030h,020h,010h,000h,030h,050h,060h,070h,060h,050h,030h	; 5f00  .p`P@0 ..0P`p`P0
	defb 000h,0d0h,0b0h,0a0h,090h,0a0h,0b0h,0d0h,000h,040h,060h,070h,060h,040h,000h,0c0h	; 5f10  .........@`p`@..
	defb 0a0h,090h,0a0h,0c0h,000h,070h,000h,090h,030h,050h,050h,030h,000h,000h,010h,040h	; 5f20  .....p..0PP0...@
	defb 060h,070h,060h,030h,0f0h,0e0h,0e0h,000h,020h,020h,010h,0c0h,0a0h,090h,0a0h,0c0h	; 5f30  `p`0....  ......
	defb 000h,000h,0d0h,0b0h,0b0h,0d0h,000h,000h,0a0h,090h,090h,0a0h,0a0h,0b0h,0b0h,0b0h	; 5f40  ................
	defb 0c0h,0c0h,0d0h,0d0h,0e0h,0e0h,0f0h,0f0h,000h,000h,010h,010h,020h,020h,030h,030h	; 5f50  ............  00
	defb 040h,040h,050h,050h,060h,060h,060h,050h,000h,07fh,000h,080h,0a0h,0c0h,0d8h,0f0h	; 5f60  @@PP```P........
	defb 008h,020h,030h,040h,050h,060h,070h,078h,07ch,07fh,07ch,078h,070h,060h,050h,040h	; 5f70  . 0@P`px|.|xp`P@
	defb 030h,020h,008h,0f0h,0d8h,0c0h,0a0h,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h	; 5f80  0 ..............
	defb 07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h	; 5f90  ................
	defb 07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h	; 5fa0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5fb0  ................
	defb 07fh,080h,07fh,080h,07fh,080h,07fh,080h,000h,000h,000h,000h,000h,000h,000h,000h	; 5fc0  ................
	defb 07fh,080h,07fh,080h,07fh,080h,07fh,080h,000h,000h,000h,000h,000h,000h,000h,000h	; 5fd0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5fe0  ................
	defb 07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h	; 5ff0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,080h,08eh,0a0h,0c0h,0e0h,000h,020h,03fh	; 6000  .............. ?
	defb 03eh,03ch,03ah,037h,031h,029h,020h,01ch,010h,000h,0e6h,0c0h,0d0h,000h,020h,03fh	; 6010  ><:71) ....... ?
	defb 010h,0e0h,080h,0c0h,000h,020h,000h,090h,000h,070h,050h,020h,050h,070h,030h,000h	; 6020  ..... ...pP Pp0.
	defb 050h,07fh,060h,010h,030h,040h,000h,0b0h,010h,060h,000h,0e0h,0f0h,000h,0b0h,090h	; 6030  P.`.0@...`......
	defb 0c0h,010h,0e0h,0a0h,0c0h,0f0h,0c0h,0a0h,080h,088h,090h,098h,0a0h,0b0h,0b0h,0b8h	; 6040  ................
	defb 0c0h,0c8h,0d0h,0d8h,0e0h,0e8h,0f0h,0f8h,000h,008h,010h,018h,020h,028h,030h,038h	; 6050  ............ (08
	defb 040h,048h,050h,058h,060h,068h,070h,078h,000h,020h,030h,040h,050h,060h,068h,070h	; 6060  @HPX`hpx. 0@P`hp
	defb 078h,070h,068h,060h,050h,040h,030h,020h,000h,0e0h,0d0h,0c0h,0b0h,0a0h,098h,090h	; 6070  xph`P@0 ........
	defb 088h,090h,098h,0a0h,0b0h,0c0h,0d0h,0e0h,000h,000h,000h,000h,000h,078h,078h,000h	; 6080  .............xx.
	defb 000h,080h,080h,080h,000h,000h,000h,000h,078h,078h,078h,000h,080h,080h,000h,000h	; 6090  ........xxx.....
	defb 000h,000h,078h,078h,000h,000h,080h,080h,078h,078h,078h,078h,080h,080h,080h,080h	; 60a0  ..xx....xxxx....
	defb 080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h	; 60b0  ................
	defb 080h,080h,080h,080h,080h,080h,080h,080h,078h,078h,078h,078h,078h,078h,078h,078h	; 60c0  ........xxxxxxxx
	defb 080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h	; 60d0  ................
	defb 080h,080h,080h,080h,080h,080h,080h,080h,080h,0b0h,0c0h,010h,01ah,02ah,02ch,01ah	; 60e0  .............*,.
	defb 000h,0e0h,0d0h,0e0h,022h,053h,070h,075h,070h,031h,0eah,080h,088h,08ah,08ch,08eh	; 60f0  ...."Spup1......
	defb 000h,07fh,075h,073h,062h,000h,0c0h,090h,000h,020h,030h,040h,050h,058h,060h,068h	; 6100  ..usb.... 0@PX`h
	defb 070h,068h,060h,058h,050h,040h,030h,020h,000h,0e0h,0d0h,0c0h,0b0h,0a0h,098h,090h	; 6110  ph`XP@0 ........
	defb 088h,090h,098h,0a0h,0b0h,0c0h,0d0h,0e0h,000h,000h,000h,000h,000h,070h,070h,000h	; 6120  .............pp.
	defb 000h,080h,080h,080h,000h,000h,000h,000h,070h,070h,070h,000h,080h,080h,000h,000h	; 6130  ........ppp.....
	defb 000h,000h,070h,070h,000h,000h,080h,080h,000h,000h,000h,080h,000h,070h,070h,070h	; 6140  ..pp.........ppp
	defb 000h,000h,000h,080h,000h,000h,000h,080h,080h,080h,080h,000h,080h,000h,000h,000h	; 6150  ................
	defb 000h,080h,080h,080h,000h,080h,080h,080h,000h,030h,0f0h,030h,040h,050h,060h,060h	; 6160  .........0.0@P``
	defb 070h,079h,070h,078h,040h,000h,000h,00eh,070h,083h,060h,050h,000h,000h,000h,026h	; 6170  pypx@...p.`P...&
	defb 074h,082h,084h,065h,064h,0e4h,093h,084h,070h,070h,070h,070h,070h,070h,070h,070h	; 6180  t..ed...pppppppp
	defb 080h,080h,080h,080h,080h,080h,080h,080h,070h,070h,070h,080h,080h,080h,070h,070h	; 6190  ........ppp...pp
	defb 070h,070h,080h,080h,080h,080h,080h,080h,0a0h,090h,090h,090h,0a0h,0a0h,0b0h,0b0h	; 61a0  pp..............
	defb 0c0h,0c0h,0d0h,0d0h,0e0h,0e0h,0f0h,0f0h,000h,000h,010h,010h,020h,020h,030h,030h	; 61b0  ............  00
	defb 040h,040h,050h,050h,060h,060h,060h,050h,070h,070h,060h,080h,090h,090h,080h,080h	; 61c0  @@PP```Ppp`.....
	defb 040h,040h,030h,080h,090h,090h,080h,080h,020h,020h,010h,080h,090h,090h,080h,080h	; 61d0  @@0.....  ......
	defb 000h,000h,0f0h,080h,090h,090h,080h,080h,000h,0f8h,0f0h,0e8h,0e0h,0d8h,0d0h,0c8h	; 61e0  ................
	defb 0c0h,0b8h,0b0h,0a8h,0a0h,098h,090h,088h,080h,088h,090h,098h,0a0h,0a8h,0b0h,0b8h	; 61f0  ................
	defb 0c0h,0c8h,0d0h,0d8h,0e0h,0e8h,0f0h,0f8h,078h,070h,068h,060h,058h,050h,040h,040h	; 6200  ........xph`XP@@
	defb 038h,030h,028h,020h,018h,010h,008h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6210  80( ............
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0f8h,0f0h,0e8h,0e0h,0d8h,0d0h,0c8h,0c0h	; 6220  ................
	defb 0b8h,0b0h,0a8h,0a0h,098h,090h,088h,080h,078h,070h,068h,060h,058h,050h,048h,040h	; 6230  ........xph`XPH@
	defb 038h,030h,028h,020h,018h,010h,008h,000h,000h,005h,00ah,010h,015h,01ah,020h,025h	; 6240  80( .......... %
	defb 030h,035h,03ah,040h,045h,04ah,050h,055h,060h,065h,06ah,065h,06ah,070h,075h,07ah	; 6250  05:@EJPU`ejejpuz
	defb 07fh,070h,060h,050h,040h,030h,020h,010h,080h,080h,080h,080h,080h,080h,080h,080h	; 6260  .p`P@0 .........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,080h,080h,080h,080h,080h,080h,080h,080h	; 6270  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,00ah,015h,020h,02ah,035h,040h,04ah	; 6280  ........... *5@J
	defb 055h,060h,06ah,075h,07fh,060h,040h,020h,000h,0e0h,0c0h,0a0h,080h,08ah,095h,0a0h	; 6290  U`ju.`@ ........
	defb 0aah,0b5h,0c0h,0cah,0d5h,0e0h,0eah,0f5h,080h,080h,080h,080h,080h,080h,080h,080h	; 62a0  ................
	defb 080h,080h,080h,080h,080h,080h,080h,080h,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh	; 62b0  ................
	defb 07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh	; 62c0  ................
	defb 080h,080h,080h,080h,080h,080h,080h,080h,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh	; 62d0  ................
	defb 080h,080h,080h,080h,080h,080h,080h,080h,000h,07fh,000h,080h,0a0h,0c0h,0d8h,0f0h	; 62e0  ................
	defb 008h,020h,030h,040h,050h,060h,070h,078h,07ch,07fh,07ch,078h,070h,060h,050h,040h	; 62f0  . 0@P`px|.|xp`P@
	defb 030h,020h,008h,0f0h,0d8h,0c0h,0a0h,080h	; 6300  0 ......

; ----------------------------------------------------------------------
; DATOS efectos_6308: datos de los efectos del cartucho (los lee su motor de
;   efectos por el PSG: tabla de sonidos y guiones); leidos 838 de 841 bytes
;   con todas las piezas y efectos que pide el juego (tools/lee_datos_scc.py)
;   0x6308..0x6651  (841 bytes)
DATA_efectos_6308:
	defb 008h,010h,020h,030h,040h,060h,005h,00ah,00fh,014h,064h,01eh,018h,03ch,050h,028h	; 6308  .. 0@`....d..<P(
	defb 00ah,065h,0e4h,064h,042h,065h,04ah,065h,02eh,065h,022h,065h,010h,065h,039h,066h	; 6318  .e.dBeJe.e"e.e9f
	defb 0f2h,064h,047h,063h,0c7h,063h,0e6h,065h,003h,066h,026h,066h,09dh,064h,0bbh,064h	; 6328  .dGc.c.e.f&f.d.d
	defb 0d2h,064h,052h,065h,084h,065h,0b7h,065h,046h,063h,046h,063h,046h,063h,0ffh,0fdh	; 6338  .dRe.e.eFcFcFc..
	defb 05ah,03bh,0fdh,059h,022h,014h,054h,030h,024h,016h,056h,039h,027h,0fdh,05ah,01bh	; 6348  Z..Y".T0$.V9'.Z.
	defb 0fdh,059h,032h,020h,0fdh,05ah,01bh,03bh,039h,047h,0fdh,059h,002h,007h,004h,007h	; 6358  .Y2 .Z..9G.Y....
	defb 002h,007h,004h,007h,002h,007h,004h,007h,002h,007h,004h,007h,012h,006h,00ch,006h	; 6368  ................
	defb 00ch,012h,006h,00ch,006h,00ch,002h,009h,004h,009h,002h,009h,004h,009h,002h,009h	; 6378  ................
	defb 004h,009h,012h,007h,00ch,007h,00ch,012h,007h,00ch,007h,00ch,002h,007h,006h,007h	; 6388  ................
	defb 002h,007h,002h,007h,005h,007h,002h,007h,000h,007h,004h,007h,000h,007h,000h,007h	; 6398  ................
	defb 003h,007h,000h,007h,0fdh,05ah,00bh,0fdh,059h,007h,002h,007h,0fdh,05ah,00bh,0fdh	; 63a8  .....Z..Y....Z..
	defb 059h,007h,000h,006h,002h,006h,000h,006h,017h,01ch,016h,017h,02ch,0feh,0ffh,0fdh	; 63b8  Y...........,...
	defb 05bh,017h,0fdh,05ah,012h,012h,0fdh,05bh,017h,0fdh,05ah,012h,012h,0fdh,05bh,017h	; 63c8  [..Z...[..Z...[.
	defb 0fdh,05ah,010h,010h,0fdh,05bh,017h,0fdh,05ah,010h,010h,0fdh,05bh,017h,0fdh,05ah	; 63d8  .Z...[..Z...[..Z
	defb 014h,014h,0fdh,05bh,017h,0fdh,05ah,014h,014h,0fdh,05bh,016h,0fdh,05ah,012h,012h	; 63e8  ...[..Z...[..Z..
	defb 0fdh,05bh,016h,0fdh,05ah,012h,012h,0fdh,05bh,010h,019h,019h,017h,0fdh,05ah,012h	; 63f8  .[..Z...[.....Z.
	defb 012h,0fdh,05bh,017h,0fdh,05ah,012h,012h,0fdh,05bh,019h,0fdh,05ah,012h,012h,0fdh	; 6408  ..[..Z...[..Z...
	defb 05bh,017h,0fdh,05ah,012h,012h,0fdh,05bh,019h,0fdh,05ah,012h,012h,0fdh,05bh,017h	; 6418  [..Z...[..Z...[.
	defb 0fdh,05ah,012h,0fdh,05bh,01bh,027h,01ch,01bh,0fdh,05ah,012h,012h,0fdh,05bh,01bh	; 6428  .Z..[.'...Z...[.
	defb 0fdh,05ah,012h,012h,0fdh,05bh,016h,0fdh,05ah,012h,012h,0fdh,05bh,016h,0fdh,05ah	; 6438  .Z...[..Z...[..Z
	defb 012h,012h,0fdh,05bh,019h,0fdh,05ah,012h,012h,0fdh,05bh,019h,0fdh,05ah,012h,012h	; 6448  ...[..Z...[..Z..
	defb 0fdh,05bh,017h,0fdh,05ah,012h,012h,0fdh,05bh,017h,0fdh,05ah,012h,012h,0fdh,05bh	; 6458  .[..Z...[..Z...[
	defb 012h,017h,01bh,017h,01bh,0fdh,05ah,012h,0fdh,05bh,017h,0fdh,05ah,010h,014h,0fdh	; 6468  ......Z..[..Z...
	defb 05bh,017h,0fdh,05ah,010h,014h,0fdh,05bh,017h,0fdh,05ah,012h,01ch,0fdh,05bh,019h	; 6478  [..Z...[..Z...[.
	defb 0fdh,05ah,012h,01ch,012h,01ch,0fdh,05bh,01bh,0fdh,05ah,002h,000h,0fdh,05bh,00bh	; 6488  .Z.....[..Z...[.
	defb 009h,007h,00ch,0feh,0ffh,0fdh,059h,090h,080h,060h,090h,0fdh,05ah,08bh,069h,097h	; 6498  ......Y..`..Z.i.
	defb 094h,097h,094h,072h,074h,075h,077h,079h,077h,079h,07bh,0fdh,061h,090h,080h,060h	; 64a8  ...rtuwywy{.a..`
	defb 090h,0ffh,0ffh,0fdh,05bh,097h,097h,097h,09ch,097h,097h,097h,09ch,095h,092h,097h	; 64b8  ....[...........
	defb 0fdh,05ch,097h,0fdh,063h,090h,097h,097h,0ffh,0ffh,0fdh,05bh,090h,090h,090h,09ch	; 64c8  .\..c......[....
	defb 090h,090h,090h,09ch,0ach,0fdh,05ah,084h,064h,094h,0ffh,0ffh,022h,0d0h,07fh,0b0h	; 64d8  ......Z.d..."...
	defb 070h,0b0h,077h,0a0h,062h,090h,050h,080h,043h,0ffh,023h,090h,060h,090h,040h,090h	; 64e8  p.w.b.P.C.#.`.@.
	defb 060h,090h,040h,090h,060h,090h,040h,090h,060h,090h,040h,090h,060h,090h,040h,090h	; 64f8  `.@.`.@.`.@.`.@.
	defb 060h,0ffh,021h,0a0h,025h,0a0h,027h,0ffh,021h,0c0h,0ddh,0c0h,0bbh,0b0h,0aah,0b0h	; 6508  `.!.%.'.!.......
	defb 099h,0a0h,088h,0a0h,077h,090h,066h,090h,055h,0ffh,022h,0c0h,055h,0c0h,066h,0c0h	; 6518  ....w.f.U.".U.f.
	defb 055h,0b0h,044h,0a0h,033h,0ffh,022h,0e0h,0a5h,0c0h,0b5h,0a0h,0c5h,090h,0d5h,080h	; 6528  U.D.3.".........
	defb 0e5h,070h,0f5h,061h,005h,051h,025h,051h,045h,0ffh,021h,0c1h,003h,0c1h,00dh,0c1h	; 6538  .p.a.Q%QE.!.....
	defb 006h,0ffh,021h,0c1h,043h,0c1h,04dh,0c1h,046h,0ffh,0fdh,05ah,07bh,0fdh,059h,072h	; 6548  ..!.C.M.F..Z{.Yr
	defb 074h,072h,097h,076h,074h,0b2h,0fdh,05ah,07bh,097h,067h,069h,06bh,0fdh,059h,060h	; 6558  tr.vt..Z{.gik.Y`
	defb 0fdh,05ah,07bh,0fdh,059h,072h,074h,072h,097h,076h,074h,062h,064h,062h,060h,0fdh	; 6568  .Z{.Yrtr.vtbdb`.
	defb 05ah,06bh,0fdh,059h,060h,0fdh,05ah,06bh,069h,097h,09ch,0ffh,0fdh,05ah,077h,07bh	; 6578  Zk.Y`.Zki....Zw{
	defb 0fdh,059h,070h,0fdh,05ah,07bh,0fdh,059h,092h,070h,070h,0fdh,05ah,0bbh,077h,092h	; 6588  .Yp.Z{.Y.pp.Z.w.
	defb 09ch,077h,07bh,0fdh,059h,070h,0fdh,05ah,07bh,0fdh,059h,092h,070h,070h,0fdh,05ah	; 6598  .w{.Yp.Z{.Y.pp.Z
	defb 06bh,0fdh,059h,060h,0fdh,05ah,06bh,069h,067h,069h,067h,066h,092h,09ch,0ffh,0fdh	; 65a8  k.Y`.Zkigigf....
	defb 05bh,077h,076h,074h,072h,070h,0fdh,05ch,07bh,079h,077h,0fdh,05bh,077h,076h,074h	; 65b8  [wvtrp.\{yw.[wvt
	defb 072h,070h,0fdh,05ch,07bh,079h,077h,0fdh,05bh,077h,076h,074h,072h,070h,0fdh,05ch	; 65c8  rp.\{yw.[wvtrp.\
	defb 07bh,079h,077h,0fdh,05bh,072h,0fdh,05ch,072h,074h,076h,077h,09ch,0ffh,0fdh,059h	; 65d8  {yw.[r.\rtvw...Y
	defb 094h,074h,074h,094h,072h,070h,0b5h,0fdh,05ah,075h,0b5h,0fdh,059h,075h,094h,070h	; 65e8  .tt.rp..Zu..Yu.p
	defb 074h,092h,0fdh,05ah,079h,07bh,0fdh,059h,0d0h,01ch,0ffh,0fdh,05bh,090h,070h,070h	; 65f8  t..Zy{.Y....[.pp
	defb 090h,0fdh,05ah,07bh,077h,0fdh,059h,0b0h,0fdh,05ah,070h,0b0h,0fdh,059h,070h,090h	; 6608  ..Z{w.Y..Zp..Yp.
	defb 0fdh,05ah,077h,0fdh,059h,070h,0fdh,05ah,09bh,075h,077h,0d7h,01ch,0ffh,0fdh,05bh	; 6618  .Zw.Yp.Z.uw....[
	defb 097h,094h,097h,094h,099h,095h,099h,095h,097h,094h,097h,095h,097h,097h,097h,09ch	; 6628  ................
	defb 0ffh,022h,0d1h,0eeh,0d1h,0cch,0c1h,0eeh,0b1h,0ffh,0a1h,099h,091h,088h,081h,077h	; 6638  .".............w
	defb 071h,066h,061h,077h,051h,088h,041h,099h,0ffh	; 6648  qfawQ.A..

; ----------------------------------------------------------------------
; DATOS partituras_6651: partituras de la musica SCC (las leen las rutinas del
;   motor SCC): hasta el ultimo byte que lee con todas las musicas de su tabla
;   y todos los efectos que pide el juego (tools/lee_datos_scc.py)
;   0x6651..0x6d2a  (1753 bytes)
DATA_partituras_6651:
	defb 0feh,001h,0f8h,015h,0f2h,015h,0f1h,053h,0ebh,001h,080h,0ddh,037h,032h,0e9h,008h	; 6651  .......S....72..
	defb 0eah,00bh,0dbh,002h,0d2h,0b5h,0d1h,023h,041h,04bh,005h,043h,061h,06bh,092h,0ech	; 6661  .......#AK.Cak..
	defb 0eah,002h,092h,0eah,00bh,0ebh,001h,080h,0ddh,037h,032h,073h,0d2h,0b1h,0d1h,025h	; 6671  .........72s...%
	defb 003h,0d2h,0b1h,0b5h,095h,077h,0d1h,020h,070h,040h,070h,0feh,001h,0f8h,015h,0f2h	; 6681  .....w. p@p.....
	defb 015h,0f1h,053h,0ebh,001h,070h,0e9h,008h,0eah,00bh,0dbh,003h,0d1h,020h,070h,040h	; 6691  ..S..p....... p@
	defb 070h,020h,070h,040h,070h,020h,070h,040h,070h,0d6h,003h,002h,0f8h,00ah,021h,060h	; 66a1  p p@p p@p.....!`
	defb 060h,061h,021h,061h,061h,0d8h,0f8h,015h,020h,090h,040h,090h,020h,090h,040h,090h	; 66b1  `a!aa... .@. .@.
	defb 020h,090h,040h,090h,0d6h,003h,002h,0f8h,00ah,021h,070h,070h,071h,021h,071h,071h	; 66c1   .@......!ppq!qq
	defb 0f8h,015h,0d8h,020h,070h,060h,070h,020h,070h,020h,070h,050h,070h,020h,070h,000h	; 66d1  ... p`p p pPp p.
	defb 070h,040h,070h,000h,070h,000h,070h,030h,070h,000h,070h,0d2h,0b0h,0d1h,070h,020h	; 66e1  p@p.p.p0p.p...p
	defb 070h,0d2h,0b0h,0d1h,070h,000h,060h,020h,060h,000h,060h,0f8h,002h,071h,0ech,0eah	; 66f1  p...p.` `.`..q..
	defb 002h,071h,0eah,00bh,0dbh,003h,0ebh,001h,070h,061h,071h,0ech,0eah,002h,073h,0fdh	; 6701  .q......paq...s.
	defb 051h,066h,0feh,001h,0f8h,023h,0f2h,015h,0f1h,053h,0ddh,047h,032h,0e9h,008h,0eah	; 6711  Qf...#...S.G2...
	defb 00ch,0dbh,002h,0d4h,071h,0d3h,021h,021h,0fbh,002h,024h,067h,0d4h,071h,0d3h,001h	; 6721  ....q.!!..$g.q..
	defb 001h,0fbh,002h,02dh,067h,0d4h,071h,0d3h,041h,041h,0fbh,002h,036h,067h,0d4h,061h	; 6731  ...-g.q.AA..6g.a
	defb 0d3h,021h,021h,0fbh,002h,03fh,067h,0d4h,001h,091h,091h,0d4h,071h,0d3h,021h,021h	; 6741  .!!..?g.....q.!!
	defb 0fbh,002h,04ch,067h,0d4h,091h,0d3h,021h,021h,0d4h,071h,0d3h,021h,021h,0d4h,091h	; 6751  ..Lg...!!.q.!!..
	defb 0d3h,021h,021h,0d4h,071h,0d3h,021h,0d4h,0b1h,075h,0feh,001h,0f8h,023h,0f2h,015h	; 6761  .!!.q.!..u...#..
	defb 0f1h,053h,0ddh,047h,032h,0e9h,008h,0eah,00ch,0dbh,002h,0d4h,0b1h,0d3h,021h,021h	; 6771  .S.G2.........!!
	defb 0fbh,002h,07ch,067h,0d4h,061h,0d3h,020h,020h,021h,0d4h,061h,0d3h,021h,021h,0d4h	; 6781  ..|g.a.  !.a.!!.
	defb 091h,0d3h,021h,021h,0fbh,002h,090h,067h,0d4h,071h,0d3h,020h,020h,021h,0d4h,071h	; 6791  ..!!...g.q.  !.q
	defb 0d3h,021h,021h,0d4h,021h,071h,0b1h,0d3h,021h,0d4h,0b1h,071h,0d4h,071h,0d3h,001h	; 67a1  .!!.!q..!..q.q..
	defb 041h,073h,031h,0d4h,071h,0d3h,023h,0d4h,091h,0d3h,023h,0d4h,073h,0d3h,021h,020h	; 67b1  As1.q.#...#.s.!
	defb 000h,0d4h,0b0h,090h,071h,0fdh,013h,067h,0feh,001h,0f8h,015h,0f2h,015h,0f1h,053h	; 67c1  ....q..g.......S
	defb 0ebh,001h,080h,0e9h,008h,0eah,00ah,0ddh,037h,032h,0dbh,002h,0d2h,075h,0b3h,0d1h	; 67d1  ........72...u..
	defb 001h,00bh,0d2h,075h,0d1h,003h,021h,02bh,042h,0ech,0eah,002h,042h,0eah,00bh,0ebh	; 67e1  ...u..!+B...B...
	defb 001h,080h,0ddh,037h,032h,023h,0d2h,071h,0d2h,0b5h,093h,071h,075h,025h,027h,0d2h	; 67f1  ...72#.q...qu%'.
	defb 070h,0d1h,020h,0d2h,070h,0d1h,020h,0feh,001h,0f8h,015h,0f2h,015h,0f1h,053h,0ebh	; 6801  p. .p. .......S.
	defb 001h,070h,0e9h,008h,0eah,00ah,0dbh,003h,0d2h,0b0h,0d1h,020h,0fbh,006h,019h,068h	; 6811  .p......... ...h
	defb 0f8h,00ah,0d6h,003h,002h,0d2h,091h,0d1h,020h,020h,021h,0d2h,091h,0d1h,021h,021h	; 6821  ........  !...!!
	defb 0d8h,0f8h,015h,0d2h,090h,0d1h,040h,000h,020h,0fbh,003h,034h,068h,0d6h,003h,002h	; 6831  ......@. ..4h...
	defb 0f8h,00ah,0d2h,0b1h,0d1h,020h,020h,021h,0d2h,0b1h,0d1h,021h,021h,0d8h,0f8h,015h	; 6841  .....  !...!!...
	defb 0d2h,0b0h,0d1h,020h,020h,020h,0d2h,0b0h,0d1h,020h,0d2h,0b0h,0d1h,020h,020h,020h	; 6851  ...   ... ...
	defb 0d2h,0b0h,0d1h,020h,0d2h,070h,0d1h,000h,000h,040h,0d2h,070h,0d1h,000h,0d2h,070h	; 6861  ... .p...@.p...p
	defb 0d1h,000h,000h,030h,0d2h,070h,0d1h,000h,0d2h,070h,0d1h,020h,0d2h,0b0h,0d1h,020h	; 6871  ...0.p...p. ...
	defb 0d2h,070h,0d1h,020h,0d2h,090h,0d1h,020h,0d2h,090h,0d1h,020h,0d2h,090h,0d1h,020h	; 6881  .p. ... ... ...
	defb 0d1h,021h,0ech,0eah,002h,021h,0eah,00ah,0dbh,003h,0ebh,001h,070h,021h,021h,0ech	; 6891  .!...!......p!!.
	defb 0eah,002h,023h,0fdh,0c9h,067h,0feh,001h,0eeh,001h,0f8h,015h,0f2h,015h,0f1h,053h	; 68a1  ..#..g.........S
	defb 0ebh,002h,010h,0e9h,008h,0eah,007h,0d2h,0b7h,0d1h,023h,041h,04bh,005h,043h,061h	; 68b1  ..........#AK.Ca
	defb 06bh,092h,0ech,0eah,002h,092h,0eah,007h,0ebh,002h,010h,073h,0d2h,0b1h,0d1h,025h	; 68c1  k..........s...%
	defb 003h,0d2h,0b1h,0b5h,095h,075h,0f8h,002h,0eah,009h,0d1h,020h,070h,040h,070h,0feh	; 68d1  .....u..... p@p.
	defb 001h,0eeh,001h,0f8h,002h,0f2h,015h,0f1h,053h,0ebh,001h,070h,0e9h,008h,0eah,009h	; 68e1  ........S..p....
	defb 0dbh,003h,0d1h,020h,070h,040h,070h,020h,070h,040h,070h,020h,070h,040h,070h,0f8h	; 68f1  ... p@p p@p p@p.
	defb 00ah,0d6h,003h,002h,0d2h,061h,090h,090h,091h,061h,091h,091h,0d8h,0f8h,002h,0d1h	; 6901  .....a...a......
	defb 020h,090h,040h,090h,020h,090h,040h,090h,020h,090h,040h,090h,0f8h,00ah,0d6h,003h	; 6911   .@. .@. .@.....
	defb 002h,0d2h,071h,0b0h,0b0h,0b1h,071h,0b1h,0b1h,0f8h,002h,0d8h,0d1h,020h,070h,060h	; 6921  ..q...q...... p`
	defb 070h,020h,070h,020h,070h,050h,070h,020h,070h,000h,070h,040h,070h,000h,070h,000h	; 6931  p p pPp p.p@p.p.
	defb 070h,030h,070h,000h,070h,0d2h,0b0h,0d1h,070h,020h,070h,0d2h,0b0h,0d1h,070h,000h	; 6941  p0p.p...p p...p.
	defb 060h,020h,060h,000h,060h,0eah,00ah,0d2h,0b1h,0ech,0eah,002h,0b1h,0eah,00bh,0dbh	; 6951  ` `.`...........
	defb 003h,0ebh,001h,070h,091h,0b1h,0ech,0eah,002h,0b3h,0fdh,0a7h,068h,0feh,001h,0f8h	; 6961  ...p........h...
	defb 00dh,0f2h,015h,0f1h,053h,0ddh,037h,032h,0e9h,008h,0eah,00ah,0dbh,002h,0d3h,071h	; 6971  ....S.72.......q
	defb 0d2h,021h,021h,0fbh,002h,07fh,069h,0d3h,071h,0d2h,001h,001h,0fbh,002h,088h,069h	; 6981  .!!...i.q......i
	defb 0d3h,071h,0d2h,041h,041h,0fbh,002h,091h,069h,0d3h,061h,0d2h,021h,021h,0fbh,002h	; 6991  .q.AA...i.a.!!..
	defb 09ah,069h,0d3h,001h,091h,091h,0d3h,071h,0d2h,021h,021h,0fbh,002h,0a7h,069h,0d3h	; 69a1  .i.....q.!!...i.
	defb 091h,0d2h,021h,021h,0d3h,071h,0d2h,021h,021h,0d3h,091h,0d2h,021h,021h,0d3h,071h	; 69b1  ..!!.q.!!...!!.q
	defb 0d2h,021h,0d3h,0b1h,075h,0feh,001h,0f8h,00dh,0f2h,015h,0f1h,053h,0ddh,037h,032h	; 69c1  .!..u.......S.72
	defb 0e9h,008h,0eah,00ah,0dbh,002h,0d3h,0b1h,0d2h,021h,021h,0fbh,002h,0d7h,069h,0d3h	; 69d1  .........!!...i.
	defb 061h,0d2h,020h,020h,021h,0d3h,061h,0d2h,021h,021h,0d3h,091h,0d2h,021h,021h,0fbh	; 69e1  a.  !.a.!!...!!.
	defb 002h,0ebh,069h,0d3h,071h,0d2h,020h,020h,021h,0d3h,071h,0d2h,021h,021h,0d3h,021h	; 69f1  ..i.q.  !.q.!!.!
	defb 071h,0b1h,0d2h,021h,0d3h,0b1h,071h,0d3h,071h,0d2h,001h,041h,073h,031h,0d6h,008h	; 6a01  q..!..q.q..As1..
	defb 002h,0d3h,071h,0d2h,020h,020h,021h,0d3h,091h,0d2h,021h,0e9h,002h,0ech,0eah,006h	; 6a11  ..q.  !...!.....
	defb 010h,000h,0d3h,0b0h,0a0h,090h,080h,070h,060h,0f8h,00dh,0eah,00ah,0ddh,037h,032h	; 6a21  .......p`.....72
	defb 0d8h,0e9h,008h,0d3h,073h,0d2h,021h,0d2h,020h,000h,0d3h,0b0h,090h,071h,0fdh,06eh	; 6a31  ....s.!. ....q.n
	defb 069h,0feh,001h,0f8h,028h,0eah,009h,0dbh,002h,0ebh,031h,080h,0e9h,005h,0d3h,071h	; 6a41  i...(.....1....q
	defb 061h,041h,021h,001h,0d4h,0b1h,091h,071h,0fbh,003h,04fh,06ah,0d3h,021h,0d4h,021h	; 6a51  aA!....q..Oj.!.!
	defb 041h,061h,073h,0ech,0eah,001h,071h,0c1h,0ffh,0feh,001h,0f8h,002h,0eah,00bh,0dbh	; 6a61  Aas...q.........
	defb 003h,0ebh,001h,080h,0e9h,005h,0d2h,0b1h,0d1h,021h,041h,021h,073h,061h,041h,025h	; 6a71  .........!A!saA%
	defb 0d2h,0b1h,073h,070h,090h,0b0h,0d1h,000h,0d2h,0b1h,0d1h,021h,041h,021h,073h,061h	; 6a81  ..sp.......!A!sa
	defb 041h,020h,040h,020h,000h,0d2h,0b0h,0d1h,000h,0d2h,0b0h,090h,073h,0ech,0eah,001h	; 6a91  A @ ........s...
	defb 071h,0c1h,0ffh,0feh,001h,0f8h,017h,0eah,00bh,0dbh,003h,0ebh,001h,080h,0e9h,005h	; 6aa1  q...............
	defb 0d2h,071h,0b1h,0d1h,001h,0d2h,0b1h,0d1h,023h,001h,0d2h,0b1h,0b5h,071h,023h,0eeh	; 6ab1  .q......#....q#.
	defb 001h,070h,090h,0b0h,0d1h,000h,0efh,0d2h,071h,0b1h,0d1h,001h,0d2h,0b1h,0d1h,023h	; 6ac1  .p......q......#
	defb 001h,001h,0d2h,0b0h,0d1h,000h,0d2h,0b0h,090h,070h,090h,070h,050h,023h,0ech,0eah	; 6ad1  .........p.pP#..
	defb 001h,021h,0c1h,0ffh,0feh,001h,0f8h,002h,0eah,00bh,0dbh,003h,0ebh,001h,080h,0e9h	; 6ae1  .!..............
	defb 005h,0d2h,021h,071h,071h,071h,0b3h,091h,071h,075h,021h,023h,020h,060h,070h,090h	; 6af1  ..!qqq..qu!# `p.
	defb 021h,071h,071h,071h,0b3h,091h,071h,070h,070h,070h,060h,020h,020h,020h,020h,0d3h	; 6b01  !qqq..qppp`    .
	defb 0b3h,0ech,0eah,001h,0b1h,0c1h,0ffh,0feh,001h,0eeh,001h,0f8h,015h,0eah,00ah,0dbh	; 6b11  ................
	defb 003h,0ebh,001h,080h,0e9h,005h,0d2h,0b1h,0d1h,021h,041h,021h,073h,061h,041h,025h	; 6b21  .........!A!saA%
	defb 0d2h,0b1h,073h,070h,090h,0b0h,0d1h,000h,0d2h,0b1h,0d1h,021h,041h,021h,073h,061h	; 6b31  ..sp.......!A!sa
	defb 041h,020h,040h,020h,000h,0d2h,0b0h,0d1h,000h,0d2h,0b0h,090h,073h,0ech,0eah,001h	; 6b41  A @ ........s...
	defb 071h,0c1h,0ffh,0feh,001h,0f8h,026h,0eah,009h,0dbh,002h,0ebh,021h,080h,0e9h,005h	; 6b51  q.....&.....!...
	defb 0d4h,073h,073h,073h,0ech,0eah,001h,073h,0ebh,021h,080h,0eah,009h,073h,073h,073h	; 6b61  .sss...s.!...sss
	defb 0ech,0eah,001h,073h,0eah,009h,0ebh,021h,080h,0ddh,036h,032h,053h,023h,073h,0d5h	; 6b71  ...s...!..62S#s.
	defb 073h,0ebh,021h,080h,0d4h,003h,073h,073h,0ech,0eah,001h,071h,0ffh,0feh,001h,0f8h	; 6b81  s.!...ss...q....
	defb 00bh,0eah,00ah,0dbh,003h,0ebh,021h,080h,0e9h,005h,0d1h,003h,002h,000h,003h,0d2h	; 6b91  ......!.........
	defb 0b2h,090h,073h,043h,073h,043h,021h,041h,051h,071h,091h,071h,091h,0b1h,0d1h,003h	; 6ba1  ..sCsC!AQq.q....
	defb 002h,000h,003h,0ech,0eah,001h,001h,0ffh,0feh,001h,0f8h,00bh,0eah,00ah,0dbh,003h	; 6bb1  ................
	defb 0ebh,021h,080h,0e9h,005h,0d2h,073h,072h,070h,073h,072h,040h,043h,003h,043h,003h	; 6bc1  .!....srpsr@C.C.
	defb 0d3h,0b1h,0d2h,001h,021h,041h,051h,041h,051h,071h,073h,042h,040h,043h,0ech,0eah	; 6bd1  ....!AQAQqsB@C..
	defb 001h,041h,0ffh,0feh,001h,0f8h,026h,0eah,009h,0dbh,002h,0ebh,021h,080h,0e9h,005h	; 6be1  .A....&.....!...
	defb 0d4h,003h,003h,003h,0ech,0eah,001h,003h,0eah,009h,0ebh,021h,080h,003h,003h,003h	; 6bf1  ...........!....
	defb 0ech,0eah,001h,003h,0f8h,00bh,0dbh,003h,0eah,009h,0ebh,021h,080h,0d3h,021h,041h	; 6c01  ...........!..!A
	defb 051h,071h,091h,071h,091h,0b1h,0d2h,003h,0f8h,026h,0dbh,002h,0ebh,011h,080h,0d4h	; 6c11  Qq.q.....&......
	defb 003h,003h,0ech,0eah,001h,001h,0ffh,0feh,001h,0eeh,001h,0f8h,01dh,0eah,00ah,0dbh	; 6c21  ................
	defb 003h,0ebh,021h,080h,0e9h,005h,0d1h,003h,002h,000h,003h,0d2h,0b2h,090h,073h,043h	; 6c31  ..!...........sC
	defb 073h,043h,021h,041h,051h,071h,091h,071h,091h,0b1h,0d1h,003h,002h,000h,003h,0ech	; 6c41  sC!AQq.q........
	defb 0eah,001h,001h,0ffh,0feh,001h,0f8h,023h,0eah,00ch,0dbh,005h,0ebh,041h,080h,0e9h	; 6c51  .......#.....A..
	defb 005h,0d4h,003h,073h,073h,003h,0d4h,093h,051h,051h,053h,093h,073h,043h,053h,023h	; 6c61  ...ss...QQS.sCS#
	defb 003h,003h,003h,0ech,0eah,001h,001h,0c1h,0ffh,0feh,001h,0f8h,002h,0eah,009h,0f2h	; 6c71  ................
	defb 01bh,0f1h,042h,0dbh,004h,0ebh,031h,070h,0e9h,005h,0d1h,043h,041h,041h,043h,021h	; 6c81  ..B...1p...CAAC!
	defb 001h,055h,0d2h,051h,055h,0d1h,051h,043h,001h,041h,023h,0d2h,091h,0b1h,0d1h,00bh	; 6c91  .U.QU.QC.A#.....
	defb 0ech,0eah,001h,001h,0c1h,0ffh,0feh,001h,0f8h,015h,0eah,00bh,0dbh,004h,0ebh,031h	; 6ca1  ...............1
	defb 070h,0e9h,005h,0d1h,003h,001h,001h,003h,0d2h,0b1h,071h,0d1h,005h,0d2h,001h,005h	; 6cb1  p.........q.....
	defb 0d1h,001h,003h,0d2h,071h,0d1h,001h,0d2h,0b3h,051h,071h,07bh,0ech,0eah,071h,071h	; 6cc1  ....q....Qq{..qq
	defb 0c1h,0ffh,0feh,001h,0eeh,001h,0f8h,015h,0f2h,020h,0f1h,042h,0eah,00ch,0dbh,004h	; 6cd1  ......... .B....
	defb 0ebh,031h,070h,0e9h,005h,0d1h,043h,041h,041h,043h,021h,001h,055h,0d2h,051h,055h	; 6ce1  .1p...CAAC!.U.QU
	defb 0d1h,051h,043h,001h,041h,023h,0d2h,091h,0b1h,0d1h,00bh,0ech,0eah,001h,001h,0c1h	; 6cf1  .QC.A#..........
	defb 0ffh,0feh,001h,0f8h,015h,0eah,00bh,0dbh,004h,0ebh,031h,070h,0e9h,005h,0d2h,073h	; 6d01  ..........1p...s
	defb 071h,071h,073h,071h,041h,095h,0d3h,091h,095h,0d2h,091h,073h,041h,071h,053h,021h	; 6d11  qqsqA......sAqS!
	defb 021h,04bh,0ech,0eah,001h,041h,0c1h,0ffh,0ffh	; 6d21  !K...A...

; ----------------------------------------------------------------------
; DATOS restos: 4742 bytes que el motor no lee (con todas las musicas de su
;   tabla y todos los efectos que pide el juego), iguales byte a byte a los de
;   la de Yie Ar Kung-Fu II (j3) en el mismo sitio: lo que quedaba del grabado
;   de otra imagen
;   0x6d2a..0x7fb0  (4742 bytes)
DATA_restos:
	defb 045h,0ech,0eah,001h,041h,0feh,001h,0e9h,007h,0eeh,001h,0f8h,007h,0eah,004h,0c0h	; 6d2a  E...A...........
	defb 0ebh,007h,040h,0d2h,041h,020h,000h,021h,000h,0d3h,090h,0d2h,001h,0d3h,090h,070h	; 6d3a  ..@.A .!.......p
	defb 090h,070h,041h,0d2h,041h,020h,000h,021h,000h,0d3h,090h,0d2h,001h,0d3h,090h,070h	; 6d4a  .pA.A .!.......p
	defb 090h,070h,040h,0eah,008h,0d6h,008h,002h,0ddh,026h,032h,0d2h,091h,070h,040h,071h	; 6d5a  .p@......&2..p@q
	defb 040h,020h,041h,020h,000h,020h,000h,0d3h,091h,0fbh,003h,065h,06dh,0d2h,091h,070h	; 6d6a  @ A . .....em..p
	defb 040h,071h,040h,020h,041h,020h,000h,0e9h,001h,0eah,004h,0ebh,001h,010h,0d2h,020h	; 6d7a  @q@ A .........
	defb 010h,000h,0d3h,0b0h,0a0h,090h,080h,070h,060h,050h,040h,030h,020h,010h,0eah,005h	; 6d8a  .......p`P@0 ...
	defb 000h,0d4h,0b0h,0a0h,090h,080h,070h,060h,0eah,006h,050h,040h,030h,020h,010h,000h	; 6d9a  ......p`..P@0 ..
	defb 0d4h,0b0h,0fdh,0b8h,06ch,0feh,001h,0eeh,001h,0f8h,00bh,0f2h,020h,0f1h,052h,0e9h	; 6daa  ....l....... .R.
	defb 007h,0eah,006h,0edh,005h,0ebh,081h,010h,0d2h,091h,070h,092h,020h,040h,070h,020h	; 6dba  ..........p. @p
	defb 040h,020h,000h,0d3h,091h,0d2h,001h,041h,020h,000h,0d3h,091h,0d2h,041h,020h,000h	; 6dca  @ .....A ....A .
	defb 0d3h,091h,091h,040h,070h,093h,071h,097h,090h,0d2h,000h,023h,001h,045h,041h,071h	; 6dda  ...@p.q....#.EAq
	defb 095h,0d1h,001h,0d2h,072h,090h,042h,070h,020h,040h,020h,000h,021h,041h,073h,041h	; 6dea  ....r.Bp @ .!AsA
	defb 071h,095h,0d1h,001h,022h,040h,002h,020h,020h,000h,0d2h,090h,0d1h,000h,0d2h,071h	; 6dfa  q..."@.  ......q
	defb 040h,070h,093h,0ech,0eah,001h,092h,0feh,001h,0f8h,05ch,0eah,00ch,0ebh,051h,070h	; 6e0a  @p........\...Qp
	defb 0e9h,007h,0d4h,090h,090h,0ech,0eah,003h,090h,0ebh,051h,070h,0eah,00ch,090h,0d3h	; 6e1a  ..........Qp....
	defb 021h,001h,0d4h,090h,090h,0ech,0eah,003h,090h,0ebh,051h,070h,0eah,00ch,090h,0d3h	; 6e2a  !.........Qp....
	defb 041h,021h,0fbh,006h,01ch,06eh,0fdh,0afh,06dh,0feh,001h,0f8h,023h,0e9h,006h,0eah	; 6e3a  A!...n..m...#...
	defb 00dh,0ebh,041h,080h,0d5h,091h,0d4h,001h,011h,021h,0ech,0eah,001h,021h,0ebh,031h	; 6e4a  ..A......!...!.1
	defb 080h,0eah,00dh,0c1h,001h,0ddh,006h,032h,0f8h,00ah,0eah,005h,0d2h,020h,0d1h,020h	; 6e5a  .......2..... .
	defb 020h,0d2h,020h,0eah,006h,0d2h,020h,0d1h,020h,020h,0d2h,020h,0eah,007h,0d2h,020h	; 6e6a   . ... .  . ...
	defb 0d1h,020h,020h,0d2h,020h,0eah,008h,0d2h,020h,0d1h,020h,020h,0d2h,020h,0d1h,021h	; 6e7a  .  . ... .  . .!
	defb 0fbh,002h,043h,06eh,0eah,00dh,0f8h,023h,0ebh,041h,080h,0d5h,091h,0d4h,001h,021h	; 6e8a  ..Cn...#.A.....!
	defb 041h,0ech,0eah,001h,041h,0ebh,031h,080h,0eah,00dh,0c1h,021h,0f8h,00ah,0ddh,006h	; 6e9a  A...A.1....!....
	defb 032h,0eah,005h,0d2h,040h,0d1h,040h,040h,0d2h,040h,0eah,007h,0d2h,040h,0d1h,040h	; 6eaa  2...@.@@.@...@.@
	defb 040h,0d2h,040h,0eah,00dh,0dbh,002h,0ebh,009h,082h,0f8h,023h,0d5h,071h,070h,060h	; 6eba  @.@........#.qp`
	defb 071h,070h,060h,071h,0d8h,0fdh,043h,06eh,0feh,001h,0f8h,05ch,0e9h,006h,0eah,00bh	; 6eca  qp`q..Cn...\....
	defb 0ebh,041h,080h,0d4h,091h,0d3h,001h,011h,021h,0ech,0eah,001h,021h,0ebh,031h,080h	; 6eda  .A......!...!.1.
	defb 0eah,00bh,0c1h,0d3h,001h,0ech,0eah,001h,001h,0cbh,0f8h,005h,0e9h,001h,0eah,003h	; 6eea  ................
	defb 0d3h,090h,080h,070h,060h,050h,040h,030h,020h,010h,000h,0eah,004h,0d4h,0b0h,0a0h	; 6efa  ...p`P@0 .......
	defb 090h,080h,070h,060h,050h,040h,030h,020h,010h,000h,0d5h,0b0h,0a0h,0fbh,002h,0d2h	; 6f0a  ..p`P@0 ........
	defb 06eh,0f8h,05ch,0e9h,006h,0eah,00bh,0ebh,041h,080h,0d4h,091h,0d3h,001h,021h,041h	; 6f1a  n.\.....A.....!A
	defb 0ech,0eah,001h,041h,0eah,00bh,0ebh,031h,080h,0c1h,021h,0ech,0eah,001h,021h,0eah	; 6f2a  ...A...1..!...!.
	defb 00dh,0dbh,002h,0ebh,009h,096h,0c5h,0d4h,071h,070h,060h,071h,070h,060h,071h,0d8h	; 6f3a  ........qp`qp`q.
	defb 0fdh,0d2h,06eh,0feh,001h,0e9h,006h,0eah,007h,0ebh,000h,0f0h,0f8h,011h,0d2h,0c5h	; 6f4a  ..n.............
	defb 0feh,001h,0f8h,00bh,0e9h,006h,0d6h,002h,002h,0eah,009h,0ddh,025h,042h,0d2h,021h	; 6f5a  ............%B.!
	defb 020h,000h,0fbh,010h,068h,06fh,041h,040h,020h,0fbh,007h,070h,06fh,040h,070h,040h	; 6f6a   ...hoA@ ..po@p@
	defb 030h,0fdh,05ah,06fh,0feh,001h,0f8h,017h,0e9h,006h,0c5h,0d6h,014h,004h,0f1h,011h	; 6f7a  0.Zo............
	defb 0eah,005h,0ebh,003h,020h,0d2h,0c3h,002h,0ech,0eah,003h,021h,0d8h,0eah,003h,021h	; 6f8a  .... ......!...!
	defb 0eah,004h,023h,0eah,005h,021h,0eah,006h,021h,0eah,005h,021h,0eah,003h,021h,0eah	; 6f9a  ..#..!..!..!..!.
	defb 002h,023h,0eah,001h,024h,0c3h,0eah,005h,0d6h,014h,004h,0ebh,003h,020h,0d2h,002h	; 6faa  .#..$........ ..
	defb 0ech,0eah,003h,021h,0d8h,0eah,003h,021h,0eah,004h,023h,0eah,005h,021h,0eah,006h	; 6fba  ...!...!..#..!..
	defb 021h,0eah,005h,021h,0eah,003h,021h,0eah,002h,023h,0eah,001h,024h,0c3h,0eah,005h	; 6fca  !..!..!..#..$...
	defb 0d6h,014h,004h,0ebh,003h,020h,022h,0ech,0eah,003h,041h,0d8h,0eah,003h,041h,0eah	; 6fda  ..... "...A...A.
	defb 004h,043h,0eah,005h,041h,0eah,006h,041h,0eah,005h,041h,0eah,003h,041h,0eah,002h	; 6fea  .C..A..A..A..A..
	defb 043h,0eah,001h,044h,0fdh,085h,06fh,0feh,001h,0e9h,006h,0eah,007h,0ebh,000h,0f0h	; 6ffa  C..D..o.........
	defb 0f8h,011h,0d2h,0c5h,0feh,001h,0f8h,00dh,0e9h,006h,0d6h,002h,002h,0eah,009h,0ddh	; 700a  ................
	defb 025h,042h,0d3h,091h,090h,070h,0fbh,010h,01ch,070h,0b1h,0b0h,090h,0fbh,007h,024h	; 701a  %B...p...p.....$
	defb 070h,0b0h,0d2h,020h,0d3h,0b0h,0b0h,0fdh,00eh,070h,0feh,001h,0f8h,00bh,0f2h,015h	; 702a  p.. .....p......
	defb 0f1h,053h,0e9h,008h,0eah,00bh,0ddh,046h,032h,0d6h,002h,004h,0d2h,090h,070h,092h	; 703a  .S.....F2.....p.
	defb 020h,040h,070h,020h,040h,020h,000h,0ebh,017h,090h,0d3h,094h,0ech,0d8h,0eah,001h	; 704a   @p @ ..........
	defb 091h,0c1h,0ffh,0feh,001h,0eeh,001h,0f8h,00bh,0f2h,015h,0f1h,052h,0e9h,008h,0eah	; 705a  ............R...
	defb 007h,0ebh,001h,010h,0d2h,091h,070h,092h,020h,040h,070h,020h,040h,020h,000h,0ebh	; 706a  ......p. @p @ ..
	defb 017h,090h,0d3h,093h,0ech,0d8h,0eah,001h,091h,0c1h,0ffh,0feh,001h,0f8h,023h,0e9h	; 707a  ..............#.
	defb 008h,0eah,00bh,0ebh,025h,000h,0d4h,090h,070h,092h,020h,040h,070h,020h,040h,020h	; 708a  ....%...p. @p @
	defb 000h,0eah,00ch,0d5h,096h,0c1h,0ffh,0feh,001h,0f8h,002h,0e9h,008h,0eah,00ah,0ddh	; 709a  ................
	defb 046h,032h,0d6h,002h,003h,0d2h,040h,020h,042h,0d3h,090h,0b0h,0d2h,020h,0d3h,090h	; 70aa  F2....@ B.... ..
	defb 0b0h,090h,070h,0ebh,017h,090h,044h,0ech,0d8h,0eah,001h,041h,0c1h,0ffh,0feh,001h	; 70ba  ..p...D....A....
	defb 0eeh,001h,0f8h,002h,0e9h,008h,0eah,005h,0ebh,001h,010h,0d2h,041h,020h,042h,0d3h	; 70ca  ............A B.
	defb 090h,0b0h,0d2h,020h,0d3h,090h,0b0h,090h,070h,0ebh,017h,090h,043h,0ech,0d8h,0eah	; 70da  ... ....p...C...
	defb 001h,041h,0c1h,0ffh,0feh,001h,0f8h,00bh,0f2h,015h,0f1h,053h,0e9h,008h,0eah,00bh	; 70ea  .A.........S....
	defb 0ddh,046h,032h,0d6h,002h,004h,0d2h,090h,070h,092h,020h,040h,070h,0e9h,009h,020h	; 70fa  .F2.....p. @p..
	defb 040h,0e9h,00ah,020h,000h,0edh,009h,0ebh,087h,090h,0d6h,018h,004h,0d3h,093h,0ech	; 710a  @.. ............
	defb 0d8h,0eah,001h,091h,0ffh,0feh,001h,0eeh,001h,0f8h,00bh,0f2h,015h,0f1h,053h,0e9h	; 711a  ..............S.
	defb 008h,0eah,006h,0ebh,001h,010h,0d2h,091h,070h,092h,020h,040h,070h,0e9h,009h,020h	; 712a  ........p. @p..
	defb 040h,0e9h,00ah,020h,000h,0d3h,093h,0e9h,00ch,0ech,0d8h,0eah,001h,090h,0ffh,0feh	; 713a  @.. ............
	defb 001h,0f8h,023h,0e9h,008h,0eah,00ch,0ebh,022h,050h,0d5h,091h,0d4h,091h,020h,041h	; 714a  ..#....."P.... A
	defb 070h,0e9h,009h,020h,040h,0e9h,00ah,020h,000h,0d6h,030h,004h,0d5h,093h,0ech,0d8h	; 715a  p.. @.. ..0.....
	defb 0eah,001h,091h,0ffh,0feh,001h,0f8h,002h,0e9h,008h,0eah,00ah,0ddh,046h,032h,0d6h	; 716a  .............F2.
	defb 002h,003h,0d2h,040h,020h,042h,0d3h,090h,0b0h,0d2h,020h,0e9h,009h,0d3h,090h,0b0h	; 717a  ...@ B.... .....
	defb 0e9h,00ah,090h,070h,0ebh,017h,090h,0d6h,010h,004h,043h,0ech,0d8h,0eah,001h,041h	; 718a  ...p......C....A
	defb 0ffh,0feh,001h,0eeh,001h,0f8h,002h,0e9h,008h,0eah,006h,0ebh,001h,010h,0d2h,041h	; 719a  ...............A
	defb 020h,042h,0d3h,090h,0b0h,0d2h,020h,0e9h,009h,0d3h,090h,0b0h,0e9h,00ah,090h,070h	; 71aa   B.... ........p
	defb 043h,0e9h,00ch,0ech,0d8h,0eah,001h,040h,0ffh,0ffh,0eah,005h,070h,0eah,006h,070h	; 71ba  C......@....p..p
	defb 0eah,007h,070h,0eah,008h,070h,0eah,009h,070h,0eah,001h,071h,0eah,007h,070h,0eah	; 71ca  ..p..p..p..q..p.
	defb 001h,071h,0eah,005h,070h,0eah,001h,071h,0f8h,00bh,0eah,009h,0ebh,002h,080h,0d1h	; 71da  .q..p..q........
	defb 000h,0d2h,080h,0ech,0eah,003h,080h,0f8h,015h,0eah,006h,0d1h,000h,0d2h,080h,0eah	; 71ea  ................
	defb 002h,0d1h,000h,0d2h,080h,0eah,001h,080h,0fbh,002h,0e2h,071h,0f8h,00bh,0ebh,002h	; 71fa  ...........q....
	defb 070h,0eah,009h,0d1h,030h,020h,000h,0eah,004h,000h,0f8h,015h,0eah,005h,030h,020h	; 720a  p...0 ........0
	defb 000h,0d2h,0a0h,0f8h,00bh,0eah,009h,0d1h,030h,020h,000h,0eah,004h,000h,0f8h,015h	; 721a  ........0 ......
	defb 0eah,005h,030h,020h,000h,0d2h,0a0h,0f8h,00bh,0eah,009h,0edh,005h,0d6h,008h,004h	; 722a  ..0 ............
	defb 0ebh,087h,030h,0d1h,03dh,0d8h,0ech,0eah,003h,031h,0fdh,02dh,071h,0feh,001h,0e9h	; 723a  ..0.=....1.-q...
	defb 006h,0f8h,00bh,0dbh,002h,0eah,00ah,0ebh,031h,080h,0d2h,031h,000h,0eah,001h,000h	; 724a  ........1..1....
	defb 0eah,00ah,0c1h,0f8h,01dh,0eah,009h,0d1h,001h,0d2h,071h,0eah,003h,071h,0f8h,002h	; 725a  ..........q..q..
	defb 0ebh,031h,080h,0dbh,003h,0eah,009h,0d3h,050h,070h,080h,0a0h,0d2h,000h,0eah,003h	; 726a  .1......Pp......
	defb 000h,0eah,00ah,0d3h,080h,0d2h,000h,0d3h,020h,030h,050h,030h,020h,0eah,003h,020h	; 727a  ........ 0P0 ..
	defb 0eah,009h,0d4h,0a0h,0d3h,020h,050h,020h,0a0h,050h,0ebh,003h,070h,0d2h,004h,0eah	; 728a  ..... P .P..p...
	defb 003h,000h,0dbh,003h,0eah,009h,0ebh,021h,080h,020h,030h,021h,003h,0d3h,070h,0a0h	; 729a  .......!. 0!..p.
	defb 0d2h,002h,020h,030h,050h,070h,050h,030h,020h,002h,0eah,003h,000h,0eah,009h,0d3h	; 72aa  .. 0PpP0 .......
	defb 070h,0a0h,0fbh,002h,047h,072h,0feh,001h,0e9h,006h,0f8h,01dh,0eah,002h,0ech,0d2h	; 72ba  p...Gr..........
	defb 000h,0eah,003h,000h,0eah,004h,000h,0eah,005h,000h,0eah,006h,000h,0eah,007h,000h	; 72ca  ................
	defb 0eah,008h,000h,0eah,009h,000h,0eah,001h,001h,0eah,007h,000h,0eah,001h,001h,0eah	; 72da  ................
	defb 005h,000h,0eah,001h,001h,0f8h,01dh,0eah,00ah,0ebh,002h,080h,030h,000h,0ech,0eah	; 72ea  ............0...
	defb 003h,000h,0eah,006h,0f8h,05ch,030h,000h,0eah,002h,030h,000h,0eah,001h,000h,0fbh	; 72fa  .....\0...0.....
	defb 002h,0efh,072h,0f8h,01dh,0ebh,002h,070h,0eah,00ah,070h,050h,030h,0eah,004h,030h	; 730a  ..r....p..pP0..0
	defb 0f8h,05ch,0eah,005h,070h,050h,030h,020h,0f8h,01dh,0eah,00ah,080h,070h,050h,0eah	; 731a  .\..pP0 .....pP.
	defb 004h,050h,0f8h,05ch,0eah,005h,080h,070h,050h,0a0h,0f8h,01dh,0eah,00ah,0edh,005h	; 732a  .P.\...pP.......
	defb 0d6h,008h,004h,0ebh,087h,030h,0d1h,00bh,0feh,001h,0e9h,002h,0d8h,0f8h,01ah,0eah	; 733a  .....0..........
	defb 00ah,0ebh,031h,080h,0d0h,000h,0d1h,0b0h,0a0h,090h,080h,070h,060h,0eah,009h,050h	; 734a  ..1........p`..P
	defb 040h,030h,020h,010h,0fdh,047h,072h,0feh,001h,0e9h,007h,0f2h,020h,0f1h,042h,0f8h	; 735a  @0 ..Gr..... .B.
	defb 01dh,0eah,00ah,0dbh,004h,0ebh,031h,060h,0d2h,000h,020h,030h,070h,0d1h,001h,0d2h	; 736a  ......1`.. 0p...
	defb 071h,0ebh,011h,070h,063h,0eah,004h,061h,0eah,00ah,061h,053h,0eah,004h,051h,0eah	; 737a  q..pc..a..aS..Q.
	defb 00ah,031h,003h,0eah,004h,000h,0ebh,031h,060h,0eah,00ah,0d3h,0b0h,0a0h,0b0h,0d2h	; 738a  .1.....1`.......
	defb 000h,020h,030h,070h,0d1h,001h,0d2h,071h,063h,0eah,004h,061h,0eah,00ah,061h,053h	; 739a  . 0p...qc..a..aS
	defb 070h,050h,030h,010h,003h,0dch,0ech,0eah,002h,003h,0feh,001h,0e9h,007h,0f2h,020h	; 73aa  pP0............
	defb 0f1h,042h,0f8h,01dh,0eah,00ah,0dbh,004h,0ebh,041h,050h,0d2h,030h,070h,0fbh,004h	; 73ba  .B.......AP.0p..
	defb 0c5h,073h,060h,090h,0fbh,004h,0cch,073h,050h,080h,0fbh,003h,0d2h,073h,0d1h,010h	; 73ca  .s`....sP....s..
	defb 050h,0ebh,001h,070h,031h,000h,0d2h,072h,0eah,004h,071h,0ebh,041h,050h,0eah,00ah	; 73da  P..p1..r..q.AP..
	defb 030h,070h,0fbh,004h,0eah,073h,060h,090h,0fbh,004h,0f0h,073h,050h,080h,0fbh,003h	; 73ea  0p...s`....sP...
	defb 0f6h,073h,0d1h,010h,050h,030h,000h,0d2h,0b0h,080h,070h,050h,030h,020h,0fdh,061h	; 73fa  .s..P0....pP0 .a
	defb 073h,0feh,001h,0e9h,007h,0f2h,020h,0f1h,041h,0f8h,015h,0eah,00ch,0dbh,004h,0ebh	; 740a  s..... .A.......
	defb 031h,060h,0d1h,000h,020h,030h,070h,0d0h,001h,0d1h,071h,0ebh,011h,070h,063h,0eah	; 741a  1`.. 0p...q..pc.
	defb 004h,061h,0eah,00ch,061h,053h,0eah,004h,051h,0eah,00ch,031h,003h,0eah,004h,000h	; 742a  .a..aS..Q..1....
	defb 0ebh,031h,060h,0eah,00ch,0d2h,0b0h,0a0h,0b0h,0d1h,000h,020h,030h,070h,0d0h,001h	; 743a  .1`........ 0p..
	defb 0d1h,071h,063h,0eah,004h,061h,0eah,00ch,061h,053h,070h,050h,030h,010h,003h,0dch	; 744a  .qc..a..aSpP0...
	defb 0ech,0eah,002h,003h,0feh,001h,0e9h,007h,0f2h,020h,0f1h,041h,0f8h,05ch,0eah,00bh	; 745a  ......... .A.\..
	defb 0dbh,004h,0ebh,041h,050h,0d1h,030h,070h,0fbh,004h,06fh,074h,060h,090h,0fbh,004h	; 746a  ...AP.0p..ot`...
	defb 076h,074h,050h,080h,0fbh,003h,07ch,074h,0d0h,010h,050h,0ebh,001h,070h,031h,000h	; 747a  vtP...|t..P..p1.
	defb 0d1h,072h,0eah,004h,071h,0ebh,041h,050h,0eah,00bh,030h,070h,0fbh,004h,094h,074h	; 748a  .r..q.AP..0p...t
	defb 060h,090h,0fbh,004h,09ah,074h,050h,080h,0fbh,003h,0a0h,074h,0d0h,010h,050h,030h	; 749a  `....tP....t..P0
	defb 000h,0d1h,0b0h,080h,070h,050h,030h,020h,0fdh,00bh,074h,0feh,001h,0e9h,007h,0f8h	; 74aa  ....pP0 ..t.....
	defb 023h,0eah,00bh,0ebh,051h,080h,0dbh,005h,0d3h,000h,030h,0d4h,070h,0d3h,030h,0fbh	; 74ba  #...Q.....0.p.0.
	defb 002h,0b5h,074h,0d3h,020h,060h,0d4h,090h,0d3h,060h,0fbh,002h,0cdh,074h,010h,050h	; 74ca  ..t. `...`...t.P
	defb 0d4h,080h,0d3h,050h,0fbh,002h,0d8h,074h,000h,030h,0d4h,070h,0d3h,030h,000h,0d4h	; 74da  ...P...t.0.p.0..
	defb 0b0h,0a0h,0b0h,0d3h,000h,030h,0d4h,070h,0d3h,030h,0fbh,002h,0edh,074h,0d3h,020h	; 74ea  .....0.p.0...t.
	defb 060h,0d4h,090h,0d3h,060h,0fbh,002h,0f8h,074h,0d3h,020h,050h,0d4h,080h,0d3h,050h	; 74fa  `...`...t. P...P
	defb 0fbh,002h,003h,075h,000h,030h,0d4h,070h,0d3h,030h,0fbh,003h,00eh,075h,000h,0d4h	; 750a  ...u.0.p.0...u..
	defb 0b0h,0d3h,000h,010h,020h,060h,0d4h,090h,0d3h,060h,0fbh,002h,01eh,075h,010h,050h	; 751a  .... `...`...u.P
	defb 0d4h,080h,0d3h,050h,0fbh,002h,028h,075h,000h,0d2h,000h,0d3h,0b0h,080h,070h,050h	; 752a  ...P..(u......pP
	defb 030h,020h,0fdh,0b5h,074h,0feh,001h,0eeh,001h,0e9h,007h,0f2h,020h,0f1h,042h,0f8h	; 753a  0 ..t....... .B.
	defb 015h,0eah,006h,0ebh,007h,010h,0d1h,001h,020h,030h,070h,0d0h,001h,0d1h,071h,065h	; 754a  ........ 0p...qe
	defb 061h,055h,031h,004h,0d2h,0b0h,0a0h,0b0h,0d1h,000h,020h,030h,070h,0d0h,001h,0d1h	; 755a  aU1....... 0p...
	defb 071h,065h,061h,053h,070h,050h,030h,010h,004h,0ech,0eah,002h,001h,0efh,0feh,001h	; 756a  qeaSpP0.........
	defb 0e9h,007h,0f2h,020h,0f1h,041h,0f8h,002h,0eah,005h,0ebh,001h,010h,0c0h,0d1h,030h	; 757a  ... .A.........0
	defb 070h,0fbh,004h,088h,075h,060h,090h,0fbh,004h,08fh,075h,050h,080h,0fbh,003h,095h	; 758a  p...u`....uP....
	defb 075h,0d0h,010h,050h,0eeh,001h,031h,000h,0d1h,072h,0eah,003h,071h,0eah,004h,0efh	; 759a  u..P..1..r..q...
	defb 030h,070h,0fbh,004h,0aah,075h,060h,090h,0fbh,004h,0b0h,075h,050h,080h,0fbh,003h	; 75aa  0p...u`....uP...
	defb 0b6h,075h,0d0h,010h,050h,0eah,005h,030h,000h,0d1h,0b0h,080h,070h,050h,030h,0fdh	; 75ba  .u..P..0....pP0.
	defb 03fh,075h,0feh,001h,0e9h,007h,0f2h,020h,0f1h,041h,0f8h,015h,0eah,00ah,0dbh,004h	; 75ca  ?u..... .A......
	defb 0ebh,031h,060h,0d2h,070h,0a0h,0d1h,000h,030h,071h,001h,0ebh,011h,070h,023h,0eah	; 75da  .1`.p...0q...p#.
	defb 004h,021h,0eah,00ah,021h,023h,0eah,004h,021h,0eah,00ah,001h,0d2h,073h,0eah,004h	; 75ea  .!..!#..!....s..
	defb 070h,0ebh,031h,060h,0eah,00ah,0d2h,070h,070h,070h,0d2h,070h,0a0h,0d1h,000h,030h	; 75fa  p.1`...ppp.p...0
	defb 071h,001h,023h,0eah,004h,021h,0eah,00ah,021h,023h,010h,010h,0d2h,0a0h,080h,075h	; 760a  q.#..!..!#.....u
	defb 0dch,0ech,0eah,002h,071h,0feh,001h,0e9h,007h,0f2h,020h,0f1h,041h,0f8h,009h,0eah	; 761a  ....q..... .A...
	defb 00ah,0dbh,004h,0ebh,041h,050h,0d1h,000h,030h,0fbh,004h,030h,076h,020h,060h,0fbh	; 762a  ....AP..0..0v `.
	defb 004h,037h,076h,010h,050h,0fbh,003h,03dh,076h,080h,0d0h,010h,0ebh,001h,070h,001h	; 763a  .7v.P..=v.....p.
	defb 0d1h,070h,032h,0eah,004h,031h,0ebh,041h,050h,0eah,00ah,000h,030h,0fbh,004h,055h	; 764a  .p2..1.AP...0..U
	defb 076h,020h,060h,0fbh,004h,05bh,076h,010h,050h,0fbh,003h,061h,076h,080h,0d0h,010h	; 765a  v `..[v.P..av...
	defb 000h,0d1h,070h,060h,050h,000h,0d2h,0a0h,080h,070h,0fdh,0cch,075h,0feh,001h,0f8h	; 766a  ..p`P....p..u...
	defb 023h,0e9h,008h,0eah,00dh,0dbh,004h,0ebh,009h,077h,0c1h,0d4h,070h,040h,010h,0d5h	; 767a  #........w..p@..
	defb 0a0h,0fbh,004h,085h,076h,060h,030h,000h,0d5h,090h,0fbh,004h,08fh,076h,0d5h,0a0h	; 768a  ....v`0......v..
	defb 0d4h,010h,040h,070h,040h,070h,0a0h,070h,030h,060h,090h,0d3h,000h,0d4h,090h,0d3h	; 769a  ..@p@p.p0`......
	defb 000h,030h,000h,0fbh,002h,098h,076h,0fdh,085h,076h,0feh,001h,0f8h,015h,0e9h,008h	; 76aa  .0....v..v......
	defb 0eah,007h,0ebh,001h,010h,0c2h,0d2h,070h,040h,010h,0d3h,0a0h,0fbh,004h,0c0h,076h	; 76ba  .......p@......v
	defb 060h,030h,000h,0d3h,090h,0fbh,004h,0cah,076h,0eah,008h,0d3h,0a0h,0d2h,010h,040h	; 76ca  `0......v......@
	defb 070h,040h,070h,0a0h,070h,030h,060h,090h,0d1h,000h,0d2h,090h,0d1h,000h,030h,000h	; 76da  p@p.p0`.......0.
	defb 0fbh,002h,0d3h,076h,0fdh,0c0h,076h,0feh,001h,0f8h,01ah,0e9h,008h,0dbh,003h,0eah	; 76ea  ...v..v.........
	defb 008h,0ebh,031h,080h,0c1h,0d2h,070h,040h,010h,0d3h,0a0h,0fbh,004h,0ffh,076h,060h	; 76fa  ..1...p@......v`
	defb 030h,000h,0d3h,090h,0fbh,004h,009h,077h,0d3h,0a0h,0d2h,010h,040h,070h,040h,070h	; 770a  0......w....@p@p
	defb 0a0h,070h,030h,060h,090h,0d1h,000h,0d2h,090h,0d1h,000h,030h,000h,0fbh,002h,012h	; 771a  .p0`.......0....
	defb 077h,0fdh,0ffh,076h,0feh,001h,0f8h,015h,0e9h,008h,0eah,00bh,0dbh,003h,0ebh,051h	; 772a  w..v...........Q
	defb 070h,0c1h,0d2h,070h,040h,010h,0d3h,0a0h,0fbh,004h,03ch,077h,060h,030h,000h,0d3h	; 773a  p..p@.....<w`0..
	defb 090h,0fbh,004h,046h,077h,0ebh,021h,070h,0d3h,0a0h,0d2h,010h,040h,070h,040h,070h	; 774a  ...Fw.!p....@p@p
	defb 0a0h,070h,030h,060h,090h,0d1h,000h,0d2h,090h,0d1h,000h,030h,000h,0fbh,002h,04fh	; 775a  .p0`.......0...O
	defb 077h,0fdh,03ch,077h,0feh,001h,0f8h,015h,0e9h,008h,0eah,00ah,0dbh,003h,0ebh,021h	; 776a  w.<w...........!
	defb 070h,0c1h,0d2h,040h,010h,0d3h,0a0h,070h,0fbh,004h,07ch,077h,0d3h,030h,000h,090h	; 777a  p..@...p..|w.0..
	defb 060h,0fbh,004h,086h,077h,0d3h,070h,0a0h,0d2h,010h,040h,010h,040h,070h,040h,000h	; 778a  `...w.p...@.@p@.
	defb 030h,060h,090h,060h,090h,0d1h,000h,0d2h,090h,0fbh,002h,08fh,077h,0fdh,07ch,077h	; 779a  0`.`........w.|w
	defb 0feh,001h,0e9h,00ah,0f8h,023h,0d6h,010h,002h,0eah,00ah,0edh,007h,0ebh,081h,040h	; 77aa  .....#.........@
	defb 0c0h,0d3h,00bh,01bh,03bh,0d4h,0bbh,0d3h,01bh,04bh,01bh,0fdh,0bbh,077h,0feh,001h	; 77ba  .........K...w..
	defb 0e9h,00ah,0f8h,023h,0d6h,030h,002h,0eah,00dh,0edh,00ah,0ebh,081h,050h,0c0h,0d4h	; 77ca  ...#.0.......P..
	defb 00bh,01bh,03bh,0d5h,0bbh,0d4h,01bh,04bh,01bh,0fdh,0d9h,077h,0feh,001h,0e9h,002h	; 77da  .......K...w....
	defb 0d6h,002h,001h,0f8h,00bh,0eah,00ah,0ebh,003h,080h,0c4h,0eah,00ah,0d2h,070h,0eah	; 77ea  ..............p.
	defb 002h,070h,0eah,00ah,070h,0eah,002h,070h,0eah,00ah,070h,0eah,002h,070h,0eah,00ah	; 77fa  .p..p..p..p..p..
	defb 070h,0eah,002h,070h,0eah,00ah,070h,0eah,002h,070h,0eah,00ah,0d1h,000h,0eah,002h	; 780a  p..p..p..p......
	defb 000h,0eah,00ah,000h,0eah,002h,000h,0eah,00ah,000h,0eah,002h,000h,0eah,00ah,000h	; 781a  ................
	defb 0eah,002h,000h,0eah,00ah,000h,0eah,002h,000h,0eah,00ah,0d2h,0b0h,0eah,002h,0b0h	; 782a  ................
	defb 0eah,00ah,0b0h,0eah,002h,0b0h,0eah,00ah,0b0h,0eah,002h,0b0h,0eah,00ah,0b0h,0eah	; 783a  ................
	defb 002h,0b0h,0eah,00ah,0b0h,0eah,002h,0b0h,0fbh,00ah,0f5h,077h,0feh,001h,0e9h,002h	; 784a  ...........w....
	defb 0d6h,002h,001h,0f8h,00bh,0eah,00ah,0ebh,003h,080h,0eah,00ah,0d2h,070h,0eah,002h	; 785a  .............p..
	defb 070h,0eah,00ah,070h,0eah,002h,070h,0eah,00ah,070h,0eah,002h,070h,0eah,00ah,070h	; 786a  p..p..p..p..p..p
	defb 0eah,002h,070h,0eah,00ah,070h,0eah,002h,070h,0eah,00ah,0d1h,010h,0eah,002h,010h	; 787a  ..p..p..p.......
	defb 0eah,00ah,010h,0eah,002h,010h,0eah,00ah,010h,0eah,002h,010h,0eah,00ah,010h,0eah	; 788a  ................
	defb 002h,010h,0eah,00ah,010h,0eah,002h,010h,0eah,00ah,0d2h,0a0h,0eah,002h,0a0h,0eah	; 789a  ................
	defb 00ah,0a0h,0eah,002h,0a0h,0eah,00ah,0a0h,0eah,002h,0a0h,0eah,00ah,0a0h,0eah,002h	; 78aa  ................
	defb 0a0h,0eah,00ah,0a0h,0eah,002h,0a0h,0fbh,004h,056h,078h,0fdh,0f5h,077h,0feh,001h	; 78ba  .........Vx..w..
	defb 0eeh,002h,0e9h,002h,0eeh,004h,0f8h,05ch,0eah,00ah,0ebh,003h,080h,0c4h,0eah,00ah	; 78ca  .......\........
	defb 0d2h,070h,0eah,002h,070h,0eah,00ah,070h,0eah,002h,070h,0eah,00ah,070h,0eah,002h	; 78da  .p..p..p..p..p..
	defb 070h,0eah,00ah,070h,0eah,002h,070h,0eah,00ah,070h,0eah,002h,070h,0eah,00ah,0d1h	; 78ea  p..p..p..p..p...
	defb 000h,0eah,002h,000h,0eah,00ah,000h,0eah,002h,000h,0eah,00ah,000h,0eah,002h,000h	; 78fa  ................
	defb 0eah,00ah,000h,0eah,002h,000h,0eah,00ah,000h,0eah,002h,000h,0eah,00ah,0d2h,0b0h	; 790a  ................
	defb 0eah,002h,0b0h,0eah,00ah,0b0h,0eah,002h,0b0h,0eah,00ah,0b0h,0eah,002h,0b0h,0eah	; 791a  ................
	defb 00ah,0b0h,0eah,002h,0b0h,0eah,00ah,0b0h,0eah,002h,0b0h,0fbh,00ah,0d8h,078h,0feh	; 792a  ..............x.
	defb 001h,0eeh,004h,0e9h,002h,0f8h,05ch,0eah,00ah,0ebh,003h,080h,0d2h,0eah,00ah,070h	; 793a  ......\........p
	defb 0eah,002h,070h,0eah,00ah,070h,0eah,002h,070h,0eah,00ah,070h,0eah,002h,070h,0eah	; 794a  ..p..p..p..p..p.
	defb 00ah,070h,0eah,002h,070h,0eah,00ah,070h,0eah,002h,070h,0eah,00ah,0d1h,010h,0eah	; 795a  .p..p..p..p.....
	defb 002h,010h,0eah,00ah,010h,0eah,002h,010h,0eah,00ah,010h,0eah,002h,010h,0eah,00ah	; 796a  ................
	defb 010h,0eah,002h,010h,0eah,00ah,010h,0eah,002h,010h,0eah,00ah,0d2h,0a0h,0eah,002h	; 797a  ................
	defb 0a0h,0eah,00ah,0a0h,0eah,002h,0a0h,0eah,00ah,0a0h,0eah,002h,0a0h,0eah,00ah,0a0h	; 798a  ................
	defb 0eah,002h,0a0h,0eah,00ah,0a0h,0eah,002h,0a0h,0fbh,004h,039h,079h,0fdh,0d8h,078h	; 799a  ...........9y..x
	defb 0feh,001h,0e9h,002h,0dbh,002h,0f8h,00bh,0eah,019h,0edh,034h,0ebh,007h,080h,0c4h	; 79aa  ...........4....
	defb 0d2h,001h,001h,001h,001h,001h,071h,071h,071h,071h,071h,071h,071h,071h,071h,071h	; 79ba  ......qqqqqqqqqq
	defb 0fbh,002h,0bah,079h,011h,011h,011h,011h,011h,071h,071h,071h,071h,071h,071h,071h	; 79ca  ...y.....qqqqqqq
	defb 071h,071h,071h,0fbh,002h,0ceh,079h,031h,031h,031h,031h,031h,071h,071h,071h,071h	; 79da  qqq...y11111qqqq
	defb 071h,071h,071h,071h,071h,071h,0fbh,004h,0e1h,079h,011h,011h,011h,011h,011h,071h	; 79ea  qqqqqq...y.....q
	defb 071h,071h,071h,071h,071h,071h,071h,071h,071h,0fbh,002h,0e1h,079h,041h,041h,041h	; 79fa  qqqqqqqqq...yAAA
	defb 041h,041h,071h,071h,071h,071h,071h,071h,071h,071h,071h,071h,0fbh,002h,007h,07ah	; 7a0a  AAqqqqqqqqqq...z
	defb 011h,011h,011h,011h,011h,071h,071h,071h,071h,071h,071h,071h,071h,071h,071h,0fbh	; 7a1a  .....qqqqqqqqqq.
	defb 002h,01ah,07ah,0fdh,0bah,079h,0feh,001h,0f8h,01ch,0e9h,002h,0eah,009h,0ebh,002h	; 7a2a  ..z..y..........
	defb 080h,0d2h,000h,0c0h,020h,0c0h,040h,0c0h,060h,0c0h,080h,0c0h,0a0h,0c0h,0d1h,000h	; 7a3a  .... .@.`.......
	defb 0c0h,020h,0c0h,0feh,001h,0f8h,002h,0f1h,051h,0e9h,001h,0ech,0eah,00ah,0d1h,004h	; 7a4a  . ......Q.......
	defb 0eah,003h,008h,0eah,00ah,003h,0eah,003h,002h,0e9h,007h,0eah,009h,023h,0eah,005h	; 7a5a  .............#..
	defb 020h,0eah,002h,020h,0eah,001h,020h,0ffh,0feh,001h,0f8h,023h,0e9h,002h,0eah,009h	; 7a6a   .. .. ....#....
	defb 0ebh,004h,080h,0d3h,000h,0c0h,020h,0c0h,040h,0c0h,060h,0c0h,080h,0c0h,0a0h,0c0h	; 7a7a  ...... .@.`.....
	defb 0d2h,000h,0c0h,020h,0c0h,0feh,001h,0f8h,023h,0f1h,051h,0e9h,001h,0ech,0eah,00bh	; 7a8a  ... ....#.Q.....
	defb 0d3h,004h,0eah,003h,008h,0eah,00bh,003h,0eah,003h,002h,0e9h,007h,0eah,00ah,023h	; 7a9a  ...............#
	defb 0eah,005h,020h,0eah,002h,020h,0eah,001h,020h,0ffh,0feh,001h,0f8h,015h,0e9h,002h	; 7aaa  .. .. .. .......
	defb 0eah,005h,0ebh,032h,070h,0d1h,001h,021h,041h,061h,081h,0a1h,0d0h,001h,021h,0feh	; 7aba  ...2p..!Aa....!.
	defb 001h,0f8h,002h,0f1h,051h,0e9h,001h,0ech,0eah,00ah,0d2h,074h,0eah,002h,078h,0eah	; 7aca  ....Q......t..x.
	defb 00ah,073h,0eah,002h,072h,0e9h,007h,0eah,009h,073h,0eah,005h,070h,0eah,002h,070h	; 7ada  .s..r....s..p..p
	defb 0eah,001h,070h,0ffh,0feh,001h,0eeh,001h,0f8h,023h,0e9h,002h,0eah,009h,0ebh,004h	; 7aea  ..p......#......
	defb 080h,0d2h,000h,0c0h,020h,0c0h,040h,0c0h,060h,0c0h,080h,0c0h,0a0h,0c0h,0d1h,000h	; 7afa  .... .@.`.......
	defb 0c0h,020h,0c0h,0feh,001h,0f8h,002h,0f1h,051h,0e9h,001h,0ech,0eah,009h,0d2h,044h	; 7b0a  . ......Q......D
	defb 0eah,002h,048h,0eah,009h,043h,0eah,002h,042h,0e9h,007h,0eah,008h,0b3h,0eah,005h	; 7b1a  ..H..C..B.......
	defb 0b0h,0eah,002h,0b0h,0eah,001h,0b0h,0ffh,0feh,001h,0f8h,015h,0e9h,002h,0eah,004h	; 7b2a  ................
	defb 0ebh,001h,010h,0d1h,003h,021h,041h,061h,081h,0a1h,0d0h,001h,0feh,001h,0f8h,002h	; 7b3a  .....!Aa........
	defb 0f1h,051h,0e9h,001h,0ech,0eah,00ah,0d0h,004h,0eah,002h,008h,0eah,00ah,003h,0eah	; 7b4a  .Q..............
	defb 002h,002h,0e9h,007h,0eah,009h,023h,0eah,005h,020h,0eah,002h,020h,0eah,001h,020h	; 7b5a  ......#.. .. ..
	defb 0ffh,0feh,001h,0e9h,00ah,0f2h,020h,0f1h,042h,0f8h,002h,0eah,00ah,0dbh,002h,0ebh	; 7b6a  ...... .B.......
	defb 003h,070h,0d1h,0c3h,012h,0d2h,095h,090h,0d1h,020h,010h,012h,0d2h,093h,050h,070h	; 7b7a  .p....... ....Pp
	defb 090h,0b0h,0d1h,020h,042h,0d2h,070h,0d1h,000h,040h,022h,0d2h,072h,0d1h,042h,070h	; 7b8a  ... B.p..@".r.Bp
	defb 050h,040h,022h,072h,0dbh,002h,0ebh,001h,070h,090h,090h,090h,090h,050h,090h,0b0h	; 7b9a  P@"r....p....P..
	defb 0b0h,0b0h,070h,090h,0b0h,0eah,00bh,0ebh,003h,060h,0f1h,041h,099h,0ech,0eah,001h	; 7baa  ..p......`.A....
	defb 091h,0ffh,0feh,001h,0eeh,002h,0e9h,00ah,0f8h,002h,0eah,00ah,0dbh,002h,0ebh,003h	; 7bba  ................
	defb 070h,0d1h,0c3h,012h,0d2h,092h,055h,092h,042h,022h,0ebh,001h,010h,0eah,006h,091h	; 7bca  p.....U.B"......
	defb 0b0h,0efh,0ebh,003h,070h,0eah,00ah,0d2h,072h,000h,040h,070h,072h,0d3h,0b2h,0d2h	; 7bda  ....p...r.@pr...
	defb 002h,040h,020h,000h,0d3h,0b2h,0d2h,022h,0ebh,001h,080h,050h,000h,050h,050h,000h	; 7bea  .@ ...."...P.PP.
	defb 050h,070h,020h,070h,0eah,009h,0d2h,070h,090h,0b0h,0f8h,015h,0d1h,010h,0d2h,090h	; 7bfa  Pp p...p........
	defb 020h,0ebh,003h,070h,015h,0ech,0eah,001h,011h,0ffh,0feh,001h,0e9h,00ah,0eah,00bh	; 7c0a   ..p............
	defb 0dbh,003h,0ebh,031h,080h,0f8h,023h,0d4h,0c3h,092h,090h,0d3h,040h,090h,0d4h,092h	; 7c1a  ...1..#.....@...
	defb 090h,090h,090h,092h,090h,0d3h,040h,090h,050h,020h,040h,050h,070h,0b0h,002h,000h	; 7c2a  ......@.P @Pp...
	defb 000h,000h,0d4h,072h,070h,0d3h,020h,070h,002h,002h,0d4h,072h,072h,050h,050h,0d3h	; 7c3a  ...rp. p...rrPP.
	defb 000h,052h,0d4h,070h,070h,0d3h,020h,072h,0d4h,090h,090h,0d3h,040h,095h,0ech,0eah	; 7c4a  .R.pp. r....@...
	defb 001h,091h,0ffh,0feh,001h,0eeh,001h,0e9h,00ah,0f2h,020h,0f1h,041h,0f8h,002h,0eah	; 7c5a  .......... .A...
	defb 006h,0ebh,001h,010h,0d1h,0c3h,013h,0d2h,095h,090h,0d1h,020h,010h,012h,0d2h,093h	; 7c6a  ........... ....
	defb 050h,070h,090h,0b0h,0d1h,020h,042h,0d2h,070h,0d1h,000h,040h,022h,0d2h,072h,0d1h	; 7c7a  Pp... B.p..@".r.
	defb 042h,070h,050h,040h,022h,072h,090h,090h,090h,090h,050h,090h,0b0h,0b0h,0b0h,070h	; 7c8a  BpP@"r....P....p
	defb 090h,0eah,009h,0f8h,017h,0ebh,003h,060h,0d1h,019h,0ech,0eah,001h,011h,0ffh,0feh	; 7c9a  .......`........
	defb 001h,0eeh,001h,0e9h,00ah,0f2h,020h,0f1h,042h,0f8h,017h,0eah,00ah,0dbh,002h,0ebh	; 7caa  ...... .B.......
	defb 003h,070h,0d2h,0c3h,092h,042h,0d3h,092h,0d2h,010h,090h,090h,042h,013h,020h,040h	; 7cba  .p...B......B. @
	defb 050h,070h,0b0h,0d1h,002h,0d2h,040h,070h,0d1h,000h,0d2h,0b2h,022h,0d2h,072h,0d1h	; 7cca  Pp....@p....".r.
	defb 000h,0d2h,070h,070h,072h,0b2h,0dbh,002h,0ebh,001h,070h,0d1h,000h,000h,000h,000h	; 7cda  ..ppr.....p.....
	defb 0d2h,090h,0d1h,000h,020h,020h,020h,020h,020h,020h,0f8h,015h,0d2h,090h,040h,0d3h	; 7cea  ....      ....@.
	defb 090h,0ebh,003h,070h,095h,0ech,0eah,001h,091h,0ffh,0feh,001h,0f2h,020h,0f1h,042h	; 7cfa  ...p......... .B
	defb 0f8h,00bh,0e9h,004h,0eah,00bh,0dbh,003h,0ebh,001h,080h,0d1h,041h,0eah,001h,041h	; 7d0a  ............A..A
	defb 0eah,00bh,0d2h,091h,0d1h,049h,0ebh,011h,080h,011h,011h,0d2h,0b1h,091h,0d1h,041h	; 7d1a  .....I.........A
	defb 041h,0d2h,091h,0ebh,002h,081h,0d1h,045h,0d2h,093h,0b3h,0d1h,013h,041h,0eah,002h	; 7d2a  A......E.....A..
	defb 041h,0eah,00ah,041h,095h,075h,0ebh,001h,080h,021h,021h,021h,0ebh,004h,070h,04fh	; 7d3a  A..A.u...!!!..pO
	defb 0dch,0eah,002h,043h,0c3h,0ffh,0feh,001h,0f8h,002h,0f2h,020h,0f1h,042h,0e9h,004h	; 7d4a  ...C....... .B..
	defb 0eah,00ah,0dbh,003h,0ebh,001h,080h,0d2h,091h,0eah,002h,091h,0eah,00ah,041h,099h	; 7d5a  ..............A.
	defb 041h,045h,091h,091h,041h,0ebh,002h,081h,095h,013h,043h,093h,091h,0eah,002h,091h	; 7d6a  AE..A.....C.....
	defb 0eah,00ah,091h,0d1h,045h,005h,0ebh,001h,080h,0d2h,091h,091h,091h,0ebh,004h,070h	; 7d7a  ....E..........p
	defb 08fh,0dch,0eah,002h,083h,0c3h,0ffh,0feh,001h,0f8h,028h,0e9h,004h,0eah,00bh,0dbh	; 7d8a  ..........(.....
	defb 003h,0ebh,021h,050h,0d5h,09fh,0ech,0eah,002h,091h,0eah,00bh,0ebh,051h,080h,091h	; 7d9a  ..!P.........Q..
	defb 091h,091h,073h,071h,071h,041h,071h,073h,073h,073h,05bh,055h,051h,051h,051h,04fh	; 7daa  ..sqqAqsss[UQQQO
	defb 0ech,0eah,001h,043h,0c3h,0ffh,0feh,001h,0eeh,001h,0f2h,020h,0f1h,042h,0f8h,00bh	; 7dba  ...C....... .B..
	defb 0e9h,004h,0eah,006h,0ebh,001h,010h,0d1h,043h,0eah,001h,041h,0eah,006h,0d2h,091h	; 7dca  ........C..A....
	defb 0d1h,049h,011h,011h,0d2h,0b1h,091h,0d1h,041h,041h,0d2h,091h,0d1h,045h,0d2h,093h	; 7dda  .I......AA...E..
	defb 0b3h,0d1h,013h,041h,0eah,002h,041h,0eah,006h,041h,095h,075h,021h,021h,021h,04dh	; 7dea  ...A..A..A.u!!!M
	defb 0dch,0eah,002h,043h,0c3h,0ffh,0feh,001h,0f8h,002h,0f2h,020h,0f1h,042h,0e9h,004h	; 7dfa  ...C....... .B..
	defb 0eah,00ah,0dbh,002h,0ebh,001h,080h,0d1h,011h,0eah,002h,011h,0eah,00ah,0d2h,011h	; 7e0a  ................
	defb 0d1h,019h,0ebh,001h,080h,0d2h,091h,0eeh,001h,041h,041h,041h,0efh,0d1h,011h,011h	; 7e1a  .........AAA....
	defb 0d2h,011h,0ebh,002h,081h,0d1h,015h,0d2h,043h,013h,043h,051h,0eah,002h,051h,0eah	; 7e2a  ........C.CQ..Q.
	defb 00ah,051h,0d1h,005h,0d2h,095h,0ebh,001h,080h,051h,051h,051h,0ebh,004h,070h,0bfh	; 7e3a  .Q.......QQQ..p.
	defb 0dch,0eah,002h,0b3h,0c3h,0ffh,0feh,001h,0f8h,015h,0f2h,020h,0f1h,042h,0e9h,009h	; 7e4a  ........... .B..
	defb 0eah,00ch,0dbh,001h,0ddh,026h,032h,0d1h,043h,000h,040h,073h,050h,040h,052h,002h	; 7e5a  .....&2.C.@sP@R.
	defb 002h,0e9h,00ah,0d2h,0a0h,050h,020h,045h,0ech,0eah,001h,041h,0ffh,0feh,001h,0f8h	; 7e6a  .....P E...A....
	defb 059h,0f2h,020h,0f1h,042h,0e9h,009h,0eah,009h,0dbh,001h,0ebh,005h,070h,0ddh,016h	; 7e7a  Y. .B........p..
	defb 032h,0d2h,073h,040h,070h,0a3h,0a0h,0a0h,092h,052h,032h,0e9h,00ah,050h,020h,0d3h	; 7e8a  2.s@p....R2..P .
	defb 0a0h,0d3h,005h,0ech,0eah,001h,001h,0ffh,0feh,001h,0e9h,009h,0f8h,023h,0eah,00ch	; 7e9a  .............#..
	defb 0dbh,002h,0ddh,014h,032h,0d4h,000h,000h,000h,0ebh,025h,060h,0eah,00ah,0d3h,001h	; 7eaa  ....2.....%`....
	defb 0ech,0eah,003h,000h,0ddh,014h,032h,0eah,00ch,0d5h,0a0h,0a0h,0a0h,0ebh,025h,060h	; 7eba  ......2.......%`
	defb 0eah,00ah,0d4h,0a1h,0ech,0eah,003h,0a0h,0ddh,014h,032h,0eah,00ch,0d5h,090h,090h	; 7eca  ..........2.....
	defb 090h,0ddh,006h,042h,0d4h,092h,082h,0e9h,00ah,0a2h,0ebh,005h,070h,0eah,00ah,0d4h	; 7eda  ...B........p...
	defb 075h,0ech,0eah,001h,071h,0ffh,0feh,001h,0f8h,01dh,0f2h,020h,0f1h,041h,0e9h,009h	; 7eea  u...q...... .A..
	defb 0eah,009h,0dbh,002h,0ddh,016h,032h,0d2h,043h,000h,040h,073h,050h,040h,052h,0eah	; 7efa  ......2.C.@sP@R.
	defb 008h,002h,002h,0e9h,00ah,0eah,009h,0d3h,0a0h,050h,020h,045h,0ech,0eah,001h,041h	; 7f0a  .........P E...A
	defb 0ffh,0feh,001h,0f8h,015h,0f2h,020h,0f1h,042h,0e9h,009h,0eah,00ah,0dbh,002h,0ebh	; 7f1a  ...... .B.......
	defb 005h,070h,0d1h,003h,0d2h,070h,0d1h,000h,043h,020h,020h,002h,0d2h,092h,082h,0e9h	; 7f2a  .p...p..C  .....
	defb 00ah,0d2h,020h,0d3h,0a0h,050h,0d3h,075h,0ech,0eah,001h,071h,0ffh,000h,000h,000h	; 7f3a  .. ..P.u...q....
	defb 000h,000h,000h,000h,000h,000h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 7f4a  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7f5a  ................
	defb 000h,000h,000h,000h,000h,000h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 7f6a  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 7f7a  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7f8a  ................
	defb 000h,000h,000h,000h,000h,000h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 7f9a  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 7faa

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
;   baja de la imagen de Yie Ar Kung-Fu II (j3), byte a byte (16.384 de
;   16.384); el motor no lee nada de aqui
;   0x8000..0xc000  (16384 bytes)
DATA_copia:
	defb 0c3h,00dh,040h,0c3h,0e0h,042h,0c3h,02ah,040h,0c3h,0ech,042h,0c9h,03eh,0ffh,021h	; 8000  ..@..B.*@..B.>.!
	defb 0a0h,0d2h,077h,023h,077h,023h,011h,0a3h,0d2h,036h,001h,001h,00eh,000h,0edh,0b0h	; 8010  ..w#w#...6......
	defb 0cdh,088h,053h,01eh,0bfh,03eh,007h,0c3h,093h,000h,0cdh,088h,040h,03ah,0bch,0d2h	; 8020  ..S..>......@:..
	defb 0b7h,0cah,03eh,040h,0afh,032h,0bch,0d2h,03ah,0bdh,0d2h,0cdh,085h,043h,0c3h,08dh	; 8030  ..>@.2..:....C..
	defb 044h,023h,0ddh,07eh,009h,03ch,0beh,028h,013h,0fah,04dh,040h,03dh,0ddh,077h,009h	; 8040  D#.~.<.(..M@=.w.
	defb 023h,07eh,0ddh,077h,003h,023h,07eh,0ddh,077h,004h,018h,009h,023h,023h,0afh,0ddh	; 8050  #~.w.#~.w...##..
	defb 077h,009h,0cdh,056h,042h,0ddh,034h,000h,018h,04eh,03ah,040h,0e0h,05fh,079h,0feh	; 8060  w..VB.4..N:@._y.
	defb 001h,028h,001h,03dh,007h,007h,007h,015h,028h,004h,02fh,0a3h,018h,001h,0b3h,032h	; 8070  .(.=....(./....2
	defb 040h,0e0h,05fh,03eh,007h,0c3h,093h,000h,03ah,040h,0e0h,0cdh,07fh,040h,00eh,001h	; 8080  @._>....:@...@..
	defb 0ddh,021h,010h,0e0h,0d9h,006h,003h,011h,010h,000h,0d9h,0ddh,07eh,002h,0b7h,020h	; 8090  .!..........~..
	defb 005h,0cdh,040h,041h,018h,003h,0cdh,0b1h,040h,00ch,00ch,0d9h,0ddh,019h,010h,0eah	; 80a0  ..@A....@.......
	defb 0c9h,0cbh,077h,016h,001h,0cch,06ah,040h,0ddh,07eh,002h,0b7h,0fah,04fh,041h,0ddh	; 80b0  ..w...j@.~...OA.
	defb 036h,00bh,000h,0ddh,035h,000h,0c0h,0ddh,06eh,003h,0ddh,066h,004h,07eh,0feh,0feh	; 80c0  6...5...n..f.~..
	defb 0cah,041h,040h,030h,06bh,0ddh,0cbh,002h,07eh,0c2h,09dh,041h,0e6h,0f0h,0feh,020h	; 80d0  .A@0k...~..A...
	defb 07eh,020h,007h,0e6h,00fh,0ddh,077h,001h,023h,07eh,0e6h,0f0h,0feh,010h,020h,011h	; 80e0  ~ ....w.#~.... .
	defb 07eh,0e6h,00fh,087h,05fh,03eh,006h,0cdh,093h,000h,016h,000h,0cdh,06ah,040h,023h	; 80f0  ~..._>.......j@#
	defb 07eh,0b7h,020h,005h,047h,057h,05fh,018h,00eh,0e6h,0f0h,047h,0aeh,057h,023h,05eh	; 8100  ~. .GW_....G.W#^
	defb 0ddh,07eh,00bh,0b7h,0c2h,06ch,042h,0cdh,056h,042h,0ebh,0cdh,04bh,042h,078h,00fh	; 8110  .~...lB.VB..KBx.
	defb 00fh,00fh,00fh,067h,0ddh,07eh,00bh,0b7h,020h,051h,0ddh,05eh,001h,0ddh,073h,000h	; 8120  ...g.~.. Q.^..s.
	defb 0ddh,07eh,00eh,083h,0ddh,077h,008h,0ddh,07eh,002h,0b7h,0fah,07bh,041h,018h,03dh	; 8130  .~...w..~...{A.=
	defb 016h,001h,0cdh,06ah,040h,0afh,0ddh,077h,002h,0ddh,077h,00bh,067h,018h,02eh,0ddh	; 8140  ...j@..w..w.g...
	defb 035h,000h,0cah,0c7h,040h,0ddh,07eh,00bh,0b7h,0c2h,05eh,042h,0ddh,035h,008h,0ddh	; 8150  5...@.~...^B.5..
	defb 07eh,008h,0ddh,0beh,000h,020h,009h,05fh,0ddh,07eh,00fh,0bbh,07bh,030h,004h,0c9h	; 8160  ~.... ._.~..{0..
	defb 0ddh,035h,008h,0ddh,07eh,007h,03dh,0f8h,0ddh,077h,007h,0afh,067h,079h,00fh,0c6h	; 8170  .5..~.=..w..gy..
	defb 088h,05ch,0cdh,093h,000h,079h,0feh,005h,0c0h,03ah,041h,0e0h,0b7h,0c8h,047h,0ddh	; 8180  .\...y...:A...G.
	defb 07eh,002h,0feh,019h,0c8h,0afh,032h,041h,0e0h,078h,0c3h,0ech,042h,07eh,0e6h,0f0h	; 8190  ~.....2A.x..B~..
	defb 0feh,0d0h,07eh,020h,007h,0e6h,00fh,0ddh,077h,00ah,023h,07eh,0feh,0f0h,038h,018h	; 81a0  ..~ ....w.#~..8.
	defb 0e6h,00fh,0ddh,077h,006h,023h,07eh,0e6h,0f0h,00fh,00fh,00fh,00fh,0ddh,077h,00eh	; 81b0  ...w.#~.......w.
	defb 07eh,0e6h,00fh,0ddh,077h,00fh,023h,07eh,0feh,0e0h,038h,01bh,0e6h,00fh,0cbh,05fh	; 81c0  ~...w.#~..8...._
	defb 028h,010h,0cbh,047h,020h,005h,0ddh,077h,00bh,018h,00ah,0afh,0ddh,077h,00bh,023h	; 81d0  (..G ..w.....w.#
	defb 018h,0bbh,0ddh,077h,005h,023h,07eh,0e6h,00fh,047h,0ddh,07eh,00ah,028h,005h,0ddh	; 81e0  ...w.#~..G.~.(..
	defb 086h,00ah,010h,0fbh,0ddh,077h,001h,07eh,0cdh,056h,042h,0e6h,0f0h,00fh,00fh,00fh	; 81f0  .....w.~.VB.....
	defb 00fh,047h,0ddh,07eh,00bh,0b7h,028h,01eh,0ddh,07eh,001h,0ddh,077h,000h,078h,087h	; 8200  .G.~..(..~..w.x.
	defb 021h,087h,042h,085h,06fh,0d2h,019h,042h,024h,05eh,0ddh,073h,00ch,023h,056h,0ddh	; 8210  !.B.o..B$^.s.#V.
	defb 072h,00dh,0ebh,0c3h,0e9h,040h,078h,0d6h,00ch,028h,003h,0ddh,07eh,006h,0ddh,077h	; 8220  r....@x..(..~..w
	defb 007h,0cdh,023h,041h,078h,021h,07bh,042h,085h,06fh,0d2h,03eh,042h,024h,06eh,026h	; 8230  ..#Ax!{B.o.>B$n&
	defb 000h,0ddh,07eh,005h,0b7h,028h,004h,047h,029h,010h,0fdh,079h,05ch,0cdh,093h,000h	; 8240  ..~..(.G)..y\...
	defb 079h,03dh,05dh,0c3h,093h,000h,023h,0ddh,075h,003h,0ddh,074h,004h,0c9h,0ddh,06eh	; 8250  y=]...#.u..t...n
	defb 00ch,0ddh,066h,00dh,07eh,0feh,0ffh,028h,00dh,0c3h,0e9h,040h,023h,0ddh,075h,00ch	; 8260  ..f.~..(...@#.u.
	defb 0ddh,074h,00dh,0c3h,01ah,041h,026h,000h,0c3h,07dh,041h,06bh,065h,05fh,05ah,055h	; 8270  .t...A&..}Ake_ZU
	defb 050h,04ch,047h,043h,040h,03ch,039h,08fh,042h,093h,042h,0ach,042h,0c1h,042h,010h	; 8280  PLGC@<9.B.B.B.B.
	defb 0d0h,000h,0ffh,0b1h,000h,0a1h,00ah,091h,015h,081h,020h,081h,02ah,081h,035h,081h	; 8290  .......... .*.5.
	defb 040h,081h,04ah,081h,055h,081h,060h,081h,06ah,081h,075h,0ffh,0b1h,095h,0a1h,08ah	; 82a0  @.J.U.`.j.u.....
	defb 091h,080h,081h,075h,081h,06ah,081h,060h,081h,055h,081h,04ah,081h,040h,081h,035h	; 82b0  ...u.j.`.U.J.@.5
	defb 0ffh,0b2h,000h,0a2h,00ah,092h,015h,082h,020h,082h,02ah,082h,035h,082h,040h,082h	; 82c0  ........ .*.5.@.
	defb 04ah,082h,055h,082h,060h,082h,06ah,082h,075h,082h,080h,082h,08ah,082h,095h,0ffh	; 82d0  J.U.`.j.u.......
	defb 0f3h,0e5h,021h,002h,0e0h,0cbh,076h,0cah,082h,043h,018h,002h,0f3h,0e5h,0d5h,0c5h	; 82e0  ..!...v..C......
	defb 0f5h,04fh,006h,002h,016h,03fh,021h,012h,0e0h,0a2h,0feh,013h,038h,007h,0feh,019h	; 82f0  .O...?!.....8...
	defb 038h,019h,004h,018h,016h,0feh,011h,020h,00fh,07eh,05fh,03ah,041h,0e0h,0b7h,028h	; 8300  8...... .~_:A..(
	defb 007h,0bbh,028h,004h,03eh,019h,018h,0d9h,02eh,032h,005h,07eh,0a2h,05fh,0feh,013h	; 8310  ..(.>....2.~._..
	defb 038h,006h,079h,0a2h,0feh,013h,030h,005h,079h,0a2h,0bbh,038h,052h,087h,011h,0dah	; 8320  8.y...0.y..8R...
	defb 064h,083h,05fh,0d2h,037h,043h,014h,02bh,02bh,036h,001h,023h,036h,001h,023h,071h	; 8330  d._.7C.++6.#6.#q
	defb 023h,01ah,077h,023h,013h,01ah,077h,03eh,005h,085h,06fh,0d2h,04fh,043h,024h,0afh	; 8340  #.w#..w>..o.OC$.
	defb 077h,03eh,007h,085h,06fh,0d2h,059h,043h,024h,013h,010h,0ddh,079h,0feh,019h,0c2h	; 8350  w>..o.YC$...y...
	defb 064h,043h,03eh,025h,0feh,05ch,0c2h,06bh,043h,03eh,025h,0feh,025h,0cah,077h,043h	; 8360  dC>%.\.kC>%.%.wC
	defb 0cbh,07fh,0cah,07fh,043h,0e6h,07fh,032h,0bdh,0d2h,03eh,001h,032h,0bch,0d2h,0f1h	; 8370  ....C..2..>.2...
	defb 0c1h,0d1h,0e1h,0fbh,0c9h,04fh,021h,081h,0d2h,071h,021h,068h,055h,079h,081h,05fh	; 8380  .....O!..q!hUy._
	defb 016h,000h,019h,05eh,023h,056h,0ebh,011h,082h,0d2h,001h,012h,000h,0edh,0b0h,0ddh	; 8390  ...^#V..........
	defb 021h,084h,0d2h,021h,082h,0d2h,0cbh,07eh,028h,00ch,023h,07eh,021h,001h,0d0h,0cdh	; 83a0  !..!...~(.#~!...
	defb 033h,044h,0ddh,023h,0ddh,023h,021h,082h,0d2h,0cbh,076h,028h,00ch,023h,07eh,021h	; 83b0  3D.#.#!...v(.#~!
	defb 041h,0d0h,0cdh,033h,044h,0ddh,023h,0ddh,023h,021h,082h,0d2h,0cbh,06eh,028h,00ch	; 83c0  A..3D.#.#!...n(.
	defb 023h,07eh,021h,081h,0d0h,0cdh,033h,044h,0ddh,023h,0ddh,023h,021h,082h,0d2h,0cbh	; 83d0  #~!...3D.#.#!...
	defb 066h,028h,00ch,023h,07eh,021h,0c1h,0d0h,0cdh,033h,044h,0ddh,023h,0ddh,023h,021h	; 83e0  f(.#~!...3D.#.#!
	defb 082h,0d2h,0cbh,05eh,028h,00ch,023h,07eh,021h,001h,0d1h,0cdh,033h,044h,0ddh,023h	; 83f0  ...^(.#~!...3D.#
	defb 0ddh,023h,021h,082h,0d2h,0cbh,056h,028h,00ch,023h,07eh,021h,041h,0d1h,0cdh,033h	; 8400  .#!...V(.#~!A..3
	defb 044h,0ddh,023h,0ddh,023h,021h,082h,0d2h,0cbh,04eh,028h,00ch,023h,07eh,021h,081h	; 8410  D.#.#!...N(.#~!.
	defb 0d1h,0cdh,033h,044h,0ddh,023h,0ddh,023h,021h,082h,0d2h,0cbh,046h,0c8h,023h,07eh	; 8420  ..3D.#.#!...F.#~
	defb 021h,0c1h,0d1h,046h,0ebh,012h,01bh,021h,081h,0d2h,07eh,012h,013h,013h,0ddh,07eh	; 8430  !..F...!..~....~
	defb 000h,012h,013h,0ddh,07eh,001h,012h,013h,021h,051h,044h,001h,03ch,000h,0edh,0b0h	; 8440  ....~...!QD.<...
	defb 0c9h,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8450  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8460  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8470  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,021h,080h,0d2h	; 8480  .............!..
	defb 0cbh,04eh,0c2h,00ah,045h,03ah,080h,0d2h,0cbh,047h,0c4h,04eh,04ch,03eh,001h,032h	; 8490  .N..E:...G.NL>.2
	defb 099h,0d2h,0ddh,021h,000h,0d0h,0cdh,009h,045h,03eh,002h,032h,099h,0d2h,0ddh,021h	; 84a0  ...!....E>.2...!
	defb 040h,0d0h,0cdh,009h,045h,03eh,004h,032h,099h,0d2h,0ddh,021h,080h,0d0h,0cdh,009h	; 84b0  @...E>.2...!....
	defb 045h,03eh,008h,032h,099h,0d2h,0ddh,021h,0c0h,0d0h,0cdh,001h,045h,03eh,010h,032h	; 84c0  E>.2...!....E>.2
	defb 099h,0d2h,0ddh,021h,000h,0d1h,0cdh,001h,045h,03eh,020h,032h,099h,0d2h,0ddh,021h	; 84d0  ...!....E> 2...!
	defb 040h,0d1h,0cdh,001h,045h,03eh,040h,032h,099h,0d2h,0ddh,021h,080h,0d1h,0cdh,001h	; 84e0  @...E>@2...!....
	defb 045h,03eh,080h,032h,099h,0d2h,0ddh,021h,0c0h,0d1h,0cdh,001h,045h,0cdh,047h,051h	; 84f0  E>.2...!....E.GQ
	defb 0c9h,0ddh,07eh,000h,0b7h,0c4h,022h,045h,0c9h,0c9h,03eh,008h,032h,099h,0d2h,0ddh	; 8500  ..~..."E..>.2...
	defb 021h,0c0h,0d0h,0cdh,001h,045h,03eh,0bfh,032h,098h,0d2h,0cdh,0f2h,04dh,0cdh,047h	; 8510  !....E>.2....M.G
	defb 051h,0c9h,0ddh,035h,004h,0c2h,064h,047h,0ddh,06eh,002h,0ddh,066h,003h,07eh,0feh	; 8520  Q..5..dG.n..f.~.
	defb 0ffh,0cah,0d2h,04ch,0feh,0d0h,038h,007h,0cdh,00bh,04dh,023h,0c3h,02eh,045h,0ddh	; 8530  ...L..8...M#..E.
	defb 0cbh,009h,046h,0c2h,056h,045h,0ddh,0cbh,009h,04eh,0c2h,0c7h,045h,0ddh,07eh,009h	; 8540  ..F.VE...N..E.~.
	defb 0e6h,01ch,0c2h,040h,046h,0c9h,07eh,0e6h,00fh,047h,0ddh,07eh,014h,028h,004h,05fh	; 8550  ...@F.~..G.~.(._
	defb 083h,010h,0fdh,0ddh,077h,004h,07eh,0e6h,0f0h,00fh,00fh,00fh,00fh,0cdh,0cbh,046h	; 8560  ....w.~........F
	defb 0ddh,0cbh,009h,07eh,0c0h,0feh,00ch,030h,038h,021h,0bah,045h,05fh,016h,000h,019h	; 8570  ...~...08!.E_...
	defb 06eh,026h,000h,0ddh,07eh,016h,0b7h,028h,004h,047h,029h,010h,0fdh,0ddh,075h,010h	; 8580  n&..~..(.G)...u.
	defb 0ddh,074h,011h,0ddh,05eh,015h,03ah,080h,0d2h,0e6h,011h,0c4h,0aeh,04ch,0ddh,073h	; 8590  .t..^.:......L.s
	defb 012h,0ddh,07eh,00dh,0e6h,0f0h,0ddh,077h,00dh,0ddh,0cbh,00dh,0ceh,0cdh,0d3h,046h	; 85a0  ..~....w.......F
	defb 0c9h,0ddh,07eh,00dh,0e6h,0f0h,0ddh,077h,00dh,0c9h,06ah,064h,05eh,059h,054h,04fh	; 85b0  ..~....w..jd^YTO
	defb 04ah,046h,042h,03fh,03bh,038h,035h,0ddh,07eh,00dh,0e6h,003h,028h,063h,0feh,001h	; 85c0  JFB?.85.~...(c..
	defb 028h,036h,07eh,0ddh,0cbh,00eh,076h,020h,01bh,0ddh,0cbh,00eh,06eh,020h,01ah,0e6h	; 85d0  (6~...v ....n ..
	defb 0f0h,047h,0aeh,057h,023h,07eh,0ddh,077h,010h,0ddh,072h,011h,078h,00fh,00fh,00fh	; 85e0  .G.W#~.w..r.x...
	defb 00fh,047h,018h,018h,0ddh,077h,010h,018h,027h,0e6h,0f0h,00fh,00fh,00fh,00fh,047h	; 85f0  .G...w..'......G
	defb 07eh,0e6h,00fh,0ddh,077h,011h,018h,004h,07eh,0e6h,00fh,047h,03ah,099h,0d2h,0feh	; 8600  ~...w...~..G:...
	defb 008h,030h,008h,0ddh,0cbh,00dh,056h,028h,002h,006h,010h,004h,004h,0ddh,070h,012h	; 8610  .0....V(......p.
	defb 0ddh,05eh,012h,03ah,080h,0d2h,0e6h,011h,0c4h,0aeh,04ch,0ddh,073h,012h,0cdh,0d3h	; 8620  .^.:......L.s...
	defb 046h,0ddh,0cbh,009h,07eh,0c0h,0cdh,0cbh,046h,0ddh,07eh,013h,0ddh,077h,004h,0c9h	; 8630  F...~...F.~..w..
	defb 0ddh,0cbh,009h,0feh,0cdh,056h,045h,047h,0cdh,077h,046h,078h,087h,05fh,016h,000h	; 8640  .....VEG.wFx._..
	defb 019h,05eh,023h,056h,0ebh,07eh,0ddh,0cbh,009h,0ceh,0cdh,02eh,045h,0ddh,0cbh,009h	; 8650  .^#V.~......E...
	defb 08eh,0ddh,0cbh,009h,0beh,0ddh,07eh,013h,0ddh,077h,019h,023h,0ddh,075h,017h,0ddh	; 8660  ......~..w.#.u..
	defb 074h,018h,0ddh,0cbh,00eh,0c6h,0c9h,0ddh,0cbh,009h,056h,0c2h,08ch,046h,0ddh,0cbh	; 8670  t.........V..F..
	defb 009h,05eh,0c2h,0a1h,046h,0ddh,0cbh,009h,066h,0c2h,0b6h,046h,0ddh,07eh,029h,0feh	; 8680  .^..F...f..F.~).
	defb 000h,0cah,099h,046h,0feh,001h,0cah,09dh,046h,021h,0fch,055h,0c9h,021h,0e3h,056h	; 8690  ...F....F!.U.!.V
	defb 0c9h,0ddh,07eh,029h,0feh,000h,0cah,0aeh,046h,0feh,001h,0cah,0b2h,046h,021h,0d1h	; 86a0  ..~)....F....F!.
	defb 057h,0c9h,021h,0eah,057h,0c9h,0ddh,07eh,029h,0feh,000h,0cah,0c3h,046h,0feh,001h	; 86b0  W.!.W..~)....F..
	defb 0cah,0c7h,046h,021h,003h,058h,0c9h,021h,003h,058h,0c9h,023h,0ddh,075h,002h,0ddh	; 86c0  ..F!.X.!.X.#.u..
	defb 074h,003h,0c9h,0cdh,0b7h,047h,0ddh,0cbh,00eh,0a6h,0ddh,0cbh,03ch,066h,0cah,0e5h	; 86d0  t....G......<f..
	defb 046h,0ddh,0cbh,03ch,0f6h,0ddh,0cbh,03ch,0aeh,0ddh,07eh,00fh,0e6h,0d7h,0ddh,077h	; 86e0  F..<...<..~....w
	defb 00fh,0afh,0ddh,077h,01dh,0ddh,077h,01eh,0ddh,077h,031h,0ddh,077h,033h,0ddh,0cbh	; 86f0  ...w..w..w1.w3..
	defb 030h,0b6h,0ddh,0cbh,030h,0beh,0ddh,0cbh,00dh,0beh,0ddh,0cbh,030h,0aeh,0ddh,0cbh	; 8700  0...0.......0...
	defb 030h,09eh,0ddh,077h,01fh,0ddh,077h,020h,0ddh,0cbh,00fh,0d6h,0ddh,07eh,012h,0ddh	; 8710  0..w..w .....~..
	defb 0cbh,00eh,07eh,028h,007h,0ddh,05eh,015h,093h,0fch,062h,047h,0ddh,077h,00ch,0ddh	; 8720  ..~(..^...bG.w..
	defb 0cbh,030h,0ceh,03ah,099h,0d2h,0feh,008h,030h,005h,0ddh,0cbh,00dh,056h,0c0h,0ddh	; 8730  .0.:....0....V..
	defb 0cbh,030h,046h,028h,00dh,0ddh,0cbh,030h,096h,0ddh,0cbh,030h,08eh,0ddh,0cbh,00fh	; 8740  .0F(...0...0....
	defb 096h,0c9h,0ddh,0cbh,00fh,04eh,0c8h,0ddh,07eh,025h,0ddh,077h,00ch,0ddh,0cbh,00fh	; 8750  .....N..~%.w....
	defb 096h,0c9h,0afh,0c9h,0ddh,0cbh,00eh,046h,0c2h,08fh,047h,0ddh,0cbh,03ch,066h,0c4h	; 8760  .......F..G..<f.
	defb 035h,049h,0ddh,0cbh,00eh,056h,0c4h,0d2h,047h,0ddh,0cbh,00fh,046h,0c4h,020h,048h	; 8770  5I...V..G...F. H
	defb 0ddh,0cbh,00fh,076h,0c4h,0e2h,049h,0ddh,0cbh,00dh,076h,0c4h,0f1h,04ah,0c9h,0ddh	; 8780  ...v..I...v..J..
	defb 035h,019h,0c0h,0ddh,06eh,017h,0ddh,066h,018h,07eh,0feh,0ffh,028h,008h,0ddh,0cbh	; 8790  5...n..f.~..(...
	defb 009h,0feh,0cdh,056h,046h,0c9h,0ddh,0cbh,00eh,086h,0afh,0ddh,077h,00ch,0ddh,07eh	; 87a0  ...VF.......w..~
	defb 00dh,0e6h,0f0h,0ddh,077h,00dh,0c9h,0ddh,05eh,010h,0ddh,056h,011h,0ddh,0cbh,00eh	; 87b0  ....w...^..V....
	defb 04eh,028h,008h,0ddh,07eh,026h,083h,05fh,030h,001h,014h,0ddh,073h,00ah,0ddh,072h	; 87c0  N(..~&._0...s..r
	defb 00bh,0c9h,0ddh,034h,01eh,0ddh,07eh,01eh,0ddh,046h,00eh,0cbh,060h,020h,012h,0cbh	; 87d0  ...4..~..F..` ..
	defb 058h,028h,00eh,0ddh,0beh,01ah,0c0h,0ddh,036h,01eh,000h,0ddh,0cbh,00eh,0e6h,018h	; 87e0  X(......6.......
	defb 004h,0ddh,0beh,01bh,0c0h,0ddh,05eh,00ah,0ddh,056h,00bh,0ddh,046h,01ch,0ddh,07eh	; 87f0  ......^..V..F..~
	defb 01dh,02fh,0ddh,077h,01dh,0a7h,07bh,020h,007h,080h,05fh,030h,008h,014h,018h,005h	; 8800  ./.w..{ .._0....
	defb 090h,05fh,030h,001h,015h,0ddh,073h,00ah,0ddh,072h,00bh,0ddh,036h,01eh,000h,0c9h	; 8810  ._0...s..r..6...
	defb 03ah,099h,0d2h,0feh,008h,030h,005h,0ddh,0cbh,00dh,056h,0c0h,0cdh,033h,048h,0ddh	; 8820  :....0....V..3H.
	defb 073h,00ch,0c9h,0ddh,05eh,00ch,0ddh,034h,01fh,0ddh,046h,01fh,0ddh,07eh,024h,0ddh	; 8830  s...^..4..F..~$.
	defb 0beh,004h,0d4h,030h,049h,0ddh,0cbh,00fh,06eh,0c2h,016h,049h,0ddh,0cbh,00fh,05eh	; 8840  ...0I...n..I...^
	defb 020h,078h,0ddh,0cbh,00fh,056h,020h,052h,0ddh,0cbh,030h,04eh,020h,039h,0ddh,0cbh	; 8850   x...V R..0N 9..
	defb 030h,056h,020h,01dh,0ddh,07eh,035h,057h,07bh,092h,0dah,073h,048h,0ddh,0beh,034h	; 8860  0V ..~5W{..sH..4
	defb 0d2h,076h,048h,0ddh,07eh,034h,05fh,078h,0ddh,0beh,025h,0c0h,0ddh,0cbh,030h,0d6h	; 8870  .vH.~4_x..%...0.
	defb 0c9h,0ddh,07eh,012h,0ddh,096h,036h,04fh,07bh,03ch,05fh,0b9h,0d8h,0ddh,0cbh,00fh	; 8880  ..~...6O{<_.....
	defb 0d6h,0ddh,036h,01fh,000h,059h,0c9h,07bh,03ch,05fh,0ddh,0beh,012h,0d8h,0ddh,0cbh	; 8890  ..6..Y.{<_......
	defb 00fh,0d6h,0ddh,05eh,012h,0ddh,036h,01fh,000h,0c9h,07bh,03dh,0fah,0b8h,048h,0ddh	; 88a0  ...^..6...{=..H.
	defb 0beh,034h,0dah,0b8h,048h,05fh,018h,004h,0ddh,07eh,034h,05fh,078h,0ddh,0beh,021h	; 88b0  .4..H_...~4_x..!
	defb 0d8h,0ddh,036h,01fh,000h,0ddh,0cbh,00fh,0deh,0c9h,0ddh,0cbh,00fh,066h,0c2h,0f9h	; 88c0  ..6..........f..
	defb 048h,078h,0ddh,0beh,022h,0c0h,07bh,03dh,0fah,0f4h,048h,0ddh,0beh,034h,038h,014h	; 88d0  Hx..".{=..H..48.
	defb 05fh,0ddh,034h,020h,0ddh,07eh,020h,0ddh,0beh,023h,0ddh,036h,01fh,000h,0c0h,0ddh	; 88e0  _.4 .~ ..#.6....
	defb 0cbh,00fh,0eeh,0c9h,0ddh,07eh,034h,05fh,0c9h,0ddh,07eh,022h,057h,07bh,092h,0dah	; 88f0  .....~4_..~"W{..
	defb 008h,049h,0ddh,0beh,034h,0d2h,00bh,049h,0ddh,07eh,034h,05fh,078h,0ddh,0beh,023h	; 8900  .I..4..I.~4_x..#
	defb 0c0h,0ddh,0cbh,00fh,0eeh,0c9h,0ddh,07eh,024h,0ddh,0beh,004h,030h,001h,0c9h,07bh	; 8910  .......~$...0..{
	defb 03dh,0fah,02bh,049h,0ddh,0beh,034h,038h,002h,018h,003h,0ddh,07eh,034h,05fh,0c9h	; 8920  =.+I..48....~4_.
	defb 0ddh,0cbh,00fh,0eeh,0c9h,0ddh,0cbh,03ch,076h,0c8h,0ddh,0cbh,03ch,07eh,0c2h,089h	; 8930  .......<v...<~..
	defb 049h,0ddh,0cbh,03ch,06eh,0c2h,061h,049h,0ddh,06eh,010h,0ddh,066h,011h,0ddh,046h	; 8940  I..<n.aI.n..f..F
	defb 03ah,016h,000h,0ddh,05eh,039h,019h,0d2h,05ch,049h,0edh,052h,010h,0f3h,0c3h,0a6h	; 8950  :...^9..\I.R....
	defb 049h,0ddh,07eh,00ah,0ddh,056h,00bh,0ddh,09eh,039h,05fh,0d2h,078h,049h,07ah,0b7h	; 8960  I.~..V...9_.xIz.
	defb 020h,005h,011h,001h,000h,018h,001h,015h,0ddh,073h,00ah,0ddh,072h,00bh,0ddh,035h	; 8970   ........s..r..5
	defb 03ah,0ddh,07eh,03ah,0b7h,0c0h,0c3h,0cbh,049h,0ddh,0cbh,03ch,06eh,0c2h,0b1h,049h	; 8980  :.~:....I..<n..I
	defb 0ddh,06eh,010h,0ddh,066h,011h,0ddh,046h,03ah,016h,000h,0ddh,05eh,039h,0edh,052h	; 8990  .n..f..F:...^9.R
	defb 0d2h,0a4h,049h,019h,010h,0f3h,0ddh,075h,00ah,0ddh,074h,00bh,0ddh,0cbh,03ch,0eeh	; 89a0  ..I....u..t...<.
	defb 0c9h,0ddh,06eh,00ah,0ddh,066h,00bh,016h,000h,0ddh,05eh,039h,019h,0ddh,075h,00ah	; 89b0  ..n..f....^9..u.
	defb 0ddh,074h,00bh,0ddh,035h,03ah,0ddh,07eh,03ah,0b7h,0c0h,0ddh,0cbh,03ch,0b6h,0ddh	; 89c0  .t..5:.~:....<..
	defb 05eh,010h,0ddh,056h,011h,0ddh,073h,00ah,0ddh,072h,00bh,0ddh,07eh,03bh,0ddh,077h	; 89d0  ^..V..s..r..~..w
	defb 03ah,0c9h,03ah,099h,0d2h,0feh,008h,030h,005h,0ddh,0cbh,00dh,056h,0c0h,0cdh,0f5h	; 89e0  :.:....0....V...
	defb 049h,0ddh,073h,00ch,0c9h,0ddh,05eh,00ch,0ddh,034h,01fh,0ddh,046h,01fh,0ddh,0cbh	; 89f0  I.s...^..4..F...
	defb 00fh,05eh,020h,00ah,0ddh,0cbh,00fh,056h,0c2h,0aah,048h,0c3h,097h,048h,0ddh,0cbh	; 8a00  .^ ....V..H..H..
	defb 030h,05eh,0c0h,0ddh,0cbh,00fh,06eh,0c2h,08fh,04ah,0ddh,07eh,023h,057h,0ddh,0cbh	; 8a10  0^....n..J.~#W..
	defb 030h,06eh,0ddh,07eh,037h,020h,01ah,0ddh,0cbh,030h,0eeh,07bh,0ddh,096h,038h,038h	; 8a20  0n.~7 ...0.{..88
	defb 005h,0ddh,0beh,034h,030h,003h,0ddh,07eh,034h,0ddh,077h,020h,07bh,007h,007h,007h	; 8a30  ...40..~4.w {...
	defb 007h,092h,0dah,07fh,04ah,0ddh,077h,037h,00fh,00fh,00fh,00fh,0e6h,00fh,0ddh,0beh	; 8a40  ....J.w7........
	defb 034h,0dah,07fh,04ah,0ddh,07eh,037h,0cbh,05fh,028h,002h,0c6h,010h,00fh,00fh,00fh	; 8a50  4..J.~7._(......
	defb 00fh,0e6h,00fh,05fh,0ddh,0beh,034h,020h,004h,0ddh,0cbh,030h,0e6h,078h,0ddh,0beh	; 8a60  ..._..4 ...0.x..
	defb 022h,0c0h,0ddh,0cbh,00fh,0eeh,0ddh,0cbh,030h,0aeh,0ddh,036h,01fh,000h,0c9h,0ddh	; 8a70  ".......0..6....
	defb 07eh,034h,007h,007h,007h,007h,0ddh,077h,037h,0ddh,07eh,034h,05fh,018h,0dah,0ddh	; 8a80  ~4.....w7.~4_...
	defb 07eh,024h,057h,0ddh,0cbh,030h,06eh,0ddh,07eh,037h,020h,014h,0ddh,0cbh,030h,0eeh	; 8a90  ~$W..0n.~7 ...0.
	defb 07bh,0ddh,0cbh,030h,066h,028h,005h,0ddh,0beh,020h,030h,03fh,007h,007h,007h,007h	; 8aa0  {..0f(... 0?....
	defb 082h,0ddh,077h,037h,0dah,0e3h,04ah,0cbh,05fh,028h,004h,0c6h,010h,038h,024h,00fh	; 8ab0  ..w7..J._(...8$.
	defb 00fh,00fh,00fh,0e6h,00fh,05fh,0ddh,0cbh,030h,066h,028h,005h,0ddh,0beh,020h,030h	; 8ac0  ....._..0f(... 0
	defb 005h,078h,0ddh,0beh,022h,0c0h,0ddh,0cbh,00fh,0aeh,0ddh,0cbh,030h,0aeh,0ddh,036h	; 8ad0  .x..".......0..6
	defb 01fh,000h,0c9h,0ddh,036h,037h,0f0h,03eh,00fh,018h,0dah,0ddh,0cbh,030h,0deh,018h	; 8ae0  ....67.>.....0..
	defb 0e5h,0ddh,0cbh,030h,07eh,0c0h,0ddh,0cbh,00dh,07eh,020h,00ch,0ddh,036h,033h,010h	; 8af0  ...0~....~ ..63.
	defb 0ddh,0cbh,030h,0b6h,0ddh,0cbh,00dh,0feh,0ddh,07eh,00dh,0e6h,030h,028h,050h,0feh	; 8b00  ..0......~..0(P.
	defb 010h,028h,058h,0feh,020h,028h,04fh,0ddh,05eh,032h,0ddh,07eh,033h,083h,030h,004h	; 8b10  .(X. (O.^2.~3.0.
	defb 0ddh,0cbh,030h,0f6h,0ddh,077h,033h,0e6h,0f0h,00fh,00fh,00fh,00fh,0ddh,0cbh,030h	; 8b20  ..0..w3........0
	defb 076h,028h,010h,0ddh,0cbh,031h,066h,028h,008h,0ddh,0cbh,030h,0b6h,0e6h,00fh,018h	; 8b30  v(...1f(...0....
	defb 002h,0c6h,010h,0ddh,077h,031h,0feh,020h,0d8h,0e6h,01fh,0ddh,077h,031h,0c9h,0ddh	; 8b40  ....w1. ....w1..
	defb 07eh,031h,0feh,008h,011h,094h,04bh,020h,01ch,0afh,0ddh,077h,031h,018h,016h,0ddh	; 8b50  ~1....K ...w1...
	defb 07eh,031h,0feh,00eh,018h,0eeh,011h,0b3h,04bh,018h,003h,011h,094h,04bh,0ddh,07eh	; 8b60  ~1......K....K.~
	defb 031h,0feh,008h,028h,01ah,083h,05fh,030h,001h,014h,01ah,087h,083h,05fh,030h,001h	; 8b70  1..(.._0....._0.
	defb 014h,01ah,0ddh,077h,027h,013h,01ah,0ddh,077h,028h,0ddh,036h,030h,000h,0c9h,0ddh	; 8b80  ...w'...w(.60...
	defb 0cbh,030h,0feh,0c9h,000h,000h,000h,000h,000h,000h,001h,001h,001h,001h,001h,001h	; 8b90  .0..............
	defb 001h,002h,002h,002h,002h,002h,002h,003h,003h,003h,003h,003h,003h,003h,003h,004h	; 8ba0  ................
	defb 004h,004h,004h,000h,001h,001h,002h,002h,003h,003h,004h,004h,005h,005h,006h,006h	; 8bb0  ................
	defb 007h,007h,008h,008h,009h,009h,00ah,00ah,00bh,00bh,00ch,00ch,00dh,00dh,00eh,00eh	; 8bc0  ................
	defb 00fh,00fh,001h,003h,004h,006h,007h,009h,00ah,00ch,00dh,00fh,010h,012h,013h,015h	; 8bd0  ................
	defb 016h,018h,019h,01bh,01ch,01eh,01fh,001h,002h,004h,005h,007h,008h,00ah,00bh,00dh	; 8be0  ................
	defb 00eh,002h,004h,006h,008h,00ah,00ch,00eh,010h,012h,014h,016h,018h,01ah,01ch,000h	; 8bf0  ................
	defb 002h,004h,006h,008h,00ah,00ch,00eh,010h,012h,014h,016h,018h,01ah,01ch,01eh,000h	; 8c00  ................
	defb 002h,005h,007h,00ah,00ch,00fh,011h,014h,016h,019h,01bh,01eh,000h,002h,005h,007h	; 8c10  ................
	defb 00ah,00ch,00fh,011h,014h,016h,019h,01bh,01eh,000h,002h,005h,007h,00ah,00ch,003h	; 8c20  ................
	defb 006h,009h,00ch,00fh,012h,015h,018h,01bh,01eh,001h,004h,007h,00ah,00dh,010h,013h	; 8c30  ................
	defb 016h,019h,01ch,01fh,002h,005h,008h,00bh,00eh,011h,014h,017h,01ah,01dh,011h,094h	; 8c40  ................
	defb 0d2h,01ah,047h,013h,01ah,04fh,021h,096h,0d2h,034h,07eh,0b8h,0c0h,036h,000h,023h	; 8c50  ..G..O!..4~..6.#
	defb 034h,07eh,0b9h,0c0h,021h,080h,0d2h,0cbh,086h,0afh,021h,096h,0d2h,077h,023h,077h	; 8c60  4~..!.....!..w#w
	defb 03ah,040h,0d0h,05fh,03ah,080h,0d0h,0bbh,020h,00eh,0ddh,021h,080h,0d0h,0cdh,0d2h	; 8c70  :@._:... ..!....
	defb 04ch,0ddh,021h,0c0h,0d0h,0cdh,0d2h,04ch,011h,040h,000h,0ddh,021h,000h,0d0h,0cdh	; 8c80  L.!....L.@..!...
	defb 0d2h,04ch,0ddh,019h,0cdh,0d2h,04ch,0ddh,021h,000h,0d1h,0cdh,0d2h,04ch,0ddh,019h	; 8c90  .L....L.!....L..
	defb 0cdh,0d2h,04ch,0ddh,019h,0cdh,0d2h,04ch,0ddh,019h,0cdh,0d2h,04ch,0c9h,03ah,040h	; 8ca0  ..L....L....L.:@
	defb 0d0h,047h,03ah,080h,0d0h,0b8h,028h,006h,03ah,099h,0d2h,0e6h,0f3h,0c8h,0ddh,0cbh	; 8cb0  .G:...(.:.......
	defb 00dh,056h,020h,00bh,03ah,097h,0d2h,047h,07bh,090h,01eh,000h,0f8h,05fh,0c9h,01eh	; 8cc0  .V .:..G{...._..
	defb 000h,0c9h,0afh,0ddh,077h,000h,0ddh,077h,001h,0ddh,077h,005h,0ddh,077h,006h,0ddh	; 8cd0  ....w..w..w..w..
	defb 077h,00ah,0ddh,077h,00bh,0ddh,077h,00ch,0ddh,077h,00dh,0ddh,077h,00eh,0ddh,077h	; 8ce0  w..w..w..w..w..w
	defb 00fh,03ah,099h,0d2h,0feh,008h,0d0h,0feh,001h,021h,09ch,0d2h,020h,00ah,0cbh,08eh	; 8cf0  .:.......!.. ...
	defb 0cbh,05eh,0c8h,0cbh,09eh,0cbh,0d6h,0c9h,0cbh,09eh,0c9h,0feh,0e0h,0dah,0dah,04fh	; 8d00  .^.............O
	defb 0e6h,01fh,0e5h,021h,020h,04dh,087h,05fh,016h,000h,019h,05eh,023h,056h,0ebh,0e9h	; 8d10  ...! M._...^#V..
	defb 05eh,04dh,074h,04dh,05eh,04dh,074h,04dh,091h,04dh,0bbh,04dh,0cfh,04dh,0dfh,04dh	; 8d20  ^MtM^MtM.M.M.M.M
	defb 0f1h,04dh,002h,04eh,009h,04eh,028h,04eh,07bh,04eh,085h,04eh,0a8h,04eh,0b3h,04eh	; 8d30  .M.N.N(N{N.N.N.N
	defb 0b9h,04eh,0c3h,04eh,0deh,04eh,0edh,04eh,0f3h,04eh,0f5h,04eh,0f7h,04eh,0f9h,04eh	; 8d40  .N.N.N.N.N.N.N.N
	defb 0fbh,04eh,05fh,04fh,06ah,04fh,072h,04fh,08ch,04fh,0a1h,04fh,0a4h,04fh,0e1h,0ddh	; 8d50  .N_OjOrO.O.O.O..
	defb 0cbh,00eh,0beh,07eh,0e6h,003h,0ddh,077h,00dh,047h,023h,07eh,0ddh,077h,013h,078h	; 8d60  ...~...w.G#~.w.x
	defb 0b7h,0c0h,02bh,0c9h,0e1h,03ah,099h,0d2h,0feh,001h,03ah,09ch,0d2h,020h,009h,0cbh	; 8d70  ..+..:....:.. ..
	defb 0c7h,0cbh,08fh,032h,09ch,0d2h,018h,0d7h,0cbh,0d7h,0cbh,09fh,032h,09ch,0d2h,018h	; 8d80  ...2........2...
	defb 0ceh,0e1h,023h,07eh,0e6h,01fh,047h,03ah,099h,0d2h,0feh,001h,078h,020h,00eh,032h	; 8d90  ..#~..G:....x .2
	defb 09ah,0d2h,03ah,09ch,0d2h,0cbh,0c7h,0cbh,08fh,032h,09ch,0d2h,0c9h,032h,09bh,0d2h	; 8da0  ..:......2...2..
	defb 03ah,09ch,0d2h,0cbh,0d7h,0cbh,09fh,032h,09ch,0d2h,0c9h,0e1h,023h,0ddh,0cbh,00dh	; 8db0  :......2....#...
	defb 09eh,07eh,032h,09dh,0d2h,011h,09ch,0d2h,01ah,0cbh,0efh,012h,0c3h,0d0h,04dh,0e1h	; 8dc0  .~2...........M.
	defb 023h,07eh,032h,09fh,0d2h,011h,09ch,0d2h,01ah,0cbh,0f7h,012h,0c3h,0e0h,04dh,0e1h	; 8dd0  #~2...........M.
	defb 023h,07eh,032h,09eh,0d2h,011h,09ch,0d2h,01ah,0cbh,0ffh,012h,0ddh,0cbh,00dh,0d6h	; 8de0  #~2.............
	defb 0c9h,0e1h,011h,09ch,0d2h,01ah,0e6h,01fh,012h,0ddh,07eh,00dh,0e6h,0f3h,0ddh,077h	; 8df0  ..........~....w
	defb 00dh,0c9h,0e1h,023h,07eh,0ddh,077h,014h,0c9h,0e1h,023h,07eh,0e6h,0f0h,028h,00dh	; 8e00  ...#~.w...#~..(.
	defb 00fh,00fh,00fh,00fh,0ddh,077h,036h,0ddh,0cbh,030h,0c6h,018h,004h,0ddh,0cbh,030h	; 8e10  .....w6..0.....0
	defb 086h,07eh,0e6h,00fh,0ddh,077h,015h,0c9h,0e1h,023h,0ddh,07eh,00fh,0e6h,080h,0ddh	; 8e20  .~...w...#.~....
	defb 077h,00fh,07eh,0e6h,0f0h,00fh,00fh,00fh,00fh,0feh,008h,0d2h,042h,04eh,0ddh,0cbh	; 8e30  w.~.........BN..
	defb 00fh,0d6h,0cbh,09fh,03ch,0ddh,0cbh,00fh,056h,0c2h,050h,04eh,0ddh,0cbh,00fh,0ceh	; 8e40  ....<...V.PN....
	defb 0ddh,077h,021h,07eh,0e6h,00fh,0feh,008h,0dah,05fh,04eh,0ddh,0cbh,00fh,0e6h,0cbh	; 8e50  .w!~....._N.....
	defb 09fh,03ch,0ddh,077h,022h,023h,07eh,0e6h,0f0h,00fh,00fh,00fh,00fh,0ddh,077h,023h	; 8e60  .<.w"#~.......w#
	defb 07eh,0e6h,00fh,0ddh,077h,024h,0ddh,0cbh,00fh,0c6h,0c9h,0e1h,0ddh,07eh,00fh,0e6h	; 8e70  ~...w$.......~..
	defb 080h,0ddh,077h,00fh,0c9h,0e1h,023h,07eh,0e6h,0f0h,00fh,00fh,00fh,00fh,0cah,09fh	; 8e80  ..w...#~........
	defb 04eh,0ddh,077h,035h,07eh,0e6h,00fh,0ddh,077h,025h,0ddh,0cbh,030h,0c6h,0c9h,0ddh	; 8e90  N.w5~...w%..0...
	defb 0cbh,030h,086h,07eh,0ddh,077h,025h,0c9h,0e1h,023h,07eh,0ddh,077h,026h,0ddh,0cbh	; 8ea0  .0.~.w%..#~.w&..
	defb 00eh,0ceh,0c9h,0e1h,0ddh,0cbh,00eh,08eh,0c9h,0e1h,0ddh,07eh,00eh,0e6h,0e2h,0ddh	; 8eb0  ...........~....
	defb 077h,00eh,0c9h,0e1h,023h,0ddh,07eh,00eh,0f6h,014h,0ddh,077h,00eh,07eh,0e6h,00fh	; 8ec0  w...#.~....w.~..
	defb 0ddh,077h,01ch,07eh,0e6h,0f0h,00fh,00fh,00fh,00fh,0ddh,077h,01bh,0c9h,0e1h,023h	; 8ed0  .w.~.......w...#
	defb 07eh,0ddh,077h,01ah,0ddh,07eh,00eh,0f6h,00ch,0ddh,077h,00eh,0c9h,0e1h,0ddh,0cbh	; 8ee0  ~.w..~....w.....
	defb 00eh,09eh,0c9h,0e1h,0c9h,0e1h,0c9h,0e1h,0c9h,0e1h,0c9h,0e1h,023h,07eh,0cbh,07fh	; 8ef0  ............#~..
	defb 020h,023h,0ddh,0cbh,00fh,0feh,0ddh,0cbh,00dh,0beh,0ddh,0cbh,00dh,0b6h,0ddh,0cbh	; 8f00   #..............
	defb 03ch,09eh,011h,01ch,058h,087h,083h,05fh,030h,001h,014h,01ah,0ddh,077h,027h,013h	; 8f10  <...X.._0....w'.
	defb 01ah,0ddh,077h,028h,0c9h,0ddh,0cbh,00fh,0feh,0ddh,0cbh,00dh,0f6h,0ddh,0cbh,00dh	; 8f20  ..w(............
	defb 0feh,0ddh,0cbh,03ch,09eh,07eh,0e6h,07fh,0cdh,012h,04fh,023h,07eh,0cbh,07fh,020h	; 8f30  ...<.~....O#~..
	defb 006h,0ddh,0cbh,00dh,0a6h,018h,004h,0ddh,0cbh,00dh,0e6h,0cbh,077h,020h,006h,0ddh	; 8f40  ............w ..
	defb 0cbh,00dh,0aeh,018h,004h,0ddh,0cbh,00dh,0eeh,0e6h,03fh,0ddh,077h,032h,0c9h,0e1h	; 8f50  ..........?.w2..
	defb 0cdh,07eh,04fh,0ddh,073h,007h,0ddh,072h,008h,0c9h,0e1h,0ddh,06eh,007h,0ddh,066h	; 8f60  .~O.s..r....n..f
	defb 008h,0c9h,0e1h,023h,0ddh,07eh,005h,03ch,0beh,028h,00ah,0ddh,077h,005h,023h,05eh	; 8f70  ...#.~.<.(..w.#^
	defb 023h,056h,0ebh,02bh,0c9h,023h,023h,0ddh,036h,005h,000h,0c9h,0e1h,023h,0ddh,07eh	; 8f80  #V.+.##.6....#.~
	defb 006h,03ch,0beh,028h,005h,0ddh,077h,006h,018h,0e4h,023h,023h,0ddh,036h,006h,000h	; 8f90  .<.(..w...##.6..
	defb 0c9h,0e1h,018h,0dah,0e1h,023h,0ddh,046h,009h,07eh,0ddh,077h,009h,0feh,001h,078h	; 8fa0  .....#.F.~.w...x
	defb 0cah,0cah,04fh,0feh,001h,0c0h,0ddh,07eh,00eh,0ddh,077h,02ah,0ddh,07eh,00fh,0ddh	; 8fb0  ..O....~..w*.~..
	defb 077h,02bh,0afh,0ddh,077h,00eh,0ddh,077h,00fh,0c9h,0feh,001h,0c8h,0ddh,07eh,02ah	; 8fc0  w+..w..w......~*
	defb 0ddh,077h,00eh,0ddh,07eh,02bh,0ddh,077h,00fh,0c9h,0e6h,00fh,0e5h,021h,0eah,04fh	; 8fd0  .w..~+.w.....!.O
	defb 087h,05fh,016h,000h,019h,05eh,023h,056h,0ebh,0e9h,00ah,050h,00ah,050h,00ah,050h	; 8fe0  ._...^#V...P.P.P
	defb 00ah,050h,00ah,050h,00ah,050h,015h,050h,030h,050h,047h,050h,051h,050h,053h,050h	; 8ff0  .P.P.P.P0PGPQPSP
	defb 055h,050h,05ch,050h,062h,050h,045h,051h,045h,051h,0e1h,07eh,0e6h,00fh,0ddh,077h	; 9000  UP\PbPEQEQ.~...w
	defb 016h,0ddh,077h,029h,0c9h,0e1h,0ddh,07eh,03ch,0f6h,050h,0ddh,077h,03ch,0ddh,0cbh	; 9010  ..w)...~<.P.w<..
	defb 03ch,0beh,023h,07eh,0ddh,077h,039h,023h,07eh,0ddh,077h,03ah,0ddh,077h,03bh,0c9h	; 9020  <.#~.w9#~.w:.w..
	defb 0e1h,0ddh,07eh,03ch,0f6h,0d0h,0ddh,077h,03ch,023h,07eh,0ddh,077h,039h,023h,07eh	; 9030  ..~<...w<#~.w9#~
	defb 0ddh,077h,03ah,0ddh,077h,03bh,0c9h,0e1h,0ddh,07eh,03ch,0e6h,00fh,0ddh,077h,03ch	; 9040  .w:.w....~<...w<
	defb 0c9h,0e1h,0c9h,0e1h,0c9h,0e1h,023h,07eh,0ddh,077h,034h,0c9h,0e1h,0afh,0ddh,077h	; 9050  ......#~.w4....w
	defb 034h,0c9h,0e1h,023h,0ddh,07eh,00fh,0e6h,080h,0ddh,077h,00fh,07eh,0e6h,0f0h,00fh	; 9060  4..#.~....w.~...
	defb 00fh,00fh,00fh,0feh,008h,0d2h,07ch,050h,0ddh,0cbh,00fh,0d6h,0cbh,09fh,03ch,0ddh	; 9070  ......|P......<.
	defb 0cbh,00fh,056h,0c2h,08ah,050h,0ddh,0cbh,00fh,0ceh,0ddh,077h,021h,07eh,0e6h,00fh	; 9080  ..V..P.....w!~..
	defb 0ddh,077h,022h,023h,07eh,0e6h,0f0h,00fh,00fh,00fh,00fh,0ddh,077h,023h,07eh,0e6h	; 9090  .w"#~.......w#~.
	defb 00fh,0ddh,077h,024h,047h,0ddh,07eh,023h,090h,0ddh,077h,038h,01eh,000h,016h,000h	; 90a0  ..w$G.~#..w8....
	defb 0ddh,046h,022h,0ddh,07eh,023h,090h,038h,009h,014h,0ddh,077h,023h,0b7h,028h,01fh	; 90b0  .F".~#.8...w#.(.
	defb 018h,0f4h,078h,0ddh,046h,023h,090h,007h,007h,007h,007h,0e6h,0f0h,0ddh,077h,023h	; 90c0  ..x.F#........w#
	defb 0ddh,046h,022h,090h,038h,009h,01ch,0ddh,077h,023h,0b7h,028h,002h,018h,0f4h,07bh	; 90d0  .F".8...w#.(...{
	defb 0b7h,028h,003h,02fh,0e6h,00fh,0ddh,077h,023h,07ah,007h,007h,007h,007h,0e6h,0f0h	; 90e0  .(./...w#z......
	defb 0ddh,0b6h,023h,0ddh,077h,023h,01eh,000h,016h,000h,0ddh,046h,022h,0ddh,07eh,024h	; 90f0  ..#.w#.....F".~$
	defb 090h,038h,009h,014h,0ddh,077h,024h,0b7h,028h,01fh,018h,0f4h,078h,0ddh,046h,024h	; 9100  .8...w$.(...x.F$
	defb 090h,007h,007h,007h,007h,0e6h,0f0h,0ddh,077h,024h,0ddh,046h,022h,090h,038h,009h	; 9110  ........w$.F".8.
	defb 01ch,0ddh,077h,024h,0b7h,028h,002h,018h,0f4h,07bh,0b7h,028h,003h,02fh,0e6h,00fh	; 9120  ..w$.(...{.(./..
	defb 0ddh,077h,024h,07ah,007h,007h,007h,007h,0e6h,0f0h,0ddh,0b6h,024h,0ddh,077h,024h	; 9130  .w$z........$.w$
	defb 0ddh,0cbh,00fh,0f6h,0c9h,0e1h,0c9h,0cdh,024h,052h,0c9h,0cdh,058h,051h,0cdh,08dh	; 9140  ........$R..XQ..
	defb 051h,0cdh,0b6h,051h,0cdh,0e4h,051h,0c9h,006h,000h,00eh,008h,021h,00ah,0d0h,0cdh	; 9150  Q..Q..Q.....!...
	defb 06fh,051h,021h,04ah,0d0h,0cdh,06fh,051h,021h,08ah,0d0h,0cdh,06fh,051h,0c9h,05eh	; 9160  oQ!J..oQ!...oQ.^
	defb 078h,0cdh,093h,000h,023h,004h,05eh,078h,0cdh,093h,000h,023h,05eh,079h,004h,00ch	; 9170  x...#.^x...#^y..
	defb 023h,0cbh,05eh,0c0h,0cdh,093h,000h,0cbh,056h,0c8h,0cbh,0deh,0c9h,021h,09ch,0d2h	; 9180  #.^.....V....!..
	defb 0cbh,046h,028h,00eh,0cbh,086h,0cbh,0ceh,03ah,09ah,0d2h,05fh,03eh,006h,0cdh,093h	; 9190  .F(.....:.._>...
	defb 000h,0c9h,0cbh,04eh,0c0h,0cbh,056h,0c8h,0cbh,096h,0cbh,0deh,03ah,09bh,0d2h,05fh	; 91a0  ...N..V.....:.._
	defb 03eh,006h,0cdh,093h,000h,0c9h,021h,09ch,0d2h,0cbh,07eh,0c8h,0cbh,0beh,03ah,09eh	; 91b0  >.....!...~...:.
	defb 0d2h,05fh,03eh,00bh,0cdh,093h,000h,0cbh,076h,0c8h,0cbh,0b6h,03ah,09fh,0d2h,05fh	; 91c0  ._>.....v...:.._
	defb 03eh,00ch,0cdh,093h,000h,0cbh,06eh,0c8h,0cbh,0aeh,03ah,09dh,0d2h,05fh,03eh,00dh	; 91d0  >.....n...:.._>.
	defb 0cdh,093h,000h,0c9h,021h,00dh,0d0h,07eh,021h,018h,052h,0cdh,011h,052h,046h,021h	; 91e0  ....!..~!.R..RF!
	defb 04dh,0d0h,07eh,021h,01ch,052h,0cdh,011h,052h,04eh,021h,08dh,0d0h,07eh,021h,020h	; 91f0  M.~!.R..RN!..~!
	defb 052h,0cdh,011h,052h,07eh,0b0h,0b1h,05fh,032h,098h,0d2h,03eh,007h,0cdh,093h,000h	; 9200  R..R~.._2..>....
	defb 0c9h,0e6h,003h,05fh,016h,000h,019h,0c9h,089h,081h,088h,080h,092h,082h,090h,080h	; 9210  ..._............
	defb 0a4h,084h,0a0h,080h,0cdh,031h,052h,0cdh,036h,053h,0cdh,088h,053h,0cdh,04dh,054h	; 9220  .....1R.6S..S.MT
	defb 0c9h,0ddh,021h,0a0h,0d2h,001h,0ach,0d2h,011h,0a2h,0d2h,021h,0cah,0d0h,01ah,0ddh	; 9230  ..!........!....
	defb 0cbh,000h,086h,0beh,028h,006h,0ddh,0cbh,000h,0c6h,07eh,012h,013h,023h,01ah,0ddh	; 9240  ....(.....~..#..
	defb 0cbh,000h,08eh,0beh,028h,006h,0ddh,0cbh,000h,0ceh,07eh,012h,013h,023h,0ddh,0cbh	; 9250  ....(.....~..#..
	defb 001h,096h,00ah,0beh,028h,006h,0ddh,0cbh,001h,0d6h,07eh,002h,003h,021h,00ah,0d1h	; 9260  ....(.....~..!..
	defb 01ah,0ddh,0cbh,000h,096h,0beh,028h,006h,0ddh,0cbh,000h,0d6h,07eh,012h,013h,023h	; 9270  ......(.....~..#
	defb 01ah,0ddh,0cbh,000h,09eh,0beh,028h,006h,0ddh,0cbh,000h,0deh,07eh,012h,013h,023h	; 9280  ......(.....~..#
	defb 0ddh,0cbh,001h,09eh,00ah,0beh,028h,006h,0ddh,0cbh,001h,0deh,07eh,002h,003h,021h	; 9290  ......(.....~..!
	defb 04ah,0d1h,01ah,0ddh,0cbh,000h,0a6h,0beh,028h,006h,0ddh,0cbh,000h,0e6h,07eh,012h	; 92a0  J.......(.....~.
	defb 013h,023h,01ah,0ddh,0cbh,000h,0aeh,0beh,028h,006h,0ddh,0cbh,000h,0eeh,07eh,012h	; 92b0  .#......(.....~.
	defb 013h,023h,0ddh,0cbh,001h,0a6h,00ah,0beh,028h,006h,0ddh,0cbh,001h,0e6h,07eh,002h	; 92c0  .#......(.....~.
	defb 003h,021h,08ah,0d1h,01ah,0ddh,0cbh,000h,0b6h,0beh,028h,006h,0ddh,0cbh,000h,0f6h	; 92d0  .!........(.....
	defb 07eh,012h,013h,023h,01ah,0ddh,0cbh,000h,0beh,0beh,028h,006h,0ddh,0cbh,000h,0feh	; 92e0  ~..#......(.....
	defb 07eh,012h,013h,023h,0ddh,0cbh,001h,0aeh,00ah,0beh,028h,006h,0ddh,0cbh,001h,0eeh	; 92f0  ~..#......(.....
	defb 07eh,002h,003h,021h,0cah,0d1h,01ah,0ddh,0cbh,001h,086h,0beh,028h,006h,0ddh,0cbh	; 9300  ~..!........(...
	defb 001h,0c6h,07eh,012h,013h,023h,01ah,0ddh,0cbh,001h,08eh,0beh,028h,006h,0ddh,0cbh	; 9310  ..~..#......(...
	defb 001h,0ceh,07eh,012h,013h,023h,0ddh,0cbh,001h,0b6h,00ah,0beh,028h,006h,0ddh,0cbh	; 9320  ..~..#......(...
	defb 001h,0f6h,07eh,002h,003h,0c9h,01eh,000h,021h,0cdh,0d0h,00eh,001h,07eh,0b7h,028h	; 9330  ..~.....!....~.(
	defb 001h,079h,0b3h,05fh,021h,00dh,0d1h,0cbh,021h,07eh,0b7h,028h,001h,079h,0b3h,05fh	; 9340  .y._!...!~.(.y._
	defb 021h,04dh,0d1h,0cbh,021h,07eh,0b7h,028h,001h,079h,0b3h,05fh,021h,08dh,0d1h,0cbh	; 9350  !M..!~.(.y._!...
	defb 021h,07eh,0b7h,028h,001h,079h,0b3h,05fh,021h,0cdh,0d1h,0cbh,021h,07eh,0b7h,028h	; 9360  !~.(.y._!...!~.(
	defb 001h,079h,0b3h,05fh,021h,0b1h,0d2h,07eh,0bbh,028h,007h,073h,021h,0a1h,0d2h,0cbh	; 9370  .y._!..~.(.s!...
	defb 0feh,0c9h,021h,0a1h,0d2h,0cbh,0beh,0c9h,0ddh,021h,0a0h,0d2h,021h,0a2h,0d2h,011h	; 9380  ..!......!..!...
	defb 0a0h,0b8h,0ddh,0cbh,000h,046h,028h,003h,0cdh,040h,054h,023h,013h,0ddh,0cbh,000h	; 9390  .....F(..@T#....
	defb 04eh,028h,003h,0cdh,040h,054h,023h,013h,0ddh,0cbh,000h,056h,028h,003h,0cdh,040h	; 93a0  N(..@T#....V(..@
	defb 054h,023h,013h,0ddh,0cbh,000h,05eh,028h,003h,0cdh,040h,054h,023h,013h,0ddh,0cbh	; 93b0  T#....^(..@T#...
	defb 000h,066h,028h,003h,0cdh,040h,054h,023h,013h,0ddh,0cbh,000h,06eh,028h,003h,0cdh	; 93c0  .f(..@T#....n(..
	defb 040h,054h,023h,013h,0ddh,0cbh,000h,076h,028h,003h,0cdh,040h,054h,023h,013h,0ddh	; 93d0  @T#....v(..@T#..
	defb 0cbh,000h,07eh,028h,003h,0cdh,040h,054h,023h,013h,0ddh,0cbh,001h,046h,028h,003h	; 93e0  ..~(..@T#....F(.
	defb 0cdh,040h,054h,023h,013h,0ddh,0cbh,001h,04eh,028h,003h,0cdh,040h,054h,023h,013h	; 93f0  .@T#....N(..@T#.
	defb 0ddh,0cbh,001h,056h,028h,003h,0cdh,040h,054h,023h,013h,0ddh,0cbh,001h,05eh,028h	; 9400  ...V(..@T#....^(
	defb 003h,0cdh,040h,054h,023h,013h,0ddh,0cbh,001h,066h,028h,003h,0cdh,040h,054h,023h	; 9410  ..@T#....f(..@T#
	defb 013h,0ddh,0cbh,001h,06eh,028h,003h,0cdh,040h,054h,023h,013h,0ddh,0cbh,001h,076h	; 9420  ....n(..@T#....v
	defb 028h,003h,0cdh,040h,054h,023h,013h,0ddh,0cbh,001h,07eh,0c8h,0cdh,040h,054h,0c9h	; 9430  (..@T#....~..@T.
	defb 03eh,080h,032h,000h,0b0h,07eh,012h,03eh,003h,032h,000h,0b0h,0c9h,0ddh,021h,0c0h	; 9440  >.2..~.>.2....!.
	defb 0d0h,0ddh,0cbh,00fh,07eh,028h,025h,0ddh,0cbh,00fh,0beh,0ddh,05eh,027h,0ddh,056h	; 9450  ....~(%.....^'.V
	defb 028h,0ddh,0cbh,00dh,076h,028h,00eh,0ddh,0cbh,00fh,0feh,0ebh,011h,000h,0b8h,0cdh	; 9460  (...v(..........
	defb 050h,055h,0c3h,07ch,054h,0ebh,011h,000h,0b8h,0cdh,031h,055h,0ddh,021h,000h,0d1h	; 9470  PU.|T.....1U.!..
	defb 0ddh,0cbh,00fh,07eh,028h,025h,0ddh,0cbh,00fh,0beh,0ddh,05eh,027h,0ddh,056h,028h	; 9480  ...~(%.....^'.V(
	defb 0ddh,0cbh,00dh,076h,028h,00eh,0ddh,0cbh,00fh,0feh,0ebh,011h,020h,0b8h,0cdh,050h	; 9490  ...v(....... ..P
	defb 055h,0c3h,0abh,054h,0ebh,011h,020h,0b8h,0cdh,031h,055h,0ddh,021h,040h,0d1h,0ddh	; 94a0  U..T.. ..1U.!@..
	defb 0cbh,00fh,07eh,028h,025h,0ddh,0cbh,00fh,0beh,0ddh,05eh,027h,0ddh,056h,028h,0ddh	; 94b0  ..~(%.....^'.V(.
	defb 0cbh,00dh,076h,028h,00eh,0ddh,0cbh,00fh,0feh,0ebh,011h,040h,0b8h,0cdh,050h,055h	; 94c0  ..v(.......@..PU
	defb 0c3h,0dah,054h,0ebh,011h,040h,0b8h,0cdh,031h,055h,0ddh,021h,080h,0d1h,0ddh,0cbh	; 94d0  ..T..@..1U.!....
	defb 00fh,07eh,028h,025h,0ddh,0cbh,00fh,0beh,0ddh,05eh,027h,0ddh,056h,028h,0ddh,0cbh	; 94e0  .~(%.....^'.V(..
	defb 00dh,076h,028h,00eh,0ddh,0cbh,00fh,0feh,0ebh,011h,060h,0b8h,0cdh,050h,055h,0c3h	; 94f0  .v(.......`..PU.
	defb 009h,055h,0ebh,011h,060h,0b8h,0cdh,031h,055h,0ddh,021h,0c0h,0d1h,0ddh,0cbh,00fh	; 9500  .U..`..1U.!.....
	defb 07eh,0c8h,0ddh,0cbh,00fh,0beh,0ddh,05eh,027h,0ddh,056h,028h,0ddh,0cbh,00dh,076h	; 9510  ~......^'.V(...v
	defb 028h,00bh,0ddh,0cbh,00fh,0feh,0ebh,011h,080h,0b8h,0c3h,050h,055h,0ebh,011h,080h	; 9520  (..........PU...
	defb 0b8h,03eh,080h,032h,000h,0b0h,0afh,032h,0afh,0b8h,006h,020h,07eh,012h,023h,013h	; 9530  .>.2...2... ~.#.
	defb 010h,0fah,021h,0afh,0b8h,011h,0b1h,0d2h,01ah,077h,03eh,003h,032h,000h,0b0h,0c9h	; 9540  ..!......w>.2...
	defb 03eh,080h,032h,000h,0b0h,006h,020h,07eh,012h,07dh,0ddh,086h,031h,06fh,030h,001h	; 9550  >.2... ~.}..1o0.
	defb 024h,013h,010h,0f3h,03eh,003h,032h,000h,0b0h,0c9h,0b4h,055h,0b4h,055h,0b4h,055h	; 9560  $...>.2....U.U.U
	defb 0b4h,055h,0b4h,055h,0b4h,055h,0b4h,055h,0b4h,055h,0b4h,055h,0b4h,055h,0b4h,055h	; 9570  .U.U.U.U.U.U.U.U
	defb 0b4h,055h,0b4h,055h,0b4h,055h,0b4h,055h,0b4h,055h,0b4h,055h,0b4h,055h,0b4h,055h	; 9580  .U.U.U.U.U.U.U.U
	defb 0f0h,055h,0c0h,055h,0f0h,055h,0cch,055h,0f0h,055h,0d8h,055h,0f0h,055h,0f0h,055h	; 9590  .U.U.U.U.U.U.U.U
	defb 0d8h,055h,0f0h,055h,0f0h,055h,0d8h,055h,0f0h,055h,0f0h,055h,0e4h,055h,0f0h,055h	; 95a0  .U.U.U.U.U.U.U.U
	defb 0f0h,055h,0f0h,055h,01fh,010h,06fh,068h,0e2h,068h,00ah,069h,066h,069h,0f0h,069h	; 95b0  .U.U..oh.h.ifi.i
	defb 01fh,010h,07bh,06ah,028h,06bh,004h,06ch,0b8h,06ch,0afh,06dh,01fh,010h,043h,06eh	; 95c0  ..{j(k.l.l.m..Cn
	defb 0d2h,06eh,04dh,06fh,07eh,06fh,001h,070h,01fh,010h,034h,070h,05dh,070h,085h,070h	; 95d0  .nMo~o.p..4p]p.p
	defb 0a1h,070h,0c8h,070h,01fh,010h,0eeh,070h,01fh,071h,049h,071h,06eh,071h,09bh,071h	; 95e0  .p.p...p.qIqnq.q
	defb 01fh,010h,0c3h,071h,0c3h,071h,0c3h,071h,0c3h,071h,0c3h,071h,010h,056h,017h,056h	; 95f0  ...q.q.q.q.q.V.V
	defb 024h,056h,039h,056h,052h,056h,06ah,056h,083h,056h,09ch,056h,0b7h,056h,0d4h,056h	; 9600  $V9VRVjV.V.V.V.V
	defb 0e1h,001h,0e4h,000h,007h,005h,0ffh,0e3h,001h,0e4h,000h,08ah,000h,0e1h,004h,006h	; 9610  ................
	defb 005h,004h,003h,0ffh,0e1h,001h,0e4h,014h,007h,0e2h,001h,072h,000h,0e1h,002h,0e4h	; 9620  ...........r....
	defb 010h,003h,002h,0e1h,001h,0e4h,006h,002h,0ffh,0e2h,001h,0e5h,00ah,000h,042h,0c1h	; 9630  ..............B.
	defb 0b0h,0e8h,0e1h,001h,0e4h,008h,008h,007h,006h,005h,004h,003h,002h,002h,001h,001h	; 9640  ................
	defb 000h,0ffh,0e2h,002h,0e5h,009h,000h,0d0h,0a2h,080h,0e1h,002h,0e4h,007h,006h,0e1h	; 9650  ................
	defb 001h,0e4h,003h,005h,004h,003h,002h,001h,000h,0ffh,0e2h,001h,0a1h,02ah,091h,04ah	; 9660  .............*.J
	defb 081h,055h,071h,060h,061h,06ah,051h,075h,041h,080h,031h,08ah,021h,095h,011h,0a0h	; 9670  .Uq`ajQuA.1.!...
	defb 001h,0b0h,0ffh,0e2h,001h,0b1h,05ah,091h,080h,081h,08ah,071h,095h,061h,0a0h,051h	; 9680  ......Z....q.a.Q
	defb 0aah,041h,0b5h,031h,0c0h,021h,0cah,011h,0d5h,001h,0e0h,0ffh,0e2h,001h,0b1h,095h	; 9690  .A.1.!..........
	defb 0a1h,0c0h,091h,0cah,0b1h,0d5h,071h,0e0h,061h,0eah,051h,0f5h,042h,000h,032h,00ah	; 96a0  ......q.a.Q.B.2.
	defb 022h,015h,012h,020h,002h,030h,0ffh,0e2h,001h,0c1h,0e0h,0b2h,010h,0a2h,01ah,092h	; 96b0  ".. .0..........
	defb 025h,082h,030h,072h,03ah,062h,045h,052h,050h,042h,05ah,032h,065h,022h,070h,012h	; 96c0  %.0r:bERPBZ2e"p.
	defb 07ah,002h,085h,0ffh,0e2h,001h,0e5h,009h,001h,0a0h,094h,050h,096h,000h,097h,000h	; 96d0  z..........P....
	defb 098h,000h,0ffh,0f7h,056h,0feh,056h,00fh,057h,01eh,057h,036h,057h,04dh,057h,065h	; 96e0  ....V.V.W.W6WMWe
	defb 057h,07eh,057h,099h,057h,0b0h,057h,0e1h,001h,0e4h,000h,007h,005h,0ffh,0e3h,001h	; 96f0  W~W.W.W.........
	defb 0e4h,000h,098h,000h,0e1h,003h,007h,006h,005h,004h,003h,002h,001h,000h,0ffh,0e2h	; 9700  ................
	defb 001h,0e5h,009h,003h,000h,093h,0d0h,096h,000h,097h,000h,098h,000h,0ffh,0e2h,002h	; 9710  ................
	defb 0e5h,009h,001h,020h,0a3h,000h,0e1h,002h,0e4h,007h,006h,0e1h,001h,0e4h,003h,005h	; 9720  ... ............
	defb 004h,003h,002h,001h,000h,0ffh,0e3h,001h,0e4h,008h,0a2h,000h,0e4h,000h,0e2h,001h	; 9730  ................
	defb 082h,0a0h,0e0h,005h,0e1h,001h,006h,005h,004h,003h,002h,001h,0ffh,0e2h,002h,0e5h	; 9740  ................
	defb 009h,000h,090h,0a2h,080h,0e1h,002h,0e4h,007h,006h,0e1h,001h,0e4h,003h,005h,004h	; 9750  ................
	defb 003h,002h,001h,000h,0ffh,0e2h,001h,0a1h,02ah,091h,04ah,081h,055h,071h,060h,061h	; 9760  ........*.J.Uq`a
	defb 06ah,051h,075h,041h,080h,031h,08ah,021h,095h,011h,0a0h,001h,0b0h,0ffh,0e2h,001h	; 9770  jQuA.1.!........
	defb 0a1h,000h,091h,00ah,081h,015h,071h,020h,071h,02ah,071h,035h,071h,040h,071h,04ah	; 9780  ......q q*q5q@qJ
	defb 071h,055h,071h,060h,071h,06ah,071h,075h,0ffh,0e2h,001h,0c1h,095h,0b1h,08ah,0a1h	; 9790  qUq`qjqu........
	defb 080h,091h,075h,091h,06ah,091h,060h,091h,055h,091h,04ah,091h,040h,081h,035h,0ffh	; 97a0  ..u.j.`.U.J.@.5.
	defb 0e2h,001h,0c2h,000h,0c2h,00ah,0b2h,015h,0a2h,020h,0a2h,02ah,0a2h,035h,0a2h,040h	; 97b0  ......... .*.5.@
	defb 0a2h,04ah,0a2h,055h,0a2h,060h,0a2h,06ah,0a2h,075h,0a2h,080h,0a2h,08ah,092h,095h	; 97c0  .J.U.`.j.u......
	defb 0ffh,0e9h,057h,0e9h,057h,0e9h,057h,0e9h,057h,0e9h,057h,0e9h,057h,0e9h,057h,0e9h	; 97d0  ..W.W.W.W.W.W.W.
	defb 057h,0e9h,057h,0e9h,057h,0e9h,057h,0e9h,057h,0ffh,002h,058h,002h,058h,002h,058h	; 97e0  W.W.W.W.W..X.X.X
	defb 002h,058h,002h,058h,002h,058h,002h,058h,002h,058h,002h,058h,002h,058h,002h,058h	; 97f0  .X.X.X.X.X.X.X.X
	defb 002h,058h,0ffh,01bh,058h,01bh,058h,01bh,058h,01bh,058h,01bh,058h,01bh,058h,01bh	; 9800  .X..X.X.X.X.X.X.
	defb 058h,01bh,058h,01bh,058h,01bh,058h,01bh,058h,01bh,058h,0ffh,05ch,05eh,07ch,05eh	; 9810  X.X.X.X.X.X.\^|^
	defb 09ch,05eh,0bch,05eh,0dch,05eh,0fch,05eh,01ch,05fh,03ch,05fh,05ch,05fh,07ch,05fh	; 9820  .^.^.^.^._<_\_|_
	defb 09ch,05fh,0bch,05fh,0dch,05fh,0fch,05fh,01ch,060h,03ch,060h,05ch,060h,07ch,060h	; 9830  ._._._._.`<`\`|`
	defb 09ch,060h,0bch,060h,0dch,060h,0fch,060h,01ch,061h,03ch,061h,05ch,061h,07ch,061h	; 9840  .`.`.`.`.a<a\a|a
	defb 09ch,061h,0bch,061h,0dch,061h,0fch,061h,01ch,062h,03ch,062h,05ch,062h,07ch,062h	; 9850  .a.a.a.a.b<b\b|b
	defb 09ch,062h,0bch,062h,0dch,062h,0fch,062h,01ch,063h,03ch,063h,05ch,063h,07ch,063h	; 9860  .b.b.b.b.c<c\c|c
	defb 09ch,063h,0bch,063h,0dch,063h,0fch,063h,01ch,064h,03ch,064h,05ch,064h,07ch,064h	; 9870  .c.c.c.c.d<d\d|d
	defb 09ch,064h,0bch,064h,0bch,064h,0bch,064h,0bch,064h,0bch,064h,0bch,064h,0bch,064h	; 9880  .d.d.d.d.d.d.d.d
	defb 0bch,064h,0bch,064h,0bch,064h,0bch,064h,0bch,064h,0bch,064h,034h,059h,054h,059h	; 9890  .d.d.d.d.d.d4YTY
	defb 074h,059h,094h,059h,0b4h,059h,0d4h,059h,0f4h,059h,014h,05ah,034h,05ah,054h,05ah	; 98a0  tY.Y.Y.Y.Y.Z4ZTZ
	defb 074h,05ah,094h,05ah,0b4h,05ah,0d4h,05ah,0f4h,05ah,014h,05bh,034h,05bh,054h,05bh	; 98b0  tZ.Z.Z.Z.Z.[4[T[
	defb 074h,05bh,094h,05bh,0b4h,05bh,0d4h,05bh,0f4h,05bh,014h,05ch,034h,05ch,054h,05ch	; 98c0  t[.[.[.[.[.\4\T\
	defb 074h,05ch,094h,05ch,0b4h,05ch,0d4h,05ch,0f4h,05ch,014h,05dh,034h,05dh,054h,05dh	; 98d0  t\.\.\.\.\.]4]T]
	defb 074h,05dh,094h,05dh,0b4h,05dh,0d4h,05dh,034h,059h,054h,059h,074h,059h,094h,059h	; 98e0  t].].].]4YTYtY.Y
	defb 0b4h,059h,0d4h,059h,0f4h,059h,014h,05ah,034h,05ah,054h,05ah,074h,05ah,094h,05ah	; 98f0  .Y.Y.Y.Z4ZTZtZ.Z
	defb 0b4h,05ah,0d4h,05ah,0f4h,05ah,014h,05bh,034h,05bh,054h,05bh,074h,05bh,094h,05bh	; 9900  .Z.Z.Z.[4[T[t[.[
	defb 0b4h,05bh,0d4h,05bh,0f4h,05bh,014h,05ch,034h,05ch,054h,05ch,074h,05ch,094h,05ch	; 9910  .[.[.[.\4\T\t\.\
	defb 0b4h,05ch,0d4h,05ch,0f4h,05ch,014h,05dh,034h,05dh,054h,05dh,074h,05dh,094h,05dh	; 9920  .\.\.\.]4]T]t].]
	defb 0b4h,05dh,0d4h,05dh,000h,07fh,070h,070h,060h,060h,040h,020h,000h,0e0h,0c0h,0a0h	; 9930  .].]..pp``@ ....
	defb 0a0h,090h,090h,080h,000h,07fh,070h,070h,060h,060h,040h,020h,000h,0e0h,0c0h,0a0h	; 9940  ......pp``@ ....
	defb 0a0h,090h,090h,000h,080h,07fh,080h,070h,080h,060h,080h,050h,080h,040h,080h,030h	; 9950  .......p.`.P.@.0
	defb 080h,020h,080h,010h,080h,000h,080h,0f0h,080h,0e0h,080h,0d0h,080h,0c0h,080h,0b0h	; 9960  . ..............
	defb 080h,0a0h,080h,090h,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh	; 9970  ................
	defb 080h,07fh,080h,07fh,080h,07fh,080h,060h,080h,040h,080h,010h,080h,0f0h,080h,0d0h	; 9980  .......`.@......
	defb 080h,0b0h,080h,090h,000h,080h,020h,080h,040h,080h,060h,080h,07fh,080h,060h,080h	; 9990  ...... .@.`...`.
	defb 040h,080h,020h,080h,000h,080h,0e0h,080h,0c0h,080h,0a0h,080h,0a0h,080h,0c0h,080h	; 99a0  @. .............
	defb 0e0h,080h,000h,080h,080h,080h,080h,080h,080h,080h,010h,080h,080h,080h,080h,080h	; 99b0  ................
	defb 080h,080h,080h,07fh,090h,060h,090h,040h,080h,020h,080h,0f0h,080h,0d0h,080h,0b0h	; 99c0  .....`.@. ......
	defb 080h,090h,080h,080h,000h,07fh,000h,080h,020h,0d0h,080h,0b0h,080h,088h,0a0h,0e0h	; 99d0  ........ .......
	defb 020h,048h,060h,070h,07fh,070h,060h,048h,020h,0e0h,0a0h,088h,080h,0b0h,080h,0d0h	; 99e0   H`p.p`H .......
	defb 020h,080h,000h,07fh,000h,07fh,07ah,072h,06ah,060h,052h,042h,030h,010h,0f0h,0c0h	; 99f0   .....zrj`RB0...
	defb 0a8h,098h,08ah,084h,080h,07fh,000h,080h,060h,000h,080h,030h,0e0h,080h,000h,0c0h	; 9a00  ........`..0....
	defb 080h,0d0h,0b0h,080h,080h,000h,07fh,07dh,07ah,077h,075h,072h,070h,000h,080h,082h	; 9a10  .......}zwurp...
	defb 085h,087h,08ah,08ch,090h,050h,090h,0a0h,090h,0c0h,000h,030h,060h,070h,07fh,050h	; 9a20  .....P.....0`p.P
	defb 020h,0f0h,0c0h,090h,080h,080h,080h,080h,080h,080h,080h,010h,080h,080h,080h,080h	; 9a30   ...............
	defb 080h,080h,080h,080h,070h,080h,050h,080h,028h,080h,008h,080h,0e8h,080h,0c8h,080h	; 9a40  ....p.P.(.......
	defb 0a8h,080h,088h,080h,080h,080h,080h,080h,080h,080h,080h,080h,07fh,080h,080h,080h	; 9a50  ................
	defb 080h,080h,080h,080h,080h,090h,080h,0b8h,080h,0e0h,080h,008h,080h,008h,080h,0e0h	; 9a60  ................
	defb 080h,0b8h,080h,090h,080h,098h,0b8h,0e0h,020h,050h,068h,07fh,068h,050h,020h,0f0h	; 9a70  ........ Ph.hP .
	defb 0d0h,0b8h,0a8h,090h,090h,0b8h,080h,000h,080h,040h,080h,07fh,080h,040h,080h,000h	; 9a80  .........@...@..
	defb 080h,0c0h,090h,090h,080h,000h,07fh,080h,080h,080h,080h,080h,080h,080h,080h,080h	; 9a90  ................
	defb 080h,080h,080h,088h,0a0h,0b8h,0e0h,010h,030h,044h,05ah,06ah,078h,07fh,080h,080h	; 9aa0  ........0DZjx...
	defb 080h,080h,080h,080h,080h,080h,080h,080h,07fh,080h,090h,0c0h,0e8h,010h,030h,010h	; 9ab0  ..............0.
	defb 0e8h,0c0h,090h,080h,07fh,080h,07fh,080h,07fh,080h,040h,080h,010h,080h,0d0h,080h	; 9ac0  ..........@.....
	defb 0a0h,080h,080h,080h,080h,07fh,080h,060h,080h,038h,080h,018h,080h,0f8h,080h,0d0h	; 9ad0  .......`.8......
	defb 080h,0b0h,080h,090h,080h,084h,08ah,09ah,0b2h,0e0h,000h,018h,020h,018h,080h,080h	; 9ae0  ............ ...
	defb 080h,080h,080h,080h,080h,0f0h,070h,000h,080h,0d0h,028h,0d0h,080h,0b0h,0e0h,0b0h	; 9af0  ......p...(.....
	defb 080h,090h,0a0h,090h,080h,086h,090h,0a0h,0c0h,0e8h,008h,01ah,020h,01ah,008h,0e8h	; 9b00  ............ ...
	defb 0c0h,0a0h,090h,086h,000h,010h,020h,02ch,038h,044h,050h,058h,060h,050h,040h,034h	; 9b10  ...... ,8DPX`P@4
	defb 028h,01ch,010h,008h,000h,0f0h,0e0h,0d4h,0c8h,0bch,0b0h,0a8h,0a0h,0b0h,0c0h,0cch	; 9b20  (...............
	defb 0d8h,0e4h,0f0h,0f8h,080h,060h,050h,024h,00ch,018h,000h,0d0h,0dah,0e0h,0c4h,0c0h	; 9b30  .....`P$........
	defb 0c0h,0bah,0e6h,0f0h,0e6h,0c4h,0b0h,0bah,0dah,0e0h,0d0h,0dah,0c4h,0bah,0c4h,0bah	; 9b40  ................
	defb 092h,090h,0a0h,090h,080h,0b0h,0f0h,005h,0bah,0c0h,030h,013h,0d0h,0b0h,050h,0f4h	; 9b50  ..........0...P.
	defb 010h,040h,05ch,060h,090h,0b0h,0f8h,008h,0e4h,0b2h,036h,01ah,0b2h,020h,05ah,0f8h	; 9b60  .@\`......6.. Z.
	defb 020h,0f8h,040h,060h,080h,0d0h,020h,07fh,040h,000h,0c0h,080h,0d0h,020h,07fh,030h	; 9b70   .@`.. .@.... .0
	defb 0d0h,080h,0d0h,030h,07fh,030h,0d0h,080h,0b0h,0e0h,018h,0e0h,0b0h,080h,090h,0a0h	; 9b80  ...0.0..........
	defb 0b0h,0a0h,090h,080h,0a0h,090h,0a0h,0ach,0f0h,00ah,016h,000h,090h,000h,020h,040h	; 9b90  .............. @
	defb 060h,050h,038h,01ch,0f2h,0e2h,0d6h,0d0h,0d0h,0dah,0dch,0e0h,0e2h,0e2h,0e2h,0e0h	; 9ba0  `P8.............
	defb 0dch,0d8h,0d0h,0b0h,080h,0aah,0c8h,000h,024h,040h,05ch,070h,07fh,06ah,04ah,026h	; 9bb0  ........$@\p.jJ&
	defb 000h,0d0h,0a8h,08ch,080h,0aah,0c8h,000h,024h,040h,05ch,070h,07fh,06ah,04ah,026h	; 9bc0  ........$@\p.jJ&
	defb 000h,0d0h,0a8h,08ch,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh	; 9bd0  ................
	defb 080h,07fh,080h,07fh,080h,070h,080h,050h,080h,030h,080h,010h,080h,0f0h,080h,0d0h	; 9be0  .....p.P.0......
	defb 080h,0b0h,080h,090h,080h,07fh,080h,090h,0a6h,0c8h,0e2h,000h,01ah,030h,042h,054h	; 9bf0  .............0BT
	defb 062h,06ch,076h,07ch,07fh,07ch,076h,06ch,062h,054h,042h,030h,01ah,000h,0e2h,0c8h	; 9c00  blv|.|vlbTB0....
	defb 0a6h,090h,08ch,084h,080h,0c8h,020h,07fh,030h,0c8h,080h,090h,0a8h,0c0h,0e0h,000h	; 9c10  ...... .0.......
	defb 020h,038h,050h,060h,070h,078h,07ch,07fh,07ch,078h,070h,060h,050h,038h,020h,000h	; 9c20   8P`px|.|xp`P8 .
	defb 0e0h,0c0h,0a8h,090h,080h,0c8h,010h,000h,0fah,0fch,0f0h,000h,0e0h,0a0h,0f0h,002h	; 9c30  ................
	defb 012h,026h,020h,012h,010h,008h,006h,000h,0fah,0f5h,0f2h,0f5h,00ch,002h,0fch,0f5h	; 9c40  .& .............
	defb 0e5h,0dah,0d0h,09ah,000h,068h,040h,004h,000h,026h,040h,0f5h,010h,040h,020h,0d0h	; 9c50  .....h@..&@..@ .
	defb 0f0h,000h,0c0h,080h,0d0h,030h,0c0h,0a0h,0b0h,0c0h,080h,0d0h,0f0h,040h,010h,0c0h	; 9c60  .....0.......@..
	defb 0d4h,000h,0c0h,0e0h,080h,000h,000h,000h,070h,070h,000h,000h,080h,080h,080h,000h	; 9c70  ........pp......
	defb 000h,000h,000h,070h,070h,070h,080h,07fh,080h,080h,0c0h,000h,020h,034h,040h,034h	; 9c80  ...ppp...... 4@4
	defb 020h,000h,0c0h,080h,040h,070h,040h,018h,048h,050h,0e8h,0c8h,0e8h,000h,000h,0c8h	; 9c90   ...@p@.HP......
	defb 0d8h,0e0h,0c0h,096h,0c0h,018h,0c0h,0b0h,0b4h,0b0h,098h,088h,060h,07fh,060h,018h	; 9ca0  ............`.`.
	defb 030h,050h,030h,038h,090h,088h,090h,09ch,0b0h,0c0h,0e0h,026h,070h,07ch,070h,056h	; 9cb0  0P08.......&p|pV
	defb 040h,020h,010h,0fch,0e0h,0fch,010h,024h,040h,054h,072h,07fh,070h,026h,0e0h,0c0h	; 9cc0  @ .....$@Tr.p&..
	defb 0b0h,09ch,090h,088h,090h,0d0h,020h,00ch,0bch,0aah,0e6h,0dch,0bch,0e3h,040h,030h	; 9cd0  ...... .......@0
	defb 0e0h,0d0h,010h,006h,0e4h,00ch,070h,050h,0e0h,0d0h,010h,000h,0d0h,0f0h,040h,020h	; 9ce0  ......pP......@
	defb 0c4h,0c0h,0f0h,090h,080h,000h,060h,070h,05ch,050h,040h,042h,032h,012h,0f6h,010h	; 9cf0  ......`p\P@B2...
	defb 000h,0c0h,0b4h,0ach,0bch,0d3h,0f0h,002h,000h,0f0h,0c3h,09ch,0bch,0bch,09ch,098h	; 9d00  ................
	defb 0a0h,0ach,0b4h,094h,080h,000h,070h,023h,0f2h,0e0h,0dch,0cch,0c4h,0c4h,0d0h,0d4h	; 9d10  ......p#........
	defb 0e0h,0f0h,0f4h,0feh,010h,01ah,026h,034h,030h,034h,034h,02ch,03ch,022h,014h,0fch	; 9d20  ......&4044,<"..
	defb 0ech,0cch,0b0h,090h,080h,0c4h,0c0h,0c0h,006h,0e4h,030h,01ah,070h,03ah,040h,040h	; 9d30  ..........0.p:@@
	defb 0fch,016h,0c0h,090h,0c4h,0c0h,0c0h,004h,0e8h,030h,018h,070h,03ch,040h,040h,0feh	; 9d40  .........0.p<@@.
	defb 013h,0e0h,0a0h,090h,080h,0a0h,0c0h,0cch,0c0h,0bch,0c0h,0c4h,0e0h,024h,0f0h,058h	; 9d50  .............$.X
	defb 04ch,04ah,03ch,050h,07fh,060h,040h,030h,040h,046h,040h,046h,03ch,020h,0c6h,0f2h	; 9d60  LJ<P.`@0@F@F< ..
	defb 0a4h,0b4h,0b6h,0a0h,000h,000h,000h,000h,000h,000h,000h,000h,040h,07fh,07fh,07fh	; 9d70  ............@...
	defb 040h,000h,000h,000h,0c0h,080h,080h,080h,080h,080h,0c0h,000h,000h,000h,000h,000h	; 9d80  @...............
	defb 000h,000h,000h,000h,000h,07fh,07ah,078h,06ch,05ch,03ch,024h,000h,0e0h,0c6h,0a8h	; 9d90  ......zxl\<$....
	defb 092h,08ah,084h,080h,000h,07fh,07fh,07fh,07fh,07fh,07fh,07fh,000h,080h,080h,080h	; 9da0  ................
	defb 080h,080h,080h,080h,080h,080h,0e8h,018h,038h,066h,078h,07fh,080h,080h,080h,080h	; 9db0  ........8fx.....
	defb 080h,080h,080h,09ch,080h,0dch,080h,020h,0d0h,080h,07fh,080h,0d0h,020h,080h,0dch	; 9dc0  ....... ..... ..
	defb 080h,09ch,080h,088h,080h,07fh,050h,0f0h,0a2h,0a0h,0a6h,0d0h,0f4h,022h,020h,044h	; 9dd0  ......P......" D
	defb 044h,010h,024h,022h,0e0h,0e2h,0fch,0dch,0e0h,00ch,014h,03ch,05ch,070h,060h,030h	; 9de0  D.$".......<\p`0
	defb 0f0h,090h,0f0h,0a0h,05ch,05eh,07ch,05eh,09ch,05eh,0bch,05eh,0dch,05eh,0fch,05eh	; 9df0  ....\^|^.^.^.^.^
	defb 01ch,05fh,03ch,05fh,05ch,05fh,07ch,05fh,09ch,05fh,0bch,05fh,0dch,05fh,0fch,05fh	; 9e00  ._<_\_|_._._._._
	defb 01ch,060h,03ch,060h,05ch,060h,07ch,060h,09ch,060h,0bch,060h,0dch,060h,0fch,060h	; 9e10  .`<`\`|`.`.`.`.`
	defb 01ch,061h,03ch,061h,05ch,061h,07ch,061h,09ch,061h,0bch,061h,0dch,061h,0fch,061h	; 9e20  .a<a\a|a.a.a.a.a
	defb 01ch,062h,03ch,062h,05ch,062h,07ch,062h,09ch,062h,0bch,062h,0dch,062h,0fch,062h	; 9e30  .b<b\b|b.b.b.b.b
	defb 01ch,063h,03ch,063h,05ch,063h,07ch,063h,09ch,063h,0bch,063h,0dch,063h,0fch,063h	; 9e40  .c<c\c|c.c.c.c.c
	defb 01ch,064h,03ch,064h,05ch,064h,07ch,064h,09ch,064h,0bch,064h,07fh,07fh,07fh,07fh	; 9e50  .d<d\d|d.d.d....
	defb 07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,080h,080h,080h,080h	; 9e60  ................
	defb 080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,000h,07fh,07fh,07fh,07fh	; 9e70  ................
	defb 07fh,07fh,07fh,07fh,080h,080h,080h,080h,080h,080h,080h,080h,07fh,07fh,07fh,07fh	; 9e80  ................
	defb 07fh,07fh,07fh,07fh,080h,080h,080h,080h,080h,080h,080h,080h,000h,0f8h,0f0h,0e8h	; 9e90  ................
	defb 0e0h,0d8h,0d0h,0c8h,0c0h,0b8h,0b0h,0a8h,0a0h,098h,090h,088h,080h,078h,070h,068h	; 9ea0  .............xph
	defb 060h,058h,050h,048h,040h,038h,030h,028h,020h,018h,010h,008h,000h,0f0h,0e0h,0d0h	; 9eb0  `XPH@80( .......
	defb 0c0h,0b0h,0a0h,090h,080h,070h,060h,050h,040h,030h,020h,010h,000h,0f0h,0e0h,0d0h	; 9ec0  .....p`P@0 .....
	defb 0c0h,0b0h,0a0h,090h,080h,070h,060h,050h,040h,030h,020h,010h,000h,04eh,062h,06dh	; 9ed0  .....p`P@0 ..Nbm
	defb 075h,07ah,07dh,07eh,07fh,07eh,07dh,07ah,075h,06dh,062h,04eh,000h,0b1h,09dh,092h	; 9ee0  uz}~.~}zumbN....
	defb 08ah,085h,082h,081h,080h,081h,082h,085h,08ah,092h,09dh,0b1h,000h,019h,031h,047h	; 9ef0  ..............1G
	defb 05ah,06ah,075h,07dh,07fh,07dh,075h,06ah,05ah,047h,031h,019h,000h,0e7h,0cfh,0b9h	; 9f00  Zju}.}ujZG1.....
	defb 0a6h,096h,08bh,083h,080h,083h,08bh,096h,0a6h,0b9h,0cfh,0e7h,000h,0f0h,0e0h,0d0h	; 9f10  ................
	defb 0c0h,0b0h,0a0h,090h,080h,090h,0a0h,0b0h,0c0h,0d0h,0e0h,0f0h,000h,010h,020h,030h	; 9f20  .............. 0
	defb 040h,050h,060h,070h,07fh,070h,060h,050h,040h,030h,020h,010h,000h,0e0h,0c0h,0a0h	; 9f30  @P`p.p`P@0 .....
	defb 080h,0a0h,0c0h,0e0h,000h,020h,040h,060h,07fh,060h,040h,020h,000h,0e0h,0c0h,0a0h	; 9f40  ..... @`.`@ ....
	defb 080h,0a0h,0c0h,0e0h,000h,020h,040h,060h,07fh,060h,040h,020h,000h,019h,031h,047h	; 9f50  ..... @`.`@ ..1G
	defb 05ah,06ah,075h,07dh,07fh,07dh,075h,06ah,05ah,047h,031h,019h,000h,0f0h,0e0h,0d0h	; 9f60  Zju}.}ujZG1.....
	defb 0c0h,0b0h,0a0h,090h,080h,090h,0a0h,0b0h,0c0h,0d0h,0e0h,0f0h,000h,019h,031h,047h	; 9f70  ..............1G
	defb 05ah,06ah,075h,07dh,07fh,07dh,075h,06ah,05ah,047h,031h,019h,000h,0e0h,0c0h,0a0h	; 9f80  Zju}.}ujZG1.....
	defb 080h,0a0h,0c0h,0e0h,000h,020h,040h,060h,07fh,060h,040h,020h,000h,019h,031h,047h	; 9f90  ..... @`.`@ ..1G
	defb 05ah,06ah,075h,07dh,07fh,07dh,075h,06ah,05ah,047h,031h,019h,080h,090h,0a0h,0b0h	; 9fa0  Zju}.}ujZG1.....
	defb 0c0h,0d0h,0e0h,0f0h,000h,010h,020h,030h,040h,050h,060h,070h,000h,019h,031h,047h	; 9fb0  ...... 0@P`p..1G
	defb 05ah,06ah,075h,07dh,07fh,07dh,075h,06ah,05ah,047h,031h,019h,080h,0a0h,0c0h,0e0h	; 9fc0  Zju}.}ujZG1.....
	defb 000h,020h,040h,060h,080h,0a0h,0c0h,0e0h,000h,020h,040h,060h,001h,02ah,040h,050h	; 9fd0  . @`..... @`.*@P
	defb 05ch,068h,070h,078h,07fh,078h,070h,068h,05ch,050h,040h,02ah,0ffh,0d6h,0c0h,0b0h	; 9fe0  \hpx.xph\P@*....
	defb 0a4h,098h,090h,088h,081h,088h,090h,098h,0a4h,0b0h,0c0h,0d6h,000h,040h,07fh,040h	; 9ff0  .............@.@
	defb 001h,0c0h,081h,0c0h,001h,040h,07fh,040h,001h,0c0h,001h,040h,001h,0e0h,001h,020h	; a000  .....@.@...@...
	defb 001h,0f0h,001h,010h,001h,0ffh,0ffh,0ffh,0ffh,040h,040h,040h,078h,070h,068h,060h	; a010  .........@@@xph`
	defb 058h,050h,048h,040h,038h,030h,028h,020h,018h,010h,008h,000h,078h,070h,068h,060h	; a020  XPH@80( ....xph`
	defb 058h,050h,048h,040h,038h,030h,028h,020h,018h,010h,008h,000h,080h,080h,080h,080h	; a030  XPH@80( ........
	defb 080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,000h,000h,000h,000h	; a040  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,040h,07fh,040h	; a050  .............@.@
	defb 001h,010h,020h,02dh,037h,044h,04eh,059h,063h,06ch,073h,078h,07ch,07fh,07ch,078h	; a060  .. -7DNYclsx|.|x
	defb 073h,06ch,059h,04eh,044h,037h,02dh,020h,010h,003h,002h,001h,000h,040h,07fh,040h	; a070  slYND7- .....@.@
	defb 010h,001h,0eah,0d6h,0c3h,0b9h,0afh,0a4h,09ch,095h,08fh,08ah,086h,083h,081h,083h	; a080  ................
	defb 086h,08ah,08fh,095h,09ch,0a4h,0afh,0b9h,0c3h,0d6h,0eah,0ffh,000h,040h,07fh,040h	; a090  .............@.@
	defb 000h,0c0h,0ffh,0c0h,005h,0ebh,0d6h,0c3h,0b9h,0afh,0a4h,09ch,095h,08fh,089h,084h	; a0a0  ................
	defb 081h,084h,089h,08fh,095h,09ch,0a4h,0afh,0b9h,0c3h,0d6h,0eah,000h,0f0h,0e0h,0d0h	; a0b0  ................
	defb 0c0h,0b0h,0a0h,090h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h	; a0c0  ................
	defb 080h,080h,080h,080h,07fh,070h,060h,050h,040h,030h,020h,010h,000h,030h,050h,060h	; a0d0  .....p`P@0 ..0P`
	defb 070h,060h,050h,030h,000h,0d0h,0b0h,0a0h,090h,0a0h,0b0h,0d0h,000h,040h,060h,070h	; a0e0  p`P0.........@`p
	defb 060h,040h,000h,0c0h,0a0h,090h,0a0h,0c0h,000h,070h,000h,090h,030h,050h,050h,030h	; a0f0  `@.......p..0PP0
	defb 000h,000h,010h,040h,060h,070h,060h,030h,0f0h,0e0h,0e0h,000h,020h,020h,010h,0c0h	; a100  ...@`p`0....  ..
	defb 0a0h,090h,0a0h,0c0h,000h,000h,0d0h,0b0h,0b0h,0d0h,000h,000h,0a0h,090h,090h,0a0h	; a110  ................
	defb 0a0h,0b0h,0b0h,0b0h,0c0h,0c0h,0d0h,0d0h,0e0h,0e0h,0f0h,0f0h,000h,000h,010h,010h	; a120  ................
	defb 020h,020h,030h,030h,040h,040h,050h,050h,060h,060h,060h,050h,000h,07fh,000h,080h	; a130    00@@PP```P....
	defb 0a0h,0c0h,0d8h,0f0h,008h,020h,030h,040h,050h,060h,070h,078h,07ch,07fh,07ch,078h	; a140  ..... 0@P`px|.|x
	defb 070h,060h,050h,040h,030h,020h,008h,0f0h,0d8h,0c0h,0a0h,080h,07fh,080h,07fh,080h	; a150  p`P@0 ..........
	defb 07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h	; a160  ................
	defb 07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h	; a170  ................
	defb 07fh,080h,07fh,080h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a180  ................
	defb 000h,000h,000h,000h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,000h,000h,000h,000h	; a190  ................
	defb 000h,000h,000h,000h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,000h,000h,000h,000h	; a1a0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a1b0  ................
	defb 000h,000h,000h,000h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h,07fh,080h	; a1c0  ................
	defb 07fh,080h,07fh,080h,000h,000h,000h,000h,000h,000h,000h,000h,080h,08eh,0a0h,0c0h	; a1d0  ................
	defb 0e0h,000h,020h,03fh,03eh,03ch,03ah,037h,031h,029h,020h,01ch,010h,000h,0e6h,0c0h	; a1e0  .. ?><:71) .....
	defb 0d0h,000h,020h,03fh,010h,0e0h,080h,0c0h,000h,020h,000h,090h,000h,070h,050h,020h	; a1f0  .. ?..... ...pP
	defb 050h,070h,030h,000h,050h,07fh,060h,010h,030h,040h,000h,0b0h,010h,060h,000h,0e0h	; a200  Pp0.P.`.0@...`..
	defb 0f0h,000h,0b0h,090h,0c0h,010h,0e0h,0a0h,0c0h,0f0h,0c0h,0a0h,080h,088h,090h,098h	; a210  ................
	defb 0a0h,0b0h,0b0h,0b8h,0c0h,0c8h,0d0h,0d8h,0e0h,0e8h,0f0h,0f8h,000h,008h,010h,018h	; a220  ................
	defb 020h,028h,030h,038h,040h,048h,050h,058h,060h,068h,070h,078h,000h,020h,030h,040h	; a230   (08@HPX`hpx. 0@
	defb 050h,060h,068h,070h,078h,070h,068h,060h,050h,040h,030h,020h,000h,0e0h,0d0h,0c0h	; a240  P`hpxph`P@0 ....
	defb 0b0h,0a0h,098h,090h,088h,090h,098h,0a0h,0b0h,0c0h,0d0h,0e0h,000h,000h,000h,000h	; a250  ................
	defb 000h,078h,078h,000h,000h,080h,080h,080h,000h,000h,000h,000h,078h,078h,078h,000h	; a260  .xx.........xxx.
	defb 080h,080h,000h,000h,000h,000h,078h,078h,000h,000h,080h,080h,078h,078h,078h,078h	; a270  ......xx....xxxx
	defb 080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h	; a280  ................
	defb 080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,078h,078h,078h,078h	; a290  ............xxxx
	defb 078h,078h,078h,078h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h	; a2a0  xxxx............
	defb 080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,0b0h,0c0h,010h	; a2b0  ................
	defb 01ah,02ah,02ch,01ah,000h,0e0h,0d0h,0e0h,022h,053h,070h,075h,070h,031h,0eah,080h	; a2c0  .*,....."Spup1..
	defb 088h,08ah,08ch,08eh,000h,07fh,075h,073h,062h,000h,0c0h,090h,000h,020h,030h,040h	; a2d0  ......usb.... 0@
	defb 050h,058h,060h,068h,070h,068h,060h,058h,050h,040h,030h,020h,000h,0e0h,0d0h,0c0h	; a2e0  PX`hph`XP@0 ....
	defb 0b0h,0a0h,098h,090h,088h,090h,098h,0a0h,0b0h,0c0h,0d0h,0e0h,000h,000h,000h,000h	; a2f0  ................
	defb 000h,070h,070h,000h,000h,080h,080h,080h,000h,000h,000h,000h,070h,070h,070h,000h	; a300  .pp.........ppp.
	defb 080h,080h,000h,000h,000h,000h,070h,070h,000h,000h,080h,080h,000h,000h,000h,080h	; a310  ......pp........
	defb 000h,070h,070h,070h,000h,000h,000h,080h,000h,000h,000h,080h,080h,080h,080h,000h	; a320  .ppp............
	defb 080h,000h,000h,000h,000h,080h,080h,080h,000h,080h,080h,080h,000h,030h,0f0h,030h	; a330  .............0.0
	defb 040h,050h,060h,060h,070h,079h,070h,078h,040h,000h,000h,00eh,070h,083h,060h,050h	; a340  @P``pypx@...p.`P
	defb 000h,000h,000h,026h,074h,082h,084h,065h,064h,0e4h,093h,084h,070h,070h,070h,070h	; a350  ...&t..ed...pppp
	defb 070h,070h,070h,070h,080h,080h,080h,080h,080h,080h,080h,080h,070h,070h,070h,080h	; a360  pppp........ppp.
	defb 080h,080h,070h,070h,070h,070h,080h,080h,080h,080h,080h,080h,0a0h,090h,090h,090h	; a370  ..pppp..........
	defb 0a0h,0a0h,0b0h,0b0h,0c0h,0c0h,0d0h,0d0h,0e0h,0e0h,0f0h,0f0h,000h,000h,010h,010h	; a380  ................
	defb 020h,020h,030h,030h,040h,040h,050h,050h,060h,060h,060h,050h,070h,070h,060h,080h	; a390    00@@PP```Ppp`.
	defb 090h,090h,080h,080h,040h,040h,030h,080h,090h,090h,080h,080h,020h,020h,010h,080h	; a3a0  ....@@0.....  ..
	defb 090h,090h,080h,080h,000h,000h,0f0h,080h,090h,090h,080h,080h,000h,0f8h,0f0h,0e8h	; a3b0  ................
	defb 0e0h,0d8h,0d0h,0c8h,0c0h,0b8h,0b0h,0a8h,0a0h,098h,090h,088h,080h,088h,090h,098h	; a3c0  ................
	defb 0a0h,0a8h,0b0h,0b8h,0c0h,0c8h,0d0h,0d8h,0e0h,0e8h,0f0h,0f8h,078h,070h,068h,060h	; a3d0  ............xph`
	defb 058h,050h,040h,040h,038h,030h,028h,020h,018h,010h,008h,000h,000h,000h,000h,000h	; a3e0  XP@@80( ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0f8h,0f0h,0e8h,0e0h	; a3f0  ................
	defb 0d8h,0d0h,0c8h,0c0h,0b8h,0b0h,0a8h,0a0h,098h,090h,088h,080h,078h,070h,068h,060h	; a400  ............xph`
	defb 058h,050h,048h,040h,038h,030h,028h,020h,018h,010h,008h,000h,000h,005h,00ah,010h	; a410  XPH@80( ........
	defb 015h,01ah,020h,025h,030h,035h,03ah,040h,045h,04ah,050h,055h,060h,065h,06ah,065h	; a420  .. %05:@EJPU`eje
	defb 06ah,070h,075h,07ah,07fh,070h,060h,050h,040h,030h,020h,010h,080h,080h,080h,080h	; a430  jpuz.p`P@0 .....
	defb 080h,080h,080h,080h,000h,000h,000h,000h,000h,000h,000h,000h,080h,080h,080h,080h	; a440  ................
	defb 080h,080h,080h,080h,000h,000h,000h,000h,000h,000h,000h,000h,000h,00ah,015h,020h	; a450  ...............
	defb 02ah,035h,040h,04ah,055h,060h,06ah,075h,07fh,060h,040h,020h,000h,0e0h,0c0h,0a0h	; a460  *5@JU`ju.`@ ....
	defb 080h,08ah,095h,0a0h,0aah,0b5h,0c0h,0cah,0d5h,0e0h,0eah,0f5h,080h,080h,080h,080h	; a470  ................
	defb 080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,07fh,07fh,07fh,07fh	; a480  ................
	defb 07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh	; a490  ................
	defb 07fh,07fh,07fh,07fh,080h,080h,080h,080h,080h,080h,080h,080h,07fh,07fh,07fh,07fh	; a4a0  ................
	defb 07fh,07fh,07fh,07fh,080h,080h,080h,080h,080h,080h,080h,080h,000h,07fh,000h,080h	; a4b0  ................
	defb 0a0h,0c0h,0d8h,0f0h,008h,020h,030h,040h,050h,060h,070h,078h,07ch,07fh,07ch,078h	; a4c0  ..... 0@P`px|.|x
	defb 070h,060h,050h,040h,030h,020h,008h,0f0h,0d8h,0c0h,0a0h,080h,02ah,065h,047h,065h	; a4d0  p`P@0 ......*eGe
	defb 066h,065h,07ch,065h,09eh,065h,0adh,065h,0b7h,065h,0c1h,065h,0d0h,065h,0e1h,065h	; a4e0  fe|e.e.e.e.e.e.e
	defb 0f8h,065h,0fdh,065h,002h,066h,01fh,066h,02eh,066h,031h,066h,03fh,066h,060h,066h	; a4f0  .e.e.f.f.f1f?f`f
	defb 06ch,066h,082h,066h,0aah,066h,01eh,067h,093h,067h,0bah,067h,06eh,068h,06eh,068h	; a500  lf.f.f.g.g.gnhnh
	defb 03fh,066h,06eh,068h,06eh,068h,0ech,067h,0f6h,067h,00ah,068h,01eh,068h,032h,068h	; a510  ?fnhnh.g.g.h.h2h
	defb 046h,068h,05bh,068h,06eh,068h,06eh,068h,06eh,068h,023h,014h,050h,001h,000h,060h	; a520  Fh[hnhnhnh#.P..`
	defb 001h,000h,070h,001h,000h,080h,001h,000h,090h,001h,000h,0a0h,001h,000h,0b0h,001h	; a530  ..p.............
	defb 000h,0c0h,001h,000h,026h,000h,0ffh,018h,080h,000h,01ch,0a0h,000h,013h,0e0h,000h	; a540  ....&...........
	defb 01ah,080h,000h,022h,000h,021h,011h,080h,000h,01ah,0a0h,000h,013h,0b0h,000h,01ch	; a550  ...".!..........
	defb 090h,000h,017h,080h,000h,0ffh,01fh,091h,070h,018h,0a1h,045h,010h,0c1h,000h,022h	; a560  ........p..E..."
	defb 012h,0b1h,018h,015h,0a1h,030h,01fh,091h,050h,081h,080h,0ffh,0d7h,033h,022h,000h	; a570  .....0..P....3".
	defb 021h,010h,0f2h,055h,01fh,0f3h,055h,01dh,0f4h,055h,01ah,0d5h,055h,022h,01fh,0b5h	; a580  !..U..U..U..U"..
	defb 055h,0a5h,055h,095h,055h,021h,0c0h,000h,000h,0feh,007h,095h,065h,0ffh,022h,010h	; a590  U.U.U!......e.".
	defb 0e0h,005h,015h,0b0h,005h,019h,0b0h,000h,0feh,007h,09eh,065h,0ffh,010h,0b0h,000h	; a5a0  ...........e....
	defb 012h,0f0h,000h,010h,0c0h,000h,0ffh,010h,0f0h,005h,01fh,0f2h,055h,000h,0f2h,005h	; a5b0  ............U...
	defb 0ffh,080h,08ah,0a0h,091h,0c0h,08dh,023h,000h,021h,0e0h,075h,0d0h,077h,0d0h,07ah	; a5c0  .......#.!.u.w.z
	defb 0c0h,07fh,0c0h,084h,0b0h,08ch,0b0h,093h,0a0h,09bh,0a0h,0a5h,090h,0b0h,090h,0c0h	; a5d0  ................
	defb 0ffh,01fh,0f0h,000h,000h,01ch,0f0h,000h,000h,019h,0f0h,000h,000h,016h,0f0h,000h	; a5e0  ................
	defb 013h,0f0h,000h,023h,010h,0f0h,000h,0ffh,0f2h,0e8h,0a1h,000h,0ffh,0f3h,030h,0a1h	; a5f0  ...#..........0.
	defb 030h,0ffh,023h,012h,0f0h,021h,000h,0e0h,021h,000h,0c0h,021h,000h,0a0h,021h,000h	; a600  0.#..!..!..!..!.
	defb 090h,021h,000h,080h,021h,000h,070h,021h,000h,060h,021h,000h,050h,021h,0ffh,021h	; a610  .!..!.p!.`!.P!.!
	defb 0b0h,050h,022h,000h,021h,0a0h,05dh,02dh,000h,0feh,008h,01fh,066h,0ffh,0a0h,050h	; a620  .P".!.]-....f..P
	defb 0ffh,024h,091h,01dh,090h,0d5h,090h,0a9h,090h,08eh,0feh,002h,031h,066h,0ffh,024h	; a630  .$..........1f.$
	defb 082h,000h,0f1h,000h,0e0h,07fh,000h,0d1h,000h,0c0h,07fh,000h,0b1h,000h,0a0h,07fh	; a640  ................
	defb 000h,091h,000h,080h,07fh,000h,071h,000h,060h,07fh,000h,051h,000h,027h,000h,0ffh	; a650  ......q.`..Q.'..
	defb 023h,090h,087h,080h,078h,090h,06dh,0feh,003h,060h,066h,0ffh,0d8h,0e8h,001h,000h	; a660  #...x.m..`f.....
	defb 000h,013h,001h,000h,000h,023h,001h,000h,000h,013h,001h,031h,031h,031h,0feh,0ffh	; a670  .....#.....111..
	defb 06ch,066h,0d8h,0fdh,033h,0e3h,021h,000h,021h,0e4h,070h,080h,090h,0c3h,0e3h,007h	; a680  lf..3.!.!.p.....
	defb 0c9h,0d2h,0fch,033h,0e0h,020h,0c2h,020h,0c2h,0d8h,0fdh,033h,0e3h,021h,0cdh,001h	; a690  ...3. . ...3.!..
	defb 0c7h,0e4h,091h,0e3h,001h,011h,0feh,0ffh,082h,066h,0e9h,0d7h,0fbh,023h,0e1h,090h	; a6a0  .........f...#..
	defb 070h,092h,020h,040h,070h,020h,040h,020h,000h,0e2h,091h,0e1h,001h,041h,020h,000h	; a6b0  p. @p @ .....A .
	defb 0e2h,091h,0e1h,041h,020h,000h,0e2h,091h,091h,040h,070h,093h,071h,097h,090h,0e1h	; a6c0  ...A ....@p.q...
	defb 000h,023h,001h,045h,041h,071h,095h,0e0h,001h,0e1h,072h,090h,042h,070h,020h,040h	; a6d0  .#.EAq....r.Bp @
	defb 020h,000h,021h,041h,073h,041h,071h,095h,0e0h,001h,022h,040h,002h,020h,020h,000h	; a6e0   .!AsAq..."@.  .
	defb 0e1h,090h,0e0h,000h,0e1h,071h,040h,070h,097h,0e8h,000h,000h,000h,000h,013h,000h	; a6f0  .....q@p........
	defb 000h,000h,000h,033h,000h,000h,000h,000h,023h,000h,000h,000h,000h,033h,0e9h,0fah	; a700  ...3....#....3..
	defb 022h,0e3h,09fh,0e2h,00fh,0e3h,0bdh,040h,070h,09fh,0feh,0ffh,0aah,066h,0d7h,0fbh	; a710  "......@p....f..
	defb 033h,0e1h,040h,020h,042h,0e2h,090h,0b0h,0e1h,020h,0e2h,090h,0b0h,090h,070h,041h	; a720  3.@ B.... ....pA
	defb 001h,0e3h,041h,0e2h,041h,021h,001h,0e3h,001h,0e2h,001h,0e3h,091h,071h,0e4h,091h	; a730  ..A.A!.......q..
	defb 0e3h,091h,041h,091h,0feh,002h,03eh,067h,0e4h,071h,0e3h,071h,021h,071h,0e4h,091h	; a740  ..A...>g.q.q!q..
	defb 0e3h,091h,041h,091h,0feh,003h,04eh,067h,0e4h,071h,0e3h,071h,021h,071h,0e4h,091h	; a750  ..A...Ng.q.q!q..
	defb 0e3h,091h,041h,091h,0e4h,051h,0e3h,051h,001h,051h,0e4h,071h,0e3h,071h,021h,0e2h	; a760  ..A..Q.Q.Q.q.q!.
	defb 001h,0e4h,091h,0e3h,091h,041h,091h,0feh,002h,071h,067h,0fdh,033h,0e4h,091h,090h	; a770  .....A...qg.3...
	defb 090h,0e3h,021h,001h,0e4h,091h,090h,090h,0e3h,041h,021h,0feh,006h,07bh,067h,0feh	; a780  ..!......A!..{g.
	defb 0ffh,01eh,067h,0e9h,0d3h,0fah,000h,0e0h,090h,0c0h,0feh,00ch,093h,067h,0c0h,0d5h	; a790  ..g..........g..
	defb 0f9h,024h,0e2h,0c5h,021h,020h,000h,0feh,018h,0a4h,067h,041h,040h,020h,0feh,007h	; a7a0  .$..! ....gA@ ..
	defb 0abh,067h,040h,070h,040h,030h,0feh,0ffh,0a4h,067h,0d3h,0fah,000h,0e0h,0c1h,0feh	; a7b0  .g@p@0...g......
	defb 00ch,0bah,067h,0c0h,0dah,0fch,022h,0e4h,090h,0e3h,000h,010h,020h,0c1h,000h,0c8h	; a7c0  ..g..."..... ...
	defb 0feh,003h,0c4h,067h,0e4h,090h,0e3h,000h,020h,040h,0c1h,020h,0c3h,0d5h,0fbh,037h	; a7d0  ...g.... @. ...7
	defb 0e4h,071h,070h,060h,071h,070h,060h,071h,0feh,0ffh,0c4h,067h,021h,013h,0e1h,055h	; a7e0  .qp`qp`q...g!..U
	defb 022h,000h,015h,0e1h,088h,0ffh,0e9h,0d8h,0fbh,033h,0e1h,090h,070h,092h,020h,040h	; a7f0  "........3..p. @
	defb 070h,020h,040h,020h,000h,0e2h,094h,0c3h,0c3h,0ffh,0d8h,0fbh,033h,0e1h,040h,020h	; a800  p @ ........3.@
	defb 042h,0e2h,090h,0b0h,0e1h,020h,0e2h,090h,0b0h,090h,070h,044h,0c7h,0ffh,0d1h,0fah	; a810  B.... ....pD....
	defb 033h,0e2h,0c0h,0d8h,090h,070h,092h,020h,040h,070h,020h,040h,020h,000h,0e3h,094h	; a820  3....p. @p @ ...
	defb 0c7h,0ffh,0e9h,0d8h,0fbh,033h,0e1h,090h,070h,092h,020h,040h,070h,0d9h,020h,040h	; a830  .....3..p. @p. @
	defb 0dah,020h,000h,0e2h,094h,0ffh,0d8h,0fbh,033h,0e1h,040h,020h,042h,0e2h,090h,0b0h	; a840  . ......3.@ B...
	defb 0e1h,020h,0d9h,0e2h,090h,0b0h,0dah,090h,070h,044h,0ffh,0d8h,0fch,033h,0e4h,091h	; a850  . ......pD...3..
	defb 0e3h,091h,020h,041h,070h,0d9h,020h,040h,0dah,020h,000h,0e4h,094h,0ffh,0ffh,0feh	; a860  .. Ap. @. ......
	defb 001h,0f8h,023h,0e9h,008h,0eah,00dh,0dbh,002h,0ebh,031h,080h,0d3h,021h,000h,021h	; a870  ..#.......1..!.!
	defb 0d4h,070h,080h,090h,0ech,0eah,002h,091h,0eah,00dh,0c1h,0ebh,002h,070h,0d3h,007h	; a880  .p...........p..
	defb 0ech,0eah,001h,005h,0e9h,002h,0f8h,005h,0eah,002h,0d4h,0b0h,0a0h,090h,080h,0eah	; a890  ................
	defb 003h,070h,060h,050h,040h,030h,020h,010h,000h,0eah,004h,0d5h,0b0h,0a0h,090h,080h	; a8a0  .p`P@0 .........
	defb 070h,060h,050h,040h,030h,020h,010h,000h,0e9h,008h,0eah,00dh,0f8h,023h,0ebh,021h	; a8b0  p`P@0 .......#.!
	defb 080h,0d3h,021h,0ech,0eah,001h,021h,0eah,00dh,0ebh,021h,080h,0cbh,001h,0ech,0eah	; a8c0  ..!...!...!.....
	defb 001h,001h,0eah,00dh,0dbh,003h,0ebh,021h,080h,0c5h,0d4h,091h,0d3h,001h,011h,0fdh	; a8d0  .......!........
	defb 06fh,068h,0feh,004h,0f8h,005h,0e9h,008h,0d0h,081h,080h,080h,0feh,004h,0d1h,073h	; a8e0  oh.............s
	defb 0feh,004h,0d0h,081h,080h,080h,0feh,004h,0d1h,083h,0feh,004h,0d0h,081h,080h,080h	; a8f0  ................
	defb 0feh,004h,0d1h,075h,091h,091h,091h,0fdh,0e2h,068h,0feh,001h,0f8h,00bh,0e9h,008h	; a900  ...u.....h......
	defb 0eah,00ah,0dbh,002h,0ebh,031h,080h,0d2h,021h,000h,021h,0d3h,070h,080h,090h,0ech	; a910  .....1..!.!.p...
	defb 0eah,001h,091h,0eah,00ah,0c1h,0ebh,002h,070h,0d2h,007h,0ech,0eah,001h,003h,0c5h	; a920  ........p.......
	defb 0e9h,002h,0f8h,01dh,0eah,009h,0ddh,034h,032h,0d2h,093h,093h,0e9h,008h,0eah,00ah	; a930  .......42.......
	defb 0f8h,00bh,0ebh,021h,080h,0d2h,021h,0ech,0eah,001h,021h,0eah,00ah,0ebh,021h,080h	; a940  ...!..!...!...!.
	defb 0cbh,001h,0ech,0eah,001h,001h,0eah,00ah,0dbh,003h,0ebh,031h,080h,0c5h,0d3h,091h	; a950  ...........1....
	defb 0d2h,001h,011h,0fdh,00ah,069h,0feh,001h,0f8h,00bh,0e9h,008h,0eah,00ah,0dbh,002h	; a960  .....i..........
	defb 0ebh,031h,080h,0d3h,091h,090h,091h,020h,030h,040h,0ech,0eah,001h,041h,0eah,00ah	; a970  .1..... 0@...A..
	defb 0c1h,0ebh,002h,070h,077h,0ech,0eah,001h,071h,0ddh,027h,032h,0d6h,005h,004h,0eah	; a980  ...pw...q.'2....
	defb 008h,020h,030h,043h,0d6h,009h,007h,071h,0e9h,002h,0f8h,01dh,0d8h,0eah,009h,0ddh	; a990  . 0C...q........
	defb 034h,032h,0d1h,023h,023h,0e9h,008h,0eah,00ah,0f8h,00bh,0d6h,005h,003h,0ebh,021h	; a9a0  42.##..........!
	defb 080h,0d3h,091h,0ech,0eah,001h,091h,0f8h,00dh,0eah,008h,0ebh,061h,080h,0c1h,0d3h	; a9b0  ............a...
	defb 090h,090h,0ech,0eah,001h,091h,0c5h,0f8h,00bh,0eah,00ah,0ebh,021h,080h,071h,0ech	; a9c0  ............!.q.
	defb 0eah,001h,071h,0f8h,00dh,0eah,008h,0ebh,061h,080h,0c1h,0d3h,070h,070h,0c1h,0d8h	; a9d0  ..q.....a...pp..
	defb 0f8h,00bh,0eah,00ah,0dbh,003h,0ebh,021h,080h,0d3h,041h,071h,081h,0fdh,066h,069h	; a9e0  .......!..Aq..fi
	defb 0feh,001h,0eeh,001h,0f8h,00bh,0e9h,008h,0eah,003h,0dbh,003h,0ebh,001h,010h,0d2h	; a9f0  ................
	defb 022h,000h,021h,0d3h,070h,080h,0eah,001h,0c4h,0d2h,006h,0c1h,0efh,0dbh,002h,0ddh	; aa00  ".!.p...........
	defb 037h,032h,0d6h,005h,004h,0f8h,00dh,0eah,009h,0d3h,070h,080h,093h,0d6h,009h,007h	; aa10  72........p.....
	defb 0d2h,003h,0eah,009h,0ebh,061h,080h,0d6h,009h,004h,0d2h,021h,0ech,0eah,002h,0e9h	; aa20  .....a.....!....
	defb 002h,010h,000h,0d3h,0b0h,0a0h,090h,080h,070h,060h,0e9h,008h,0ebh,061h,080h,0eah	; aa30  ........p`...a..
	defb 009h,0c1h,0d3h,020h,020h,0ech,0eah,001h,021h,0ebh,061h,080h,0c5h,0eah,009h,0d2h	; aa40  ...  ...!.a.....
	defb 001h,0ech,0eah,002h,0e9h,002h,0d3h,0b0h,0a0h,090h,080h,070h,060h,050h,040h,0e9h	; aa50  ...........p`P@.
	defb 008h,0ebh,061h,080h,0eah,009h,0c1h,0d3h,000h,000h,0eah,00ah,0dch,0d8h,0dbh,003h	; aa60  ..a.............
	defb 0ebh,031h,080h,0d3h,0c1h,041h,041h,041h,0fdh,0f0h,069h,0feh,001h,0eeh,001h,0f8h	; aa70  .1...AAA..i.....
	defb 00bh,0e9h,007h,0eah,006h,0edh,005h,0ebh,081h,010h,0d2h,041h,020h,042h,0d3h,090h	; aa80  ...........A B..
	defb 0b0h,0d2h,040h,0d3h,090h,0b0h,090h,070h,041h,070h,0feh,004h,0f8h,005h,0d0h,050h	; aa90  ..@....pAp.....P
	defb 050h,050h,050h,081h,050h,050h,050h,050h,081h,081h,081h,0feh,001h,0f8h,00dh,0eah	; aaa0  PPP.PPPP........
	defb 006h,0dbh,001h,0ebh,031h,070h,0d3h,091h,090h,090h,0d2h,001h,0d3h,091h,0fbh,002h	; aab0  ....1p..........
	defb 0b6h,06ah,071h,070h,070h,0b1h,071h,0fbh,002h,0c2h,06ah,091h,090h,090h,0d2h,001h	; aac0  .jqpp.q...j.....
	defb 0d3h,091h,0fbh,002h,0cbh,06ah,071h,070h,070h,0b1h,071h,091h,090h,090h,0d2h,001h	; aad0  .....jqpp.q.....
	defb 0d3h,091h,051h,050h,050h,091h,051h,071h,070h,070h,0b1h,071h,091h,090h,090h,0d2h	; aae0  ..QPP.Qqpp.q....
	defb 001h,0d3h,091h,0fbh,002h,0ech,06ah,0feh,004h,0e9h,007h,0f8h,005h,081h,080h,080h	; aaf0  ......j.........
	defb 053h,081h,080h,080h,073h,081h,080h,080h,063h,081h,080h,080h,073h,0feh,001h,0d6h	; ab00  S...s...c...s...
	defb 008h,003h,0f8h,003h,0eah,009h,0edh,003h,0ebh,082h,050h,0d3h,04fh,07fh,07fh,04bh	; ab10  ..........P.O..K
	defb 0ech,0d8h,0eah,002h,043h,0fdh,07bh,06ah,0feh,001h,0f8h,00bh,0f2h,020h,0f1h,052h	; ab20  ....C.{j..... .R
	defb 0e9h,007h,0eah,00ah,0dbh,002h,0ebh,011h,032h,0d6h,003h,001h,0d2h,090h,070h,092h	; ab30  ........2.....p.
	defb 0d6h,003h,002h,020h,040h,070h,020h,040h,020h,000h,0d3h,091h,0d2h,001h,041h,020h	; ab40  ... @p @ .....A
	defb 000h,0d3h,091h,0d2h,041h,020h,000h,0d3h,091h,091h,040h,070h,0d6h,002h,002h,0ebh	; ab50  ....A ....@p....
	defb 011h,050h,093h,071h,095h,0ech,0eah,002h,091h,0ebh,011h,050h,0eah,00ah,090h,0d2h	; ab60  .P.q.......P....
	defb 000h,023h,001h,045h,041h,071h,095h,0d1h,001h,0d2h,072h,090h,042h,070h,020h,040h	; ab70  .#.EAq....r.Bp @
	defb 020h,000h,021h,041h,073h,041h,071h,095h,0d1h,001h,022h,040h,002h,020h,020h,000h	; ab80   .!AsAq..."@.  .
	defb 0d2h,090h,0d1h,000h,0d2h,071h,040h,070h,095h,0ech,0eah,002h,091h,0feh,001h,0e9h	; ab90  .....q@p........
	defb 007h,0f8h,007h,0eah,007h,0d6h,008h,002h,0ebh,002h,023h,0d2h,041h,020h,000h,021h	; aba0  ..........#.A .!
	defb 000h,0d3h,090h,0d2h,001h,0d3h,090h,070h,090h,070h,041h,0fbh,002h,0a3h,06bh,0f8h	; abb0  .......p.pA...k.
	defb 003h,0edh,003h,0ebh,082h,050h,0eah,00ah,0d6h,006h,003h,0d3h,09fh,0d2h,00fh,0d3h	; abc0  .....P..........
	defb 0bdh,040h,070h,09bh,0e9h,001h,0f8h,00ah,0ebh,001h,010h,0eah,004h,0d2h,090h,080h	; abd0  .@p.............
	defb 070h,060h,050h,040h,030h,020h,010h,000h,0d3h,0b0h,0a0h,090h,080h,0eah,005h,070h	; abe0  p`P@0 .........p
	defb 060h,050h,040h,030h,020h,010h,0eah,006h,000h,0d4h,0b0h,0a0h,090h,080h,070h,060h	; abf0  `P@0 .........p`
	defb 0d8h,0fdh,028h,06bh,0feh,001h,0f8h,05ch,0e9h,007h,0eah,00fh,0dbh,001h,0ebh,061h	; ac00  ..(k...\.......a
	defb 071h,0d4h,0c7h,0c7h,040h,041h,041h,0d5h,090h,0d4h,020h,040h,001h,0d3h,001h,0d4h	; ac10  q...@AA... @....
	defb 0b1h,0d3h,0b1h,0d4h,090h,090h,0c0h,090h,0c0h,020h,040h,070h,090h,090h,0c0h,0d3h	; ac20  ......... @p....
	defb 020h,0c0h,000h,0d4h,090h,040h,070h,070h,0c0h,070h,0c0h,020h,040h,070h,070h,070h	; ac30   ....@pp.p. @ppp
	defb 0c0h,0d3h,020h,0c0h,000h,0d4h,0b0h,070h,090h,090h,0c0h,090h,0c0h,020h,040h,070h	; ac40  .. ....p..... @p
	defb 0fbh,002h,048h,06ch,070h,070h,0c0h,070h,0c0h,020h,040h,070h,090h,090h,0c0h,090h	; ac50  ..Hlpp.p. @p....
	defb 0c0h,040h,070h,090h,050h,050h,0c0h,050h,0c0h,000h,050h,090h,070h,070h,0c0h,070h	; ac60  .@p.PP.P..P.pp.p
	defb 0c0h,020h,070h,0b0h,090h,090h,0c0h,090h,0c0h,020h,040h,070h,090h,090h,0c0h,0d3h	; ac70  . p...... @p....
	defb 020h,0c0h,000h,0d4h,0b0h,070h,0feh,001h,0f8h,023h,0eah,00dh,0ebh,051h,070h,0e9h	; ac80   ....p...#...Qp.
	defb 007h,0d5h,090h,090h,0ech,0eah,003h,090h,0ebh,051h,070h,0eah,00dh,090h,0d4h,021h	; ac90  .........Qp....!
	defb 001h,0d5h,090h,090h,0ech,0eah,003h,090h,0ebh,051h,070h,0eah,00dh,090h,0d4h,041h	; aca0  .........Qp....A
	defb 021h,0fbh,006h,091h,06ch,0fdh,004h,06ch,0feh,001h,0f8h,00bh,0e9h,007h,0eah,009h	; acb0  !...l..l........
	defb 0dbh,002h,0ebh,011h,032h,0d2h,0d6h,002h,003h,040h,020h,042h,0d3h,090h,0b0h,0d2h	; acc0  ....2....@ B....
	defb 040h,0d3h,090h,0b0h,090h,070h,041h,071h,0b1h,090h,070h,041h,0f8h,002h,0b1h,090h	; acd0  @....pAq..pA....
	defb 070h,041h,0f8h,00bh,041h,0d4h,0b0h,0d3h,020h,0f8h,00bh,0eah,00ah,0ebh,011h,050h	; ace0  pA..A... ......P
	defb 043h,021h,045h,0ech,0eah,001h,041h,0eah,00ah,0ebh,011h,050h,040h,070h,093h,071h	; acf0  C!E...A....P@p.q
	defb 0b5h,091h,0d2h,021h,045h,071h,0d2h,022h,0d2h,040h,0d3h,0b2h,0d2h,020h,0d3h,090h	; ad00  ...!Eq.".@... ..
	defb 0b0h,090h,070h,091h,0b1h,0d2h,023h,0d3h,0b1h,0d2h,021h,045h,071h,092h,0b0h,072h	; ad10  ..p...#...!Eq..r
	defb 090h,090h,070h,040h,070h,041h,0d3h,0b0h,0d2h,020h,045h,0ech,0eah,001h,041h,0feh	; ad20  ..p@pA... E...A.
	defb 001h,0e9h,007h,0eeh,001h,0f8h,007h,0eah,004h,0c0h,0ebh,007h,040h,0d2h,041h,020h	; ad30  ............@.A
	defb 000h,021h,000h,0d3h,090h,0d2h,001h,0d3h,090h,070h,090h,070h,041h,0d2h,041h,020h	; ad40  .!.......p.pA.A
	defb 000h,021h,000h,0d3h,090h,0d2h,001h,0d3h,090h,070h,090h,070h,040h,0eah,008h,0d6h	; ad50  .!.......p.p@...
	defb 008h,002h,0ddh,026h,032h,0d2h,091h,070h,040h,071h,040h,020h,041h,020h,000h,020h	; ad60  ...&2..p@q@ A .
	defb 000h,0d3h,091h,0fbh,003h,065h,06dh,0d2h,091h,070h,040h,071h,040h,020h,041h,020h	; ad70  .....em..p@q@ A
	defb 000h,0e9h,001h,0eah,004h,0ebh,001h,010h,0d2h,020h,010h,000h,0d3h,0b0h,0a0h,090h	; ad80  ......... ......
	defb 080h,070h,060h,050h,040h,030h,020h,010h,0eah,005h,000h,0d4h,0b0h,0a0h,090h,080h	; ad90  .p`P@0 .........
	defb 070h,060h,0eah,006h,050h,040h,030h,020h,010h,000h,0d4h,0b0h,0fdh,0b8h,06ch,0feh	; ada0  p`..P@0 ......l.
	defb 001h,0eeh,001h,0f8h,00bh,0f2h,020h,0f1h,052h,0e9h,007h,0eah,006h,0edh,005h,0ebh	; adb0  ...... .R.......
	defb 081h,010h,0d2h,091h,070h,092h,020h,040h,070h,020h,040h,020h,000h,0d3h,091h,0d2h	; adc0  ....p. @p @ ....
	defb 001h,041h,020h,000h,0d3h,091h,0d2h,041h,020h,000h,0d3h,091h,091h,040h,070h,093h	; add0  .A ....A ....@p.
	defb 071h,097h,090h,0d2h,000h,023h,001h,045h,041h,071h,095h,0d1h,001h,0d2h,072h,090h	; ade0  q....#.EAq....r.
	defb 042h,070h,020h,040h,020h,000h,021h,041h,073h,041h,071h,095h,0d1h,001h,022h,040h	; adf0  Bp @ .!AsAq..."@
	defb 002h,020h,020h,000h,0d2h,090h,0d1h,000h,0d2h,071h,040h,070h,093h,0ech,0eah,001h	; ae00  .  ......q@p....
	defb 092h,0feh,001h,0f8h,05ch,0eah,00ch,0ebh,051h,070h,0e9h,007h,0d4h,090h,090h,0ech	; ae10  ....\...Qp......
	defb 0eah,003h,090h,0ebh,051h,070h,0eah,00ch,090h,0d3h,021h,001h,0d4h,090h,090h,0ech	; ae20  ....Qp....!.....
	defb 0eah,003h,090h,0ebh,051h,070h,0eah,00ch,090h,0d3h,041h,021h,0fbh,006h,01ch,06eh	; ae30  ....Qp....A!...n
	defb 0fdh,0afh,06dh,0feh,001h,0f8h,023h,0e9h,006h,0eah,00dh,0ebh,041h,080h,0d5h,091h	; ae40  ..m...#.....A...
	defb 0d4h,001h,011h,021h,0ech,0eah,001h,021h,0ebh,031h,080h,0eah,00dh,0c1h,001h,0ddh	; ae50  ...!...!.1......
	defb 006h,032h,0f8h,00ah,0eah,005h,0d2h,020h,0d1h,020h,020h,0d2h,020h,0eah,006h,0d2h	; ae60  .2..... .  . ...
	defb 020h,0d1h,020h,020h,0d2h,020h,0eah,007h,0d2h,020h,0d1h,020h,020h,0d2h,020h,0eah	; ae70   .  . ... .  . .
	defb 008h,0d2h,020h,0d1h,020h,020h,0d2h,020h,0d1h,021h,0fbh,002h,043h,06eh,0eah,00dh	; ae80  .. .  . .!..Cn..
	defb 0f8h,023h,0ebh,041h,080h,0d5h,091h,0d4h,001h,021h,041h,0ech,0eah,001h,041h,0ebh	; ae90  .#.A.....!A...A.
	defb 031h,080h,0eah,00dh,0c1h,021h,0f8h,00ah,0ddh,006h,032h,0eah,005h,0d2h,040h,0d1h	; aea0  1....!....2...@.
	defb 040h,040h,0d2h,040h,0eah,007h,0d2h,040h,0d1h,040h,040h,0d2h,040h,0eah,00dh,0dbh	; aeb0  @@.@...@.@@.@...
	defb 002h,0ebh,009h,082h,0f8h,023h,0d5h,071h,070h,060h,071h,070h,060h,071h,0d8h,0fdh	; aec0  .....#.qp`qp`q..
	defb 043h,06eh,0feh,001h,0f8h,05ch,0e9h,006h,0eah,00bh,0ebh,041h,080h,0d4h,091h,0d3h	; aed0  Cn...\.....A....
	defb 001h,011h,021h,0ech,0eah,001h,021h,0ebh,031h,080h,0eah,00bh,0c1h,0d3h,001h,0ech	; aee0  ..!...!.1.......
	defb 0eah,001h,001h,0cbh,0f8h,005h,0e9h,001h,0eah,003h,0d3h,090h,080h,070h,060h,050h	; aef0  .............p`P
	defb 040h,030h,020h,010h,000h,0eah,004h,0d4h,0b0h,0a0h,090h,080h,070h,060h,050h,040h	; af00  @0 .........p`P@
	defb 030h,020h,010h,000h,0d5h,0b0h,0a0h,0fbh,002h,0d2h,06eh,0f8h,05ch,0e9h,006h,0eah	; af10  0 ........n.\...
	defb 00bh,0ebh,041h,080h,0d4h,091h,0d3h,001h,021h,041h,0ech,0eah,001h,041h,0eah,00bh	; af20  ..A.....!A...A..
	defb 0ebh,031h,080h,0c1h,021h,0ech,0eah,001h,021h,0eah,00dh,0dbh,002h,0ebh,009h,096h	; af30  .1..!...!.......
	defb 0c5h,0d4h,071h,070h,060h,071h,070h,060h,071h,0d8h,0fdh,0d2h,06eh,0feh,001h,0e9h	; af40  ..qp`qp`q...n...
	defb 006h,0eah,007h,0ebh,000h,0f0h,0f8h,011h,0d2h,0c5h,0feh,001h,0f8h,00bh,0e9h,006h	; af50  ................
	defb 0d6h,002h,002h,0eah,009h,0ddh,025h,042h,0d2h,021h,020h,000h,0fbh,010h,068h,06fh	; af60  ......%B.! ...ho
	defb 041h,040h,020h,0fbh,007h,070h,06fh,040h,070h,040h,030h,0fdh,05ah,06fh,0feh,001h	; af70  A@ ..po@p@0.Zo..
	defb 0f8h,017h,0e9h,006h,0c5h,0d6h,014h,004h,0f1h,011h,0eah,005h,0ebh,003h,020h,0d2h	; af80  .............. .
	defb 0c3h,002h,0ech,0eah,003h,021h,0d8h,0eah,003h,021h,0eah,004h,023h,0eah,005h,021h	; af90  .....!...!..#..!
	defb 0eah,006h,021h,0eah,005h,021h,0eah,003h,021h,0eah,002h,023h,0eah,001h,024h,0c3h	; afa0  ..!..!..!..#..$.
	defb 0eah,005h,0d6h,014h,004h,0ebh,003h,020h,0d2h,002h,0ech,0eah,003h,021h,0d8h,0eah	; afb0  ....... .....!..
	defb 003h,021h,0eah,004h,023h,0eah,005h,021h,0eah,006h,021h,0eah,005h,021h,0eah,003h	; afc0  .!..#..!..!..!..
	defb 021h,0eah,002h,023h,0eah,001h,024h,0c3h,0eah,005h,0d6h,014h,004h,0ebh,003h,020h	; afd0  !..#..$........
	defb 022h,0ech,0eah,003h,041h,0d8h,0eah,003h,041h,0eah,004h,043h,0eah,005h,041h,0eah	; afe0  "...A...A..C..A.
	defb 006h,041h,0eah,005h,041h,0eah,003h,041h,0eah,002h,043h,0eah,001h,044h,0fdh,085h	; aff0  .A..A..A..C..D..
	defb 06fh,0feh,001h,0e9h,006h,0eah,007h,0ebh,000h,0f0h,0f8h,011h,0d2h,0c5h,0feh,001h	; b000  o...............
	defb 0f8h,00dh,0e9h,006h,0d6h,002h,002h,0eah,009h,0ddh,025h,042h,0d3h,091h,090h,070h	; b010  ..........%B...p
	defb 0fbh,010h,01ch,070h,0b1h,0b0h,090h,0fbh,007h,024h,070h,0b0h,0d2h,020h,0d3h,0b0h	; b020  ...p.....$p.. ..
	defb 0b0h,0fdh,00eh,070h,0feh,001h,0f8h,00bh,0f2h,015h,0f1h,053h,0e9h,008h,0eah,00bh	; b030  ...p.......S....
	defb 0ddh,046h,032h,0d6h,002h,004h,0d2h,090h,070h,092h,020h,040h,070h,020h,040h,020h	; b040  .F2.....p. @p @
	defb 000h,0ebh,017h,090h,0d3h,094h,0ech,0d8h,0eah,001h,091h,0c1h,0ffh,0feh,001h,0eeh	; b050  ................
	defb 001h,0f8h,00bh,0f2h,015h,0f1h,052h,0e9h,008h,0eah,007h,0ebh,001h,010h,0d2h,091h	; b060  ......R.........
	defb 070h,092h,020h,040h,070h,020h,040h,020h,000h,0ebh,017h,090h,0d3h,093h,0ech,0d8h	; b070  p. @p @ ........
	defb 0eah,001h,091h,0c1h,0ffh,0feh,001h,0f8h,023h,0e9h,008h,0eah,00bh,0ebh,025h,000h	; b080  ........#.....%.
	defb 0d4h,090h,070h,092h,020h,040h,070h,020h,040h,020h,000h,0eah,00ch,0d5h,096h,0c1h	; b090  ..p. @p @ ......
	defb 0ffh,0feh,001h,0f8h,002h,0e9h,008h,0eah,00ah,0ddh,046h,032h,0d6h,002h,003h,0d2h	; b0a0  ..........F2....
	defb 040h,020h,042h,0d3h,090h,0b0h,0d2h,020h,0d3h,090h,0b0h,090h,070h,0ebh,017h,090h	; b0b0  @ B.... ....p...
	defb 044h,0ech,0d8h,0eah,001h,041h,0c1h,0ffh,0feh,001h,0eeh,001h,0f8h,002h,0e9h,008h	; b0c0  D....A..........
	defb 0eah,005h,0ebh,001h,010h,0d2h,041h,020h,042h,0d3h,090h,0b0h,0d2h,020h,0d3h,090h	; b0d0  ......A B.... ..
	defb 0b0h,090h,070h,0ebh,017h,090h,043h,0ech,0d8h,0eah,001h,041h,0c1h,0ffh,0feh,001h	; b0e0  ..p...C....A....
	defb 0f8h,00bh,0f2h,015h,0f1h,053h,0e9h,008h,0eah,00bh,0ddh,046h,032h,0d6h,002h,004h	; b0f0  .....S.....F2...
	defb 0d2h,090h,070h,092h,020h,040h,070h,0e9h,009h,020h,040h,0e9h,00ah,020h,000h,0edh	; b100  ..p. @p.. @.. ..
	defb 009h,0ebh,087h,090h,0d6h,018h,004h,0d3h,093h,0ech,0d8h,0eah,001h,091h,0ffh,0feh	; b110  ................
	defb 001h,0eeh,001h,0f8h,00bh,0f2h,015h,0f1h,053h,0e9h,008h,0eah,006h,0ebh,001h,010h	; b120  ........S.......
	defb 0d2h,091h,070h,092h,020h,040h,070h,0e9h,009h,020h,040h,0e9h,00ah,020h,000h,0d3h	; b130  ..p. @p.. @.. ..
	defb 093h,0e9h,00ch,0ech,0d8h,0eah,001h,090h,0ffh,0feh,001h,0f8h,023h,0e9h,008h,0eah	; b140  ............#...
	defb 00ch,0ebh,022h,050h,0d5h,091h,0d4h,091h,020h,041h,070h,0e9h,009h,020h,040h,0e9h	; b150  .."P.... Ap.. @.
	defb 00ah,020h,000h,0d6h,030h,004h,0d5h,093h,0ech,0d8h,0eah,001h,091h,0ffh,0feh,001h	; b160  . ..0...........
	defb 0f8h,002h,0e9h,008h,0eah,00ah,0ddh,046h,032h,0d6h,002h,003h,0d2h,040h,020h,042h	; b170  .......F2....@ B
	defb 0d3h,090h,0b0h,0d2h,020h,0e9h,009h,0d3h,090h,0b0h,0e9h,00ah,090h,070h,0ebh,017h	; b180  .... ........p..
	defb 090h,0d6h,010h,004h,043h,0ech,0d8h,0eah,001h,041h,0ffh,0feh,001h,0eeh,001h,0f8h	; b190  ....C....A......
	defb 002h,0e9h,008h,0eah,006h,0ebh,001h,010h,0d2h,041h,020h,042h,0d3h,090h,0b0h,0d2h	; b1a0  .........A B....
	defb 020h,0e9h,009h,0d3h,090h,0b0h,0e9h,00ah,090h,070h,043h,0e9h,00ch,0ech,0d8h,0eah	; b1b0   ........pC.....
	defb 001h,040h,0ffh,0ffh,0eah,005h,070h,0eah,006h,070h,0eah,007h,070h,0eah,008h,070h	; b1c0  .@....p..p..p..p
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
