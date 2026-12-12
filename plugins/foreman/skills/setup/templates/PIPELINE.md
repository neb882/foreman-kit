# How work is run

This project runs the foreman process. The plugin's `process` skill holds the shared rules, its roles are the
`foreman:` agents, and its skills (`/foreman:order`, `send`, `review`, `land`, `checkin`, `handoff`) say how each
step is done. This file holds the project's settings, which the skills read, and the rules and lessons that are
the project's own. Each rule gives its reason in brackets, so that it can be dropped once the reason no longer
holds.

## Project settings

| Setting | Value |
|---|---|
| Main branch | `main` |
| Start | `light` or `full` |
| Models | the role files', or `<role>: <alias>` for each role that differs |
| Quick checks | `<the command a builder runs before a commit>` |
| Whole suite | `<the command>`, or CI only |
| CI | `<the workflow whose conclusion counts>`; a documents-only push runs `<what>` |
| After a push to main | `<the deploy run to read and the address to open>`, or nothing |
| Order ids | `<PREFIX>` for `<what>` |
| Builders at once | `<number>` |
| Usage limits | nothing new starts past `<percent>` of the week; work stops at `<percent>` |
| May land unattended | may land: `<list>`; waits for the owner: `<list>`; never: a force push, a deleted branch, usage credits |
| Forbidden content | `<what a diff is scanned for before a push>` |
| Look check | `<what a person must look at before a merge>`, or none |
| Commit trailer | the session's own, or `<the lines>` |

## Queue

A full start keeps these in `docs/PROGRESS.json` and has no such section.

| Order | What it does | Status |
|---|---|---|
| `<ID>` | `<what it does>` | `<written, in flight, held or merged>` |

Waiting for the owner:

- `<question or decision>`

## The project's own rules

Rules that only make sense with this project's detail: the look check's detail, safety counts and guards,
recorded reference outputs, heavy jobs, CI's shape, the privacy scan, the worker on the owner's computer,
measurements and bars, releases. Each with its reason in brackets.

- `<rule>` [`<reason>`]

## The owner's decisions on the process

Dated decisions that narrow or lift a kit rule for this project.

- `<YYYY-MM-DD>`: `<what>` [`<why>`]

## The project's own lessons

| What went wrong | The rule that came of it |
|---|---|
| `<what happened, with its date>` | `<the rule>` |
