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
| compiler's own source | 269 | 269 |
| examples | 101 | 101 |
| nixos-dotfiles | 253 | 81 |

| Construct | compiler's own source | examples | nixos-dotfiles |
|---|---:|---:|---:|
| Integer, float, bool literals | 0 | 1 | 2 |
| String literals, escapes | 241 | 101 | 80 |
| String interpolation | 195 | 98 | 76 |
| Raw strings r"…", r#"…"# | 1 | 3 | 1 |
| Byte and byte-string literals | 0 | 1 | 1 |
| C-string literals c"…" | 0 | 2 | 0 |
| Char literals | 152 | 3 | 19 |
| Multi-line strings """…""" | 5 | 5 | 6 |
| Identifiers | 269 | 101 | 81 |
| Raw identifiers r#type | 81 | 1 | 0 |
| Line and block comments | 0 | 1 | 0 |
| Doc comments | 269 | 101 | 0 |
| Functions | 216 | 100 | 67 |
| const fn | 0 | 2 | 0 |
| async fn | 2 | 2 | 3 |
| unsafe fn | 0 | 2 | 0 |
| extern "C" fn (export) | 0 | 1 | 0 |
| Structs (braced) | 0 | 0 | 0 |
| Tuple structs | 2 | 5 | 13 |
| Unit structs | 3 | 2 | 2 |
| Enums, variants, discriminants | 41 | 5 | 3 |
| Unions | 0 | 1 | 2 |
| Typestate: state-indexed types | 0 | 1 | 0 |
| Open records | 0 | 1 | 0 |
| Data over a type constructor | 0 | 1 | 0 |
| Type aliases | 10 | 4 | 8 |
| Generic type aliases | 0 | 2 | 0 |
| A prefix operator after a callee | 18 | 2 | 3 |
| A bare nullary name is a call | 252 | 95 | 81 |
| A list after a leading-dot method | 54 | 0 | 7 |
| const and static items | 6 | 1 | 0 |
| Traits | 5 | 9 | 13 |
| unsafe trait | 0 | 1 | 0 |
| Generic traits | 0 | 2 | 0 |
| Impls, inherent and trait | 30 | 7 | 21 |
| unsafe impl | 0 | 1 | 0 |
| Two impls of one trait for one type | 0 | 1 | 1 |
| Items in a function body | 0 | 1 | 0 |
| Visibility modifiers | 171 | 2 | 0 |
| Turbofish x.parse::<T>() | 110 | 3 | 0 |
| let … else | 34 | 1 | 0 |
| Modules, inline and nested | 17 | 2 | 0 |
| use declarations, groups, globs, aliases | 0 | 1 | 0 |
| extern blocks | 0 | 2 | 0 |
| Attributes, inner and outer | 61 | 2 | 0 |
| The voltaic::lowering attribute | 0 | 1 | 0 |
| The voltaic::export attribute | 0 | 0 | 0 |
| The voltaic::provide attribute | 0 | 0 | 0 |
| A typed hole, ?name | 0 | 1 | 0 |
| The lazy attribute | 0 | 2 | 0 |
| A hole in a written signature, _ | 0 | 0 | 0 |
| Paths and generic arguments | 1 | 3 | 66 |
| References, &mut | 173 | 4 | 21 |
| Raw pointers | 0 | 1 | 0 |
| Tuples | 145 | 9 | 38 |
| Arrays and slices | 2 | 7 | 3 |
| Trait objects dyn Trait | 7 | 2 | 16 |
| impl Trait, argument and return | 5 | 6 | 1 |
| Function pointers and Fn bounds | 6 | 6 | 7 |
| Lifetimes | 44 | 23 | 9 |
| Generic parameters and bounds | 2 | 5 | 2 |
| where clauses | 2 | 6 | 2 |
| do .method — the named bind | 1 | 1 | 0 |
| Plain do — do-notation over a specialised class | 0 | 1 | 0 |
| The composed selector, (.a.b.c) | 0 | 1 | 0 |
| Functional update through a path | 0 | 1 | 0 |
| Parallel comprehension par [...] | 0 | 1 | 0 |
| Borrow, mutable borrow and clone at a use | 0 | 1 | 0 |
| Receiver patterns | 8 | 3 | 16 |
| as casts | 13 | 6 | 4 |
| A pattern test as a value, e is P | 0 | 1 | 0 |
| ref and ref mut | 0 | 1 | 0 |
| \| or-patterns | 0 | 0 | 0 |
| Raw borrows &raw const, &raw mut | 0 | 1 | 0 |
| Operator declaration | 0 | 1 | 0 |
| Units of measure | 0 | 1 | 0 |
| Ranged integers | 0 | 1 | 0 |
| Pattern synonyms | 6 | 1 | 1 |
| A bare constructor as a clause's whole pattern | 16 | 18 | 13 |
| Parameter names of a multi-equation function | 0 | 1 | 0 |
| The application hole, _ | 0 | 1 | 0 |
| A method awaiting its receiver | 0 | 1 | 0 |
| Assignment to _ | 0 | 1 | 4 |
| Blanket impls | 0 | 2 | 0 |
| Higher-kinded classes | 0 | 1 | 0 |
| Instances over a type constructor, instance C (T a) | 0 | 1 | 0 |
| The verbatim binder, given <…> | 0 | 2 | 26 |
| A bound whose trait has type arguments | 0 | 1 | 1 |
| A projection predicate | 0 | 1 | 0 |
| A relaxed bound ?Sized | 0 | 1 | 0 |
| A bound between two lifetimes | 0 | 1 | 0 |
| Const generic parameters | 0 | 1 | 0 |
| Higher-ranked bounds for<'a> | 0 | 1 | 0 |
| The receiver, marked in a type | 59 | 9 | 0 |
| Associated functions | 5 | 2 | 1 |
| Associated types and constants | 0 | 1 | 0 |
| Operators and precedence | 0 | 1 | 0 |
| Chained comparisons | 0 | 0 | 0 |
| Broadcasting .+ .- .* ./ | 0 | 1 | 0 |
| Method calls, field access | 0 | 0 | 0 |
| Function calls | 7 | 6 | 0 |
| Argument labels | 0 | 1 | 0 |
| Indexing | 4 | 1 | 0 |
| Tuple indexing .0 | 195 | 8 | 31 |
| Ranges | 3 | 3 | 1 |
| Struct and record literals | 33 | 1 | 43 |
| Array literals and repeats | 0 | 3 | 0 |
| Closures | 214 | 12 | 64 |
| move closures | 7 | 1 | 30 |
| Blocks as expressions | 171 | 6 | 0 |
| async blocks | 0 | 1 | 0 |
| unsafe blocks | 0 | 3 | 2 |
| ? operator | 132 | 6 | 47 |
| .await | 3 | 4 | 3 |
| Macro invocations | 230 | 95 | 61 |
| Macro invocation with a non-expression argument | 1 | 6 | 30 |
| Nested fn items | 0 | 1 | 0 |
| Inline Rust | 5 | 3 | 5 |
| Literal and wildcard patterns | 1 | 2 | 0 |
| Identifier and binding patterns | 235 | 23 | 50 |
| @ bindings | 0 | 4 | 0 |
| Struct and record patterns | 23 | 1 | 0 |
| Tuple patterns | 56 | 1 | 20 |
| Slice patterns, with .. | 0 | 1 | 0 |
| Binary patterns | 0 | 4 | 0 |
| Binary construction | 0 | 2 | 0 |
| Range patterns | 1 | 1 | 0 |
| let bindings, let mut | 131 | 18 | 26 |
| Assignment | 0 | 1 | 0 |
| Compound assignment | 0 | 1 | 0 |
| Shadowing | 198 | 17 | 49 |
| if / else | 214 | 21 | 4 |
| if let | 176 | 12 | 0 |
| let chains | 18 | 1 | 0 |
| while, while let | 65 | 1 | 0 |
| loop | 226 | 8 | 0 |
| for | 219 | 3 | 0 |
| break, continue, with value | 0 | 1 | 0 |
| Labelled loops and blocks | 0 | 1 | 0 |
| match | 37 | 1 | 0 |
| Guards | 31 | 8 | 0 |
| return | 217 | 6 | 9 |
| std and crate paths | 124 | 18 | 64 |
| Error types and conversions | 0 | 3 | 17 |
| Tests | 107 | 2 | 54 |
| User-declared effects | 0 | 1 | 0 |
| One-shot effects and resume | 0 | 0 | 0 |
| Refined parameters | 0 | 0 | 0 |
| Refined types at the boundary | 0 | 0 | 0 |
| Refinement measures | 0 | 0 | 0 |
| Postconditions | 0 | 0 | 0 |
