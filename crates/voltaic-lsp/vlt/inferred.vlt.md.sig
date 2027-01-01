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
hash vh1:96d56d6bd288a14c708bd373f5d03b2ec2479b4b345cef83c92a43f8ab21d588 unsigned
hash vh1:e9356d980ac235d5c0d97431060268e428f300ea55c2c6b6ddd7c435008c0fd4 analyse
hash vh1:73184c51b585d91df12a209244985d4f3a044d6c1f94ee780d882cc801380e6b declaration
hash vh1:c1c29709e0a48ef01f42299f06cc659c13f1381c8c8f4b1db2b3769e785bfa3d indentation
hash vh1:a4bac8fc4535b64ea7eaa18a2b348df0c501639b70228595f651bc6bc678a1a4 hints
hash vh1:0e5863633ce57625e8ca81a40cac93bb2579dc0445d961e1cdd5f728148c887e actions
