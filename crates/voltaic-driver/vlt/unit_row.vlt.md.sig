# voltaic interface 1.0 — generated, do not edit
edition 4.0
has_no_value : &str -> bool @ name shared
unit_rows : &Block -> Vec<Unresolved> ! mut at + diverge @ body shared
unit_name : &Expr -> Option<String> ! none + diverge @ e shared
unit_block : &Block -> bool ! diverge @ body shared
hash vh1:8dc80af74a735328a4fec81bb3427e001fcef00e2b740cb7dabe49f4a6de0425 has_no_value
hash vh1:40416b7848d6319109b08655347388553142e1a9b6a758ab47d7f9e92adf2df3 unit_rows
