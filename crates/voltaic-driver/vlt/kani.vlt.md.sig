# voltaic interface 1.0 — generated, do not edit
edition 4.0
kani : &mut Program -> usize -> Vec<Unresolved> ! mut first + diverge @ program shared, bound shared
exported : &FnDecl -> bool @ f shared
refusal : &FnDecl -> &[String] -> Option<Unresolved> ! none @ f owned, datas shared
bound_name : &Pattern -> bool @ __vlt_a0 shared
arbitrary : &voltaic_ast::Param -> &[String] -> bool @ p shared, datas shared
arbitrary_data : &Program -> Vec<(String, Vec<String>)> ! diverge @ program shared
plain : &DataDecl -> bool @ d shared
field_types : &DataDecl -> Vec<String> @ d shared
named : &str -> &[String] -> Vec<String> @ written shared, datas shared
derive : &mut Program -> &[(String, Vec<String>)] -> Vec<String> -> () ! diverge @ program shared, datas shared, used shared
grouped : &str -> char -> char -> Option<&str> ! none + mut depth @ t shared, open shared, close shared
parts_of : &str -> Vec<String> ! mut depth @ text shared
admissible : &str -> &[String] -> bool ! mut depth + diverge @ written shared, datas owned
harness_value : &str -> &[String] -> usize -> Option<(String, bool)> ! none + mut depth + diverge @ written shared, datas owned, bound owned
owned : &str -> &[String] -> usize -> Option<(String, bool)> ! none + mut depth + diverge @ t shared, datas shared, bound shared
borrowed : &str -> &[String] -> usize -> bool -> Option<(String, bool)> ! none + mut depth + diverge @ rest shared, datas shared, bound shared, unique shared
refused : &FnDecl -> String -> Code -> Unresolved @ f shared, shown owned, code owned
contract : &mut FnDecl -> () @ f shared
dereferenced : Span -> Expr @ span owned
harness : &FnDecl -> &[String] -> usize -> String @ f shared, datas shared, bound shared
module_of : &[String] -> String @ harnesses shared
attribute : String -> Span -> Trivia @ text owned, span owned
spacer : Span -> Trivia @ span owned
KANI_BOUND : usize
hash vh1:1850c8bc14edfc7bd4bfcdcce8030e54fc6664cde5ce3d69e943b6ecc6499ea0 KANI_BOUND
hash vh1:ca1a4cd0494a9c97e568a9eff23a59495bcf0b9bde4fdc00058050b61e7a29dc kani
