---
name: review
description: What the main session does when a builder reports, before anything is merged. Covers reading CI on the head commit, reading the whole diff, setting the report's claims beside its numbers, the look check, when to start foreman:reviewer, foreman:skeptic and foreman:inspector, and where findings go.
argument-hint: "[order id]"
---

# Reviewing a builder's work

A builder has returned its summary or pushed its report. Nothing merges until each step below is done.

## 1. Read CI on the head commit

- Fetch the branch and print its head: `git fetch origin <branch>`, then `git rev-parse FETCH_HEAD`. Keep the full
  id: it is the commit this review reads, and `/foreman:land` is given it.
- Read the run on that commit yourself: `gh api "repos/<owner>/<name>/actions/runs?head_sha=<sha>"`, and a
  failed job's log from `gh api repos/<owner>/<name>/actions/runs/<id>/jobs`. [In a cloud session only `gh api`
  is sure to be allowed.] Record its conclusion and its head SHA. Only the run that stands for the whole suite, with the conclusion
  success, counts: a run cancelled by a newer push is not a pass. [A local pass says nothing about a fresh
  checkout.]
- A failed job is never run again for a pass. Read its log, say which test failed and with what message, and
  decide whether the change caused it. A flaky test gets its own order. [A test that fails one run in twenty is a
  fault, and a second run hides it.]

## 2. Read the whole diff

- `git fetch origin <main>`, then `git diff FETCH_HEAD...<sha>` with the head printed in step 1: every file, not
  only the builder's summary. [A summary names the large changes and leaves out small ones.]
- Check it against the order: each thing asked for, each file allowed and nothing else touched, each check in
  "Done when".
- Scan it and its commit messages for the project's "Forbidden content".

## 3. Set the report beside its numbers

- Read the report on the branch (`docs/reports/<ID>.md`), not in a message. [The branch is what happened. A
  message is what someone said happened.] With "Start" set to `light` there is no report file: read the builder's
  return form and its branch's diff. The form is copied into the order under `## Report` when the landing is
  recorded, not now: a commit now would move the reviewed head ("A light start" in the process skill's
  `reference/project-file.md`).
- Set each claim beside its own numbers and output lines before anything is closed on it. [An inspector's words
  contradicted a builder's measurement four times, and the measurement was right each time.]
- A check the report does not show run is not verified. Its "Broken to test" lines show which tests were proved.

## 4. The look check, where the project has one

The project's "Look check" setting says what a person must look at. Open every output the builder saved, before
and after, and compare it with the written source the order names. Look at the whole of what changed as a person
meets it, not two or three samples. Record the verdict in the report: it matches the source, or it does not and in
what way. Nothing merges without that verdict. Its standing is "described" and nothing more: whether the result is
good is for the owner. [No agent's opinion counts as evidence that a result is good.]

## 5. When to start other roles

| Role | Start it when | Give it |
|---|---|---|
| `foreman:reviewer` | the diff is too large to read whole, or the change alters how results are computed | the order, the branch, a worktree, and the points you want attacked from your own reading |
| `foreman:skeptic` | for each blocker or fault that would change code, before anyone fixes it | the one finding, the branch, a scratch folder |
| `foreman:inspector` | a check needs this machine (its installs, its files, a comparison of reference outputs between two commits) | the two commits, the checks to run, a scratch folder |

[A reviewer asked to find problems always finds something, and process nobody needs costs usage.] A reviewer is
started fresh, with the order and the branch. Name each role's model in the call: the project's "Models"
setting for it where it names one, else the one its role file carries.

## 6. Where findings go

- **A blocker or fault the skeptic confirms:** back to the order's builder, resumed with its context, as a new
  round written into the order file (`/foreman:send`, "A next round").
- **A finding the skeptic refutes:** dropped, with one line in the report.
- **A test gap the reviewer proved by breaking the code:** straight to the fixer. The fix is a test, which is never
  wasted.
- **A note:** the fixer reproduces it and fixes it if cheap. The rest go under `deferred` in `docs/PROGRESS.json`,
  each with its order and what it is.
- After a fix round, read the new diff yourself. A second reviewer is started only when the fix is as large as an
  order.
- An order that fails twice the same way is rewritten or taken over, not sent a third time unchanged.

## 7. When it passes

Every step above is done, CI passed on the head commit and the look check has its verdict: go to `/foreman:land`.
