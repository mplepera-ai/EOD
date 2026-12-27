# Superseded first full correction iteration

This full 600-second normal Profile C run is retained as iteration evidence. It is not the final candidate result. Mean: 1.4088716667 ms. P99: 11.618 ms, exceeding the unchanged 10 ms budget. No dropped ticks. The subsequent clean run was stopped rather than declaring this version successful. The 5,000-tick diagnostic was not run at this point.

The failure led to profiling and a narrower internal validation pass: unchanged human structure is proved identical instead of revalidated, changed needs/intents remain fully checked, and age preflight reads scalar birth ticks without cloning human stores. Final normal/clean results appear at the top-level evidence directories.
