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
hash vh1:5d6dac52956cde75d286fc0a75807aae62d927f469296277b561a5fead8e2f73 class_body
hash vh1:1fd30d16fab05ff5ecd8049bfbd37ce3e11770ec6b7f55911216638fce95524f class_decl
hash vh1:169d20734cb57e290c2ead6e73038d24af90fb705f4c03714a29923993ed8861 class_member
hash vh1:806e3b0dc16c04c62731404cf9cd269a507f095e565c3e1f4e2547db949aa3c7 self_receiver
hash vh1:8660a00748082df64966b64c5f7dc485366ed55281844c1837b42ffbb9c43ede as_method
hash vh1:1ce13bc4daceec9395b400437077149e41d9948d0925635935efe31a16206667 sign_member
hash vh1:a60d9c40e186d05ffc09fada305704b882f81074e58907253c2132e72793f0e4 class_supers
hash vh1:861494aae1429221a19605d050a6e460761d6020115996272c5d9008638fe577 constraints
hash vh1:20eb8d05a9ffcfc94848e97d47f179ad44640a1e3406200a6de87ef3ba3dd7ae given_clause
hash vh1:c07d20604129589f0dc804de5e84cd1c8f569da7231637d2f672bdffba5172a1 angle_group
hash vh1:a03c3bad351cc68b0334d090dfcf83f75c01c7b0a8a3fd644c7f6eb7dabbd8a1 instance_decl
hash vh1:fe92780957a89a33d21629330d90738e8d8534dacbdd507496a46d566e1ddc68 instance_body
hash vh1:35f1db6c854977fb3cb0517208d3558cfccde47936f9b32953eafc79560b3cb9 walk_member_for_tails
