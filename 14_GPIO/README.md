# Stage 24 | 32-bit GPIO
Extract 14_GPIO beside 13_UART. In the OSS CAD Suite Command Prompt run run_gpio.cmd from this folder. The script assumes D:\oss-cad-suite. No earlier RTL is needed. The 40 ns testbench clock models 25 MHz.

## Local register map
| Byte offset | Name | Access | Function |
|---|---|---|---|
|0x00|PIN|R|Synchronized pad levels, including driven pins when pads are connected|
|0x04|OUT|RW|Output latch even while high impedance|
|0x08|DIR|RW|1 drives OUT, 0 releases pin|
|0x0C|SET|W|Ones set OUT bits|
|0x10|CLEAR|W|Ones clear OUT bits|
|0x14|TOGGLE|W|Ones invert OUT bits|

## SoC connection
Use one common clk and synchronous active-high rst. Reset on a rising edge clears both latches and synchronizer stages. Preload OUT before enabling DIR to avoid unwanted pulses. Each valid && ready rising edge is a separate transaction. Assert valid only when selected. ready is high outside reset. Sample combinational rdata and error at the transfer edge. wr=1 writes. Unsupported offsets, misalignment and access violations raise error and have no effect. Idle and invalid reads return zero. Write strobe bit 0 enables bits 7:0 up to bit 3 enabling 31:24. Zero strobes are a legal no-op on writable registers.

Reserve a 256-byte aligned window in the later interconnect. Decode upper address bits before selecting the block. Forward aligned local byte offsets. Use 32-bit aligned accesses initially. For subword support, adapt CPU addresses, strobes, data shifts and read extraction in the bus bridge. Never repeat a completed TOGGLE during a CPU stall.

Connect gpio_out, gpio_oe and gpio_in between gpio32 and gpio_pads by name. Place the bidirectional pins at the FPGA boundary only. The two-stage synchronizer is for independent levels. It cannot debounce switches, ensure a coherent asynchronous word or reliably capture narrow pulses. Floating pins may read Z in simulation. Use appropriate external or board pull resistors for real inputs. Avoid competing drivers.

## Verification
bus_tb checks 7 initial transactions, 512 offset/access combinations, 160 byte-mask transactions and 2048 deterministic mixed accesses. It also tests idle and reset priority. pads_tb checks every pin and a mixed-direction readback.

Run gtkwave bus.vcd and zoom to 0–400 ns. Add addr, wr, wdata, wstrb, gpio_out, gpio_oe, rdata, valid and error in bus_tb. In gtkwave pads.vcd view pins, ext_en, ext_data, gpio_oe and rdata. The final mixed read is 0x12349876.
Both modules are linted. Generic Yosys synthesis covers gpio32. Physical I/O buffer mapping, pin assignments and timing are board-specific and deferred.
