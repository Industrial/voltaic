# voltaic 2 signature sidecar — generated, do not edit
can_end_a_type : &TokenKind -> bool @ __vlt_a0 shared
dotted_segment : &Parser -> &TokenKind -> bool @ p shared, before shared
names_a_segment : &TokenKind -> bool @ __vlt_a0 shared
capture_type : &mut Parser -> &str -> TypeStop -> Result<TypeExpr, ParseError> ! fail ParseError + mut closed_a_named_group + mut depth + mut group_followed_a_name + mut prev_kind + mut prev_was_a_name + mut shown + panic + diverge @ p shared, message owned, stop shared
open_record : &mut Parser -> Result<String, ParseError> ! fail ParseError + mut closed_a_named_group + mut depth + mut group_followed_a_name + mut prev_kind + mut prev_was_a_name + mut shown + panic + diverge @ p shared
clause : Vec<Pattern> -> &Ident -> bool -> &mut Parser -> Result<Clause, ParseError> ! fail ParseError + panic @ row owned, _name shared, _returns_unit shared, p shared
settle_rung : Guard -> Guard @ rung owned
lone_expression : &Block -> Option<Block> ! none @ block shared
settle_comment : Block -> Option<Trivia> -> (Block, Option<Trivia>) @ block owned, trailing owned
rust_generic : &str -> String @ name shared
signature_from : &[TypeExpr] -> &[Pattern] -> Span -> Result<Signature, ParseError> ! fail ParseError + panic @ spine shared, bound shared, span owned
signature_receiverless : bool -> &[TypeExpr] -> &[Pattern] -> Span -> Result<Signature, ParseError> ! fail ParseError + panic @ implicit shared, spine owned, bound owned, span owned
lend_names : &mut Signature -> &[Clause] -> &[(usize, usize)] -> &Parser -> () ! mut chosen + mut sig + panic @ sig unique, clauses shared, ranges shared, p shared
sole_equation_attributes : &[Clause] -> Result<(), ParseError> ! fail ParseError @ clauses shared
lendable : &str -> usize -> &[Clause] -> &[(usize, usize)] -> &Parser -> bool ! panic @ name shared, i shared, clauses shared, ranges shared, p shared
signature_unsigned : &[Pattern] -> Span -> Signature @ bound shared, span owned
ty : &str -> TypeExpr @ text shared
id : &str -> Pattern @ text shared
signature_only : &[TypeExpr] -> Span -> Signature ! panic @ spine shared, span owned
starts_a_field_type : &TokenKind -> bool @ __vlt_a0 shared
type_app : &mut Parser -> Result<TypeApp, ParseError> ! fail ParseError + mut head + panic + diverge @ p shared
type_vars : &[&str] -> Vec<String> ! mut depth + mut i + diverge @ types shared
