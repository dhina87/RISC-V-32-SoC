# RISC-V-32-SoC

A SystemVerilog project to build and verify a five-stage, 32-bit RISC-V processor with memory-mapped peripherals. The first system demo will run a program from ROM, write a GPIO pattern and transmit a message over UART.

**Status** · Design proposal and repository structure. RTL, testbenches, firmware and build scripts are placeholders. No simulation or timing results have been recorded.

```mermaid
flowchart TD
    CPU["RV32I pipeline"] -->|Fetch| ROM["16 KiB instruction ROM"]
    CPU -->|Load or store| BUS["Data bus and address decoder"]
    BUS --> RAM["16 KiB data RAM"]
    BUS --> APB["APB3 bridge and decoder"]
    APB --> UART["UART"]
    UART --> FIFO["TX and RX FIFOs"]
    APB --> GPIO["32-bit GPIO"]
    APB --> TIMER["Timer"]
    APB --> SPI["SPI master"]
```

## Start with the FIFO

The UART needs two queues. Build and test one synchronous FIFO before connecting either serial interface. The [architecture](docs/architecture.md) specifies how it handles simultaneous reads and writes. The [test plan](docs/verification_plan.md) gives the expected results.

After implementing `rtl/peripherals/fifo/sync_fifo.sv` and `tb/tb_fifo.sv`, run these commands in PowerShell from the repository root with Icarus Verilog on PATH.

```powershell
New-Item -ItemType Directory -Force build | Out-Null
iverilog -g2012 -Wall -s tb_fifo -o build/fifo.vvp rtl/peripherals/fifo/sync_fifo.sv tb/tb_fifo.sv
if ($LASTEXITCODE -eq 0) { vvp build/fifo.vvp }
```

Look for a final `PASS` and a zero exit code. If the testbench writes a waveform, open it with `gtkwave build/fifo.vcd`.

## Design documents

| Question | Guide |
| --- | --- |
| When does the CPU stall? | [Architecture and interfaces](docs/architecture.md) |
| Where do loads and stores go? | [Memory map](docs/memory_map.md) |
| Which bits control each device? | [Peripheral registers](docs/register_map.md) |
| How will failures be detected? | [Verification plan](docs/verification_plan.md) |
| How will speed and area be measured? | [Performance measurements](docs/performance.md) |

## Implementation order

- [x] Set up the repository and document the proposed interfaces.
- [ ] Verify the FIFO, then connect UART TX and RX.
- [ ] Implement the APB3 bridge, GPIO, timer and SPI master.
- [ ] Verify the processor, connect ROM and RAM, and test stalls.
- [ ] Run bare-metal firmware and check GPIO and UART output.
- [ ] Automate regression, synthesize and measure timing on a selected target.

Source lives in `rtl/`, tests in `tb/`, and programs in `firmware/`. Keep automation in `scripts/`, board constraints in `fpga/` and reviewed results in `reports/`. Use `build/` for generated files.

Maintainer · Dhinakaran S
