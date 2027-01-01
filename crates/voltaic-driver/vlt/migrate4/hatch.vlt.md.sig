# voltaic interface 1.0 — generated, do not edit
edition 4.0
hatch_gained_mut : &str -> &str -> bool @ was shared, now shared
hatch_rewrite : &Path -> &str -> Result<Rewritten, Refusal> ! fail Refusal + mut at + mut depth + mut escaped + mut first + mut from + mut last + mut line + mut quoted + diverge @ path shared, text shared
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
HatchKind.Union variant 1
HatchKind.Extern variant 0
HatchKind.Static variant 1
HatchKind.UnsafeFn variant 1
HatchKind.UnsafeTrait variant 1
HatchKind.UnsafeImpl variant 0
hash vh1:1d1f0212b4302536f1cbd78805f0ce52c72d614035acc62917e13d5d929844f6 HATCH
hash vh1:a4944927c4f3648efe6707f491b71dc69ea1b5eb767ad246ce8675183556a9e1 HatchKind
hash vh1:286003fdccf2242a6fee881e859ba904ecc5191aecbf6d3865ef609c5fceab22 Hatched
hash vh1:1374bdbef331edcba5bf0512205d6b2b9cbb2461ec9d524eec75e596abc15d34 HatchEdit
hash vh1:c1cad71f2b25935d9580a97d2fa007925bea653b0885d4d8534da9dd5a0de83f UnsafeLine
