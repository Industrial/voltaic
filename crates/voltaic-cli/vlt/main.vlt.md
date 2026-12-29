# The `voltaic` binary

`main` collects the arguments and hands them to [`run`](run.vlt.md), which dispatches
to a command. A command answers `Ok` or an error message; the message goes to standard
error and the process exits with failure. Each command lives in a module of its own,
named for it.

```voltaic
import std::process::ExitCode

module base_tree
module build_command
module check_watch
module cargo_check_command
module diagnostics_json
module diff_command
module eval_command
module explain_command
module fmt_command
module gen_command
module hash_command
module imports_command
module interface
module lift_command
module migrate_command
module new_command
module it_command
module receivers_command
module refactor_command
module refactor_move
module members_command
module project
module propagate_command
module repl_command
module run
module semver_command
module semver_rules
module session
module sig_command
module sig_bounds
module sig_import
module simplify_command
module skeleton
module ts_command
module watch_command
```

Writing to a closed pipe, as `voltaic gen | head` does, panics inside `println!`.
`quiet_on_broken_pipe` installs a panic hook that exits with status 141, the shell's
code for `SIGPIPE`, on that panic and reports any other.

```voltaic
main : ExitCode
main =
  quiet_on_broken_pipe ()
  args : Vec String = ((std::env::args ()).skip 1).collect ()
  outcome           = run::run $ &args
  | outcome is Ok ()       = ExitCode::SUCCESS
  | outcome is Err message =
    | !message.is_empty () = eprintln! \-> "{message}"
    ExitCode::FAILURE

quiet_on_broken_pipe : ()
quiet_on_broken_pipe =
  std::panic::set_hook $ Box::new report_panic
  ()

report_panic : &std::panic::PanicHookInfo -> ()
report_panic info =
  | info.to_string ().contains "Broken pipe" = std::process::exit 141
  eprintln! \-> "{info}"
  ()
```
