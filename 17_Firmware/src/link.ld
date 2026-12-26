OUTPUT_ARCH(riscv)
ENTRY(_start)
SECTIONS {
    . = 0;
    .text : { KEEP(*(.text.start)) *(.text .text.*) }
    ASSERT(SIZEOF(.text) <= 1024, "Demo exceeds 1024-byte instruction ROM")
    .unsupported : { *(.rodata* .srodata* .data* .sdata* .bss* .sbss* COMMON) }
    ASSERT(SIZEOF(.unsupported) == 0, "Harvard demo requires stack locals and immediate constants")
    __stack_top = 0x100;
    /DISCARD/ : { *(.comment .eh_frame* .note*) }
}
