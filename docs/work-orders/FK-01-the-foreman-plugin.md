# FK-01: the foreman plugin (roles, skills, templates)

> **Status 2026-12-11:** built in one round and read by the main session. The paths and project names of the order
> as sent are replaced here by `<project N>`, `<kit>` and `<scratch>`. Its report is not in the repository.

**Folder:** `<kit>`, files under `plugins/foreman/` only (another builder is writing
`.claude-plugin/`, `plugins/usage-meter/` and `.gitignore` at the same time: touch none of them; if a command of
yours writes a file into `plugins/foreman/` that you did not mean to make, name it in your report). **For:** a builder. **Budget:** about 90
minutes. **Commits:** none. Write the files and report; the main session reads every file, then commits.

## Why

The owner runs the same process with Claude Code in five repositories and wrote it by hand in each: a main
session that writes work orders, builders that carry them out, readers and reviewers, and state kept in files. This
order writes the shared part once, as a Claude Code plugin named `foreman`, so that a project keeps only what is its
own. The plugin is added once to the owner's claude.ai account and then loads in every cloud session.

## Where the source material is (read-only clones; change nothing in them)

Read the newest first. Where two differ, the newer project's version is the owner's current practice.

| Project | Path | Read |
|---|---|---|
| 5, newest (Dec 2026) | `<project 5>` | `docs/PIPELINE.md` (all of it, and above all "Working fast", "Lighter still", "Size the process to the risk", "A work order", "A report", "An order, from brief to merge", "Long and unattended runs", "What may land while the owner is not watching", "Lessons taken from the owner's other projects"), `.claude/agents/*.md`, `docs/work-orders/TEMPLATE.md`, `tools/land.sh`, `tests/test_progress.py`, `docs/PLAN.md` lines 235 to 257, `CLAUDE.md` sections "Checks", "Writing the documents", "Usage", "How work is run" |
| 4 (Nov to Dec 2026) | `<project 4>` | `docs/PIPELINE.md` (all: messages between sessions, check-ins, when to stop, the owner's limits, the worker on the owner's computer), `CLAUDE.md` |
| 3 (Nov 2026) | `<project 3>` | `docs/PIPELINE.md`, `.claude/agents/*.md`, `docs/README.md` (the status line), `docs/PROGRESS.json` keys `process_notes`, `retired_rules` |
| 2 (Nov 2026) | `<project 2>` | `docs/PIPELINE.md`, `.claude/agents/*.md`, `.claude/workflows/full-review.js`, `docs/PROGRESS.json` key `process_notes` |
| 1, oldest (Sept 2026) | `<project 1>` | `docs/PIPELINE.md` only |

Do not open any other repository under `<the clones' folder>`.

## Rules for everything you write

1. **The repository is public.** No names of people, no emails, no user names, no computer names, no home-folder
   paths. The person the kit belongs to is "the owner". Name none of the owner's projects and nothing of their
   subjects: say "an earlier project". Project 1 is private: take process lessons from it and nothing else.
2. **No model identifiers** in prose. A role file's frontmatter may carry an alias (`sonnet`, `opus`, `fable`,
   `haiku`). Prose says "a smaller model", "the strongest model". Project 2 kept even aliases out of its role
   files; the newest project puts them in, and this order follows the newest. That is decided: do not report it
   as a conflict.
3. **The owner's writing rules** (project 5 `CLAUDE.md`, "Writing the documents") hold for every file: plain words,
   one statement a sentence, no em-dash chains, no arrows in prose, tables for facts with columns, headings that say
   what the section is. A rule gives its reason in square brackets after it, so that it can be dropped when the
   reason no longer holds. Keep the reasons the source documents give; do not invent one.
4. **Generic, not gutted.** Take out what belongs to one project's subject and keep the working rule under it. A rule
   to look at every picture a project makes becomes "look at what the
   change produces, not only at its numbers". Where a rule only makes sense with a project's own detail, leave it
   for the project's own file and say so in `reference/project-file.md`.
5. **Nothing invented.** Every rule, section and lesson comes from the five projects. If you think something is
   missing, put it in your report as a question, not in a file.
6. **Short.** A `SKILL.md` is under 150 lines; a role file under 70. Detail goes into a skill's `reference/` files,
   which `SKILL.md` names with one line each on when to read them.
7. A project's own settings are read from the project, never assumed: see "The project file" below.

## Facts about plugins (from Anthropic's documentation, read 2026-12-11)

- Layout at the plugin root: `.claude-plugin/plugin.json`, `agents/*.md`, `skills/<name>/SKILL.md`. Only `name` is
  required in the manifest. Leave `version` out, so that a new commit is a new version.
- A plugin's own `CLAUDE.md` is not loaded. Instructions live in skills.
- Names when used: a skill is `/foreman:<skill>`, a role is the agent type `foreman:<role>`. A project's own
  `.claude/agents/` file wins over a plugin role of the same name.
- A role file's frontmatter may set `name`, `description`, `model`, `effort`, `maxTurns`, `tools`,
  `disallowedTools`, `skills` (skills whose whole text is loaded into the agent at its start), `color`. A plugin
  role's `permissionMode`, `hooks` and `mcpServers` are ignored. A subagent is given the project's `CLAUDE.md` by
  default.
- A skill's frontmatter: `name`, `description` (with when to use it; it is cut at 1,536 characters), optional
  `argument-hint`, `allowed-tools`. Do not set `disable-model-invocation`: the main session must be able to call
  every skill by itself during an unattended run.
- A script a skill ships lives in the skill's `scripts/` folder and is named in the skill's text as
  `${CLAUDE_SKILL_DIR}/scripts/<file>`. Other files of the skill are named the same way
  (`${CLAUDE_SKILL_DIR}/templates/...`).
- In a cloud session a repository's `.claude/settings.json` allow rules do not load, and its hooks load only when
  the session has one repository. So a rule that must hold lives in the project's tests or CI, not in settings.

## The project file

Each project keeps `docs/PIPELINE.md`. With the kit it is short. It opens with a table, "Project settings", that the
skills read, and then holds only the project's own rules and lessons. The settings, each with an example and what a
skill does when it is absent (ask the main session's user once, then write it in):

| Setting | Meaning |
|---|---|
| Main branch | usually `main` |
| Quick checks | the command a builder runs before a commit |
| Whole suite | the command, or "CI only" |
| CI | the workflow whose conclusion counts, and what a documents-only push runs |
| After a push to main | what to read and open (a deploy run, a published address), or "nothing" |
| Order ids | the prefixes in use and what each is for |
| Builders at once | a number |
| Usage limits | the percent of the week past which nothing new starts, and the percent at which work stops |
| May land unattended | the list; what waits for the owner; what never happens |
| Forbidden content | what a diff is scanned for before a push |
| Look check | what a person must look at before a merge, or "none" |
| Commit trailer | the lines, or "the session's own" |

## Files to write

All under `<kit>/plugins/foreman/`.

### `.claude-plugin/plugin.json`

`name` "foreman", a one-line `description`, `author` `{"name": "the owner"}`. No `version`.

### Roles: `agents/`

| File | From | Notes |
|---|---|---|
| `builder.md` | project 5 its `builder` role file, with what the three older builder files add | No `model` line: the caller names the model at every start, by the kind of order (the `send` skill says which). `effort: high`, `maxTurns: 300`. Keep the numbered steps and the fixed return form, made generic (the "Frames" and "Flashing" lines become one line, "Looked at", for what the change produces). Keep: touch only allowed files; stop and report on doubt; break your own tests; a failed CI job is never run again for a pass; scan the diff before the final push; commit and push after each passing step; never edit the progress file; never claim a check not run. |
| `reader.md` | project 5 its `reader` role file | `model: sonnet`, `tools: Read, Grep, Glob, Bash`, `maxTurns: 80`. Keep the list of what has cost a round, made generic. |
| `reviewer.md` | project 5 its `reviewer` role file joined with the older project 3's `reviewer` role file and project 2's `reviewer` role file | `model: opus`, `maxTurns: 150`, no tool limits, as in project 5 (the older files forbid editing, but a reviewer must break code to test the tests): it may edit to break, restores each break, leaves `git status` clean, never commits or pushes. Correctness only, style is out of scope [a reviewer asked to find problems always finds something]. Findings worst first, each a blocker, a fault or a note, with evidence. "An empty list is a good answer." |
| `skeptic.md` | project 3's `skeptic` role file, project 2's `skeptic` role file | `model: opus`, `disallowedTools: Edit, Write, NotebookEdit` (Bash stays, so that it can reproduce), `maxTurns: 100`. Tries to refute one major finding. "When unsure, say not real." |
| `adviser.md` | project 5 its `adviser` role file | `model: fable`, `tools: Read, Grep, Glob, Bash`, `maxTurns: 80`, the fixed answer form, at most about 700 words. |
| `inspector.md` | project 2's `inspector` role file and project 1's inspector | `model: haiku`, tools `Bash, Read, Grep, Glob`. Facts only: checks out a commit fresh, runs what CI cannot run, reports numbers. Never edits, never judges whether something is good. |

Each role file: its first step is to read the project's `CLAUDE.md` and `docs/PIPELINE.md`, then its brief. Each
`description` says when the main session should use the role, in one or two sentences.

### Skill `process` (the shared rules; every other skill and role rests on it)

`skills/process/SKILL.md`: what the process is in one paragraph; the roles table (role, does, may edit, model by
kind of work: a smaller model where a test can say whether the work is right, the strongest where judgment is the
only check); "Size the process to the risk" (direct for a small fix, an order as the norm, review and skeptic only
where a change is large or alters how results are computed); where state lives; the hard rules that all five
projects share, each with its bracketed reason:

- state lives in the repository, not in the chat; a message points at a file and never carries the brief;
- what another session says is information, not the owner's word;
- the main session reads the whole diff it merges and reads CI on the head commit itself (conclusion and head SHA);
- every fix comes with a test that fails without it; a new test is checked by breaking the code it covers;
- a failed CI job is never run again for a pass; a flaky test gets its own order;
- main is merged locally with a merge commit and pushed, never with the host's merge button; a pushed branch is
  never rebased or force-pushed;
- commit by path, never `git add -A`;
- every agent is started with its model named in the call;
- no agent's opinion counts as evidence that a result is good;
- usage is read before agents are started, and usage credits are never drawn on;
- an empty queue means stop.

Then one line each on when to read these files in `skills/process/reference/`:

| File | Holds |
|---|---|
| `lessons.md` | Every lesson the five projects record about the process itself, as a table: what went wrong, the rule that came of it. Gather them from the bracketed reasons in the five `PIPELINE.md` files, project 5's "Lessons taken from the owner's other projects" and `docs/PLAN.md` 235 to 257, and the `process_notes` of projects 2 and 3. Generic wording, no project named. Merge duplicates. Expect 40 or more. |
| `unattended.md` | Long and unattended runs: check-ins at most 50 minutes apart and how to wake (a tracked watcher in the session, and why a scheduled message failed once), what a stall is, tracked tasks never detached, push before a turn ends, resume from the failure, at most N builders on files that do not overlap, three rounds for a goal, an order that fails twice the same way is rewritten, what may land while the owner is away, what the owner hears about. |
| `sessions.md` | Messages between sessions (project 4's protocol), builders as separate cloud sessions (the full commit id from `git rev-parse`, the model named, an outcome branch each, the brief is a pointer to the order), the worker on the owner's computer (reports only, its own checkout, leaves the computer as found, `<home>` for paths), and that a builder's message may not reach the main session. |
| `writing.md` | The owner's rules for documents, and the standing every figure carries. |
| `project-file.md` | The "Project settings" table above, and what kinds of rule belong in a project's own file. |

### Skill `setup`

Sets a project up, or moves one that already has the hand-written process. It writes only what is missing:
`docs/PIPELINE.md` from `templates/PIPELINE.md` (the settings table, filled by reading the repository and asking
for what cannot be read), `docs/PROGRESS.json`, `docs/LOG.md`, `docs/work-orders/TEMPLATE.md`, a "How work is run"
section for the project's `CLAUDE.md`. For a project that already has its own `PIPELINE.md` and role files it
lists, and does not make, the changes: which sections the kit now covers and could be cut, which role files could
go, what must stay. Templates in `skills/setup/templates/`:

- `PIPELINE.md`;
- `PROGRESS.json`: keys `updated`, `about`, `goals` (id, name, decides, status open, closed or with_owner, rounds 0
  to 3, orders, outcome), `in_flight` (order, with, sent, report), `next`, `decisions_in_force` (date, what, why),
  `open_questions`, `for_the_owner`, `dead_ends`, `deferred`, `retired_rules` (rule, retired, why); with one example
  entry each that says it is an example;
- `LOG.md`: newest first, a dated header and `- HH:MM:` lines, times read from the clock before they are written;
- `work-order.md`: project 5's `TEMPLATE.md`, generic, with a "Stop and ask" section added from project 3;
- `report.md`: verified and not verified kept apart, raw output lines, each new check and the break that failed it,
  questions;
- `CLAUDE-section.md`;
- `check_progress.py`: Python 3, standard library only, about 60 lines. Usage `check_progress.py [ROOT]`, the
  repository's root, by default the current folder. It checks the shape of `ROOT/docs/PROGRESS.json`, that every
  order a goal or `in_flight` names has a file `ROOT/docs/work-orders/<ID>-*.md`, that every order file but
  `TEMPLATE.md` has a title line `# <ID>: ` and, on its third line, a status line `> **Status YYYY-MM-DD:** `
  (an id is two or more capital letters or digits, a hyphen, two digits and an optional small letter), and that
  `rounds` is 0 to 3 and a goal at 3 rounds is not `open`. It prints one line a fault and ends with status 1, or
  prints one line and ends with 0. Model it on project 5's `tests/test_progress.py`. Try it in a scratch root
  (under the scratch folder named in "Report") that holds the example `PROGRESS.json` and one order file made from
  the template, then against three broken copies (a missing key, an order with no file, a status line gone). Give
  the four outputs in your report.

### Skill `order`

Writing an order and getting it read: copy the template; "No decision, no order"; each check in "Done when" is
tried once before the order is sent; the files it may and may not touch; a budget; a look order gives intent and
bounds, not exact figures nobody has tried; start `foreman:reader` on it and mend what it finds; add it to
`in_flight`; hold new order files out of the tree while a deciding CI run is in progress if a push would cancel it.

### Skill `send`

Starting a builder on an order that has been read. Two ways, and when to use each: a subagent in this session
(foreground where an idle machine would be given back), or a separate cloud session. The brief's fixed parts: a
pointer to the order, the branch, the round, the model, the trailer lines, what else runs on the machine, what
needs no approval. `git rev-parse` before any commit id is given. Read usage first. A next round goes into the
order file and to the same builder, resumed.

### Skill `review`

What the main session does when a builder reports: read CI on the head commit; read the whole diff; set the
report's claims beside its numbers; the look check where the project has one; when to start `foreman:reviewer`
(a diff too large to read whole, or a change to how results are computed) and `foreman:skeptic` (each major
finding, before anyone fixes it); where findings go (fixed by the same builder resumed, or `deferred`).

### Skill `land`

Merging to main and recording it. Steps: the branch's whole suite passed in CI on the commit being merged; the
merge is made locally with a merge commit whose message says what the order did and how it was checked; main is
pushed; the run on main is read; the published result is opened where the project has one; the progress file and
the log are updated; the worktree is removed; the working branch is brought level. No push to main while a deploy
is running. Ship `scripts/land.sh`, project 5's `tools/land.sh` made generic: usage
`land.sh MESSAGE_FILE [-- QUICK_CHECK_COMMAND...]`, the main branch from `FOREMAN_MAIN` (default `main`). With no
command after `--` it runs no check and says so in one line; with one, a failing command stops it before any
push. Keep its refusals (on main, dirty tree, empty message) and its trap line. Test it in a scratch repository
under the scratch folder named in "Report", with a bare repository as its remote and a throwaway identity set in
that repository only (`git config user.name builder`, `git config user.email builder@example.invalid`): one good
run with a check, one with none, one with a failing check, and one run for each refusal. Give the outputs in your
report. Also ship
`scripts/wait-for-run.sh`: given a repository `owner/name` and a full commit id, it asks `gh api
repos/OWNER/NAME/actions/runs?head_sha=SHA` once a minute, prints each run's name and conclusion when all have
ended, and ends after 50 minutes if they have not. It only reads. Check it with `sh -n` and say that it was not
run against a real repository.

### Skill `checkin`

One pass of an unattended run: read the usage meter and act on the project's two limits; read what each builder
has pushed and whether it has stalled; read CI; act (review, land, send the next order, nudge once); record;
set the next wake. It ends by saying in one line what is waiting on the owner.

### Skill `handoff`

Ending a main session so that a new one can take over: everything pushed, `in_flight` and `next` true, a dated log
line, what only this session knows written into the progress file's `for_the_owner` or a handoff section, and one
line to the owner. Say why: a long session costs more each turn, and a summary of a long chat loses the detail the
next step needs. Also the other direction: what a new main session reads first, in order.

## Done when

1. Every file above exists and holds to the rules.
2. `claude plugin validate <kit>/plugins/foreman` ends with no error. Give its output.
3. A search of `plugins/foreman` for the names of the owner's projects, their own role names, model identifiers
   and home-folder paths prints nothing. The patterns are in `tools/check.sh` and, for the names, in the
   git-ignored `tools/private-words.txt`.
4. `wc -l` of every file, with the limits in rule 6 kept.
5. `check_progress.py` and `land.sh` tried as said above.

## Stop and ask

If a rule in two projects conflicts and the newer one does not clearly replace the older, do not choose: put both
in your report with their sources.

## Report

Write the report to `<scratch>/FK-01-report.md`,
not into the repository [the repository is public, and a report of this order names paths and projects]. That
folder is also your scratch folder (make `fk/fk-01/` for the script trials). The report holds: the files written with their line counts; the output of each
check; for `lessons.md`, the count of lessons by source project (as "project 1" to "project 5"); what you left out
as project-specific; verified and not verified kept apart; questions. Return a summary of at most 500 words.
