# 2026-11-24 | claude | rea | validation-jobs-stuck-pending

## Task
Owner: on the intranet demo site, 15,298 whole-tree validation jobs were posted from 15:00 for the
August declarations; from one job on, everything stays `Pending`. How to investigate?

## Done
- Read the kernel's worker at `demo@623250f` (read-only; `git fetch` showed nothing newer): one
  serial worker, a recovery worker that resets a 600 s-old `Processing` job to `Pending` without
  cancelling the run, no Oracle command timeout, results flushed every 50,000 rows, the per-job
  log lines. Written to validation-job-api › The worker; index hook.
- Predicted from the screenshots that the first stuck job is the one still running; the owner's
  log of `nhi-claimvalidator-etl-demo` confirmed it: `LockTimeout` at 07:13:02Z, then four
  50,000-row flushes up to 07:59:29Z. Slow (about 59 rows/s), not hung. Advice given: do not
  restart or add a container mid-job; size the batch in Oracle for an ETA; watch memory.
- A colleague read the recovery as an endless loop; the code recovers a job once (it is `Pending`
  after) and the log agrees: one `Processing → Pending`, one `Pending → Processing` for the job.

## Decisions & pitfalls
- mongo-express prints a collapsed object as `{2 items}`: the history has three entries, not four.
  Reading it as four sends one looking for a double transition that is not there.
- EF writes the document's keys alphabetically, so the blank columns between `CreatedAt` and `0`
  are `ErrorMessage`, `LockedAt`, `LockedBy`, and `0` is `RetryCount` — that is what tells a
  recovery from a failure in a screenshot.
- `claim_results` is a poor progress probe: nothing is written before 50,000 rows or the job's end.
- One screenshot showed the test VM's login in clear; it is in no file here.
- Wrong container named at first: the `docker ps` picture had no header row (cut off at the top)
  and its ETL container, three weeks old, predates the code that wrote the day's documents; its
  log was empty for the afternoon. Check a container's age against the store before naming it.

## TODO
- Owner: whether the kernel team gets a request (lock timeout against a long job, recovery that
  marks a running job `Pending`, one worker for 15,298 batches, SQL text kept per job) — a plan
  then; none opened, the question asked was how to investigate.
