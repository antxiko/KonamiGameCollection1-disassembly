; ==========================================================================
; Konami Game Collection - vol1_d2 - king (se ejecuta en 0x7FF9)
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x07ff9


; ----------------------------------------------------------------------
; Etiquetas que no caen en ninguna posicion emitida del listado
; (destinos fuera del binario o dentro de una instruccion).
; ----------------------------------------------------------------------
L_9AEE:	equ 0x09aee
L_B93D:	equ 0x0b93d

; ----------------------------------------------------------------------
; DATOS cabecera_bload: La cabecera de BLOAD: 0xFE, inicio 0x8000, fin 0xCED7,
;   ejecucion 0x801F (la que salta AUTOEXEC.BAS con BLOAD "king.usr",R).
;   0x7ff9..0x8000  (7 bytes)
DATA_cabecera_bload:
	defb 0feh,000h,080h,0d7h,0ceh,01fh,080h	; 7ff9

; ----------------------------------------------------------------------
; DATOS hueco_8000: Veinticuatro espacios, 00 00 00 01 y un 0xC9 (ret):
;   ninguna instruccion trazada ni palabra del fichero apunta aqui; la
;   ejecucion entra por 0x801F.
;   0x8000..0x801f  (31 bytes)
DATA_hueco_8000:
	defb 020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h	; 8000
	defb 020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,000h,000h,000h,001h,0c9h	; 8010            .....

; ======================================================================
; CODIGO 0x801f..0x8022  (3 bytes)
; ======================================================================


L_801F:
	jp arranque_king		;801f

; ----------------------------------------------------------------------
; DATOS lee_sector_0_suelto: Codigo que el trazado no alcanza: fija la DTA en
;   0x8000 (BDOS 0x1A), lee un sector desde el 0 (BDOS 0x2F), lo copia a
;   0x8100 y salta alli. Nada lo llama: 0x801F salta directo a arranque_king.
;   0x8022..0x8045  (35 bytes)
DATA_lee_sector_0_suelto:
	defb 011h,000h,080h,0d5h,00eh,01ah,0cdh,07dh,0f3h,021h,000h,001h,0e5h,011h,000h,000h	; 8022  .......}.!......
	defb 00eh,02fh,0cdh,07dh,0f3h,021h,000h,080h,011h,000h,081h,001h,000h,001h,0edh,0b0h	; 8032  ./.}.!..........
	defb 0c3h,000h,081h	; 8042

; ----------------------------------------------------------------------
; DATOS relleno_8045: 187 bytes que repiten un mismo dibujo de 48 bytes (BF 3F
;   C0 C0 FF 00 FF ...); ninguna instruccion trazada los lee.
;   0x8045..0x8100  (187 bytes)
DATA_relleno_8045:
	defb 0bfh,03fh,0c0h,0c0h,0ffh,000h,0ffh,09bh,0fdh,04dh,00ch,000h,0ffh,014h,003h,028h	; 8045  .?.......M.....(
	defb 0bfh,03fh,0c0h,0c0h,0ffh,000h,0ffh,080h,0c4h,000h,0ffh,022h,0fbh,02bh,0fbh,09bh	; 8055  .?.........".+..
	defb 0fdh,04dh,00ch,000h,0ffh,014h,003h,080h,0c4h,000h,0ffh,022h,0fbh,02bh,0fbh,028h	; 8065  .M.........".+.(
	defb 0bfh,03fh,0c0h,0c0h,0ffh,000h,0ffh,09bh,0fdh,04dh,00ch,000h,0ffh,014h,003h,028h	; 8075  .?.......M.....(
	defb 0bfh,03fh,0c0h,0c0h,0ffh,000h,0ffh,080h,0c4h,000h,0ffh,022h,0fbh,02bh,0fbh,09bh	; 8085  .?.........".+..
	defb 0fdh,04dh,00ch,000h,0ffh,014h,003h,080h,0c4h,000h,0ffh,022h,0fbh,02bh,0fbh,028h	; 8095  .M.........".+.(
	defb 0bfh,03fh,0c0h,0c0h,0ffh,000h,0ffh,09bh,0fdh,04dh,00ch,000h,0ffh,014h,003h,028h	; 80a5  .?.......M.....(
	defb 0bfh,03fh,0c0h,0c0h,0ffh,000h,0ffh,080h,0c4h,000h,0ffh,022h,0fbh,02bh,0fbh,09bh	; 80b5  .?.........".+..
	defb 0fdh,04dh,00ch,000h,0ffh,014h,003h,080h,0c4h,000h,0ffh,022h,0fbh,02bh,0fbh,028h	; 80c5  .M.........".+.(
	defb 0bfh,03fh,0c0h,0c0h,0ffh,000h,0ffh,09bh,0fdh,04dh,00ch,000h,0ffh,014h,003h,028h	; 80d5  .?.......M.....(
	defb 0bfh,03fh,0c0h,0c0h,0ffh,000h,0ffh,080h,0c4h,000h,0ffh,022h,0fbh,02bh,0fbh,09bh	; 80e5  .?.........".+..
	defb 0fdh,04dh,00ch,000h,0ffh,014h,003h,080h,0c4h,000h,0ffh	; 80f5  .M.........

; ----------------------------------------------------------------------
; DATOS rotulo_konami: El texto "ACOPYRIGHT (C) KONAMI 1985" (ASCII); ninguna
;   instruccion trazada lo lee.
;   0x8100..0x811a  (26 bytes)
DATA_rotulo_konami:
	defb 041h,043h,04fh,050h,059h,052h,049h,047h,048h,054h,020h,028h,043h,029h,020h,04bh	; 8100  ACOPYRIGHT (C) K
	defb 04fh,04eh,041h,04dh,049h,020h,031h,039h,038h,035h	; 8110  ONAMI 1985

; ----------------------------------------------------------------------
; DATOS cuatro_palabras: Cuatro palabras: 0x8122 (la continuacion del
;   arranque), 0x004D (WRTVRM de la BIOS), 0x8160 (la interrupcion) y 0x8156
;   (suma_a_hl). Ninguna instruccion trazada las lee.
;   0x811a..0x8122  (8 bytes)
DATA_cuatro_palabras:
	defb 022h,081h,04dh,000h,060h,081h,056h,081h	; 811a  ".M.`.V.

; ======================================================================
; CODIGO 0x8122..0x8191  (111 bytes)
; ======================================================================


arranque_king:		; abre DATA1 y DATA2, pone la pila y la interrupcion propia (H.KEYI -> 0x8160), borra 0xD800-0xDCDD, prepara la pantalla y se queda esperando: todo lo demas lo hace la interrupcion
	call abre_data1		;8122   ; abre DATA1...
	call abre_data2		;8125   ; ...y DATA2 (quedan abiertos)
	di			;8128
	ld sp,0df80h		;8129   ; la pila
	ld a,0c3h		;812c   ; `jp` en H.KEYI...
	ld (0fd9ah),a		;812e
	ld hl,L_8160		;8131   ; ...a 0x8160
	ld (0fd9bh),hl		;8134
	ld hl,0d800h		;8137   ; 0xD800-0xDCDD a cero
	ld de,0d801h		;813a
	ld bc,004ddh		;813d
	ld (hl),000h		;8140
	ldir		;8142
	ld a,001h		;8144   ; 0xD805 = 1: la interrupcion no entra aun
	ld (0d805h),a		;8146
	call prepara_pantalla		;8149   ; la pantalla
	xor a			;814c   ; ya puede entrar
	ld (0d805h),a		;814d
	call 0013eh		;8150   ; BIOS RDVDP - Reads VDP status register
	ei			;8153   ; y se abren las interrupciones
L_8154:
	jr L_8154		;8154   ; aqui se queda: lo demas, en la interrupcion
suma_a_hl:		; HL += A con acarreo a H: sumador de 16 bits partido en 8+8, usado por todo el cartucho para indexar tablas con A
	add a,l			;8156   ; A+L: si no hay acarreo (ret nc) ya esta
	ld l,a			;8157
	ret nc			;8158
	inc h			;8159   ; hubo acarreo: sube H
	ret			;815a
suma_a_de:		; El mismo truco que suma_a_hl pero sobre DE, para cuando el puntero a avanzar viaja en DE en vez de HL
	add a,e			;815b   ; A+E: sin acarreo, ya esta
	ld e,a			;815c
	ret nc			;815d
	inc d			;815e   ; hubo acarreo: sube D
	ret			;815f
L_8160:
	call 0013eh		;8160   ; BIOS RDVDP - Reads VDP status register
	call 0fd9fh		;8163   ; RDVDP: acusa recibo de la interrupcion leyendo S#0 (limpia el flag F del VDP)
	di			;8166
	call tick_sonido		;8167   ; tick_sonido primero de todo: el reproductor PSG se sirve con prioridad, cada cuadro
	ld hl,0d805h		;816a   ; 0xD805 es el candado de reentrada: si ya esta puesto, esta interrupcion se ha colado sobre otra en curso y se salta el cuerpo del cuadro
	bit 0,(hl)		;816d
	jr nz,interrupcion_rearma		;816f
	inc (hl)			;8171
	ei			;8172
	call lee_entrada_del_jugador		;8173
	call avanza_un_cuadro		;8176   ; avanza_un_cuadro: sube el contador de fotogramas y despacha la tarea activa
	xor a			;8179
	ld (0d805h),a		;817a   ; libera el candado (0xD805=0) al terminar el cuerpo del cuadro
interrupcion_rearma:		; Segunda lectura de S#0: si el VDP ya tiene OTRA interrupcion pendiente (bit 7 de S#0, flag F) antes de salir, corre tick_sonido una vez mas en vez de perderla -mismo "no perder un cuadro" que interrupcion_rearma en golf.notes-
	call 0013eh		;817d   ; BIOS RDVDP - Reads VDP status register | RDVDP otra vez: A = S#0 actual
	or a			;8180
	di			;8181
	call m,tick_sonido		;8182   ; bit 7 de S#0 cae en el flag de signo: call m dispara solo si ya hay otra F pendiente
	ei			;8185
	ret			;8186
L_8187:
	add a,a			;8187   ; dos bytes por entrada
	pop hl			;8188   ; HL = la tabla, que va tras el `call`
	call suma_a_hl		;8189   ; + 2 x A
	ld e,(hl)			;818c   ; la direccion...
	inc hl			;818d
	ld d,(hl)			;818e
	ex de,hl			;818f   ; ...y alli
	jp (hl)			;8190

; ----------------------------------------------------------------------
; DATOS intercambia_suelto: Codigo que el trazado no alcanza (ningun call/jp
;   ni palabra del fichero apunta a 0x8191): intercambia B bytes entre (HL) y
;   (DE) y vuelve; detras, ld c,0 / jr +2.
;   0x8191..0x819f  (14 bytes)
DATA_intercambia_suelto:
	defb 04eh,01ah,077h,079h,012h,023h,013h,010h,0f7h,0c9h,00eh,000h,018h,002h	; 8191  N.wy.#........

; ======================================================================
; CODIGO 0x819f..0x81cd  (46 bytes)
; ======================================================================


L_819F:
	ld c,0ffh		;819f   ; C=0xff: modo normal, sin enmascarar
L_81A1:
	ex de,hl			;81a1   ; lee el word en (DE): la direccion VRAM de partida del guion, no una direccion de retorno
	ld e,(hl)			;81a2
	inc hl			;81a3
	ld d,(hl)			;81a4
	ex de,hl			;81a5   ; HL = esa direccion VRAM; DE avanza a los bytes de caracter que siguen justo detras del word
	inc de			;81a6
L_81A7:
	ld a,(de)			;81a7   ; B=A+1: sale por ret z si A era 0xff (fin del guion)
	inc de			;81a8
	ld b,a			;81a9
	inc b			;81aa
	ret z			;81ab
	inc b			;81ac   ; si A era 0xfe (B llega a 0 tras el segundo inc b): hay un word VRAM+continuacion nuevo, vuelve a leerlo
	jr z,L_81A1		;81ad
	and c			;81af
	call 0004dh		;81b0   ; BIOS WRTVRM - Writes data in VRAM | WRTVRM: escribe A&C -el byte real o 0x00 segun el modo- y avanza HL
	inc hl			;81b3
	jr L_81A7		;81b4
avanza_un_cuadro:		; Lo que interrupcion llama cada VBLANK: sube el contador de fotogramas (0xD803) y, si 0xD802 no tiene el bit 6 puesto, pasa antes por 0x8835 (llamada condicional fabricada con push hl+ret, confirmado: 0x8835 acaba en ret) antes de despachar la tarea activa
	ld hl,0d803h		;81b6   ; 0xD803: contador de fotogramas, +1 cada interrupcion; el motor de sonido lo usa como compuerta de "cada 8 cuadros" (and 007h/ret nz) en varios sitios
	inc (hl)			;81b9
	ld bc,(0d800h)		;81ba   ; BC=(0xD800): C=indice de la tarea activa (0-10, indexa tabla_de_tareas), B=su subcontador interno
	ld a,(0d802h)		;81be   ; 0xD802 bit 6 a cero: hace falta un paso extra (0x8835) antes del despacho -bandera de un modo especial, cual exactamente no esta confirmado-
	bit 6,a		;81c1
	jr nz,despacha_tarea_activa		;81c3
	ld hl,08835h		;81c5
	push hl			;81c8
despacha_tarea_activa:		; A=C (el indice de tarea) y salta por despacha_tabla_siguiente/tabla_de_tareas
	ld a,c			;81c9
	call L_8187		;81ca

; ----------------------------------------------------------------------
; DATOS tabla_de_saltos_81cd: Tabla de saltos de la despachadora 0x8187 tras
;   el call de 0x81CA: 14 punteros a rutinas (0x81E9, 0x8226, 0x8230, 0x8407,
;   0x825C, 0x82FF, 0x834C, 0x83A1, 0x83C4, 0x83E0, 0x8401, 0x846D, 0x846D,
;   0x8404).
;   0x81cd..0x81e9  (28 bytes)
DATA_tabla_de_saltos_81cd:
	defb 0e9h,081h,026h,082h,030h,082h,007h,084h,05ch,082h,0ffh,082h,04ch,083h,0a1h,083h	; 81cd  ..&.0...\...L...
	defb 0c4h,083h,0e0h,083h,001h,084h,06dh,084h,06dh,084h,004h,084h	; 81dd  ......m.m...

; ======================================================================
; CODIGO 0x81e9..0x84f0  (775 bytes)
; ======================================================================


tarea_0_logo_konami:		; Tarea activa nada mas arrancar (indice 0 de tabla_de_tareas). Mientras nadie pulse ninguna tecla, mantiene el logo de Konami en pantalla organizado en cascada de tres etapas por el subcontador B de 0xD800 alto (0xD801): casi todos los fotogramas solo hace scroll (tarea_0_borra_y_r7 seguido de "en marcha" real); cuando esa cascada se agota ademas limpia VRAM y pone el color de borde; y cuando las TRES cascadas coinciden a la vez, redibuja el logo entero (tarea_0_dibuja_logo). SUPOSICION: cuantos fotogramas dura cada etapa, no medido -revisa_teclado_y_salta_menu se adelanta siempre en las pruebas de esta tanda-
	djnz tarea_0_borra_y_r7		;81e9   ; B baja un paso cada fotograma; casi siempre cae aqui (tarea_0_borra_y_r7)
	ld a,(0d803h)		;81eb   ; la vez que B llega a 0: solo actua uno de cada dos fotogramas (bit 0 del contador de 0xD803)
	rra			;81ee
	ret nc			;81ef
	call tarea_0_desplaza_logo		;81f0   ; desplaza el logo un paso (tarea_0_desplaza_logo); si sigue desplazando, nada mas que hacer este fotograma
	ret nz			;81f3
	ld de,08a58h		;81f4   ; con el desplazamiento parado, dibuja el guion de 0x8A58 (formato CON direccion)
	call dibuja_guion_con_direccion		;81f7
	xor a			;81fa
	jr guarda_contador_de_etapa		;81fb   ; fin de esta etapa: solo suma 1 al "orden" (0xD801), NO cambia de tarea
tarea_0_borra_y_r7:		; Etapa intermedia de la cascada: se alcanza cuando el subcontador de la etapa anterior llega a 0. Es tambien la VICTIMA de la proteccion anticopia de 0x87D9, que intenta machacar el PRIMER byte de aqui: en un cartucho de verdad esto es ROM y la escritura no cuela, en una copia en RAM si
	djnz tarea_0_dibuja_o_avanza		;81fd   ; igual que arriba: lo normal es caer en la etapa "en marcha" real (tarea_0_dibuja_o_avanza)
	ld hl,0d804h		;81ff
	dec (hl)			;8202   ; la vez que TAMBIEN se agota: contador propio de esta etapa (0xD804)
	ret nz			;8203
	call L_8692		;8204   ; limpia 768 bytes de VRAM en 0x7800 (rellena_vram)
	call pon_registro_vdp_7		;8207   ; color de borde/fondo (pon_registro_vdp_7)
	xor a			;820a
	ld (0d80ah),a		;820b   ; reinicia el contador de revelado (0xD80A) para la proxima vez que haga falta
	jr L_8223		;820e   ; fin de esta etapa, sin cambiar de tarea
tarea_0_dibuja_o_avanza:		; Etapa mas profunda de la cascada: solo se alcanza cuando las DOS cascadas anteriores coinciden en 0
	djnz tarea_0_dibuja_logo		;8210   ; igual: lo normal es caer en "dibuja el logo entero" (tarea_0_dibuja_logo)
	call revela_texto_aviso		;8212   ; la vez que esto TAMBIEN se agota: un paso mas del aviso (revela_texto_aviso)
	ret c			;8215   ; si el aviso sigue "en marcha" (acarreo), nada mas que hacer
	xor a			;8216
	jp L_82D7		;8217   ; aviso completo: avanza a la tarea 1, con su contador de fotogramas a 0
tarea_0_dibuja_logo:		; Redibuja el logo de Konami entero: la etapa MENOS frecuente de la cascada
	call L_8692		;821a   ; limpia la misma franja de VRAM que la etapa anterior
	call dibuja_grupo_del_titulo		;821d   ; dibuja el grupo completo de guiones del logo (dibuja_grupo_del_titulo: Konami + King's Valley + piramide)
	call carga_registros_vdp		;8220   ; recarga los 8 registros del VDP
L_8223:
	jp avanza_orden		;8223   ; fin: solo suma 1 al "orden" (0xD801)
tarea_1_titulo_natural:		; Tarea 1 (pantalla de titulo) por el camino LENTO: cuenta 0xD804 fotogramas y, al llegar a 0, pasa a la tarea 2 via avanza_siguiente_tarea. El camino rapido (pulsar SPACE) la salta entera: fuerza_tarea_3_si_hay_input pone la tarea directamente en 3, verificado en caliente
	ld hl,0d804h		;8226   ; cuenta atras el contador de esta tarea
	dec (hl)			;8229
	jp nz,L_887E		;822a
	jp L_82D5		;822d   ; pasa a la tarea 2 (arranca_partida), que se reenvia sola a la 4
arranca_partida:		; Tarea 2: en el camino natural la alcanza tarea_1_titulo_natural, pero se reenvia SOLA a la tarea 4 (juego/demo) en el mismo fotograma, dejando inicializadas variables de partida. Por el camino rapido (SPACE) nunca se pasa por aqui: fuerza_tarea_3_si_hay_input salta directo a la tarea 3
	ld hl,00004h		;8230   ; (0xD800) := 4: la SIGUIENTE tarea sera la 4, con el subcontador a 0
	ld (0d800h),hl		;8233
	ld l,000h		;8236   ; (0xD862) := 0: SUPOSICION, variable de partida sin identificar (posicion o sala inicial)
	ld (0d862h),hl		;8238
	ld a,l			;823b
	ld (0d86dh),a		;823c   ; (0xD86D) := 0: SUPOSICION, otra variable de partida sin identificar
	call copia_tabla_inicial		;823f   ; copia_tabla_inicial: el estado de arranque de vidas/puntuacion
	ld hl,00429h		;8242
	ld (0d855h),hl		;8245   ; (0xD855) := 0x0429: SUPOSICION, sin identificar
	ld hl,08e3fh		;8248
	ld (0d880h),hl		;824b   ; (0xD880) := 0x8E3F: SUPOSICION, puntero a datos sin identificar
	ld a,0a8h		;824e
	ld (0d882h),a		;8250   ; (0xD882) := 8: SUPOSICION, sin identificar
	ret			;8253
guarda_contador_de_etapa:		; Guarda A en 0xD804 (el contador de fotogramas de la PROXIMA etapa dentro de la misma tarea) y cae en avanza_orden
	ld (0d804h),a		;8254   ; A trae el contador que se quiere para la proxima etapa
avanza_orden:		; Suma 1 al "orden" (0xD801), el sub-paso dentro de la tarea activa; NO toca el indice de tarea (0xD800)
	ld hl,0d801h		;8257   ; HL = direccion de 0xD801
	inc (hl)			;825a   ; lo incrementa
	ret			;825b
tarea_4_nombre_de_sala:		; Muestra el nombre de sala (SCORE/HI/REST/PYRAMID-nn) antes de que la demo empiece a moverse. Verificado en caliente: dura siempre 200 fotogramas exactos en las cinco veces observadas -el numero SI esta medido, aunque la cascada interna (B y 0xD804) que lo produce no se ha desenredado del todo, ver SUPOSICION abajo-
	ld a,(0d851h)		;825c   ; bit 0 de (0xD851): SUPOSICION, decide si esta tarea ya esta "activa" (rama con L_4bE4/L_4b75, sin explorar esta tanda) o todavia "esperando" (avanza_siguiente_tarea via tarea_4_espera, abajo)
	rra			;825f
	jp nc,tarea_4_espera		;8260   ; si el bit esta a 0 (el caso medido en esta tanda): a tarea_4_espera
	ld a,b			;8263
	or a			;8264
	jr z,L_826C		;8265
	push bc			;8267
	call parpadea_patron_borde		;8268
	pop bc			;826b
L_826C:
	djnz L_8275		;826c
	ld hl,0d804h		;826e
	dec (hl)			;8271
	ret nz			;8272
	jr guarda_contador_de_etapa		;8273
L_8275:
	djnz tarea_4_espera_a_jugar		;8275
	call L_9754		;8277
	jp L_B165		;827a
tarea_4_paso_de_entrada:		; Un paso de la entrada a la sala: espera al temporizador de 0x84FD, aparca los sprites y baja el contador de 0xD850
	call temporizador_de_dos_contadores		;827d
	ret p			;8280   ; P: el temporizador todavia no ha llegado
	call aparca_buffer_de_sprites		;8281   ; aparca los sprites del buffer
	ld hl,0d850h		;8284   ; HL = 0xD850, el contador de rondas
	dec (hl)			;8287   ; baja uno
	ld a,(0d85eh)		;8288   ; (0xD85E): SUPOSICION, un marcador que aqui no cambia el camino
	or a			;828b
	jr nz,tarea_4_monta_la_sala		;828c
tarea_4_monta_la_sala:		; Monta la sala entera: carga_la_sala via 0x84F7, el estado de la sala, la escena de premio, el sprite del jugador, la SAT, los enemigos y el rotulo; y deja 0x10 fotogramas para el paso siguiente
	call L_84F7		;828e   ; borra y carga la sala
	call despacha_estado_de_la_sala		;8291   ; el estado general de la sala
	call monta_escena_de_premio		;8294   ; la escena de premio
	call L_98D9		;8297   ; el sprite del jugador
	call L_9754		;829a   ; vuelca el buffer de sprites a la SAT
	call L_A9BF		;829d   ; prepara todos los enemigos
	call L_85EC		;82a0   ; y el rotulo de 0x85EC
	ld a,(0d853h)		;82a3
	or a			;82a6
	ld a,010h		;82a7
	jr nz,guarda_contador_de_etapa		;82a9
	ld a,010h		;82ab
	ld (0d804h),a		;82ad
	ld a,003h		;82b0
	ld (0d801h),a		;82b2
	ret			;82b5
tarea_4_espera_a_jugar:		; Agotadas las dos cascadas, apaga la marca de sala resuelta, refresca el estado de la sala, suena el efecto 0x8b en el modo especial y deja 0xD853 en 1 antes de pasar a la tarea 5
	djnz tarea_4_paso_de_entrada		;82b6   ; mientras B no se agote, sigue en el paso anterior
	ld hl,0d804h		;82b8   ; HL = 0xD804, la segunda cascada
	dec (hl)			;82bb
	ret nz			;82bc   ; mientras quede, espera
	xor a			;82bd
	ld (0d933h),a		;82be   ; (0xD933) := 0: la sala arranca sin resolver
	call despacha_estado_de_la_sala		;82c1   ; refresca el estado de la sala
	ld a,(0d802h)		;82c4   ; (0xD802) bit 6: solo en el modo especial hay efecto
	bit 6,a		;82c7
	jr z,L_82D0		;82c9
	ld a,08bh		;82cb
	call reproduce_efecto		;82cd   ; efecto de sonido 0x8b
L_82D0:
	ld hl,0d853h		;82d0
	ld (hl),001h		;82d3
L_82D5:
	ld a,020h		;82d5
L_82D7:
	ld (0d804h),a		;82d7
L_82DA:
	ld hl,0d800h		;82da
	inc (hl)			;82dd
L_82DE:
	xor a			;82de
	ld (0d801h),a		;82df
	ret			;82e2
tarea_4_espera:		; La rama "esperando" de la tarea 4: cuenta dos cascadas de fotogramas (B, y luego 0xD804) antes de pasar a la tarea 5. Verificado en caliente: PC=0x82DD (avanza_siguiente_tarea) en las CUATRO transiciones 4->5 observadas
	djnz tarea_4_cuenta_ronda		;82e3   ; primera cascada (B); casi siempre cae aqui, sigue esperando
	ld hl,0d804h		;82e5   ; la vez que B se agota: segunda cascada (0xD804)
	dec (hl)			;82e8
	ret nz			;82e9
	call L_85EF		;82ea   ; con las dos agotadas: dibuja el nombre de sala (L_4407, sin explorar el detalle esta tanda) y algo mas (L_773c, sin explorar)
	call L_B933		;82ed
	jr L_82D0		;82f0   ; marca (0xD853)=1 y avanza a la tarea 5 (avanza_siguiente_tarea)
tarea_4_cuenta_ronda:		; El otro paso de la cascada de la tarea 4: espera al temporizador, baja el contador de rondas y deja 1 fotograma para el paso siguiente
	call temporizador_de_dos_contadores		;82f2
	ret p			;82f5   ; P: el temporizador todavia no ha llegado
	ld hl,0d850h		;82f6   ; HL = 0xD850, el contador de rondas
	dec (hl)			;82f9   ; baja uno
	ld a,001h		;82fa   ; 1 fotograma para el paso siguiente
	jp guarda_contador_de_etapa		;82fc
tarea_5_sala_en_reposo:		; La sala se ve quieta (SUPOSICION: el jugador/enemigos de la demo todavia no se mueven) hasta que (0xD853) se pone a 0 -por quien, no explorado esta tanda-, momento en que avanza a la tarea 6. Verificado en caliente: PC=0x82DD en las CUATRO transiciones 5->6 observadas
	ld a,(0d86dh)		;82ff   ; bit 0 de (0xD851): SUPOSICION, decide entre dos rutinas de logica de juego/enemigos sin explorar (L_4b0c/L_77b7)
	or a			;8302
	jr z,L_832C		;8303
	ld a,006h		;8305   ; con el modo de prueba (0xD86D), Ctrl+Q vuelve: fila 6 de la matriz...
	call 00141h		;8307   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	bit 1,a		;830a   ; ...bit 1, Ctrl (a cero, pulsado)
	jr nz,L_832C		;830c
	ld a,004h		;830e   ; fila 4...
	call 00141h		;8310   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	bit 6,a		;8313   ; ...bit 6, la Q
	jr nz,L_832C		;8315
	ld a,02bh		;8317   ; las dos: el efecto 0x2B...
	call reproduce_efecto		;8319
	ld hl,00000h		;831c   ; ...la tarea 0, paso 0...
	ld (0d800h),hl		;831f
	ld a,l			;8322   ; ...0xD86D a cero...
	ld (0d86dh),a		;8323
	ld hl,0d802h		;8326   ; ...y el bit 6 de 0xD802 a cero
	res 6,(hl)		;8329
	ret			;832b
L_832C:
	ld a,(0d851h)		;832c   ; 0xD851 bit 0...
	rra			;832f
	push af			;8330
	call c,L_96E7		;8331   ; ...uno: 0x96E7 (el juego)...
	pop af			;8334
	call nc,L_B936		;8335   ; ...cero: la entrada 3 de la tabla del juego (0xB936)
	ld a,(0d80dh)		;8338   ; (0xD80D): SUPOSICION, alguna condicion especial; si esta puesta fuerza la tarea a 7 directamente (fin de demo anticipado)
	or a			;833b
	jr z,L_8345		;833c
	ld a,007h		;833e
	ld (0d800h),a		;8340
	jr L_82DA		;8343
L_8345:
	ld a,(0d853h)		;8345   ; (0xD853): mientras siga puesto (el jugador/demo "quieto"), espera
	or a			;8348
	ret nz			;8349
	jr L_82D5		;834a   ; a 0: avanza a la tarea 6 (avanza_siguiente_tarea)
tarea_6_juego_en_marcha:		; El esqueleto/jugador se mueve de verdad. Verificado en caliente: PC=0x8396 en las CUATRO transiciones 6->4 (repite la misma sala de la demo) observadas
	ld a,(0d810h)		;834c   ; (0xD810): si esta puesto ("ocupado", SUPOSICION), esta tarea no hace nada este fotograma
	or a			;834f
	ret nz			;8350
	ld a,(0d86dh)		;8351   ; vuelve a mirar el bit 6 de 0xD802 (el "modo especial" que fuerza_tarea_3_si_hay_input enciende)
	or a			;8354
	jp nz,a_la_tarea_1		;8355
	ld a,(0d802h)		;8358   ; vuelve a mirar el bit 6 de 0xD802 (el "modo especial" que fuerza_tarea_3_si_hay_input enciende)
	bit 6,a		;835b
	jr nz,tarea_6_decide_repetir		;835d   ; si esta puesto: a tarea_6_decide_repetir; si no (SUPOSICION, caso no observado en esta tanda): fuerza la tarea a 0 directamente
	xor a			;835f
	jp L_8396		;8360
tarea_6_decide_repetir:		; (0xD850) dice si quedan mas pyramides/rondas de demo -SUPOSICION, el nombre exacto de la variable no esta confirmado-: si quedan, repite la sala (tarea 4 otra vez); si no, un efecto de cierre y pasa a la tarea 7
	ld a,(0d850h)		;8363   ; (0xD850) != 0: quedan mas rondas de demo
	or a			;8366
	jr nz,tarea_6_repite_demo		;8367
	xor a			;8369
	ld hl,03929h		;836a   ; si no quedan: borra 5 filas x 12 celdas (SUPOSICION: la franja de SCORE/HI/REST)
	ld b,005h		;836d
L_836F:
	push bc			;836f
	xor a			;8370
	ld bc,0000ch		;8371
	call rellena_vram		;8374   ; rellena_vram, una fila a la vez
	ld a,020h		;8377
	call suma_a_hl		;8379   ; siguiente fila
	pop bc			;837c
	djnz L_836F		;837d
	ld a,0a5h		;837f
	call reproduce_efecto		;8381
	ld de,08a4ch		;8384   ; dibuja un guion mas (0x8A4C, sin explorar el contenido esta tanda)
	call L_819F		;8387
	ld a,006h		;838a
	ld (0d800h),a		;838c   ; reescribe la tarea activa a 6 (sin cambiarla: solo rearma el contador de abajo)
	ld a,0b8h		;838f   ; contador de fotogramas de la tarea 7: 0xb8 (184)
	jp L_82D7		;8391   ; avanza a la tarea 7 (guarda_contador_y_avanza_tarea, con el contador propio de arriba en vez del 0x20 por defecto)
tarea_6_repite_demo:		; Quedan mas rondas: fuerza la tarea directamente a 4 (repite la sala), verificado en caliente (PC=0x8396)
	ld a,004h		;8394   ; A=4: la tarea directamente al indice 4
L_8396:
	ld (0d800h),a		;8396   ; (0xD800) := A: escribe el indice de tarea sin pasar por avanza_siguiente_tarea (que solo sabe sumar 1)
	ld a,020h		;8399   ; contador de fotogramas por defecto para la tarea que empieza (0x20)
	ld (0d804h),a		;839b
	jp L_82DE		;839e   ; limpia el "orden" (limpia_orden_de_tarea)
tarea_7_fin_demo:		; Pausa final tras la ultima ronda de la demo (el contador de 0xb8 fotogramas que dejo tarea_6_decide_repetir) y reinicia el ciclo entero. Verificado en caliente: PC=0x8396 en la unica transicion 7->0 observada
	ld hl,0d803h		;83a1   ; bit 0 del contador de fotogramas (0xD803): solo actua uno de cada dos
	ld a,(hl)			;83a4
	and 001h		;83a5
	ret z			;83a7
	inc hl			;83a8   ; la vez que ademas se agota el contador propio (0xD804): revisa el teclado tambien aqui (revisa_teclado_y_salta_menu)
	dec (hl)			;83a9
	ret nz			;83aa
	call L_8835		;83ab
	ld a,(0d800h)		;83ae   ; si la tarea SIGUE siendo la 7 (nadie la ha cambiado mientras tanto): a tarea_7_reinicia
	cp 007h		;83b1
	ld de,0d802h		;83b3
	jr z,tarea_7_reinicia		;83b6
	ld a,(de)			;83b8   ; si no: solo apaga el bit 6 de 0xD802 (el "modo especial"), sin tocar la tarea
	and 0bfh		;83b9
	ld (de),a			;83bb
	ret			;83bc
tarea_7_reinicia:		; Apaga el bit 6 de 0xD802 y fuerza la tarea a 0: el logo de Konami vuelve a arrancar, cerrando el ciclo completo
	ld a,(de)			;83bd   ; apaga el bit 6 de 0xD802 (el "modo especial" que fuerza_tarea_3_si_hay_input habia encendido)
	and 0bfh		;83be
	ld (de),a			;83c0
	xor a			;83c1   ; A=0
	jr L_8396		;83c2   ; fuerza la tarea a 0 (comparte tarea_6_repite_demo/0x8396, con A=0 en vez de 4)
L_83C4:
	ld a,02bh		;83c4
	call reproduce_efecto		;83c6
	ld a,(0d86dh)		;83c9
	or a			;83cc
	jp nz,a_la_tarea_1		;83cd
	ld hl,0d850h		;83d0   ; HL = 0xD850
	inc (hl)			;83d3   ; sube uno
	inc hl			;83d4
	ld a,(hl)			;83d5
	add a,001h		;83d6   ; el contador siguiente sube 1...
	daa			;83d8   ; ...en BCD
	ld (hl),a			;83d9
	xor a			;83da
	ld (0d80dh),a		;83db   ; (0xD80D) := 0: se limpia la senal de fin de demo
	jr tarea_6_repite_demo		;83de   ; y de vuelta a la tarea 4
tarea_9_cambia_de_pantalla:		; Tarea 9: cuando el contador de 0xA8EA se agota, devuelve la tarea a la 5 y teletransporta al jugador al borde OPUESTO de la pantalla contigua -X=0xF0 o X=0x04 y el byte alto de la X mas o menos uno, o sea 256 pixeles de salto-, y lo redibuja
	call cuenta_atras_de_cuatro		;83e0   ; el contador de 0xA8EA; C = todavia no toca
	ret c			;83e3
	ld hl,0d800h		;83e4   ; HL = 0xD800, la tarea activa
	ld (hl),005h		;83e7   ; de vuelta a la tarea 5
	ld a,(0d936h)		;83e9   ; A = (0xD936), a que lado mira
	rra			;83ec
	ld a,(0d93ah)		;83ed   ; A = el byte ALTO de la X del jugador
	ld c,0f0h		;83f0   ; C = 0xF0: el borde derecho
	ld b,a			;83f2   ; B = el byte alto de antes
	dec b			;83f3   ; menos uno: la pantalla anterior
	jr c,L_83FA		;83f4
	inc b			;83f6   ; por el otro lado: mas uno, la pantalla siguiente
	inc b			;83f7
	ld c,004h		;83f8   ; y C = 0x04, el borde izquierdo
L_83FA:
	ld (0d939h),bc		;83fa   ; escribe la X entera de golpe: baja en 0xD939, alta en 0xD93A
	jp L_98D9		;83fe   ; y redibuja al jugador en su sitio nuevo
L_8401:
	jp L_B939		;8401
L_8404:
	jp L_B93C		;8404
tarea_3_texto_de_arranque:		; Tarea 3: cuenta atras 0xD804 dibujando alternativamente el guion de texto 0x8A0E y el de 0x819F segun el bit 2 del contador; al agotarse borra la RAM de trabajo y pasa a la tarea 4
	djnz L_842B		;8407   ; mientras B no se agote, sigue en el paso siguiente
	ld hl,0d804h		;8409   ; HL = 0xD804, el contador
	dec (hl)			;840c
	jr z,L_8423		;840d   ; agotado: borra y avanza
	bit 2,(hl)		;840f   ; bit 2 del contador: alterna entre las dos formas de dibujar
	ld de,08a0eh		;8411   ; DE = el guion 0x8A0E
	jp z,L_819F		;8414
	call L_8894		;8417
	inc hl			;841a
	inc hl			;841b
	ld bc,0000ah		;841c
	xor a			;841f
	jp rellena_vram		;8420
L_8423:
	ld a,050h		;8423
	ld (0d804h),a		;8425
	jp avanza_orden		;8428
L_842B:
	djnz paso_1_cambio		;842b
	ld hl,0d804h		;842d   ; espera 0xD804 cuadros
	dec (hl)			;8430
	ret nz			;8431
	call borra_ram_de_trabajo		;8432   ; borra la RAM de trabajo
	ld hl,0000ah		;8435   ; la tarea 0x0A...
	ld a,(0d842h)		;8438   ; ...o la 3, segun 0xD842 (tambien a 0xD86D)
	ld (0d86dh),a		;843b
	or a			;843e
	jr nz,L_8443		;843f
	ld l,003h		;8441
L_8443:
	ld (0d800h),hl		;8443
	jr z,L_844D		;8446   ; 0xD842 puesto: EDIT.USR...
	call carga_edit		;8448
	jr z,L_8450		;844b   ; ...si no esta, GAME.USR
L_844D:
	call carga_game		;844d   ; GAME.USR
L_8450:
	jp L_82D5		;8450
paso_1_cambio:		; 0x8888 con 0x3C3D, el efecto 0xA2 y 0xD804 = 0x50
	ld bc,03c3dh		;8453   ; 0x3C3D
	call L_8888		;8456
	ld a,0a2h		;8459   ; el efecto 0xA2
	call reproduce_efecto		;845b
	ld a,050h		;845e   ; (0xD804) := 0x50
	ld (0d804h),a		;8460
	jp avanza_orden		;8463   ; y avanza el orden
pon_registro_vdp_7:		; Programa el registro 7 del VDP (color de borde/fondo) directamente por BIOS, sin pasar por carga_registros_vdp
	ld b,0e0h		;8466   ; B = el valor a programar en el registro
	ld c,007h		;8468
	jp 00047h		;846a   ; BIOS WRTVDP - Writes data in the VDP-register
paso_1_espera:		; 0x9754 y la entrada 6 de 0xB942
	djnz paso_2_espera		;846d
	call L_9754		;846f
	jp L_B942		;8472
paso_2_espera:		; espera el temporizador y llama a 0xB945
	call temporizador_de_dos_contadores		;8475
	ret p			;8478
	call L_B945		;8479
	jp avanza_orden		;847c
a_la_tarea_1:		; la tarea 1, paso 1; 0xB948; 0xD862 a cero y 0xD850 + 1
	ld hl,0010ch		;847f   ; tarea 1, paso 1
	ld (0d800h),hl		;8482
	call L_B948		;8485
	xor a			;8488   ; 0xD862 a cero
	ld (0d862h),a		;8489
	ld hl,0d850h		;848c   ; 0xD850 + 1
	inc (hl)			;848f
	ld a,0c3h		;8490
	ld (0d8c0h),a		;8492
	ld (0d8c4h),a		;8495
	ret			;8498
dibuja_grupo_del_titulo:		; Dibuja TODO lo que se ve en la pantalla de titulo: el logo de Konami (prepara_scroll_del_logo) y de ahi para abajo el nombre "King's Valley" mas la piramide y 22 columnas de fondo, seis guiones en total (ver las notas de guion_xxx de mas arriba)
	call prepara_scroll_del_logo		;8499   ; el logo de Konami (prepara_scroll_del_logo)
	call rellena_franja_borde		;849c   ; una franja de borde (rellena_franja_borde)
	ld hl,00008h		;849f
	ld de,089e5h		;84a2
	call dibuja_guion_x3_tercios		;84a5   ; un guion mas (0x89E5) del grupo del logo
L_84A8:
	ld de,08b65h		;84a8   ; el nombre "King's Valley" (guion 0x8B65)
	ld hl,02480h		;84ab
	call dibuja_guion_x3_tercios		;84ae
	ld hl,00480h		;84b1
	ld de,08dceh		;84b4
	call dibuja_guion_x3_tercios		;84b7
	ld hl,04580h		;84ba
	ld b,017h		;84bd
L_84BF:
	push bc			;84bf   ; 23 veces el guion de fondo (0x8DEE), una fila mas abajo cada vez
	push hl			;84c0
	ld de,08deeh		;84c1
	call dibuja_guion_x3_tercios		;84c4
	pop hl			;84c7
	ld bc,00018h		;84c8
	add hl,bc			;84cb
	pop bc			;84cc
	djnz L_84BF		;84cd
	ld a,040h		;84cf
	ld bc,00010h		;84d1
	jp rellena_x3_tercios		;84d4   ; remata con un relleno solido de los tres tercios (rellena_x3_tercios)
borra_ram_de_trabajo:		; Pone a cero los 0xE8 bytes de RAM de trabajo desde 0xD849 (el marcador y todo el estado de partida) propagando un cero con ldir
	ld hl,0d849h		;84d7   ; HL = 0xD849, el principio de la RAM de trabajo
	ld bc,000e7h		;84da   ; BC = 0xE7 bytes a propagar
	ld d,h			;84dd
	ld e,l			;84de
	inc e			;84df
	ld (hl),000h		;84e0   ; el primer byte a cero...
	ldir		;84e2   ; ...y el ldir lo arrastra por el resto
copia_tabla_inicial:		; Copia los 7 bytes de tabla_inicial_e050 a la RAM de trabajo (0xD850): el valor de arranque de esas variables
	ld hl,084f0h		;84e4   ; HL = origen (tabla_inicial_e050)
	ld de,0d850h		;84e7   ; DE = destino en RAM de trabajo
	ld bc,00007h		;84ea
	ldir		;84ed   ; ldir copia los 7 bytes
	ret			;84ef

; ----------------------------------------------------------------------
; DATOS tabla_inicial_e050: Siete bytes copiados a 0xD850 por el ldir de
;   0x84E7
;   0x84f0..0x84f7  (7 bytes)
DATA_tabla_inicial_e050:
	defb 005h,001h,000h,002h,001h,001h,008h	; 84f0

; ======================================================================
; CODIGO 0x84f7..0x86f2  (507 bytes)
; ======================================================================


L_84F7:
	call prepara_sala_nueva		;84f7
	jp L_B930		;84fa
temporizador_de_dos_contadores:		; Baja a la vez el contador de fotogramas y el de 0xD804; con el segundo en negativo devuelve M, y si no borra 24 filas de VRAM a partir de la que dice el contador
	ld hl,0d803h		;84fd   ; HL = 0xD803, el contador de fotogramas
	dec (hl)			;8500   ; baja uno
	inc hl			;8501
	dec (hl)			;8502   ; y el de 0xD804 tambien
	ret m			;8503   ; en negativo: todavia no toca
	ld a,(hl)			;8504   ; A = el contador
	ld h,038h		;8505   ; la fila alta es 0x38: la tabla de nombres
	xor 01fh		;8507   ; xor 0x1F: la fila se cuenta al reves
	ld l,a			;8509
	ld b,018h		;850a   ; B = 24 filas
	xor a			;850c
borra_una_fila:		; Escribe un cero en la celda y salta 32 bytes: la misma columna de la fila siguiente
	call 0004dh		;850d   ; BIOS WRTVRM - Writes data in VRAM | un cero en esta celda
	ld de,00020h		;8510   ; 32 bytes: la fila siguiente
	add hl,de			;8513
	djnz borra_una_fila		;8514
aparca_sat:		; Rellena los 128 bytes de la tabla de atributos de sprites con 0xC3: una Y de 195, por debajo de la pantalla, que esconde los 32 sprites de golpe
	ld hl,03b00h		;8516   ; HL = VRAM 0x3B00, la tabla de atributos de sprites
	ld bc,00080h		;8519   ; BC = 128 bytes: las 32 entradas
	ld a,0c3h		;851c   ; 0xC3 = 195: una Y por debajo de las 192 lineas, fuera de pantalla
	call rellena_vram		;851e
	xor a			;8521
	ret			;8522
pinta_la_fase:		; el rotulo de 0x8A68 (0x819F) y el numero de fase en 0x3AF3: 0xD854 + 60 x 0xD858 (las vueltas), en decimal; con 0xDC79 = 4, 0xAB37
	ld de,08a68h		;8523   ; el rotulo de 0x8A68
	call L_819F		;8526
	ld a,(0d858h)		;8529   ; 0xD858 x 4...
	add a,a			;852c
	add a,a			;852d
	ld b,a			;852e
	add a,a			;852f   ; ...x 64...
	add a,a			;8530
	add a,a			;8531
	add a,a			;8532
	sub b			;8533   ; ...menos x 4: x 60
	ld b,a			;8534
	ld a,(0d854h)		;8535   ; + la fase
	add a,b			;8538
	ld hl,03af3h		;8539   ; en la fila 23, columna 19
	call L_8564		;853c
	ld hl,0dc79h		;853f
	ld a,(hl)			;8542   ; 0xDC79 = 4...
	cp 004h		;8543
	ret nz			;8545
	jp L_AB37		;8546   ; ...0xAB37
aparca_buffer_de_sprites:		; Deja en 0xE1 (-31) la Y de las 32 entradas del buffer de sprites de RAM: las aparca todas fuera de pantalla
	ld b,020h		;8549   ; B = 32 entradas
aparca_n_sprites:		; Aparca las B entradas del buffer que empiezan en 0xD8B0
	ld hl,0d8b0h		;854b   ; HL = 0xD8B0, el principio del buffer
aparca_desde_hl:		; Escribe 0xE1 en la Y de B entradas consecutivas a partir de HL, saltando de cuatro en cuatro
	ld (hl),0e1h		;854e   ; 0xE1 = -31: la Y que deja el sprite fuera de pantalla
	inc hl			;8550   ; los otros tres bytes de la entrada, sin tocar
	inc hl			;8551
	inc hl			;8552
	inc hl			;8553
	djnz aparca_desde_hl		;8554
	ret			;8556
aparca_diez_sprites:		; Aparca las diez entradas del buffer que empiezan en 0xD8C8, las del anillo de parpadeo y las siguientes
	ld hl,0d8c8h		;8557   ; HL = 0xD8C8, el anillo de parpadeo
	ld b,00ah		;855a   ; B = 10 entradas
	jr aparca_desde_hl		;855c
dibuja_contador_de_rondas:		; Dibuja en VRAM 0x381D el contador de rondas de 0xD850
	ld hl,0381dh		;855e   ; HL = VRAM 0x381D
	ld a,(0d850h)		;8561   ; A = (0xD850), las rondas que quedan
L_8564:
	call L_856C		;8564
	ld b,001h		;8567
	jp pinta_bcd		;8569
L_856C:
	ld b,a			;856c
	sub 064h		;856d
	jr nc,L_856C		;856f
	ld c,000h		;8571
divide_entre_diez:		; Divide B entre diez restando de diez en diez y contando en el nibble alto de C: convierte un binario pequeno en BCD
	ld a,b			;8573   ; A = el resto que va quedando
	sub 00ah		;8574   ; menos diez
	jr c,junta_las_dos_cifras		;8576   ; por debajo de diez, se acabo
	push af			;8578
	ld a,c			;8579
	add a,010h		;857a   ; una decena mas en el nibble alto de C
	ld c,a			;857c
	pop af			;857d
	ld b,a			;857e
	jr nz,divide_entre_diez		;857f   ; mientras quede, otra vuelta
junta_las_dos_cifras:		; Junta en A el nibble alto (las decenas) y el bajo (las unidades)
	ld a,c			;8581   ; A = las decenas
	or b			;8582   ; mas las unidades
	ret			;8583
dibuja_titulo_y_texto_ya:		; Dibuja el titulo "King's Valley" (la mitad de guiones de dibuja_grupo_del_titulo que no es el logo de Konami) y revela el aviso (PUSH SPACE KEY/PLAY START) entero, sin esperar fotograma a fotograma: la llama revisa_teclado_y_salta_menu cuando el jugador se salta la espera natural
	call L_84A8		;8584   ; dibuja el titulo (guiones 490b/4a97/4aab x22, ver dibuja_grupo_del_titulo)
	xor a			;8587
	ld (0d80ah),a		;8588   ; arranca a cero el contador de revelado del aviso
L_858B:
	call revela_texto_aviso		;858b   ; revela un paso mas del aviso
	jr c,L_858B		;858e   ; mientras siga "en marcha" (acarreo puesto), sigue llamando en el MISMO fotograma: por eso aqui el texto aparece de golpe, y no fotograma a fotograma como en la espera natural
	ret			;8590
revela_texto_aviso:		; Un paso del aviso de la pantalla de titulo: escribe una columna mas de dos filas de texto en VRAM, eligiendo entre dos textos segun el contador (0xD80A, 0-21) -SUPOSICION: PUSH SPACE KEY para 0-8, PLAY START para 9-21, no confirmado cual dibujo es cual, solo que hay dos bases VRAM distintas-
	ld hl,0d80ah		;8591   ; A = paso actual (0xD80A), y lo sube para el siguiente
	ld a,(hl)			;8594
	inc (hl)			;8595
	cp 017h		;8596
	jr nc,L_85CC		;8598
	ld hl,038a5h		;859a
	cp 00ah		;859d
	jr c,L_85A4		;859f
	ld hl,03902h		;85a1   ; ...los siguientes, el segundo (base VRAM distinta)
L_85A4:
	ld c,a			;85a4   ; C = el paso: el indice de columna dentro del texto
	add a,l			;85a5   ; HL += paso: la celda VRAM de esta columna en la fila de arriba
	ld l,a			;85a6
	ld a,c			;85a7
	add a,a			;85a8
	add a,c			;85a9
	add a,0b0h		;85aa
	ld c,a			;85ac
	ld b,003h		;85ad
L_85AF:
	ld a,c			;85af
	call 0004dh		;85b0   ; BIOS WRTVRM - Writes data in VRAM | escribe el patron de esta fila
	ld a,020h		;85b3
	call suma_a_hl		;85b5   ; siguiente fila, una mas abajo en VRAM
	inc c			;85b8   ; siguiente indice de patron
	djnz L_85AF		;85b9   ; repite las dos filas
	ld a,l			;85bb
	sub 00ah		;85bc
	cp 002h		;85be
	jr nc,L_85C9		;85c0
	add a,0f5h		;85c2
L_85C4:
	call 0004dh		;85c4   ; BIOS WRTVRM - Writes data in VRAM
	scf			;85c7
	ret			;85c8
L_85C9:
	xor a			;85c9
	jr L_85C4		;85ca
L_85CC:
	ld de,089ffh		;85cc
	call L_819F		;85cf
	ld de,08dffh		;85d2
	ld hl,03870h		;85d5
	ld bc,0050bh		;85d8
	call dibuja_rectangulo_vram		;85db
	ld de,08e36h		;85de   ; otro guion mas, con su propia direccion y repeticion (L_65af, sin explorar esta tanda)
	ld hl,0386dh		;85e1
	ld bc,00303h		;85e4
	call dibuja_rectangulo_vram		;85e7
	xor a			;85ea   ; A=0: sin acarreo, el aviso ha terminado
	ret			;85eb
L_85EC:
	call pinta_la_fase		;85ec
L_85EF:
	ld de,089e8h		;85ef
	call L_819F		;85f2
	call dibuja_contador_de_rondas		;85f5
	jr L_865C		;85f8
suma_al_marcador:		; Suma DE al marcador de seis cifras en BCD (0xD849-0xD84B), da vida extra al pasar el umbral de 0xD852 y actualiza el record de 0xD843-0xD845 si el marcador lo supera. Solo cuenta con el bit 6 de 0xD802 puesto
	ld a,(0d802h)		;85fa   ; (0xD802): sin el bit 6, la puntuacion no cuenta
	add a,a			;85fd
	ret p			;85fe
	ld hl,0d849h		;85ff   ; HL = 0xD849, el marcador
	ld a,(hl)			;8602
	add a,e			;8603   ; las dos cifras bajas, mas E
	daa			;8604   ; daa: la suma es en BCD, no en binario
	ld (hl),a			;8605
	ld e,a			;8606
	inc l			;8607
	ld a,(hl)			;8608   ; las dos cifras del medio, con el acarreo y D
	adc a,d			;8609
	daa			;860a   ; daa otra vez
	ld (hl),a			;860b
	ld d,a			;860c
	inc hl			;860d
	jr nc,actualiza_el_record		;860e   ; sin desbordar, no hay vida extra que revisar
	ld a,(hl)			;8610
	add a,001h		;8611   ; las dos cifras altas suben una
	daa			;8613   ; y su daa
	ld (hl),a			;8614
	jr nc,revisa_vida_extra		;8615
	ld bc,09999h		;8617
	ld (0d843h),bc		;861a
	ld (0d844h),bc		;861e
	jr L_865C		;8622
revisa_vida_extra:		; El marcador ha pasado de las cuatro cifras: si supera el umbral de 0xD852, sube el umbral 2 en BCD (topado en 0xFF) y da una ronda mas
	ld a,(0d852h)		;8624   ; A = (0xD852), el umbral de la proxima vida extra
	cp (hl)			;8627   ; contra las cifras altas del marcador
	jr nc,actualiza_el_record		;8628   ; sin llegar, nada
	push de			;862a
	push hl			;862b
	add a,002h		;862c   ; el umbral sube 2, en BCD
	daa			;862e
	jr nc,L_8633		;862f
	ld a,0ffh		;8631   ; al desbordar se queda en 0xFF: no habra mas vidas extra
L_8633:
	ld (0d852h),a		;8633   ; guardado
	ld hl,0d850h		;8636
	inc (hl)			;8639
	call dibuja_contador_de_rondas		;863a
	ld a,08ah		;863d
	call reproduce_efecto		;863f   ; y una ronda mas
	pop hl			;8642
	pop de			;8643
actualiza_el_record:		; Compara el marcador con el record de 0xD843-0xD845 y, si lo supera, lo copia y lo repinta; en cualquier caso repinta el marcador
	ld a,(0d845h)		;8644   ; A = las cifras altas del record
	ld b,(hl)			;8647   ; B = las del marcador
	sub b			;8648   ; la resta: quien es mayor
	jr c,guarda_el_record		;8649   ; el marcador gana: nuevo record
	jr nz,repinta_el_marcador		;864b   ; el record gana: solo repinta el marcador
	ld hl,(0d843h)		;864d   ; las cuatro cifras bajas del record
	sbc hl,de		;8650   ; contra las del marcador
	jr nc,repinta_el_marcador		;8652   ; el record sigue ganando
guarda_el_record:		; Copia el marcador al record y lo repinta en VRAM 0x3811
	ld (0d843h),de		;8654   ; las cuatro cifras bajas
	ld a,b			;8658
	ld (0d845h),a		;8659   ; y las dos altas
L_865C:
	ld de,0d845h		;865c   ; DE = 0xD845, el record
	ld hl,03811h		;865f   ; HL = VRAM 0x3811, donde va el record
	call L_866B		;8662
repinta_el_marcador:		; Repinta las tres cifras del marcador en VRAM 0x3807
	ld hl,03807h		;8665   ; HL = VRAM 0x3807, donde va el marcador
	ld de,0d84bh		;8668   ; DE = 0xD84B, las cifras altas del marcador
L_866B:
	ld b,003h		;866b
L_866D:
	ld a,(de)			;866d
pinta_bcd:		; B bytes en BCD desde DE (hacia atras), dos cifras cada uno: los caracteres 0x10 + cifra en HL
	push bc			;866e
	call parte_en_dos_nibbles		;866f   ; decenas y unidades
	ld a,b			;8672   ; la primera cifra: caracter 0x10 + cifra
	add a,010h		;8673
	call 0004dh		;8675   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;8678
	ld a,c			;8679   ; la segunda
	add a,010h		;867a
	call 0004dh		;867c   ; BIOS WRTVRM - Writes data in VRAM
	dec de			;867f   ; el byte anterior
	inc hl			;8680
	pop bc			;8681
	djnz L_866D		;8682
	ret			;8684
parte_en_dos_nibbles:		; Devuelve en B el nibble alto de A y en C el bajo, sin tocar A
	push af			;8685   ; guarda A: el llamador lo necesita entero
	rra			;8686   ; cuatro rra: el nibble alto baja
	rra			;8687
	rra			;8688
	rra			;8689
	and 00fh		;868a   ; B = el nibble alto
	ld b,a			;868c
	pop af			;868d
	and 00fh		;868e   ; C = el nibble bajo
	ld c,a			;8690
	ret			;8691
L_8692:
	call aparca_sat		;8692
	ld hl,07800h		;8695
	ld bc,00300h		;8698
	xor a			;869b
rellena_vram:		; Arma VRAM en HL (prepara_escritura_vdp) y escribe A en el puerto de datos BC veces seguidas: relleno solido de un valor
	call L_8727		;869c   ; arma el puntero VRAM
L_869F:
	ex af,af'			;869f
L_86A0:
	ex af,af'			;86a0   ; exx+ex af,af': entra al juego de registros que trae el C de prepara_escritura_vdp, sin perder el BC/A del llamador
	exx			;86a1
	out (c),a		;86a2   ; out (c),a: escribe el byte de relleno; el VDP autoincrementa la VRAM tras SETWRT
	exx			;86a4
	ex af,af'			;86a5
	dec bc			;86a6   ; BC cuenta lo que falta
	ld a,b			;86a7
	or c			;86a8
	jr nz,L_86A0		;86a9   ; repite hasta BC=0
	ex af,af'			;86ab
	ret			;86ac
relleno_de_guion:		; Variante de rellena_vram para el interprete: el valor a repetir se lee del propio guion en vez de venir en A
	ld a,(de)			;86ad   ; A = el byte de relleno, tomado de (DE)
	inc de			;86ae   ; avanza el guion un byte
	jr L_869F		;86af
copia_guion_a_vram:		; Arma VRAM en HL y copia BC bytes de (DE) tal cual, sin repetir: la otra mitad del lenguaje de guiones
	call L_8727		;86b1
L_86B4:
	ld a,(de)			;86b4   ; A = byte crudo del guion
	exx			;86b5
	out (c),a		;86b6   ; lo escribe en VRAM
	exx			;86b8
	inc de			;86b9   ; avanza el guion
	dec bc			;86ba   ; BC cuenta lo que falta
	ld a,b			;86bb
	or c			;86bc
	jr nz,L_86B4		;86bd   ; repite hasta BC=0
	ret			;86bf
rellena_franja_borde:		; Dibuja un guion mas del grupo del logo (0x889F) y rellena una franja de la pantalla con 0xf0: SUPOSICION, probablemente el color de fondo alrededor del logo, sin confirmar en caliente
	ld de,0889fh		;86c0   ; dibuja el guion 0x889F
	ld hl,02080h		;86c3
	call dibuja_guion_x3_tercios		;86c6
	ld a,0f0h		;86c9   ; remata con un relleno solido de los tres tercios (rellena_x3_tercios)
	ld hl,00080h		;86cb
	ld bc,00180h		;86ce
rellena_x3_tercios:		; Como dibuja_guion_x3_tercios pero con rellena_vram directo (A/HL/BC ya puestos por el llamador) en vez de leer un guion
	ld d,003h		;86d1   ; D=3 tercios
L_86D3:
	push bc			;86d3
	push de			;86d4
	call rellena_vram		;86d5   ; rellena este tercio
	ld de,00800h		;86d8
	add hl,de			;86db   ; el siguiente, 0x800 mas arriba
	pop de			;86dc
	pop bc			;86dd
	dec d			;86de
	jr nz,L_86D3		;86df   ; repite los tres
	ret			;86e1
dibuja_guion_x3_tercios:		; Ejecuta el mismo guion TRES veces, subiendo VRAM +0x800 cada vez: pinta el mismo dibujo en los tres tercios de SCREEN 2
	ld b,003h		;86e2   ; B=3 tercios
L_86E4:
	push bc			;86e4
	push de			;86e5
	call dibuja_guion		;86e6   ; dibuja este tercio completo
	ld de,00800h		;86e9
	add hl,de			;86ec   ; el siguiente tercio, 0x800 mas arriba en VRAM
	pop de			;86ed
	pop bc			;86ee
	djnz L_86E4		;86ef   ; repite los tres
	ret			;86f1

; ----------------------------------------------------------------------
; DATOS tres_tercios_suelto: Codigo que el trazado no alcanza: llama tres
;   veces a 0x86B1 sumando 0x0800 a HL cada vez (los tres tercios de la
;   pantalla).
;   0x86f2..0x8705  (19 bytes)
DATA_tres_tercios_suelto:
	defb 0d9h,006h,003h,0d9h,0c5h,0d5h,0cdh,0b1h,086h,011h,000h,008h,019h,0d1h,0c1h,0d9h	; 86f2  ................
	defb 010h,0f1h,0c9h	; 8702

; ======================================================================
; CODIGO 0x8705..0x8733  (46 bytes)
; ======================================================================


dibuja_guion_con_direccion:		; Variante de dibuja_guion que primero lee dos bytes de (DE) como direccion VRAM inicial (el formato "CON direccion" de las notas de guion_xxx), en vez de recibir HL ya puesto
	ex de,hl			;8705   ; HL := DE, la direccion donde esta el puntero a leer
	ld e,(hl)			;8706   ; E = byte bajo del puntero
	inc hl			;8707
	ld d,(hl)			;8708   ; D = byte alto: DE = el puntero, la direccion VRAM real
	ex de,hl			;8709   ; HL := el puntero (destino VRAM); DE := direccion del puntero + 1
	inc de			;870a   ; DE avanza al primer byte del guion, justo detras del puntero de 16 bits
dibuja_guion:		; El interprete de guiones: arma VRAM en HL y ejecuta comandos de (DE) hasta un 0x00 final (lenguaje documentado arriba: bit 7 puesto = copia cruda, bit 7 a cero = relleno, 0x80 exacto = encadena a OTRO guion via un puntero nuevo)
	call L_8727		;870b   ; arma VRAM en HL para este tramo
L_870E:
	ld a,(de)			;870e   ; C = B0 & 0x7f: la cuenta, sin el bit de modo
	and 07fh		;870f
	ld c,a			;8711
	ld a,(de)			;8712   ; vuelve a leer el mismo byte crudo en A, para distinguir 0x00 de 0x80 mas abajo
	inc de			;8713
	jr nz,despacha_comando_guion		;8714   ; si la cuenta enmascarada no es 0 hay un comando de verdad: al despachador
	cp c			;8716   ; compara el B0 crudo con 0 (C): solo son iguales si B0 era exactamente 0x00
	jr nz,dibuja_guion_con_direccion		;8717   ; si no eran iguales, B0 era 0x80: encadena releyendo un puntero nuevo (otro guion)
	ret			;8719   ; iguales de verdad (B0=0x00): fin del guion
despacha_comando_guion:		; Decide relleno o copia cruda segun el bit 7 de B0, con la cuenta ya en C
	ld b,000h		;871a
	cp c			;871c   ; compara el B0 crudo con la cuenta enmascarada: iguales -> el bit 7 estaba a 0 (relleno); distintos -> estaba a 1 (copia cruda)
	push af			;871d
	call nz,L_86B4		;871e   ; bit 7 a 1: copia cruda de (B0&0x7f) bytes
	pop af			;8721
	call z,relleno_de_guion		;8722   ; bit 7 a 0: relleno, lee un byte mas y lo repite (B0&0x7f) veces
	jr L_870E		;8725   ; vuelve a leer el siguiente comando
L_8727:
	ex af,af'			;8727   ; cambia al AF alternativo: lo que se traiga en C no debe pisar el AF real del llamador
	call 00053h		;8728   ; BIOS SETWRT - Enables VDP to write | SETWRT (BIOS 0x0053): arma la VRAM en HL para escribir
	exx			;872b
	ld a,(00006h)		;872c   ; 0x0006 es la variable de sistema de la BIOS con el puerto de datos del VDP
	ld c,a			;872f
	exx			;8730   ; vuelve al AF y BC reales: C ya esta listo para 'out (c),a' sin que el llamador note nada
	ex af,af'			;8731
	ret			;8732

; ----------------------------------------------------------------------
; DATOS codigo_muerto_4542: Diez bytes que decodifican como la pareja de
;   prepara_escritura_vdp para LEER (call SETRD 0x0050 / exx / ld a,(0x0007) /
;   ld c,a / exx / ret; 0x0007 es la variable de la BIOS con el puerto de
;   LECTURA del VDP, igual que 0x0006 es el de escritura). NADIE la llama: el
;   par 42 45 no aparece en ninguna parte del cartucho. Codigo muerto: el
;   juego nunca lee de la VRAM
;   0x8733..0x873d  (10 bytes)
DATA_codigo_muerto_4542:
	defb 0cdh,050h,000h,0d9h,03ah,007h,000h,04fh,0d9h,0c9h	; 8733  .P..:..O..

; ======================================================================
; CODIGO 0x873d..0x87b1  (116 bytes)
; ======================================================================


voltea_sprites:		; Voltea C sprites de 16x16 en la VRAM. El espejo de un sprite de 16x16 no es solo invertir sus bytes: hay que INTERCAMBIAR ADEMAS sus dos mitades, y eso es lo que hace el baile de 0x4556-0x455C, que escribe 16 bytes, retrocede 16 (`sub 020h`) y repite mientras el bit 4 de E siga a cero. Por eso pasandole destino 0x1B10 el sprite acaba en 0x1B00
	push de			;873d
L_873E:
	ld b,010h		;873e
copia_fila_de_bloque:		; Una fila de voltea_sprites: 16 bytes, y luego el retroceso de 16 que salta a la otra mitad del sprite
	call voltea_una_celda_de_vram		;8740   ; un byte, volteado
	inc hl			;8743
	inc e			;8744   ; la columna siguiente
	djnz copia_fila_de_bloque		;8745
	ld a,e			;8747
	sub 020h		;8748   ; el salto de fila: 0x20 hacia atras
	ld e,a			;874a
	bit 4,e		;874b   ; bit 4 de E: decide si sigue en el mismo tercio
	jr z,L_873E		;874d
	pop de			;874f
	ld a,020h		;8750
	call suma_a_de		;8752   ; el destino avanza 0x20
	dec c			;8755   ; y una fila menos
	jr nz,voltea_sprites		;8756
	ret			;8758
voltea_patrones:		; Voltea C patrones de 8 bytes en los TRES tercios de la tabla. OJO con el `pop hl` de 0x8770: recupera el origen ORIGINAL, no el avanzado, asi que los tres tercios se leen todos del PRIMERO. Sale bien de milagro, porque el cartucho escribe los tres tercios iguales
	ld b,003h		;8759
L_875B:
	push bc			;875b
	push hl			;875c
	push de			;875d
L_875E:
	ld b,008h		;875e
copia_celda_del_bloque:		; Un byte de voltea_patrones: origen y destino avanzan a la vez
	call voltea_una_celda_de_vram		;8760   ; un byte, volteado
	inc hl			;8763
	inc de			;8764
	djnz copia_celda_del_bloque		;8765   ; hasta acabar la fila
	dec c			;8767   ; y una fila menos
	jr nz,L_875E		;8768
	pop hl			;876a
	ld de,00800h		;876b   ; 0x800: el tercio siguiente de la tabla de patrones
	add hl,de			;876e
	ex de,hl			;876f
	pop hl			;8770
	pop bc			;8771
	djnz L_875B		;8772
	ret			;8774
invierte_los_bits:		; Da la vuelta a los ocho bits de A: ocho `rr c` que sacan el bit bajo y ocho `rla` que lo meten por arriba. Es el espejo horizontal de una fila de 8 pixeles
	push bc			;8775
	ld c,a			;8776
	ld b,008h		;8777
L_8779:
	rr c		;8779
	rla			;877b
	djnz L_8779		;877c
	pop bc			;877e
	ret			;877f
voltea_una_celda_de_vram:		; Lee un byte de VRAM (RDVRM), le da la vuelta con invierte_los_bits y lo escribe en la direccion de DE (WRTVRM), dejando HL y DE como estaban
	call 0004ah		;8780   ; BIOS RDVRM - Reads the content of VRAM | lee un byte de VRAM
	call invierte_los_bits		;8783   ; le da la vuelta a los bits
	ex de,hl			;8786
	call 0004dh		;8787   ; BIOS WRTVRM - Writes data in VRAM | y lo escribe en DE
	ex de,hl			;878a
	ret			;878b
prepara_pantalla:		; Silencia el mezclador del PSG (0xb8: los tres tonos sin ruido, el mismo valor que conmuta_ruido_canal_c usa en juego), toca un efecto y borra los 16 KB completos de VRAM antes de cargar los registros VDP
	ld a,0b8h		;878c   ; 0xb8 al mezclador del PSG: tonos ABC sin ruido, igual que en juego
	call L_8F45		;878e
	ld a,02bh		;8791
	call reproduce_efecto		;8793   ; efecto 0x20 -SUPOSICION: probablemente silencio/reset del reproductor antes de arrancar, no confirmado en caliente-
	ld de,00000h		;8796
	ld bc,04000h		;8799
	xor a			;879c
	call rellena_vram		;879d   ; DE=0, BC=0x4000, A=0: borra los 16 KB completos de VRAM desde la direccion 0
carga_registros_vdp:		; Programa los registros R0-R7 del VDP, uno a uno via BIOS WRTVDP, desde la tabla de 8 bytes en 0x87B1
	ld hl,087b1h		;87a0   ; HL=tabla de 8 bytes (un valor por registro), D=8 registros por escribir
	ld d,008h		;87a3
	ld c,000h		;87a5
L_87A7:
	ld b,(hl)			;87a7
	call 00047h		;87a8   ; BIOS WRTVDP - Writes data in the VDP-register | WRTVDP: B=valor, C=numero de registro (0-7 correlativo)
	inc hl			;87ab
	inc c			;87ac
	dec d			;87ad
	jr nz,L_87A7		;87ae
	ret			;87b0

; ----------------------------------------------------------------------
; DATOS tabla_registros_vdp: 8 bytes: valores crudos de R0 a R7 que programa
;   carga_registros_vdp; no desglosados bit a bit en esta tanda
;   0x87b1..0x87b9  (8 bytes)
DATA_tabla_registros_vdp:
	defb 002h,0e2h,00eh,07fh,007h,076h,003h,0e4h	; 87b1  .....v..

; ======================================================================
; CODIGO 0x87b9..0x889f  (230 bytes)
; ======================================================================


lee_entrada_del_jugador:		; Lee la entrada del fotograma: en la tarea 5 sin el modo especial la saca del guion de la demo (0x8812), y en el resto del teclado y el joystick (0x87D9)
	ld hl,0d802h		;87b9   ; HL = 0xD802
	bit 6,(hl)		;87bc   ; bit 6: el modo especial
	jr nz,L_87CC		;87be
	ld a,(0d800h)		;87c0   ; A = la tarea activa
	cp 005h		;87c3   ; solo la tarea 5 usa el guion de la demo
	jr nz,L_87CC		;87c5
entrada_desde_el_guion:		; Toma la entrada del guion de la demo en vez del mando
	call guion_de_la_demo		;87c7   ; el guion de la demo
	jr L_87CF		;87ca
L_87CC:
	call lee_mandos		;87cc   ; en los demas casos, teclado y joystick
L_87CF:
	ld hl,0d809h		;87cf   ; HL = 0xD809, donde vive la entrada del fotograma
guarda_entrada_y_flanco:		; Guarda A en (HL) y deja en (HL-1) solo los bits RECIEN pulsados: los que estan en A y no estaban en la muestra anterior
	ld c,(hl)			;87d2   ; C = la muestra anterior
	ld (hl),a			;87d3   ; guarda la muestra nueva
	xor c			;87d4   ; los bits que han cambiado
	and (hl)			;87d5   ; y de esos, solo los que estan puestos ahora: el flanco de subida
	dec hl			;87d6
	ld (hl),a			;87d7   ; guardado en el byte anterior
	ret			;87d8
lee_mandos:		; A = el joystick del puerto 1 (RDPSG 14, a 1 lo pulsado) OR el teclado: cursores de la fila 8 y la barra, y SELECT (fila 7) como boton B
	ld e,08fh		;87d9   ; 0x8F en el registro 15: el puerto 1
	ld a,00fh		;87db
	call 00093h		;87dd   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,00eh		;87e0   ; el 14: los pines
	di			;87e2
	call 00096h		;87e3   ; BIOS RDPSG - Reads value from PSG-register
	ei			;87e6
	cpl			;87e7   ; a 1 lo pulsado
	and 03fh		;87e8   ; las seis lineas
	push af			;87ea
	ld a,007h		;87eb   ; fila 7: SELECT...
	call 00141h		;87ed   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	cpl			;87f0
	rrca			;87f1   ; ...el bit 6 al 5 (boton B)
	and 020h		;87f2
	ld e,a			;87f4
	ld a,008h		;87f5   ; fila 8: cursores y barra
	call 00141h		;87f7   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	cpl			;87fa
	rrca			;87fb   ; dos rotaciones: izquierda al bit 2
	rrca			;87fc
	ld b,a			;87fd
	and 004h		;87fe
	or e			;8800
	ld c,a			;8801
	ld a,b			;8802
	rrca			;8803   ; dos mas: la derecha (bit 7) al bit 3 y la barra (bit 0) al 4: los que toma 0x18
	rrca			;8804
	ld b,a			;8805
	and 018h		;8806
	or c			;8808
	ld c,a			;8809
	ld a,b			;880a
	rrca			;880b   ; una mas: arriba y abajo (bits 5 y 6) a los bits 0 y 1
	and 003h		;880c
	or c			;880e
	pop bc			;880f
	or b			;8810   ; con el joystick
	ret			;8811
guion_de_la_demo:		; Lee el paso siguiente del guion de la demo: (0xD880) apunta al guion y (0xD882) cuenta lo que le queda al paso actual; el valor 0xFF acaba la demo poniendo 0xD853 a cero
	ld hl,0d882h		;8812   ; HL = 0xD882, lo que queda del paso actual
	dec (hl)			;8815   ; baja uno
	ld b,(hl)			;8816   ; B = lo que queda
	ld hl,(0d880h)		;8817   ; HL = (0xD880), el guion
	ld a,(hl)			;881a   ; A = la entrada de este paso
	push af			;881b
	ld a,b			;881c
	or a			;881d   ; todavia queda paso: se repite la misma entrada
	jr nz,L_8833		;881e
	inc hl			;8820
	ld a,(hl)			;8821   ; A = la duracion del paso siguiente
	cp 0ffh		;8822   ; 0xFF acaba el guion
	jr nz,L_882C		;8824
	xor a			;8826
	ld (0d853h),a		;8827   ; (0xD853) := 0: se acabo la demo
	jr L_8833		;882a
L_882C:
	ld (0d882h),a		;882c   ; la duracion nueva
	inc hl			;882f
	ld (0d880h),hl		;8830   ; y el guion avanza
L_8833:
	pop af			;8833
	ret			;8834
L_8835:
	call lee_mandos		;8835   ; primero, la proteccion anticopia de 0x87D9: desde ROM no hace nada, desde RAM machaca la tarea 1
	ld hl,0d841h		;8838   ; HL=0xD841: la muestra de teclado guardada la vez anterior
	call guarda_entrada_y_flanco		;883b   ; compara la muestra nueva (A -SUPOSICION: se asume dejada por el codigo de mas arriba en el mismo fotograma, no se ha confirmado quien la deja-) con la guardada y devuelve solo los bits recien pulsados (flanco de subida)
	or a			;883e   ; sin ninguna tecla nueva, no hay nada que forzar
	ret z			;883f
	push af			;8840
	ld a,02bh		;8841
	call reproduce_efecto		;8843
	pop af			;8846
	ld b,a			;8847   ; B guarda los bits recien pulsados para el segundo tramo (fuerza_tarea_3_si_hay_input)
	xor a			;8848
	ld (0d804h),a		;8849   ; arranca a cero el contador de fotogramas de la tarea de titulo
	ld a,001h		;884c
	ld hl,0d800h		;884e
	cp (hl)			;8851   ; si la tarea activa YA es la 1, no hace falta forzar nada aqui: al segundo tramo
	jr z,fuerza_tarea_3_si_hay_input		;8852
	ld (hl),a			;8854   ; fuerza la tarea a 1 (titulo): CUALQUIER tecla salta el logo de Konami; verificado en caliente, PC=0x8854 en la transicion 0->1
	call L_8692		;8855   ; limpia la franja de VRAM que ocupaba el logo (rellena_vram)
	call pon_registro_vdp_7		;8858   ; registro 7 del VDP: color de borde para la pantalla de titulo
	jp dibuja_titulo_y_texto_ya		;885b   ; dibuja el titulo "King's Valley" y revela el texto de aviso entero de un tiron (dibuja_titulo_y_texto_ya), no fotograma a fotograma como en la espera natural
fuerza_tarea_3_si_hay_input:		; Segundo tramo de revisa_teclado_y_salta_menu: si la tecla recien pulsada trae alguno de los bits 4-5 (SUPOSICION: probablemente SPACE, el "PUSH SPACE KEY" en pantalla, sin confirmar bit a bit con SNSMAT), arranca la partida/demo de verdad
	ld a,b			;885e   ; recupera los bits recien pulsados guardados en B
	and 030h		;885f   ; se queda solo con los bits 4 y 5
	jr z,L_886F		;8861
	ld hl,0d802h		;8863
	set 6,(hl)		;8866
	ld hl,00003h		;8868
	ld (0d800h),hl		;886b
	ret			;886e
L_886F:
	ld a,b			;886f   ; bits 0-1 de B
	and 003h		;8870
	ret z			;8872   ; a cero: nada
	call L_8885		;8873   ; 0x8885
	ld hl,0d842h		;8876
	ld a,(hl)			;8879
	xor 003h		;887a
	ld (hl),a			;887c
	ret			;887d
L_887E:
	ld bc,03c3dh		;887e
	bit 3,(hl)		;8881
	jr nz,L_8888		;8883
L_8885:
	ld bc,00000h		;8885
L_8888:
	call L_8894		;8888   ; la posicion (0x8894)
	ld a,b			;888b   ; B y C en VRAM, seguidos
	call 0004dh		;888c   ; BIOS WRTVRM - Writes data in VRAM
	ld a,c			;888f
	inc hl			;8890
	jp 0004dh		;8891   ; BIOS WRTVRM - Writes data in VRAM
L_8894:
	ld a,(0d842h)		;8894   ; 0xD842: el modo del editor
	ld hl,03a2bh		;8897   ; en 0x3A2B...
	or a			;889a
	ret z			;889b   ; ...o en 0x3A6B
	ld l,06bh		;889c
	ret			;889e

; ----------------------------------------------------------------------
; DATOS guion_467d: Guion para 0x451A del cartucho, cargado por 0x44CF del
;   cartucho (parte del grupo de 0x42CC del cartucho) (por su puntero; hasta
;   donde los bytes son los del cartucho)
;   0x889f..0x88fc  (93 bytes)
DATA_guion_467d:
	defb 08bh,000h,01ch,022h,063h,063h,063h,022h,01ch,000h,018h,038h,004h,018h,0ceh,07eh	; 889f  ..."ccc"...8...~
	defb 000h,03eh,063h,003h,00eh,03ch,070h,07fh,000h,03eh,063h,003h,00eh,003h,063h,03eh	; 88af  .>c..<p..>c...c>
	defb 000h,00eh,01eh,036h,066h,066h,07fh,006h,000h,07fh,060h,07eh,063h,003h,063h,03eh	; 88bf  ...6ff....`~c.c>
	defb 000h,03eh,063h,060h,07eh,063h,063h,03eh,000h,07fh,063h,006h,00ch,018h,018h,018h	; 88cf  .>c`~cc>..c.....
	defb 000h,03eh,063h,063h,03eh,063h,063h,03eh,000h,03eh,063h,063h,03fh,003h,063h,03eh	; 88df  .>cc>cc>.>cc?.c>
	defb 03ch,042h,099h,0a1h,0a1h,099h,042h,03ch,018h,03ch,018h,008h,010h	; 88ef  <B....B<.<...

; ----------------------------------------------------------------------
; DATOS guion_467d_disco: Guion para 0x451A del cartucho, cargado por 0x44CF
;   del cartucho (parte del grupo de 0x42CC del cartucho). Sigue el guion de
;   0x889F (el de 0x467D del cartucho), con 12 bytes distintos del cartucho.
;   0x88fc..0x89d4  (216 bytes)
DATA_guion_467d_disco:
	defb 003h,000h,088h,03ch,042h,042h,004h,008h,008h,000h,008h,01ch,000h,001h,07eh,004h	; 88fc  ...<BB........~.
	defb 000h,0c1h,01ch,036h,063h,063h,07fh,063h,063h,000h,07eh,063h,063h,07eh,063h,063h	; 890c  ...6cc.cc.~cc~cc
	defb 07eh,000h,03eh,063h,060h,060h,060h,063h,03eh,000h,07ch,066h,063h,063h,063h,066h	; 891c  ~.>c```c>.|fcccf
	defb 07ch,000h,07fh,060h,060h,07eh,060h,060h,07fh,000h,07fh,060h,060h,07eh,060h,060h	; 892c  |..``~``...``~``
	defb 060h,000h,03eh,063h,060h,067h,063h,063h,03fh,000h,063h,063h,063h,07fh,063h,063h	; 893c  `.>c`gcc?.ccc.cc
	defb 063h,000h,03ch,005h,018h,083h,03ch,000h,01fh,004h,006h,08bh,066h,03ch,000h,063h	; 894c  c.<...<.....f<.c
	defb 066h,06ch,078h,07ch,06eh,067h,000h,006h,060h,093h,07fh,000h,063h,077h,07fh,07fh	; 895c  flx|ng..`...cw..
	defb 06bh,063h,063h,000h,063h,073h,07bh,07fh,06fh,067h,063h,000h,03eh,005h,063h,0a3h	; 896c  kcc.cs{.ogc.>.c.
	defb 03eh,000h,07eh,063h,063h,063h,07eh,060h,060h,000h,03eh,063h,063h,063h,06fh,066h	; 897c  >.~ccc~``.>cccof
	defb 03dh,000h,07eh,063h,063h,062h,07ch,066h,063h,000h,03eh,063h,060h,03eh,003h,063h	; 898c  =.~ccb|fc.>c`>.c
	defb 03eh,000h,07eh,006h,018h,001h,000h,006h,063h,082h,03eh,000h,004h,063h,0a4h,036h	; 899c  >.~.....c.>..c.6
	defb 01ch,008h,000h,063h,063h,06bh,06bh,07fh,077h,022h,000h,063h,076h,03ch,01ch,01eh	; 89ac  ...cckk.w".cv<..
	defb 037h,063h,000h,066h,066h,07eh,03ch,018h,018h,018h,000h,07fh,007h,00eh,01ch,038h	; 89bc  7c.ff~<........8
	defb 070h,07fh,000h,003h,024h,004h,000h,090h	; 89cc  p...$...

; ----------------------------------------------------------------------
; DATOS cola_guion_889f: 17 bytes entre el guion de 0x889F y el de 0x89E5;
;   ninguna instruccion trazada apunta a ellos.
;   0x89d4..0x89e5  (17 bytes)
DATA_cola_guion_889f:
	defb 000h,00fh,01fh,0ffh,0ffh,0ffh,0ffh,00fh,000h,000h,0feh,0e0h,0e0h,0c0h,0c0h,080h	; 89d4  ................
	defb 000h	; 89e4

; ----------------------------------------------------------------------
; DATOS guion_47a7: Guion para L_451a, cargado por L_42cc en 0x84A2
;   0x89e5..0x89e8  (3 bytes)
DATA_guion_47a7:
	defb 008h,0ffh,000h	; 89e5

; ----------------------------------------------------------------------
; DATOS guion_texto_marcadores_disco: Guion de texto (ASCII-0x20) con los tres
;   rotulos fijos de la pantalla de juego: "REST " en VRAM 0x3818, "SCORE " en
;   0x3801 y "HI " en 0x380E. Lo dibuja 0x4407 del cartucho. Es el guion de
;   0x47AA del cartucho, corrido aqui a 0x89E8, byte a byte.
;   0x89e8..0x89ff  (23 bytes)
DATA_guion_texto_marcadores_disco:
	defb 018h,038h,032h,025h,033h,034h,020h,0feh,001h,038h,033h,023h,02fh,032h,025h,020h,0feh,00eh,038h,028h,029h,020h,0ffh	; 89e8  .82%34 ..83#/2% ..8() .

; ----------------------------------------------------------------------
; DATOS guiones_de_texto_89ff: Guiones de texto (ASCII-0x20; 0xFE separa, 0xFF
;   acaba): el de 0x89FF lo dibuja 0x85CC y el de 0x8A0E, 0x8411.
;   0x89ff..0x8a3b  (60 bytes)
DATA_guiones_de_texto_89ff:
	defb 08ah,039h,01ah,02bh,02fh,02eh,021h,02dh,029h,000h,011h,019h,018h,015h,0feh,0eah	; 89ff  .9.+/.!-).......
	defb 039h,02dh,02fh,024h,025h,000h,033h,025h,02ch,025h,023h,034h,0feh,02eh,03ah,027h	; 8a0f  9-/$%.3%,%#4..:'
	defb 021h,02dh,025h,0feh,06eh,03ah,025h,024h,029h,034h,0ffh,049h,03ah,030h,035h,033h	; 8a1f  !-%.n:%$)4.I:053
	defb 028h,000h,033h,030h,021h,023h,025h,000h,02bh,025h,039h,0ffh	; 8a2f  (.30!#%.+%9.

; ----------------------------------------------------------------------
; DATOS guion_texto_play_start: Guion de texto: "  PLAY START  " en VRAM
;   0x3A49, el mismo sitio que ocupaba PUSH SPACE KEY. Lo dibuja la tarea 3
;   (0x42A9 del cartucho)
;   0x8a3b..0x8a4c  (17 bytes)
DATA_guion_texto_play_start:
	defb 049h,03ah,000h,000h,030h,02ch,021h,039h,000h,033h,034h,021h,032h,034h,000h,000h	; 8a3b  I:..0,!9.34!24..
	defb 0ffh	; 8a4b

; ----------------------------------------------------------------------
; DATOS guion_texto_game_over_disco: Guion de texto: "GAME OVER" en VRAM
;   0x396B. Lo dibuja tarea_6_decide_repetir (0x4226 del cartucho). Es el
;   guion de 0x47F2 del cartucho, corrido aqui a 0x8A4C, byte a byte.
;   0x8a4c..0x8a58  (12 bytes)
DATA_guion_texto_game_over_disco:
	defb 06bh,039h,027h,021h,02dh,025h,000h,02fh,036h,025h,032h,0ffh	; 8a4c  k9'!-%./6%2.

; ----------------------------------------------------------------------
; DATOS guion_texto_software_disco: Guion de texto en VRAM 0x394A: cinco bytes
;   de dibujo y luego "SOFTWARE ". El llamador no se ha identificado en esta
;   pasada. Es el guion de 0x47FE del cartucho, corrido aqui a 0x8A58, byte a
;   byte.
;   0x8a58..0x8a68  (16 bytes)
DATA_guion_texto_software_disco:
	defb 04ah,039h,00ch,07ah,016h,000h,088h,033h,02fh,026h,034h,037h,021h,032h,025h,000h	; 8a58  J9.z...3/&47!2%.

; ----------------------------------------------------------------------
; DATOS guion_texto_pyramid: Guion de texto: el (c)KONAMI en VRAM 0x3AE1 y
;   "PYRAMID " en 0x3AEB, justo delante del numero de sala que escribe
;   dibuja_numero_de_sala (0x8523), que es quien lo dibuja
;   0x8a68..0x8a7d  (21 bytes)
DATA_guion_texto_pyramid:
	defb 0e1h,03ah,01ah,02bh,02fh,02eh,021h,02dh,029h,0feh,0ebh,03ah,030h,039h,032h,021h	; 8a68  .:.+/.!-)..:092!
	defb 02dh,029h,024h,020h,0ffh	; 8a78

; ======================================================================
; CODIGO 0x8a7d..0x8ace  (81 bytes)
; ======================================================================


prepara_scroll_del_logo:		; Arma el scroll del logo de Konami: cuenta 0xD80A=14 pasos, deja el puntero de patron inicial en 0xD80E, dibuja el patron grafico del logo (guion_dibujo_4874) en la tabla de patrones y rellena una franja con 0xf0
	ld a,00eh		;8a7d   ; 0xD80A=14: cuantos pasos de scroll le quedan a tarea_0_desplaza_logo
	ld (0d80ah),a		;8a7f
	ld hl,03aaah		;8a82   ; 0xD80E: el puntero de patron de partida (lo mueve tarea_0_desplaza_logo)
	ld (0d80eh),hl		;8a85
	ld de,08aceh		;8a88
	ld hl,06300h		;8a8b   ; dibuja el patron del logo en la tabla de patrones (VRAM 0x6300)
	call dibuja_guion_x3_tercios		;8a8e
	ld hl,00300h		;8a91
	ld bc,000d8h		;8a94
	ld a,0f0h		;8a97
	jp rellena_x3_tercios		;8a99   ; remata con un relleno solido de los tres tercios (rellena_x3_tercios)
tarea_0_desplaza_logo:		; Un paso del scroll del logo: sube el puntero de patron 0xD80E en 32 (una fila) y escribe una franja de indices de patron nuevos en su lugar
	ld hl,(0d80eh)		;8a9c   ; HL = puntero de patron actual (0xD80E)
	ld de,0ffe0h		;8a9f   ; -32: sube una fila (el patron "entra" por abajo)
	add hl,de			;8aa2
	ld (0d80eh),hl		;8aa3   ; guarda el nuevo puntero para el siguiente paso
	ld a,060h		;8aa6   ; primera franja: 3 indices de patron desde 0x60
	ld b,003h		;8aa8
	call escribe_franja_de_patrones		;8aaa   ; escribe_franja_de_patrones
	ld bc,00b0ch		;8aad   ; segunda franja: 11 indices mas, siguiendo la cuenta
	call escribe_franja_de_patrones		;8ab0
	ld b,c			;8ab3   ; tercera franja: los que queden (C, de la carga anterior)
	call escribe_franja_de_patrones		;8ab4
	xor a			;8ab7
	call rellena_vram		;8ab8   ; SUPOSICION: limpia algo con relleno de 0 a partir de aqui, la cuenta BC que le llega no se ha verificado
	ld hl,0d80ah		;8abb
	dec (hl)			;8abe   ; cuenta atras el contador de revelado (0xD80A): cuando llegue a 0, tarea_0_logo_konami da el scroll por terminado
	ret			;8abf
escribe_franja_de_patrones:		; Escribe B indices de patron consecutivos (empezando en A) en B celdas VRAM consecutivas desde HL, y devuelve HL+0x20 (la fila siguiente) para encadenar otra franja
	push hl			;8ac0   ; guarda el HL de entrada para calcular la fila siguiente al final
L_8AC1:
	call 0004dh		;8ac1   ; BIOS WRTVRM - Writes data in VRAM | escribe el indice actual
	inc hl			;8ac4   ; siguiente celda VRAM
	inc a			;8ac5   ; siguiente indice de patron
	djnz L_8AC1		;8ac6   ; repite las B celdas de esta franja
	pop de			;8ac8
	ld hl,00020h		;8ac9   ; la fila siguiente: 0x20 mas que el HL de entrada
	add hl,de			;8acc
	ret			;8acd

; ----------------------------------------------------------------------
; DATOS guion_dibujo_4874: Guion para L_451a, cargado por L_4823 (parte del
;   grupo de L_42cc)
;   0x8ace..0x8b65  (151 bytes)
DATA_guion_dibujo_4874:
	defb 00fh,000h,001h,001h,006h,000h,082h,0ffh,0feh,008h,00fh,084h,0c3h,0c7h,0cfh,0dfh	; 8ace  ................
	defb 003h,0ffh,089h,0feh,0fch,0f8h,0f0h,0e0h,0c0h,080h,007h,007h,005h,000h,083h,003h	; 8ade  ................
	defb 0cfh,0dfh,005h,000h,083h,0e1h,0f9h,07dh,005h,000h,083h,0efh,0ffh,0f7h,005h,000h	; 8aee  .......}........
	defb 083h,007h,08fh,09eh,005h,000h,083h,0f0h,0f8h,078h,005h,000h,083h,0f7h,0ffh,0fbh	; 8afe  .........x......
	defb 005h,000h,08bh,08fh,0dfh,0f7h,00ch,01eh,01eh,00ch,000h,01eh,09eh,09eh,008h,00fh	; 8b0e  ................
	defb 090h,0ffh,0ffh,0dfh,0cfh,0c7h,0c3h,0c1h,0c0h,007h,087h,0c7h,0efh,0ffh,0ffh,0ffh	; 8b1e  ................
	defb 0fch,004h,0deh,084h,09eh,09fh,00fh,003h,005h,03dh,083h,07dh,0f9h,0e1h,008h,0e3h	; 8b2e  .........=.}....
	defb 090h,0dch,0c0h,0c7h,0deh,0dch,0deh,0cfh,0c3h,03ch,07ch,0fch,03ch,03ch,07ch,0fch	; 8b3e  .........<|.<<|.
	defb 0deh,008h,0f1h,008h,0e3h,008h,0deh,088h,038h,044h,0bah,0aah,0b2h,0aah,044h,038h	; 8b4e  ........8D....D8
	defb 003h,000h,001h,0ffh,004h,000h,000h	; 8b5e

; ----------------------------------------------------------------------
; DATOS guion_nombre_king: El nombre "King's Valley" del titulo: lo dibuja
;   0x84A8 en los tres tercios (VRAM 0x2480).
;   0x8b65..0x8dce  (617 bytes)
DATA_guion_nombre_king:
	defb 007h,000h,081h,01fh,006h,000h,083h,00fh,01fh,07fh,005h,000h,082h,0ffh,0ffh,004h	; 8b65  ................
	defb 000h,082h,003h,007h,006h,000h,082h,0ffh,0ffh,007h,000h,0adh,007h,00fh,01fh,000h	; 8b75  ................
	defb 07fh,0ffh,000h,000h,0ffh,0ffh,0ffh,000h,0ffh,0ffh,000h,000h,0ffh,0ffh,0ffh,000h	; 8b85  ................
	defb 000h,000h,001h,003h,000h,000h,00fh,000h,000h,000h,0ffh,0ffh,000h,000h,0ffh,000h	; 8b95  ................
	defb 000h,000h,080h,0c0h,0e0h,0f0h,000h,0fch,0feh,005h,0ffh,081h,000h,005h,0ffh,0a1h	; 8ba5  ................
	defb 000h,0ffh,0ffh,0fch,0feh,0ffh,0ffh,0ffh,000h,0ffh,0ffh,000h,000h,000h,080h,0c0h	; 8bb5  ................
	defb 000h,0e0h,0f8h,0ffh,0ffh,000h,0ffh,0ffh,0ffh,000h,000h,0fch,0feh,000h,0ffh,0ffh	; 8bc5  ................
	defb 0ffh,005h,000h,089h,080h,0c0h,0e0h,000h,000h,0ffh,0ffh,000h,000h,004h,0ffh,084h	; 8bd5  ................
	defb 0fch,0feh,000h,000h,004h,0ffh,004h,000h,0aeh,0c0h,0e0h,0f0h,0f8h,00ch,00eh,01fh	; 8be5  ................
	defb 01fh,01fh,03fh,03fh,0e0h,0e0h,03fh,03fh,07fh,07fh,07fh,0ffh,080h,000h,000h,001h	; 8bf5  ..??..??........
	defb 001h,0feh,0feh,003h,003h,007h,0fch,0fch,007h,00fh,0f8h,0f8h,0f0h,01fh,03fh,030h	; 8c05  ..............?0
	defb 0e0h,0e0h,03fh,07fh,0ffh,000h,000h,006h,004h,004h,000h,096h,00fh,000h,000h,000h	; 8c15  ..?.............
	defb 044h,024h,015h,00eh,0fbh,00eh,015h,024h,040h,080h,000h,000h,0feh,000h,000h,080h	; 8c25  D$.....$@.......
	defb 044h,084h,005h,004h,083h,000h,040h,020h,00bh,000h,088h,00fh,01bh,01bh,00dh,006h	; 8c35  D.....@ ........
	defb 003h,001h,002h,009h,003h,082h,007h,00fh,005h,000h,093h,0f3h,0e1h,0c0h,0c1h,0c3h	; 8c45  ................
	defb 006h,0ech,07ch,09eh,0cfh,0cfh,0c7h,0c7h,0c7h,0c3h,0c3h,0c3h,0e3h,0f1h,005h,000h	; 8c55  ..|.............
	defb 087h,0f0h,0e1h,0c3h,081h,000h,000h,007h,004h,003h,088h,083h,083h,083h,0c3h,0c3h	; 8c65  ................
	defb 0c3h,0e3h,0f7h,006h,000h,086h,080h,0c0h,080h,000h,000h,0efh,00bh,0c7h,081h,0efh	; 8c75  ................
	defb 00bh,000h,083h,0deh,0bfh,0e7h,008h,087h,082h,08fh,0dfh,00bh,000h,08dh,001h,087h	; 8c85  ................
	defb 08eh,09ch,09ch,0bch,0bch,0bch,09eh,09fh,08fh,087h,0c1h,00bh,000h,083h,0feh,0fch	; 8c95  ................
	defb 03ch,006h,01ch,084h,03ch,0feh,0feh,0deh,00ah,000h,08eh,061h,0f3h,0f7h,077h,023h	; 8ca5  <...<......a..w#
	defb 060h,040h,006h,003h,007h,00fh,00fh,007h,003h,00ah,000h,08eh,0feh,0ffh,0c3h,0c0h	; 8cb5  `@..............
	defb 0f0h,0fch,03fh,00fh,007h,007h,08fh,0ffh,0ffh,0feh,012h,000h,004h,080h,007h,000h	; 8cc5  ..?.............
	defb 08eh,01fh,073h,0e1h,067h,01fh,03fh,01fh,00fh,007h,007h,003h,003h,001h,001h,00ah	; 8cd5  ..s.g.?.........
	defb 000h,093h,080h,0c7h,0dfh,033h,0c1h,001h,001h,001h,081h,083h,0c3h,0c7h,0e6h,0eeh	; 8ce5  .....3..........
	defb 0fch,0f8h,078h,070h,020h,005h,000h,093h,0c7h,0edh,0e4h,0e2h,0e1h,0e1h,0e1h,0c3h	; 8cf5  ..xp ...........
	defb 0c3h,087h,087h,00eh,00eh,01ch,01dh,01fh,01fh,01fh,00eh,005h,000h,08ah,0ffh,0fdh	; 8d05  ................
	defb 0feh,0dch,08bh,087h,01ch,03ah,0e7h,08fh,004h,007h,085h,003h,083h,003h,007h,00fh	; 8d15  .....:..........
	defb 005h,000h,085h,007h,083h,0c1h,0c1h,081h,008h,001h,086h,081h,081h,083h,086h,0cch	; 8d25  ................
	defb 0efh,005h,000h,082h,0f8h,0f0h,007h,0e0h,08ah,0e1h,0e3h,0e3h,0e1h,0f0h,0e0h,080h	; 8d35  ................
	defb 00eh,07fh,0ffh,005h,000h,082h,007h,003h,008h,001h,004h,081h,085h,0c1h,0c1h,0e6h	; 8d45  ................
	defb 0ech,0efh,005h,000h,082h,0f8h,0f0h,007h,0e0h,08ah,0e1h,0e3h,0e3h,0e1h,0f0h,0e0h	; 8d55  ................
	defb 080h,00eh,07fh,0ffh,005h,000h,082h,00fh,007h,008h,003h,004h,083h,085h,0c3h,0c3h	; 8d65  ................
	defb 0e3h,0e7h,0cfh,005h,000h,08ah,0ffh,0ffh,0c3h,087h,08fh,09ch,0b0h,06eh,07fh,0bbh	; 8d75  .............n..
	defb 005h,0c0h,084h,0e0h,0efh,0ffh,0ffh,005h,000h,087h,08fh,0cfh,0dch,088h,007h,003h	; 8d85  ................
	defb 001h,007h,000h,085h,040h,0e0h,0e0h,0e0h,0c0h,005h,000h,08ah,0f0h,0f8h,073h,0eeh	; 8d95  ....@.........s.
	defb 0c0h,0e0h,0f1h,0fbh,07fh,03eh,007h,03ch,082h,07eh,0ffh,005h,000h,088h,070h,0f8h	; 8da5  .....>.<.~....p.
	defb 0f8h,070h,070h,0e0h,0c0h,080h,00ch,000h,08fh,00ch,01eh,01fh,00fh,000h,000h,000h	; 8db5  .pp.............
	defb 01eh,01eh,03eh,0fch,0f0h,000h,000h,000h,000h	; 8dc5  ..>......

; ----------------------------------------------------------------------
; DATOS guion_8dce: Guion que 0x84B4 dibuja en los tres tercios (VRAM 0x0480).
;   0x8dce..0x8dee  (32 bytes)
DATA_guion_8dce:
	defb 050h,0e0h,05fh,0f0h,082h,0e0h,0efh,00bh,0f0h,091h,0efh,0e0h,0f0h,0f0h,0f0h,0efh	; 8dce  P._.............
	defb 0e0h,0f0h,0f0h,0efh,0e0h,0e0h,0f0h,0f0h,0f0h,0e0h,0efh,003h,0f0h,030h,0a0h,000h	; 8dde  .............0..

; ----------------------------------------------------------------------
; DATOS guion_fondo_titulo: El guion de fondo del titulo: 0x84C1 lo dibuja 23
;   veces, una fila mas abajo cada vez.
;   0x8dee..0x8e3f  (81 bytes)
DATA_guion_fondo_titulo:
	defb 00ah,060h,08bh,080h,080h,090h,090h,0e0h,0e0h,0e0h,070h,070h,050h,050h,003h,040h	; 8dee  .`........ppPP.@
	defb 000h,000h,000h,000h,000h,090h,0a5h,09ah,000h,000h,000h,000h,000h,000h,000h,091h	; 8dfe  ................
	defb 092h,0a6h,09bh,09ah,000h,000h,000h,000h,000h,093h,094h,0a7h,09ch,09ch,09dh,09eh	; 8e0e  ................
	defb 000h,000h,000h,095h,096h,097h,0a8h,09fh,09fh,09fh,0a0h,0a1h,000h,098h,099h,099h	; 8e1e  ................
	defb 099h,0a9h,0a2h,0a2h,0a2h,0a2h,0a3h,0a4h,000h,0aah,000h,0abh,0ach,0adh,000h,0aeh	; 8e2e  ................
	defb 0afh	; 8e3e

; ----------------------------------------------------------------------
; DATOS datos_8e3f: Los datos a los que apunta 0xD880 (lo pone 0x8248, al
;   empezar); acaban en 0xFF.
;   0x8e3f..0x8eb5  (118 bytes)
DATA_datos_8e3f:
	defb 008h,038h	; 8e3f
	defb 005h,008h	; 8e41
	defb 014h,010h	; 8e43
	defb 004h,008h	; 8e45
	defb 014h,010h	; 8e47
	defb 004h,008h	; 8e49
	defb 014h,010h	; 8e4b
	defb 004h,008h	; 8e4d
	defb 014h,008h	; 8e4f
	defb 004h,0d0h	; 8e51
	defb 015h,098h	; 8e53
	defb 00ah,028h	; 8e55
	defb 000h,008h	; 8e57
	defb 00ah,008h	; 8e59
	defb 010h,000h	; 8e5b
	defb 008h,038h	; 8e5d
	defb 005h,008h	; 8e5f
	defb 014h,010h	; 8e61
	defb 004h,008h	; 8e63
	defb 014h,010h	; 8e65
	defb 004h,008h	; 8e67
	defb 014h,010h	; 8e69
	defb 004h,008h	; 8e6b
	defb 014h,010h	; 8e6d
	defb 004h,0a0h	; 8e6f
	defb 009h,048h	; 8e71
	defb 006h,030h	; 8e73
	defb 008h,018h	; 8e75
	defb 000h,010h	; 8e77
	defb 008h,030h	; 8e79
	defb 004h,008h	; 8e7b
	defb 010h,010h	; 8e7d
	defb 000h,008h	; 8e7f
	defb 014h,010h	; 8e81
	defb 004h,008h	; 8e83
	defb 010h,010h	; 8e85
	defb 000h,008h	; 8e87
	defb 014h,010h	; 8e89
	defb 004h,008h	; 8e8b
	defb 010h,010h	; 8e8d
	defb 000h,008h	; 8e8f
	defb 014h,008h	; 8e91
	defb 004h,008h	; 8e93
	defb 018h,018h	; 8e95
	defb 004h,008h	; 8e97
	defb 014h,010h	; 8e99
	defb 004h,030h	; 8e9b
	defb 015h,090h	; 8e9d
	defb 004h,028h	; 8e9f
	defb 008h,008h	; 8ea1
	defb 018h,010h	; 8ea3
	defb 008h,008h	; 8ea5
	defb 018h,010h	; 8ea7
	defb 008h,008h	; 8ea9
	defb 018h,010h	; 8eab
	defb 008h,008h	; 8ead
	defb 018h,010h	; 8eaf
	defb 008h,020h	; 8eb1
	defb 005h,0ffh	; 8eb3

; ======================================================================
; CODIGO 0x8eb5..0x8fa5  (240 bytes)
; ======================================================================


reproduce_efecto:		; Punto de entrada publico (28 llamadas desde el juego): desactiva interrupciones, llama a asigna_canal_y_nota con A=codigo de sonido y restaura todos los registros
	di			;8eb5
	push hl			;8eb6
	push de			;8eb7
	push bc			;8eb8
	push af			;8eb9
	push ix		;8eba
	call asigna_canal_y_nota		;8ebc   ; protege TODO el trabajo del motor de sonido de una interrupcion a mitad, ademas de no tocar ningun registro del llamador
	pop ix		;8ebf
	pop af			;8ec1
	pop bc			;8ec2
	pop de			;8ec3
	pop hl			;8ec4
	ei			;8ec5   ; reactiva las interrupciones justo antes del `ret`, no antes: mientras se restauran los registros el hardware sigue esperando
	ret			;8ec6
asigna_canal_y_nota:		; Con A=codigo de sonido (bit7=empieza con bytes de control, bit6=percusion, bits5-0=nota 0-63), elige el canal fisico y cuantas copias lanzar, y descarta la peticion si ya suena algo de mas prioridad
	ld c,a			;8ec7   ; C = parametro completo (con los bits 6/7); A se enmascara a la nota (0-63) para las comparaciones que siguen
	and 03fh		;8ec8
	ld b,002h		;8eca
	ld hl,0d812h		;8ecc
	cp 00bh		;8ecf
	jr c,grupo_grave		;8ed1
	cp 013h		;8ed3
	jr c,L_8EDE		;8ed5
	inc b			;8ed7
	jr L_8EDE		;8ed8
grupo_grave:		; notas <11: una sola copia y bloque 0xE02C en vez de 0xD810
	dec b			;8eda
	ld hl,0d82eh		;8edb
L_8EDE:
	ld a,(hl)			;8ede   ; compara la nota nueva (C, sin los bits 6/7) contra la que ya suena en el canal elegido (el campo +02, bits5-0): si la nueva es de menor prioridad, `ret c` y no suena
	and 03fh		;8edf
	ld e,a			;8ee1
	ld a,c			;8ee2
	and 03fh		;8ee3
	cp e			;8ee5
	ret c			;8ee6
	add a,a			;8ee7
	ld de,0910bh		;8ee8   ; DE = 0x910B + nota*2: puntero de 16 bits a la palabra de la tabla_periodos_nota que da inicio al guion de esa nota
	call suma_a_de		;8eeb
	dec hl			;8eee   ; HL retrocede 2 bytes, del campo +02 (que acaba de leer) a la BASE del bloque de canal (+00), para que arranca_guion pueda escribir el bloque entero
	dec hl			;8eef
arranca_guion:		; Inicializa el bloque de canal (duracion=1, puntero de guion tomado de la tabla) y, si B>1, repite la misma inicializacion B-1 veces mas 10 bytes mas adelante y con la palabra SIGUIENTE de la tabla
	push hl			;8ef0
	pop ix		;8ef1
	ld (hl),001h		;8ef3   ; duracion=1 y duracion-restante=1: la primera nota se dispara en el siguiente tick sin esperar
	inc hl			;8ef5
	ld (hl),001h		;8ef6
	inc hl			;8ef8
	ld (hl),c			;8ef9   ; el campo +02 (estado) se copia del parametro ORIGINAL sin enmascarar: aqui es donde bit6/bit7 quedan grabados en el canal para el resto de la nota
	inc hl			;8efa
	ld a,(de)			;8efb
	ld (hl),a			;8efc
	inc hl			;8efd
	inc de			;8efe
	ld a,(de)			;8eff
	ld (hl),a			;8f00
	ld (ix+009h),000h		;8f01
	ld a,00ah		;8f05   ; HL += 10 y DE += 2: SUPOSICION, la segunda/tercera copia (B=2 o 3) escribe 10 bytes mas alla del bloque de 14 bytes del canal, dentro de los campos +0A-+0D del MISMO bloque, no en el siguiente canal de la tabla de 0xD810/E01E/E02C -no verificado en caliente, el solape exacto con esos campos no esta comprobado nota a nota-
	call suma_a_hl		;8f07
	inc de			;8f0a
	djnz arranca_guion		;8f0b
	ret			;8f0d
procesa_marca_de_bucle:		; Cuando el guion trae el byte 0xFE: lleva la cuenta de vueltas en +09 y, si no ha llegado al limite (el byte siguiente al 0xFE), salta el puntero de guion a la pareja de bytes que vienen despues; si ha llegado, lo deja pasar y sigue leyendo
	inc hl			;8f0e
	ld a,(ix+009h)		;8f0f   ; compara +09 (vueltas ya dadas) con el byte que sigue al 0xFE (el limite de vueltas del bucle)
	inc a			;8f12
	cp (hl)			;8f13
	jr z,ultima_vuelta		;8f14
	jp m,vuelta_pendiente		;8f16
	dec a			;8f19
vuelta_pendiente:		; actualiza el contador de vueltas (+09) y toma el puntero de 16 bits que sigue al 0xFE como nuevo destino del guion
	ld (ix+009h),a		;8f1a   ; (ix+009h) = numero de vuelta ya cumplida, para compararlo la proxima vez que se llegue aqui
	inc hl			;8f1d
	ld a,(hl)			;8f1e
	ld (ix+003h),a		;8f1f
	inc hl			;8f22
	ld a,(hl)			;8f23
	ld (ix+004h),a		;8f24
	jr sigue_tras_bucle		;8f27
ultima_vuelta:		; contador de vueltas a 0, salta los 2 bytes de destino sin usarlos y avanza el guion 1 byte con procesa_pulso_de_canal
	inc hl			;8f29   ; se salta el puntero de destino sin leerlo: cuando el bucle ya se ha repetido las veces que tocaba, el guion sigue LINEAL despues de los 3 bytes del 0xFE
	inc hl			;8f2a
	xor a			;8f2b
	ld (ix+009h),a		;8f2c
	call avanza_guion		;8f2f
sigue_tras_bucle:		; +00 (duracion restante) se incrementa en 1 -de compensar el `dec` que le espera al volver a entrar por procesa_pulso_de_canal- y vuelve a procesa_pulso_de_canal
	inc (ix+000h)		;8f32
	jp procesa_pulso_de_canal		;8f35
conmuta_ruido_canal_c:		; Solo actua si C=5 (el canal C, la tercera copia del bucle de tick_sonido): pone el registro 7 del PSG (mezclador) a 0xB8 (los tres tonos, sin ruido) si D=1, o 0x9C (tono A+B, ruido C) si D=0
	ld a,c			;8f38
	cp 005h		;8f39
	ret nz			;8f3b
	dec d			;8f3c
	jr z,L_8F43		;8f3d
	ld a,09ch		;8f3f   ; 0x9c: activa el generador de ruido en el canal C y apaga su tono -para percusion-; 0xb8: los tres canales en modo tono normal
	jr L_8F45		;8f41
L_8F43:
	ld a,0b8h		;8f43
L_8F45:
	ld (0d83ah),a		;8f45
	ld e,a			;8f48
	ld a,007h		;8f49
	jp 00093h		;8f4b   ; BIOS WRTPSG - Writes data to PSG-register
tick_sonido:		; Llamada una vez por interrupcion de video (L_401A): re-escribe el ultimo valor del mezclador y recorre los tres bloques de canal (0xD810/E01E/E02C) dando un pulso a cada uno
	ld a,(0d83ah)		;8f4e
	call L_8F45		;8f51
	ld c,001h		;8f54   ; C=1 (registro PSG del tono agudo del canal A) y sube de 2 en 2 -1,3,5- para pasar al canal B y luego al C en cada vuelta del bucle
	ld ix,0d810h		;8f56
	exx			;8f5a
	ld b,003h		;8f5b
	ld de,0000eh		;8f5d   ; DE=0x0E=14: el tamano de un bloque de canal, para que `add ix,de` pase al siguiente
bucle_de_tick:		; Por canal: si el estado (+02) va a agotarse este tick (valor 1) llama primero a guion_especial_canal_c; si el canal sigue activo (+02 != 0) le da un pulso con procesa_pulso_de_canal
	exx			;8f60
	ld a,(ix+002h)		;8f61   ; A = +02 de este canal; `dec a` + `call z` detecta el valor 1 (a punto de acabar) SIN modificar el +02 real, es una copia en A
	push af			;8f64
	dec a			;8f65
	call z,guion_especial_canal_c		;8f66
	pop af			;8f69
	or a			;8f6a
	call nz,procesa_pulso_de_canal		;8f6b
	inc c			;8f6e   ; C += 2: pasa al registro PSG del siguiente canal (agudo de A=1 -> B=3 -> C=5) para la vuelta siguiente del bucle
	inc c			;8f6f
	exx			;8f70
	add ix,de		;8f71
	djnz bucle_de_tick		;8f73
	ret			;8f75
guion_especial_canal_c:		; Solo actua sobre el canal C (C=5): SUPOSICION, cuando la nota esta a punto de apagarse le fuerza un puntero de guion distinto del normal -o reinicia desde una plantilla fija de 4 bytes en 0x8FA8, o avanza +8 el puntero anterior-, en vez de dejar que procesa_pulso_de_canal lea el siguiente byte del guion normal; el proposito musical exacto (que efecto usa este guion aparte) no esta verificado en caliente
	ld a,c			;8f76
	cp 005h		;8f77   ; `cp 005h / ret c`: solo sigue para C=5 (canal C); para A(C=1) o B(C=3) vuelve sin tocar nada
	ret c			;8f79
	ld hl,0d83eh		;8f7a
	ld de,08fa8h		;8f7d
	ld a,(0d83bh)		;8f80   ; 0xD83B=0: reinicia desde la plantilla de 4 bytes de 0x8FA8 (copiada con lddr); 0xD83B!=0: en vez de reiniciar, suma 8 al puntero de 16 bits guardado en 0xE03D/E03E (con acarreo) y sigue desde ahi
	cp 001h		;8f83
	jr c,reinicia_con_plantilla		;8f85
	ld a,008h		;8f87
	add a,(hl)			;8f89
	ld (hl),a			;8f8a
	dec hl			;8f8b
	jr nc,guarda_guion_canal_c		;8f8c
	inc (hl)			;8f8e
guarda_guion_canal_c:		; guarda el puntero calculado (HL-1) como el guion del canal C, igual que hace procesa_marca_de_bucle con el guion normal
	dec hl			;8f8f   ; dec hl: el puntero quedo un byte adelantado (o por el `inc hl` x3 de reinicia_con_plantilla, o por la suma de 8 de guion_especial_canal_c), se corrige aqui antes de guardarlo
	ld (ix+003h),l		;8f90
	ld (ix+004h),h		;8f93
	ret			;8f96
reinicia_con_plantilla:		; copia hacia atras (lddr) los 4 bytes de 0x8FA8 a 0xD83B-E03E antes de calcular el puntero
	push bc			;8f97
	ex de,hl			;8f98
	ld bc,00004h		;8f99
	lddr		;8f9c   ; lddr hacia atras (HL y DE decrecen): copia los 4 bytes en el MISMO orden aunque el destino este mas bajo que el origen
	ex de,hl			;8f9e
	pop bc			;8f9f
	inc hl			;8fa0
	inc hl			;8fa1
	inc hl			;8fa2
	jr guarda_guion_canal_c		;8fa3

; ----------------------------------------------------------------------
; DATOS tabla_e03b: Cuatro bytes copiados a 0xD83B-0xD83E por el lddr de
;   0x7B80 del cartucho (puntero final en 0x7B66 del cartucho)
;   0x8fa5..0x8fa9  (4 bytes)
DATA_tabla_e03b:
	defb 001h,021h,0b0h,061h	; 8fa5

; ======================================================================
; CODIGO 0x8fa9..0x9101  (344 bytes)
; ======================================================================


procesa_pulso_de_canal:		; Un tick de un canal ya activo: si toca tono (bit6 de +02 a 0) le dice al mezclador que este canal usa tono; si el estado es negativo (fase de caida) va a procesa_caida; si no, cuenta atras la duracion de la nota y, si aun no llega a 0, no hace nada mas este tick
	bit 6,a		;8fa9
	ld d,001h		;8fab
	call z,conmuta_ruido_canal_c		;8fad   ; solo si bit6=0 (tono, no percusion) llama a conmuta_ruido_canal_c con D=1: en modo percusion no hace falta, ya lo puso escribe_periodo_de_ruido
	ld a,(ix+002h)		;8fb0
	or a			;8fb3
	jp m,procesa_caida		;8fb4   ; bit7 de +02 puesto = fase de caida (la nota ya solto la tecla y se esta apagando): salta a procesa_caida en vez de leer un comando nuevo
	dec (ix+000h)		;8fb7
	ret nz			;8fba
lee_comando_de_guion:		; Lee el siguiente byte del guion: 0xFE = marca de bucle (procesa_marca_de_bucle), 0xFF = fin de guion (silencia el canal), el resto es un comando de nota o de control
	ld l,(ix+003h)		;8fbb
	ld h,(ix+004h)		;8fbe
	ld a,(hl)			;8fc1
	cp 0feh		;8fc2   ; 0xFE es la marca de repeticion (bucle), 0xFF es el silencio final; ningun otro valor del guion puede confundirse con ellos porque las notas ocupan como mucho el rango 0x00-0xCF (ver lee_comando_de_guion mas abajo)
	jp z,procesa_marca_de_bucle		;8fc4
	jr nc,fin_de_guion		;8fc7
	bit 7,(ix+002h)		;8fc9   ; si el bit7 de +02 esta puesto (se llega aqui tras una fase de caida completa, ver procesa_caida) el byte se interpreta como posible comando de control (0xD0 en adelante); si no, se asume nota corriente y se pasa directo a compara_nibble_de_nota
	jp nz,procesa_comando_de_control		;8fcd
	and 0f0h		;8fd0
	cp 020h		;8fd2
	ld a,(hl)			;8fd4
	jr nz,compara_nibble_de_nota		;8fd5
	and 00fh		;8fd7
	ld (ix+001h),a		;8fd9
	inc hl			;8fdc
	ld a,(hl)			;8fdd
compara_nibble_de_nota:		; El nibble alto del byte distingue una nota de ruido (0x1_, un periodo de ruido explicito) de una nota de tono corriente
	ld b,a			;8fde
	and 0f0h		;8fdf
	cp 010h		;8fe1   ; 0x1_: la nota es de RUIDO (periodo explicito en el propio comando), no de tono; cualquier otro nibble alto sigue por el camino de tono normal
	jr nz,nota_de_tono		;8fe3
	ld a,(hl)			;8fe5
	and 01fh		;8fe6
	ld e,a			;8fe8
	inc hl			;8fe9
	bit 4,(hl)		;8fea
	ld b,(hl)			;8fec
	jr nz,escribe_periodo_de_ruido		;8fed   ; bit4 del byte siguiente al del ruido: si esta puesto usa el periodo (E) tal cual, si no le resta 0x10 antes de escribirlo -SUPOSICION: un ajuste fino de un semitono, no verificado en caliente-
	ld a,e			;8fef
	sub 010h		;8ff0
	ld e,a			;8ff2
escribe_periodo_de_ruido:		; Envia el periodo de ruido (E, con -0x10 si el bit4 del byte siguiente estaba puesto) al registro 6 del PSG (el periodo de ruido es GLOBAL, compartido por los tres canales) y activa el ruido en el canal C via conmuta_ruido_canal_c
	res 4,b		;8ff3
	dec hl			;8ff5
	ld a,006h		;8ff6   ; reg 6 del PSG = periodo de ruido (unico y global, no hay uno por canal en el AY-3-8910)
	call 00093h		;8ff8   ; BIOS WRTPSG - Writes data to PSG-register
	ld d,000h		;8ffb
	call conmuta_ruido_canal_c		;8ffd
	inc hl			;9000
nota_de_tono:		; Si el canal esta en modo percusion (bit6 de +02) trata el byte como parametro directo; si no, sigue el camino de tono normal con nibbles de nota+duracion
	bit 6,(ix+002h)		;9001   ; en modo percusion el mismo byte que en tono normal seria "nibble alto+nibble bajo de nota" se pasa entero como parametro B a dispara_duracion_y_volumen, sin separar nibbles
	jr z,tono_con_periodo_explicito		;9005
	ld a,(hl)			;9007
	call avanza_guion		;9008
	ld a,b			;900b
	jr dispara_duracion_y_volumen		;900c
tono_con_periodo_explicito:		; Combina el nibble alto del comando con el byte siguiente (XOR) y escribe el periodo de 16 bits resultante directo en el PSG via escribe_periodo, sin pasar por la tabla_periodos_nota
	and 0f0h		;900e
	ld b,a			;9010
	xor (hl)			;9011   ; D = nibble alto del comando XOR el byte siguiente (E): SUPOSICION, una forma de codificar el periodo alto en menos bytes que un word completo, no verificada con partituras reales
	ld d,a			;9012
	inc hl			;9013
	ld e,(hl)			;9014
	call avanza_guion		;9015
	ex de,hl			;9018
	call escribe_periodo		;9019   ; escribe DE en el PSG (via escribe_periodo) ANTES de terminar de calcular la forma/volumen: el tono suena con el periodo nuevo aunque el volumen se ajuste despues
	ld a,b			;901c
	rrca			;901d
	rrca			;901e
	rrca			;901f
	rrca			;9020
dispara_duracion_y_volumen:		; Copia la duracion (+01) al contador (+00), calcula cuando debe empezar la fase de caida (+08 = +0C + duracion) y va a escribe_volumen
	ld h,a			;9021
	ld e,(ix+001h)		;9022   ; +01 (duracion en ticks, calculada por calcula_duracion o fijada por dispara_nota) se copia a +00: es el contador que procesa_pulso_de_canal ira bajando cada tick
	ld (ix+000h),e		;9025
	ld a,(ix+00ch)		;9028
	add a,e			;902b
	ld (ix+008h),a		;902c
	jr escribe_volumen		;902f
fin_de_guion:		; Byte 0xFF: pone a 0 los contadores de repeticion (+09) y de nibble guardado (+0B), silencia el canal en el mezclador (conmuta_ruido_canal_c con D=1, modo tono) y borra el estado (+02=0), dejando el canal libre para la siguiente peticion
	xor a			;9031
	ld (ix+009h),a		;9032
	ld (ix+00bh),a		;9035
	ld d,001h		;9038
	call conmuta_ruido_canal_c		;903a
	xor a			;903d
	ld (ix+002h),a		;903e   ; +02=0: la comprobacion `or a; call nz,procesa_pulso_de_canal` de bucle_de_tick ya no volvera a llamar a este canal hasta la proxima asigna_canal_y_nota
	ld h,a			;9041
	jr escribe_volumen		;9042
procesa_caida:		; Cuenta atras el contador de caida (+00); si tambien llega a 0 vuelve a lee_comando_de_guion; si no, ajusta el limite auxiliar (+08) contra +0D y hace bajar el volumen (+07) un paso via escribe_volumen
	dec (ix+000h)		;9044   ; mismo campo +00 que ya conto la duracion de la nota, reutilizado ahora como cuenta atras de la caida
	jp z,lee_comando_de_guion		;9047
	dec (ix+008h)		;904a   ; +08 (el limite auxiliar) tambien baja cada tick, en paralelo a +00: cuando los dos coinciden se compara contra +0D mas abajo
	ld a,(ix+008h)		;904d
	cp (ix+000h)		;9050
	jr nz,ajusta_limite_de_caida		;9053
	ld e,a			;9055
	ld a,(ix+00dh)		;9056
	cp e			;9059
	ld a,e			;905a
	jr nc,un_paso_de_caida		;905b
	ret			;905d
ajusta_limite_de_caida:		; decrementa el limite auxiliar (+08) cuando no coincide todavia con el contador principal
	dec (ix+008h)		;905e   ; +08 sigue bajando solo hasta alcanzar a +00; a partir de ahi ajusta_limite_de_caida ya no se llama (ver la comparacion de procesa_caida)
un_paso_de_caida:		; resta 1 al volumen guardado (+07); si ya era negativo no escribe nada mas (nota completamente apagada)
	ld a,(ix+007h)		;9061
	dec a			;9064   ; `dec a / ret m`: en cuanto +07 pasa de 0 a negativo, el volumen deja de bajarse y de escribirse: la nota queda en silencio para siempre hasta la proxima asigna_canal_y_nota
	ret m			;9065
	ld (ix+007h),a		;9066
	ld h,a			;9069
escribe_volumen:		; Calcula el registro de volumen del PSG (8, 9 o 10 segun el canal A/B/C, con `rrca`+0x88 sobre C=1/3/5) y le escribe H
	ld a,c			;906a
	rrca			;906b
	add a,088h		;906c   ; `rrca` + 0x88 sobre C=1/3/5 da 8/9/10 modulo 256: el mismo truco aritmetico que separa canal A/B/C en otras rutinas, sin tabla de consulta
	ld e,h			;906e
	jp 00093h		;906f   ; BIOS WRTPSG - Writes data to PSG-register
procesa_comando_de_control:		; Lee una posible cadena de bytes de control (0xD0-0xFF) antes de la nota: 0xD_ guarda un nibble en +0A, 0xF_ guarda dos bytes en +0C/+0D, 0xE_ con el bit 3 puesto guarda un nibble en +0B y VUELVE a leer otro byte de control
	ld a,(hl)			;9072   ; se llega aqui solo cuando lee_comando_de_guion detecto bit7=1 en +02 (justo tras una caida completa): el guion puede traer varios bytes de "configuracion" antes de la proxima nota real
	and 0f0h		;9073
	cp 0d0h		;9075
	ld a,(hl)			;9077
	jr nz,L_9081		;9078
	and 00fh		;907a
	ld (ix+00ah),a		;907c   ; 0xD_: nibble bajo -> +0A (el multiplicador de duracion que usa +0A en compara_nibble_de_nota mas abajo)
	inc hl			;907f
	ld a,(hl)			;9080
L_9081:
	cp 0f0h		;9081   ; byte < 0xF0: no es un comando 0xF, se salta directo a comando_0e con el byte ya leido en A
	jr c,comando_0e		;9083
	and 00fh		;9085
	ld (ix+006h),a		;9087   ; 0xF_: nibble bajo -> +06 (forma por defecto), y los DOS bytes que siguen -> +0C y +0D (limites de la fase de caida)
	inc hl			;908a
	ld a,(hl)			;908b
	ld (ix+00ch),a		;908c
	inc hl			;908f
	ld a,(hl)			;9090
	ld (ix+00dh),a		;9091
	inc hl			;9094
	ld a,(hl)			;9095
comando_0e:		; Si el bit 3 del nibble esta puesto, lo guarda en +0B y vuelve a procesa_comando_de_control (pueden encadenarse varios comandos de control seguidos); si no, es el ultimo y cae en dispara_nota
	cp 0e0h		;9096
	jr c,dispara_nota		;9098
	and 00fh		;909a
	bit 3,a		;909c   ; bit3 del nibble: distingue los dos "tipos" de comando 0xE (uno alimenta +0B y encadena, el otro alimenta +05 -la octava- y es el ultimo de la cadena)
	jr z,comando_0e_sin_bit3		;909e
	ld (ix+00bh),a		;90a0
	inc hl			;90a3
	jr procesa_comando_de_control		;90a4
comando_0e_sin_bit3:		; guarda el nibble en +05 (la octava) en vez de +0B
	ld (ix+005h),a		;90a6
	inc hl			;90a9
	ld a,(hl)			;90aa
dispara_nota:		; El nibble bajo del byte es la duracion en unidades de +0A: si es 0 usa +0A directo, si no lo multiplica por el nibble (bucle en calcula_duracion)
	and 00fh		;90ab
	ld b,a			;90ad
	ld a,(ix+00ah)		;90ae
	jr z,nota_final		;90b1
calcula_duracion:		; A += (+0A), repetido B veces: multiplicacion de +0A por el nibble de duracion via sumas sucesivas
	add a,(ix+00ah)		;90b3
	djnz calcula_duracion		;90b6
nota_final:		; Guarda la duracion calculada en +01, lee y consume el byte de NOTA (avanza el guion con avanza_guion), y separa su nibble alto (octava) del nibble bajo
	ld (ix+001h),a		;90b8
	ld a,(hl)			;90bb
	call avanza_guion		;90bc
	and 0f0h		;90bf   ; el nibble ALTO del byte de nota, rotado 4 veces a B: es el INDICE dentro de tabla_periodos_nota (0-9 validos), no la octava -la octava de verdad esta en +05, ver arranca_con_forma_elegida y el bucle de abajo-
	rrca			;90c1
	rrca			;90c2
	rrca			;90c3
	rrca			;90c4
	ld b,a			;90c5
	sub 00ch		;90c6   ; resta 12 al indice: si ERA 12 (0x0C) A queda en 0 y ese 0 es lo que se guarda como forma en +07; en cualquier otro valor se descarta A y se usa la forma por defecto de +06 -SUPOSICION: 0x0C parece un codigo de nota especial (silencio o repetir), pero B sigue valiendo 12 para el indice de tabla_periodos_nota de la linea siguiente, fuera de las 10 entradas validas (0-9); no esta comprobado si una partitura real llega a usar ese valor-
	jr z,arranca_con_forma_elegida		;90c8
	ld a,(ix+006h)		;90ca
arranca_con_forma_elegida:		; Guarda en +07 el valor que trae A (0 si el indice era 0x0C, la forma por defecto de +06 en cualquier otro caso), dispara duracion/volumen y calcula el periodo final: base de tabla_periodos_nota[B] desplazado a la izquierda tantas veces como octavas hay en +05
	ld (ix+007h),a		;90cd
	call dispara_duracion_y_volumen		;90d0
	ld a,b			;90d3
	ld hl,09101h		;90d4
	call suma_a_hl		;90d7   ; HL = 0x9101 + B (el indice 0-9 de antes): byte base de tabla_periodos_nota para esta nota dentro de la octava
	ld l,(hl)			;90da
	ld h,000h		;90db
	ld a,(ix+005h)		;90dd
	or a			;90e0
	jr z,bit_de_redondeo		;90e1
	ld b,a			;90e3   ; B = +05 (la octava, guardada por un comando de control anterior): el bucle de abajo dobla el periodo base una vez por octava -periodo mayor = frecuencia menor, asi que mas octavas de +05 significa un tono MAS GRAVE, no mas agudo-
L_90E4:
	add hl,hl			;90e4
	djnz L_90E4		;90e5
bit_de_redondeo:		; si +0B tiene algo guardado, suma 1 al periodo final antes de escribirlo
	ld a,(ix+00bh)		;90e7
	or a			;90ea
	jr z,escribe_periodo		;90eb
	inc hl			;90ed
escribe_periodo:		; Escribe un periodo de 16 bits en el PSG: el byte alto en el registro de tono fino (C=1/3/5) y el bajo en el registro de tono grueso (C-1=0/2/4)
	ld a,c			;90ee   ; el periodo: el registro alto...
	ld e,h			;90ef
	call 00093h		;90f0   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,c			;90f3
	dec a			;90f4
	ld e,l			;90f5
	jp 00093h		;90f6   ; BIOS WRTPSG - Writes data to PSG-register
avanza_guion:		; Ayudante de una instruccion: avanza el puntero de guion un byte y lo guarda en +03/+04 (el mismo patron que palabra_de_tabla pero de un solo byte)
	inc hl			;90f9
	ld (ix+003h),l		;90fa
	ld (ix+004h),h		;90fd
	ret			;9100

; ----------------------------------------------------------------------
; DATOS tabla_periodos_nota: 10 bytes, periodo base por nota dentro de la
;   octava (0-9), leido byte a byte por 0x7CB9 del cartucho (ld hl,07ceah /
;   0x4010 del cartucho) y desplazado por octava
;   0x9101..0x910b  (10 bytes)
DATA_tabla_periodos_nota:
	defb 06ah,064h,05fh,059h,054h,050h,04bh,047h,043h,03fh	; 9101  jd_YTPKGC?

; ----------------------------------------------------------------------
; DATOS datos_del_sonido: Los datos del motor de sonido: tabla de punteros por
;   nota desde 0x910B (DE = 0x910B + nota*2, en 0x8EE8) y los guiones a los
;   que apuntan. Son los de 0x7CEA-0x7FF7 del cartucho con cambios: 400 de los
;   771 bytes del bloque de 0x7CF4 son iguales.
;   0x910b..0x9543  (1080 bytes)
DATA_datos_del_sonido:
	defb 03ch,038h,067h,091h,067h,091h,0e0h,091h,0b9h,091h,0c5h,091h,0cch,091h,068h,091h	; 910b  <8g.g.........h.
	defb 08fh,091h,0a5h,091h,0a3h,093h,032h,092h,089h,092h,0b0h,093h,0cch,093h,0fbh,092h	; 911b  ......2.........
	defb 00bh,093h,02dh,094h,039h,094h,0e7h,094h,02ch,095h,042h,095h,093h,094h,0afh,094h	; 912b  ..-.9...,.B.....
	defb 0cbh,094h,045h,094h,05dh,094h,077h,094h,0e8h,093h,0feh,093h,016h,094h,0c7h,092h	; 913b  ..E.].w.........
	defb 0c8h,092h,0e1h,092h,056h,093h,057h,093h,07ch,093h,01ch,093h,01dh,093h,034h,093h	; 914b  ....V.W.|.....4.
	defb 0fch,091h,00eh,092h,020h,092h,067h,091h,067h,091h,067h,091h,0ffh,0d1h,0fch,003h	; 915b  .... .g.g.g.....
	defb 003h,0e2h,000h,0c0h,010h,0c0h,020h,0c0h,020h,0c0h,040h,080h,040h,080h,0ceh,0fdh	; 916b  ...... . .@.@...
	defb 000h,0c0h,010h,0c0h,020h,0c0h,020h,0c0h,040h,080h,040h,080h,0ceh,0d2h,0c6h,0feh	; 917b  .... . .@.@.....
	defb 002h,068h,091h,0ffh,021h,0e0h,0a0h,0e0h,0c0h,0e0h,0e0h,0d0h,060h,0d0h,080h,0d0h	; 918b  .h..!.......`...
	defb 0a0h,0d0h,020h,0c0h,040h,0c0h,060h,0c0h,080h,0ffh,022h,0d0h,054h,000h,000h,0d0h	; 919b  .. .@.`...".T...
	defb 050h,000h,000h,0d0h,047h,0d0h,042h,000h,000h,0d0h,038h,0d0h,033h,0ffh,022h,0c1h	; 91ab  P...G.B...8.3.".
	defb 052h,0e0h,074h,0c0h,091h,0f0h,074h,0d0h,075h,0ffh,022h,01ch,01fh,008h,016h,00ch	; 91bb  R.t...t.u.".....
	defb 0ffh,021h,0e0h,078h,0c0h,070h,0c0h,068h,0e0h,063h,0d0h,05ah,0d0h,053h,0b0h,053h	; 91cb  .!.x.p.h.c.Z.S.S
	defb 090h,053h,050h,053h,0ffh,026h,0f6h,094h,0f6h,08fh,0f6h,08fh,0f6h,08ah,0e6h,085h	; 91db  .SPS.&..........
	defb 0e6h,080h,0d6h,07ah,0d6h,075h,0c6h,070h,0c6h,06ah,0b6h,085h,0a6h,070h,096h,06ah	; 91eb  ...z.u.p.j...p.j
	defb 0ffh,026h,0e1h,080h,0e2h,080h,0d2h,000h,0d3h,000h,0c2h,080h,0c3h,080h,0b3h,000h	; 91fb  .&..............
	defb 0b4h,000h,0ffh,026h,0e0h,080h,0e1h,080h,0d1h,000h,0d2h,000h,0c1h,080h,0c2h,080h	; 920b  ...&............
	defb 0b2h,000h,0b3h,000h,0ffh,026h,0e1h,000h,0e1h,000h,0d1h,080h,0d2h,080h,0c2h,000h	; 921b  .....&..........
	defb 0c3h,000h,0b2h,080h,0b3h,080h,0ffh,0d8h,0fch,003h,003h,0e2h,042h,050h,042h,050h	; 922b  ............BPBP
	defb 080h,0c0h,090h,0c0h,0b0h,090h,080h,050h,042h,050h,041h,021h,011h,021h,043h,082h	; 923b  .......PBPA!.!C.
	defb 090h,082h,090h,0b0h,0c0h,0e1h,000h,0c0h,030h,000h,0e2h,0b0h,090h,080h,090h,0b0h	; 924b  ........0.......
	defb 090h,080h,0c0h,050h,0c0h,042h,050h,041h,0b0h,090h,0b0h,0e1h,000h,030h,040h,030h	; 925b  ...P.BPA.....0@0
	defb 0c0h,000h,0c0h,0e2h,0b2h,0e1h,000h,0e2h,0b1h,0b0h,090h,0b0h,0e1h,000h,030h,040h	; 926b  ..............0@
	defb 060h,040h,030h,000h,0e2h,0b2h,0e1h,000h,0e2h,0b3h,0feh,0ffh,032h,092h,0d8h,0fch	; 927b  `@0.........2...
	defb 003h,003h,0e3h,041h,080h,080h,040h,0c0h,081h,0feh,004h,08eh,092h,051h,090h,090h	; 928b  ...A..@......Q..
	defb 050h,0c0h,091h,0feh,002h,098h,092h,041h,080h,080h,040h,0c0h,081h,0feh,002h,0a2h	; 929b  P......A..@.....
	defb 092h,031h,090h,090h,0e4h,0b0h,0c0h,0e3h,091h,0feh,003h,0ach,092h,031h,090h,090h	; 92ab  .1...........1..
	defb 0e4h,0b0h,0e3h,030h,060h,0b0h,0feh,0ffh,089h,092h,0feh,0ffh,0e8h,0d6h,0fch,001h	; 92bb  ...0`...........
	defb 001h,0e1h,001h,011h,041h,051h,041h,011h,001h,0e2h,0a1h,0e1h,000h,010h,000h,010h	; 92cb  ....AQA.........
	defb 000h,010h,000h,010h,003h,0ffh,0d6h,0fbh,001h,001h,0e3h,0b1h,0e2h,011h,041h,051h	; 92db  ..............AQ
	defb 041h,011h,001h,0e3h,0a1h,0e2h,000h,010h,000h,010h,000h,010h,000h,010h,003h,0ffh	; 92eb  A...............
	defb 0d4h,0fch,003h,003h,0e1h,000h,040h,070h,0e0h,000h,040h,000h,0e1h,070h,040h,0ffh	; 92fb  ......@p..@..p@.
	defb 0d4h,0fch,003h,003h,0e2h,070h,0e1h,000h,040h,070h,0e0h,000h,0e1h,070h,040h,000h	; 930b  .....p..@p...p@.
	defb 0ffh,0e8h,0dah,0fch,002h,002h,0e1h,073h,0b3h,0a3h,083h,080h,070h,040h,030h,040h	; 931b  .......s....p@0@
	defb 0c0h,070h,0c0h,0d5h,080h,0a0h,0dah,083h,0ffh,0dah,0fdh,002h,002h,0e2h,070h,080h	; 932b  .p............p.
	defb 0a0h,0b0h,0e1h,020h,0c0h,0e2h,0b0h,0c0h,0a0h,0c0h,080h,0c0h,0d5h,0a0h,0b0h,0dah	; 933b  ... ............
	defb 0a2h,080h,070h,040h,030h,040h,0c0h,070h,0c0h,084h,0ffh,0e8h,0d4h,0fch,001h,001h	; 934b  ..p@0@.p........
	defb 0e0h,021h,0c1h,0e1h,091h,0c1h,0e0h,001h,0e1h,0a1h,091h,0c1h,071h,0a1h,0e0h,011h	; 935b  .!..........q...
	defb 0e1h,0a1h,097h,031h,021h,031h,061h,091h,071h,091h,0a1h,091h,071h,061h,031h,027h	; 936b  ...1!1a.q...qa1'
	defb 0ffh,0d3h,0fbh,001h,001h,0e1h,0c0h,0d4h,021h,0c1h,0e2h,091h,0c1h,0e1h,001h,0e2h	; 937b  ........!.......
	defb 0a1h,091h,0c1h,071h,0a1h,0e1h,011h,0e2h,0a1h,097h,031h,021h,031h,061h,091h,071h	; 938b  ...q......1!1a.q
	defb 091h,0a1h,091h,071h,061h,031h,027h,0ffh,0d4h,0fdh,003h,003h,0e2h,070h,060h,070h	; 939b  ...qa1'......p`p
	defb 0e1h,070h,060h,071h,0ffh,0d1h,0fch,001h,001h,0e3h,001h,001h,051h,051h,021h,021h	; 93ab  .p`q........QQ!!
	defb 071h,071h,0ceh,051h,051h,091h,091h,071h,071h,0b1h,0b1h,091h,091h,0e3h,001h,001h	; 93bb  qq.QQ..qq.......
	defb 0ffh,0d1h,0fch,001h,001h,0e2h,001h,001h,051h,051h,021h,021h,071h,071h,0cfh,051h	; 93cb  ........QQ!!qq.Q
	defb 051h,091h,091h,071h,071h,0b1h,0b1h,091h,091h,0e1h,001h,001h,0ffh,0d6h,0fch,003h	; 93db  Q..qq...........
	defb 003h,0e2h,0b2h,0b0h,0d7h,0b0h,070h,0d8h,090h,0d6h,0b1h,0e1h,020h,020h,041h,000h	; 93eb  ......p.....  A.
	defb 040h,07bh,0ffh,0d6h,0fch,003h,003h,0e2h,072h,070h,0d7h,070h,020h,0d8h,050h,0d6h	; 93fb  @{......rp.p .P.
	defb 071h,0b0h,0b0h,0e1h,001h,0e2h,090h,0e2h,000h,02bh,0ffh,0d6h,0fch,003h,003h,0e2h	; 940b  q........+......
	defb 022h,020h,0d7h,020h,0e3h,0b0h,0d8h,0e2h,020h,0d6h,021h,070h,070h,091h,050h,090h	; 941b  " . .... .!pp.P.
	defb 0bbh,0ffh,0d4h,0fch,003h,003h,0e1h,070h,0e0h,040h,070h,040h,070h,0ffh,0d4h,0fch	; 942b  .......p.@p@p...
	defb 003h,003h,0e1h,040h,0e0h,000h,040h,000h,040h,0ffh,028h,0d0h,035h,0c0h,035h,0b0h	; 943b  ...@..@.@.(.5.5.
	defb 035h,0a0h,035h,090h,035h,080h,035h,070h,035h,060h,035h,050h,035h,040h,035h,030h	; 944b  5.5.5.5p5`5P5@50
	defb 035h,0ffh,028h,000h,000h,0d0h,02ah,0c0h,02ah,0b0h,02ah,0a0h,02ah,090h,02ah,080h	; 945b  5.(...*.*.*.*.*.
	defb 02ah,070h,02ah,060h,02ah,050h,02ah,040h,02ah,030h,02ah,0ffh,028h,000h,000h,000h	; 946b  *p*`*P*@*0*.(...
	defb 000h,0d0h,023h,0c0h,023h,0b0h,023h,0a0h,023h,090h,023h,080h,023h,070h,023h,060h	; 947b  ..#.#.#.#.#.#p#`
	defb 023h,050h,023h,040h,023h,030h,023h,0ffh,022h,0f0h,0d5h,0e0h,0a9h,0d0h,08eh,0c0h	; 948b  #P#@#0#.".......
	defb 08eh,0b0h,08eh,0a0h,08eh,090h,08eh,080h,08eh,070h,08eh,060h,08eh,050h,08eh,040h	; 949b  .........p.`.P.@
	defb 08eh,030h,08eh,0ffh,022h,0f0h,0d6h,0e0h,0aah,0d0h,08fh,0c0h,08fh,0b0h,08fh,0a0h	; 94ab  .0.."...........
	defb 08fh,090h,08fh,080h,08fh,070h,08fh,060h,08fh,050h,08fh,040h,08fh,030h,08fh,0ffh	; 94bb  .....p.`.P.@.0..
	defb 022h,0f0h,0d7h,0e0h,0abh,0d0h,090h,0c0h,090h,0b0h,090h,0a0h,090h,090h,090h,080h	; 94cb  "...............
	defb 090h,070h,090h,060h,090h,050h,090h,040h,090h,030h,090h,0ffh,0d7h,0fch,003h,003h	; 94db  .p.`.P.@.0......
	defb 0e1h,000h,0e2h,0a0h,090h,0c0h,0a0h,0c0h,060h,0c0h,091h,055h,0e1h,000h,0e2h,0a0h	; 94eb  ........`..U....
	defb 090h,0c0h,0a0h,0c0h,060h,0c0h,091h,055h,060h,050h,092h,050h,0a2h,050h,0e1h,005h	; 94fb  ....`..U`P.P.P..
	defb 0e2h,060h,050h,092h,050h,0a2h,050h,0e1h,015h,000h,0e2h,0a0h,0e1h,002h,010h,042h	; 950b  .`P.P.P........B
	defb 010h,005h,000h,0e2h,0a0h,0e1h,002h,010h,040h,050h,040h,010h,005h,0feh,0ffh,0e7h	; 951b  ........@P@.....
	defb 094h,0d7h,0fch,003h,003h,0e3h,051h,000h,0c0h,050h,0c0h,050h,0c0h,0feh,00ch,031h	; 952b  ......Q..P.P...1
	defb 095h,0feh,0ffh,02ch,095h,0feh,0ffh,0ffh	; 953b  ...,....

; ======================================================================
; CODIGO 0x9543..0x9577  (52 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; -----  Los ficheros: GAME.USR y EDIT.USR en 0xB92D, y las fases de DATA1 y DATA2, por el BDOS con FCB  -----
; ----------------------------------------------------------------------
carga_game:		; lee GAME.USR (el juego) en 0xB92D, sin su cabecera BLOAD de 7 bytes
	ld hl,09577h		;9543   ; el nombre "GAME    USR"
	ld de,0dcb9h		;9546   ; el FCB de 0xDCB9
	call prepara_fcb		;9549
	jr lee_usr		;954c
carga_edit:		; lee EDIT.USR (el editor) en 0xB92D, en el mismo sitio que el juego
	ld hl,09582h		;954e   ; el nombre "EDIT    USR"
	ld de,0dcb9h		;9551
	call prepara_fcb		;9554
lee_usr:		; abre el fichero del FCB, salta los 7 bytes de la cabecera BLOAD y lee el resto en 0xB92D
	call abre		;9557   ; abre
	call registros_de_un_byte		;955a   ; registros de un byte, desde el 0
	ld hl,00007h		;955d   ; desde el byte 7: tras la cabecera BLOAD
	call pon_registro		;9560
	ld de,0b92dh		;9563   ; a 0xB92D
	ld c,01ah		;9566   ; BDOS 0x1A: la zona de transferencia
	call 0f37dh		;9568
	call tamano		;956b   ; HL = el tamano del fichero
	ld bc,00007h		;956e   ; menos los 7 de la cabecera
	and a			;9571
	sbc hl,bc		;9572
	jp lee_bloque		;9574   ; y se lee todo (BDOS 0x27)

; ----------------------------------------------------------------------
; DATOS nombres: los nombres de los cuatro ficheros, de 11 en 11: "GAME
;   USR", "EDIT    USR", "DATA1      " y "DATA2      "
;   0x9577..0x95a3  (44 bytes)
DATA_nombres:
	defb 047h,041h,04dh,045h,020h,020h,020h,020h,055h,053h,052h,045h,044h,049h,054h,020h	; 9577  GAME    USREDIT
	defb 020h,020h,020h,055h,053h,052h,044h,041h,054h,041h,031h,020h,020h,020h,020h,020h	; 9587     USRDATA1
	defb 020h,044h,041h,054h,041h,032h,020h,020h,020h,020h,020h,020h	; 9597   DATA2

; ======================================================================
; CODIGO 0x95a3..0x962a  (135 bytes)
; ======================================================================


reinicia:		; `jp 0`: cualquier fallo de disco (abrir, leer o cerrar) reinicia el MSX
	jp 00000h		;95a3   ; BIOS CHKRAM - Tests RAM and sets RAM slot for the system  [alias: STARTUP, RESET, BOOT]
abre_data1:		; prepara el FCB de 0xDCDE con DATA1 y lo abre
	ld de,0dcdeh		;95a6   ; el FCB de DATA1
	ld hl,0958dh		;95a9   ; su nombre
L_95AC:
	call prepara_fcb		;95ac   ; el nombre al FCB y lo demas a cero
	jp abre		;95af   ; y abrir
abre_data2:		; lo mismo con DATA2 en el FCB de 0xDD03
	ld de,0dd03h		;95b2   ; el FCB de DATA2
	ld hl,09598h		;95b5   ; su nombre
	jr L_95AC		;95b8
lee_la_fase:		; la fase de 0xD855: de la 1 a la 29 en DATA1, de la 30 en adelante en DATA2 (restando 29); lee las dos palabras de su entrada en la cabecera del fichero, (fase - 1) x 4 + 2
	ld hl,0d855h		;95ba   ; la fase
	ld a,(hl)			;95bd
	cp 01eh		;95be   ; hasta la 29...
	ld hl,0dd03h		;95c0   ; ...DATA2 desde la 30
	jr nc,L_95C8		;95c3
	ld hl,0dcdeh		;95c5   ; DATA1
L_95C8:
	call fcb_en_uso		;95c8   ; ese FCB, con registros de un byte
	ld hl,0d855h		;95cb   ; la fase...
	ld a,(hl)			;95ce
	dec hl			;95cf   ; ...copiada a 0xD854
	ld (hl),a			;95d0
	cp 01eh		;95d1   ; en DATA2...
	jr c,L_95D7		;95d3
	sub 01dh		;95d5   ; ...se cuenta desde la 30
L_95D7:
	dec a			;95d7   ; fase - 1
	ld l,a			;95d8
	ld h,000h		;95d9
	add hl,hl			;95db   ; x 4: cuatro bytes por fase
	add hl,hl			;95dc
	inc hl			;95dd   ; + 2: tras la primera palabra del fichero
	inc hl			;95de
	push hl			;95df
	call lee_palabra_en		;95e0   ; la primera palabra de su entrada
	ex de,hl			;95e3   ; a DE
	pop hl			;95e4
	inc hl			;95e5   ; y la segunda
	inc hl			;95e6
	jp lee_palabra_en		;95e7
prepara_fcb:		; 0xDCB7 = el FCB (DE); unidad 0, el nombre de 11 bytes de HL y 25 ceros
	ld (0dcb7h),de		;95ea   ; el FCB en uso
	xor a			;95ee   ; unidad 0: la actual
	ld (de),a			;95ef
	inc de			;95f0
	ld bc,0000bh		;95f1   ; los 11 del nombre
	ldir		;95f4
	xor a			;95f6   ; y el resto a cero
	ld b,019h		;95f7
L_95F9:
	ld (de),a			;95f9
	inc de			;95fa
	djnz L_95F9		;95fb
	ret			;95fd
fcb_en_uso:		; 0xDCB7 = HL, y sigue en registros_de_un_byte
	ld (0dcb7h),hl		;95fe
registros_de_un_byte:		; en el FCB en uso: bloque 0, registro de 1 byte, y el registro aleatorio a cero
	ld hl,(0dcb7h)		;9601   ; el FCB en uso
	ld bc,0000ch		;9604   ; +0x0C: el bloque actual...
	add hl,bc			;9607
	ld (hl),b			;9608   ; ...a cero
	inc hl			;9609
	ld (hl),b			;960a
	inc hl			;960b
	ld bc,00001h		;960c   ; +0x0E: el tamano del registro...
	ld (hl),c			;960f   ; ...1 byte
	inc hl			;9610
	ld (hl),b			;9611
	ld bc,00011h		;9612   ; +0x21: el registro aleatorio...
	add hl,bc			;9615
	ld b,005h		;9616
	xor a			;9618   ; ...cinco bytes a cero
L_9619:
	ld (hl),a			;9619
	inc hl			;961a
	djnz L_9619		;961b
	ret			;961d
tamano:		; HL = el tamano del fichero del FCB en uso (+0x10)
	ld hl,(0dcb7h)		;961e   ; el FCB en uso
	ld bc,00010h		;9621   ; +0x10: el tamano
	add hl,bc			;9624
	ld a,(hl)			;9625
	inc hl			;9626
	ld h,(hl)			;9627
	ld l,a			;9628
	ret			;9629

; ----------------------------------------------------------------------
; DATOS guarda_fcb_suelto: Codigo que el trazado no alcanza: ld (0xDCB7),de y
;   un salto corto.
;   0x962a..0x9630  (6 bytes)
DATA_guarda_fcb_suelto:
	defb 0edh,053h,0b7h,0dch,018h,004h	; 962a

; ======================================================================
; CODIGO 0x9630..0x9685  (85 bytes)
; ======================================================================


pon_registro:		; el registro aleatorio del FCB en uso = HL (desde donde se lee)
	ld de,(0dcb7h)		;9630   ; el FCB en uso
	ex de,hl			;9634
	ld bc,00021h		;9635   ; +0x21
	add hl,bc			;9638
	ld (hl),e			;9639
	inc hl			;963a
	ld (hl),d			;963b
	ret			;963c
abre:		; BDOS 0x0F con el FCB en uso; A + 1 = 0 si no esta
	ld de,(0dcb7h)		;963d
	ld c,00fh		;9641   ; BDOS 0x0F: abrir
	call 0f37dh		;9643
	inc a			;9646
	ret			;9647
crea_fichero:		; Crea el fichero del FCB de 0xDCB7 (BDOS 0x16) y, si falla, a reinicia (0x95A3). KING.USR no la llama: la llama EDIT.USR al guardar (0xC40D, 0xC7A2 y 0xC89F)
	ld de,(0dcb7h)		;9648   ; DE = el FCB en uso
	ld c,016h		;964c   ; BDOS 0x16: crear
	call 0f37dh		;964e
	inc a			;9651
	jp z,reinicia		;9652
	ret			;9655
cierra:		; BDOS 0x10 con el FCB en uso; si falla, reinicia
	ld de,(0dcb7h)		;9656
	ld c,010h		;965a   ; BDOS 0x10: cerrar
	call 0f37dh		;965c
	inc a			;965f
	jp z,reinicia		;9660   ; fallo: reinicia
	ret			;9663
lee_bloque:		; BDOS 0x27, HL registros del FCB en uso; si falla, reinicia
	ld de,(0dcb7h)		;9664
	ld c,027h		;9668   ; BDOS 0x27: lectura aleatoria de bloque
	call 0f37dh		;966a
	or a			;966d
	jp nz,reinicia		;966e   ; fallo: reinicia
	ret			;9671
escribe_bloque:		; BDOS 0x26 con el FCB en uso: escribe HL registros desde la zona de transferencia; si falla, reinicia. KING.USR no la llama: la llama EDIT.USR al guardar (0xC42B y 0xC440); 0x9685 la apunta como lee_un_byte apunta a lee_bloque
	ld de,(0dcb7h)		;9672   ; DE = el FCB en uso
	ld c,026h		;9676   ; BDOS 0x26: escribir
	call 0f37dh		;9678
	or a			;967b
	jp nz,reinicia		;967c
	ret			;967f
lee_un_byte:		; A = el byte siguiente del fichero en uso: la zona de transferencia en la propia pila
	ld bc,lee_bloque		;9680   ; la lectura, por lee_bloque
	jr $+5		;9683

; ----------------------------------------------------------------------
; DATOS escribe_un_byte_suelto: ld bc,0x9672: la entrada de escritura, gemela
;   de lee_un_byte (0x9680, ld bc,0x9664). Ningun call/jp la alcanza.
;   0x9685..0x9688  (3 bytes)
DATA_escribe_un_byte_suelto:
	defb 001h,072h,096h	; 9685

; ======================================================================
; CODIGO 0x9688..0x97e8  (352 bytes)
; ======================================================================


L_9688:
	push af			;9688   ; un hueco en la pila...
	ld hl,00001h		;9689
	add hl,sp			;968c   ; ...que sera la zona de transferencia
	push bc			;968d
	ex de,hl			;968e
	ld c,01ah		;968f   ; BDOS 0x1A
	call 0f37dh		;9691
	pop bc			;9694
	call llama_bc		;9695   ; un registro
	pop af			;9698   ; A = el byte leido
	ret			;9699
llama_bc:		; HL = 1 registro y salta a la rutina de BC
	ld hl,00001h		;969a
	push bc			;969d
	ret			;969e
lee_palabra:		; HL = la palabra siguiente del fichero en uso (dos lee_un_byte)
	call lee_un_byte		;969f   ; el byte bajo
	ld l,a			;96a2
	push hl			;96a3
	call lee_un_byte		;96a4   ; el alto
	pop hl			;96a7
	ld h,a			;96a8
	ret			;96a9
lee_byte_en:		; A = el byte HL del fichero en uso
	push hl			;96aa   ; guarda HL y DE
	push de			;96ab
	call pon_registro		;96ac   ; desde el byte HL
	call lee_un_byte		;96af   ; el byte
	pop de			;96b2
	pop hl			;96b3
	ret			;96b4
lee_palabra_en:		; HL = la palabra que hay en el byte HL del fichero en uso
	push af			;96b5   ; guarda los registros
	push bc			;96b6
	push de			;96b7
	call pon_registro		;96b8   ; desde el byte HL
	call lee_palabra		;96bb   ; la palabra
	pop de			;96be
	pop bc			;96bf
	pop af			;96c0
	ret			;96c1
copia_byte_en:		; (DE) = el byte HL del fichero; DE y HL avanzan
	push bc			;96c2   ; guarda BC y DE
	push de			;96c3
	call lee_byte_en		;96c4   ; el byte HL
	pop de			;96c7
	pop bc			;96c8
	ld (de),a			;96c9   ; a (DE)
	inc de			;96ca
	inc hl			;96cb
	ret			;96cc
lee_bytes_en:		; lee BC bytes desde el byte HL del fichero a DE; vuelve con HL y DE avanzados BC
	push de			;96cd
	push hl			;96ce
	push bc			;96cf
	push de			;96d0
	call pon_registro		;96d1   ; desde el byte HL
	pop de			;96d4
	ld c,01ah		;96d5   ; BDOS 0x1A: la zona de transferencia en DE
	call 0f37dh		;96d7
	pop hl			;96da
	push hl			;96db
	call lee_bloque		;96dc   ; BC registros
	pop bc			;96df
	pop hl			;96e0
	add hl,bc			;96e1
	ex de,hl			;96e2
	pop hl			;96e3
	add hl,bc			;96e4
	ex de,hl			;96e5
	ret			;96e6
L_96E7:
	call L_B93F		;96e7
	ret c			;96ea
bucle_de_juego:		; El bucle de juego de un fotograma: si la sala esta resuelta (0xD933) y los dos canales de sonido han callado, suena el efecto 0x8b y lo apaga; luego cae en la cadena completa de rutinas del fotograma
	ld hl,0d933h		;96eb   ; HL = 0xD933, la marca de sala resuelta
	ld a,(hl)			;96ee
	or a			;96ef
	jr z,cadena_del_fotograma		;96f0   ; sin resolver: directo a la cadena
	ld a,(0d812h)		;96f2   ; (0xD812), un contador de canal del motor de sonido
	ld b,a			;96f5
	ld a,(0d820h)		;96f6   ; (0xD820), el del otro canal
	or b			;96f9
	jr nz,cadena_del_fotograma		;96fa   ; mientras alguno suene, se espera
	ld (hl),a			;96fc   ; los dos callados: se apaga la marca
	ld a,08bh		;96fd
	call reproduce_efecto		;96ff   ; efecto de sonido 0x8b
cadena_del_fotograma:		; La cadena completa de un fotograma de juego: sprites, salida por el lateral, parpadeo del borde, pausa, enemigos, entidades, jugador, objetos, trampas, choques y bloques; y al final la tecla que aborta la partida
	call L_9754		;9702   ; vuelca el buffer de sprites a la SAT
	call sale_por_el_lateral		;9705   ; mira si el jugador sale por un lateral
	call parpadea_patron_borde		;9708   ; el parpadeo del borde de piedra
	ld a,(0d932h)		;970b   ; (0xD932): con el puesto, el fotograma va por otro camino
	and a			;970e
	jp nz,L_B165		;970f
	call L_97F0		;9712   ; la tecla de pausa
	call L_B2D3		;9715   ; mueve los enemigos
	call L_ABD9		;9718   ; recorre las entidades de la sala
	call avanza_estado_del_jugador		;971b   ; un paso de la maquina de estados del jugador
	call L_A3B9		;971e
	call L_A76D		;9721   ; las entidades grandes
	call L_A7E0		;9724   ; recoge los objetos que toque el jugador
	call despacha_estado_de_la_sala		;9727   ; el estado general de la sala
	call mueve_el_muro_trampa		;972a   ; mueve las trampas
	call recoge_de_la_otra_lista		;972d   ; y la otra lista de recogibles
	call L_A874		;9730   ; mira si algun enemigo ha tocado al jugador
	call anima_bloques_que_se_abren		;9733   ; y anima los bloques que se estan abriendo
	ld a,(0d802h)		;9736   ; (0xD802) bit 6: fuera del modo especial ya se acabo el fotograma
	bit 6,a		;9739
	ret z			;973b
	ld a,006h		;973c   ; fila 6 del teclado
	call 00141h		;973e   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	cpl			;9741
	bit 6,a		;9742
	jr z,L_9753		;9744
	xor a			;9746
	ld (0d853h),a		;9747   ; (0xD853) := 0 y (0xD85E) := 1: la tecla de abortar mata la partida
	inc a			;974a
	ld (0d85eh),a		;974b
	ld a,028h		;974e
	call reproduce_efecto		;9750
L_9753:
	ret			;9753
L_9754:
	ld de,0d8b0h		;9754   ; DE = 0xD8B0, inicio del buffer de sprites en RAM
	ld hl,03b00h		;9757   ; HL = VRAM 0x3B00, inicio de la tabla de atributos de sprites
	ld bc,00018h		;975a   ; BC = 24 bytes = 6 sprites (Y,X,patron,color x6)
	call copia_guion_a_vram		;975d   ; copia los primeros 6 sprites tal cual, sin animar
	ld hl,0d861h		;9760   ; HL -> 0xD861: contador que gira el punto de partida de un anillo de 4 sprites
	inc (hl)			;9763   ; cuenta un fotograma mas
	ld a,(hl)			;9764   ; A = el contador
	and 003h		;9765   ; A mod 4: indice 0..3 dentro del anillo de 4 sprites (0xD8C8-0xE0D7)
	ld c,a			;9767   ; C = ese indice (se reusa mas abajo como contador de vueltas del bucle)
	add a,a			;9768   ; A *= 2
	add a,a			;9769   ; A *= 4: offset en bytes (4 bytes por sprite)
	ld de,0d8c8h		;976a   ; DE = 0xD8C8, base del anillo de 4 sprites
	call suma_a_de		;976d   ; DE += offset: apunta al sprite del anillo que toca leer esta vez
	ld hl,03b18h		;9770   ; HL = VRAM 0x3B18 (sprites 6-9 de la tabla de atributos)
	ld b,004h		;9773   ; B = 4 sprites a escribir
L_9775:
	push bc			;9775   ; guarda el contador de vueltas (se pisaria con el BC de la copia)
	ld bc,00004h		;9776   ; BC = 4 bytes, un sprite
	call copia_guion_a_vram		;9779   ; copia un sprite del anillo a VRAM (DE avanza +4 solo, dentro de la llamada)
	pop bc			;977c   ; recupera el contador de vueltas
	ld a,004h		;977d   ; el siguiente sprite en VRAM va 4 bytes mas alla
	call suma_a_hl		;977f   ; HL (destino VRAM) += 4: aqui no hay auto-incremento, el llamador lo lleva a mano
	inc c			;9782   ; cuenta una vuelta mas dentro del anillo de 4
	ld a,c			;9783   ; A = el contador de vueltas
	cp 004h		;9784   ; si ya dio la 4a vuelta del anillo...
	jr nz,L_978D		;9786
	ld de,0d8c8h		;9788   ; ...vuelve DE al principio del anillo (envuelve)
	ld c,000h		;978b   ; ...y reinicia el contador de vueltas a 0
L_978D:
	djnz L_9775		;978d   ; repite hasta escribir los 4 sprites del anillo
	ld de,0d8d8h		;978f   ; DE = 0xD8D8, el resto del buffer, sin animar
	ld hl,03b28h		;9792   ; HL = VRAM 0x3B28 (sprites 10-31 de la tabla de atributos)
	ld bc,00058h		;9795   ; BC = 88 bytes = 22 sprites
	jp copia_guion_a_vram		;9798   ; copia el resto tal cual y devuelve (jp, no call: reusa el ret de copia_guion_a_vram)
sale_por_el_lateral:		; Comprueba si el jugador ha llegado al borde de la pantalla por el lado hacia el que mira: por debajo de X=2 o por encima de X=0xF4. Si es asi, deja 0x20 fotogramas, marca 0xD947, aparca todos los sprites y manda a la tarea 9, que es la que lo teletransporta al borde opuesto
	ld a,(0d936h)		;979b   ; A = (0xD936), a que lado mira
	rra			;979e   ; su bit 0
	ld a,(0d939h)		;979f   ; A = la X del jugador (byte bajo)
	jr nc,L_97A9		;97a2
	cp 002h		;97a4   ; mirando a un lado: sale si la X baja de 2
	ret nc			;97a6   ; todavia no: sigue jugando
	jr c,prepara_cambio_de_pantalla		;97a7
L_97A9:
	cp 0f4h		;97a9   ; mirando al otro: sale si la X pasa de 0xF4
	ret c			;97ab   ; todavia no: sigue jugando
prepara_cambio_de_pantalla:		; El jugador ha salido por el lateral: 0x20 fotogramas de contador, 0xD947 marcado, sprites aparcados en VRAM y en el buffer, y la tarea a la 9
	ld a,020h		;97ac   ; (0xD804) := 0x20
	ld (0d804h),a		;97ae
	ld a,001h		;97b1   ; (0xD947) := 1
	ld (0d947h),a		;97b3
	call aparca_sat		;97b6   ; aparca los sprites en la SAT
	call aparca_buffer_de_sprites		;97b9   ; y en el buffer de RAM
	ld a,009h		;97bc   ; (0xD800) := 9: la tarea que teletransporta
	ld (0d800h),a		;97be
	pop hl			;97c1   ; descarta el retorno del llamador: el fotograma se corta aqui
	ret			;97c2
parpadea_patron_borde:		; Hace parpadear (cada 2 fotogramas, ciclo de 4 fases con (0xD803)>>1 & 3) los tiles decorativos del borde de piedra: reescribe el patron 0x51-0x53 entero (las esquinas, tabla_brillo_borde_1) y las 3 filas inferiores del patron 0x5C (una celda suelta, SUPOSICION en su identidad exacta, tabla_brillo_borde_2) en las TRES copias por tercio de la tabla de patrones (rellena_x3_tercios)
	ld a,(0d803h)		;97c3   ; A = contador de fotogramas (0xD803)
	rra			;97c6   ; A >>= 1: la fase cambia cada 2 fotogramas
	and 003h		;97c7   ; A &= 3: fase 0..3, ciclo completo cada 8 fotogramas
	push af			;97c9   ; guarda la fase (AF) para la segunda mitad de la rutina
	ld hl,097e8h		;97ca   ; HL = tabla_brillo_borde_1 (el valor de relleno de esta fase)
	ld de,00288h		;97cd   ; DE = VRAM 0x0288 = tile 0x51 (verificado: la esquina del marco usa este mismo indice de patron)
	ld bc,00018h		;97d0   ; BC = 24 bytes = 3 tiles completos (0x51, 0x52, 0x53)
	call aplica_relleno_de_brillo		;97d3   ; aplica el relleno de esta fase a los 3 tiles, en los tres tercios (L_4c01, con call: retorna aqui)
	pop af			;97d6   ; recupera la fase
	ld bc,00003h		;97d7   ; BC = 3 bytes esta vez, no el tile entero
	ld de,002e5h		;97da   ; DE = VRAM 0x02E5 = tile 0x5C, filas 5-7 (las 3 inferiores, no el tile completo)
	ld hl,097ech		;97dd   ; HL = tabla_brillo_borde_2 (cae de largo en L_4c01, sin call: ver nota)
aplica_relleno_de_brillo:		; Cola compartida de parpadea_patron_borde: HL(tabla)+=fase, lee el byte de esa fase y rellena con rellena_x3_tercios el VRAM/cuenta que dejo el llamador. Se llega aqui DE DOS FORMAS -con call (primera mitad, que SI retorna a 0x97D6) y cayendo de largo sin call (segunda mitad): como rellena_x3_tercios termina en un ret propio, esa segunda pasada devuelve directamente al llamador de parpadea_patron_borde, sin ret propio aqui-, ahorrando un byte a cambio de una lectura mas dificil
	call suma_a_hl		;97e0   ; HL += fase: selecciona el byte de esta fase dentro de la tabla de 4
	ld a,(hl)			;97e3   ; A = el valor de relleno de esta fase
	ex de,hl			;97e4   ; HL = la direccion VRAM que trajo el llamador (estaba en DE)
	jp rellena_x3_tercios		;97e5   ; rellena los 3 tercios con A, BC veces cada uno

; ----------------------------------------------------------------------
; DATOS tabla_brillo_borde_1: Los 4 valores de relleno solido para el patron
;   0x51-0x53 (las esquinas del borde), uno por fase de parpadea_patron_borde
;   0x97e8..0x97ec  (4 bytes)
DATA_tabla_brillo_borde_1:
	defb 010h,0f0h,0a0h,0a0h	; 97e8

; ----------------------------------------------------------------------
; DATOS tabla_brillo_borde_2: Los 4 valores de relleno solido para las 3 filas
;   inferiores del patron 0x5C, misma fase que tabla_brillo_borde_1
;   0x97ec..0x97f0  (4 bytes)
DATA_tabla_brillo_borde_2:
	defb 016h,0f6h,0a6h,0a6h	; 97ec

; ======================================================================
; CODIGO 0x97f0..0x9831  (65 bytes)
; ======================================================================


L_97F0:
	ld a,(0d802h)		;97f0   ; (0xD802) bit 6: fuera del modo especial esta rutina no hace nada
	bit 6,a		;97f3
	ret z			;97f5
	ld a,006h		;97f6   ; fila 6 de la matriz de teclado
	call 00141h		;97f8   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	cpl			;97fb   ; la matriz devuelve 0 = pulsada; se invierte para trabajar con 1 = pulsada
	ld hl,0d86bh		;97fc   ; HL = 0xD86B, la muestra anterior de esta misma fila
	call guarda_entrada_y_flanco		;97ff   ; deja en A solo los bits recien pulsados (flanco de subida) y guarda la muestra nueva
	bit 5,a		;9802   ; bit 5 del flanco = la tecla de pausa acaba de pulsarse
	inc hl			;9804   ; HL avanza a 0xE067, el biestable de pausa activa
	inc hl			;9805
	ld a,(hl)			;9806   ; A = el estado actual de la pausa
	jr nz,L_9810		;9807   ; con flanco: a alterna_biestable_de_pausa, que le da la vuelta
	and a			;9809   ; sin flanco y sin pausa activa: no hay nada que hacer
	ret z			;980a
	call alterna_rotulo_de_pausa		;980b   ; sin flanco pero con la pausa activa: alterna el rotulo y...
	pop hl			;980e   ; ...descarta la direccion de retorno del llamador, de modo que el fotograma se corta aqui y el juego queda congelado
	ret			;980f
L_9810:
	xor 001h		;9810   ; da la vuelta al bit 0: pausa on <-> off
	ld (hl),a			;9812   ; guarda el biestable ya volteado
	and a			;9813
	jr z,L_9825		;9814   ; si ha quedado a 0 (se despausa) sigue en 0x9825 para repintar el rotulo
	ret			;9816   ; si ha quedado a 1 (se pausa) vuelve sin mas: el congelado lo hara el pop hl de arriba
alterna_rotulo_de_pausa:		; Cada 8 fotogramas cambia los 7 caracteres de VRAM 0x3AF6 entre dos textos, eligiendo con el bit 4 del contador de fotogramas: tabla_alterna_1_de_2 (0x9831) o la de 0xAC36
	ld a,(0d803h)		;9817   ; A = contador de fotogramas (0xD803)
	ld b,a			;981a   ; B guarda el contador entero, que hace falta entero mas abajo
	and 007h		;981b   ; solo uno de cada 8 fotogramas: el resto no toca nada
	ret nz			;981d
	bit 4,b		;981e   ; bit 4 del contador: cambia de texto cada 16 fotogramas
	ld de,09831h		;9820   ; con el bit a 0: el primero de los dos textos (tabla_alterna_1_de_2)
	jr z,L_9828		;9823
L_9825:
	ld de,0ac36h		;9825   ; con el bit a 1, o entrando desde alterna_biestable_de_pausa: el segundo texto, en 0xAC36
L_9828:
	ld hl,03af6h		;9828   ; destino: VRAM 0x3AF6, los 7 caracteres del rotulo
	ld bc,00007h		;982b   ; BC = 7 bytes, el largo del rotulo
	jp copia_guion_a_vram		;982e   ; copia y vuelve directo al llamador (jp, no call)

; ----------------------------------------------------------------------
; DATOS tabla_alterna_1_de_2: Siete bytes; la alternativa es 0xAC36, elegida
;   por el bit 4 de (0xD803)
;   0x9831..0x9838  (7 bytes)
DATA_tabla_alterna_1_de_2:
	defb 030h,021h,035h,033h,029h,02eh,027h	; 9831

; ======================================================================
; CODIGO 0x9838..0x985e  (38 bytes)
; ======================================================================


avanza_estado_del_jugador:		; Da un paso a la maquina de estados del jugador: apila monta_sprite_del_jugador como retorno, refresca 0xD935 con la entrada del mando cuando el estado lo permite (0 = en pie, o 3), y despacha por tabla_4c7f segun 0xD934
	ld hl,098d9h		;9838   ; apila 0x98D9: al terminar el estado que sea, se monta el sprite del jugador sin necesidad de otro call
	push hl			;983b
	ld a,(0d934h)		;983c   ; A = estado del jugador (0xD934)
	and a			;983f   ; estado 0 (en pie/andando): si acepta entrada nueva
	jr z,L_9846		;9840
	cp 003h		;9842   ; estado 3: tambien la acepta; cualquier otro no, esta a medias de una accion
	jr nz,L_9858		;9844
L_9846:
	ld hl,0d935h		;9846   ; HL = 0xD935, la copia de la entrada que usara el estado
	ld a,(0d809h)		;9849   ; (0xD809): la entrada cruda del fotograma
	ld (hl),a			;984c   ; guarda la entrada tal cual en 0xD935
	and a			;984d   ; sin nada pulsado no hay direccion nueva que fijar
	jr z,L_9858		;984e
	rra			;9850   ; dos rra + and 3: baja los bits de izquierda/derecha de la entrada a la posicion 0-1
	rra			;9851
	and 003h		;9852
	jr z,L_9858		;9854   ; si esos dos bits estan a 0 (solo arriba/abajo), no cambia hacia donde mira
	inc hl			;9856   ; HL avanza a 0xD936 y guarda ahi la direccion nueva (bit 0 = a que lado mira)
	ld (hl),a			;9857
L_9858:
	ld a,(0d934h)		;9858   ; A = el estado del jugador otra vez
	call L_8187		;985b   ; salta a la entrada que le toque de tabla_4c7f (7 estados)

; ----------------------------------------------------------------------
; DATOS tabla_de_saltos_985e: Tabla de saltos de la despachadora 0x8187 tras
;   el call de 0x985B: 7 punteros a rutinas (0x986C, 0x994C, 0x9976, 0x9980,
;   0x99DB, 0x9A35, 0x9B72); es la 0x4C7F del cartucho, con las direcciones de
;   este disco.
;   0x985e..0x986c  (14 bytes)
DATA_tabla_de_saltos_985e:
	defb 06ch,098h,04ch,099h,076h,099h,080h,099h,0dbh,099h,035h,09ah,072h,09bh	; 985e  l.L.v.....5.r.

; ======================================================================
; CODIGO 0x986c..0x991f  (179 bytes)
; ======================================================================


estado_0_jugador_en_pie:		; Estado 0: el jugador esta de pie o andando. Con el bit 4 de 0xD808 puesto (el boton) reparte segun lo que lleve en las manos, que dice el nibble alto de 0xD944: 0 nada, 1 el cuchillo -y lo lanza-, 2 el pico -y pica-. Si no, sigue por el camino normal de andar
	ld a,(0d808h)		;986c   ; (0xD808) bit 4: SUPOSICION, marca que hay una accion en curso que atender antes que el andar normal
	bit 4,a		;986f
	jr z,jugador_anda_o_cae		;9871   ; sin accion pendiente: al camino normal de andar
	ld a,(0d944h)		;9873   ; (0xD944), nibble alto: el OBJETO QUE LLEVA EL JUGADOR -0 nada, 1 el cuchillo, 2 el pico-, que es lo que decide que hace el boton
	and 0f0h		;9876
	jp z,estado_0_accion_tipo_0		;9878   ; nibble alto 0: a 0x992F
	cp 010h		;987b   ; nibble alto 1: lleva el CUCHILLO, y el boton lo lanza (0x999E)
	jp nz,pico_busca_donde_picar		;987d   ; nibble alto 2: lleva el PICO, y el boton pica (0x9A7E)
	jp cuchillo_busca_sitio		;9880
jugador_anda_o_cae:		; El camino normal del estado 0: si no hay suelo bajo los pies arranca la caida; si lo hay, aplica el movimiento y, cuando lleva 16 fotogramas seguidos empujando contra una PUERTA GIRATORIA (celda del tipo 0x5x), pasa al estado 6 -cruzarla- con el efecto 0x03
	call hay_suelo_bajo_los_pies		;9883   ; comprueba el suelo bajo los dos pies (hay_suelo_bajo_los_pies); C = no hay suelo
	jp c,arranca_la_caida		;9886   ; sin suelo: arranca la caida
	xor a			;9889   ; con suelo: limpia el marcador de 0xD94D
	ld (0d94dh),a		;988a
	call mueve_al_jugador		;988d   ; aplica el movimiento pedido por la entrada; Z = no se ha movido
	ret z			;9890
	ld hl,0d935h		;9891   ; HL = 0xD935, la entrada de este fotograma
	ld a,(hl)			;9894
	and 00ch		;9895   ; bits 2-3 de la entrada
	jp z,pose_quieto		;9897   ; sin esos bits: solo la animacion de andar
	ld hl,0d93eh		;989a   ; (0xD93E)++: el contador de fase de animacion avanza
	inc (hl)			;989d
	call mira_celda_hacia_donde_empuja		;989e   ; mira que hay en la celda hacia la que empuja; NC = nada que hacer
	jr nc,L_98CF		;98a1
	ld a,(hl)			;98a3   ; A = el byte de esa celda
	and 0f0h		;98a4
	cp 050h		;98a6   ; nibble alto 5: SUPOSICION, la clase de bloque que se puede picar
	jr nz,L_98D6		;98a8
	ld a,(hl)			;98aa
	and 00fh		;98ab
	sub 001h		;98ad   ; nibble bajo -1, comparado con 2: solo los subtipos 1 y 2 valen
	cp 002h		;98af
	jr c,L_98D6		;98b1
	ld hl,0d946h		;98b3   ; (0xD946)++: cuenta los fotogramas seguidos empujando contra ese bloque
	inc (hl)			;98b6
	ld a,010h		;98b7   ; hacen falta 16 seguidos para que cuente
	cp (hl)			;98b9
	jp nz,L_98D6		;98ba
	ld a,006h		;98bd
	ld (0d934h),a		;98bf   ; estado := 6, la fase larga con contador
	ld a,020h		;98c2
	ld (0d945h),a		;98c4   ; (0xD945) := 0x20, el contador de esa fase
	ld a,003h		;98c7
	call reproduce_efecto		;98c9   ; efecto de sonido 0x03
	jp marca_el_agujero_que_se_abre		;98cc   ; y a 0xB094 a rematar
L_98CF:
	xor a			;98cf   ; se rompio la racha: el contador de empuje vuelve a 0
	ld (0d946h),a		;98d0
L_98D3:
	call avanza_al_jugador		;98d3   ; remata por 0xB76B y luego la animacion de andar
L_98D6:
	jp pose_de_andar		;98d6
L_98D9:
	ld hl,0d937h		;98d9   ; HL = 0xD937, la Y del jugador
	ld c,(hl)			;98dc   ; C = Y
	inc hl			;98dd   ; HL salta a 0xD939, la X (byte bajo)
	inc hl			;98de
	ld b,(hl)			;98df   ; B = X
	ld a,(0d93fh)		;98e0   ; A = (0xD93F), la pose actual
	ld hl,0d8c0h		;98e3   ; HL = 0xD8C0: los sprites 4 y 5 del buffer, los del jugador
	dec c			;98e6   ; Y -= 2: el sprite se dibuja dos lineas por encima de la Y logica
	dec c			;98e7
	bit 0,a		;98e8   ; bit 0 de la pose: con el puesto, devuelve una de esas dos lineas (el bote del paso)
	jr z,L_98ED		;98ea
	inc c			;98ec
L_98ED:
	ld de,09925h		;98ed   ; DE = 0x9925, la tabla que traduce la pose en numero de patron
	call suma_a_de		;98f0   ; DE += pose
	ld a,(de)			;98f3   ; A = el numero de patron de esa pose
	ld d,a			;98f4   ; D lo guarda: hace falta otra vez para el segundo sprite
	call escribe_una_entrada_de_sprite		;98f5   ; llama a la cola de aqui abajo y luego CAE en ella: escribe las dos entradas con un solo cuerpo
escribe_una_entrada_de_sprite:		; Cola compartida de monta_sprite_del_jugador: escribe una entrada Y/X/patron (el color se salta), aplica el reflejo horizontal (+0x60 si mira al otro lado) y deja D apuntando al patron de la siguiente entrada (+4)
	ld (hl),c			;98f8   ; Y de la entrada
	inc hl			;98f9
	ld (hl),b			;98fa   ; X de la entrada
	inc hl			;98fb
	ld a,(0d936h)		;98fc   ; bit 0 de (0xD936): a que lado mira el jugador
	rra			;98ff
	ld a,d			;9900
	jr nc,L_9905		;9901
	add a,060h		;9903   ; mirando al otro lado, el patron esta 0x60 = 96 mas alla: el mismo dibujo reflejado
L_9905:
	ld (hl),a			;9905   ; numero de patron
	ld a,d			;9906
	add a,004h		;9907   ; el patron de la entrada siguiente esta 4 mas alla (medio muneco de 16x16)
	ld d,a			;9909
	inc hl			;990a   ; salta el byte de color y deja HL en la entrada siguiente
	inc hl			;990b
	ret			;990c
pose_de_andar:		; Traduce el contador de animacion (0xD93E) en el numero de pose (0xD93F): dos rra y &7, o sea una pose nueva cada 4 fotogramas, con ocho poses en el ciclo
	ld hl,0d93eh		;990d   ; HL = 0xD93E, el contador de animacion
L_9910:
	ld a,(hl)			;9910   ; A = el contador
	rra			;9911   ; dos rra: la pose cambia cada 4 fotogramas
	rra			;9912
	and 007h		;9913   ; &7: ocho poses en el ciclo
	inc hl			;9915   ; HL avanza a 0xD93F y guarda ahi la pose
	ld (hl),a			;9916
	ret			;9917
pose_quieto:		; Sin los bits de accion pulsados: pone a 0 el contador de accion (0xD945) y fija la pose 1, saltando con un jr los dos bytes de DATA_resto_4d40
	xor a			;9918   ; (0xD945) := 0: no hay accion en curso
	ld (0d945h),a		;9919
	inc a			;991c   ; A := 1, la pose de estar de pie
	jr $+4		;991d   ; salta los dos bytes de DATA_resto_4d40 y entra en guarda_pose

; ----------------------------------------------------------------------
; DATOS ld_a_2_suelto: ld a,2 que el trazado no alcanza.
;   0x991f..0x9921  (2 bytes)
DATA_ld_a_2_suelto:
	defb 03eh,002h	; 991f

; ======================================================================
; CODIGO 0x9921..0x9925  (4 bytes)
; ======================================================================


guarda_pose:		; Guarda en 0xD93F el numero de pose que se dibujara este fotograma. Punto de entrada compartido por casi todos los estados
	ld (0d93fh),a		;9921   ; (0xD93F) := A, la pose de este fotograma
	ret			;9924

; ----------------------------------------------------------------------
; DATOS tabla_pose_a_patron: Los diez numeros de patron del jugador, uno por
;   pose: monta_sprite_del_jugador (0x98ED) indexa esta tabla con (0xD93F) y
;   usa el valor como patron del primer sprite, mas 4 para el segundo y mas
;   0x60 si mira al otro lado
;   0x9925..0x992f  (10 bytes)
DATA_tabla_pose_a_patron:
	defb 008h	; 9925
	defb 000h	; 9926
	defb 010h	; 9927
	defb 008h	; 9928
	defb 000h	; 9929
	defb 010h	; 992a
	defb 000h	; 992b
	defb 010h	; 992c
	defb 018h	; 992d
	defb 020h	; 992e

; ======================================================================
; CODIGO 0x992f..0x9998  (105 bytes)
; ======================================================================


estado_0_accion_tipo_0:		; Rama del estado 0 con el nibble alto de 0xD944 a cero: si el jugador tiene Y valida y la celda que mira (L_7428) no es del tipo 0x1x, guarda la entrada cruda en 0xD943 y salta al despachador de 0xB44B
	ld hl,0d937h		;992f   ; HL = 0xD937, la Y del jugador
	ld a,(hl)			;9932
	and a			;9933   ; con Y=0 no hay nada que hacer
	ret z			;9934
	call puede_avanzar		;9935   ; mira la celda hacia la que va (0xB7A4); NC = no hay celda que valga
	ret nc			;9938
	ex de,hl			;9939   ; HL = la celda que devolvio en DE
	ld a,(hl)			;993a
	and 0f0h		;993b   ; nibble alto 1 = suelo solido: no se puede, vuelve
	cp 010h		;993d
	ret z			;993f
	ld a,(0d809h)		;9940   ; A = la entrada cruda de este fotograma (0xD809)
	ld (0d943h),a		;9943   ; la guarda en 0xD943 para que la use el paso siguiente
	ld hl,0d934h		;9946   ; HL = 0xD934 (el registro entero del jugador) y despacha por 0xB44B
	jp fija_rumbo_nuevo		;9949
estado_1_jugador:		; Estado 1: llama a 0xB864 con el registro de direccion y luego a 0xB7F4 con IX apuntando al registro del jugador; si esa comprobacion sale a cero, pasa al estado 3 y sigue por estado_3_o_cae
	ld hl,0d936h		;994c   ; HL = 0xD936, la direccion a la que mira
	call avanza_guion_de_movimiento		;994f
	ld hl,0d934h		;9952   ; IX = 0xD934: el registro completo del jugador, que 0xB7F4 espera indexado
	push hl			;9955
	pop ix		;9956
	call decide_si_el_registro_sigue		;9958   ; la comprobacion de 0xB7F4; NZ = todavia no toca cambiar
	ret nz			;995b
	ld a,003h		;995c
	ld (0d934h),a		;995e   ; estado := 3
	jr estado_3_o_cae		;9961
vuelve_al_estado_0:		; Suena el efecto 0x02 y devuelve el jugador al estado 0 (en pie). Es la salida "no ha pasado nada" de la caida
	ld a,002h		;9963   ; efecto de sonido 0x02
	call reproduce_efecto		;9965
	xor a			;9968
	ld (0d934h),a		;9969   ; estado := 0, otra vez en pie
	ret			;996c
arranca_la_caida:		; Sin suelo bajo los pies: limpia 0xD83B, suena el efecto 0x01 y cae en estado_3_o_cae
	xor a			;996d
	ld (0d83bh),a		;996e   ; (0xD83B) := 0: SUPOSICION, marcador que la caida limpia
	ld a,001h		;9971
	call reproduce_efecto		;9973   ; efecto de sonido 0x01, el de empezar a caer
estado_3_o_cae:		; Deja que 0xB8D4 mueva el registro del jugador un paso; si devuelve NC (ya no puede seguir) vuelve al estado 0 con el efecto 0x02
	ld hl,0d934h		;9976   ; HL = 0xD934, el registro del jugador entero
	call da_un_paso_de_caida		;9979   ; 0xB8D4 da el paso; NC = se acabo
	jp nc,vuelve_al_estado_0		;997c   ; se acabo: de vuelta al estado 0
	ret			;997f
estado_3_jugador:		; Estado 3: solo actua si la entrada trae los bits 2-3; limpia 0xD85F, prueba 0xB8ED con B=1 y, segun salga, remata con la animacion de andar
	ld hl,0d935h		;9980   ; HL = 0xD935, la entrada de este fotograma
	ld a,(hl)			;9983
	and 00ch		;9984   ; bits 2-3 de la entrada
	ret z			;9986   ; sin esos bits, este estado no hace nada
	ld b,001h		;9987   ; B := 1, el parametro que espera 0xB8ED
	xor a			;9989
	ld (0d85fh),a		;998a   ; (0xD85F) := 0: SUPOSICION, marcador que este estado limpia
	call avanza_registro_alineado		;998d   ; la prueba de 0xB8ED
	jr z,L_9995		;9990
	jp pose_de_andar		;9992   ; con NZ: solo la animacion de andar
L_9995:
	xor a			;9995   ; con Z: A := 0 y salta los dos bytes de DATA_resto_4db9 para entrar en guarda_estado
	jr $+4		;9996

; ----------------------------------------------------------------------
; DATOS ld_a_3_suelto: ld a,3 que el trazado no alcanza (0x8617 guarda 0x9999
;   en 0xD843, que el trazado no sigue como salto).
;   0x9998..0x999a  (2 bytes)
DATA_ld_a_3_suelto:
	defb 03eh,003h	; 9998

; ======================================================================
; CODIGO 0x999a..0x9c2f  (661 bytes)
; ======================================================================


guarda_estado:		; Guarda en 0xD934 el estado que trae A. Entrada compartida, alcanzada saltando los dos bytes muertos de DATA_resto_4db9
	ld (0d934h),a		;999a   ; (0xD934) := A, el estado nuevo del jugador
	ret			;999d
cuchillo_busca_sitio:		; Rama del estado 0 cuando el jugador lleva el CUCHILLO: mira si tiene sitio para lanzarlo -la celda a un lado, offset -1 o +0x12 en X segun a que lado mire- y, si no hay pared, arranca el lanzamiento (estado 4, contador 0x15); si hay pared, exige ademas que la X este alineada a 4 y mira dos pixeles mas alla, por si le cabe el cuchillo por encima. CORRECCION (2026-09-04): esto se llamaba "pico_busca_bloque" y no es el pico, es el cuchillo -el nibble 1 de 0xD944 es el cuchillo, y el juego de sprites que carga es GFX_ProtaKnife-
	xor a			;999e   ; (0xD931) := 0: el contador de "bloques encontrados" de esta pasada
	ld (0d931h),a		;999f
	ld hl,0d936h		;99a2   ; HL = 0xD936, a que lado mira; HL avanza a 0xD937 para la comprobacion
	ld a,(hl)			;99a5
	inc hl			;99a6
	rra			;99a7   ; bit 0: a que lado mira
	ld bc,0ff00h		;99a8   ; mirando a un lado, B = -1 (un pixel a la izquierda)
	jr c,L_99AF		;99ab
	ld b,012h		;99ad   ; mirando al otro, B = +0x12 (18 pixeles a la derecha, el ancho del muneco)
L_99AF:
	push bc			;99af
	call sondea_una_celda		;99b0   ; mira la celda con ese desplazamiento; Z = es del tipo 0x1x
	pop bc			;99b3
	jr z,cuchillo_afina_alineacion		;99b4   ; hay pared: sigue afinando en 0x99C3, a ver si cabe por encima
L_99B6:
	ld a,015h		;99b6   ; no hay pared: (0xD945) := 0x15, el contador de la animacion de lanzar
	ld (0d945h),a		;99b8
	ld a,004h		;99bb
	ld (0d934h),a		;99bd   ; estado := 4, el de lanzar el cuchillo
	jp pose_8		;99c0   ; y la pose 8
cuchillo_afina_alineacion:		; Continuacion de cuchillo_busca_sitio cuando la celda de al lado era pared: solo deja lanzar con la X alineada a 4 dentro de la celda, y mira una fila mas arriba por si hay hueco -el caso de estar metido en un agujero con sitio libre sobre la cabeza-; si tambien es solida, cuenta uno en 0xD931 y lanza igual
	dec c			;99c3   ; C -= 1: el ajuste de fila baja uno
	ld hl,0d939h		;99c4   ; HL = 0xD939, la X del jugador
	ld a,(hl)			;99c7
	and 007h		;99c8   ; X mod 8, comparado con 4: solo vale la posicion alineada a media celda
	cp 004h		;99ca
	ret nz			;99cc   ; fuera de esa alineacion, no se pica
	dec hl			;99cd   ; HL vuelve a 0xD937 para la segunda comprobacion
	dec hl			;99ce
	call sondea_una_celda		;99cf   ; mira otra vez con el ajuste ya bajado
	ld a,c			;99d2   ; C = 0 quiere decir que tambien era solida
	or a			;99d3
	ret nz			;99d4
	ld hl,0d931h		;99d5   ; (0xD931)++: cuenta que hay bloque a los dos lados
	inc (hl)			;99d8
	jr L_99B6		;99d9
estado_4_lanza_el_cuchillo:		; Estado 4 (lanzando el cuchillo): mientras el bit 4 de 0xD945 siga puesto cuenta atras; al llegar a nibble bajo 0 crea una entidad nueva -EL CUCHILLO QUE SALE VOLANDO- copiando la posicion del jugador desplazada, y deja la pose 9 (o la 8 si no hubo sitio doble)
	ld hl,0d945h		;99db   ; HL = 0xD945, el contador del picado
	bit 4,(hl)		;99de   ; bit 4 puesto = todavia en la primera mitad del golpe
	jr z,estado_4_termina		;99e0
	dec (hl)			;99e2   ; cuenta atras un fotograma
	ld a,(hl)			;99e3
	and 00fh		;99e4   ; solo actua cuando el nibble bajo llega a 0
	ret nz			;99e6
	ld hl,0da85h		;99e7   ; (0xDA85) se copia sobre (0xDA86): SUPOSICION, dos punteros/indices de la lista de entidades
	ld a,(hl)			;99ea
	inc hl			;99eb
	ld (hl),a			;99ec
	xor a			;99ed
	call campo_de_cuchillo		;99ee   ; pide una entidad libre (0xA6DB); HL apunta a ella
	ld (hl),004h		;99f1   ; el primer campo de la entidad := 4
	ld a,(0d936h)		;99f3   ; los dos bits de direccion del jugador, copiados a la entidad
	and 003h		;99f6
	inc hl			;99f8
	ld (hl),a			;99f9
	ld a,(0d931h)		;99fa   ; (0xD931): hubo bloque a los dos lados?
	or a			;99fd
	jr z,L_9A1F		;99fe   ; no: solo la pose 9
	dec hl			;9a00
	ld (hl),007h		;9a01   ; si: el primer campo de la entidad pasa a 7
	inc hl			;9a03
	inc hl			;9a04
	ld de,0d937h		;9a05   ; DE = 0xD937, la posicion del jugador, que se va a copiar a la entidad
	ld a,(de)			;9a08
	sub 008h		;9a09   ; Y de la entidad := Y del jugador - 8 (una celda mas arriba)
	ld (hl),a			;9a0b
	inc hl			;9a0c
	inc hl			;9a0d
	inc de			;9a0e
	inc de			;9a0f
	ld a,(de)			;9a10   ; X baja de la entidad := X baja del jugador + 4
	add a,004h		;9a11
	ld (hl),a			;9a13
	inc hl			;9a14
	inc de			;9a15
	ld a,(de)			;9a16   ; X alta de la entidad := X alta del jugador, tal cual
	ld (hl),a			;9a17
	ld a,004h		;9a18
	call suma_a_hl		;9a1a   ; cuatro bytes mas alla, el ultimo campo de la entidad a 0
	ld (hl),000h		;9a1d
L_9A1F:
	ld a,009h		;9a1f   ; pose 9
	jp guarda_pose_y_vuelve		;9a21
pose_8:		; Fija la pose 8. Entrada compartida por las dos ramas del pico
	ld a,008h		;9a24   ; A := 8, la pose del pico
guarda_pose_y_vuelve:		; Guarda A en 0xD93F (la pose) y vuelve. Igual que guarda_pose, pero con su propio ret
	ld (0d93fh),a		;9a26   ; (0xD93F) := A
	ret			;9a29
estado_4_termina:		; Segunda mitad del lanzamiento (bit 4 de 0xD945 ya a cero): cuenta atras hasta 0 y devuelve el jugador al estado 0, limpiando 0xD944 -o sea, dejando de llevar el cuchillo, que ya ha salido volando-
	ld hl,0d945h		;9a2a   ; HL = 0xD945, el contador
	dec (hl)			;9a2d   ; mientras no llegue a 0, nada
	ret nz			;9a2e
	xor a			;9a2f
	ld (0d934h),a		;9a30   ; estado := 0, otra vez en pie
	jr limpia_accion_pendiente		;9a33
estado_5_picando:		; Estado 5 (PICANDO con el pico): cuenta atras 0xD945; en los fotogramas intermedios alterna la pose entre 8 y 9, y cada vez que el nibble bajo llega a 0 avanza el paso del agujero -restando 3 a 0xD948 y llamando a 0xAFB0 en la fase larga-. Cuando 0xD948 se agota, remata con 0x9B89, pose 1 y vuelta al estado 0
	ld hl,0d945h		;9a35   ; HL = 0xD945, el contador de la accion
	dec (hl)			;9a38   ; cuenta atras un fotograma
	ld a,(hl)			;9a39
	and 00fh		;9a3a   ; nibble bajo: en los fotogramas intermedios solo cambia la pose
	jr z,L_9A49		;9a3c
	ld a,(hl)			;9a3e
	bit 4,a		;9a3f   ; bit 4 del contador: alterna entre las poses 9 y 8
	ld a,009h		;9a41
	jr z,L_9A46		;9a43
	dec a			;9a45
L_9A46:
	jp guarda_pose		;9a46
L_9A49:
	ld a,(hl)			;9a49   ; el nibble bajo ha llegado a 0: toca avanzar el paso
	bit 4,a		;9a4a   ; bit 4: en la primera mitad B=4, en la segunda B=8
	ld b,004h		;9a4c
	jr nz,L_9A5F		;9a4e
	ld b,008h		;9a50
	push bc			;9a52
	push hl			;9a53
	ld hl,0d948h		;9a54   ; (0xD948) -= 3: el contador largo del empuje baja de tres en tres
	dec (hl)			;9a57
	dec (hl)			;9a58
	dec (hl)			;9a59
	call avanza_el_empuje		;9a5a   ; 0xAFB0 hace el trabajo pesado de mover el bloque
	pop hl			;9a5d
	pop bc			;9a5e
L_9A5F:
	ld a,(hl)			;9a5f
	and 0f0h		;9a60   ; recompone el contador: nibble alto intacto, nibble bajo = B, y da la vuelta al bit 4
	or b			;9a62
	xor 010h		;9a63
	ld (hl),a			;9a65
	ld a,(0d948h)		;9a66   ; (0xD948): mientras quede, sigue empujando
	and a			;9a69
	ret nz			;9a6a
	call realinea_x_del_jugador		;9a6b   ; agotado: remata con 0x9B89 (realinea la X)
	ld a,001h		;9a6e   ; pose 1, de pie
	call guarda_pose		;9a70
	xor a			;9a73
	ld (0d934h),a		;9a74   ; estado := 0
limpia_accion_pendiente:		; Pone a 0 la accion pendiente (0xD944) y repinta el marcador de 0x9C10
	xor a			;9a77   ; A := 0
guarda_accion_pendiente:		; Guarda A en 0xD944 (la accion pendiente) y repinta el marcador que dibuja 0x9C10
	ld (0d944h),a		;9a78   ; (0xD944) := A
	jp L_9C10		;9a7b   ; y repinta el marcador correspondiente
pico_busca_donde_picar:		; Rama del estado 0 cuando el jugador lleva el PICO (nibble alto de 0xD944 = 2). Exige suelo, prueba 0x9D94/0x9D95 con la direccion invertida y, segun el resultado, calcula en el scratch de 0xD949 la celda que va a picar
	ld hl,0d937h		;9a7e   ; HL = 0xD937, la posicion del jugador
	call sondea_los_dos_pies		;9a81   ; sin suelo bajo los pies, no hace nada
	ret nz			;9a84
	dec hl			;9a85   ; HL = 0xD936, la direccion
	push hl			;9a86
	call lee_direccion_y_mira		;9a87   ; la prueba de 0x9D94
	pop hl			;9a8a
	jr nc,calcula_celda_objetivo		;9a8b   ; NC: sigue por el camino de abajo
	ld a,(hl)			;9a8d   ; da la vuelta a los dos bits de direccion
	xor 003h		;9a8e
	ld b,a			;9a90
	push hl			;9a91
	call mira_celda_con_direccion		;9a92   ; y repite la prueba con la direccion invertida
	pop hl			;9a95
	jp c,candidata_por_el_otro_lado		;9a96   ; con C: a 0x9B26, que rellena el scratch por el otro camino
calcula_celda_objetivo:		; Monta en DE la posicion candidata (Y+0x10, o sea una celda mas abajo) y elige el desplazamiento en X segun la pose: 0x10 en las poses bajas, 0x0810 en las altas
	ld e,(hl)			;9a99   ; E = Y del jugador
	inc hl			;9a9a
	ld a,(hl)			;9a9b
	add a,010h		;9a9c   ; D = la parte alta + 0x10: una celda por debajo
	ld d,a			;9a9e
	inc hl			;9a9f
	inc hl			;9aa0
	ld a,(hl)			;9aa1   ; A = la pose actual
	ld bc,00010h		;9aa2   ; BC = 0x0010, los dos desplazamientos por defecto
	and 007h		;9aa5   ; pose mod 8, comparada con 5
	cp 005h		;9aa7
	jr c,L_9AAE		;9aa9
	ld bc,00810h		;9aab   ; poses 5-7: BC = 0x0810, desplazamientos distintos
L_9AAE:
	ld a,e			;9aae   ; bit 0 de la Y: elige B o C
	rra			;9aaf
L_9AB0:
	ld a,b			;9ab0
	jr c,comprueba_y_guarda_candidata		;9ab1
	ld a,c			;9ab3
comprueba_y_guarda_candidata:		; Suma el desplazamiento elegido a la X, descarta el resultado si se sale de la sala (los tres bits altos a 0 o a 1), guarda la posicion candidata en el scratch de 0xD949 y, si la celda de ahi es del tipo 0x1x con subtipo menor que 4 y la de una fila mas abajo no es 0x5x mientras la de en medio es 0x0x o 0x2x, pasa al estado 5 con contador 0x15
	add a,(hl)			;9ab4   ; A = el desplazamiento elegido + la X
	ld e,a			;9ab5   ; E = la X candidata
	and 0f8h		;9ab6   ; los tres bits altos a 0: se sale por un lado, descarta
	ret z			;9ab8
	cp 0f8h		;9ab9   ; los tres bits altos a 1: se sale por el otro, descarta
	ret z			;9abb
	ld hl,0d949h		;9abc   ; HL = 0xD949, el scratch de posicion candidata (mismo formato Y/?/Xbaja/Xalta)
	push hl			;9abf
	ld (hl),d			;9ac0   ; Y de la candidata
	inc hl			;9ac1
	inc hl			;9ac2
	ld (hl),e			;9ac3   ; X baja de la candidata
	inc de			;9ac4
	inc hl			;9ac5
	ld a,(0d93ah)		;9ac6   ; X alta: la misma que la del jugador
	ld (hl),a			;9ac9
	pop hl			;9aca
	call lee_celda_propia		;9acb   ; lee la celda de la posicion candidata
	and 0f0h		;9ace
	cp 010h		;9ad0   ; tiene que ser del tipo 0x1x
	ret nz			;9ad2
	ld a,(hl)			;9ad3
	and 00fh		;9ad4
	cp 004h		;9ad6   ; y de subtipo menor que 4
	ret nc			;9ad8
	ld a,060h		;9ad9
	call suma_a_hl		;9adb   ; HL += 0x60 = 96: una fila mas abajo en el buffer de sala
	ld a,(hl)			;9ade
	and 0f0h		;9adf
	cp 050h		;9ae1   ; si esa es del tipo 0x5x, no vale
	ret z			;9ae3
	ld bc,0ff40h		;9ae4   ; HL -= 0xC0 = 192: dos filas mas arriba de donde estaba
	add hl,bc			;9ae7
	ld a,(hl)			;9ae8
	and 0f0h		;9ae9   ; tipo 0x0x (hueco) o 0x2x: cualquier otro no vale
	jr z,$+3		;9aeb   ; UN SALTO A MEDIA INSTRUCCION: `jr z,$+3` no cae en el `cp 020h` de 0x9AED sino en su SEGUNDO byte, y ahi el 0x20 se decodifica como `jr nz,...`. Como se llega con Z puesto, ese `jr nz` nunca salta y el efecto es saltarse la comprobacion. Rareza del programador original, no un fallo
	cp 020h		;9aed
	ret nz			;9aef
	ld hl,0d934h		;9af0   ; estado := 5, el de empujar
	ld (hl),005h		;9af3
	inc hl			;9af5
	inc hl			;9af6
	ld a,(hl)			;9af7   ; bit 0 de 0xD936: a que lado mira
	rra			;9af8
	inc hl			;9af9
	inc hl			;9afa
	inc hl			;9afb
	ld a,(hl)			;9afc   ; A = la X, que hay que realinear
	jr nc,L_9B0F		;9afd
	and 007h		;9aff   ; mirando a un lado: si el resto mod 8 es 5 o mas, redondea a la media celda siguiente
	cp 005h		;9b01
	ld a,(hl)			;9b03
	jr c,L_9B0C		;9b04
	add a,004h		;9b06
	and 0f8h		;9b08
	add a,002h		;9b0a
L_9B0C:
	ld (hl),a			;9b0c
	jr arranca_empuje		;9b0d
L_9B0F:
	and 007h		;9b0f   ; mirando al otro: si el resto mod 8 esta entre 1 y 3, alinea a multiplo de 4
	sub 001h		;9b11
	cp 003h		;9b13
	ld a,(hl)			;9b15
	jr c,L_9B1A		;9b16
	and 0fch		;9b18
L_9B1A:
	ld (hl),a			;9b1a
arranca_empuje:		; Deja el contador largo del empuje (0xD948) en 0x15 y el estado en 5
	ld a,015h		;9b1b   ; (0xD948) := 0x15, los pasos del empuje
	ld (0d948h),a		;9b1d
	ld a,005h		;9b20
	ld (0d934h),a		;9b22   ; estado := 5
	ret			;9b25
candidata_por_el_otro_lado:		; El camino de 0x9A99 cuando la prueba con la direccion invertida dio C: copia la posicion desde donde apunta HL al scratch de 0xD949 (sumandole 0x10 a la X si mira al otro lado), arranca el empuje, y comprueba la celda propia para decidir si ademas sube la Y de la candidata 8 pixeles y acorta el empuje a 9 pasos. Remata siempre con el efecto 0x45
	ld de,0d949h		;9b26   ; DE = 0xD949, el scratch de posicion candidata
	inc hl			;9b29
	ld a,(hl)			;9b2a   ; Y de la candidata
	ld (de),a			;9b2b
	inc hl			;9b2c
	inc de			;9b2d
	inc de			;9b2e
	inc hl			;9b2f
	ld a,(0d936h)		;9b30   ; bit 0 de 0xD936: a que lado mira
	rra			;9b33
	ld a,(hl)			;9b34
	jr c,L_9B39		;9b35
	add a,010h		;9b37   ; mirando al otro lado, la X candidata va 0x10 pixeles mas alla
L_9B39:
	ld (de),a			;9b39   ; X baja de la candidata
	and 0f8h		;9b3a   ; los tres bits altos a 0 o a 1: se sale de la sala, descarta
	ret z			;9b3c
	cp 0f8h		;9b3d
	ret z			;9b3f
	inc hl			;9b40
	inc de			;9b41
	ld a,(hl)			;9b42   ; X alta de la candidata
	ld (de),a			;9b43
	call arranca_empuje		;9b44   ; arranca el empuje (contador 0x15, estado 5)
	ld a,002h		;9b47
	ld (0d945h),a		;9b49   ; (0xD945) := 2, el contador corto de la accion
	ld hl,0d937h		;9b4c   ; HL = 0xD937: mira ahora la celda del propio jugador
	call lee_celda_propia		;9b4f
	ld a,(0d936h)		;9b52   ; bit 0 de 0xD936: a que lado mira
	rra			;9b55
	jr c,L_9B5A		;9b56
	inc hl			;9b58   ; mirando a un lado, mira dos celdas mas alla
	inc hl			;9b59
L_9B5A:
	ld a,(hl)			;9b5a
	and 0f0h		;9b5b
	cp 010h		;9b5d   ; si esa celda es del tipo 0x1x, deja la candidata como esta
	jr z,L_9B6D		;9b5f
	ld hl,0d949h		;9b61
	ld a,(hl)			;9b64
	add a,008h		;9b65   ; si no: la Y de la candidata baja 8 pixeles (una celda)
	ld (hl),a			;9b67
	ld a,009h		;9b68
	ld (0d948h),a		;9b6a   ; y el empuje se acorta a 9 pasos
L_9B6D:
	ld a,045h		;9b6d   ; efecto de sonido 0x45, el de activar algo
	jp reproduce_efecto		;9b6f
estado_6_puerta_giratoria:		; Estado 6 (PASANDO POR UNA PUERTA GIRATORIA): cada dos fotogramas cuenta atras 0xD945; mientras dura, avanza la animacion de andar -el jugador cruza la puerta-; al agotarse vuelve al estado 0
	ld a,(0d803h)		;9b72   ; bit 0 del contador de fotogramas: solo actua uno de cada dos
	and 001h		;9b75
	ret nz			;9b77
	ld hl,0d945h		;9b78   ; HL = 0xD945, el contador de la fase
	dec (hl)			;9b7b   ; cuenta atras
	jr z,termina_estado_6		;9b7c
	ld hl,0d93eh		;9b7e   ; mientras dure: sigue avanzando la animacion de andar
	inc (hl)			;9b81
	jp L_98D3		;9b82
termina_estado_6:		; El contador de la fase 6 se agoto: estado := 0 (A ya vale 0 al llegar aqui)
	ld (0d934h),a		;9b85   ; estado := 0
	ret			;9b88
realinea_x_del_jugador:		; Prueba dos celdas con 0xB7BD (desplazamientos 0x040C y 0x0B0C) para decidir si la X del jugador se redondea hacia arriba (+4) o hacia abajo, y la alinea a multiplo de 4
	ld hl,0d937h		;9b89   ; HL = 0xD937, la posicion del jugador
	ld bc,0040ch		;9b8c   ; BC = 0x040C: cuatro pixeles a un lado, doce hacia abajo
	call sondea_a_tres_alturas		;9b8f   ; la primera prueba
	ld b,004h		;9b92   ; por defecto, redondea sumando 4
	jr nc,alinea_x_a_cuatro		;9b94
	ld bc,00b0ch		;9b96   ; BC = 0x0B0C: once pixeles al otro lado, la misma altura
	call sondea_a_tres_alturas		;9b99
	ret c			;9b9c   ; si esa tambien da C, deja la X como esta
	ld b,000h		;9b9d   ; si no, alinea sin sumar nada
alinea_x_a_cuatro:		; Suma B a la X del jugador y la alinea a multiplo de 4 (and 0xFC)
	ld hl,0d939h		;9b9f   ; HL = 0xD939, la X del jugador
	ld a,(hl)			;9ba2
	add a,b			;9ba3   ; X += B (0 o 4)
	and 0fch		;9ba4   ; y se alinea a multiplo de 4
	ld (hl),a			;9ba6
	ret			;9ba7
prepara_sala_nueva:		; Borra los seis bytes de estado del jugador (0xD930-0xD935) y repinta de cero el marco de la sala: el borde de arriba, el de abajo, el rotulo del lateral y las seis franjas repetidas. Lo llama 0x84F7 justo antes de carga_la_sala
	ld hl,0d934h		;9ba8   ; HL = 0xD930, el principio del bloque de estado del jugador
	ld de,0d935h		;9bab
	ld bc,00343h		;9bae   ; BC = 5 bytes a propagar con el ldir (6 en total con el primero)
	ld (hl),000h		;9bb1
	ldir		;9bb3   ; ...y el ldir arrastra ese 0 por los cinco siguientes
	ld hl,02200h		;9bb5   ; el guion 0xA1F2 en VRAM 0x2200
	ld de,0a1f2h		;9bb8
	call dibuja_guion_x3_tercios		;9bbb
	ld hl,00228h		;9bbe   ; el guion 0xA333 en VRAM 0x0228
	ld de,0a333h		;9bc1
	call dibuja_guion_x3_tercios		;9bc4
	ld hl,02340h		;9bc7
	ld de,023b8h		;9bca
	ld c,00fh		;9bcd   ; C = 15 PATRONES a voltear con 0x8759: los tiles 0x68-0x76 (la puerta de salida, la palanca y las escaleras) se copian del reves a 0x77-0x85. El cartucho no guarda esos dibujos dos veces: los fabrica al vuelo
	call voltea_patrones		;9bcf
	ld de,0a397h		;9bd2   ; el guion 0xA397 en VRAM 0x03B8
	ld hl,003b8h		;9bd5
	call dibuja_guion_x3_tercios		;9bd8
	ld b,006h		;9bdb   ; seis repeticiones del mismo guion, una cada 8 filas
	ld hl,02430h		;9bdd
repite_franja_seis_veces:		; Bucle que dibuja el guion 0xA329 seis veces, bajando 8 filas de VRAM en cada vuelta
	ld de,0a329h		;9be0   ; DE = el guion 0xA329
	push hl			;9be3
	push bc			;9be4
	call dibuja_guion_x3_tercios		;9be5   ; lo dibuja en los tres tercios
	pop bc			;9be8
	pop hl			;9be9
	ld de,00008h		;9bea   ; la vuelta siguiente, 8 filas mas abajo
	add hl,de			;9bed
	djnz repite_franja_seis_veces		;9bee
	ld de,0a3ach		;9bf0   ; rematado el bucle, el guion 0xA3AC en VRAM 0x0430
	ld hl,00430h		;9bf3
	call dibuja_guion_x3_tercios		;9bf6
	ld de,0a150h		;9bf9   ; dos guiones mas con su direccion incluida
	call dibuja_guion_con_direccion		;9bfc
	ld de,0a0f0h		;9bff
	call dibuja_guion_con_direccion		;9c02
	ld hl,01940h		;9c05
	ld de,01c50h		;9c08
	ld c,003h		;9c0b   ; C = 3 SPRITES a voltear: la momia de 0x1940 se copia en espejo a 0x1C50, o sea al patron 0x88
	call voltea_sprites		;9c0d
L_9C10:
	ld a,(0d944h)		;9c10   ; A = (0xD944), el objeto que lleva el jugador
	rra			;9c13   ; tres rra y &0x1e: el nibble alto pasa a indice de palabra (x2)
	rra			;9c14
	rra			;9c15
	and 01eh		;9c16
	ld hl,09c2fh		;9c18   ; HL = tabla_5050_indice, los tres juegos de sprites: manos vacias, cuchillo, pico
	call palabra_de_tabla		;9c1b   ; HL = el guion que toca
	ex de,hl			;9c1e
	ld hl,01800h		;9c1f   ; destino: VRAM 0x1800
	push hl			;9c22
	call dibuja_guion_con_direccion		;9c23   ; lo dibuja
	pop hl			;9c26
	ld de,01b10h		;9c27   ; y remata copiando 10 filas a VRAM 0x1B10
	ld c,00ah		;9c2a
	jp voltea_sprites		;9c2c

; ----------------------------------------------------------------------
; DATOS tabla_de_tres_guiones: Tres punteros (0x9DC8, 0x9E84, 0x9FB7): los
;   sprites de manos vacias, cuchillo y pico; los coge 0x9C18 por
;   palabra_de_tabla.
;   0x9c2f..0x9c35  (6 bytes)
DATA_tabla_de_tres_guiones:
	defw 09dc8h,09e84h,09fb7h	; 9c2f  -> DATA_guion_51e9_disco DATA_guion_52a5_disco DATA_guion_53d8_disco

; ----------------------------------------------------------------------
; DATOS ld_hl_suelto: ld hl,0xD937 que el trazado no alcanza; sigue en 0x9C38.
;   0x9c35..0x9c38  (3 bytes)
DATA_ld_hl_suelto:
	defb 021h,037h,0d9h	; 9c35

; ======================================================================
; CODIGO 0x9c38..0x9cd5  (157 bytes)
; ======================================================================


hay_hueco_delante:		; Mira la celda que hay delante del jugador -a 15 pixeles a un lado o a 11 al otro, segun el bit 0 del byte anterior a HL- y devuelve Z si es del tipo 0x1x (solida), o C si no
	push hl			;9c38
	dec hl			;9c39   ; HL-1: el byte de direccion que hay justo antes de la posicion
	ld a,(hl)			;9c3a
	inc hl			;9c3b
	ld bc,0050fh		;9c3c   ; BC = 0x050F: cinco filas hacia abajo, quince pixeles a un lado
	rra			;9c3f   ; bit 0 de la direccion
	jr c,L_9C44		;9c40
	ld b,00bh		;9c42   ; al otro lado, once pixeles en vez de quince
L_9C44:
	call lee_celda_de_sala		;9c44
	pop hl			;9c47
	and 0f0h		;9c48   ; nibble alto 1 = solida
	cp 010h		;9c4a
	ret z			;9c4c
	scf			;9c4d   ; no es solida: devuelve C
	ret			;9c4e
hay_suelo_bajo_los_pies:		; Comprueba con dos sondas (6 y 10 pixeles a los lados, 0x11 hacia abajo) si hay suelo bajo el jugador. Si lo hay devuelve Z; si no, alinea antes la X a multiplo de 4 -para que la caida empiece cuadrada con la rejilla- y devuelve C
	ld hl,0d937h		;9c4f   ; HL = 0xD937, la posicion del jugador
hay_suelo_bajo:		; Igual que hay_suelo_bajo_los_pies pero para la posicion que traiga el llamador en HL, no solo la del jugador
	call sondea_los_dos_pies		;9c52   ; las dos sondas bajo los pies
	ret z			;9c55   ; con Z hay suelo: vuelve sin tocar nada
	inc hl			;9c56   ; sin suelo: HL avanza a la X (dos bytes mas alla)
	inc hl			;9c57
	ld a,(hl)			;9c58
	and 007h		;9c59   ; X mod 8, comparada con 4: decide si redondea hacia arriba
	cp 004h		;9c5b
	ld a,(hl)			;9c5d
	jr nc,L_9C62		;9c5e
	add a,004h		;9c60   ; por debajo de 4, suma 4 antes de alinear
L_9C62:
	and 0fch		;9c62   ; alinea la X a multiplo de 4
	ld (hl),a			;9c64
	scf			;9c65   ; devuelve C: no hay suelo
	ret			;9c66
sondea_los_dos_pies:		; Lanza sondea_una_celda dos veces, a 6 y a 10 pixeles a los lados de la posicion y 0x11 pixeles por debajo: si cualquiera de las dos da suelo, el jugador se sostiene
	ld bc,00611h		;9c67
	call sondea_una_celda		;9c6a   ; la primera sonda
	ret z			;9c6d   ; con Z ya hay suelo, no hace falta la segunda
	ld bc,00a11h		;9c6e   ; BC = 0x0A11: diez pixeles, el otro pie
sondea_una_celda:		; Lee la celda desplazada (B,C) desde la posicion de HL y la clasifica: Z si es del tipo 0x1x (suelo), Z tambien si es 0x5x, y en el caso especial de que el estado del registro (HL-3) sea 2 devuelve el tipo en A y baja B. Es la sonda basica que usan todas las comprobaciones de suelo y pared
	push hl			;9c71
	call lee_celda_de_sala		;9c72   ; lee la celda desplazada
	ex de,hl			;9c75   ; HL = el puntero al buffer de sala que devolvio
	pop hl			;9c76
	dec hl			;9c77   ; HL-3 desde la posicion: el byte de estado del registro
	dec hl			;9c78
	dec hl			;9c79
	ld b,(hl)			;9c7a   ; B = el estado
	inc hl			;9c7b   ; HL vuelve a la posicion
	inc hl			;9c7c
	inc hl			;9c7d
	and 0f0h		;9c7e   ; solo interesa el nibble alto de la celda
	ld c,a			;9c80   ; C lo guarda
	cp 010h		;9c81   ; tipo 0x1x: suelo solido, devuelve Z
	ret z			;9c83
	ld a,b			;9c84
	cp 002h		;9c85   ; estado 2: caso especial, sigue en 0x9C8D
	ld a,c			;9c87
	jr z,apoyo_del_estado_2		;9c88
	cp 050h		;9c8a   ; cualquier otro estado: solo el tipo 0x5x cuenta como apoyo
	ret			;9c8c
apoyo_del_estado_2:		; Caso especial del estado 2 dentro de sondea_una_celda: devuelve el tipo de celda tal cual y baja B en uno
	ld a,c			;9c8d   ; A = el tipo de celda, sin comparar con nada
	dec b			;9c8e   ; B (el estado) baja uno
	ret			;9c8f
lee_celda_propia:		; Envoltorio de lee_celda_de_sala con desplazamiento (B,C)=(0,0): lee la celda de sala en la posicion EXACTA que trae el llamador, sin desplazarla
	push de			;9c90
	push bc			;9c91
	ld bc,00000h		;9c92   ; BC=0 antes de entrar en lee_celda_de_sala: sin desplazamiento de fila ni de columna, la celda que se lee es la de la posicion tal cual
	call lee_celda_de_sala		;9c95
	pop bc			;9c98
	pop de			;9c99
	ret			;9c9a
lee_celda_de_sala:		; Con HL=puntero a una posicion (byte suelto en (HL), palabra de 16 bits en (HL+2)/(HL+3)) y BC=(desplazamiento de fila con signo, ajuste de fila): calcula fila*96+columna y devuelve en A el byte del buffer de sala (0xCF00+) en esa celda
	ld a,(hl)			;9c9b
	add a,c			;9c9c   ; A = (HL)+C, luego >>3 y &0x1F: convierte un byte "en bruto" (mas el ajuste C) en un indice de fila 0-31 -el mismo truco de 3 `rra` que tabla_de_atributos usa para nibbles, aqui sobre bits distintos-
	rra			;9c9d
	rra			;9c9e
	rra			;9c9f
	and 01fh		;9ca0
	ld e,a			;9ca2
	ld d,000h		;9ca3
	ex de,hl			;9ca5
	add hl,hl			;9ca6   ; fila*32 (`add hl,hl` x5) mas fila*64 (duplicando ese resultado) = fila*96: el mismo stride de fila que confirmo la CORRECCION de carga_la_sala, con aritmetica independiente
	add hl,hl			;9ca7
	add hl,hl			;9ca8
	add hl,hl			;9ca9
	add hl,hl			;9caa
	push bc			;9cab
	ld b,h			;9cac
	ld c,l			;9cad
	add hl,hl			;9cae
	add hl,bc			;9caf
	pop bc			;9cb0
	ex de,hl			;9cb1
	inc hl			;9cb2
	inc hl			;9cb3
	ld a,(hl)			;9cb4   ; lee la posicion de 16 bits que trae el llamador en (HL+2)/(HL+3), formato low/high -HL en si mismo es un PUNTERO a un registro de posicion, no la posicion-
	inc hl			;9cb5
	ld h,(hl)			;9cb6
	ld l,a			;9cb7
	push bc			;9cb8
	ld c,b			;9cb9
	ld b,000h		;9cba
	bit 7,c		;9cbc   ; B (el segundo parametro) se extiende de signo a 16 bits (`bit 7,c / dec b`) antes de sumarlo: es un desplazamiento CON SIGNO sobre la posicion, para poder mirar celdas "por delante" o "por detras"
	jr z,L_9CC1		;9cbe
	dec b			;9cc0
L_9CC1:
	add hl,bc			;9cc1
	ld a,l			;9cc2
	pop bc			;9cc3
	srl h		;9cc4   ; tres `srl h / rra`: desplaza la posicion (ya con el ajuste de B sumado) 3 bits a la derecha -SUPOSICION: la posicion se guarda en octavos de celda (subpixel), y este /8 la convierte en columna entera; no verificado en caliente-
	rra			;9cc6
	srl h		;9cc7
	rra			;9cc9
	srl h		;9cca
	rra			;9ccc
	ld l,a			;9ccd
	add hl,de			;9cce
	ld de,0cf00h		;9ccf
	add hl,de			;9cd2   ; fila*96 + columna + 0xCF00: la misma base y el mismo stride que usa carga_la_sala para escribir, aqui para LEER
	ld a,(hl)			;9cd3
	ret			;9cd4

; ----------------------------------------------------------------------
; DATOS scf_ret_suelto: scf / ret que el trazado no alcanza.
;   0x9cd5..0x9cd7  (2 bytes)
DATA_scf_ret_suelto:
	defb 037h,0c9h	; 9cd5

; ======================================================================
; CODIGO 0x9cd7..0x9d47  (112 bytes)
; ======================================================================


celda_alineada_libre:		; Solo actua con la posicion alineada a celda (X mod 8 = 0): mira la celda 8 pixeles a un lado y 0x10 por debajo y devuelve Z si es del tipo 0x1x
	ld a,(hl)			;9cd7   ; X mod 8: solo con la posicion cuadrada en la rejilla
	and 007h		;9cd8
	ret nz			;9cda
	push bc			;9cdb
	ld bc,00810h		;9cdc   ; BC = 0x0810: ocho pixeles a un lado, 0x10 por debajo
	call lee_celda_de_sala		;9cdf
	and 0f0h		;9ce2   ; nibble alto 1 = solida
	cp 010h		;9ce4
	pop bc			;9ce6
	ret z			;9ce7
	and a			;9ce8   ; cualquier otra cosa: devuelve NZ y sin C
	ret			;9ce9
mueve_al_jugador:		; Aplica al jugador el movimiento que pide la entrada de 0xD935: si los bits 0-1 dicen que hay direccion y la celda en diagonal (una fila abajo, una columna a un lado) es de las que aceptan el movimiento diagonal (0x2x o 0x3x), pasa al estado 3 y desplaza la Y segun la tabla de 0x9D47, que dibuja el perfil del escalon
	ld hl,0d935h		;9cea   ; HL = 0xD935, la entrada de este fotograma
mueve_registro:		; Igual que mueve_al_jugador, pero para el registro que traiga el llamador en HL: lo usan tambien las entidades
	ld a,(hl)			;9ced   ; A = la entrada del registro
	and 003h		;9cee   ; bits 0-1: hay direccion pedida
	jr z,$+95		;9cf0   ; sin direccion: se va al final sin hacer nada
	rra			;9cf2
	jr nc,$+95		;9cf3   ; el bit 0 tiene que estar puesto
	inc hl			;9cf5   ; HL avanza cuatro bytes hasta la X del registro
	inc hl			;9cf6
	inc hl			;9cf7
	inc hl			;9cf8
	ld a,(hl)			;9cf9
	and 007h		;9cfa   ; X mod 8: la posicion dentro de la celda
	jr z,$+83		;9cfc   ; con la X cuadrada, se va al final
	sub 005h		;9cfe   ; resto por debajo de 5: B = 0x22; a partir de 5: B = 0x21
	ld b,022h		;9d00
	jr c,L_9D05		;9d02
	dec b			;9d04
L_9D05:
	dec hl			;9d05   ; HL vuelve a la Y del registro
	dec hl			;9d06
	push hl			;9d07
	call lee_celda_propia		;9d08   ; lee la celda de esa posicion; HL queda apuntando al buffer de sala
	ld a,061h		;9d0b
	call suma_a_hl		;9d0d   ; HL += 0x61 = 97: una fila mas abajo (96) y una columna a la derecha
	ld a,(hl)			;9d10   ; A = esa celda diagonal; C la guarda
	ld c,a			;9d11
	pop hl			;9d12
	cp b			;9d13   ; comparada con el tipo esperado (0x21 o 0x22)
	jr z,aplica_paso_diagonal		;9d14
	push af			;9d16
	ld a,b			;9d17
	add a,010h		;9d18   ; si no cuadra, prueba tambien con 0x10 mas: los tipos 0x31/0x32
	ld b,a			;9d1a
	pop af			;9d1b
	cp b			;9d1c
	jr nz,$+50		;9d1d   ; sigue sin cuadrar: no hay movimiento diagonal, se va al final
aplica_paso_diagonal:		; La celda diagonal acepta el paso: guarda en 0xD943 el sentido (bit 0 invertido del tipo de celda), desplaza la Y segun la tabla de 0x9D47 indexada por X mod 8, y deja el registro en estado 3
	and 001h		;9d1f   ; bit 0 del tipo de celda, invertido: el sentido del escalon
	xor 001h		;9d21
	ld b,a			;9d23
	ld a,(0d94dh)		;9d24   ; (0xD94D): con el puesto, no se toca el sentido guardado
	and a			;9d27
	jr nz,desplaza_y_por_tabla		;9d28
	ld a,b			;9d2a
	ld (0d943h),a		;9d2b   ; (0xD943) := el sentido del escalon
desplaza_y_por_tabla:		; Suma a la Y del registro el valor que la tabla de 0x9D47 (0,-1,-2,-3,-4,-3,-2,-1) asigna a la X mod 8, y deja el estado del registro en 3
	inc hl			;9d2e   ; HL avanza a la X del registro
	inc hl			;9d2f
	ld a,(hl)			;9d30   ; A = la X
	dec hl			;9d31   ; HL vuelve a la Y
	dec hl			;9d32
	ld de,09d47h		;9d33   ; DE = la tabla de perfil de 0x9D47
	and 007h		;9d36   ; X mod 8: la posicion dentro de la celda
	call suma_a_de		;9d38   ; DE += esa posicion
	ld a,(de)			;9d3b   ; A = el desplazamiento de Y de esa posicion
	add a,(hl)			;9d3c   ; Y += ese desplazamiento
	ld (hl),a			;9d3d
	dec hl			;9d3e   ; HL-3: el byte de estado del registro
	dec hl			;9d3f
	dec hl			;9d40
	ld (hl),003h		;9d41   ; estado := 3
	xor a			;9d43   ; devuelve Z y sin C: se ha movido
	cp 000h		;9d44
	ret			;9d46

; ----------------------------------------------------------------------
; DATOS perfil_del_escalon: Los ocho desplazamientos de Y del paso en diagonal
;   (00 FF FE FD FC FD FE FF = 0,-1,-2,-3,-4,-3,-2,-1), uno por cada posicion
;   de la X dentro de la celda. desplaza_y_por_tabla (0x9D33) los indexa con X
;   mod 8: dibujan el perfil en V del escalon
;   0x9d47..0x9d4f  (8 bytes)
DATA_perfil_del_escalon:
	defb 000h	; 9d47
	defb 0ffh	; 9d48
	defb 0feh	; 9d49
	defb 0fdh	; 9d4a
	defb 0fch	; 9d4b
	defb 0fdh	; 9d4c
	defb 0feh	; 9d4d
	defb 0ffh	; 9d4e

; ======================================================================
; CODIGO 0x9d4f..0x9dc8  (121 bytes)
; ======================================================================


sin_movimiento:		; Devuelve A=0xFF con NZ: la salida "no se ha podido mover" que comparten mueve_registro y sube_un_escalon
	xor a			;9d4f
	dec a			;9d50
	ret			;9d51
sube_un_escalon:		; Variante de mueve_registro para el otro tipo de escalon: exige que la X mod 8 valga exactamente 4 y que la celda dos filas mas abajo y una columna a la derecha sea del tipo 0x16 o 0x17; entonces sube la Y cuatro pixeles y deja el estado en 3
	inc hl			;9d52   ; HL avanza cuatro bytes hasta la X del registro
	inc hl			;9d53
	inc hl			;9d54
	inc hl			;9d55
	ld a,(hl)			;9d56
	and 007h		;9d57   ; X mod 8, que aqui tiene que valer exactamente 4
	cp 004h		;9d59
	jr nz,sin_movimiento		;9d5b   ; cualquier otra alineacion: no se puede
	dec hl			;9d5d   ; HL vuelve a la Y del registro
	dec hl			;9d5e
	push hl			;9d5f
	call lee_celda_propia		;9d60   ; lee la celda de esa posicion
	ld a,0c1h		;9d63
	call suma_a_hl		;9d65   ; HL += 0xC1 = 193: dos filas mas abajo (192) y una columna a la derecha
	ld a,(hl)			;9d68   ; A = esa celda; C la guarda
	ld c,a			;9d69
	pop hl			;9d6a
	cp 016h		;9d6b   ; solo los tipos 0x16 y 0x17 valen
	jr z,guarda_sentido_del_escalon		;9d6d
	cp 017h		;9d6f
	jr nz,sin_movimiento		;9d71
guarda_sentido_del_escalon:		; Guarda en 0xD943 el bit 0 del tipo de celda (el sentido del escalon) salvo que 0xD94D lo bloquee, y cae en sube_cuatro_pixeles
	ld a,(0d94dh)		;9d73   ; (0xD94D): con el puesto, no se toca el sentido guardado
	and a			;9d76
	jr nz,sube_cuatro_pixeles		;9d77
	ld a,c			;9d79
	and 001h		;9d7a
	ld (0d943h),a		;9d7c   ; (0xD943) := bit 0 del tipo de celda
sube_cuatro_pixeles:		; Sube la Y del registro cuatro pixeles y le deja el estado en 3
	ld a,(hl)			;9d7f   ; Y += 4
	add a,004h		;9d80
	ld (hl),a			;9d82
	dec hl			;9d83   ; HL-3: el byte de estado del registro
	dec hl			;9d84
	dec hl			;9d85
	ld (hl),003h		;9d86   ; estado := 3
	xor a			;9d88   ; devuelve Z y sin C: se ha movido
	cp 000h		;9d89
	ret			;9d8b
mira_celda_hacia_donde_empuja:		; Con la entrada del jugador: si trae los bits 2-3 puestos, mira que hay en la celda hacia la que empuja y devuelve C cuando es del tipo que corresponde (0x5x si la pose esta alineada, 0x1x si no)
	ld hl,0d935h		;9d8c   ; HL = 0xD935, la entrada de este fotograma
mira_celda_del_registro:		; Igual, pero para el registro que traiga el llamador
	ld a,(hl)			;9d8f   ; A = la entrada del registro
	and 00ch		;9d90   ; bits 2-3: sin ellos no se empuja
	ret z			;9d92
	inc hl			;9d93   ; HL avanza al byte de direccion
lee_direccion_y_mira:		; Entrada que salta la comprobacion de la entrada: toma B del byte de direccion que apunta HL y sigue
	ld b,(hl)			;9d94   ; B = el byte de direccion
mira_celda_con_direccion:		; Nucleo compartido: lee la celda de la posicion (HL+1), elige el tipo que hay que encontrar segun la pose -0x5x con la pose alineada, 0x1x con la pose 4- y la busca en esa celda y en la de una fila mas abajo, devolviendo C si la encuentra
	inc hl			;9d95   ; HL avanza a la posicion; DE guarda una copia del puntero
	ld d,h			;9d96
	ld e,l			;9d97
	call lee_celda_propia		;9d98   ; lee la celda de esa posicion
	inc de			;9d9b   ; DE+2: la X del registro
	inc de			;9d9c
	ld a,(de)			;9d9d
	and 007h		;9d9e   ; X mod 8: la alineacion dentro de la celda
	ld c,050h		;9da0   ; por defecto se busca el tipo 0x5x
	jr z,L_9DAA		;9da2   ; con la X cuadrada, se busca 0x5x
	cp 004h		;9da4   ; con la X en la posicion 4 se busca 0x1x; con cualquier otra, no se busca nada
	ld c,010h		;9da6
	jr nz,celda_no_encontrada		;9da8
L_9DAA:
	bit 0,b		;9daa   ; bit 0 de la direccion: mirando a un lado, la celda es la de al lado
	jr nz,L_9DB3		;9dac
	inc hl			;9dae   ; mirando al otro y con la X no cuadrada, dos celdas mas alla
	and a			;9daf
	jr z,L_9DB3		;9db0
	inc hl			;9db2
L_9DB3:
	ld a,(hl)			;9db3   ; el nibble alto de la celda
	and 0f0h		;9db4
	cp c			;9db6   ; si coincide con el tipo buscado, encontrada
	jr z,celda_encontrada		;9db7
	ld a,060h		;9db9   ; si no, prueba una fila mas abajo (HL += 0x60 = 96)
	call suma_a_hl		;9dbb
	ld a,(hl)			;9dbe
	and 0f0h		;9dbf
	cp c			;9dc1   ; tampoco: no hay nada que empujar
	jr nz,celda_no_encontrada		;9dc2
celda_encontrada:		; Devuelve C: la celda buscada esta ahi
	scf			;9dc4   ; C = encontrada
	ret			;9dc5
celda_no_encontrada:		; Devuelve NC: no hay ninguna celda del tipo buscado
	and a			;9dc6   ; NC = no encontrada
	ret			;9dc7

; ----------------------------------------------------------------------
; DATOS guion_51e9_disco: Guion CON direccion (0x4514 del cartucho), destino
;   VRAM 0x1800, apuntado por la entrada 0 de la tabla de 0x5050 del cartucho.
;   Es el guion de 0x51E9 del cartucho, corrido aqui a 0x9DC8, con 2 bytes
;   distintos del cartucho.
;   0x9dc8..0x9e84  (188 bytes)
DATA_guion_51e9_disco:
	defb 000h,018h,086h,000h,001h,003h,000h,007h,008h,003h,000h,08dh,001h,002h,002h,001h	; 9dc8  ................
	defb 000h,000h,001h,000h,0c0h,0e0h,000h,0f0h,008h,003h,000h,087h,0c0h,060h,000h,0c0h	; 9dd8  .............`..
	defb 000h,000h,0c0h,003h,000h,08ch,003h,000h,003h,007h,003h,001h,000h,001h,001h,000h	; 9de8  ................
	defb 001h,001h,004h,000h,093h,0e0h,000h,0f0h,0f0h,0e0h,0c0h,000h,080h,0e0h,000h,080h	; 9df8  ................
	defb 080h,000h,000h,001h,003h,000h,007h,008h,003h,000h,003h,003h,002h,009h,003h,000h	; 9e08  ................
	defb 085h,0c0h,0e0h,000h,0f0h,008h,003h,000h,087h,0c0h,000h,0c0h,0c0h,000h,000h,0e0h	; 9e18  ................
	defb 003h,000h,086h,003h,000h,003h,007h,003h,001h,003h,000h,002h,006h,005h,000h,093h	; 9e28  ................
	defb 0e0h,000h,0f0h,0f0h,0e0h,0c0h,000h,0e0h,000h,000h,0c0h,0c0h,000h,000h,001h,003h	; 9e38  ................
	defb 000h,007h,008h,003h,000h,002h,003h,002h,001h,089h,000h,00ch,008h,000h,0c0h,0e0h	; 9e48  ................
	defb 000h,0f0h,008h,003h,000h,086h,060h,0c0h,0c0h,0c8h,088h,018h,004h,000h,08ch,003h	; 9e58  ......`.........
	defb 000h,003h,007h,003h,001h,004h,00ch,004h,002h,007h,002h,004h,000h,08bh,0e0h,000h	; 9e68  ................
	defb 0f0h,0f0h,0e0h,0c0h,080h,030h,020h,000h,070h,001h,000h,000h	; 9e78  .....0 .p...

; ----------------------------------------------------------------------
; DATOS guion_52a5_disco: Guion CON direccion (0x4514 del cartucho), destino
;   VRAM 0x1800, apuntado por la entrada 1 de la tabla de 0x5050 del cartucho.
;   Es el guion de 0x52A5 del cartucho, corrido aqui a 0x9E84, con 1 byte
;   distinto del cartucho.
;   0x9e84..0x9fb7  (307 bytes)
DATA_guion_52a5_disco:
	defb 000h,018h,086h,000h,001h,003h,000h,007h,008h,003h,000h,08ch,001h,003h,003h,001h	; 9e84  ................
	defb 000h,000h,001h,000h,0c0h,0e4h,00ch,0fch,004h,00ch,087h,0d6h,0f0h,084h,0cah,000h	; 9e94  ................
	defb 000h,0c0h,003h,000h,086h,003h,000h,003h,007h,003h,001h,004h,000h,002h,001h,004h	; 9ea4  ................
	defb 000h,093h,0e0h,000h,0f0h,0f0h,0e0h,0c0h,008h,00ch,070h,000h,080h,080h,000h,000h	; 9eb4  ..........p.....
	defb 001h,003h,000h,007h,008h,003h,000h,003h,003h,002h,009h,003h,000h,084h,0c8h,0f8h	; 9ec4  ................
	defb 018h,0f8h,004h,018h,087h,07ch,000h,0d4h,0c0h,000h,000h,0e0h,003h,000h,086h,003h	; 9ed4  .....|..........
	defb 000h,003h,007h,003h,001h,003h,000h,002h,006h,005h,000h,082h,0e0h,000h,003h,0e0h	; 9ee4  ................
	defb 08eh,0c0h,080h,0f8h,000h,000h,0c0h,0c0h,000h,000h,001h,003h,000h,007h,008h,003h	; 9ef4  ................
	defb 000h,002h,003h,002h,001h,092h,000h,00ch,008h,000h,0c2h,0e6h,006h,0f6h,00eh,006h	; 9f04  ................
	defb 006h,00fh,060h,0e5h,0c0h,0c8h,088h,018h,004h,000h,08ch,003h,000h,003h,007h,003h	; 9f14  ..`.............
	defb 001h,004h,00ch,008h,002h,007h,002h,004h,000h,096h,0e0h,000h,0f0h,0f0h,0e0h,0c0h	; 9f24  ................
	defb 09eh,018h,000h,000h,070h,000h,000h,0c0h,0e1h,077h,030h,003h,020h,004h,002h,001h	; 9f34  ....p....w0. ...
	defb 003h,003h,003h,000h,091h,00eh,000h,0c0h,0e0h,000h,0f0h,088h,050h,020h,000h,0e0h	; 9f44  ............P ..
	defb 0c0h,080h,080h,000h,000h,038h,003h,000h,086h,00bh,01ch,00fh,01bh,01dh,00eh,003h	; 9f54  .....8..........
	defb 000h,083h,003h,007h,006h,004h,000h,08ch,0e0h,000h,070h,0a0h,0c0h,0e0h,000h,000h	; 9f64  ..........p.....
	defb 060h,070h,030h,030h,003h,000h,08ah,001h,003h,004h,008h,004h,000h,003h,002h,007h	; 9f74  `p00............
	defb 003h,003h,000h,08dh,00eh,000h,000h,0c0h,0e0h,010h,008h,010h,020h,040h,000h,080h	; 9f84  ............ @..
	defb 040h,003h,000h,081h,070h,004h,000h,08bh,003h,007h,003h,001h,000h,001h,000h,004h	; 9f94  @...p...........
	defb 006h,006h,00ch,005h,000h,08ch,0e0h,0f0h,0e0h,0c0h,080h,0e0h,070h,090h,0e0h,060h	; 9fa4  ............p..`
	defb 060h,000h,000h	; 9fb4

; ----------------------------------------------------------------------
; DATOS guion_53d8_disco: Guion CON direccion (0x4514 del cartucho), destino
;   VRAM 0x1800, apuntado por la entrada 2 de la tabla de 0x5050 del cartucho.
;   Es el guion de 0x53D8 del cartucho, corrido aqui a 0x9FB7, con 4 bytes
;   distintos del cartucho.
;   0x9fb7..0xa0f0  (313 bytes)
DATA_guion_53d8_disco:
	defb 000h,018h,096h,000h,001h,003h,000h,067h,004h,018h,00ch,006h,001h,003h,003h,001h	; 9fb7  .......g........
	defb 000h,000h,001h,000h,0c0h,0e0h,000h,0f0h,008h,003h,000h,002h,0c0h,08fh,080h,0c0h	; 9fc7  ................
	defb 000h,000h,0c0h,000h,008h,010h,013h,010h,033h,027h,023h,021h,002h,003h,000h,002h	; 9fd7  ........3'#!....
	defb 001h,004h,000h,096h,0e0h,000h,0f0h,0f0h,0e0h,0c0h,020h,010h,078h,000h,080h,080h	; 9fe7  .......... .x...
	defb 000h,000h,001h,003h,000h,007h,060h,020h,008h,004h,003h,003h,002h,009h,003h,000h	; 9ff7  ......` ........
	defb 085h,0c0h,0e0h,000h,0f0h,008h,003h,000h,095h,0c0h,000h,0c0h,0c0h,000h,000h,0e0h	; a007  ................
	defb 000h,000h,008h,01bh,010h,013h,017h,063h,041h,040h,000h,000h,006h,006h,005h,000h	; a017  .......cA@......
	defb 097h,0e0h,000h,0f0h,0f0h,0e0h,0c0h,000h,0e0h,000h,000h,0c0h,0c0h,000h,000h,001h	; a027  ................
	defb 003h,000h,007h,048h,080h,018h,00eh,003h,003h,001h,089h,000h,00ch,008h,000h,0c0h	; a037  ...H............
	defb 0e0h,000h,0f0h,008h,003h,000h,086h,060h,0e8h,0c0h,0c8h,088h,018h,003h,000h,08dh	; a047  .......`........
	defb 010h,033h,020h,023h,067h,0e3h,081h,084h,08ch,008h,002h,007h,002h,004h,000h,08bh	; a057  .3 #g...........
	defb 0e0h,000h,0f0h,0f0h,0e0h,0c0h,090h,010h,000h,000h,070h,003h,000h,085h,001h,003h	; a067  ..........p.....
	defb 000h,007h,008h,003h,000h,003h,003h,003h,000h,091h,00eh,000h,000h,0d0h,030h,0f0h	; a077  ..............0.
	defb 010h,010h,000h,020h,0a0h,040h,080h,080h,000h,000h,01ch,003h,000h,086h,003h,000h	; a087  ... .@..........
	defb 003h,00fh,007h,003h,003h,000h,093h,003h,007h,006h,000h,010h,0f8h,004h,0c2h,000h	; a097  ................
	defb 0e0h,0e0h,0f0h,0d0h,040h,080h,060h,060h,030h,018h,003h,000h,09eh,001h,003h,004h	; a0a7  ....@.``0.......
	defb 008h,004h,000h,003h,002h,007h,003h,000h,000h,008h,00eh,000h,000h,0c0h,0e0h,010h	; a0b7  ................
	defb 008h,010h,020h,080h,040h,0a0h,050h,018h,008h,000h,060h,004h,000h,08bh,003h,007h	; a0c7  .. .@.P...`.....
	defb 003h,001h,000h,001h,000h,004h,006h,004h,004h,005h,000h,08ch,0e0h,0f0h,0e0h,0c0h	; a0d7  ................
	defb 000h,080h,040h,0a2h,0c2h,042h,046h,00ch,000h	; a0e7  ..@..BF..

; ----------------------------------------------------------------------
; DATOS guion_5511: Guion CON direccion (L_4514), destino VRAM 0x1940, cargado
;   directo en 0x9BFF
;   0xa0f0..0xa150  (96 bytes)
DATA_guion_5511:
	defb 040h,019h,082h,000h,003h,004h,007h,086h,003h,003h,007h,004h,007h,007h,004h,003h	; a0f0  @...............
	defb 092h,000h,0c0h,0e0h,040h,0e0h,0e0h,0c0h,080h,0e0h,080h,060h,080h,080h,000h,000h	; a100  ....@......`....
	defb 080h,000h,003h,004h,007h,08eh,003h,003h,007h,004h,007h,007h,01fh,01eh,011h,001h	; a110  ................
	defb 000h,0c0h,0e0h,040h,003h,0e0h,08bh,0c0h,080h,0e0h,0b0h,0c0h,0c0h,080h,080h,0c0h	; a120  ...@............
	defb 000h,003h,004h,007h,09ah,003h,003h,007h,006h,005h,001h,003h,007h,00eh,008h,000h	; a130  ................
	defb 0c0h,0e0h,040h,0e0h,000h,0e0h,0c0h,0e0h,078h,048h,0c0h,0e8h,0f8h,018h,000h,000h	; a140  ..@.....xH......

; ----------------------------------------------------------------------
; DATOS guion_5571: Guion CON direccion (0x4514 del cartucho), destino VRAM
;   0x1ea0, cargado directo en 0x501A del cartucho
;   0xa150..0xa1f2  (162 bytes)
DATA_guion_5571:
	defb 0a0h,01eh,002h,000h,08dh,020h,000h,008h,004h,000h,000h,0b0h,000h,000h,004h,008h	; a150  ..... ..........
	defb 000h,020h,003h,000h,08dh,082h,000h,088h,090h,000h,000h,00dh,000h,000h,090h,088h	; a160  . ..............
	defb 000h,082h,00ah,000h,002h,044h,085h,07eh,010h,010h,07eh,044h,018h,000h,008h,0ffh	; a170  .....D.~..~D....
	defb 010h,000h,08fh,044h,07eh,010h,010h,07eh,044h,044h,07eh,010h,010h,07eh,044h,044h	; a180  ...D~..~DD~..~DD
	defb 07eh,010h,011h,000h,010h,0ffh,012h,000h,08ch,001h,00ah,01fh,01fh,00fh,017h,03fh	; a190  ~..............?
	defb 01fh,007h,00fh,00bh,006h,004h,000h,08ch,080h,0e0h,0f0h,0f0h,0e0h,0f0h,0e8h,0f8h	; a1a0  ................
	defb 0f8h,0d0h,0f0h,0c0h,006h,000h,087h,002h,007h,003h,005h,007h,003h,001h,009h,000h	; a1b0  ................
	defb 086h,0c0h,0a0h,0f0h,0d0h,0e0h,0a0h,006h,000h,087h,0c0h,0e0h,074h,038h,01ch,02eh	; a1c0  ............t8..
	defb 004h,019h,000h,087h,003h,007h,02eh,01ch,038h,074h,020h,019h,000h,087h,040h,0e8h	; a1d0  ........8t ...@.
	defb 070h,038h,05ch,00eh,006h,019h,000h,087h,002h,017h,00eh,01ch,03ah,070h,060h,019h	; a1e0  p8\.........:p`.
	defb 000h,000h	; a1f0

; ----------------------------------------------------------------------
; DATOS guion_5613: Guion para L_451a (sin direccion), cargado en 0x9BB8
;   0xa1f2..0xa329  (311 bytes)
DATA_guion_5613:
	defb 003h,0feh,081h,000h,003h,0efh,083h,000h,0ffh,0ffh,006h,000h,003h,0ffh,005h,000h	; a1f2  ................
	defb 084h,080h,0c1h,063h,000h,003h,0f7h,082h,000h,081h,004h,000h,089h,0c1h,0e3h,000h	; a202  ...c............
	defb 0c0h,0e0h,074h,038h,01ch,028h,006h,000h,092h,005h,003h,007h,002h,000h,000h,060h	; a212  ..t8.(.........`
	defb 0e0h,0c0h,080h,000h,080h,050h,0e0h,070h,0b8h,01ch,00ch,004h,000h,08ch,001h,000h	; a222  .....P.p........
	defb 001h,003h,007h,006h,000h,000h,040h,0e0h,0c0h,0a0h,003h,000h,084h,024h,018h,018h	; a232  ......@......$..
	defb 07eh,003h,018h,088h,020h,018h,00ch,00ch,01ah,033h,061h,0c0h,026h,000h,0a2h,049h	; a242  ~... ....3a.&..I
	defb 02ah,002h,001h,004h,002h,000h,006h,000h,000h,040h,080h,020h,040h,000h,060h,000h	; a252  *........@. @.`.
	defb 000h,0ffh,080h,0eeh,0eeh,080h,0bbh,0bbh,080h,0ffh,001h,0efh,0efh,001h,0bbh,0bbh	; a262  ................
	defb 001h,030h,000h,082h,07eh,081h,003h,018h,002h,03ch,085h,018h,07eh,0e7h,0c3h,0c3h	; a272  .0..~....<..~...
	defb 003h,0e7h,083h,0ffh,081h,07eh,006h,000h,005h,0f0h,083h,0b0h,010h,0d0h,004h,00fh	; a282  .....~..........
	defb 002h,00eh,084h,008h,00bh,070h,070h,006h,0f0h,008h,00fh,081h,0ffh,004h,000h,087h	; a292  .....pp.........
	defb 0fch,0f0h,0c0h,0ffh,0fch,0f0h,0c0h,008h,000h,002h,001h,002h,00fh,002h,000h,003h	; a2a2  ................
	defb 01fh,08dh,0ffh,000h,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h,000h,00ah,00ah,004h	; a2b2  ................
	defb 00eh,002h,00ah,002h,0e0h,004h,0a0h,002h,0e0h,008h,03fh,008h,070h,0b0h,0ffh,0ddh	; a2c2  ..........?.p...
	defb 0ddh,081h,0f7h,0f7h,081h,0ddh,0ddh,081h,0f7h,0f7h,081h,0ddh,0ddh,081h,0f7h,0f7h	; a2d2  ................
	defb 081h,0ddh,0ddh,081h,0f7h,0ffh,00fh,00dh,00dh,008h,00fh,00fh,008h,00dh,00dh,008h	; a2e2  ................
	defb 00fh,00fh,008h,00dh,00dh,008h,0d0h,010h,070h,070h,010h,0d0h,0d0h,010h,003h,00fh	; a2f2  ........pp......
	defb 09dh,008h,00dh,00dh,008h,00fh,0f9h,003h,000h,06eh,02eh,000h,00eh,006h,0f9h,003h	; a302  .........n......
	defb 000h,0f0h,000h,0e0h,0e0h,0efh,000h,0eeh,06eh,02eh,000h,00eh,006h,002h,003h,000h	; a312  ........n.......
	defb 085h,0f0h,000h,0e0h,0e0h,0efh,000h	; a322

; ----------------------------------------------------------------------
; DATOS guion_574a: Guion para L_451a, cargado 6 veces en bucle desde 0x9BE0;
;   0xA397 (100 B dentro) se llama tambien aparte, en 0x9BD2
;   0xa329..0xa3ac  (131 bytes)
DATA_guion_574a:
	defb 088h,000h,03ch,07eh,0bfh,09fh,0dfh,07eh,03ch,000h,003h,0f0h,005h,0a0h,005h,0f0h	; a329  ..<~...~<.......
	defb 003h,0a0h,007h,0f0h,004h,0a0h,005h,0f0h,005h,0a0h,003h,0f0h,005h,0a0h,003h,0f0h	; a339  ................
	defb 005h,0a0h,003h,0f0h,004h,090h,004h,060h,020h,000h,018h,0a0h,040h,050h,082h,090h	; a349  .......` ...@P..
	defb 096h,003h,0f6h,003h,0a6h,081h,060h,003h,06ah,004h,06fh,081h,096h,007h,090h,081h	; a359  ......`.j.o.....
	defb 03eh,004h,03ah,003h,030h,081h,03eh,003h,03ah,006h,030h,08eh,03eh,03fh,03fh,03eh	; a369  >.:.0.>.:.0.>??>
	defb 03fh,03fh,03eh,03fh,03eh,03fh,03fh,03eh,03fh,03fh,005h,0eah,003h,0a0h,081h,0eah	; a379  ??>?>??>??......
	defb 007h,0a0h,005h,0f0h,083h,0e0h,0f0h,0e0h,003h,0f0h,002h,0e0h,00bh,0feh,008h,050h	; a389  ...............P
	defb 008h,0f0h,008h,050h,008h,0f0h,038h,030h,082h,0eah,0f9h,006h,0f0h,082h,0eah,0efh	; a399  ...P..80........
	defb 016h,0f0h,000h	; a3a9

; ----------------------------------------------------------------------
; DATOS guion_57cd: Guion para L_451a, cargado en 0x9BF0; cierra justo donde
;   ya habia codigo conocido (0xA3B9)
;   0xa3ac..0xa3b9  (13 bytes)
DATA_guion_57cd:
	defb 008h,040h,008h,070h,008h,0d0h,008h,0a0h,008h,020h,008h,0e0h,000h	; a3ac  .@.p..... ...

; ======================================================================
; CODIGO 0xa3b9..0xa3ce  (21 bytes)
; ======================================================================


L_A3B9:
	ld hl,0da87h		;a3b9
	ld a,(hl)			;a3bc
	or a			;a3bd
	ret z			;a3be
recorre_entidades_17:		; Recorre la lista de 17 bytes desde el indice 0 y despacha cada entidad por su campo 0 con tabla_57e9 (10 entradas), dejando apilado 0xA6C4 como cierre
	xor a			;a3bf   ; indice de entidad := 0
	ld (0da86h),a		;a3c0
L_A3C3:
	ld hl,0a6c4h		;a3c3   ; apila 0xA6C4: el cierre del recorrido
	push hl			;a3c6
	xor a			;a3c7
	call campo_de_cuchillo		;a3c8   ; campo 0 de la entidad
	call L_8187		;a3cb   ; salta por tabla_57e9 (10 estados)

; ----------------------------------------------------------------------
; DATOS tabla_de_saltos_a3ce: Tabla de saltos de la despachadora 0x8187 tras
;   el call de 0xA3CB: 10 punteros a rutinas (0xA3E2, 0xA41C, 0xA41C, 0xA41C,
;   0xA41D, 0xA479, 0xA5A9, 0xA5C5, 0xA62C, 0xA69B); es la 0x57E9 del
;   cartucho, con las direcciones de este disco.
;   0xa3ce..0xa3e2  (20 bytes)
DATA_tabla_de_saltos_a3ce:
	defb 0e2h,0a3h,01ch,0a4h,01ch,0a4h,01ch,0a4h,01dh,0a4h,079h,0a4h,0a9h,0a5h,0c5h,0a5h	; a3ce  ..........y.....
	defb 02ch,0a6h,09bh,0a6h	; a3de

; ======================================================================
; CODIGO 0xa3e2..0xa474  (146 bytes)
; ======================================================================


entidad_estampa_su_celda:		; Entrada 0 de tabla_57e9: cuenta un paso, lee la celda donde esta la entidad y, si no es del tipo 0x3x, la guarda en su campo 10
	xor a			;a3e2
	call campo_de_cuchillo		;a3e3   ; campo 0 de la entidad
	inc (hl)			;a3e6   ; cuenta un paso
	inc hl			;a3e7
	inc hl			;a3e8
	call lee_celda_propia		;a3e9   ; lee su celda de sala
	ex de,hl			;a3ec
	ld a,00ah		;a3ed
	call campo_de_cuchillo		;a3ef   ; campo 10 de la entidad
	ld a,(de)			;a3f2   ; A = la celda; B la guarda entera
	ld b,a			;a3f3
	and 0f0h		;a3f4   ; nibble alto
	cp 030h		;a3f6   ; el tipo 0x3x no se guarda
	jr z,entidad_marca_su_celda		;a3f8
	ld (hl),b			;a3fa   ; los demas, al campo 10
entidad_marca_su_celda:		; Escribe en la celda de sala el tipo que corresponde -0x31 se deja, 0x21 y 0x22 suben 0x10, y cualquier otro pasa a 0x30- y dibuja el patron 0x4b si esta visible
	ld a,b			;a3fb   ; A = la celda
	cp 031h		;a3fc   ; el tipo 0x31 tiene su propio camino
	jr z,L_A412		;a3fe
	cp 032h		;a400
	jr z,L_A412		;a402
	cp 021h		;a404   ; el tipo 0x21...
	jr z,L_A40C		;a406
	cp 022h		;a408   ; ...y el 0x22 suben 0x10
	jr nz,L_A410		;a40a
L_A40C:
	add a,010h		;a40c   ; mas 0x10: pasan a 0x31 y 0x32
	jr L_A412		;a40e
L_A410:
	ld a,030h		;a410   ; cualquier otro pasa a 0x30
L_A412:
	ld (de),a			;a412   ; escrito en la celda de sala
	xor a			;a413
	call campo_de_cuchillo		;a414   ; campo 0 de la entidad
	ld a,04bh		;a417   ; patron 0x4b, el de la entidad
	jp dibuja_si_esta_visible		;a419   ; dibujado si esta visible
L_A41C:
	ret			;a41c
crea_entidad_desde_el_jugador:		; Rellena una entidad de la lista de 17 bytes a partir del estado del jugador: copia once bytes de plantilla desde 0xAC34 al campo 6, cuenta un paso, copia cinco bytes mas desde 0xD936 (direccion y posicion), alinea la X a multiplo de 8 con el bit 2 puesto segun a que lado mire, y guarda en el campo 10 la celda de sala donde ha caido
	ld a,006h		;a41d   ; efecto de sonido 0x06, el de crear la entidad
	call reproduce_efecto		;a41f
	ld a,006h		;a422
	call campo_de_cuchillo		;a424   ; campo 6 de la entidad
	ex de,hl			;a427
	ld hl,0ac34h		;a428   ; HL = la plantilla de 0xAC34
	ld bc,0000bh		;a42b   ; once bytes de plantilla
	ldir		;a42e
	call cuenta_un_paso_de_entidad		;a430   ; cuenta un paso en el campo 0
	inc hl			;a433
	ld de,0d936h		;a434   ; DE = 0xD936, la direccion del jugador
	ex de,hl			;a437
	ld a,(hl)			;a438   ; A = el byte de direccion, que hace falta para alinear la X
	ld bc,00005h		;a439   ; cinco bytes: direccion y posicion del jugador, copiados tal cual
	ldir		;a43c
	dec de			;a43e
	dec de			;a43f
	dec hl			;a440
	dec hl			;a441
	ld b,008h		;a442   ; por defecto la X se corre 8 pixeles
	rr a		;a444   ; bit 0 de la direccion: a que lado mira
	jr nc,alinea_x_de_la_entidad		;a446
	ld b,000h		;a448   ; mirando al otro lado, no se corre nada
alinea_x_de_la_entidad:		; Alinea a multiplo de 8 la X de la entidad recien creada y le pone el bit 2, dejandola en el centro de la celda; luego guarda en el campo 10 la celda de sala correspondiente
	ld a,(hl)			;a44a   ; A = la X copiada del jugador
	add a,b			;a44b   ; mas el desplazamiento de 8 o 0
	and 0f8h		;a44c   ; alineada a multiplo de 8
	set 2,a		;a44e   ; con el bit 2 puesto: el centro de la celda
	ld (de),a			;a450
	dec de			;a451
	dec de			;a452
	ex de,hl			;a453
	call lee_celda_propia		;a454   ; lee la celda de sala de esa posicion
	ex de,hl			;a457
	ld a,00ah		;a458
	call campo_de_cuchillo		;a45a   ; campo 10 de la entidad
	ex de,hl			;a45d
	ldi		;a45e   ; y guarda ahi los dos bytes de esa celda
	ldi		;a460
	ret			;a462
patron_de_la_entidad:		; Traduce el campo 4 de la entidad (dos bits, tras dos rra) en un numero de patron leyendo la tabla de 0xA474 (0x45, 0x46, 0x48, 0x49, 0x4b)
	ld a,004h		;a463   ; campo 4 de la entidad
	call campo_de_cuchillo		;a465
	rra			;a468   ; dos rra y &3: se queda con dos bits del campo
	rra			;a469
	and 003h		;a46a
	ld de,0a474h		;a46c   ; DE = la tabla de patrones de 0xA474
	call suma_a_de		;a46f   ; DE += ese indice
	ld a,(de)			;a472   ; A = el numero de patron
	ret			;a473

; ----------------------------------------------------------------------
; DATOS patrones_de_entidad: Los cinco numeros de patron de la entidad grande
;   (0x45, 0x46, 0x48, 0x49, 0x4B), indexados por patron_de_la_entidad
;   (0xA46C) con dos bits del campo 4
;   0xa474..0xa479  (5 bytes)
DATA_patrones_de_entidad:
	defb 045h	; a474
	defb 046h	; a475
	defb 048h	; a476
	defb 049h	; a477
	defb 04bh	; a478

; ======================================================================
; CODIGO 0xa479..0xa624  (427 bytes)
; ======================================================================


mueve_entidad_grande:		; Paso completo de una entidad de la lista de 17 bytes: lee su posicion del campo 6, la avanza con 0xB772 y, segun en que multiplo de 4 y de 8 caiga, la redibuja, comprueba si ha llegado a una celda del tipo 0x5x -y entonces cuenta uno y estampa el bloque- o la deja quieta
	ld a,006h		;a479   ; campo 6 de la entidad
	call campo_de_cuchillo		;a47b
	ld e,(hl)			;a47e   ; DE = lo que hay ahi, un puntero
	inc hl			;a47f
	ld d,(hl)			;a480
	ld a,003h		;a481   ; campo 3 de la entidad
	call campo_de_cuchillo		;a483
	call avanza_posicion_24_bits		;a486   ; le da un paso con 0xB772
	ld a,d			;a489
	and 003h		;a48a   ; D mod 4: solo actua en uno de cada cuatro
	ret nz			;a48c
	ld a,d			;a48d
	and 007h		;a48e   ; D mod 8: si cae en cero, camino distinto
	jr z,entidad_en_celda_alineada		;a490
	ld a,d			;a492
	cp 008h		;a493   ; por debajo de 8 no hace nada
	ret c			;a495
	cp 0fch		;a496   ; y por encima de 0xFC tampoco: son los margenes
	ret nc			;a498
	call patron_de_la_entidad		;a499   ; A = el numero de patron de la entidad
	dec hl			;a49c   ; HL retrocede cuatro bytes hasta la posicion
	dec hl			;a49d
	dec hl			;a49e
	dec hl			;a49f
	call dibuja_si_esta_visible		;a4a0   ; comprueba si toca dibujar y calcula la direccion de VRAM
	inc a			;a4a3   ; el patron siguiente
	inc hl			;a4a4
	call 0004dh		;a4a5   ; BIOS WRTVRM - Writes data in VRAM | y lo escribe en la tabla de nombres
	ld a,001h		;a4a8
	call campo_de_cuchillo		;a4aa   ; campo 1 de la entidad
	push hl			;a4ad
	ld a,(hl)			;a4ae   ; A = ese campo
	inc hl			;a4af
	push af			;a4b0
	call lee_celda_propia		;a4b1   ; lee la celda de sala donde esta
	pop af			;a4b4
	rra			;a4b5   ; bit 0 del campo 1: elige entre esta celda y la de al lado
	jr c,entidad_encuentra_bloque		;a4b6
	inc hl			;a4b8
entidad_encuentra_bloque:		; Comprueba si la celda que ha alcanzado la entidad es del tipo 0x5x: si lo es, cuenta uno en el campo anterior y estampa el bloque en pantalla pasando el byte por 0xA947
	ld a,(hl)			;a4b9   ; nibble alto de la celda
	and 0f0h		;a4ba
	cp 050h		;a4bc   ; el tipo 0x5x es el que interesa
	pop hl			;a4be
	ret nz			;a4bf   ; cualquier otro: no hay nada que hacer
	dec hl			;a4c0
	inc (hl)			;a4c1   ; cuenta uno en el campo anterior
	push hl			;a4c2
	ld a,00ah		;a4c3   ; campo 10 de la entidad
	call campo_de_cuchillo		;a4c5
	ex de,hl			;a4c8
	pop hl			;a4c9
	push de			;a4ca
	call traduce_celda_a_patron		;a4cb   ; la traduccion de 0xA947
	call dibuja_si_esta_visible		;a4ce
	pop de			;a4d1
	ret nz			;a4d2   ; si no toca dibujar, se queda solo con el buffer
	inc hl			;a4d3
	inc de			;a4d4
	ld a,(de)			;a4d5
	call traduce_celda_a_patron		;a4d6   ; traduce el segundo byte
	jp 0004dh		;a4d9   ; BIOS WRTVRM - Writes data in VRAM | y lo escribe en la tabla de nombres
entidad_en_celda_alineada:		; El camino de mueve_entidad_grande cuando la posicion cae justo en multiplo de 8: prepara IX con el campo 1, dibuja el patron y lee la celda contigua para decidir por donde sigue
	ld a,001h		;a4dc
	call campo_de_cuchillo		;a4de   ; campo 1 de la entidad
	push hl			;a4e1
	pop ix		;a4e2   ; IX = ese campo, que las rutinas de abajo indexan
	call patron_de_la_entidad		;a4e4   ; A = el numero de patron
	ld b,a			;a4e7
	xor a			;a4e8
	call campo_de_cuchillo		;a4e9   ; campo 0 de la entidad
	ld a,b			;a4ec
	call dibuja_si_esta_visible		;a4ed   ; dibuja el patron
	ld a,002h		;a4f0
	call campo_de_cuchillo		;a4f2   ; campo 2, la posicion
	call lee_celda_propia		;a4f5   ; lee la celda de sala de ahi
	ld a,(ix+000h)		;a4f8   ; (IX+0), el campo 1
	inc hl			;a4fb
	rr a		;a4fc   ; su bit 0 decide si mira la celda de al lado o la de dos mas alla
	push af			;a4fe
	jr nc,intercambia_celdas_de_entidad		;a4ff
	dec hl			;a501
	dec hl			;a502
intercambia_celdas_de_entidad:		; Segun el bit que saco el rr previo, intercambia los campos 9 y 10 de la entidad (las dos celdas que lleva guardadas) en un orden o en el otro, dejando en D la que sale y metiendo en su sitio la celda leida
	pop af			;a503
	ld a,(hl)			;a504   ; A = la celda leida
	jr nc,intercambia_celdas_al_reves		;a505
	ld d,(ix+00ah)		;a507   ; D = el campo 10, la que sale
	ld c,(ix+009h)		;a50a   ; C = el campo 9
	ld (ix+00ah),c		;a50d   ; el campo 10 pasa a ser el 9
	ld (ix+009h),a		;a510   ; y el 9 recibe la celda nueva
	jr dibuja_celda_que_sale		;a513
intercambia_celdas_al_reves:		; El mismo intercambio de campos 9 y 10 en el orden contrario
	ld d,(ix+009h)		;a515   ; D = el campo 9, la que sale
	ld c,(ix+00ah)		;a518   ; C = el campo 10
	ld (ix+009h),c		;a51b   ; el campo 9 pasa a ser el 10
	ld (ix+00ah),a		;a51e   ; y el 10 recibe la celda nueva
dibuja_celda_que_sale:		; Si la entidad esta en la misma pantalla que el jugador (mismo byte alto de X), traduce con 0xA947 la celda que acaba de salir y la escribe en la tabla de nombres, ajustando la columna segun el bit 0 del campo 1
	ld b,(ix+004h)		;a521   ; B = el campo 4 de la entidad, su byte alto de X
	ld a,(0d93ah)		;a524   ; A = el byte alto de la X del jugador
	cp b			;a527   ; si no coinciden, la entidad esta en otra pantalla: no se dibuja
	jr nz,comprueba_choque_de_entidad		;a528
	ld a,d			;a52a
	call traduce_celda_a_patron		;a52b   ; traduce la celda que sale a numero de patron
	push af			;a52e
	ld a,002h		;a52f
	call campo_de_cuchillo		;a531   ; campo 2 de la entidad
	ld d,(hl)			;a534   ; D = su Y
	inc hl			;a535
	inc hl			;a536
	ld e,(hl)			;a537   ; E = su X
	call L_A6EC		;a538   ; direccion de VRAM de ese pixel
	dec hl			;a53b
	ld a,(ix+000h)		;a53c   ; bit 0 del campo 1: ajusta la columna
	rra			;a53f
	jr nc,L_A544		;a540
	inc hl			;a542
	inc hl			;a543
L_A544:
	pop af			;a544
	call 0004dh		;a545   ; BIOS WRTVRM - Writes data in VRAM | y escribe el patron
comprueba_choque_de_entidad:		; Guarda IX y DE, lanza busca_choque_con_entidad y, si no hubo choque, sigue por el camino normal contando un paso en el campo 0
	push ix		;a548
	push de			;a54a
	call busca_choque_con_entidad		;a54b   ; el recorrido de choques
	pop de			;a54e
	pop ix		;a54f
	jr nc,entidad_mira_celda_contigua		;a551   ; sin choque: sigue por el camino normal
	xor a			;a553
	call campo_de_cuchillo		;a554   ; campo 0 de la entidad
	jr cuenta_y_dibuja_entidad		;a557
entidad_mira_celda_contigua:		; Lee la celda contigua a la entidad (a un lado o al otro segun el bit 0 de IX+0) y la clasifica con celda_es_solida; el tipo 0x40 tambien la frena
	ld a,002h		;a559
	call campo_de_cuchillo		;a55b   ; campo 2, la posicion de la entidad
	push hl			;a55e
	call lee_celda_propia		;a55f   ; lee la celda de sala de ahi
	dec hl			;a562
	ld a,(ix+000h)		;a563   ; (IX+0), el campo 1
	rra			;a566   ; su bit 0 elige la celda de un lado o la del otro
	jr c,L_A56B		;a567
	inc hl			;a569
	inc hl			;a56a
L_A56B:
	ld a,(hl)			;a56b   ; A = la celda; B se la queda
	ld b,a			;a56c
	pop hl			;a56d
	call celda_es_solida		;a56e   ; la clasifica
	jr nz,entidad_en_celda_vacia		;a571   ; no es solida: la entidad se para
	ld a,b			;a573
	cp 040h		;a574   ; el tipo 0x40 tambien la para
	jr z,entidad_en_celda_vacia		;a576
	dec hl			;a578
	dec hl			;a579
cuenta_y_dibuja_entidad:		; Cuenta un paso en el campo que apunta HL y sigue a dibujar la entidad si esta en la pantalla del jugador
	inc (hl)			;a57a   ; un paso mas
	inc hl			;a57b
	ld b,(hl)			;a57c   ; B = el campo siguiente
	inc hl			;a57d
	inc hl			;a57e
	inc hl			;a57f
dibuja_entidad_si_visible:		; Solo dibuja si el byte alto de X de la entidad coincide con el del jugador (misma pantalla): entonces coge el patron del campo que toque segun el bit 0 de B, lo traduce y lo escribe en la tabla de nombres
	inc hl			;a580
	ld a,(0d93ah)		;a581   ; A = el byte alto de la X del jugador
	cp (hl)			;a584   ; si no coincide, la entidad esta en otra pantalla
	ret nz			;a585
	ld a,005h		;a586   ; HL += 5: el campo del patron
	call suma_a_hl		;a588
	rr b		;a58b   ; bit 0 de B: elige entre dos patrones
	jr nc,L_A590		;a58d
	inc hl			;a58f
L_A590:
	ld a,(hl)			;a590   ; A = el patron
	call traduce_celda_a_patron		;a591   ; lo traduce a numero de celda
	call L_A6EC		;a594   ; direccion de VRAM de esa posicion
	jp 0004dh		;a597   ; BIOS WRTVRM - Writes data in VRAM | y lo escribe
entidad_en_celda_vacia:		; La celda contigua no era solida: solo se sigue dibujando si vale 0x00 (hueco) o 0xF8 (el centinela de fin de sala)
	dec hl			;a59a
	ld b,(hl)			;a59b   ; B = el campo anterior
	inc hl			;a59c
	inc hl			;a59d
	inc hl			;a59e
	xor a			;a59f
	cp (hl)			;a5a0   ; la celda vale 0: hueco, sigue
	jr z,dibuja_entidad_si_visible		;a5a1
	ld a,0f8h		;a5a3   ; y 0xF8, el centinela, tambien
	cp (hl)			;a5a5
	jr z,dibuja_entidad_si_visible		;a5a6
	ret			;a5a8   ; cualquier otra cosa: la entidad se queda parada
da_la_vuelta_a_la_entidad:		; Cuenta un paso, invierte los dos bits de direccion del campo 1, alinea la X a multiplo de 8 (con +4 segun el sentido) y pone a cero el campo cinco mas alla
	call cuenta_un_paso_de_entidad		;a5a9   ; un paso en el campo 0
	inc hl			;a5ac
	ld a,(hl)			;a5ad
	xor 003h		;a5ae   ; da la vuelta a los dos bits de direccion
	ld (hl),a			;a5b0
	inc hl			;a5b1
	inc hl			;a5b2
	inc hl			;a5b3
	rra			;a5b4   ; bit 0 del resultado: el sentido nuevo
	ld a,(hl)			;a5b5
	jr c,alinea_x_de_entidad_a_ocho		;a5b6
	add a,004h		;a5b8   ; en un sentido, la X se adelanta cuatro pixeles antes de alinear
alinea_x_de_entidad_a_ocho:		; Alinea a multiplo de 8 la X de la entidad y pone a cero el campo cinco bytes mas alla
	and 0f8h		;a5ba   ; alineada a multiplo de 8
	ld (hl),a			;a5bc
	ld a,005h		;a5bd
	call suma_a_hl		;a5bf   ; HL += 5: el campo del contador
	ld (hl),000h		;a5c2   ; puesto a cero: el movimiento arranca de nuevo
	ret			;a5c4
entidad_cae_por_la_curva:		; Cada cuatro fotogramas avanza el campo 3 de la entidad, le suma a la Y el valor que la curva de 0xA624 asigna al campo 9, y comprueba la celda de debajo: si es solida (o de los tipos 0x41/0x42) sale por 0xA615, que cuenta el aterrizaje
	ld a,(0d803h)		;a5c5   ; A = contador de fotogramas
	and 003h		;a5c8   ; mod 4: la caida avanza uno de cada cuatro fotogramas
	jp nz,remata_paso_de_entidad		;a5ca
	ld a,001h		;a5cd
	call campo_de_cuchillo		;a5cf   ; campo 1 de la entidad
	push hl			;a5d2
	ld a,(hl)			;a5d3   ; A = ese campo
	inc hl			;a5d4
	inc hl			;a5d5
	inc hl			;a5d6
	inc (hl)			;a5d7   ; el campo 3 sube uno
	rra			;a5d8   ; bit 0 del campo 1: el sentido
	jr nc,aplica_la_curva_de_caida		;a5d9
	dec (hl)			;a5db   ; en un sentido, el campo 3 baja dos: queda en -1
	dec (hl)			;a5dc
aplica_la_curva_de_caida:		; Suma a la Y de la entidad el valor de la curva de 0xA624 indexada por su campo 9, y mira la celda cuatro filas mas abajo y ocho pixeles a un lado para saber si ha aterrizado
	pop hl			;a5dd
	call ajusta_campo_de_paso		;a5de   ; la puesta a punto de 0xB47B
	ld a,009h		;a5e1
	call campo_de_cuchillo		;a5e3   ; campo 9 de la entidad: la fase de la caida
	ld a,(hl)			;a5e6
	ld hl,0a624h		;a5e7   ; HL = la curva de 0xA624 (-5,-2,-1,0,0,1,2,5)
	call suma_a_hl		;a5ea
	ld b,(hl)			;a5ed   ; B = el desplazamiento de Y de esta fase
	ld a,002h		;a5ee
	call campo_de_cuchillo		;a5f0   ; campo 2, la posicion
	ld a,(hl)			;a5f3
	add a,b			;a5f4   ; Y += el desplazamiento de la curva
	ld (hl),a			;a5f5
	push hl			;a5f6
	ld bc,00408h		;a5f7   ; BC = 0x0408: cuatro filas abajo, ocho pixeles a un lado
	call lee_celda_de_sala		;a5fa   ; lee esa celda
	ld a,(hl)			;a5fd
	call celda_es_solida		;a5fe   ; la clasifica
	pop hl			;a601
	jr nz,entidad_aterriza		;a602   ; es solida: ha aterrizado
	ld a,b			;a604
	cp 041h		;a605   ; el tipo 0x41 tambien frena
	jr z,entidad_aterriza		;a607
	cp 042h		;a609   ; y el 0x42
	jr z,entidad_aterriza		;a60b
	and 0f0h		;a60d
	cp 010h		;a60f   ; el 0x1x cuenta como suelo
	jr nz,$+93		;a611
	jr $+81		;a613
entidad_aterriza:		; Cuenta uno en el campo 7 de la entidad; al llegar a 8 cuenta ademas un paso en el campo 0, y en cualquier caso remata por 0xA69B
	ld a,007h		;a615
	call suma_a_hl		;a617   ; HL += 7: el contador de aterrizaje
	inc (hl)			;a61a   ; sube uno
	ld a,(hl)			;a61b
	cp 008h		;a61c   ; al llegar a 8, la entidad cambia de paso
	jp z,cuenta_un_paso_de_entidad		;a61e
	jp remata_paso_de_entidad		;a621

; ----------------------------------------------------------------------
; DATOS curva_de_caida: Los ocho desplazamientos de Y de la caida (FB FE FF 00
;   00 01 02 05 = -5,-2,-1,0,0,1,2,5), indexados por el campo 9 de la entidad
;   en aplica_la_curva_de_caida (0xA5E7). Pasan de negativos a positivos
;   cruzando por cero: es el arco de un salto o una caida, no una gravedad
;   constante
;   0xa624..0xa62c  (8 bytes)
DATA_curva_de_caida:
	defb 0fbh	; a624
	defb 0feh	; a625
	defb 0ffh	; a626
	defb 000h	; a627
	defb 000h	; a628
	defb 001h	; a629
	defb 002h	; a62a
	defb 005h	; a62b

; ======================================================================
; CODIGO 0xa62c..0xa769  (317 bytes)
; ======================================================================


entidad_espera_alineada:		; Cada cuatro fotogramas alinea el campo 2 de la entidad a multiplo de 4 y, si los dos bits bajos no eran cero, se va directo al remate de 0xA69B
	ld a,(0d803h)		;a62c   ; A = contador de fotogramas
	and 003h		;a62f   ; mod 4: uno de cada cuatro
	jp nz,remata_paso_de_entidad		;a631
	ld a,002h		;a634
	call campo_de_cuchillo		;a636   ; campo 2 de la entidad
	ld a,(hl)			;a639
	and 0fch		;a63a
	ld (hl),a			;a63c
	ld d,(hl)			;a63d
	ld a,d			;a63e
	and 003h		;a63f
	jp nz,avanza_entidad_cuatro		;a641
entidad_mira_debajo:		; Lee la celda que hay una fila mas abajo (HL += 0x60 = 96, el stride del buffer de sala) y la clasifica: si no es solida, ni 0x41 ni 0x42, y ademas es del tipo 0x1x, la entidad se aparca; si no, pasa a tipo 7
	call lee_celda_propia		;a644   ; lee la celda de la posicion
	ld a,060h		;a647   ; HL += 0x60 = 96: la fila de debajo
	call suma_a_hl		;a649
	ld a,(hl)			;a64c
	call celda_es_solida		;a64d   ; la clasifica
	jp nz,avanza_entidad_cuatro		;a650
	ld a,b			;a653
	cp 041h		;a654   ; el tipo 0x41 la deja seguir
	jp z,avanza_entidad_cuatro		;a656
	cp 042h		;a659   ; y el 0x42
	jp z,avanza_entidad_cuatro		;a65b
	and 0f0h		;a65e
	cp 010h		;a660   ; el tipo 0x1x: aparca la entidad
	jr nz,entidad_pasa_a_tipo_7		;a662
aparca_y_borra_entidad:		; Aparca el sprite de la entidad fuera de pantalla y le pone el campo 0 a cero: queda libre
	call aparca_entidad_grande		;a664   ; aparca el sprite
	xor a			;a667
	call campo_de_cuchillo		;a668   ; campo 0 de la entidad
	ld (hl),000h		;a66b   ; a cero: la entidad queda libre
	ret			;a66d
entidad_pasa_a_tipo_7:		; Deja el campo 0 de la entidad en 7 y pone a cero el campo nueve bytes mas alla
	xor a			;a66e
	call campo_de_cuchillo		;a66f   ; campo 0 de la entidad
	ld (hl),007h		;a672   ; := 7, el tipo nuevo
	ld a,009h		;a674
	call suma_a_hl		;a676   ; HL += 9: el campo lejano
	ld (hl),000h		;a679   ; puesto a cero
	ret			;a67b
avanza_entidad_cuatro:		; Suma cuatro a la posicion de la entidad (cuatro inc seguidos), la alinea a multiplo de 4 y remata por 0xA69B
	ld a,002h		;a67c
	call campo_de_cuchillo		;a67e   ; campo 2 de la entidad
	inc (hl)			;a681
	inc (hl)			;a682
	inc (hl)			;a683
	inc (hl)			;a684
	ld a,(hl)			;a685
	and 0fch		;a686   ; alineada a multiplo de 4
	ld (hl),a			;a688
	jp remata_paso_de_entidad		;a689
celda_es_solida:		; Clasifica el byte de una celda: devuelve Z si su nibble alto es 0x1x, 0x3x, 0x8x o 0x4x -las cuatro clases que frenan a una entidad- y deja el byte entero en B para que el llamador pueda afinar
	ld b,a			;a68c   ; B guarda el byte entero de la celda
	and 0f0h		;a68d   ; solo el nibble alto clasifica
	cp 010h		;a68f   ; 0x1x: suelo o pared
	ret z			;a691
	cp 030h		;a692   ; 0x3x
	ret z			;a694
	cp 080h		;a695   ; 0x8x
	ret z			;a697
	cp 040h		;a698   ; y 0x4x, la ultima; cualquier otra devuelve NZ
	ret			;a69a
remata_paso_de_entidad:		; Si la entidad esta en la pantalla del jugador, copia su posicion al bloque de sprites que le corresponde y le da un color que cambia cada cuatro fotogramas
	ld a,005h		;a69b
	call campo_de_cuchillo		;a69d   ; campo 5 de la entidad
	ld a,(0d93ah)		;a6a0   ; A = el byte alto de la X del jugador
	cp (hl)			;a6a3   ; si no coincide, la entidad esta en otra pantalla y no se dibuja
	jr nz,aparca_entidad_grande		;a6a4
	dec hl			;a6a6   ; HL retrocede tres bytes hasta la posicion
	dec hl			;a6a7
	dec hl			;a6a8
	push hl			;a6a9
	call posicion_de_entidad_grande		;a6aa   ; DE = el hueco de sprite de esta entidad
	ex de,hl			;a6ad
	pop hl			;a6ae
	ld a,(hl)			;a6af   ; Y del sprite
	ld (de),a			;a6b0
	inc hl			;a6b1
	inc hl			;a6b2
	ld a,(hl)			;a6b3   ; X del sprite
	inc de			;a6b4
	ld (de),a			;a6b5
	inc de			;a6b6
	ld a,(0d803h)		;a6b7   ; A = contador de fotogramas
	and 00ch		;a6ba   ; &0x0C mas 0xF0: un color que cambia cada cuatro fotogramas
	add a,0f0h		;a6bc
	ex de,hl			;a6be
	ld (hl),a			;a6bf   ; el numero de patron
	inc hl			;a6c0
	ld (hl),00fh		;a6c1   ; y el color, 0x0F
	ret			;a6c3
vuelta_lista_17:		; La vuelta que apila 0xA3C3: el indice de la lista de 17 bytes (0xDA86) sube y, mientras no llegue a su cuenta (0xDA87), otra vuelta en 0xA3C3
	ld hl,0da86h		;a6c4   ; el indice
	inc (hl)			;a6c7
	ld a,(hl)			;a6c8
	inc hl			;a6c9
	cp (hl)			;a6ca   ; contra la cuenta
	jp nz,L_A3C3		;a6cb
	ret			;a6ce
aparca_entidad_grande:		; Deja en 0xE0 el byte que apunta posicion_de_entidad_grande: aparca el sprite de esa entidad fuera de la pantalla
	call posicion_de_entidad_grande		;a6cf
	ld (hl),0e0h		;a6d2   ; 0xE0 = -32: la Y que deja el sprite fuera de la pantalla
	ret			;a6d4
cuenta_un_paso_de_entidad:		; Suma uno al campo 0 de la entidad activa de la lista de 17 bytes
	xor a			;a6d5   ; campo 0 = el tipo/contador de la entidad
	call campo_de_cuchillo		;a6d6
	inc (hl)			;a6d9   ; y lo incrementa
	ret			;a6da
campo_de_cuchillo:		; Devuelve en HL la direccion del campo A del CUCHILLO activo (base 0xDA88, 17 bytes por cuchillo, indice en 0xDA86) y en A su contenido. El paso 17 sale de la cadena 2i-4i-8i-16i mas i. La lista de 17 bytes son los cuchillos que el explorador ha lanzado: hasta cuatro
	push bc			;a6db   ; BC se conserva: los llamadores lo usan como parametro propio
	ld hl,0da88h		;a6dc   ; HL = 0xDA88, la base de la lista de 17 bytes
	call suma_a_hl		;a6df   ; HL += el numero de campo que trae A
	ld a,(0da86h)		;a6e2   ; A = (0xDA86), el indice de la entidad activa
	ld b,a			;a6e5   ; B guarda el indice: hace falta entero para el ultimo add
	add a,a			;a6e6   ; A = 2i, y sigue en la cadena de 0xAC67 (4i, 8i, 16i, +i = 17i)
	call indexa_paso_17		;a6e7
	pop bc			;a6ea
	ret			;a6eb
L_A6EC:
	push af			;a6ec   ; guarda AF: el llamador trae banderas que hacen falta despues, y el primer rra rota a traves del acarreo
	ld h,d			;a6ed   ; HL = DE, la posicion en pixeles
	ld l,e			;a6ee
	ld a,h			;a6ef   ; A = Y
	rra			;a6f0   ; cuatro rra sobre Y solo: prepara el desplazamiento de 3 bits del par
	rra			;a6f1
	rra			;a6f2
	rra			;a6f3
	rr l		;a6f4   ; los tres rr l entrelazados bajan los bits de Y a L y sacan los tres de menos peso de X
	rra			;a6f6
	rr l		;a6f7
	rra			;a6f9
	rr l		;a6fa
	and 003h		;a6fc   ; de A solo quedan los dos bits altos de Y (la fila / 8, parte alta)
	add a,038h		;a6fe   ; base 0x3800 de la tabla de nombres
	ld h,a			;a700   ; H = la parte alta ya completa
	pop af			;a701   ; recupera las banderas del llamador intactas
	ret			;a702
posicion_de_entidad_grande:		; Calcula con 0xB569 la direccion dentro del bloque de 0xD8EC que corresponde a la entidad grande activa (indice de 0xDA86)
	ld a,(0da86h)		;a703   ; A = el indice de la entidad grande activa
	ld hl,0d8ech		;a706   ; HL = 0xD8EC, la base del bloque paralelo de esa lista
	jp ranura_de_sprite		;a709
busca_choque_con_entidad:		; Recorre la lista de 0xD964 comparando la posicion de la entidad grande activa contra la de cada una: si coinciden en el byte alto de X y las cajas de 0xA769 se solapan, hay choque
	ld c,000h		;a70c   ; C := 0, el indice del recorrido
prueba_un_choque:		; Cuerpo del bucle de busca_choque_con_entidad: prepara la entidad C y descarta los tipos que no chocan
	ld a,c			;a70e   ; A = el indice de esta vuelta
	call prepara_enemigo		;a70f
	ld a,(ix+000h)		;a712   ; campo 0 del registro que apunta IX: el tipo
	cp 004h		;a715   ; los tipos por debajo de 4 si chocan
	jr c,compara_cajas		;a717
	cp 007h		;a719   ; el tipo 7 tambien; los demas no
	jr nz,siguiente_choque		;a71b
compara_cajas:		; Compara la posicion de la entidad grande activa con la del registro de IX: primero el byte alto de la X (tienen que estar en la misma pantalla) y luego las dos cajas con la tabla de 0xA769
	ld a,002h		;a71d   ; campo 2 de la entidad grande: su posicion
	call campo_de_cuchillo		;a71f
	ld d,(hl)			;a722   ; D = la Y
	inc hl			;a723
	inc hl			;a724
	ld e,(hl)			;a725   ; E = la X baja
	inc hl			;a726
	ld a,(hl)			;a727   ; A = la X alta
	cp (ix+006h)		;a728   ; tiene que coincidir con la del otro registro: misma pantalla
	jr nz,siguiente_choque		;a72b
	push bc			;a72d
	ld c,(ix+003h)		;a72e   ; C = la X del registro de IX
	ld b,(ix+005h)		;a731   ; B = su X alta
	ld hl,0a769h		;a734   ; HL = la tabla de 0xA769 (8,0x18,8,0x18): el ancho y el alto de la caja
	call cajas_se_solapan		;a737   ; la comparacion de cajas de 0xA8DC; C = se solapan
	pop bc			;a73a
	jr c,aplica_el_choque		;a73b
siguiente_choque:		; Final del bucle: sube el indice y repite mientras no llegue al numero de 0xD964
	inc c			;a73d   ; el indice sube uno
	ld hl,0d964h		;a73e   ; HL = 0xD964, el numero de registros de esa lista
	ld a,c			;a741
	cp (hl)			;a742
	jp nz,prueba_un_choque		;a743   ; mientras queden, otra vuelta
	and a			;a746   ; recorrida entera sin choque: devuelve NC
	ret			;a747
aplica_el_choque:		; Hay choque: dibuja el aviso de 0x85FA con DE=0x0100, suena el efecto 0x08, deja el registro de IX en tipo 6 con subtipo 4, le alinea la X a multiplo de 8 y le pone 0x22 en el campo 0x11
	ld de,00100h		;a748
	call suma_al_marcador		;a74b   ; el aviso de 0x85FA
	ld a,008h		;a74e
	call reproduce_efecto		;a750   ; efecto de sonido 0x08, el del choque
	ld (ix+000h),006h		;a753   ; campo 0 := 6, el tipo de "chocado"
	ld (ix+001h),004h		;a757   ; campo 1 := 4
	ld a,(ix+003h)		;a75b
	and 0f8h		;a75e   ; la X se alinea a multiplo de 8
	ld (ix+003h),a		;a760
	ld (ix+011h),022h		;a763   ; campo 0x11 := 0x22
	scf			;a767   ; devuelve C: ha habido choque
	ret			;a768

; ----------------------------------------------------------------------
; DATOS caja_de_entidad_grande: Los cuatro bytes de caja (08 18 08 18) que
;   busca_choque_con_entidad (0xA734) pasa a cajas_se_solapan: semiancho y
;   semialto de las dos cajas del choque
;   0xa769..0xa76d  (4 bytes)
DATA_caja_de_entidad_grande:
	defb 008h,018h,008h,018h	; a769

; ======================================================================
; CODIGO 0xa76d..0xa817  (170 bytes)
; ======================================================================


L_A76D:
	ld a,(0da87h)		;a76d   ; (0xD944): con una accion pendiente, este recorrido no se hace
	or a			;a770
	ret z			;a771
recorre_entidades_grandes:		; Recorre la lista de 17 bytes (indice 0xDA86, tope 0xE263) buscando la que tenga el campo 0 a 1 y pase la prueba de 0xA8CB; la primera que lo cumpla se anota en 0xDA85. Solo corre si no hay accion pendiente (0xD944 a cero)
	ld a,(0d944h)		;a772   ; (0xD944): con una accion pendiente, este recorrido no se hace
	and a			;a775
	ret nz			;a776
	ld hl,0da86h		;a777   ; indice de entidad grande := 0
	ld (hl),a			;a77a
	inc hl			;a77b
	cp (hl)			;a77c   ; con el tope tambien a 0 no hay ninguna entidad viva
	ret z			;a77d
prueba_una_entidad_grande:		; Cuerpo del bucle: mira el campo 0 de la entidad activa y, si vale exactamente 1 y 0xA8CB devuelve C, salta a anotarla
	xor a			;a77e   ; campo 0 de la entidad grande
	call campo_de_cuchillo		;a77f
	call posicion_y_pantalla_1		;a782   ; la comprobacion previa de 0xA7C7
	jr nz,L_A790		;a785
	cp 001h		;a787   ; el campo 0 tiene que valer exactamente 1
	jr nz,L_A790		;a789
	call choca_con_el_jugador		;a78b   ; la prueba de verdad; C = esta es
	jr c,anota_entidad_grande		;a78e
L_A790:
	ld hl,0da86h		;a790   ; HL = 0xDA86, el indice
	inc (hl)			;a793   ; sube uno
	ld a,(hl)			;a794
	inc hl			;a795   ; HL = 0xE263, el tope
	cp (hl)			;a796   ; mientras no llegue al tope, otra entidad
	jr nz,prueba_una_entidad_grande		;a797
	ret			;a799
anota_entidad_grande:		; La entidad que ha pasado la prueba se anota en 0xDA85, suena el efecto 0x04 y se sigue con el resto de su tratamiento
	ld a,(0da86h)		;a79a   ; A = el indice de la que ha pasado
	ld (0da85h),a		;a79d   ; (0xDA85) := ese indice: la entidad elegida
	ld a,004h		;a7a0
	call reproduce_efecto		;a7a2   ; efecto de sonido 0x04
	ld a,010h		;a7a5
	call guarda_accion_pendiente		;a7a7
	xor a			;a7aa
	call campo_de_cuchillo		;a7ab
	inc (hl)			;a7ae
	ld d,h			;a7af
	ld e,l			;a7b0
	push hl			;a7b1
	ld bc,0000ah		;a7b2
	add hl,bc			;a7b5
	ld b,(hl)			;a7b6
	pop hl			;a7b7
	inc hl			;a7b8
	inc hl			;a7b9
	call lee_celda_propia		;a7ba
	ld (hl),b			;a7bd
	ld h,d			;a7be
	ld l,e			;a7bf
	ld a,b			;a7c0
	call traduce_celda_a_patron		;a7c1
	jp dibuja_si_esta_visible		;a7c4
posicion_y_pantalla_1:		; Salta un byte y cae en posicion_y_pantalla: lo usan los llamadores cuyo puntero llega uno antes
	inc hl			;a7c7   ; un byte de ajuste
posicion_y_pantalla_2:		; Salta otro byte mas y cae en posicion_y_pantalla
	inc hl			;a7c8   ; otro byte de ajuste
posicion_y_pantalla:		; Carga en D la Y y en E la X del registro que apunta HL, y compara su byte alto de X con el del jugador: devuelve Z solo si estan en la misma pantalla. A se conserva entero a traves de B
	ld d,(hl)			;a7c9   ; D = la Y del registro
	inc hl			;a7ca
	inc hl			;a7cb
	ld e,(hl)			;a7cc   ; E = la X del registro
	inc hl			;a7cd
	ld b,a			;a7ce   ; B guarda A, que el llamador necesita intacto
	ld c,(hl)			;a7cf   ; C = el byte alto de la X del registro
	ld a,(0d93ah)		;a7d0   ; A = el byte alto de la X del jugador
	cp c			;a7d3   ; Z solo si estan en la misma pantalla
	ld a,b			;a7d4   ; y A vuelve como estaba
	ret			;a7d5
dibuja_si_esta_visible:		; Escribe A en la tabla de nombres, en la celda donde cae el registro que apunta HL, pero solo si esta en la misma pantalla que el jugador
	call posicion_y_pantalla_1		;a7d6   ; la posicion y la comprobacion de pantalla
	ret nz			;a7d9   ; en otra pantalla: no se dibuja nada
	call L_A6EC		;a7da   ; direccion de VRAM de esa posicion
	jp 0004dh		;a7dd   ; BIOS WRTVRM - Writes data in VRAM | y escribe el patron
L_A7E0:
	ld a,(0d9f3h)		;a7e0
	or a			;a7e3
	ret z			;a7e4
recoge_objetos:		; Recorre la lista de entidades de 9 bytes buscando la que este en la pantalla del jugador, con el nibble bajo del campo 0 distinto de cero, y cuya caja se solape con la del jugador: al encontrarla suma 0x0500 al marcador, suena el efecto 0x09 y le pone el campo 1 a 2
	xor a			;a7e5   ; indice de entidad := 0
	ld (0d9f4h),a		;a7e6
prueba_un_objeto:		; Cuerpo del bucle de recoge_objetos: descarta las entidades de otra pantalla, las de nibble bajo cero y las que no chocan con el jugador
	xor a			;a7e9   ; campo 0 de la entidad de 9 bytes
	call campo_de_entidad_9		;a7ea
	call posicion_y_pantalla_1		;a7ed   ; la comprobacion de pantalla
	jr nz,L_A80D		;a7f0   ; en otra pantalla: a la siguiente
	and 00fh		;a7f2   ; nibble bajo del campo 0: a cero no cuenta
	jr z,L_A80D		;a7f4
	call choca_con_el_jugador		;a7f6   ; la comparacion de cajas contra el jugador
	jr nc,L_A80D		;a7f9   ; sin choque: a la siguiente
	ld de,00500h		;a7fb   ; suma 0x0500 al marcador
	call suma_al_marcador		;a7fe
	ld a,009h		;a801
	call reproduce_efecto		;a803   ; efecto de sonido 0x09, el de recoger
	ld a,001h		;a806
	call campo_de_entidad_9		;a808   ; campo 1 de la entidad
	ld (hl),002h		;a80b   ; := 2, el estado de "recogida"
L_A80D:
	ld hl,0d9f4h		;a80d   ; HL = 0xD9F4, el indice
	inc (hl)			;a810   ; sube uno
	ld a,(hl)			;a811
	dec hl			;a812   ; HL = 0xE1F3, el tope
	cp (hl)			;a813
	jr nz,prueba_un_objeto		;a814   ; mientras queden, otra vuelta
	ret			;a816

; ----------------------------------------------------------------------
; DATOS tabla_buscador_1_de_2: Cuatro bytes, tabla base de L_5cd9 (llamada
;   desde 0xA8CB)
;   0xa817..0xa81b  (4 bytes)
DATA_tabla_buscador_1_de_2:
	defb 005h,011h,001h,009h	; a817

; ======================================================================
; CODIGO 0xa81b..0xa8c7  (172 bytes)
; ======================================================================


recoge_de_la_otra_lista:		; Lo mismo que recoge_objetos pero sobre la lista de 0xDAF0 (tope en 0xDAEF): al encontrar el choque suena el efecto 0x04, borra la entidad y su celda de sala, anota el indice en 0xDAEE y deja la accion pendiente en 0x20
	ld a,(0d944h)		;a81b   ; (0xD944): con una accion pendiente, este recorrido no se hace
	and a			;a81e
	ret nz			;a81f
	ld hl,0daefh		;a820   ; HL = 0xDAEF, el numero de entidades de esta lista
	ld a,(hl)			;a823
	or a			;a824
	ret z			;a825   ; con cero, no hay nada que recorrer
	xor a			;a826
	ld (0d9f4h),a		;a827   ; indice := 0
	inc hl			;a82a
prueba_una_de_la_otra_lista:		; Cuerpo del bucle: descarta las de otra pantalla, las de campo 0 a cero y las que no chocan
	xor a			;a82b
	call campo_de_la_otra_lista		;a82c   ; campo 0 de esta lista
	call posicion_y_pantalla_2		;a82f   ; la comprobacion de pantalla
	jr nz,siguiente_de_la_otra_lista		;a832   ; en otra pantalla: a la siguiente
	and a			;a834   ; campo 0 a cero: a la siguiente
	jr z,siguiente_de_la_otra_lista		;a835
	call choca_con_el_jugador		;a837   ; la comparacion de cajas contra el jugador
	jr nc,siguiente_de_la_otra_lista		;a83a   ; sin choque: a la siguiente
	ld a,004h		;a83c
	call reproduce_efecto		;a83e   ; efecto de sonido 0x04
	xor a			;a841
	call campo_de_la_otra_lista		;a842   ; campo 0 de la entidad
	ld (hl),000h		;a845   ; := 0: la entidad desaparece
	push hl			;a847
	inc hl			;a848
	call lee_celda_propia		;a849   ; lee su celda de sala
	ld (hl),000h		;a84c
	pop hl			;a84e
	dec hl			;a84f
	xor a			;a850
	call dibuja_si_esta_visible		;a851   ; y borra el dibujo de la pantalla
	ld a,(0d9f4h)		;a854   ; A = el indice de la entidad recogida
	ld (0daeeh),a		;a857   ; anotado en 0xDAEE
	ld a,020h		;a85a   ; accion pendiente := 0x20
	jp guarda_accion_pendiente		;a85c
siguiente_de_la_otra_lista:		; Final del bucle: sube el indice y repite mientras no llegue al tope de 0xDAEF
	ld hl,0d9f4h		;a85f   ; HL = 0xD9F4, el indice
	inc (hl)			;a862   ; sube uno
	ld a,(0daefh)		;a863   ; A = (0xDAEF), el tope de esta lista
	cp (hl)			;a866   ; mientras queden, otra vuelta
	jr nz,prueba_una_de_la_otra_lista		;a867
	ret			;a869
campo_de_la_otra_lista:		; Devuelve el campo A de la entidad activa de la lista de 0xDAF0, con el mismo paso 9 que la lista de 0xD9F5
	ld a,(0d9f4h)		;a86a   ; A = el indice de entidad
	ld hl,0daf0h		;a86d   ; HL = 0xDAF0, la base de esta lista
	ld b,a			;a870   ; B = el indice, para el paso 9
	jp indexa_y_lee		;a871   ; y la multiplicacion por 9
L_A874:
	ld a,(0d964h)		;a874
	or a			;a877
	ret z			;a878
busca_enemigo_que_toca:		; Recorre la lista de registros de 0xD964 buscando un enemigo del tipo 0-3 o 7 que este en la pantalla del jugador, en el mismo estado (o los dos en el estado 3) y cuya caja se solape con la del jugador usando tabla_buscador_2_de_2: si lo encuentra suena el efecto 0x1d y pone 0xD853 a cero, que es lo que mata la partida
	ld c,000h		;a879   ; C := 0, el indice del recorrido
prueba_un_enemigo:		; Cuerpo del bucle: prepara el registro C y descarta los tipos que no matan
	ld a,c			;a87b   ; A = el indice de esta vuelta
	call prepara_enemigo		;a87c
	ld hl,(0d962h)		;a87f   ; HL = (0xD962), el puntero al registro preparado
	ld a,(hl)			;a882
	cp 004h		;a883   ; los tipos por debajo de 4 si matan
	jr c,compara_estados		;a885
	cp 007h		;a887   ; el tipo 7 tambien; los demas no
	jr nz,siguiente_enemigo		;a889
compara_estados:		; El jugador y el enemigo tienen que estar en estados compatibles: si alguno esta en el estado 3, los dos tienen que estarlo
	ld a,(0d934h)		;a88b   ; A = el estado del jugador
	ld b,a			;a88e   ; B se lo queda
	cp 003h		;a88f   ; el jugador en el estado 3: hace falta comparar
	jr z,exige_mismo_estado		;a891
	ld a,(hl)			;a893   ; el enemigo en el estado 3: tambien
	cp 003h		;a894
	jr nz,compara_cajas_con_enemigo		;a896   ; ninguno de los dos: no hace falta comparar estados
exige_mismo_estado:		; Con uno de los dos en el estado 3, solo cuenta el choque si el otro esta en el mismo estado
	ld a,b			;a898
	cp (hl)			;a899   ; los dos estados tienen que coincidir
	jr nz,siguiente_enemigo		;a89a
compara_cajas_con_enemigo:		; Exige que el enemigo este en la pantalla del jugador y compara las dos cajas con tabla_buscador_2_de_2
	ld a,(0d93ah)		;a89c   ; A = el byte alto de la X del jugador
	cp (ix+006h)		;a89f   ; contra el del enemigo: misma pantalla
	jr nz,siguiente_enemigo		;a8a2
	ld d,(ix+003h)		;a8a4   ; D = la Y del enemigo
	ld e,(ix+005h)		;a8a7   ; E = su X
	ld hl,0a8c7h		;a8aa   ; HL = tabla_buscador_2_de_2, la caja de este choque
	call choca_con_el_jugador_con_tabla		;a8ad   ; la comparacion
	jr c,L_A8BD		;a8b0   ; con C: el enemigo ha tocado al jugador
siguiente_enemigo:		; Final del bucle: sube el indice y repite mientras no llegue al numero de 0xD964
	inc c			;a8b2   ; el indice sube uno
	ld hl,0d964h		;a8b3   ; HL = 0xD964, el numero de registros
	ld a,c			;a8b6
	cp (hl)			;a8b7
	jp nz,prueba_un_enemigo		;a8b8   ; mientras queden, otra vuelta
	and a			;a8bb   ; recorrida entera sin tocar: devuelve NC
	ret			;a8bc
L_A8BD:
	ld a,028h		;a8bd
	call reproduce_efecto		;a8bf
	xor a			;a8c2
	ld (0d853h),a		;a8c3   ; (0xD853) := 0: la senal de que el jugador ha muerto
	ret			;a8c6

; ----------------------------------------------------------------------
; DATOS tabla_buscador_2_de_2: Cuatro bytes, tabla base de L_5cd9 (llamada
;   desde 0xA8AA)
;   0xa8c7..0xa8cb  (4 bytes)
DATA_tabla_buscador_2_de_2:
	defb 005h,00ah,008h,010h	; a8c7

; ======================================================================
; CODIGO 0xa8cb..0xa95d  (146 bytes)
; ======================================================================


choca_con_el_jugador:		; Comprueba si la caja del jugador (posicion de 0xD937/0xD939) se solapa con la que trae el llamador, usando tabla_buscador_1_de_2
	ld hl,0a817h		;a8cb   ; HL = tabla_buscador_1_de_2, la caja de este tipo de choque
choca_con_el_jugador_con_tabla:		; Igual que choca_con_el_jugador pero con la tabla de caja que traiga HL: la usa tambien el buscador de 0xA874 con tabla_buscador_2_de_2
	push bc			;a8ce   ; BC se conserva: los llamadores lo llevan como indice de bucle
	ld a,(0d937h)		;a8cf   ; C = la Y del jugador
	ld c,a			;a8d2
	ld a,(0d939h)		;a8d3   ; B = la X del jugador
	ld b,a			;a8d6
	call cajas_se_solapan		;a8d7   ; y la comparacion de cajas
	pop bc			;a8da
	ret			;a8db
cajas_se_solapan:		; Comparacion de cajas: con (B,C) = la posicion de uno, (E,D) = la del otro y HL apuntando a una tabla de cuatro bytes (semiancho1, semiancho2, semialto1, semialto2), devuelve C si las dos cajas se solapan en X Y en Y. La resta con acarreo hace de comparacion sin signo en las dos cuentas
	ld a,b			;a8dc   ; A = X de uno
	sub e			;a8dd   ; menos X del otro: la distancia horizontal
	sub (hl)			;a8de   ; menos el primer semiancho
	inc hl			;a8df
	add a,(hl)			;a8e0   ; mas el segundo: si desborda, se solapan en X
	jr nc,L_A8E9		;a8e1   ; sin solape en X ya no hay choque posible
	ld a,c			;a8e3   ; A = Y de uno
	sub d			;a8e4   ; menos Y del otro
	inc hl			;a8e5
	sub (hl)			;a8e6   ; menos el primer semialto
	inc hl			;a8e7
	add a,(hl)			;a8e8   ; mas el segundo: el acarreo final dice si hay choque
L_A8E9:
	ret			;a8e9
cuenta_atras_de_cuatro:		; Baja de cuatro en cuatro el contador de 0xD804; devuelve Z al llegar a 0xFC, y si no calcula el desplazamiento de pantalla que toca y devuelve C si 0xD947 esta marcado
	ld hl,0d804h		;a8ea   ; HL = 0xD804, el contador
	dec (hl)			;a8ed   ; cuatro veces menos uno: baja de cuatro en cuatro
	dec (hl)			;a8ee
	dec (hl)			;a8ef
	dec (hl)			;a8f0
	ld a,(hl)			;a8f1
	cp 0fch		;a8f2   ; al llegar a 0xFC, se acabo
	ret z			;a8f4
	ld a,(0d936h)		;a8f5   ; A = (0xD936), a que lado mira
	rra			;a8f8
	ld a,(hl)			;a8f9   ; A = el contador
	jr c,comprueba_marca_de_cambio		;a8fa
	sub 020h		;a8fc   ; mirando al otro lado, la cuenta se invierte (0x20 menos el contador)
	neg		;a8fe
comprueba_marca_de_cambio:		; Aplica el desplazamiento y devuelve C solo si 0xD947 esta marcado
	call desplaza_la_vista		;a900   ; aplica el desplazamiento de pantalla
	ld a,(0d947h)		;a903   ; (0xD947): la marca de cambio de pantalla
	and a			;a906
	ret z			;a907   ; sin marca, no hay cambio
	scf			;a908   ; con marca, devuelve C
	ret			;a909
desplaza_la_vista:		; Calcula la esquina del buffer de sala que hay que volcar: parte de 0xCF60, le suma 0x20 columnas si el byte alto de la X mas el modo de 0xD936 da 3, y le anade el desplazamiento fino que trae B
	ld b,a			;a90a   ; B = el desplazamiento fino
	ld hl,0d93ah		;a90b   ; HL = 0xD93A, el byte alto de la X
	ld a,(0d936h)		;a90e   ; A = (0xD936), el modo
	cp 003h		;a911   ; el modo 3 cuenta como 1
	jr nz,L_A917		;a913
	ld a,001h		;a915
L_A917:
	add a,(hl)			;a917   ; mas el byte alto de la X
	cp 003h		;a918   ; si da 3, la vista se corre 0x20 columnas
	ld a,020h		;a91a
	jr z,L_A91F		;a91c
	xor a			;a91e   ; si no, no se corre
L_A91F:
	add a,b			;a91f   ; mas el desplazamiento fino
	ld de,0cf60h		;a920   ; DE = 0xCF60, la esquina de la sala
	call suma_a_de		;a923
vuelca_la_vista:		; Vuelca a la tabla de nombres (desde VRAM 0x3820) la ventana del buffer de sala que empieza en DE, traduciendo cada celda con traduce_celda_a_patron
	ld hl,03820h		;a926   ; HL = VRAM 0x3820, la primera fila util de la pantalla
	call L_8727		;a929
	ld b,016h		;a92c
L_A92E:
	push bc			;a92e
	push de			;a92f
	ld b,020h		;a930
escribe_fila_de_celdas:		; Escribe una fila de B celdas del buffer de sala en el puerto de datos del VDP, traduciendo cada byte con traduce_celda_a_patron
	ld a,(de)			;a932   ; A = el byte del buffer de sala
	call traduce_celda_a_patron		;a933   ; traducido a numero de patron
	exx			;a936
	out (c),a		;a937   ; al puerto de datos del VDP
	exx			;a939
	inc de			;a93a
	djnz escribe_fila_de_celdas		;a93b   ; hasta acabar la fila
	pop de			;a93d
	ld a,060h		;a93e   ; 0x60 = 96: el stride de fila del buffer de sala
	call suma_a_de		;a940
	pop bc			;a943
	djnz L_A92E		;a944   ; y la fila siguiente
	ret			;a946
traduce_celda_a_patron:		; Convierte un byte del buffer de sala en el numero de patron que se escribe en la tabla de nombres: el nibble alto (x2) saca un puntero de tabla_de_atributos y el nibble bajo indexa dentro de la lista a la que apunta
	push hl			;a947   ; C guarda el byte entero de la celda
	ld c,a			;a948
	rra			;a949   ; tres rra y &0x1E: el nibble alto pasa a indice de palabra
	rra			;a94a
	rra			;a94b
	and 01eh		;a94c
	ld hl,0a95dh		;a94e   ; HL = tabla_de_atributos, los 14 punteros
	call palabra_de_tabla		;a951   ; HL = la lista de ese nibble alto
	ld a,c			;a954   ; A = el byte de la celda otra vez
	and 00fh		;a955   ; su nibble bajo
	call suma_a_hl		;a957   ; HL += ese nibble
	ld a,(hl)			;a95a   ; A = el numero de patron
	pop hl			;a95b
	ret			;a95c

; ----------------------------------------------------------------------
; DATOS tabla_de_atributos: Catorce punteros (0xA979-0xA9BD) que coge 0xA94E
;   por palabra_de_tabla.
;   0xa95d..0xa979  (28 bytes)
DATA_tabla_de_atributos:
	defw 0a979h,0a97bh,0a989h,0a98dh,0a990h,0a999h,0a99dh,0a9adh	; a95d
	defw 0a9b7h,0a9b8h,0a9b9h,0a9bbh,0a9bch,0a9bdh	; a96d

; ----------------------------------------------------------------------
; DATOS tabla_de_atributos_grupos: 14 grupos de 1 a 16 bytes (uno por puntero
;   de tabla_de_atributos), numero de patron final indexado por el nibble bajo
;   0xa979..0xa9bf  (70 bytes)
DATA_tabla_de_atributos_grupos:
	defb 000h,000h,000h,000h,040h,040h,041h,073h,074h,083h,082h,040h,042h,043h,044h,044h	; a979  ....@@Ast..@BCDD
	defb 075h,076h,085h,084h,04bh,04bh,04bh,051h,052h,053h,086h,087h,088h,089h,08ah,08bh	; a989  uv..KKKQRS......
	defb 068h,069h,078h,077h,06ch,07bh,06dh,07ch,06eh,07dh,063h,064h,065h,066h,067h,06fh	; a999  hixwl{m|n}cdefgo
	defb 05fh,060h,07eh,070h,071h,080h,07fh,072h,061h,062h,081h,05ch,05dh,05eh,04ch,04eh	; a9a9  _`~pq..rab.\]^LN
	defb 04fh,050h,000h,000h,043h,044h	; a9b9

; ======================================================================
; CODIGO 0xa9bf..0xaa48  (137 bytes)
; ======================================================================


L_A9BF:
	ld a,001h		;a9bf   ; 0xD947 = 1
	ld (0d947h),a		;a9c1
	ld a,(0d93ah)		;a9c4   ; 0xD93A x 4
	add a,a			;a9c7
	add a,a			;a9c8
	add a,a			;a9c9
	add a,a			;a9ca
	add a,a			;a9cb
	ld de,0cf60h		;a9cc
	call suma_a_de		;a9cf
	call vuelca_la_vista		;a9d2
	call L_A3B9		;a9d5
	call L_9754		;a9d8
	ld a,(0d964h)		;a9db
	and a			;a9de
	ret z			;a9df
	xor a			;a9e0
	ld (0d965h),a		;a9e1   ; indice de enemigo := 0
prepara_todos_los_enemigos:		; Bucle que prepara los enemigos de la sala uno a uno hasta agotar el tope de 0xD964
	call prepara_un_enemigo		;a9e4   ; prepara este enemigo
	ld hl,0d965h		;a9e7
	inc (hl)			;a9ea   ; el indice sube uno
	ld a,(hl)			;a9eb
	dec hl			;a9ec
	cp (hl)			;a9ed   ; contra el tope de 0xD964
	jr nz,prepara_todos_los_enemigos		;a9ee
	ret			;a9f0
prepara_un_enemigo:		; Rellena el registro de 22 bytes de un enemigo: tipo 4, posicion sacada de los tres bytes que el descriptor dejo en 0xE14E, y una variante elegida sumando (0xD858) al tercer byte y topandola en 4, que indexa tabla_de_cinco
	call prepara_enemigo_activo		;a9f1   ; prepara el enemigo activo, con IX apuntando a su registro
	push ix		;a9f4
	pop hl			;a9f6
	ld (hl),004h		;a9f7   ; campo 0 := 4, el tipo de enemigo
	inc hl			;a9f9
	inc hl			;a9fa
	inc hl			;a9fb
	ld de,0d94eh		;a9fc
	ld a,(0d965h)		;a9ff
	add a,a			;aa02
	add a,a			;aa03
	call suma_a_de		;aa04
	ex de,hl			;aa07
	ldi		;aa08
	inc de			;aa0a
	ld a,(hl)			;aa0b
	and 0f8h		;aa0c
	ld (de),a			;aa0e
	inc de			;aa0f
	inc hl			;aa10
	ld a,(hl)			;aa11
	and 001h		;aa12   ; y la pantalla, el bit 0
	ld (de),a			;aa14
	inc de			;aa15
	inc hl			;aa16
	ld a,(hl)			;aa17   ; C = el tercer byte, la variante base
	ld c,a			;aa18
	ld a,(0d858h)		;aa19   ; A = (0xD858), que sube con el avance de la partida
	add a,c			;aa1c
	cp 005h		;aa1d   ; sumados, y topados en 4
	jr c,aplica_variante_de_enemigo		;aa1f
	ld a,004h		;aa21
aplica_variante_de_enemigo:		; Coge de tabla_de_cinco el byte de la variante y lo reparte: su nibble alto al campo 0, la variante al campo 13, y los dos que devuelve 0x8685 al campo 16
	ld c,a			;aa23   ; C = la variante, ya topada
	ex de,hl			;aa24
	ld de,0aa48h		;aa25   ; DE = tabla_de_cinco
	call suma_a_de		;aa28
	ld a,(de)			;aa2b   ; A = el byte de esta variante; B lo guarda entero
	ld b,a			;aa2c
	and 0f0h		;aa2d   ; solo el nibble alto va al campo 0
	ld (hl),a			;aa2f
	ld a,00ah		;aa30
	call suma_a_hl		;aa32   ; HL += 10
	ld (hl),010h		;aa35   ; ese campo := 0x10
	inc hl			;aa37
	inc hl			;aa38
	inc hl			;aa39
	ld (hl),c			;aa3a   ; y el campo 13 := la variante
	inc de			;aa3b
	call ranura_de_sprite_del_enemigo		;aa3c   ; la preparacion de 0xB563
	inc hl			;aa3f
	inc hl			;aa40
	inc hl			;aa41
	ld a,b			;aa42
	call parte_en_dos_nibbles		;aa43   ; el byte de la variante, traducido en la pareja (B,C)
	ld (hl),c			;aa46   ; y C al ultimo campo
	ret			;aa47

; ----------------------------------------------------------------------
; DATOS tabla_de_cinco: Cinco bytes, uno por cada valor de C (0 a 4, fijado
;   por el clamp de 0x6D11 del cartucho)
;   0xaa48..0xaa4d  (5 bytes)
DATA_tabla_de_cinco:
	defb 05fh,059h,0a4h,0a8h,0bah	; aa48

; ======================================================================
; CODIGO 0xaa4d..0xaa79  (44 bytes)
; ======================================================================


palabra_de_tabla:		; HL = palabra de 16 bits en (tabla base=HL) + A; el mismo ayudante generico que usan tabla_de_atributos y tabla_de_tareas
	call suma_a_hl		;aa4d
	ld a,(hl)			;aa50   ; lee la palabra completa: byte bajo primero (A=(HL)), luego byte alto (H=(HL+1))
	inc hl			;aa51
	ld h,(hl)			;aa52
	ld l,a			;aa53
	ret			;aa54
columna_decorativa:		; Dibuja 5 veces el mismo guion de 9 bytes en VRAM, 8 pixeles mas abajo cada vez: una columna de 40 px, una por grupo de 4 niveles
	ld a,(0d854h)		;aa55
	dec a			;aa58
	rra			;aa59
	rra			;aa5a
	and 003h		;aa5b   ; (0xD854-1) rra x2, and 3: grupo de 4 niveles (0-3), no el nivel en si
	ld hl,0aa79h		;aa5d
	call indexa_paso_9		;aa60   ; HL = 0xAA79 + 9*grupo: direccion DIRECTA del guion (no un puntero, ver L_65A5)
	ex de,hl			;aa63
	ld hl,00200h		;aa64
	ld b,005h		;aa67
repite_guion_cinco_veces:		; Dibuja el mismo guion cinco veces seguidas, avanzando el destino en VRAM 8 bytes cada vez: la columna decorativa de 40 pixeles
	push bc			;aa69
	push de			;aa6a
	push hl			;aa6b
	call dibuja_guion_x3_tercios		;aa6c   ; dibuja el guion 5 veces, avanzando el destino en VRAM 8 bytes cada vez (bucle en 0x6DB4-6dc1)
	pop hl			;aa6f
	ld de,00008h		;aa70   ; 8 bytes: la columna siguiente
	add hl,de			;aa73
	pop de			;aa74
	pop bc			;aa75
	djnz repite_guion_cinco_veces		;aa76
	ret			;aa78

; ----------------------------------------------------------------------
; DATOS guion_6dc4: Guion de 9 bytes para 0x44F1 del cartucho (entrada
;   directa), grupo de nivel 0 de 0x6DA0 del cartucho/0x65A5 del cartucho,
;   dibujado 5 veces (columna de 40 px)
;   0xaa79..0xaa82  (9 bytes)
DATA_guion_6dc4:
	defb 002h,0a0h,002h,060h,002h,0a0h,002h,060h,000h	; aa79  ...`...`.

; ----------------------------------------------------------------------
; DATOS guion_6dcd: Guion de 9 bytes para 0x44F1 del cartucho, grupo de nivel
;   1 de 0x6DA0 del cartucho/0x65A5 del cartucho
;   0xaa82..0xaa8b  (9 bytes)
DATA_guion_6dcd:
	defb 002h,040h,002h,070h,002h,040h,002h,070h,000h	; aa82  .@.p.@.p.

; ----------------------------------------------------------------------
; DATOS guion_6dd6: Guion de 9 bytes para 0x44F1 del cartucho, grupo de nivel
;   2 de 0x6DA0 del cartucho/0x65A5 del cartucho
;   0xaa8b..0xaa94  (9 bytes)
DATA_guion_6dd6:
	defb 002h,060h,002h,0a0h,002h,060h,002h,0a0h,000h	; aa8b  .`...`...

; ----------------------------------------------------------------------
; DATOS guion_6ddf: Guion de 9 bytes para 0x44F1 del cartucho, grupo de nivel
;   3 de 0x6DA0 del cartucho/0x65A5 del cartucho
;   0xaa94..0xaa9d  (9 bytes)
DATA_guion_6ddf:
	defb 002h,0c0h,002h,0b0h,002h,0c0h,002h,030h,000h	; aa94  .......0.

; ----------------------------------------------------------------------
; DATOS codigo_aa9d_suelto: Codigo que el trazado no alcanza (ningun call/jp
;   ni palabra del fichero apunta a 0xAA9D): empieza con ld hl,0xDC78 / ld
;   a,(hl) / inc a / ret z.
;   0xaa9d..0xab37  (154 bytes)
DATA_codigo_aa9d_suelto:
	defb 021h,078h,0dch,07eh,03ch,0c8h,023h,07eh,0feh,003h,0cah,010h,0abh,0feh,002h,0c0h	; aa9d  !x.~<.#~........
	defb 023h,07eh,0a7h,028h,03dh,035h,07eh,0feh,040h,0cch,0fah,0aah,03ah,07eh,0dch,021h	; aaad  #~.(=5~.@...:~.!
	defb 03ah,0d9h,0beh,020h,032h,021h,07ah,0dch,07eh,01fh,01fh,01fh,01fh,02fh,0e6h,004h	; aabd  :.. 2!z.~..../..
	defb 0c6h,0e8h,047h,011h,0e8h,0d8h,023h,07eh,0d6h,004h,012h,023h,023h,013h,03ah,003h	; aacd  ..G...#~...##.:.
	defb 0d8h,0cbh,057h,07eh,028h,001h,03dh,0d6h,004h,012h,013h,0ebh,070h,023h,03eh,00fh	; aadd  ..W~(.=.....p#>.
	defb 077h,0c9h,021h,079h,0dch,036h,003h,021h,0e8h,0d8h,036h,0e0h,0c9h,03eh,090h,0f5h	; aaed  w.!y.6.!..6..>..
	defb 0cdh,047h,0a9h,02bh,0cdh,0d6h,0a7h,021h,07bh,0dch,0cdh,090h,09ch,0f1h,0feh,090h	; aafd  .G.+...!{.......
	defb 0c0h,077h,0c9h,0cdh,0c7h,0a7h,0c0h,07ah,0d6h,008h,057h,021h,017h,0a8h,0cdh,0ceh	; ab0d  .w.....z..W!....
	defb 0a8h,0d0h,021h,079h,0dch,034h,023h,023h,0e5h,0cdh,090h,09ch,036h,000h,0e1h,02bh	; ab1d  ..!y.4##....6..+
	defb 02bh,0afh,0cdh,0d6h,0a7h,03eh,009h,0cdh,0b5h,08eh	; ab2d  +....>....

; ======================================================================
; CODIGO 0xab37..0xab3f  (8 bytes)
; ======================================================================


L_AB37:
	ld hl,03ae9h		;ab37
	ld a,04eh		;ab3a
	jp 0004dh		;ab3c   ; BIOS WRTVRM - Writes data in VRAM

; ----------------------------------------------------------------------
; DATOS codigo_ab3f_suelto: Codigo que el trazado no alcanza (nada apunta a
;   0xAB3F): compara las posiciones de 0xD949 y 0xDC7B, de 8 en 8 pixeles.
;   0xab3f..0xab79  (58 bytes)
DATA_codigo_ab3f_suelto:
	defb 021h,049h,0d9h,07eh,0e6h,0f8h,047h,023h,023h,07eh,0e6h,0f8h,04fh,023h,056h,021h	; ab3f  !I.~..G##~..O#V!
	defb 07bh,0dch,078h,0d6h,008h,0beh,020h,00bh,023h,023h,079h,0beh,020h,005h,023h,07ah	; ab4f  {.x... .##y. .#z
	defb 0beh,028h,00bh,03eh,015h,032h,048h,0d9h,03eh,005h,032h,034h,0d9h,0c9h,011h,079h	; ab5f  .(.>.2H.>.24...y
	defb 0dch,01ah,0a7h,020h,0eeh,03eh,001h,012h,018h,0e9h	; ab6f  ... .>....

; ======================================================================
; CODIGO 0xab79..0xabeb  (114 bytes)
; ======================================================================


L_AB79:
	call L_AB86		;ab79
	ld a,(hl)			;ab7c
	or c			;ab7d
	ld (hl),a			;ab7e
	ret			;ab7f
L_AB80:
	call L_AB86		;ab80
	ld a,(hl)			;ab83
	and c			;ab84
	ret			;ab85
L_AB86:
	ld a,(0d854h)		;ab86
L_AB89:
	ld l,a			;ab89   ; HL = A (para 0xABA2)
	ld h,000h		;ab8a
	call L_ABA2		;ab8c   ; divide (0xABA2): byte en D, bit en E
	ld de,0d862h		;ab8f   ; en la tabla de bits de 0xD862
	ex de,hl			;ab92
	ld a,d			;ab93
	call suma_a_hl		;ab94
	ld a,e			;ab97
	and a			;ab98
	ld c,001h		;ab99   ; C = la mascara del bit: 1...
	ret z			;ab9b
	ld b,a			;ab9c
L_AB9D:
	rl c		;ab9d   ; ...desplazada E veces
	djnz L_AB9D		;ab9f
	ret			;aba1
L_ABA2:
	ld b,008h		;aba2
	xor a			;aba4
L_ABA5:
	adc hl,hl		;aba5
	ld a,h			;aba7
	jr c,L_ABAE		;aba8
	cp 008h		;abaa
	jr c,L_ABB2		;abac
L_ABAE:
	sub 008h		;abae
	ld h,a			;abb0
	xor a			;abb1
L_ABB2:
	ccf			;abb2   ; el bit
	djnz L_ABA5		;abb3
	rl l		;abb5
	ld a,h			;abb7
	ld h,l			;abb8
	ld l,a			;abb9
	ret			;abba
L_ABBB:
	ld a,(0d855h)		;abbb   ; la fase...
	dec a			;abbe   ; ...menos uno
	call L_AB89		;abbf
	ld b,e			;abc2
	ld c,001h		;abc3
	ld a,b			;abc5
	or a			;abc6
	jr z,L_ABCE		;abc7
L_ABC9:
	scf			;abc9
	rl c		;abca
	djnz L_ABC9		;abcc
L_ABCE:
	ld (hl),c			;abce
	ld hl,0d862h		;abcf
	ld b,d			;abd2
L_ABD3:
	ld (hl),0ffh		;abd3
	inc hl			;abd5
	djnz L_ABD3		;abd6
	ret			;abd8
L_ABD9:
	ld a,(0d9f3h)		;abd9
	or a			;abdc
	ret z			;abdd
recorre_entidades:		; Recorre la lista de entidades desde el indice 0 y despacha cada una por su campo 1 usando tabla_652a (cuatro entradas, de las que solo la 2 hace algo)
	xor a			;abde   ; indice de entidad := 0, se empieza por la primera
	ld (0d9f4h),a		;abdf
despacha_una_entidad:		; Cuerpo del bucle: lee el campo 1 de la entidad activa y salta por tabla_652a
	xor a			;abe2   ; campo 0 de la entidad de 9 bytes
	call campo_de_entidad_9		;abe3
	inc hl			;abe6   ; HL avanza al campo 1
	ld a,(hl)			;abe7   ; A = el campo 1, que dice que hacer con esta entidad
	call L_8187		;abe8   ; salta por tabla_652a (4 entradas)

; ----------------------------------------------------------------------
; DATOS tabla_de_saltos_abeb: Tabla de saltos de la despachadora 0x8187 tras
;   el call de 0xABE8: 4 punteros a rutinas (0xABF3, 0xABF3, 0xABF6, 0xABF3);
;   es la 0x652A del cartucho, con las direcciones de este disco.
;   0xabeb..0xabf3  (8 bytes)
DATA_tabla_de_saltos_abeb:
	defb 0f3h,0abh,0f3h,0abh,0f6h,0abh,0f3h,0abh	; abeb  ........

; ======================================================================
; CODIGO 0xabf3..0xac34  (65 bytes)
; ======================================================================


entidad_sin_trabajo:		; Las tres entradas de tabla_652a que no hacen nada: van directas al final del bucle
	jp L_AC52		;abf3   ; nada que hacer con esta entidad, al siguiente indice
entidad_dibuja_bloque:		; La unica entrada util de tabla_652a: limpia el nibble bajo del campo 0, cuenta uno en el campo 1, calcula la direccion de VRAM de la entidad (8 pixeles mas arriba), borra ahi una celda y dibuja un bloque de 3x1 con el guion de 0xAC36; luego cuenta uno en 0xD9F2 y remata por 0xAD00
	xor a			;abf6   ; campo 0 de la entidad
	call campo_de_entidad_9		;abf7
	ld a,(hl)			;abfa
	and 0f0h		;abfb   ; se queda solo con el nibble alto
	ld (hl),a			;abfd
	inc hl			;abfe
	inc (hl)			;abff   ; campo 1++: cuenta un fotograma de esta animacion
	inc hl			;ac00
	ld a,(hl)			;ac01   ; campo 2 = la Y de la entidad
	sub 008h		;ac02   ; ocho pixeles mas arriba: una celda
	ld d,a			;ac04
	inc hl			;ac05
	inc hl			;ac06
	ld e,(hl)			;ac07   ; campo 4 = la X
	call L_A6EC		;ac08   ; direccion de VRAM de ese pixel
	xor a			;ac0b
	call 0004dh		;ac0c   ; BIOS WRTVRM - Writes data in VRAM | escribe un 0 ahi: borra la celda
	ld bc,0001fh		;ac0f   ; HL += 0x1F: la celda de abajo a la izquierda
	add hl,bc			;ac12
	ld de,0ac36h		;ac13   ; DE = el guion de 0xAC36
	ld bc,00103h		;ac16   ; BC = 1 fila de 3 celdas
	call dibuja_rectangulo_vram		;ac19   ; lo dibuja
	ld a,002h		;ac1c
	call campo_de_entidad_9		;ac1e   ; campo 2 de la entidad: su posicion
	call lee_celda_propia		;ac21   ; lee la celda de sala donde esta
	ld de,0ac36h		;ac24
	call estampa_bloque_en_sala		;ac27   ; y estampa ahi el mismo bloque en el buffer de sala
	ld hl,0d9f2h		;ac2a   ; (0xD9F2)++: la cuenta de bloques colocados
	inc (hl)			;ac2d
	call limpia_entidades_grandes		;ac2e
	jp L_AC52		;ac31

; ----------------------------------------------------------------------
; DATOS plantilla_de_entidad: Los once bytes de plantilla que
;   crea_entidad_desde_el_jugador (0xA428) copia al campo 6 de una entidad
;   recien creada
;   0xac34..0xac3f  (11 bytes)
DATA_plantilla_de_entidad:
	defb 000h,002h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ac34  ...........

; ----------------------------------------------------------------------
; DATOS tabla_patrones_de_empuje: Los diecinueve numeros de patron del empuje,
;   indexados por el contador de 0xD948 en empuje_estampa_patron (0xAFED). Los
;   primeros bytes son ademas el guion de 3 celdas que entidad_dibuja_bloque
;   dibuja desde 0xAC36, y los siete de 0xAC36 son la segunda de las dos
;   tablas de rotulo que alterna_rotulo_de_pausa elige
;   0xac3f..0xac52  (19 bytes)
DATA_tabla_patrones_de_empuje:
	defb 000h	; ac3f
	defb 000h	; ac40
	defb 000h	; ac41
	defb 000h	; ac42
	defb 000h	; ac43
	defb 000h	; ac44
	defb 044h	; ac45
	defb 000h	; ac46
	defb 000h	; ac47
	defb 043h	; ac48
	defb 000h	; ac49
	defb 000h	; ac4a
	defb 000h	; ac4b
	defb 000h	; ac4c
	defb 000h	; ac4d
	defb 044h	; ac4e
	defb 000h	; ac4f
	defb 000h	; ac50
	defb 043h	; ac51

; ======================================================================
; CODIGO 0xac52..0xacb1  (95 bytes)
; ======================================================================


L_AC52:
	ld hl,0d9f4h		;ac52   ; HL = 0xD9F4, el indice de entidad
	inc (hl)			;ac55   ; el indice sube uno
	ld a,(hl)			;ac56
	dec hl			;ac57   ; HL = 0xE1F3, el numero de entidades vivas
	cp (hl)			;ac58   ; al llegar al tope, se acabo el recorrido
	ret z			;ac59
	jp despacha_una_entidad		;ac5a   ; si no, otra entidad
campo_de_entidad_9:		; Devuelve en HL la direccion del campo A de la entidad activa de la lista de 9 bytes (base 0xD9F5, indice en 0xD9F4), y en A su contenido
	ld hl,0d9f5h		;ac5d   ; HL = 0xD9F5, la base de la lista de 9 bytes
	call suma_a_hl		;ac60   ; HL += el numero de campo
	ld a,(0d9f4h)		;ac63   ; A = (0xD9F4), el indice de la entidad activa
indexa_paso_9:		; Multiplica A por 9 (2i, 4i, 8i, mas i) y lo suma a HL, devolviendo en A el byte de esa direccion. Es la cola compartida de campo_de_entidad_9
	ld b,a			;ac66   ; B guarda el indice entero para el ultimo add
indexa_paso_17:		; Entrada a media cadena: con A=2i ya hecho, sigue hasta 16i y suma B, dando el paso 17 de la lista grande
	add a,a			;ac67   ; A = 4i
indexa_y_lee:		; Ultimos tres pasos comunes a las dos cadenas: dobla dos veces mas, suma el indice suelto que guarda B, suma el resultado a HL y devuelve el byte
	add a,a			;ac68   ; A = 8i
	add a,a			;ac69   ; A = 16i (o 8i si se entro por indexa_paso_9)
	add a,b			;ac6a   ; mas el indice suelto: 17i, o 9i
	call suma_a_hl		;ac6b   ; HL += el desplazamiento de la entidad
	ld a,(hl)			;ac6e   ; A = el byte de ese campo
	ret			;ac6f
dibuja_rectangulo_vram:		; Copia B filas de C bytes desde DE a la tabla de nombres, avanzando 32 bytes (una fila de pantalla) entre fila y fila: dibuja un rectangulo de celdas
	push bc			;ac70   ; guarda el contador de filas, que la copia pisaria
	ld b,000h		;ac71   ; B=0 para que copia_guion_a_vram cuente solo con C
	call copia_guion_a_vram		;ac73   ; copia una fila
	ld a,020h		;ac76   ; HL += 32: la fila siguiente de la pantalla
	call suma_a_hl		;ac78
	pop bc			;ac7b
	djnz dibuja_rectangulo_vram		;ac7c   ; repite hasta acabar las filas
	ret			;ac7e
estampa_bloque_en_sala:		; Estampa en el buffer de sala el mismo bloque de 1+3 celdas que dibuja_rectangulo_vram pinta en pantalla: una celda en la fila de arriba y tres en la de abajo, con el salto de 0x5E+2 = 96 bytes entre filas que es el stride de fila del buffer
	ld bc,0ffa0h		;ac7f
	add hl,bc			;ac82
	ex de,hl			;ac83
	ldi		;ac84   ; la celda de arriba
	ld bc,0005eh		;ac86   ; 0x5E mas los dos que avanzo el ldi: 96, el stride de fila del buffer de sala
	ex de,hl			;ac89
	add hl,bc			;ac8a
	ex de,hl			;ac8b
	ld c,003h		;ac8c   ; las tres celdas de la fila de abajo
	ldir		;ac8e
	ex de,hl			;ac90
	ret			;ac91
despacha_estado_de_la_sala:		; Arranca el recorrido de entidades desde cero y despacha por el nibble alto del campo 4 de la primera entidad, con tabla_65f0 (9 entradas). Deja apilado 0xAE19 como retorno, que es lo que cierra el recorrido
	xor a			;ac92   ; indice de entidad := 0
	ld (0d9f4h),a		;ac93
	ld (0d9c2h),a		;ac96   ; (0xD9C2) := 0: SUPOSICION, marcador que este despacho limpia
L_AC99:
	ld hl,0ae19h		;ac99   ; apila 0xAE19: el cierre del recorrido, que se ejecuta al volver
	push hl			;ac9c
	xor a			;ac9d
	call campo_de_entidad_7		;ac9e   ; campo 0 de la entidad de 7 bytes
	inc a			;aca1   ; con 0xFF (entidad libre) no hay nada que despachar
	ret z			;aca2
	inc hl			;aca3   ; HL avanza al campo 4
	inc hl			;aca4
	inc hl			;aca5
	inc hl			;aca6
	ld a,(hl)			;aca7
	rra			;aca8   ; el nibble alto de ese campo es el indice del despacho
	rra			;aca9
	rra			;acaa
	rra			;acab
	and 00fh		;acac
	call L_8187		;acae   ; salta por tabla_65f0 (9 entradas)

; ----------------------------------------------------------------------
; DATOS tabla_de_saltos_acb1: Tabla de saltos de la despachadora 0x8187 tras
;   el call de 0xACAE: 9 punteros a rutinas (0xACC3, 0xACE4, 0xAD1C, 0xAD46,
;   0xAD92, 0xAD46, 0xACE3, 0xADF7, 0xACEF); es la 0x65F0 del cartucho, con
;   las direcciones de este disco.
;   0xacb1..0xacc3  (18 bytes)
DATA_tabla_de_saltos_acb1:
	defb 0c3h,0ach,0e4h,0ach,01ch,0adh,046h,0adh,092h,0adh,046h,0adh,0e3h,0ach,0f7h,0adh	; acb1  ......F...F.....
	defb 0efh,0ach	; acc1

; ======================================================================
; CODIGO 0xacc3..0xad1a  (87 bytes)
; ======================================================================


L_ACC3:
	ld a,(0d9f3h)		;acc3
	or a			;acc6
	ret z			;acc7
	ld hl,0d9f2h		;acc8   ; HL = 0xD9F2, los bloques ya colocados
	ld a,(hl)			;accb   ; A = ese contador
	inc hl			;accc
	cp (hl)			;accd   ; contra la meta de 0xE1F3
	ret nz			;acce   ; sin alcanzarla, no pasa nada
	ld a,001h		;accf
	ld (0d933h),a		;acd1   ; (0xD933) := 1: la sala queda resuelta
	ld a,09fh		;acd4
	call reproduce_efecto		;acd6   ; efecto de sonido 0x94, el de resolver la sala
	call estampa_todos_los_bloques		;acd9   ; revisa la lista de bloques
	ld a,004h		;acdc
	call campo_de_entidad_7		;acde   ; campo 4 de la entidad
	ld (hl),010h		;ace1   ; := 0x10
entrada_vacia_de_la_sala:		; Entrada de tabla_65f0 que no hace nada
	ret			;ace3   ; nada que hacer
sala_arranca_animacion:		; Entrada 1 de tabla_65f0: prepara la animacion con A=2 si la tarea activa es la 4, o con A=0 si no, deja el campo 4 en 0x20 y dibuja el bloque
	ld a,(0d800h)		;ace4   ; A = la tarea activa
	cp 004h		;ace7   ; en la tarea 4 se usa A=2
	push af			;ace9
	ld a,002h		;acea
	jr z,L_ACF1		;acec
	pop af			;acee
sala_arranca_con_cero:		; Entrada 8 de tabla_65f0: la misma que sala_arranca_animacion pero forzando A=0
	push af			;acef   ; en las demas, A=0; y guarda las banderas
	xor a			;acf0   ; A := 0
L_ACF1:
	call dibujo_del_paso		;acf1   ; la preparacion de 0xAE79
	ld a,004h		;acf4
	call campo_de_entidad_7		;acf6   ; campo 4 de la entidad
	ld (hl),020h		;acf9   ; := 0x20
	call dibuja_bloque_de_sala		;acfb   ; y dibuja el bloque en la sala
	pop af			;acfe
	ret z			;acff
limpia_entidades_grandes:		; Recorre la lista de 17 bytes y, a las que tengan el campo 0 a 1, se lo pone a 0: las libera
	ld hl,0da86h		;ad00   ; HL = 0xDA86, el indice
	ld (hl),000h		;ad03   ; puesto a cero: se empieza por la primera
	inc hl			;ad05
	ld b,(hl)			;ad06
	ld a,b			;ad07
	and a			;ad08
	ret z			;ad09
libera_una_entidad:		; Cuerpo del bucle: si el campo 0 vale exactamente 1, lo deja a 0
	xor a			;ad0a
	call campo_de_cuchillo		;ad0b   ; campo 0 de la entidad
	ld a,(hl)			;ad0e   ; A = ese campo
	dec a			;ad0f   ; vale 1?
	jr nz,siguiente_a_liberar		;ad10
	ld (hl),a			;ad12   ; entonces a 0: la entidad queda libre
siguiente_a_liberar:		; Final del bucle: sube el indice y repite hasta agotar el tope
	ld hl,0da86h		;ad13   ; HL = 0xDA86, el indice
	inc (hl)			;ad16   ; sube uno
	djnz libera_una_entidad		;ad17
	ret			;ad19

; ----------------------------------------------------------------------
; DATOS ceros_ad1a: Dos ceros entre dos rutinas.
;   0xad1a..0xad1c  (2 bytes)
DATA_ceros_ad1a:
	defb 000h,000h	; ad1a

; ======================================================================
; CODIGO 0xad1c..0xae82  (358 bytes)
; ======================================================================


sala_bloque_toca_al_jugador:		; Entrada 2 de tabla_65f0: solo con el jugador en el estado 1, compara la caja del bloque -desplazada 8 pixeles arriba y 16 a un lado- con la del jugador usando la tabla de 0xAE82; si tocan, marca 0xD933, deja el contador de fotogramas en 0x14 y el campo 1 en 0x30
	ld a,(0d934h)		;ad1c   ; A = el estado del jugador
	cp 001h		;ad1f   ; solo el estado 1 dispara esto
	ret nz			;ad21
	call posicion_de_la_entidad_7		;ad22   ; posicion del bloque y comprobacion de pantalla
	ret nz			;ad25   ; en otra pantalla: nada
	ld a,d			;ad26
	sub 008h		;ad27   ; Y -= 8: una celda mas arriba
	ld d,a			;ad29
	ld a,e			;ad2a
	sub 010h		;ad2b   ; X -= 0x10: dos celdas a un lado
	ld e,a			;ad2d
	push hl			;ad2e
	ld hl,0ae82h		;ad2f   ; HL = la caja de 0xAE82
	call choca_con_el_jugador_con_tabla		;ad32   ; la comparacion contra el jugador
	pop hl			;ad35
	ret nc			;ad36   ; sin tocarse: nada
	ld a,001h		;ad37
	ld (0d933h),a		;ad39   ; (0xD933) := 1
	ld a,014h		;ad3c
	ld (0d803h),a		;ad3e   ; (0xD803) := 0x14: el contador de fotogramas se reinicia
	inc hl			;ad41
	ld (hl),030h		;ad42   ; campo 1 := 0x30
	jr avanza_animacion_de_sala		;ad44
sala_cada_32_fotogramas:		; Entrada 3 y 5 de tabla_65f0: solo actua uno de cada 32 fotogramas
	ld a,(0d803h)		;ad46   ; A = contador de fotogramas
	and 01fh		;ad49   ; mod 32: uno de cada 32
	ret nz			;ad4b
avanza_animacion_de_sala:		; Libera las entidades grandes, avanza el campo 4 de la entidad y, cuando su nibble bajo llega a 4, salta al paso siguiente (0x70 en la tarea 4, o +0x10 en las demas) contando uno en 0xD9C2
	call limpia_entidades_grandes		;ad4c   ; libera las entidades grandes
	ld a,004h		;ad4f
	call campo_de_entidad_7		;ad51   ; campo 4 de la entidad
	inc (hl)			;ad54   ; avanza uno
	ld a,(hl)			;ad55
	and 00fh		;ad56   ; nibble bajo del campo 4
	cp 004h		;ad58   ; al llegar a 4, toca cambiar de paso
	jr nz,dibuja_paso_de_la_sala		;ad5a
	ld a,(0d800h)		;ad5c   ; A = la tarea activa
	cp 004h		;ad5f   ; en la tarea 4: campo 4 := 0x70
	jr nz,L_AD67		;ad61
	ld (hl),070h		;ad63
	jr L_AD6B		;ad65
L_AD67:
	ld a,(hl)			;ad67
	add a,010h		;ad68   ; en las demas: el nibble alto sube uno
	ld (hl),a			;ad6a
L_AD6B:
	ld hl,0d9c2h		;ad6b   ; (0xD9C2)++: cuenta un paso mas de la animacion
	inc (hl)			;ad6e
	ret			;ad6f
dibuja_paso_de_la_sala:		; Traduce el campo 4 en un indice de dibujo -invirtiendo el nibble bajo si el nibble alto es 0x5- y, cuando ese indice vale 1, suena ademas el efecto 0x8d
	ld a,(hl)			;ad70
	and 0f0h		;ad71   ; nibble alto del campo 4
	cp 050h		;ad73   ; el tipo 0x5x se cuenta al reves
	ld a,(hl)			;ad75
	jr nz,L_AD7E		;ad76
	and 00fh		;ad78   ; nibble bajo
	sub 004h		;ad7a   ; 4 menos ese nibble: la cuenta invertida
	neg		;ad7c
L_AD7E:
	and 00fh		;ad7e   ; el indice, ya normalizado
	dec a			;ad80
	cp 001h		;ad81   ; cuando vale 1, hay efecto de sonido
	jr nz,L_AD8C		;ad83
	push af			;ad85
	ld a,08dh		;ad86   ; efecto 0x8d
	call reproduce_efecto		;ad88
	pop af			;ad8b
L_AD8C:
	call dibujo_del_paso		;ad8c   ; monta el dibujo de este paso
	jp dibuja_bloque_de_sala		;ad8f   ; y lo estampa en la sala
sala_recoge_el_premio:		; Entrada 4 de tabla_65f0: si el bloque toca al jugador con la caja de 0xAE86, aparca diez sprites, deja el campo 4 en 0x50, copia dos bytes a 0xD855, calcula 0xD857 segun el indice, coloca los cuatro sprites de la figura grande, suena el efecto 0x20 y reinicia el estado del jugador
	call posicion_de_la_entidad_7		;ad92   ; posicion del bloque y comprobacion de pantalla
	ret nz			;ad95   ; en otra pantalla: nada
	ld hl,0ae86h		;ad96   ; HL = la caja de 0xAE86
	call choca_con_el_jugador_con_tabla		;ad99   ; la comparacion contra el jugador
	ret nc			;ad9c   ; sin tocarse: nada
	call aparca_diez_sprites		;ad9d   ; aparca los diez sprites desde 0xD8C8
	exx			;ada0
	ld a,004h		;ada1
	call campo_de_entidad_7		;ada3   ; campo 4 de la entidad
	ld (hl),050h		;ada6   ; := 0x50, el paso de "recogido"
	inc hl			;ada8
	ld bc,00002h		;ada9   ; dos bytes copiados a 0xD855
	ld de,0d855h		;adac
	ldir		;adaf
	exx			;adb1
	ld a,(0d9f4h)		;adb2   ; A = el indice de entidad
	inc a			;adb5
	cp 001h		;adb6   ; con el indice 0, el valor va tal cual
	jr z,coloca_figura_grande		;adb8
	dec a			;adba
	add a,a			;adbb   ; x2, comparado con 6
	cp 006h		;adbc
	jr nz,coloca_figura_grande		;adbe
	ld a,008h		;adc0   ; en ese caso, 8
coloca_figura_grande:		; Guarda en 0xD857 el valor calculado y coloca los cuatro cuartos de la figura de 32x32 en el buffer de sprites, 0x10 pixeles a un lado y 0x11 mas arriba de la posicion del bloque
	ld (0d857h),a		;adc2   ; (0xD857) := el valor calculado
	ld hl,0d8b0h		;adc5   ; HL = 0xD8B0, el principio del buffer de sprites
	ld a,010h		;adc8   ; X += 0x10
	add a,e			;adca
	ld e,a			;adcb
	ld a,d			;adcc
	sub 011h		;adcd   ; Y -= 0x11
	ld d,a			;adcf
	ld b,002h		;add0   ; B = 2 filas de sprites
aparca_cuatro_sprites:		; Escribe la misma posicion (D,E) en cuatro entradas seguidas del buffer de sprites, en dos filas de dos separadas 16 pixeles: coloca los cuatro cuartos de una figura de 32x32
	ld c,002h		;add2   ; C = 2 sprites por fila
escribe_par_de_sprites:		; Escribe Y y X en una entrada del buffer y salta al siguiente sprite (4 bytes)
	ld (hl),d			;add4   ; Y del sprite
	inc hl			;add5
	ld (hl),e			;add6   ; X del sprite
	inc hl			;add7
	inc hl			;add8   ; salta el patron y el color: la entrada siguiente
	inc hl			;add9
	dec c			;adda
	jr nz,escribe_par_de_sprites		;addb
	ld a,d			;addd   ; la fila de abajo, 16 pixeles mas abajo
	add a,010h		;adde
	ld d,a			;ade0
	djnz aparca_cuatro_sprites		;ade1
	ld a,02bh		;ade3
	call reproduce_efecto		;ade5
	xor a			;ade8
	ld (0d930h),a		;ade9   ; (0xD930) := 0: el contador de la pantalla en reposo
	inc a			;adec
	ld (0d932h),a		;aded   ; (0xD932) := 1
	inc a			;adf0
	ld (0d936h),a		;adf1   ; (0xD936) := 2: el jugador mirando de frente
	pop hl			;adf4   ; descarta los dos niveles de retorno apilados: el fotograma se corta aqui
	pop hl			;adf5
	ret			;adf6
entidad_borra_o_dibuja:		; Segun lo que devuelva 0xAB80, deja el campo 4 de la entidad a 0 (borrada) o a 0x20, o pasa a dibujar el guion de 0xAC36
	call L_AB80		;adf7
	push af			;adfa   ; guarda las banderas de 0xAB80 mientras se pide el campo
	ld a,004h		;adfb   ; campo 4 de la entidad de 7 bytes
	call campo_de_entidad_7		;adfd
	pop af			;ae00
	ld (hl),000h		;ae01   ; por defecto lo deja a 0
	jr z,L_AE08		;ae03
	ld (hl),020h		;ae05   ; con NZ: el campo 4 queda en 0x20
	ret			;ae07
L_AE08:
	ld de,0ac36h		;ae08   ; con Z: DE = el guion de 0xAC36 y sigue mas abajo
	jr dibuja_bloque_de_sala		;ae0b
campo_de_entidad_7:		; Devuelve en HL la direccion del campo A de la entidad activa de la lista de 7 bytes (base 0xD9C5, mismo indice 0xD9F4 que la lista de 9), y en A su contenido
	ld hl,0d9c5h		;ae0d   ; HL = 0xD9C5, la base de la lista de 7 bytes
	call suma_a_hl		;ae10   ; HL += el numero de campo
	ld a,(0d9f4h)		;ae13
	jp indexa_paso_7		;ae16
vuelta_lista_9:		; La vuelta que apila 0xAC99: el indice de la lista de 9 bytes (0xD9F4) sube y, hasta 4, otra vuelta en 0xAC99
	ld hl,0d9f4h		;ae19   ; el indice
	inc (hl)			;ae1c
	ld a,004h		;ae1d   ; hasta 4
	cp (hl)			;ae1f
	jp nz,L_AC99		;ae20
	ret			;ae23
dibuja_bloque_de_sala:		; Copia tres filas de cinco celdas desde DE al buffer de sala (con el stride de 0x5B+5 = 96 bytes por fila) y, si 0xA7C8 lo aprueba, las estampa tambien en la pantalla pasando cada byte por 0xA947
	xor a			;ae24   ; campo 0 de la entidad de 7 bytes
	call campo_de_entidad_7		;ae25
	ld bc,0f0f8h		;ae28   ; BC = 0xF0F8: desplazamiento con signo, 16 pixeles arriba y 8 a la izquierda
	push de			;ae2b
	call lee_celda_de_sala		;ae2c   ; lee la celda de sala de esa esquina
	pop de			;ae2f
	ex de,hl			;ae30
	push hl			;ae31
	ld b,003h		;ae32   ; B = 3 filas
copia_fila_de_sala:		; Una fila del bloque: cinco celdas al buffer de sala y luego el salto de 0x5B+5 = 96 bytes a la fila siguiente
	push bc			;ae34
	ld bc,00005h		;ae35   ; BC = 5 celdas de ancho
	ldir		;ae38
	ld a,05bh		;ae3a   ; 0x5B mas los cinco que avanzo el ldir: 96, el stride de fila del buffer de sala
	call suma_a_de		;ae3c
	pop bc			;ae3f
	djnz copia_fila_de_sala		;ae40
	xor a			;ae42
	call campo_de_entidad_7		;ae43
	dec hl			;ae46   ; HL-1 antes de la comprobacion de 0xA7C8
	call posicion_y_pantalla_2		;ae47
	pop hl			;ae4a   ; NZ: no hay que dibujarlo en pantalla, solo en el buffer
	ret nz			;ae4b
	push hl			;ae4c
	call L_A6EC		;ae4d   ; direccion de VRAM de esa posicion
	pop de			;ae50
	ld bc,0ffdeh		;ae51   ; HL -= 0x22: la esquina de arriba a la izquierda en pantalla
	add hl,bc			;ae54
	ld b,003h		;ae55   ; B = 3 filas otra vez
fila_en_pantalla:		; Una fila del bloque en pantalla: cinco celdas, cada byte traducido por 0xA947 antes de escribirlo
	ld c,005h		;ae57   ; C = 5 celdas de ancho
celda_en_pantalla:		; Una celda: traduce el byte del buffer de sala al numero de patron con 0xA947 y lo escribe en la tabla de nombres
	push bc			;ae59
	ld a,(de)			;ae5a   ; A = el byte del buffer de sala
	call traduce_celda_a_patron		;ae5b   ; lo traduce a numero de patron
	call 0004dh		;ae5e   ; BIOS WRTVRM - Writes data in VRAM | y lo escribe en la tabla de nombres
	inc hl			;ae61
	inc de			;ae62
	pop bc			;ae63
	dec c			;ae64
	dec c			;ae65
	inc c			;ae66
	jr nz,celda_en_pantalla		;ae67
	ld a,01bh		;ae69
	call suma_a_hl		;ae6b
	djnz fila_en_pantalla		;ae6e
	ret			;ae70
posicion_de_la_entidad_7:		; Devuelve la posicion de la entidad activa de la lista de 7 bytes y comprueba si esta en la pantalla del jugador
	xor a			;ae71   ; campo 0 de la entidad de 7 bytes
	call campo_de_entidad_7		;ae72
	dec hl			;ae75   ; HL-1 antes de la comprobacion de posicion
	jp posicion_y_pantalla_2		;ae76
dibujo_del_paso:		; Coge de la tabla de punteros de 0xAE8A el guion de dibujo que corresponde al indice A y lo deja en HL
	add a,a			;ae79   ; x2: la tabla tiene dos bytes por entrada
	ld hl,0ae8ah		;ae7a   ; HL = la tabla de punteros de 0xAE8A
	call palabra_de_tabla		;ae7d   ; HL = el guion que toca
	ex de,hl			;ae80
	ret			;ae81

; ----------------------------------------------------------------------
; DATOS caja_del_bloque_1: Los cuatro bytes de caja (08 10 03 05) que
;   sala_bloque_toca_al_jugador (0xAD2F) pasa a choca_con_el_jugador_con_tabla
;   0xae82..0xae86  (4 bytes)
DATA_caja_del_bloque_1:
	defb 008h,010h,003h,005h	; ae82

; ----------------------------------------------------------------------
; DATOS caja_del_bloque_2: Los cuatro bytes de caja (01 02 04 06) que
;   sala_recoge_el_premio (0xAD96) pasa a choca_con_el_jugador_con_tabla
;   0xae86..0xae8a  (4 bytes)
DATA_caja_del_bloque_2:
	defb 001h,002h,004h,006h	; ae86

; ----------------------------------------------------------------------
; DATOS tabla_de_pasos_ae8a: Tres punteros (0xAE90, 0xAE9F, 0xAEAE): los
;   guiones de dibujo que coge dibujo_del_paso (0xAE7A).
;   0xae8a..0xae90  (6 bytes)
DATA_tabla_de_pasos_ae8a:
	defw 0ae90h,0ae9fh,0aeaeh	; ae8a  -> DATA_guiones_del_paso_de_sala 0xae9f 0xaeae

; ----------------------------------------------------------------------
; DATOS guiones_del_paso_de_sala: Los tres guiones de celdas a los que apunta
;   tabla_guiones_del_paso, de 15, 15 y 15 bytes: los dibujos de cada paso de
;   la animacion de la sala
;   0xae90..0xaebd  (45 bytes)
DATA_guiones_del_paso_de_sala:
	defb 077h,000h,060h,061h,000h,079h,000h,062h,063h,000h,000h,000h,064h,065h,000h,078h	; ae90  w.`a.y.bc...de.x
	defb 06bh,06ch,06dh,06eh,079h,06fh,070h,071h,072h,000h,073h,074h,075h,076h,078h,060h	; aea0  klmnyopqr.stuvx`
	defb 066h,067h,061h,079h,062h,000h,068h,063h,000h,064h,069h,06ah,065h	; aeb0  fgayb.hc.dije

; ======================================================================
; CODIGO 0xaebd..0xb13d  (640 bytes)
; ======================================================================


mueve_el_muro_trampa:		; Mueve un MURO TRAMPA de la lista de 0xDC23: un bloque de ladrillos que se desprende del techo y baja por la columna cada 32 fotogramas, matando lo que pille por delante (la salida de 0xAF0F). Los trae el descriptor de nivel, dos bytes por trampa, y no estan en el mapa hasta que se disparan. Deja de ser SUPOSICION desde 2026-09-04: lo confirman el descriptor -donde ocupan su propio bloque, ver tools/mapas.py- y el nombre que le da el desensamblado de Manuel Pazos (MurosTrampa)
	ld hl,0dc21h		;aebd   ; HL = 0xDC21, el indice de esta lista
	ld (hl),000h		;aec0   ; puesto a cero
	inc hl			;aec2
	ld a,(hl)			;aec3   ; A = (0xE3FE), cuantas hay
	or a			;aec4
	ret z			;aec5   ; sin ninguna, no hay nada que mover
L_AEC6:
	ld hl,vuelta_trampas		;aec6   ; apila 0xAF9A: el cierre del recorrido
	push hl			;aec9
	xor a			;aeca
	call L_AF8D		;aecb   ; campo 0 de la primera
	and a			;aece
	jp z,trampa_busca_columna		;aecf   ; a cero: al camino de 0xAF42
	dec a			;aed2   ; distinto de 1: nada que hacer
	ret nz			;aed3
	ld a,(0d803h)		;aed4   ; mod 32: este camino avanza uno de cada 32 fotogramas
	and 01fh		;aed7
	ret nz			;aed9
	inc hl			;aeda
	ld a,(hl)			;aedb   ; A = el campo 1
	add a,004h		;aedc   ; avanza cuatro
	ld (hl),a			;aede
	and 007h		;aedf   ; mod 8: decide entre los patrones 0x19 y 0x1A
	ld c,019h		;aee1
	jr nz,L_AEE6		;aee3
	inc c			;aee5
L_AEE6:
	push hl			;aee6
	call lee_celda_propia		;aee7   ; lee la celda de sala donde esta
	ex de,hl			;aeea
	pop hl			;aeeb
	ld a,(hl)			;aeec
	and 007h		;aeed   ; los tres bits bajos del campo 1
	jr nz,la_trampa_comprueba_al_jugador		;aeef
	ld a,(de)			;aef1
	and a			;aef2   ; con la celda a cero y el campo alineado, sigue en 0xAF19
	jr nz,trampa_sobre_suelo		;aef3
la_trampa_comprueba_al_jugador:		; Estampa el patron de la trampa y, si el jugador esta en el estado 0 o 3 y la sonda de 0xAFA5 lo alcanza, lo mata con el efecto 0x1d
	call estampa_patron_de_trampa		;aef5   ; estampa el patron de la trampa
	ld hl,0d934h		;aef8   ; HL = 0xD934, el estado del jugador
	ld a,(hl)			;aefb
	or a			;aefc
	ret nz			;aefd
	ld hl,0d937h		;aefe
	ld bc,00500h		;af01
	call sonda_de_la_trampa		;af04
	jr c,L_AF0F		;af07
	ld b,00bh		;af09
	call sonda_de_la_trampa		;af0b   ; la sonda de 0xAFA5
	ret nc			;af0e   ; no alcanza: el jugador se salva
L_AF0F:
	ld a,028h		;af0f
	call reproduce_efecto		;af11
	xor a			;af14
	ld (0d853h),a		;af15   ; (0xD853) := 0: la senal de que el jugador ha muerto
	ret			;af18
trampa_sobre_suelo:		; Si la celda de debajo es del tipo 0x1x, la trampa se para y estampa el patron 0x13 o 0x14; si no, retrocede cuatro el campo 1
	ld a,(de)			;af19
	and 0f0h		;af1a   ; nibble alto de la celda
	cp 010h		;af1c   ; tipo 0x1x: suelo, la trampa se para
	jr z,trampa_se_para		;af1e
	inc hl			;af20
	ld a,(hl)			;af21   ; si no: el campo 1 retrocede cuatro
	sub 004h		;af22
	ld (hl),a			;af24
	ret			;af25
trampa_se_para:		; La trampa ha llegado al suelo: cuenta uno en el campo anterior y estampa el patron 0x13 (o 0x14 si la celda vale 0x14)
	dec hl			;af26
	inc (hl)			;af27   ; cuenta uno en el campo anterior
	inc hl			;af28
	ld a,(de)			;af29   ; A = la celda de debajo
	cp 014h		;af2a   ; vale 0x14?
	ld c,013h		;af2c   ; patron 0x13 por defecto
	jr nz,L_AF31		;af2e
	inc c			;af30   ; con 0x14, el patron 0x14
L_AF31:
	call estampa_patron_de_trampa		;af31
	ret			;af34
estampa_patron_de_trampa:		; Escribe C en el buffer de sala y lo dibuja tambien en pantalla si esta visible
	ld a,c			;af35   ; escribe el patron en el buffer de sala
	ld (de),a			;af36
	push hl			;af37
	call traduce_celda_a_patron		;af38   ; lo traduce a numero de celda
	dec hl			;af3b
	dec hl			;af3c
	call dibuja_si_esta_visible		;af3d   ; y lo dibuja si esta en la pantalla del jugador
	pop hl			;af40
	ret			;af41
trampa_busca_columna:		; El camino con el campo 0 a cero: solo actua si la trampa esta en la misma columna Y fila que el jugador, y entonces sube por la columna del buffer de sala contando filas vacias hasta topar
	inc hl			;af42
	ld d,h			;af43   ; DE = el campo 1 de la entidad
	ld e,l			;af44
	inc hl			;af45
	inc hl			;af46
	ld c,(hl)			;af47   ; C y B = los campos 3 y 4: su X de 16 bits
	inc hl			;af48
	ld b,(hl)			;af49
	ld hl,(0d939h)		;af4a   ; HL = (0xD939), la X del jugador
	and a			;af4d
	sbc hl,bc		;af4e   ; la resta: cero si estan en la misma columna
	ret nz			;af50   ; columnas distintas: nada
	ld a,(de)			;af51   ; A = la Y de la trampa
	ld hl,0d937h		;af52   ; HL = 0xD937, la Y del jugador
	cp (hl)			;af55   ; filas distintas: nada
	ret nz			;af56
	ld h,d			;af57
	ld l,e			;af58
	call lee_celda_propia		;af59   ; lee la celda de sala de la trampa
	ld b,000h		;af5c   ; B := 0, el contador de filas vacias
sube_una_fila:		; Sube una fila del buffer de sala (HL -= 0x60 = 96) contando las vacias, y para al llegar a 0xCF60 o al topar con una celda no vacia
	push hl			;af5e
	push de			;af5f
	and a			;af60
	ld de,0cf60h		;af61   ; DE = 0xCF60, el tope de la subida
	sbc hl,de		;af64   ; la resta: C si ya se ha pasado
	pop de			;af66
	jr c,marca_tope_de_columna		;af67   ; pasado el tope: sale por 0xAF78
	pop hl			;af69
	ld a,(hl)			;af6a   ; A = la celda de esta fila
	and a			;af6b
	jr nz,aplica_caida_de_la_trampa		;af6c   ; no esta vacia: se para aqui
	inc b			;af6e   ; una fila vacia mas
	ld a,l			;af6f
	sub 060h		;af70   ; HL -= 0x60 = 96: la fila de arriba
	ld l,a			;af72
	jr nc,L_AF76		;af73
	dec h			;af75
L_AF76:
	jr sube_una_fila		;af76
marca_tope_de_columna:		; Se ha llegado al tope: escribe 0x12 en esa celda
	pop hl			;af78
	ld (hl),012h		;af79   ; patron 0x12 en la celda del tope
aplica_caida_de_la_trampa:		; Con el numero de filas vacias contado: resta a la Y de la trampa filas*8-4 y cuenta uno en el campo anterior, dejando el contador de fotogramas a cero
	ld a,b			;af7b
	add a,a			;af7c   ; filas x8
	add a,a			;af7d
	add a,a			;af7e
	sub 004h		;af7f   ; menos 4
	ld b,a			;af81
	ex de,hl			;af82
	ld a,(hl)			;af83
	sub b			;af84   ; la Y de la trampa baja eso
	ld (hl),a			;af85
	dec hl			;af86
	inc (hl)			;af87   ; y cuenta uno en el campo anterior
	xor a			;af88
	ld (0d803h),a		;af89   ; (0xD803) := 0: el contador de fotogramas se reinicia
	ret			;af8c
L_AF8D:
	ld hl,0dc23h		;af8d   ; HL = 0xDC23, la base de esta lista
	call suma_a_hl		;af90   ; HL += el numero de campo
	ld a,(0dc21h)		;af93   ; A = el indice de la entidad activa
	ld b,a			;af96   ; B = el indice, para la cadena del paso 9
	jp indexa_y_lee		;af97
vuelta_trampas:		; La vuelta que apila 0xAEC6: el indice de las trampas (0xDC21) sube y, mientras no llegue a su cuenta (0xDC22), otra vuelta en 0xAEC6
	ld hl,0dc21h		;af9a   ; el indice
	inc (hl)			;af9d
	ld a,(hl)			;af9e
	inc hl			;af9f
	cp (hl)			;afa0   ; contra la cuenta
	jp nz,L_AEC6		;afa1
	ret			;afa4
sonda_de_la_trampa:		; Sonda la celda (B,C) y devuelve Z si el byte de (DE) esta entre 0x19 y 0x1A: los dos patrones que de verdad matan
	push bc			;afa5
	call sondea_una_celda		;afa6   ; la sonda
	ld a,(de)			;afa9   ; A = el byte de (DE)
	sub 019h		;afaa   ; entre 0x19 y 0x1A: los patrones que matan
	cp 002h		;afac
	pop bc			;afae
	ret			;afaf
avanza_el_empuje:		; Un paso del empuje del estado 5: mientras 0xD948 no sea cero, avanza el contador de animacion (salvo en el paso 0x12), estampa el patron que toca de la tabla de 0xAC3F y suena el efecto 0x45
	ld hl,0d948h		;afb0   ; HL = 0xD948, el contador del empuje
	ld a,(hl)			;afb3
	and a			;afb4
	ret z			;afb5   ; a cero: no hay empuje en curso
	ld a,(hl)			;afb6
	cp 012h		;afb7   ; el paso 0x12 no avanza la animacion
	inc hl			;afb9
	jr z,empuje_mira_la_celda		;afba
	inc (hl)			;afbc   ; los demas la avanzan de tres en tres
	inc (hl)			;afbd
	inc (hl)			;afbe
empuje_mira_la_celda:		; Lee la celda donde cae el empuje y, en el paso 9, la pasa por 0x8685 para decidir si sigue
	ld b,a			;afbf   ; B = el paso del empuje
	push hl			;afc0
	call lee_celda_propia		;afc1   ; lee la celda de sala
	ex de,hl			;afc4
	pop hl			;afc5
	ld a,b			;afc6
	cp 009h		;afc7   ; solo el paso 9 hace la comprobacion fina
	jr nz,empuje_borra_la_celda		;afc9
	ld a,(de)			;afcb
	call parte_en_dos_nibbles		;afcc   ; la comprobacion de 0x8685
	ld a,b			;afcf
	cp 001h		;afd0   ; el resultado tiene que valer 1
	jr nz,cancela_el_empuje		;afd2
	ld a,c			;afd4
	cp 004h		;afd5   ; y el segundo, entre 4 y 8
	jr c,empuje_borra_la_celda		;afd7
	cp 009h		;afd9
	jr nz,cancela_el_empuje		;afdb
empuje_borra_la_celda:		; Si el campo anterior vale 3 o 0x0C, borra la celda; luego estampa el patron que la tabla de 0xAC3F asigna al paso y suena el efecto 0x45
	dec hl			;afdd
	ld a,(hl)			;afde   ; A = el campo anterior
	inc hl			;afdf
	cp 00ch		;afe0   ; vale 0x0C?
	jr z,L_AFE8		;afe2
	cp 003h		;afe4   ; o vale 3?
	jr nz,empuje_estampa_patron		;afe6
L_AFE8:
	xor a			;afe8
	ld (de),a			;afe9   ; entonces la celda se borra
empuje_estampa_patron:		; Coge de la tabla de 0xAC3F el patron del paso actual y lo dibuja si esta visible, rematando con el efecto 0x45
	ld a,(0d948h)		;afea   ; A = (0xD948), el paso del empuje
	ld de,0ac3fh		;afed   ; DE = la tabla de patrones de 0xAC3F
	call suma_a_de		;aff0
	ld a,(de)			;aff3   ; A = el patron de este paso
	dec hl			;aff4
	dec hl			;aff5
	call dibuja_si_esta_visible		;aff6   ; y lo dibuja si esta visible
	ld a,045h		;aff9   ; efecto de sonido 0x45
	jp reproduce_efecto		;affb
cancela_el_empuje:		; Pone 0xD948 a cero: el empuje se corta
	xor a			;affe
	ld (0d948h),a		;afff   ; (0xD948) := 0: se acabo el empuje
	ret			;b002
anima_bloques_que_se_abren:		; Recorre los bloques de la lista de 0xDB42 (7 bytes por entrada, tope en 0xDB41) y anima los que tengan el bit 0 del campo 0 puesto
	ld hl,0db42h		;b003   ; HL = 0xDB42, la base de la lista de bloques
	ld a,(0db41h)		;b006   ; A = (0xDB41), cuantos bloques hay
	ld b,a			;b009   ; B = ese numero, el contador del bucle
	or a			;b00a
	ret z			;b00b   ; sin bloques, no hay nada que animar
busca_bloque_marcado:		; Cuerpo del bucle: salta los bloques sin el bit 0 puesto, avanzando de siete en siete
	bit 0,(hl)		;b00c   ; bit 0 del campo 0: marcado para abrirse
	jr nz,anima_un_bloque		;b00e
	ld de,00007h		;b010   ; no marcado: siete bytes mas alla, el bloque siguiente
	add hl,de			;b013
	djnz busca_bloque_marcado		;b014
	ret			;b016
anima_un_bloque:		; Un bloque marcado: cada 8 fotogramas avanza su contador de animacion (campo 6); en el paso 5 lo cierra, y en los demas dibuja el rectangulo que corresponda con la tabla de 0xB13D
	ld a,(0d803h)		;b017   ; A = contador de fotogramas
	and 007h		;b01a   ; mod 8: la animacion avanza uno de cada ocho
	ret nz			;b01c
	push hl			;b01d
	pop ix		;b01e   ; IX = este bloque, para indexar sus campos
	ld a,(ix+006h)		;b020   ; A = el campo 6, el paso de la animacion
	inc (ix+006h)		;b023   ; y avanza al paso siguiente
	cp 005h		;b026   ; en el paso 5 se acaba de abrir
	jr z,cierra_el_bloque		;b028
	add a,a			;b02a   ; el paso x8: el desplazamiento dentro de la tabla de dibujos
	add a,a			;b02b
	add a,a			;b02c
	ld b,a			;b02d   ; B lo guarda
	ld a,(ix+005h)		;b02e   ; campo 5: decide si la animacion va en un sentido o en el otro
	cp 008h		;b031
	ld a,b			;b033
	jr z,dibuja_paso_del_bloque		;b034
	ld a,020h		;b036   ; en el otro sentido, el desplazamiento se cuenta desde 0x20
	sub b			;b038
dibuja_paso_del_bloque:		; Monta el rectangulo de este paso: origen en la tabla de 0xB13D, alto sacado del campo 0 y posicion de los campos 1 y 3, y lo dibuja solo si el bloque esta en la pantalla del jugador
	ld de,0b13dh		;b039   ; DE = la tabla de dibujos de 0xB13D
	call suma_a_de		;b03c
	ld c,002h		;b03f   ; C := 2, el ancho en celdas
	ld a,(ix+000h)		;b041   ; campo 0 del bloque
	srl a		;b044   ; su mitad, mas 2: el alto en filas
	add a,c			;b046
	ld b,a			;b047
	ld h,(ix+003h)		;b048   ; H = el campo 3
	ld l,(ix+001h)		;b04b   ; L = el campo 1: la posicion en pantalla
	ld a,(0d93ah)		;b04e   ; A = el byte alto de la X del jugador
	cp (ix+004h)		;b051   ; contra el campo 4 del bloque: misma pantalla
	ret nz			;b054   ; en otra pantalla, no se dibuja
	call vram_con_ejes_cambiados		;b055   ; la preparacion de 0xB133
	jp dibuja_rectangulo_vram		;b058   ; y dibuja el rectangulo
cierra_el_bloque:		; Ultimo paso de la animacion: quita el bit 0 del campo 0 (el bloque deja de estar marcado) y da la vuelta a los bits 2-3 del campo 5, que es el sentido de la animacion
	res 0,(ix+000h)		;b05b   ; quita la marca: el bloque ya esta abierto
	ld a,00ch		;b05f
	xor (ix+005h)		;b061   ; da la vuelta a los bits 2-3 del campo 5: el sentido cambia
	ld (ix+005h),a		;b064
estampa_bloque_abierto:		; Escribe en el buffer de sala las dos columnas de celdas del bloque ya abierto, empezando por el patron 0x50 (o 0x52 si el bit 2 del campo 6 esta puesto) y bajando fila a fila con el stride de 96 bytes
	push ix		;b067
	pop hl			;b069   ; HL = el bloque
	inc hl			;b06a   ; HL avanza al campo 1
	push hl			;b06b
	pop de			;b06c
	call lee_celda_propia		;b06d   ; lee la celda de sala de esa posicion
	dec de			;b070
	ld a,(de)			;b071   ; A = el campo 0 del bloque
	rra			;b072   ; dos bits de ese campo, mas 2: cuantas filas ocupa
	and 003h		;b073
	add a,002h		;b075
	ld b,a			;b077
	ld a,005h		;b078
	call suma_a_de		;b07a   ; DE += 5: el campo 6
	ld a,(de)			;b07d
	bit 2,a		;b07e   ; su bit 2 elige el patron de partida
	ld a,050h		;b080   ; patron 0x50 por defecto
	jr z,L_B086		;b082
	inc a			;b084   ; con el bit puesto, 0x52
	inc a			;b085
L_B086:
	ld c,a			;b086
escribe_par_de_celdas:		; Escribe dos celdas seguidas (C y C+1) en el buffer de sala y baja una fila (0x5F mas el inc hl = 96)
	ld (hl),c			;b087   ; la celda izquierda
	inc hl			;b088
	inc c			;b089   ; la derecha, un patron mas
	ld (hl),c			;b08a
	ld a,05fh		;b08b   ; 0x5F mas el inc de arriba: 96, el stride de fila del buffer
	call suma_a_hl		;b08d
	dec c			;b090
	djnz escribe_par_de_celdas		;b091
	ret			;b093
marca_el_agujero_que_se_abre:		; Recorre la lista de agujeros buscando el que este exactamente donde el jugador esta picando -misma Y y una X a 8 pixeles al lado segun a que lado mire- y le pone el bit 0 del campo 0, que es lo que hace que 0xB003 lo empiece a abrir. Picar no rompe un bloque suelto: abre un AGUJERO en el suelo de ladrillo, y por ahi se cuela el explorador y se cuelan las momias
	xor a			;b094   ; indice de bloque := 0
	ld (0db40h),a		;b095
prueba_un_bloque:		; Cuerpo del bucle: monta la posicion que tendria que tener el bloque para estar donde pica el jugador
	xor a			;b098   ; campo 0 del bloque
	call campo_de_bloque		;b099
	push hl			;b09c
	inc hl			;b09d
	add a,a			;b09e   ; dos add y &0x18: los dos bits altos del campo pasan a multiplos de 8
	add a,a			;b09f
	and 018h		;b0a0
	add a,(hl)			;b0a2   ; mas el campo 1: la Y que tendria que tener el bloque
	ld d,a			;b0a3
	ld a,(0d936h)		;b0a4   ; bit 0 de (0xD936): a que lado mira el jugador
	rra			;b0a7
	ld a,008h		;b0a8   ; por defecto, 8 pixeles a un lado
	jr c,compara_posicion_de_bloque		;b0aa
	neg		;b0ac   ; al otro lado, -8
compara_posicion_de_bloque:		; Compara la posicion montada con la del jugador (0xD937 como parte alta, 0xD939 como baja): si coinciden exactamente, marca el bloque y pone a cero su campo 6
	inc hl			;b0ae
	inc hl			;b0af
	add a,(hl)			;b0b0   ; mas el campo 3: la X que tendria que tener el bloque
	ld e,a			;b0b1
	ld a,(0d93ah)		;b0b2
	inc hl			;b0b5
	cp (hl)			;b0b6
	jr z,L_B0BC		;b0b7
	pop hl			;b0b9
	jr siguiente_bloque		;b0ba
L_B0BC:
	ld hl,0d937h		;b0bc   ; HL = 0xD937, la posicion del jugador
	ld a,(hl)			;b0bf   ; A = la Y del jugador
	inc hl			;b0c0
	inc hl			;b0c1
	ld l,(hl)			;b0c2   ; HL = la Y en la parte alta y la X en la baja
	ld h,a			;b0c3
	and a			;b0c4
	sbc hl,de		;b0c5   ; la resta: cero si el bloque esta justo ahi
	pop hl			;b0c7
	jr nz,siguiente_bloque		;b0c8   ; no es este: al siguiente
	set 0,(hl)		;b0ca   ; bit 0 del campo 0: el bloque queda marcado para abrirse
	ld a,006h		;b0cc
	call suma_a_hl		;b0ce   ; HL += 6: el campo del contador de animacion
	ld (hl),000h		;b0d1   ; puesto a cero: la animacion empieza de cero
	ret			;b0d3
siguiente_bloque:		; Final del bucle: sube el indice y repite mientras no llegue al tope de 0xDB41
	ld hl,0db40h		;b0d4   ; HL = 0xDB40, el indice
	inc (hl)			;b0d7   ; sube uno
	ld a,(hl)			;b0d8
	inc hl			;b0d9   ; HL = 0xDB41, el tope
	cp (hl)			;b0da   ; mientras queden, otro bloque
	jr nz,prueba_un_bloque		;b0db
	ret			;b0dd
campo_de_bloque:		; Devuelve el campo A del bloque activo de la lista de 0xDB42 (indice 0xDB40, tope 0xDB41), con paso 7
	ld hl,0db42h		;b0de   ; HL = 0xDB42, la base de la lista de bloques
	call suma_a_hl		;b0e1   ; HL += el numero de campo
	ld a,(0db40h)		;b0e4   ; A = el indice del bloque activo
indexa_paso_7:		; Multiplica A por 7 (i, 3i, 7i, con B llevando la potencia de dos) y lo suma a HL, devolviendo el byte
	ld b,a			;b0e7   ; B = i
	sla b		;b0e8   ; B = 2i
	add a,b			;b0ea   ; A = 3i
	sla b		;b0eb   ; B = 4i
	add a,b			;b0ed   ; A = 7i
	call suma_a_hl		;b0ee   ; HL += 7i
	ld a,(hl)			;b0f1   ; A = el byte de ese campo
	ret			;b0f2
estampa_todos_los_bloques:		; Recorre la lista de bloques que se abren y estampa cada uno en el buffer de sala y en pantalla; sin bloques no hace nada
	xor a			;b0f3
	ld hl,0db41h		;b0f4   ; HL = 0xDB41, cuantos bloques hay
	cp (hl)			;b0f7
	ret z			;b0f8   ; sin bloques, nada que estampar
	ld (0db40h),a		;b0f9   ; indice de bloque := 0
	inc hl			;b0fc
estampa_un_bloque_completo:		; Un bloque: su alto sale de los bits 1-2 del campo 0 mas 2, escribe las parejas de celdas en el buffer de sala y, si esta en la pantalla del jugador, tambien en la tabla de nombres
	push hl			;b0fd
	ld a,(hl)			;b0fe   ; A = el campo 0 del bloque
	rra			;b0ff
	and 003h		;b100   ; sus bits 1-2
	add a,002h		;b102   ; mas 2: el alto en filas
	ld b,a			;b104
	push bc			;b105
	inc hl			;b106
	push hl			;b107
	call lee_celda_propia		;b108   ; lee su celda de sala
	ld c,000h		;b10b   ; C := 0, el patron de partida
	call escribe_par_de_celdas		;b10d   ; escribe las parejas de celdas
	pop hl			;b110
	call posicion_y_pantalla		;b111   ; comprueba si esta en la pantalla del jugador
	pop bc			;b114
	ld c,002h		;b115   ; C := 2, el ancho en celdas
	jr nz,siguiente_bloque_a_estampar		;b117   ; en otra pantalla: no se dibuja
	call L_A6EC		;b119   ; direccion de VRAM de esa posicion
	ld de,0ac36h		;b11c
	call dibuja_rectangulo_vram		;b11f
siguiente_bloque_a_estampar:		; Final del bucle: siete bytes mas alla, y repite mientras no llegue al tope de 0xDB41
	pop hl			;b122
	ld de,00007h		;b123   ; HL += 7: el bloque siguiente
	add hl,de			;b126
	exx			;b127
	ld hl,0db40h		;b128   ; HL = 0xDB40, el indice
	inc (hl)			;b12b   ; sube uno
	ld a,(hl)			;b12c
	inc hl			;b12d
	cp (hl)			;b12e   ; contra el tope de 0xDB41
	exx			;b12f
	jr nz,estampa_un_bloque_completo		;b130
	ret			;b132
vram_con_ejes_cambiados:		; Igual que direccion_vram_de_pixel pero con la posicion en HL y los dos bytes al reves: los intercambia antes de llamar
	push de			;b133
	ex de,hl			;b134   ; HL y DE, intercambiados
	ld a,d			;b135   ; y ademas D y E entre si
	ld d,e			;b136
	ld e,a			;b137
	call L_A6EC		;b138   ; ya en el orden que espera direccion_vram_de_pixel
	pop de			;b13b
	ret			;b13c

; ----------------------------------------------------------------------
; DATOS dibujos_del_bloque_disco: Los cinco dibujos de dos celdas de la
;   animacion del bloque que se abre, ocho bytes cada uno (68 69 / 6A 6B / 54
;   55 / 7A 79 / 78 77, repetidos cuatro veces). dibuja_paso_del_bloque
;   (0x696E del cartucho) indexa esta tabla con el paso x8. Es el bloque de
;   0x6A68 del cartucho, corrido aqui a 0xB13D, byte a byte.
;   0xb13d..0xb165  (40 bytes)
DATA_dibujos_del_bloque_disco:
	defb 068h,069h,068h,069h,068h,069h,068h,069h	; b13d  hihihihi
	defb 06ah,06bh,06ah,06bh,06ah,06bh,06ah,06bh	; b145  jkjkjkjk
	defb 054h,055h,054h,055h,054h,055h,054h,055h	; b14d  TUTUTUTU
	defb 07ah,079h,07ah,079h,07ah,079h,07ah,079h	; b155  zyzyzyzy
	defb 078h,077h,078h,077h,078h,077h,078h,077h	; b15d  xwxwxwxw

; ======================================================================
; CODIGO 0xb165..0xb16b  (6 bytes)
; ======================================================================


L_B165:
	ld a,(0d930h)		;b165
	call L_8187		;b168

; ----------------------------------------------------------------------
; DATOS tabla_de_saltos_b16b: Tabla de saltos de la despachadora 0x8187 tras
;   el call de 0xB168: 4 punteros a rutinas (0xB173, 0xB1D3, 0xB1FA, 0xB227).
;   0xb16b..0xb173  (8 bytes)
DATA_tabla_de_saltos_b16b:
	defb 073h,0b1h,0d3h,0b1h,0fah,0b1h,027h,0b2h	; b16b  s.....'.

; ======================================================================
; CODIGO 0xb173..0xb21b  (168 bytes)
; ======================================================================


sala_sube_al_jugador:		; Entrada 0 de tabla_6dee: cada 4 fotogramas fija la velocidad en 0x01E0, avanza al jugador y -en la tarea 4- lo va subiendo pixel a pixel con la pose 1, o lo baja hasta que la Y del primer sprite lo alcanza
	ld hl,0d93eh		;b173
	ld a,(0d803h)		;b176   ; A = contador de fotogramas
	and 003h		;b179   ; mod 4: uno de cada cuatro
	ret nz			;b17b
	ld hl,001e0h		;b17c   ; velocidad := 0x01E0
	ld (0d93bh),hl		;b17f
	call avanza_al_jugador		;b182   ; avanza la posicion del jugador
	ld a,(0d800h)		;b185   ; A = la tarea activa
	cp 004h		;b188   ; solo la tarea 4 sube
	jr nz,sala_baja_al_jugador		;b18a
	ld hl,0d937h		;b18c
	inc (hl)			;b18f   ; la Y del jugador sube un pixel
	ld a,(hl)			;b190
	and 007h		;b191   ; cada ocho pixeles, una celda completa
	jr nz,sala_avanza_pose		;b193
	ld a,001h		;b195
	ld (0d93fh),a		;b197   ; pose 1, de pie
	call L_98D9		;b19a   ; y lo redibuja
	jr sala_fija_velocidad_lenta		;b19d
sala_baja_al_jugador:		; El camino fuera de la tarea 4: baja la Y del jugador un pixel por vuelta hasta que su X mas 8 alcanza la del primer sprite del buffer
	ld hl,0d937h		;b19f
	dec (hl)			;b1a2   ; la Y del jugador baja un pixel
	inc hl			;b1a3
	inc hl			;b1a4
	ld a,(hl)			;b1a5   ; A = la X del jugador
	add a,008h		;b1a6   ; mas 8
	ld hl,0d8b1h		;b1a8   ; contra la X del primer sprite del buffer
	cp (hl)			;b1ab
	jr c,sala_avanza_pose		;b1ac   ; todavia no llega: solo la animacion
	call aparca_buffer_de_sprites		;b1ae   ; ya llega: aparca los sprites
	jr sala_fija_velocidad_lenta		;b1b1
sala_avanza_pose:		; Avanza la pose del jugador (mod 8) y lo redibuja
	ld hl,0d93fh		;b1b3
	inc (hl)			;b1b6   ; la pose sube una
	and 007h		;b1b7   ; mod 8: ocho poses en el ciclo
	ld (hl),a			;b1b9
	jp L_98D9		;b1ba
sala_fija_velocidad_lenta:		; Deja la velocidad en 0x00A8, aparca cuatro sprites, cuenta uno en 0xD930 y reinicia el contador de fotogramas a 0x20
	ld bc,000a8h		;b1bd   ; velocidad := 0x00A8, mas lenta
	ld (0d93bh),bc		;b1c0
	ld b,004h		;b1c4   ; B = 4 sprites a aparcar
	call aparca_n_sprites		;b1c6
	ld hl,0d930h		;b1c9
	inc (hl)			;b1cc   ; (0xD930)++: el contador de esta pantalla
	ld a,020h		;b1cd
	ld (0d803h),a		;b1cf   ; (0xD803) := 0x20
	ret			;b1d2
sala_espera_animacion:		; Entrada 1 de tabla_6dee: deja correr el despacho de la sala y, cuando 0xD9C2 se pone, suena el efecto 0x20 y avanza (fuera de la tarea 4), o deja 0x28 fotogramas de espera si esta en la tarea 4
	call despacha_estado_de_la_sala		;b1d3   ; el despacho de estado de la sala
	ld a,(0d9c2h)		;b1d6   ; (0xD9C2): mientras siga a cero, se espera
	or a			;b1d9
	ret z			;b1da
	ld a,(0d800h)		;b1db   ; A = la tarea activa
	cp 004h		;b1de
	jr z,sala_espera_40_fotogramas		;b1e0
	ld a,02bh		;b1e2
	call reproduce_efecto		;b1e4   ; efecto de sonido 0x20
	ld hl,0d930h		;b1e7
	inc (hl)			;b1ea   ; (0xD930)++
	xor a			;b1eb
	ld (0d9f4h),a		;b1ec   ; indice de entidad := 0
	ret			;b1ef
sala_espera_40_fotogramas:		; En la tarea 4: deja el contador en 0x28 fotogramas y avanza el orden
	ld a,028h		;b1f0   ; (0xD804) := 0x28
	ld (0d804h),a		;b1f2
	ld hl,0d801h		;b1f5
	inc (hl)			;b1f8   ; y avanza el orden de la tarea
	ret			;b1f9
sala_reparte_premio:		; Entrada 2 de tabla_6dee: agotado el contador, si 0xAB80 lo aprueba suma 0x2000 al marcador con el efecto 0x8f; en cualquier caso cuenta 0xD930, deja 0x70 fotogramas y actualiza la mascara de partida de 0xD862
	ld hl,0d804h		;b1fa   ; HL = 0xD804, el contador
	dec (hl)			;b1fd
	ret p			;b1fe   ; mientras quede, espera
	call L_AB80		;b1ff   ; la decision de 0xAB80
	jr nz,sala_actualiza_mascara		;b202
	ld de,02000h		;b204   ; suma 0x2000 al marcador
	call suma_al_marcador		;b207
	ld a,091h		;b20a
	call reproduce_efecto		;b20c   ; efecto de sonido 0x8f
sala_actualiza_mascara:		; Cuenta uno en 0xD930, deja 0x70 fotogramas y actualiza la mascara de partida de 0xE062
	ld hl,0d930h		;b20f
	inc (hl)			;b212   ; (0xD930)++
	ld a,070h		;b213
	ld (0d804h),a		;b215
	jp L_AB79		;b218

; ----------------------------------------------------------------------
; DATOS codigo_b21b_suelto: Codigo que el trazado no alcanza: inc (0xD850), el
;   efecto 0x8A (call 0x8EB5) y jp 0x855E.
;   0xb21b..0xb227  (12 bytes)
DATA_codigo_b21b_suelto:
	defb 021h,050h,0d8h,034h,03eh,08ah,0cdh,0b5h,08eh,0c3h,05eh,085h	; b21b  !P.4>.....^.

; ======================================================================
; CODIGO 0xb227..0xb2be  (151 bytes)
; ======================================================================


sala_termina:		; Entrada 3 de tabla_6dee: cuenta atras 0xD804 y, al agotarse, pone 0xD932 a cero y manda a la tarea 8
	ld hl,0d803h		;b227
	ld a,(hl)			;b22a   ; A = contador de fotogramas
	and 003h		;b22b
	inc hl			;b22d
	dec (hl)			;b22e   ; el contador de 0xD804 baja uno
	ret nz			;b22f   ; mientras quede, espera
	xor a			;b230
	ld (0d932h),a		;b231   ; (0xD932) := 0
	ld a,008h		;b234
	ld (0d800h),a		;b236   ; (0xD800) := 8: a la tarea 8
	ret			;b239
monta_escena_de_premio:		; Copia los 16 bytes de plantilla de sprites de 0xB2C3 al buffer, ajusta dos colores, y coloca al jugador y la figura grande en la posicion de la entidad que dice 0xD856
	ld de,0d8b0h		;b23a   ; DE = 0xD8B0, el buffer de sprites
	ld hl,0b2c3h		;b23d   ; HL = la plantilla de 0xB2C3
	ld bc,00010h		;b240   ; 16 bytes: cuatro sprites
	ldir		;b243
	ld a,00eh		;b245
	ld (0d8c3h),a		;b247   ; el color del sprite 4 := 0x0E
	ld a,006h		;b24a
	ld (0d8c7h),a		;b24c   ; y el del sprite 5 := 0x06
	ld a,(0d856h)		;b24f   ; A = (0xD856)
	srl a		;b252   ; su mitad, topada en 3
	cp 004h		;b254
	jr nz,coloca_jugador_junto_al_premio		;b256
	dec a			;b258
coloca_jugador_junto_al_premio:		; Copia al registro del jugador la posicion de la entidad elegida, ocho pixeles mas arriba y ocho a un lado, y le carga los cinco bytes de plantilla de 0xB2BE
	ld hl,0d9c5h		;b259   ; HL = 0xD9C5, la lista de 7 bytes
	call indexa_paso_7		;b25c   ; HL += 7 * indice
	push hl			;b25f
	ld de,0d937h		;b260   ; DE = 0xD937, el registro del jugador
	ld a,(hl)			;b263
	sub 008h		;b264   ; Y := la de la entidad menos 8
	ld (de),a			;b266
	inc de			;b267
	inc hl			;b268
	ldi		;b269
	ld a,(hl)			;b26b
	add a,008h		;b26c   ; X := la de la entidad mas 8
	ld (de),a			;b26e
	inc de			;b26f
	inc hl			;b270
	ldi		;b271
	ld bc,00005h		;b273   ; BC = 5 bytes de plantilla
	ld hl,0b2beh		;b276   ; HL = la plantilla de 0xB2BE
	ldir		;b279
	call L_98D9		;b27b   ; y monta el sprite del jugador
	ld a,(0d856h)		;b27e   ; A = (0xD856) otra vez
	srl a		;b281   ; su mitad, topada en 3
	cp 004h		;b283
	jr nz,coloca_figura_del_premio		;b285
	dec a			;b287
coloca_figura_del_premio:		; Deja el indice en 0xD9F4, pone el campo 4 de esa entidad en 0x50 y coloca los cuatro cuartos de la figura de 32x32 en el buffer de sprites
	ld (0d9f4h),a		;b288   ; (0xD9F4) := el indice
	ld a,004h		;b28b
	call campo_de_entidad_7		;b28d   ; campo 4 de la entidad de 7 bytes
	ld (hl),050h		;b290   ; := 0x50, el paso de "recogido"
	pop hl			;b292
	ld d,(hl)			;b293   ; D = su Y
	inc hl			;b294
	inc hl			;b295
	ld e,(hl)			;b296   ; E = su X
	ld hl,0d8b0h		;b297   ; HL = 0xD8B0, el buffer de sprites
	ld a,010h		;b29a
	add a,e			;b29c   ; X += 0x10
	ld e,a			;b29d
	ld a,d			;b29e
	sub 011h		;b29f   ; Y -= 0x11
	ld d,a			;b2a1
	ld b,002h		;b2a2   ; B = 2 filas de sprites
fila_de_la_figura:		; Una fila de la figura grande: dos sprites, y luego 16 pixeles mas abajo
	ld c,002h		;b2a4   ; C = 2 sprites por fila
escribe_sprite_de_la_figura:		; Escribe Y y X en una entrada del buffer y salta a la siguiente
	ld (hl),d			;b2a6   ; Y del sprite
	inc hl			;b2a7
	ld (hl),e			;b2a8   ; X del sprite
	inc hl			;b2a9
	inc hl			;b2aa   ; salta el patron y el color
	inc hl			;b2ab
	dec c			;b2ac
	jr nz,escribe_sprite_de_la_figura		;b2ad
	ld a,d			;b2af
	add a,010h		;b2b0   ; la fila de abajo, 16 pixeles mas abajo
	ld d,a			;b2b2
	djnz fila_de_la_figura		;b2b3
	xor a			;b2b5
	ld (0d930h),a		;b2b6   ; (0xD930) := 0
	inc a			;b2b9
	ld (0d936h),a		;b2ba   ; (0xD936) := 1
	ret			;b2bd

; ----------------------------------------------------------------------
; DATOS plantilla_registro_del_premio: Los cinco bytes que
;   coloca_jugador_junto_al_premio (0xB276) copia al final del registro del
;   jugador en la escena de premio
;   0xb2be..0xb2c3  (5 bytes)
DATA_plantilla_registro_del_premio:
	defb 0c8h,000h,000h,001h,001h	; b2be

; ----------------------------------------------------------------------
; DATOS plantilla_sprites_del_premio: Los dieciseis bytes (cuatro entradas
;   Y/X/patron/color) que monta_escena_de_premio (0xB23D) copia al principio
;   del buffer de sprites
;   0xb2c3..0xb2d3  (16 bytes)
DATA_plantilla_sprites_del_premio:
	defb 0e0h,0b0h,0d8h,001h	; b2c3
	defb 0e0h,0b0h,0dch,003h	; b2c7
	defb 0e0h,0b0h,0e0h,001h	; b2cb
	defb 0e0h,0b0h,0e4h,003h	; b2cf

; ======================================================================
; CODIGO 0xb2d3..0xb2f4  (33 bytes)
; ======================================================================


L_B2D3:
	ld a,(0d964h)		;b2d3
	or a			;b2d6
	ret z			;b2d7
mueve_los_enemigos:		; Recorre los enemigos de la sala y despacha cada uno por su estado: los bits 2-7 del campo 1, desplazados dos, indexan tabla_6f78 (9 estados). Deja apilado 0xB3F1 como cierre
	xor a			;b2d8   ; indice de enemigo := 0
	ld (0d965h),a		;b2d9
despacha_un_enemigo:		; Cuerpo del bucle: prepara el enemigo, saca su estado del campo 1 y salta por tabla_6f78
	call prepara_enemigo_activo		;b2dc   ; prepara el enemigo activo (IX y DE al registro)
	exx			;b2df   ; al juego de registros alterno
	ld h,d			;b2e0
	ld l,e			;b2e1
	ld b,(hl)			;b2e2   ; B = el campo 0
	inc hl			;b2e3
	ld a,(hl)			;b2e4   ; A = el campo 1
	srl a		;b2e5   ; dos desplazamientos: los bits 2-7 pasan a ser el estado
	srl a		;b2e7
	inc hl			;b2e9
	ld (hl),a			;b2ea   ; guardado en el campo 2
	ld a,b			;b2eb   ; A = el campo 0, que es lo que espera el despacho
	exx			;b2ec
	ld hl,0b3f1h		;b2ed   ; apila 0xB3F1: el cierre de este enemigo
	push hl			;b2f0
	call L_8187		;b2f1   ; salta por tabla_6f78 (9 estados)

; ----------------------------------------------------------------------
; DATOS tabla_de_saltos_b2f4: Tabla de saltos de la despachadora 0x8187 tras
;   el call de 0xB2F1: 9 punteros a rutinas (0xB306, 0xB462, 0xB4AE, 0xB4B8,
;   0xB4EE, 0xB50C, 0xB534, 0xB578, 0xB5D1); es la 0x6F78 del cartucho, con
;   las direcciones de este disco.
;   0xb2f4..0xb306  (18 bytes)
DATA_tabla_de_saltos_b2f4:
	defb 006h,0b3h,062h,0b4h,0aeh,0b4h,0b8h,0b4h,0eeh,0b4h,00ch,0b5h,034h,0b5h,078h,0b5h	; b2f4  ..b.........4.x.
	defb 0d1h,0b5h	; b304

; ======================================================================
; CODIGO 0xb306..0xb3ec  (230 bytes)
; ======================================================================


enemigo_estado_0:		; Estado 0: si el campo 0x11 esta a cero, el enemigo pasa a tipo 7 y recarga ese contador desde la tabla de 0xB3EC con el campo 0x14 como indice
	ld a,(ix+011h)		;b306   ; (IX+0x11), el contador de este estado
	or a			;b309   ; con el contador vivo, sigue en 0xB31E
	jr nz,enemigo_cuenta_atras		;b30a
	ld (ix+000h),007h		;b30c   ; campo 0 := 7
	ld a,(ix+014h)		;b310   ; (IX+0x14) indexa la tabla de recarga
	ld de,0b3ech		;b313   ; DE = la tabla de 0xB3EC
	call suma_a_de		;b316
	ld a,(de)			;b319
	ld (ix+011h),a		;b31a   ; y el contador queda recargado
	ret			;b31d
enemigo_cuenta_atras:		; Cada 16 fotogramas baja en uno el contador de 0x11 del enemigo
	ld a,(0d803h)		;b31e   ; A = contador de fotogramas
	and 00fh		;b321   ; mod 16: uno de cada dieciseis
	jr nz,enemigo_anda_o_cae		;b323
	dec (ix+011h)		;b325   ; el contador del enemigo baja uno
enemigo_anda_o_cae:		; El cuerpo del andar de un enemigo: descarta el retorno apilado, decide su rumbo con 0xB5F4, y luego -si no esta en el modo del bit 4- comprueba el suelo y aplica el movimiento; si no hay suelo, cae
	pop hl			;b328   ; descarta el retorno: el cierre se reapila abajo
	call decide_rumbo_del_enemigo		;b329   ; decide el rumbo del enemigo
	ld hl,0b3f1h		;b32c   ; reapila 0xB3F1, el cierre
	push hl			;b32f
	ld a,(ix+001h)		;b330   ; A = el campo 1
	bit 4,a		;b333   ; bit 4: el modo especial de 0xB43D
	jp nz,enemigo_prueba_avanzar		;b335
	push ix		;b338
	pop hl			;b33a
	inc hl			;b33b   ; HL avanza al campo 1 del registro
	push hl			;b33c
	inc hl			;b33d
	inc hl			;b33e
	call hay_suelo_bajo		;b33f   ; comprueba el suelo bajo el enemigo
	pop hl			;b342
	jp c,enemigo_sin_suelo		;b343   ; sin suelo: a la caida de 0xB48F
	push hl			;b346
	ld a,001h		;b347   ; (0xD94D) := 1: bloquea que el paso diagonal toque el sentido guardado
	ld (0d94dh),a		;b349
	call mueve_registro		;b34c   ; aplica el movimiento pedido
	pop hl			;b34f
	jp z,enemigo_fija_rumbo		;b350   ; con Z se ha movido en diagonal: a 0xB3D0
	call mira_celda_del_registro		;b353   ; mira que hay en la celda hacia la que va
	push af			;b356
	ld a,015h		;b357   ; el campo 0x15 del registro
	call campo_del_enemigo		;b359
	pop af			;b35c
	ld a,(hl)			;b35d   ; A = ese campo
	jr nc,enemigo_agota_contador		;b35e   ; sin C, el camino de 0xB376
	and 0f0h		;b360   ; con C: el nibble alto mas 0x1F
	add a,01fh		;b362
	ld (hl),a			;b364
	cp 0afh		;b365   ; al llegar a 0xAF, el enemigo cambia de estado
	jr nz,enemigo_prueba_dar_la_vuelta		;b367
enemigo_pasa_a_estado_8:		; Deja el enemigo en campo 0 = 8, campo 1 = 4 y el contador 0x11 en 0x22
	ld (ix+000h),008h		;b369   ; campo 0 := 8
	ld (ix+001h),004h		;b36d   ; campo 1 := 4
	ld (ix+011h),022h		;b371   ; y el contador := 0x22
	ret			;b375
enemigo_agota_contador:		; Camino sin C: con el campo en 0xF0 no toca nada, y si no, cada 32 fotogramas lo baja en uno
	cp 0f0h		;b376   ; el valor 0xF0 no se toca
	jr z,enemigo_avanza		;b378
	ld a,(0d803h)		;b37a   ; A = contador de fotogramas
	and 01fh		;b37d   ; mod 32: uno de cada treinta y dos
	jr nz,enemigo_avanza		;b37f
	dec (hl)			;b381   ; el campo baja uno
	jr nz,enemigo_avanza		;b382
enemigo_avanza:		; Coge la velocidad de los campos 7 y 8 del enemigo y avanza su posicion de 24 bits, rematando con el paso de animacion de 0xB3C7
	ld e,(ix+007h)		;b384   ; E = el campo 7, byte bajo de la velocidad
	ld d,(ix+008h)		;b387   ; D = el campo 8, byte alto
	ld a,004h		;b38a   ; el campo 4 del registro
	call campo_del_enemigo		;b38c   ; la preparacion de 0xB570
	call avanza_posicion_24_bits		;b38f   ; avanza la posicion de 24 bits
	call paso_de_animacion_del_enemigo		;b392   ; y el paso de animacion
	ret			;b395
enemigo_prueba_dar_la_vuelta:		; Con el campo anterior a cero, mira la celda con la direccion INVERTIDA: si la encuentra, el enemigo pasa a estado 7 con el contador a 0xFF
	dec hl			;b396
	ld a,(hl)			;b397   ; A = el campo anterior
	or a			;b398
	jr nz,enemigo_da_la_vuelta		;b399   ; distinto de cero: a 0xB3B1
	call campo_3_del_enemigo		;b39b
	dec hl			;b39e
	ld a,(hl)			;b39f
	xor 003h		;b3a0   ; da la vuelta a los dos bits de direccion
	ld b,a			;b3a2
	call mira_celda_con_direccion		;b3a3   ; y mira la celda con esa direccion
	jr nc,enemigo_da_la_vuelta		;b3a6   ; no la encuentra: a 0xB3B1
	ld (ix+011h),0ffh		;b3a8   ; contador 0x11 := 0xFF
	ld (ix+000h),007h		;b3ac   ; campo 0 := 7
	ret			;b3b0
enemigo_da_la_vuelta:		; Si el enemigo no puede avanzar, invierte los bits 2-3 de su campo 1: se da la vuelta
	call campo_3_del_enemigo		;b3b1   ; la preparacion de 0xB56E
	cp 008h		;b3b4   ; por debajo de 8 no comprueba si cabe
	jr c,invierte_rumbo_del_enemigo		;b3b6
	call puede_avanzar		;b3b8   ; comprueba si puede avanzar
	jp c,rumbo_desde_ix		;b3bb   ; puede: sigue de largo
invierte_rumbo_del_enemigo:		; Da la vuelta a los bits 2-3 del campo 1 del enemigo
	ld a,(ix+001h)		;b3be
	xor 00ch		;b3c1   ; los bits 2-3, invertidos
	ld (ix+001h),a		;b3c3   ; guardado
	ret			;b3c6
paso_de_animacion_del_enemigo:		; Cuenta uno en el campo 10 del enemigo y traduce el resultado en pose con la misma rutina que usa el jugador
	ld a,00ah		;b3c7   ; el campo 10 del registro
	call campo_del_enemigo		;b3c9
	inc (hl)			;b3cc   ; cuenta un paso
	jp L_9910		;b3cd   ; y lo traduce en pose
enemigo_fija_rumbo:		; El enemigo se ha movido en diagonal: guarda en el campo 15 el bit de sentido y recompone el campo 1 con 8 o 4, invirtiendo los bits 2-3 si hace falta
	ld a,(ix+001h)		;b3d0   ; A = el campo 1
	rra			;b3d3   ; su bit 0, el sentido
	ld a,c			;b3d4
	ld b,008h		;b3d5   ; por defecto, 8
	jr nc,L_B3DD		;b3d7
	ld b,004h		;b3d9   ; con el otro sentido, 4, y el bit se invierte
	xor 001h		;b3db
L_B3DD:
	and 001h		;b3dd
	ld (ix+00fh),a		;b3df   ; el campo 15 := el bit de sentido
	and a			;b3e2
	ld a,b			;b3e3
	jr z,L_B3E8		;b3e4
	xor 00ch		;b3e6   ; con el bit puesto, los bits 2-3 se invierten
L_B3E8:
	ld (ix+001h),a		;b3e8   ; y el campo 1 queda recompuesto
	ret			;b3eb

; ----------------------------------------------------------------------
; DATOS recarga_del_contador: Los cinco valores (03 03 00 00 03) con que
;   enemigo_estado_0 (0xB313) recarga el contador de 0x11 del enemigo,
;   indexados por su variante (campo 0x14)
;   0xb3ec..0xb3f1  (5 bytes)
DATA_recarga_del_contador:
	defb 003h	; b3ec
	defb 003h	; b3ed
	defb 000h	; b3ee
	defb 000h	; b3ef
	defb 003h	; b3f0

; ======================================================================
; CODIGO 0xb3f1..0xb432  (65 bytes)
; ======================================================================


cierre_del_enemigo:		; La vuelta que apilan 0xB2ED y 0xB32C: el sprite del enemigo activo (IX) en su ranura; si su campo 6 no es el de 0xD93A, fuera (Y 0xE0); si no, su sitio y el patron de patrones_del_enemigo por su campo 0x0B (0x60 mas con el bit 0 del campo 2)
	ld c,(ix+003h)		;b3f1   ; C = su Y (campo 3)
	ld b,(ix+005h)		;b3f4   ; B = su X (campo 5)
	call ranura_de_sprite_del_enemigo		;b3f7   ; HL = su ranura de sprite
	ld a,(0d93ah)		;b3fa   ; el campo 6 contra 0xD93A
	cp (ix+006h)		;b3fd
	jr nz,L_B425		;b400   ; distinto: fuera
	dec c			;b402   ; Y - 2...
	dec c			;b403
	ld a,(ix+00bh)		;b404   ; el campo 0x0B...
	push af			;b407
	rra			;b408
	jr c,patron_del_enemigo		;b409   ; ...con el bit 0, Y - 1
	inc c			;b40b
patron_del_enemigo:		; El patron del enemigo por su campo 0x0B (tabla de 0xB432) y el sprite: Y, X y el patron (0x60 mas con el bit 0 del campo 2)
	pop af			;b40c
	ld de,0b432h		;b40d   ; la tabla de patrones
	call suma_a_de		;b410
	ld a,(de)			;b413   ; D = el patron
	ld d,a			;b414
	ld (hl),c			;b415   ; Y...
	inc hl			;b416
	ld (hl),b			;b417   ; ...X
	inc hl			;b418
	ld a,(ix+002h)		;b419   ; el bit 0 del campo 2...
	rra			;b41c
	ld a,d			;b41d
	jr nc,L_B422		;b41e
	add a,060h		;b420   ; ...0x60 mas
L_B422:
	ld (hl),a			;b422   ; el patron
	jr siguiente_enemigo_a_mover		;b423
L_B425:
	ld (hl),0e0h		;b425   ; fuera de la pantalla
siguiente_enemigo_a_mover:		; Final del bucle de mueve_los_enemigos: sube el indice y repite mientras no llegue al tope de 0xD964
	ld hl,0d965h		;b427   ; HL = 0xD965, el indice de enemigo
	inc (hl)			;b42a   ; sube uno
	ld a,(hl)			;b42b
	dec hl			;b42c
	cp (hl)			;b42d   ; contra el tope de 0xD964
	ret nc			;b42e
	jp despacha_un_enemigo		;b42f   ; mientras queden, otro enemigo

; ----------------------------------------------------------------------
; DATOS patrones_del_enemigo: Los once numeros de patron del enemigo (2C 28 30
;   2C 28 30 28 30 E8 EC D4) que el cierre de 0xB3F1 indexa para dibujar su
;   sprite
;   0xb432..0xb43d  (11 bytes)
DATA_patrones_del_enemigo:
	defb 02ch,028h,030h,02ch,028h,030h,028h,030h,0e8h,0ech,0d4h	; b432  ,(0,(0(0...

; ======================================================================
; CODIGO 0xb43d..0xb4e3  (166 bytes)
; ======================================================================


enemigo_prueba_avanzar:		; Si el campo 3 del enemigo llega a 8 y puede_avanzar lo aprueba, le pone el rumbo nuevo
	call campo_3_del_enemigo		;b43d   ; el campo 3 del enemigo
	ld a,(hl)			;b440
	cp 008h		;b441   ; por debajo de 8 no se comprueba
	ret c			;b443
	call puede_avanzar		;b444   ; mira si cabe por delante
	ret nc			;b447   ; no cabe: se queda como esta
rumbo_desde_ix:		; Deja HL apuntando al registro del enemigo y cae en fija_rumbo_nuevo
	push ix		;b448   ; HL = el registro del enemigo
	pop hl			;b44a
fija_rumbo_nuevo:		; Deja el registro en estado 1, le quita el bit 4 del campo 1, pone el campo 10 en 2 y le carga el guion de movimiento de 0xB8C7
	ld (hl),001h		;b44b   ; campo 0 := 1
	inc hl			;b44d
	res 4,(hl)		;b44e   ; quita el bit 4 del campo 1
	ld a,00ah		;b450
	call suma_a_hl		;b452   ; HL += 10
	ld (hl),002h		;b455   ; ese campo := 2
	inc hl			;b457
	ld de,0b8c7h		;b458   ; DE = el guion de movimiento de 0xB8C7
	ld (hl),e			;b45b   ; byte bajo del puntero al guion
	inc hl			;b45c
	ld (hl),d			;b45d   ; y byte alto
	inc hl			;b45e
	ld (hl),000h		;b45f   ; el campo siguiente, a cero
	ret			;b461
enemigo_sigue_el_guion:		; Estado 1: avanza el guion de movimiento del enemigo, ajusta su campo con 0xB47B y, si decide_si_el_registro_sigue dice que no puede, lo manda a la caida de 0xB4AE
	call campo_3_del_enemigo		;b462   ; el campo 3 del registro
	dec hl			;b465
	push hl			;b466
	push ix		;b467
	call avanza_guion_de_movimiento		;b469   ; avanza un paso del guion de movimiento
	pop ix		;b46c
	pop hl			;b46e
	call ajusta_campo_de_paso		;b46f   ; el ajuste de 0xB47B
	push ix		;b472
	pop hl			;b474
	call decide_si_el_registro_sigue		;b475   ; mira si el enemigo puede seguir
	jr z,enemigo_cae		;b478   ; no puede: a la caida
	ret			;b47a
ajusta_campo_de_paso:		; Compara el campo tres bytes mas alla con 0 o 0xFF segun el bit 0 del primero; si coinciden, sube el campo siguiente y, si no queda a cero, lo baja dos
	ld a,(hl)			;b47b   ; A = el primer campo
	inc hl			;b47c
	inc hl			;b47d
	inc hl			;b47e
	ld b,000h		;b47f   ; B := 0 por defecto
	rra			;b481   ; bit 0 del campo: decide el valor esperado
	jr nc,compara_y_ajusta		;b482
	dec b			;b484   ; con el bit puesto, B := 0xFF
compara_y_ajusta:		; Compara B con el campo y, si coinciden, sube el siguiente y lo baja dos si no ha quedado a cero
	ld a,b			;b485   ; A = el valor esperado
	cp (hl)			;b486   ; contra el campo
	inc hl			;b487
	ret nz			;b488   ; no coinciden: nada que ajustar
	inc (hl)			;b489   ; el campo siguiente sube uno
	and a			;b48a
	ret z			;b48b   ; si queda a cero, se deja
	dec (hl)			;b48c   ; si no, baja dos: queda en -1
	dec (hl)			;b48d
	ret			;b48e
enemigo_sin_suelo:		; El enemigo se ha quedado sin suelo: salvo que su campo 0x14 valga 0 o 3, o su campo 0x10 valga 1, comprueba si puede avanzar y, si puede, le fija el rumbo nuevo; si no, cae
	ld a,(ix+014h)		;b48f   ; (IX+0x14), la variante del enemigo
	and a			;b492
	jr z,enemigo_cae		;b493   ; la variante 0 cae directamente
	cp 003h		;b495
	jr z,enemigo_cae		;b497   ; y la 3 tambien
	ld a,(ix+010h)		;b499   ; (IX+0x10), la distancia al jugador
	cp 001h		;b49c
	jr z,enemigo_cae		;b49e   ; con 1, cae directamente
	call campo_3_del_enemigo		;b4a0
	ld a,(hl)			;b4a3   ; el campo 3 del registro
	cp 008h		;b4a4   ; por debajo de 8 no se comprueba
	jr c,enemigo_cae		;b4a6
	call puede_avanzar		;b4a8   ; mira si cabe por delante
	jp c,rumbo_desde_ix		;b4ab   ; cabe: rumbo nuevo en vez de caida
enemigo_cae:		; El enemigo cae: le da un paso con 0xB8D4
	push ix		;b4ae   ; HL = el registro del enemigo
	pop hl			;b4b0
	call da_un_paso_de_caida		;b4b1   ; el paso de la caida
	jp nc,L_B4E0		;b4b4
	ret			;b4b7
enemigo_estado_3:		; Estado 3: solo con los bits 2-3 del campo 1 puestos; coge de la tabla de 0xB4E9 la mascara de fotogramas que le toca a su variante y avanza un paso alineado
	push ix		;b4b8
	pop hl			;b4ba
	inc hl			;b4bb   ; HL avanza al campo 1
	ld a,(hl)			;b4bc
	and 00ch		;b4bd   ; bits 2-3: sin ellos no se mueve
	ret z			;b4bf
	ld a,(ix+014h)		;b4c0   ; (IX+0x14), la variante del enemigo
	ld de,0b4e9h		;b4c3   ; DE = la tabla de mascaras de 0xB4E9
	call suma_a_de		;b4c6
	ld a,(de)			;b4c9   ; B = la mascara de esta variante
	ld b,a			;b4ca
	ld a,001h		;b4cb
	ld (0d85fh),a		;b4cd   ; (0xD85F) := 1, dos veces seguidas
	ld (0d85fh),a		;b4d0
	call avanza_registro_alineado		;b4d3   ; el paso alineado
	jr z,L_B4DC		;b4d6
	call paso_de_animacion_del_enemigo		;b4d8   ; se ha movido: solo la animacion
	ret			;b4db
L_B4DC:
	ld (ix+011h),000h		;b4dc
L_B4E0:
	xor a			;b4e0
	jr $+4		;b4e1

; ----------------------------------------------------------------------
; DATOS ld_a_3_b4e3: ld a,3 que el trazado no alcanza.
;   0xb4e3..0xb4e5  (2 bytes)
DATA_ld_a_3_b4e3:
	defb 03eh,003h	; b4e3

; ======================================================================
; CODIGO 0xb4e5..0xb4e9  (4 bytes)
; ======================================================================


L_B4E5:
	ld (ix+000h),a		;b4e5
	ret			;b4e8

; ----------------------------------------------------------------------
; DATOS mascaras_de_fotograma: Las cinco mascaras de fotograma del estado 3,
;   una por variante de enemigo: enemigo_estado_3 (0xB4C3) las indexa con el
;   campo 0x14 y avanza_registro_alineado las usa con `and (0xD803)` para
;   mover cada variante a un ritmo distinto
;   0xb4e9..0xb4ee  (5 bytes)
DATA_mascaras_de_fotograma:
	defb 003h	; b4e9
	defb 000h	; b4ea
	defb 001h	; b4eb
	defb 000h	; b4ec
	defb 003h	; b4ed

; ======================================================================
; CODIGO 0xb4ee..0xb8c6  (984 bytes)
; ======================================================================


enemigo_estado_4:		; Estado 4: cada dos fotogramas baja el contador de 0x11 y, al agotarse, sube el estado, recarga el contador a 0x82 y suena el efecto 0x87
	pop hl			;b4ee   ; descarta el retorno apilado: se cierra a mano
	ld a,(0d803h)		;b4ef   ; A = contador de fotogramas
	and 001h		;b4f2   ; mod 2: uno de cada dos
	jp nz,siguiente_enemigo_a_mover		;b4f4
	dec (ix+011h)		;b4f7   ; el contador del enemigo baja uno
	jp nz,siguiente_enemigo_a_mover		;b4fa
	inc (ix+000h)		;b4fd   ; agotado: el estado sube uno
	ld (ix+011h),082h		;b500   ; y el contador se recarga a 0x82
	ld a,087h		;b504   ; efecto de sonido 0x87
	call reproduce_efecto		;b506
	jp siguiente_enemigo_a_mover		;b509
enemigo_estado_5:		; Estado 5: deja el campo 1 en 8 y cuenta atras el contador de 0x11; mientras vale 7 o mas alterna cada 32 fotogramas la pose entre 8 y 9, y al agotarse remata por 0xB4E0
	ld (ix+001h),008h		;b50c   ; campo 1 := 8
	dec (ix+011h)		;b510   ; el contador baja uno
	jp z,L_B52C		;b513   ; agotado: al remate
	ld a,(ix+011h)		;b516
	cp 007h		;b519   ; por debajo de 7, otro camino
	jr c,L_B52F		;b51b
	ld b,a			;b51d
	and 01fh		;b51e   ; mod 32: uno de cada treinta y dos
	ret nz			;b520
	bit 5,b		;b521   ; bit 5 del contador: alterna la pose
	ld a,008h		;b523   ; pose 8...
	jr z,L_B528		;b525
	inc a			;b527   ; ...o 9
L_B528:
	ld (ix+00bh),a		;b528   ; guardada en el campo 11
	ret			;b52b
L_B52C:
	call L_B4E0		;b52c
L_B52F:
	ld (ix+00bh),002h		;b52f
	ret			;b533
enemigo_estado_6:		; Estado 6: campo 1 en 8, cuenta atras el contador de 0x11 con la pose 10 cada 32 fotogramas, y al agotarse aparca el enemigo y pasa al siguiente
	ld (ix+001h),008h		;b534   ; campo 1 := 8
	dec (ix+011h)		;b538   ; el contador baja uno
	ld a,(ix+011h)		;b53b
	ld b,a			;b53e
	jr z,L_B54A		;b53f   ; agotado: aparca el enemigo
	and 01fh		;b541   ; mod 32: uno de cada treinta y dos
	ret nz			;b543
	ld a,00ah		;b544   ; pose 10
	ld (ix+00bh),a		;b546   ; guardada en el campo 11
	ret			;b549
L_B54A:
	call aparca_al_enemigo		;b54a   ; aparca el enemigo
	pop hl			;b54d   ; y descarta el retorno para pasar al siguiente
	jp siguiente_enemigo_a_mover		;b54e
aparca_al_enemigo:		; Aparca el sprite del enemigo fuera de pantalla (Y = 0xE0), lo deja en estado 4 con el contador en 0x80 y la pose 9
	call ranura_de_sprite_del_enemigo		;b551   ; la ranura de sprite de este enemigo
	ld (hl),0e0h		;b554   ; Y := 0xE0: fuera de pantalla
	ld (ix+000h),004h		;b556   ; campo 0 := 4
	ld (ix+011h),080h		;b55a   ; contador := 0x80
	ld (ix+00bh),009h		;b55e   ; pose := 9
	ret			;b562
ranura_de_sprite_del_enemigo:		; Devuelve en HL la entrada del buffer de sprites que le toca al enemigo activo: 0xD8C8 + 4*indice
	ld a,(0d965h)		;b563   ; A = el indice del enemigo activo
	ld hl,0d8c8h		;b566   ; HL = 0xD8C8, la base de las ranuras de enemigo
ranura_de_sprite:		; Suma a HL cuatro veces A: la entrada numero A del buffer de sprites que empiece donde diga el llamador
	add a,a			;b569   ; A = 2*indice
	add a,a			;b56a   ; A = 4*indice: cuatro bytes por entrada
	jp suma_a_hl		;b56b   ; HL += eso, y vuelve al llamador
campo_3_del_enemigo:		; Devuelve en HL el campo 3 del enemigo activo, el que se usa para las comprobaciones de avance
	ld a,003h		;b56e   ; A := 3, el campo del avance
campo_del_enemigo:		; Devuelve en HL el campo A del enemigo activo, partiendo del puntero que prepara_enemigo dejo en 0xD962
	ld hl,(0d962h)		;b570   ; HL = (0xD962), el registro del enemigo activo
	call suma_a_hl		;b573   ; HL += el numero de campo
	ld a,(hl)			;b576
	ret			;b577
enemigo_estado_7:		; Estado 7: con el contador de 0x11 vivo deja la pose 2 y el campo 2 con los dos bits bajos del contador, y cada 32 fotogramas lo baja; con el contador a cero, o a 0xE0, cambia de rumbo
	ld a,(ix+011h)		;b578   ; (IX+0x11), el contador
	or a			;b57b   ; a cero: al camino de 0xB595
	jr z,enemigo_vuelve_al_estado_0		;b57c
	cp 0e0h		;b57e   ; el valor 0xE0 tiene su propio camino
	jr z,enemigo_da_media_vuelta		;b580
	ld (ix+00bh),002h		;b582   ; pose := 2
	and 003h		;b586   ; los dos bits bajos del contador
	ld (ix+002h),a		;b588   ; guardados en el campo 2
	ld a,(0d803h)		;b58b   ; A = contador de fotogramas
	and 01fh		;b58e   ; mod 32: uno de cada treinta y dos
	ret nz			;b590
	dec (ix+011h)		;b591   ; el contador baja uno
	ret nz			;b594
enemigo_vuelve_al_estado_0:		; Rehace el rumbo del enemigo y lo devuelve al estado 0
	call rehace_rumbo_del_enemigo		;b595   ; rehace el rumbo
	ld (ix+000h),000h		;b598   ; campo 0 := 0
	ret			;b59c
enemigo_da_media_vuelta:		; El contador vale 0xE0: invierte los bits 2-3 del campo 1, guarda el rumbo en el campo 2 y mira dos celdas (a 0xFC y a 0x10FC) para decidir si sigue o cambia de estado
	ld a,(ix+001h)		;b59d
	xor 00ch		;b5a0   ; los bits 2-3, invertidos
	ld (ix+001h),a		;b5a2
	rra			;b5a5   ; dos rra y &3: el rumbo baja a los bits 0-1
	rra			;b5a6
	and 003h		;b5a7
	ld (ix+002h),a		;b5a9   ; guardado en el campo 2
	call campo_3_del_enemigo		;b5ac
	ld bc,000fch		;b5af   ; BC = 0x00FC: cuatro pixeles por encima
	call lee_celda_de_sala		;b5b2   ; lee esa celda
	ld b,a			;b5b5
	and 0f0h		;b5b6
	cp 010h		;b5b8   ; el tipo 0x1x: sigue por 0xB43D
	jp nz,enemigo_prueba_avanzar		;b5ba
	call campo_3_del_enemigo		;b5bd
	ld bc,010fch		;b5c0   ; BC = 0x10FC: dieciseis pixeles a un lado
	call lee_celda_de_sala		;b5c3   ; y lee tambien esa
	ld b,a			;b5c6
	and 0f0h		;b5c7
	cp 010h		;b5c9
	jp nz,enemigo_prueba_avanzar		;b5cb
	jp enemigo_pasa_a_estado_8		;b5ce
enemigo_estado_8:		; Estado 8: campo 1 en 8, cuenta atras el contador con la pose 10 cada 32 fotogramas, y al agotarse aparca el enemigo, lo recarga a 0xFF, lo vuelve a preparar de cero y pasa al siguiente
	ld (ix+001h),008h		;b5d1   ; campo 1 := 8
	dec (ix+011h)		;b5d5   ; el contador baja uno
	ld a,(ix+011h)		;b5d8
	ld b,a			;b5db
	jr z,L_B5E6		;b5dc   ; agotado: al remate
	and 01fh		;b5de   ; mod 32: uno de cada treinta y dos
	ret nz			;b5e0
	ld (ix+00bh),00ah		;b5e1   ; pose 10
	ret			;b5e5
L_B5E6:
	call aparca_al_enemigo		;b5e6   ; aparca el enemigo
	ld (ix+011h),0ffh		;b5e9   ; contador := 0xFF
	call prepara_un_enemigo		;b5ed   ; y lo vuelve a preparar de cero
	pop hl			;b5f0   ; descarta el retorno y pasa al siguiente
	jp siguiente_enemigo_a_mover		;b5f1
decide_rumbo_del_enemigo:		; Decide hacia donde va el enemigo comparando su posicion con la del jugador: si estan en la misma pantalla mira la X, y si no, mira si la diferencia de pantallas y la franja de 0x50-0xB0 lo justifican; el resultado (4 u 8) va al campo 1
	exx			;b5f4   ; al juego de registros alterno
	ld hl,00006h		;b5f5   ; HL = DE + 6: el campo 6 del enemigo, su byte alto de X
	add hl,de			;b5f8
	ld a,(0d93ah)		;b5f9   ; A = el byte alto de la X del jugador
	ld b,(hl)			;b5fc   ; B = el del enemigo
	cp (hl)			;b5fd   ; misma pantalla: no hay nada que decidir aqui
	jr z,sin_cambio_de_rumbo		;b5fe
	dec hl			;b600   ; HL-1: la X baja del enemigo
	ld a,(hl)			;b601
	ld c,050h		;b602   ; C := 0x50, el borde de la franja
	cp c			;b604   ; por debajo de 0x50: a 0xB60E
	jr c,compara_pantallas		;b605
	ld c,0b0h		;b607   ; C := 0xB0, el otro borde
	cp c			;b609
	jr c,sin_cambio_de_rumbo		;b60a   ; dentro de la franja: no se decide nada
	inc b			;b60c   ; B += 2: dos pantallas mas alla
	inc b			;b60d
compara_pantallas:		; Ajusta la cuenta de pantallas y compara con la del jugador; si no cuadra, no se cambia el rumbo
	dec b			;b60e   ; B -= 1
	ld a,(0d93ah)		;b60f   ; A = la pantalla del jugador
	cp b			;b612   ; no cuadra: no se cambia el rumbo
	jr nz,sin_cambio_de_rumbo		;b613
	xor a			;b615   ; C = -C: el borde, cambiado de signo
	sub c			;b616
	ld c,a			;b617
	cp 050h		;b618   ; el borde 0x50 tiene su propio camino
	ld a,(0d939h)		;b61a   ; A = la X baja del jugador
	jr z,compara_con_el_otro_borde		;b61d
	cp c			;b61f   ; por debajo del borde: no se cambia el rumbo
	jr c,sin_cambio_de_rumbo		;b620
fija_rumbo_por_pantalla:		; Compara la pantalla del jugador con el campo siguiente del enemigo y deja el rumbo en 8 o en 4
	inc hl			;b622
	ld a,(0d93ah)		;b623   ; A = la pantalla del jugador
	cp (hl)			;b626   ; contra el campo siguiente del enemigo
	ld a,008h		;b627   ; rumbo 8 por defecto
	jr c,guarda_rumbo		;b629
	ld a,004h		;b62b   ; o rumbo 4 si el jugador queda al otro lado
guarda_rumbo:		; Guarda el rumbo en el campo 1 del enemigo y vuelve al juego de registros normal
	ld h,d			;b62d   ; HL = DE, el registro del enemigo
	ld l,e			;b62e
	inc hl			;b62f   ; HL avanza al campo 1
	ld (hl),a			;b630   ; el rumbo, guardado
	exx			;b631   ; de vuelta al juego de registros normal
	ret			;b632
compara_con_el_otro_borde:		; Con el borde 0x50: solo cambia el rumbo si la X del jugador queda por debajo
	cp c			;b633   ; contra el borde
	jr c,fija_rumbo_por_pantalla		;b634
sin_cambio_de_rumbo:		; Vuelve al juego de registros normal sin tocar el rumbo
	exx			;b636   ; de vuelta al juego de registros normal
	ret			;b637
rehace_rumbo_del_enemigo:		; Recalcula el rumbo del enemigo: contador 0x11 a 5, rastrea el camino, clasifica la distancia al jugador y reparte segun salga 0, 1 o 2
	ld a,005h		;b638   ; contador := 5
	ld (ix+011h),a		;b63a
	call busca_camino		;b63d   ; rastrea los caminos posibles
	call clasifica_distancia_al_jugador		;b640   ; y clasifica la distancia al jugador
	and a			;b643
	jr z,rumbo_hacia_el_jugador		;b644   ; distancia 0: el camino de 0xB64C
	dec a			;b646
	jr z,L_B692		;b647   ; distancia 1: el de 0xB692
	dec a			;b649
	jr z,lee_camino_encontrado		;b64a   ; distancia 2: lee el camino encontrado
rumbo_hacia_el_jugador:		; Compara pantalla y X con las del jugador y deja el rumbo en 8
	ld a,(0d93ah)		;b64c   ; A = la pantalla del jugador
	cp (ix+006h)		;b64f   ; contra la del enemigo
	jr nz,L_B65A		;b652
	ld a,(0d939h)		;b654   ; A = la X del jugador
	cp (ix+005h)		;b657   ; contra la del enemigo
L_B65A:
	ld a,008h		;b65a   ; rumbo 8
	jr nc,recorre_hasta_el_jugador		;b65c
	ld a,004h		;b65e
recorre_hasta_el_jugador:		; Guarda el rumbo en el campo 1 y recorre hasta 32 celdas del buffer de sala desde el enemigo hacia el jugador, parando al llegar a su celda o al topar con una del tipo 0x1x
	ld (ix+001h),a		;b660   ; el rumbo, guardado en el campo 1
	ld c,a			;b663   ; C lo conserva: decide el sentido del recorrido
	ld hl,0d937h		;b664   ; HL = 0xD937, la posicion del jugador
	call lee_celda_propia		;b667   ; su celda de sala
	ex de,hl			;b66a
	call campo_3_del_enemigo		;b66b   ; el campo 3 del enemigo
	call lee_celda_propia		;b66e   ; y su celda de sala
	ld b,020h		;b671   ; B = 32 celdas como mucho
una_celda_del_recorrido:		; Una celda del recorrido: para si es la del jugador o si es del tipo 0x1x, y si no avanza segun el bit 2 del rumbo
	and a			;b673
	push hl			;b674
	sbc hl,de		;b675   ; la resta: cero si ya es la celda del jugador
	pop hl			;b677
	ret z			;b678   ; llegado: se acabo
	ld a,(hl)			;b679   ; A = la celda
	and 0f0h		;b67a
	cp 010h		;b67c   ; tipo 0x1x: pared, se acabo
	jr z,L_B68A		;b67e
	dec hl			;b680
	bit 2,c		;b681   ; bit 2 del rumbo: hacia que lado avanza
	jr nz,L_B687		;b683
	inc hl			;b685
	inc hl			;b686
L_B687:
	djnz una_celda_del_recorrido		;b687   ; hasta 32 celdas
	ret			;b689
L_B68A:
	ld a,i		;b68a
	rra			;b68c
	or c			;b68d
	rra			;b68e
	call c,lee_camino_encontrado		;b68f
L_B692:
	ld hl,0d968h		;b692
	ld a,(hl)			;b695
	and a			;b696
guarda_en_campo_1:		; Guarda A en (IX+1) salvo que valga cero
	ret z			;b697
	ld (ix+001h),a		;b698   ; (IX+1) := A
	ret			;b69b
lee_camino_encontrado:		; Deja en (IX+1) el resultado del rastreo de 0xD966
	ld hl,0d966h		;b69c   ; HL = 0xD966, el byte de resultado del rastreo
	ld a,(hl)			;b69f   ; A = ese byte
	and a			;b6a0
	jr guarda_en_campo_1		;b6a1
clasifica_distancia_al_jugador:		; Deja en (IX+0x10) un numero de 0 a 2 segun lo lejos que este el enemigo del jugador en la coordenada que prepara 0xB56E: 0 si esta dentro de una ventana de 0x12 pixeles, 1 o 2 segun de que lado quede
	ld b,000h		;b6a3   ; B := 0, el valor por defecto
	ld de,0d937h		;b6a5   ; DE = 0xD937, la posicion del jugador
	call campo_3_del_enemigo		;b6a8   ; la preparacion de 0xB56E, que deja HL en la del enemigo
	ld a,(0d934h)		;b6ab   ; A = el estado del jugador
	cp 003h		;b6ae   ; en el estado 3 se salta la ventana
	jr z,decide_lado		;b6b0
	ld a,(de)			;b6b2   ; A = la coordenada del jugador
	sub (hl)			;b6b3   ; menos la del enemigo: la distancia
	ld c,a			;b6b4
	sub 00ah		;b6b5   ; la ventana: entre -0x0A y +0x08
	add a,012h		;b6b7
	jr c,L_B6C1		;b6b9   ; dentro de la ventana: se queda en 0
decide_lado:		; Fuera de la ventana: 1 si el jugador queda a un lado, 2 si queda al otro
	inc b			;b6bb   ; B := 1
	ld a,(de)			;b6bc   ; la resta otra vez, ahora solo por el signo
	sub (hl)			;b6bd
	jr nc,L_B6C1		;b6be
	inc b			;b6c0   ; sin acarreo se queda en 1; con acarreo, B := 2
L_B6C1:
	ld a,b			;b6c1
	ld (ix+010h),a		;b6c2   ; (IX+0x10) := el resultado
	ret			;b6c5
busca_camino:		; Pone a cero los cuatro bytes de 0xD966 y lanza dos pasadas del rastreo de celdas: una con la direccion tal cual y otra con los bits 2-3 invertidos, para mirar hacia los dos lados
	ld b,004h		;b6c6   ; B = 4 bytes a borrar
	ld hl,0d966h		;b6c8   ; HL = 0xD966, el bloque de resultado del rastreo
borra_resultado:		; Pone a cero los cuatro bytes del bloque de resultado
	ld (hl),000h		;b6cb   ; un byte a cero
	inc hl			;b6cd   ; la direccion siguiente
	djnz borra_resultado		;b6ce   ; hasta los cuatro bytes
	push ix		;b6d0   ; HL = el registro del enemigo
	pop hl			;b6d2
	inc hl			;b6d3   ; HL avanza al campo 1
	ex af,af'			;b6d4   ; al juego alterno de A: el byte de direccion se conserva entre las dos pasadas
	ld a,(hl)			;b6d5   ; A' = el byte de direccion
	ex af,af'			;b6d6
	inc hl			;b6d7   ; HL avanza a la posicion
	inc hl			;b6d8
	push hl			;b6d9
	call rastrea_un_lado		;b6da   ; la primera pasada, con la direccion tal cual
	pop hl			;b6dd
	ex af,af'			;b6de
	xor 00ch		;b6df   ; invierte los bits 2-3 de la direccion: la segunda pasada mira al otro lado
	ex af,af'			;b6e1
rastrea_un_lado:		; Una pasada del rastreo: lee la celda ocho pixeles a un lado y baja por la columna clasificando lo que encuentra
	call campo_3_del_enemigo		;b6e2   ; la preparacion de 0xB56E
	ld bc,00008h		;b6e5   ; BC = 0x0808: ocho pixeles a un lado y ocho de altura
	ld b,c			;b6e8
	call lee_celda_de_sala		;b6e9   ; lee esa celda
	ex af,af'			;b6ec
	dec hl			;b6ed
	bit 2,a		;b6ee   ; bit 2 del byte de direccion guardado: elige columna
	jr nz,L_B6F4		;b6f0
	inc hl			;b6f2
	inc hl			;b6f3
L_B6F4:
	ex af,af'			;b6f4
	ld b,000h		;b6f5   ; B := 0, el contador de filas rastreadas
baja_una_fila:		; Cada vuelta del rastreo: ajusta la columna segun el bit 2 y clasifica la celda -0x1x corta el rastreo, 0x2x y 0x3x (menos el 0x30 exacto) anotan un camino del tipo 1
	ex af,af'			;b6f7
	dec hl			;b6f8
	bit 2,a		;b6f9   ; bit 2 del byte de direccion: la columna de esta pasada
	jr nz,L_B6FF		;b6fb
	inc hl			;b6fd
	inc hl			;b6fe
L_B6FF:
	ex af,af'			;b6ff
	ld a,(hl)			;b700   ; A = la celda
	and 0f0h		;b701
	cp 010h		;b703   ; tipo 0x1x: pared, se acaba el rastreo
	ret z			;b705
	cp 020h		;b706   ; tipo 0x2x: camino
	jr z,anota_camino_tipo_1		;b708
	cp 030h		;b70a   ; tipo 0x3x: tambien, salvo el 0x30 exacto
	jr nz,mira_fila_de_abajo		;b70c
	ld a,(hl)			;b70e
	cp 030h		;b70f
	jr z,mira_fila_de_abajo		;b711
anota_camino_tipo_1:		; Anota en 0xD967 un camino del tipo 1 a la distancia B
	ld c,001h		;b713   ; C := 1, el tipo de camino
	ld de,0d967h		;b715   ; DE = 0xD967, donde se anota
	call anota_camino		;b718
mira_fila_de_abajo:		; Mira la celda de la fila siguiente (HL += 0x60 = 96): si tiene nibble alto y su nibble bajo llega a 5, anota un camino del tipo 2, y repite hasta cinco filas
	push hl			;b71b
	ld a,060h		;b71c   ; HL += 0x60 = 96: la fila de abajo
	call suma_a_hl		;b71e
	ld a,(hl)			;b721   ; A = esa celda; C se la queda
	ld c,a			;b722
	pop hl			;b723
	and 0f0h		;b724
	jr z,anota_camino_tipo_2		;b726   ; nibble alto a cero: camino del tipo 2 directo
	ld a,c			;b728
	and 00fh		;b729   ; nibble bajo, comparado con 5
	cp 005h		;b72b
	call nc,anota_camino_tipo_2		;b72d   ; de 5 en adelante, tambien camino del tipo 2
	inc b			;b730   ; una fila mas rastreada
	ld a,005h		;b731   ; hasta cinco filas
	cp b			;b733
	jr nz,baja_una_fila		;b734
	ret			;b736
anota_camino_tipo_2:		; Anota en 0xD969 un camino del tipo 2
	ld c,002h		;b737   ; C := 2, el tipo de camino
	ld de,0d969h		;b739   ; DE = 0xD969, donde se anota
anota_camino:		; Guarda la distancia B en (DE) solo si es MENOR que la anotada antes, y mete el tipo C en los dos bits bajos del byte anterior: se queda con el camino mas corto de los encontrados
	ld a,(de)			;b73c   ; A = la distancia anotada antes
	cp b			;b73d   ; si la de ahora no es menor, no se cambia nada
	ret nc			;b73e
	ld a,b			;b73f
	ld (de),a			;b740   ; la distancia nueva, que es mejor
	dec de			;b741   ; DE-1: el byte del tipo
	ex af,af'			;b742
	push af			;b743
	and 0fch		;b744   ; conserva los seis bits altos y mete el tipo en los dos bajos
	or c			;b746
	ld (de),a			;b747
	pop af			;b748
	ex af,af'			;b749
	ret			;b74a
prepara_enemigo_activo:		; Prepara el enemigo cuyo indice esta en 0xD965
	ld hl,0d965h		;b74b   ; HL = 0xD965, el indice del enemigo activo
	ld a,(hl)			;b74e   ; A = ese indice
prepara_enemigo:		; Deja preparado el enemigo numero A: calcula 0xD96A + 22*A, guarda el puntero en 0xD962 y lo deja tambien en IX y en DE. El paso 22 sale de la cadena 2a-6a-22a con B llevando las potencias de dos
	ld b,a			;b74f   ; B = a
	sla b		;b750   ; B = 2a
	ld a,b			;b752   ; A = 2a
	sla b		;b753   ; B = 4a
	add a,b			;b755   ; A = 6a
	sla b		;b756   ; B = 8a
	sla b		;b758   ; B = 16a
	add a,b			;b75a   ; A = 22a: el paso de esta lista
	exx			;b75b   ; al juego de registros alterno: HL y DE de aqui son de trabajo
	ld hl,0d96ah		;b75c   ; HL = 0xD96A, la base de la lista de enemigos
	call suma_a_hl		;b75f   ; HL += 22*A
	push hl			;b762
	ld (0d962h),hl		;b763   ; el puntero queda en 0xD962, donde lo esperan los llamadores
	pop ix		;b766   ; y tambien en IX, que es como lo indexan las rutinas de 0x74xx
	ex de,hl			;b768   ; y en DE
	exx			;b769
	ret			;b76a
avanza_al_jugador:		; Avanza la posicion del jugador con su propia velocidad: HL = 0xD938 (el par fraccion+pixel bajo de la X) y DE = (0xD93B), la velocidad
	ld hl,0d938h		;b76b   ; HL = 0xD938, el byte de menos peso de la X de 24 bits
	ld de,(0d93bh)		;b76e   ; DE = (0xD93B), la velocidad de 16 bits
avanza_posicion_24_bits:		; Suma la velocidad DE a la posicion de 24 bits que empieza en (HL): los dos bytes bajos con add hl,de y el tercero -que es (IX+2)- con adc, propagando el acarreo. Si el bit 0 de (IX-2) esta puesto, niega antes la velocidad entera (complemento a dos de DE y complemento de C), que es como el mismo codigo sirve para ir a los dos lados
	push ix		;b772
	push hl			;b774   ; dos copias de HL: una para leer la posicion y otra para escribirla
	push hl			;b775
	ld a,(hl)			;b776   ; HL = la posicion de 16 bits que hay en (HL)
	inc hl			;b777
	ld h,(hl)			;b778
	ld l,a			;b779
	pop ix		;b77a   ; IX = el puntero original: los campos vecinos se indexan desde el
	ld b,(ix+002h)		;b77c   ; B = (IX+2), el byte de mas peso de la posicion
	ld c,(ix+005h)		;b77f   ; C = (IX+5), la extension de signo de la velocidad
	ld a,(ix-002h)		;b782   ; (IX-2): el byte de direccion, 0xD936 para el jugador
	rra			;b785   ; su bit 0 decide el sentido
	jr nc,L_B792		;b786
	ld a,c			;b788   ; niega C, D y E: el complemento a dos de la velocidad entera
	cpl			;b789
	ld c,a			;b78a
	ld a,d			;b78b
	cpl			;b78c
	ld d,a			;b78d
	ld a,e			;b78e
	cpl			;b78f
	ld e,a			;b790
	inc de			;b791
L_B792:
	add hl,de			;b792   ; los dos bytes bajos de la posicion
	ld a,b			;b793
	adc a,c			;b794   ; y el tercero con el acarreo: los 24 bits completos
	ld b,a			;b795
	ld a,(ix+001h)		;b796
	ex de,hl			;b799
	pop hl			;b79a
	ld (hl),e			;b79b   ; guarda la posicion nueva donde estaba
	inc hl			;b79c
	ld (hl),d			;b79d
	ld (ix+002h),b		;b79e   ; y el byte de mas peso en su campo
	pop ix		;b7a1
	ret			;b7a3
puede_avanzar:		; Decide si un registro puede seguir avanzando: si el campo dos bytes antes vale 0x10, basta la comprobacion de 0xB7DA; si no, ademas sondea tres alturas (0x04, y luego 0x08 menos) a 3 o 12 pixeles a un lado segun la direccion
	push hl			;b7a4
	dec hl			;b7a5   ; HL-2: el campo que decide el modo de comprobacion
	dec hl			;b7a6
	ld a,(hl)			;b7a7
	pop hl			;b7a8
	cp 010h		;b7a9   ; con 0x10, solo hace falta la comprobacion basica
	jr z,sonda_basica		;b7ab
	call sonda_basica		;b7ad   ; la comprobacion basica; NC = no se puede
	ret nc			;b7b0
	dec hl			;b7b1   ; HL-1: el byte de direccion
	ld a,(hl)			;b7b2
	inc hl			;b7b3
	ld bc,00304h		;b7b4   ; BC = 0x0304: tres pixeles a un lado, cuatro de altura
	rr a		;b7b7   ; bit 0 de la direccion
	jr c,sondea_a_tres_alturas		;b7b9
	ld b,00ch		;b7bb   ; al otro lado, doce pixeles
sondea_a_tres_alturas:		; Sonda la celda (B,C) y, segun salga, baja ocho pixeles y vuelve a sondear una o dos veces mas: es la comprobacion de que cabe un cuerpo de tres celdas de alto
	push bc			;b7bd
	call sondea_una_celda		;b7be   ; la primera sonda
	pop bc			;b7c1
	jr z,sondea_dos_mas_abajo		;b7c2   ; con Z (hay algo), a la cadena de abajo
	call sonda_ocho_mas_abajo		;b7c4   ; sin Z: una sonda ocho pixeles mas abajo
	ret z			;b7c7   ; si esa da Z, no se puede
	scf			;b7c8   ; se puede: devuelve C
	ret			;b7c9
sondea_dos_mas_abajo:		; Con la primera sonda ocupada: prueba dos alturas mas (ocho pixeles cada vez) y una ultima a ocho pixeles al lado
	call sonda_ocho_mas_abajo		;b7ca   ; ocho pixeles mas abajo
	ret z			;b7cd   ; ocupada: no se puede
	call sonda_ocho_mas_abajo		;b7ce   ; y ocho mas
	ret z			;b7d1   ; ocupada: no se puede
	ld b,008h		;b7d2   ; B = 8: la ultima sonda, ocho pixeles al lado
	call sondea_una_celda		;b7d4
	ret z			;b7d7   ; ocupada: no se puede
	scf			;b7d8   ; libre: devuelve C, se puede avanzar
	ret			;b7d9
sonda_basica:		; Prueba las dos celdas a 4 y a 10 pixeles a los lados y dos por encima (0xFE): devuelve Z si cualquiera de las dos esta ocupada, y C si las dos estan libres
	ld bc,004feh		;b7da   ; BC = 0x04FE: cuatro pixeles a un lado, dos por encima
	call sondea_una_celda		;b7dd   ; ocupada: devuelve Z
	ret z			;b7e0
	ld bc,00afeh		;b7e1   ; BC = 0x0AFE: diez pixeles al otro lado, la misma altura
	call sondea_una_celda		;b7e4
	ret z			;b7e7   ; ocupada: devuelve Z
	scf			;b7e8   ; las dos libres: devuelve C
	ret			;b7e9
sonda_ocho_mas_abajo:		; Baja ocho pixeles el ajuste de altura y repite la sonda, conservando BC para la vuelta siguiente
	ld a,c			;b7ea   ; C -= 8: ocho pixeles mas abajo
	sub 008h		;b7eb
	ld c,a			;b7ed
	push bc			;b7ee
	call sondea_una_celda		;b7ef   ; y sondea ahi
	pop bc			;b7f2
	ret			;b7f3
decide_si_el_registro_sigue:		; Decide si un registro puede seguir su movimiento: cuando 0xD943 vale 0x10 y la X esta en la posicion 4 de la celda, sondea tres alturas (0x00, 0x08, 0x0E) y, si todas estan ocupadas, alinea la X a multiplo de 8 y devuelve Z; si no, mira ademas 0xE14 y el hueco de delante
	inc hl			;b7f4
	ld a,(0d943h)		;b7f5   ; A = (0xD943), el sentido guardado del escalon
	cp 010h		;b7f8   ; con 0x10 se salta la comprobacion fina
	inc hl			;b7fa
	ld d,(hl)			;b7fb   ; D = el byte de direccion del registro
	inc hl			;b7fc
	jr z,mira_hueco_y_pies		;b7fd
	ld a,(ix+005h)		;b7ff   ; (IX+5), la X del registro
	and 007h		;b802   ; X mod 8, que aqui tiene que valer 4
	cp 004h		;b804
	jr nz,mira_hueco_y_pies		;b806
	ld a,d			;b808   ; bit 0 de la direccion
	rra			;b809
	ld bc,00300h		;b80a   ; BC = 0x0300: tres pixeles a un lado, sin ajuste de altura
	jr c,L_B811		;b80d
	ld b,00ch		;b80f   ; al otro lado, doce pixeles
L_B811:
	push de			;b811
	call sondea_una_celda		;b812   ; la primera sonda
	pop de			;b815
	jr z,sonda_altura_alta		;b816   ; libre: a la comprobacion de 0xB852
sonda_altura_media:		; Segunda y tercera sondas del registro, a 0x08 y a 0x0E de altura
	ld a,d			;b818
	ld bc,00308h		;b819   ; BC = 0x0308: ocho pixeles de altura
	rra			;b81c   ; bit 0 de la direccion
	jr c,L_B821		;b81d
	ld b,00ch		;b81f   ; al otro lado, doce pixeles
L_B821:
	push de			;b821
	call sondea_una_celda		;b822   ; la segunda sonda
	pop de			;b825
	jr z,para_el_registro		;b826   ; ocupada: se para
	ld a,d			;b828
	rra			;b829
	ld bc,0030eh		;b82a   ; BC = 0x030E: catorce pixeles de altura
	jr c,L_B831		;b82d
	ld b,00ch		;b82f
L_B831:
	call sondea_una_celda		;b831   ; la tercera sonda
	jr z,para_el_registro		;b834   ; ocupada: se para
mira_hueco_y_pies:		; Con el campo 0x0E del registro puesto, mira si hay hueco delante y, si lo hay, comprueba tambien los pies antes de dejarlo seguir
	ld a,(ix+00eh)		;b836   ; (IX+0x0E), el campo que habilita esta comprobacion
	and a			;b839
	jr z,el_registro_sigue		;b83a   ; a cero: el registro sigue sin mas
	call hay_hueco_delante		;b83c   ; mira si hay hueco delante
	jp c,comprueba_los_pies		;b83f   ; con C: comprueba tambien los pies
para_el_registro:		; Alinea a multiplo de 8 la X del registro y devuelve Z: el registro no puede seguir
	ld a,(hl)			;b842   ; A = la X del registro
	and 0f8h		;b843   ; alineada a multiplo de 8
	ld (hl),a			;b845
	xor a			;b846   ; devuelve Z: parado
	and a			;b847
	ret			;b848
comprueba_los_pies:		; Con hueco delante, todavia se para si las sondas de los pies encuentran suelo
	call sondea_los_dos_pies		;b849   ; las dos sondas de los pies
	jr z,para_el_registro		;b84c   ; con suelo: se para igual
el_registro_sigue:		; Devuelve NZ: el registro puede seguir avanzando
	xor a			;b84e   ; devuelve NZ: puede seguir
	cp 001h		;b84f
	ret			;b851
sonda_altura_alta:		; Cuarta sonda, a 0x14 de altura: si esta ocupada el registro se para, y si no vuelve a la cadena de 0xB818
	ld a,d			;b852
	ld bc,00314h		;b853   ; BC = 0x0314: veinte pixeles de altura
	rra			;b856   ; bit 0 de la direccion
	jr c,L_B85B		;b857
	ld b,00ch		;b859   ; al otro lado, doce pixeles
L_B85B:
	push de			;b85b
	call sondea_una_celda		;b85c   ; la sonda
	pop de			;b85f
	jr z,para_el_registro		;b860   ; ocupada: se para
	jr sonda_altura_media		;b862   ; libre: repite la cadena de alturas
avanza_guion_de_movimiento:		; Interprete del guion de movimiento de un registro: salvo en la tarea 10, pone a cero 0xD804 antes de empezar
	ld a,(0d800h)		;b864   ; A = la tarea activa
	cp 00ah		;b867   ; en la tarea 10 no se toca el contador
	jr z,lee_paso_del_guion		;b869
	xor a			;b86b
	ld (0d804h),a		;b86c   ; (0xD804) := 0
lee_paso_del_guion:		; Cuerpo del interprete: coge de (IX+0x0A)/(IX+0x0B) el puntero al guion, lee el byte siguiente y lo suma a la Y del registro; 0xFF acaba el guion (con un paso de 4) y 0xFE marca el punto de repeticion, poniendo (IX+0x0C) a 1 y retrocediendo el puntero
	push hl			;b86f
	push hl			;b870
	ld a,00ah		;b871   ; HL += 10: el campo del puntero al guion
	call suma_a_hl		;b873
	ld e,(hl)			;b876   ; DE = el puntero al guion
	inc hl			;b877
	ld d,(hl)			;b878
	inc hl			;b879
	ld b,(hl)			;b87a   ; B = el byte siguiente, que decide el signo del paso
	pop hl			;b87b
	pop ix		;b87c   ; IX = el registro, para indexar sus campos
	dec hl			;b87e   ; HL-1: el byte de direccion del registro
	ld a,(hl)			;b87f
	inc hl			;b880
	inc hl			;b881
	inc hl			;b882
	inc hl			;b883   ; HL avanza al campo de la animacion
	and 00ch		;b884   ; bits 2-3 de la direccion
	jr z,aplica_paso_del_guion		;b886
	dec (hl)			;b888   ; con ellos puestos, la animacion baja uno
	bit 2,a		;b889   ; bit 2: si esta puesto se queda ahi
	jr nz,aplica_paso_del_guion		;b88b
	inc (hl)			;b88d   ; si no, sube dos: queda en +1
	inc (hl)			;b88e
aplica_paso_del_guion:		; Lee el byte del guion: 0xFF acaba (paso fijo de 4), y si no, lo escala x4 cuando 0xD804 vale 2 y lo niega si B no es cero
	ld a,(de)			;b88f   ; A = el byte del guion
	inc a			;b890
	jr z,paso_final_del_guion		;b891   ; 0xFF: fin del guion
	dec a			;b893
	ld c,a			;b894   ; C guarda el paso
	ld a,(0d804h)		;b895   ; A = (0xD804)
	dec a			;b898
	dec a			;b899   ; vale 2?
	ld a,c			;b89a
	jr nz,niega_paso_si_procede		;b89b
	add a,a			;b89d   ; si vale 2, el paso se multiplica por cuatro
	add a,a			;b89e
niega_paso_si_procede:		; Si B no es cero, niega el paso antes de aplicarlo
	dec b			;b89f
	inc b			;b8a0   ; B a cero: el paso va tal cual
	jr nz,guarda_puntero_del_guion		;b8a1
	neg		;b8a3   ; si no, cambiado de signo
guarda_puntero_del_guion:		; Aplica el paso, avanza el puntero del guion (una posicion, o ninguna si B no es cero), lo guarda en (IX+0x0A)/(IX+0x0B) y, si el byte al que ha llegado es 0xFE, marca (IX+0x0C) y sigue retrocediendo
	call suma_paso_a_la_y		;b8a5   ; aplica el paso a la Y del registro
	inc de			;b8a8   ; el puntero avanza una posicion
	ld a,b			;b8a9
	and a			;b8aa   ; B a cero: avanza de verdad
	jr z,escribe_puntero_del_guion		;b8ab
	dec de			;b8ad   ; si no, retrocede: el guion se lee al reves
retrocede_puntero:		; Retrocede una posicion mas el puntero del guion
	dec de			;b8ae   ; una posicion atras
escribe_puntero_del_guion:		; Guarda el puntero en los campos 0x0A/0x0B del registro y comprueba si el byte al que apunta es 0xFE, la marca de repeticion
	ld (ix+00ah),e		;b8af   ; byte bajo del puntero
	ld (ix+00bh),d		;b8b2   ; byte alto
	ld a,(de)			;b8b5   ; A = el byte al que apunta ahora
	cp 0feh		;b8b6   ; 0xFE es la marca de repeticion
	ret nz			;b8b8
	ld (ix+00ch),001h		;b8b9   ; (IX+0x0C) := 1: queda anotada
	jr retrocede_puntero		;b8bd   ; y sigue retrocediendo hasta pasarla
paso_final_del_guion:		; El guion se ha acabado (0xFF): el ultimo paso vale 4
	ld a,004h		;b8bf   ; A := 4, el paso de cierre
suma_paso_a_la_y:		; Suma A a la Y del registro (dos bytes antes de donde apunta HL)
	dec hl			;b8c1   ; HL-2: la Y del registro
	dec hl			;b8c2
	add a,(hl)			;b8c3   ; Y += el paso
	ld (hl),a			;b8c4   ; y la guarda
	ret			;b8c5

; ----------------------------------------------------------------------
; DATOS guion_de_movimiento: El guion de catorce pasos (FF 04 02 02 02 01 01
;   02 00 01 01 00 00 FE) que fija_rumbo_nuevo carga en el enemigo desde
;   0xB8C7: lee_paso_del_guion lo va sumando a la Y, el 0xFF acaba y el 0xFE
;   marca el punto de repeticion. Se entra en 0xB8C7, un byte dentro, de modo
;   que el 0xFF inicial solo se ve leyendo el guion hacia atras
;   0xb8c6..0xb8d4  (14 bytes)
DATA_guion_de_movimiento:
	defb 0ffh,004h,002h,002h,002h,001h,001h,002h,000h,001h,001h,000h,000h,0feh	; b8c6  ..............

; ======================================================================
; CODIGO 0xb8d4..0xbb6f  (667 bytes)
; ======================================================================


da_un_paso_de_caida:		; Deja el registro en estado 2, le alinea la X a multiplo de 4 y comprueba el suelo: si lo hay, redondea la X y devuelve NZ; si no, devuelve Z y el registro sigue cayendo
	ld (hl),002h		;b8d4   ; estado := 2, cayendo
	inc hl			;b8d6
	inc hl			;b8d7
	inc hl			;b8d8
	ld a,(hl)			;b8d9   ; A = la X del registro
	and 0fch		;b8da   ; alineada a multiplo de 4
	ld (hl),a			;b8dc
	push hl			;b8dd
	call hay_suelo_bajo		;b8de   ; comprueba el suelo bajo el registro
	pop hl			;b8e1
	ret nc			;b8e2   ; sin suelo: sigue cayendo
	ld a,(hl)			;b8e3
	add a,004h		;b8e4   ; con suelo: la X se redondea a la media celda siguiente
	and 0fch		;b8e6
	ld (hl),a			;b8e8
	xor a			;b8e9   ; devuelve NZ: ha aterrizado
	sub 001h		;b8ea
	ret			;b8ec
avanza_registro_alineado:		; Mueve un registro un paso: solo actua en los fotogramas que deja pasar la mascara de B, exige que la celda de destino este libre si la X esta cuadrada, y ajusta la Y con el bit 0 de la suma del contador
	ld a,(0d803h)		;b8ed   ; A = contador de fotogramas
	and b			;b8f0   ; mascara de B: el llamador decide cada cuantos fotogramas se mueve
	ret nz			;b8f1
	inc hl			;b8f2   ; HL avanza al campo siguiente; C se lo queda
	ld c,(hl)			;b8f3
	inc hl			;b8f4
	inc hl			;b8f5
	inc hl			;b8f6
	ld a,(hl)			;b8f7   ; A = la X del registro
	dec hl			;b8f8
	dec hl			;b8f9
	and 003h		;b8fa   ; X mod 4: solo con la X cuadrada hace falta comprobar la celda
	jr nz,aplica_paso_del_registro		;b8fc
	push hl			;b8fe
	call celda_alineada_libre		;b8ff   ; la celda de destino tiene que estar libre
	pop hl			;b902
	ret z			;b903   ; si no lo esta, no se mueve
aplica_paso_del_registro:		; Suma el paso al registro: sube la X en uno (o la baja en uno si el bit 0 de C esta puesto) y sigue con el ajuste de Y
	ld a,c			;b904
	inc hl			;b905   ; HL apunta a la X
	inc hl			;b906
	inc (hl)			;b907   ; la X sube uno
	rra			;b908   ; bit 0 de C: el sentido del paso
	jr nc,ajusta_y_del_registro		;b909
	dec (hl)			;b90b   ; con el bit puesto, la X baja dos: queda en -1 respecto de donde estaba
	dec (hl)			;b90c
ajusta_y_del_registro:		; Lee el campo que esta diez bytes mas alla, cuenta uno en el campo cinco mas atras y sube o baja la Y un pixel segun el bit 0 de la suma con C
	push hl			;b90d
	ld a,00ah		;b90e   ; HL += 10: el campo lejano del registro
	call suma_a_hl		;b910
	ld a,(hl)			;b913   ; A = ese campo
	dec hl			;b914
	dec hl			;b915
	dec hl			;b916
	dec hl			;b917
	dec hl			;b918
	inc (hl)			;b919   ; el campo cinco mas atras sube uno
	pop hl			;b91a
	add a,c			;b91b   ; A += C
	ld b,001h		;b91c   ; por defecto la Y sube un pixel
	bit 0,a		;b91e   ; bit 0 del resultado: decide el sentido
	jr z,L_B924		;b920
	ld b,0ffh		;b922   ; con el bit puesto, la Y baja un pixel
L_B924:
	dec hl			;b924
	dec hl			;b925
	ld a,(hl)			;b926   ; Y += el paso
	add a,b			;b927
	ld (hl),a			;b928
	xor a			;b929   ; devuelve Z y sin C: se ha movido
	cp 001h		;b92a
	ret			;b92c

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
	call columna_decorativa		;b94b
	xor a			;b94e   ; 0xD85E a cero
	ld (0d85eh),a		;b94f
	ld hl,0d930h		;b952   ; 0xD930-0xDC7F...
	ld de,0d931h		;b955
	ld bc,0034fh		;b958
	ld (hl),a			;b95b   ; ...a cero
	ldir		;b95c
	inc a			;b95e   ; 0xD853 = 1
	ld (0d853h),a		;b95f
	call aparca_buffer_de_sprites		;b962   ; los sprites fuera
	ld hl,0bb85h		;b965   ; el nombre "WORK    DAT"
	ld de,0dd28h		;b968   ; en el FCB de 0xDD28
	call prepara_fcb		;b96b
	call abre		;b96e   ; abre WORK.DAT
	call registros_de_un_byte		;b971
	ld hl,00007h		;b974   ; desde el byte 7: tras su cabecera BLOAD
	call pon_registro		;b977
	ld de,0dd4dh		;b97a   ; a 0xDD4D...
	ld c,01ah		;b97d
	call 0f37dh		;b97f
	ld hl,00040h		;b982   ; ...0x40 bytes: la lista de las fases editadas
	call lee_bloque		;b985
	call cierra		;b988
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
	call lee_la_fase		;b99e   ; de DATA1/DATA2: HL = las dos palabras de su entrada (DE = donde empieza)
	ld b,003h		;b9a1   ; tres pantallas
	ld ix,0cf00h		;b9a3   ; el mapa en 0xCF00
L_B9A7:
	push bc			;b9a7   ; una pantalla: guarda la cuenta, el puntero de la entrada y el destino
	push de			;b9a8
	push ix		;b9a9
	push ix		;b9ab
	ex de,hl			;b9ad   ; HL = el puntero de la entrada
	call lee_byte_en		;b9ae   ; A = el byte de esta pantalla en la entrada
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
	call lee_bytes_en		;b9c1   ; 32 bytes del fichero a DE
	pop de			;b9c4
	ld a,060h		;b9c5   ; la fila siguiente, 0x60 mas alla (las tres pantallas van entrelazadas)
	call suma_a_de		;b9c7   ; DE += 0x60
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
	call copia_byte_en		;b9e2   ; su primer byte
	inc de			;b9e5   ; DE salta un byte
	call copia_byte_en		;b9e6   ; y dos mas
	call copia_byte_en		;b9e9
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
	call L_AB80		;b9fe   ; las demas: segun 0xAB80, 0x00 o 0x80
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
	call copia_byte_en		;ba0c   ; y dos bytes mas del fichero
	call copia_byte_en		;ba0f
	inc b			;ba12   ; la siguiente
	ld a,004h		;ba13
	cp b			;ba15
	jr nz,L_B9E2		;ba16   ; las cuatro
	call lee_byte_en		;ba18   ; la cuenta de 0xD94E
	ld (0d964h),a		;ba1b
	or a			;ba1e
	inc hl			;ba1f   ; HL al byte siguiente del fichero
	jr z,L_BA2D		;ba20
	add a,a			;ba22   ; x 4 bytes cada uno
	add a,a			;ba23
	ld b,000h		;ba24
	ld c,a			;ba26
	ld de,0d94eh		;ba27
	call lee_bytes_en		;ba2a   ; esos bytes a 0xD94E
L_BA2D:
	ld de,0d9f3h		;ba2d   ; las entidades de 9 bytes (0xD9F3): la cuenta...
	call lee_byte_en		;ba30
	call copia_byte_en		;ba33   ; la cuenta tambien va a 0xD9F3
	inc de			;ba36
	ld b,a			;ba37   ; B = cuantas
L_BA38:
	push bc			;ba38   ; una: estado 1 y sus datos
	call copia_byte_en		;ba39   ; su byte 0
	ld a,001h		;ba3c
	ld (de),a			;ba3e
	inc de			;ba3f
	call copia_byte_en		;ba40   ; el siguiente
	inc de			;ba43
	call copia_byte_en		;ba44
	call copia_byte_en		;ba47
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
	call campo_de_entidad_9		;ba57   ; HL = el campo 2 de la entidad
	push hl			;ba5a
	call L_AB80		;ba5b   ; 0xAB80 decide si se queda
	pop hl			;ba5e
	jr z,L_BA6A		;ba5f   ; ...segun 0xAB80
	ld a,(hl)			;ba61
	and 0f0h		;ba62
	ld (hl),a			;ba64
	inc hl			;ba65
	ld (hl),003h		;ba66
	jr L_BA8F		;ba68
L_BA6A:
	call lee_celda_propia		;ba6a   ; su celda en el mapa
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
	call campo_de_entidad_9		;ba80   ; y la de su sitio, segun su campo 0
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
	call lee_byte_en		;ba9c   ; A = la cuenta
	push af			;ba9f
	call copia_byte_en		;baa0   ; que tambien se copia a 0xDA87
	pop af			;baa3
	or a			;baa4
	jr z,L_BABD		;baa5
	ld b,a			;baa7
L_BAA8:
	push bc			;baa8   ; una entrada de 0xDA87
	inc de			;baa9   ; dos bytes que no se leen
	inc de			;baaa
	call copia_byte_en		;baab   ; tres del fichero
	inc de			;baae
	call copia_byte_en		;baaf
	call copia_byte_en		;bab2
	ld a,00bh		;bab5   ; y 11 de hueco: 16 por entrada
	call suma_a_de		;bab7
	pop bc			;baba
	djnz L_BAA8		;babb
L_BABD:
	ld de,0daefh		;babd   ; la otra lista, las entidades que se recogen (0xDAEF): la cuenta
	call lee_byte_en		;bac0
	push af			;bac3
	call copia_byte_en		;bac4   ; la cuenta tambien a 0xDAEF
	pop af			;bac7
	and a			;bac8
	jr z,L_BAF6		;bac9
	ld b,a			;bacb
L_BACC:
	push bc			;bacc   ; cada una: estado 1 y sus datos
	ld a,001h		;bacd
	ld (de),a			;bacf
	inc de			;bad0
	call copia_byte_en		;bad1   ; sus tres bytes
	inc de			;bad4
	call copia_byte_en		;bad5
	call copia_byte_en		;bad8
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
	call lee_celda_propia		;bae7   ; su celda...
	ld (hl),080h		;baea   ; ...a 0x80
	pop hl			;baec
	ld a,005h		;baed
	call suma_a_hl		;baef   ; HL += 5: la siguiente
	pop bc			;baf2
	djnz L_BAE5		;baf3
	pop hl			;baf5
L_BAF6:
	call lee_byte_en		;baf6   ; los bloques que se abren (0xDB41): la cuenta
	inc hl			;baf9   ; HL al byte siguiente del fichero
	ld de,0db41h		;bafa
	ld (de),a			;bafd   ; la cuenta a 0xDB41
	or a			;bafe
	jr z,L_BB2C		;baff   ; ninguno: a los de 0xDC22
	inc de			;bb01   ; DE = el primero, tras la cuenta
	ld b,a			;bb02   ; B = cuantos
L_BB03:
	push bc			;bb03   ; cada uno, 2 + 3 bytes
	call copia_byte_en		;bb04   ; dos bytes...
	call copia_byte_en		;bb07
	inc de			;bb0a   ; ...un hueco...
	ld bc,00003h		;bb0b   ; ...y tres seguidos
	call lee_bytes_en		;bb0e
	inc de			;bb11   ; y otro hueco: 7 por bloque
	pop bc			;bb12
	djnz L_BB03		;bb13   ; todos
	push hl			;bb15   ; guarda la posicion en el fichero
	ld ix,0db42h		;bb16   ; y se estampan en el mapa
L_BB1A:
	call estampa_bloque_abierto		;bb1a   ; estampa un bloque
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
	call lee_byte_en		;bb2f   ; A = la cuenta...
	call copia_byte_en		;bb32   ; ...que tambien se copia
	or a			;bb35
	jr z,L_BB48		;bb36   ; ninguno: se acaba
	ld b,a			;bb38   ; B = cuantos
L_BB39:
	push bc			;bb39   ; cada uno, 3 bytes
	inc de			;bb3a   ; un hueco y un byte del fichero
	call copia_byte_en		;bb3b
	inc de			;bb3e   ; otro hueco y dos bytes
	call copia_byte_en		;bb3f
	call copia_byte_en		;bb42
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
	call campo_de_entidad_9		;bb66   ; y sus 5 bytes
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
	call abre		;bb99   ; abre
	jp z,reinicia		;bb9c   ; no esta: reinicia
	call nombre_gamenn		;bb9f   ; otra vez el nombre...
	call abre		;bba2   ; ...y se abre de verdad
	call registros_de_un_byte		;bba5   ; registros de un byte
	ld hl,00000h		;bba8   ; desde el byte 0
	call pon_registro		;bbab
	ld de,0cf00h		;bbae   ; el mapa en 0xCF00
	ld c,01ah		;bbb1   ; la zona de transferencia en 0xCF00
	call 0f37dh		;bbb3
	ld hl,00900h		;bbb6   ; 0x900 bytes
	push hl			;bbb9   ; HL = 0x900, la posicion tras el mapa (se guarda)
	call lee_bloque		;bbba
	ld de,0d9c4h		;bbbd   ; 0xD9C4 = 4...
	ld a,004h		;bbc0
	ld (de),a			;bbc2
	inc de			;bbc3
	ld c,01ah		;bbc4   ; ...y lo demas detras
	call 0f37dh		;bbc6
	pop hl			;bbc9
	call lee_los_elementos		;bbca   ; lee_los_elementos
	call cierra		;bbcd   ; y cierra
	ret			;bbd0
nombre_gamenn:		; pone en el FCB de 0xDD28 el nombre "GAMEnn  DAT" con nn = la fase de 0xD855 en decimal
	ld hl,0bbf0h		;bbd1   ; "GAME01  DAT"...
	ld de,0dd28h		;bbd4
	call prepara_fcb		;bbd7
	ld hl,0dd2dh		;bbda   ; ...y sus dos cifras
	ld a,(0d855h)		;bbdd   ; la fase
	call L_856C		;bbe0   ; a BCD
	call parte_en_dos_nibbles		;bbe3   ; decenas y unidades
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
	call aparca_buffer_de_sprites		;bbfb
	ld de,0bd6ah		;bbfe   ; el guion de 0xBD6A...
	ld hl,025f8h		;bc01   ; ...en 0x25F8
	call dibuja_guion_x3_tercios		;bc04
	ld de,0beabh		;bc07   ; el de 0xBEAB...
	ld hl,005f8h		;bc0a   ; ...en 0x05F8
	call dibuja_guion_x3_tercios		;bc0d
	ld de,0bee0h		;bc10   ; y el de 0xBEE0
	call dibuja_guion_con_direccion		;bc13
	xor a			;bc16   ; 0xD930 y 0xD940 a cero: las cuentas de la animacion
	ld (0d930h),a		;bc17
	ld (0d940h),a		;bc1a
	ld a,09ch		;bc1d   ; el efecto 0x9C
	call reproduce_efecto		;bc1f
	ld a,(0d854h)		;bc22   ; la fase de la que se viene
	call pinta_el_grupo		;bc25
	ld a,(0d857h)		;bc28   ; y la marca en su sitio
	ld de,0c3deh		;bc2b
pon_la_marca:		; la marca de una fase en el mapa: con A, el indice de 0xC3D5 da el desplazamiento en la tabla DE; sus dos bytes mas 0xD8FC/0xD8FD van a 0xD900/0xD901, y el tercero a 0xD902
	ld hl,0c3d5h		;bc2e   ; el desplazamiento de esta fase
	call suma_a_hl		;bc31
	ld a,(hl)			;bc34
	call suma_a_de		;bc35   ; en la tabla de DE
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
	call suma_a_hl		;bc74
	ld a,(hl)			;bc77
	ld (0d8ffh),a		;bc78   ; el color de las dos marcas
	ld (0d903h),a		;bc7b
	call L_9754		;bc7e
	call L_97F0		;bc81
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
	call L_8396		;bce1
	jp L_82DE		;bce4
paso_de_grupo:		; el paso entre dos grupos: a los 0x58 cuadros la fase nueva; a los 0xE0, la tarea 0x0D
	ld hl,0d930h		;bce7
	inc (hl)			;bcea
	ld a,(hl)			;bceb
	cp 058h		;bcec
	jp z,pinta_la_fase_nueva		;bcee
	cp 0e0h		;bcf1
	ret nz			;bcf3
	ld a,00dh		;bcf4   ; la tarea 0x0D
	call L_8396		;bcf6
	jp L_82DE		;bcf9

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
	call suma_a_de		;bd4b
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
	call copia_guion_a_vram		;bd5e   ; una fila
	pop bc			;bd61
	ld a,020h		;bd62   ; la siguiente: 32 mas abajo
	call suma_a_hl		;bd64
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
	call L_9754		;c41e
	call parpadea_patron_borde		;c421   ; vuelca el buffer de sprites a la SAT
	pop bc			;c424
	djnz $+34		;c425   ; solo el primer paso del orden hace lo de abajo
	ld hl,0c7efh		;c427   ; HL = 0xC7EF, la plantilla del registro del jugador
	ld de,0d934h		;c42a   ; DE = 0xD934, el registro del jugador
	ld bc,0000ch		;c42d   ; BC = 12 bytes: estado, entrada, direccion, posicion y lo que sigue
	ldir		;c430
	call L_98D9		;c432   ; y lo redibuja con la plantilla ya cargada
	ld hl,0c443h		;c435   ; (0xD880) := 0xC443, el guion de parametros
	ld (0d880h),hl		;c438
	ld a,08eh		;c43b
	ld (0d882h),a		;c43d
L_C440:
	jp avanza_orden		;c440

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
	call entrada_desde_el_guion		;c449   ; la puesta a punto de 0x87C7
	call avanza_estado_del_jugador		;c44c   ; un paso de la maquina de estados del jugador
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
	call reproduce_efecto		;c487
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
	call guarda_accion_pendiente		;c4a4
	ld de,0c801h		;c4a7   ; el rectangulo de 0xC801...
	ld hl,03a2fh		;c4aa   ; ...en la fila 17, columna 15 (0x3A2F)
	ld bc,00203h		;c4ad   ; 3 de ancho, 2 de alto
	call dibuja_rectangulo_vram		;c4b0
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
	call dibuja_guion_con_direccion		;c535
	ld a,(0d854h)		;c538   ; la fase acabada
	cp 00fh		;c53b   ; la 15...
	jr nz,L_C54A		;c53d
	ld de,0c812h		;c53f   ; ...CRYSTAL BALL
	ld hl,03909h		;c542   ; en la fila 8, columna 9
	call dibuja_guion		;c545
	jr L_C566		;c548
L_C54A:
	cp 01eh		;c54a   ; la 30...
	jr nz,L_C559		;c54c
	ld de,0c822h		;c54e   ; ...NILE RIVER
	ld hl,03909h		;c551
	call dibuja_guion		;c554
	jr L_C566		;c557
L_C559:
	cp 02dh		;c559   ; la 45...
	jr nz,L_C566		;c55b
	ld de,0c831h		;c55d   ; ...KING SHIP
	ld hl,03909h		;c560
	call dibuja_guion		;c563
L_C566:
	ld a,019h		;c566   ; el efecto 0x19
	call reproduce_efecto		;c568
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
	call aparca_buffer_de_sprites		;c57e   ; aparca todos los sprites del buffer
	call temporizador_de_dos_contadores		;c581   ; el temporizador de 0x84FD; P = todavia no toca
	ret p			;c584
	ld a,020h		;c585   ; accion pendiente := 0x20
	call guarda_accion_pendiente		;c587
	ld a,08bh		;c58a   ; efecto de sonido 0x8b
	call reproduce_efecto		;c58c
	call rellena_el_mapa		;c58f   ; borra el dibujo de la sala
	ld hl,0cf00h		;c592   ; y borra tambien el buffer de sala entero
	ld de,0cf01h		;c595
	ld bc,00720h		;c598   ; 0x720 bytes: las 22 filas de 96 mas el remate
	ld (hl),000h		;c59b
	ldir		;c59d
	ld hl,02480h		;c59f   ; el guion 0xC67B en VRAM 0x2480
	ld de,0c67bh		;c5a2
	call dibuja_guion_x3_tercios		;c5a5
	ld hl,00480h		;c5a8   ; el guion 0xC6C1 en VRAM 0x0480
	ld de,0c6c1h		;c5ab
	call dibuja_guion_x3_tercios		;c5ae
	ld de,0c6dfh		;c5b1
	call dibuja_guion_con_direccion		;c5b4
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
	call dibuja_rectangulo_vram		;c5e6
	ld a,096h		;c5e9   ; una franja de 32 celdas con el patron 0x96
	ld hl,03a60h		;c5eb
	ld bc,00020h		;c5ee
	call rellena_vram		;c5f1
	call L_85EF		;c5f4
	ld de,0c7fbh		;c5f7
	ld hl,03a2fh		;c5fa
	ld bc,00203h		;c5fd
	call dibuja_rectangulo_vram		;c600   ; el nombre de la sala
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
	call suma_a_de		;c665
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
	call L_9754		;c840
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
	jp avanza_orden		;c86a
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
	call suma_a_de		;c8d0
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
	call aparca_buffer_de_sprites		;c962
	call temporizador_de_dos_contadores		;c965   ; el temporizador: aun no
	ret p			;c968
	ld a,020h		;c969   ; la accion pendiente 0x20
	call guarda_accion_pendiente		;c96b
	ld a,093h		;c96e   ; el efecto 0x93
	call reproduce_efecto		;c970
	call rellena_el_mapa		;c973   ; el mapa vacio...
	ld hl,0cf00h		;c976   ; ...y el buffer de sala a cero
	ld de,0cf01h		;c979
	ld bc,00720h		;c97c
	ld (hl),000h		;c97f
	ldir		;c981
	ld hl,02480h		;c983   ; el guion de 0xCAF3 en 0x2480 (tres tercios)
	ld de,0caf3h		;c986
	call dibuja_guion_x3_tercios		;c989
	ld hl,00480h		;c98c   ; el de 0xCB79 en 0x0480
	ld de,0cb79h		;c98f
	call dibuja_guion_x3_tercios		;c992
	ld de,0c6dfh		;c995   ; 0xC6DF
	call dibuja_guion_con_direccion		;c998
	ld de,0cbabh		;c99b   ; 0xCBAB
	call dibuja_guion_con_direccion		;c99e
	ld b,00ah		;c9a1   ; diez rectangulos: posiciones en 0xCC27...
	ld hl,0cc27h		;c9a3
	ld ix,0cc3bh		;c9a6   ; ...y dibujos desde 0xCC3B
	call rectangulos		;c9aa
	ld b,005h		;c9ad   ; y cinco: 0xCC43 y 0xCC4D
	ld hl,0cc43h		;c9af
	ld ix,0cc4dh		;c9b2
	call rectangulos		;c9b6
	call L_85EF		;c9b9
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
	call dibuja_rectangulo_vram		;c9ce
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
	call reproduce_efecto		;ca07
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
	call reproduce_efecto		;ca49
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
	call suma_a_de		;ca66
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
	call suma_a_de		;caba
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
	call copia_guion_a_vram		;cd37
	ld de,0dc92h		;cd3a   ; lo tecleado
	ld bc,00010h		;cd3d
	ld hl,039a8h		;cd40
	call copia_guion_a_vram		;cd43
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
	call L_ABBB		;cd5d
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
	call suma_a_hl		;cdee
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
	call suma_a_hl		;cdff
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
;   cabecera acaba en 0xCED7.
;   0xced8..0xced9  (1 bytes)
DATA_byte_de_mas:
	defb 001h	; ced8

; ----------------------------------------------------------------------
; DATOS fuera_del_fichero: Fuera del fichero (20.192 bytes en la FAT): el
;   resto de su ultimo sector en el disco.
;   0xced9..0xcff9  (288 bytes)
DATA_fuera_del_fichero:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ced9  ................
	defb 013h,014h,014h,014h,014h,014h,014h,014h,014h,014h,014h,014h,014h,014h,014h,014h	; cee9  ................
	defb 014h,014h,014h,014h,014h,014h,014h,014h,014h,014h,014h,014h,014h,014h,014h,014h	; cef9  ................
	defb 014h,000h,000h,000h,000h,000h,000h,000h,000h,000h,022h,023h,000h,000h,013h,013h	; cf09  .........."#....
	defb 013h,013h,013h,013h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,013h,000h	; cf19  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,022h,023h,000h,000h,000h,013h,013h	; cf29  ........."#.....
	defb 013h,013h,013h,013h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,013h,000h	; cf39  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,022h,023h,000h,000h,000h,000h,013h,013h	; cf49  ........"#......
	defb 013h,013h,013h,013h,000h,000h,013h,013h,013h,013h,013h,013h,000h,000h,013h,000h	; cf59  ................
	defb 000h,000h,000h,000h,000h,000h,013h,013h,013h,013h,013h,015h,016h,013h,013h,013h	; cf69  ................
	defb 013h,013h,013h,013h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,013h,000h	; cf79  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,020h,021h,000h,000h	; cf89  ............ !..
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,013h,000h	; cf99  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,020h,021h,000h	; cfa9  ............. !.
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,013h,013h	; cfb9  ................
	defb 013h,015h,016h,013h,013h,000h,000h,000h,000h,000h,000h,000h,000h,000h,020h,021h	; cfc9  .............. !
	defb 000h,000h,000h,000h,000h,013h,013h,013h,013h,013h,013h,017h,018h,013h,013h,000h	; cfd9  ................
	defb 000h,000h,020h,021h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,020h	; cfe9  .. !...........
