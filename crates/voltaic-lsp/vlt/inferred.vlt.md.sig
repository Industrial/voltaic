# voltaic interface 1.0 — generated, do not edit
edition 4.0
unsigned : &str -> Vec<Unsigned> @ source shared
analyse : &str -> (Vec<Unsigned>, Vec<(Span, String)>) @ source shared
declaration : &Program -> Span -> Option<Span> ! none @ program shared, at shared
declared_at : &Item -> Span -> Option<Span> ! none @ item shared, at shared
method_at : &ClassMember -> Span -> Option<Span> ! none @ member shared, at shared
indentation : &str -> usize -> String @ source shared, at shared
hints : &str -> Range -> Vec<InlayHint> @ source owned, within shared
actions : &str -> &Uri -> Range -> Vec<CodeActionOrCommand> @ source shared, uri shared, within shared
Unsigned.name field
Unsigned.judgement field
Unsigned.signature field
Unsigned.item field
Unsigned.named field
hash vh1:0f1cd2e905a7545ddd1623e67840e87e6796dfad9a870dd096c31a84209d586e Unsigned
hash vh1:ac142701af52b041d9994916cfc11b92a625aa9e928a8b5ca3ec66a6a5c3b040 unsigned
hash vh1:6e59794cb0d6eb556605131788bb55e8f02fd27a176bdbec06c07528efe1c166 analyse
hash vh1:179f5dd3a4703440d13709f48aff91d82b72492a3e46d9cd1be0cca036fa5056 declaration
hash vh1:c1c29709e0a48ef01f42299f06cc659c13f1381c8c8f4b1db2b3769e785bfa3d indentation
hash vh1:046a0a871fd017d70368593427314454ddaed416adb2441df0a6994f73d9016a hints
hash vh1:f4c711c57880a392a8c474455667e94e97b05c20a0831932c0bc570572667bf1 actions
