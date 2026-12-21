# voltaic 2 signature sidecar — generated, do not edit
span : Pattern -> Span ! diverge @ it shared
is_irrefutable : Pattern -> bool @ it shared
rust_text : Pattern -> String ! mut at + mut b + mut exact + mut k + mut needed + mut ranged + mut start + diverge @ it shared
binders : Pattern -> Vec<String> @ it shared
collect_binders : Pattern -> &mut Vec<String> -> () @ it shared, into shared
rust_text : RecordPatternField -> String ! mut at + mut b + mut exact + mut k + mut needed + mut ranged + mut start + diverge @ it shared
suffix : ByteOrder -> &str @ it shared
little_refusal : ByteOrder -> usize -> usize -> Option<String> ! none @ order shared, at shared, width shared
binary_lowering : &[BitField] -> Option<&Pattern> -> Result<BinaryLowering, (String, Span)> ! fail (String, Span) + mut at + mut b + mut exact + mut k + mut needed + mut ranged + mut start + diverge @ fields shared, tail shared
bit_runs : &[(usize, Span)] -> Result<Vec<(usize, usize)>, (String, Span)> ! fail (String, Span) + mut at + mut start @ fields shared
run_index : &[(usize, usize)] -> usize -> usize @ runs shared, at shared
unsigned_type : usize -> &str @ bits shared
unsigned_bytes : usize -> usize @ bits shared
field_expr : (usize, usize) -> usize -> usize -> bool -> String @ run shared, at shared, width shared, little shared
literal_value : &str -> Option<u128> ! none @ text shared
Pattern.0 field
Pattern.text field
Pattern.span field
Pattern.lo field
Pattern.hi field
Pattern.inclusive field
Pattern.path field
Pattern.args field
Pattern.items field
Pattern.fields field
Pattern.rest field
Pattern.name field
Pattern.inner field
Pattern.mutable field
Pattern.binder field
Pattern.ty field
Pattern.tail field
Pattern.span method
Pattern.is_irrefutable method
Pattern.rust_text method
Pattern.binders method
Pattern.collect_binders method
RecordPatternField.name field
RecordPatternField.pattern field
RecordPatternField.rust_text method
BitField.value field
BitField.width field
BitField.order field
BitField.span field
ByteOrder.suffix method
BinaryLowering.slice field
BinaryLowering.items field
BinaryLowering.fields field
