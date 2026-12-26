# Stage 23 | Full-duplex UART
Extract 13_UART beside 12_Timing. In OSS CAD Suite CMD run run_uart.cmd from this directory. The batch file assumes D:\oss-cad-suite. No earlier RTL or FPGA is needed. Close open VCD files before repeating. The top module is uart. See rtl.f for source order.

## Interface
All inputs except rx are synchronous to clk. Assert active-high rst for at least one rising edge. Reset aborts transfers. The serial pins use idle high, one low start bit, eight data bits LSB first, no parity and one high stop bit. At CLK_HZ=25000000 and BAUD=115200 the rounded divisor is 217 (8680 ns per bit). Keep at least 16 clocks per bit and check the rounding error when changing parameters. Testbenches assume the defaults.

Hold tx_data and tx_valid until a rising edge with tx_ready high. Deassert valid after acceptance unless another byte is waiting. tx_busy spans the frame. tx_done pulses for one cycle after the stop bit. The sender has one clock of idle between consecutive accepted frames.

The receiver synchronizes rx with two flip-flops and samples once per bit near its center. rx_valid pulses for one clock on a good byte. Capture rx_data then. A low stop bit pulses frame_error instead, leaving the previous good byte intact. rx_busy includes waiting for high after a break. No FIFO, CPU registers or interrupts yet. A future bus adapter must latch received bytes and status until software reads them.

## Verification
loop_tb checks every TX clock against an independent 217-clock-per-bit expectation, loops all 256 bytes through the top and resets during transmission. rx_tb uses an independent source with 8681 ns bits, two additional frames at 8507 and 8854 ns, short noise, bad stop, prolonged low and recovery. These are specific test cases, not a guaranteed baud tolerance.

Run gtkwave loop.vcd and inspect tx, tx_data, tx_ready, tx_busy, tx_done, rx_valid and rx_data. tx_data deliberately changes after acceptance. Zoom to 0–270 us. In rx.vcd inspect rx, valid, data, frame_error and busy over 0–390 us. Dumps stop early to limit size while all tests continue. Yosys generates generic statistics in synthesis.log. No physical timing or board I/O is verified here.
