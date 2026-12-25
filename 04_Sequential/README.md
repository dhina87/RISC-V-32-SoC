# Stage 4 • Clocked RTL

In the VS Code CMD terminal, enter this directory and run run_seq.cmd. The script assumes D:\oss-cad-suite. Run gtkwave wave.vcd for the waveform. Each synthesis log is named after the module.

Start with dff.sv and reg32.sv. Read <= as a nonblocking assignment. Each rising edge samples the inputs and schedules updates. A disabled register retains its value. The testbench changes inputs on falling edges and checks outputs 1 ns after rising edges to avoid races. The 10 ns simulation clock is a test stimulus, not a measured hardware timing limit.

Append clk, rst, d, q, en, data_in, data_out, count, stall, redirect, target and pc. Display pc and target in hex. Inspect 0–90 ns first.

| Rising edge (ns) | q | Register (decimal) | Count | PC (hex) |
|---|---|---|---|---|
|5|0|0|0|00|
|15|1|42|1|04|
|25|0|42|1|04|
|35|1|99|2|40|
|45|0|99|2|80|
|55|1|99|2|84|
|65|1|11|3|FFFFFFFC|
|75|0|11|3|00|
|85|0|0|0|00|

The register and counter share en only in this lab. The PC has its own control. Reset is synchronous and active high. PC priority is reset, redirect, stall, then PC+4. Targets are assumed aligned. Instruction decoding and misalignment traps belong to later integration. No compressed instructions are assumed.

Practice predicting why the PC changes at 45 ns despite stall, and why the counter returns to zero at 245 ns. The final reset occurs at 415 ns.
