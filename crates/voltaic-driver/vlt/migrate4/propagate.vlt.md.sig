# voltaic interface 1.0 — generated, do not edit
edition 4.0
ATTRIBUTE : &str
propagate_rewrite : &Path -> &str -> Result<Rewritten, Refusal> ! fail Refusal + mut all + mut at + mut before + mut now + diverge @ path shared, text owned
armed_text : &str -> usize -> String @ text shared, at shared
gap_after : &str -> &str @ head shared
first_code : &str -> usize ! mut at + diverge @ text shared
first_undocumented : &str -> usize ! mut at + mut before + diverge @ text shared
documented : &str -> usize -> bool @ text shared, at shared
RELIES : &str
UNBUILT : &str
EITHER : &str
read_as : &Path -> &str -> Option<&str> ! none + mut at + diverge @ path shared, text shared
errors_in : &Path -> &str -> usize @ path shared, text shared
refused : &str -> Refusal @ reason shared
unchanged_renames : String -> Rewritten @ text owned
reviewed : &str -> &str -> Rewritten @ text shared, reason shared
same : &Path -> &str -> &(String, String) -> bool @ path shared, text shared, was shared
shifted : &[(usize, usize)] -> usize -> usize -> Vec<(usize, usize)> @ spans shared, from shared, by shared
shifted_one : &(usize, usize) -> usize -> usize -> (usize, usize) @ span shared, from shared, by shared
marked : &Path -> &str -> &[(usize, usize)] -> &(String, String) -> String ! mut all + mut now @ path shared, text shared, sites shared, was shared
dropped : &Path -> &str -> &[(usize, usize)] -> &(String, String) -> String ! mut all + mut now @ path shared, text shared, sites shared, was shared
spelled : &str -> usize -> usize -> bool -> String @ text shared, start shared, end shared, wrapped shared
cut : &str -> usize -> usize -> bool -> String @ text shared, start shared, end shared, unwrap shared
PROPAGATE : Rewrite
hash vh1:cd48a3e4597886bb6fa8ccf480e4008ee2372f789adb16ff84c94c9be9dccc15 PROPAGATE
