# voltaic interface 1.0 — generated, do not edit
edition 4.0
completion : &str -> &Uri -> Position -> Option<CompletionResponse> ! none + mut start + diverge @ source shared, uri owned, at shared
analyse : &str -> usize -> usize -> &Uri -> Option<(Program, Query)> ! none @ source shared, cut shared, offset shared, uri shared
word_start : &str -> usize -> usize ! mut start + diverge @ source shared, offset shared
names : &Program -> &Query -> usize -> Vec<CompletionItem> @ program shared, query shared, offset shared
members : &Program -> Option<Ty> -> &Uri -> CompletionResponse ! diverge @ program shared, ty shared, uri shared
of_type : &Program -> &str -> &Path -> Vec<CompletionItem> @ program shared, owner shared, path shared
head_of : &Ty -> Option<String> ! none + diverge @ ty shared
item : &str -> CompletionItemKind -> String -> CompletionItem @ label shared, kind owned, detail owned
dedup : Vec<CompletionItem> -> Vec<CompletionItem> @ listed shared
STD_DETAIL : &str
hash vh1:d809b4887d8ffc18bee1bc1db85643534f09b89b103463bc593084b800c2ce15 STD_DETAIL
hash vh1:6f6756729341e65bf4c54233a4af92a8448c7ea32d35535d527b9af1c3fdafe4 completion
hash vh1:b8db54e593b813f0e4e885aabe76676200a99975bbb58a5bfbea86966b722318 analyse
hash vh1:85bb317626552d764cee629c22b3efe45289939cfc4b63803730c8edf2942616 word_start
hash vh1:b0c12e8c683887a6ec10b7afc7e65d2a7d4272aef5a8952cad139019000292c7 head_of
