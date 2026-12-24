# voltaic 2 signature sidecar — generated, do not edit
lex : &str -> Result<Vec<Token>, LexError> ! fail LexError + mut depth + mut last + mut it + mut t + mut width + panic + diverge @ src shared
offset_by : LexError -> usize -> LexError ! mut it @ it owned, base shared
run : Lexer -> Result<Vec<Token>, LexError> ! fail LexError + mut depth + mut last + mut it + mut t + mut width + panic + diverge @ it unique
step : Lexer -> Result<(), LexError> ! fail LexError + mut depth + mut last + mut it + mut t + mut width + panic + diverge @ it unique
scan_macro_body : Lexer -> Result<(), LexError> ! fail LexError + mut it + panic @ it unique
scan_token : Lexer -> Result<TokenKind, LexError> ! fail LexError + panic @ it unique
scan_hash : Lexer -> Result<bool, LexError> ! fail LexError + mut depth + diverge @ it unique
in_braces : Lexer -> bool @ it shared
scan_at : Lexer -> bool ! mut it @ it unique
scan_dashes : Lexer -> Result<bool, LexError> ! fail LexError + mut depth + mut it + diverge @ it unique
track_delims : Lexer -> &TokenKind -> usize -> () ! mut it + diverge @ it unique, kind shared, start owned
line_starts_with_with : Lexer -> bool @ it shared
next_line_continues : Lexer -> bool ! mut width + panic + diverge @ it unique
end_of_line : Lexer -> () ! mut last + mut it + panic @ it unique
start_of_line : Lexer -> Result<(), LexError> ! fail LexError + mut depth + mut it + mut t + mut width + panic + diverge @ it unique
measure_indent : Lexer -> Result<usize, LexError> ! fail LexError + mut width + diverge @ it unique
sync_indent : Lexer -> usize -> usize -> Result<(), LexError> ! fail LexError + mut it + panic + diverge @ it unique, width shared, line_start shared
finish : Lexer -> Result<(), LexError> ! fail LexError + mut last + mut it + panic + diverge @ it unique
push : Lexer -> TokenKind -> Span -> bool -> () ! mut it @ it unique, kind owned, span owned, ws_before owned
push_blank : Lexer -> usize -> usize -> () ! mut it + mut t @ it unique, start owned, end owned
new : &str -> Lexer @ src owned
after_a_member : &[Token] -> bool @ toks shared
LexError.code field
LexError.message field
LexError.span field
LexError.help field
LexError.offset_by method
Lexer.cur field
Lexer.toks field
Lexer.indents field
Lexer.pending field
Lexer.open_delims field
Lexer.trailing field
Lexer.at_line_start field
Lexer.continued field
Lexer.run method
Lexer.step method
Lexer.scan_macro_body method
Lexer.scan_token method
Lexer.scan_hash method
Lexer.in_braces method
Lexer.scan_at method
Lexer.scan_dashes method
Lexer.track_delims method
Lexer.line_starts_with_with method
Lexer.next_line_continues method
Lexer.start_of_line method
Lexer.measure_indent method
Lexer.sync_indent method
Lexer.finish method
Lexer.push method
Lexer.push_blank method
Lexer.new method
