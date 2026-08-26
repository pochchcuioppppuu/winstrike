; WinStrike OS - Ядро (Kernel)
; Загружается по адресу 0x1000:0x0000

bits 16
org 0x0000

; ===== КОНСТАНТЫ =====
SCREEN_WIDTH equ 320
SCREEN_HEIGHT equ 200
VIDEO_BASE equ 0xA000
CURSOR_COLOR equ 15        ; Белый цвет

; ===== ТОЧКА ВХОДА =====
kernel_start:
    ; Инициализация сегментов
    mov ax, 0x1000
    mov ds, ax
    mov es, ax
    mov ss, ax
    mov sp, 0xFFFF
    
    ; Инициализация видеопамяти
    mov ax, VIDEO_BASE
    mov es, ax
    
    ; Очистка экрана (черный цвет - 0)
    xor di, di
    xor ax, ax
    mov cx, SCREEN_WIDTH * SCREEN_HEIGHT
    cld
    rep stosb
    
    ; Инициализация позиции курсора (центр экрана)
    mov word [cursor_x], 160
    mov word [cursor_y], 100
    
    ; Главный цикл
main_loop:
    ; Рисование курсора
    call draw_cursor
    
    ; Обработка клавиатуры
    call handle_keyboard
    
    jmp main_loop
    
    jmp $

; ===== ПРОЦЕДУРА: Рисование курсора =====
draw_cursor:
    push ax
    push bx
    push cx
    push dx
    push di
    push es
    
    ; Установка видеопамяти
    mov ax, VIDEO_BASE
    mov es, ax
    
    ; Вычисление смещения: y * 320 + x
    mov ax, word [cursor_y]
    mov bx, SCREEN_WIDTH
    mul bx
    add ax, word [cursor_x]
    mov di, ax
    
    ; Рисование креста курсора (5x5 пиксель)
    mov al, CURSOR_COLOR
    
    ; Горизонтальная линия
    mov cx, 5
    cld
    rep stosb
    
    ; Движение вверх и вниз с горизонтальными линиями
    mov di, ax
    sub di, SCREEN_WIDTH
    add di, 2
    mov byte [es:di], al
    
    add di, SCREEN_WIDTH * 2
    mov byte [es:di], al
    
    pop es
    pop di
    pop dx
    pop cx
    pop bx
    pop ax
    ret

; ===== ПРОЦЕДУРА: Обработка клавиатуры =====
handle_keyboard:
    push ax
    push bx
    
    ; Проверка наличия нажатой клав��ши
    mov ah, 0x01
    int 0x16
    jz keyboard_done         ; Если нет клавиши, выходим
    
    ; Получение кода клавиши
    xor ax, ax
    int 0x16                 ; Получаем код в AH (сканкод)
    
    ; Сканкоды стрелок:
    ; 48h (72) - вверх
    ; 50h (80) - вниз
    ; 4Bh (75) - влево
    ; 4Dh (77) - вправо
    
    cmp ah, 0x48             ; Стрелка вверх
    je move_up
    cmp ah, 0x50             ; Стрелка вниз
    je move_down
    cmp ah, 0x4B             ; Стрелка влево
    je move_left
    cmp ah, 0x4D             ; Стрелка вправо
    je move_right
    cmp ah, 0x01             ; ESC
    je kernel_exit
    
    jmp keyboard_done
    
move_up:
    sub word [cursor_y], 5
    cmp word [cursor_y], 0
    jge keyboard_done
    mov word [cursor_y], 0
    jmp keyboard_done
    
move_down:
    add word [cursor_y], 5
    cmp word [cursor_y], SCREEN_HEIGHT - 5
    jle keyboard_done
    mov word [cursor_y], SCREEN_HEIGHT - 5
    jmp keyboard_done
    
move_left:
    sub word [cursor_x], 5
    cmp word [cursor_x], 0
    jge keyboard_done
    mov word [cursor_x], 0
    jmp keyboard_done
    
move_right:
    add word [cursor_x], 5
    cmp word [cursor_x], SCREEN_WIDTH - 5
    jle keyboard_done
    mov word [cursor_x], SCREEN_WIDTH - 5
    
keyboard_done:
    pop bx
    pop ax
    ret

kernel_exit:
    ; Возврат в BIOS
    int 0x19

; ===== ДАННЫЕ =====
cursor_x: dw 160            ; X позиция курсора
cursor_y: dw 100            ; Y позиция курсора

; Заполнение оставшегося места нулями
times 10240 - ($ - $$) db 0
