# voltaic 2 signature sidecar — generated, do not edit
can_end_a_type : &TokenKind -> bool @ __vlt_a0 shared
dotted_segment : &Parser -> &TokenKind -> bool @ p shared, before shared
names_a_segment : &TokenKind -> bool @ __vlt_a0 shared
capture_type : &mut Parser -> &str -> TypeStop -> Result<TypeExpr, ParseError> ! fail ParseError + mut closed_a_named_group + mut depth + mut group_followed_a_name + mut i + mut prev_kind + mut prev_was_a_name + mut shown + mut start + panic + diverge @ p shared, message owned, stop shared
open_record : &mut Parser -> Result<String, ParseError> ! fail ParseError + mut closed_a_named_group + mut depth + mut group_followed_a_name + mut i + mut prev_kind + mut prev_was_a_name + mut shown + mut start + panic + diverge @ p shared
lowered_arrows : &str -> String ! mut depth + mut i + mut start + diverge @ text shared
lowered_span : &[char] -> usize -> usize -> String ! mut depth + mut i + mut start + diverge @ chars shared, lo shared, hi shared
group_close : &[char] -> usize -> usize -> usize ! mut depth + mut i + diverge @ chars shared, open shared, hi owned
arrow_family : &mut String -> (String, bool) @ out shared
arrow_parts : &str -> Option<(Vec<String>, String)> ! none + mut depth + mut i + mut start + diverge @ text shared
rust_function_type : &str -> bool @ piece shared
rust_arrow : &str -> &(Vec<String>, String) -> String @ family shared, parts shared
param_arrow : &TypeExpr -> TypeExpr ! mut depth + mut i + mut start + diverge @ ty shared
written_here : &(Vec<String>, String) -> bool @ parts shared
ret_arrow : &TypeExpr -> TypeExpr ! mut depth + mut i + mut start + diverge @ ty shared
field_arrow : TypeExpr -> TypeExpr ! mut depth + mut i + mut start + diverge @ ty owned
clause : Vec<Pattern> -> &Ident -> bool -> &mut Parser -> Result<Clause, ParseError> ! fail ParseError + panic @ row owned, _name shared, _returns_unit shared, p shared
settle_rung : Guard -> Guard @ rung owned
lone_expression : &Block -> Option<Block> ! none @ block shared
settle_comment : Block -> Option<Trivia> -> (Block, Option<Trivia>) @ block owned, trailing owned
rust_generic : &str -> String @ name shared
signature_from : &[TypeExpr] -> &[Pattern] -> Span -> Result<Signature, ParseError> ! fail ParseError + mut depth + mut i + mut start + panic + diverge @ spine shared, bound shared, span owned
signature_receiverless : bool -> &[TypeExpr] -> &[Pattern] -> Span -> Result<Signature, ParseError> ! fail ParseError + mut depth + mut i + mut start + panic + diverge @ implicit shared, spine owned, bound owned, span owned
lend_names : &mut Signature -> &[Clause] -> &[(usize, usize)] -> &Parser -> () ! mut chosen + mut sig + panic @ sig unique, clauses shared, ranges shared, p shared
sole_equation_attributes : &[Clause] -> Result<(), ParseError> ! fail ParseError @ clauses shared
lendable : &str -> usize -> &[Clause] -> &[(usize, usize)] -> &Parser -> bool ! panic @ name shared, i shared, clauses shared, ranges shared, p shared
signature_unsigned : &[Pattern] -> Span -> Signature @ bound shared, span owned
ty : &str -> TypeExpr @ text shared
id : &str -> Pattern @ text shared
signature_only : &[TypeExpr] -> Span -> Signature ! mut depth + mut i + mut start + panic + diverge @ spine shared, span owned
starts_a_field_type : &TokenKind -> bool @ __vlt_a0 shared
type_app : &mut Parser -> Result<TypeApp, ParseError> ! fail ParseError + mut head + panic + diverge @ p shared
type_vars : &[&str] -> Vec<String> ! mut depth + mut i + diverge @ types shared
