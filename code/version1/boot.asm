bits 16

start:
    cli
    mov ax, 0xb800
    mov es, ax
    mov word [es:0], 0x0457
    mov word [es:2], 0x0569
    mov word [es:4], 0x0e6e
    mov word [es:6], 0x0264
    mov word [es:8], 0x036c
    mov word [es:10], 0x0169
    mov word [es:12], 0x0c67
    mov word [es:14], 0x0e68
    mov word [es:16], 0x0a74
    mov word [es:18], 0x0b4f
    mov word [es:20], 0x0953


.halt:
    hlt
    jmp short .halt

times 510 - ($ - $$) db 0
dw 0xaa55
