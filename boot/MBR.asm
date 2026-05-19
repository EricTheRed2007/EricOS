[bits 16]
org 0x7c00

; Clears screen
mov ah, 0x00 
mov al, 0x03
int 0x10

; Relocating MBR to 0x0600

cli                         ; disable interrupts

; intitalize registers for movsb
xor ax, ax
mov ds, ax
mov es, ax

mov [boot_drive], dl

mov si, 0x7c00              ; Set source index to starting point of Master Boot Record
mov di, 0x0600              ; Set destination pointer to 0x0600
mov cx, 512                 ; Set count register to 512 (size of MBR)

cld
rep movsb                   ; moves MBR 
jmp 0x0000: (relocated - 0x7c00 + 0x0600)

relocated:
    sti             ; re-enable interrupts

    mov si, (partition_table - 0x7C00 + 0x0600) ; pointing si to new partition table index
    mov cx, 4                                   ; moving 4 to cx, for 4 partition entries
    
find_active:
    cmp byte [si], 0x80         ; checking boot flag for active partition
    je active_found        ; jumps to active found if boot flag is 0x80

    add si, 16             ; set si to next boot flag
    loop find_active     

active_found:
    mov eax, [si+8]        ; dynamically store LBA of active partition

    mov di, (Disk_address_Packet_LBA - 0x7C00 + 0x0600)  ; stores address of DAP_LBA offset address
    mov dword [di], eax          ; Stores lower 32-bits of LBA
    mov dword [di + 4], 0        ; Clears upper 32-bits of DAP_LBA

    mov ah, 0x42           ; Set up Extended BIOS disk read
    mov si, (Disk_address_Packet - 0x7C00 + 0x0600)  ; Sets pointer to Disk address Packet
    mov dl, [boot_drive]
    int 0x13               ; Extended read interrupt

    jmp 0x0000:0x7C00

; Initialization of Disk address packet for bios Extended read function (int 13h)
align 4                    ; Padding Start address to 4 divisible address

Disk_address_Packet:
    db 0x10                ; Sets size of DAP (16 bytes)
    db 0x00                ; Reserved (Has to be 0x00)
    dw 0x0001              ; Number of sectors to read (one sector for VBR)
    dw 0x7C00              ; Destination (offset) for disk read (Previous address of MBR)
    dw 0x0000              ; Destination (sector) for disk read
Disk_address_Packet_LBA:
    dq 0                   ; 64-bit LBA dynamically filled by MBR

boot_drive db 0

times 446-($-$$) db 0      ; padding till partition table

partition_table:
    db 0x80                ; bootable
    db 0,0,0               ; CHS start
    db 0x0C                ; type
    db 0,0,0               ; CHS end
    dd 2048                ; starting LBA
    dd 63488               ; sector count

times 16*3 db 0            ; remaining empty entries

dw 0xAA55