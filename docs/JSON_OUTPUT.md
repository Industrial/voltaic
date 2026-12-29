# JSON output

Every `voltaic` command that answers once accepts `--json` (Industrial/voltaic#38, #50).
Stdout then holds exactly one JSON document and stderr holds nothing. The exit status is
unchanged: a command that fails still prints its document and exits non-zero.

`watch`, `repl` and `dap` have no `--json`: they stream or speak their own protocol.

## The shared document

```
{"schema": 1, "diagnostics": [ ... ], <the command's own keys> }
```

- `schema` is the version, 1. A consumer refuses a version it does not know. New fields
  only add; a removed or renamed field raises the number.
- `diagnostics` is a list, empty when there is nothing to report. Each entry is:

| field | type | meaning |
|---|---|---|
| `code` | string | `VLT0103`, or rustc's code (`E0308`) or lint name for a remapped rustc message |
| `severity` | string | `error` or `warning` |
| `message` | string | one line |
| `path` | string | the `.vlt` (or, for `lift`, the `.rs`) as it was named on the command line |
| `line`, `column` | number | start of the span, 1-based; columns count characters |
| `end_line`, `end_column` | number | end of the span, same convention |
| `notes` | list of strings | may be empty |
| `help` | string | present only when there is one |

The type is `voltaic_diag::Wire`, built by `voltaic_diag::wire` from a `Diagnostic`, with
the version in `voltaic_diag::WIRE_SCHEMA` and the field names in `WIRE_FIELDS`. The CLI
(`crates/voltaic-cli/vlt/diagnostics_json.vlt.md`) and the MCP server
(`crates/voltaic-mcp/vlt/diagnostic.vlt.md`) both build their output from it, so
`voltaic_build`, `voltaic_check` and `voltaic_fmt` return the same `schema` and the same
`diagnostics` entries as the commands do, beside their own `ok`, `output`, `map`,
`formatted` and `changed`.

`voltaic-diag` holds the type and not an encoder, because `serde_json` is the CLI's and the
MCP server's dependency and the seed must not take it.

An error that is not about the source (an unreadable file, an unknown flag) stays a text
message on stderr with no document.

## What each command adds

| command | keys beside `schema` and `diagnostics` |
|---|---|
| `build`, `check` | none |
| `fmt --check` | `unformatted`: paths that are not canonical |
| `gen` | `out_of_date`: paths `--check` found stale |
| `cargo-check` | `other`: rustc messages with no span |
| `eval` | `type`, `row` (the effect row, empty when pure), `value` (the `Debug` text, or null); `error` when the session failed with no diagnostic to give |
| `ts` | `text` or `out`; `printed` (a count); `not_printed`: a list of `kind`, `name`, `reason` |
| `lift` | `text` or `out`; `items`, `kept` (counts); `verified` (whether the round trip held). What it kept is a `warning` per `rust` block; a failed round trip is a `warning`, or an `error` under `--check` |
| `migrate` | `files`: a list of `path`, `class`, `findings` (each `line`, `class`, `construct`), then `written`, `review` and `refused` once a file was attempted, and `manual`, a list of the sites a 4.0 rewrite left for a hand edit, each its line, the rewrite and why, when there are any; `auto`, `review`, `manual`, `written`, `refused`, `manual_sites` (counts); `dry_run`. `--json` cannot be combined with a rewrite flag (`--imports`, `--headers` and the rest) |
| `new` | `created` (the directory), `files` (the paths written, relative to it) |
| `semver` | `bump` (`major`, `minor`, `patch` or `none`), `changes`: a list of `bump`, `rule`, `file`, `name`, `was`, `now`; `declared` with `--check` |
| `refactor` | `refactor`: `kind`, `files` (each `path` and `written`), `certificate` (`rust`, `substitution`, `hashes_unchanged`, `hashes_moved`, `interface` with `removed` and `added`, `semver`). A refusal is one `error` diagnostic |
| `diff --semantic` | `proves` (what equal hashes say), `definitions`: a list of `file`, `name`, `row`, `before`, `after` (the hashes), `bump` (null but for `api`), `rule`, and `from` for a renamed definition |

`sig --json`, `explain --json` and `hash --json` list judgements, skeletons and hashes, not
diagnostics, and keep their own documents: `docs/86 - Voltaic 2.md` §8.1, §8.12 and §8.11.

## Gates

- `crates/voltaic-cli/tests/json_output.rs` records one document per command under
  `crates/voltaic-cli/tests/json/`, checks every diagnostic against `WIRE_FIELDS`, and
  fails if this page does not name a key a recorded document carries.
- `crates/voltaic-cli/tests/diagnostics_json.rs` covers `build`, `check`, `fmt`, `gen` and
  `cargo-check`.
- `crates/voltaic-diag/tests/wire.rs` covers `wire` itself.
