# voltaic 2 signature sidecar — generated, do not edit
serve : &Connection -> Result<(), String> ! fail String + mut best + mut hi + mut index + mut last + mut last_line + mut last_start + mut lo + mut offset + mut units + mut within @ connection shared
absorb : &Notification -> &mut Documents -> Option<Uri> ! none @ notification shared, documents shared
answer : &Request -> &Documents -> Response ! none + mut best + mut hi + mut index + mut last + mut last_line + mut last_start + mut lo + mut offset + mut units + mut within @ request shared, documents shared
cast : &Request -> &str -> Result<P, ExtractError<Request>> ! fail ExtractError<Request> @ request shared, method shared
declared : &Item -> Option<(&'static str, String)> ! none @ item shared
definition : &str -> &Uri -> Position -> Option<GotoDefinitionResponse> ! none + mut hi + mut index + mut lo + mut offset + mut units + mut within @ source owned, uri shared, at shared
word_at : &str -> usize -> Option<String> ! none + mut hi + mut index + mut lo @ source shared, offset shared
diagnostics : &Uri -> &str -> Vec<Diagnostic> ! none @ uri shared, source shared
convert : &voltaic_diag::Diagnostic -> &str -> Diagnostic ! none @ diagnostic shared, source owned
path_of : &Uri -> std::path::PathBuf ! none @ uri shared
new : Documents
set : Uri -> String -> Documents -> () ! none @ uri shared, text shared, self shared
close : &Uri -> Documents -> () @ uri shared, self shared
text : &Uri -> Documents -> Option<&str> ! none @ uri shared, self shared
folding : &str -> Vec<FoldingRange> ! mut last @ source shared
formatting : &str -> Option<Vec<TextEdit>> ! none @ source owned
hover : &str -> Position -> Option<Hover> ! none + mut best + mut offset + mut units + mut within @ source owned, at shared
innermost : &[Item] -> usize -> Option<(&'static str, String, (usize, usize))> ! none + mut best @ items shared, offset shared
offset_of : &str -> Position -> usize ! none + mut offset + mut units + mut within @ source shared, at shared
position_of : &str -> usize -> Position @ source shared, offset shared
range_of : &str -> (usize, usize) -> Range @ source owned, span shared
publish : &Connection -> &Uri -> &Documents -> Result<(), String> ! fail String @ connection shared, uri owned, documents shared
reply : RequestId -> Result<P, ExtractError<Request>> -> (P -> T ! e) -> Response ! e @ id owned, params shared, handle shared
semantic_tokens : &str -> SemanticTokensResult ! mut last_line + mut last_start @ source shared
token_index : &TokenKind -> Option<u32> ! none @ __vlt_a0 shared
symbols : &str -> DocumentSymbolResponse @ source shared
symbol_of : &Item -> &str -> DocumentSymbol @ item shared, source owned
Documents.open field
Documents.new method
Documents.set method
Documents.close method
Documents.text method
