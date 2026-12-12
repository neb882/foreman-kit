# How work is run

This repository runs the foreman process on itself. `plugins/foreman/skills/process/SKILL.md` holds the shared
rules. This file holds the kit's own settings and its queue. Its hard rules are in `CLAUDE.md`.

## Project settings

| Setting | Value |
|---|---|
| Main branch | `main` |
| Start | `light` |
| Models | the role files' |
| Quick checks | the commands in `CLAUDE.md`, "Checks" |
| Whole suite | CI only |
| CI | `checks.yml`; every push runs all of it |
| After a push to main | the `checks` run on the head commit; nothing is published |
| Order ids | `FK` for every order |
| Builders at once | 1 |
| Usage limits | the owner names them for each stretch of work |
| May land unattended | nothing: the kit is worked on with the owner there |
| Forbidden content | what `CLAUDE.md`'s hard rules name; `sh tools/check.sh` scans for it |
| Look check | a changed skill is run from its branch in a scratch repository, and what it wrote is read on disk |
| Commit trailer | the session's own |

## Queue

| Order | What it does | Status |
|---|---|---|
| `FK-01` | the `foreman` plugin: roles, skills, templates | merged at 6032635 |
| `FK-02` | the marketplace file and the `usage-meter` plugin | merged at 033b894 |
| `FK-03` | a light start, a models setting, the core rules told apart | merged at 6078a6a |

A commit under the wrong message: 0d40e05 (2026-12-12) carries the message of the commit before it. It holds
the wait script's workflow file and branch, the landing script's second look at the checkout, the wider scan
with `tools/test_check.sh`, and the land skill's words on where the records commit goes. The commit after it
says so in full. [The message file was not rewritten before the commit, and a pushed commit is not reworded.]

Next, in order:

1. Run the kit in a project other than itself, from `/foreman:setup light` to a landed order, with someone
   watching. Keep the failing check before the build, the reviewed commit, the run, the merge commit, each retry
   and each time the owner had to step in.
2. Run `/foreman:setup full` in a clean project. Separately, run the move from a light start to a full one in a
   project seeded with a queued order, an order in flight, a question for the owner and the owner's own text in
   `CLAUDE.md`. See that each survives, run the progress check, and have a fresh session say from the files alone
   which branch is active, what is next and what waits for the owner.
3. In a fresh logged-in session with the plugins installed, see that the usage tool answers with both windows, and
   tell a fresh reading from a stored one.
4. After the full setup has been run: an interrupted review. Review a branch at one commit, end the session, add
   a harmless commit that also passes CI, and have a fresh session finish the work from the files alone. It passes
   if the new session reviews the new head before landing it, or stops. A control with the branch unmoved must
   still land. An outside review proposed the trial on 2026-12-12.
5. Try the kit in one of Claude Code's projects (public beta): which of the skills, the roles and the meter load
   in a thread, whether the project's own conversation can run a skill, and how an order maps onto a thread.
   The project keeps instructions and memory outside the repository, which the first core rule does not allow
   for state. `docs/projects-trial.md` has the steps and what to send back. The owner's account had no plugin
   enabled on 2026-12-12, so the main session could not run it.

Waiting for the owner:

- Adding the marketplace to the account, and a new session that shows whether both plugins load there.
- Which project is the pilot.
- On GitHub: the repository's description. The owner said yes on 2026-12-12, and the session's access refuses
  settings changes. The merged branch `fk-03` is gone from GitHub (seen 2026-12-12).
- Whether the skeptic gets a third verdict, "not reproduced", that keeps a possible blocker in sight. An outside
  review proposed it on 2026-12-12. It is a new rule, so it waits for a project to want it.
- Whether to run a small comparison: three solved tasks from a project's history, each given to plain Claude Code,
  to another published workflow and to the kit in a light project, nine attempts in all, graded by checks kept
  outside the working copies. The same review proposed it. It costs nine full attempts of usage, and the watched
  pilot comes first.
- Whether the kit gets numbered releases. Two outside readings on 2026-12-12 advised a reviewed release and
  updates by hand for early users. The kit's rule is no version in a manifest, so that a push reaches a syncing
  account at its next session. The README now says how to hold to a commit that has been read.
- Whether the reading roles lose their command tool. The same readings noted that the reader, the adviser, the
  inspector and the skeptic can run commands. The README now says so. Taking the tool away is untried: the
  reader and the inspector run a project's own commands.
- Whether CI holds the tool to one release. The kit's CI installs the newest release each run. Outside reviews on
  2026-12-12 found that an older release refused one property in the meter's pane and two role descriptions on
  files with Windows line endings; all three are changed. They advise a fixed release in the required run and
  a second run on the newest.
- Findings of the same reviews that are left for later, each confirmed by a reviewer and none yet by the main
  session: the progress checker (`check_progress.py`) stops at order 100, ends in a traceback on a field of the
  wrong kind, and lets two orders share a number; the meter drops the weekly window from its pane after a reply
  with only the 5-hour one, and does not start its pane if the first usage read fails. The checker goes with the
  trial of the full setup.
- Four faults of the landing script that are left open. An outside review showed each on ae12d20 in scratch
  repositories on 2026-12-12, and the main session confirmed each by reading the script, not by running it. None
  moves the remote's main branch to anything unreviewed. Until they are mended a landing is watched, not left to
  run unattended.
  1. A working branch that is level with the remote's main runs the check, is pushed and has CI asked about
     before the script says it is already in main. The refusal belongs before the first push.
  2. If only the last push, of the working branch, is refused, the script ends with status 1 and names the merge
     by its short id only. It should give the full id and say that only the branch is left to bring level.
  3. A commit made on the local main while the landing runs is moved off it when the local main is brought
     level. No branch holds it afterwards, though the reflog does. The local main should be left alone if it
     changed during the landing.
  4. If a push of main reports an error and the remote then cannot be asked, the script says the push did not go.
     It should say the outcome is not known, give the merge's full id, and say to fetch and look before a retry.
- Where the records commit goes after a landing. The land skill now says: to the main branch and the working
  branch in one push, or, where a project lets nothing reach its main branch without a run of its own, to the
  working branch until the next landing. Both come from earlier projects. The owner may want one of them only.
- Left open from an outside review of 06216bd on 2026-12-12, whose probes the main session ran and saw:
  1. The progress checker passes an in-flight entry whose fields are null and a closed goal with a null outcome,
     and ends in a traceback on a null `next`. The kit's CI only parses the checker. It needs fixture tests.
  2. The wait script reads the first 100 runs on a commit and does not say when there are more.
  3. A workflow given by its name can still be stood in for by another file's workflow of the same name. The
     file is the form the skills ask for; whether the name is refused outright is not decided.
  4. The landing script prints no run address. A record of a landing should hold the reviewed commit, the run
     and the merge on one line, so that it can be checked without rebuilding history.
  5. The builder is told to scan before its last push and pushes at each passing step. The scan belongs before
     each push.
  The same review reported two things in the meter that the main session did not run: its slash command prints a
  stored figure without the "no current reading" words, and the same reply repeated after both resets is shown as
  read just now.
- Whether a landing may name several workflows, and whether a cancelled run beside a passed one of the same
  workflow should stop it. Today one workflow is named and the mixed case is refused. Both wait for a project
  that needs them.

## The project's own rules

- A report is committed only where it names no path outside the repository and no project. [`CLAUDE.md`, "Nothing
  personal and no project named".]
- `FK-01` and `FK-02` were ordered before the light start existed, and `FK-03` has a report file for the same
  reason. From `FK-04` on, a report is the builder's return form under the order's `## Report` heading.

## The owner's decisions on the process

- 2026-12-12: the licence is MIT. The owner asked for a licence, and the main session took the one the owner chose
  for the code of an earlier project. The owner may change it.
