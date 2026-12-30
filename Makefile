CC      := i686-elf-gcc
LD      := i686-elf-ld
ASM     := nasm
CFLAGS  := -ffreestanding -nostdlib -ffunction-sections -Wall -Wextra -I src
LDFLAGS := -lgcc

# sectors the bootloader loads
KERNEL_SECTORS := 8

build/BucketOS.img: build/boot.bin build/kernel.bin
	cat $^ > $@
	truncate -s $$(( (1 + $(KERNEL_SECTORS)) * 512 )) $@

build/boot.bin: src/boot/boot.asm Makefile | build
	$(ASM) -f bin -DKERNEL_SECTORS=$(KERNEL_SECTORS) $< -o $@

build/kernel.bin: src/kernel/kernel.c linker.ld Makefile | build
	$(CC) $(CFLAGS) -c $< -o build/kernel.o $(LDFLAGS)
	$(LD) -T linker.ld --defsym=KERNEL_SECTORS=$(KERNEL_SECTORS) build/kernel.o -o $@

build:
	mkdir -p $@

boot: build/BucketOS.img
	qemu-system-i386 -drive format=raw,file=$<

clean:
	rm -rf build

.PHONY: boot clean
