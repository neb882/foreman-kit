# foreman-kit

One way of running planned work with Claude Code, written down once. A main session plans and writes work orders.
Builders carry them out, one order each. A reader checks an order before it is sent and a reviewer checks what
comes back. Everything that matters is kept in files in the project, not in the chat.

The owner built this process by hand in five projects and copied it from each to the next. This repository holds
the shared part as two Claude Code plugins, so that a project keeps only what is its own.

**Standing:** first version, 2026-12-12. Both plugins are here and checked as the table under "What has been
checked" says. One order has been run on the kit from start to finish: the kit's own (see "A worked example"). No
other project has been run on it, and no cloud session has loaded it from an account. It is under the MIT licence
(`LICENSE`).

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

Two more things to know before installing:

- **Each push here is a new version.** Neither manifest carries a version, so an account that syncs the marketplace
  gets every push at its next session, the meter's code included. Someone who does not know the owner can hold to a
  commit they have read: clone the repository, check that commit out and load both plugins with `--plugin-dir`, or
  fork it and add the fork. Loading with `--plugin-dir` was tried here in a terminal session only.
- **The roles that only read are held by their instructions, not by their tools.** The reader, the adviser and the
  inspector may run commands. The skeptic is refused the editing tools and may run commands. The reviewer has
  every tool, because it breaks the code in its own worktree to see which tests notice. Each role's file tells it
  what it must not change. No test holds a role to that.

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

In a session in the project, run `/foreman:setup light` or `/foreman:setup full`; with no argument it asks which.
Start with `light`: it is the one that has been run. In a new project a light start writes `docs/PIPELINE.md` (the
project's own settings, rules and queue), the work-order template and a "How work is run" section for `CLAUDE.md`. A full start also writes `docs/PROGRESS.json`,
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

For work given to a model from another maker, through request and reply files, see
`plugins/foreman/skills/process/reference/second-model.md`. It rests on one project's experience.

The roles are agent types: `foreman:builder`, `foreman:reader`, `foreman:reviewer`, `foreman:skeptic`,
`foreman:adviser` and `foreman:inspector`.

## A worked example

The kit's third order was run with the kit's own process, and its files are here to read.

| Step | What happened | Where |
|---|---|---|
| The order is written | Checks 2 to 6 under "Done when", the ones that show the change, were tried on the code first and failed then, as they should. The other checks already passed: they guard what was there | `docs/work-orders/FK-03-light-start-models-core-rules.md` |
| A reader reads it | Nine points, three of which would each have cost a round. The order was mended for each | the same file, as sent |
| A builder builds it | One round, on a smaller model, on a branch of its own. Every check passed, and CI passed on its head | `docs/reports/FK-03.md` |
| The main session reads the diff | Five small points, mended on the branch | the report, "The main session's look" |
| The main session looks at what it produces | The light setup was run in a scratch repository. One trial said it had written files and had written none; the files were read on disk | the same |
| The branch is landed | The landing script stopped twice before any merge: once in a worktree, once in a checkout with no remote-tracking branches. The second was a fault. It was fixed with a test that fails without the fix | `tools/test_land.sh`, and the last row of `lessons.md` |

The kit is itself a light project: its settings and its queue are in `docs/PIPELINE.md`.

## What has been checked

| Check | Result |
|---|---|
| `claude plugin validate` on `foreman`, on `usage-meter` and on the marketplace | passes, with warnings only (no version, by design; no author) |
| The meter's own tests (`claude plugin test plugins/usage-meter`) | 5 pass. The fifth is a fault an outside review found on 2026-12-12: an empty reply from the engine was answered with the last stored reading as if it were current |
| The meter's tool has the same name when loaded from this folder | yes: a headless run listed `mcp__usage-meter__usage` with `--plugin-dir` and no such tool without it |
| `foreman` loaded from this folder (`--plugin-dir`) | a headless run listed its eight skills and six roles, and the `land` skill's text gave the full paths of its two scripts |
| `land.sh` | landed this repository's third order on 2026-12-12, after a fix, and has landed nothing since it was changed to ask the host about CI and to merge in a spare worktree. `tools/test_land.sh` tries it in CI against a scratch remote and a stand-in for the host, in 18 cases. It refuses before any push: a failing check, a check that leaves changes, a dirty tree, a branch that does not hold the remote's main, the main branch, a local main with a commit never pushed, a branch that moved after its review, no reviewed commit, no repository or no workflow named. It merges nothing when the reviewed commit's run failed, was cancelled, is still going, is missing, is another commit's, another workflow's or another file's under the same name, or the host cannot be asked. A merge commit that git will not make and a refused push of main leave the checkout as it was, with git's own words printed, and the next try lands. A checkout switched to another branch while it runs has nothing moved in it. What lands has the same files as the commit reviewed. Four smaller faults are open and listed in `docs/PIPELINE.md`: watch a landing, and do not leave one to run unattended. Outside reviews found the faults behind most of these cases on 2026-12-12 |
| Installing from the public repository in a terminal | on 2026-12-12, from an empty home folder with no login: the three commands under "Installing it once for an account" each succeeded |
| `/foreman:setup light` | run twice in a scratch repository, in headless sessions: once with the plugin loaded from this folder, once with it installed from the public repository and given no other folder to read. Each wrote the settings with a queue, the order template and the `CLAUDE.md` section, and no progress file or log. The second made up an order prefix and said so. `/foreman:setup full` and the move from light to full are not run yet |
| `wait-for-run.sh` | waited for this repository's CI runs on 2026-12-12, each of which passed. `tools/test_wait.sh` tries it in CI against a stand-in for the host, in 10 cases: passed runs give status 0, a failed or cancelled run 1, a host that cannot be asked 3 with the host's own error, and a run still going at the limit 4. A workflow named by its file counts only that file's runs, and a branch named only that branch's. Not yet seen on a real failing run |
| `tools/check.sh` | has scanned every commit of the kit. `tools/test_check.sh` tries it in CI on a copy with one fault planted at a time, in 3 cases. An outside review found on 2026-12-12 that it passed over the meter's folder, new files at the root, a private expression that grep could not read and a last line with no newline; it now scans every file but `.git`, `node_modules`, the private list and itself |
| The kit's own CI (`checks`) | passes on `main`; it runs the scan, the validator and the meter's tests on a clean runner with no login |
| `check_progress.py` (the template) | by its builder: status 0 on a good set of files, status 1 on each of three broken copies |
| A cloud session loading both plugins from the account | not checked: only the owner can add a marketplace to the account |
| Claude Code's projects (public beta), where one conversation starts a thread for each task | not tried. Anthropic's page on projects (read 2026-12-12) says the cloud threads load the account's plugins and a repository's `CLAUDE.md`, skills and agents. It does not say whether a plugin's roles or the meter load there. The kit's `send` was written for a main session that starts its own builders, not for a project that starts threads. `docs/projects-trial.md` is a trial someone with a project can run and report back |
| A project other than the kit run on it from an order to a merge | not done yet |

## Changing the kit

Read `CLAUDE.md` first. The repository is public: it holds no names of people, no names of the owner's projects
and nothing about their subjects.
