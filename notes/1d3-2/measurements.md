# Desktop results

Times are wall milliseconds. Nearest-rank p95. All samples and per-route hashes are in evidence. Initial H2, timed and reader jobs shared the host. See solo and serial repeats for isolated step timings. H2 writes a new slot at 56 and replaces it thereafter.

## Unmodified audit probe

| Route | Tick | Parent step | Corrected step | Parent bytes | Stored bytes | Parent save | Corrected save | Corrected full validation |
|---|---|---|---|---|---|---|---|---|
| focus_rain20 | 56 | 879 | 20 | 750035 | 26276 | 3581 | 2348 | 474 |
| focus_rain20 | 108 | 1524 | 59 | 1103783 | 37272 | 9871 | 6863 | 751 |
| focus_rain20 | 300 | 3788 | 49 | 1930351 | 64515 | 21496 | 11800 | 1719 |
| focus_rain20 | 600 | 9720 | 40 | 3106340 | 101791 | 48528 | 19938 | 2485 |
| focus_rain20 | 1080 | 22668 | 46 | 4937171 | 161293 | 94511 | 32628 | 4485 |
| focus_rain20 | 1800 | 73064 | 41 | 7678250 | 247045 | 255783 | 55266 | 7208 |
| focus_silence | 56 | 734 | 20 | 682015 | 22940 | 3110 | 2184 | 412 |
| focus_silence | 108 | 1424 | 44 | 989375 | 31879 | 8307 | 5872 | 759 |
| focus_silence | 300 | 3378 | 38 | 1707706 | 54289 | 18867 | 10541 | 1450 |
| focus_silence | 600 | 9155 | 57 | 2792467 | 88907 | 45220 | 18933 | 2746 |
| focus_silence | 1080 | 18385 | 64 | 4436318 | 141460 | 83681 | 38755 | 3979 |
| focus_silence | 1800 | 52308 | 76 | 6923812 | 218248 | 223213 | 56487 | 7435 |
| drought_rain20 | 56 | 763 | 86 | 739280 | 25074 | 3115 | 8583 | 1957 |
| drought_rain20 | 108 | 1418 | 172 | 1077905 | 35373 | 8892 | 20083 | 2708 |
| drought_rain20 | 300 | 2992 | 73 | 1823885 | 58532 | 16246 | 18334 | 2546 |
| drought_rain20 | 600 | 6133 | 58 | 2895712 | 91929 | 35203 | 29162 | 3372 |
| drought_rain20 | 1080 | 14786 | 56 | 4571762 | 144123 | 67527 | 42569 | 5676 |
| drought_rain20 | 1800 | 29527 | 61 | 7092975 | 221538 | 164774 | 65862 | 8656 |
| drought_silence | 56 | 686 | 20 | 681776 | 22879 | 2915 | 3378 | 743 |
| drought_silence | 108 | 1317 | 52 | 989136 | 31794 | 8071 | 9983 | 1438 |
| drought_silence | 300 | 2986 | 50 | 1707467 | 54312 | 15118 | 17957 | 2266 |
| drought_silence | 600 | 6051 | 79 | 2792228 | 88844 | 33451 | 31167 | 4070 |
| drought_silence | 1080 | 13692 | 75 | 4436079 | 141385 | 63666 | 44477 | 6792 |
| drought_silence | 1800 | 27993 | 54 | 6923573 | 218201 | 157632 | 81778 | 10512 |

## Fresh slots and separate reader processes

| Route | Tick | Raw | Stored | Save total | Write and flush | Temp verification | Load | Restore | First 12 SHA digits |
|---|---|---|---|---|---|---|---|---|---|
| focus_rain20 | 56 | 750035 | 26275 | 5721.95 | 0.45 | 3488.2 | 4856.71 | 2042.88 | 0b67ef7cddf9 |
| focus_rain20 | 108 | 1103783 | 37268 | 8377.55 | 0.69 | 5146.45 | 7638.31 | 3533.22 | 0402f750fd21 |
| focus_rain20 | 300 | 1930351 | 64513 | 15675.4 | 0.34 | 9796.55 | 15456.53 | 6154.43 | 4552a8434890 |
| focus_rain20 | 600 | 3106340 | 101787 | 24695.76 | 30.88 | 15298.62 | 22268.12 | 7449.68 | dbbace9cfdad |
| focus_rain20 | 1080 | 4937171 | 161293 | 59459.92 | 8.62 | 35610.73 | 45706.34 | 18511.22 | 8a9641c741de |
| focus_rain20 | 1800 | 7678250 | 247039 | 101743.19 | 10.82 | 64701.76 | 64508.81 | 36829.7 | 197c6705a27f |
| focus_silence | 56 | 682015 | 22941 | 3526.89 | 1.6 | 2051.31 | 2150.29 | 1141.41 | ba89f0605409 |
| focus_silence | 108 | 989375 | 31875 | 5667.63 | 1.3 | 3319.49 | 3492.65 | 1575.27 | f19f87e4618a |
| focus_silence | 300 | 1707706 | 54283 | 11468.48 | 1.69 | 6744.62 | 7124.09 | 3147.32 | 8594990910f5 |
| focus_silence | 600 | 2792467 | 88899 | 19270.47 | 1.27 | 11600.87 | 12631.7 | 5780.23 | 1c2f2e5348b8 |
| focus_silence | 1080 | 4436318 | 141455 | 31785.12 | 1.85 | 19313.19 | 19731.97 | 9715.64 | 26129e17bc37 |
| focus_silence | 1800 | 6923812 | 218245 | 50841.3 | 3.24 | 30056.79 | 65482.23 | 36323.84 | e5d49ac88a7d |
| drought_rain20 | 56 | 739280 | 25073 | 17082.92 | 0.52 | 10296.05 | 2804.89 | 1234.62 | 1bddb053988d |
| drought_rain20 | 108 | 1077905 | 35372 | 18113.57 | 9.04 | 10823.49 | 5807.84 | 2801.69 | 63222a0ccbac |
| drought_rain20 | 300 | 1823885 | 58524 | 34272.99 | 0.76 | 20956.76 | 8691.9 | 2867.11 | 6803efe15263 |
| drought_rain20 | 600 | 2895712 | 91924 | 64385.67 | 9.03 | 36762.43 | 15702.38 | 5767.29 | 07389d97bdec |
| drought_rain20 | 1080 | 4571762 | 144114 | 124572.9 | 33.18 | 73225.29 | 23706.34 | 13121.95 | a2626f171daa |
| drought_rain20 | 1800 | 7092975 | 221529 | 147117.51 | 2.63 | 80444.87 | 29130.57 | 13968.44 | a0659c9ce2b6 |
| drought_silence | 56 | 681776 | 22883 | 3396.03 | 1.63 | 1942.71 | 5396.04 | 2501.98 | 33c014bab4b0 |
| drought_silence | 108 | 989136 | 31809 | 4940.98 | 1.18 | 2983.61 | 7601.35 | 3298.03 | 0a8b8aeed8e6 |
| drought_silence | 300 | 1707467 | 54306 | 9619.22 | 0.67 | 5798.17 | 14777.2 | 5890.68 | f2abb818c4d6 |
| drought_silence | 600 | 2792228 | 88840 | 17771.37 | 1.33 | 11156.61 | 23078.98 | 12087.19 | 9822814cf7f3 |
| drought_silence | 1080 | 4436079 | 141385 | 52683.9 | 2.9 | 38593.17 | 46230.45 | 24852.82 | ea4c0e540ef2 |
| drought_silence | 1800 | 6923573 | 218192 | 140701.29 | 0.65 | 91786.77 | 57196.81 | 17120.11 | db1f98dfd46e |

## Archived fresh process at 1800

| Route | Build | Load | Re-saved at 1812 (bytes) |
|---|---|---|---|
| focus_rain20 | before | 106247 | 7724322 |
| focus_rain20 | after | 18103 | 248533 |
| focus_silence | before | 198138 | 6968011 |
| focus_silence | after | 21530 | 219908 |
| drought_rain20 | before | 81746 | 7135764 |
| drought_rain20 | after | 22613 | 222853 |
| drought_silence | before | 65396 | 6967772 |
| drought_silence | after | 22050 | 219839 |

## Matched parent and corrected single steps

| Build | Tick | Previous | Exact | Next | Refresh at tick |
|---|---|---|---|---|---|
| before | 56 | 1113.643 | 1308.968 | 1093.43 | 198.38 |
| before | 108 | 1899.89 | 1924.768 | 1843.048 | 254.101 |
| before | 300 | 5334.576 | 5549.349 | 5230.426 | 482.445 |
| before | 600 | 12600.392 | 12834.884 | 12959.59 | 799.948 |
| before | 1080 | 28563.365 | 30901.036 | 29424.58 | 1475.659 |
| before | 1800 | 69998.629 | 70996.735 | 67932.963 | 2507.275 |
| after | 56 | 29.294 | 21.174 | 18.697 | 49.272 |
| after | 108 | 24.019 | 74.019 | 25.645 | 40.803 |
| after | 300 | 39.684 | 106.386 | 66.254 | 25.006 |
| after | 600 | 50.497 | 94.001 | 35.88 | 16.347 |
| after | 1080 | 70.099 | 105.439 | 61.554 | 33.846 |
| after | 1800 | 27.374 | 99.755 | 60.542 | 44.518 |

## Three repeats in 25-tick windows

| Route | Center | Exact median | Ordinary median | Maintenance median | All n | Median | p95 | Max | Refresh p95 |
|---|---|---|---|---|---|---|---|---|---|
| focus_rain20 | 56 | 15.235 | 13.995 | 52.435 | 75 | 14.405 | 51.546 | 112.251 | 16.046 |
| focus_rain20 | 108 | 45.733 | 12.373 | 54.881 | 75 | 13.002 | 61.992 | 95.386 | 19.583 |
| focus_rain20 | 300 | 47.287 | 12.543 | 48.275 | 75 | 13.386 | 56.63 | 123.352 | 23.018 |
| focus_rain20 | 600 | 55.435 | 13.325 | 55.435 | 75 | 14.089 | 55.544 | 71.273 | 20.752 |
| focus_rain20 | 1080 | 39.684 | 13.253 | 43.576 | 75 | 14.289 | 50.437 | 109.267 | 21.329 |
| focus_rain20 | 1800 | 52.873 | 13.921 | 52.873 | 75 | 15.068 | 61.964 | 83.781 | 24.995 |
| focus_silence | 56 | 15.05 | 11.568 | 46.622 | 75 | 11.722 | 45.701 | 51.925 | 13.627 |
| focus_silence | 108 | 49.593 | 10.387 | 56.356 | 75 | 10.819 | 62.44 | 137.81 | 19.388 |
| focus_silence | 300 | 33.887 | 11.591 | 63.75 | 75 | 12.016 | 70.471 | 96.673 | 27.0 |
| focus_silence | 600 | 65.604 | 12.102 | 51.862 | 75 | 12.463 | 65.604 | 82.501 | 18.196 |
| focus_silence | 1080 | 68.442 | 11.791 | 67.798 | 75 | 12.004 | 68.442 | 90.117 | 22.725 |
| focus_silence | 1800 | 67.456 | 12.746 | 67.456 | 75 | 13.174 | 74.853 | 111.021 | 21.298 |
| drought_rain20 | 56 | 14.896 | 11.946 | 45.154 | 75 | 12.897 | 45.078 | 62.361 | 18.697 |
| drought_rain20 | 108 | 41.459 | 10.938 | 53.754 | 75 | 11.78 | 59.469 | 98.271 | 17.67 |
| drought_rain20 | 300 | 31.597 | 12.384 | 46.068 | 75 | 13.006 | 48.483 | 62.746 | 19.581 |
| drought_rain20 | 600 | 37.236 | 13.191 | 48.4 | 75 | 13.884 | 53.901 | 107.844 | 22.904 |
| drought_rain20 | 1080 | 41.119 | 12.915 | 43.776 | 75 | 13.942 | 50.792 | 93.322 | 20.724 |
| drought_rain20 | 1800 | 39.801 | 13.405 | 45.435 | 75 | 13.981 | 52.09 | 88.966 | 19.385 |
| drought_silence | 56 | 11.015 | 11.102 | 52.017 | 75 | 11.293 | 46.572 | 126.232 | 13.812 |
| drought_silence | 108 | 38.574 | 10.652 | 43.124 | 75 | 11.104 | 43.17 | 45.951 | 18.665 |
| drought_silence | 300 | 40.124 | 11.186 | 43.563 | 75 | 11.962 | 53.959 | 78.742 | 19.381 |
| drought_silence | 600 | 40.584 | 11.517 | 41.52 | 75 | 12.071 | 43.147 | 54.987 | 19.64 |
| drought_silence | 1080 | 41.036 | 13.489 | 41.036 | 75 | 13.887 | 68.416 | 262.3 | 39.816 |
| drought_silence | 1800 | 45.161 | 12.476 | 47.137 | 75 | 13.138 | 47.372 | 160.018 | 24.668 |

## Advance, refresh and casts across repeated windows

| Route | Work | n | Median | p95 | Max |
|---|---|---|---|---|---|
| focus_rain20 | Ordinary | 399 | 13.438 | 25.74 | 123.352 |
| focus_rain20 | Maintenance | 51 | 51.546 | 109.267 | 117.411 |
| focus_rain20 | Display | 450 | 11.689 | 20.265 | 77.362 |
| focus_rain20 | INVALID | 3 | 0.089 | 0.131 | 0.131 |
| focus_rain20 | CAST | 3 | 44.347 | 46.159 | 46.159 |
| focus_silence | Ordinary | 399 | 11.639 | 22.458 | 73.668 |
| focus_silence | Maintenance | 51 | 59.314 | 96.673 | 137.81 |
| focus_silence | Display | 450 | 10.634 | 20.507 | 76.258 |
| focus_silence | INVALID | 3 | 0.059 | 0.091 | 0.091 |
| drought_rain20 | Ordinary | 399 | 12.592 | 25.501 | 57.848 |
| drought_rain20 | Maintenance | 51 | 46.656 | 93.322 | 107.844 |
| drought_rain20 | Display | 450 | 10.954 | 19.42 | 119.286 |
| drought_rain20 | INVALID | 3 | 0.062 | 0.207 | 0.207 |
| drought_rain20 | CAST | 3 | 52.867 | 55.404 | 55.404 |
| drought_silence | Ordinary | 399 | 11.548 | 24.55 | 194.818 |
| drought_silence | Maintenance | 51 | 43.147 | 141.81 | 262.3 |
| drought_silence | Display | 450 | 10.304 | 22.634 | 105.285 |
| drought_silence | INVALID | 3 | 0.061 | 0.063 | 0.063 |

## Solo audit step windows

| Last tick | Events | Parent median | Corrected median |
|---|---|---|---|
| 26 | 302 | 381 | 44 |
| 58 | 486 | 548 | 11 |
| 110 | 765 | 1020 | 10 |
| 202 | 1082 | 1741 | 12 |
| 302 | 1411 | 2587 | 12 |
| 452 | 1920 | 4691 | 13 |
| 602 | 2361 | 6208 | 23 |

## Checkpoint input during full replay

| Run | Key | Total | Frames | Max frame gap |
|---|---|---|---|---|
| feedback | F7 | 74498.804 | 214 | 18840.69 |
| feedback | F8 | 32550.206 | 173 | 366.731 |
| warm | F7 | 44902.586 | 207 | 1208.567 |
| warm | F8 | 36901.65 | 173 | 448.983 |

## Rendered scene with injected input

| Speed | Elapsed | Ticks | Frames | Backlog frames | Median gap | p95 gap | Max gap | Gaps ≥150 ms |
|---|---|---|---|---|---|---|---|---|
| 1x | 1970645.054 | 1800 | 14886 | 0 | 119.404 | 203.386 | 1472.973 | 3095 |
| Fast | 35895.914 | 108 | 204 | 0 | 158.834 | 243.737 | 1653.707 | 134 |

All four routes matched at six checkpoints and 1812, including the ordered ledger, edges, RNG, memories, inspection and WHY. Every twelve-tick restart suffix matched the uninterrupted candidate.
