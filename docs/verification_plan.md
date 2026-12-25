# Verification plan

[Interface contract](architecture.md) · [Register behavior](register_map.md) · [Results template](performance.md)

All tests are planned. Record the tested commit and tool versions with each run.

## First regression · tb_fifo

Use a 20 ns clock. Drive inputs on falling edges, predict acceptance from the pre-edge flags and compare outputs after the rising edge has settled. Maintain an independent queue of expected bytes. Fail with `$fatal(1, ...)` on the first mismatch or timeout. Print PASS only after all checks finish.

| Test | Stimulus | Required observation |
| --- | --- | --- |
| Reset | Hold rst_n low for two rising edges | Empty high, full low, dout zero |
| Underflow | Read while empty | No state change |
| Fill | Write 0 through 15 | Full only after byte 15 |
| Overflow | Attempt write of 0xFF | Original contents preserved |
| Full boundary | Request read and write together | Read 0, reject write |
| Wrap | Enqueue 16, then drain | Receive 1 through 16 in order |
| Empty boundary | Request both with 0xA5 | Only write accepted, dout holds |
| Interior | Request both with 0x5A | Read 0xA5, then drain 0x5A |
| Reset during use | Reset a nonempty queue | Old entries become inaccessible |

Repeat with depth 5 using adjusted limits. Run at least 1,000 randomized cycles per seed and log the seed. Check occupancy bounds, no simultaneous full and empty, and stable dout on rejected reads. See [run commands](../README.md).

## Subsystem checks

| Module | Stimulus and expected outcome |
| --- | --- |
| UART | Loop back 00, 55, AA and FF. Check bit duration, framing errors, overrun and one FIFO pop per read. |
| APB3 | Insert zero, one and several wait cycles. Assert stable control, one selected slave and exactly one side effect. |
| GPIO | Write output and direction patterns. Verify synchronized inputs and rejection of writes to DATA_IN. |
| Timer | Use reload 1 and 3. Count exact expiry cycles in both modes and check flag clearing. |
| SPI | Connect MOSI to MISO. Check eight rising edges per byte, idle-low clock and busy rejection. |
| CPU | Check x0, signed comparisons, forwarding, load-use stalls and suppression of wrong-path stores. |
| Memory | Exercise first and last addresses, byte enables, sign extension, invalid offsets and alignment faults. |

## Integration exit criteria

Boot a small ROM program, store and reload a RAM signature, drive GPIO and send a known UART string. A monitor must compare each byte and count each committed store with APB waits enabled. End on a checked completion signature or fail on timeout. Save the run command, log summary and selected waveform evidence under reports/verification. Document unsupported instructions before claiming RV32I conformance.
