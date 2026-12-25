# RV32I integer ALU

From this directory in Windows CMD, run run_alu32.cmd and then gtkwave wave.vcd. The script assumes D:\oss-cad-suite. In VS Code use the terminal because the earlier build task expects .v files.

This combinational block has no clock. A later decoder must validate instructions and provide op. The lower three bits follow funct3 for register operations. Set bit 3 only for SUB or SRA. For immediate arithmetic the decoder supplies the extended immediate on b. Never copy instruction bit 30 blindly for ADDI.

| op (hex) | Operation |
|---|---|
|0|ADD|
|1|SLL|
|2|SLT (signed)|
|3|SLTU (unsigned)|
|4|XOR|
|5|SRL|
|6|OR|
|7|AND|
|8|SUB|
|D|SRA|

Shifts use b[4:0]. The result wraps to 32 bits. Flags are local debug outputs. Zero and negative describe the result. Arithmetic flags are cleared outside ADD/SUB. For SUB carry means no borrow. Unused codes produce invalid=1 and result=0. The CPU must separately suppress writes on illegal instructions.

In GTKWave display a, b, op and result as hex. The first seven samples, spaced 10 ns apart, show signed overflow, unsigned carry, borrow, SLT, SLTU, SRL and SRA. Later samples sweep 100 boundary pairs and 1000 pseudorandom pairs per control code. A mismatch stops the run. ZNCBVI means zero, negative, carry, borrow, overflow, invalid.
