# Architecture and interfaces

[Project overview](../README.md) · [Memory map](memory_map.md) · [Test plan](verification_plan.md)

These are proposed interfaces for the first implementation. Use one rising-edge clock with a 50 MHz target and synchronous active-low reset (`rst_n`). Reset clears valid bits, pending transfers and peripheral state. RAM contents are unspecified after reset.

## FIFO contract

Implement `sync_fifo` with parameters `WIDTH=8` and `DEPTH=16`. Support depths of at least two, including non-powers of two. Instantiate separate queues for UART transmit and receive.

| Port | Direction | Meaning |
| --- | --- | --- |
| clk, rst_n | Input | Clock and reset |
| wr_en, rd_en | Input | One write and one read request per cycle |
| din | Input | WIDTH-bit write data |
| dout | Output | WIDTH-bit registered read data |
| full, empty | Output | Combinational flags from current occupancy |

Determine acceptance from the flags **before** the rising edge. Accept a read when `rd_en && !empty` and a write when `wr_en && !full`. A rejected request leaves its pointer unchanged.

| Both requested | Read | Write | Occupancy change |
| --- | --- | --- | --- |
| Empty | Reject | Accept | +1 |
| Partially full | Accept oldest word | Accept | 0 |
| Full | Accept oldest word | Reject | −1 |

Reset clears both pointers, occupancy and `dout`. Keep `dout` stable until a read succeeds. Increment each accepted pointer modulo DEPTH, wrapping explicitly at DEPTH−1. Use at least `$clog2(DEPTH+1)` bits for occupancy. No memory clear is required.

## Processor and memory

The proposed RV32I pipeline uses fetch, decode, execute, memory and writeback stages. Fetch starts at zero through a dedicated ROM port. The data decoder selects RAM or APB. Forward available results, stall load-use dependencies and flush younger instructions on a taken branch or jump. Register x0 always reads zero.

The core holds a data request, address, write direction, byte enables and write data stable until completion. Freeze dependent pipeline state while waiting. Complete a store once and suppress writeback for failed loads. For the first demo, latch a fault and halt on illegal accesses. Trap handling and full ISA compliance remain future verification work.

## APB3 transfer

```mermaid
stateDiagram-v2
    [*] --> Idle
    Idle --> Setup: Request latched
    Setup --> Access: Next clock
    Access --> Access: PREADY low
    Access --> Idle: PREADY high
```

In setup, assert exactly one PSEL with PENABLE low. In access, raise PENABLE and hold PSEL, PADDR, PWRITE and PWDATA stable through wait cycles. Sample PRDATA and PSLVERR on completion. Apply register side effects only on a successful completion. Return to idle before accepting another request.

For registered FIFO reads, the UART wrapper must reserve the head byte, issue one internal pop and wait for valid registered data before completing the APB read. Never repeat the pop during a wait.

## External interfaces

Use clock enables for UART and SPI. Synchronize asynchronous UART RX and GPIO inputs before use. The proposed UART uses 8N1 at 115200 baud. SPI uses mode 0, MSB first, with one active-low chip select per byte. The initial firmware polls status flags. See the [register definitions](register_map.md).
