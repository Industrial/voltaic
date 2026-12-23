# voltaic 2 signature sidecar — generated, do not edit
pattern_text : &Pattern -> String ! diverge @ pattern shared
binding_pattern_text : &Pattern -> usize -> String ! diverge @ pattern owned, indent shared
beside_a_keyword : &Pattern -> String ! diverge @ pattern shared
joined : &[Pattern] -> String ! diverge @ items shared
pattern_argument : &Pattern -> String ! diverge @ pattern owned
stands_alone : &Pattern -> bool @ pattern shared
record_field_text : &RecordPatternField -> String ! diverge @ field shared
