# voltaic interface 1.0 — generated, do not edit
edition 4.0
gather : Arities -> &[Item] -> &mut Vec<String> -> () @ it unique, items shared, ambiguous shared
from_items : &[Item] -> &[(String, usize)] -> Arities @ items shared, imported shared
fold_dollars : &mut Program -> () @ program shared
fold_dollars_with : &mut Program -> &[(String, usize)] -> () @ program shared, imported shared
imported_arities : &Program -> &Path -> Vec<(String, usize)> ! io + mut arities + mut count + mut deps + mut depth + mut i + mut paths + mut rest + diverge @ program shared, from shared
crate_arities : &Path -> &str -> &str -> Vec<usize> ! io + mut count + mut depth + mut i + diverge @ from shared, unit shared, last shared
arrows : &str -> usize ! mut count + mut depth + mut i + diverge @ text shared
parameters : &Ty -> usize ! mut count + mut rest + diverge @ ty shared
fold_site : &mut Expr -> &Arities -> () ! mut ? + diverge @ e shared, table shared
folded : &Expr -> &Arities -> Option<Expr> ! none + diverge @ e shared, table shared
bare : &Expr -> &Expr ! diverge @ e owned
call_bare_nullaries : &mut Program -> &[(String, usize)] -> () @ program shared, imported shared
shouting : &str -> bool @ name shared
nullary_site : &mut Expr -> &[String] -> () ! mut ? @ e shared, names shared
nullary_replacement : &Expr -> &[String] -> Option<Expr> ! none @ e shared, names shared
Arities.known field
Arities.gather method
Arities.from_items method
hash vh1:9671c38a9f3b7c9bee34cbd18c91796c6c4b25deac54b0e1b7cf2799376bf775 Arities
hash vh1:12d78ea2828d16d57acac98732ce7cca739e1320c41b2d01489f16d9e98db9a2 Arities::from_items
hash vh1:955e60d4e9789e8ceb964d9742ba9ea0598607425c14da3cd96b9501a88e1f32 fold_dollars
hash vh1:b7b2ee1551e041aa5ab162e08d30777780e85ef2bacf531b1483276f3889fb38 fold_dollars_with
hash vh1:cb4c5ac4d6cbbc1f85b75cf9e3ade90688fdfa538e919f427050fd19564fa429 imported_arities
hash vh1:dec5c853361b0abc3bbc4f5b4da0d7902b805034596a72eb92344fd441058946 fold_site
hash vh1:54e55c2ab3d7b088b35af73cab69786ab47d9a19512841945a3ccee86a544ed2 call_bare_nullaries
hash vh1:c6864b864415b472a13fedc5eacecf17d1d1966df41dd73ed1194d638f54d993 nullary_site
