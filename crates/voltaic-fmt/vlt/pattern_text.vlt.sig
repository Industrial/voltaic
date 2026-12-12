# voltaic 2 signature sidecar — generated, do not edit
pattern_text : &Pattern -> String @ pattern shared
binding_pattern_text : &Pattern -> usize -> String @ pattern owned, indent shared
beside_a_keyword : &Pattern -> String @ pattern shared
joined : &[Pattern] -> String @ items shared
pattern_argument : &Pattern -> String @ pattern owned
stands_alone : &Pattern -> bool @ pattern shared
record_field_text : &RecordPatternField -> String @ field shared
