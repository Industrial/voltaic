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
hash vh1:1d35693630675c1f3fc91d286ad66d90d0f0faf4e15aff1e5b61e3d2be038a0a watch_command
hash vh1:5fb4c1c0127d671541ffa3d91ee65351e40f374db3ebd5b97e8910bf48119d97 schemas_of
hash vh1:09c3078c5574df869595b798a446ef9f7f961897f0b9306cb60aa7be2ea28350 is_change
hash vh1:43329fcfad968acbce7cf02beec2931cd7c41cf4e074af8b2ad27054ecd2d488 is_relevant
hash vh1:c1eb5483ebc34036d65b895c2ea5e1b09710a2b9d5e12ebe44d3a10ef67be6ae report
hash vh1:4a2259cf72caad74a1c5988805dd3de0b8d2be2bc6fb481381a174b107085762 run_build
hash vh1:6bcd271955c6969fe9d08dbad59d84213bd123a3efe2f0e445bdd19c870ce145 sources
hash vh1:7327807fe94896b2c26a3750acf41d0a9f66ee64b67d3edab56335e8dca2c04b Target
hash vh1:519e4047347edd610f216f48355d9dd1dac0e70ae0bcc3ed36a7a4e6520ed159 Target::resolve
