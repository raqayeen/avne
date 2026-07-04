format ELF64 executable

; Linux system calls
SYS_READ equ 0
SYS_WRITE equ 1
SYS_OPEN equ 2
SYS_EXIT equ 60

STD_OUT equ 1

SYS_OPEN_READONLY equ 0

; Constants
EXIT_CODE equ 0
EXIT_CODE_FAILED_TO_READ_FILE equ 1
BUFFER_SIZE equ 2048

_start:
    ; int3
    ; write "Reading: {file_name}\n"
    mov rdi, STD_OUT
    mov rsi, msg
    mov rdx, msg.len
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

    ; print file file_content
    mov rdi, STD_OUT
    mov rsi, file_content
    mov rdx, rax
    mov rax, SYS_WRITE
    syscall

    ; exit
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

new_line str 10
msg str "Reading: "
file_name str "test.txt"
error_failed_to_read_file_msg str "ERROR: Failed to read file: "

file_content rb BUFFER_SIZE