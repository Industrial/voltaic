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
hash vh1:52f5484a69a6bf2aadc4b4274596e59d56e71c86291c9ba2aa845ebeb6ac1283 unsigned
hash vh1:f6bf33cfa5a82e6f64899c369434aa6a7d26cb641e012be2f15c414ff6b3a16e analyse
hash vh1:aefd01214c8257fb426ab91eabe974f79c962e69a710ca304f34d545f328e762 declaration
hash vh1:c1c29709e0a48ef01f42299f06cc659c13f1381c8c8f4b1db2b3769e785bfa3d indentation
hash vh1:ba10e3d60afd961d89339b5b0d6855ebeeec02b4b3bd22b8e8b41c1232a82d3f hints
hash vh1:9f9e9440e39d40a2fb5614d95733bcf9b8b5b6cfc0a3a16c5c6d604c29fe381a actions
