bits 16

start:
    cli
    mov ax, 0xb800
    mov es, ax
    mov word [es:0], 0x0f57
    mov word [es:2], 0x0f69

.halt:
    hlt
    jmp short .halt

times 510 - ($ - $$) db 0
dw 0xaa55
