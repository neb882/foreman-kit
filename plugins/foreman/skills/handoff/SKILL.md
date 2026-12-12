---
name: handoff
description: End a main session so that a new one can take over with nothing lost, or start a new main session from the repository. Use when a session has grown long, before the owner changes the main session's model, at the end of a stretch of work, and at the start of any new main session.
---

# Handing over the main session

This skill needs the full start. With "Start" set to `light` ("A light start" in the process skill's
`reference/project-file.md`), tell the user so and ask whether to run `/foreman:setup full`.

A long session costs more with each turn, and a summary of a long chat loses the detail the next step needs. So a
main session ends once its stretch of work is done, and a new one starts from the repository. [A session can be
switched, compacted or lost at any time.] Changing the main session's model mid-chat reads the whole chat again at
full price, so it is done at a handoff.

## Ending a session

1. **Everything pushed.** No uncommitted work, no unpushed commit, on any branch this session made. `git status`,
   and for each `git fetch origin <branch>` and then `git log FETCH_HEAD..<branch>`, which must print nothing. A
   fetch that fails leaves the branch unpushed or unknown, not pushed.
2. **Builders accounted for.** Each running builder is either finished and its report read, or left running with
   its branch, its session or agent, and what it was doing written into `in_flight`.
3. **`in_flight` and `next` are true.** Every order in flight names its branch, who builds it, when it was sent
   and where its report will be. `next` holds only what is next, in order.
4. **A dated line in `docs/LOG.md`,** with the time read from the clock: what this session did and where it
   stopped.
5. **What only this session knows is written down.** Decisions the owner gave in chat go into
   `decisions_in_force` with their date and reason. Questions for the owner go into `open_questions` or
   `for_the_owner`. Anything else the next session needs (a half-finished thought, a suspicion, a check not yet
   run) goes into `for_the_owner` or a "Handoff" section of the current plan, never only into the chat.
6. **The progress file passes its check** (`python3 tools/check_progress.py`, or where the project keeps it).
7. Commit by path and push.
8. **One line to the owner:** that the session can be closed, and what is waiting on them.

## Starting a session

Read, in this order:

1. `CLAUDE.md`.
2. `docs/PIPELINE.md`: its "Project settings" and the project's own rules.
3. The current plan, if the project keeps one. Start from what it asks for, not from the log.
4. `docs/PROGRESS.json`: `for_the_owner`, `open_questions`, `in_flight`, `next`, `decisions_in_force`.
5. The newest entries of `docs/LOG.md`.
6. Each order in flight, from its status line down, and its branch: `git fetch origin <branch>` and
   `git log -3 FETCH_HEAD`.
7. `git status` and `git log -5` of the checkout, in case the last session left work on the machine.

Then read the usage (`mcp__usage-meter__usage`) before starting anything, and run `/foreman:checkin` once to act
on what the branches show.
