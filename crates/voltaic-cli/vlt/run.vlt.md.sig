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
hash vh1:75a9b4aca232c55507ade52f60373c81c9865c70b5de79c893a6df1d66c60390 run
hash vh1:16006568226bb625d6fd23963dfa06507c1d26a7b21e7549cfe77fed2796cb68 Command
hash vh1:d939ae1bb8b5bc0407ba62822af0b0085cea01d72923baede8ceb519dba36ca7 Command::matches
hash vh1:fbb600c1a96984515b00e6337d61c194d4c3df2ee6f66c5f4c5475753b4f80cd Command::not_yet
hash vh1:59a91c5f86cc4ff8e0c4d9a3c9ef16b227f1d695d9c18e13ca3a9f4d9060b6c4 State
hash vh1:8ff0a38443e44ce066bcc47d044d73bd010dab492547b0bbc1a93d38c808e72a COMMANDS
hash vh1:22557956a968d0c27422dd37740c36f964bd66f6b6da1761ba7bae5a11f352ba lookup
hash vh1:0fc16edc7f717e21515d60aa41b7fc6d05576ea714e759d287da95f966e03e96 usage
hash vh1:4ef0816b225c3c8d5399df8863556a202cd70063b5d19f424792845c1143d716 synopsis
hash vh1:d3f3c9db3844f4b21ca5228299e85fcf3e5c5e11a47c16baa3a5a7f5f35788e7 command_help
