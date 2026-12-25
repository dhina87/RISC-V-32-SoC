# Four-bit arithmetic labs

Copy these folders into the existing 02_Combinational_Circuits directory. Run run_arithmetic.cmd from that directory in CMD, or open each design .v file in VS Code and press Ctrl+Shift+B. Each testbench writes wave.vcd in its folder and stops at the first mismatch. Use the design tab for lint and synthesis.

1. rca4 chains four full-adder stages. Observe dut.c[4:0] for A=1111, B=0000, cin=1. The carry crosses all four stages. RTL simulation has no physical gate delays.
2. addsub4 uses sub=0 for addition and sub=1 for A + (~B) + 1. During subtraction carry=1 means no unsigned borrow. Signed overflow means the mathematical signed result exceeds the range -8 through 7.
3. alu4 selects an operation with op. Carry, borrow and overflow are cleared for non-arithmetic operations. Zero and negative describe the four result bits.

| op | Function |
|---|---|
|000|ADD|
|001|SUB|
|010|AND|
|011|OR|
|100|XOR|
|101|Logical shift left by B[1:0]|
|110|Logical shift right by B[1:0]|
|111|Signed less-than, returning 0001 or 0000|

Each ALU operation spans 2560 ns. Select a, b, op, result and flags in GTKWave. At 1130 ns, 7 + 1 produces 1000 with overflow. At 2410 ns, 15 + 1 produces 0000 with carry. At 3090 ns, 3 - 5 produces 1110 with borrow.
