; hello.asm

; TODO: Proper error printing

%include "syscall.inc"


section .rodata
    end_str db "...", 0x0a
    len equ $ - end_str

; nanosleep()
timespec:
    tv_sec dq 0
    tv_nsec dq 500000000  ; 500 ms


section .text
    global _start
    extern digit_to_code
    extern print_char
    extern print_str
    extern play_sound
    extern exit

_start:
    mov r10, 3

.number_loop:
    test r10, r10
    jz .play_ah

    mov rdi, r10
    call digit_to_code

    mov rdi, rax
    call print_char

    mov rdi, end_str
    mov rsi, len
    call print_str

    mov rax, SYS_NANOSLEEP
    mov rdi, timespec
    xor rsi, rsi
    syscall

    dec r10
    jmp .number_loop

.play_ah:
    call play_sound

    mov rdi, rax
    call exit

