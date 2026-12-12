---
name: setup
description: Set a project up for the foreman process, light or full, or list what would change in a project that already has a hand-written process. Writes only what is missing - a light start is docs/PIPELINE.md with its "Project settings" table and "Queue", the work-order template and a "How work is run" section for CLAUDE.md; a full start adds docs/PROGRESS.json, docs/LOG.md and a progress check. Use once per project, when a skill finds the settings table missing, or to move a light project to the full start.
argument-hint: "[light | full]"
---

# Setting a project up

The templates are in `${CLAUDE_SKILL_DIR}/templates/`. This skill writes only what the project lacks, and never
overwrites a file that exists.

The argument is `light` or `full`. With none, ask the user once which they want, in these words:

- `light`: orders, a queue in `docs/PIPELINE.md`, a builder and a reader. Enough for one builder at a time.
- `full`: the progress file, the log and report files as well. Needed for unattended runs, builders side by
  side and handing over to a new session.

## 1. Read the project first

- `CLAUDE.md`, `README.md`, and any `docs/PIPELINE.md`, `docs/PROGRESS.json`, `docs/LOG.md`, `docs/work-orders/`
  and `docs/reports/`.
- `.claude/agents/`: role files the project already has.
- The CI workflows (`.github/workflows/`), and the files that name the test commands (a package file, a
  `Makefile`, the commands section of `CLAUDE.md`).
- `git branch -a` for the main branch, and `git log -5` for the commit trailer in use.

## 2. A light project that asks for `full`

A `docs/PIPELINE.md` whose settings table has "Start" set to `light` is the kit's own. Write each missing file of
step 4 below (`docs/PROGRESS.json`, `docs/LOG.md`, `docs/reports/`, `tools/check_progress.py`), move the "Queue"
section's rows into `docs/PROGRESS.json` (`in_flight`, `next` and what waits for the owner), delete the "Queue"
section and set "Start" to `full`. Read the new `docs/PROGRESS.json` back and see every row there before the
"Queue" section is deleted. Then, in `CLAUDE.md`'s "How work is run" section, put the full forms of the bullets
in place of the light ones, and touch nothing else in that file. In this part, and only here, the skill edits
files that exist: the "Start" row and the "Queue" section of `docs/PIPELINE.md`, and those bullets.

## 3. A project that already has its own process

If the project has its own hand-written `docs/PIPELINE.md` or role files, change nothing yet. List for the main
session's user:

- **Sections the kit now covers** and that could be cut: for each section of `docs/PIPELINE.md` and `CLAUDE.md`,
  the kit file that holds the same rule (the process skill, a reference file, a role or a skill), and any
  difference between the two wordings.
- **Role files that could go:** each file in `.claude/agents/` and the `foreman:` role that does its job, with what
  the project's file says that the kit's does not.
- **What must stay:** the rules that only make sense with the project's own detail (the process skill's
  `reference/project-file.md`, "What belongs in the project's own file"), and every dated decision of the owner.
- **The settings table** as it would read, filled from the project's files, with each value's source.

Make the changes only when the user says which.

## 4. A project without one

For `light`, write `docs/PIPELINE.md` with "Start" set to `light` and its "Queue" section,
`docs/work-orders/TEMPLATE.md` and the `CLAUDE.md` section (items 1, 4 and 7 below, with the light forms of the
section's bullets). For `full`, write each missing file, in this order, with "Start" set to `full` and no "Queue"
section:

1. **`docs/PIPELINE.md`** from `templates/PIPELINE.md`. Fill each setting by reading the project (step 1). For
   what cannot be read (the usage limits, what may land unattended, the look check, the builders at once), ask
   the main session's user once, in one message with all the questions, and write the answers in. Keep a
   setting's row with "ask the owner" when no answer comes. "Start" is the argument; "Models" is "the role files'"
   unless the user names others. Under "The project's own rules" write only rules the project's files already
   give, each with the reason given there, and none where they give none.
2. **`docs/PROGRESS.json`** from `templates/PROGRESS.json`. Set `updated` and `about`, then delete every example
   entry, keeping each key with an empty list.
3. **`docs/LOG.md`** from `templates/LOG.md`, with today's header and one line saying the process was set up. Read
   the time from the clock.
4. **`docs/work-orders/TEMPLATE.md`** from `templates/work-order.md`, with the project's order prefix in the
   example id.
5. **`docs/reports/`**, empty, if missing; `templates/report.md` is the shape a report takes, for the main session
   to point builders at.
6. **`tools/check_progress.py`** from `templates/check_progress.py` (or the folder the project keeps its tools in).
   Run it: `python3 tools/check_progress.py`. Add it to the project's quick checks and to CI, so that the
   progress file's shape is held by a check and not by a written rule. [A rule that must hold every time lives in
   the project's tests or CI, not in settings, which a cloud session may not load.]
7. **A "How work is run" section in `CLAUDE.md`** from `templates/CLAUDE-section.md`, if it has none. A bullet
   with two forms is marked `(light)` or `(full)`: keep the form for the project's start, and remove the marks
   and the other start's bullets.

## 5. Check and report

- Where `tools/check_progress.py` was written, run `python3 tools/check_progress.py` and give its line.
- Scan what you wrote for the project's "Forbidden content" and for personal details: no names, emails, user
  names, computer names or home-folder paths.
- Tell the user, in a short list, each file written, each setting filled and where its value came from, and each
  setting still waiting for the owner.
- Commit by path only when the user says so, with the project's trailer lines.
