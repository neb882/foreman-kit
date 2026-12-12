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
FOREMAN_MAIN=<main> sh ${CLAUDE_SKILL_DIR}/scripts/land.sh <message-file> <reviewed commit> -- <quick check command>
```

`<reviewed commit>` is the full id of the head whose run was read in step 1, as the review recorded it. Never take
it from the checkout at landing time: it is what shows that the branch has not moved since the review. Where
several builders' branches were brought together, it is the head of the combined branch, reviewed and run as one.
A session that did not do the review itself, such as a new session after a handoff, has no reviewed commit: it
runs `/foreman:review` on the branch's head first. A commit added to the branch to record the review moves the
head, so the review is not recorded that way.

Run it from the checkout that may switch to the main branch. Where the main branch is checked out in another
worktree, the script stops at its checkout: land from that checkout, with the working branch's worktree removed.

It refuses to run on the main branch, on a detached head, with a dirty tree or with an empty message, when the
branch is not at the reviewed commit (have the new head reviewed and its run read), and when the local main branch
holds a commit the remote's does not (push it or move it off first). It refuses before any push. With a
command after `--` it runs it first and stops before any push if it fails; with none it says in one line that no
check ran. Then it pushes the branch, makes the merge commit on an up-to-date main branch, pushes the main branch,
and brings the working branch level with it. If it stops, it says which branch it stopped on and that the main
branch is not pushed unless a line above says so.

To merge a builder's branch into the main session's working branch first, use `git merge --no-ff <branch>` with
the same kind of message, and land the working branch afterwards.

## After the push

1. **Read the run on the main branch's new head** yourself: its conclusion and its head SHA. To wait for it, run in
   the tool's background mode:

   ```sh
   sh ${CLAUDE_SKILL_DIR}/scripts/wait-for-run.sh <owner/name> $(git rev-parse HEAD)
   ```

   It asks once a minute, prints each run's name and conclusion when all have ended, and gives up after 50
   minutes. It only reads.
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

   Push the merge and the records together where a push of documents alone starts no CI run, so that the head
   has a run to read.
4. **Remove the worktree** (`git worktree remove <path>`) and the order's scratch folders. [The disk filled twice
   in an earlier project.] Remote branches are deleted by the owner.
5. The working branch is level with the main branch (the script does this). Bring it level by a merge, never a
   rebase, if anything landed since.

## Batching

A project may take merges to the main branch in batches, at most twice a day, unless the owner is waiting on one
change. [Each deploy cost about 25 minutes of CI in an earlier project.] Its `docs/PIPELINE.md` says so.
