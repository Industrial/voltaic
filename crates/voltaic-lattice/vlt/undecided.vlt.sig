# voltaic 2 signature sidecar — generated, do not edit
judgement : Undecided -> &Inferred -> &Outcome -> Ty ! diverge @ it shared, definition shared, outcome shared
of : &Store -> &Outcome -> Undecided @ store shared, outcome shared
contested : &Obligation -> Vec<Variable> @ obligation shared
residual : &Constraint -> &Outcome -> &mut Vec<Variable> -> () @ held shared, outcome shared, found shared
gather : Vec<Variable> -> &mut Vec<Variable> -> () @ holes shared, found shared
marked : &Ty -> &Outcome -> &[Variable] -> Ty ! diverge @ t shared, outcome owned, open owned
blanks : &Ty -> usize ! diverge @ t shared
UNDECIDED : &str
Undecided.open field
Undecided.disputed field
Undecided.judgement method
Undecided.of method
