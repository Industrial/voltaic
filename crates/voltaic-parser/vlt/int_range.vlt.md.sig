# voltaic 2 signature sidecar — generated, do not edit
at_int_range : &Parser -> bool @ p shared
integer_token : &TokenKind -> bool @ __vlt_a0 shared
integer_text : &TokenKind -> Option<String> ! none @ __vlt_a0 shared
int_range : &mut Parser -> IntRange @ p shared
bound : &mut Parser -> String @ p shared
refuse : &mut Parser -> &str -> Span -> () @ p shared, message shared, at shared
check_range : &mut Parser -> &IntRange -> () @ p shared, found shared
