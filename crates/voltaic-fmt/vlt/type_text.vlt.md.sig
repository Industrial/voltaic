# voltaic interface 1.0 — generated, do not edit
edition 4.0
type_words : &str -> String ! mut comma + mut end + mut named + mut spaced @ text shared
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
hash vh1:b526863ebec7d6d27b0866083bb94fefe0dc19db991229818ce626bbc8895d40 type_words
hash vh1:1e733e485364391b524e2c56c352706d7454a55435d19a1ddba9c2f657d848f5 field_type
hash vh1:c7e40df5b490a06ae4a4561000166d3f18c75e536e977402363e25dfd3809e32 type_text
hash vh1:9230ea233738d66fa32e48b0a12d0b027607252ee9ada95699fdd8f3f6336dd6 written_type
hash vh1:546dfcada5135ba4384820d4b873b370f2558fdffdaaa34fa6f314f17fbe7afd signature_types
hash vh1:bd5bf4605453da0f5b48aa85e1760a544579f823cd0eb132ee50101fb28540e5 signature_spacing
hash vh1:9b1384be7cc22e6b4a3002893ea67d29ce1723e637bc1fcb2d9b770276c85bc9 type_spacing
