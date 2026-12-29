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
hash vh1:eecafce36740f4674cdd994644f6bdb38141cb7e9eb7dccf092c2b77dd92622c completion
hash vh1:4cc04d68f9d68ce65b19d33311040a2c5bc144a6373c633151722ac0ba80d1fb analyse
hash vh1:85bb317626552d764cee629c22b3efe45289939cfc4b63803730c8edf2942616 word_start
hash vh1:5a4cda82582b68fcc07950d889376672ee11d8d8120c0bd49beb42fc8250fb46 head_of
