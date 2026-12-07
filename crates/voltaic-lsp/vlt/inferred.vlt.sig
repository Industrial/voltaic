# voltaic 2 signature sidecar — generated, do not edit
unsigned : &str -> Vec<Unsigned> @ source shared
declaration : &Program -> &str -> Option<(Span, Span)> ! none @ program shared, name shared
hints : &str -> Range -> Vec<InlayHint> @ source owned, within shared
actions : &str -> &Uri -> Range -> Vec<CodeActionOrCommand> @ source shared, uri shared, within shared
Unsigned.name field
Unsigned.judgement field
Unsigned.writable field
Unsigned.item field
Unsigned.named field
