# voltaic interface 1.0 — generated, do not edit
edition 4.0
has_no_value : &str -> bool @ name shared
unit_rows : &Block -> Vec<Unresolved> ! mut at + diverge @ body shared
unit_name : &Expr -> Option<String> ! none + diverge @ e shared
unit_block : &Block -> bool ! diverge @ body shared
hash vh1:8dc80af74a735328a4fec81bb3427e001fcef00e2b740cb7dabe49f4a6de0425 has_no_value
hash vh1:2c7bd6d9854358e4f608fc9242124da8896c07b1ca415f9b24f991fd5a36f5ea unit_rows
