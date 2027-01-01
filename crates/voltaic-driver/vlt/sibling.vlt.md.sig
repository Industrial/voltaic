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
hash vh1:856ca59ee23c829e0e0c7fde8552cd1bb43060baaad4c3fa359559a11a583403 refilled
hash vh1:b45808a961c63dd878598c12e296f1820dc53359d65b5cec8f6dc555d9c2b0e2 resettled
hash vh1:aaa53e9a6cfc8c41486f76157ae549ee6878e18a7e0b0d0af251443a6a1cf98a wants_siblings
hash vh1:91cd691e1f61fc432fd072eacf3bce871a10e93d04c43d0519f18aa51ebcbfcf sibling_signatures
