## Testbed

| Item | Value |
| --- | --- |
| Windows | 26H2 build 26300.9818 |
| CPU | Intel(R) Core(TM) i9-14900F |
| Board and BIOS | Micro-Star International Co., Ltd. MAG B760M MORTAR II (MS-7E13), BIOS 1.C0 |
| GPU driver | AMD Radeon RX 7800 XT 32.0.32029.2010 |
| Audio drivers | Realtek High Definition Audio 6.0.10007.1; AMD High Definition Audio Device 10.0.1.41 |
| Power scheme | 381b4222-f694-41f0-9685-ff5bb260df2e |
| Logical CPUs | 32 |
| Burst | 32 threads, 50 bursts of 200 ms after 2 s idle |
| Present mode | Hardware: Independent Flip |
| Refresh rate | 180 Hz |
| Load | cs2 1.42.0.0 |
| PresentMon | 2.6.0 |
| Game Mode power profile | 12 |
| Settle before the first step | 300 s |
| Game capture | 100 s |
| Enabled physical network adapters | 0 |
| Boots | 6 |
| Steps per boot | 6 |
| Disabled services | 23 |
| Disabled tasks | 27 |
| Disabled startup | 0 |
| Disabled network | 2 |

## Checks that passed before these tables were written

| Check | Source | Repeatable from the bench JSON | Status |
| --- | --- | --- | --- |
| one accepted result per planned step | private runner journal.jsonl and plan.json | no, needs the private runner | passed |
| wrapper series, boot, step and state equal plan.json | private runner wrapper and plan.json | no, needs the private runner | passed |
| every wrapper names the bench JSON of its own step, whose phase and test are that step | private runner wrapper bench.resultFile, bench JSON phase and test | no, needs the private runner | passed |
| every planned state is a pre-registered unit of this script | private runner plan.json | no, needs the private runner | passed |
| pre-registered boot count, every step of every unit once in every boot | private runner plan.json | no, needs the private runner | passed |
| every capture inside its boot | private runner wrapper capturedAt, journal.jsonl startedAt and endedAt | no, needs the private runner | passed |
| power scheme and the five planned values, AC and DC, equal the state | bench JSON metadata.power | yes | passed |
| Game Mode registry value and power profile equal the state | bench JSON autoGameModeEnabled, ppm | yes | passed |
| fps cap equals the state | bench JSON cap.fpsMax | yes | passed |
| no rejected run, no PresentMon overflow, every run at high QoS | bench JSON rejected, presentMon.overflowedPresents, highQos | yes | passed |
| OS build, UBR, QPC frequency and bench script identical | bench JSON metadata.os, metadata.qpcFrequency, metadata.benchScript | yes | passed |
| PresentMon, load build, video config, refresh rate and present mode identical | bench JSON metadata.presentMonVersion, presentMon.sha256, load, frames.refreshHz, frames.presentModes | yes | passed |
| burst parameters and logical CPU count identical | bench JSON threads, bursts, idleSeconds, burstMs, windowMs, chunkIterations, itersPerMs, burst.earlyWindowMs, logicalCpus | yes | passed |
| power settings other than the five planned identical | bench JSON metadata.power, private runner wrapper environment.powerExplicit | no, needs the private runner | passed |
| GPU and audio driver versions identical | private runner wrapper environment.drivers | no, needs the private runner | passed |
| HVCI, BIOS version, microcode and clock flags identical, no enabled physical network adapter | private runner wrapper environment | no, needs the private runner | passed |
| every field a table reads is present and numeric in every step not left out, every wake file has its columns and a burst row | bench JSON, wake.csv | yes | passed |

Power profile changes before the capture window, other than the single change into the Game Mode profile of a Game Mode game (listed only):

| Boot | State | Step | Changes (from -> to at seconds from the window start) |
| --- | --- | --- | --- |
| 0 | maxcores25 (forced: the ceiling) | burst | 0 -> 3 at 25.13 s, 3 -> 0 at 25.13 s, 0 -> 3 at 25.6 s, 3 -> 0 at 25.6 s |
| 0 | maxcores25 (forced: the ceiling) | game | 0 -> 12 at -41.73 s, 12 -> 3 at -41.7 s, 3 -> 12 at -39.7 s |
| 0 | maxcores25-min (forced: the ceiling) | game | 0 -> 12 at -44.45 s, 12 -> 3 at -44.43 s, 3 -> 12 at -42.43 s |
| 0 | maxcores25-epp (forced: the ceiling) | game | 0 -> 12 at -44.56 s, 12 -> 3 at -44.55 s, 3 -> 12 at -42.54 s |
| 1 | maxcores25-min (forced: the ceiling) | game | 0 -> 12 at -39.48 s, 12 -> 3 at -39.42 s, 3 -> 12 at -37.42 s |
| 1 | maxcores25-epp (forced: the ceiling) | game | 0 -> 12 at -44.64 s, 12 -> 3 at -44.62 s, 3 -> 12 at -42.62 s |
| 1 | maxcores25 (forced: the ceiling) | game | 0 -> 12 at -44.6 s, 12 -> 3 at -44.59 s, 3 -> 12 at -42.58 s |
| 2 | maxcores25-epp (forced: the ceiling) | game | 0 -> 12 at -42.06 s, 12 -> 3 at -42.03 s, 3 -> 12 at -40.02 s |
| 2 | maxcores25 (forced: the ceiling) | game | 0 -> 12 at -44.49 s, 12 -> 3 at -44.47 s, 3 -> 12 at -42.47 s |
| 2 | maxcores25-min (forced: the ceiling) | game | 0 -> 12 at -43.86 s, 12 -> 3 at -43.84 s, 3 -> 12 at -41.83 s |
| 3 | maxcores25-epp (forced: the ceiling) | game | 0 -> 12 at -41.88 s, 12 -> 3 at -41.84 s, 3 -> 12 at -39.84 s |
| 3 | maxcores25-min (forced: the ceiling) | game | 0 -> 12 at -44.44 s, 12 -> 3 at -44.42 s, 3 -> 12 at -42.41 s |
| 3 | maxcores25 (forced: the ceiling) | game | 0 -> 12 at -44.59 s, 12 -> 3 at -44.57 s, 3 -> 12 at -42.57 s |
| 4 | maxcores25 (forced: the ceiling) | game | 0 -> 12 at -42.33 s, 12 -> 3 at -42.3 s, 3 -> 12 at -40.29 s |
| 4 | maxcores25-epp (forced: the ceiling) | game | 0 -> 12 at -44.65 s, 12 -> 3 at -44.64 s, 3 -> 12 at -42.63 s |
| 4 | maxcores25-min (forced: the ceiling) | game | 0 -> 12 at -43.66 s, 12 -> 3 at -43.64 s, 3 -> 12 at -41.63 s |
| 5 | maxcores25-min (forced: the ceiling) | game | 0 -> 12 at -38.88 s, 12 -> 3 at -38.84 s, 3 -> 12 at -36.84 s |
| 5 | maxcores25 (forced: the ceiling) | game | 0 -> 12 at -44.48 s, 12 -> 3 at -44.46 s, 3 -> 12 at -42.45 s |
| 5 | maxcores25-epp (forced: the ceiling) | game | 0 -> 12 at -44.56 s, 12 -> 3 at -44.54 s, 3 -> 12 at -42.54 s |

## Failed attempts

No failed attempt.

## Steps left out

| Boot | State | Step | Reason | Left out of |
| --- | --- | --- | --- | --- |
| 0 | maxcores25 (forced: the ceiling) | burst | the power profile changed 4 time(s) inside the burst window (ppm captureChanges) | every row and state table |

Ceiling top-up: raw boot 0 of parking-retest-2-ceiling-topup is analysis-only boot 6; only its maxcores25 and maxcores25-min burst steps join the pre-registered ceiling test.

## Pre-registered comparisons

These rules were fixed in this script before any outcome of the series was read.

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

| Series | Block | Boots | Units, every step once in every boot |
| --- | --- | --- | --- |
| parking-retest-2 | main | 18 | stock, min, epp, min-epp, cap-stock, cap-min, cap-min-epp, gm-off-stock, gm-off-epp |
| parking-retest-2-ceiling | ceiling | 6 | maxcores25, maxcores25-min, maxcores25-epp |

| Block | # | Comparison | Metric | Better | Margin (share of the reference median) | Row | Label |
| --- | --- | --- | --- | --- | --- | --- | --- |
| main | 1 | min vs stock | Burst wake, median of the run (ms) | lower | 10% | tested | - |
| main | 2 | epp vs stock | Burst wake, median of the run (ms) | lower | 10% | tested | - |
| main | 3 | min-epp vs stock | Burst wake, median of the run (ms) | lower | 10% | tested | mixed effect: the script's two changes |
| main | 4 | min vs stock | Average FPS | higher | 1% | tested | - |
| main | 5 | min vs stock | 1% low (ms) | lower | 3.3% | tested | - |
| main | 6 | epp vs stock | Average FPS | higher | 1% | tested | - |
| main | 7 | epp vs stock | 1% low (ms) | lower | 3.3% | tested | - |
| main | 8 | min-epp vs stock | Average FPS | higher | 1% | tested | mixed effect: the script's two changes |
| main | 9 | min-epp vs stock | 1% low (ms) | lower | 3.3% | tested | mixed effect: the script's two changes |
| main | 10 | gm-off-stock vs stock | Average FPS | higher | 1% | tested | - |
| main | 11 | gm-off-stock vs stock | 1% low (ms) | lower | 3.3% | tested | - |
| main | 12 | gm-off-epp vs gm-off-stock | Average FPS | higher | 1% | tested | - |
| main | 13 | gm-off-epp vs gm-off-stock | 1% low (ms) | lower | 3.3% | tested | - |
| main | 14 | (epp - stock) - (gm-off-epp - gm-off-stock) | Average FPS | higher | 1% | tested | - |
| main | 15 | (epp - stock) - (gm-off-epp - gm-off-stock) | 1% low (ms) | lower | 3.3% | tested | - |
| main | 16 | cap-min vs cap-stock | 0.1% low (ms) | lower | 3.3% | tested | - |
| main | 17 | cap-min vs cap-stock | 1% low (ms) | lower | 3.3% | tested | - |
| main | 18 | cap-min-epp vs cap-min | 0.1% low (ms) | lower | 3.3% | tested | - |
| main | 19 | cap-min-epp vs cap-min | 1% low (ms) | lower | 3.3% | tested | - |
| main | 20 | cap-min-epp vs cap-stock | 0.1% low (ms) | lower | 3.3% | tested | mixed effect: the script's two changes |
| main | 21 | cap-min-epp vs cap-stock | 1% low (ms) | lower | 3.3% | tested | mixed effect: the script's two changes |
| ceiling | 1 | maxcores25-min (forced: the ceiling) vs maxcores25 (forced: the ceiling) | Burst wake, median of the run (ms) | lower | 10% | tested | - |
| ceiling | - | maxcores25-min (forced: the ceiling) vs maxcores25 (forced: the ceiling) | Average FPS | higher | - | described | - |
| ceiling | - | maxcores25-min (forced: the ceiling) vs maxcores25 (forced: the ceiling) | 1% low (ms) | lower | - | described | - |
| ceiling | - | maxcores25-epp (forced: the ceiling) vs maxcores25 (forced: the ceiling) | Burst wake, median of the run (ms) | lower | - | described | - |
| ceiling | - | maxcores25-epp (forced: the ceiling) vs maxcores25 (forced: the ceiling) | Average FPS | higher | - | described | - |
| ceiling | - | maxcores25-epp (forced: the ceiling) vs maxcores25 (forced: the ceiling) | 1% low (ms) | lower | - | described | - |

- Pairs: each comparison takes d = state minus reference within each boot; the interaction row takes d = (epp - stock) - (gm-off-epp - gm-off-stock) within each boot.
- Test: the exact two-sided Wilcoxon signed-rank test. A boot with d = 0 leaves the test and counts as level; tied |d| take their mid-rank; p is the share of the 2^n sign patterns of the n boots left whose rank sum lies at least as far from its mean as the observed one.
- Family: Holm over the tested rows of one block at alpha 0.05; the main block and the ceiling block are separate families.
- Shift: the Hodges-Lehmann estimate, the median of the n(n+1)/2 Walsh averages of d over all boots of the row, with the interval [W(k), W(N+1-k)] at no less than 90% confidence, k from the signed-rank distribution without ties; no interval for 4 boots or fewer.
- Margin: the share above of the reference median over the boots of the row; the interaction row takes the stock median.
- Verdict, first match: (1) helped or hurt when the Holm-adjusted p is under 0.05, by the direction and the better side of the metric; (2) cannot show when the comparison changes CPMINCORES and the median parked count of the reference state over the boots of the row is 0 (parked before the burst, or during the game); (3) cannot tell when at least one boot differs and every boot that differs lies on one side; (4) no difference when the whole interval lies strictly inside the margin; (5) cannot tell.
- A comparison that moves both changes of the script (CPMINCORES and PERFEPP) carries the label "mixed effect: the script's two changes" with its verdict; the single-change rows are separate.
- The ceiling block pairs its states with maxcores25 inside each boot; no test and no number is taken across the two blocks. Its states are forced and carry "(forced: the ceiling)".
- Described rows get the shift and the interval only: no p and no verdict.
- The series is refused, and needs an amendment dated before any outcome is read, on: a planned step without exactly one accepted result in journal.jsonl; a wrapper whose series, boot, stateIndex or state differs from plan.json and the journal; a wrapper bench.resultFile other than parking-bench-<phase>-<step>.json; a bench JSON whose phase or test is not its own step's; a plan state that is not one of the units above; a pre-registered series with another boot count or without every step of its units in every boot; a wrapper capturedAt outside its boot in the journal; a bench metadata.power.schemeGuid, or one of the five values above in metadata.power.processorSettings, AC or DC, other than the state's; a bench highQos other than true; a wrapper environment.enabledNetworkAdapters other than 0; a game whose autoGameModeEnabled differs from its Game Mode or whose ppm record fails the Game Mode check; a game cap or cap.fpsMax other than the state's; a game with a non-empty rejected or a non-zero presentMon.overflowedPresents; a missing or non-numeric field that a table reads, or a wake file without its burst and wakeMs columns or without a burst row; any difference between steps in metadata.os.build, metadata.os.ubr, metadata.qpcFrequency, metadata.benchScript.sha256, metadata.power.overlayAc, metadata.power.overlayDc, environment.hvciEnabled, environment.bios.version, environment.microcodeRaw, environment.clockFlags, environment.drivers.gpu, environment.drivers.audio, parkedBeforeBurst.logicalCpus or parkedDuringRun.logicalCpus; between bursts in threads, bursts, idleSeconds, burstMs, windowMs, chunkIterations, itersPerMs, burst.earlyWindowMs; between games in metadata.presentMonVersion, presentMon.sha256, load.name, load.build, load.videoConfig, frames.refreshHz, frames.presentModes; or in metadata.power.processorSettings and environment.powerExplicit once the five planned values are left out.
- A step leaves every row and state table that uses it, and its boot stays in the others, when it is a burst whose ppm.buffersLost is not 0, whose ppm.captureChanges is not 0 or whose ppm.captureProfile is the Game Mode profile, or any step whose powerStateChanged is true. In a tested row that changes CPMINCORES, a boot whose reference step has no parkedBeforeBurst.parked.median or parkedDuringRun.parked.median is left out of that row only and listed with the reason "no parked-core reading"; no other row reads the parked count.
- A tested row with no boot that holds every step it pairs stays in its family with p = 1 and reads cannot tell; a described row with no boot prints dashes.
- Listed only: failed attempts and power profile changes before the capture window. A failed attempt's rejection text is printed as recorded; failed attempts are never read for outcomes.

## Pre-registered tests

Holm-corrected within each block at alpha 0.05: ceiling 1 tests. Shift and interval are state minus reference, in the unit of the metric; lower, level and higher count the boots by the sign of d.

| Comparison | Metric | Boots | Reference median | State median | Shift | Shift (% of reference) | Interval | Margin | Lower / level / higher | p (Holm) | Verdict | Note |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| maxcores25-min (forced: the ceiling) vs maxcores25 (forced: the ceiling) | Burst wake, median of the run (ms) | 6 | 160.06 | 0.29 | -159.72 | -99.79 | [-160.27, -152.29] | +/-16.01 | 6 / 0 / 0 | 0.031 | helped | boots left out: 0 |

## Described comparisons

No test and no verdict: the shift and its interval only.

| Comparison | Metric | Boots | Reference median | State median | Shift | Shift (% of reference) | Interval | Lower / level / higher | Note |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| maxcores25-min (forced: the ceiling) vs maxcores25 (forced: the ceiling) | Average FPS | 6 | 710.55 | 718.85 | 8.1 | 1.14 | [7.3, 9.35] | 0 / 0 / 6 | - |
| maxcores25-min (forced: the ceiling) vs maxcores25 (forced: the ceiling) | 1% low (ms) | 6 | 3.92 | 3.96 | 0.04 | 0.92 | [0.03, 0.06] | 0 / 0 / 6 | - |
| maxcores25-epp (forced: the ceiling) vs maxcores25 (forced: the ceiling) | Burst wake, median of the run (ms) | 5 | 159.82 | 159.92 | 0.26 | 0.16 | [-1.27, 13.9] | 2 / 0 / 3 | boots left out: 0 |
| maxcores25-epp (forced: the ceiling) vs maxcores25 (forced: the ceiling) | Average FPS | 6 | 710.55 | 710.15 | -1.25 | -0.18 | [-2.35, 1.3] | 5 / 0 / 1 | - |
| maxcores25-epp (forced: the ceiling) vs maxcores25 (forced: the ceiling) | 1% low (ms) | 6 | 3.92 | 3.93 | 0.01 | 0.27 | [-0.01, 0.03] | 3 / 0 / 3 | - |

## Burst

Median [min-max] over the runs of each state. The wake of a burst is its slowest thread; each run gives the median, the p90 and the slowest of its bursts.

| State | Runs | Wake, median of the run (ms) | Wake, p90 of the run (ms) | Wake, slowest of the run (ms) | Parked before the burst | Core-ms in the early window | Core-ms in the burst |
| --- | --- | --- | --- | --- | --- | --- | --- |
| maxcores25 (forced: the ceiling) | 5 | 159.82 [145.32-160.84] | 162.71 [162.21-163.29] | 166.76 [163.49-190.41] | 31 [31-31] | 7.16 [7.02-7.18] | 1501.86 [1488.46-1504.02] |
| maxcores25-min (forced: the ceiling) | 6 | 0.29 [0.28-0.3] | 0.84 [0.42-1.2] | 7.37 [0.71-9.64] | 0 [0-0] | 22.25 [22.12-22.32] | 4848.51 [4844.69-4855.55] |
| maxcores25-epp (forced: the ceiling) | 6 | 159.74 [151.38-160.38] | 162.63 [161.85-162.83] | 164.64 [163.9-180.5] | 31 [31-31] | 32 [30.92-32.52] | 1527.72 [1526.08-1539.32] |

## Uncapped game

Median [min-max] over the runs of each state. 1% low and 0.1% low are the 99th and 99.9th percentile frame time.

| State | Runs | Avg FPS | p50 (ms) | 1% low (ms) | 0.1% low (ms) | GPU busy p50 (ms) | CPU busy p50 (ms) | GPU busy (% of the p50 frame) | Parked during the run | Game Mode profile in the window |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| maxcores25 (forced: the ceiling) | 6 | 710.55 [709.5-713] | 1.21 [1.2-1.21] | 3.92 [3.89-3.94] | 4.3 [4.26-4.34] | 1.15 [1.15-1.16] | 1.08 [1.06-1.09] | 95.42 [95.29-95.52] | 24 [24-24] | 6 of 6 |
| maxcores25-min (forced: the ceiling) | 6 | 718.85 [717.2-723.5] | 1.2 [1.19-1.21] | 3.96 [3.96-3.97] | 4.29 [4.28-4.31] | 1.15 [1.14-1.16] | 1.05 [1.03-1.06] | 95.76 [95.67-96.26] | 0 [0-0] | 6 of 6 |
| maxcores25-epp (forced: the ceiling) | 6 | 710.15 [707.6-713.2] | 1.21 [1.21-1.21] | 3.93 [3.91-3.96] | 4.3 [4.27-4.35] | 1.15 [1.15-1.16] | 1.07 [1.05-1.09] | 95.53 [95.36-95.71] | 24 [24-24] | 6 of 6 |

## Capped game

Median [min-max] over the runs of each state. Average FPS and p50 are load checks; the cap period is 1000 / fps_max ms; a slow frame is longer than the cap period times the bench factor.

| State | Runs | fps_max | Avg FPS | p50 (ms) | 0.1% low (ms) | 1% low (ms) | 0.1% low over the cap period (ms) | 1% low over the cap period (ms) | Slow frames | Parked during the run |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |

## Table to file map

| Table | File | Fields | Needs the private runner |
| --- | --- | --- | --- |
| Pre-registered tests and Described comparisons | parking-bench-bootNN-stateNN-<step>.json | burst.lastWorkerWakeMs.median, frames.avgFps, frames.low1PctMs, frames.low01PctMs, parkedBeforeBurst.parked.median, parkedDuringRun.parked.median | no |
| Burst | parking-bench-bootNN-stateNN-burst.json, parking-bench-bootNN-stateNN-burst-wake.csv | burst.lastWorkerWakeMs, burst.earlyCoreMs, burst.totalCoreMs, parkedBeforeBurst.parked; wake.csv burst, wakeMs | no |
| Uncapped game | parking-bench-bootNN-stateNN-game.json | frames.*, parkedDuringRun.parked, ppm.captureProfile | no |
| Capped game | parking-bench-bootNN-stateNN-game.json | frames.avgFps, frames.p50Ms, frames.low01PctMs, frames.low1PctMs, cap.periodMs, cap.slowFrames, parkedDuringRun.parked | no |
| Steps left out | parking-bench-bootNN-stateNN-<step>.json | powerStateChanged, ppm.buffersLost, ppm.captureChanges, ppm.captureProfile | no |
| Power profile changes before the capture window | parking-bench-bootNN-stateNN-<step>.json | ppm.profileChanges | no |
| Failed attempts | journal.jsonl, failed\<folder>\...\parking-bench-bootNN-stateNN-<step>.json | boot events startedAt, endedAt, outcome, states, failedDir; rejected | yes |
| Testbed: OS, power, load, PresentMon, burst | parking-bench-bootNN-stateNN-<step>.json | metadata.*, frames.presentModes, frames.refreshHz, load, threads, bursts, burstMs, idleSeconds, parkedBeforeBurst.logicalCpus | no |
| Testbed: CPU, BIOS, drivers, network adapters | bootNN-stateNN-<step>.json | environment.* | yes |
| Testbed: counts of disabled services, tasks, startup items and network adapters | journal.jsonl | start event services, tasks, startup, network | yes |
| State labels, power values, Game Mode and cap | plan.json | boots[].states[] | yes |

## Boots and files

| State | Step | Boots | Bench JSON files |
| --- | --- | --- | --- |
| maxcores25 (forced: the ceiling) | burst | 1, 2, 3, 4, 5 | parking-bench-boot01-state04-burst.json, parking-bench-boot02-state02-burst.json, parking-bench-boot03-state04-burst.json, parking-bench-boot04-state00-burst.json, parking-bench-boot05-state02-burst.json |
| maxcores25 (forced: the ceiling) | game | 0, 1, 2, 3, 4, 5 | parking-bench-boot00-state01-game.json, parking-bench-boot01-state05-game.json, parking-bench-boot02-state03-game.json, parking-bench-boot03-state05-game.json, parking-bench-boot04-state01-game.json, parking-bench-boot05-state03-game.json |
| maxcores25-min (forced: the ceiling) | burst | 0, 1, 2, 3, 4, 5 | parking-bench-boot00-state02-burst.json, parking-bench-boot01-state00-burst.json, parking-bench-boot02-state04-burst.json, parking-bench-boot03-state02-burst.json, parking-bench-boot04-state04-burst.json, parking-bench-boot05-state00-burst.json |
| maxcores25-min (forced: the ceiling) | game | 0, 1, 2, 3, 4, 5 | parking-bench-boot00-state03-game.json, parking-bench-boot01-state01-game.json, parking-bench-boot02-state05-game.json, parking-bench-boot03-state03-game.json, parking-bench-boot04-state05-game.json, parking-bench-boot05-state01-game.json |
| maxcores25-epp (forced: the ceiling) | burst | 0, 1, 2, 3, 4, 5 | parking-bench-boot00-state04-burst.json, parking-bench-boot01-state02-burst.json, parking-bench-boot02-state00-burst.json, parking-bench-boot03-state00-burst.json, parking-bench-boot04-state02-burst.json, parking-bench-boot05-state04-burst.json |
| maxcores25-epp (forced: the ceiling) | game | 0, 1, 2, 3, 4, 5 | parking-bench-boot00-state05-game.json, parking-bench-boot01-state03-game.json, parking-bench-boot02-state01-game.json, parking-bench-boot03-state01-game.json, parking-bench-boot04-state03-game.json, parking-bench-boot05-state05-game.json |
