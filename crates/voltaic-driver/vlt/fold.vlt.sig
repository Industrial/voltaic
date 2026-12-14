# voltaic 2 signature sidecar — generated, do not edit
gather : Arities -> &[Item] -> &mut Vec<String> -> () @ it shared, items shared, ambiguous shared
from_items : &[Item] -> Arities @ items shared
fold_dollars : &mut Program -> () @ program shared
fold_site : &mut Expr -> &Arities -> () ! mut ? + diverge @ e shared, table shared
folded : &Expr -> &Arities -> Option<Expr> ! none + diverge @ e shared, table shared
bare : &Expr -> &Expr ! diverge @ e owned
Arities.known field
Arities.gather method
Arities.from_items method
