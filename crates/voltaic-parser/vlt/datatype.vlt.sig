# voltaic 2 signature sidecar — generated, do not edit
constructor : &mut Parser -> Vec<voltaic_lexer::Trivia> -> Result<Constructor, ParseError> ! fail ParseError + mut depth + mut i + mut in_head + mut index + mut marked + mut sub + panic @ p shared, leading owned
trailing_message : &mut Parser -> Result<Option<String>, ParseError> ! fail ParseError @ p shared
lowercase_name : &TokenKind -> bool @ __vlt_a0 shared
at_record_block : &Parser -> bool @ p shared
constructor_fields : &mut Parser -> Result<(ConstructorFields, Vec<Visibility>), ParseError> ! fail ParseError + mut depth + mut i + mut in_head + mut index + mut marked + mut sub + panic @ p shared
data_decl : &mut Parser -> Vec<Trivia> -> usize -> Visibility -> Result<DataDecl, ParseError> ! fail ParseError + mut ? + mut d + mut depth + mut derives + mut i + mut in_head + mut index + mut marked + mut name + mut p + mut sub + panic @ p unique, leading owned, start owned, visibility owned
refuse_braced_data : &mut Parser -> () @ p shared
refuse_deriving : &mut Parser -> () @ p shared
r#deriving : &mut Parser -> Result<Vec<Ident>, ParseError> ! fail ParseError + mut name + panic @ p shared
error_variant : &mut Parser -> Result<ErrorVariant, ParseError> ! fail ParseError + panic @ p shared
errors_decl : &mut Parser -> Vec<Trivia> -> usize -> Visibility -> Result<ErrorsDecl, ParseError> ! fail ParseError + panic @ p shared, leading owned, start owned, visibility owned
field_decl : &mut Parser -> Result<FieldDecl, ParseError> ! fail ParseError @ p shared
generalise : &mut Signature -> &[Constraint] -> &[String] -> () ! mut ret + mut sig + mut ty @ sig unique, constraints shared, reserved shared
generalise_data : &mut DataDecl -> () ! mut ? + mut d @ d unique
newtype_shape : &DataDecl -> Result<(), ParseError> ! fail ParseError @ decl shared
retired_template : &mut Parser -> ParseError ! mut depth @ p shared
member_line : &Parser -> bool ! mut i @ p shared
take_member : &mut Parser -> Vec<Token> ! mut depth @ p shared
synthetic : TokenKind -> Span -> bool -> Token @ kind owned, span owned, ws_before owned
member_tokens : &[Token] -> &str -> &[FieldDecl] -> Result<Vec<Token>, ParseError> ! fail ParseError + mut in_head + mut index @ taken shared, owner shared, fields shared
match_field : &TokenKind -> &[FieldDecl] -> bool @ __vlt_a0 shared, fields shared
lower_member : &mut Parser -> &[FieldDecl] -> () ! mut depth + mut in_head + mut index + mut marked + mut sub @ p shared, fields shared
