# voltaic interface 1.0 — generated, do not edit
edition 4.0
at_int_range : &Parser -> bool @ p shared
integer_token : &TokenKind -> bool @ __vlt_a0 shared
integer_text : &TokenKind -> Option<String> ! none @ __vlt_a0 shared
int_range : &mut Parser -> IntRange @ p shared
bound : &mut Parser -> String @ p shared
refuse : &mut Parser -> &str -> Span -> () @ p shared, message shared, at shared
check_range : &mut Parser -> &IntRange -> () @ p shared, found shared
hash vh1:71421a83ccd34c29d838589cb67956b1f0077926e236a088e83ede983a278a8b at_int_range
hash vh1:74a3024b96017f932de187eb425ab23c258928555a40063fab35494ae9eee5a9 int_range
