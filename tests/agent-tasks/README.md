# Agent tasks

The fixed task set for Industrial/voltaic#38, research question 1: *what is the smallest
reference that lets an assistant write correct Voltaic?* Each `NN-name.md` is one task as
it is given to the session, word for word, with the output its program must print.

The measurement is run by hand and reported, not asserted: a fresh model session cannot be
a CI gate (ruling 5 on #38). Nothing here is compiled by the test suite, which is why the
recorded answers are `.vlt.txt` and not `.vlt`.

## Protocol

1. Start two fresh sessions of the same model. Neither may read the repository, run a
   command or use the web; each writes one program per task, one attempt, uncompiled.
2. Both are given the one-line description of the language and `examples/hello.vlt.md`.
3. **Before** gets nothing else. **After** may also read the nine sections of
   `crates/voltaic-mcp/reference/`, which is what the `voltaic_reference` MCP tool serves.
4. Score each program with `voltaic check --json` (the count of `error` entries in
   `diagnostics`, `docs/JSON_OUTPUT.md`), then `voltaic build`, rustc, and run it, and
   compare what it prints with the task's expected output.

## Result, 2026-12-21

One run per condition, Claude Sonnet as the session model, compiler at this commit. The
answers are in `answers/before/` and `answers/after/`.

| | before | after |
|---|---|---|
| programs that check clean | 1 of 8 | 8 of 8 |
| compile errors, all programs | 22 | 0 |
| programs that print the expected output | 1 of 8 | 8 of 8 |
| reference read | none | 7 of 9 sections (not `lexical-structure`, not `diagnostic-codes`) |

| task | before: errors (codes) | after: errors |
|---|---|---|
| 01 hello | 0 | 0 |
| 02 sum | 1 (VLT0102) | 0 |
| 03 shapes | 3 (VLT0102, VLT0103) | 0 |
| 04 record | 2 (VLT0102, VLT0103) | 0 |
| 05 result | 7 (VLT0101, VLT0102, VLT0103) | 0 |
| 06 iterators | 2 (VLT0102, VLT0115) | 0 |
| 07 class | 5 (VLT0101, VLT0102, VLT0103) | 0 |
| 08 test | 2 (VLT0101, VLT0102) | 0 |

Every error without the reference is a syntax error: the session wrote Haskell or
MoonScript where Voltaic differs, and never reached rustc. With the reference every program
passed rustc and printed the expected output on the first attempt.

What this does and does not show:

- It is one run of one model on eight small tasks, so it shows the direction and the size
  of the effect, not a rate.
- The seven sections read are about 126 kB, roughly 32k tokens. Whether a smaller
  reference does as well is not measured; the two sections left unread are a lower bound on
  what can be dropped.
- The tasks are single-file and need no dependency. Nothing here measures a multi-file
  crate or an edit to existing code.
