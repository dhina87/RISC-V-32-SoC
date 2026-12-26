# Pipeline performance

![CPI, efficiency and cycle contributions](images/benchmark_comparison.png)

The seven [benchmark rows](../11_Benchmarks/verification/expected.csv) match the reported Windows run. Aggregate CPI is total cycles divided by total retired instructions. IPC is its reciprocal. For this single-issue design, throughput efficiency is IPC divided by one instruction per clock.

| Workload | Cycles | Retired | Stalls | Redirects | CPI | IPC |
|---|---:|---:|---:|---:|---:|---:|
| independent | 771 | 641 | 0 | 63 | 1.20281 | 0.83139 |
| dependent | 771 | 641 | 0 | 63 | 1.20281 | 0.83139 |
| load_use | 451 | 257 | 64 | 63 | 1.75486 | 0.56984 |
| scheduled | 387 | 257 | 0 | 63 | 1.50584 | 0.66408 |
| branch | 515 | 257 | 0 | 127 | 2.00389 | 0.49903 |
| fibonacci | 284 | 202 | 0 | 39 | 1.40594 | 0.71127 |
| bubble_sort | 1248 | 886 | 120 | 119 | 1.40858 | 0.70994 |
| **Total** | **4427** | **3141** | **184** | **537** | **1.40942** | **0.70951** |

The cycle total equals 3,141 retirements + 184 stalls + 1,074 redirect cycles + 28 pipeline fill cycles. Redirects cost 24.26% of this run. Scheduling an independent operation between a load and its consumer saved 64 cycles, a 14.19% reduction. The independent and dependent loops both took 771 cycles despite 64 versus 512 forwarded operands.

## Integration workloads

| Demo | Cycles | Retired | Stalls | Redirects |
|---|---:|---:|---:|---:|
| Assembly | 25,033 | 10,466 | 4,859 | 4,852 |
| C | 25,048 | 12,558 | 4,166 | 4,160 |

Both demos poll peripherals. The counts include waiting for the timer and UART. These measurements describe simulated workloads. They do not measure board throughput or power.
