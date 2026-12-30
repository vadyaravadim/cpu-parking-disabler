# Raw results behind the core parking numbers

Every core parking benchmark number we publish comes from the series in this folder. Every boot ran every state of
its block once, in a balanced order.

| Series | Block | States | Boots | Recorded (local time) |
|---|---|---|---|---|
| [`parking-retest-2/`](parking-retest-2/) | main | 9 | 18 | 2026-11-25 15:35 to 2026-11-26 05:07 |
| [`parking-retest-2-ceiling/`](parking-retest-2-ceiling/) | ceiling, parking forced | 3 | 6 | 2026-11-27 13:06 to 15:20 |
| [`parking-retest-2-ceiling-topup/`](parking-retest-2-ceiling-topup/) | one repeat of ceiling boot 0, for one test | 3 | 1 | 2026-11-27 21:20 to 21:42 |

- The `parking-bench` files are the unedited output of
  [`parking-bench.ps1` as of commit 7fe8f81](https://github.com/vadyaravadim/cpu-parking-disabler/blob/7fe8f81/bench/parking-bench.ps1).
  Every bench result, the failed attempts included, records the SHA256 of the script that wrote it
  (`metadata.benchScript.sha256`): `b29cc5289bfc0f738574fcb6c0a5784ad3dee4c555b8d6b75f0a7a0421a258a5`. That is the
  hash of the file as Git checks it out on Windows, with CRLF line endings; the blob in Git stores LF.
- [`parking-retest-2.tables.md`](parking-retest-2.tables.md) and
  [`parking-retest-2-ceiling.tables.md`](parking-retest-2-ceiling.tables.md) are the complete output of
  [`../tools/Get-ParkingSeriesTable.ps1`](../tools/Get-ParkingSeriesTable.ps1) over these folders. The
  `.summary.json` files next to them hold the same numbers plus every per-boot value of the tests. A test in
  `../tests` rebuilds both from the committed files and fails if they differ.
- How the series were measured and read was fixed in [`parking-retest-2.rules.md`](parking-retest-2.rules.md)
  before they ran, see [How the numbers are judged](#how-the-numbers-are-judged).
- No test and no number is taken across the main block and the ceiling block. They ran as separate chains.

## Short answer

`cpu-parking-disabler.ps1` makes two changes: core parking minimum 100 (`CPMINCORES`, `CPMINCORES1`, the `min`
states below) and energy performance preference 0 (`PERFEPP`, `PERFEPP1`, the `epp` states).

- **`CPMINCORES` 100 cut the burst wake from about 30 ms to about 0.3 ms**: the time until the last of 32 threads
  starts after 2 s of idle, median of the runs. Verdict `helped`, in 17 of 17 boots.
- **In uncapped CS2 it cost about 4 fps of 724 (0.55%), and the 1% low got about 0.5% worse.** Both rows read
  `hurt`: the shift is measurable, and it is small. Both shifts are smaller than the margins fixed in advance for
  `no difference` (1% for average fps, 3.3% for the 1% low), but the Holm-adjusted p is under 0.05, so the verdict is `hurt`.
- **The script's two changes together** (`min-epp`, a mixed effect, not one setting) read the same way: burst wake
  `helped`, average fps `hurt` by 3.75 fps (0.52%), 1% low `hurt` by 0.48%.
- **EPP 0 alone, Game Mode off, and every comparison under a 144 fps cap read `no difference`.** One row reads
  `cannot tell`: the burst wake of `epp` against `stock`. Every other tested row reads `no difference`.
- **Forced parking (`CPMAXCORES` 25) is a ceiling, not what a PC does by itself.** There the burst wake was
  160 ms against 0.3 ms with `CPMINCORES` 100 (`helped`, 6 of 6 boots, one of them a repeat boot, see
  [Ceiling block](#ceiling-block-6-boots)).

## Testbed

- Intel Core i9-14900F (8 P-cores, 16 E-cores, 32 logical CPUs), MSI MAG B760M MORTAR II (BIOS 1.C0), AMD Radeon
  RX 7800 XT (driver 32.0.32029.2010), a 180 Hz monitor.
- Windows 11 26H2, build 26300.9818, Memory Integrity on. Every bench result records the OS build and every
  processor power setting of the plan (`metadata.power`), every runner record the CPU, board, BIOS, microcode,
  Memory Integrity state, boot clock flags, GPU driver and the drivers of the two HD Audio controllers.
- Audio drivers: Realtek High Definition Audio 6.0.10007.1 (motherboard codec) and AMD High Definition Audio
  Device 10.0.1.41 (the GPU's audio output).
- Counter-Strike 2 build 1.42.0.0 (`load.build`, checked by the runner before every game step), PresentMon 2.6.0.
- Interrupt mode (`MSISupported`) of four PCI devices, read from the registry on 2026-11-25 before the main
  series started and again on 2026-11-26 (not in these files): motherboard HD Audio controller (Intel, device 7A50) 0, the GPU's
  HD Audio controller (AMD, device AB30) 0, USB 3.20 xHCI host controller (Intel, device 7A60) 1, the GPU (AMD
  Radeon RX 7800 XT, device 747E) 1. These are the values the drivers set on this board; the series changed none
  of them.
- Power plan: Balanced. Its default values on this CPU are the `stock` state below.
- Game Mode: on in every state except `gm-off-stock` and `gm-off-epp` (`AutoGameModeEnabled`, recorded in every
  game result). With Game Mode on, Windows ran the game under processor power profile 12, which
  [`testbed-checks/ppm-profiles.txt`](testbed-checks/ppm-profiles.txt) names `GameMode`; a bench result records
  the profile as its id only (`ppm.captureProfile`).

## States

The states of both blocks, from the rules file:

| Unit | CPMAXCORES | CPMINCORES | CPMINCORES1 | PERFEPP | PERFEPP1 | Game Mode | fps_max | Steps |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| stock | 100 | 4 | 0 | 33 | 33 | on | off | burst, game |
| min | 100 | 100 | 100 | 33 | 33 | on | off | burst, game |
| epp | 100 | 4 | 0 | 0 | 0 | on | off | burst, game |
| min-epp | 100 | 100 | 100 | 0 | 0 | on | off | burst, game |
| cap-stock | 100 | 4 | 0 | 33 | 33 | on | 144 | game |
| cap-min | 100 | 100 | 100 | 33 | 33 | on | 144 | game |
| cap-min-epp | 100 | 100 | 100 | 0 | 0 | on | 144 | game |
| gm-off-stock | 100 | 4 | 0 | 33 | 33 | off | off | game |
| gm-off-epp | 100 | 4 | 0 | 0 | 0 | off | off | game |
| maxcores25 (forced: the ceiling) | 25 | 4 | 0 | 33 | 33 | on | off | burst, game |
| maxcores25-min (forced: the ceiling) | 25 | 100 | 100 | 33 | 33 | on | off | burst, game |
| maxcores25-epp (forced: the ceiling) | 25 | 4 | 0 | 0 | 0 | on | off | burst, game |

- `stock` is Windows' default Balanced plan on this CPU. `min-epp` is what `cpu-parking-disabler.ps1` sets.
- `cap-` states run the same game with `fps_max` 144. `gm-off-` states turn Game Mode off.
- The `maxcores25` states cap the unparked cores at 25% to force parking. They show the ceiling of the effect, not
  a setting anyone ships, and they run only in the ceiling block.
- Every state wrote its values to AC and DC alike; the desktop ran on AC power throughout.

## Procedure

- Every boot started from a reboot, then waited 300 s after sign-in before its first step. All physical network
  adapters were off (`enabledNetworkAdapters` is 0 in every record). For each series 23 services and 27 scheduled
  tasks that could interfere were switched off and restored after it; `journal.jsonl` records the counts. A
  preflight refused to measure if a known offender (hardware monitors, overlays, RGB and vendor suites, vendor
  updaters, VPN clients) was running.
- Main block: 18 boots, all nine states in every boot. The order is a 9 by 9 Williams square followed by the same
  square with every row reversed, so each state sits in each position twice and follows each other state twice.
  Ceiling block: 6 boots, three states each, one boot for each of the six orders.
- A state with two steps runs `parking-bench.ps1` (the burst test) and then
  `parking-bench.ps1 -Test game -Load cs2`. A state with one step runs the game test only. The capped states add
  `-FpsMax 144`. [`../README.md`](../README.md) has the bench procedure and what the bench rejects.
- `burst`: 50 bursts of 200 ms on 32 threads (one per logical CPU), with 2 s of idle before each burst, so the
  cores have time to park. It records how late each thread starts and how much work the threads get done.
- `game`: Counter-Strike 2 at 1280x720 fullscreen, no vsync, video settings from
  [`../loads/cs2_video.txt`](../loads/cs2_video.txt), on Workshop map 3240880604 (CS2 FPS BENCHMARK DUST2). The
  route starts by itself; the bench waits 15 s after it starts, then PresentMon records 100 s. A capped run sets
  `fps_max` 144 after the map resets it and is rejected when its median frame time misses 1000 / 144 ms by more
  than 2%.
- In every accepted step the bench rejected nothing, PresentMon lost no frame, and the bench ran at high QoS. The
  table script refuses a series otherwise.

## How the numbers are judged

The metrics, the test, the margins and the verdict words were
[committed on 2026-11-24](https://github.com/vadyaravadim/cpu-parking-disabler/blob/c3d8790/bench/results/parking-retest-2.rules.md),
the day before the main series started, in [`parking-retest-2.rules.md`](parking-retest-2.rules.md). After that
commit only its `## Amendments` section changed. A test in `../tests` fails if the text above it differs from that
commit.

- **Pairs inside a boot.** Each comparison takes the state minus the reference within each boot. The burst test
  reads the median wake of the run (`burst.lastWorkerWakeMs.median`), the game test average fps and the 1% low
  (99th percentile frame time) uncapped, and the 0.1% and 1% lows capped. Average fps is not tested under the cap,
  where the cap sets it.
- **Test:** the exact two-sided Wilcoxon signed-rank test, Holm-corrected at alpha 0.05 over the 21 tested rows of
  the main block and, as a separate family, the one tested row of the ceiling block. The shift is the
  Hodges-Lehmann estimate with an interval of at least 90% confidence.
- **Verdict words, first match:** `helped` or `hurt` when the Holm-adjusted p is under 0.05, by the direction of
  the shift. `cannot show` when the comparison changes `CPMINCORES` and the reference state had no parked core
  (it did not happen). `cannot tell` when every boot that differs lies on one side. `no difference` when the
  whole interval lies strictly inside the margin: 10% of the reference median for the burst wake, 1% for average
  fps, 3.3% for the 1% and 0.1% lows. `cannot tell` otherwise. A verdict word says the shift is real, not that it
  is large: read the shift next to it.
- **Mixed effect.** A comparison that moves both changes of the script carries the label "mixed effect: the
  script's two changes". It says what the script does, not what either setting does.
- **Steps left out by a rule fixed in advance:** a burst whose power profile changed inside its window
  (`ppm.captureChanges`), a burst run under the Game Mode profile, or any step whose power state changed. The
  boot stays in every other row.
- **Amendments,** each dated and written before any outcome table was built:
  1. Event of 2026-11-25, recorded 2026-11-27: the first start of `parking-retest-2` stopped in boot 0 and was
     restarted with the same plan (see [What went wrong](#what-went-wrong)). No rule changed.
  2. 2026-11-27, before the repeat boot ran: one repeat boot of ceiling boot 0 for the one ceiling test (see
     [Ceiling block](#ceiling-block-6-boots)). No other rule changed.
  3. 2026-11-29, wording only: the bench prints the frame numbers of each game step to its console and to the
     runner's `-bench.log` as the step ends, so those numbers were on disk during the runs. No table, test or
     comparison was computed from them, and the burst wake numbers are not in those logs.
- **The bench's median is the upper middle value.** A burst run gives 50 per-burst wakes, and the bench reports
  the 26th of the 50 ordered values as the median, not the mean of the two middle ones. Recomputing every burst
  row with the conventional median changes no verdict.
- **Rounding.** The tables print two decimals, so an interval of [-0.0045, 0.01] prints as [0, 0.01]. The
  `.summary.json` files hold the exact values.

## Results

Lower is better for every number in ms. The full tables, with the checks, the power profile changes and the file
of every cell, are in the `.tables.md` files.

### Main block, 18 boots

| Comparison | Metric | Boots | Reference median | State median | Shift | Shift (% of reference) | Interval | Margin | Lower / level / higher | p (Holm) | Verdict | Note |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| min vs stock | Burst wake, median of the run (ms) | 17 | 30.33 | 0.3 | -29.8 | -98.24 | [-30.3, -26.35] | +/-3.03 | 17 / 0 / 0 | < 0.001 | helped | boots left out: 0 |
| epp vs stock | Burst wake, median of the run (ms) | 17 | 30.33 | 29.28 | -0.28 | -0.91 | [-2.3, 3.09] | +/-3.03 | 9 / 0 / 8 | 1 | cannot tell | boots left out: 0 |
| min-epp vs stock | Burst wake, median of the run (ms) | 17 | 30.33 | 0.25 | -29.84 | -98.39 | [-30.35, -26.4] | +/-3.03 | 17 / 0 / 0 | < 0.001 | helped | mixed effect: the script's two changes; boots left out: 0 |
| min vs stock | Average FPS | 18 | 723.8 | 719.6 | -4 | -0.55 | [-5.15, -2.8] | +/-7.24 | 16 / 0 / 2 | 0.001 | hurt | - |
| min vs stock | 1% low (ms) | 18 | 3.95 | 3.96 | 0.02 | 0.49 | [0.01, 0.03] | +/-0.13 | 2 / 0 / 16 | 0.003 | hurt | - |
| epp vs stock | Average FPS | 18 | 723.8 | 723.4 | -0.2 | -0.03 | [-1.7, 0.85] | +/-7.24 | 10 / 0 / 8 | 1 | no difference | - |
| epp vs stock | 1% low (ms) | 18 | 3.95 | 3.95 | 0 | 0.09 | [0, 0.01] | +/-0.13 | 8 / 0 / 10 | 1 | no difference | - |
| min-epp vs stock | Average FPS | 18 | 723.8 | 719.5 | -3.75 | -0.52 | [-5, -2.45] | +/-7.24 | 16 / 0 / 2 | 0.001 | hurt | mixed effect: the script's two changes |
| min-epp vs stock | 1% low (ms) | 18 | 3.95 | 3.96 | 0.02 | 0.48 | [0.01, 0.03] | +/-0.13 | 3 / 0 / 15 | 0.021 | hurt | mixed effect: the script's two changes |
| gm-off-stock vs stock | Average FPS | 18 | 723.8 | 722.45 | -0.9 | -0.12 | [-1.95, 0] | +/-7.24 | 11 / 0 / 7 | 1 | no difference | - |
| gm-off-stock vs stock | 1% low (ms) | 18 | 3.95 | 3.95 | 0 | 0.1 | [0, 0.01] | +/-0.13 | 6 / 1 / 11 | 1 | no difference | - |
| gm-off-epp vs gm-off-stock | Average FPS | 18 | 722.45 | 723.15 | 0.2 | 0.03 | [-0.75, 1.45] | +/-7.22 | 8 / 0 / 10 | 1 | no difference | - |
| gm-off-epp vs gm-off-stock | 1% low (ms) | 18 | 3.95 | 3.94 | -0.01 | -0.22 | [-0.01, 0] | +/-0.13 | 12 / 0 / 6 | 1 | no difference | - |
| (epp - stock) - (gm-off-epp - gm-off-stock) | Average FPS | 18 | 723.8 | 723.4 | -1 | -0.14 | [-2.15, 0.5] | +/-7.24 | 11 / 1 / 6 | 1 | no difference | - |
| (epp - stock) - (gm-off-epp - gm-off-stock) | 1% low (ms) | 18 | 3.95 | 3.95 | 0.01 | 0.25 | [0, 0.02] | +/-0.13 | 5 / 0 / 13 | 0.759 | no difference | - |
| cap-min vs cap-stock | 0.1% low (ms) | 18 | 10.21 | 10.26 | 0.03 | 0.27 | [-0.01, 0.07] | +/-0.34 | 7 / 0 / 11 | 1 | no difference | - |
| cap-min vs cap-stock | 1% low (ms) | 18 | 9.74 | 9.73 | -0.02 | -0.26 | [-0.04, -0.01] | +/-0.32 | 14 / 0 / 4 | 0.058 | no difference | - |
| cap-min-epp vs cap-min | 0.1% low (ms) | 18 | 10.26 | 10.24 | -0.03 | -0.34 | [-0.07, 0.03] | +/-0.34 | 9 / 1 / 8 | 1 | no difference | - |
| cap-min-epp vs cap-min | 1% low (ms) | 18 | 9.73 | 9.73 | 0 | 0.01 | [-0.01, 0.01] | +/-0.32 | 10 / 0 / 8 | 1 | no difference | - |
| cap-min-epp vs cap-stock | 0.1% low (ms) | 18 | 10.21 | 10.24 | 0.01 | 0.13 | [-0.03, 0.06] | +/-0.34 | 9 / 0 / 9 | 1 | no difference | mixed effect: the script's two changes |
| cap-min-epp vs cap-stock | 1% low (ms) | 18 | 9.74 | 9.73 | -0.02 | -0.22 | [-0.03, -0.01] | +/-0.32 | 13 / 1 / 4 | 0.056 | no difference | mixed effect: the script's two changes |

Burst, median [min-max] over the runs of each state:

| State | Runs | Wake, median of the run (ms) | Wake, p90 of the run (ms) | Wake, slowest of the run (ms) | Parked before the burst | Core-ms in the early window | Core-ms in the burst |
| --- | --- | --- | --- | --- | --- | --- | --- |
| stock | 17 | 30.33 [17.54-31.24] | 32.26 [31.6-32.38] | 32.7 [32.38-33.38] | 31 [31-31] | 17.02 [16.3-18] | 4786.21 [4771.15-4800.21] |
| min | 18 | 0.3 [0.28-0.33] | 0.84 [0.52-5.23] | 8.04 [4.66-31.71] | 0 [0-0] | 22.16 [22.1-22.28] | 4847.63 [4844.97-4852.23] |
| epp | 18 | 29.24 [19.88-31.41] | 32.03 [31.47-32.24] | 32.56 [32.07-33.06] | 31 [31-31] | 86.12 [80.04-91.82] | 4878.08 [4855.61-4912.53] |
| min-epp | 18 | 0.25 [0.22-0.28] | 0.67 [0.39-2.08] | 3.25 [1.75-22.31] | 0 [0-0] | 102.22 [101.16-105.18] | 4954.76 [4951.61-4960.15] |

Uncapped game:

| State | Runs | Avg FPS | p50 (ms) | 1% low (ms) | 0.1% low (ms) | GPU busy p50 (ms) | CPU busy p50 (ms) | GPU busy (% of the p50 frame) | Parked during the run | Game Mode profile in the window |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| stock | 18 | 723.8 [720.1-726.4] | 1.2 [1.19-1.21] | 3.95 [3.92-3.97] | 4.28 [4.23-4.32] | 1.14 [1.13-1.15] | 1.06 [1.02-1.08] | 95.11 [94.61-95.64] | 8 [8-8] | 18 of 18 |
| min | 18 | 719.6 [715.9-723.5] | 1.2 [1.19-1.2] | 3.96 [3.94-3.99] | 4.28 [4.26-4.31] | 1.15 [1.15-1.16] | 1.05 [1.02-1.06] | 95.88 [95.67-96.41] | 0 [0-0] | 18 of 18 |
| epp | 18 | 723.4 [710.4-725.6] | 1.2 [1.19-1.22] | 3.95 [3.92-3.97] | 4.26 [4.23-4.33] | 1.14 [1.13-1.16] | 1.06 [1.04-1.07] | 95.1 [94.61-95.55] | 8 [8-8] | 18 of 18 |
| min-epp | 18 | 719.5 [716.1-724.7] | 1.2 [1.19-1.2] | 3.96 [3.93-4.02] | 4.28 [4.25-4.35] | 1.15 [1.14-1.16] | 1.04 [1.03-1.06] | 95.84 [95.68-96.25] | 0 [0-0] | 18 of 18 |
| gm-off-stock | 18 | 722.45 [719.9-723.9] | 1.2 [1.19-1.2] | 3.95 [3.91-4] | 4.27 [4.22-4.31] | 1.14 [1.13-1.15] | 1.06 [1.04-1.07] | 95.23 [94.77-95.56] | 8 [8-8] | 0 of 18 |
| gm-off-epp | 18 | 723.15 [708.3-728.2] | 1.2 [1.19-1.22] | 3.94 [3.91-3.98] | 4.26 [4.22-4.32] | 1.14 [1.13-1.16] | 1.06 [1.04-1.08] | 95.16 [94.67-95.74] | 8 [8-8] | 0 of 18 |

Capped game, `fps_max` 144:

| State | Runs | fps_max | Avg FPS | p50 (ms) | 0.1% low (ms) | 1% low (ms) | 0.1% low over the cap period (ms) | 1% low over the cap period (ms) | Slow frames | Parked during the run |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| cap-stock | 18 | 144 | 144 [144-144] | 6.97 [6.87-6.98] | 10.21 [10.12-10.44] | 9.74 [9.72-9.82] | 3.27 [3.17-3.49] | 2.8 [2.78-2.88] | 8.5 [4-16] | 16 [16-18] |
| cap-min | 18 | 144 | 144 [144-144] | 6.92 [6.87-6.98] | 10.26 [10.12-10.36] | 9.73 [9.69-9.79] | 3.31 [3.18-3.41] | 2.78 [2.75-2.85] | 9 [5-12] | 0 [0-0] |
| cap-min-epp | 18 | 144 | 144 [143.7-144] | 6.9 [6.87-6.98] | 10.24 [10.11-10.35] | 9.73 [9.7-9.77] | 3.3 [3.17-3.41] | 2.79 [2.76-2.82] | 9 [5-13] | 0 [0-0] |

### Ceiling block, 6 boots

**One test of this block rests on a repeat boot.** The block was planned with 6 boots. In boot 0 a rule fixed in
advance left out the `maxcores25` burst, because the power profile changed 4 times inside its window. With 5 pairs
left, the exact test cannot reach p < 0.05 whatever the effect, and the row would have read `cannot tell`. Before
any table was generated, one extra boot repeated the six states of boot 0 in the same order
([`parking-retest-2-ceiling-topup/`](parking-retest-2-ceiling-topup/)). It passed every check, had no failed attempt
and no step left out. Only its `maxcores25` and `maxcores25-min` burst pair entered that one test, as boot 6. p =
0.031 is the smallest value 6 boots can give: all 6 pairs on one side. The tables below still use the 6 original
boots, so the `maxcores25` burst median there (5 runs) differs a little from the reference median of the test (6
runs).

| Comparison | Metric | Boots | Reference median | State median | Shift | Shift (% of reference) | Interval | Margin | Lower / level / higher | p (Holm) | Verdict | Note |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| maxcores25-min (forced: the ceiling) vs maxcores25 (forced: the ceiling) | Burst wake, median of the run (ms) | 6 | 160.06 | 0.29 | -159.72 | -99.79 | [-160.27, -152.29] | +/-16.01 | 6 / 0 / 0 | 0.031 | helped | boots left out: 0 |

Described only, no test and no verdict:

| Comparison | Metric | Boots | Reference median | State median | Shift | Shift (% of reference) | Interval | Lower / level / higher | Note |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| maxcores25-min (forced: the ceiling) vs maxcores25 (forced: the ceiling) | Average FPS | 6 | 710.55 | 718.85 | 8.1 | 1.14 | [7.3, 9.35] | 0 / 0 / 6 | - |
| maxcores25-min (forced: the ceiling) vs maxcores25 (forced: the ceiling) | 1% low (ms) | 6 | 3.92 | 3.96 | 0.04 | 0.92 | [0.03, 0.06] | 0 / 0 / 6 | - |
| maxcores25-epp (forced: the ceiling) vs maxcores25 (forced: the ceiling) | Burst wake, median of the run (ms) | 5 | 159.82 | 159.92 | 0.26 | 0.16 | [-1.27, 13.9] | 2 / 0 / 3 | boots left out: 0 |
| maxcores25-epp (forced: the ceiling) vs maxcores25 (forced: the ceiling) | Average FPS | 6 | 710.55 | 710.15 | -1.25 | -0.18 | [-2.35, 1.3] | 5 / 0 / 1 | - |
| maxcores25-epp (forced: the ceiling) vs maxcores25 (forced: the ceiling) | 1% low (ms) | 6 | 3.92 | 3.93 | 0.01 | 0.27 | [-0.01, 0.03] | 3 / 0 / 3 | - |

Burst:

| State | Runs | Wake, median of the run (ms) | Wake, p90 of the run (ms) | Wake, slowest of the run (ms) | Parked before the burst | Core-ms in the early window | Core-ms in the burst |
| --- | --- | --- | --- | --- | --- | --- | --- |
| maxcores25 (forced: the ceiling) | 5 | 159.82 [145.32-160.84] | 162.71 [162.21-163.29] | 166.76 [163.49-190.41] | 31 [31-31] | 7.16 [7.02-7.18] | 1501.86 [1488.46-1504.02] |
| maxcores25-min (forced: the ceiling) | 6 | 0.29 [0.28-0.3] | 0.84 [0.42-1.2] | 7.37 [0.71-9.64] | 0 [0-0] | 22.25 [22.12-22.32] | 4848.51 [4844.69-4855.55] |
| maxcores25-epp (forced: the ceiling) | 6 | 159.74 [151.38-160.38] | 162.63 [161.85-162.83] | 164.64 [163.9-180.5] | 31 [31-31] | 32 [30.92-32.52] | 1527.72 [1526.08-1539.32] |

Uncapped game:

| State | Runs | Avg FPS | p50 (ms) | 1% low (ms) | 0.1% low (ms) | GPU busy p50 (ms) | CPU busy p50 (ms) | GPU busy (% of the p50 frame) | Parked during the run | Game Mode profile in the window |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| maxcores25 (forced: the ceiling) | 6 | 710.55 [709.5-713] | 1.21 [1.2-1.21] | 3.92 [3.89-3.94] | 4.3 [4.26-4.34] | 1.15 [1.15-1.16] | 1.08 [1.06-1.09] | 95.42 [95.29-95.52] | 24 [24-24] | 6 of 6 |
| maxcores25-min (forced: the ceiling) | 6 | 718.85 [717.2-723.5] | 1.2 [1.19-1.21] | 3.96 [3.96-3.97] | 4.29 [4.28-4.31] | 1.15 [1.14-1.16] | 1.05 [1.03-1.06] | 95.76 [95.67-96.26] | 0 [0-0] | 6 of 6 |
| maxcores25-epp (forced: the ceiling) | 6 | 710.15 [707.6-713.2] | 1.21 [1.21-1.21] | 3.93 [3.91-3.96] | 4.3 [4.27-4.35] | 1.15 [1.15-1.16] | 1.07 [1.05-1.09] | 95.53 [95.36-95.71] | 24 [24-24] | 6 of 6 |

### What the tables show

- **Parking is real at stock.** Before a burst 31 of 32 logical CPUs were parked at stock and with EPP 0 alone, and
  none with `CPMINCORES` 100. During uncapped CS2, 8 were parked at stock (16 under the cap), 0 with `CPMINCORES`
  100.
- **The burst wake follows `CPMINCORES`, not EPP.** EPP 0 alone left the wake near 30 ms; it raised the work done
  in the first 5 ms of a burst, but the last thread still started late.
- **The game cost of `CPMINCORES` 100 is small.** About 4 fps of 724 and about 0.02 ms on a 3.95 ms 1% low.
  Under the 144 fps cap every row reads `no difference`: each interval lies inside its margin.
- **Game Mode off read `no difference`** against Game Mode on in uncapped CS2, and so did EPP 0 with Game Mode off.
- **Forced parking shows what parking can cost.** With 25% of cores allowed, the burst wake was about 160 ms, and
  `CPMINCORES` 100 brought it back to about 0.3 ms. In the game, `maxcores25-min` ran about 8 fps faster than
  `maxcores25`, with a 1% low about 0.04 ms longer; those rows are described, not tested.

## What went wrong

- **The first start of the main series stopped in boot 0** on 2026-11-25. The runner had switched the Office
  Click-to-Run service off; a scheduled Office task switched it back on, and the preflight refused two attempts in
  a row. Nothing from that start was accepted, no table was built from it, and none of its files are in these
  folders. The Office tasks joined the runner's disabled set and the same plan restarted from boot 0. The first
  amendment records it.
- **Boot 4 of the main series failed once**: CS2 could not be brought to the foreground in its fourth step. The
  runner measured the whole boot again in the same order. The failed attempt is kept under
  [`parking-retest-2/failed/`](parking-retest-2/failed/) and is never read for an outcome. Source of the reason:
  the private runner log; the public journal records only the failure.
- **The stock burst of main boot 0 is left out** by the rule for a power profile change inside the burst window
  (0 -> 3 -> 0 twice), so the three burst rows pair 17 boots and the game rows 18.
- **Xbox Game Bar crashed in boot 10 of the main series**, about 75 s before the capture window of its first step
  (`cap-min-epp` game). The crash was outside the window, so by the rules the step stays. Leaving that step out
  changes no verdict (a check that was not fixed in advance). Source: the testbed's Windows event log, which is
  not published.
- **Power profile changes before the window.** In the main series 91 of the 126 Game Mode on game steps logged
  profile 0 -> 12 -> 3 -> 12 before the capture window and the other 35 logged 0 -> 12 only; in the ceiling series
  all 18 logged 0 -> 12 -> 3 -> 12. 11 of the 36 Game Mode off game steps logged 0 -> 3 -> 0 before the window.
  Profile 3 is `LowLatency` in [`testbed-checks/ppm-profiles.txt`](testbed-checks/ppm-profiles.txt). The
  `.tables.md` files list every change with its time. No change fell inside a game window: the table script
  refuses a series otherwise.

## Files

Names are `bootNN-stateNN-<step>`: the boot index and the position inside that boot.

- `bootNN-stateNN-<step>.json`: the runner's record of the step: the state applied, when it ran, the bench's exit
  code and log, the testbed fields the tables need (CPU name, board and BIOS version, microcode, Memory Integrity,
  boot clock flags, explicit power settings, the count of enabled network adapters, the GPU driver and the drivers
  of the two HD Audio controllers) and the list of bench files.
- `bootNN-stateNN-<step>-bench.log`: the console output of the bench.
- `parking-bench-bootNN-stateNN-burst.json` (+ `-work.csv`, `-wake.csv`): burst summary, work per 1 ms window,
  wake time of every thread.
- `parking-bench-bootNN-stateNN-game.json` (+ `-parked.csv`): frame statistics, CS2 build, PresentMon lost-frame
  count, Game Mode value, power profile changes, parked CPUs sampled during the run.
- `journal.jsonl`: the runner's log of the series: the counts of services, tasks and network adapters switched
  off, then each boot's start and end time, outcome and step results. `plan.json`: the full plan.
- `failed/`: every file of a failed attempt, under the folder the runner moved it to.
- The top-up stays a separate raw folder. The table script reads it only through `-TopUpSeriesPath` of the
  ceiling series; it is not a report of its own.
- The per-frame PresentMon logs named in each result (`-presentmon.csv`) are too large for the repository. They
  are in the release
  [`bench-data-parking-retest-2`](https://github.com/vadyaravadim/cpu-parking-disabler/releases/tag/bench-data-parking-retest-2),
  one zip per folder, with the same relative paths, `failed/` included:

  | File | Size (bytes) | SHA256 |
  |---|---|---|
  | `parking-retest-2-frames.zip` | 445018805 | `097e22e7685e627b1a4da4dda6994a75ea87c6deccf68f6ee05572fd0f994e7b` |
  | `parking-retest-2-ceiling-frames.zip` | 66009918 | `66523edba6a601b4ec83b6c46d6a9d5c42bd5dc37ecf162ce7d180544f2a690b` |
  | `parking-retest-2-ceiling-topup-frames.zip` | 11015696 | `9bb4f0065712f240b16731dccc5cd232441e0cbfb36aa6fd9013fcbfa91d5080` |

  The tables need only the frame statistics in the JSON.
- Runner records and `journal.jsonl` keep only the fields named here, with no list of the PC's programs,
  processes, services or other devices. User names, the machine name and account IDs appear in no file.

To rebuild the tables, run from the `bench` folder in PowerShell 7:

```powershell
.\tools\Get-ParkingSeriesTable.ps1 -SeriesPath .\results\parking-retest-2 -MarkdownPath tables.md -SummaryPath summary.json
.\tools\Get-ParkingSeriesTable.ps1 -SeriesPath .\results\parking-retest-2-ceiling -TopUpSeriesPath .\results\parking-retest-2-ceiling-topup -MarkdownPath ceiling.md -SummaryPath ceiling.json
```

## Caveats

- **Verdict words are about certainty, not size.** `hurt` on 4 fps of 724 is still 4 fps.
- **One PC, one game, one map, one build.** An i9-14900F is a hybrid CPU with P-cores and E-cores; the results do
  not transfer to other CPUs. Treat them as one careful data point, and run the bench on your own PC.
- **The CS2 load is not purely CPU-bound.** PresentMon's GPU busy time fills about 95% of the median frame, so the
  GPU had little slack.
- **The capped load is one cap, 144 fps.** Another cap or another game can behave differently.
- **Frame time is not input lag.** These series make no claim about input latency; that needs an end-to-end
  instrument.

## Testbed checks

[`testbed-checks/`](testbed-checks/) holds checks we ran on the same PC on 2026-11-07: what Windows' default Balanced
and High performance plans do on this CPU, and a run of the published script with its undo: v1.3.2 on 2026-11-07,
repeated with v1.5.0 on 2026-12-30. The plan checks ran with
no user value for `CPMINCORES`, `CPMINCORES1`, `PERFEPP` or `PERFEPP1` in either plan, and the script run started from
Balanced in the same state. The PC ran everyday desktop apps during the checks, so they are not bench conditions: read the
parked counts as a snapshot of normal idle, not as bench data. On this CPU High performance does not turn parking off.
Windows gives it the same 4% minimum as Balanced, and at idle it parked 31 of 32 logical CPUs in our check. The 4%
comes from a settings package Microsoft ships in Windows, not from a setting of ours: see
`high-performance-parking-source.txt`. We have not repeated the check on a clean install.

- `qh-balanced.txt`, `qh-high-performance.txt`: `powercfg /qh` of every processor power setting of each plan.
- `qa-balanced.txt`, `qa-high-performance.txt`: `powercfg /qa` of the same plans, which also shows where each value
  comes from. Both plans read `CPMINCORES` 4 from `Provisioning` and `CPMINCORES1` 0 from `OS Default`. Balanced reads
  `PERFEPP` and `PERFEPP1` 33 on AC and 50 on DC; High performance reads 5 on AC and 0 on DC. `/qa` skips hidden
  settings, so it does not list every setting.
- `qh-overlay-max.txt`, `qh-overlay-min.txt` (`powercfg /qh`) and `qa-overlay-max.txt`, `qa-overlay-min.txt`
  (`powercfg /qa`): the two power mode overlays of Windows 11 (`OVERLAY_SCHEME_MAX`, `OVERLAY_SCHEME_MIN`). Each sets
  `PERFEPP`, `PERFEPP1` and the hidden `SOFTPARKLATENCY`, never a parking minimum: the Max Performance overlay sets
  both EPP values to 33 on AC, the Better Battery-life overlay to 50, and both keep `SOFTPARKLATENCY` at 10
  microseconds, Balanced's value. `/qa` does not show the hidden setting. No overlay was active during the checks.
- `parked-samples.json`: five rounds, each switching to Balanced and then to High performance. For each plan the
  check waited 60 s, then read `ParkingStatus` of every logical CPU from
  `Win32_PerfFormattedData_Counters_ProcessorInformation` once a second for 30 s. The median sample was 31 of 32
  parked on High performance in every round and 29 to 30 of 32 on Balanced. Single samples dropped lower when an app
  woke up.
- `status-balanced-<n>.txt`, `status-high-performance-<n>.txt`: the output of `cpu-parking-disabler.ps1 -Status` after
  the samples of each plan in each round, from a development build of the script.
- `ppm-profiles.txt`, `ppm-profiles.wprp`: the processor power profiles Windows listed on this PC on 2026-11-24
  (build 26300.9818), 14 of them, with the id, name and GUID of each, and the Windows Performance Recorder profile
  and commands that read them. A bench result records a profile as its id only; on this PC id 0 is `Default` and
  id 12 is `GameMode`.
- `high-performance-parking-source.txt`: where that 4% comes from, read on 2026-12-25, on a later build than the plan
  checks. The Microsoft package matches this desktop CPU by vendor, family and model and sets `CPMinCores` to 4 in both plans. The
  registry holds the plan's own default, 100, next to the provisioned 4 (`ProvAcSettingIndex`).
- `sample-run.txt`: the run quoted in the main README. The published v1.5.0 one-liner, started from an admin terminal
  on Balanced after 120 s of idle, on 2026-12-30. It shows the Best performance power mode too. The user folder is
  shown as `you`.
- `sample-undo.txt`: `-Undo` of that run, from the saved copy of the script. It puts the plan and the mode back to
  Windows' default.
- `undo-check.txt`: Balanced right after that undo. No user value is left for the four settings (`reg query`),
  `CPMINCORES` reads 4 from `Provisioning` and the other three come from `OS Default` (`powercfg /qa`), and the
  effective values are back to 4, 0, 33 and 33 on AC (`powercfg /qh`). The middle part is the Best performance power
  mode: no `Override` value is left there either, only the `ProvAcSettingIndex` Windows ships. The last part is
  `-Status` after 30 s of idle.
- `power-mode-check.txt`: the Best performance power mode on top of Balanced, checked on 2026-12-30 on build
  26300.10253. On this CPU Windows sets no parking minimum in that mode, so we set one of 50%, which its settings
  package ships for desktop Arrow Lake (excerpt in the file, with the 10% it ships there for Best power efficiency).
  With the plan at 100% and the mode on, 16 of 32 logical CPUs stayed parked, and v1.4.0 reported every value at
  target. A development build that writes the mode too brought that to 0 of 32, and its undo brought back 16 of 32.
  The two versions ran from separate folders, both shown as `C:\Users\you`.
