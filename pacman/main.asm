;Group Members:
;Shenjun Cai 999019474
;Ziyi Gu 999019607
;Yizhe Wu 999020043
;Taoyang Zuo 999020290


INCLUDE "hardware.inc"
INCLUDE "data.inc"

DEF OBJCOUNT EQU 40


SECTION "Header", ROM0[$100]
  jp EntryPoint

  ds $150 - @, 0

EntryPoint:
  call WaitVBlank
  ld a, 0
  ld [rLCDC], a

  ld a,%11111100 ; black and white palette
  ld [rOBP0], a

  call   CopyTileDataToVRAM
  call   CopyBGToVRAM 
  call   ResetVariables
  call   InitializeObjects

; LCD on, enable object layer (no background)
  ld a, LCDCF_ON | LCDCF_OBJON | LCDCF_BGON | LCDCF_BG8000
  ld [rLCDC], a


MainLoop:
  call readKeys
  call CheckForKeyPress1
  ld a, [currentBackground]
  cp 1
  jr z, MainLoop
  ld a, [GameOver]
  cp 1
  jp z, GameStop
  call CheckGenerate
  call Regenearte
  call UpdateScore
  call UpdateDirection
  call UpdatePacman
  call UpdateMondirection
  call UpdateMondirection2
  call UpdateMonster
  call Updatedisplay
  call ResetScore
  call judge666
  call WaitVBlank
  call CopyShadowOAMtoOAM
  jp MainLoop

SECTION "Functions", ROM0
ResetVariables:
  ; Initialize all variables of the program to 0, including OAMs
  ld a, 0
  ld [Mondirection],a
  ld [Mondirection2],a
  ld [State],a
  ld [Direction],a
  ld [Mdirection],a
  ld [Isninetynine],a
  ld [ScoreState],a
  ld [Score],a
  ld [Generate],a
  ld [previous], a
  ld [current],  a
  ld [GameOver], a
  ld a, 1
  ld [currentBackground], a
  ld a, 120
  ld [Cycle],a
  ld a, 4
  ld [Mandelay],a
  ld a, 1
  ld [Mondelay],a
  ld hl, _OAMRAM
  call ResetOAM
  ld hl, ShadowOAM
  call ResetOAM

InitializeObjects:
  ld hl,   ShadowOAM   ; hl points to first object entry
  ld a,    95
  ld [hl], a
  inc      hl          
  ld a,    85
  ld [hl], a
  inc      hl
  ld [hl], 0
  inc      hl
  inc      hl
  ld a,    95
  ld [hl], a
  inc      hl          
  ld a,    120        ; we set the monster's X as 180 when it is not come out. Because 180 can avoid GameStop becomes 1 when pacman arrives at -8
  ld [hl], a
  inc      hl
  ld [hl], 4
  inc      hl
  inc      hl
    ld [hl], 95
    inc      hl
    ld [hl], 25
    inc      hl
    ld [hl], 6
    inc      hl
    inc      hl
    ld [hl], 95
    inc      hl
    ld [hl], 42
    inc      hl
    ld [hl], 6
    inc      hl
    inc      hl
    ld [hl], 95
    inc      hl
    ld [hl], 59
    inc      hl
    ld [hl], 7
    inc      hl
    inc      hl
    ld [hl], 95
    inc      hl
    ld [hl], 76
    inc      hl
    ld [hl], 6
    inc      hl
    inc      hl
    ld [hl], 95
    inc      hl
    ld [hl], 93
    inc      hl
    ld [hl], 6
    inc      hl
    inc      hl
    ld [hl], 95
    inc      hl
    ld [hl], 110
    inc      hl
    ld [hl], 6
    inc      hl
    inc      hl
    ld [hl], 95
    inc      hl
    ld [hl], 127
    inc      hl
    ld [hl], 6
    inc      hl
    inc      hl
    ld [hl], 95
    inc  hl
    ld [hl],145
    inc hl
    ld [hl], 6  
    inc hl
    inc hl
    ld [hl], 128
    inc hl
    ld [hl], 144
    inc hl
    ld [hl], 8
    inc hl
    inc hl
    ld [hl], 128
    inc hl
    ld [hl], 136
    inc hl
    ld [hl],8
    inc hl
    inc hl
    ld [hl],128
    inc hl
    ld [hl],128
    inc hl
    ld [hl],8
  ret

Updatedisplay:
  ld hl,Score
  ld a,[hl]
  and a
  ret z
  ld d,a
.loop:
  ld a,d
  and a
  ret z
  ld hl,ScoreState
  ld a, 0
  ld [hl],a
  ld hl,ShadowOAM+46
  ld a, [hl]
  cp 17
  call z,.ifnine
  ld hl,Isninetynine
  ld a, [hl]
  and a
  call nz ,.bigcarrycase
  ld hl,ScoreState
  ld a,[hl]
  cp 2
  jp z,.loop
  ld hl,ShadowOAM+42
  ld a, [hl]
  cp 17
  call z,.carrycase
  ld hl,ScoreState
  ld a,[hl]
  cp 1
  jp z,.loop
  ld hl,ShadowOAM+42
  inc [hl]
  dec d
  ret z
  jp .loop

.carrycase:
    ld a, 8
    ld [hl],a
    inc hl
    inc hl
    inc hl
    inc hl
    inc [hl]
    dec d
    ld hl,ScoreState
    ld a,1
    ld [hl],a
    ret 

.bigcarrycase:
  ld hl,ShadowOAM+42
  ld a, 8
  ld [hl],a
  inc hl
  inc hl
  inc hl
  inc hl
  ld [hl],a
  inc hl
  inc hl
  inc hl
  inc hl
  inc [hl]
  dec d
  ld hl,ScoreState
  ld a, 2
  ld [hl],a
  ld hl,Isninetynine
  ld a, 0
  ld [hl],a
  ret

.ifnine:
  ld hl,ShadowOAM+42
  ld a, [hl]
  cp 17
  call z,isnintynine
  ret

isnintynine:
  ld hl,Isninetynine
  ld a, 1
  ld [hl],a
  ret

RandomByte:
    ld a,[rDIV]
    xor b
    xor c
    xor d
    xor e
    xor h
    xor l
    xor [hl]
    and 7
    ret

ResetScore:
  ld hl,Score
  ld a, 0
  ld [hl], a
  ret

ResetTileid:
    ld hl,ShadowOAM+9
    inc hl
    ld [hl],6
    ld hl,ShadowOAM+13
    inc hl
    ld [hl],6
    ld hl,ShadowOAM+17
    inc hl
    ld [hl],6
    ld hl,ShadowOAM+21
    inc hl
    ld [hl],6
    ld hl,ShadowOAM+25
    inc hl
    ld [hl],6
    ld hl,ShadowOAM+29
    inc hl
    ld [hl],6
    ld hl,ShadowOAM+33
    inc hl
    ld [hl],6
    ld hl,ShadowOAM+37
    inc hl
    ld [hl],6
    ret

CheckGenerate:
    ld hl,ShadowOAM+9
    ld a, [hl]
    cp 200
    ret nz
    inc hl
    inc hl
    inc hl
    inc hl
    ld a, [hl]
    cp 200
    ret nz
    inc hl
    inc hl
    inc hl
    inc hl
    ld a, [hl]
    cp 200
    ret nz
    inc hl
    inc hl
    inc hl
    inc hl
    ld a, [hl]
    cp 200
    ret nz
    inc hl
    inc hl
    inc hl
    inc hl
    ld a, [hl]
    cp 200
    ret nz
    inc hl
    inc hl
    inc hl
    inc hl
    ld a, [hl]
    cp 200
    ret nz
    inc hl
    inc hl
    inc hl
    inc hl
    ld a, [hl]
    cp 200
    ret nz
    inc hl
    inc hl
    inc hl
    inc hl
    ld a, [hl]
    cp 200
    ret nz
    ld hl,Generate
    ld a, 1
    ld [hl],a
    ld a, [hl]
    cp 200
    ret nz
    inc hl
    inc hl
    inc hl
    inc hl
    ret

Regenearte:
    ld hl,Generate
    ld a, [hl]
    cp 1
    ret nz
    call ResetTileid
    call RandomByte
    or 0
    call z,changefirst
    cp 1
    call z,changesecond
    cp 2
    call z,changethird
    cp 3
    call z,changefourth
    cp 4
    call z,changefifth
    cp 5
    call z,changesixth
    cp 6
    call z,changeseventh
    cp 7
    call z,changeeighth
    ld hl,ShadowOAM+9
    ld [hl], 25
    inc hl
    inc hl
    inc hl
    inc hl
    ld [hl],42
    inc hl
    inc hl
    inc hl
    inc hl
    ld [hl],59
    inc hl
    inc hl
    inc hl
    inc hl
    ld [hl],76
    inc hl
    inc hl
    inc hl
    inc hl
    ld [hl],93
    inc hl
    inc hl
    inc hl
    inc hl
    ld [hl],110
    inc hl
    inc hl
    inc hl
    inc hl
    ld [hl],127
    inc hl
    inc hl
    inc hl
    inc hl
    ld [hl],145
    ld hl,Generate
    ld a, 0
    ld [hl],a
    ret
changefirst:
    ld hl,ShadowOAM+9
    inc hl
    ld [hl],7
    ret
changesecond:
    ld hl,ShadowOAM+13
    inc hl
    ld [hl],7
    ret
changethird:
    ld hl,ShadowOAM+17
    inc hl
    ld [hl],7
    ret
changefourth:
    ld hl,ShadowOAM+21
    inc hl
    ld [hl],7
    ret
changefifth:
    ld hl,ShadowOAM+25
    inc hl
    ld [hl],7
    ret
changesixth:
    ld hl,ShadowOAM+29
    inc hl
    ld [hl],7
    ret
changeseventh:
    ld hl,ShadowOAM+33
    inc hl
    ld [hl],7
    ret
changeeighth:
    ld hl,ShadowOAM+37
    inc hl
    ld [hl],7
    ret

UpdateScore:
      ld hl,ShadowOAM
      inc hl
      ld a, [hl]
      add 6
      ld c,a
      ld hl,ShadowOAM+9
      ld b,[hl]
      ld a,c
      cp b
      call z,.eaten
      ld a,c
      sub  12
      cp b
      call z,.eaten
      inc hl
      inc hl
      inc hl
      inc hl
      ld b,[hl]
      ld a,c
      cp b
      call z,.eaten
      ld a,c
      sub  12
      cp b
      call z,.eaten
      inc hl
      inc hl
      inc hl
      inc hl
      ld b,[hl]
      ld a,c
      cp b
      call z,.eaten
      ld a,c
      sub  12
      cp b
      call z,.eaten
      inc hl
      inc hl
      inc hl
      inc hl
      ld b,[hl]
      ld a,c
      cp b
      call z,.eaten
      ld a,c
      sub  12
      cp b
      call z,.eaten
      inc hl
      inc hl
      inc hl
      inc hl
      ld b,[hl]
      ld a,c
      cp b
      call z,.eaten
      ld a,c
      sub  12
      cp b
      call z,.eaten
      inc hl
      inc hl
      inc hl
      inc hl
      ld b,[hl]
      ld a,c
      cp b
      call z,.eaten
      ld a,c
      sub  12
      cp b
      call z,.eaten
      inc hl
      inc hl
      inc hl
      inc hl
      ld b,[hl]
      ld a,c
      cp b
      call z,.eaten
      ld a,c
      sub  12
      cp b
      call z,.eaten
      inc hl
      inc hl
      inc hl
      inc hl
      ld b,[hl]
      ld a,c
      cp b
      call z,.eaten
      ld a,c
      sub  12
      cp b
      call z,.eaten
      inc hl
      inc hl
      inc hl
      inc hl
      ret

.eaten:
    ld a, 200
    ld [hl],a
    ld e,l
    ld d,h
    inc hl
    ld a,[hl]
    cp 7
    jp z,.doublescore
    ld hl,Score
    inc [hl]
    ld l, e
    ld h, d
    ret
.doublescore:
    ld hl,Score
    inc [hl]
    inc [hl]
    ld l, e
    ld h, d
    ret

CopyShadowOAMtoOAM:
  ld hl, ShadowOAM
  ld de, _OAMRAM
  ld b, OBJCOUNT
.loop:
  ld a,[hl+]
  ld [de],a
  inc e
  ld a,[hl+]
  ld [de],a
  inc e
  ld a,[hl+]
  ld [de],a
  inc e
  ld a,[hl+]
  ld [de],a
  inc e
  dec b
  jr nz, .loop
  ret

UpdatePacman:
  ld a, [GameOver]
  and a
  jp nz, GameStop
  ld hl,ShadowOAM
  ld a, [Direction]
  and a   
  jr nz,.GoRight
  ld hl,Mandelay
  ld a,[hl]
  and a
  jp z,.loop2
  ld hl,Mandelay
  dec [hl]
  ld hl,ShadowOAM
  inc hl
  dec [hl]
  ld hl, ShadowOAM+1
  ld a,[hl]
  cp 8             ; if the X of pacman is -8, we change its X to 159 immediately
  jr z, .changeleft
  inc hl
  ld [hl], 1
  ret
.loop2:
  ld hl,Mandelay
  ld a, 4
  ld [hl],a
  ld hl, ShadowOAM+1
  ld a,[hl]
  cp 8             ; if the X of pacman is -8, we change its X to 159 immediately
  jr z, .changeleft
  inc hl
  ld [hl], 1
  ret

.changeleft:
  ld [hl], 152
  inc hl
  ld [hl], 1
  ret

.GoRight:
  ld hl,Mandelay
  ld a, [hl]
  and a
  jp z,.loop1
  ld hl,Mandelay
  dec [hl]
  ld hl,ShadowOAM
  inc hl
  inc [hl]
  ld hl, ShadowOAM+1
  ld a,[hl]
  cp 152           ; if the X of pacman is 167, we change its X to -8 immediately
  jr z, .changeright
  inc hl
  ld [hl], 0
  ret
.loop1:
  ld hl,Mandelay
  ld a, 4
  ld [hl],a
  ld hl, ShadowOAM+1
  ld a,[hl]
  cp 152           ; if the X of pacman is 167, we change its X to -8 immediately
  jr z, .changeright
  inc hl
  ld [hl], 0
  ret
.changeright:
  ld [hl], 8
  inc hl
  ld [hl], 0
  ret
  ; changeleft and changeright are to achieve that when pacman goes out of the screen in one side, it can show up on the other side immediately



UpdateMonster:
  ld a, [State]
  cp 2
  jp z,State3
  cp 1
  jp z,State2
  ld hl,Mondirection
  ld a,[hl]
  cp 1
  jp nz,.Leftcase
  ld hl, ShadowOAM+6
  ld a,3
  ld [hl],a
  dec hl
  inc [hl]
  ld a,[hl]
  cp 152
  call z,goto0
  ld hl,ShadowOAM+1
  ld b,[hl]
  ld hl,ShadowOAM+5
  ld c,[hl]
  ld a, b
  sub 6
  cp c
  call c,.reach
  ld hl,Cycle
  ld a, [hl]
  and a
  jp z,.change1
  dec [hl]
  ret

.Leftcase:
  ld hl, ShadowOAM+6
  ld a,2
  ld [hl],a
  dec hl
  dec [hl]
  ld a, [hl]
  cp 8
  call z,goto150
  ld hl,ShadowOAM+1
  ld b,[hl]
  ld hl,ShadowOAM+5
  ld c,[hl]
  ld a, c
  sub 6
  cp b
  call c,.reach
  ld hl,Cycle
  ld a, [hl]
  and a
  jp z,.change1
  dec [hl]
  ret
.change1:
  ld hl,State
  ld a, 1
  ld [hl], a
  ld hl,Cycle
  ld a, 120
  ld [hl], a
  ret

.reach:
  ld hl,GameOver
  ld a, 1
  ld [hl], a
  ret

goto0:
  ld hl,ShadowOAM+5
  ld a, 10
  ld [hl],a
  ret
goto150:
  ld hl,ShadowOAM+5
  ld a, 156
  ld [hl],a
  ret

State2:
  ld hl,Mondirection2
  ld a, [hl]
  cp 1
  jp nz,.Leftcase2
  ld a, [Mondelay]
  cp 0
  jr z, .here
  ld hl,Mondelay
  dec [hl]
  ld hl,ShadowOAM+5
  inc [hl]
  ld hl,ShadowOAM+6
  ld a,4
  ld [hl], a
  dec hl
  ld a,[hl]
  cp 152
  call z,goto0
  ld hl,Cycle
  ld a,[hl]
  and a
  jp z,.change2
  dec [hl]
  ld hl,ShadowOAM+1
  ld b,[hl]
  ld hl,ShadowOAM+5
  ld c,[hl]
  ld a, c
  sub 6
  cp b
  call z,.reach2
  ld a,c
  add 6
  cp b
  call z,.reach2
  ld a, c
  sub 5
  cp b
  call z,.reach2
  ld a,c
  add 5
  cp b
  call z,.reach2
  ld a, c
  sub 4
  cp b
  call z,.reach2
  ld a,c
  add 4
  cp b
  call z,.reach2
  ld a, c
  sub 3
  cp b
  call z,.reach2
  ld a,c
  add 3
  cp b
  call z,.reach2
  ld a, c
  sub 2
  cp b
  call z,.reach2
  ld a,c
  add 2
  cp b
  call z,.reach2
  ld a, c
  sub 1
  cp b
  call z,.reach2
  ld a,c
  add 1
  cp b
  call z,.reach2
  ret
.here:
  ld a,1
  ld [Mondelay],a
  ld hl,ShadowOAM+6
  ld a,4
  ld [hl], a
  dec hl
  ld a,[hl]
  cp 152
  call z,goto0
  ld hl,Cycle
  ld a,[hl]
  and a
  jp z,.change2
  dec [hl]
  ld hl,ShadowOAM+1
  ld b,[hl]
  ld hl,ShadowOAM+5
  ld c,[hl]
  ld a, c
  sub 6
  cp b
  call z,.reach2
  ld a,c
  add 6
  cp b
  call z,.reach2
  ld a, c
  sub 5
  cp b
  call z,.reach2
  ld a,c
  add 5
  cp b
  call z,.reach2
  ld a, c
  sub 4
  cp b
  call z,.reach2
  ld a,c
  add 4
  cp b
  call z,.reach2
  ld a, c
  sub 3
  cp b
  call z,.reach2
  ld a,c
  add 3
  cp b
  call z,.reach2
  ld a, c
  sub 2
  cp b
  call z,.reach2
  ld a,c
  add 2
  cp b
  call z,.reach2
  ld a, c
  sub 1
  cp b
  call z,.reach2
  ld a,c
  add 1
  cp b
  call z,.reach2
  ret


.Leftcase2:
  ld hl,Mondelay
  ld a, [hl]
  cp 0
  jp z,.here2
dec [hl]
ld hl,ShadowOAM+5
dec [hl]
ld hl,ShadowOAM+6
ld a,5
ld [hl], a
dec hl
ld a, [hl]
cp 8
call z,goto150
ld hl,Cycle
ld a,[hl]
and a
jp z,.change2
dec [hl]
ld hl,ShadowOAM+1
ld b,[hl]
ld hl,ShadowOAM+5
ld c,[hl]
ld a, c
sub 6
cp b
call z,.reach2
ld a,c
add 6
cp b
call z,.reach2
ld a, c
sub 5
cp b
call z,.reach2
ld a,c
add 5
cp b
call z,.reach2
ld a, c
sub 4
cp b
call z,.reach2
ld a,c
add 4
cp b
call z,.reach2
ld a, c
sub 3
cp b
call z,.reach2
ld a,c
add 3
cp b
call z,.reach2
ld a, c
sub 2
cp b
call z,.reach2
ld a,c
add 2
cp b
call z,.reach2
ld a, c
sub 1
cp b
call z,.reach2
ld a,c
add 1
cp b
call z,.reach2
  ret
.here2:
  ld a,1
  ld [Mondelay],a
  ld hl,ShadowOAM+6
  ld a,5
  ld [hl], a
  dec hl
  ld a, [hl]
  cp 8
  call z,goto150
  ld hl,Cycle
  ld a,[hl]
  and a
  jp z,.change2
  dec [hl]
  ld hl,ShadowOAM+1
  ld b,[hl]
  ld hl,ShadowOAM+5
  ld c,[hl]
  ld a, c
  sub 6
  cp b
  call z,.reach2
  ld a,c
  add 6
  cp b
  call z,.reach2
  ld a, c
  sub 5
  cp b
  call z,.reach2
  ld a,c
  add 5
  cp b
  call z,.reach2
  ld a, c
  sub 4
  cp b
  call z,.reach2
  ld a,c
  add 4
  cp b
  call z,.reach2
  ld a, c
  sub 3
  cp b
  call z,.reach2
  ld a,c
  add 3
  cp b
  call z,.reach2
  ld a, c
  sub 2
  cp b
  call z,.reach2
  ld a,c
  add 2
  cp b
  call z,.reach2
  ld a, c
  sub 1
  cp b
  call z,.reach2
  ld a,c
  add 1
  cp b
  call z,.reach2
  ret
.change2:
  ld hl,State
  ld a, 0
  ld [hl], a
  ld hl,Cycle
  ld a, 120
  ld [hl], a
  ret
.reach2:
  ld hl,Score
  inc [hl]
  inc [hl]
  inc [hl]
  inc [hl]
  inc [hl]
  inc [hl]
  inc [hl]
  inc [hl]
  inc [hl]
  inc [hl]
  ld hl,State
  ld a, 2
  ld [hl],2
  ld hl,Mondirection2
  ld a, [hl]
  ld hl,Mdirection
  ld [hl],a

State3:
  ld hl,ShadowOAM+6
  ld a, 19
  ld [hl],a
  ld hl,Mdirection
  ld a,[hl]
  cp 1
  jp nz,.Leftcase3
  ld hl,ShadowOAM+5
  inc [hl]
  ld a, [hl]
  cp 152
  jp z,.Turn
  ret
.Leftcase3:
  ld hl,ShadowOAM+5
  dec [hl]
  ld a,[hl]
  cp 8
  jp z,.Turn
  ret 
.Turn:
  ld hl,State
  ld a,0
  ld [hl],a
  ld hl,Cycle
  ld a, 120
  ld [hl],a
  ret

UpdateMondirection:
  ld hl,ShadowOAM+1
  ld b,[hl]
  ld hl,ShadowOAM+5
  ld a, [hl]
  cp b
  jp c,.Rightcase
  ld hl,Mondirection
  ld a, 0
  ld [hl], a
  ret

.Rightcase:
  ld hl,Mondirection
  ld a, 1
  ld [hl],a
  ret

UpdateMondirection2:
  ld hl,ShadowOAM+1
  ld b,[hl]
  ld hl,ShadowOAM+5
  ld c, [hl]
  ld a,c
  cp b
  jp c,.turnleft
  ld a, 1
  ld hl,Mondirection2
  ld [hl],a
  ret
.turnleft:
  ld a, 0
  ld hl,Mondirection2
  ld [hl],a
  ret




UpdateDirection:
  ; When A is pressed, change the direction
  ld hl, current
  bit 0, [hl]
  jr nz, .toggle
  ret 
  .toggle:
  ld a, [Direction]
  xor 1
  ld [Direction], a
  ret


judge666:
  ld hl,ShadowOAM+42
  ld a, [hl]
  cp 14
  ret nz
  ld hl,ShadowOAM+46
  ld a,[hl]
  cp 14
  ret nz
  ld hl,ShadowOAM+50
  ld a, [hl]
  cp 14
  ret nz
  ld hl,GameOver
  ld a, 1
  ld [hl], a
  ret

UpdateGameOver:
  ld hl, ShadowOAM 
  inc hl
  ld a, [hl]
  sub 6
  inc hl
  inc hl
  inc hl
  inc hl
  ld b, [hl]
  cp b
  jr z, .update
  inc a
  cp b
  jr z, .update
  inc a
  cp b
  jr z, .update
  inc a
  cp b
  jr z, .update
  inc a
  cp b
  jr z, .update
  inc a
  cp b
  jr z, .update
  ld hl, ShadowOAM
  inc hl
  ld a, [hl]
  add 6
  inc hl
  inc hl
  inc hl
  inc hl
  ld b, [hl]
  cp b
  jr z, .update
  dec a
  cp b
  jr z, .update
  dec a
  cp b
  jr z, .update
  dec a
  cp b
  jr z, .update
  dec a
  cp b
  jr z, .update
  dec a
  cp b
  jr z, .update
  ret 

.update:
  ld a, 1
  ld [GameOver], a
  ret

;When GameOver is 1, we keep running GameStop and first four lines of MainLoop until reset key is pressed
GameStop:
  ld hl, ShadowOAM
  call ResetOAM
  call SwitchBackground2
  call ResetGame
  jp MainLoop

ResetGame:
  ; if reset key is pressed, reset GameOver and Direction to 0 and Initialize the objects
  call readKeys
  ld hl, current
  bit 1, [hl]
  jr nz, .reset
  jp ResetGame
.reset:
  call ResetVariables
  push hl
  call InitializeObjects
  pop hl
  ld a, 2
  ld [currentBackground], a
  call SwitchBackground3
  ret 

;Function about background
CheckForKeyPress1:
  ld hl, current
  bit 1, [hl]
  ret z

  ld a, [currentBackground] 
  cp 1           
  ret nz      ;zero代表是开始页面
  call SwitchBackground1
  ld a,2      
  ld [currentBackground], a ; 更新背景页面为游戏页面
  ret

SwitchBackground1:  ;跳转到游戏页面
  ld a, LCDCF_OFF
  ld [rLCDC], a
  ld de, Background2 
  ld hl, _SCRN0
  ld bc, Background2End - Background2
  call CopyMemory 
  
  ld a, LCDCF_ON | LCDCF_OBJON | LCDCF_BGON | LCDCF_BG8000
  ld [rLCDC], a
  ret    
  
SwitchBackground2:           ;跳转到死亡页面
  ld a, LCDCF_OFF
  ld [rLCDC], a
  ld de, Background3 
  ld hl, _SCRN0
  ld bc, Background3End - Background3
  call CopyMemory 
  ld a, LCDCF_ON | LCDCF_OBJON | LCDCF_BGON | LCDCF_BG8000
  ld [rLCDC], a

  ret    

 SwitchBackground3:           ;跳转到游戏页面
  ld a, LCDCF_OFF
  ld [rLCDC], a
  ld de, Background2 
  ld hl, _SCRN0
  ld bc, Background2End - Background2
  call CopyMemory 
  
  ld a, LCDCF_ON | LCDCF_OBJON | LCDCF_BGON | LCDCF_BG8000
  ld [rLCDC], a
  ret     


CopyBGToVRAM:
  ld de, Background1
  ld hl, _SCRN0
  ld bc, Background1End - Background1
  call CopyMemory
  ret

CopyMemory:
  ; input:
  ; de : source
  ; hl : destination
  ; bc : how many bytes
  .copy:
    ld a,[de]
    inc de
    ld [hl],a
    inc hl
    dec bc
    ld a,b
    or c
    jr nz, .copy
    ret    

WaitVBlank:
  ld a, [rLY]
  cp 144
  jr nz, WaitVBlank
  ret

ResetOAM:
; input: HL: location of OAM or Shadow OAM
  ld b,40*4
  ld a,0
.loop:
  ld [hl],a
  inc hl
  dec b
  jr nz,.loop
  ret

CopyTileDataToVRAM:
  ld de, Tiles
  ld hl, _VRAM
  ld bc, TilesEnd - Tiles
.copy:
  ld a,[de]
  inc de
  ld [hl],a
  inc hl
  dec bc
  ld a,b
  or c
  jr nz, .copy
  ret

readKeys:
; Output:
; b : raw state:   pressing key triggers given action continuously
;                  as long as it is pressed
; c : rising edge: pressing key triggers given action only once,
;                  key must be released and pressed again
  ld    a,$20
  ldh   [rP1],a   
  ldh   a,[rP1]
  ldh   a,[rP1]
  cpl
  and   $0f         ; lower nibble has down, up, left, right
  swap	a           ; becomes high nibble
  ld	b,a
  ld    a,$10
  ldh   [rP1],a
  ldh   a,[rP1]
  ldh   a,[rP1]
  ldh   a,[rP1]
  ldh   a,[rP1]
  ldh   a,[rP1]
  ldh   a,[rP1]
  cpl
  and   $0f         ; lower nibble has start, select, B, A
  or    b
  ld    b,a

  ld    a,[previous]  ; load previous state
  xor   b	      ; result will be 0 if it's the same as current read
  and   b	      ; keep buttons that were pressed during this read only
  ld    [current],a   ; store result in "current" variable and c register
  ld    c,a
  ld    a,b           ; current state will be previous in next read
  ld    [previous],a

  ld    a,$30         ; reset rP1
  ldh   [rP1],a
  ret



