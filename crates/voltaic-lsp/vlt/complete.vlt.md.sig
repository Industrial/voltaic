# voltaic 2 signature sidecar — generated, do not edit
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
