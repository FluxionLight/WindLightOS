bits 16

start:
    cli
    mov ax, 0xb800
    mov es, ax
    mov word [es:4], 0x0f32

.halt:
    hlt
    jmp short .halt

times 512 - ($ - $$) db 0
