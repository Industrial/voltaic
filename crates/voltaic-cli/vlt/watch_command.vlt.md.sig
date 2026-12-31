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
hash vh1:91f2c242c21611c740601634d8ba8be8094f07c0bf03bbf2ca6bd75ed3573a21 watch_command
hash vh1:ebf41961f2ddb626ab8d57f87984a4365ed04130b9d8328cc2598c62d3de9368 schemas_of
hash vh1:09c3078c5574df869595b798a446ef9f7f961897f0b9306cb60aa7be2ea28350 is_change
hash vh1:765d761583c78f9e55a9a86e9dee7cd7e53ebaa0808cf563ed0b02154dd1f9ca is_relevant
hash vh1:ea08457d27cc52a2c493f910a8f8f5daac980a4042e1815a0eed5be4fcd7302b report
hash vh1:e231376a5d0baabcb2a74ed9a5d18da0a2dc2dccb6b7b2989c81915882e4a3b4 run_build
hash vh1:f555b4c5e551f8da6280dec17f0ebb3ea786b02d7035e5d4e10f455aa41227dc sources
hash vh1:7327807fe94896b2c26a3750acf41d0a9f66ee64b67d3edab56335e8dca2c04b Target
hash vh1:e912712aa6a658ee4e33be76aa206c7cd8fea21d4d24fb7024cb83575b093916 Target::resolve
