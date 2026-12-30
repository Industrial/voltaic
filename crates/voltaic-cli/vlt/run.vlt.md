# The command table

`run` dispatches the command line to a command. Every command is declared once, in
`COMMANDS`, with its name, a one-line summary and whether it is ready; the usage text and
each command's `--help` are generated from that table, so the surface cannot drift from
what is dispatched. The design is [doc 16](<../../../docs/16 - 11 - CLI Surface.md>).

```voltaic
import std.fmt.Write as _

import crate.build_command.build_command
import crate.cargo_check_command.cargo_check_command
import crate.diff_command.diff_command
import crate.eval_command.eval_command
import crate.explain_command.explain_command
import crate.fmt_command.{check_command, fmt_command}
import crate.gen_command.gen_command
import crate.hash_command.hash_command
import crate.lift_command.lift_command
import crate.migrate_command.migrate_command
import crate.new_command.new_command
import crate.refactor_command.refactor_command
import crate.repl_command.repl_command
import crate.semver_command.semver_command
import crate.sig_command.sig_command
import crate.ts_command.ts_command
import crate.watch_command.watch_command
```

`run` prints the usage when there are no arguments, refuses an unknown command, and
announces a planned one with its plan instead of running it. A command followed by
`--help` prints that command's help. Otherwise each ready command's name has one arm; a
ready command with no arm is a bug the tests below name.

```voltaic
pub(crate) run : &[String] -> Result () String
run args =
  | args.first!.map String.as_str is Some first =

    | lookup first is Some command =

      | command.not_yet! is Some message = Err message
      | _                                =
        n    = args.len!
        rest = &args[1..n]

        | command.name != "--help" and command.name != "--version" and rest.first!.is_some_and (a -> a == "--help" or a == "-h") =
          help = command_help command
          std.print "{help}"
          Ok ()
        | _                                                                                                                      =
          | command.name is "--help"      =
            help = usage!
            std.print "{help}"
            Ok ()
          | command.name is "--version"   =
            version = env "CARGO_PKG_VERSION"
            print "voltaic {version}"
            Ok ()
          | command.name is "build"       = ~build_command rest
          | command.name is "cargo-check" = ~cargo_check_command rest
          | command.name is "check"       = ~check_command rest
          | command.name is "dap"         = ~voltaic_dap.dap_command rest
          | command.name is "diff"        = ~diff_command rest
          | command.name is "eval"        = ~eval_command rest
          | command.name is "explain"     = ~explain_command rest
          | command.name is "fmt"         = ~fmt_command rest
          | command.name is "gen"         = ~gen_command rest
          | command.name is "hash"        = ~hash_command rest
          | command.name is "lift"        = ~lift_command rest
          | command.name is "migrate"     = ~migrate_command rest
          | command.name is "new"         = ~new_command rest
          | command.name is "refactor"    = ~refactor_command rest
          | command.name is "repl"        = ~repl_command rest
          | command.name is "semver"      = ~semver_command rest
          | command.name is "sig"         = ~sig_command rest
          | command.name is "ts"          = ~ts_command rest
          | command.name is "watch"       = ~watch_command rest
          | command.name is other         = unreachable "`{other}` is Ready in COMMANDS but has no dispatch arm"
    | _                            =
      help = usage!
      Err $ format "error: unknown command `{first}`\n\n{help}"
  | _                                           =
    help = usage!
    std.print "{help}"
    Ok ()
```

A `Command` is one row of the table. `matches` accepts a command's name, and the aliases
of `--help` and `--version`. `not_yet` is the message for a command that is declared but
not built. The two constants are fixtures for the tests.

```voltaic
@derive Debug Clone Copy PartialEq Eq
pub(crate) data Command
  pub(crate) name    &'static str
  pub(crate) summary &'static str
  pub(crate) state   State

  pub(crate) matches : &str -> bool
  matches arg =
    | name == "--help" =
      return arg == "--help" or arg == "-h" or arg == "help"

    | name == "--version" =
      return arg == "--version" or arg == "-V"
    arg == name

  pub(crate) not_yet : Option String
  not_yet =
    | state is State.Ready                = None
    | state is State.Planned { plan, id } = Some $ format "error: `{name}` is not implemented yet — it is plan {plan | 02} (`{id}`)"

@cfg test
FMT : Command = Command {
  name = "fmt",
  summary = "format a .vlt in place",
  state = State.Planned {
    plan = 34,
    id = "formatter",
  },
}

@cfg test
BUILD : Command = Command {
  name = "build",
  summary = "transpile",
  state = State.Ready,
}

test "a ready command has nothing to announce"
  assert_eq BUILD.not_yet! None

test "a planned command names its plan"
  message = FMT.not_yet!.expect "fmt is planned"
  assert (message.contains "not implemented yet") "{message}"
  assert (message.contains "plan 34") "{message}"
  assert (message.contains "formatter") "{message}"

test "the help and version aliases are accepted"
  help = Command {
    name = "--help",
    summary = "",
    state = State.Ready,
  }
  it = ["--help", "-h", "help"].into_iter!
  loop
    Some arg = it.next! else break
    assert (help.matches arg) "{arg}"
  assert $ not help.matches "--helpful"

  version = Command {
    name = "--version",
    summary = "",
    state = State.Ready,
  }
  assert $ version.matches "--version" and version.matches "-V"
  assert (not version.matches "-v") "lowercase -v is not a version flag"

test "an ordinary command matches only itself"
  assert $ BUILD.matches "build"
  assert $ not BUILD.matches "builds" and not BUILD.matches "--build"
```

`State` is `Ready`, or `Planned` with the plan and leaf that will build the command.

```voltaic
@derive Debug Clone Copy PartialEq Eq
pub(crate) data State
  = Ready
  @allow dead_code reason "the next declared-before-built command uses it; see above"
  | Planned
    plan u32
    id   &'static str
```

`COMMANDS` is the surface: twenty-one entries, in the order the usage prints them.

```voltaic
pub(crate) const COMMANDS : &[Command] = &[Command {
  name = "build",
  summary = "transpile a .vlt to .vrs",
  state = State.Ready,
}, Command {
  name = "check",
  summary = "transpile, then report rustc's errors against the .vlt; --watch reports Lattice at once and rustc after; --hints par lists the comprehensions that could run in parallel; rustc is skipped while nothing it reads changes (--no-skip, --verify-skip, --explain-skip)",
  state = State.Ready,
}, Command {
  name = "cargo-check",
  summary = "cargo check <args>, reporting its errors against the .vlt; --plain is not forwarded",
  state = State.Ready,
}, Command {
  name = "dap",
  summary = "a Debug Adapter Protocol proxy in front of lldb-dap, with breakpoints and stack frames on .vlt lines; --adapter",
  state = State.Ready,
}, Command {
  name = "diff",
  summary = "--semantic <base>: per definition of the files changed since a git revision, unchanged (text moved, hash held), renamed, changed, added, removed or api; --json",
  state = State.Ready,
}, Command {
  name = "eval",
  summary = "compile and run one expression, printing its judgement and value; --load, --session, --json",
  state = State.Ready,
}, Command {
  name = "explain",
  summary = "print a function's skeleton: its binds, calls, branches, loops and closures, with .vlt spans; --json, --all",
  state = State.Ready,
}, Command {
  name = "fmt",
  summary = "format .vlt files in place, or --check them",
  state = State.Ready,
}, Command {
  name = "gen",
  summary = "transpile a .vlt tree, or every crate with --workspace, rewriting only what changed; --check, --rustfmt",
  state = State.Ready,
}, Command {
  name = "hash",
  summary = "print a content hash per definition, unchanged by renaming a local, reformatting or a comment; --emit, --check, --json, --normalised",
  state = State.Ready,
}, Command {
  name = "lift",
  summary = "turn a Rust file into Voltaic, keeping what it cannot express in `rust` blocks and checking that the result builds to the same Rust; --idiomatic also rewrites `?` chains, comprehensions and format arguments where that is proven; --out, --check, --unverified, --json",
  state = State.Ready,
}, Command {
  name = "migrate",
  summary = "rewrite Voltaic 1 (0.x) or Voltaic 2 source as Voltaic 3, gated on the generated Rust (equal after whitespace, parentheses, braces, commas and import order; --strict demands byte identity); --dry-run classifies only, --review <file> writes a checklist, --json reports it as data, --original <binary> builds the old Rust with the compiler the source was written for (0.x or 2.0.0); one rewrite pass per run in place of the default: --interpolation, --propagate, --imports, --members, --receivers, --it, --headers, --simplify; a file already 3.x, and every .vlt.md page, then takes the registered 4.0 rewrites, each gated, --only <rewrite> or --until <rewrite> running a slice, --crates <a,b> naming crates to read as dependencies",
  state = State.Ready,
}, Command {
  name = "new",
  summary = "create a Voltaic project in an empty directory: Cargo.toml, build.rs and a literate src/app.vlt.md with its tests; --plain writes src/app.vlt; --json",
  state = State.Ready,
}, Command {
  name = "refactor",
  summary = "rename a name, move a definition to another file or reorder definitions, writing only when the generated Rust is proven identical up to the change; --dry-run, --json",
  state = State.Ready,
}, Command {
  name = "repl",
  summary = "an interactive session: every input is compiled and run, and earlier definitions stay in scope",
  state = State.Ready,
}, Command {
  name = "semver",
  summary = "the smallest version bump two versions of a crate's interface files allow; --base <rev>, --check <bump>, --json",
  state = State.Ready,
}, Command {
  name = "sig",
  summary = "print the judgement Lattice inferred for every definition; --json, --verify, --emit, --check, --semver, --require-signatures and --deny; --import reads the dependencies' rustdoc JSON",
  state = State.Ready,
}, Command {
  name = "ts",
  summary = "emit TypeScript types and guards for the data, type and const declarations of a .vlt, in serde's default JSON encoding; --out, --json",
  state = State.Ready,
}, Command {
  name = "watch",
  summary = "rebuild on change",
  state = State.Ready,
}, Command {
  name = "--version",
  summary = "print the version",
  state = State.Ready,
}, Command {
  name = "--help",
  summary = "print this message",
  state = State.Ready,
}]

test "every command has a summary"
  it = COMMANDS.into_iter!
  loop
    Some command = it.next! else break
    assert (not command.summary.is_empty!) "{command.name} has no summary"

test "the surface has twenty-one entries"
  assert_eq COMMANDS.len! 21 "doc 01 §27 listed six commands, doc 86 §8.1 adds `sig`, §8.5 adds `gen`, v4 adds `cargo-check`, Industrial/voltaic#65 added `lean` and Industrial/voltaic#500 removed it, §8.8 adds `migrate` (Industrial/voltaic#35), §8.9 adds `new` (Industrial/voltaic#37), §8.10 adds `eval` and `repl` (Industrial/voltaic#40), §8.11 adds `hash` (Industrial/voltaic#55), §8.12 adds `explain` (Industrial/voltaic#50), docs/TYPESCRIPT.md adds `ts` (Industrial/voltaic#56), `voltaic dap` adds `dap` (Industrial/voltaic#43) §8.13 adds `lift` (Industrial/voltaic#57), and doc 143 §2.2 and §4.2 add `semver`, `refactor` and `diff` (Industrial/voltaic#531, #534); adding a twenty-second is a decision, not a patch"
```

`lookup` finds the command an argument selects.

```voltaic
pub(crate) lookup : &str -> Option (&'static Command)
lookup arg = ~COMMANDS.iter!.find (c -> c.matches arg)

test "every declared command is reachable by its own name"
  it = COMMANDS.into_iter!
  loop
    Some command = it.next! else break
    found = (lookup command.name).unwrap_or_else (-> panic "{command.name} not found")
    assert_eq found.name command.name

test "an unknown argument selects nothing"
  assert $ (lookup "frobnicate").is_none!
  assert $ (lookup "").is_none!

test "no two commands claim the same argument"
  it = ["build", "cargo-check", "check", "diff", "eval", "dap", "explain", "fmt", "gen", "hash", "lift", "migrate", "new", "refactor", "repl", "semver", "sig", "ts", "watch", "--version", "-V", "--help", "-h", "help"].into_iter!
  loop
    Some arg = it.next! else break
    claimants = (COMMANDS.iter!.filter (c -> c.matches arg)).count!
    assert_eq claimants 1 "{arg} is claimed {claimants} times"
```

`usage` lists every command with its summary, aligned, and ends by naming Cargo as the
owner of building, testing, documentation and dependencies.

```voltaic
pub(crate) usage : String
usage =
  out = String.from "voltaic — a MoonScript-inspired surface for Rust\n\nusage:\n"

  width = (COMMANDS.iter!.map (c -> c.name.len!)).max!.unwrap_or 0
  it = COMMANDS.into_iter!
  loop
    Some command = it.next! else break
    name     = command.name
    _dropped = write out "  voltaic {name | <width$}  {command.summary}"
    | command.state is State.Planned { plan, id } =
      _planned = write out " (plan {plan | 02}, `{id}`)"
    | command.state is State.Ready                = ()
    out.push '\n'

  out.push_str "\nCargo owns build, test, docs and dependencies (doc 01 §27).\n"
  out

test "every command appears"
  text = usage!
  it = COMMANDS.into_iter!
  loop
    Some command = it.next! else break
    assert (text.contains command.name) "{command.name} is missing from the usage text:\n{text}"
    assert (text.contains command.summary) "{command.name} summary missing"

test "no command advertises a plan"
  text = usage!
  assert (not text.contains "plan ") "every command is implemented, so none should name a plan:\n{text}"

test "fits on one screen"
  text  = usage!
  lines = text.lines!.count!
  assert (lines <= 27) "usage is {lines} lines, which no longer fits a terminal"

test "names cargo as the owner of everything else"
  text = usage!
  assert $ text.contains "Cargo owns"
```

`synopsis` is a command's arguments, and `command_help` its help text.

```voltaic
pub(crate) synopsis : &str -> &'static str
synopsis name =
  | name == "new"         = "<directory> [--plain] [--json]"
  | name == "repl"        = "[--load <file>]"
  | name == "dap"         = "[--adapter <path>]"
  | name == "cargo-check" = "[cargo arguments] [--json] [--plain]"
  | name == "explain"     = "<function> [<path>...] | --all <path>... [--json]"
  | name == "eval"        = "<expression> [--load <file>] [--session <name>] [--json]"
  | name == "watch"       = "<path> [--plain]"
  | name == "check"       = "[flags] [--watch] [--hints par] [--json] <path>"
  | name == "semver"      = "<old-dir> <new-dir> | --base <rev> <dir> [--check <bump>] [--json]"
  | name == "refactor"    = "rename <path>:<line>:<column>|<crate::module::name> <new> | move <crate::module::name> <file> | reorder <file> <name>... [--dry-run] [--json]"
  | name == "diff"        = "--semantic <base> [<path>...] [--json]"
  | _                     = "[flags] <path>..."

pub(crate) command_help : &Command -> String
command_help command =
  name     = command.name
  summary  = command.summary
  synopsis = synopsis name
  format "voltaic {name} — {summary}\n\nusage: voltaic {name} {synopsis}\n       voltaic {name} --help\n"

test "every command has its own usage"
  it = COMMANDS.into_iter!
  loop
    Some command = it.next! else break
    text = command_help command
    assert (text.contains "usage: voltaic") "{text}"
    assert (text.contains command.name) "{text}"
```
