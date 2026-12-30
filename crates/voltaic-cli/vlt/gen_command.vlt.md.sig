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
hash vh1:9474aebe44ae0ae8123b40f36c061da94b04a5863ec943318aa4eb169aef353f parse_gen_args
hash vh1:4c849017e7d11d84b3dbddf43310c32311d10046b90df3ba3dba1d5fc0c93a92 gen_command
hash vh1:08904c338759281033671dcc29cbd00bad4313ada4ef2303773dae77bd2c6532 jobs
hash vh1:e5c0dc9ce0c9798fd2ff694d4589f55b4947a205571a5f3408b356dc56cc4983 workspace_jobs
