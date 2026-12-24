# voltaic 2 signature sidecar — generated, do not edit
within : Scope -> Span -> Scope @ it shared, extent_local owned
bind : Scope -> &Ident -> Ty -> Site -> &mut Store -> () @ it unique, name shared, held owned, site shared, store shared
bind_pattern : &Pattern -> Ty -> &mut Store -> &mut Scope -> () ! diverge @ pattern shared, seen owned, store owned, env owned
is_rest : &Pattern -> bool @ __vlt_a0 shared
mention : &Expr -> &mut Store -> &Scope -> () ! diverge @ e shared, store shared, env shared
mention_all : &[Expr] -> &mut Store -> &Scope -> () ! diverge @ items shared, store shared, env shared
lookup : &str -> Span -> &mut Store -> &Scope -> Ty @ name shared, span shared, store shared, env shared
resolve : &str -> Span -> &mut Store -> &Scope -> Ty @ name shared, span shared, store shared, env shared
Scope.values field
Scope.schemes field
Scope.generic field
Scope.variants field
Scope.deep field
Scope.borrows field
Scope.extent field
Scope.schemed field
Scope.within method
Scope.bind method
