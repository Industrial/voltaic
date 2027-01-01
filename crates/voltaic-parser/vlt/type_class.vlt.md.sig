# voltaic interface 1.0 — generated, do not edit
edition 4.0
class_body : &mut Parser -> &MethodContext -> Result<(Vec<ClassMember>, Vec<(String, SignatureHead)>), ParseError> ! fail ParseError + mut decl + mut depth + mut inferred + mut ty + panic + diverge @ p shared, ctx shared
class_decl : &mut Parser -> Vec<Trivia> -> usize -> Visibility -> Result<ClassDecl, ParseError> ! fail ParseError + mut decl + mut depth + mut inferred + mut ty + panic + diverge @ p shared, leading owned, start owned, visibility owned
class_member : &mut Parser -> &MethodContext -> Result<(ClassMember, Option<(String, SignatureHead)>), ParseError> ! fail ParseError + mut decl + mut depth + mut inferred + mut ty + panic + diverge @ p shared, ctx shared
self_receiver : &mut SignatureHead -> () ! mut ty @ sig shared
as_method : &mut voltaic_ast::Signature -> () @ sig shared
sign_member : &SignatureHead -> &TypeApp -> &mut FnDecl -> bool ! mut decl @ head shared, target shared, decl unique
class_supers : &mut Parser -> Result<Vec<Ident>, ParseError> ! fail ParseError + diverge @ p shared
constraints : &mut Parser -> Result<Vec<Constraint>, ParseError> ! fail ParseError + mut bound + mut depth + mut found + mut i + mut scanning + diverge @ p owned
wide_constraints : &mut Parser -> Option<Vec<Constraint>> ! none + mut bound + mut depth + mut i + diverge @ p shared
rewound : &mut Parser -> usize -> Option<Vec<Constraint>> ! none @ p shared, mark shared
closes_before_the_arrow : &Parser -> bool ! mut depth + mut i + diverge @ p shared
entry_constraint : &[Token] -> Option<Constraint> ! none + mut bound @ toks shared
with_const_lengths : &mut Parser -> usize -> Vec<Constraint> -> Vec<Constraint> ! mut found + mut i + diverge @ p shared, mark shared, found owned
all_caps : &TokenKind -> bool @ __vlt_a0 shared
declared_value : &mut Parser -> &str -> bool ! mut found + mut i + diverge @ p shared, name shared
chained_bounds : &mut Parser -> &[Constraint] -> voltaic_lexer::Span -> ParseError ! diverge @ p shared, first shared, second owned
given_clause : &mut Parser -> Result<Option<String>, ParseError> ! fail ParseError + mut depth + diverge @ p shared
angle_group : &mut Parser -> Option<String> ! none + mut depth + diverge @ p shared
instance_decl : &mut Parser -> Vec<Trivia> -> usize -> Result<InstanceDecl, ParseError> ! fail ParseError + mut bound + mut decl + mut depth + mut found + mut i + mut inferred + mut scanning + mut ty + panic + diverge @ p shared, leading shared, start shared
instance_body : &mut Parser -> Vec<Trivia> -> usize -> Result<InstanceDecl, ParseError> ! fail ParseError + mut bound + mut decl + mut depth + mut found + mut i + mut inferred + mut scanning + mut ty + panic + diverge @ p owned, leading owned, start owned
walk_member_for_tails : &ClassMember -> &mut Vec<ParseError> -> () @ member shared, problems shared
hash vh1:038f347feb48851724d116eb8890299cb256fbbff1d44b5baf80e2b6e04ecfb5 ClassBody
hash vh1:38eeb8bb90776b5e7bfb440017d870134072da8af8366bc8e050a64e9b13a259 class_body
hash vh1:39c2937fac3b9ecf5029bea69e26048f44b445dfaeca9baf288a1d6f0403097f class_decl
hash vh1:e5fa076a0ff2d4e8ec88994886f1c9dc033aeb2d641db7d8ef52e3191696782f class_member
hash vh1:806e3b0dc16c04c62731404cf9cd269a507f095e565c3e1f4e2547db949aa3c7 self_receiver
hash vh1:8660a00748082df64966b64c5f7dc485366ed55281844c1837b42ffbb9c43ede as_method
hash vh1:7c6dfeaf74e293a0fbd4be0ca657b9585d5bdaa440ed80c17952386a8266c2e4 sign_member
hash vh1:f0efb48b57fd58a99d01670dd13101fdbdc12b1245fa0de47f17be0d78e178a9 class_supers
hash vh1:8a5a66475c00a1200b1e205d98d2bb114b7df2c1f52fcf542fa16387eb1a4e44 constraints
hash vh1:15a272a65e05c5295d3b35433920930c76feec4ca2621c10f8e2256b1ee04e1a given_clause
hash vh1:bbc9f24e26ffcdcf5dba4c2cb9a4c8ab3d28d979ca0ff05cf0d60f6ab744f870 angle_group
hash vh1:b08551d00a3e45b2a52fd5d775419270315a383d39dd07838248f18ca620921c instance_decl
hash vh1:9c6f608d47b33b9c16e2caf26c4aaf5d43c110d1f16bdc6f151b159778cbd9c3 instance_body
hash vh1:6ab90c4302cba9956156e7a1f3ef7ccc3ebf23cf7308aab337a6c5ea597a4db7 walk_member_for_tails
