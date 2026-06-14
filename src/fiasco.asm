; FIAsco Intel Terminal - DOS .COM program for DOSBox Staging / real DOS
; Build: nasm -f bin src/fiasco.asm -o bin/FIASCO.COM
org 100h

start:
    mov ax,0013h
    int 10h
    call login_screen
    call main_menu
exit_program:
    mov ax,0003h
    int 10h
    mov dx,exitmsg
    mov ah,09h
    int 21h
    mov ax,4C00h
    int 21h

; ---------- screens ----------
login_screen:
    call cls
    mov si,title
    mov dh,2
    mov dl,3
    mov bl,0Ah
    call puts_at
    mov si,login1
    mov dh,6
    mov dl,5
    mov bl,07h
    call puts_at
    mov si,login2
    mov dh,8
    mov dl,5
    call puts_at
    mov si,login3
    mov dh,11
    mov dl,5
    mov bl,0Eh
    call puts_at
.wait:
    call key
    cmp al,'1'
    je .ok
    cmp al,27
    je exit_program
    jmp .wait
.ok:
    call cls
    mov si,authmsg
    mov dh,10
    mov dl,8
    mov bl,0Ah
    call puts_at
    call pause_short
    ret

main_menu:
.loop:
    call cls
    mov si,title
    mov dh,1
    mov dl,3
    mov bl,0Ah
    call puts_at
    mov si,menutxt
    mov dh,5
    mov dl,3
    mov bl,07h
    call puts_block
    call key
    cmp al,'1'
    je intel_reports
    cmp al,'2'
    je everon_map
    cmp al,'3'
    je briefings
    cmp al,'4'
    je mission_gen
    cmp al,'5'
    je exit_program
    cmp al,27
    je exit_program
    jmp .loop

intel_reports:
    call cls
    mov si,intel_title
    mov dh,1
    mov dl,3
    mov bl,0Eh
    call puts_at
    mov si,intel_txt
    mov dh,4
    mov dl,2
    mov bl,07h
    call puts_block
    call wait_return
    jmp main_menu

everon_map:
    call cls
    mov si,map_title
    mov dh,1
    mov dl,3
    mov bl,0Bh
    call puts_at
    mov si,map_txt
    mov dh,3
    mov dl,1
    mov bl,02h
    call puts_block
    call wait_return
    jmp main_menu

briefings:
    call cls
    mov si,brief_title
    mov dh,1
    mov dl,3
    mov bl,0Eh
    call puts_at
    mov si,brief_txt
    mov dh,4
    mov dl,2
    mov bl,07h
    call puts_block
    call wait_return
    jmp main_menu

mission_gen:
    call cls
    call rand3
    mov [r1],al
    call rand3
    mov [r2],al
    call rand3
    mov [r3],al
    mov si,gen_title
    mov dh,1
    mov dl,3
    mov bl,0Ch
    call puts_at
    mov si,gen_hdr
    mov dh,4
    mov dl,2
    mov bl,07h
    call puts_block
    mov dh,8
    mov dl,2
    mov bl,0Ah
    mov si,obj_label
    call puts_at
    mov al,[r1]
    mov bx,objectives
    call print_choice
    mov dh,10
    mov dl,2
    mov bl,0Ah
    mov si,loc_label
    call puts_at
    mov al,[r2]
    mov bx,locations
    call print_choice
    mov dh,12
    mov dl,2
    mov bl,0Ah
    mov si,comp_label
    call puts_at
    mov al,[r3]
    mov bx,complications
    call print_choice
    call wait_return
    jmp main_menu

; ---------- utilities ----------
cls:
    mov ax,0013h
    int 10h
    ret

key:
    xor ah,ah
    int 16h
    ret

wait_return:
    mov si,return_txt
    mov dh,23
    mov dl,5
    mov bl,08h
    call puts_at
    call key
    ret

pause_short:
    mov cx,0FFFFh
.p1: loop .p1
    ret

puts_at: ; si string, dh row, dl col, bl color
    mov ah,02h
    xor bh,bh
    int 10h
.puts:
    lodsb
    cmp al,0
    je .done
    cmp al,10
    je .newline
    mov ah,0Eh
    xor bh,bh
    int 10h
    jmp .puts
.newline:
    inc dh
    mov ah,02h
    xor bh,bh
    int 10h
    jmp .puts
.done:
    ret

puts_block:
    call puts_at
    ret

print_choice: ; al index 0..2, bx table of word pointers, current cursor already after label? set below
    push ax
    push bx
    mov ah,0
    shl ax,1
    add bx,ax
    mov si,[bx]
    ; continue from current cursor: read it then print at known dh/dl set by caller? Simpler use teletype loop.
.pc:
    lodsb
    cmp al,0
    je .done
    mov ah,0Eh
    xor bh,bh
    int 10h
    jmp .pc
.done:
    pop bx
    pop ax
    ret

rand3:
    mov ah,00h
    int 1Ah              ; CX:DX ticks since midnight
    mov ax,dx
    xor dx,dx
    mov bx,3
    div bx               ; DX remainder
    mov al,dl
    ret

; ---------- data ----------
title db 'F.I.A.S.C.O. INTEL TERMINAL  //  EVERON RESISTANCE NET 1989',0
login1 db 'PHOENIX SETUP UTILITY HANDOFF: NX20 FIELD NODE',0
login2 db 'LOGIN: FIA     PASSCODE: EVERON89',0
login3 db '[1] AUTHENTICATE FIELD OPERATOR     [ESC] SHUT DOWN',0
authmsg db 'ACCESS GRANTED - LOADING RESISTANCE ARCHIVE...',0
menutxt db '[1] FIA INTEL REPORTS',10,'[2] EVERON TACTICAL MAP',10,'[3] OPERATION BRIEFINGS',10,'[4] RANDOM MISSION GENERATOR',10,'[5] LOG OFF',10,10,'SELECT OPTION:',0
intel_title db 'FIA INTEL REPORTS',0
intel_txt db 'REPORT A-17: Soviet patrols rotate every 18 minutes near Montignac.',10,'REPORT C-04: Supply convoy uses coastal road after last light.',10,'REPORT K-11: Local informant marked a hidden cache by a stone wall.',10,'REPORT R-09: Radio traffic suggests a command post east of Morton.',0
map_title db 'EVERON TACTICAL MAP - LOW RES RECONSTRUCT',0
map_txt db '        N',10,'   Le Moule        Morton',10,'      ^              ^',10,'  ====|======road====|====',10,'  forest     valley      coast',10,'     \        [OBJ]       /',10,'      \__Montignac______/ ',10,'          \        /',10,'           \_Regina_',10,10,'Legend: ^ towns   ==== roads   [OBJ] current target zone',0
brief_title db 'OPERATION BRIEFINGS',0
brief_txt db 'BRIEF 01 - NIGHT HARVEST: recover ammunition before dawn.',10,'BRIEF 02 - BROKEN SPEAR: ambush armor support and withdraw.',10,'BRIEF 03 - BLACK LANTERN: photograph the officer roster.',10,'BRIEF 04 - GREEN WIRE: sabotage radio relay without civilian losses.',0
gen_title db 'RANDOM MISSION GENERATOR',0
gen_hdr db 'Use this as an Arma Reforger recording prompt. Re-roll by reopening.',0
obj_label db 'OBJECTIVE: ',0
loc_label db 'LOCATION : ',0
comp_label db 'COMPLICATION: ',0
obj0 db 'Steal fuel and demolish remaining drums.',0
obj1 db 'Capture an officer for prisoner exchange.',0
obj2 db 'Locate, photograph, and leave the depot intact.',0
loc0 db 'Montignac outskirts.',0
loc1 db 'Northern forest roadblock.',0
loc2 db 'Coastal radio station.',0
cmp0 db 'Civilian truck enters the area mid-operation.',0
cmp1 db 'Enemy flare team is active after first shot.',0
cmp2 db 'Extraction vehicle has only one working headlight.',0
objectives dw obj0,obj1,obj2
locations dw loc0,loc1,loc2
complications dw cmp0,cmp1,cmp2
return_txt db 'PRESS ANY KEY TO RETURN TO MAIN MENU',0
exitmsg db 'FIAsco Intel Terminal session closed.$'
r1 db 0
r2 db 0
r3 db 0
