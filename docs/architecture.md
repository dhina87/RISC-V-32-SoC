# Architecture

The [integrated top](../17_Firmware/rtl/rv32i_soc.sv) has separate instruction and data paths. Fetch reads the ROM while the MEM stage accesses data RAM or one peripheral. The register file holds x1 through x31. Reads of x0 return zero.

![Five stages and feedback paths](images/pipeline_architecture.png)

## Dependencies

The [hazard unit](../17_Firmware/rtl/hazard_unit.sv) compares actual source registers with pending destinations. EX/MEM has priority over MEM/WB for a usable result. A load cannot supply its consumer from EX/MEM. When the following instruction needs that load, the pipeline holds fetch and decode and inserts a bubble into EX. A WB-to-decode bypass covers simultaneous reads and writes.

![Select codes for the two forwarding multiplexers](images/forwarding_unit.png)

## Control and faults

EX resolves jumps and conditional branches. A redirect invalidates younger work in fetch and decode. The benchmark model charges two cycles per redirect. MEM resolves access faults before a younger operation can commit. An older WB instruction can still retire. A trap records cause and PC and halts the machine until reset.

## Integration

The [interconnect](../17_Firmware/rtl/soc_bus.sv) returns data or a fault in the access cycle. A busy UART write faults, so firmware polls ready before sending. A slower device would need pipeline backpressure. Nine counter outputs expose performance data for verification. They are not software CSRs.

See the [memory map](memory_map.md) and [register guide](register_map.md).
