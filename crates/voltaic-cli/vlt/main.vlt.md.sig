# voltaic 2 signature sidecar — generated, do not edit
main : ExitCode ! io
quiet_on_broken_pipe : () ! io
report_panic : &std::panic::PanicHookInfo -> () ! io @ info shared
