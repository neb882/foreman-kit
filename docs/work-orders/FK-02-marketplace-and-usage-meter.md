# FK-02: the marketplace file and the usage-meter plugin

> **Status 2026-12-11:** built in one round and read by the main session. The paths and project names of the order
> as sent are replaced here by `<project N>`, `<kit>` and `<scratch>`. Its report is not in the repository.

**Folder:** `<kit>`. Files: `.claude-plugin/marketplace.json`, everything under
`plugins/usage-meter/`, and `.gitignore`. Nothing under `plugins/foreman/` (another builder is writing there now) and
nothing under `docs/`. **For:** a builder. **Budget:** about 40 minutes. **Commits:** none. Write
the files and report; the main session reads every file, then commits.

## Why

The owner's usage meter is a Claude Code mod that is copied, byte for byte, into three repositories, and each new
session installs it by hand because a mod is not loaded from a repository. Anthropic's documentation (read
2026-12-11) says a plugin added to a claude.ai account at claude.ai/customize/plugins, from a marketplace in a
GitHub repository, is downloaded when a cloud session starts. This order makes the repository such a marketplace and
moves the meter into it, so that there is one copy and no hand install.

## Do

1. **The marketplace.** Write `.claude-plugin/marketplace.json`: `name` "foreman-kit", `owner` `{"name": "the
   owner"}`, and two plugins: `foreman` with `source` `./plugins/foreman`, and `usage-meter` with `source`
   `./plugins/usage-meter`, each with a one-line `description`. No `version` anywhere [with none, a new commit is a
   new version]. The docs: paths start with `./`; an entry's `name` equals the plugin manifest's `name`.
2. **The meter.** Copy `<project 4>/.claude/mods/usage-meter/` to `plugins/usage-meter/` with
   `cp -a`, every file, the hidden `.claude-plugin/` folder included.
   Change no line of `hooks/register.tsx`, `hooks/hooks.json`, `types/index.d.ts` or `tests/usage.test.tsx`: the
   plugin keeps its name `usage-meter`, so the tool keeps the name `mcp__usage-meter__usage` that the owner's
   projects already use. Show `diff -r` of the two folders in your report. In `.claude-plugin/plugin.json` remove
   `version` if the validator allows it and keep it if `claude plugin validate` or the tests then fail; say which.
   If the folder gains engine-written files when you validate (`.claude-plugin/types/`), add them to `.gitignore`
   and say so. Report every warning the validator prints, about `types` or anything else. If a command writes
   a file into `plugins/foreman/`, leave it, add its pattern to `.gitignore` and name it in your report.
3. **Its README.** Rewrite `plugins/usage-meter/README.md`: what the meter shows and the tool it gives (keep the
   source README's description); that it is now installed once for the account and how (the main session writes the
   steps into the top-level README; point there in one line); how to try it in one session with
   `claude --plugin-dir`; how to run its tests. The repository is public: no names of people, no project names, no
   model identifiers, no home-folder paths; the person it belongs to is "the owner". Plain words, one statement a
   sentence, no em-dash chains, no arrows in prose.
4. **Check both.** Run and give the output of:
   - `claude plugin validate <kit>/plugins/usage-meter`
   - `claude plugin test <kit>/plugins/usage-meter` (the source README says 4 tests)
   - `claude plugin validate <kit>` (the marketplace). `plugins/foreman` may be half written while
     you run it: report an error that comes from that folder as "from the other builder's folder" and do not touch it.
5. **Does a mod load from a plugin folder outside the session's mods folder?** Read `claude --help` and
   `claude plugin --help` for `--plugin-dir`. If a short headless run can show it without a person present (for
   example `claude -p --plugin-dir <kit>/plugins/usage-meter "Call the usage tool and print its
   answer"`, with a two-minute limit), run it once and give the output. If it asks for a login or an approval, stop
   there and report what it said. Do not change any setting to get past a prompt.

## Done when

The five steps are done and the three commands' outputs are in the report. A step that could not be done is
reported with what stopped it.

## Stop and ask

Stop and report, changing nothing more, if the meter's tests fail on the unchanged copy, or if the validator wants
a change to `register.tsx`.

## Report

Write the report to `<scratch>/FK-02-report.md`,
not into the repository [the repository is public, and this report names paths and a project]. It holds: the files
written; `diff -r` against the source; each command and
its output; verified and not verified kept apart; questions. Return a summary of at most 300 words.
