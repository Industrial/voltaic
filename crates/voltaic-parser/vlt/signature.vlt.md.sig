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
hash vh1:688c2b15b8713517a97f1a2c6abf8a0f0b00595716685c337ba8b36d534214ba dotted_segment
hash vh1:79f0e29ea496ac3f2196ba790ee3cad12ed2d011108bcdefecbfe25a5f82a6cc names_a_segment
hash vh1:65518a075fcc2b96a374b6bff99d69bd546725ad5ca1df9c76a78ff5160ed48c capture_type
hash vh1:9e3b37f125a7520d3de5b104d9e681c75b9c7ba94feb15498a54e194d738ff77 open_record
hash vh1:562b5a77e8192d7db2583b6e3f2ef71ad7f376cbad05e0b913cb6d242822a255 lowered_arrows
hash vh1:8da8256dae241d86fc5fa3448b6124bec5791001982e6a4f68e944e270af43c5 arrow_parts
hash vh1:4e066fadebbdb4f84ab2bd4b4742e83737bab5cb59357cf190ae1fa478568c8f rust_arrow
hash vh1:0728bdf8b1bb5e1c0a99870f411b4aa5f0e22b6a1eb53241d956ae61c08b909b param_arrow
hash vh1:ed459a3c3a9d161b0f912d1f2a9fb47b15941fd25df993c28efac07036ad1c3a ret_arrow
hash vh1:3bccf4b76fecd4f033726b2225c3328949153e0f62286ad96e31edbcb1500bfd field_arrow
hash vh1:ccdd6c9c919c5e30cb45eacfb33d6be52ebc9d06acbf545728ebebe6c8c66c75 clause
hash vh1:470fc21cc1bcd0acb5a8e4194586ccb1bd1a36d14441550254fec57f14fbb0ad settle_rung
hash vh1:c131203f71dfe0843803782bfaa979c150750b7a2407ef2ff84390c1d170c4ec lone_expression
hash vh1:5f33412d9633e71fe2690181c7c611e7990c0660bb45be7a78bddf16508f0b64 settle_comment
hash vh1:3dfa1b73887833429785b227352eaff87e961b1c7800e9f65ad7ac11b068ca05 rust_generic
hash vh1:2c07a3ad8fb9cb675463833748ba04c571c9bfc36b63de107db39361d454b5ca signature_from
hash vh1:d39f82e1672424ee87d43193556a5645a27e826f37496cf1095ca2569ef76f55 signature_receiverless
hash vh1:0456cad3b4d45aa16f6fd8352d92c4ca4b4ed8cf23618b63abe73e6bb51cd61c lend_names
hash vh1:a5ab4a4ec3dc6c63c371d02ef95e16d041c0dda23bab35e4c4feb2aa5de4d18f sole_equation_attributes
hash vh1:3a9a02a661eac42c4403a55fbc7ea33c3860884c5148119870e2c1255794a72f lendable
hash vh1:08836ac96ea999342cb747875ae4d3582f5a05929d549ea475e7d5f8946b2227 signature_unsigned
hash vh1:6c529edd2d4dd52ddaef4f683e9bcf18e9533a2ecdfc5a45854a4e53e18b1991 signature_only
hash vh1:1e9d8e0c84882d0f3a2a33645d93e58dc9952137d94df067fcfc8696b13e9221 starts_a_field_type
hash vh1:d6a094c4fdbb1b540dfe6006eeefbf523445fa1f4afec8e7d00b59face5260ab type_app
hash vh1:d15655311a5a937e63331a8854874361a584b7d8d489c857791fb04ede59e56c TypeStop
hash vh1:0dc6c363454163377232767de3925dd23f659529faa79b935a2e88450b897e98 type_vars
