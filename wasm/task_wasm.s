    .text
    .org 0x88

_start:
    i32.const 0x84                           ; Адрес порта вывода
    i32.const 0x80                           ; Адрес порта ввода
    i32.const bracket_validator              ; Адрес процедуры

    call 1, 1                                ; bracket_validator(0x80) - возвращает одно значение

    i32.store                                ; Сохраняем результат работы процедуры по адресу порта вывода
end:
    halt

; Основная процедура
bracket_validator:
    .frame ($port) $ch, $depth, $invalid, $length
    locals.reserve 4                         ; Резервируем место под локальные переменные $ch, $depth, $invalid и $length

    i32.const 0                              ; Инициализируем глубину "воображаемого" стека нулём
    local.set $depth
    i32.const 0                              ; Инициализируем флаг $invalid нулём
    local.set $invalid
    i32.const 0                              ; Инициализируем максимально допустимую длину входного массива нулём
    local.set $length

    block
        loop
            local.get $port                  ; local 0 = 0x84, stack: 0x84
            i32.load                         ; stack: x

            local.tee $ch                    ; Сохраняем прочитанный символ в local 1, при этом оставляя его на стеке

            i32.const 0x0A                   ; stack: 0x0A:x

            i32.eq                           ; Если прочитанный символ -'\n', записываем на стек 1, иначе - 0
            br_if 1                          ; Выходим из block

            local.get $length i32.const 1 i32.add ; Увеличиваем счётчик длины входного массива на 1
            local.tee $length i32.const 64 i32.eq ; Проверяем на равенство максимально допустимой величине

            if
                i32.const 0xCCCCCCCC         ; Возвращаем overflow_error_value
                return                       ; Возврат из процедуры
            end

            local.get $ch i32.const 41 i32.gt_u ; Сразу отбрасываем часть посторонних символов
            local.get $ch i32.const 91 i32.lt_u
            i32.and
            br_if 0

            local.get $invalid               ; Кладём на стек флаг ошибки
            br_if 0                          ; Если ошибка была, запоминаем и читаем ввод дальше до символа '\n'

            ; Иначе - обработка символа
            local.get $ch i32.const 40 i32.eq ; Проверка на '('
            local.get $ch i32.const 91 i32.eq ; Проверка на '['
            i32.or
            local.get $ch i32.const 123 i32.eq ; Проверка на '{'
            i32.or

            ; Если получили не ноль
            if
                local.get $ch                ; Кладём прочитанную скобку на стек
                local.get $depth i32.const 1 i32.add ; Прибавляем единицу к "воображаемому" стеку
                local.set $depth             ; Сохраняем это новое значение в local 2

                br 0                         ; Переходим к чтению следующего символа
            end

            ; Проверка на закрывающую скобку
            local.get $ch i32.const 41 i32.eq ; Проверка на ')'
            local.get $ch i32.const 93 i32.eq ; Проверка на ']'
            i32.or
            local.get $ch i32.const 125 i32.eq ; Проверка на '}'
            i32.or

            ; Если получили не ноль
            if
                local.get $depth             ; Кладём глубину "воображаемого" стека скобок на текущий стек
                i32.eqz                      ; Если глубина = 0, кладём на стек 1

                if
                    i32.const 1
                    local.set $invalid
                    br 0
                end

                local.get $ch                ; Кладём на стек прочитанную закрывающую скобку
                i32.const expected_char      ; Кладём на стек адрес процедуры
                call 1, 1                    ; expected_char($ch) -> возвращает пару к скобке

                ; Получаем на стек пару к нашей скобке (пример: expected_char(41) -> 40)
                i32.eq                       ; Сравниваем последнюю скобку на стеке с полученной парой (0, если не совпали)
                i32.eqz                      ; Искусственное отрицание этого условия (теперь 0 означает совпадаение, иначе - скобки не совпали)

                if
                    i32.const 1
                    local.set $invalid
                    br 0
                end

                local.get $depth i32.const 1 i32.sub ; Уменьшаем глубину "воображаемого" стека открывающих
                local.set $depth

            end

            br 0                             ; Переход к следующей итерации цикла
        end
    end

    local.get $depth
    local.get $invalid
    i32.or

    ; Если получили не ноль
    if
        i32.const -1                         ; Кладём на стек в качестве возвращаемого значения -1
        return                               ; Возврат
    end

    i32.const 1                              ; Кладём на стек в качестве возвращаемого значения 1
    return                                   ; Возврат из процедуры

; Процедура, принимающая в качестве аргумента закрывающую скобку и позволяющая получить к ней пару
expected_char:
    .frame ($ch)

    local.get $ch i32.const 41 i32.eq
    if
        i32.const 40
        return
    end

    local.get $ch i32.const 93 i32.eq
    if
        i32.const 91
        return
    end

    local.get $ch i32.const 125 i32.eq
    if
        i32.const 123
        return
    end

    i32.const 0
    return
