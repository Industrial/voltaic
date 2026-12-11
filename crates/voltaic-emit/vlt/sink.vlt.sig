# voltaic 2 signature sidecar — generated, do not edit
double_braces : &str -> String @ literal shared
format_template : &[StrInterpPart] -> usize -> (String, Vec<String>) ! none + mut pos + mut rest + mut seen + mut it @ parts shared, indent shared
inlinable : &str -> bool @ text shared
holes : &[Expr] -> Vec<usize> ! none + mut pos + mut rest + mut seen + mut it @ args shared
emit_inline_comment : &mut Sink<'_> -> Option<&Trivia> -> () ! none + mut pos + mut rest + mut seen + mut it @ out unique, trivia shared
nest : &[(&str, &Expr)] -> &[String] -> &str -> usize -> bool -> (String, Vec<String>) ! mut pos + mut rest + mut seen + mut it + panic @ draws shared, guards shared, item shared, base owned, nested shared
pad : &mut Sink<'_> -> usize -> () ! none + mut pos + mut rest + mut seen + mut it @ out unique, n shared
pad_to : &mut String -> usize -> () ! none + mut pos + mut rest + mut seen + mut it @ out unique, n shared
rust_escapes : &str -> String ! none + mut pos + mut rest + mut seen + mut it @ raw shared
rust_hatch_text : &str -> usize -> String ! none + mut pos + mut rest + mut seen + mut it @ code shared, indent shared
macro_verbatim : &str -> char -> &str -> bool -> usize -> usize -> String ! none + mut common + mut pos + mut rest + mut seen + mut it @ name shared, open shared, body shared, indented shared, at shared, indent shared
line_origin : usize -> usize -> String @ at shared, breaks shared
resolve_origin : &str -> &str -> Option<usize> ! none + mut pos + mut seen @ source shared, marker shared
mark : Sink -> Span -> () ! mut it @ it unique, span shared
unmark : Sink -> () ! mut it @ it unique
push : Sink -> char -> () ! none + mut pos + mut rest + mut seen + mut it @ it unique, ch shared
push_str : Sink -> &str -> () ! none + mut pos + mut rest + mut seen + mut it @ it unique, s shared
pop : Sink -> Option<char> ! none @ it shared
ends_with : Sink -> &str -> bool @ it shared, s owned
is_empty : Sink -> bool @ it shared
finish : &str -> Sink -> (String, SourceMap) ! none + mut pos + mut rest + mut seen + mut it @ source_path owned, it unique
close_line : Sink -> () ! none + mut pos + mut rest + mut seen + mut it @ it unique
origin_of : Sink -> Span -> Option<Origin> ! none @ it shared, span owned
gen_col_of_current_line : Sink -> usize @ it shared
take_origin : Sink -> &str -> () ! none + mut pos + mut rest + mut seen + mut it @ it unique, part shared
write_text : &str -> Sink -> () ! none + mut pos + mut rest + mut seen + mut it @ s shared, it unique
new : &str -> Sink @ source owned
nested : &str -> Sink @ source owned
write_str : &str -> Sink -> std::fmt::Result ! none + mut pos + mut rest + mut seen + mut it @ s shared, it unique
emit_trivia : &mut Sink<'_> -> &[Trivia] -> usize -> () ! none + mut pos + mut rest + mut seen + mut it @ out unique, trivia shared, indent shared
emit_trailing_trivia : &mut Sink<'_> -> &[Trivia] -> () ! none + mut pos + mut rest + mut seen + mut it @ out shared, trivia shared
line : &mut Sink<'_> -> usize -> &str -> &str -> () ! none + mut pos + mut rest + mut seen + mut it @ out unique, indent shared, marker shared, text shared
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
