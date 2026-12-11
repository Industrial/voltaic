# voltaic 2 signature sidecar — generated, do not edit
double_braces : &str -> String @ literal shared
format_template : &[StrInterpPart] -> usize -> (String, Vec<String>) ! none + mut pos + mut rest + mut seen + mut self @ parts shared, indent shared
inlinable : &str -> bool @ text shared
holes : &[Expr] -> Vec<usize> ! none + mut pos + mut rest + mut seen + mut self @ args shared
emit_inline_comment : &mut Sink<'_> -> Option<&Trivia> -> () ! none + mut pos + mut rest + mut seen + mut self @ out unique, trivia shared
nest : &[(&str, &Expr)] -> &[String] -> &str -> usize -> bool -> (String, Vec<String>) ! mut pos + mut rest + mut seen + mut self + panic @ draws shared, guards shared, item shared, base owned, nested shared
pad : &mut Sink<'_> -> usize -> () ! none + mut pos + mut rest + mut seen + mut self @ out unique, n shared
pad_to : &mut String -> usize -> () ! none + mut pos + mut rest + mut seen + mut self @ out unique, n shared
rust_escapes : &str -> String ! none + mut pos + mut rest + mut seen + mut self @ raw shared
rust_hatch_text : &str -> usize -> String ! none + mut pos + mut rest + mut seen + mut self @ code shared, indent shared
macro_verbatim : &str -> char -> &str -> bool -> usize -> usize -> String ! none + mut common + mut pos + mut rest + mut seen + mut self @ name shared, open shared, body shared, indented shared, at shared, indent shared
line_origin : usize -> usize -> String @ at shared, breaks shared
resolve_origin : &str -> &str -> Option<usize> ! none + mut pos + mut seen @ source shared, marker shared
mark : Span -> Sink -> () ! mut self @ span shared, self unique
unmark : Sink -> () ! mut self @ self unique
push : char -> Sink -> () ! none + mut pos + mut rest + mut seen + mut self @ ch shared, self unique
push_str : &str -> Sink -> () ! none + mut pos + mut rest + mut seen + mut self @ s shared, self unique
pop : Sink -> Option<char> ! none @ self shared
ends_with : &str -> Sink -> bool @ s owned, self shared
is_empty : Sink -> bool @ self shared
finish : &str -> Sink -> (String, SourceMap) ! none + mut pos + mut rest + mut seen + mut self @ source_path owned, self unique
close_line : Sink -> () ! none + mut pos + mut rest + mut seen + mut self @ self unique
origin_of : Span -> Sink -> Option<Origin> ! none @ span owned, self shared
gen_col_of_current_line : Sink -> usize @ self shared
take_origin : &str -> Sink -> () ! none + mut pos + mut rest + mut seen + mut self @ part shared, self unique
write_text : &str -> Sink -> () ! none + mut pos + mut rest + mut seen + mut self @ s shared, self unique
new : &str -> Sink @ source owned
nested : &str -> Sink @ source owned
write_str : &str -> Sink -> std::fmt::Result ! none + mut pos + mut rest + mut seen + mut self @ s shared, self unique
emit_trivia : &mut Sink<'_> -> &[Trivia] -> usize -> () ! none + mut pos + mut rest + mut seen + mut self @ out unique, trivia shared, indent shared
emit_trailing_trivia : &mut Sink<'_> -> &[Trivia] -> () ! none + mut pos + mut rest + mut seen + mut self @ out shared, trivia shared
line : &mut Sink<'_> -> usize -> &str -> &str -> () ! none + mut pos + mut rest + mut seen + mut self @ out unique, indent shared, marker shared, text shared
LINE_ORIGIN : char
LINE_ORIGIN_END : char
RUST_INDENT : usize
Sink.out field
Sink.source field
Sink.current field
Sink.origins field
Sink.nested field
Sink.pinned field
Sink.mark method
Sink.unmark method
Sink.push method
Sink.push_str method
Sink.pop method
Sink.ends_with method
Sink.is_empty method
Sink.finish method
Sink.origin_of method
Sink.gen_col_of_current_line method
Sink.take_origin method
Sink.write_text method
Sink.new method
Sink.nested method
Sink.write_str method
