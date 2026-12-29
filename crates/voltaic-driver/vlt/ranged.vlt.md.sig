# voltaic interface 1.0 — generated, do not edit
edition 4.0
lower : &mut Program -> &Store -> &Outcome -> Vec<Unresolved> @ program shared, store owned, outcome owned
lower_site : &mut Expr -> &Plan -> () ! mut ? @ e shared, plan shared
literal_of : &Expr -> &Plan -> Option<(Span, String)> ! none @ e shared, plan shared
Plan.literals field
Plan.written field
Plan.refused field
hash vh1:5d75a33c9c5958a0eb2eabdfe71b97f7fb68789a29a52acdc4da9c57c528902a Plan
hash vh1:fb2f6a2d98b5397adfa889d2a411a9054a5d86a3cd1b503118deb3496bbee2de lower
hash vh1:a4b21deb6908806b22bdb06b6fae27a7f0788ee67d6774b48b87c953948f11bf lower_site
