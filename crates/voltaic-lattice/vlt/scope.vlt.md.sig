# voltaic interface 1.0 — generated, do not edit
edition 4.0
within : Scope -> Span -> Scope @ it shared, extent_local owned
bind : Scope -> &Ident -> Ty -> Site -> &mut Store -> () @ it unique, name shared, held owned, site shared, store shared
bind_pattern : &Pattern -> Ty -> &mut Store -> &mut Scope -> () ! diverge @ pattern shared, seen shared, store shared, env unique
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
hash vh1:a614980c26aec5c57452914676fac01f9b8abeff5f82b97cb0bcc98ae97ad7b4 bind_pattern
hash vh1:ee076c7c22d1604e4d60405327284296cbd0ba66922f6dcda0abd0edc16a0bd4 is_rest
hash vh1:5137b26988f2b429556fe784ca243702dc730122a9b803fb6c6387e349aee079 mention
hash vh1:b70a20f4df16a129d0ab690ab34e30e7e804cda04c711bc81eb85183c3c7e83d lookup
