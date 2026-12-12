# usage-meter

A Claude Code mod that shows the plan's 5-hour and weekly usage in a pane and the status line. It toasts as the
weekly window passes 50, 75 and 90 percent. It gives the session a tool, `mcp__usage-meter__usage`, that the session
reads before starting agents or other heavy work. It reads only the session's own rate-limit windows. Nothing
leaves the session.

## Installing it

The plugin is installed once for the account, from this repository's marketplace, and then every cloud session
loads it. The steps are in the top-level README of this repository.

In a terminal session, one line installs it:

```
/plugin install usage-meter --marketplace neb882/foreman-kit
```

## Trying it in one session

```sh
claude --plugin-dir plugins/usage-meter
```

Call the tool once to confirm it answers. It is empty until the session's first API response. When the engine
gives it no windows, its answer starts with "No current usage reading" and then shows the last stored reading, if
there is one, as stored. A reply with no weekly window ends with "No weekly reading in this reply."

## Checking it

```sh
claude plugin validate plugins/usage-meter
claude plugin test plugins/usage-meter
```

The test command runs 5 tests from `tests/usage.test.tsx`.

## Files

- `.claude-plugin/plugin.json`: the manifest. It names no version, so each commit is a new version.
- `hooks/hooks.json` and `hooks/register.tsx`: the hooks, the tool, the pane and the status line.
- `types/index.d.ts` and `tsconfig.json`: the types the engine checks the hooks against.
- `tests/usage.test.tsx`: the tests.

The same files were first kept as a hand-copied mod in more than one repository. This copy is the source. A
project's own copy is removed when the project moves to the kit.
