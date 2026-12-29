# voltaic interface 1.0 — generated, do not edit
edition 4.0
unsigned : &str -> Vec<Unsigned> @ source shared
analyse : &str -> (Vec<Unsigned>, Vec<(Span, String)>) @ source shared
declaration : &Program -> Span -> Option<Span> ! none @ program shared, at shared
indentation : &str -> usize -> String @ source shared, at shared
hints : &str -> Range -> Vec<InlayHint> @ source owned, within shared
actions : &str -> &Uri -> Range -> Vec<CodeActionOrCommand> @ source shared, uri shared, within shared
Unsigned.name field
Unsigned.judgement field
Unsigned.signature field
Unsigned.item field
Unsigned.named field
hash vh1:0f1cd2e905a7545ddd1623e67840e87e6796dfad9a870dd096c31a84209d586e Unsigned
hash vh1:f7a4cf62e7f3fe85a2282c7a8b6cdb74321f5e8514fb8cf84652147703a4715c unsigned
hash vh1:4b3f4fe7096e43b86056de74cb1c96dbad033b67060eab8d26e9fef2cc7f8430 analyse
hash vh1:aefd01214c8257fb426ab91eabe974f79c962e69a710ca304f34d545f328e762 declaration
hash vh1:c1c29709e0a48ef01f42299f06cc659c13f1381c8c8f4b1db2b3769e785bfa3d indentation
hash vh1:875963441254558ed13722c45d1e4aec72c0f7dfc00a38a53275ea1a5f5dcc23 hints
hash vh1:6ea0df0dc5e2321e5165f37e1eae34b42307dd6dd8da4b1d6a51c7156fe8735d actions
