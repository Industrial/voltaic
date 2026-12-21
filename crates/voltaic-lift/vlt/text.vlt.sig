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
RESERVED : &str
Hatch.line field
Hatch.column field
Hatch.what field
Hatch.reason field
