# voltaic interface 1.0 — generated, do not edit
edition 4.0
type_words : &str -> String ! mut comma + mut end + mut named + mut spaced @ text shared
tree_text : &TypeExpr -> String @ ty shared
field_type : &TypeExpr -> &str -> String ! mut comma + mut end + mut named + mut spaced @ ty shared, source shared
raw_words : &TypeExpr -> &str -> String @ ty shared, source shared
type_text : &TypeExpr -> &str -> String ! mut comma + mut end + mut named + mut numeric + mut spaced @ ty shared, source shared
written_type : &TypeExpr -> &str -> String ! mut comma + mut end + mut named + mut numeric + mut spaced @ ty shared, source shared
arrow_spelled : &str -> &str -> bool @ written shared, text shared
unnamed_words : &str -> String @ s shared
measured : &str -> bool ! mut numeric @ text shared
signature_types : &str -> String ! mut comma + mut end + mut named + mut spaced @ line shared
signature_spacing : &str -> String ! mut comma + mut end + mut named + mut spaced @ line owned
type_spacing : &str -> String ! mut comma + mut end + mut named + mut spaced @ text owned
token_spacing : &str -> bool -> String ! mut comma + mut end + mut named + mut spaced @ line shared, named_already shared
same_words : &str -> &str -> bool @ a shared, b shared
word_chars : &str -> String @ s shared
hash vh1:dabc3f1dc113fa7bc3b63e589d24988c3d921d376a5b441c4fc4a2f4299e4043 type_words
hash vh1:375c94c637036a52ea9991406f1a28f50f028e8b84d3f3730f52b76b201b52cc tree_text
hash vh1:abfe29c8d191de8e2a426fa638264804a02e55dd4ff4a4dffd27b0ec7a3ed376 field_type
hash vh1:e7de5e402ee8b2031051ab0d27cb0a0ce254132a34af779ab2c14bab6aeb1e04 type_text
hash vh1:38550d5a3fa900f69ba157d732780a70cfd4d2c1e1b1146bfd3db7916565c803 written_type
hash vh1:23eddaddf5528da671cd224dfbf2aa0315c091e3ce0c6ce2039c4e123c721cd1 signature_types
hash vh1:21e282985a96ff2500ace47dc191ca2c9a32d67d869b588a3b7373d1d1ea4000 signature_spacing
hash vh1:5b7ed507fc202eaf3e433da0b8a6e1f116394c33a39cc7f7273d8df9b5d57d8f type_spacing
