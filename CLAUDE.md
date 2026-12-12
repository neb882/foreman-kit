# foreman-kit

Two Claude Code plugins that hold the owner's way of running planned work: `plugins/foreman` (roles and skills) and
`plugins/usage-meter` (a mod). `.claude-plugin/marketplace.json` makes the repository a marketplace for both.
`README.md` says how they are installed and used.

## Checks

Run all of these before a commit, and commit only if they pass:

```sh
claude plugin validate plugins/foreman
claude plugin validate plugins/usage-meter
claude plugin validate .
claude plugin test plugins/usage-meter      # 5 tests
sh tools/check.sh                           # the word scan and the line limits below
sh tools/test_check.sh                      # that scan, on a copy with one fault planted at a time
sh tools/test_wait.sh                       # the wait script, against a stand-in for the host (`tools/gh_stub.sh`)
sh tools/test_land.sh                       # the landing script, against a scratch remote and the same stand-in
```

Every push runs the same commands in the `checks` workflow (`.github/workflows/checks.yml`). After a push, read the
run on the head commit. The workflow scans for the names of the owner's projects only where the repository has the
secret `FOREMAN_PRIVATE_WORDS`; without it, that part of the scan runs only on a machine that has
`tools/private-words.txt`.

## Hard rules

Each rule gives its reason in brackets, so that it can be dropped once the reason no longer holds.

- **Nothing personal and no project named.** No names of people, emails, user names (the repository's own address
  aside), computer names or home-folder paths. The person the kit belongs to is "the owner". No file names one of
  the owner's projects or says what one is about: write "an earlier project". [The repository is public and its
  history keeps everything. Some of the projects the rules come from are private.]
- **No model identifiers in prose.** A role file's frontmatter may carry an alias. Prose says "a smaller model" or
  "the strongest model". [Models change faster than the process does.]
- **Nothing invented.** A rule, a section or a lesson goes into the kit when a project has used it and it has
  earned its place there. A new idea is tried in a project first. [The kit's worth is that every line was paid
  for.]
- **Generic, not gutted.** A rule is written so that it holds in any project, and what only makes sense with one
  project's detail stays in that project's `docs/PIPELINE.md`.
- **Short.** A `SKILL.md` is under 150 lines and a role file under 70. Detail goes into a skill's `reference/`
  folder. [A skill's whole text is loaded when it is used, and a role's at every start.]
- **`plugins/usage-meter` keeps its name and its tool's name,** `mcp__usage-meter__usage`. [The owner's projects
  name the tool in their own rules.]
- **No `version` in a manifest.** [With none, each commit is a new version, and an account that syncs the
  marketplace gets it at its next session.]
- **`main` is pushed from a local merge or commit,** never with the host's merge button. A pushed branch is never
  rebased or force-pushed. [The host signs a merge it makes with the account's email.]

## Writing

Plain words. One statement a sentence. No em-dash chains and no arrows in prose. Tables for facts with columns,
lists for lists, sentences for the rest. Headings that say what the section is. Nothing that is not built is
promised without "not built yet".

## How the kit itself is worked on

With its own process, as a light project: `docs/PIPELINE.md` holds its settings and its queue. An order goes in
`docs/work-orders/`, is read before it is sent and is built by a builder, and every file is read by the main
session before it is committed. A report that names paths or projects is not committed.
