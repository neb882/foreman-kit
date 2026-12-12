---
name: checkin
description: One pass of an unattended run. Reads the usage meter against the project's limits, what each builder has pushed and whether it has stalled, and CI; then acts (review, land, send the next order, nudge once), records, and sets the next wake. Use each time a watcher ends, a builder reports, or at most 50 minutes after the last pass.
---

# One check-in

This skill needs the full start. With "Start" set to `light` ("A light start" in the process skill's
`reference/project-file.md`), tell the user so and ask whether to run `/foreman:setup full`.

The rules behind each step are in the process skill's `reference/unattended.md`. Work from commits and their
times, not from when something was expected.

## 1. Usage

Read `mcp__usage-meter__usage`. Compare the week's percent with the project's two "Usage limits":

- below the first: carry on;
- past the first: start nothing new; finish, review and land what is in flight;
- at the second: stop. Push what is done, record where things stand, tell the owner in one line, and set no wake.

Reaching the plan's limit only pauses the work. Usage credits are never drawn on. A meter that answers "No
current usage reading", or with no weekly line, has not said that usage is low: start nothing new on this pass, and
say so in the log line.

## 2. What each builder has done

For each entry in `docs/PROGRESS.json`'s `in_flight`:

- `git fetch origin <branch>` and read its head and its time: `git log -1 --format='%h %cI %s' FETCH_HEAD`. Do it
  a branch at a time: the next fetch writes over `FETCH_HEAD`.
- A sub-agent: read its latest output. A separate session: `get_session`, and its outcome branch.
- Look for its report on the branch (`docs/reports/<ID>.md`).
- **A stall** is 20 minutes with no commit, no new output and no heavy job running. Read its last output and
  nudge it once, with a message that points at the order and says what you saw. A second stall goes to the owner.

## 3. CI

Read the runs on each new head (`gh api "repos/<owner>/<name>/actions/runs?head_sha=<sha>"`): their conclusions
and head SHAs. A failed job is
never run again for a pass.

## 4. Act

In this order, as far as usage allows:

1. A builder that has reported: `/foreman:review`.
2. A branch that has passed review: `/foreman:land`, unless a deploy is running or the project batches merges.
3. A fix round: back to the same builder (`/foreman:send`, "A next round").
4. A free slot and an order in `next` that has been read: `/foreman:send`. Only what the project's "May land
   unattended" allows lands without the owner; the rest is built, reviewed and left for them.
5. A goal at its third round without success: it goes to the owner with what was tried.
6. Nothing in flight and nothing in `next`: stop. An empty queue means stop.

## 5. Record

- `docs/PROGRESS.json`: `in_flight` and `next` true, and `updated` set to today.
- `docs/LOG.md`: a dated line for what landed or was decided, with the time read from the clock.
- Commit by path and push before the turn ends. [Files kept outside git do not survive the machine being given
  back.]

## 6. Set the next wake

Start a tracked watcher in the tool's background mode, ending when something moves or after at most 50 minutes:

- for CI on a commit, the land skill's script:
  `sh ${CLAUDE_PLUGIN_ROOT}/skills/land/scripts/wait-for-run.sh <owner/name> <full sha> <workflow file>`
  (status 0 all passed, 1 one did not, 3 the host could not be asked, 4 still going at the limit);
- for a builder's branch: a loop that runs `git ls-remote origin <branch>` once a minute and ends when the head
  changes or 50 minutes have passed.

Its ending starts the next check-in. Do not schedule a message to this session instead. [Once a session was tied
to the owner's trusted devices, its scheduled check-in was refused with "access denied" and never ran. A running
watcher also keeps the machine from being given back.] A sub-agent running in the foreground wakes the session
when it returns.

## 7. One line to the owner

End by saying in one line what is waiting on the owner, from `for_the_owner` and `open_questions`, or "nothing".
The owner hears only about a goal closed, a question only they can answer, or something in the way.
