# voltaic 2 signature sidecar — generated, do not edit
has_no_value : &str -> bool @ name shared
unit_rows : &Block -> Vec<Unresolved> ! mut at + diverge @ body shared
unit_name : &Expr -> Option<String> ! none + diverge @ e shared
unit_block : &Block -> bool ! diverge @ body shared
