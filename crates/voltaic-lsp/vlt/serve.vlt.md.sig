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
hash vh1:751fb067fd0141e6cf0623b71bff3e7c1343c2501eec4182974e8909823c5475 serve
hash vh1:ac70a4072ab5e8db2706b017a2aca9936b02573b7028098fa8958f07aa3fac95 serve_with
hash vh1:cc789e449dd6fd6c77aa799a607b20c48e15e594713704d0f4e2cecb92068d02 absorb
hash vh1:afa72df62ffe7507701c44a0db901bcef60f60f77e644353595145b0c4509930 saved
hash vh1:f1ac4789bdeb0904cdc9868b85c84a1d7b385d72133108e2b0d8b6b4f755ca18 commanded
hash vh1:ad29452d4b2bcf6bf996960f54a5472325d4683a713b452cac9f20d02f18a68c answer
hash vh1:daf23fcf02918b742a6cea163f129d11bfe3d7ecb499d811a8d29393a6dc4f03 cast
hash vh1:5e56cf63f7cd5e4abcd2e612c48eb5539635e118fc6901b6e1193dad72a6393d declared
hash vh1:7317b64682de694a418b26ec381ca94b84930c57c6fd0620bc2999eb391a8a03 definition
hash vh1:3e122448cec767a61a456748bc5f5c0d48ab1d60d15b5fa4d3a02f78527306b3 word_at
hash vh1:9ffc778283b97119b74f3ab45aab0930456e41c431980c94722ee2db02da7005 diagnostics
hash vh1:5598de8a89af891110f97d7366a05c9ac6c42508ae763902ace096b198b398e7 labelled
hash vh1:65aaf17b6cefee3269ce8a8fab92d53a2ddf1215fa9b09b8a030e16017166120 path_of
hash vh1:08d2786eaae2db249aed73a961df8a3490bd841b06436931ab076be5cefcc2a7 Documents
hash vh1:56c920bfe972ea619616778016b3ea5e7c732c334f7613dbdd8857e2867ace61 Documents::set
hash vh1:32fa1b52be5ce86c28da9dfd53f41fe45ceed6e83fb00f5f3e945b4fcc6c0353 Documents::close
hash vh1:6af035efbda5baa8f7ec7c540499f4f0bad5cb06deddf95d323d14c05ce89503 Documents::in_prose
hash vh1:cf0390e321f79eb9ddb3c9c685d3503d4cfad694e42ddb35771ae7f982d9a615 Documents::text
hash vh1:1599857746cd96fcac7ad1afce21b140e837ce2f0f5c992c09974ed6f07a468b Documents::new
hash vh1:c054dd08a50892a814197960ad08935e5d705042374fe9155161a2a8c02e5a69 folding
hash vh1:39e79082205c74418ed785e0dd97cf2f08820b06e0d2e68cdd3981320ca050c6 formatting
hash vh1:d9246759c8edc607b0322650508e2761cc3395587974076a6ca2095581eff33f hover
hash vh1:37caee4b37fdfe43dfb528cf6c126381770b96390fa51fe99d135ca4eb871fb0 innermost
hash vh1:6bb541b303ed917ec0e274224cf12ac23a50ee7c3c2bd5975482e7e9feb5e4a1 offset_of
hash vh1:ca55e656faa5ce5fcbffde25a9b4419db95c11d84b8119b25f8e0d5b096ad1a7 position_of
hash vh1:0d55349bfe2e072c219aec354f22c280bc0ace12ea2fbe23ee8a4536b04b9a9e range_of
hash vh1:560727600d0958ffd5e40d92e4184b7ef4e7d2f564a98232e257942b235344cf publish
hash vh1:bac57cd42ad00a7380be0ba681c8a24916108d5d999b76d6e13a05cf095fb16d reply
hash vh1:47141346d0d69ed2551456419cb80f43e9a7e81799b027c7073b36ed1ace43e1 semantic_tokens
hash vh1:e2d95c014c8b7e00e24d0694435e23f853b5434758ba99f1213fb614e205f31c token_index
hash vh1:5df70655faaf3f1c87f309cb3ec812e4b3ba5e7d05ca8f22bae46e783e0bd2e6 symbols
hash vh1:273328e191a31ee829f1e7bc432441bbf91f6cca36addc7cd4e076e2281a8514 symbol_of
hash vh1:d420e2a79859f48a3149cf66467531ae240d9e5133a366a71b0c270c5a3905b0 formatting_of
hash vh1:340cf4b5896728e710aab9d864b97ecf83041569d8afb7152a3052351e2f0e2f tokens_of
