# voltaic interface 1.0 — generated, do not edit
edition 4.0
join : Mode -> Mode -> Mode @ it owned, other owned
permits : Mode -> Mode -> bool @ it owned, needed shared
label : Mode -> &str @ it owned
emits : Mode -> &str @ it owned
least : Mode
greatest : Mode
of_receiver : &str -> Option<Mode> ! none @ name shared
of_written : &Ty -> Mode @ written shared
fmt : Mode -> &mut Formatter<'_> -> Result @ it shared, f shared
Mode.join method
Mode.permits method
Mode.label method
Mode.emits method
Mode.least method
Mode.greatest method
Mode.of_receiver method
Mode.of_written method
Mode.fmt method
Mode.Shared variant 0
Mode.Unique variant 0
Mode.Owned variant 0
instance Display Mode
hash vh1:7a4461c84c32a029887daed9df2b7c5ad1d92242828a0d0c9317232e73919be1 Mode
hash vh1:e8434acbb8ddc152f56d4befadd1b97c08e427e0c54baf2e4492eb129bfba50d Mode::join
hash vh1:682eecf9597e7f6314260d10c8d18f30ba738409ef6f2d509b88654d53c8ebc1 Mode::permits
hash vh1:4bb1ae68ac651f1e46164aba7e5ed00f7ebf9cd39a5cb116f6d7efed0980d21b Mode::label
hash vh1:1663933c5ea7e447876d639d99ed3834f341ff5379409c6231aaed43b1526353 Mode::emits
hash vh1:e59430e8919f7df52b570bbc97fe5c29833ee4294adfcdc97793ce43cbeea428 Mode::least
hash vh1:7692001e4d8818aa8f410c60feafc310a01aa7dff69c7bc5eaef7104ade6d786 Mode::greatest
hash vh1:6e84807302d16a806bcb86da4b32844af88db8cb659dd16341478cc81e9b0b08 Mode::of_receiver
hash vh1:d02c5f11669b11de7867e1dd641ef9273ff2eaf67c0911bd8ba11dbac8fbb5ec Mode::of_written
