# voltaic interface 1.0 — generated, do not edit
edition 4.0
main : ExitCode ! io
quiet_on_broken_pipe : () ! io
report_panic : &std::panic::PanicHookInfo -> () ! io @ info shared
