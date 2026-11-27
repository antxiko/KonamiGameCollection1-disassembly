# The music

With Konami's **SCC sound cartridge with RAM** plugged in, disk 1 loads, for each of its four games, a 32 KB image into the cartridge's RAM. It carries a sound driver for the SCC chip and the game's new music. Without the cartridge, the games sound as in their ROM, through the PSG. Disk 2 (King's Valley) does not use the SCC cartridge.

## How they were recorded

Each MP3 comes from **running the driver of the disk's SCC image** (tools/musica.py, with tools/motor_musica.py): it is asked for the tune with the same number the game asks for and left to run frame by frame, at 60 per second. The SCC and the PSG are synthesised from what it writes in each frame.

That driver has been compared with openMSX and its SCC+ cartridge. A probe (tools/omsx_scc.tcl) picks the game in the menu, lets it run and logs every sound order and every write to the SCC registers. Repeating the same orders here gives **362 of 362** writes equal and in the same order with Knightmare, **927 of 927** with Antarctic Adventure (0x8C), **2,677 of 2,677** with Yie Ar Kung-Fu (0x88) and **211 of 211** with Yie Ar Kung-Fu II (0x95). tests/test_scc_openmsx.py checks it.

Only tunes are here; sound effects are not published. The number is the one the game passes to the sound hook. Two numbers that are only asked for without the cartridge (0x95 in Antarctic Adventure and 0x92 in Yie Ar Kung-Fu) have no MP3: with the cartridge they never reach the SCC driver.

## Knightmare

### 0xA5: a bonus (0:02)

Asked for by 0x676B when it adds the points of a bonus.

<audio controls preload="none" src="audio/vol1_d1_knightmare_0xA5.mp3"></audio>

### 0xA8 (0:01)

Asked for by 0x569B and 0x56EF, when the saved patterns go back to VRAM.

<audio controls preload="none" src="audio/vol1_d1_knightmare_0xA8.mp3"></audio>

### 0xAE: the hero dies (0:01)

Asked for by mata_al_muneco (0x82BC), with the 0x90 frames of agony.

<audio controls preload="none" src="audio/vol1_d1_knightmare_0xAE.mp3"></audio>

### 0xB1: stage jump (0:02)

Asked for by 0x692C when it tells the scene there is a stage jump (0xE00D).

<audio controls preload="none" src="audio/vol1_d1_knightmare_0xB1.mp3"></audio>

### 0xB4: the ending (0:13)

Asked for by escena_final_rotulos (0x5B53).

<audio controls preload="none" src="audio/vol1_d1_knightmare_0xB4.mp3"></audio>

### 0xB7: a new stretch (0:06)

Asked for by 0x4101 and 0x5D6C, the change of stretch.

<audio controls preload="none" src="audio/vol1_d1_knightmare_0xB7.mp3"></audio>

### 0xBA: GAME OVER (0:05)

Asked for by 0x416D when no lives are left.

<audio controls preload="none" src="audio/vol1_d1_knightmare_0xBA.mp3"></audio>

## Antarctic Adventure

### 0x8C: time is up (0:05)

Asked for by TIME_OUT_SPRITES (0x4256).

<audio controls preload="none" src="audio/vol1_d1_antarctic_0x8C.mp3"></audio>

### 0x8F: reaching the base (0:05)

Asked for by META_3_LLEGA (0x42FF).

<audio controls preload="none" src="audio/vol1_d1_antarctic_0x8F.mp3"></audio>

## Yie Ar Kung-Fu

### 0x88: the fight (1:12)

The fight melody: asked for by escena_3_arranca_la_musica, escena_4_el_combate, premio and apunta_el_enemigo.

<audio controls preload="none" src="audio/vol1_d1_yiear_0x88.mp3"></audio>

### 0x8A (0:03)

Asked for by modo_3_la_caida_si_no_2 (0x47C2).

<audio controls preload="none" src="audio/vol1_d1_yiear_0x8A.mp3"></audio>

## Yie Ar Kung-Fu II

### 0x93 (0:21)

Asked for by 0x4155, when setting up the score panel, and 0x730E.

<audio controls preload="none" src="audio/vol1_d1_yiear2_0x93.mp3"></audio>

### 0x95 (0:53)

Asked for by partida_nueva (0x45DF), 0x5036 and 0x7312.

<audio controls preload="none" src="audio/vol1_d1_yiear2_0x95.mp3"></audio>

### 0x97: the bar is running low (1:55)

Asked for by pita_si_queda_poca_barra (0x65DF), once.

<audio controls preload="none" src="audio/vol1_d1_yiear2_0x97.mp3"></audio>

### 0x9F: the title (0:03)

Asked for by 0x411D and 0x4199.

<audio controls preload="none" src="audio/vol1_d1_yiear2_0x9F.mp3"></audio>

### 0xA2 (0:03)

Asked for by 0x41B8, after checking whether any player has lives left.

<audio controls preload="none" src="audio/vol1_d1_yiear2_0xA2.mp3"></audio>
