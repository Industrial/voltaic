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
hash vh1:3e6760781411ec887e976e61d8e333e4be0c8687a08f9fce16d7ab00c68a4a4f watch_command
hash vh1:ebf41961f2ddb626ab8d57f87984a4365ed04130b9d8328cc2598c62d3de9368 schemas_of
hash vh1:09c3078c5574df869595b798a446ef9f7f961897f0b9306cb60aa7be2ea28350 is_change
hash vh1:765d761583c78f9e55a9a86e9dee7cd7e53ebaa0808cf563ed0b02154dd1f9ca is_relevant
hash vh1:142863aba1968599f050c014cd63ac5996903695f1075c5d0a87f92c3ec4bda7 report
hash vh1:fac16ab01b7734469099dbef47fd3f9f093d233b609a35e11b33fb730396c848 run_build
hash vh1:f555b4c5e551f8da6280dec17f0ebb3ea786b02d7035e5d4e10f455aa41227dc sources
hash vh1:7327807fe94896b2c26a3750acf41d0a9f66ee64b67d3edab56335e8dca2c04b Target
hash vh1:e912712aa6a658ee4e33be76aa206c7cd8fea21d4d24fb7024cb83575b093916 Target::resolve
