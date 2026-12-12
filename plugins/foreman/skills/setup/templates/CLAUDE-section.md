## How work is run

This project runs the foreman process (the `foreman` plugin). `docs/PIPELINE.md` holds the project's settings and
its own rules; the plugin's `process` skill holds the shared rules. Each bullet below that has two forms is marked
with the start it is for, `light` or `full`; setup keeps the one that matches the project's "Start" setting and
deletes the other and its marks. In short:

- (light) State lives in the repository: the "Queue" section of `docs/PIPELINE.md` (read it first), each order's
  status line and `docs/work-orders/`. Only the main session edits the queue.
- (full) State lives in the repository: `docs/PROGRESS.json` (read it first), `docs/LOG.md`, `docs/work-orders/` and
  `docs/reports/`. Only the main session edits `docs/PROGRESS.json`.
- The main session plans, writes the work orders, reads every diff and CI's run on its head commit, looks at what
  a change produces, merges locally and keeps the records.
- (light) Builders (`foreman:builder`) carry out one order each, on a branch of their own, with the model named when
  they are started. The reader (`foreman:reader`) reads each order before it is sent.
- (full) Builders (`foreman:builder`) carry out one order each, on a branch of their own, with the model named when
  they are started. Readers, reviewers, skeptics, inspectors and the adviser are the other `foreman:` roles.
- (light) The skills are `/foreman:order`, `/foreman:send`, `/foreman:review` and `/foreman:land`.
- (full) The skills are `/foreman:order`, `/foreman:send`, `/foreman:review`, `/foreman:land`, `/foreman:checkin` and
  `/foreman:handoff`.
- No agent's opinion counts as evidence that a result is good.
