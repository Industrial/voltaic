# voltaic 2 signature sidecar — generated, do not edit
constructor : &mut Parser -> Vec<voltaic_lexer::Trivia> -> Result<Constructor, ParseError> ! fail ParseError + mut arrows + mut at + mut at_found + mut braces + mut chosen + mut depth + mut found + mut head + mut i + mut in_guard + mut in_head + mut in_pattern + mut index + mut inner + mut left + mut marked + mut parens + mut public + mut public_start + mut seen + mut shown + mut sub + mut typed + mut width + panic + diverge @ p shared, leading owned
trailing_message : &mut Parser -> Result<Option<String>, ParseError> ! fail ParseError @ p shared
lowercase_name : &TokenKind -> bool @ __vlt_a0 shared
header_params : &ConstructorFields -> Option<Vec<Ident>> ! none @ __vlt_a0 shared
at_record_block : &Parser -> bool @ p shared
constructor_fields : &mut Parser -> Result<(ConstructorFields, Vec<Visibility>), ParseError> ! fail ParseError + mut arrows + mut at + mut at_found + mut braces + mut chosen + mut depth + mut found + mut head + mut i + mut in_guard + mut in_head + mut in_pattern + mut index + mut inner + mut left + mut marked + mut parens + mut public + mut public_start + mut seen + mut shown + mut sub + mut typed + mut width + panic + diverge @ p shared
data_decl : &mut Parser -> Vec<Trivia> -> usize -> Visibility -> Result<DataDecl, ParseError> ! fail ParseError + mut ? + mut arrows + mut at + mut at_found + mut braces + mut chosen + mut d + mut depth + mut derives + mut found + mut head + mut i + mut in_guard + mut in_head + mut in_pattern + mut index + mut inner + mut left + mut marked + mut name + mut p + mut params + mut parens + mut public + mut public_start + mut range + mut refinement + mut seen + mut shown + mut sub + mut typed + mut width + panic + diverge @ p unique, leading owned, start owned, visibility owned
refuse_braced_data : &mut Parser -> () @ p shared
refuse_deriving : &mut Parser -> () @ p shared
r#deriving : &mut Parser -> Result<Vec<Ident>, ParseError> ! fail ParseError + mut name + panic + diverge @ p shared
error_variant : &mut Parser -> Result<ErrorVariant, ParseError> ! fail ParseError + panic + diverge @ p shared
errors_decl : &mut Parser -> Vec<Trivia> -> usize -> Visibility -> Result<ErrorsDecl, ParseError> ! fail ParseError + panic + diverge @ p shared, leading owned, start owned, visibility owned
field_decl : &mut Parser -> Result<FieldDecl, ParseError> ! fail ParseError @ p shared
generalise : &mut Signature -> &[Constraint] -> &[String] -> () ! mut ret + mut sig + mut ty @ sig unique, constraints shared, reserved shared
generalise_data : &mut DataDecl -> () ! mut ? + mut d @ d unique
newtype_shape : &DataDecl -> Result<(), ParseError> ! fail ParseError @ decl shared
retired_template : &mut Parser -> ParseError ! mut depth + diverge @ p shared
vis_width : &Parser -> usize ! mut i + diverge @ p shared
split_visibility : &mut Vec<Token> -> Option<(Visibility, usize)> ! none + mut i + mut width + diverge @ toks shared
member_line : &Parser -> bool ! mut i + diverge @ p shared
upper_name : &TokenKind -> bool @ __vlt_a0 shared
class_line : &Parser -> bool ! mut i + diverge @ p shared
class_block : &mut Parser -> &[FieldDecl] -> () ! mut arrows + mut at + mut at_found + mut braces + mut chosen + mut depth + mut found + mut head + mut i + mut in_guard + mut in_head + mut in_pattern + mut index + mut inner + mut left + mut marked + mut parens + mut public + mut public_start + mut seen + mut shown + mut sub + mut typed + mut width + panic + diverge @ p shared, fields shared
take_member : &mut Parser -> Vec<Token> ! mut depth + diverge @ p shared
synthetic : TokenKind -> Span -> bool -> Token @ kind owned, span owned, ws_before owned
receiver_slot : &[Token] -> usize ! mut arrows + mut depth + mut index + diverge @ head shared
receiver_at : &[Token] -> usize -> usize ! mut depth + mut index + mut left + diverge @ taken shared, slot shared
field_args : &[FieldDecl] -> Vec<String> @ fields shared
constructor_args : &[Constructor] -> Vec<String> @ constructors shared
separator : usize -> Span -> Vec<Token> @ at shared, span shared
owner_type : &str -> &[String] -> Span -> Vec<Token> ! mut at + mut seen + diverge @ owner shared, args shared, span shared
member_tokens : &[Token] -> &str -> &[String] -> &[FieldDecl] -> usize -> Result<Vec<Token>, ParseError> ! fail ParseError + mut at + mut at_found + mut braces + mut depth + mut in_guard + mut in_head + mut in_pattern + mut index + mut inner + mut left + mut parens + mut seen + mut shown + mut typed + diverge @ taken shared, owner shared, args shared, fields shared, slot shared
it_named : &TokenKind -> bool @ __vlt_a0 shared
it_bound : &[Token] -> bool ! mut in_guard + mut in_head + mut index + diverge @ taken shared
it_binding : &[Token] -> usize -> bool -> bool @ taken shared, index shared, in_guard shared
it_self : &[Token] -> Vec<Token> ! mut index + mut shown + diverge @ taken shared
it_parts : &[StrPart] -> Vec<StrPart> ! mut index + mut shown + diverge @ parts shared
hides : &[(String, usize, usize, usize)] -> &TokenKind -> usize -> bool @ hidden shared, __vlt_a1 shared, index shared
visible : &[FieldDecl] -> &[(String, usize, usize, usize)] -> usize -> Vec<FieldDecl> @ fields shared, hidden shared, index shared
binder_at : &[Token] -> usize -> &[FieldDecl] -> bool @ taken shared, index shared, fields shared
binders : &[Token] -> usize -> bool -> &[FieldDecl] -> Vec<(usize, usize, usize)> ! mut at + mut in_pattern + mut inner + mut typed + diverge @ taken shared, index shared, starts shared, fields shared
hole_parts : &[StrPart] -> &[FieldDecl] -> Vec<StrPart> ! mut index + mut shown + diverge @ parts shared, fields owned
hole_tokens : &[Token] -> &[FieldDecl] -> Vec<Token> ! mut index + mut shown + diverge @ taken shared, fields owned
match_field : &TokenKind -> &[FieldDecl] -> bool @ __vlt_a0 shared, fields shared
signature_line : &Parser -> bool ! mut i + diverge @ p shared
lower_member : &mut Parser -> &[FieldDecl] -> &[String] -> () ! mut arrows + mut at + mut at_found + mut braces + mut chosen + mut depth + mut head + mut i + mut in_guard + mut in_head + mut in_pattern + mut index + mut inner + mut left + mut marked + mut parens + mut public + mut public_start + mut seen + mut shown + mut sub + mut typed + mut width + diverge @ p shared, fields shared, args shared
