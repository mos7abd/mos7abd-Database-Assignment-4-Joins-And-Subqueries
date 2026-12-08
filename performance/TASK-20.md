# Task 20 — Two Developers, One Report

## 1. Objective

Compare two equivalent SQL queries that return each student who has at least one enrollment. Both queries return each student only once and sort the results by `StudentNumber` and `Id`.

- **Developer A:** Uses `INNER JOIN` with `DISTINCT`.
- **Developer B:** Uses a correlated `EXISTS` subquery.

Both queries returned **419,597 rows** during the initial comparison.

## 2. Query Execution Plans

The Actual Execution Plan screenshots show similar execution strategies for both queries.

The observed operators include:

- Index Scan on `StudentProfiles`
- Parallelism / Repartition Streams
- Hash Match — Inner Join
- Bitmap Create
- Hash Match — Aggregate
- Sort
- Parallelism — Gather Streams

Developer A uses `DISTINCT` to eliminate duplicate students produced by the join. Developer B uses `EXISTS` to check whether a matching enrollment exists.

The saved Actual Execution Plan screenshots are:

- `01-dev-a-actual-plan.png`
- `02-dev-b-actual-plan.png`

## 3. Initial STATISTICS IO and TIME Results

These are the initial diagnostic measurements, separate from the five-run benchmark.

### Developer A

| Metric | Value |
|---|---:|
| Rows returned | 419,597 |
| CPU Time | 4,124 ms |
| Elapsed Time | 3,097 ms |
| Enrollments logical reads | 18,541 |
| StudentProfiles logical reads | 2,343 |
| Workfile logical reads | 320 |
| Worktable logical reads | 0 |

### Developer B

| Metric | Value |
|---|---:|
| Rows returned | 419,597 |
| CPU Time | 4,173 ms |
| Elapsed Time | 2,464 ms |
| Enrollments logical reads | 18,541 |
| StudentProfiles logical reads | 2,343 |
| Workfile logical reads | 320 |
| Worktable logical reads | 0 |

Both queries accessed the same number of logical pages for the two main tables in these initial measurements.

The saved STATISTICS IO and TIME screenshots are:

- `03-dev-a-statistics-io-time.png`
- `04-dev-b-statistics-io-time.png`

## 4. Five-Run Benchmark

One warm-up execution was performed for each query and excluded from the benchmark.

All measurements below are in milliseconds.

| Run | A CPU | A Elapsed | B CPU | B Elapsed |
|---:|---:|---:|---:|---:|
| 1 | 4,481 | 2,645 | 4,126 | 2,451 |
| 2 | 4,236 | 2,348 | 4,376 | 2,398 |
| 3 | 4,377 | 2,545 | 4,407 | 3,373 |
| 4 | 4,469 | 2,734 | 4,434 | 2,394 |
| 5 | 4,439 | 2,318 | 4,264 | 2,380 |
| **Average** | **4,400.4** | **2,518.0** | **4,321.4** | **2,599.2** |

## 5. Performance Comparison

| Metric | Developer A Average | Developer B Average | Better Result |
|---|---:|---:|---|
| CPU Time | 4,400.4 ms | 4,321.4 ms | Developer B |
| Elapsed Time | 2,518.0 ms | 2,599.2 ms | Developer A |

Developer B achieved an average CPU time approximately 79 ms lower than Developer A.

Developer A achieved an average elapsed time approximately 81.2 ms lower than Developer B.

Developer B had a noticeably higher elapsed time in Run 3 (3,373 ms), which affected its average elapsed time.

## 6. Conclusion

Both queries produced the same result set and showed similar execution-plan strategies.

Developer B had a slightly lower average CPU time, while Developer A had a lower average elapsed time across the five measured runs.

Therefore, neither query was consistently faster across both performance metrics. The measured differences were relatively small, and the results show that query performance should be evaluated using multiple executions and more than one metric.

## 7. Evidence

The following screenshots are included in `performance/screenshots/`:

1. `01-dev-a-actual-plan.png`
2. `02-dev-b-actual-plan.png`
3. `03-dev-a-statistics-io-time.png`
4. `04-dev-b-statistics-io-time.png`
5. `05-five-runs-results.png`