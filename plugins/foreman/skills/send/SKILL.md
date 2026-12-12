---
name: send
description: Start a builder on a work order that has been read, as a sub-agent in this session or as a separate cloud session, with a brief that points at the order. Use after /foreman:order, and for each later round of the same order.
argument-hint: "[order id] [round]"
---

# Sending an order

The order is written, read and mended (`/foreman:order`). This skill starts the builder on it.

## First

1. **Read the usage** (`mcp__usage-meter__usage`) and size the work to what is left. Past the first of the
   project's two "Usage limits" nothing new starts. Usage credits are never drawn on. [They are the owner's money.]
   A meter that answers "No current usage reading", or with no weekly line, has not said that usage is low: read
   it again after the next reply, and with still none start nothing new. A stored reading it shows is not one.
2. **Count what runs.** At most the project's "Builders at once", on orders whose files do not overlap. A builder
   resumed for a fix round counts as one.
3. **Choose the model** by the project's "Models" setting for the builder where it names one, else by the kind of
   order, and name it in the call:
   - a smaller model (the one `foreman:reader`'s role file names), where the order's checks are written down and
     a test can say whether the work is right;
   - a stronger model (the one `foreman:reviewer`'s role file names), where the order changes how results are
     computed or stored, or touches a guard the hard rules require.

   [A strong model's price buys least on a build whose checks are written down, and most where nothing but
   judgment catches a mistake.]
4. **Commit and push the order,** and print the commit it is on with `git rev-parse HEAD`. Give that full id in the
   brief, never one from memory or a short one.

## The brief

The order is the whole task. The brief only points at it and gives what the order cannot know:

- the order's path and the full commit id it is on;
- the branch to work on, and the worktree;
- the round (1 for a first build);
- the model this builder runs on, so that its report can say so;
- the commit trailer lines (the project's "Commit trailer" setting, or the session's own);
- the session's paths (the checkout, the scratch folder) and what else runs on the machine;
- what needs no approval: merging the main branch in, a retry after a network error, re-running a job that died
  before any test ran. [Cautions pile up wherever context carries over, and an agent that follows them all asks
  for approvals nobody needs.]

Never paste the order into the brief. [Results retold from message to message lose something at each telling.]

## Two ways to start a builder

| Way | Use it when | How |
|---|---|---|
| a sub-agent in this session | one builder at a time | the agent type `foreman:builder` with the model named; in its own worktree when other agents share the machine |
| a separate cloud session | several builders side by side, each with work ready | `create_session`, as the process skill's `reference/sessions.md` says ("Builders as separate cloud sessions") |

**A sub-agent runs in the foreground** where an idle machine would be given back, and the turn does not end while
it runs. [A builder left running in the background as a turn ended lost its machine three times in an earlier
project.]

**A separate cloud session** is given the repository, `source_revision` set to the full commit id, the model, an
`outcome_branch` of its own, and the brief as its prompt. Read its real outcome branch from `get_session`. Its
messages may never reach this session: read its branch.

## After sending

- Add the order to `in_flight` in `docs/PROGRESS.json` (order, with whom and on which branch, when sent, where its
  report will be), set its status line to "in flight", and push. With "Start" set to `light`, set the status line
  and the "Queue" row instead (the process skill's `reference/project-file.md`, "A light start").
- Wait with a tracked watcher, not a scheduled message (`/foreman:checkin`).

## A next round

When a review sends findings back, or a check failed:

1. Write the round into the order file under `## Round <N>`, dated: what to change and the checks it must pass.
   Commit and push it.
2. Send it to the same builder, resumed with its context, with a brief that names the round and the commit. A
   separate session gets a message that points at the order file and commit.
3. An order that fails twice the same way is rewritten or taken over by the main session, not sent a third time
   unchanged.
