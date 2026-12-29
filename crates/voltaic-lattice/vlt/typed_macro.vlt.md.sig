# voltaic interface 1.0 — generated, do not edit
edition 4.0
is_text_macro : &str -> bool @ name shared
text_macro_type : &str -> Ty @ name shared
is_io_macro : &str -> bool @ name owned
is_print_call : &Expr -> &[Expr] -> bool @ callee shared, args shared
macro_type : &str -> &[Expr] -> &mut Store -> &Scope -> Ty @ name owned, args shared, store owned, env owned
hash vh1:ed200cbf63d135d80a9aa9b6979c8cdf5d2ae84a8e596682f8e4980a07edc9ab is_text_macro
hash vh1:bfade5b9be4552a7308e02572959302f4afa4ad44f7c8a4d2bcfb77ab6dfab95 text_macro_type
hash vh1:a9dd40daaf506687ba3921b9adcbd5d78e5fd912bac655f45fb7a63c074ab7d1 is_io_macro
hash vh1:b562cb7fae63924eeef28d9309ede680422bd888b3ee527955b5bb7aad833ba1 is_print_call
hash vh1:798bf6dd98785ec56a34257ccb36aeb1e951c9d439799abcf783f477905b86fd macro_type
