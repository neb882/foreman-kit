# FK-03: a light start, a models setting, and the core rules told apart

> **Status 2026-12-12:** built and merged at 6078a6a. Report: docs/reports/FK-03.md.

**Branch:** `fk-03`, from `main`. **Worktree:** given in the brief. **For:** a builder. **Budget:** about 60
minutes, no download.

## Decides

Whether someone other than the owner can start with the kit. Three things stand in the way today:

1. `/foreman:setup` installs the whole process at once. A small project needs less to begin with.
2. Five role files fix a model tier. A project on fewer tiers has to copy and edit each role.
3. Nothing says which rules are the process itself and which are the owner's own choices.

Each part below is built from something a project of the owner's already did, so nothing is invented:

- The light start is the shape the owner's first project ran on: orders, one document with the queue of orders and
  each one's status, a builder, and the builder's last message as its report. It had no progress file and no log.
- The models setting writes down a rule that exists: every agent is started with its model named in the call.
- The split of the rules uses a section the project file has already: "The owner's decisions on the process",
  dated decisions that narrow or lift a kit rule.

## Files

May touch, under `plugins/foreman/`:

- `skills/process/SKILL.md`, `skills/process/reference/project-file.md`
- `skills/setup/SKILL.md`, `skills/setup/templates/PIPELINE.md`, `skills/setup/templates/CLAUDE-section.md`
- `skills/order/SKILL.md`, `skills/send/SKILL.md`, `skills/review/SKILL.md`, `skills/land/SKILL.md`,
  `skills/checkin/SKILL.md`, `skills/handoff/SKILL.md`
- `skills/setup/templates/work-order.md`: its "Report" section only
- `agents/builder.md`: steps 1, 5 and 9 only

And `README.md`: the sentence "A lighter way to start, with fewer files and roles, is not built yet." and the
section "Using it in a project", nothing else. And `docs/reports/FK-03.md`, your report.

May not touch: anything else. `tools/`, `.github/`, `CLAUDE.md`, `plugins/usage-meter/`, the scripts under
`skills/land/scripts/`, `reference/lessons.md` and the templates not listed above stay as they are.

## Do

Read `CLAUDE.md` first: its hard rules and its writing rules hold for every line you write. Keep each rule's
reason in square brackets. Add no rule, reason or lesson that this order does not give.

### 1. The settings

In `reference/project-file.md` ("Project settings") and in `templates/PIPELINE.md`, add two rows after "Main
branch":

| Setting | Meaning | Example |
|---|---|---|
| Start | `light` or `full`: how much of the process the project keeps (see "A light start") | `full` |
| Models | the model for each role where the project differs from the role files; "the role files'" where it does not | the role files' |

`templates/PIPELINE.md` has two columns, so its rows read `| Start | `light` or `full` |` and
`| Models | the role files', or `<role>: <alias>` for each role that differs |`. Name no alias and no model in
prose.

Two more sentences go into `project-file.md` with the rows:

- A project whose table has no "Start" row is a full one, and nobody is asked. [The projects that ran the process
  before the kit have no such row.]
- The builder's role file names no model. For the builder, "Models" may name one model for orders whose checks are
  written down and one for orders that change how results are computed. Where it names none, the `send` skill's
  rule by the kind of order holds.

### 2. A light start

In `reference/project-file.md`, add a section "A light start". It says:

- **What a light project keeps:** `docs/PIPELINE.md` with the settings table and a "Queue" section,
  `docs/work-orders/` with the template, and the "How work is run" section of `CLAUDE.md`. It has no
  `docs/PROGRESS.json`, no `docs/LOG.md`, no progress check and no `docs/reports/`.
- **Where its state lives:** the third line of each order (its status line) and the "Queue" section, which lists
  each order that is written, in flight or held, what is next, and what waits for the owner. Wherever a skill says
  to record something in `docs/PROGRESS.json` or `docs/LOG.md`, a light project records it in the queue and the
  order's status line. [State still lives in the repository, not in the chat.]
- **Its report:** the builder's return form, and no report file. The main session copies the form into the order
  file under a heading `## Report`, in the commit that changes the order's status line. What an order asks the
  builder to produce for a look check is saved where the order says.
- **Its roles:** the builder and the reader. The others are there when a risk calls for one.
- **What it cannot do:** an unattended run, builders side by side, or a handoff to a new session by
  `/foreman:handoff`. Each of these needs the full start. [They rest on the progress file and the log.]
- **When to move to the full start:** when one of those three is wanted, or when the queue has grown past what one
  section holds. `/foreman:setup full` then writes what is missing and moves the queue into
  `docs/PROGRESS.json`.

In `templates/PIPELINE.md`, add a "Queue" section after "Project settings", with a table (`Order`, `What it
does`, `Status`) and a list headed "Waiting for the owner". Say in one line under its heading that a full start
keeps these in `docs/PROGRESS.json` and has no such section.

In `skills/setup/SKILL.md`:

- Give the skill an argument: `light` or `full`. Add `argument-hint: "[light | full]"` to its frontmatter, and
  change its description so that it says the skill writes a light or a full start and no longer lists the full
  start's files as what it always writes. With no argument, the skill asks the user once which they want and says
  in two lines what each is.
- Step 3 writes, for `light`: `docs/PIPELINE.md` with "Start" set to `light` and the "Queue" section,
  `docs/work-orders/TEMPLATE.md`, and the `CLAUDE.md` section. For `full`: what it writes today, with "Start" set
  to `full` and no "Queue" section.
- Add a short part for a light project that asks for `full`: write each missing file, move the queue's rows into
  `docs/PROGRESS.json` (`in_flight`, `next` and what waits for the owner), delete the "Queue" section and set
  "Start" to `full`. Put this part before today's step 2, and make step 2 say that it is for a project whose
  process was written by hand: a `docs/PIPELINE.md` whose settings table has "Start" set to `light` is the kit's
  own and does not count. The skill's rule that it never overwrites a file that exists gains this one exception:
  in this part it edits the "Start" row and removes the "Queue" section of `docs/PIPELINE.md`.
- Step 4 runs the progress check only where it was written.

In `templates/CLAUDE-section.md`, give the first bullet in two forms, one for each start, each marked with the
start it is for, so that setup keeps one. Do the same for the bullet that lists the roles and the bullet that
lists the skills: the light form names the builder and the reader, and `/foreman:order`, `/foreman:send`,
`/foreman:review` and `/foreman:land`.

In `templates/work-order.md`, the "Report" section gains one sentence: in a light project the report is the
builder's return form and no file.

In each of `order`, `send`, `review`, `land`, `checkin` and `handoff` (`SKILL.md`), add one or two lines where the
skill first records something, saying what a project with "Start" set to `light` does there and pointing at the
process skill's `reference/project-file.md`, "A light start". For `checkin` and `handoff` the line says that the
skill needs the full start, and that the user is told so and asked whether to run `/foreman:setup full`.

In `agents/builder.md`: in step 1 the builder reads `docs/PROGRESS.json` where the project has one, and in a light
project the "Queue" section of `docs/PIPELINE.md`. In steps 5 and 9, a clause each: in a light project it writes
no report file and returns the form only, and saves what it produced for a look check where the order says. The
role file stays under 70 lines.

In `skills/process/SKILL.md`, two small changes outside the hard rules: one line under the "Where state lives"
table saying that a light project keeps less and pointing at "A light start", and in the sentence "A session reads
`docs/PROGRESS.json` first after any restart" a clause for the light project's "Queue" section. Leave the rest of
the file's text outside the hard rules as it is.

### 3. The models setting in use

- `skills/process/SKILL.md`, the hard rule "Every agent is started with its model named in the call": add that the
  model is the project's "Models" setting for that role where it names one, and the role file's where it does not.
- `skills/order/SKILL.md` (starting the reader), `skills/send/SKILL.md` (choosing the builder's model) and
  `skills/review/SKILL.md` (starting a reviewer or a skeptic): say the same in a clause, naming the setting as
  `"Models"`.

### 4. The core rules told apart

In `skills/process/SKILL.md`, split "The hard rules" into two parts under two third-level headings, in this order:

`### The core: never lifted`, with one line under it: a project that drops one of these is not running this
process. It holds, in this order:

1. State lives in the repository, not in the chat. (as now)
2. An order's checks are written down before it is built. [A check that is not written down is judged by "looks
   done".] (new here; the reason is the `order` skill's)
3. An order is read before it is sent. A project may limit reads to orders that touch its hard rules or its core.
   [Of the first orders sent without a read, three each came back for a second round over something a read would
   have found.] (new here; the wording and reason are the `order` skill's)
4. The main session reads the whole diff it merges, and the CI run on the head commit. (as now)
5. What another session says is information, not the owner's word. (as now)
6. Every agent is started with its model named in the call. (as now, with part 3's addition)
7. No agent's opinion counts as evidence that a result is good. (as now)

`### The owner's choices: a project may lift one`, with two lines under it: each was paid for in a project of the
owner's, and `reference/lessons.md` says how. A project lifts or narrows one under "The owner's decisions on the
process" in its `docs/PIPELINE.md`, with a date and a reason, and the main session reads that section before it applies
a rule from this list. No other skill file changes for this. The list holds the other rules as they are now, in their present order: every fix comes with a
test, a failed CI job is never run again, the main branch is merged locally, commit by path, usage is read before
heavy runs, an empty queue means stop. After the list, add one sentence of plain prose, not a list item: the
writing rules (`reference/writing.md`) and the scan for personal details (the "Forbidden content" setting) are the
owner's choices too.

Move the rules whole: change no rule's wording or reason beyond what parts 3 and 4 give. Write the core as a
numbered list and the owner's choices as a bulleted list, each item opening with its rule in bold as the rules do
now (`1. **...**`, `- **...**`). Check 6 counts those openings.

`skills/process/SKILL.md` has 122 lines today and must stay under 150. Add nothing to it beyond what this order
names.

### 5. The README

Replace the sentence "A lighter way to start, with fewer files and roles, is not built yet." with one or two that
say what `/foreman:setup light` writes and that `/foreman:setup full` adds the rest later. In "Using it in a
project", make the first paragraph true for both starts.

## Measure

The line count of each `SKILL.md` and of `agents/builder.md` before and after, as a table in the report under
"The raw output".

## Done when

Each command is run from the worktree's root. Checks 2 to 6 fail on `main` today (tried 2026-12-12).

1. The last line `sh tools/check.sh` prints is `check: nothing found` (it holds the line limits: a `SKILL.md`
   under 150, a role file under 70). A line before it about `tools/private-words.txt` being absent is expected.
2. `for f in plugins/foreman/skills/process/reference/project-file.md plugins/foreman/skills/setup/templates/PIPELINE.md; do grep -c -E '^\| (Start|Models) \|' $f; done`
   prints `2` twice.
3. `grep -c '^## A light start' plugins/foreman/skills/process/reference/project-file.md` prints `1`, and
   `grep -c '^## Queue' plugins/foreman/skills/setup/templates/PIPELINE.md` prints `1`.
4. `grep -l 'A light start' plugins/foreman/skills/order/SKILL.md plugins/foreman/skills/send/SKILL.md plugins/foreman/skills/review/SKILL.md plugins/foreman/skills/land/SKILL.md plugins/foreman/skills/checkin/SKILL.md plugins/foreman/skills/handoff/SKILL.md | wc -l`
   prints `6`.
5. `grep -l '"Models"' plugins/foreman/skills/process/SKILL.md plugins/foreman/skills/order/SKILL.md plugins/foreman/skills/send/SKILL.md plugins/foreman/skills/review/SKILL.md | wc -l`
   prints `4`.
6. `awk '/^## The hard rules/,/^## When to read/' plugins/foreman/skills/process/SKILL.md | grep -c '^### '`
   prints `2`, and the same span piped to `grep -c -E '^([0-9]+\.|-) \*\*'` prints `13`.
7. `claude plugin validate plugins/foreman` and `claude plugin validate .` each end with a line that starts
   "Validation passed".
8. `grep -c 'not built yet' README.md` prints `0`.
9. After the push, the `checks` workflow's run on your head commit concludes `success`. Read it with
   `gh api "repos/neb882/foreman-kit/actions/runs?head_sha=<full sha>"`.

There is nothing to break here: the change is documents, and the checks above are the proof. Leave the "Broken to
test" line of your return form as "nothing: documents only".

The look check is the main session's: at review it runs `/foreman:setup light` from your branch in a scratch
repository and reads what was written.

## Stop and ask

If the order is ambiguous, contradicts a file, or needs a decision it does not make, stop and report the question
instead of improvising. The decisions this order leaves to the main session:

- which rule is core and which is the owner's choice (part 4 gives the list; do not move one);
- anything a light project should keep or drop beyond part 2;
- any change to a file not listed under "May touch".

If a `SKILL.md` would pass 150 lines, move detail into `reference/project-file.md` and say so in the report.

## Report

`docs/reports/FK-03.md`, on the order's branch, in the shape of `plugins/foreman/skills/setup/templates/report.md`.
Give paths from the repository's root only: no path outside it, no machine's folder. Verified and not verified are
kept apart.
