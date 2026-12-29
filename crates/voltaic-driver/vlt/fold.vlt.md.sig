# voltaic interface 1.0 — generated, do not edit
edition 4.0
gather : Arities -> &[Item] -> &mut Vec<String> -> () @ it unique, items shared, ambiguous shared
from_items : &[Item] -> &[(String, usize)] -> Arities @ items shared, imported shared
fold_dollars : &mut Program -> () @ program shared
fold_dollars_with : &mut Program -> &[(String, usize)] -> () @ program shared, imported shared
imported_arities : &Program -> &Path -> Vec<(String, usize)> ! io + mut arities + mut count + mut deps + mut depth + mut i + mut paths + mut rest + diverge @ program shared, from shared
crate_arities : &Path -> &str -> &str -> Vec<usize> ! io + mut count + mut depth + mut i + diverge @ from owned, unit shared, last owned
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
hash vh1:18a1d88690d9142bb49eafc9079e8ac07f0e524931a77db4f7fd90fc8e450e70 fold_dollars
hash vh1:e143760e5a007d37389278bc685f0632a84b6370c1bcfe7ce1c6a29dc1b60718 fold_dollars_with
hash vh1:6aa239078691f2f9d01b9719178a15350cbb465e24fe1de3d9fd2ca4e8bf92ee imported_arities
hash vh1:f666e7d41950b085f59ccb2b818262c7501564dba5976d003036312ece1de890 fold_site
hash vh1:836708dca78e191cba3190333af8e0775f126bc9e22cfb39eb7ea5075e40ed01 call_bare_nullaries
hash vh1:33c9920771cbcf3eb741bf7678c7643903349924b7fcc59111e7a7dd74989d40 nullary_site
