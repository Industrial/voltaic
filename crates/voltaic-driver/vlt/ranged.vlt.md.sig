# voltaic interface 1.0 — generated, do not edit
edition 4.0
lower : &mut Program -> &Store -> &Outcome -> Vec<Unresolved> @ program shared, store owned, outcome owned
lower_site : &mut Expr -> &Plan -> () ! mut ? @ e shared, plan shared
literal_of : &Expr -> &Plan -> Option<(Span, String)> ! none @ e shared, plan shared
Plan.literals field
Plan.written field
Plan.refused field
hash vh1:5d75a33c9c5958a0eb2eabdfe71b97f7fb68789a29a52acdc4da9c57c528902a Plan
hash vh1:5dbfbb8ce74af2e64e60878840b744f41cd05e7dbc07e1aca261b845d93b0092 lower
hash vh1:a2dbff32ecac1a602b5b7ea253298dac4533528168bd8bedb197a2f0f27b956d lower_site
