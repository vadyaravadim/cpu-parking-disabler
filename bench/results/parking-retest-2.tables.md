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
| Boots | 18 |
| Steps per boot | 13 |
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
| 0 | stock | burst | 0 -> 3 at 4.35 s, 3 -> 0 at 4.36 s, 0 -> 3 at 4.88 s, 3 -> 0 at 4.88 s |
| 0 | stock | game | 0 -> 12 at -41.16 s, 12 -> 3 at -41.12 s, 3 -> 12 at -39.12 s |
| 0 | min | game | 0 -> 12 at -43.9 s, 12 -> 3 at -43.88 s, 3 -> 12 at -41.86 s |
| 0 | epp | game | 0 -> 12 at -44.37 s, 12 -> 3 at -44.36 s, 3 -> 12 at -42.36 s |
| 0 | min-epp | game | 0 -> 12 at -43.89 s, 12 -> 3 at -43.88 s, 3 -> 12 at -41.87 s |
| 0 | cap-stock | game | 0 -> 12 at -27.59 s, 12 -> 3 at -27.5 s, 3 -> 12 at -25.49 s |
| 1 | min | game | 0 -> 12 at -38.66 s, 12 -> 3 at -38.62 s, 3 -> 12 at -36.62 s |
| 1 | epp | game | 0 -> 12 at -43.79 s, 12 -> 3 at -43.78 s, 3 -> 12 at -41.78 s |
| 1 | stock | game | 0 -> 12 at -44.38 s, 12 -> 3 at -44.37 s, 3 -> 12 at -42.36 s |
| 1 | min-epp | game | 0 -> 12 at -44.07 s, 12 -> 3 at -44.06 s, 3 -> 12 at -42.05 s |
| 1 | cap-stock | game | 0 -> 12 at -45.98 s, 12 -> 3 at -45.97 s, 3 -> 12 at -43.96 s |
| 1 | cap-min | game | 0 -> 12 at -46.14 s, 12 -> 3 at -46.12 s, 3 -> 12 at -44.12 s |
| 2 | epp | game | 0 -> 12 at -41.69 s, 12 -> 3 at -41.65 s, 3 -> 12 at -39.64 s |
| 2 | min-epp | game | 0 -> 12 at -44.34 s, 12 -> 3 at -44.32 s, 3 -> 12 at -42.31 s |
| 2 | min | game | 0 -> 12 at -43.92 s, 12 -> 3 at -43.91 s, 3 -> 12 at -41.9 s |
| 2 | stock | game | 0 -> 12 at -25.82 s, 12 -> 3 at -25.75 s, 3 -> 12 at -23.75 s |
| 2 | gm-off-epp | game | 0 -> 3 at -25.55 s, 3 -> 0 at -23.54 s |
| 2 | gm-off-stock | game | 0 -> 3 at -25.93 s, 3 -> 0 at -23.92 s |
| 3 | min-epp | game | 0 -> 12 at -39.75 s, 12 -> 3 at -39.69 s, 3 -> 12 at -37.68 s |
| 3 | epp | game | 0 -> 12 at -25.98 s, 12 -> 3 at -25.87 s, 3 -> 12 at -23.87 s |
| 3 | min | game | 0 -> 12 at -25.67 s, 12 -> 3 at -25.58 s, 3 -> 12 at -23.57 s |
| 3 | stock | game | 0 -> 12 at -25.85 s, 12 -> 3 at -25.84 s, 3 -> 12 at -23.83 s |
| 3 | gm-off-epp | game | 0 -> 3 at -43.88 s, 3 -> 0 at -41.88 s |
| 4 | cap-stock | game | 0 -> 12 at -43.66 s, 12 -> 3 at -43.63 s, 3 -> 12 at -41.62 s |
| 4 | min-epp | game | 0 -> 12 at -25.98 s, 12 -> 3 at -25.86 s, 3 -> 12 at -23.86 s |
| 4 | epp | game | 0 -> 12 at -26.1 s, 12 -> 3 at -26.03 s, 3 -> 12 at -24.02 s |
| 4 | min | game | 0 -> 12 at -44.34 s, 12 -> 3 at -44.31 s, 3 -> 12 at -42.31 s |
| 4 | stock | game | 0 -> 12 at -43.87 s, 12 -> 3 at -43.85 s, 3 -> 12 at -41.84 s |
| 5 | cap-min | game | 0 -> 12 at -41.02 s, 12 -> 3 at -40.98 s, 3 -> 12 at -38.98 s |
| 5 | cap-stock | game | 0 -> 12 at -27.54 s, 12 -> 3 at -27.49 s, 3 -> 12 at -25.48 s |
| 5 | min-epp | game | 0 -> 12 at -44.04 s, 12 -> 3 at -44.02 s, 3 -> 12 at -42.01 s |
| 5 | epp | game | 0 -> 12 at -44.38 s, 12 -> 3 at -44.36 s, 3 -> 12 at -42.36 s |
| 5 | stock | game | 0 -> 12 at -44.41 s, 12 -> 3 at -44.39 s, 3 -> 12 at -42.39 s |
| 5 | min | game | 0 -> 12 at -44.01 s, 12 -> 3 at -43.99 s, 3 -> 12 at -41.98 s |
| 6 | cap-min-epp | game | 0 -> 12 at -41.9 s, 12 -> 3 at -41.87 s, 3 -> 12 at -39.85 s |
| 6 | cap-min | game | 0 -> 12 at -46 s, 12 -> 3 at -45.98 s, 3 -> 12 at -43.97 s |
| 6 | cap-stock | game | 0 -> 12 at -46.51 s, 12 -> 3 at -46.5 s, 3 -> 12 at -44.5 s |
| 6 | stock | game | 0 -> 12 at -25.5 s, 12 -> 3 at -25.41 s, 3 -> 12 at -23.4 s |
| 6 | min-epp | game | 0 -> 12 at -44.42 s, 12 -> 3 at -44.4 s, 3 -> 12 at -42.39 s |
| 6 | min | game | 0 -> 12 at -43.85 s, 12 -> 3 at -43.84 s, 3 -> 12 at -41.83 s |
| 6 | epp | game | 0 -> 12 at -44.33 s, 12 -> 3 at -44.32 s, 3 -> 12 at -42.3 s |
| 7 | gm-off-stock | game | 0 -> 3 at -41.35 s, 3 -> 0 at -39.34 s |
| 7 | cap-min-epp | game | 0 -> 12 at -46.17 s, 12 -> 3 at -46.16 s, 3 -> 12 at -44.14 s |
| 7 | stock | game | 0 -> 12 at -25.6 s, 12 -> 3 at -25.55 s, 3 -> 12 at -23.54 s |
| 7 | min | game | 0 -> 12 at -25.53 s, 12 -> 3 at -25.46 s, 3 -> 12 at -23.45 s |
| 7 | epp | game | 0 -> 12 at -25.59 s, 12 -> 3 at -25.52 s, 3 -> 12 at -23.52 s |
| 7 | min-epp | game | 0 -> 12 at -43.89 s, 12 -> 3 at -43.88 s, 3 -> 12 at -41.86 s |
| 8 | gm-off-epp | game | 0 -> 3 at -41.54 s, 3 -> 0 at -39.52 s |
| 8 | stock | game | 0 -> 12 at -44.42 s, 12 -> 3 at -44.41 s, 3 -> 12 at -42.4 s |
| 8 | min | game | 0 -> 12 at -43.8 s, 12 -> 3 at -43.78 s, 3 -> 12 at -41.78 s |
| 8 | epp | game | 0 -> 12 at -25.59 s, 12 -> 3 at -25.57 s, 3 -> 12 at -23.56 s |
| 8 | min-epp | game | 0 -> 12 at -26.01 s, 12 -> 3 at -25.9 s, 3 -> 12 at -23.9 s |
| 9 | cap-min | game | 0 -> 12 at -40.91 s, 12 -> 3 at -40.85 s, 3 -> 12 at -38.84 s |
| 9 | cap-min-epp | game | 0 -> 12 at -27.67 s, 12 -> 3 at -27.55 s, 3 -> 12 at -25.55 s |
| 9 | min-epp | game | 0 -> 12 at -25.91 s, 12 -> 3 at -25.82 s, 3 -> 12 at -23.82 s |
| 9 | epp | game | 0 -> 12 at -44.37 s, 12 -> 3 at -44.36 s, 3 -> 12 at -42.35 s |
| 9 | min | game | 0 -> 12 at -44 s, 12 -> 3 at -43.98 s, 3 -> 12 at -41.97 s |
| 9 | stock | game | 0 -> 12 at -43.96 s, 12 -> 3 at -43.95 s, 3 -> 12 at -41.94 s |
| 10 | cap-min-epp | game | 0 -> 12 at -41.7 s, 12 -> 3 at -41.66 s, 3 -> 12 at -39.65 s |
| 10 | cap-min | game | 0 -> 12 at -27.69 s, 12 -> 3 at -27.65 s, 3 -> 12 at -25.64 s |
| 10 | cap-stock | game | 0 -> 12 at -45.91 s, 12 -> 3 at -45.9 s, 3 -> 12 at -43.89 s |
| 10 | min-epp | game | 0 -> 12 at -43.81 s, 12 -> 3 at -43.79 s, 3 -> 12 at -41.79 s |
| 10 | stock | game | 0 -> 12 at -43.88 s, 12 -> 3 at -43.87 s, 3 -> 12 at -41.86 s |
| 10 | epp | game | 0 -> 12 at -44.28 s, 12 -> 3 at -44.27 s, 3 -> 12 at -42.27 s |
| 10 | min | game | 0 -> 12 at -44.1 s, 12 -> 3 at -44.08 s, 3 -> 12 at -42.07 s |
| 11 | gm-off-stock | game | 0 -> 3 at -41.57 s, 3 -> 0 at -39.57 s |
| 11 | gm-off-epp | game | 0 -> 3 at -26.06 s, 3 -> 0 at -24.06 s |
| 11 | stock | game | 0 -> 12 at -25.61 s, 12 -> 3 at -25.59 s, 3 -> 12 at -23.58 s |
| 11 | min | game | 0 -> 12 at -25.47 s, 12 -> 3 at -25.4 s, 3 -> 12 at -23.39 s |
| 11 | min-epp | game | 0 -> 12 at -44.33 s, 12 -> 3 at -44.31 s, 3 -> 12 at -42.31 s |
| 11 | epp | game | 0 -> 12 at -43.9 s, 12 -> 3 at -43.89 s, 3 -> 12 at -41.88 s |
| 12 | gm-off-epp | game | 0 -> 3 at -41.52 s, 3 -> 0 at -39.51 s |
| 12 | stock | game | 0 -> 12 at -43.85 s, 12 -> 3 at -43.84 s, 3 -> 12 at -41.84 s |
| 12 | min | game | 0 -> 12 at -25.73 s, 12 -> 3 at -25.64 s, 3 -> 12 at -23.63 s |
| 12 | epp | game | 0 -> 12 at -25.58 s, 12 -> 3 at -25.5 s, 3 -> 12 at -23.49 s |
| 12 | min-epp | game | 0 -> 12 at -25.63 s, 12 -> 3 at -25.55 s, 3 -> 12 at -23.54 s |
| 13 | stock | game | 0 -> 12 at -41.44 s, 12 -> 3 at -41.41 s, 3 -> 12 at -39.4 s |
| 13 | min | game | 0 -> 12 at -43.87 s, 12 -> 3 at -43.85 s, 3 -> 12 at -41.85 s |
| 13 | epp | game | 0 -> 12 at -44.14 s, 12 -> 3 at -44.13 s, 3 -> 12 at -42.11 s |
| 13 | min-epp | game | 0 -> 12 at -25.5 s, 12 -> 3 at -25.42 s, 3 -> 12 at -23.4 s |
| 13 | cap-stock | game | 0 -> 12 at -27.82 s, 12 -> 3 at -27.73 s, 3 -> 12 at -25.72 s |
| 14 | min | game | 0 -> 12 at -39.37 s, 12 -> 3 at -39.33 s, 3 -> 12 at -37.32 s |
| 14 | stock | game | 0 -> 12 at -43.91 s, 12 -> 3 at -43.9 s, 3 -> 12 at -41.88 s |
| 14 | epp | game | 0 -> 12 at -44.38 s, 12 -> 3 at -44.36 s, 3 -> 12 at -42.36 s |
| 14 | min-epp | game | 0 -> 12 at -44.14 s, 12 -> 3 at -44.13 s, 3 -> 12 at -42.12 s |
| 14 | cap-stock | game | 0 -> 12 at -45.94 s, 12 -> 3 at -45.92 s, 3 -> 12 at -43.91 s |
| 14 | cap-min | game | 0 -> 12 at -27.71 s, 12 -> 3 at -27.69 s, 3 -> 12 at -25.68 s |
| 15 | epp | game | 0 -> 12 at -41.02 s, 12 -> 3 at -40.99 s, 3 -> 12 at -38.98 s |
| 15 | min | game | 0 -> 12 at -44.25 s, 12 -> 3 at -44.22 s, 3 -> 12 at -42.22 s |
| 15 | min-epp | game | 0 -> 12 at -43.89 s, 12 -> 3 at -43.87 s, 3 -> 12 at -41.86 s |
| 15 | stock | game | 0 -> 12 at -44.09 s, 12 -> 3 at -44.08 s, 3 -> 12 at -42.06 s |
| 15 | gm-off-epp | game | 0 -> 3 at -25.48 s, 3 -> 0 at -23.48 s |
| 15 | gm-off-stock | game | 0 -> 3 at -26.13 s, 3 -> 0 at -24.12 s |
| 16 | min-epp | game | 0 -> 12 at -39.66 s, 12 -> 3 at -39.6 s, 3 -> 12 at -37.6 s |
| 16 | epp | game | 0 -> 12 at -44.17 s, 12 -> 3 at -44.16 s, 3 -> 12 at -42.16 s |
| 16 | min | game | 0 -> 12 at -25.71 s, 12 -> 3 at -25.62 s, 3 -> 12 at -23.62 s |
| 16 | stock | game | 0 -> 12 at -26.12 s, 12 -> 3 at -26.1 s, 3 -> 12 at -24.1 s |
| 16 | gm-off-epp | game | 0 -> 3 at -25.89 s, 3 -> 0 at -23.89 s |
| 17 | cap-stock | game | 0 -> 12 at -43.12 s, 12 -> 3 at -43.08 s, 3 -> 12 at -41.08 s |
| 17 | min-epp | game | 0 -> 12 at -25.93 s, 12 -> 3 at -25.85 s, 3 -> 12 at -23.85 s |
| 17 | epp | game | 0 -> 12 at -25.6 s, 12 -> 3 at -25.49 s, 3 -> 12 at -23.49 s |
| 17 | min | game | 0 -> 12 at -25.59 s, 12 -> 3 at -25.57 s, 3 -> 12 at -23.56 s |
| 17 | stock | game | 0 -> 12 at -44.32 s, 12 -> 3 at -44.31 s, 3 -> 12 at -42.3 s |

## Failed attempts

| Boot | Started | Ended | Outcome | Failing step | Folder | Public reason |
| --- | --- | --- | --- | --- | --- | --- |
| 4 | 2026-11-25T18:32:02 | 2026-11-25T18:46:53 | failure | state 3 game | failed\boot04-20261125T184653 | no public reason |

## Steps left out

| Boot | State | Step | Reason | Left out of |
| --- | --- | --- | --- | --- |
| 0 | stock | burst | the power profile changed 4 time(s) inside the burst window (ppm captureChanges) | every row and state table |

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

Holm-corrected within each block at alpha 0.05: main 21 tests. Shift and interval are state minus reference, in the unit of the metric; lower, level and higher count the boots by the sign of d.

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

## Described comparisons

No described comparison in this series.

## Burst

Median [min-max] over the runs of each state. The wake of a burst is its slowest thread; each run gives the median, the p90 and the slowest of its bursts.

| State | Runs | Wake, median of the run (ms) | Wake, p90 of the run (ms) | Wake, slowest of the run (ms) | Parked before the burst | Core-ms in the early window | Core-ms in the burst |
| --- | --- | --- | --- | --- | --- | --- | --- |
| stock | 17 | 30.33 [17.54-31.24] | 32.26 [31.6-32.38] | 32.7 [32.38-33.38] | 31 [31-31] | 17.02 [16.3-18] | 4786.21 [4771.15-4800.21] |
| min | 18 | 0.3 [0.28-0.33] | 0.84 [0.52-5.23] | 8.04 [4.66-31.71] | 0 [0-0] | 22.16 [22.1-22.28] | 4847.63 [4844.97-4852.23] |
| epp | 18 | 29.24 [19.88-31.41] | 32.03 [31.47-32.24] | 32.56 [32.07-33.06] | 31 [31-31] | 86.12 [80.04-91.82] | 4878.08 [4855.61-4912.53] |
| min-epp | 18 | 0.25 [0.22-0.28] | 0.67 [0.39-2.08] | 3.25 [1.75-22.31] | 0 [0-0] | 102.22 [101.16-105.18] | 4954.76 [4951.61-4960.15] |

## Uncapped game

Median [min-max] over the runs of each state. 1% low and 0.1% low are the 99th and 99.9th percentile frame time.

| State | Runs | Avg FPS | p50 (ms) | 1% low (ms) | 0.1% low (ms) | GPU busy p50 (ms) | CPU busy p50 (ms) | GPU busy (% of the p50 frame) | Parked during the run | Game Mode profile in the window |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| stock | 18 | 723.8 [720.1-726.4] | 1.2 [1.19-1.21] | 3.95 [3.92-3.97] | 4.28 [4.23-4.32] | 1.14 [1.13-1.15] | 1.06 [1.02-1.08] | 95.11 [94.61-95.64] | 8 [8-8] | 18 of 18 |
| min | 18 | 719.6 [715.9-723.5] | 1.2 [1.19-1.2] | 3.96 [3.94-3.99] | 4.28 [4.26-4.31] | 1.15 [1.15-1.16] | 1.05 [1.02-1.06] | 95.88 [95.67-96.41] | 0 [0-0] | 18 of 18 |
| epp | 18 | 723.4 [710.4-725.6] | 1.2 [1.19-1.22] | 3.95 [3.92-3.97] | 4.26 [4.23-4.33] | 1.14 [1.13-1.16] | 1.06 [1.04-1.07] | 95.1 [94.61-95.55] | 8 [8-8] | 18 of 18 |
| min-epp | 18 | 719.5 [716.1-724.7] | 1.2 [1.19-1.2] | 3.96 [3.93-4.02] | 4.28 [4.25-4.35] | 1.15 [1.14-1.16] | 1.04 [1.03-1.06] | 95.84 [95.68-96.25] | 0 [0-0] | 18 of 18 |
| gm-off-stock | 18 | 722.45 [719.9-723.9] | 1.2 [1.19-1.2] | 3.95 [3.91-4] | 4.27 [4.22-4.31] | 1.14 [1.13-1.15] | 1.06 [1.04-1.07] | 95.23 [94.77-95.56] | 8 [8-8] | 0 of 18 |
| gm-off-epp | 18 | 723.15 [708.3-728.2] | 1.2 [1.19-1.22] | 3.94 [3.91-3.98] | 4.26 [4.22-4.32] | 1.14 [1.13-1.16] | 1.06 [1.04-1.08] | 95.16 [94.67-95.74] | 8 [8-8] | 0 of 18 |

## Capped game

Median [min-max] over the runs of each state. Average FPS and p50 are load checks; the cap period is 1000 / fps_max ms; a slow frame is longer than the cap period times the bench factor.

| State | Runs | fps_max | Avg FPS | p50 (ms) | 0.1% low (ms) | 1% low (ms) | 0.1% low over the cap period (ms) | 1% low over the cap period (ms) | Slow frames | Parked during the run |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| cap-stock | 18 | 144 | 144 [144-144] | 6.97 [6.87-6.98] | 10.21 [10.12-10.44] | 9.74 [9.72-9.82] | 3.27 [3.17-3.49] | 2.8 [2.78-2.88] | 8.5 [4-16] | 16 [16-18] |
| cap-min | 18 | 144 | 144 [144-144] | 6.92 [6.87-6.98] | 10.26 [10.12-10.36] | 9.73 [9.69-9.79] | 3.31 [3.18-3.41] | 2.78 [2.75-2.85] | 9 [5-12] | 0 [0-0] |
| cap-min-epp | 18 | 144 | 144 [143.7-144] | 6.9 [6.87-6.98] | 10.24 [10.11-10.35] | 9.73 [9.7-9.77] | 3.3 [3.17-3.41] | 2.79 [2.76-2.82] | 9 [5-13] | 0 [0-0] |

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
| stock | burst | 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17 | parking-bench-boot01-state04-burst.json, parking-bench-boot02-state07-burst.json, parking-bench-boot03-state09-burst.json, parking-bench-boot04-state11-burst.json, parking-bench-boot05-state09-burst.json, parking-bench-boot06-state05-burst.json, parking-bench-boot07-state03-burst.json, parking-bench-boot08-state01-burst.json, parking-bench-boot09-state11-burst.json, parking-bench-boot10-state07-burst.json, parking-bench-boot11-state04-burst.json, parking-bench-boot12-state02-burst.json, parking-bench-boot13-state00-burst.json, parking-bench-boot14-state02-burst.json, parking-bench-boot15-state06-burst.json, parking-bench-boot16-state08-burst.json, parking-bench-boot17-state10-burst.json |
| stock | game | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17 | parking-bench-boot00-state01-game.json, parking-bench-boot01-state05-game.json, parking-bench-boot02-state08-game.json, parking-bench-boot03-state10-game.json, parking-bench-boot04-state12-game.json, parking-bench-boot05-state10-game.json, parking-bench-boot06-state06-game.json, parking-bench-boot07-state04-game.json, parking-bench-boot08-state02-game.json, parking-bench-boot09-state12-game.json, parking-bench-boot10-state08-game.json, parking-bench-boot11-state05-game.json, parking-bench-boot12-state03-game.json, parking-bench-boot13-state01-game.json, parking-bench-boot14-state03-game.json, parking-bench-boot15-state07-game.json, parking-bench-boot16-state09-game.json, parking-bench-boot17-state11-game.json |
| min | burst | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17 | parking-bench-boot00-state02-burst.json, parking-bench-boot01-state00-burst.json, parking-bench-boot02-state04-burst.json, parking-bench-boot03-state06-burst.json, parking-bench-boot04-state08-burst.json, parking-bench-boot05-state11-burst.json, parking-bench-boot06-state09-burst.json, parking-bench-boot07-state06-burst.json, parking-bench-boot08-state04-burst.json, parking-bench-boot09-state09-burst.json, parking-bench-boot10-state11-burst.json, parking-bench-boot11-state07-burst.json, parking-bench-boot12-state05-burst.json, parking-bench-boot13-state03-burst.json, parking-bench-boot14-state00-burst.json, parking-bench-boot15-state02-burst.json, parking-bench-boot16-state05-burst.json, parking-bench-boot17-state07-burst.json |
| min | game | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17 | parking-bench-boot00-state03-game.json, parking-bench-boot01-state01-game.json, parking-bench-boot02-state05-game.json, parking-bench-boot03-state07-game.json, parking-bench-boot04-state09-game.json, parking-bench-boot05-state12-game.json, parking-bench-boot06-state10-game.json, parking-bench-boot07-state07-game.json, parking-bench-boot08-state05-game.json, parking-bench-boot09-state10-game.json, parking-bench-boot10-state12-game.json, parking-bench-boot11-state08-game.json, parking-bench-boot12-state06-game.json, parking-bench-boot13-state04-game.json, parking-bench-boot14-state01-game.json, parking-bench-boot15-state03-game.json, parking-bench-boot16-state06-game.json, parking-bench-boot17-state08-game.json |
| epp | burst | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17 | parking-bench-boot00-state05-burst.json, parking-bench-boot01-state02-burst.json, parking-bench-boot02-state00-burst.json, parking-bench-boot03-state03-burst.json, parking-bench-boot04-state05-burst.json, parking-bench-boot05-state07-burst.json, parking-bench-boot06-state11-burst.json, parking-bench-boot07-state09-burst.json, parking-bench-boot08-state07-burst.json, parking-bench-boot09-state06-burst.json, parking-bench-boot10-state09-burst.json, parking-bench-boot11-state11-burst.json, parking-bench-boot12-state08-burst.json, parking-bench-boot13-state06-burst.json, parking-bench-boot14-state04-burst.json, parking-bench-boot15-state00-burst.json, parking-bench-boot16-state02-burst.json, parking-bench-boot17-state04-burst.json |
| epp | game | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17 | parking-bench-boot00-state06-game.json, parking-bench-boot01-state03-game.json, parking-bench-boot02-state01-game.json, parking-bench-boot03-state04-game.json, parking-bench-boot04-state06-game.json, parking-bench-boot05-state08-game.json, parking-bench-boot06-state12-game.json, parking-bench-boot07-state10-game.json, parking-bench-boot08-state08-game.json, parking-bench-boot09-state07-game.json, parking-bench-boot10-state10-game.json, parking-bench-boot11-state12-game.json, parking-bench-boot12-state09-game.json, parking-bench-boot13-state07-game.json, parking-bench-boot14-state05-game.json, parking-bench-boot15-state01-game.json, parking-bench-boot16-state03-game.json, parking-bench-boot17-state05-game.json |
| min-epp | burst | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17 | parking-bench-boot00-state08-burst.json, parking-bench-boot01-state06-burst.json, parking-bench-boot02-state02-burst.json, parking-bench-boot03-state00-burst.json, parking-bench-boot04-state02-burst.json, parking-bench-boot05-state04-burst.json, parking-bench-boot06-state07-burst.json, parking-bench-boot07-state11-burst.json, parking-bench-boot08-state10-burst.json, parking-bench-boot09-state03-burst.json, parking-bench-boot10-state05-burst.json, parking-bench-boot11-state09-burst.json, parking-bench-boot12-state11-burst.json, parking-bench-boot13-state09-burst.json, parking-bench-boot14-state07-burst.json, parking-bench-boot15-state04-burst.json, parking-bench-boot16-state00-burst.json, parking-bench-boot17-state01-burst.json |
| min-epp | game | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17 | parking-bench-boot00-state09-game.json, parking-bench-boot01-state07-game.json, parking-bench-boot02-state03-game.json, parking-bench-boot03-state01-game.json, parking-bench-boot04-state03-game.json, parking-bench-boot05-state05-game.json, parking-bench-boot06-state08-game.json, parking-bench-boot07-state12-game.json, parking-bench-boot08-state11-game.json, parking-bench-boot09-state04-game.json, parking-bench-boot10-state06-game.json, parking-bench-boot11-state10-game.json, parking-bench-boot12-state12-game.json, parking-bench-boot13-state10-game.json, parking-bench-boot14-state08-game.json, parking-bench-boot15-state05-game.json, parking-bench-boot16-state01-game.json, parking-bench-boot17-state02-game.json |
| cap-stock | game | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17 | parking-bench-boot00-state11-game.json, parking-bench-boot01-state09-game.json, parking-bench-boot02-state06-game.json, parking-bench-boot03-state02-game.json, parking-bench-boot04-state00-game.json, parking-bench-boot05-state02-game.json, parking-bench-boot06-state04-game.json, parking-bench-boot07-state08-game.json, parking-bench-boot08-state12-game.json, parking-bench-boot09-state01-game.json, parking-bench-boot10-state03-game.json, parking-bench-boot11-state06-game.json, parking-bench-boot12-state10-game.json, parking-bench-boot13-state12-game.json, parking-bench-boot14-state10-game.json, parking-bench-boot15-state08-game.json, parking-bench-boot16-state04-game.json, parking-bench-boot17-state00-game.json |
| cap-min | game | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17 | parking-bench-boot00-state12-game.json, parking-bench-boot01-state11-game.json, parking-bench-boot02-state09-game.json, parking-bench-boot03-state05-game.json, parking-bench-boot04-state01-game.json, parking-bench-boot05-state00-game.json, parking-bench-boot06-state02-game.json, parking-bench-boot07-state05-game.json, parking-bench-boot08-state09-game.json, parking-bench-boot09-state00-game.json, parking-bench-boot10-state01-game.json, parking-bench-boot11-state03-game.json, parking-bench-boot12-state07-game.json, parking-bench-boot13-state11-game.json, parking-bench-boot14-state12-game.json, parking-bench-boot15-state10-game.json, parking-bench-boot16-state07-game.json, parking-bench-boot17-state03-game.json |
| cap-min-epp | game | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17 | parking-bench-boot00-state10-game.json, parking-bench-boot01-state12-game.json, parking-bench-boot02-state11-game.json, parking-bench-boot03-state08-game.json, parking-bench-boot04-state04-game.json, parking-bench-boot05-state01-game.json, parking-bench-boot06-state00-game.json, parking-bench-boot07-state02-game.json, parking-bench-boot08-state06-game.json, parking-bench-boot09-state02-game.json, parking-bench-boot10-state00-game.json, parking-bench-boot11-state01-game.json, parking-bench-boot12-state04-game.json, parking-bench-boot13-state08-game.json, parking-bench-boot14-state11-game.json, parking-bench-boot15-state12-game.json, parking-bench-boot16-state10-game.json, parking-bench-boot17-state06-game.json |
| gm-off-stock | game | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17 | parking-bench-boot00-state07-game.json, parking-bench-boot01-state10-game.json, parking-bench-boot02-state12-game.json, parking-bench-boot03-state11-game.json, parking-bench-boot04-state07-game.json, parking-bench-boot05-state03-game.json, parking-bench-boot06-state01-game.json, parking-bench-boot07-state00-game.json, parking-bench-boot08-state03-game.json, parking-bench-boot09-state05-game.json, parking-bench-boot10-state02-game.json, parking-bench-boot11-state00-game.json, parking-bench-boot12-state01-game.json, parking-bench-boot13-state05-game.json, parking-bench-boot14-state09-game.json, parking-bench-boot15-state11-game.json, parking-bench-boot16-state12-game.json, parking-bench-boot17-state09-game.json |
| gm-off-epp | game | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17 | parking-bench-boot00-state04-game.json, parking-bench-boot01-state08-game.json, parking-bench-boot02-state10-game.json, parking-bench-boot03-state12-game.json, parking-bench-boot04-state10-game.json, parking-bench-boot05-state06-game.json, parking-bench-boot06-state03-game.json, parking-bench-boot07-state01-game.json, parking-bench-boot08-state00-game.json, parking-bench-boot09-state08-game.json, parking-bench-boot10-state04-game.json, parking-bench-boot11-state02-game.json, parking-bench-boot12-state00-game.json, parking-bench-boot13-state02-game.json, parking-bench-boot14-state06-game.json, parking-bench-boot15-state09-game.json, parking-bench-boot16-state11-game.json, parking-bench-boot17-state12-game.json |
