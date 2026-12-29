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
hash vh1:58172a28f240cccc91ac7a187749b59316fe1e71196f10cdc60971665991473c run
hash vh1:16006568226bb625d6fd23963dfa06507c1d26a7b21e7549cfe77fed2796cb68 Command
hash vh1:d939ae1bb8b5bc0407ba62822af0b0085cea01d72923baede8ceb519dba36ca7 Command::matches
hash vh1:fbb600c1a96984515b00e6337d61c194d4c3df2ee6f66c5f4c5475753b4f80cd Command::not_yet
hash vh1:59a91c5f86cc4ff8e0c4d9a3c9ef16b227f1d695d9c18e13ca3a9f4d9060b6c4 State
hash vh1:79ca96cddf182d5ffb749fbfe9ae8798d857b8b272be1cfc47d87c6d64f56988 COMMANDS
hash vh1:375c72a3c4dabf2a7192642b6e76f7fca890451eb6fe7ccaf6c58022e12c4c90 lookup
hash vh1:1f691bfc7e1d7e11f5726800301bcbfdbd323a0444ab17c2389614b8bcc2f7e4 usage
hash vh1:746fe5de9dbcc54bac1d2fc08f644566b251b5ca5181aebb6d5d9083dab8f328 synopsis
hash vh1:03866c9c6973ee202eeacc1dae3d22854a36c4b02878c9d3aada70d10fb55d1c command_help
