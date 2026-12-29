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
hash vh1:1c569a884b94b3205c1a0bc1dd156e9eb66eafd8511a07e6894ca488c585ed97 type_words
hash vh1:4c1b3f8bb6e51cc4a000a266c9913d1d52c7cb56031a976d0ed8dfa815ee9a07 field_type
hash vh1:1895d7549bedf728d2c965b20085536a442c1e7d0120049084e5e6d86d9a11b5 type_text
hash vh1:8c891f19db00fede8a9939c8b51e3c4af884262babcf19a771d5f70d07d3ff34 written_type
hash vh1:bba8f5fd411a096b3710191689cd7c5cebe941d81100ad793da61433dcfc764c signature_types
hash vh1:aa8c90e8a8f8359985568b5b4a73c17f07a10156cb8c18aa8809cf789734904c signature_spacing
hash vh1:13ce4394a7ff8f0cff061db771b8a7c6257e9b06a43935113c795d47b6bbb9ea type_spacing
