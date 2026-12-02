bits 16

STAGE2_ADDRESS equ 0x8000

start:
    ; Set up the stack before calling the BIOS.
    cli
    xor ax, ax
    mov ss, ax
    mov sp, 0x7c00
    sti

    mov ax, 0xb800
    mov es, ax
    mov word [es:0], 0x0f57
    mov word [es:2], 0x0f69

    ; Read cylinder 0, head 0, sector 2 from the BIOS boot drive (DL).
    xor ax, ax
    mov es, ax
    mov bx, STAGE2_ADDRESS
    mov ah, 0x02
    mov al, 1
    mov ch, 0
    mov cl, 2
    mov dh, 0
    int 0x13
    jc .read_error

    jmp 0x0000:STAGE2_ADDRESS

.read_error:
    cli
    mov ax, 0xb800
    mov es, ax
    mov word [es:4], 0x0c45

.halt:
    hlt
    jmp short .halt

times 510 - ($ - $$) db 0
dw 0xaa55
