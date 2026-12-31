# voltaic interface 1.0 — generated, do not edit
edition 4.0
thread : &mut Program -> &Capabilities -> Vec<Unresolved> ! mut ? @ program shared, found owned
own_of : &FnDecl -> &Capabilities -> Vec<String> @ f shared, found shared
capability_name : &str -> String @ effect shared
handler_name : &Capabilities -> Span -> String @ found shared, at shared
takes : &mut FnDecl -> &[String] -> &Capabilities -> () @ f shared, needs shared, found shared
effect_site : &mut Expr -> &Plan -> () ! mut ? + mut held @ e shared, plan shared
close : &mut Block -> &Plan -> () ! mut held @ body shared, plan shared
supply_of : &Plan -> &str -> Option<Span> -> &Ident -> Option<Supply> ! none @ plan shared, effect owned, supplier shared, called shared
passed : &Plan -> &Supply -> Span -> Expr @ plan shared, supply shared, at owned
refer : bool -> Expr -> Span -> Expr @ unique shared, inner owned, at owned
unary : UnaryOp -> Expr -> Span -> Expr @ op owned, operand owned, at owned
named_expr : &str -> Span -> Expr @ name shared, at owned
handler_problems : &Capabilities -> Vec<Unresolved> @ found shared
unhandled : &Plan -> &str -> &Ident -> Unresolved @ plan shared, effect shared, called shared
value_use : &Reach -> Unresolved @ reach shared
Supply.effect field
Supply.access field
Supply.name field
Supply.binder field
Plan.found field
Plan.own field
Plan.context field
Plan.unique field
Plan.claimed field
Plan.open field
hash vh1:e6dcae847d705cbc297c9bc42e142a45ffe7209ed89aa573d8eb3e7cc52c3e1c Plan
hash vh1:7dcabad85a5e692626da742dfc85aae61ee81a568b27fbcbed0cafbe46e08122 thread
hash vh1:e7e6d6f02afcedf659ed3868e73a6839ba2d1ebcb42b5b0ed4f943a169470e01 capability_name
hash vh1:324f0dfbaac5aada43b5d9f0061cf5fa228a979d2989d23679b44d4aea09142e effect_site
