# voltaic interface 1.0 — generated, do not edit
edition 4.0
parse_gen_args : &[String] -> Result<GenArgs, String> ! fail String + mut check + mut json + mut plain + mut rustfmt + mut workspace @ args shared
gen_command : &[String] -> Result<(), String> ! fail String + io + mut check + mut json + mut plain + mut rustfmt + mut tally + mut workspace @ args shared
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
hash vh1:65d6ba489f2a94a0ada4863ab17b64a1cfaad532f3238f8e2bc2fa1af8552872 parse_gen_args
hash vh1:d9cc7f53da75ff3b9ecd6fe6e39e13ac3aa98d830d2478102dd6cb3ace3587cc gen_command
hash vh1:679f3ba5854bb083927bb73ddc902c7ac9ab8a39425f4e3656e99c24de60592f jobs
hash vh1:52f5ee6e39ce96004034d2f788668c20ac9593bd61161105881b9a604512edd9 workspace_jobs
