org 0x0100
jmp start

colors:
    ; Attribute format: Background (0) + Foreground Color (X)
    db 04h, 06h, 0Eh, 02h, 01h, 05h, 03h 
    ; Resulting colors: Red, Brown, Yellow, Green, Blue, Magenta, Cyan
    
; -------------------------------
clrScr:
    push ax
    push es
    push di
    push cx

    mov ax, 0xB800
    mov es, ax
    mov ax, 0x0720 ; White text on Black background ' '
    mov di, 0
    mov cx, 2000   
    cld
    rep stosw
    
    pop cx
    pop di
    pop es
    pop ax
    ret

;--------------------------------
GetNextColor:
    ; Retrieves the color attribute at [colors + si] and increments si.
    ; si wraps around to 0 after reaching 7.
    mov al, [colors + si]
    inc si
    cmp si, 7
    jl .done
    mov si, 0 ; Wrap around
.done:
    ret

; -----------------------------------------
; Subroutine: printBrick
; IN: DI = video offset (relative to ES:0)
;     AH = attribute (color)
; -----------------------------------------
printBrick:
    mov al, 0DBh     ; full block █
    mov [es:di], ax  ; Write character and attribute word
    ret

; -----------------------------------------
; Subroutine: printRow (3 characters wide, color cycling inside)
; IN: BX = starting row number (0 to N)
; -----------------------------------------
printRow:
    push ax
    push cx
    push di
    push si 

    mov ax, 0B800h
    mov es, ax

    ; Calculate offset = row * 160
    mov di, bx
    mov ax, 160
    mul di
    mov di, ax 

    mov cx, 13       ; 26 bricks per row (80 / 3 = 26.66)

nextBrick:
    ; Get the next color attribute for this brick
    call GetNextColor
    mov ah, al         ; AH now holds the brick's color
    
    ; 1. Print first char of the 3-wide brick
    call printBrick
    add di, 2
    
    ; 2. Print second char
    call printBrick
    add di, 2
    
    ; 3. Print third char
    call printBrick
    add di, 2
   
    ; 4. Print char 4
    call printBrick
    add di, 2
    
    ; 5. Print char 5
    call printBrick
    add di, 2
    
    ; 6. Print char 6
    call printBrick
    add di, 2
    
    loop nextBrick

    pop si
    pop di
    pop cx
    pop ax
    ret

; -----------------------------------------
; MAIN: draw 4 patterns of 3x2 bricks (8 rows total)
; -----------------------------------------
drawBricks:
    mov si, 0  ; Initialize color index pointer
    
    ; *** FIX: Draw only 4 patterns (total 8 rows) ***
    mov cx, 4  
    
nextPattern:
    push cx ; Save pattern counter
    
    ; Calculate starting row (0, 2, 4, 6)
    mov bl, 4
    sub bl, cl         ; Get loop count (4, 3, 2, 1)
    mov al, bl         
    mov ah, 0         
    mov bl, 2
    mul bl             ; AX = (4-CX) * 2 = 0, 2, 4, 6
    mov bx, ax         ; BX now holds the starting row number (0, 2, 4, 6)
    inc bx

    ; --- Save SI before drawing the first row of the brick (for 3x2 shape) ---
    push si 

    ; 1. DRAW FIRST ROW (Top half)
    call printRow      
    
    ; --- Restore SI to the starting color index for the second row ---
    pop si
    
    ; 2. DRAW SECOND ROW (Bottom half)
    inc bx             
    call printRow      
    
    ; --- Advance SI to start the next 3x2 pattern with a new color ---
    inc si
    cmp si, 7
    jl .si_done
    mov si, 0 ; Wrap SI if it exceeds 6
.si_done:
    ; -----------------------------------------------------------------

    pop cx
    loop nextPattern

    ret

start:
call clrScr
call drawBricks

; Exit to DOS
mov ax, 0x4c00
int 0x21