;Memory Mapped 8*8 LED display simulator 
;Group number 16
;omar mahmoud 257749
;fares haytham 251430
;abdullah khataan 251657
;youseff mohamed 252823
;8086 intel processor  27/11/2026
.model small
org 100h
.stack 100h
.data


buffer DB 50, ?, 51 dup ('$')
FrameBuffer db 8 dup(0)
FramePixelBuffer db 8 dup(0)


newLine db 13, 10, "$"
EntryMsg db "welcome", 13, 10, "which option do you want to choose", 13, 10, "1. write scrolling text", 13, 10, "2. set a specific pixel", 13, 10, "3. clear a specific pixel", 13, 10, "4. exit", 13, 10, "$"
invalidMsg db 13, 10, "invalid input re-enter:", 13, 10, "$"
ScrollMsg db "what do you want to write? $"

; instead of asking for the rows and columns at the same time maybe we could ask for them seperately
RowMsg db 13, 10, "Enter row 0-7: $"
ColumnMsg db 13, 10, "Enter Column 0-7: $"
RowVal db 0
ColumnVal db 0


font_table:

; Character 0x20 ('Space')
    db 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00

; Character 0x41 ('A')
    db 0x18, 0x3C, 0x66, 0x66, 0x7E, 0x66, 0x66, 0x00
    
; Character 0x42 ('B')
    db 0x7C, 0x66, 0x66, 0x7C, 0x66, 0x66, 0x7C, 0x00
    
; Character 0x43 ('C')
    db 0x3C, 0x66, 0x60, 0x60, 0x60, 0x66, 0x3C, 0x00

; Character 0x44 ('D')
    db 0x78, 0x6C, 0x66, 0x66, 0x66, 0x6C, 0x78, 0x00

; Character 0x45 ('E')
    db 0x7E, 0x62, 0x60, 0x7C, 0x60, 0x62, 0x7E, 0x00

; Character 0x46 ('F')
    db 0x7E, 0x62, 0x60, 0x7C, 0x60, 0x60, 0x60, 0x00

; Character 0x47 ('G')
    db 0x3C, 0x66, 0x60, 0x6E, 0x66, 0x66, 0x3E, 0x00

; Character 0x48 ('H')
    db 0x66, 0x66, 0x66, 0x7E, 0x66, 0x66, 0x66, 0x00

; Character 0x49 ('I')
    db 0x3E, 0x0C, 0x0C, 0x0C, 0x0C, 0x0C, 0x3E, 0x00

; Character 0x4A ('J')
    db 0x1E, 0x06, 0x06, 0x06, 0x06, 0x66, 0x3C, 0x00

; Character 0x4B ('K')
    db 0x66, 0x6C, 0x78, 0x70, 0x78, 0x6C, 0x66, 0x00

; Character 0x4C ('L')
    db 0x60, 0x60, 0x60, 0x60, 0x60, 0x62, 0x7E, 0x00

; Character 0x4D ('M')
    db 0x66, 0x7E, 0x7E, 0x66, 0x66, 0x66, 0x66, 0x00

; Character 0x4E ('N')
    db 0x66, 0x76, 0x7E, 0x7E, 0x6E, 0x66, 0x66, 0x00

; Character 0x4F ('O')
    db 0x3C, 0x66, 0x66, 0x66, 0x66, 0x66, 0x3C, 0x00

; Character 0x50 ('P')
    db 0x7C, 0x66, 0x66, 0x7C, 0x60, 0x60, 0x60, 0x00

; Character 0x51 ('Q')
    db 0x3C, 0x66, 0x66, 0x66, 0x6E, 0x6C, 0x3E, 0x02

; Character 0x52 ('R')
    db 0x7C, 0x66, 0x66, 0x7C, 0x78, 0x6C, 0x66, 0x00

; Character 0x53 ('S')
    db 0x3E, 0x60, 0x3C, 0x06, 0x06, 0x66, 0x3C, 0x00

; Character 0x54 ('T')
    db 0x7E, 0x18, 0x18, 0x18, 0x18, 0x18, 0x18, 0x00

; Character 0x55 ('U')
    db 0x66, 0x66, 0x66, 0x66, 0x66, 0x66, 0x3C, 0x00

; Character 0x56 ('V')
    db 0x66, 0x66, 0x66, 0x66, 0x66, 0x3C, 0x18, 0x00

; Character 0x57 ('W')
    db 0x66, 0x66, 0x66, 0x66, 0x7E, 0x7E, 0x66, 0x00

; Character 0x58 ('X')
    db 0x66, 0x66, 0x3C, 0x18, 0x3C, 0x66, 0x66, 0x00

; Character 0x59 ('Y')
    db 0x66, 0x66, 0x66, 0x3C, 0x18, 0x18, 0x18, 0x00

; Character 0x5A ('Z')
    db 0x7E, 0x06, 0x0C, 0x18, 0x30, 0x60, 0x7E, 0x00


.code

Menu:
    mov dx, offset EntryMsg
    mov ah, 09h
    int 21h
    
    lea dx, buffer
    mov ah, 0Ah
    int 21h
    
    mov dl, [buffer + 2]
    cmp dl, 31h 
    je  scrollingtext  ; not fully implemented only needs to store the found characters into a frame buffer that is then displayed
    
    cmp dl, 32h
    je setPixel ; Implemented ;)
    
    cmp dl, 33h
    je ClearPixel ; new feature to clear pixels, Maybe add something to fully clear matrix?

    cmp dl, 34h
    je Exitprogram
    
    invalidinput:
    mov dx, offset invalidMsg
    mov ah, 09h
    int 21h
    jmp menu
    
    
scrollingtext:
    mov dx, offset newline
    mov ah, 09h
    int 21h
    mov dx, offset scrollMsg
    mov ah, 09h
    int 21h    
    mov dx, offset newline
    mov ah, 09h
    int 21h  
    
    
; getting a string input from user to display max 50 characters
	xor ax, ax     ; clearing ax from garbage data
	mov ah, 0Ah    ; loading the "read a buffered string input" function 
	mov dx, offset buffer
	int 21h
	
	mov dx, offset newline
    mov ah, 09h
    int 21h
    
	call draw_char  
	
	jmp Menu
		
draw_char proc  uses ax, cx, bx, di, si ; di and si have the actual adresses but are used in the memory instead of the stack
    
    lea si, buffer + 2 
	xor cx, cx
	mov cl, [buffer + 1]    ; buffer +1 holds the address of the length of the string
	cmp cx, 0               ; if nothing is inputted
	je ExitDraw

	drawloop:
	    
	    mov al,[si]
	     
        push cx

	    call checkcharacter

	    lea di, framebuffer
	    mov cx, 8
	    
	    copychar:
	    mov al, [bx]
	    mov [Di], al
	    
	    inc bx
	    inc di
	    
	     
	    loop copychar
	    
	    inc si     ; check the next character by incrementing the address
        pop cx
        
        call displayFrameBuffer
        
	loop drawloop
    
        
        
    ExitDraw:
    ret
draw_char endp    

    
    
CheckCharacter proc     ; this checks if the character's ASCII is within the range of our font table and returns the index of it when it does find it 
    
	cmp al, 20h
	je characterIsSpace

    cmp al, 61h             ; Compare with 'a'
    jl  check_uppercase
    cmp al, 7Ah             ; Compare with 'z'
    jg  check_uppercase
    and al, 0DFh

check_uppercase:
    cmp al, 41h             ; Compare with 'A'
    jl  invalid_char
    cmp al, 5Ah             ; Compare with 'Z'
    jg  invalid_char

    ; Step 4: Calculate Table Index
    ; Index = (Char - 'A') + 1  -> Because Space is at index 0
    sub al, 41h             ; AL = 0 for 'A', 1 for 'B', etc.
    inc al                  ; AL = 1 for 'A', 2 for 'B', etc.
    jmp calculate_address

characterIsSpace:
    mov al, 0               ; Space maps exactly to index 0
    jmp calculate_address

invalid_char:
    mov al, 0               ; Fallback safely to Space for bad characters

calculate_address:
    ; Step 5: Multiply Index by 8 (since each character is 8 bytes wide)
    ; We use bit-shifting because 'shl' is faster than 'mul' on the 8086
    xor ah, ah              ; Clear AH so AX cleanly holds the 16-bit Index
    mov cl, 3               ; Set up shift count (2^3 = 8)
    shl ax, cl              ; AX = Index * 8 (This is our byte offset)

    ; Step 6: Add offset to base address of the font table
    mov bx, offset font_table
    add bx, ax              ; BX = Base Address + Offset
	ret
CheckCharacter endp


DisplayFrameBuffer PROC
    push ax
    push bx
    push cx
    push dx
    push si

    lea si, FrameBuffer
    mov cx, 8              ; 8 rows

displayRows:
    mov bl, [si]           ; get the current row
    mov bh, 80h            ; start with the leftmost bit

    push cx
    mov cx, 8              ; 8 pixels per row

displayPixels:
    test bl, bh            ; is this pixel ON?
    JZ pixelOff

pixelOn:
    mov dl, '#'
    jmp printPixel

pixelOff:
    mov dl, '.'

printPixel:
    mov ah, 02h
    int 21h                ; print character

    shr bh, 1              ; check the next bit
    loop displayPixels

    pop cx

    ; Move to the next row
    inc si
    
    mov dx, offset newline
    mov ah, 09h
    int 21h

    loop displayRows

    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret
DisplayFrameBuffer endp



setPixel:
    ; Get Row
    mov dx, offset RowMsg
    mov ah, 09h
    int 21h

    ; Read char, make sure it's between 0 and 7, then convert to int
    mov ah, 01h
    int 21h
    cmp al, '0'
    jb WrongCoord
    cmp al, '7'
    ja WrongCoord
    sub al, '0'
    mov RowVal, al

    ; Get Column
    mov dx, offset ColumnMsg
    mov ah, 09h
    int 21h

    ; Read char, make sure it's between 0 and 7, then convert to int
    mov ah, 01h
    int 21h
    cmp al, '0'
    jb WrongCoord
    cmp al, '7'
    ja WrongCoord
    sub al, '0'
    mov ColumnVal, al

    ; set the column val
    mov al, 10000000b
    mov cl, ColumnVal
    shr al, cl

    ; change the actual row
    xor bx, bx
    mov bl, RowVal
    or [framePixelbuffer + bx], al
    call PrintMatrix
    jmp menu

ClearPixel:
    ; Get Row
    mov dx, offset RowMsg
    mov ah, 09h
    int 21h

    ; Read char, make sure it's between 0 and 7, then convert to int
    mov ah, 01h
    int 21h
    cmp al, '0'
    jb WrongCoord
    cmp al, '7'
    ja WrongCoord
    sub al, '0'
    mov RowVal, al

    ; Get Column
    mov dx, offset ColumnMsg
    mov ah, 09h
    int 21h

    ; Read char, make sure it's between 0 and 7, then convert to int
    mov ah, 01h
    int 21h
    cmp al, '0'
    jb WrongCoord
    cmp al, '7'
    ja WrongCoord
    sub al, '0'
    mov ColumnVal, al

    ; set the column val
    mov al, 10000000b
    mov cl, ColumnVal
    shr al, cl

    not al ; we do this plus and and instead of or to clear the bit

    ; change the actual row
    xor bx, bx
    mov bl, RowVal
    and [framePixelbuffer + bx], al
    call PrintMatrix
    jmp menu


 WrongCoord:
    mov dx, offset invalidMsg
    mov ah, 09h
    int 21h
    jmp setPixel    

;----------Idk if  this should be used for both main functions or just setpixel------------------
PrintMatrix proc uses ax, bx, cx, dx, si
    ; NewLine
    mov dx, offset newLine
    mov ah, 09h
    int 21h

    xor si, si                  ; SI = row index (0 to 7)

row_loop:
    mov bl, [FramePixelBuffer + si]  ; load 8 pixels for the current row into BL
    mov cx, 8                   ; inner loop counter: 8 columns per row

col_loop:
    shl bl, 1                   ; shift leftmost bit into Carry Flag (CF)
    jc  pixel_on                ; if CF = 1, pixel is lit

    mov dl, '.'                 ; CF = 0: pixel is off
    jmp print_pixel

pixel_on:
    mov dl, '#'                 ; CF = 1: pixel is on

print_pixel:
    mov ah, 02h                 
    int 21h
    loop col_loop               

    ; go to next line
    mov dx, offset newLine
    mov ah, 09h
    int 21h

    inc si                      ; advance to next row (0..7)
    cmp si, 8
    jl  row_loop                ; repeat until all 8 rows are printed

    ret
PrintMatrix endp



Exitprogram:
mov ah, 4ch
int 21h

end
