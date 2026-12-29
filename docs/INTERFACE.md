# The interface file

Reference for the `.sig` file beside every Voltaic source, as of voltaic 4.0
(Industrial/voltaic#529). The design and the reasons are
[doc 143 §1](<143 - The Workspace and the Freeze.md#1-529--one-interface-file-per-source-file>);
this page is what a reader or a writer needs to know, and is the contract
`voltaic semver`, `voltaic refactor` and any other consumer build on.

The renderer and the reader are one page of Rust-generating Voltaic:
[`crates/voltaic-lattice/vlt/sidecar.vlt.md`](../crates/voltaic-lattice/vlt/sidecar.vlt.md)
(`render_sidecar`, `render_body`, `render_hashes`, `read_sidecar`, `interface_version`,
`assess`). The driver adds the facts it reads off the syntax tree and writes the file:
[`crates/voltaic-driver/vlt/interface.vlt.md`](../crates/voltaic-driver/vlt/interface.vlt.md)
(`complete_interface`, `interface_text`). A consumer in Rust calls
`voltaic_lattice::read_sidecar(&text)` and gets a `voltaic_lattice::Sidecar`; it should not
parse the text itself.

## 1. Where it is, and who writes it

| | |
|---|---|
| name | `<source>.sig`: `point.vlt.sig` beside `point.vlt`, `point.vlt.md.sig` beside `point.vlt.md` |
| written by | `voltaic fmt` (when the file exists, or with `--sidecars`), `voltaic sig --emit <file>…`, `voltaic gen` |
| checked by | `voltaic fmt --check` and `voltaic sig --check <file>…`: `VLT0901` when it disagrees with its source |
| tracked | yes, in git (doc 138 Q25). A merge conflict in one is never resolved by hand: run `voltaic fmt` on the merged source |
| published | yes: every crate's `include` lists `vlt/**/*.sig`, so a packaged crate carries its interface |
| read by | every analysis of a sibling file or of a crate that imports this one, through `voltaic-driver`'s `resolve`, `dependency`, `publish` and the passes that read published facts |
| found at | for an imported crate: `<root>/crates/<name>/vlt/` inside a workspace laid out like this one, otherwise `<package>/vlt/`, where `<package>` is the directory `cargo metadata` gives for the crate (§1.1) |

### 1.1 A dependency's interface files

`voltaic_driver::crate_vlt_dir` decides where an imported crate's files are read from
(doc 143 §1.5): the workspace layout first, then the package directory of the locked
package of that name, which covers a registry crate, a git checkout and a path dependency
alike. The package directories are asked of `cargo metadata --offline` once per lock file
and cached in `target/voltaic/packages-<hash of Cargo.lock>.txt`; a package that holds no
`vlt/` is not listed, and a name locked at two versions is left out. Inside a build script
(`OUT_DIR` set) cargo is never run, and only an existing cache is read. A dependency with
no interface files falls back to the rustdoc import, `target/voltaic/sigs/`.

The extension stayed `.sig` (doc 143 OQ2); the file is called *the interface file* in
prose. The rustdoc import cache, `target/voltaic/sigs/*.vlt.sig`, is the same format,
untracked.

## 2. The format

Text, UTF-8, `\n` line ends, one fact per line, single spaces, no timestamps and no paths, so
two runs over the same source write the same bytes. Types are always written in **Rust's**
spelling (`Option<char>`, `&mut Self`, `voltaic_lattice::Predicate`), so a surface change does
not touch them; the template lines are the one exception (§2.3).

```
# voltaic interface 1.0 — generated, do not edit
edition 4.0
peek : Cursor -> Option<char> ! none @ it shared
bump : Cursor -> Option<char> ! none + mut it @ it unique
@lazy TABLE
@export peek
Cursor.pos field
Cursor.peek method
Token.Word variant 1
Token.End variant 0
instance Display Token
Shape.area requires &self -> f64
Port refines it.0 >= 1 and it.0 <= 49151 by Port::parse
clamp ensures result <= n
loud macro
| both : Functor f => f a -> f a
|! both names helper
hash vh1:5b0c… peek
hash vh1:9e41… bump
```

### 2.1 Line kinds, in the order they are written

| Kind | Shape | Meaning |
|---|---|---|
| header | `# voltaic interface M.N — generated, do not edit` | always the first line; the version (§3) |
| edition | `edition E` | the edition the source is written in; `4.0` for every 4.0 file |
| judgement | `name : judgement` | a definition and the judgement Lattice reached: type, ` ! row`, ` needs caps`, ` @ modes`. Every non-opaque definition, private ones included |
| lazy | `@lazy name` | a published value initialised on first use |
| export | `@export name` | a definition exported with `@voltaic::export` |
| member | `Owner.name field` / `Owner.name method` | a field or method of a declared type |
| variant | `Owner.Name variant N` | a constructor of a published enum (a `data` with more than one constructor or one named unlike its type, or an `errors` block) and its arity |
| instance | `instance Class Type` | an instance the file declares, both sides in Rust spelling. Derived instances (`@derive`) are not listed. The line splits at its first space outside brackets, so a kinded instance of a constructor class reads whole: `instance Monad (Result e)` is class `Monad`, type `(Result e)` |
| requirement | `Class.name requires sig` / `Class.name requires` | a class requirement, with its written signature when it has one |
| refinement | `Type refines predicate by check` | a refinement type, its predicate and the function that checks it |
| contract | `name requires pred` / `name ensures pred` | a stated contract clause |
| macro | `name macro` | a `macro_rules!` the file publishes with `#[macro_export]`. A file that imports the name from this crate calls it as a macro, with no `@voltaic::macro` mark |
| unit | reserved | for #530's cross-file units; a 1.x minor will define it |
| template | `\| line` and `\|! template names helper` | the Voltaic source of each published template, re-parsed by an importing file, and the unpublished names it uses. Every line that starts with `\|` belongs to this section and is carried through as it is, so a sub-kind such as #530's `\|: markers Type fields…` (typestate marker fields) and the published source of a kinded instance need no change to the reader |
| hash | `hash vh1:<hex> name` | the content hash of a definition another file can reach (any visibility but private), named as `voltaic hash` names it (`Type::method` for a member) |

The hash section is last, after the templates, so that a body edit changes only that
section and an API change shows above it (doc 143 §1.1). A published definition's hash is
Merkle over every same-crate definition it reaches, private ones included, so a private
edit that changes what it does still moves its line. Private definitions' hashes are not
written; `voltaic hash` computes them.

### 2.2 Shapes that keep older readers safe

Every kind 4.0 added is shaped so that the voltaic 3 reader, which the g2 and g4 seeds
carry and run over the tracked files during `./bootstrap.sh`, **skips** it rather than
misreading it (doc 143 §1.8): no new line contains ` : `; a hash puts the hash before the
name and a macro puts the name first, so neither has `requires` or `ensures` as its second
word (which the old reader takes as a contract); an instance's first word has no `.`; a
variant's second word is neither `field` nor `method`. A new kind added in a later minor
must keep these properties, or bring a seed refresh. `crates/voltaic-seed/tests/interface_reader.rs`
(`the_seed_reads_every_interface_file`) holds it: each seed compiles every crate against
the tracked interface files and against the same files cut down to the voltaic 3 kinds, and
the generated Rust must not differ by a byte.

### 2.3 Templates

Template lines are Voltaic source, re-parsed in the edition the `edition` line records. A
voltaic 3 file's template lines are 3.x source (doc 143 OQ11 recommends refusing them once
no 4.x parser reads 3.x; today they are still read).

## 3. Versions

`major.minor`, the policy of `docs/JSON_OUTPUT.md` applied to lines:

| A file of… | A reader… |
|---|---|
| its own major, any minor ≤ its own | reads it |
| its own major, a newer minor | reads every kind it knows, skips the rest, and warns once per file with **`VLT0909`**, naming the skipped kinds |
| a newer major | does not read it at all (`read_sidecar` returns an empty `Sidecar`), and the build refuses with **`VLT0908`** |
| version 0: the voltaic 3 header `# voltaic 2 signature sidecar …`, or no header | reads it as before, and warns with `VLT0909`'s legacy form: run `voltaic fmt` to regenerate it |

A **minor** adds a line kind. A **major** changes the shape or meaning of an existing kind.
The major is what #532 freezes: it is **1** for all of 4.x. `voltaic_lattice::INTERFACE_MAJOR`
and `INTERFACE_MINOR` are this reader's version; `voltaic_lattice::assess(&text)` returns
`Current`, `Legacy`, `NewerMinor(version, kinds)` or `NewerMajor(version)`.

Which files a build checks: the sibling interface files in the source's `vlt/` directory and
those of every crate it imports, found as §1.1 says (`voltaic_driver::interface_paths`).

## 4. Diagnostics

| Code | Severity | When |
|---|---|---|
| `VLT0901` | error | an interface file disagrees with its source (`fmt --check`, `sig --check`) |
| `VLT0908` | error | an interface file the build reads is of a newer major |
| `VLT0909` | warning | an interface file the build reads is of a newer minor, or is a voltaic 3 sidecar |

## 5. Consuming it

- Read with `voltaic_lattice::read_sidecar`; check `voltaic_lattice::assess` first if you
  need to tell a refused file from an empty one.
- Compare two with `voltaic_lattice::compare` (what `voltaic sig --semver` prints). It
  compares judgements and contracts today; members, variants, instances, requirements and
  refinements are carried for the rule table #531 adds.
- Hashes are `(hash, name)` pairs in `Sidecar::hashes`, in source order. `voltaic hash
  --emit` writes the interface file and `voltaic hash --check` compares its hash section
  with the source; the voltaic 3 `<file>.hash` sidecar is gone, and `voltaic migrate`
  deletes one it finds.
- Never write one by hand: a file that disagrees with its source is `VLT0901`.
