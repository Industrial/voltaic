# voltaic interface 1.0 — generated, do not edit
edition 4.0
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
TypeStop.Greedy variant 0
TypeStop.Atom variant 0
hash vh1:c83ab32aa6514d1801095e15f9d3165ac5ec9e8b68c5ba58cc98180eb474d4ad can_end_a_type
hash vh1:c44ba6f6f113aa7ef4f4e34c8fc90e18c376e9c6ee5c45889ef9cd906fff76a6 dotted_segment
hash vh1:79f0e29ea496ac3f2196ba790ee3cad12ed2d011108bcdefecbfe25a5f82a6cc names_a_segment
hash vh1:5ad5d31bf8c31cf486569345b043d1d299211f17987e7d65bab1d29a25dca7e4 capture_type
hash vh1:2ecd2c879ec13af0a30dc10068bcb2172e2e4c2d1e0196c73c98f358c20e45d6 open_record
hash vh1:3a48e17dc996a2adaf893673cb024167491b7cce7e062e1bbb0932e7b64bf32d lowered_arrows
hash vh1:7f5517f97c657c621024d5bffc0140c80822a348273e7fb1a6ea5dc93e66aa15 arrow_parts
hash vh1:f23dad4d4736fb69225e06d78ce9cf967c561f6138b2889a93b8a6078dc3f911 rust_arrow
hash vh1:3765b50ad182fff369de95ea7a81a33f6685e58d50773735fa1bf9d1f974ef40 param_arrow
hash vh1:e7b188f6c94edb0076b288a93dbc37783fdc21890440f62fb7fb5ebd5f5e264c ret_arrow
hash vh1:bc52f5e30f096d9d5a11300c2d297615289dbd90b3e03ae52c19002b694d3780 field_arrow
hash vh1:17dc25efc91bf6a4dd52668e6710b156da964cd50c9f3feed6f7194c561322ae clause
hash vh1:470fc21cc1bcd0acb5a8e4194586ccb1bd1a36d14441550254fec57f14fbb0ad settle_rung
hash vh1:c131203f71dfe0843803782bfaa979c150750b7a2407ef2ff84390c1d170c4ec lone_expression
hash vh1:ee7daa0d6b5cb4a186aa9171d780bf09e10420f2d50ef11a923a67f19b096317 settle_comment
hash vh1:be268a09c5386be4988888d48d9d7b3f6d7c7c0e7db65574b736ab770d359ca0 rust_generic
hash vh1:f2a4fc815dd645b41d8a6af3b6e24577e5edf63b0588c97688821a17264a1365 signature_from
hash vh1:6b71b08bd6c42f5ce458b1e37e3aae68caf505ee160b13b30be0e7e09b5d3f7c signature_receiverless
hash vh1:d4de0b425cb51186a714a442b39c544cba36578589838c3429ae682cddcf5fd7 lend_names
hash vh1:a8ed5cdbcb76fea7f06b1b1ef715feb1b709edeb249c6a5ba99b46e45c053e23 sole_equation_attributes
hash vh1:a4fd9c918799ac82e628048af35f33a17279f94cb1f8c3ffde2944c36407c919 lendable
hash vh1:08836ac96ea999342cb747875ae4d3582f5a05929d549ea475e7d5f8946b2227 signature_unsigned
hash vh1:bd6a9247b1e834cd3c670c1cf8ade259578041d407293b590b33d0c2e49865df signature_only
hash vh1:1e9d8e0c84882d0f3a2a33645d93e58dc9952137d94df067fcfc8696b13e9221 starts_a_field_type
hash vh1:79201278d13c31bb4d722d65f250df18eca19db0cd210be52dcb472fcb4f78c9 type_app
hash vh1:d15655311a5a937e63331a8854874361a584b7d8d489c857791fb04ede59e56c TypeStop
hash vh1:0dc6c363454163377232767de3925dd23f659529faa79b935a2e88450b897e98 type_vars
