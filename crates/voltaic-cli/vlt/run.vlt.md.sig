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
hash vh1:eda98f50ff649dcf6142d46ebfc86aefd9b6d2fe7dede7d1b7a73d843fb8666d run
hash vh1:16006568226bb625d6fd23963dfa06507c1d26a7b21e7549cfe77fed2796cb68 Command
hash vh1:d939ae1bb8b5bc0407ba62822af0b0085cea01d72923baede8ceb519dba36ca7 Command::matches
hash vh1:fbb600c1a96984515b00e6337d61c194d4c3df2ee6f66c5f4c5475753b4f80cd Command::not_yet
hash vh1:59a91c5f86cc4ff8e0c4d9a3c9ef16b227f1d695d9c18e13ca3a9f4d9060b6c4 State
hash vh1:d93cf4794bac752246a9c674fad10104ec08d9984ca845516ea15d658fac8f86 COMMANDS
hash vh1:fdba64262fb5195aaccddef2e39dc70c3673b385b420f02b8e60a433c8449843 lookup
hash vh1:caf8369532ff2e9fb6847f847c24c1961f2c712fff0062a6d67272053e9a6e22 usage
hash vh1:4ef0816b225c3c8d5399df8863556a202cd70063b5d19f424792845c1143d716 synopsis
hash vh1:d3f3c9db3844f4b21ca5228299e85fcf3e5c5e11a47c16baa3a5a7f5f35788e7 command_help
