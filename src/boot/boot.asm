org 0x7c00
bits 16

start:
	cli
	mov sp, 0x7c00 	
	; segment stuff
	xor ax, ax
	mov ds, ax
	mov es, ax
	mov ss, ax

	call load_kernel ; at 0x7e00

	lgdt [gdt_descriptor]

	mov eax, cr0
	or eax, 1
	mov cr0, eax

	jmp CODESEG:in_pm

bits 32
in_pm:
	mov ax, DATASEG
	mov ds, ax
	mov es, ax
	mov fs, ax
	mov gs, ax
	mov ss, ax

	call 0x7e00 ; kernel

	jmp .stopme

.stopme:
	cli
	hlt
	jmp $-1

bits 16
load_kernel:
	pusha
	mov ah, 0x02	; bios read
	mov al, KERNEL_SECTORS ; set in Makefile
	mov ch, 0	; cylinder 0
	mov cl, 2	; sector 2
	mov dh, 0	; head 0
	; dl already set to drive number by bios
	xor bx, bx
	mov es, bx
	mov bx, 0x7e00
	int 13h
	jc .stopme
	popa
	ret
.stopme:
	cli
	hlt
	jmp .stopme


gdt_start:
	null_descriptor:
		dq 0 ; 64 bits
	code_descriptor:
		dw 0xffff ; limit (16)
		dw 0x0000 ; base  (16)
		db 0x00   ; base  ( 8)
		db 10011010b ; 
		db 11001111b
		db 0
	data_descriptor:
		dw 0xffff
		dw 0x0000
		db 0x00
		db 10010010b
		db 11001111b
		db 0
gdt_end:

gdt_descriptor:
	dw gdt_end - gdt_start - 1 ; size
	dd gdt_start

CODESEG equ code_descriptor - gdt_start
DATASEG equ data_descriptor - gdt_start	

times 510-($-$$) db 0
dw 0xAA55
