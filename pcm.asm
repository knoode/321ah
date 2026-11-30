; pcm.asm
; Defines variable that must match your main PCM (playing) device

section .rodata
    global dev_pcm

    dev_pcm db "/dev/snd/pcmC1D0p", 0

    ; This is default value working on my machine. 
    ; It may match yours too, but I strongly suggest compiling by ./build.sh
