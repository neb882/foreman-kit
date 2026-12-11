## How work is run

This project runs the foreman process (the `foreman` plugin). `docs/PIPELINE.md` holds the project's settings and
its own rules; the plugin's `process` skill holds the shared rules. In short:

- State lives in the repository: `docs/PROGRESS.json` (read it first), `docs/LOG.md`, `docs/work-orders/` and
  `docs/reports/`. Only the main session edits `docs/PROGRESS.json`.
- The main session plans, writes the work orders, reads every diff and CI's run on its head commit, looks at what
  a change produces, merges locally and keeps the records.
- Builders (`foreman:builder`) carry out one order each, on a branch of their own, with the model named when they
  are started. Readers, reviewers, skeptics, inspectors and the adviser are the other `foreman:` roles.
- The skills are `/foreman:order`, `/foreman:send`, `/foreman:review`, `/foreman:land`, `/foreman:checkin` and
  `/foreman:handoff`.
- No agent's opinion counts as evidence that a result is good.
