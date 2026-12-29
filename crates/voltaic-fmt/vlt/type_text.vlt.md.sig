# voltaic 2 signature sidecar — generated, do not edit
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
