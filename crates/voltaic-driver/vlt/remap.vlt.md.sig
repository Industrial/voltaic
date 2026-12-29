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
parse : &str -> Option<RustcMessage> ! none + diverge @ line shared
RustcMessage.path field
RustcMessage.line field
RustcMessage.col field
RustcMessage.level field
RustcMessage.code field
RustcMessage.message field
RustcMessage.is_error method
RustcMessage.parse method
hash vh1:1d559907e4ff5d304935920edbb43375c20ac220799269d39e88c248b222a5e1 remap
hash vh1:d504373f8747c259686c5fc9ce6da2f1c7d927472ccfcb628dfb84427001c5d6 remap_file
hash vh1:c61b96706d975ad311c512f76fb3d85cd1fa65cca4a1e0295a7e8bcd821844bc char_offset
hash vh1:fd4c66d628506c21fbe663647b8fb15863fd733c314ebf6aa52c413d9eef113f generated_offset
hash vh1:2c0498a2f1f96131a8bcfd7c2a3da146075defc56b68df8f2c03d65040bf4ccd tokens
hash vh1:641c67937cb138e34d1f2eeb630b561b50e10eb3b4be61eed7448e7e0fa45fc6 refine_col
hash vh1:f3026b1585cc3fc01fa765a65df59b2d9a99e181cdfab19a215633d098653085 narrow
hash vh1:d74aab7c0108849c6802b2913e846033ddf6caacbb362efdefe3527ef90557e1 RustcMessage
hash vh1:8e817d8b4700d31c5c1c16dca91c47c0663f67c31afc3acb6c1fd75d1b98737b RustcMessage::is_error
hash vh1:c75809f2ed8fc024c517b7f1e5c2e3d668ba613dd2a729e6c145ef0f3350f42f RustcMessage::parse
