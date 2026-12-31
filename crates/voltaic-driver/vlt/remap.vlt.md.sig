# voltaic interface 1.0 — generated, do not edit
edition 4.0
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
run : &RustcMessage -> voltaic_diag::Diagnostic ! mut at + mut offset + diverge @ m owned
char_offset : &str -> usize -> usize -> Option<usize> ! none + mut offset @ source shared, line shared, col shared
generated_offset : &str -> usize -> usize -> usize ! mut offset @ source owned, line owned, col owned
tokens : &str -> Vec<(usize, String)> ! mut at + diverge @ text shared
refine_col : &str -> usize -> usize -> &str -> usize -> usize -> usize ! mut at + diverge @ vrs_source shared, vrs_line shared, vrs_col shared, vlt_source shared, vlt_line shared, shifted owned
narrow : Span -> &str -> usize -> usize -> Span ! mut offset @ span owned, source shared, line shared, col shared
is_error : RustcMessage -> bool @ it shared
parse : &str -> Option<RustcMessage> ! none @ line shared
RustcMessage.path field
RustcMessage.line field
RustcMessage.col field
RustcMessage.level field
RustcMessage.code field
RustcMessage.message field
RustcMessage.is_error method
RustcMessage.parse method
hash vh1:4ca012795b2bce083707469e9aafd1ee0db1555437b0f2df38e6bec791eedee7 remap
hash vh1:9ae1202a9bd1b9438ac81e3bd2ac254074f39f0658aa9073e95139b8760ab79f remap_file
hash vh1:99bec92e863d8e9ec4beb600950c7e762b325754ce53c3cfdc5398bad8955b13 char_offset
hash vh1:b0bdc2b27b287c98814d0da39e6a29b3d6fb136b2488260a7f409f6837588a8e generated_offset
hash vh1:2c0498a2f1f96131a8bcfd7c2a3da146075defc56b68df8f2c03d65040bf4ccd tokens
hash vh1:6cb518a0dcd514eeecf97e1ab2e1481c89c8e8a1d37babb75af97e7c840b2f43 refine_col
hash vh1:6fb431c75a66fc3a65f9b3522617896c1a2efe6636c6d378eee01ad54de0e84c narrow
hash vh1:d74aab7c0108849c6802b2913e846033ddf6caacbb362efdefe3527ef90557e1 RustcMessage
hash vh1:8e817d8b4700d31c5c1c16dca91c47c0663f67c31afc3acb6c1fd75d1b98737b RustcMessage::is_error
hash vh1:e52849e4cc43a7ae55035993fa08ae99f32369455c97dac792c858d228f009cf RustcMessage::parse
