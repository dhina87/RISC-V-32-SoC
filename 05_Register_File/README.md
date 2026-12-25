# RV32I register file

From the extracted 05_Register_File directory in Windows CMD, run run_regfile.cmd and then gtkwave wave.vcd. The script assumes D:\oss-cad-suite. It generates simulation.vvp, wave.vcd and synthesis.log.

The 5-bit addresses rs1 and rs2 select two independent 32-bit outputs rd1 and rd2. At a rising edge, synchronous active-high rst clears all writable registers. Otherwise we writes wd to rd unless rd is zero. Resetting x1 through x31 is a teaching choice with a hardware cost. Only x0 must always read zero.

There is no forwarding. A read of the write destination sees old data before the edge and new data after the update. A pipeline stage sampling at that same edge sees the old value. Consider bypass logic when integrating the pipeline.

Use unsigned decimal for rs1, rs2, rd, wd, rd1 and rd2. Add clk, rst and we. Zoom to 0–80 ns. Samples are taken 1 ns after each rising edge.

| ns | Action | rd1 | rd2 |
|---|---|---:|---:|
|6|Reset overrides write|0|0|
|16|Write x5|10|0|
|26|Write x6|10|20|
|36|Write x7 while reading x5 and x6|10|20|
|46|Ignore write to x0|0|30|
|56|Disabled write to x7|30|30|
|66|Overwrite x7 on both read ports|42|42|
|76|Reset overrides write|0|0|

The value 30 comes from test stimulus. In a CPU the ALU supplies the sum through the write-back path. The remaining tests fill all registers, sweep every ordered pair of read addresses, apply reproducible mixed traffic, and audit state before and after reset.
