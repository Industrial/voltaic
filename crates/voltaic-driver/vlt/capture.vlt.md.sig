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
hash vh1:82035dccfe6fcb200ad68303204e397fc3512a0129efceffc472524b073b0745 borrowed_in
hash vh1:042a2297684eb06ebf72c8aa0dac85eea177ff56be4a8ed2f7c2aa9fdd61866c borrowed_captures
hash vh1:4a2d9407d59856490d94d4d0a0334f80bbb00f2721d74ce8efb8827cb2c9e4e9 mention_site
hash vh1:e68c0e5d2e6491e09125b1fd1f635bc7dd35845b0f643e801752f385b4a4edaf moving_closures
hash vh1:df4ab8cf31d547fe9642fe241e0c8f9b8188fe9c1800095e1bf6494ac33eee7a binder_at
hash vh1:10161492eeb7199a61fd8205b905a4c2b0394253b0c807dd166fc96f958ab0f0 written_moves
