# Construct census

**Generated** by `crates/voltaic-cli/tests/construct_coverage/census.rs`. A measurement,
not a gate: nothing here is asserted, and the budget it informs is enforced later.

```bash
VOLTAIC_UPDATE=1 cargo test -p voltaic-cli --test construct_coverage census -- --nocapture
```

A **construct** is a reachable row of `docs/GRAMMAR.md` (`SUGARED` or `PASSTHROUGH`), and
its **witness** is the one `construct_coverage.rs` already uses to demand an example: a
pattern over the lexer's tokens, or a shape predicate. A cell is the **number of source files**
in the corpus where the witness holds, not the number of occurrences. The third corpus is the
nixos-dotfiles Voltaic tools (`~/.dotfiles/rust/tools`, read only); it is absent where that
directory is, and its column then reads `n/a`. Files that fail to lex are counted in the
corpus size and not in any cell.

| Corpus | Source files | Lexed |
|---|---:|---:|
| compiler's own source | 329 | 329 |
| examples | 101 | 101 |
| nixos-dotfiles | 11 | 11 |

| Construct | compiler's own source | examples | nixos-dotfiles |
|---|---:|---:|---:|
| Integer, float, bool literals | 0 | 1 | 0 |
| String literals, escapes | 300 | 101 | 10 |
| String interpolation | 243 | 98 | 8 |
| Raw strings r"…", r#"…"# | 1 | 3 | 0 |
| Byte and byte-string literals | 0 | 1 | 0 |
| C-string literals c"…" | 0 | 2 | 0 |
| Char literals | 203 | 3 | 0 |
| Multi-line strings """…""" | 17 | 8 | 0 |
| Identifiers | 329 | 101 | 11 |
| Raw identifiers r#type | 87 | 1 | 0 |
| Line and block comments | 0 | 1 | 0 |
| Doc comments | 329 | 101 | 0 |
| Functions | 283 | 87 | 9 |
| const fn | 0 | 0 | 0 |
| async fn | 0 | 0 | 0 |
| unsafe fn | 0 | 1 | 0 |
| extern "C" fn (export) | 0 | 1 | 0 |
| Structs (braced) | 0 | 0 | 0 |
| Tuple structs | 0 | 0 | 1 |
| Unit structs | 3 | 2 | 1 |
| Enums, variants, discriminants | 51 | 5 | 0 |
| Unions | 0 | 0 | 0 |
| Typestate: state-indexed types | 0 | 1 | 0 |
| Open records | 0 | 1 | 0 |
| Data over a type constructor | 0 | 1 | 0 |
| Type aliases | 16 | 4 | 4 |
| Generic type aliases | 0 | 2 | 0 |
| A prefix operator after a callee | 29 | 1 | 0 |
| A bare nullary name is a call | 314 | 95 | 11 |
| A list after a leading-dot method | 59 | 0 | 0 |
| const items | 0 | 2 | 4 |
| static items | 14 | 1 | 0 |
| Traits | 5 | 9 | 1 |
| unsafe trait | 0 | 1 | 0 |
| Generic traits | 0 | 2 | 0 |
| Impls, inherent and trait | 25 | 1 | 1 |
| unsafe impl | 0 | 1 | 0 |
| Two impls of one trait for one type | 19 | 3 | 2 |
| Items in a function body | 0 | 1 | 0 |
| Visibility modifiers | 203 | 2 | 0 |
| Turbofish x.parse::<T>() | 144 | 3 | 0 |
| A block's value | 0 | 96 | 0 |
| let … else | 6 | 1 | 0 |
| Modules, inline and nested | 18 | 2 | 0 |
| use declarations, groups, globs, aliases | 0 | 1 | 0 |
| extern blocks | 0 | 1 | 0 |
| Attributes, inner and outer | 0 | 1 | 0 |
| The voltaic::lowering attribute | 0 | 1 | 0 |
| The voltaic::export attribute | 0 | 0 | 0 |
| The voltaic::provide attribute | 0 | 0 | 0 |
| A typed hole, ?name | 0 | 1 | 0 |
| The lazy attribute | 0 | 2 | 0 |
| The voltaic::edition attribute | 0 | 0 | 0 |
| A hole in a written signature, _ | 0 | 0 | 0 |
| Paths and generic arguments | 0 | 0 | 5 |
| References, &mut | 213 | 12 | 5 |
| Raw pointers | 0 | 1 | 0 |
| Tuples | 187 | 7 | 4 |
| Arrays and slices | 2 | 6 | 0 |
| Trait objects dyn Trait | 7 | 2 | 4 |
| impl Trait, argument and return | 5 | 2 | 0 |
| Function pointers and Fn bounds | 5 | 2 | 5 |
| Lifetimes | 62 | 22 | 6 |
| Generic parameters and bounds | 2 | 7 | 1 |
| where clauses | 2 | 8 | 1 |
| do .method — the named bind | 1 | 1 | 0 |
| Plain do — do-notation over a specialised class | 0 | 1 | 0 |
| The composed selector, (.a.b.c) | 0 | 1 | 0 |
| Parallel comprehension par [...] | 0 | 1 | 0 |
| Borrow, mutable borrow and clone at a use | 0 | 1 | 0 |
| Receiver patterns | 19 | 3 | 4 |
| as casts | 14 | 5 | 1 |
| A pattern test as a value, e is P | 5 | 1 | 0 |
| ref and ref mut | 0 | 1 | 0 |
| \| or-patterns | 0 | 0 | 0 |
| Raw borrows &raw const, &raw mut | 0 | 1 | 0 |
| Units of measure | 0 | 1 | 0 |
| Ranged integers | 0 | 1 | 0 |
| A bare constructor as a clause's whole pattern | 22 | 16 | 0 |
| Parameter names of a multi-equation function | 0 | 1 | 0 |
| The application hole, _ | 0 | 1 | 0 |
| A method awaiting its receiver | 0 | 1 | 0 |
| Assignment to _ | 33 | 2 | 0 |
| Blanket impls | 0 | 1 | 0 |
| Higher-kinded classes | 0 | 1 | 0 |
| Instances over a type constructor, instance C (T a) | 0 | 0 | 0 |
| The verbatim binder, given <…> | 0 | 1 | 6 |
| A bound whose trait has type arguments | 0 | 1 | 0 |
| A projection predicate | 0 | 1 | 0 |
| A relaxed bound ?Sized | 0 | 1 | 0 |
| A bound between two lifetimes | 0 | 1 | 0 |
| Const generic parameters | 0 | 1 | 0 |
| Higher-ranked bounds for<'a> | 0 | 1 | 0 |
| The receiver, marked in a type | 65 | 9 | 2 |
| Associated functions | 1 | 2 | 0 |
| Associated types and constants | 0 | 1 | 0 |
| Operators and precedence | 0 | 1 | 0 |
| Boolean words and or not | 154 | 0 | 0 |
| Chained comparisons | 0 | 0 | 0 |
| Method calls, field access | 0 | 0 | 0 |
| Function calls | 3 | 0 | 0 |
| Argument labels | 7 | 6 | 0 |
| Indexing | 3 | 1 | 0 |
| Tuple indexing .0 | 247 | 8 | 2 |
| Ranges | 3 | 3 | 0 |
| Struct and record literals | 42 | 1 | 0 |
| Record update with a base | 0 | 1 | 0 |
| Array literals and repeats | 0 | 3 | 0 |
| Closures | 0 | 1 | 7 |
| move closures | 0 | 0 | 2 |
| Blocks as expressions | 210 | 8 | 1 |
| async blocks | 0 | 1 | 0 |
| unsafe blocks | 0 | 0 | 0 |
| ? operator | 119 | 3 | 7 |
| .await | 3 | 4 | 0 |
| Macro invocations | 0 | 0 | 3 |
| Macro invocation with a non-expression argument | 1 | 7 | 6 |
| Nested fn items | 0 | 1 | 0 |
| Inline Rust | 17 | 7 | 0 |
| Literal and wildcard patterns | 1 | 2 | 0 |
| Identifier and binding patterns | 189 | 1 | 6 |
| @ bindings | 7 | 4 | 0 |
| Struct and record patterns | 16 | 1 | 0 |
| Tuple patterns | 75 | 2 | 3 |
| Slice patterns, with .. | 0 | 1 | 0 |
| Binary patterns | 0 | 4 | 0 |
| Binary construction | 0 | 1 | 0 |
| Range patterns | 1 | 1 | 0 |
| let bindings, let mut | 122 | 1 | 2 |
| Assignment | 4 | 1 | 0 |
| Compound assignment | 0 | 1 | 0 |
| Shadowing | 274 | 9 | 8 |
| if / else | 298 | 25 | 6 |
| if let | 220 | 13 | 4 |
| let chains | 27 | 1 | 0 |
| while, while let | 88 | 1 | 0 |
| loop | 282 | 9 | 3 |
| for | 0 | 0 | 3 |
| break, continue, with value | 137 | 2 | 0 |
| Labelled loops and blocks | 0 | 1 | 0 |
| match | 42 | 3 | 3 |
| Guards | 44 | 11 | 0 |
| return | 53 | 0 | 0 |
| std and crate paths | 0 | 0 | 10 |
| Error types and conversions | 0 | 0 | 4 |
| Tests | 129 | 2 | 2 |
| User-declared effects | 0 | 1 | 0 |
| One-shot effects and resume | 0 | 0 | 0 |
| Refined parameters | 0 | 0 | 0 |
| Refined types at the boundary | 0 | 0 | 0 |
| Refinement measures | 0 | 0 | 0 |
| Postconditions | 0 | 0 | 0 |
