# voltaic interface 1.0 — generated, do not edit
edition 4.0
watch_command : &[String] -> Result<(), String> ! fail String + io @ args shared
schemas_of : &Target -> Vec<PathBuf> ! io @ target shared
is_change : &EventKind -> bool @ kind shared
is_relevant : &Path -> bool @ path shared
report : &Target -> bool -> () ! io @ target shared, plain shared
run_build : &str -> bool -> () ! io @ input shared, plain shared
sources : &Path -> Vec<String> ! io @ dir shared
resolve : &Path -> Result<Target, String> ! fail String @ arg shared
new : &str -> Dir ! io + panic @ tag shared
drop : Dir -> () ! io @ it unique
Target.dir field
Target.file field
Target.resolve method
Dir.0 field
Dir.new method
Dir.drop method
instance Drop Dir
hash vh1:5985466b2a9178d430bf1555632dff6ee234c215de98e1ce994cc80e47090b01 watch_command
hash vh1:0baa341b6712cb0405c017af1b06494208b50c492699b91a57fe260ff0b1b94b schemas_of
hash vh1:09c3078c5574df869595b798a446ef9f7f961897f0b9306cb60aa7be2ea28350 is_change
hash vh1:83ef26cd8c5aa3381d7129d03d436cb95afbbbf878f91b17b8532d911889c372 is_relevant
hash vh1:1b8449a97eda15bd94ed609c16a77edee3b8bb7ceba2f7cc001e1c33fe5ff5cb report
hash vh1:34e236530123d4e6d61c271abe6540815646174e2ea59a0ee371abdbc2e5cccf run_build
hash vh1:59273b0fa06880de0bbea9df9659a46fadd6391736ac4219b2215578e2e5468f sources
hash vh1:7327807fe94896b2c26a3750acf41d0a9f66ee64b67d3edab56335e8dca2c04b Target
hash vh1:151a666f6baa4a491473394507482b01a547314be7950c962941f3dec20ba4e6 Target::resolve
