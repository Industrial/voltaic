# voltaic interface 1.0 — generated, do not edit
edition 4.0
holds : UnitHome -> &Dimension -> bool @ it shared, dimension shared
is_local : UnitHomes -> &Dimension -> bool @ it shared, dimension shared
encode : &Dimension -> usize -> String @ dimension shared, below shared
decode : &str -> usize -> Option<Dimension> ! none @ text shared, offset shared
unit_lines : &Program -> &std::path::Path -> String ! io + mut found + mut home @ program shared, from shared
own_lines : &Program -> &UnitHomes -> String @ program shared, homes shared
import_paths : &Program -> Vec<(String, Span)> @ program shared
import_lines : &str -> Vec<(String, Span)> @ text shared
listed : &str -> Vec<String> @ written shared
leaf : &str -> &str -> Option<String> ! none @ head shared, written shared
unit_homes : &std::path::Path -> &[(String, Span)] -> UnitHomes ! io + mut found + mut home @ from shared, paths shared
published_units : &std::path::PathBuf -> String ! io @ sidecar shared
read_home : &mut UnitHomes -> &str -> (String, Span) -> &[String] -> () ! mut found + mut home @ found unique, text shared, module_at shared, named shared
widen : &mut UnitHome -> &Dimension -> () ! mut home @ home unique, dimension shared
seeds_for : &std::path::Path -> &str -> Vec<(String, Dimension)> ! io + mut found + mut home @ from shared, text shared
settle_units : &mut Program -> &std::path::Path -> (UnitHomes, Vec<Unresolved>) ! io + mut decl + mut found + mut home @ program shared, from shared
strip_units : &mut Program -> &UnitHomes -> () @ program shared, homes shared
undeclared : &UnitHomes -> &Dimension -> Unresolved @ homes shared, dimension shared
retarget : &mut voltaic_ast::ImportDecl -> &UnitHomes -> &[Dimension] -> () ! mut decl @ decl unique, homes shared, used shared
UnitHome.origin field
UnitHome.span field
UnitHome.first field
UnitHome.next field
UnitHome.declared field
UnitHome.units field
UnitHome.holds method
UnitHomes.seeds field
UnitHomes.homes field
UnitHomes.local field
UnitHomes.is_local method
hash vh1:4034cdae8d1fd3479d87c35daa5913fe34d359b6b1df24754ae09e9d0a8c7114 UnitHome
hash vh1:2e88b20456c62d2425e211781baf7636b7a7ef1226af33f8ec0ab57784cbbd3b UnitHome::holds
hash vh1:acbbcf3f9366bccfaf303b21bd64b7058fe98bf7cbcdcaa74e6c206cb31bcf7d UnitHomes
hash vh1:a202af4d020cde525ef6f667d54f3d39d017d24a4e8b31e8141680b511356e53 UnitHomes::is_local
hash vh1:807e3ab3b7f4190b92a2c120b01db702e714e3d98804449e5f09b879050e219d encode
hash vh1:7ea212496145cb7b1bcd246c669bf96ed58b1ebc68cec6748d0e07bfd47aed04 unit_lines
hash vh1:641e5193ea8e7be7ae2338fab0c2c359cb75b46bb65d5c07ae375d7d3b62cb28 import_paths
hash vh1:f41cc93a3b9fde75863c1f58be67c0e8a14be305f77da2d604fe8e992aa6645e unit_homes
hash vh1:8ba46c8015ee8b555e8d7001bebce88288fbce59c8383b517be3e48108b528a0 seeds_for
hash vh1:8b6b8a90c7d1d12d9a5eb7f45ed0b4bdcd4d380a65248df31a6186fde26e87b7 settle_units
hash vh1:2d7226a7a5df1ac452c628667d12eea81a1f9077facde59cc8d7d4d1387d0834 strip_units
