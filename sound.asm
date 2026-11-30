; sound.asm

%include "syscall.inc"


; IOCTL codes
SNDRV_PCM_IOCTL_HW_PARAMS equ 0xC2604111
SNDRV_PCM_IOCTL_PREPARE equ 0x00004140
SNDRV_PCM_IOCTL_DRAIN equ 0x4144

; WAV "data" signature
wav_marker equ 0x61746164

; File flags
O_WRONLY equ 1o


section .bss
    dev_fd resd 1
    hw_params resb 608


section .rodata
wav_data:
    incbin "sound/ahh.wav"
    wav_size equ $ - wav_data

    
section .text
    extern dev_pcm
    global play_sound

; play_sound(int fd)
; RDI => fd
play_sound:
    push rbp
    mov rbp, rsp

    ; Firstly, open() the alsa device
    mov rax, SYS_OPEN
    mov rdi, dev_pcm
    mov rsi, O_WRONLY
    xor rdx, rdx
    syscall

    ; If failed to open()
    test rax, rax
    js .error_open

    mov [dev_fd], eax

    ; Initialize hw_params
    lea rdi, [rel hw_params]
    xor eax, eax
    mov ecx, 608 / 4
    rep stosd                ; zero out

    ; Fill `struct snd_mask masks`
    lea rdi, [rel hw_params + 4]
    mov eax, 0xffffff
    mov ecx, 3 * 8
    rep stosd

    ; Fill all 12 intervals `struct snd_interval intervals`
    lea rdi, [rel hw_params + 260]
    mov ecx, 12

.init_intervals:
    mov dword [rdi], 0       ; min = 0
    mov dword [rdi + 4], -1  ; max = 0xffffff
    mov dword [rdi + 8], 0   ; flags = 0
    add rdi, 12
    loop .init_intervals

    ; Setting params
    lea rbx, [rel hw_params]
    
    ; ACCESS: set bit 3
    call .clear_mask_0
    mov dword [rbx + 4], (1 << 3)

    ; FORMAT: set bit 2
    lea rdi, [rbx + 36]
    call .zero_32
    mov dword [rbx + 36], (1 << 2)

    ; SUBFORMAT: set bit 0
    lea rdi, [rbx + 68]
    call .zero_32
    mov dword [rbx+ 68], (1 << 0)

    ; 2 CHANNELS
    mov dword [rbx + 284], 2
    mov dword [rbx + 288], 2
    mov dword [rbx + 292], 4

    ; RATE: 44100 hz
    mov dword [rbx + 296], 44100
    mov dword [rbx + 300], 44100
    mov dword [rbx + 304], 4

    ; PERIOD_SIZE: 1024 frames
    mov dword [rbx + 320], 1024 
    mov dword [rbx + 324], 1024 
    mov dword [rbx + 328], 4

    ; BUFFER_SIZE: 4096 frames
    mov dword [rbx + 368], 4096 
    mov dword [rbx + 372], 4096 
    mov dword [rbx + 376], 4

    ; unsigned int rmask = 0xffffff
    mov dword [rbx + 512], -1

    ; Call ioctl() to pass filled &hw_params
    mov rax, SYS_IOCTL
    mov rdi, [dev_fd]
    mov rsi, SNDRV_PCM_IOCTL_HW_PARAMS
    lea rdx, [rel hw_params]
    syscall

    test rax, rax
    js .error_ioctl

    ; Call ioctl() to prepare device
    mov rax, SYS_IOCTL
    mov rdi, [rel dev_fd]
    mov rsi, SNDRV_PCM_IOCTL_PREPARE
    xor rdx, rdx
    syscall

    test rax, rax
    js .error_ioctl

    ; Find "data" chunk
    mov rsi, wav_data
    mov rcx, wav_size
    sub rcx, 8

.find_data:
    cmp dword [rsi], wav_marker
    je .found_data
    inc rsi
    dec rcx
    jnz .find_data
    jmp .end_playback

.found_data:
    mov edx, [rsi + 4]  ; rdx = total size of PCM data in bytes
    add rsi, 8

.write_loop:
    cmp rdx, 0
    jle .end_playback
    
    mov rax, SYS_WRITE
    mov rdi, [dev_fd]
    ; rsi => current data pos
    ; rdx => bytes left to write
    syscall

    add rsi, rax  ; shift ptr by number of bytes written
    sub rdx, rax  ; decrement by remainder of bytes
    jmp .write_loop

.end_playback:
    mov rax, SYS_IOCTL
    mov rdi, [dev_fd]
    mov rsi, SNDRV_PCM_IOCTL_DRAIN
    xor rdx, rdx
    syscall

    xor rax, rax
    pop rbp
    ret

.clear_mask_0:
    lea rdi, [rbx + 4]
.zero_32:
    xor eax, eax
    mov ecx, 8
    rep stosd
    ret

.error_ioctl:
    mov rax, SYS_CLOSE
    mov rdi, [dev_fd]
    syscall

.error_open:
    mov rax, 1
    pop rbp
    ret
    
