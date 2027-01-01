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
hash vh1:0436b253a69006fceed79abeddce9959a544a215e54c1f3d9fc390498ebc6a5d serve
hash vh1:32e9a0a1f2ade6f75d1b565e5667bac7a2df0390633df691a92ea639c922d339 serve_with
hash vh1:cc789e449dd6fd6c77aa799a607b20c48e15e594713704d0f4e2cecb92068d02 absorb
hash vh1:442edcec8c473261573e96af3fb44d9528171465f0a79a8f60de8ce070bcea2a saved
hash vh1:5dff0ba8730a51d7cbd1a8bec899ff279c9f4bfbdd79833ae58cd9b16c28aad0 commanded
hash vh1:a60fa53a4432a02ca0e1aa6ec20d1df8e8ee759cc5b982d8c57336a0060c1a70 answer
hash vh1:daf23fcf02918b742a6cea163f129d11bfe3d7ecb499d811a8d29393a6dc4f03 cast
hash vh1:5e56cf63f7cd5e4abcd2e612c48eb5539635e118fc6901b6e1193dad72a6393d declared
hash vh1:d385f007938c92c838e40d9eba1cb7eafb920258e09eb2bb1b3116bc92018170 definition
hash vh1:3e122448cec767a61a456748bc5f5c0d48ab1d60d15b5fa4d3a02f78527306b3 word_at
hash vh1:72de2aa7a903a4fa729653bbd9c2b08fff8da5e7fe391e97bcad0c26eb503402 diagnostics
hash vh1:c0171ad170ecbf1b46658d9eeecf41499550edd401484ed0f5c3c64b8bfa34da labelled
hash vh1:65aaf17b6cefee3269ce8a8fab92d53a2ddf1215fa9b09b8a030e16017166120 path_of
hash vh1:08d2786eaae2db249aed73a961df8a3490bd841b06436931ab076be5cefcc2a7 Documents
hash vh1:56c920bfe972ea619616778016b3ea5e7c732c334f7613dbdd8857e2867ace61 Documents::set
hash vh1:32fa1b52be5ce86c28da9dfd53f41fe45ceed6e83fb00f5f3e945b4fcc6c0353 Documents::close
hash vh1:6af035efbda5baa8f7ec7c540499f4f0bad5cb06deddf95d323d14c05ce89503 Documents::in_prose
hash vh1:cf0390e321f79eb9ddb3c9c685d3503d4cfad694e42ddb35771ae7f982d9a615 Documents::text
hash vh1:1599857746cd96fcac7ad1afce21b140e837ce2f0f5c992c09974ed6f07a468b Documents::new
hash vh1:70139b09e44fc7af1c8b41a8ed4457d371b983ee64bd34a76e46af2828472870 folding
hash vh1:701b3f7cd270a186e6c1e133e11bba1003428d6e369cda8bc56bcdc1d43ebd00 formatting
hash vh1:2f661f8eb847338fe246c9b6f6f1edad1e398eb6fa65942b3742e21f8c2e5051 hover
hash vh1:37caee4b37fdfe43dfb528cf6c126381770b96390fa51fe99d135ca4eb871fb0 innermost
hash vh1:6bb541b303ed917ec0e274224cf12ac23a50ee7c3c2bd5975482e7e9feb5e4a1 offset_of
hash vh1:ca55e656faa5ce5fcbffde25a9b4419db95c11d84b8119b25f8e0d5b096ad1a7 position_of
hash vh1:0bdcd56fe7ded8ee0f7ccf80831e627663f58217ddd6541db8e92ebfdfde2d0f range_of
hash vh1:bb6390fd8fd1a50d5981fe94f3a4eda644dd832788f23b5feb97079f5da9b2a5 publish
hash vh1:e05034fd3e88dea6f0327ec1af727c28be88e6e609a293d75cd398a574d1d053 reply
hash vh1:2d3f3969d2e86bd54e7aee629b6d1e0f1d301e9c6c6bdf6d385f0ea67ddcb69b semantic_tokens
hash vh1:e2d95c014c8b7e00e24d0694435e23f853b5434758ba99f1213fb614e205f31c token_index
hash vh1:cd2796732e8bb8ff3e95a776bf1380d3694a655c2797fe32bd2f0e9621a01b97 symbols
hash vh1:0ce8b87631c329a35aca1f532041b0bc8a91d8346a8039de364788880db7d5d6 symbol_of
hash vh1:29c00e345dfedabb13785383cba61d4460116375a2228839179c116f69c6e4b8 formatting_of
hash vh1:2e0e0375615dc97946c0cd1a1672ba6d20b3cba36aa825d0efb34516955213ec tokens_of
