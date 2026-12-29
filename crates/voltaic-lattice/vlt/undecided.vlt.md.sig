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
hash vh1:3dc834f41b6d3bada180b04f229495584788d6c9defd7b32ca0087ed4c954f33 Undecided::judgement
hash vh1:28a273efec98b4cabe237050a0bdb24575276b528bb6b831163d503b3d242355 Undecided::of
hash vh1:de238bc4b83c7f8a6afac8a05fb3a8177958faf2cae2f3b55e04706e857e2ef1 marked
hash vh1:d760a98a6838d49ed705054b827fad2a429dfc6a6c35be25402d92cbf3289a37 blanks
