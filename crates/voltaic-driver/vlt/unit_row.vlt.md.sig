# voltaic 2 signature sidecar — generated, do not edit
unit_rows : &Block -> Vec<Unresolved> ! mut at + diverge @ body shared
unit_name : &Expr -> Option<String> ! none + diverge @ e shared
unit_block : &Block -> bool ! diverge @ body shared
UNIT_MACROS : &[&str]
