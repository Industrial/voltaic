# voltaic interface 1.0 — generated, do not edit
edition 4.0
function_ir : &str -> &str -> &Path -> Option<String> ! none + io + mut inside + mut rest + diverge @ source shared, name shared, scratch shared
module_ir : &str -> &str -> &Path -> Option<String> ! none + io + mut inside + mut rest + diverge @ source shared, name shared, scratch shared
function_asm : &str -> &str -> &Path -> Option<String> ! none + io + mut inside + mut rest + diverge @ source shared, name shared, scratch shared
compiled : &str -> &str -> &Path -> &str -> &str -> Option<String> ! none + io @ source shared, name shared, scratch shared, emit shared, extension shared
listing_of : &str -> &str -> String ! mut inside @ text shared, name shared
strip_asm_comment : &str -> &str @ line owned
labels_renamed : &str -> String ! mut rest + diverge @ listing owned
renamed_after : &str -> &str -> String ! mut rest + diverge @ listing shared, prefix shared
alpha_renamed : &str -> String ! mut rest + diverge @ body shared
body_of : &str -> &str -> String ! mut inside @ text shared, name shared
bodies_of : &str -> String ! mut inside @ text shared
mark_target : &str -> &str -> String @ source shared, name shared
strip_debug : &str -> &str @ line owned
hash vh1:11e61a7256c9fa64c52811f3f8a0471a2e66267ccbbd698c29d378579c1aeb00 function_ir
hash vh1:74abc22b8b3e7113821a7667b02003f5411faad4ab703f053db962e56eb0a6e0 module_ir
hash vh1:9b2007a40676ee4052ff73513476f4856f6404e8ccae5de721c825e7a15fa87a function_asm
hash vh1:742b3db6e5a9e25e61c73f063d2a2df091f8552cde37c107ba87a021501f7ffe compiled
hash vh1:dc4b6839974c4805183e99f1c0060fe9bdf4f3a29724d7d5274f030085745e29 listing_of
hash vh1:c691e40b2a5b6e4a4e660568a11bdbd5576495b5b9a46b767ac7947d7093d9a9 strip_asm_comment
hash vh1:13637c61788709f34b4b9040d21077b3e3c7c7b7b77f4360cb543d16575a6eb3 labels_renamed
hash vh1:abeef13722b05bd6c1e9e826e1f52e321163015a47583f842acb9478251a2696 renamed_after
hash vh1:dc5f9370446a2a758c4798dcfb24900c9f93d37472645b18b6d20bc078f478ba alpha_renamed
hash vh1:4107bc317b630e6d81f3640e0b053a7299aba8b0c58f9a50070a598a55218a8f body_of
hash vh1:0584a195da2ca6d23ae87723d77deda7556cb4b01cf1f5e9c5afb8293f9dd3a6 bodies_of
hash vh1:ef094bdb540449d4bb2646a2f31cc59b98a683dcaf3b8ac5f3d7d1f097c7b095 mark_target
hash vh1:f6b6111f35550d5a5732ff76e126c23c58a6d8d67a3b4c629b038567456dca63 strip_debug
