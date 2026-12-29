# voltaic interface 1.0 — generated, do not edit
edition 4.0
run : &[String] -> Result<(), String> ! fail String + io @ args shared
matches : Command -> &str -> bool @ it shared, arg shared
not_yet : Command -> Option<String> ! none @ it shared
lookup : &str -> Option<&Command> ! none @ arg shared
usage : String
synopsis : &str -> &str @ name shared
command_help : &Command -> String @ command shared
COMMANDS : &[Command]
Command.name field
Command.summary field
Command.state field
Command.matches method
Command.not_yet method
State.plan field
State.id field
State.Ready variant 0
State.Planned variant 2
hash vh1:875cb1bc4a2aec25967fede1fb6676c98aeae65d5c317840421121ab9daa8cd3 run
hash vh1:16006568226bb625d6fd23963dfa06507c1d26a7b21e7549cfe77fed2796cb68 Command
hash vh1:d939ae1bb8b5bc0407ba62822af0b0085cea01d72923baede8ceb519dba36ca7 Command::matches
hash vh1:c744649c29ffbadd0036f2d98d44afa049ca871acd85ac0aa1353f4d9b726b39 Command::not_yet
hash vh1:59a91c5f86cc4ff8e0c4d9a3c9ef16b227f1d695d9c18e13ca3a9f4d9060b6c4 State
hash vh1:0989c58d4b953997a87625498348584d6074dcd81c07a310855b169bee198035 COMMANDS
hash vh1:840fa86fb40d190fe3384724022b63de4a18a3500258b6d0b0dbd58ecf262147 lookup
hash vh1:356a1fb7c8870cd2edc39d4608e3445e3fc8a3a7f5a985e57c91083162f48d5f usage
hash vh1:2d036065966e651d29bfa1369baa3238f06d263aa20410e5409884f48317a424 synopsis
hash vh1:c9c87719da348fdec4a9b592c856ed6c4a3249b0098d761eae6211feabf29352 command_help
