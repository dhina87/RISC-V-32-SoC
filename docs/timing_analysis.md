# ECP5 timing estimates

![Windows and reference post-route results](images/timing_comparison.png)

Both studies use an ECP5-25K CABGA381 speed grade 6 model, seed 1 and a 25 MHz internal target (40 ns). Use the final post-route result. The earlier placement estimate can change substantially after routing.

| Wrapper | Windows post-place | Windows post-route | Linux reference post-route |
|---|---:|---:|---:|
| Pipeline | 48.15 MHz | 66.05 MHz | 65.69 MHz |
| Assembly SoC | 41.76 MHz | 47.52 MHz | 51.96 MHz |

The Windows pipeline report gives a minimum period of 15.139 ns and 24.861 ns estimated margin. For the assembly SoC, 1000 / 47.52 gives about 21.04 ns and 18.96 ns margin. These are internal setup estimates for the routed designs.

The bundled reports are separate Linux runs. Compare [pipeline log](../12_Timing/reference/route.txt), [pipeline JSON](../12_Timing/reference/timing.json), [SoC log](../16_SoC/reference/route.txt) and [SoC JSON](../16_SoC/reference/timing.json). Different wrappers, fixed ROM contents and tool versions affect placement. The difference cannot be attributed solely to peripheral logic.

The timing wrappers use registered observation signals. The SoC wrapper separates GPIO input, output and enable. No board pin assignment or external I/O timing has been validated. The 1 KiB firmware configuration requires a new implementation run.
