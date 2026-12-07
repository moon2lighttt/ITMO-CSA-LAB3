    .data


    .text
    .org 0x88
_start:
    i32.const 0x84  ; Адрес порта ввода
    i32.const 0x80  ; Адрес порта вывода  

read_loop:  
    i32.load        ; Загружаем из порта ввода значение на стек - x:0x84

    i32.const 
    ;-- Здесь кладём на стек все введенные скобки, чтобы передать функции bracket_validator

    i32.const bracket_validator

    call 1, 1       ; Вызов основной функции bracket_validator

    halt

bracket_validator:
    .frame 

    block 
        loop
            ...
        end
    end


  