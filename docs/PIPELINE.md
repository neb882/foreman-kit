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
| CI | `checks`; every push runs all of it |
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

Next, in order:

1. Run the kit in a project other than itself, from `/foreman:setup` to a landed order.
2. Run `/foreman:setup full`, and the move from a light start to a full one.

Waiting for the owner:

- Adding the marketplace to the account, and a new session that shows whether both plugins load there.
- Which project is the pilot.
- On GitHub: deleting the merged branch `fk-03` and setting the repository's description. The owner said yes to
  both on 2026-12-12, and the session's access refuses branch deletes and settings changes.
- Whether the skeptic gets a third verdict, "not reproduced", that keeps a possible blocker in sight. An outside
  review proposed it on 2026-12-12. It is a new rule, so it waits for a project to want it.

## The project's own rules

- A report is committed only where it names no path outside the repository and no project. [`CLAUDE.md`, "Nothing
  personal and no project named".]
- `FK-01` and `FK-02` were ordered before the light start existed, and `FK-03` has a report file for the same
  reason. From `FK-04` on, a report is the builder's return form under the order's `## Report` heading.

## The owner's decisions on the process

- 2026-12-12: the licence is MIT. The owner asked for a licence, and the main session took the one the owner chose
  for the code of an earlier project. The owner may change it.
