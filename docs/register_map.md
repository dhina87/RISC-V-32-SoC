# Peripheral register map

[Address allocation](memory_map.md) · [Verification](verification_plan.md)

Proposed register offsets are relative to each device base. All transfers are aligned 32-bit words. RO means read only, WO write only and RW read/write. Reserved bits read zero and ignore writes. Wrong-direction and undefined accesses return PSLVERR without side effects.

## UART · 0x40000000

| Offset | Name | Access | Reset | Fields and behavior |
| --- | --- | --- | --- | --- |
| 0x00 | TXDATA | WO | — | Bits 7–0 enqueue one byte. Error if full. |
| 0x04 | RXDATA | RO | — | Bits 7–0 return and remove the oldest byte. Error if empty. |
| 0x08 | STATUS | RO | 0x06 | Bit 0 TX full, 1 TX empty, 2 RX empty, 3 RX full, 4 TX busy |
| 0x0C | ERRORS | RW | 0 | Bit 0 framing error, 1 RX overrun. Write one to clear each flag. |

Use a fixed baud rate initially. Poll STATUS bit 0 before writing. For a fully drained transmitter, require bit 1 set and bit 4 clear. Drop malformed frames and new bytes received while full. A new error takes priority over a simultaneous clear.

## GPIO · 0x40001000

| Offset | Name | Access | Reset | Behavior |
| --- | --- | --- | --- | --- |
| 0x00 | DATA_OUT | RW | 0 | 32-bit output latch |
| 0x04 | DATA_IN | RO | 0 | Synchronized pin samples after reset |
| 0x08 | DIRECTION | RW | 0 | One per output pin, zero per input pin |

To drive the low byte, write 0x000000AA to 0x40001000, then 0x000000FF to 0x40001008. Preloading the latch avoids briefly driving zeros.

## Timer · 0x40002000

| Offset | Name | Access | Reset | Behavior |
| --- | --- | --- | --- | --- |
| 0x00 | CTRL | RW | 0 | Bit 0 enable, bit 1 periodic |
| 0x04 | RELOAD | RW | 0 | 32-bit interval in clocks |
| 0x08 | COUNT | RO | 0 | Current down-counter |
| 0x0C | STATUS | RW | 0 | Bit 0 expired, write one to clear |

A rising enable loads RELOAD. Reject enabling with zero reload or changing RELOAD while enabled. Each subsequent enabled clock decrements COUNT. At 1, set expired and either reload or clear enable and COUNT. Expiry wins over a flag clear. Disabling stops counting. For 1 ms at 50 MHz use 50,000 clocks.

## SPI master · 0x40003000

| Offset | Name | Access | Reset | Behavior |
| --- | --- | --- | --- | --- |
| 0x00 | DATA | RW | 0 | Write bits 7–0 to start, read the last received byte |
| 0x04 | STATUS | RO | 0 | Bit 0 busy, bit 1 done |
| 0x08 | DIV | RW | 4 | Bits 15–0 set clocks per half-period |

Reject DATA and DIV writes while busy and reject a zero divisor. Clear done on each accepted start and set it on completion. Sample MISO on rising edges and shift on falling edges. At DIV=4 and 50 MHz the nominal SCLK is 6.25 MHz.
