# voltaic interface 1.0 — generated, do not edit
edition 4.0
constructor : &mut Parser -> Vec<voltaic_lexer::Trivia> -> Result<Constructor, ParseError> ! fail ParseError + mut i + panic + diverge @ p shared, leading owned
at_from : &Parser -> bool @ p shared
from_shape : &mut Parser -> &Ident -> &ConstructorFields -> () @ p shared, name shared, fields shared
trailing_message : &mut Parser -> Result<Option<String>, ParseError> ! fail ParseError @ p shared
lowercase_name : &TokenKind -> bool @ __vlt_a0 shared
header_params : &ConstructorFields -> Option<Vec<Ident>> ! none @ __vlt_a0 shared
at_record_block : &Parser -> bool @ p shared
constructor_fields : &mut Parser -> Result<(ConstructorFields, Vec<Visibility>), ParseError> ! fail ParseError + mut i + panic + diverge @ p shared
data_decl : &mut Parser -> Vec<Trivia> -> usize -> Visibility -> Result<DataDecl, ParseError> ! fail ParseError + mut ? + mut d + mut decl + mut depth + mut derives + mut i + mut name + mut p + mut params + mut range + mut refinement + panic + diverge @ p unique, leading owned, start owned, visibility owned
promises_transparent : &DataDecl -> bool @ d shared
one_field : &ConstructorFields -> bool @ __vlt_a0 shared
refuse_braced_data : &mut Parser -> () @ p shared
refuse_deriving : &mut Parser -> () @ p shared
r#deriving : &mut Parser -> Result<Vec<Ident>, ParseError> ! fail ParseError + mut name + panic + diverge @ p shared
error_variant : &mut Parser -> Result<ErrorVariant, ParseError> ! fail ParseError + panic + diverge @ p shared
errors_decl : &mut Parser -> Vec<Trivia> -> usize -> Visibility -> Result<ErrorsDecl, ParseError> ! fail ParseError + panic + diverge @ p shared, leading owned, start owned, visibility owned
field_decl : &mut Parser -> Result<FieldDecl, ParseError> ! fail ParseError @ p shared
generalise : &mut Signature -> &[Constraint] -> &[String] -> () ! mut ? + mut depth + mut out + mut piece + mut prev + mut ret + mut sig + mut ty @ sig unique, constraints shared, reserved shared
predicate_text : &str -> &[String] -> String ! mut depth + mut out + mut piece + mut prev @ text shared, vars shared
split_top_level : &str -> Vec<String> ! mut depth + mut piece + mut prev @ text shared
arrow_bound : &str -> String ! mut depth + mut i + diverge @ piece shared
generalise_data : &mut DataDecl -> () ! mut ? + mut d @ d unique
newtype_shape : &DataDecl -> Result<(), ParseError> ! fail ParseError @ decl shared
retired_template : &mut Parser -> ParseError ! mut depth + diverge @ p shared
vis_width : &Parser -> usize ! mut i + diverge @ p shared
split_visibility : &mut Vec<Token> -> Option<(Visibility, usize)> ! none + mut i + mut width + diverge @ toks shared
member_line : &Parser -> bool ! mut i + diverge @ p shared
upper_name : &TokenKind -> bool @ __vlt_a0 shared
hash vh1:fce19f1eb736cb437f9c498d95d649438aa15907eebb443fecc042a3410f9c7e constructor
hash vh1:0430cef4f2acb66a7591017556ccff983fb140f003569f0b5834810d55564128 trailing_message
hash vh1:59de2551910d3b940f801fcf64cc175288836f5c6dd2e6f6097447f45dcb2473 lowercase_name
hash vh1:f0906d73d56767fe70c94e24f72dd1ce9aefcf9726ee2f278ce47f1c89151578 at_record_block
hash vh1:628029e62f6a9368a5c362ca7549eb9ccb91282664cb7d8290dd3a5cefffa542 constructor_fields
hash vh1:36d89fc6a1c39d898096600051cf693c18dfc9e825f0b552884b6a00887bb500 data_decl
hash vh1:f5cee60339800c6053ac336b5a806bc95c33f76874a14a4eb95e1def7b936308 r#deriving
hash vh1:f2b6d54a8645de53ffd28192df09e1a261c7ef6f0576d98b894b498db412c429 error_variant
hash vh1:1757e1bd7b3a89dc41a7c39fc18b0e8783555b4cb07f047a702015a45f8c5882 errors_decl
hash vh1:dc8e776f018030276fdd5476889555233bdafb4a672ae308a149a93809d21f20 field_decl
hash vh1:850267fda34d951427d903a85b9f0276f0d93e1281a3efe515810c883ae50896 generalise
hash vh1:f9ecd18a6b13e45b8cd8e2a97b789c4989ce70c4fc37c2442b0c02791d051ac2 generalise_data
hash vh1:1e209d9e4360c2a50ce5de290290b1ba48aade84f16619ba1afe653bafdd3eda newtype_shape
hash vh1:b3b83ce8f90d983b6b4ec9844fac910d805a151897787ef2f156b648ac62b0f2 retired_template
hash vh1:ff08332b3981b8325aad77067127025b21b8e02a01ddfe35525c7f5115479b94 vis_width
hash vh1:b78a53ecfa6432c4e891f6b3bd7b2f3bbddc3f974681f122dd3fc0867b78fea3 split_visibility
hash vh1:568ffd3707edbc68939a4af93210cacb345fa773fde45454ec0eca286b83fb28 member_line
hash vh1:4e4269861288305fe2f514c21191e3b7c4cde20a313e7592373631d60c4f7800 upper_name
