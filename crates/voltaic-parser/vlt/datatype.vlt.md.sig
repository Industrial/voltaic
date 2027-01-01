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
hash vh1:aef803143044e680c0774d190a784b7121a88b12348ebb51ae61d2ab8bcf753f constructor
hash vh1:cedcdcfcd16027e92e4a70e34b8e483ec3c45fbab16275c4587737d37e1560d5 trailing_message
hash vh1:59de2551910d3b940f801fcf64cc175288836f5c6dd2e6f6097447f45dcb2473 lowercase_name
hash vh1:22000eb153ae0ddb5d42c53a92b87e2d96777c7c345f2c0987228717a6125628 at_record_block
hash vh1:4afc242f5a59e452857b8711749aca1b1bb2c21657f8aa2d61c65945d649c780 constructor_fields
hash vh1:787c9acaaa7f4c24bdfd2f0f43ec7f4528e19abeaacd074bd1bd3a2695b0e5c9 data_decl
hash vh1:7b2ce0bf4a33901d4d4d807f3dae147c0bb9b02e2a4a1a4a5f7be676efc8e5b2 r#deriving
hash vh1:3d5f9b9ea5ba215d1f9df05d3478e0f6cf83fcb612917264bc7e68cb62a2286b error_variant
hash vh1:206319fefa23313233b40f1dca004197b71f34012be00f90694b8b0f8ae60e60 errors_decl
hash vh1:4d3919be16bb1bd3c20e67e58d731cc6d5cd9bdab25c2923120b0eacaede4540 field_decl
hash vh1:0be86601e3088d4494b38771e3184f882bb79d044fd4ea373e3a4afc5339b5a2 generalise
hash vh1:617410a9652f22305642c3ca5662b953fdff7d8d207e04aac1502fc5459df001 generalise_data
hash vh1:70100cea16ff05e14d6ed04ec598eb32ac0f3f7dc8880a986479bce143080629 newtype_shape
hash vh1:a3b2934a1085a1e6bfcabebbe3dc294ad332846ca9adcf6422c1844608c2114a retired_template
hash vh1:231c8b851c9814303993116576023368661eb162ac22b5b9b5125428fa30595b vis_width
hash vh1:385a2eaf724ad9bde867cb9958a39908b26a0e5a5435ff2bdbad825a5eef9ec4 split_visibility
hash vh1:1e28dcd4f691f17f57df5c2899348a65a9213a8f137809f991d2b223370ed0fa member_line
hash vh1:4e4269861288305fe2f514c21191e3b7c4cde20a313e7592373631d60c4f7800 upper_name
