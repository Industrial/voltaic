# voltaic interface 1.0 — generated, do not edit
edition 4.0
refilled : &Program -> &Path -> &Declarations -> (Report, Outcome) -> (Report, Outcome) ! io + mut depth + mut out + mut skipping + diverge @ program owned, from owned, published owned, solved shared
resettled : &Program -> &Path -> Report -> Outcome -> (Report, Outcome) ! io + mut depth + mut out + mut skipping + diverge @ program owned, from owned, walked shared, first shared
resolved : &Program -> &Path -> &Declarations -> Declarations -> (Report, Outcome) @ program shared, from shared, published shared, signatures shared
wants_siblings : &Program -> &Report -> &Outcome -> bool @ program shared, found shared, outcome shared
sibling_signatures : &Program -> &Path -> Vec<(String, Ty, Vec<String>)> ! io + mut depth + mut out + mut skipping + diverge @ program shared, from shared
published_judgement : &str -> &Path -> Option<String> ! none + io @ path shared, from shared
module_of : &Path -> &Path -> String @ dir shared, sidecar shared
rowless : &str -> String ! mut depth + mut out + mut skipping + diverge @ text shared
variables_of : &str -> Vec<String> @ text shared
not_word : char -> bool @ c shared
hash vh1:3a4825538b64607fc9fde419c0e5554d78b79cb2b686c1338689ce59724abedd refilled
hash vh1:a7beccf466a329e3ce5238b124ac829b4f19a1eedda600deab64a56d687a0741 resettled
hash vh1:aaa53e9a6cfc8c41486f76157ae549ee6878e18a7e0b0d0af251443a6a1cf98a wants_siblings
hash vh1:77e43a5e150c134b3210df3cd5cf57b77dd414a9b0b21ffb360c74ae64b52d2e sibling_signatures
