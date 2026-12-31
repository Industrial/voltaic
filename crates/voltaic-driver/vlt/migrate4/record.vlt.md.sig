# voltaic interface 1.0 — generated, do not edit
edition 4.0
construction_site : &mut Expr -> &RefCell<Vec<Expr>> -> () @ e shared, found shared
record_rewrite : &Path -> &str -> Result<Rewritten, Refusal> ! fail Refusal + diverge @ path shared, text owned
relabelled_all : &str -> &[Expr] -> bool -> String ! diverge @ text owned, braced shared, compact shared
relabel_same : &Path -> &str -> &str -> bool @ path shared, before shared, after shared
is_braced : &str -> &Expr -> bool @ text shared, e shared
value_update : &Expr -> Option<usize> ! none + diverge @ e shared
constructs : &Expr -> bool ! diverge @ e shared
relabel_is_path : &Expr -> bool ! diverge @ __vlt_a0 shared
relabel_encloses : Span -> Span -> bool @ outer shared, inner shared
relabelled : &str -> &Expr -> &[Expr] -> bool -> Option<(Span, String)> ! none + diverge @ text shared, e shared, all shared, compact shared
commented : &str -> bool @ whole shared
remark : &Trivia -> bool @ t shared
bare_at : &str -> usize -> usize -> bool @ text shared, from shared, to shared
borrow_before : &str -> &str @ before shared
relabel_binds : &str -> bool @ lead shared
opens_a_whole : &str -> bool @ lead shared
closes_a_whole : &str -> bool @ rest shared
laid_out : &str -> &Expr -> &[Expr] -> bool -> usize -> usize -> Option<String> ! none + diverge @ text owned, e owned, all owned, compact owned, indent owned, column shared
relabel_one_line : &str -> &Expr -> &[Expr] -> Option<String> ! none + diverge @ text shared, e shared, all shared
relabel_block : &str -> &Expr -> &[Expr] -> bool -> usize -> Option<String> ! none + diverge @ text shared, e shared, all shared, compact shared, indent shared
field_text : &str -> &FieldInit -> &[Expr] -> Option<String> ! none + diverge @ text owned, field shared, all owned
redundant : &FieldInit -> bool @ field shared
relabel_operands : &Expr -> bool ! diverge @ e shared
operand_text : &FieldInit -> String -> String ! diverge @ field shared, shown owned
relabel_bracketed : &Expr -> String -> String ! diverge @ e shared, shown owned
relabel_operand : &Expr -> bool ! diverge @ e shared
relabel_spliced : &str -> Span -> &[Expr] -> Option<String> ! none + diverge @ text shared, span shared, all shared
moved : &str -> Span -> &[Expr] -> usize -> Option<String> ! none + diverge @ text shared, span shared, all shared, inner shared
on_own_line : &str -> usize -> bool @ text shared, at shared
braced_in : &Expr -> &[Expr] -> bool @ e shared, all shared
relabel_applied : &str -> Vec<(Span, String)> -> String @ text shared, edits shared
relabel_line_of : &str -> usize -> usize @ text shared, at shared
RECORD : Rewrite
hash vh1:50785331926bc465b8498f1c011e64452a91d2ff2bd6652455b049779ed879c9 RECORD
hash vh1:dad19b20bf682bb5030c24185040c64dcf3d90c8fff86d3349b94b98b0caa3e7 construction_site
