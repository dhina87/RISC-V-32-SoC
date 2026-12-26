# Address spaces

All addresses are byte addresses. The same number can select ROM on instruction fetch and RAM or I/O on a data access.

| Port | Range | Capacity |
|---|---|---|
| 16_SoC instruction | 0x000–0x0FF | 256 B |
| 17_Firmware instruction | 0x000–0x3FF | 1 KiB |
| Data RAM in both | 0x000–0x0FF | 256 B |
| UART | 0x100–0x1FF | Two implemented words |
| GPIO | 0x200–0x2FF | Six implemented words |
| Timer | 0x300–0x3FF | Five implemented words |

![Data address decoding](images/memory_map.png)

RAM supports aligned byte, halfword and word operations. Initialize each RAM location before reading. Only aligned LW and SW may reach peripheral registers. Unimplemented offsets, unsupported directions and unmapped addresses fault. The full page address is decoded so high addresses do not alias low peripherals.

The [register guide](register_map.md) lists individual words. The [C demo](firmware.md) reserves three RAM words and uses a descending stack.
