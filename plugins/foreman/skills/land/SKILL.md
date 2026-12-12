---
name: land
description: Merge a reviewed branch into the main branch locally with a merge commit, push it, read the run on main, open the published result, and record the merge in the progress file and the log. Use once /foreman:review has passed a branch. Ships land.sh and wait-for-run.sh.
argument-hint: "[order id or branch]"
---

# Landing a branch on the main branch

The main branch takes only a commit whose whole suite passed in CI. The merge is made here, never with the host's
merge button. [The host signs a merge it makes with the account's email.]

## Before the merge

1. The branch's whole suite passed in CI **on the commit being merged**: read the run on that exact head
   (`/foreman:review`, step 1). Not an earlier commit of the branch.
2. The review is done and the look check has its verdict, where the project has one.
3. No deploy is running on the main branch. Check with
   `gh api "repos/<owner>/<name>/actions/runs?branch=<main>&status=in_progress"`. Do not push the main branch
   while one runs.
4. Write the merge commit's message to a file outside the working tree: what the order did and how it was checked
   (CI's run and conclusion, the look check's verdict), and the commit trailer lines at the end.

## The merge

Run the shipped script from the working branch:

```sh
FOREMAN_REPO=<owner/name> FOREMAN_WORKFLOW=<CI workflow> FOREMAN_MAIN=<main> \
  sh ${CLAUDE_SKILL_DIR}/scripts/land.sh <message-file> <reviewed commit> -- <quick check command>
```

`<reviewed commit>` is the full id of the head whose run was read in step 1, as the review recorded it. Never take
it from the checkout at landing time: it is what shows that the branch has not moved since the review. Where
several builders' branches were brought together, it is the head of the combined branch, reviewed and run as one.
A session that did not do the review itself, such as a new session after a handoff, has no reviewed commit: it
runs `/foreman:review` on the branch's head first. A commit added to the branch to record the review moves the
head, so the review is not recorded that way.

`FOREMAN_REPO` and `FOREMAN_WORKFLOW` come from the project's settings: the repository on the host, and the "CI"
row's workflow, the one whose conclusion counts. Give the workflow's file, such as `ci.yml`, and not the rest of
the row. Its name as the host shows it is taken too, but two workflows can share a name and never a file. The
script asks the host itself for that workflow's runs on the reviewed commit and merges only if each has ended and
passed. Both are needed: with no workflow named, another workflow's passed run could
stand in for a suite that never ran, so the script refuses before any push. It does not wait: a run still going,
a failed or cancelled run, no run, or a host that cannot be asked each end the landing with nothing merged.
`FOREMAN_CI=none` lands without asking, only where the project has no CI on the host. Never set it because a
landing was refused.

Only one workflow can be named. Where a project's suite is spread over several, name the one that stands for
the whole run: another workflow's failure does not stop a landing, and a cancelled run of the named workflow
beside a passed one does.

The reviewed commit must already hold everything on the remote's main branch. What lands is then exactly the
files that were reviewed and that CI ran on. Two changes that each pass can fail together, and a merge of them is
tested nowhere. Where the main branch has moved on, the script refuses: merge the main branch into the working
branch, have the new head reviewed and its run read, and land again.

It refuses, with status 2 and before any push, on the main branch, on a detached head, with a dirty tree, with an
empty message, with no repository or no workflow named, when the branch is not at the reviewed commit, when it
does not hold the remote's main branch, and when the local main branch holds a commit the remote's does not (push
it or move it off first). With a command after `--` it runs it first. It stops before any push if the command
fails or leaves changes in the tree, and it keeps those changes. With none it says in one line that no check ran.
Then it pushes the branch, asks about the run, makes the merge commit in a spare worktree on the remote's main
branch as fetched, pushes it, and brings the working branch and the local main level with it. It looks again at
where the checkout is after it asks the host and after it pushes: a checkout that has left the working branch has
nothing moved in it.

The checkout stays on the working branch throughout. A merge commit that git will not make (a hook, a signing
fault) or a push of the main branch that the remote refuses ends with status 1 and changes nothing in the
checkout; git's own words are printed. If a push reports an error, the script asks the remote where its main
branch is before it says which happened. If it stops, it says which branch it stopped on and that the main branch
is not pushed unless a line above says so.

To merge a builder's branch into the main session's working branch first, use `git merge --no-ff <branch>` with
the same kind of message, and land the working branch afterwards.

## After the push

1. **Read the run on the main branch's new head** yourself: its conclusion and its head SHA. To wait for it, run in
   the tool's background mode:

   ```sh
   FOREMAN_WAIT_BRANCH=<main> \
     sh ${CLAUDE_SKILL_DIR}/scripts/wait-for-run.sh <owner/name> $(git rev-parse HEAD) <workflow file>
   ```

   The merge commit is on two branches, so the main branch is named: without it the working branch's run can
   stand in for the main branch's. Without a workflow, any workflow's run counts. It asks once a minute, prints each run's name and conclusion when all have ended, and gives up after 50
   minutes. It only reads. Its status says how they ended: 0 all passed, 1 one did not, 3 the host could not be
   asked, 4 still going at the limit. This is a second run, on another commit than the one reviewed.
2. **Open the published result** where the project's "After a push to main" setting names one, and check that it
   serves the new version.
3. **Record it**, and push the records:
   - in the order file, the status line: `> **Status <date>:** built and merged at <merge>. Report: ...`;
   - in `docs/PROGRESS.json`: the order leaves `in_flight`, its goal's `orders` and `rounds` are updated, `next`
     is made true, and anything the order deferred goes under `deferred`;
   - in `docs/LOG.md`: a dated line (time read from the clock) with what landed and where its report is.

   With "Start" set to `light`, record it in the order's status line and the "Queue" section, and copy the
   builder's return form into the order under `## Report`: see "A light start" in the process skill's
   `reference/project-file.md`.

   The records are a commit of their own on top of the merge, made on the working branch. Push it to the main
   branch and the working branch in one command: `git push origin HEAD:<main> HEAD:<branch>`. [A plain `git push`
   reached the working branch only, and a fresh clone of the main branch still said the order was in flight.] If
   the remote refuses it, the main branch has moved: merge it in and push again. Where the project lets nothing
   reach its main branch without a run of its own, the records wait on the working branch for the next landing,
   and a handoff says that the working branch holds the true state. Read the order's status line back from the
   remote (`git fetch origin <main>`, then `git show FETCH_HEAD:<order file>`) before the order is called closed.
   The run that was read is the merge commit's. Where a push of documents alone starts no CI run, say in the
   records which commit the run was on.
4. **Remove the worktree** (`git worktree remove <path>`) and the order's scratch folders. [The disk filled twice
   in an earlier project.] Remote branches are deleted by the owner.
5. The working branch is level with the main branch (the script does this). Bring it level by a merge, never a
   rebase, if anything landed since.

## Batching

A project may take merges to the main branch in batches, at most twice a day, unless the owner is waiting on one
change. [Each deploy cost about 25 minutes of CI in an earlier project.] Its `docs/PIPELINE.md` says so.
