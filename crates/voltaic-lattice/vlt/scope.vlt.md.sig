# voltaic interface 1.0 — generated, do not edit
edition 4.0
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
hash vh1:0f50e465e010cd0e2fe6dc0632253d4fa762c33e0a994283ab8f6b6da106af32 Scope
hash vh1:8f53c509b84d7329ef7ccdaf2fa948ab9413b139b1bda9077638d472dbd667f6 Scope::within
hash vh1:d849664f272e107ce0b30aab5f6cddba85b35908e708504eb9e87c4eb704f949 Scope::bind
hash vh1:392fa7f90b4f4d6fb291e7831f14f340c3af305b09522b0304984772630c7b5b bind_pattern
hash vh1:ee076c7c22d1604e4d60405327284296cbd0ba66922f6dcda0abd0edc16a0bd4 is_rest
hash vh1:d3281d3c31771d7b63dd624d40d644a832217160e717807560522485fc44d2b2 mention
hash vh1:d19490eded9c886ef0f306244ce4ee78c18a6e14ac3ed483b2496654f84e38e3 lookup
