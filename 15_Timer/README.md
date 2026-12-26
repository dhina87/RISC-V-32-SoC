# Stage 25 | 32-bit programmable timer
Extract 15_Timer beside 14_GPIO. Run run_timer.cmd in the OSS CAD Suite Command Prompt. The script uses D:\oss-cad-suite. No other project files are needed.

## Bus and register map
Use the same local interface as gpio32. Decode a 256-byte aligned window externally. Present aligned byte offsets on addr[7:0]. valid && ready at each rising edge accepts one transaction. ready is high outside synchronous active-high reset. wr=1 writes wdata. Lane 0 of wstrb enables bits 7:0. Reads are combinational before the edge. Invalid offsets, misaligned transfers and writes to COUNT raise error with zero read data and no register write. Time continues during reads, errors and status writes.

| Offset | Name | Access | Reset | Description |
|---|---|---|---|---|
|0x00|CTRL|RW|0|Bit 0 enable, bit 1 periodic, bit 2 IRQ enable. Reserved bits read zero.|
|0x04|PRESCALE|RW|0|Clocks per tick minus one|
|0x08|COMPARE|RW|1|Ticks per expiration. Zero means 2^32 ticks via wraparound.|
|0x0C|COUNT|R|0|Completed ticks in the current interval|
|0x10|STATUS|RW1C|0|Bit 0 sticky pending. Write one to clear.|

Any CTRL write using lane 0 or PRESCALE/COMPARE write with at least one enabled lane resets count and divider phase, taking priority over expiry. Pending is preserved. Disable before reprogramming. A write with no lanes enabled has no effect. The first counting edge is the next rising edge after enable. Expiration resets count and phase and sets pending. One-shot also clears enable. Periodic mode starts the next interval automatically. expired is high for each expiry cycle, so consecutive single-clock events keep it high. irq = pending AND irq_en. A simultaneous expiration beats a STATUS clear. Multiple pending events coalesce. Disable before clearing a timer firing every clock.

## Example at 25 MHz
Write CTRL=0, STATUS=1, PRESCALE=24, COMPARE=1000, CTRL=7 using full word writes. The tick is 1 us and expiry repeats every 1 ms. CTRL=5 instead triggers once. For polling, use CTRL=3 and read STATUS bit 0. Acknowledge with STATUS=1. CTRL=0 stops and resets elapsed count. CPU trap entry and interrupt delivery are outside this peripheral.

## Verification
timing_tb checks count, enable, expired and irq for one-shot and periodic intervals including a 25,000-clock period. bus_tb covers all 256 byte offsets, 16 strobe combinations on both 32-bit config registers, IRQ masking, acknowledgment, collision, restart and reset. The long 2^32-tick interval is not simulated in full.

Open timing.vcd in GTKWave. Expand timing_tb/dut and add clk, enable, periodic, phase, count, expired, pending and irq. Zoom to 0–4 us. The first two cases use 3 clocks per tick and 4 ticks per interval (480 ns). Dumping then stops to limit file size. Open bus.vcd near the final 2 us for the IRQ tests. synthesis.log contains generic Yosys statistics.
