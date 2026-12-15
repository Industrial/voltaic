# Content hashes

`voltaic hash` gives every top-level definition a hash of **what it is**, not of
how it is written. A test result, a build or a stored state can be keyed on it,
and it only moves when the code might behave differently.

```text
$ voltaic hash src/app.vlt
answer	vh1:1b45fde08ed7870e166404d9fcfb5a9e2c41a0ea7ff0268c70426901858cf82e
doubled	vh1:5b69200a0351b65ab0db56c2c30359fe409e06620e67b287cb4043fe4e998a53
```

Each line is the definition's name, a tab, and `vh1:` with 64 hexadecimal
characters of BLAKE3.

## What leaves a hash alone

- **Renaming a local.** Parameters, bindings, lambda and loop variables, case
  and guard patterns, and the implicit `it` all become positions before hashing.
- **Reformatting.** Layout is whatever `voltaic fmt` prints, so a `fmt` run
  never moves a hash, and neither does blank space it would keep.
- **Comments.** Every comment is deleted first, so a `.vlt.md` file's prose is
  free to change too.
- **`$` against parentheses.** `Some $ n + 1` and `Some (n + 1)` are one call.
- **Imports.** An imported name is hashed as the path it names, so
  `voltaic migrate --imports` changes nothing.
- **Moving a definition** within its file, or to another file of the crate.

## What moves it

- Anything that changes the program: a literal, an operator, a call, a type.
- **The definition's own name.** Names are how other code reaches it.
- **Anything it depends on.** A definition's hash covers the hashes of the
  definitions it names in the same crate, so changing a literal moves that
  definition and every one that reaches it, and nothing else. A name from
  another crate or `std` enters by its path, not its version.

## The sidecar

```text
$ voltaic hash --emit src/        # writes src/app.vlt.hash beside each file
$ voltaic hash --check src/       # fails, naming every stale or missing sidecar
$ voltaic hash --json src/app.vlt # [{"file", "name", "hash"}]
$ voltaic hash --normalised src/app.vlt  # the tree that is hashed
```

Commit the `.vlt.hash` files and a reviewer sees exactly which definitions a
change touched, including the ones it touched without editing them.

A hash is stable for its tag. Under `vh1` it is the same on every machine and
across compiler releases; a change to the rules would mint `vh2` rather than
quietly move a `vh1`. The rules and their fixtures are
`docs/112 - 114 - Content Hashes.md` in the repository.
