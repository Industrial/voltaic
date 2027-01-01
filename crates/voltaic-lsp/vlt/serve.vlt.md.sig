# voltaic interface 1.0 — generated, do not edit
edition 4.0
serve : &Connection -> Result<(), String> ! fail String + mut at + mut best + mut hi + mut index + mut last + mut lo + mut offset + mut units + mut within + diverge @ connection shared
serve_with : &Connection -> &serde_json::Value -> Result<(), String> ! fail String + mut at + mut best + mut hi + mut index + mut last + mut lo + mut offset + mut units + mut within + diverge @ connection shared, params shared
absorb : &Notification -> &mut Documents -> Option<Uri> ! none @ notification shared, documents unique
saved : &Notification -> &mut Documents -> &mut Evaluations -> () @ notification shared, documents unique, evaluations shared
commanded : &ExecuteCommandParams -> &Documents -> &Evaluations -> Option<serde_json::Value> ! none @ params shared, documents shared, evaluations shared
answer : &Request -> &Documents -> &Evaluations -> Response ! none + mut at + mut best + mut hi + mut index + mut last + mut lo + mut offset + mut units + mut within + diverge @ request shared, documents shared, evaluations shared
cast : &Request -> &str -> Result<P, ExtractError<Request>> ! fail ExtractError<Request> @ request shared, method shared
declared : &Item -> Option<(&'static str, String)> ! none @ item shared
definition : &str -> &Uri -> Position -> Option<GotoDefinitionResponse> ! none + mut hi + mut index + mut lo + mut offset + mut units + mut within + diverge @ source owned, uri shared, at shared
word_at : &str -> usize -> Option<String> ! none + mut hi + mut index + mut lo + diverge @ source shared, offset shared
diagnostics : &Uri -> &str -> Vec<Diagnostic> @ uri shared, source shared
labelled : &voltaic_diag::Diagnostic -> &str -> &str -> Diagnostic @ diagnostic shared, source owned, label shared
path_of : &Uri -> std::path::PathBuf @ uri shared
set : Documents -> Uri -> String -> () @ it unique, uri shared, text shared
close : Documents -> &Uri -> () @ it unique, uri shared
in_prose : Documents -> &Uri -> u32 -> bool @ it shared, uri shared, line shared
text : Documents -> &Uri -> Option<&str> ! none @ it shared, uri shared
new : Documents
folding : &str -> Vec<FoldingRange> ! mut last @ source shared
formatting : &str -> Option<Vec<TextEdit>> ! none @ source owned
hover : &str -> Position -> Option<Hover> ! none + mut at + mut best + mut hi + mut lo + mut offset + mut units + mut within + diverge @ source owned, at shared
innermost : &[Item] -> usize -> Option<(&'static str, String, (usize, usize))> ! none + mut best + diverge @ items shared, offset shared
offset_of : &str -> Position -> usize ! mut offset + mut units + mut within @ source shared, at shared
position_of : &str -> usize -> Position @ source shared, offset shared
range_of : &str -> (usize, usize) -> Range @ source owned, span shared
publish : &Connection -> &Uri -> &Documents -> Result<(), String> ! fail String @ connection shared, uri shared, documents shared
reply : RequestId -> Result<P, ExtractError<Request>> -> (P -> T ! e) -> Response ! e @ id owned, params shared, handle shared
semantic_tokens : &str -> SemanticTokensResult ! mut last_line + mut last_start @ source shared
field_spans : &str -> Vec<(usize, usize)> @ source shared
token_index : &TokenKind -> Option<u32> ! none @ __vlt_a0 shared
symbols : &str -> DocumentSymbolResponse @ source shared
symbol_of : &Item -> &str -> DocumentSymbol ! diverge @ item shared, source owned
formatting_of : &Documents -> &Uri -> Option<Vec<TextEdit>> ! none @ documents shared, uri shared
tokens_of : &Documents -> &Uri -> SemanticTokensResult ! mut last_line + mut last_start @ documents shared, uri shared
local_hover : &str -> usize -> Option<Hover> ! none + mut at + mut hi + mut lo + diverge @ source owned, offset shared
word_span : &str -> usize -> Option<(usize, usize)> ! none + mut at + mut hi + mut lo + diverge @ source shared, offset shared
is_ident_byte : u8 -> bool @ b shared
Documents.open field
Documents.raw field
Documents.set method
Documents.close method
Documents.in_prose method
Documents.text method
Documents.new method
hash vh1:b9fab012806aea13eba70a4ef3c95be9c2b5db46839e32c3175f3ceef0a0c411 serve
hash vh1:b6bca5710b19f4f5c19971d2ec49782b7496ca4eef14b251fda38a4873527aac serve_with
hash vh1:659c401123fc5d89f43e1403804a82c1d075a42f74cdbb1343f87065a26b9f11 absorb
hash vh1:91f48dfb0ee0bd5c9685e6919c51208a687cb3b8a1050e7fd3d21d07d4c8c8dc saved
hash vh1:9df778ecad65af305155f78669f134fb08c084ecfdfd42d20ad5d3a3a0c52db5 commanded
hash vh1:24fefefb6f2f97e10bf2e33699785c2276b1e5821747b48ecfccac8e78f6527d answer
hash vh1:daf23fcf02918b742a6cea163f129d11bfe3d7ecb499d811a8d29393a6dc4f03 cast
hash vh1:5e56cf63f7cd5e4abcd2e612c48eb5539635e118fc6901b6e1193dad72a6393d declared
hash vh1:8ea13e29acea8ee798838e6f7918e1cdc44a562829b463bf1e23a28c57893296 definition
hash vh1:3e122448cec767a61a456748bc5f5c0d48ab1d60d15b5fa4d3a02f78527306b3 word_at
hash vh1:42fb10892b6203305d97e230589bf31ac8c59aedae5b953cc81fe429205cc63e diagnostics
hash vh1:c0171ad170ecbf1b46658d9eeecf41499550edd401484ed0f5c3c64b8bfa34da labelled
hash vh1:65aaf17b6cefee3269ce8a8fab92d53a2ddf1215fa9b09b8a030e16017166120 path_of
hash vh1:08d2786eaae2db249aed73a961df8a3490bd841b06436931ab076be5cefcc2a7 Documents
hash vh1:6697b374408d69cb333f3b5bca902a58a3a9de7e190da09efc2d9c6736a1a6a8 Documents::set
hash vh1:32fa1b52be5ce86c28da9dfd53f41fe45ceed6e83fb00f5f3e945b4fcc6c0353 Documents::close
hash vh1:8007845692e6bf48d875bcce6995d3f5ed71fc61cfcfc1309ae48361e168a8f7 Documents::in_prose
hash vh1:cf0390e321f79eb9ddb3c9c685d3503d4cfad694e42ddb35771ae7f982d9a615 Documents::text
hash vh1:1599857746cd96fcac7ad1afce21b140e837ce2f0f5c992c09974ed6f07a468b Documents::new
hash vh1:70139b09e44fc7af1c8b41a8ed4457d371b983ee64bd34a76e46af2828472870 folding
hash vh1:701b3f7cd270a186e6c1e133e11bba1003428d6e369cda8bc56bcdc1d43ebd00 formatting
hash vh1:6f8f327c327331d14e5978c7742e27efdbf63425d4332a3fd63c2eb755809484 hover
hash vh1:427a049429e59aee802d9ff6abc194032ed4657638bec76062cc2da2c2759243 innermost
hash vh1:6368b2962d83bfef629ac931413b8aee8cf86b9444ae426b4aaf075da2ca6e77 offset_of
hash vh1:ca55e656faa5ce5fcbffde25a9b4419db95c11d84b8119b25f8e0d5b096ad1a7 position_of
hash vh1:0bdcd56fe7ded8ee0f7ccf80831e627663f58217ddd6541db8e92ebfdfde2d0f range_of
hash vh1:f6a82e02ab5efe7374f7c86871f3d5c23c798f76fec61caa99151679e44e9bfe publish
hash vh1:e05034fd3e88dea6f0327ec1af727c28be88e6e609a293d75cd398a574d1d053 reply
hash vh1:13020b62e0d6b30e81cd145145eae1a892a2ccd79918abed6845c98e495ec789 semantic_tokens
hash vh1:e2d95c014c8b7e00e24d0694435e23f853b5434758ba99f1213fb614e205f31c token_index
hash vh1:19072c4108f03378034a4a426ecd67333b10009138cc8ec7c8d4c180dae23369 symbols
hash vh1:0ce8b87631c329a35aca1f532041b0bc8a91d8346a8039de364788880db7d5d6 symbol_of
hash vh1:29c00e345dfedabb13785383cba61d4460116375a2228839179c116f69c6e4b8 formatting_of
hash vh1:92ef3e878c83cf14a4826f176bca21b1146ed0ea2b47a7e0744f183304f054ff tokens_of
