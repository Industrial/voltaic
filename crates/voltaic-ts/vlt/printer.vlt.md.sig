# voltaic interface 1.0 — generated, do not edit
edition 4.0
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
hash vh1:1e5fe1a3018fac9f6b70b44ebaaf79461de4ff1ad9fbf694ae143c73f29893e4 PRELUDE
hash vh1:7ec7282327fb5766e504a2b400306a67066e4467a667b50ece138af3c431fdec HEADER
hash vh1:049c048a6190ff8ac5615a555abcbd125d0bc1051d13fa01c909bf3c72215736 Outcome
hash vh1:8edfd3a4fe55f517625558ecde22017ac9dad2ca799e397545e487a44eb731a0 Printed
hash vh1:11e0da6052bf3740f85415220b2019535c932ea3ce9652260055f0a27cd41c23 Printed::printed
hash vh1:64b5e48c9e8a2c1bf8dfa16e92b825319c795207999785734432c23cceec880e Printed::skipped
hash vh1:70c52f5338ea9f26a05583d26bd28ab6df1a495bbbb659e36ea7885d74bc7a93 print
