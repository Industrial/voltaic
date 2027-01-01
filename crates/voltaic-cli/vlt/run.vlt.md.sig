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
hash vh1:6afb8313b4f991843ff800ee1eacfc80e3720c96dc74db710002e3e3aa6fc1a9 run
hash vh1:16006568226bb625d6fd23963dfa06507c1d26a7b21e7549cfe77fed2796cb68 Command
hash vh1:af42100e77fda75313ab3183153193e7584a0d42d14e7b720d31fa4785a8c84a Command::matches
hash vh1:fbb600c1a96984515b00e6337d61c194d4c3df2ee6f66c5f4c5475753b4f80cd Command::not_yet
hash vh1:59a91c5f86cc4ff8e0c4d9a3c9ef16b227f1d695d9c18e13ca3a9f4d9060b6c4 State
hash vh1:229d83de07c6fe33d449699ffe8043577a38fea19d1c53d87c9d9aa575f46337 COMMANDS
hash vh1:99fa54984ce025ed951bbe0d86bedb7b219428d1e54461ddb4bb62fec29b046f lookup
hash vh1:f5e1f382af06d05cfc2183be26353f10170e70067c2e9995de0ff234208fe891 usage
hash vh1:4ef0816b225c3c8d5399df8863556a202cd70063b5d19f424792845c1143d716 synopsis
hash vh1:d3f3c9db3844f4b21ca5228299e85fcf3e5c5e11a47c16baa3a5a7f5f35788e7 command_help
