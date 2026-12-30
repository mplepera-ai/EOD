# First timber

[Watch the 19-second run](first-timber.mp4) · [Open the ten receipts](test-timber.txt) · [Reproduce the run](../HANDOFF.md)

Follow the two logs with gold and cream bands. Forester 201 walks to tree 301 and makes three cuts. Carrier 202 reserves two logs, picks them up at the stump and unloads them at plot 501. The teal-banded log stays behind. The plot still needs four timber. This is the first delivery only.

![Carrier 202 has two logs. A third log is beside the stump and the cottage plot is still empty.](carrying.png)

## How the load moves

These are the balances **after** each receipt. The reservation counts logs already at the source. Only loose, carried and delivered units are physical stock in B1.

| Tick | Receipt | What happened | At source | Of those reserved | Carried | At plot |
| ---: | ---: | --- | ---: | ---: | ---: | ---: |
| 1 | 01 | Forester 201 claimed the standing tree | 0 | 0 | 0 | 0 |
| 11 | 02 | Forester reached the trunk | 0 | 0 | 0 | 0 |
| 12–13 | 03–04 | First two cuts | 0 | 0 | 0 | 0 |
| 14 | 05 | Third cut released three logs | 3 | 0 | 0 | 0 |
| 15 | 06 | Carrier 202 claimed logs 301-1 and 301-2 | 3 | 2 | 0 | 0 |
| 24 | 07 | Carrier reached the stump | 3 | 2 | 0 | 0 |
| 25 | 08 | Carrier picked up both logs | 1 | 0 | 2 | 0 |
| 32 | 09 | Carrier reached the plot with the load | 1 | 0 | 2 | 0 |
| 33 | 10 | Carrier unloaded both logs | 1 | 0 | 0 | 2 |

Tree 302 remains in view. Tree 303 is at 33 m, outside the camera. The tests compare both full records with their initial values at every tick. No timber is installed or lost. Cancelling before pickup frees the reservation. Cancelling after pickup leaves the two logs with the carrier. Both cancellation cases stop the B1 experiment.

## Check the evidence

- [Focused transcript](test-timber.txt) contains the final balance and the original ordered event records. Each line beginning with `RECEIPT ` contains one JSON object after that prefix. The parent of receipt 10 is the carrier's arrival, receipt 09. Follow the parents back to receipt 05 to find the source of the load.
- [Parent suite](parent-suite.txt) and [prototype suite](prototype-suite.txt) preserve the inherited benchmark launcher failure. [Startup comparison](startup.txt) covers the default launcher and the separate Village Life scene.
- [Capture log](capture.txt) records the renderer and frame count. [SHA-256 manifest](checksums.sha256) covers the game inputs in this lane and the evidence. Run `sha256sum -c notes/parallel/building/B1/checksums.sha256` from the repository root.

For owner review, watch without pausing first. Can you tell which worker did the cutting, when the load changed hands and how much timber the plot still needs?
