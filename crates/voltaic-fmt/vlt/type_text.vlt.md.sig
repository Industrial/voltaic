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
hash vh1:eeb2da732ad040f3490b3ea5b8a08cf4146e86991fcbdfabcea84cf01b3b5ff6 tree_text
hash vh1:abfe29c8d191de8e2a426fa638264804a02e55dd4ff4a4dffd27b0ec7a3ed376 field_type
hash vh1:50fd0b4e1b90a785cc5a45ee8de7fc060178c4ee70cccf50ccb4b3d4c8e854a3 type_text
hash vh1:4a1fe7507bf032f515b296f3e1427196fadc8e27df31a922e297382c7c061f20 written_type
hash vh1:23eddaddf5528da671cd224dfbf2aa0315c091e3ce0c6ce2039c4e123c721cd1 signature_types
hash vh1:21e282985a96ff2500ace47dc191ca2c9a32d67d869b588a3b7373d1d1ea4000 signature_spacing
hash vh1:5b7ed507fc202eaf3e433da0b8a6e1f116394c33a39cc7f7273d8df9b5d57d8f type_spacing
