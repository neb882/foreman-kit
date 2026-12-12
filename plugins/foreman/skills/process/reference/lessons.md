# Lessons about the process

Every lesson the earlier projects recorded about how the work is run, as what went wrong and the rule that came
of it. A rule in the kit's other files gives its reason in brackets; this file keeps the fuller story. A lesson
recorded by more than one project appears once.

## Orders and briefs

| What went wrong | The rule that came of it |
|---|---|
| The first orders sent without a read each came back for a second round over something a read would have found. The reads of two later orders found faults in both, and one was split in two. | An order is read by an agent on the builders' model before it is sent, and the main session mends what the read finds. |
| Three orders in one project, and one in another, held a check that could not be met. | Each check in "Done when" is tried once before the order is sent. |
| Without written checks a session stopped at the first result that looked like progress. | Every order has "Done when": each check with its command. A check that is not written down is judged by "looks done". |
| Work that decided nothing still cost usage, and the owner's electricity on their computer. | No decision and no change to the tool, no order. Each order names the decision it settles or the change it buys. |
| Two orders were building while `in_flight` was empty, and one carried an exception to a hard rule that only its brief in a session's scratch folder held. A fresh session could have picked up neither. | An order is a committed file before its build, and enters `in_flight` when it starts. A brief that sets a hard rule's limits is committed as an order. |
| Cautions piled up wherever context carried over, and agents that followed them all asked for approvals nobody needed. | A brief says what needs no approval as well as what is forbidden. A caution stays only while its reason holds, and a reviewer's conditions apply to the order it reviewed. |
| A planner's queued jobs kept running after it reported, holding builders up. | A brief says: stop your queued jobs before you report. |
| Three orders about how a result should look gave exact figures that nobody had tried, and each cost a round. | An order about how something looks, sounds or feels gives the intent and the bounds, and the builder finds the figures. |
| New order files pushed to a branch cancelled the whole CI run that was deciding a merge, three times in a day. | While a deciding run is in progress, new order files are kept out of the tree until it ends. |
| The main session answered each ask literally and in small steps, and each step cost a full cycle of checks and a deploy. | Answer the cause, not the ask. Take one larger step where the checks allow, and measure what ships. |
| Both plans of one milestone needed a full round of an adviser's corrections (11, then 12, all accepted). | Plans are written by the strongest model as a fresh agent that reads only the repository. That also tests that the repository holds everything a new session needs. |
| A check by a different model of a plan's orders found three breaks of a hard rule and an inverted formula. | Orders are read before a build by a model other than the one that wrote them. [A different model does not share the writer's blind spots.] |

## Building and testing

| What went wrong | The rule that came of it |
|---|---|
| Four builders each running every test on four shared cores took 10 to 15 minutes a run, and CI ran the same tests again on a clean machine in under five. | A builder runs the tests of what it touched and the quick checks; CI runs the whole suite. |
| A break of the same length, restored within the second, left a compiled copy of the broken file in use, and a full run then showed failures in code that was right. | When code is broken to test the tests, caches that trust a file's size and time are turned off. |
| Two builders each ran a heavy job at once against a written rule, because neither could see the other's, and a job was killed for memory. | One heavy job at a time, enforced by a lock in a script, not by a written rule. |
| In a cloud session with several repositories, the repository's settings file loaded only its plugin keys: its permission rules and hooks did not apply. | A rule that must hold every time lives in the project's code, tests or CI, not in settings. |
| A rebased branch had to be pushed under a second name. | A pushed branch is never rebased: the main branch comes in by a merge. |
| A commit that a branch was made from was amended, and the main branch took the old commit back by a merge. | A commit that is pushed, or that a branch was made from, is never amended: it is mended by a new commit. |
| Two branches that each raised a number shared by every branch conflicted on that line at every merge. | A number all branches share (a cache or version number) is set at the merge, never on a branch. |
| A reader's scratch files, left at the top of a checkout, were committed by `git add -A`. | Commit by path. Scratch files go under a scratch folder, never into the checkout. |
| Times measured inside a sandbox read many times slower than the code ran outside it. | Timing is measured the way the code really runs, and the report says how. |
| What the real service answered differed from its documentation, and an interface had changed since the code was first written. | What the real service answers outranks its documentation: the code follows the answer and a test pins it. Before code that calls an outside service is changed, its current documentation is read, not remembered. |
| A stand-in that failed differently from the real thing tested a path no user would take. | A stand-in fails the way the real thing fails. |
| A change passed every test against a stand-in and failed on the real hardware. | Where only the real thing can confirm a change, a goal closes only on that confirmation. |
| A deploy failed on a step two major versions behind the step after it. | Versions of CI steps are looked up, not remembered. |
| Downloads in CI failed four runs in a row on a short-lived server error, and three retries gave up within seconds. | Downloads in CI are retried for up to two minutes. |

## Reviewing and checking

| What went wrong | The rule that came of it |
|---|---|
| A summary named the large changes and left out small ones. | The main session reads the whole diff it merges. |
| A local pass said nothing about a fresh checkout. | CI is the inspection, and the main session reads the run on the head commit itself: its conclusion and its head SHA. |
| A run cancelled by a newer push left the final job skipped, and skipped is not a pass. | Only the job that stands for the whole run, with the conclusion success, counts. |
| A third of runs tested a commit already tested, and a progress commit pushed on its own left a head with no run to read. | A commit is tested once, on its push. A merge and the progress commit on top of it are pushed together. Since the landing script pushes the merge itself, the records commit follows in one push to the main branch and the working branch. |
| One run hit its time limit and was cancelled with no log, though the same code passed before and after. | Before a time limit is raised, the suite's time on the runner is looked at. |
| A test that fails one run in twenty was hidden by running it again. | A failed job is never run again for a pass. The flaky test gets its own order. |
| A full workflow of about 28 agents found 20 issues, one of them major. A re-review of reviewed, merged work by four agents found 3 real issues, none major. | Size the process to the risk: one reviewer for a large or risky change, and the full workflow only for big integrations. |
| Two of three findings that slipped past single reviewers were checks whose own tests could be gutted unnoticed. | A reviewer breaks each new check three to five ways and runs the tests that cover it. |
| A reviewer that could edit could quietly fix what it reviewed. | A reviewer edits only to break code, restores each break and never commits. |
| A skeptic refuted a "major" crash that would have cost a pointless fix. | Each major finding that would change code goes to a skeptic before anyone fixes it. A test gap the reviewer proved goes straight to the fixer. |
| An inspector's words contradicted a builder's measurement four times, and the measurement was right each time. | A report's claim is set beside its own numbers before anything is closed on it. An inspector reports numbers, not readings of them. |
| A request that succeeded still produced a wrong result. | Whoever reports on an output opens it. |
| The main session told the owner what a file held after measuring something else that fed it, and the file did not hold it. | What is sent to the owner is itself measured before it is sent. |
| Reviews of a few still samples missed what the whole showed, and nobody met the result as a person would before the owner did. | Reviewers look at the whole moment as a person meets it, not two or three samples. |
| A fault that showed only over the whole result was missed for a whole revision, because each order measured only its own part. | A check that matters over the whole result is run over the whole of it before a person sees it. |
| An adviser's tamer proposal was set beside a bolder one, and the owner chose the bolder. | The adviser advises and does not direct. It judges against the plan and the owner's wishes, not its own taste. |
| A null result from too few cases could have stopped a good idea being tried again. | A bar is fixed before the numbers are seen, and "inconclusive" is a third verdict with the condition that reopens it. `dead_ends` holds refuted ideas only. |

## Sessions, machines and usage

| What went wrong | The rule that came of it |
|---|---|
| A builder was started in the background and the session ended its turn. The machine was given back three times, and one order took three hours. | Sub-agents run in the foreground where an idle machine would be given back. A builder that pushes its own branch after each step loses only work in progress if the machine goes. |
| A cloud container with nothing tracked was given back a few minutes after a turn ended, killing a detached job five times in two hours. While CI ran, an idle container was given back too. | Long jobs run as tracked tasks, never detached, and a wait on remote work keeps a tracked local task running. |
| A machine restarted mid-run, and the memory-backed folder and every process went with it. | Anything a later step needs is kept out of memory-backed folders, and long jobs are made resumable. |
| Files kept outside git did not survive the machine being given back. | Everything needed later is pushed before a turn ends. |
| A message sent while a workflow ran stopped its agents. | Work resumes from the failure instead of starting over. |
| A verifier hung for an hour, and twice a quiet log during a long run was a false alarm. | A stall is 20 minutes with no commit, no new output and no heavy job running. |
| A later check-in cost many times as much once the main session's cache had lapsed after an hour. | Check-ins are at most 50 minutes apart and never in a tight loop. |
| A scheduled check-in was refused with "access denied" once the main session was tied to the owner's trusted devices, and never ran. | The wake-up is a tracked watcher inside the session, which also keeps its machine from being given back. |
| The main session's chat went offline for stretches and check-ins arrived late. | Work from commits and their times, not from when something was expected. |
| A worker refused its orchestrator's messages until the owner vouched for it. | The owner tells a new session once, in its own chat, that messages starting "Message from the orchestrating session:" come from the session they appointed. |
| Replies between sessions were refused until a trusted device was used, and a worker's message to the main session stopped to ask the owner. | No session waits on a reply. Orders and reports travel through the repository, and the owner relays what cannot. |
| Firing a scheduled task to reach an existing session started new, empty sessions instead. | An existing session is messaged with a tool that delivers into that session. |
| A session could push only to its outcome branch, which was not the one asked for. | A session's outcome branch is read from the session, not assumed. |
| A planning session ran at a lower effort than meant, because the model's default was lower and the call that started it could not set effort. | Effort is set where the tool reads it, and checked. A setting that overrides every agent's own effort is never set. |
| Switching the main session's model read the whole chat again at full price. | The main session's model is changed between sessions, with a handoff. |
| A sub-agent's cache lasted five minutes, so each wait on a long suite re-sent its whole context. | Where the tool offers it, an agent that waits on long jobs gets a longer cache. |
| Long reports filled the main session's context and forced a compaction. | An agent writes its full detail to a file and returns a short summary in a fixed form. |
| A new session had no way to read the usage until the owner relayed the meter from the old one. | The usage meter is installed in every session, from a copy kept where a new session can find it. |
| A fixed usage threshold written into the process, and a rule to use the week up, were both tried and dropped. | The owner names the limits for a stretch of work and the project's file records them. Reaching the plan's own limit only pauses the work. Usage credits are never drawn on. |
| Builders started with no model named ran on the main session's model, and one had to be stopped and started again. | Every agent is started with its model named in the call, and the model is checked after a restart. |
| Five builders on four shared cores slowed every job many times over, and three that shared one file conflicted at each merge. | A file that several orders must change has one builder at a time, and the number of builders is set by what the machine and CI can carry. |
| Thirteen orders built one at a time took 11 hours. | Orders whose files do not overlap run side by side, each in its own worktree. |
| Work split across agents costs several times the tokens of one agent doing it, and code has fewer parts that can truly run side by side. | At most the project's number of builders at once. Anything touching the core runs alone. |
| A third failure in a goal meant the idea was wrong, not the attempt. | A goal gets at most three rounds of change-and-confirm, then goes to the owner with what was tried. |
| The strongest model costs about twice as much a token, and most of the main session's turns are reading reports and merging. | The owner chooses the main session's model. Where it is not the strongest, the strongest is asked for judgment one question at a time. |
| Each deploy took about 25 minutes of CI. | The main branch takes merges in batches, at most twice a day, unless the owner is waiting on one change. |
| Agents of other vendors, each given an order, stopped before pushing anything. | Orders go to the project's own sessions. |
| A cloud session's git proxy refused a tag push. | A refusal by policy is not retried or routed around. The owner makes tags and releases. |
| A builder left a scratch branch on the host that no session could delete. | Remote branches are deleted by the owner, who is told. |
| The disk filled twice. | At each merge the worktree and the order's scratch folders are removed. |

## Privacy and the owner's computer

| What went wrong | The rule that came of it |
|---|---|
| A worker's logs were full of the owner's folder names, and one paste would have published them for good. | A check fails on a home-folder path, a computer's name, an email address or a session's identifier in any tracked file. It runs on every branch, and again on the merge. Reports write `<home>`. |
| A builder's report named private data by a short prefix, and a committed review named items it should not have. A later rewrite of the whole history changed every commit's hash. | Reports are scrubbed before they are committed, and a project's privacy scan runs before every push to the main branch. |
| Reports left in a session's scratch folder vanished with the container, and a document cited evidence nobody could check again. | Reports are committed under `docs/reports/`. |
| One plain merge on the owner's computer was pushed with the owner's own name and address. | Every commit there, merges included, carries a fixed identity set on the commit, and `git log -3 --format='%an %ae | %cn %ce'` is read before a push. A test fails on any commit whose address is not a fixed one. |
| A worker kept stopping for permission on routine commands. | Its routine commands are allowed in that checkout's settings, written as plain single commands, since a line of several runs unasked only if every one is allowed. |
| A cloud session that borrowed a folder on the owner's computer was offered none. | The worker is a session on the owner's computer itself, in its own checkout. |
| Two sessions could each "fix" the same thing in different ways. | One place decides: the main session changes the code, and a worker only measures and reports. |
| A message is what someone said happened; the branch is what happened. | A report is read on its branch before it is merged. |
| A checkout kept no remote-tracking branches, and the landing script, which merged `origin/<main>`, stopped before the merge. | A script fetches a branch by name and uses `FETCH_HEAD`, and its test runs in a checkout of that kind. |
| A commit left on the local main and never pushed would have gone to the remote's main with a landed branch, unread. An outside review found it. | The landing script refuses, before any push, when the local main holds what the remote's does not. |
| A commit added to a branch after its review would have been landed with it, unread. The same outside review found it. | The landing script is given the full id of the commit reviewed and refuses when the branch is elsewhere. |
| The meter once answered that it had no reading yet, late in a week that was nearly spent. | No reading is not a reading of spare usage: it is read again, and nothing new starts until it answers. |
| The meter answered an empty reply with its last stored reading, in the same words as a current one. An outside review found it. | The meter's answer starts by saying it has no current reading, and a test holds it to that. |
| The landing script took the caller's word that CI had passed, and the wait script ended with status 0 on a failed run. Two outside readings of the kit found it. | The landing script asks the host about the reviewed commit and merges only on a passed run of the workflow the project names. The wait script's status says how the runs ended. |
| A merge that did not go, or a push of the main branch that the remote refused, left the checkout on the main branch with a half-made or unpushed merge, and the next try was refused. The same readings found it. | The merge is made in a spare worktree, and the checkout stays on the working branch. |
| Two changes that each passed were merged cleanly by the landing script and failed together on the main branch: one was on main, unseen by the branch's run. An outside review showed it in a scratch repository. | The landing script refuses a reviewed commit that does not hold the remote's main, so what lands is the files CI ran on. |
| A quick check that left a file in the tree made the landing fail after the main branch was pushed. The same reviews found it. | The landing script looks at the tree again after the check and stops before any push. |
| A passed run of another workflow file that carried the same name let a landing through in a scratch repository, and after a landing the working branch's run could stand in for the main branch's. An outside review showed both. | The workflow is named by its file. After a landing the wait names the main branch too. |
| The records commit made after a landing went out with a plain push. It reached the working branch only, and a fresh clone of the main branch still said the order was in flight. The same review showed it. | The records commit is pushed to the main branch and the working branch in one command, and the status line is read back from the remote before the order is called closed. |
| A checkout switched to another branch while the landing script asked the host had that branch moved to the merge. The same review showed it. | The script looks again at where the checkout is after it asks and after it pushes, and moves nothing in a checkout that has left the working branch. |
| The kit's own scan passed over one folder and over new files at the root, and called a list of private words it could not read a pass. The same review showed it with planted files. | A scan covers every file but the ones it names, and a scan that cannot run is a fault. |
