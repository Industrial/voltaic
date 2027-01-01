# voltaic interface 1.0 — generated, do not edit
edition 4.0
parse_gen_args : &[String] -> Result<GenArgs, String> ! fail String @ args shared
gen_arg : &String -> &mut Vec<PathBuf> -> &mut GenArgs -> Result<(), String> ! fail String + mut parsed @ arg shared, paths shared, parsed unique
gen_command : &[String] -> Result<(), String> ! fail String + io + mut tally @ args shared
emit_one : &Job -> &PathBuf -> &GenArgs -> &voltaic_driver::GenCache -> &mut Vec<voltaic_diag::Diagnostic> -> &mut Vec<voltaic_diag::Diagnostic> -> &mut Tally -> Result<(), String> ! fail String + io + mut tally @ job shared, rel shared, parsed shared, cache shared, diagnostics shared, warnings shared, tally shared
summary : Tally -> bool -> Result<(), String> ! fail String + io @ tally shared, check shared
jobs : &GenArgs -> Result<Vec<Job>, String> ! fail String + io @ parsed shared
workspace_jobs : &Path -> Result<Vec<Job>, String> ! fail String + io @ root shared
shown_under : &Path -> Option<&Path> -> String @ source shared, base shared
write_pair : &Path -> &Emitted -> bool -> bool -> &mut Tally -> Result<(), String> ! fail String + io + mut tally @ target shared, emitted shared, rustfmt shared, check shared, tally shared
settle : &Path -> &str -> bool -> &mut Tally -> Result<(), String> ! fail String + mut tally @ target shared, content shared, check shared, tally unique
sweep : &Path -> &Path -> bool -> &mut Tally -> Result<(), String> ! fail String + io + mut tally @ root shared, stale shared, check shared, tally unique
formatted : &Path -> &str -> Result<String, String> ! fail String + io @ target shared, text shared
GenArgs.dirs field
GenArgs.workspace field
GenArgs.check field
GenArgs.rustfmt field
GenArgs.plain field
GenArgs.json field
Job.src field
Job.out field
Job.base field
Tally.written field
Tally.removed field
Tally.unchanged field
Tally.drift field
hash vh1:3a8f87259eb28d26e7447abbe82340d125809fe07aff61bbfd77b9bef6910e10 GenArgs
hash vh1:f00a13028b8f39f3b312a5125d8ed173f7064f78a7e973408e5f79267b03ecb1 Job
hash vh1:76ff20171fd7a31ebddd0d2aa8f27d3d48eb1c99f3aeea06d1cae977c2509a50 Tally
hash vh1:95fab27c825b72406a33cef27acb2ee2129520411aa3f5cf94e34fac38d23c1f parse_gen_args
hash vh1:652002c28186a6146bcaeb2e3a34f0e046b1e183199f7cf7c8de694f51b78fad gen_command
hash vh1:a2a8e9ca5eb3c6b831fed54cf39c3e34faa17c28e150bb64991cfb9f4b8cb4e8 jobs
hash vh1:2c202bee45a9276f9eebb856a7fcdfb6eca583f73ae13037e4f5865e52d95a92 workspace_jobs
