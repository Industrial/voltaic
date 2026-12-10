# voltaic 2 signature sidecar — generated, do not edit
lex : &str -> Result<Vec<Token>, LexError> ! fail LexError + mut depth + mut last + mut next_indent + mut self + mut t + mut width + panic @ src shared
offset_by : usize -> LexError -> LexError ! mut self @ base shared, self owned
new : &str -> Lexer @ src owned
run : Lexer -> Result<Vec<Token>, LexError> ! fail LexError + mut depth + mut last + mut next_indent + mut self + mut t + mut width + panic @ self unique
step : Lexer -> Result<(), LexError> ! fail LexError + mut depth + mut last + mut next_indent + mut self + mut t + mut width + panic @ self unique
scan_macro_body : Lexer -> Result<(), LexError> ! fail LexError + mut self + panic @ self unique
scan_token : Lexer -> Result<TokenKind, LexError> ! fail LexError + panic @ self shared
scan_hash : Lexer -> Result<bool, LexError> ! fail LexError + mut depth + mut self @ self unique
in_braces : Lexer -> bool @ self shared
scan_at : Lexer -> bool ! mut next_indent + mut self @ self unique
scan_dashes : Lexer -> Result<bool, LexError> ! fail LexError + mut depth + mut self @ self unique
track_delims : &TokenKind -> usize -> Lexer -> () ! mut self @ kind shared, start owned, self unique
line_starts_with_with : Lexer -> bool @ self shared
next_line_continues : Lexer -> bool ! mut width + panic @ self shared
end_of_line : Lexer -> () ! mut last + mut self + panic @ self unique
start_of_line : Lexer -> Result<(), LexError> ! fail LexError + mut depth + mut next_indent + mut self + mut t + mut width + panic @ self unique
measure_indent : Lexer -> Result<usize, LexError> ! fail LexError + mut width @ self shared
sync_indent : usize -> usize -> Lexer -> Result<(), LexError> ! fail LexError + mut self + panic @ width shared, line_start shared, self unique
finish : Lexer -> Result<(), LexError> ! fail LexError + mut last + mut self + panic @ self unique
push : TokenKind -> Span -> bool -> Lexer -> () ! mut self @ kind owned, span owned, ws_before owned, self unique
push_blank : usize -> usize -> Lexer -> () ! mut self + mut t @ start owned, end owned, self unique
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
Lexer.new method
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
