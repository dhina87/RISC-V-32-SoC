# Memory map

[Architecture](architecture.md) · [Peripheral registers](register_map.md)

Proposed 32-bit byte addresses, little-endian, with inclusive bounds.

| Region | First address | Last address | Size | Access |
| --- | --- | --- | --- | --- |
| Instruction ROM | 0x00000000 | 0x00003FFF | 16 KiB | Fetch only |
| Data RAM | 0x10000000 | 0x10003FFF | 16 KiB | Read and write |
| UART | 0x40000000 | 0x40000FFF | 4 KiB | APB3 |
| GPIO | 0x40001000 | 0x40001FFF | 4 KiB | APB3 |
| Timer | 0x40002000 | 0x40002FFF | 4 KiB | APB3 |
| SPI | 0x40003000 | 0x40003FFF | 4 KiB | APB3 |

## Decoder rules

- Check the full address range before extracting an index. Each memory contains 4096 words. Use bits 13 through 2 for the word index.
- Require four-byte instruction alignment. RAM permits naturally aligned byte, halfword and word operations. Use byte enables for partial writes.
- Accept only aligned 32-bit peripheral accesses. Decode the complete 12-bit offset inside the selected window. Unlisted offsets return an error.
- Reject unmapped or misaligned requests without modifying state. For example, 0x10003FFC is the last legal RAM word and 0x10004000 is outside RAM.

## Firmware layout

Place the reset entry at zero and initialize the downward-growing stack pointer to 0x10004000. Decrement it before the first store. The first assembly demo can construct constants in registers. Before running C code, provide a way to initialize RAM data and read constants, since this design has no data port to ROM. One simulation option is a separate RAM initialization image for .data and .rodata, with startup code clearing .bss.
