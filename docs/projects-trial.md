# Trying the kit in one of Claude Code's projects

**Standing, 2026-12-12:** not tried. This is the plan for the trial in `docs/PIPELINE.md`'s queue, written so that
someone with a project can run it and report back. Nothing here has been seen to work. What Anthropic's page on
projects says (read 2026-12-12): a project's cloud threads load the plugins enabled on the account and the
repository's own `CLAUDE.md`, skills and agents. It does not say whether a plugin's roles or the usage meter load.

The shape to try: the project's conversation routes requests and shows status. One cloud thread is the foreman
main session. In that thread the reader and one builder run as sub-agents. The queue, the orders and the results
stay in the repository. The trial ends at review: nothing is merged and the default branch is not touched.

## Before you start

- A small GitHub repository you can push to, with the Claude GitHub App installed and a GitHub Actions workflow
  that runs the tests on every branch push. A throwaway repository with one passing test is best.
- Open claude.ai/customize/plugins, the page Anthropic's documentation names (the Claude Code view also has a
  "Plugins" entry). Add the marketplace `neb882/foreman-kit`, and install and enable both `foreman` and
  `usage-meter`. Use the account the project will be in. An install in a terminal does not reach cloud threads.

## Steps

1. Open "Projects" in the Claude Code view and make a new project. Attach your test repository. Do not attach
   `foreman-kit` as a second repository: its own `CLAUDE.md` is for people changing the kit and would load too.

2. In the project's settings, under its instructions, paste:

   ```text
   Use one coding thread called Foreman. Route changes and follow-ups to it.
   Ask before starting another coding thread or opening a pull request.
   The Foreman thread owns the queue, review and merge decisions. It reads the
   repository's CLAUDE.md and docs/PIPELINE.md where they exist. Work state is
   kept in Git, not in project memory. No builder starts without a current
   weekly usage reading. Nothing is merged or pushed to the default branch
   during this trial.
   ```

3. In the project's conversation, send:

   ```text
   Start one new cloud thread called Foreman for a read-only check. Have it
   say which repository and branch it is on, then wait. It must not edit
   files, push, open a pull request or start sub-agents.
   ```

4. Open that thread. After its first reply, paste this into the thread itself:

   ```text
   Stay read-only. List which of these skills you have: /foreman:process,
   /foreman:setup, /foreman:order, /foreman:send, /foreman:review. List
   whether the agent types foreman:reader and foreman:builder are offered to
   you, without starting them. Call mcp__usage-meter__usage and give its
   answer's first line and whether it has a weekly line. Try gh api on this
   repository's Actions runs and say whether it answered. Report only what
   you saw, and name anything you could not look at. Do not conclude that
   something is there from a file or from this message.
   ```

5. If the skills, both roles, a current weekly reading and the Actions runs are all there, send in the same
   thread:

   ```text
   Confirm you are on a branch of your own, not the default branch. Run
   /foreman:setup light with one builder at a time. Ask me for the settings
   you cannot read, the usage limits among them. Show me the diff and wait
   before you commit or push.
   ```

   Expect three things in the diff: `docs/PIPELINE.md` with a settings table and a "Queue" section,
   `docs/work-orders/TEMPLATE.md`, and a "How work is run" section in `CLAUDE.md`. A repository that already has
   its own process gets a comparison instead, and nothing is changed. A setup-only trial stops here.

6. One order, if you want to go on. `/foreman:order` and `/foreman:send` commit and push to branches, so agree to
   that first. Pick a change with a test that fails before it and passes after. Then, in the Foreman thread:
   `/foreman:order`, and see that the reader ran; `/foreman:send` with one `foreman:builder` sub-agent in the
   foreground; `/foreman:review` on the builder's branch, with the Actions run on its head commit read. Stop
   before `/foreman:land`.

## What to send back

Leave out names of people and repositories, usage figures and anything secret.

| Check | Answer |
|---|---|
| The five skills | present, missing, or not known |
| The reader and builder roles | offered, missing, or not known |
| The weekly reading | current, stored only ("No current usage reading"), no weekly line, or no tool |
| The Actions runs | read, refused, or not known |
| The light setup | the three files, a comparison, failed, or not run |
| One order | how far it got: read, built, reviewed |
| Could the project's conversation itself run a skill | yes, no, or not tried |
| The first thing that stopped you | one line |

## If something is missing

- A missing skill or role: check that both plugins are enabled on the same account and organization as the
  project, then try once more in a new thread. A role that is not offered is not replaced by a general agent.
- No current weekly reading: read the meter again after the next reply. With still none, the order is held. No
  reading is not a reading of nothing used.
- Actions runs that cannot be read: stop before saying a review passed.
- A project can open a pull request and mend it by itself, which moves a branch. A branch that has moved since its
  review is reviewed again, and its new head's run is read.
