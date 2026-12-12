---
name: order
description: "Write a work order and get it read before a builder gets it. Use when the main session has decided on a job for a builder, a worker or an inspector: it covers copying the template, what each part must hold, trying the checks, the read by foreman:reader, and adding the order to in_flight."
argument-hint: "[order id and a few words on the job]"
---

# Writing an order

An order is the builder's whole brief, written by the main session, small enough to finish in one sitting. The
shared rules are in `/foreman:process`; the project's settings are in `docs/PIPELINE.md`.

## Before writing

- **No decision, no order.** An order settles a decision or makes a change the project needs, and says which.
  [Work that decides nothing is not worth the usage.]
- If the brief would be longer than the diff, make the change yourself instead. [Briefing and reviewing then cost
  more than doing.]
- If the job changes how results are computed or stored, or the shape of a format, it is planned first: write its
  orders together and have each read.

## Writing it

1. Copy `docs/work-orders/TEMPLATE.md` to `docs/work-orders/<ID>-<short-name>.md`. The id is a prefix from the
   project's "Order ids" setting, a hyphen and two digits, with a small letter for a part (`HK-07`, `HK-07b`).
2. Keep the title line `# <ID>: <what it does, in a few words>` and the status line on the third line:
   `> **Status YYYY-MM-DD:** written, not started.`
3. Fill each part:
   - **Decides:** the decision, and what happens for each answer. For a build: why it is needed.
   - **Files:** what it may touch and what it may not. A builder that must touch another file stops and reports.
   - **Do:** the spec or the steps, numbered, with exact commands where they matter, and the written source a
     result is built to.
   - **Measure:** what to write down, in what units.
   - **Done when:** each check with its command, and what to produce for the look check where the project has
     one. [A check that is not written down is judged by "looks done".]
   - **Budget:** time, and any download with its size. When it runs out, the builder stops and reports.
   - **Branch and worktree.**
   - **Report:** where it goes and the table it must contain.
   - **Stop and ask:** what the builder must not decide alone.
4. An order about how something looks, sounds or feels gives the intent and the bounds, not exact figures that
   nobody has tried.
5. Keep it short: what the result should do, the figures, and the few checks that must hold.

## Trying it before it is sent

- **Try each check in "Done when" once.** Run its command on the current code, or work its arithmetic, and see
  that it can fail now and can pass once the order is done. [Checks that could not be met reached builders in
  earlier projects.]
- **Start `foreman:reader` on it** (the project's "Models" setting for the reader, else its role file's), with
  the order's path and the paths of the session, and mend the order for each point it finds. [Of the first orders sent without a read, three each came
  back for a second round over something a read would have found.] A project may limit reads to orders that touch
  its hard rules or its core; its `docs/PIPELINE.md` says so.
- An order that sets the limits of a hard rule (an exception the owner granted) is committed before the build,
  with the owner's words and date.

## Recording it

1. Commit the order file by path. A pushed order is the record; an order only in a session's memory is lost with
   the session.
2. When it is sent, add it to `docs/PROGRESS.json`'s `in_flight`: the order, with whom (agent or session, and its
   branch), when it was sent, and where its report will be. Change its status line to say it is in flight. With
   "Start" set to `light`, the "Queue" section and the status line are the record: see the process skill's
   `reference/project-file.md`, "A light start".
3. If a deciding CI run is in progress on the branch you would push to, and a new push would cancel it, keep new
   order files out of the tree (unstaged and uncommitted) until that run has ended.

## The status line

The third line of every order, dated, in one of these forms. Whoever changes an order's state changes its line in
the same commit.

| State | Line |
|---|---|
| written | `> **Status <date>:** written, not started.` |
| in flight | `> **Status <date>:** in flight on branch <branch>.` |
| held | `> **Status <date>:** held on <what>.` |
| merged | `> **Status <date>:** built and merged at <merge>. Report: docs/reports/<ID>.md.` |
| done, no build | `> **Status <date>:** done (investigation) at <commit>. Report: docs/reports/<ID>.md.` |
| superseded | `> **Status <date>:** superseded by <ID> (<merge>).` |

An order with parts gives one line a part. A later round goes into the order file under a heading
`## Round <N>`, dated, and to the same builder (`/foreman:send`).

Next: `/foreman:send`.
