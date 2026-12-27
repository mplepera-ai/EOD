# Phase 0B.3 data and timing evidence

Both runs pass 37 groups / 2,728 assertions; all 31 prior group counts are unchanged.

| Measurement | Normal | Clean export |
|---|---:|---:|
| 40-villager creation (us) | 79,351 | 85,574 |
| Standard 30-day advance (us) | 1,607,749 | 1,578,229 |
| Standard meaning transaction (us) | 82,503 | 79,223 |
| Standard save (us) | 512,687 | 535,971 |
| Standard load (us) | 282,983 | 290,217 |
| Standard save (bytes) | 368,780 | 368,780 |
| Standard events | 485 | 485 |
| 100-villager 30-day advance (us) | 4,227,606 | 4,237,403 |
| Stress meaning transaction (us) | 223,914 | 219,231 |
| Stress save (bytes) | 928,296 | 928,296 |
| Stress events | 1,211 | 1,211 |

Standard material digest: `8a69a628e30f55636ea9ff905aff5003103b48d2c21151ee9cccc67d7c92812b`

Stress material digest: `505f282ab18e023eda29be7682abebadcafbdd313ef190e8b2dbae5887e30bd5`

Normal and clean-export digests match. Standard: 40 villagers/12 households/12 explicit candidates/9 actual observers. Stress: 100 villagers/25 households/30 candidates/24 actual observers. Both run 30 simulated days before the bounded anomaly. Standard <2 MB warning/<5 MB hard; stress <5 MB warning/<10 MB hard. Limits, retention and evidence were not relaxed. Host timings are diagnostic, not capacity claims.
