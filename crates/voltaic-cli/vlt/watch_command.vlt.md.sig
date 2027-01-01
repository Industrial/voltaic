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
hash vh1:adfb2ab1760c55d69db4190aeb37be74a4d9045f2959fb2b60b94e6a1be36659 watch_command
hash vh1:ebf41961f2ddb626ab8d57f87984a4365ed04130b9d8328cc2598c62d3de9368 schemas_of
hash vh1:09c3078c5574df869595b798a446ef9f7f961897f0b9306cb60aa7be2ea28350 is_change
hash vh1:765d761583c78f9e55a9a86e9dee7cd7e53ebaa0808cf563ed0b02154dd1f9ca is_relevant
hash vh1:175df9259f6089b3b0df031f341648c64f573c57f04611d766f0269b22c3a008 report
hash vh1:d0aa566d865b5d71d8cc8c4f5af4df6e35365657247355db61a60c552dbb9456 run_build
hash vh1:f555b4c5e551f8da6280dec17f0ebb3ea786b02d7035e5d4e10f455aa41227dc sources
hash vh1:7327807fe94896b2c26a3750acf41d0a9f66ee64b67d3edab56335e8dca2c04b Target
hash vh1:e912712aa6a658ee4e33be76aa206c7cd8fea21d4d24fb7024cb83575b093916 Target::resolve
