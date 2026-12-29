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
hash vh1:802b2b611dfef5202ffcf1bfd294b659c394e2779b5b1e21786e64700b34acaa serve
hash vh1:3a88fa05429853fb4ea18ae5371ab6c9e4a2adccb10db65f11fc554adef000a0 serve_with
hash vh1:ba7de739406ed670982de6781e5df3875f1d3ad42504b6aefc8dec97ea273ca7 absorb
hash vh1:8b014ee6104477dc0a9d45f2f1fc8671b12a60452fa41ead09b359621c3820a0 saved
hash vh1:aad5a25ca740690b38104a091f04e1b294631442a978d21f48dcd9c6009d3a04 commanded
hash vh1:78edb69b093cb78cc88e3bf919f434285b1d593b63aa152250fbd931d2588c89 answer
hash vh1:daf23fcf02918b742a6cea163f129d11bfe3d7ecb499d811a8d29393a6dc4f03 cast
hash vh1:5e56cf63f7cd5e4abcd2e612c48eb5539635e118fc6901b6e1193dad72a6393d declared
hash vh1:927aa20d2d8ba927414e95c0c27a7d462df7d2026448b3b30ed168e409e06e41 definition
hash vh1:2c452723094b431c1867a525c50604a3e587d92d480739507e745757e08a094e word_at
hash vh1:6789a345b7c8eb4ab5de0a8d1adcda2053b90f8f13cc57bf96cfc39bcaefcd2b diagnostics
hash vh1:5598de8a89af891110f97d7366a05c9ac6c42508ae763902ace096b198b398e7 labelled
hash vh1:65aaf17b6cefee3269ce8a8fab92d53a2ddf1215fa9b09b8a030e16017166120 path_of
hash vh1:08d2786eaae2db249aed73a961df8a3490bd841b06436931ab076be5cefcc2a7 Documents
hash vh1:56c920bfe972ea619616778016b3ea5e7c732c334f7613dbdd8857e2867ace61 Documents::set
hash vh1:32fa1b52be5ce86c28da9dfd53f41fe45ceed6e83fb00f5f3e945b4fcc6c0353 Documents::close
hash vh1:6af035efbda5baa8f7ec7c540499f4f0bad5cb06deddf95d323d14c05ce89503 Documents::in_prose
hash vh1:cf0390e321f79eb9ddb3c9c685d3503d4cfad694e42ddb35771ae7f982d9a615 Documents::text
hash vh1:1599857746cd96fcac7ad1afce21b140e837ce2f0f5c992c09974ed6f07a468b Documents::new
hash vh1:cdbada5a1c29f20a089de145b6d057366857100be2287c92f1a989998b78af50 folding
hash vh1:19687e0cab10caaaff7aa2a807fc32b18de5573cec1d08127ab501cb44791518 formatting
hash vh1:7eec3e1b2be20965f1643e0149545fa25966e3fc1acc9343c4092a0ae2efcc76 hover
hash vh1:39be5453381a8779f507f153c17cde5437726d40593b457bc6bc999683685a7e innermost
hash vh1:7334b8bb6533ae086664cc6540dad810118938986ad5c1295f2379636f065d31 offset_of
hash vh1:ca55e656faa5ce5fcbffde25a9b4419db95c11d84b8119b25f8e0d5b096ad1a7 position_of
hash vh1:0d55349bfe2e072c219aec354f22c280bc0ace12ea2fbe23ee8a4536b04b9a9e range_of
hash vh1:4860173f70ddd7648da5c806415eb548680047ba276f32709639883032b69520 publish
hash vh1:bac57cd42ad00a7380be0ba681c8a24916108d5d999b76d6e13a05cf095fb16d reply
hash vh1:29b87af2d9dc7de84cc88729d1a355a0b77715f65de05b3e05b1198ffea673cc semantic_tokens
hash vh1:e2d95c014c8b7e00e24d0694435e23f853b5434758ba99f1213fb614e205f31c token_index
hash vh1:5df70655faaf3f1c87f309cb3ec812e4b3ba5e7d05ca8f22bae46e783e0bd2e6 symbols
hash vh1:273328e191a31ee829f1e7bc432441bbf91f6cca36addc7cd4e076e2281a8514 symbol_of
hash vh1:360c7b8c4b1890adaa8d12e0ca63d1bd3d9993a54c89ee8ee175dca07646693e formatting_of
hash vh1:e4c2559ec82b6f83c8c668a5fb37ddb6ebffb78b5b2709043febdf142da36667 tokens_of
