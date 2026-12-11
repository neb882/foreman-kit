# Long and unattended runs

How the main session keeps work moving while the owner is not watching. The project's "Builders at once", "Usage
limits" and "May land unattended" settings (`docs/PIPELINE.md`) fill in the numbers.

## Keeping the machine and the work alive

- **Long jobs run as tracked tasks,** never detached. [A cloud container with no turn running and nothing tracked
  is given back after a few idle minutes, killing every process on it.] A detached job is allowed only with a
  tracked waiter beside it.
- **A wait on remote work keeps a tracked local task running** (a watcher in the tool's background mode). [An idle
  container was given back while CI ran.]
- **Sub-agents run in the foreground** where an idle machine would be given back, and a turn does not end while
  one runs. [In an earlier project a builder was left running in the background as the turn ended, and the
  machine was given back three times.] A builder pushes its own branch after each step, so a lost machine costs
  only the work in progress.
- **Push before a turn ends.** Everything needed later is pushed. [Files kept outside git do not survive the
  machine being given back; they are remade.]
- **Resume from the failure** instead of starting over. A relaunched builder reads `git status`, `git log` and
  `git diff` first and continues from what is on disk or pushed. Long jobs keep each stage on disk so that they
  can resume.
- Nothing a later step needs is kept in a memory-backed folder. [A restart took one and every process with it.]

## Check-ins

- **At most 50 minutes apart,** and never in a tight loop. [The main session's cache is kept ready for about an
  hour; a later check-in costs many times as much.]
- **The wake-up is a tracked watcher inside the session:** a background command that asks the remote once a
  minute (for CI runs on a commit, or for the head of a builder's branch) and ends when something has moved, or
  after 50 minutes. Its ending starts the check-in. The land skill's `scripts/wait-for-run.sh` is one, for CI. [A scheduled message
  to the session was refused with "access denied" once the session was tied to the owner's trusted devices, and
  that check-in never ran. A running watcher also keeps the machine from being given back.]
- A check-in works from commits and their times, not from when something was expected. [The main session's own
  chat goes offline for stretches, and check-ins arrive late.]
- `/foreman:checkin` is one pass.

## Stalls

- A stall is 20 minutes with no commit, no new output and no heavy job running. A long command alone is not one.
  [A verifier once hung for an hour; twice a quiet log during a long run was a false alarm.]
- A stalled builder is read (its last output, its branch) and nudged once. A second stall goes to the owner.

## How much runs at once

- **At most the project's "Builders at once"** builders, and only on orders whose files do not overlap, each on
  its own branch and in its own worktree. Anything touching the core runs alone. A builder resumed for a fix
  round counts as one; readers, reviewers, skeptics and inspectors do not. [Work split across agents costs
  several times the tokens of one agent doing it, and code has fewer parts that can truly run side by side.]
- An order waiting for a slot waits. A fix round goes before a new order when a slot frees.

## When to stop

- **A goal** gets at most three rounds of change-and-confirm. After that it goes to the owner with what was tried.
  [A third failure means the idea is wrong, not the attempt.]
- **An order** that fails twice the same way is rewritten or taken over by the main session, not sent a third
  time unchanged.
- **Usage:** read the meter before starting each builder and at each check-in. Past the first of the project's
  two limits nothing new starts; at the second, work stops. Reaching the plan's limit only pauses the work. Usage
  credits are never drawn on.
- **An empty queue** means stop. No session invents work to stay busy.

## What may land while the owner is away

The project's "May land unattended" setting lists it. Where a project has set nothing, these are the default:

- **May land:** work orders, reports, the progress file and the log, and a fix that a report supports with a
  test that fails without it.
- **Waits for the owner:** a new feature, a change to what the project claims, anything installed on their
  computer, any spending.
- **Never:** a force push, a deleted branch, usage credits.

Every landing still needs its checks, CI on its head commit and the look check where the project has one.

## What the owner hears

A goal closed (in a few lines), a question only they can answer, or something in the way. Nothing else. Questions
and decisions that wait for them go into the progress file's `for_the_owner` and `open_questions`, so that they
are found without the chat.
