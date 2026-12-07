# voltaic 2 signature sidecar — generated, do not edit
captured_sources : &Block -> Vec<(String, Span)> ! mut at + mut previous @ body shared
bare : &Expr -> &Expr @ e owned
borrowed_in : &Item -> Vec<(String, String)> @ item shared
is_short_borrow : &str -> bool @ text shared
borrowed_captures : &Block -> &[(String, String)] -> Vec<(String, Span, String)> ! mut at @ body shared, borrowed shared
mention_site : &mut Expr -> &RefCell<Vec<(String, Span)>> -> () @ e shared, names shared
