format ELF64 executable

; Linux system calls
SYS_READ    equ 0
SYS_WRITE   equ 1
SYS_OPEN    equ 2
SYS_EXIT    equ 60

STD_IN      equ 0
STD_OUT     equ 1

SYS_OPEN_READONLY equ 0

; Constants
EXIT_CODE equ 0
EXIT_CODE_FAILED_TO_READ_FILE equ 1
BUFFER_SIZE equ 2048
NEW_LINE_CHAR equ 10
BACKSLASH_CHAR equ "\"

_start:
    ; NOTE: We open and read the instruction file

    ; open file_name
    mov rdi, file_name
    mov rsi, SYS_OPEN_READONLY
    mov rdx, 0
    mov rax, SYS_OPEN
    syscall

    ; <= 0 jump to error
    test rax, rax
    js error_failed_to_read_file

    ; read file
    mov rdi, rax
    mov rsi, file_content
    mov rdx, BUFFER_SIZE
    mov rax, SYS_READ
    syscall

    ; <= 0 jump to error
    test rax, rax
    js error_failed_to_read_file

    ; NOTE: The SYS_READ system call returns the length of the read file_content
    ;       We add the length to file_start to find file_end

    ; int3

    mov qword [file_start], file_content
    add rax, file_content
    mov qword [file_end], rax

    ; NOTE: At this point we have read as much of the contents as we can fit in BUFFER_SIZE.
    ;       Now we enter into a loop:
    ;           1. find the next new line character or eof and write that to the console
    ;           2. print line
    ;           3. wait for user input
    ;           4. if eof exit otherwise jump to loop
game_loop:
    mov rax, qword [file_start]     ; NOTE: Calculate the length of the line by repeatedly incrementing the file_start pointer
    mov qword [line_start], rax     ;       and checking if it's equal to file_end or if it points to a new line character
.find_eof:                          ;       `rax: **char = file_start`
    cmp rax, qword [file_end]       ; file_start == file_end => we reached eof
    je .found_eof
.find_nl:
    cmp byte [rax], NEW_LINE_CHAR   ; file_start == '\n' => found a new line
    je .found_nl
.find_backslash:
    cmp byte [rax], BACKSLASH_CHAR  ; file_start == '\\' => found a backslash
    je .found_backslash

    inc rax
    jmp .find_eof
.found_backslash:
    add rax, 2
    jmp .find_eof

.found_nl:
    mov rdi, rax
    sub rdi, qword [line_start]
    mov qword [line_length], rdi    ; line_length = rdi(file_start) - line_start
    inc rax                         ; skip newline character
    mov qword [file_start], rax
    jmp .print_line

.found_eof:
    mov qword [file_start], rax
    sub rax, qword [line_start]
    mov qword [line_length], rax    ; line_length = rax(file_start) - line_start
    
.print_line:
    ; print file file_content
    mov rdi, STD_OUT
    mov rsi, qword [line_start]
    mov rdx, qword [line_length]
    mov rax, SYS_WRITE
    syscall

.wait_for_user_input:
    ; read input
    mov rdi, STD_IN
    mov rsi, input
    mov rdx, 1
    mov rax, SYS_READ
    syscall

    mov rax, qword [file_start]
    cmp rax, qword [file_end]
    jne game_loop

.exit:
    mov rdi, EXIT_CODE
    mov rax, SYS_EXIT
    syscall

; We were unable to either open the file or read it's contents
error_failed_to_read_file:
    mov rdi, STD_OUT
    mov rsi, error_failed_to_read_file_msg
    mov rdx, error_failed_to_read_file_msg.len
    mov rax, SYS_WRITE
    syscall

    mov rsi, file_name
    mov rdx, file_name.len
    mov rax, SYS_WRITE
    syscall

    mov rsi, new_line
    mov rdx, new_line.len
    mov rax, SYS_WRITE
    syscall

    ; exit
    mov rdi, EXIT_CODE_FAILED_TO_READ_FILE
    mov rax, SYS_EXIT
    syscall


struc str [data] {
    common
    . db data, 0
    .len = $ - . - 1
}

new_line    str NEW_LINE_CHAR
msg         str "Reading: "
file_name   str "main.avne"
error_failed_to_read_file_msg str "ERROR: Failed to read file: "

file_start      rb 8
file_end        rb 8
line_start      rb 8
line_length     rb 8
file_content    rb BUFFER_SIZE
input           rb 1