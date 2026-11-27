# Los textos

Casi ningún texto de los dos discos va en ASCII. Los del cargador del disco 1 y los de KING.USR y EDIT.USR guardan cada letra como su ASCII menos 0x20, en guiones de texto con la dirección de la pantalla delante. Los del título y el menú del disco 1 son dibujos de la tabla de nombres. Esta tabla recoge los textos que los discos ponen en pantalla o guardan, fuera de los que los juegos ya traían en su cartucho.

## Disco 1: el cargador y el menú

| Texto | Traducción | Dónde está | Quién lo escribe |
|---|---|---|---|
| ©KONAMI 1988 | | gráficos del título (0xA04B, tabla de nombres) | pinta_pantalla (0xA000) |
| Game Collection Vol.1 ™ | | gráficos del título | pinta_pantalla (0xA000) |
| -MENU- | -MENÚ- | gráficos del menú (0xBA6D) | pinta_menu (0xC61C) |
| 魔城伝説 | La leyenda del castillo del demonio (Knightmare) | gráficos del menú | pinta_menu |
| けっきょく南極大冒険 | Al final, la gran aventura en el Polo Sur (Antarctic Adventure) | gráficos del menú | pinta_menu |
| イー・アル・カンフー | Yie Ar Kung-Fu | gráficos del menú | pinta_menu |
| イーガー皇帝の逆襲 | El contraataque del emperador Yie-Gah (Yie Ar Kung-Fu II) | gráficos del menú | pinta_menu |
| 秘蔵版・王家の谷 | El valle de los reyes, edición secreta | gráficos del menú | pinta_menu |
| SET DISK B | METE EL DISCO B | cargador 0xC740 | disco_b (0xC72A), en 0x390A |
| PUSH SPACE KEY | PULSA LA BARRA ESPACIADORA | cargador 0xC740, tras el 0xFE | disco_b (0xC72A), en 0x3A08 |
| PUSH SPACE KEY | PULSA LA BARRA ESPACIADORA | cargador 0xC7D7 | nadie: ver [Curiosidades](CURIOSIDADES.html) |
| HPR-0006 | | sector 14, en su byte 0xF0; copia en el cargador, 0xCE2C | no sale en pantalla: es la firma de la protección |

## Disco 2: KING.USR

| Texto | Traducción | Dónde está | Quién lo escribe |
|---|---|---|---|
| REST / SCORE / HI | VIDAS / PUNTOS / RÉCORD | 0x89E8 | los rótulos del marcador (0x85EF) |
| ©KONAMI 1985 / MODE SELECT / GAME / EDIT | ELIGE EL MODO / JUGAR / EDITAR | 0x89FF (MODE SELECT, 0x8A0E) | el título (0x85CC); tarea_3_texto_de_arranque (0x8411) vuelve a pintar desde 0x8A0E |
| PUSH SPACE KEY | PULSA LA BARRA ESPACIADORA | 0x8A2A | nadie lo apunta |
| PLAY START | EMPIEZA LA PARTIDA | 0x8A3B | nadie lo apunta |
| GAME OVER | FIN DE LA PARTIDA | 0x8A4C | 0x8384 |
| SOFTWARE | | 0x8A58 | tarea_0_logo_konami (0x81F4), bajo el logotipo de Konami |
| ©KONAMI / PYRAMID | PIRÁMIDE | 0x8A68 | pinta_la_fase (0x8523), con el número de la fase |
| PYRAMID'S MAP | EL MAPA DE LAS PIRÁMIDES | dentro del guion de 0xBEE0 (el apóstrofo es el carácter 0x1B) | pinta_el_mapa (0xBBFB), entre fase y fase |
| KEYWORD | PALABRA CLAVE | 0xC807 | paso_6 (0xC532), tras las fases 15, 30 y 45 |
| CRYSTAL BALL | BOLA DE CRISTAL | 0xC812 | paso_6, tras la fase 15 |
| NILE RIVER | EL RÍO NILO | 0xC822 | paso_6, tras la fase 30 |
| KING SHIP | EL BARCO DEL REY | 0xC831 | paso_6, tras la fase 45 |
| KEYWORD | PALABRA CLAVE | 0xCE74 | pinta_la_entrada (0xCD22), la entrada de Ctrl+K |
| CRYSTAL BALL / NILE RIVER / KING SHIP / YOSHITAKA ITOH | | 0xCE30, 16 bytes cada una | no salen: entrada_de_claves (0xCCD1) compara lo tecleado con ellas |
| CONGRATULATION / SPECIAL BONUS | ENHORABUENA / PREMIO ESPECIAL | 0xC3F6 | solo un trozo de código al que nada apunta (0xBCFC) |
| ACOPYRIGHT (C) KONAMI 1985 | | 0x8100 | nadie lo lee |
| GAME USR / EDIT USR / DATA1 / DATA2 | | 0x9577 | los nombres de los ficheros que abre |
| GAME01 DAT | | 0xBBF0 | nombre_gamenn (0xBBD1), con las dos cifras de la fase |

## Disco 2: EDIT.USR

| Texto | Traducción | Dónde está | Quién lo escribe |
|---|---|---|---|
| - CHARACTER MENU - | - MENÚ DE CARACTERES - | 0xC1C9 | al_menu (0xBACD) |
| NULL / WALL / STEPS / STEPS / SWORD / PICK / ENEMY / ENEMY DELETE | NADA / PARED / ESCALERA / ESCALERA / ESPADA / PICO / ENEMIGO / BORRAR ENEMIGO | 0xC1C9 | al_menu |
| CRYSTAL 1 … CRYSTAL 6 / CLEAR DOOR / SAVE OR LOAD | CRISTAL 1 … 6 / PUERTA DE SALIDA / GUARDAR O CARGAR | 0xC1C9 | al_menu |
| ARE YOU SURE TO CLEAR DATA < | ¿SEGURO QUE BORRAS LOS DATOS? | 0xC1A5 | a_borrar_todo (0xBA71), con F2 |
| SAVE OR LOAD / "S" / "L" | GUARDAR O CARGAR | 0xC29C | a_guardar_o_cargar_2 (0xBA7C) |
| CHANGE THE PYRAMID / [01] | CAMBIAR LA PIRÁMIDE | 0xC2B9 | a_cambiar_la_piramide (0xBA48), con F5 |
| DATA SAVE / FILE NAME 0 | GUARDAR DATOS / NOMBRE DEL FICHERO | 0xC528 | guarda_o_carga (0xC3A9) |
| DATA SAVE START / END | EMPIEZA A GUARDAR / FIN | 0xC54C, 0xC55E | guarda_o_carga_ya (0xC3EF) |
| ALREADY EXIST / DELETE | YA EXISTE / BORRAR | 0xC566 | paso_4_aviso (0xC459), al guardar |
| LOAD | CARGAR | 0xC57F, 0xC581 | guarda_o_carga, al cargar |
| FILE NOT FOUND | NO SE ENCUENTRA EL FICHERO | 0xC586 | no_esta (0xC468) |
| ALREADY CHANGED | YA ESTÁ CAMBIADA | 0xC92E | ya_cambiada (0xC7E3) |
| EDATA0 / GAME01 DAT / WORK DAT | | 0xC397, 0xC918, 0xC923 | los nombres de los ficheros que escribe |
