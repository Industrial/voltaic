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
hash vh1:8e9782e015fa3888a719624c2a42012735b0c12df97bff7d28967d8569f49e76 unsigned
hash vh1:80cf5bffb55c12ffe30264dd3b178487d6050c782443782cf80e458c2d72b17d analyse
hash vh1:aefd01214c8257fb426ab91eabe974f79c962e69a710ca304f34d545f328e762 declaration
hash vh1:c1c29709e0a48ef01f42299f06cc659c13f1381c8c8f4b1db2b3769e785bfa3d indentation
hash vh1:8e69b1abaebd4042f865a4666428a57afecaa931ded20ee637930e32d516cd3c hints
hash vh1:accb6e779ab4c7ad44d7aa2c0995b8b0fe0aff533b51d7df2920365a09325033 actions
