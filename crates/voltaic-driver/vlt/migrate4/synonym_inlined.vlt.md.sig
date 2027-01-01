# voltaic interface 1.0 — generated, do not edit
edition 4.0
synonym_rewrite : &Path -> &str -> Result<Rewritten, Refusal> ! fail Refusal + mut at + mut depth + mut end + mut i + mut last + mut next + diverge @ _path shared, text shared
synonym_declared : &str -> &Item -> Option<Synonym> ! none @ text shared, item shared
synonym_use : &str -> &[Token] -> usize -> &[Synonym] -> Option<(usize, usize, String)> ! none + mut depth + mut end + mut i + mut last + mut next + diverge @ text shared, tokens shared, at shared, synonyms shared
synonym_argument : &[Token] -> usize -> Option<usize> ! none + mut depth + mut i + diverge @ tokens shared, at owned
synonym_substituted : &str -> &[String] -> &[String] -> String ! mut last @ body shared, params shared, arguments shared
synonym_grouped : &str -> bool ! mut depth @ pattern shared
synonym_binary : &str -> bool @ pattern shared
synonym_alone : &str -> usize -> bool @ text shared, at shared
synonym_line : &str -> Span -> (usize, usize, String) @ text shared, span shared
SYNONYM_INLINED : Rewrite
Synonym.name field
Synonym.params field
Synonym.body field
Synonym.span field
hash vh1:b0f1dba7ee70800111001528cb11804907648df9ecdb69925a61cdfe6f63d086 SYNONYM_INLINED
