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
hash vh1:8736f7f80fa091bc8f812eacde4eb82ead2fac3f6725249d6a5f5fa9d1942789 serve
hash vh1:3f3d9c3ed38c4e868cfedc41c76bd9e617a08f00ad50cdfcd5cbfd13dcf84705 serve_with
hash vh1:741d1fbb5b65a8987a9430e643d86c862ec147c8b20835736fcc00b2a85c7af6 absorb
hash vh1:6b81b9567ac6f897921faae90aa00c6e32224939203332bfb7547430f5199e1f saved
hash vh1:fcdac46964de6c4c8b09dbacdf1949a51d17e29f1acd8cb61f40f2837152319e commanded
hash vh1:5cd1bb71d47114be0824ada65c67bd938e7663b6f3da510ab11c506756e508df answer
hash vh1:daf23fcf02918b742a6cea163f129d11bfe3d7ecb499d811a8d29393a6dc4f03 cast
hash vh1:5e56cf63f7cd5e4abcd2e612c48eb5539635e118fc6901b6e1193dad72a6393d declared
hash vh1:da8fee7b5dd83d341d33806de97b1b27449bcca5039ec2fb5f271e228b941313 definition
hash vh1:78698fe761b59e5efdbcda52c2bfda825925f94c7f2a31a3d3b50f9ac8a3a455 word_at
hash vh1:cde21916b8f3184dc9a260997947dc4e80254d33ce11d1edf1acf8fffc47ac50 diagnostics
hash vh1:b1d59abf5b7b1a27b753e8bbfd8c7e4f5f68ecba9f7042adc19e90fcdd3f2389 labelled
hash vh1:8a0e3c0c822f69d31859ca07715f888889cbf19c271420b1692bd7a62a2b455f path_of
hash vh1:08d2786eaae2db249aed73a961df8a3490bd841b06436931ab076be5cefcc2a7 Documents
hash vh1:875d4503cfcc6ba777be367f35a086e6a17dec6239fdd3dafb0b741a5b540ae4 Documents::set
hash vh1:332ce27c17b20fdca33c14b663e449c6e1070eb3b17851fc0acf6eb8892d279f Documents::close
hash vh1:cb59663d8f56b808e07e675591ebc6bac123e2c64c8ca951143f7b51592c82cd Documents::in_prose
hash vh1:0009044dce7c87368fa79360fccac9401cbb492d799a58161df218d74e83ef0b Documents::text
hash vh1:6a84cfc8c850daaf0d99cd89e9bd21c5255d256835a03fe6ecfde63dae307ae8 Documents::new
hash vh1:05f3b2a9369d0830c1e09590cc463dc862ba20be3b0d7342a9577ccad495a929 folding
hash vh1:eb8cb51c749fac67ce524f4dccddad899e9061fd1acdca45cc24694326e8eabc formatting
hash vh1:7961425b60c526266ac96abdd6f6c068a2c456339b8e708462fa06863ab129a4 hover
hash vh1:a688d0c0b98aa06b8adadd43561900993988131fc3decc1ed0e48f80da025f43 innermost
hash vh1:63fd2a27c7ab3340cdd839ad36af012a90a16056f501f38604bf7b828bb52295 offset_of
hash vh1:a5f066d16185967a250dd97a59bfd2bd45a723326fe56f215d5beac37afe65d0 position_of
hash vh1:b12ea156682a9eca1b1a04252cfcde6396fba21766310d79d588c51b8b210902 range_of
hash vh1:cae212eb814d96ca2eee8f76837b5fc69ace119e83f86279fdb89c43cf54e44c publish
hash vh1:c63bf971457179eaab64f4aa1822cf899e312e3f160c95f79c2206598c411df5 reply
hash vh1:d12c8c38a1f81de006478934ccad9c9afdc35f8095e8744e18ac677e867e090e semantic_tokens
hash vh1:e2d95c014c8b7e00e24d0694435e23f853b5434758ba99f1213fb614e205f31c token_index
hash vh1:b2c3993ad3f88c66010939e35c945948e780e2d0fdb10e760a8646fc8b24bcfb symbols
hash vh1:843eaa955eb2372cc76b75c2e91dffa523ea6c9e103e10741a05aee080c1d25a symbol_of
hash vh1:50d83efd548c9f36573ee41d3abcb750b7b5ab17870b84a4357684d361b94d2c formatting_of
hash vh1:d43ce916f87d185f86d6ffe272fac773a4a8b1ffa8d1272dbcb677ef2c08ff9b tokens_of
