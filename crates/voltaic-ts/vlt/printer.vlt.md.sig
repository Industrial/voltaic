# voltaic 2 signature sidecar — generated, do not edit
printed : Printed -> usize @ it shared
skipped : Printed -> usize @ it shared
print : &Program -> Printed ! diverge @ program shared
known : &Candidate -> Known @ candidate shared
is_type : &Candidate -> bool @ candidate shared
assembled : &[String] -> &[Outcome] -> String @ emitted shared, outcomes shared
candidates : &Program -> Vec<Candidate> @ program shared
candidate : &str -> &str -> usize -> usize -> Candidate @ name shared, kind owned, item owned, arity owned
attempt : &Program -> &Candidate -> &Scope -> Result<String, String> ! fail String @ program shared, candidate shared, known shared
PRELUDE : &str
HEADER : &str
Outcome.name field
Outcome.kind field
Outcome.reason field
Printed.text field
Printed.outcomes field
Printed.printed method
Printed.skipped method
Candidate.name field
Candidate.kind field
Candidate.item field
Candidate.arity field
