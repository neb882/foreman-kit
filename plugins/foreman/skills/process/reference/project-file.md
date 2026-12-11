# The project file

Each project keeps `docs/PIPELINE.md`. It opens with a table, "Project settings", that the skills read, and then
holds only the project's own rules and lessons. A setting is read from the file, never assumed.

## Project settings

When a setting is missing, ask the main session's user once, then write the answer into the table.

| Setting | Meaning | Example |
|---|---|---|
| Main branch | the branch that takes merges | `main` |
| Quick checks | the command a builder runs before a commit | `uv run pytest tests/test_quick.py` |
| Whole suite | the command, or "CI only" | `npm test`, or CI only |
| CI | the workflow whose conclusion counts, and what a documents-only push runs | `tests`; a push of only `docs/` runs the document tests |
| After a push to main | what to read and open, or "nothing" | the deploy run, then the published address |
| Order ids | the prefixes in use and what each is for | `FE` features, `HK` housekeeping |
| Builders at once | a number | 3 |
| Usage limits | the percent of the week past which nothing new starts, and the percent at which work stops | 90 and 95 |
| May land unattended | what may land; what waits for the owner; what never happens | see `unattended.md` for the default |
| Forbidden content | what a diff is scanned for before a push | personal details, secrets, other people's work |
| Look check | what a person must look at before a merge, or "none" | what the order saves under `docs/reports/<ID>/` |
| Commit trailer | the lines, or "the session's own" | the session's own |

## What belongs in the project's own file

The kit holds what every project shares. These kinds of rule stay with the project, because they only make sense
with its own detail:

- **The look check's detail:** what is produced, from which inputs, where it is saved, what it is compared with,
  and the standings a figure may carry.
- **Safety counts and guards** that a hard rule requires on everything a person meets (a count, a cap, a limit a
  person must be kept under), and that a check over the whole result runs before a person sees it.
- **Recorded reference outputs:** how hashes or golden files are written again, and which may move.
- **Heavy jobs:** which jobs run one at a time, and the lock script that enforces it.
- **CI's shape:** its jobs, which job stands for the whole run, and anything set only at the merge (a cache or
  version number).
- **Privacy and forbidden content:** the scan or test that runs before a push, and what it looks for.
- **The worker on the owner's computer:** its branch, its order prefix, what it may run without asking, the
  computer's shell, the fixed commit identity.
- **Measurements and bars:** the primary measure for each question, the bar fixed before the numbers, the
  smallest effect it can detect.
- **Releases and gates:** who approves a release, and the steps before one.
- **Lanes:** any second main session with its own branch and part of the tree.
- **The owner's dated decisions** that narrow or lift a kit rule for this project, each with its date and reason.
  A project may, for example, read only the orders that touch its hard rules or its core, or break tests only
  where they guard its hard rules.
- **Its own lessons,** in the same form as the kit's (`lessons.md`): what went wrong, the rule that came of it.

A project's own `.claude/agents/` file wins over a plugin role of the same name, so a project that needs a role
changed copies it there under the same name.
