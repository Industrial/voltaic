# voltaic interface 1.0 — generated, do not edit
edition 4.0
at_int_range : &Parser -> bool @ p shared
integer_token : &TokenKind -> bool @ __vlt_a0 shared
integer_text : &TokenKind -> Option<String> ! none @ __vlt_a0 shared
int_range : &mut Parser -> IntRange @ p shared
bound : &mut Parser -> String @ p shared
refuse : &mut Parser -> &str -> Span -> () @ p shared, message shared, at shared
check_range : &mut Parser -> &IntRange -> () @ p shared, found shared
hash vh1:6f62786bd8f78101ea1d140ee308684e300c5e76237574e29fc2f120324f10ae at_int_range
hash vh1:d576e846ae687e64726b012a1b9a4677daec9eb7d214d3e26c1909f24039c6f7 int_range
