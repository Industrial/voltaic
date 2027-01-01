# voltaic interface 1.0 — generated, do not edit
edition 4.0
is_text_macro : &str -> bool @ name shared
text_macro_type : &str -> Ty @ name shared
is_io_macro : &str -> bool @ name owned
is_print_call : &Expr -> &[Expr] -> bool @ callee shared, args shared
macro_type : &str -> &[Expr] -> &mut Store -> &Scope -> Ty @ name owned, args shared, store owned, env owned
hash vh1:ed200cbf63d135d80a9aa9b6979c8cdf5d2ae84a8e596682f8e4980a07edc9ab is_text_macro
hash vh1:06d53e9e95fc953d1100a9937311725a8e0ab1bff8295cbbf9cf91e2b1fe3a56 text_macro_type
hash vh1:a9dd40daaf506687ba3921b9adcbd5d78e5fd912bac655f45fb7a63c074ab7d1 is_io_macro
hash vh1:b562cb7fae63924eeef28d9309ede680422bd888b3ee527955b5bb7aad833ba1 is_print_call
hash vh1:8f764d24a3cefea01900d27578ef1e9bf819c1be8cbb5db3009573e5b3970b1a macro_type
