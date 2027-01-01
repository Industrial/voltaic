# voltaic interface 1.0 — generated, do not edit
edition 4.0
class_line : &Parser -> bool ! mut i + diverge @ p shared
instance_like : &mut Parser -> &[String] -> bool ! none + mut depth + mut found + mut i + mut importing + mut named + mut start + diverge @ p shared, vars shared
writes_signatures : &Parser -> usize -> bool ! mut depth + mut i + mut start + diverge @ p shared, from shared
imported_name : &mut Parser -> &str -> bool ! mut found + mut i + mut importing + diverge @ p shared, name shared
declared_class : &mut Parser -> &str -> bool ! none + mut found + mut i + mut named + diverge @ p shared, name shared
class_named : &Parser -> usize -> Option<String> ! none + mut i + mut named + diverge @ p shared, from shared
instance_block : &mut Parser -> &[FieldDecl] -> &[String] -> () ! mut at + mut at_found + mut braces + mut depth + mut in_guard + mut in_head + mut in_pattern + mut index + mut inner + mut left + mut parens + mut receiver + mut seen + mut shown + mut sub + mut t + mut typed + panic + diverge @ p shared, fields shared, vars shared
target_tokens : &str -> &[String] -> Span -> Vec<Token> @ owner shared, args shared, span shared
self_receiver_head : &[Token] -> bool @ head shared
binds_it : &[Token] -> bool @ taken shared
class_block : &mut Parser -> &[FieldDecl] -> &[String] -> () ! none + mut arrows + mut at + mut at_found + mut braces + mut chosen + mut depth + mut found + mut head + mut i + mut importing + mut in_guard + mut in_head + mut in_pattern + mut index + mut inner + mut left + mut marked + mut named + mut parens + mut public + mut public_start + mut receiver + mut seen + mut shown + mut start + mut sub + mut t + mut typed + panic + diverge @ p shared, fields shared, vars shared
attributed_block : &str -> String -> Span -> ParseError @ named shared, owner shared, spot owned
opens_members : &Parser -> bool @ p shared
take_member : &mut Parser -> Vec<Token> ! mut depth + diverge @ p shared
synthetic : TokenKind -> Span -> bool -> Token @ kind owned, span owned, ws_before owned
receiver_slot : &[Token] -> usize ! mut arrows + mut depth + mut index + diverge @ head shared
receiver_at : &[Token] -> usize -> usize ! mut depth + mut index + mut left + diverge @ taken shared, slot shared
field_args : &[FieldDecl] -> Vec<String> @ fields shared
constructor_args : &[Constructor] -> Vec<String> @ constructors shared
separator : usize -> Span -> Vec<Token> @ at shared, span shared
owner_type : &str -> &[String] -> Span -> Vec<Token> ! mut at + mut seen + diverge @ owner shared, args shared, span shared
member_tokens : &[Token] -> &str -> &[String] -> &[FieldDecl] -> usize -> bool -> Result<Vec<Token>, ParseError> ! fail ParseError + mut at + mut at_found + mut braces + mut depth + mut in_guard + mut in_head + mut in_pattern + mut index + mut inner + mut left + mut parens + mut seen + mut shown + mut typed + diverge @ taken shared, owner shared, args shared, fields shared, slot shared, plain shared
it_named : &TokenKind -> bool @ __vlt_a0 shared
it_bound : &[Token] -> bool ! mut in_guard + mut in_head + mut index + diverge @ taken shared
it_binding : &[Token] -> usize -> bool -> bool @ taken shared, index shared, in_guard shared
it_self : &[Token] -> Vec<Token> ! mut index + mut shown + diverge @ taken shared
it_parts : &[StrPart] -> Vec<StrPart> ! mut index + mut shown + diverge @ parts shared
hides : &[(String, usize, usize, usize)] -> &TokenKind -> usize -> bool @ hidden shared, __vlt_a1 shared, index shared
visible : &[FieldDecl] -> &[(String, usize, usize, usize)] -> usize -> Vec<FieldDecl> @ fields shared, hidden shared, index shared
binder_at : &[Token] -> usize -> &[FieldDecl] -> bool @ taken shared, index shared, fields shared
opens_a_slot : &[Token] -> usize -> bool @ taken shared, index shared
joins_with_and : &[Token] -> usize -> bool @ taken shared, at shared
binders : &[Token] -> usize -> bool -> &[FieldDecl] -> Vec<(usize, usize, usize)> ! mut at + mut in_pattern + mut inner + mut typed + diverge @ taken shared, index shared, starts shared, fields shared
hole_parts : &[StrPart] -> &[FieldDecl] -> Vec<StrPart> ! mut index + mut shown + diverge @ parts shared, fields owned
hole_tokens : &[Token] -> &[FieldDecl] -> Vec<Token> ! mut index + mut shown + diverge @ taken shared, fields owned
match_field : &TokenKind -> &[FieldDecl] -> bool @ __vlt_a0 shared, fields shared
signature_line : &Parser -> bool @ p shared
lower_member : &mut Parser -> &[FieldDecl] -> &[String] -> () ! mut arrows + mut at + mut at_found + mut braces + mut chosen + mut depth + mut head + mut in_guard + mut in_head + mut in_pattern + mut index + mut inner + mut left + mut marked + mut parens + mut public + mut public_start + mut seen + mut shown + mut sub + mut typed + diverge @ p shared, fields shared, args shared
hash vh1:7e49f17ace73aea755701bfbb5462641f583c910172b42445f5c99ab2b2ca87c class_line
hash vh1:ee1977c9136bff9c68fae656207e5a80fe4df07cee993d90e765450d1f954cc9 class_block
hash vh1:bb4529cbd16a74e8b9b948e62d1f1fb41897207fd08256e175308897e560daaa take_member
hash vh1:88b145675d88a6409edb9f31007d7c907b39fa2315f17a849e40bad1652357c7 synthetic
hash vh1:5e3f4e12cc551359bf9a237f65a871d4c9dd1f7b469112cc6521b43aeb87724f field_args
hash vh1:9381275f0a97d2c735a20a6e4743be6b8f1dde1743ddc37aa541aa3c6287b432 constructor_args
hash vh1:fc0854b559ec918aa51355bd66850cbf595f2599aca3b8819194a4f23ce6558e signature_line
hash vh1:927ede6aed996ef4e471d5b06695293a3b2f0c94d9d537d80073952d6a31e982 lower_member
