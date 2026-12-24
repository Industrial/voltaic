# voltaic 2 signature sidecar — generated, do not edit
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
