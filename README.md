# foreman-kit

One way of running planned work with Claude Code, written down once. A main session plans and writes work orders.
Builders carry them out, one order each. A reader checks an order before it is sent and a reviewer checks what
comes back. Everything that matters is kept in files in the project, not in the chat.

The owner built this process by hand in five projects and copied it from each to the next. This repository holds
the shared part as two Claude Code plugins, so that a project keeps only what is its own.

**Standing:** first version, 2026-12-11. Both plugins are here and checked as the table under "What has been
checked" says. No project has been run on the kit yet, and no cloud session has loaded it from an account. It is
under the MIT licence (`LICENSE`).

## What is in it

| Plugin | Holds |
|---|---|
| `foreman` | Six roles (builder, reader, reviewer, skeptic, adviser, inspector) and eight skills: the shared rules with their reasons and the lessons behind them (`process`), setting a project up (`setup`), writing an order and getting it read (`order`), starting a builder (`send`), reading what comes back (`review`), merging and recording (`land`), one pass of an unattended run (`checkin`) and ending a session so that a new one can take over (`handoff`). |
| `usage-meter` | A mod that shows the plan's 5-hour and weekly usage and gives the session a tool, `mcp__usage-meter__usage`, to read it before heavy work. |

## What it assumes

The process was built in one setting, and parts of it only work there. Read this before installing.

| It assumes | What depends on it |
|---|---|
| The project is on GitHub and its tests run in GitHub Actions | `review`, `land` and `checkin` read a commit's run with `gh api`, and CI is the inspection: a local pass is not taken as proof. Not built for another host or CI. |
| Claude Code, with sub-agents or cloud sessions | `send` starts a builder either as a sub-agent of the main session or as a separate cloud session. |
| A subscription plan with a 5-hour and a weekly window | `usage-meter` reads those two windows. `send` and `checkin` read the meter before starting work. Without the meter the usage rules have nothing to read. |
| The plan offers several model tiers | Five role files name a tier by its alias, from the smallest to the strongest. A project on fewer tiers copies a role into its own `.claude/agents/` under the same name and changes the line. |
| `git`, `sh`, `gh` and `python3` on the machine | The two scripts of `land`, and the progress check that `setup` writes. |

Some rules are the core of the process: an order has its checks written down before it is built, an order is read
before it is sent, and the run on the head commit is read by the main session. Others are the owner's own choices,
kept because each was paid for: the main branch only from a local merge, the plain writing style, the scan for
personal details. `plugins/foreman/skills/process/reference/lessons.md` gives what went wrong behind each rule. A
project narrows or lifts a rule in its own `docs/PIPELINE.md`, with a date and a reason.
`/foreman:setup light` writes a light start: `docs/PIPELINE.md` with its settings and a "Queue" section, the
work-order template and the `CLAUDE.md` section, with no progress file, log or report files. `/foreman:setup full`
adds the rest later and moves the queue into `docs/PROGRESS.json`.

## Installing it once for an account

Anthropic's documentation (read 2026-12-11) gives this as the way a plugin reaches a cloud session: it is added to
the claude.ai account, and every new cloud session then downloads it. A plugin that a repository only names in its
settings is not loaded in a cloud session.

1. Open claude.ai/customize/plugins.
2. Choose Add, then "Add marketplace", and enter `neb882/foreman-kit`.
3. Install `foreman` and `usage-meter` from it.
4. Turn on "Sync automatically" for the marketplace, so that a push here reaches the next session.
5. Start a new session. In it, `/foreman:process` should be listed, and the tool `mcp__usage-meter__usage` should
   answer.

In a terminal on a computer, the same two plugins install with:

```sh
claude plugin marketplace add neb882/foreman-kit
claude plugin install foreman@foreman-kit
claude plugin install usage-meter@foreman-kit
```

To try a change to the kit in one session without installing it:

```sh
claude --plugin-dir plugins/foreman --plugin-dir plugins/usage-meter
```

## Using it in a project

In a session in the project, run `/foreman:setup light` or `/foreman:setup full`; with no argument it asks which. In
a new project a light start writes `docs/PIPELINE.md` (the project's own settings, rules and queue), the work-order
template and a "How work is run" section for `CLAUDE.md`. A full start also writes `docs/PROGRESS.json`,
`docs/LOG.md` and the progress check, and is what an unattended run or builders side by side need. In a project that
already has the hand-written process it changes nothing: it lists what the kit now covers and what the project could
drop. The settings table's "Models" row names a model for each role where the project differs from the role files.

A project's `docs/PIPELINE.md` stays the place for everything that is the project's own: its checks, its limits,
what must be looked at before a merge, what may land while the owner is away. A project's own role file in
`.claude/agents/` wins over the kit's role of the same name, so a project can keep a role it has shaped.

| When | Skill |
|---|---|
| A piece of work needs doing | `/foreman:order`, then `/foreman:send` |
| A builder reports | `/foreman:review`, then `/foreman:land` |
| The owner is away | `/foreman:checkin`, on a timer |
| The session has grown long | `/foreman:handoff`, then a new session |

The roles are agent types: `foreman:builder`, `foreman:reader`, `foreman:reviewer`, `foreman:skeptic`,
`foreman:adviser` and `foreman:inspector`.

## What has been checked

| Check | Result |
|---|---|
| `claude plugin validate` on `foreman`, on `usage-meter` and on the marketplace | passes, with warnings only (no version, by design; no icon; no licence file) |
| The meter's own tests (`claude plugin test plugins/usage-meter`) | 4 pass |
| The meter's tool has the same name when loaded from this folder | yes: a headless run listed `mcp__usage-meter__usage` with `--plugin-dir` and no such tool without it |
| `foreman` loaded from this folder (`--plugin-dir`) | a headless run listed its eight skills and six roles, and the `land` skill's text gave the full paths of its two scripts |
| `land.sh` | tried by its builder in a scratch repository: a landing with and without a quick check, a failing check, and each refusal. Not yet used on a real project |
| `wait-for-run.sh` | waited for this repository's first CI run on 2026-12-12: it printed `checks: success` and ended with status 0. Not yet seen on a failing run |
| The kit's own CI (`checks`) | passes on `main`; it runs the scan, the validator and the meter's tests on a clean runner with no login |
| `check_progress.py` (the template) | by its builder: status 0 on a good set of files, status 1 on each of three broken copies |
| A cloud session loading both plugins from the account | not checked: only the owner can add a marketplace to the account |
| A project run on the kit from an order to a merge | not done yet |

## Changing the kit

Read `CLAUDE.md` first. The repository is public: it holds no names of people, no names of the owner's projects
and nothing about their subjects.
