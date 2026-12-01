# AGENTS.md — Advent of Code 2026 (Haskell)

Guidance for agents working in this folder. This is an **exploration**, not a
perfection project: the goal is to write readable, idiomatic, lint-clean Haskell
solutions fast. Assume the agent writes every line of code.

## What this folder is

- Part of a parent repo (`agent-of-code`) where each year subfolder explores a
  different language, entirely AI-generated.
- This folder is **Haskell**. GHC produces fast, safe code; the agent's job is
  to keep it idiomatic and clean rather than clever.
- Quality bar: **compiles warning-free under `-Wall -Werror`**, has a golden
  test against the puzzle's sample input, and a clear `solve` split between
  parsing and answering.

## Toolchain

| Tool     | Version  | Available as                                      |
|----------|----------|---------------------------------------------------|
| `ghc`    | 9.14.1   | `ghc` on `PATH` (Homebrew)                        |
| `cabal`  | 3.16.1.0 | NOT on PATH — use `~/.ghcup/bin/cabal-3.16.1.0`   |
| dep solver | (cabal) | GHC 9.14.1 + `cabal build`                         |

> **Important:** `cabal` is not on `PATH`. Prefix all invocations with the full
> path, e.g. `~/.ghcup/bin/cabal-3.16.1.0`. If you add ghcup to your shell you
> may also need `~/.ghcup/bin` first in `PATH` so `cabal` resolves to a
> matching GHC toolchain. Do not assume `cabal` works when you type it bare.

## Build & run (run everything from this folder, i.e. `2026/`)

```sh
# full build (compiles every day + all tests) under -Wall -Werror
~/.ghcup/bin/cabal-3.16.1.0 build all

# run one day's executable against its input file
~/.ghcup/bin/cabal-3.16.1.0 run day1 -- input/day1.txt

# run one day's golden test (sample input assert)
~/.ghcup/bin/cabal-3.16.1.0 test day1-test

# run every day's test
~/.ghcup/bin/cabal-3.16.1.0 test all
```

The day executables take the input file path as their first argument. If no
path is given, they default to `input/dayNN.txt` (zero-padded).

## Repository layout

```text
2026/
├── AGENTS.md               # this file
├── README.md               # human-facing overview
├── advent-of-code.cabal       # package name must NOT end in -<digits>
│                               #   (Cabal rejects version-like suffixes)
├── cabal.project
├── src/                    # one module per day: Day01, Day02, ...
│   └── ...
├── app/                    # thin per-day executables (Main.hs) + shared run
├── test/                   # per-day golden test suites
└── input/                  # puzzle inputs, file per day
```

## Conventions for every solution

1. **One day, one module** living in `src/`. The module exposes:
   - `parse :: String -> <domain type>` — turn raw input into a typed model;
   - `part1 :: <domain type> -> Int` (or the correct answer type);
   - `part2 :: <domain type> -> Int`;
   - `solve :: String -> (Int, Int)` returning both parts.
   - Keep modules pure — no `IO` in `parse`/`part`s.
2. **Executables are thin.** In `app/`, the `main` reads the file (either the
   `--input` argument or the default path), calls `solve`, prints both parts.
   All puzzle logic lives in the module under test, not in `main`.
3. **`-Wall -Werror` is non-negotiable.** Build must be warning-free.
   - Avoid incomplete pattern matches; write a `total` parser or use
     `Data.Text`, `megaparsec`, etc. as needed.
   - Don't leave unused imports or bindings — the build will reject them.
   - `head`/`!!`/partial functions: if you must use them, add a comment
     explaining why they're safe, or better, write a total alternative.
4. **Golden test per day.** In `test/`, the test suite embeds the **sample
   input** from the puzzle and asserts `solve sample == expectedPart1/2`.
   This proves the logic against the sample before you trust the full input.
5. **Package deps conservatively.** `base` plus a JSON/text parsing library
   are usually enough. Only add a dependency when it genuinely simplifies the
   code. Prefer `containers`, `bytestring`, `text`, `megaparsec` — all
   standard and dependency-light.

## Adding a new day (checklist)

1. Create `input/dayNN.txt` and paste the puzzle input.
2. Create `src/DayNN.hs` (or `src/Home/...` per layout) with `parse`, `part1`,
   `part2`, `solve`.
3. Add a new `executable dayNN` and a `test-suite dayNN-test` to the cabal
   file, mirroring an existing day.
4. Create `app/dayNN/Main.hs` and `test/dayNN/Main.hs` (copy the pattern).
5. Write the golden test with the puzzle's **sample input + expected answers**.
6. Verify:

   ```sh
   ~/.ghcup/bin/cabal-3.16.1.0 build all
   ~/.ghcup/bin/cabal-3.16.1.0 run dayNN -- input/dayNN.txt
   ~/.ghcup/bin/cabal-3.16.1.0 test dayNN-test
   ```

## Workflow notes

- **Commit early, commit often**, one commit per day.
- If the build fails on a warning, fix the warning — do not relax flags.
- Read the puzzle statement carefully; paste the exact sample input verbatim.
- Parsing is usually the trickiest part. Prefer `Data.Text` over
  `String`/`[Char]` for anything non-tiny, and `megaparsec` for real grammars.
- When a part yields a huge number, prefer `Integer` over `Int` unless the
  problem bounds clearly fit.
