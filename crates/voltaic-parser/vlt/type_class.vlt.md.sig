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
hash vh1:6a978b983e095c1b87caa5493231a2c58ad91797489c2f7fafe58fc66e52d3f2 class_body
hash vh1:a892060dc9f8f0fa815ae8c8fbbe4f85e4b50af4290503e7d090ae9f7a1b74e6 class_decl
hash vh1:1367bcae024280b67213308cf71e7c68af85d66de8f7d80c6745bd99eb78d0be class_member
hash vh1:806e3b0dc16c04c62731404cf9cd269a507f095e565c3e1f4e2547db949aa3c7 self_receiver
hash vh1:8660a00748082df64966b64c5f7dc485366ed55281844c1837b42ffbb9c43ede as_method
hash vh1:1ce13bc4daceec9395b400437077149e41d9948d0925635935efe31a16206667 sign_member
hash vh1:f0efb48b57fd58a99d01670dd13101fdbdc12b1245fa0de47f17be0d78e178a9 class_supers
hash vh1:861494aae1429221a19605d050a6e460761d6020115996272c5d9008638fe577 constraints
hash vh1:15a272a65e05c5295d3b35433920930c76feec4ca2621c10f8e2256b1ee04e1a given_clause
hash vh1:bbc9f24e26ffcdcf5dba4c2cb9a4c8ab3d28d979ca0ff05cf0d60f6ab744f870 angle_group
hash vh1:7baa30323b31c6541093a8279207591f5a1a8fb87b781142f78c02ae0cda7571 instance_decl
hash vh1:e9fdc2d83203d73fdba45a685df99a6c9ffbd4bd734637918a62c8d1206dc1e3 instance_body
hash vh1:35f1db6c854977fb3cb0517208d3558cfccde47936f9b32953eafc79560b3cb9 walk_member_for_tails
