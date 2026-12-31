# Participation by time and household

[Method and findings](verification.md) · [Raw counts](evidence/stats.json) · [Access audit](evidence/access.txt)

Each percentage divides engaged person-seconds by 40 times the window length. Excluding rest keeps the same denominator. The opening uses 1–120 to match the owner probe. The second opening calculation shifts the window one sample earlier to include the initial decisions. “Longest” is uninterrupted idle in seconds clipped to the window. “All idle” counts seconds. “Later” counts observed blocked episodes whose actor engaged again by the end of that window. It excludes episodes already underway when the window begins. See access.txt for a second measure including those and requiring actual food or rest.

## Opening

| Run | Ticks | Engaged | Excl. rest | Mean engaged | Rest seconds | Idle seconds | Mean idle | Peak idle | Longest | Participants | All idle | Later / blocked |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Parent quiet | 1–120 | 9.23% | 8.35% | 3.69 | 42 | 3905 | 32.54 | 40 | 120 | 25 | 44 | 17 / 31 |
| Village quiet | 1–120 | 62.00% | 58.73% | 24.80 | 157 | 901 | 7.51 | 20 | 25 | 40 | 0 | 35 / 39 |
| Parent Rain | 1–120 | 10.96% | 10.02% | 4.38 | 45 | 3705 | 30.88 | 40 | 120 | 27 | 33 | 28 / 41 |
| Village Rain | 1–120 | 62.48% | 59.25% | 24.99 | 155 | 880 | 7.33 | 23 | 35 | 40 | 0 | 37 / 42 |
| Two casts | 1–120 | 61.94% | 58.58% | 24.77 | 161 | 904 | 7.53 | 21 | 25 | 40 | 0 | 38 / 41 |

## 121–600

| Run | Ticks | Engaged | Excl. rest | Mean engaged | Rest seconds | Idle seconds | Mean idle | Peak idle | Longest | Participants | All idle | Later / blocked |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Parent quiet | 121–600 | 8.06% | 7.12% | 3.23 | 180 | 16603 | 34.59 | 40 | 480 | 17 | 220 | 55 / 64 |
| Village quiet | 121–600 | 59.01% | 53.98% | 23.60 | 965 | 3551 | 7.40 | 22 | 37 | 40 | 0 | 223 / 238 |
| Parent Rain | 121–600 | 9.23% | 8.32% | 3.69 | 174 | 16351 | 34.06 | 40 | 480 | 22 | 220 | 59 / 65 |
| Village Rain | 121–600 | 59.11% | 54.05% | 23.65 | 972 | 3842 | 8.00 | 20 | 37 | 40 | 0 | 200 / 209 |
| Two casts | 121–600 | 58.41% | 53.35% | 23.36 | 971 | 3744 | 7.80 | 18 | 48 | 40 | 0 | 218 / 232 |

## 601–1,800

| Run | Ticks | Engaged | Excl. rest | Mean engaged | Rest seconds | Idle seconds | Mean idle | Peak idle | Longest | Participants | All idle | Later / blocked |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Parent quiet | 601–1800 | 8.30% | 7.25% | 3.32 | 501 | 41494 | 34.58 | 40 | 1200 | 12 | 550 | 145 / 150 |
| Village quiet | 601–1800 | 59.66% | 54.58% | 23.86 | 2435 | 9203 | 7.67 | 22 | 36 | 40 | 0 | 523 / 535 |
| Parent Rain | 601–1800 | 9.57% | 8.52% | 3.83 | 504 | 40760 | 33.97 | 40 | 1200 | 14 | 550 | 144 / 154 |
| Village Rain | 601–1800 | 60.72% | 55.62% | 24.29 | 2445 | 9501 | 7.92 | 22 | 36 | 40 | 0 | 458 / 465 |
| Two casts | 601–1800 | 59.55% | 54.41% | 23.82 | 2467 | 9328 | 7.77 | 22 | 36 | 40 | 0 | 524 / 530 |

## Whole run

| Run | Ticks | Engaged | Excl. rest | Mean engaged | Rest seconds | Idle seconds | Mean idle | Peak idle | Longest | Participants | All idle | Later / blocked |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Parent quiet | 1–1800 | 8.30% | 7.29% | 3.32 | 723 | 62002 | 34.45 | 40 | 1800 | 25 | 814 | 238 / 245 |
| Village quiet | 1–1800 | 59.64% | 54.70% | 23.86 | 3557 | 13655 | 7.59 | 22 | 37 | 40 | 0 | 800 / 812 |
| Parent Rain | 1–1800 | 9.57% | 8.57% | 3.83 | 723 | 60816 | 33.79 | 40 | 1800 | 27 | 803 | 248 / 260 |
| Village Rain | 1–1800 | 60.41% | 55.45% | 24.16 | 3572 | 14223 | 7.90 | 23 | 37 | 40 | 0 | 709 / 716 |
| Two casts | 1–1800 | 59.40% | 54.40% | 23.76 | 3599 | 13976 | 7.76 | 22 | 48 | 40 | 0 | 797 / 803 |

## Startup sensitivity

| Run | Ticks | Engaged | Excl. rest | Mean engaged | Rest seconds | Idle seconds | Mean idle | Peak idle | Longest | Participants | All idle | Later / blocked |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Parent quiet | 0–119 | 9.19% | 8.31% | 3.67 | 42 | 3905 | 32.54 | 40 | 120 | 23 | 44 | 17 / 32 |
| Village quiet | 0–119 | 61.65% | 58.38% | 24.66 | 157 | 891 | 7.42 | 20 | 25 | 40 | 0 | 43 / 46 |
| Parent Rain | 0–119 | 10.88% | 9.94% | 4.35 | 45 | 3708 | 30.90 | 40 | 120 | 24 | 33 | 26 / 41 |
| Village Rain | 0–119 | 62.08% | 58.85% | 24.83 | 155 | 870 | 7.25 | 23 | 35 | 40 | 0 | 45 / 47 |
| Two casts | 0–119 | 61.54% | 58.19% | 24.62 | 161 | 894 | 7.45 | 21 | 25 | 40 | 0 | 46 / 48 |

## Opening person-seconds

| Run | Work | Travel | Social | Eating | Rest | Sacred | Waiting | Blocked | Idle | Unknown |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Parent quiet | 6 | 313 | 22 | 60 | 42 | 0 | 70 | 382 | 3905 | 0 |
| Village quiet | 63 | 1407 | 1016 | 333 | 157 | 0 | 388 | 535 | 901 | 0 |
| Parent Rain | 6 | 378 | 22 | 60 | 45 | 15 | 77 | 492 | 3705 | 0 |
| Village Rain | 64 | 1446 | 984 | 338 | 155 | 12 | 385 | 536 | 880 | 0 |
| Two casts | 62 | 1410 | 1016 | 324 | 161 | 0 | 387 | 536 | 904 | 0 |

Zero engagement includes people who wait or are blocked. These seconds need not be all idle.

- **Parent quiet** · All idle at 13–23, 61–71, 85–95, 109–119. Zero engagement at 1, 13–23, 61–71, 73, 85–95, 97, 109–119. Home throughout with no participation · 6, 7, 21, 22, 27, 30, 31, 32, 35, 36, 44, 45, 46, 50, 51.
- **Village quiet** · All idle at none. Zero engagement at none. Home throughout with no participation · none.
- **Parent Rain** · All idle at 13–23, 61–71, 109–119. Zero engagement at 1, 13–23, 61–72, 109–119. Home throughout with no participation · 21, 22, 27, 30, 31, 32, 35, 36, 44, 45, 46, 50, 51.
- **Village Rain** · All idle at none. Zero engagement at none. Home throughout with no participation · none.
- **Two casts** · All idle at none. Zero engagement at none. Home throughout with no participation · none.

## Completed activity by household

People completing the action, counted once per person per completed event. A pair gives two participants, including a report recipient. A group construction gives one per builder. Site IDs 4, 16, 28 and 40 correspond to household IDs 5, 17, 29 and 41. Reservations, pickup alone, unsuccessful work and proposals contribute zero.

| Run | Ticks | House | Ate | Rested | Set table | Met | Shared report | Watered | Tended | Built | Visited focus |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Parent quiet | 1–120 | 5 | 5 | 3 | 0 | 0 | 10 | 1 | 1 | 0 | 0 |
| Parent quiet | 1–120 | 17 | 5 | 3 | 0 | 0 | 8 | 1 | 1 | 0 | 0 |
| Parent quiet | 1–120 | 29 | 5 | 4 | 0 | 0 | 2 | 0 | 0 | 0 | 0 |
| Parent quiet | 1–120 | 41 | 5 | 4 | 0 | 0 | 2 | 0 | 0 | 0 | 0 |
| Village quiet | 1–120 | 5 | 21 | 12 | 3 | 28 | 12 | 1 | 1 | 0 | 0 |
| Village quiet | 1–120 | 17 | 22 | 9 | 4 | 28 | 12 | 1 | 1 | 0 | 0 |
| Village quiet | 1–120 | 29 | 21 | 10 | 4 | 38 | 2 | 0 | 0 | 0 | 0 |
| Village quiet | 1–120 | 41 | 22 | 10 | 4 | 36 | 2 | 0 | 0 | 0 | 0 |
| Parent Rain | 1–120 | 5 | 5 | 3 | 0 | 0 | 12 | 1 | 1 | 3 | 2 |
| Parent Rain | 1–120 | 17 | 5 | 4 | 0 | 0 | 6 | 1 | 1 | 0 | 0 |
| Parent Rain | 1–120 | 29 | 5 | 4 | 0 | 0 | 2 | 0 | 0 | 0 | 0 |
| Parent Rain | 1–120 | 41 | 5 | 4 | 0 | 0 | 2 | 0 | 0 | 0 | 0 |
| Village Rain | 1–120 | 5 | 22 | 10 | 3 | 24 | 14 | 1 | 0 | 3 | 1 |
| Village Rain | 1–120 | 17 | 22 | 11 | 4 | 28 | 6 | 1 | 1 | 0 | 0 |
| Village Rain | 1–120 | 29 | 21 | 11 | 4 | 38 | 2 | 0 | 0 | 0 | 0 |
| Village Rain | 1–120 | 41 | 22 | 10 | 4 | 36 | 2 | 0 | 0 | 0 | 0 |
| Two casts | 1–120 | 5 | 21 | 11 | 3 | 28 | 14 | 1 | 1 | 0 | 0 |
| Two casts | 1–120 | 17 | 20 | 11 | 4 | 28 | 10 | 0 | 0 | 0 | 0 |
| Two casts | 1–120 | 29 | 21 | 11 | 4 | 38 | 2 | 0 | 0 | 0 | 0 |
| Two casts | 1–120 | 41 | 22 | 10 | 4 | 36 | 2 | 0 | 0 | 0 | 0 |
| Parent quiet | 1–1800 | 5 | 73 | 60 | 0 | 0 | 16 | 1 | 1 | 0 | 0 |
| Parent quiet | 1–1800 | 17 | 73 | 60 | 0 | 0 | 10 | 1 | 1 | 0 | 0 |
| Parent quiet | 1–1800 | 29 | 75 | 61 | 0 | 0 | 2 | 0 | 0 | 0 | 0 |
| Parent quiet | 1–1800 | 41 | 74 | 60 | 0 | 0 | 2 | 0 | 0 | 0 | 0 |
| Village quiet | 1–1800 | 5 | 279 | 234 | 43 | 450 | 12 | 1 | 1 | 0 | 0 |
| Village quiet | 1–1800 | 17 | 279 | 235 | 49 | 426 | 12 | 1 | 1 | 0 | 0 |
| Village quiet | 1–1800 | 29 | 279 | 235 | 42 | 444 | 2 | 0 | 0 | 0 | 0 |
| Village quiet | 1–1800 | 41 | 279 | 234 | 48 | 450 | 2 | 0 | 0 | 0 | 0 |
| Parent Rain | 1–1800 | 5 | 74 | 61 | 0 | 0 | 22 | 1 | 1 | 3 | 72 |
| Parent Rain | 1–1800 | 17 | 74 | 60 | 0 | 0 | 10 | 1 | 1 | 0 | 0 |
| Parent Rain | 1–1800 | 29 | 73 | 60 | 0 | 0 | 2 | 0 | 0 | 0 | 0 |
| Parent Rain | 1–1800 | 41 | 74 | 60 | 0 | 0 | 2 | 0 | 0 | 0 | 0 |
| Village Rain | 1–1800 | 5 | 279 | 235 | 42 | 440 | 16 | 1 | 0 | 3 | 71 |
| Village Rain | 1–1800 | 17 | 279 | 236 | 47 | 400 | 12 | 1 | 1 | 0 | 0 |
| Village Rain | 1–1800 | 29 | 279 | 235 | 46 | 454 | 2 | 0 | 0 | 0 | 0 |
| Village Rain | 1–1800 | 41 | 279 | 234 | 49 | 440 | 2 | 0 | 0 | 0 | 0 |
| Two casts | 1–1800 | 5 | 280 | 236 | 45 | 430 | 16 | 1 | 1 | 0 | 0 |
| Two casts | 1–1800 | 17 | 279 | 236 | 48 | 416 | 18 | 0 | 0 | 0 | 0 |
| Two casts | 1–1800 | 29 | 279 | 234 | 45 | 454 | 2 | 0 | 0 | 0 | 0 |
| Two casts | 1–1800 | 41 | 279 | 234 | 48 | 444 | 2 | 0 | 0 | 0 | 0 |
