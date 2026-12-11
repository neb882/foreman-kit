# How documents are written

The owner's rules for every document: orders, reports, the progress file, the log, the project's own documents.

## Words and shape

- Plain words. Say what a thing does. One statement a sentence.
- No em-dash chains and no arrows in prose.
- Tables for facts with columns, lists for lists, sentences for the rest.
- Headings that say what the section is.
- A rule gives its reason in square brackets after it, so that the rule can be dropped once the reason no longer
  holds. Keep the reason a source gives; do not invent one.
- Nothing that is not built is promised without "not built yet".
- Write less. A progress entry is two sentences: what landed and where its report is.

## The standing of every figure and claim

Every figure and every claim about a result carries its standing where it first appears, and its evidence lives
in one file that the claim names. A project names its own set of standings in its `docs/PIPELINE.md`. One
project's set:

| Standing | Means |
|---|---|
| described | as a cited source describes it |
| matched | a person tuned it against their own experience |
| rated | blind ratings back it |
| guessed | nobody has checked it |
| not built yet | it does not exist |

No agent's opinion raises a standing. Do not claim more than the project can back.

## Reports

- The raw numbers as a table, and the exact lines of output a conclusion rests on. Give the command's output,
  not a summary of it.
- **Verified** and **Not verified**, kept apart. [A report that blurs them is read as all verified.]
- A report never claims a check that was not run, and says what was not done.
- What was produced for the look check, by path, with what each shows, and anything that surprised.
- An agent writes its full detail to a file and returns a short summary in a fixed form. [Long reports fill the
  main session's context, and a fixed form shows at once which line is missing.]
- No user names, computer names or home-folder paths: write `<home>`. [The repository is public and its history
  keeps everything.]
- A report is history: it says what one order found, as of its date, and is not corrected later, except by a
  dated note where the order's state changed. Where a report and today's code disagree, the code wins.

## The log

`docs/LOG.md`, newest first. A header for each day (`## YYYY-MM-DD`), then one line for each thing that landed or
was decided, as `- HH:MM: what happened, and where its record is.` Read the time from the clock (`date -u +%H:%M`)
before writing it, never from memory.
