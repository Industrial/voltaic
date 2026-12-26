# voltaic 2 signature sidecar — generated, do not edit
hatch_gained_mut : &str -> &str -> bool @ was shared, now shared
hatch_rewrite : &Path -> &str -> Result<Rewritten, Refusal> ! fail Refusal + mut at + mut depth + mut escaped + mut first + mut from + mut last + mut line + mut quoted + diverge @ path shared, text owned
hatch_unchanged : &str -> Rewritten @ text shared
hatch_refused : Option<usize> -> &str -> Refusal @ line owned, reason shared
hatched_items : &Program -> &str -> &[&str] -> Vec<Hatched> ! mut first + mut last + diverge @ program shared, text shared, lines shared
item_names : &Item -> Vec<String> @ item shared
member_names : &[ClassMember] -> Vec<String> @ members shared
method_name : &ClassMember -> Option<String> ! none @ __vlt_a0 shared
hatch_kind : &Item -> Option<HatchKind> ! none @ item shared
unsafe_instance : &voltaic_ast::InstanceDecl -> Option<HatchKind> ! none @ i shared
blank_or_comment : &str -> bool @ line shared
line_of : &str -> usize -> usize @ text shared, offset shared
attributes_above : &[&str] -> usize -> usize ! mut first + diverge @ lines shared, at shared
emitted_item : &[&str] -> &[(usize, usize)] -> &Hatched -> Option<(usize, usize)> ! none + mut at + mut depth + mut escaped + mut first + mut quoted + diverge @ emitted owned, taken shared, item shared
key_line : &[&str] -> &[(usize, usize)] -> &HatchKind -> Option<usize> ! none @ emitted shared, taken shared, kind shared
starts_kind : &str -> &HatchKind -> bool @ head shared, kind shared
named_after : &str -> &str -> bool @ head shared, prefix shared
margin_head : &str -> &str @ line owned
item_end : &[&str] -> usize -> usize ! mut at + mut depth + mut escaped + mut quoted + diverge @ emitted shared, key shared
brace_balance : &str -> i64 ! mut depth + mut escaped + mut quoted @ line shared
item_block : &[&str] -> Vec<String> @ code shared
doubled : &str -> String @ line shared
unsafe_blocks : &[&str] -> &[Hatched] -> Vec<UnsafeLine> ! mut at + mut last + diverge @ lines shared, items shared
opens_unsafe : &str -> bool @ line shared
block_last : &[&str] -> usize -> usize ! mut at + mut last + diverge @ lines shared, head shared
hatch_indent_of : &str -> usize @ line shared
emitted_blocks : &[&str] -> &[(usize, usize)] -> Vec<String> ! mut at + mut depth + mut escaped + mut from + mut line + mut quoted + diverge @ emitted shared, taken shared
block_text : &[&str] -> usize -> usize -> (String, usize) ! mut at + mut depth + mut escaped + mut from + mut quoted + diverge @ emitted shared, line shared, column shared
block_edit : &[&str] -> &UnsafeLine -> &str -> HatchEdit @ lines shared, block shared, code shared
HATCH : Rewrite
HatchKind.0 field
Hatched.kind field
Hatched.first field
Hatched.last field
Hatched.names field
HatchEdit.first field
HatchEdit.last field
HatchEdit.lines field
UnsafeLine.head field
UnsafeLine.last field
