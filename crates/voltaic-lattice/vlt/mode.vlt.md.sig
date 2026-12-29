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
hash vh1:5bf11984d5bf26dd6eaf4e34dfb033348c302e9d1628ecb37200083ebbf41231 Mode::join
hash vh1:682eecf9597e7f6314260d10c8d18f30ba738409ef6f2d509b88654d53c8ebc1 Mode::permits
hash vh1:4bb1ae68ac651f1e46164aba7e5ed00f7ebf9cd39a5cb116f6d7efed0980d21b Mode::label
hash vh1:1663933c5ea7e447876d639d99ed3834f341ff5379409c6231aaed43b1526353 Mode::emits
hash vh1:e59430e8919f7df52b570bbc97fe5c29833ee4294adfcdc97793ce43cbeea428 Mode::least
hash vh1:7692001e4d8818aa8f410c60feafc310a01aa7dff69c7bc5eaef7104ade6d786 Mode::greatest
hash vh1:4e021e64f942fce23fc919208b41cabf82d332deb9b1ce4a9a4aa1fbcf7dd8f1 Mode::of_receiver
hash vh1:aa160eb28fd455a339a66ad701afbdbd86a28b1f1b20fdf5ff35ae27b24b552c Mode::of_written
