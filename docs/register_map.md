# Peripheral register reference

Use volatile 32-bit accesses. R means read, W means write and W1C means write a one to clear.

| Address | Register | Access | Meaning |
|---|---|---|---|
| 0x100 | UART DATA | R/W | Read consumes a buffered byte. Write transmits the low byte |
| 0x104 | UART STATUS | R/W1C | Bit 0 TX ready, 1 RX full, 2 overrun, 3 framing. Bits 2 and 3 are W1C |
| 0x200 | GPIO PIN | R | Two-stage synchronized input levels |
| 0x204 | GPIO OUT | R/W | Output latch |
| 0x208 | GPIO DIR | R/W | One drives a pin, zero releases it |
| 0x20C | GPIO SET | W | Ones set selected output bits |
| 0x210 | GPIO CLEAR | W | Ones clear selected output bits |
| 0x214 | GPIO TOGGLE | W | Ones invert selected output bits |
| 0x300 | Timer CTRL | R/W | Bit 0 enable, 1 periodic, 2 IRQ enable |
| 0x304 | PRESCALE | R/W | Clocks per tick minus one |
| 0x308 | COMPARE | R/W | Ticks to expiry. Zero selects 2^32 ticks |
| 0x30C | COUNT | R | Completed ticks |
| 0x310 | STATUS | R/W1C | Bit 0 sticky pending |

## Usage

Poll UART status bit 0 before a write and bit 1 before a read. Empty reads return zero. The one-byte mailbox preserves its oldest unread byte on overrun. Serial format is 115200 baud, 8N1 at 25 MHz.

Preload GPIO OUT before enabling DIR. Allow for input synchronization before reading back.

Stop the timer and clear pending before reconfiguration. Write 24 to PRESCALE, 1000 to COMPARE and 5 to CTRL for a one-shot 1 ms interval at 25 MHz. A configuration write restarts elapsed time. Writing 1 to STATUS acknowledges expiry. A new event wins over a simultaneous clear.
