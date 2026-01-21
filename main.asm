.model small
.stack 100h

.data
    ; Password system
    password        db 20 dup(0)
    password_len    db 0
    username        db 20 dup(0)
    username_len    db 0
    input_buffer    db 20 dup(0)
    input_length    db 0
    
    ; Game variables
    paddle_x        dw 35
    arrow_x         dw 0
    arrow_y         dw 0
    arrow_active    db 0
    score           dw 0
    current_level   db 1
    chances         db 3
    paddle_color    db 0Fh  ; Default white
    color_index     db 0    ; Index for cycling colors
    
    ; Color cycle for level 2
    color_cycle     db  09h,0Ch, 0Eh, 0Ah  ; Blue, Red,Yellow,Green
    
    ; Bricks (2 rows, 8 columns = 16 bricks)
    bricks          db 16 dup(1)
    brick_colors    db 16 dup(0Eh)  ; Colors for level 2
    
    ; Messages
    username_prompt db 'Enter Username: $'
    password_prompt db 'Set Password: $'
    confirm_prompt  db 'Confirm Password: $'
    mismatch_msg    db 'Passwords do not match! Try again.$'
setup_complete  db 'Account created! Starting game...$'
    score_msg       db 'Score: $'
    level_msg       db 'Level: $'
    chances_msg     db 'Chances: $'
    controls_msg    db 'ARROWS: Move  SPACE: Shoot  ESC: Exit  L: Skip Level$'
    
    ; Level complete messages
    level1_complete db 'LEVEL 1 COMPLETE!$'
    level2_start    db 'LEVEL 2: COLOR MATCH!$'
    level2_info     db 'Match paddle color with brick!$'
    press_key_msg   db 'Press any key to continue...$'
    
    ; Instructions
    inst_title      db 'GAME INSTRUCTIONS$'
    inst_1          db 'LEVEL 1: Break all bricks$'
    inst_2          db 'LEVEL 2: Match paddle color with brick$'
    inst_3          db 'Controls:$'
    inst_4          db '  LEFT/RIGHT Arrows: Move paddle$'
    inst_5          db '  SPACE: Shoot arrow$'
    inst_6          db '  ESC: Exit game$'
    inst_7          db '  L: Skip to next level$'
    inst_8          db 'Level 2: 3 chances for wrong color$'
    
    ; Exit confirmation messages
    exit_title      db 'EXIT GAME$'
    exit_score_msg  db 'Your Score: $'
    exit_question   db 'Do you really want to exit?$'
    exit_yes        db 'YES (Y)$'
    exit_no         db 'NO (N)$'
    
    ; Welcome messages
    welcome_msg1    db 'BREAKOUT GAME$'
    welcome_msg2    db 'Amber Shahzadi (001)$'
    welcome_msg3    db 'Press I for Instructions, Any key to start$'

.code
main proc
    mov ax, @data
    mov ds, ax
    
    ; Colored screen with name
    call InstantColoredScreen
    
    ; Username and Password setup
    call UsernamePasswordSetup
    ; Start game
    call GameScreen
    
    ; Exit
    mov ah, 4ch
    int 21h
main endp

; ============================================
; INSTANT COLORED SCREEN
; ============================================
InstantColoredScreen proc
    push ax
    push bx
    push cx
    push dx
    push es
    push di
    push si
    
    ; Text mode 3
    mov ax, 0003h
    int 10h
    
    ; Video memory access
    mov ax, 0B800h
    mov es, ax
    xor di, di
    
    ; Fill screen with cyan background
    mov ax, 3F20h
    mov cx, 2000
    cld
    rep stosw
    
    ; Top border (row 2)
    mov di, (2 * 80 + 5) * 2
    mov cx, 70
    mov ax, 0EDBh
draw_top:
    mov es:[di], ax
    add di, 2
    loop draw_top
    
    ; Bottom border (row 20)
    mov di, (20 * 80 + 5) * 2
    mov cx, 70
draw_bottom:
    mov ax, 0EDBh
    mov es:[di], ax
    add di, 2
    loop draw_bottom
    
    ; Left border
    mov cx, 18
    mov di, (2 * 80 + 5) * 2
draw_left:
    mov ax, 0EDBh
    mov es:[di], ax
    add di, 160
    loop draw_left
    
    ; Right border
    mov cx, 18
    mov di, (2 * 80 + 74) * 2
draw_right:
    mov ax, 0EDBh
    mov es:[di], ax
    add di, 160
    loop draw_right
    
    ; Display "BREAKOUT GAME"
    mov ah, 02h
    mov bh, 0
    mov dh, 8
    mov dl, 32
    int 10h
    
    lea dx, welcome_msg1
    mov ah, 09h
    int 21h
    
    ; Display "Amber Shahzadi (001)"
    mov ah, 02h
    mov dh, 10
    mov dl, 30
    int 10h
    
    lea dx, welcome_msg2
    mov ah, 09h
    int 21h
    
    ; Display "Press I for Instructions..."
    mov ah, 02h
    mov dh, 13
    mov dl, 20
    int 10h
    
    lea dx, welcome_msg3
    mov ah, 09h
    int 21h
    
    ; Wait for key
    mov ah, 00h
    int 16h
    
    ; Check if 'I' or 'i' pressed
    cmp al, 'I'
    je show_instructions_now
    cmp al, 'i'
    je show_instructions_now
    
    jmp skip_instructions
    
show_instructions_now:
    call ShowInstructions
    
skip_instructions:
    pop si
    pop di
    pop es
    pop dx
    pop cx
    pop bx
    pop ax
    ret
InstantColoredScreen endp

; ============================================
; SHOW INSTRUCTIONS
; ============================================
ShowInstructions proc
    push ax
    push bx
    push cx
    push dx
    push es
    push di
    
    mov ax, 0B800h
    mov es, ax
    
    ; Clear center area
    mov di, (3 * 80 + 6) * 2
    mov cx, 17
clear_inst_rows:
    push cx
    push di
    mov cx, 68
    mov ax, 3F20h
clear_inst_row:
    mov es:[di], ax
    add di, 2
    loop clear_inst_row
    pop di
    add di, 160
    pop cx
    loop clear_inst_rows
    
    ; Display instructions
    mov ah, 02h
    mov bh, 0
    mov dh, 4
    mov dl, 28
    int 10h
    lea dx, inst_title
    mov ah, 09h
    int 21h
    
    mov ah, 02h
    mov dh, 6
    mov dl, 10
    int 10h
    lea dx, inst_1
    mov ah, 09h
    int 21h
    
    mov ah, 02h
    mov dh, 7
    mov dl, 10
    int 10h
    lea dx, inst_2
    mov ah, 09h
    int 21h
    
    mov ah, 02h
    mov dh, 9
    mov dl, 10
    int 10h
    lea dx, inst_3
    mov ah, 09h
    int 21h
    
    mov ah, 02h
    mov dh, 10
    mov dl, 12
    int 10h
    lea dx, inst_4
    mov ah, 09h
    int 21h
    
    mov ah, 02h
    mov dh, 11
    mov dl, 12
    int 10h
    lea dx, inst_5
    mov ah, 09h
    int 21h
    
    mov ah, 02h
    mov dh, 12
    mov dl, 12
    int 10h
    lea dx, inst_6
    mov ah, 09h
    int 21h
    
    mov ah, 02h
    mov dh, 13
    mov dl, 12
    int 10h
    lea dx, inst_7
    mov ah, 09h
    int 21h
    
    mov ah, 02h
    mov dh, 15
    mov dl, 10
    int 10h
    lea dx, inst_8
    mov ah, 09h
    int 21h
    
    mov ah, 02h
    mov dh, 17
    mov dl, 23
    int 10h
    lea dx, press_key_msg
    mov ah, 09h
    int 21h
    
    ; Wait for key
    mov ah, 00h
    int 16h
    
    ; Clear all instruction text completely
    mov ax, 0B800h
    mov es, ax
    
    mov di, (3 * 80 + 6) * 2
    mov cx, 17
clear_all_inst_rows:
    push cx
    push di
    mov cx, 68
    mov ax, 3F20h
clear_all_inst_row:
    mov es:[di], ax
    add di, 2
    loop clear_all_inst_row
    pop di
    add di, 160
    pop cx
    loop clear_all_inst_rows
    
    pop di
    pop es
    pop dx
    pop cx
    pop bx
    pop ax
    ret
ShowInstructions endp

; ============================================
; USERNAME AND PASSWORD SETUP
; ============================================
UsernamePasswordSetup proc
    push ax
    push bx
    push cx
    push dx
    push es
    push di
    push si
    
    ; Video memory access
    mov ax, 0B800h
    mov es, ax
    
try_password_again:
    ; Clear previous text area (rows 8-14)
    mov di, (8 * 80 + 6) * 2
    mov cx, 7
clear_text_rows:
    push cx
    push di
    mov cx, 68
    mov ax, 3F20h
clear_row_loop:
    mov es:[di], ax
    add di, 2
    loop clear_row_loop
    pop di
    add di, 160
    pop cx
    loop clear_text_rows
    
    ; Display title
    mov ah, 02h
    mov bh, 0
    mov dh, 8
    mov dl, 32
    int 10h
    
    lea dx, welcome_msg1
    mov ah, 09h
    int 21h
    
    ; Display name
    mov ah, 02h
    mov dh, 9
    mov dl, 30
    int 10h
    
    lea dx, welcome_msg2
    mov ah, 09h
    int 21h
    
    ; ===== GET USERNAME =====
    mov ah, 02h
    mov dh, 11
    mov dl, 28
    int 10h
    
    lea dx, username_prompt
    mov ah, 09h
    int 21h
    
    ; Get username input
    lea di, username
    xor cx, cx
    
get_username:
    mov ah, 08h
    int 21h
    
    cmp al, 0Dh
    je username_done
    
    cmp al, 08h
    je handle_username_backspace
    
    cmp cx, 15
    jge get_username
    
    mov [di], al
    inc di
    inc cx
    
    mov ah, 02h
    mov dl, al
    int 21h
    
    jmp get_username
    
handle_username_backspace:
    cmp cx, 0
    je get_username
    
    dec di
    dec cx
    
    mov ah, 02h
    mov dl, 08h
    int 21h
    mov dl, ' '
    int 21h
    mov dl, 08h
    int 21h
    
    jmp get_username
    
username_done:
    mov byte ptr [di], 0
    mov username_len, cl
    
    ; ===== SET PASSWORD =====
    mov ah, 02h
    mov dh, 12
    mov dl, 28
    int 10h
    
    lea dx, password_prompt
    mov ah, 09h
    int 21h
    
    ; Get password input
    lea di, password
    xor cx, cx
    
get_password:
    mov ah, 08h
    int 21h
    
    cmp al, 0Dh
    je password_done
    
    cmp al, 08h
    je handle_password_backspace
    
    cmp cx, 15
    jge get_password
    
    mov [di], al
    inc di
    inc cx
    
    mov ah, 02h
    mov dl, '*'
    int 21h
    
    jmp get_password
    
handle_password_backspace:
    cmp cx, 0
    je get_password
    
    dec di
    dec cx
    
    mov ah, 02h
    mov dl, 08h
    int 21h
    mov dl, ' '
    int 21h
    mov dl, 08h
    int 21h
    
    jmp get_password
    
password_done:
    mov byte ptr [di], 0
    mov password_len, cl
    
    ; ===== CONFIRM PASSWORD =====
    mov ah, 02h
    mov dh, 13
    mov dl, 25
    int 10h
    
    lea dx, confirm_prompt
    mov ah, 09h
    int 21h
    
    ; Get confirmation input
    lea di, input_buffer
    xor cx, cx
    
get_confirm:
    mov ah, 08h
    int 21h
    
    cmp al, 0Dh
    je confirm_done
    
    cmp al, 08h
    je handle_confirm_backspace
    
    cmp cx, 15
    jge get_confirm
    
    mov [di], al
    inc di
    inc cx
    
    mov ah, 02h
    mov dl, '*'
    int 21h
    
    jmp get_confirm
    
handle_confirm_backspace:
    cmp cx, 0
    je get_confirm
    
    dec di
    dec cx
    
    mov ah, 02h
    mov dl, 08h
    int 21h
    mov dl, ' '
    int 21h
    mov dl, 08h
    int 21h
    
    jmp get_confirm
    
confirm_done:
    mov byte ptr [di], 0
    mov input_length, cl
    
    ; Check if passwords match
    call CheckPasswordMatch
    cmp al, 1
    je PasswordsMatch
    
    ; Passwords don't match
    mov ah, 02h
    mov bh, 0
    mov dh, 14
    mov dl, 20
    int 10h
    
    lea dx, mismatch_msg
    mov ah, 09h
    int 21h
    
    ; Wait 2 seconds
    mov cx, 0Fh
    mov dx, 4240h
    mov ah, 86h
    int 15h
    
    jmp try_password_again
    
PasswordsMatch:
    ; Clear the setup area
    mov ax, 0B800h
    mov es, ax
    
    ; Clear rows 8-14
    mov di, (8 * 80 + 6) * 2
    mov cx, 7
clear_setup_text:
    push cx
    push di
    mov cx, 68
    mov ax, 3F20h
clear_setup_row:
    mov es:[di], ax
    add di, 2
    loop clear_setup_row
    pop di
    add di, 160
    pop cx
    loop clear_setup_text
    
    ; Show success message
    mov ah, 02h
    mov bh, 0
    mov dh, 11
    mov dl, 22
    int 10h
    
    lea dx, setup_complete
    mov ah, 09h
    int 21h
    
    ; SHORT DELAY
    mov cx, 9h
DelayLoop:
    nop
    loop DelayLoop
    
    pop si
    pop di
    pop es
    pop dx
    pop cx
    pop bx
    pop ax
    ret
UsernamePasswordSetup endp
; ============================================
; INITIALIZE LEVEL 2 COLORS
; ============================================
InitLevel2Colors proc
    push si
    push cx
    push ax
    
    lea si, brick_colors
    
    ; Set colorful bricks (Red, Green, Blue, Yellow pattern)
    mov byte ptr [si+0], 0Ch   ; Red
    mov byte ptr [si+1], 0Ah   ; Green
    mov byte ptr [si+2], 09h   ; Blue
    mov byte ptr [si+3], 0Eh   ; Yellow
    mov byte ptr [si+4], 0Ch   ; Red
    mov byte ptr [si+5], 0Ah   ; Green
    mov byte ptr [si+6], 09h   ; Blue
    mov byte ptr [si+7], 0Eh   ; Yellow
    
    mov byte ptr [si+8], 0Ah   ; Green
    mov byte ptr [si+9], 09h   ; Blue
    mov byte ptr [si+10], 0Eh  ; Yellow
    mov byte ptr [si+11], 0Ch  ; Red
    mov byte ptr [si+12], 0Ah  ; Green
    mov byte ptr [si+13], 09h  ; Blue
    mov byte ptr [si+14], 0Eh  ; Yellow
    mov byte ptr [si+15], 0Ch  ; Red
    
    ; Initialize paddle with first color (Red)
    mov color_index, 0
    mov paddle_color, 0Ch
    
    pop ax
    pop cx
    pop si
    ret
InitLevel2Colors endp

; ============================================
; LEVEL COMPLETE SCREEN
; ============================================
ShowLevelComplete proc
    push ax
    push bx
    push cx
    push dx
    push es
    push di
    
    mov ax, 0B800h
    mov es, ax
    
    ; Clear center area
    mov di, (8 * 80 + 6) * 2
    mov cx, 7
clear_complete_rows:
    push cx
    push di
    mov cx, 68
    mov ax, 3F20h
clear_complete_row:
    mov es:[di], ax
    add di, 2
    loop clear_complete_row
    pop di
    add di, 160
    pop cx
    loop clear_complete_rows
    
    ; Display "LEVEL 1 COMPLETE!"
    mov ah, 02h
    mov bh, 0
    mov dh, 10
    mov dl, 28
    int 10h
    lea dx, level1_complete
    mov ah, 09h
    int 21h
    
    ; Display "Press any key..."
    mov ah, 02h
    mov dh, 12
    mov dl, 23
    int 10h
    lea dx, press_key_msg
    mov ah, 09h
    int 21h
    
    ; Wait for key
    mov ah, 00h
    int 16h
    
    ; Clear again and show Level 2 info
    mov di, (8 * 80 + 6) * 2
    mov cx, 7
clear_info_rows:
    push cx
    push di
    mov cx, 68
    mov ax, 3F20h
clear_info_row:
    mov es:[di], ax
    add di, 2
    loop clear_info_row
    pop di
    add di, 160
    pop cx
    loop clear_info_rows
    
    ; Display "LEVEL 2: COLOR MATCH!"
    mov ah, 02h
    mov dh, 9
    mov dl, 26
    int 10h
    lea dx, level2_start
    mov ah, 09h
    int 21h
    
    ; Display "Match paddle color with brick!"
    mov ah, 02h
    mov dh, 11
    mov dl, 22
    int 10h
    lea dx, level2_info
    mov ah, 09h
    int 21h
    
    ; Display "Press any key..."
    mov ah, 02h
    mov dh, 13
    mov dl, 23
    int 10h
    lea dx, press_key_msg
    mov ah, 09h
    int 21h
    
    ; Wait for key
    mov ah, 00h
    int 16h
    
    pop di
    pop es
    pop dx
    pop cx
    pop bx
    pop ax
    ret
ShowLevelComplete endp

; ============================================
; EXIT CONFIRMATION BOX
; ============================================
ExitConfirmation proc
    push bx
    push cx
    push dx
    push es
    push di
    push si
    
    mov ax, 0B800h
    mov es, ax
    
    ; Draw yellow box border
    mov di, (9 * 80 + 25) * 2
    mov cx, 30
    mov ax, 0EDBh
draw_exit_top:
    mov es:[di], ax
    add di, 2
    loop draw_exit_top
    
    ; Fill box with yellow background
    mov cx, 5
    mov di, (10 * 80 + 25) * 2
fill_exit_box:
    push cx
    push di
    mov cx, 30
    mov ax, 0E20h
fill_exit_row:
    mov es:[di], ax
    add di, 2
    loop fill_exit_row
    pop di
    add di, 160
    pop cx
    loop fill_exit_box
    
    ; Bottom border
    mov di, (15 * 80 + 25) * 2
    mov cx, 30
    mov ax, 0EDBh
draw_exit_bottom:
    mov es:[di], ax
    add di, 2
    loop draw_exit_bottom
    
    ; Left border
    mov cx, 5
    mov di, (10 * 80 + 25) * 2
draw_exit_left:
    mov ax, 0EDBh
    mov es:[di], ax
    add di, 160
    loop draw_exit_left
    
    ; Right border
    mov cx, 5
    mov di, (10 * 80 + 54) * 2
draw_exit_right:
    mov ax, 0EDBh
    mov es:[di], ax
    add di, 160
    loop draw_exit_right
    
    ; Display messages
    mov ah, 02h
    mov bh, 0
    mov dh, 10
    mov dl, 35
    int 10h
    mov ah, 09h
    lea dx, exit_title
    int 21h
    
    mov ah, 02h
    mov dh, 11
    mov dl, 30
    int 10h
    lea dx, exit_score_msg
    mov ah, 09h
    int 21h
    
    mov ax, score
    call PrintNumber
    
    mov ah, 02h
    mov dh, 12
    mov dl, 27
    int 10h
    lea dx, exit_question
    mov ah, 09h
    int 21h
    
    mov ah, 02h
    mov dh, 13
    mov dl, 30
    int 10h
    lea dx, exit_yes
    mov ah, 09h
    int 21h
    
    mov ah, 02h
    mov dh, 13
    mov dl, 44
    int 10h
    lea dx, exit_no
    mov ah, 09h
    int 21h
    
wait_exit_choice:
    mov ah, 00h
    int 16h
    
    cmp al, 'Y'
    je exit_yes_pressed
    cmp al, 'y'
    je exit_yes_pressed
    
    cmp al, 'N'
    je exit_no_pressed
    cmp al, 'n'
    je exit_no_pressed
    
    jmp wait_exit_choice

exit_yes_pressed:
    call ClearExitBox
    mov al, 1
    jmp exit_confirm_done

exit_no_pressed:
    call ClearExitBox
    mov al, 0
    
exit_confirm_done:
    pop si
    pop di
    pop es
    pop dx
    pop cx
    pop bx
    ret
ExitConfirmation endp

; ============================================
; CLEAR EXIT BOX
; ============================================
ClearExitBox proc
    push ax
    push cx
    push di
    push es
    
    mov ax, 0B800h
    mov es, ax
    
    mov cx, 7
    mov di, (9 * 80 + 25) * 2
clear_exit_rows:
    push cx
    push di
    mov cx, 30
    mov ax, 3F20h
clear_exit_row_loop:
    mov es:[di], ax
    add di, 2
    loop clear_exit_row_loop
    pop di
    add di, 160
    pop cx
    loop clear_exit_rows
    
    pop es
    pop di
    pop cx
    pop ax
    ret
ClearExitBox endp

; ============================================
; GAME SCREEN
; ============================================
GameScreen proc
    push ax
    push bx
    push cx
    push dx
    push es
    push di
    push si
    
    ; Video memory
    mov ax, 0B800h
    mov es, ax
    
    ; Clear the center area
    mov di, (2 * 80 + 6) * 2
    mov cx, 19
clear_game_area_rows:
    push cx
    push di
    mov cx, 68
    mov ax, 3F20h
clear_game_row:
    mov es:[di], ax
    add di, 2
    loop clear_game_row
    pop di
    add di, 160
    pop cx
    loop clear_game_area_rows
    
    ; Redraw borders
    mov di, (1 * 80 + 5) * 2
    mov cx, 70
    mov ax, 0EDBh
draw_game_top:
    mov es:[di], ax
    add di, 2
    loop draw_game_top
    
    mov di, (23 * 80 + 5) * 2
    mov cx, 70
draw_game_bottom:
    mov ax, 0EDBh
    mov es:[di], ax
    add di, 2
    loop draw_game_bottom
    
    mov cx, 22
    mov di, (1 * 80 + 5) * 2
draw_game_left:
    mov ax, 0EDBh
    mov es:[di], ax
    add di, 160
    loop draw_game_left
    
    mov cx, 22
    mov di, (1 * 80 + 74) * 2
draw_game_right:
    mov ax, 0EDBh
    mov es:[di], ax
    add di, 160
    loop draw_game_right
    
    ; Display score and level
    mov ah, 02h
    mov bh, 0
    mov dh, 0
    mov dl, 2
    int 10h
    lea dx, score_msg
    mov ah, 09h
    int 21h
    
    mov ah, 02h
    mov dh, 0
    mov dl, 17
    int 10h
    lea dx, level_msg
    mov ah, 09h
    int 21h
    
    ; Display controls at bottom
    mov ah, 02h
    mov dh, 24
    mov dl, 7
    int 10h
    lea dx, controls_msg
    mov ah, 09h
    int 21h
    
    ; Draw bricks
    call DrawBricks
    
    ; Game loop
game_loop:
    ; Clear arrow area if active
    cmp arrow_active, 1
    jne skip_clear_arrow
    call ClearArrowArea
skip_clear_arrow:
    
   ; Move arrow if active
    cmp arrow_active, 1
    jne no_arrow_move
    call MoveArrow
    call CheckArrowCollision
    cmp arrow_active, 1
    jne no_arrow_move
    call MoveArrow
    call CheckArrowCollision
    cmp arrow_active, 1
    jne no_arrow_move
    call MoveArrow
    call CheckArrowCollision
    cmp arrow_active, 1
    jne no_arrow_move
    call MoveArrow
    call CheckArrowCollision
no_arrow_move:
    
    ; Draw arrow if active
    cmp arrow_active, 1
    jne skip_arrow
    call DrawArrow
skip_arrow:
    
    ; Update score and level display
    call UpdateScore
    call UpdateLevelDisplay
    
    ; Check if level complete
    call CheckLevelComplete
    
    ; Check for key press
    mov ah, 01h
    int 16h
    jz no_key_game_no_draw
    
    ; Get key
    mov ah, 00h
    int 16h
    
    ; Check ESC
    cmp ah, 01h
    je ask_exit
    
    ; Check L key for level skip
    cmp al, 'L'
    je skip_to_level2
    cmp al, 'l'
    je skip_to_level2
    
    ; Check LEFT arrow
    cmp ah, 4Bh
    je move_paddle_left
    
    ; Check RIGHT arrow
    cmp ah, 4Dh
    je move_paddle_right
    
    ; Check SPACE
    cmp al, 32
    je launch_arrow

no_key_game_no_draw:
    call DrawPaddle
    jmp continue_loop
    
no_key_game:
    call DrawPaddle
    
continue_loop:
    mov cx, 9h
delay_game:
    nop
    loop delay_game
    
    jmp game_loop

skip_to_level2:
    cmp current_level, 2
    je no_key_game
    
    ; Reset bricks for level 2
    call ResetBricks
    mov current_level, 2
    mov chances, 3
    call InitLevel2Colors
    call ClearGameArea
    call DrawBricks
    jmp game_loop

ask_exit:
    call ExitConfirmation
    cmp al, 1
    je exit_game_screen
    call DrawBricks
    jmp game_loop

move_paddle_left:
    call ClearPaddleArea
    mov ax, paddle_x
    cmp ax, 7
    jle no_key_game
    sub ax, 7
    mov paddle_x, ax
    jmp no_key_game

move_paddle_right:
    call ClearPaddleArea
    mov ax, paddle_x
    cmp ax, 65
    jge no_key_game
    add ax, 7
    mov paddle_x, ax
    jmp no_key_game

launch_arrow:
    cmp arrow_active, 1
    je no_key_game
    
    mov ax, paddle_x
    add ax, 5
    mov arrow_x, ax
    mov arrow_y, 20
    mov arrow_active, 1
    jmp no_key_game

exit_game_screen:
    pop si
    pop di
    pop es
    pop dx
    pop cx
    pop bx
    pop ax
    ret
GameScreen endp

; ============================================
; CHECK LEVEL COMPLETE
; ============================================
CheckLevelComplete proc
    push si
    push cx
    push ax
    
    lea si, bricks
    mov cx, 16
    
check_brick_loop:
    cmp byte ptr [si], 1
    je bricks_remain
    inc si
    loop check_brick_loop
    
    ; All bricks destroyed
    cmp current_level, 1
    jne skip_level_advance
    
    ; Move to level 2
    mov current_level, 2
    mov chances, 3
    call ResetBricks
    call InitLevel2Colors
    call ShowLevelComplete
    call ClearGameArea
    call DrawBricks
    
skip_level_advance:
bricks_remain:
    pop ax
    pop cx
    pop si
    ret
CheckLevelComplete endp

; ============================================
; RESET BRICKS
; ============================================
ResetBricks proc
    push si
    push cx
    
    lea si, bricks
    mov cx, 16
    
reset_loop:
    mov byte ptr [si], 1
    inc si
    loop reset_loop
    
    pop cx
    pop si
    ret
ResetBricks endp

; ============================================
; CLEAR GAME AREA
; ============================================
ClearGameArea proc
    push ax
    push cx
    push di
    push es
    
    mov ax, 0B800h
    mov es, ax
    
    mov di, (2 * 80 + 6) * 2
    mov cx, 19
clear_area_rows:
    push cx
    push di
    mov cx, 68
    mov ax, 3F20h
clear_area_row:
    mov es:[di], ax
    add di, 2
    loop clear_area_row
    pop di
    add di, 160
    pop cx
    loop clear_area_rows
    
    pop es
    pop di
    pop cx
    pop ax
    ret
ClearGameArea endp

; ============================================
; UPDATE LEVEL DISPLAY
; ============================================
UpdateLevelDisplay proc
    push ax
    push bx
    push dx
    
    mov ah, 02h
    mov bh, 0
    mov dh, 0
    mov dl, 24
    int 10h
    
    xor ax, ax
    mov al, current_level
    add al, '0'
    mov dl, al
    mov ah, 02h
    int 21h
    
    ; Show chances if level 2
    cmp current_level, 2
    jne skip_chances_display
    
    mov ah, 02h
    mov dh, 0
    mov dl, 28
    int 10h
    lea dx, chances_msg
    mov ah, 09h
    int 21h
    
    mov al, chances
    add al, '0'
    mov dl, al
    mov ah, 02h
    int 21h
    
skip_chances_display:
    pop dx
    pop bx
    pop ax
    ret
UpdateLevelDisplay endp

; ============================================
; CLEAR PADDLE AREA
; ============================================
ClearPaddleArea proc
    push di
    push cx
    push ax
    
    mov ax, 0B800h
    mov es, ax
    
    mov di, (21 * 80 + 6) * 2
    mov cx, 68
    mov ax, 3F20h
clear_paddle_loop:
    mov es:[di], ax
    add di, 2
    loop clear_paddle_loop
    
    pop ax
    pop cx
    pop di
    ret
ClearPaddleArea endp

; ============================================
; CLEAR ARROW AREA
; ============================================
ClearArrowArea proc
    push di
    push ax
    push bx
    push dx
    
    mov ax, 0B800h
    mov es, ax
    
    mov ax, arrow_y
    mov bx, 80
    mul bx
    add ax, arrow_x
    mov bx, 2
    mul bx
    mov di, ax
    
    mov ax, 3F20h
    mov es:[di], ax
    
    pop dx
    pop bx
    pop ax
    pop di
    ret
ClearArrowArea endp

; ============================================
; UPDATE SCORE
; ============================================
UpdateScore proc
    push ax
    push bx
    push dx
    
    mov ah, 02h
    mov bh, 0
    mov dh, 0
    mov dl, 9
    int 10h
    
    mov ax, score
    call PrintNumber
    
    mov ah, 02h
    mov dl, ' '
    int 21h
    mov dl, ' '
    int 21h
    
    pop dx
    pop bx
    pop ax
    ret
UpdateScore endp

; ============================================
; DRAW BRICKS
; ============================================
DrawBricks proc
    push si
    push di
    push cx
    push ax
    push bx
    push dx
    
    mov ax, 0B800h
    mov es, ax
    
    lea si, bricks
    
    cmp current_level, 2
    je draw_level2_bricks
    
    ; Level 1 - Yellow and Green bricks
    mov cx, 8
    mov bx, 10
    
draw_brick_row1:
    push cx
    
    cmp byte ptr [si], 1
    jne skip_brick1
    
    mov di, (3 * 80 + 0) * 2
    mov dx, bx
    add dx, bx
    add di, dx
    
    push cx
    mov cx, 6
    mov ax, 4EDBh
draw_brick1:
    mov es:[di], ax
    add di, 2
    loop draw_brick1
    pop cx

skip_brick1:
    inc si
    add bx, 8
    pop cx
    loop draw_brick_row1
    
    mov cx, 8
    mov bx, 10
    
draw_brick_row2:
    push cx
    
    cmp byte ptr [si], 1
    jne skip_brick2
    
    mov di, (4 * 80 + 0) * 2
    mov dx, bx
    add dx, bx
    add di, dx
    
    push cx
    mov cx, 6
    mov ax, 2EDBh
draw_brick2:
    mov es:[di], ax
    add di, 2
    loop draw_brick2
    pop cx

skip_brick2:
    inc si
    add bx, 8
    pop cx
    loop draw_brick_row2
    
    jmp draw_bricks_done
    
draw_level2_bricks:
    ; Level 2 - Colorful bricks
    push si
    lea si, brick_colors
    mov di, si
    pop si
    
    push si
    lea si, bricks
    mov cx, 8
    mov bx, 10
    
draw_l2_row1:
    push cx
    
    cmp byte ptr [si], 1
    jne skip_l2_brick1
    
    push si
    sub si, offset bricks
    add si, offset brick_colors
    mov al, [si]
    pop si
    
    mov ah, al
    or ah, 0E0h
    mov al, 0DBh
    
    push di
    mov di, (3 * 80 + 0) * 2
    mov dx, bx
    add dx, bx
    add di, dx
    
    push cx
    mov cx, 6
draw_l2_brick1:
    mov es:[di], ax
    add di, 2
    loop draw_l2_brick1
    pop cx
    pop di

skip_l2_brick1:
    inc si
    add bx, 8
    pop cx
    loop draw_l2_row1
    
    mov cx, 8
    mov bx, 10
    
draw_l2_row2:
    push cx
    
    cmp byte ptr [si], 1
    jne skip_l2_brick2
    
    push si
    sub si, offset bricks
    add si, offset brick_colors
    mov al, [si]
    pop si
    
    mov ah, al
    or ah, 0E0h
    mov al, 0DBh
    
    push di
    mov di, (4 * 80 + 0) * 2
    mov dx, bx
    add dx, bx
    add di, dx
    
    push cx
    mov cx, 6
draw_l2_brick2:
    mov es:[di], ax
    add di, 2
    loop draw_l2_brick2
    pop cx
    pop di

skip_l2_brick2:
    inc si
    add bx, 8
    pop cx
    loop draw_l2_row2
    
    pop si
    
draw_bricks_done:
    pop dx
    pop bx
    pop ax
    pop cx
    pop di
    pop si
    ret
DrawBricks endp

; ============================================
; DRAW PADDLE
; ============================================
DrawPaddle proc
    push di
    push cx
    push ax
    push bx
    push dx
    
    mov ax, 0B800h
    mov es, ax
    
    mov di, (21 * 80 + 0) * 2
    mov bx, paddle_x
    mov dx, bx
    add dx, bx
    add di, dx
    
    mov cx, 10
    
    cmp current_level, 2
    je draw_colored_paddle
    
    ; Level 1 - White paddle
    mov ax, 0FC4h
draw_paddle_chars:
    mov es:[di], ax
    add di, 2
    loop draw_paddle_chars
    jmp paddle_done
    
draw_colored_paddle:
    ; Level 2 - Colored paddle (background color matches brick)
    mov ah, paddle_color
    shl ah, 4           ; Move color to background bits
    or ah, 0Fh          ; White text
    mov al, 0C4h
draw_colored_chars:
    mov es:[di], ax
    add di, 2
    loop draw_colored_chars
    
paddle_done:
    pop dx
    pop bx
    pop ax
    pop cx
    pop di
    ret
DrawPaddle endp

; ============================================
; DRAW ARROW
; ============================================
DrawArrow proc
    push di
    push ax
    push bx
    push dx
    
    mov ax, 0B800h
    mov es, ax
    
    mov ax, arrow_y
    mov bx, 80
    mul bx
    add ax, arrow_x
    mov bx, 2
    mul bx
    mov di, ax
    
    mov ax, 0C18h
    mov es:[di], ax
    
    pop dx
    pop bx
    pop ax
    pop di
    ret
DrawArrow endp

; ============================================
; MOVE ARROW
; ============================================
MoveArrow proc
    push ax
    
    dec arrow_y
    
    mov ax, arrow_y
    cmp ax, 2
    jg arrow_ok
    
    mov arrow_active, 0
    
arrow_ok:
    pop ax
    ret
MoveArrow endp

; ============================================
; CHECK ARROW COLLISION
; ============================================
CheckArrowCollision proc
    push si
    push ax
    push bx
    push cx
    push dx
    push di
    push es
    
    mov ax, arrow_y
    
    cmp ax, 3
    je check_row1
    
    cmp ax, 4
    je check_row2
    
    jmp no_hit

check_row1:
    mov ax, arrow_x
    sub ax, 10
    cmp ax, 0
    jl no_hit
    cmp ax, 64
    jge no_hit
    
    xor dx, dx
    mov bl, 8
    div bl
    
    cmp ah, 6
    jge no_hit
    
    cmp al, 8
    jge no_hit
    
    mov bl, al
    xor bh, bh
    
    xor ah, ah
    lea si, bricks
    add si, ax
    
    cmp byte ptr [si], 1
    jne no_hit
    
    ; Check if level 2 and color matching
    cmp current_level, 2
    je check_color_match_r1
    
    ; Level 1 - always break
    mov byte ptr [si], 0
    mov arrow_active, 0
    add score, 5
    xor ax, ax
    call ClearSpecificBrick
    jmp no_hit
    
check_color_match_r1:
    ; Get brick color
    push si
    sub si, offset bricks
    add si, offset brick_colors
    mov cl, [si]
    pop si
    
    ; Compare with paddle color
    cmp cl, paddle_color
    je color_matched_r1
    
    ; Wrong color - lose chance
    dec chances
    mov arrow_active, 0
    
    cmp chances, 0
    jg no_hit
    
    ; Game over - reset level 2
    mov chances, 3
    call ResetBricks
    mov score, 0
    call ClearGameArea
    call DrawBricks
    jmp no_hit
    
color_matched_r1:
    ; Correct color
    mov byte ptr [si], 0
    mov arrow_active, 0
    add score, 10
    
    ; Change paddle color to next in cycle
    call CyclePaddleColor
    
    xor ax, ax
    call ClearSpecificBrick
    jmp no_hit

check_row2:
    mov ax, arrow_x
    sub ax, 10
    cmp ax, 0
    jl no_hit
    cmp ax, 64
    jge no_hit
    
    xor dx, dx
    mov bl, 8
    div bl
    
    cmp ah, 6
    jge no_hit
    
    cmp al, 8
    jge no_hit
    
    mov bl, al
    xor bh, bh
    
    add al, 8
    
    xor ah, ah
    lea si, bricks
    add si, ax
    
    cmp byte ptr [si], 1
    jne no_hit
    
    ; Check if level 2 and color matching
    cmp current_level, 2
    je check_color_match_r2
    
    ; Level 1 - always break
    mov byte ptr [si], 0
    mov arrow_active, 0
    add score, 5
    mov ax, 1
    call ClearSpecificBrick
    jmp no_hit
    
check_color_match_r2:
    ; Get brick color
    push si
    sub si, offset bricks
    add si, offset brick_colors
    mov cl, [si]
    pop si
    
    ; Compare with paddle color
    cmp cl, paddle_color
    je color_matched_r2
    
    ; Wrong color - lose chance
    dec chances
    mov arrow_active, 0
    
    cmp chances, 0
    jg no_hit
    
    ; Game over - reset level 2
    mov chances, 3
    call ResetBricks
    mov score, 0
    call ClearGameArea
    call DrawBricks
    jmp no_hit
    
color_matched_r2:
    ; Correct color
    mov byte ptr [si], 0
    mov arrow_active, 0
    add score, 10
    
    ; Change paddle color to next in cycle
    call CyclePaddleColor
    
    mov ax, 1
    call ClearSpecificBrick

no_hit:
    pop es
    pop di
    pop dx
    pop cx
    pop bx
    pop ax
    pop si
    ret
CheckArrowCollision endp

; ============================================
; CYCLE PADDLE COLOR
; ============================================
CyclePaddleColor proc
    push si
    push ax
    
    ; Increment color index
    inc color_index
    
    ; Check if we need to wrap around (4 colors: 0,1,2,3)
    cmp color_index, 4
    jl get_color_from_cycle
    
    ; Reset to 0
    mov color_index, 0
    
get_color_from_cycle:
    ; Get color from cycle array
    lea si, color_cycle
    xor ax, ax
    mov al, color_index
    add si, ax
    mov al, [si]
    mov paddle_color, al
    
    pop ax
    pop si
    ret
CyclePaddleColor endp

; ============================================
; GET NEXT BRICK COLOR
; ============================================
GetNextBrickColor proc
    push si
    push cx
    push ax
    
    lea si, bricks
    mov cx, 16
    xor ax, ax
    
find_next_brick:
    cmp byte ptr [si], 1
    je found_brick
    inc si
    inc ax
    loop find_next_brick
    
    ; No more bricks
    jmp next_color_done
    
found_brick:
    ; Get color of this brick
    push si
    mov si, ax
    add si, offset brick_colors
    mov al, [si]
    mov paddle_color, al
    pop si
    
next_color_done:
    pop ax
    pop cx
    pop si
    ret
GetNextBrickColor endp

; ============================================
; CLEAR SPECIFIC BRICK
; ============================================
ClearSpecificBrick proc
    push di
    push cx
    push ax
    push dx
    push es
    
    mov dx, 0B800h
    mov es, dx
    
    push ax
    
    cmp ax, 0
    je clear_row3_brick
    
    mov di, (4 * 80 + 10) * 2
    jmp calc_col_pos
    
clear_row3_brick:
    mov di, (3 * 80 + 10) * 2
    
calc_col_pos:
    mov ax, bx
    mov dx, 8
    mul dx
    mov dx, 2
    mul dx
    add di, ax
    
    mov cx, 6
    mov ax, 3F20h
clear_brick_loop:
    mov es:[di], ax
    add di, 2
    loop clear_brick_loop
    
    pop ax
    pop es
    pop dx
    pop ax
    pop cx
    pop di
    ret
ClearSpecificBrick endp

; ============================================
; PRINT NUMBER
; ============================================
PrintNumber proc
    push ax
    push bx
    push cx
    push dx
    
    mov cx, 0
    mov bx, 10
    
divide_loop:
    xor dx, dx
    div bx
    push dx
    inc cx
    cmp ax, 0
    jne divide_loop
    
print_loop:
    pop dx
    add dl, '0'
    mov ah, 02h
    int 21h
    loop print_loop
    
    pop dx
    pop cx
    pop bx
    pop ax
    ret
PrintNumber endp

; ============================================
; CHECK PASSWORD MATCH
; ============================================
CheckPasswordMatch proc
    push si
    push di
    push cx
    push bx
    
    lea si, password
    lea di, input_buffer
    
    xor cx, cx
    mov cl, input_length
    cmp cl, password_len
    jne PasswordMismatch
    
    mov cl, password_len
    cmp cl, 0
    je PasswordMismatch
    
CheckMatchChar:
    mov al, [si]
    mov bl, [di]
    cmp al, bl
    jne PasswordMismatch
    
    inc si
    inc di
    loop CheckMatchChar
    
    mov al, 1
    jmp CheckMatchDone
    
PasswordMismatch:
    mov al, 0
    
CheckMatchDone:
    pop bx
    pop cx
    pop di
    pop si
    ret
CheckPasswordMatch endp

end main




