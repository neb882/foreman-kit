# A second model, through the repository

A project may give work to a model from another maker, run by the owner in that maker's own tool. One earlier
project did, for more than fifty requests. This file holds what it learned. It is one project's experience, not five.

## Why it goes through files

- Each model stays inside its own maker's tool, signed in as the owner there. Neither drives the other. [Driving
  one maker's tool from another maker's agent with the owner's login may be against its terms. The owner reads the
  terms before anyone tries that route. The other route is a paid key, which is the owner's money.]
- The repository is already how the main session and its builders speak: a request goes in as a file and an
  answer comes back as a file.

## What it is for

Ask it only for what this side cannot do or cannot settle:

- **What it can take in and this side cannot:** a whole video, sound, or anything else the main session's model
  does not perceive.
- **How something was made:** the technique behind a reference, with the evidence, mapped to the steps this
  project could build.
- **A second reading** of a plan or a diff by a model from another maker.
- **Reading sources:** checking a figure against the paper it is said to come from.

Nothing is asked that a script, or the main session's own look, can settle.

Its answers are descriptions and opinions. [No agent's opinion counts as evidence that a result is good.] What
code can measure is measured by code and never left to its description.

## The files

- A request is `docs/exchange/NNN-short-name.request.md`, written by the main session. It says what to look at,
  where it is, what to answer and in what shape.
- The answer is `docs/exchange/NNN-short-name.reply.md`, written by the other model on a branch of its own, kept
  for replies only. The main session reads it there and merges it.
- Requests are numbered in the order of their worth, and the other model takes the lowest number first. [Its
  allowance can run out, and it should have been spent on the most useful.]
- Files that cannot be committed stay on the owner's computer in a folder git ignores. A request names them by
  file name only.
- Every rule of the repository binds a reply, and the check for forbidden content runs before the other model
  pushes. Its commits carry a fixed name and a no-reply address that is nobody's. [The history is public.]

## Writing a request

- **One sitting a request:** one input or one pair, with every question it can answer. [Each request costs the
  owner's computer an hour or more.]
- **Say what is already known,** so that nothing is asked twice.
- **Open with a check that the model really takes the input in:** it states the input's length and what is in it
  at a time the request names. If it cannot, it says so and stops. [A model that reads only a few still frames of
  a video would otherwise answer from guesswork.]
- **Ask for measures:** times in seconds, sizes as a share of the whole. Do not ask whether a result is good.
- **Ask the owner for its meter** before queueing more, and size the requests to what is left.

## When it builds

A request may be a build job, where only this model can do the work: tuning by ear, or bringing a result nearer a
reference by watching both. It is then held as a builder is:

- its own branch, made from the main branch and never the main branch itself;
- the files the request names, and no others;
- the project's tests pass before a push;
- the reply gives the branch and its head commit, each check with its command and last line, and what was not
  verified;
- the main session reads the whole diff and merges it, or sends it back.

## What the owner does

The owner starts the other model in its tool, in a worktree of its own made from the main branch, and gives it a
standing brief: read the project's rules and this exchange's rules, answer each request that has no reply, commit
only replies to the replies branch, never push the main branch, and look again when there is nothing to answer.
[Two agents in one working folder pull it from under each other.] The brief chooses the model's deeper setting and
not a mode that hands work to a faster, weaker one. [Requests are few, and the watching and listening is the
work.]
