# voltaic 2 signature sidecar — generated, do not edit
remap : &RustcMessage -> &SourceMap -> &str -> &str -> &str -> &str -> Diagnostic ! mut at + mut offset + diverge @ message shared, map shared, vlt_path shared, vlt_source owned, vrs_path shared, vrs_source shared
code_of : &RustcMessage -> DiagnosticCode @ message shared
severity_of : &RustcMessage -> voltaic_diag::Severity @ message shared
field_hint : &RustcMessage -> &str -> Span -> Option<String> ! none @ message shared, vlt_source shared, at shared
macro_body_note : &str -> Span -> Vec<String> ! mut at + diverge @ vlt_source shared, at shared
macro_hint : &RustcMessage -> &str -> Span -> Option<String> ! none @ message shared, vlt_source shared, at shared
remap_file : &RustcMessage -> &SourceMap -> &str -> &str -> Option<Diagnostic> ! none + mut offset @ message owned, map shared, vlt_path shared, vlt_source shared
parsed_map : SourceMap ! panic
map_of : SourceMap
message_at : usize -> usize -> RustcMessage @ line owned, col owned
run : &RustcMessage -> Diagnostic ! mut at + mut offset + diverge @ m owned
char_offset : &str -> usize -> usize -> Option<usize> ! none + mut offset @ source shared, line shared, col shared
generated_offset : &str -> usize -> usize -> usize ! mut offset @ source owned, line owned, col owned
tokens : &str -> Vec<(usize, String)> ! mut at + diverge @ text shared
refine_col : &str -> usize -> usize -> &str -> usize -> usize -> usize ! mut at + diverge @ vrs_source shared, vrs_line shared, vrs_col shared, vlt_source shared, vlt_line shared, shifted owned
narrow : Span -> &str -> usize -> usize -> Span ! mut offset @ span owned, source shared, line shared, col shared
is_error : RustcMessage -> bool @ it shared
parse : &str -> Option<RustcMessage> ! none + diverge @ line shared
RustcMessage.path field
RustcMessage.line field
RustcMessage.col field
RustcMessage.level field
RustcMessage.code field
RustcMessage.message field
RustcMessage.is_error method
RustcMessage.parse method
