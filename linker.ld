OUTPUT_FORMAT("binary")

SECTIONS
{
	. = 0x7e00;

	.text   : { *(.text.kmain) *(.text*) } /* kmain forced to be at 0x7e00 */
	.rodata : { *(.rodata*) }
	.data   : { *(.data*) }
	.bss    : { *(.bss*) }

	ASSERT(. - 0x7e00 <= KERNEL_SECTORS * 512, "kernel too big, update KERNEL_SECTORS in Makefile")
}
