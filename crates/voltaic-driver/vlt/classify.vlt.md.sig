# voltaic 2 signature sidecar — generated, do not edit
fmt : Class -> &mut Formatter<'_> -> Result @ it shared, f shared
markers : Vec<Marker>
add : &mut Vec<Marker> -> &str -> &str -> Class -> () @ into shared, needle shared, construct shared, kind shared
at_end : &mut Vec<Marker> -> &str -> &str -> Class -> () @ into shared, needle shared, construct shared, kind shared
at_start : &mut Vec<Marker> -> &str -> &str -> Class -> () @ into shared, needle shared, construct shared, kind shared
at : &mut Vec<Marker> -> &str -> &str -> Class -> Position -> () @ into shared, needle shared, construct shared, kind owned, position owned
of_class : Verdict -> Class -> Vec<&Finding> @ it shared, wanted shared
classify : &str -> Verdict ! mut worst @ source shared
refinement_line : &str -> bool @ text shared
classify_code : &str -> Verdict ! mut bytes + mut i + mut kept + mut worst + diverge @ source shared
composed : &str -> Vec<Finding> @ source shared
refused : &str -> Vec<Finding> ! mut bytes + mut i + diverge @ source shared
is_macro_body : &TokenKind -> bool @ __vlt_a0 shared
manual_finding : (usize, String) -> Finding @ refusal shared
is_composition : &TokenKind -> bool @ __vlt_a0 shared
opens_an_operand : &TokenKind -> bool @ __vlt_a0 shared
code_only : &str -> String ! mut bytes + mut i + diverge @ source owned
blanked : &str -> (&TokenKind -> bool ! e) -> String ! mut bytes + mut i + diverge + e @ source shared, hidden shared
is_literal : &TokenKind -> bool @ __vlt_a0 shared
hits : &str -> &Marker -> bool @ text owned, marker shared
opens_a_statement : &str -> &str -> bool @ text shared, raw shared
mentions : &str -> &str -> bool @ text shared, raw owned
is_word : &str -> bool @ needle shared
is_word_byte : &str -> bool @ held shared
is_comment : &str -> bool @ text shared
record : Tally -> Class -> () ! mut ? + mut it @ it unique, kind shared
count : Tally -> Class -> usize @ it shared, kind shared
blocking : Tally -> usize @ it shared
new : Tally
KEPT_AS_WRITTEN : &str
COMPOSITION : &str
Class.fmt method
Marker.needle field
Marker.construct field
Marker.kind field
Marker.position field
Finding.line field
Finding.construct field
Finding.kind field
Verdict.kind field
Verdict.findings field
Verdict.of_class method
Tally.files field
Tally.by_class field
Tally.record method
Tally.count method
Tally.blocking method
Tally.new method
