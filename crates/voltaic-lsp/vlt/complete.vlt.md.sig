# voltaic interface 1.0 — generated, do not edit
edition 4.0
completion : &str -> &Uri -> Position -> Option<CompletionResponse> ! none + mut start + diverge @ source shared, uri owned, at shared
analyse : &str -> usize -> usize -> &Uri -> Option<(Program, Query)> ! none @ source shared, cut shared, offset shared, uri shared
settled : &str -> &std::path::Path -> Option<(Program, Query)> ! none @ text shared, path shared
word_start : &str -> usize -> usize ! mut start + diverge @ source shared, offset shared
names : &Program -> &Query -> usize -> Vec<CompletionItem> @ program shared, query shared, offset shared
members : &Program -> Option<Ty> -> &Uri -> CompletionResponse ! diverge @ program shared, ty shared, uri shared
of_type : &Program -> &str -> &Path -> Vec<CompletionItem> @ program shared, owner shared, path shared
head_of : &Ty -> Option<String> ! none + diverge @ ty shared
item : &str -> CompletionItemKind -> String -> CompletionItem @ label shared, kind owned, detail owned
dedup : Vec<CompletionItem> -> Vec<CompletionItem> @ listed shared
STD_DETAIL : &str
hash vh1:f09620f1ddabbe1b68f4b301d912e11afedca1b8ad89556ba15968710dcd98bd STD_DETAIL
hash vh1:72f605a0c5f008de229c39c490b983955017e6bc1e88bc1801a9e0de62268a01 completion
hash vh1:16d63f56604e0a76608d50b5a6a199a7e182e5287b469a5bc8dcf647df39d5f1 analyse
hash vh1:e9a5561dbca3d4910b8d0f63dd3adc8f69a75c0c692094ebb6d985ac59156a2f word_start
hash vh1:5a4cda82582b68fcc07950d889376672ee11d8d8120c0bd49beb42fc8250fb46 head_of
