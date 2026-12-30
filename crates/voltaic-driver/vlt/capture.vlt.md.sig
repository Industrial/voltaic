# voltaic interface 1.0 — generated, do not edit
edition 4.0
captured_sources : &Block -> Vec<(String, Span)> ! mut at + mut previous @ body shared
bare : &Expr -> &Expr @ e owned
borrowed_in : &Item -> Vec<(String, String)> @ item shared
is_short_borrow : &str -> bool @ text shared
borrowed_captures : &Block -> &[(String, String)] -> Vec<(String, Span, String)> ! mut at @ body shared, borrowed shared
mention_site : &mut Expr -> &RefCell<Vec<(String, Span)>> -> () @ e shared, names shared
moving_closures : &Program -> &voltaic_lattice::Query -> Vec<Span> ! mut at + diverge @ program shared, query shared
escaping_closures : &Program -> Vec<Expr> ! mut at + diverge @ program shared
closures_in : &Expr -> Vec<Expr> ! diverge @ e shared
keeps : &Program -> &Expr -> usize -> bool @ program shared, callee shared, at shared
kept_type : &Program -> &str -> usize -> Option<String> ! none @ program shared, name shared, at shared
needs_move : &Expr -> bool -> &voltaic_lattice::Query -> bool @ closure shared, escapes shared, query shared
owned_capture : &Expr -> Span -> &voltaic_lattice::Query -> bool @ body shared, at shared, query shared
binder_at : &str -> usize -> Span -> &voltaic_lattice::Query -> Option<voltaic_lattice::Local> ! none @ name shared, offset shared, closure shared, query shared
copied : &voltaic_lattice::Local -> &voltaic_lattice::Query -> bool @ binder shared, query shared
written_moves : &Program -> &voltaic_lattice::Query -> Vec<Span> ! mut ? + mut at + diverge @ program shared, query shared
written_move : &Expr -> bool @ __vlt_a0 shared
unmoved : &Expr -> Expr ! mut ? @ closure shared
hash vh1:c08e957708edc5920b0b4b4d679abef222b1ff9c9a3bd5db4179c64ba781ef66 captured_sources
hash vh1:a2c02beecd6ce8594585772867319251d23115e52f3756896c225efbdde92a14 borrowed_in
hash vh1:a2d1fe731d7b510f9ed1b8220b0f8aed6fba2dbb1b65f681240e1f78bb48677d borrowed_captures
hash vh1:4a2d9407d59856490d94d4d0a0334f80bbb00f2721d74ce8efb8827cb2c9e4e9 mention_site
hash vh1:502872f6c1fa2f4245719c480cd88e146fded87694ae56ea978691aa2efab15d moving_closures
hash vh1:3b22ea7f2feb3a33a9f323e2374f062e3be87f8c98117089b657f8ead507806e binder_at
hash vh1:2e803af13f624841a4247f6fd548ff7735861abf874f666dc80dadd7d2cc66ff written_moves
