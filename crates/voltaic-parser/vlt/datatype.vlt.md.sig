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
hash vh1:be010ec6c792f121ca63fb1762422d88c26caaa11ef426f6e787df16a7c44289 constructor
hash vh1:cedcdcfcd16027e92e4a70e34b8e483ec3c45fbab16275c4587737d37e1560d5 trailing_message
hash vh1:59de2551910d3b940f801fcf64cc175288836f5c6dd2e6f6097447f45dcb2473 lowercase_name
hash vh1:22000eb153ae0ddb5d42c53a92b87e2d96777c7c345f2c0987228717a6125628 at_record_block
hash vh1:fbd1fa01e6b020756cd59c82a5418897f29e7177522d04e51bad1082dc75bc8e constructor_fields
hash vh1:887958ae3af6f4d03fa48f4163fd048850b455b50624150d0f330057627417a9 data_decl
hash vh1:01798490c03caf6598d89475aaff9123d9963cb1fb1a4106cbf605d7e9aa40b9 r#deriving
hash vh1:e45eadb96e0a77189cdd305c74e26409da4b695b29fec5b22c830962087083aa error_variant
hash vh1:ef07ed0c5746f762826ce9290c1546d14465ae97ba99cff1d1c3eb84b5d562f3 errors_decl
hash vh1:c02691edf6feed8511e12c0db092f45291603386fe2dd54a85b5a846ff8ae5ed field_decl
hash vh1:b0c2952c002c41d64836eb0a24fe4992af56c1fd2e466a1885224712ca0cf1b7 generalise
hash vh1:f575a35f1a2fe422b5e38a46fa4c9c3a82e715b29dec8b451c463899aa10d52e generalise_data
hash vh1:70100cea16ff05e14d6ed04ec598eb32ac0f3f7dc8880a986479bce143080629 newtype_shape
hash vh1:a3b2934a1085a1e6bfcabebbe3dc294ad332846ca9adcf6422c1844608c2114a retired_template
hash vh1:231c8b851c9814303993116576023368661eb162ac22b5b9b5125428fa30595b vis_width
hash vh1:66bf76927bc10679350a47d90ab992b0e336649efb865167739ca9e3df0d2dc4 split_visibility
hash vh1:1e28dcd4f691f17f57df5c2899348a65a9213a8f137809f991d2b223370ed0fa member_line
hash vh1:4e4269861288305fe2f514c21191e3b7c4cde20a313e7592373631d60c4f7800 upper_name
