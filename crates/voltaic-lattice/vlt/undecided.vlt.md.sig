# voltaic interface 1.0 — generated, do not edit
edition 4.0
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
hash vh1:a027170c4d4980a0c66d6a784fff9b5ee7bf97835a9cde5db716b2c393cd2baa UNDECIDED
hash vh1:53b4c1222c3f9d7868532459859f1558642104a1cb34443b31a14fb1554bc219 Undecided
hash vh1:8c09fdcaaced5b209195ba64045a2b856068498e04a26f414515a9ef0fe27b94 Undecided::judgement
hash vh1:254f6b9960fca8555d9bccf12597c9f5e121bf285ff8a4c0937686884cd6eda2 Undecided::of
hash vh1:f1f5b7d786aa4b2fed2301c7f7ced7d56b9f9bf79113687f815ee9e9c9dff7ae marked
hash vh1:d760a98a6838d49ed705054b827fad2a429dfc6a6c35be25402d92cbf3289a37 blanks
