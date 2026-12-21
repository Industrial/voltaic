# voltaic 2 signature sidecar — generated, do not edit
hatch_at : proc_macro2::Span -> &str -> &str -> Hatch @ span shared, what shared, reason shared
slice : &str -> usize -> usize -> String @ source shared, from shared, to shared
spanned : &str -> proc_macro2::Span -> String @ source shared, span shared
dedented : &str -> Vec<String> ! mut least @ text shared
item_hatch : &str -> String ! mut least @ text owned
expr_hatch : &str -> usize -> String ! mut least @ text shared, indent shared
has_comment : &str -> bool ! mut i + mut quoted + diverge @ text shared
gap_comments : &str -> usize -> Vec<String> @ text shared, indent shared
gap_is_plain : &str -> bool @ text shared
shorten : &impl std::fmt::Display -> String @ shown shared
kept_reason : &Forced -> usize -> Option<&str> ! none @ forced shared, start shared
idiom_at : &Forced -> usize -> bool @ forced shared, start shared
plain_range : &mut Forced -> usize -> usize -> bool @ forced shared, from owned, to owned
escalate : &mut Forced -> usize -> bool -> bool @ forced shared, start shared, broken shared
mark : Vec<String> -> usize -> Vec<String> @ lines shared, start shared
unmark : &[String] -> usize -> (String, Vec<(usize, usize, usize)>) @ lines shared, base shared
one_line : &str -> String @ text shared
rename_word : &str -> &str -> &str -> String ! diverge @ text shared, from shared, to shared
MARK : char
RESERVED : &str
Hatch.line field
Hatch.column field
Hatch.what field
Hatch.reason field
Forced.idiomatic field
Forced.literal field
Forced.plain field
Forced.differ field
Forced.broken field
