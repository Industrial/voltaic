# voltaic 2 signature sidecar — generated, do not edit
double_braces : &str -> String @ literal shared
format_template : &[StrInterpPart] -> usize -> bool -> (String, Vec<String>) ! none + mut empties + mut pos + mut rest + mut seen + mut it + diverge @ parts shared, indent shared, positional shared
hole_position : &Expr -> Option<usize> ! none @ __vlt_a0 shared
is_empty_hole : &StrInterpPart -> bool @ part shared
is_computed_hole : &StrInterpPart -> usize -> bool @ part shared, indent shared
inlinable : &str -> bool @ text shared
holes : &[Expr] -> Vec<usize> ! none + mut pos + mut rest + mut seen + mut it + diverge @ args shared
emit_inline_comment : &mut Sink<'_> -> Option<&Trivia> -> () ! none + mut pos + mut rest + mut seen + mut it + diverge @ out unique, trivia shared
nest : &[(&str, &Expr)] -> &[String] -> &str -> usize -> bool -> (String, Vec<String>) ! mut pos + mut rest + mut seen + mut it + panic + diverge @ draws shared, guards shared, item shared, base owned, inside shared
pad : &mut Sink<'_> -> usize -> () ! none + mut pos + mut rest + mut seen + mut it + diverge @ out unique, n shared
pad_to : &mut String -> usize -> () ! none + mut pos + mut rest + mut seen + mut it + diverge @ out unique, n shared
rust_escapes : &str -> String ! none + mut pos + mut rest + mut seen + mut it + diverge @ raw shared
rust_hatch_text : &str -> usize -> String ! none + mut pos + mut rest + mut seen + mut it + diverge @ code shared, indent shared
macro_verbatim : &str -> char -> &str -> bool -> usize -> usize -> String ! none + mut common + mut pos + mut rest + mut seen + mut it + diverge @ name shared, open shared, body shared, indented shared, at shared, indent shared
line_origin : usize -> usize -> String @ at shared, breaks shared
resolve_origin : &str -> &str -> Option<usize> ! none + mut pos + mut seen + diverge @ source shared, marker shared
mark : Sink -> Span -> () ! mut it @ it unique, span shared
unmark : Sink -> () ! mut it @ it unique
push : Sink -> char -> () ! none + mut pos + mut rest + mut seen + mut it + diverge @ it unique, ch shared
push_str : Sink -> &str -> () ! none + mut pos + mut rest + mut seen + mut it + diverge @ it unique, s shared
pop : Sink -> Option<char> ! none @ it unique
len : Sink -> usize @ it shared
text_from : Sink -> usize -> String @ it shared, at shared
source_text : Sink -> Span -> String @ it shared, span shared
insert_line : Sink -> usize -> &str -> () ! none + mut pos + mut rest + mut seen + mut it + diverge @ it unique, at shared, text shared
ends_with : Sink -> &str -> bool @ it shared, s owned
is_empty : Sink -> bool @ it shared
finish : Sink -> &str -> (String, SourceMap) ! none + mut pos + mut rest + mut seen + mut it + diverge @ it unique, source_path owned
close_line : Sink -> () ! none + mut pos + mut rest + mut seen + mut it + diverge @ it unique
origin_of : Sink -> Span -> Option<Origin> ! none @ it shared, span owned
gen_col_of_current_line : Sink -> usize @ it shared
take_origin : Sink -> &str -> () ! none + mut pos + mut rest + mut seen + mut it + diverge @ it unique, part shared
write_text : Sink -> &str -> () ! none + mut pos + mut rest + mut seen + mut it + diverge @ it unique, s shared
new : &str -> Sink @ source owned
nested : &str -> Sink @ source owned
write_str : Sink -> &str -> std::fmt::Result ! none + mut pos + mut rest + mut seen + mut it + diverge @ it unique, s shared
emit_trivia : &mut Sink<'_> -> &[Trivia] -> usize -> () ! none + mut pos + mut rest + mut seen + mut it + diverge @ out unique, trivia shared, indent shared
emit_trailing_trivia : &mut Sink<'_> -> &[Trivia] -> () ! none + mut pos + mut rest + mut seen + mut it + diverge @ out shared, trivia shared
line : &mut Sink<'_> -> usize -> &str -> &str -> () ! none + mut pos + mut rest + mut seen + mut it + diverge @ out unique, indent shared, marker shared, text shared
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
Sink.len method
Sink.text_from method
Sink.source_text method
Sink.insert_line method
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
