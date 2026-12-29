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
wide_constraints : &mut Parser -> Option<Vec<Constraint>> ! none + mut bound + mut depth + mut i + diverge @ p owned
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
hash vh1:97a5e6a55e786a7d1be1f87659bda215874c60437b1a1c90da5ca8f89f8b9d72 class_body
hash vh1:90ffd39ab81a4d4651d57e0199be250c2e4fc814315d7f1aac1e15b154a218ed class_decl
hash vh1:8eab5dbbd27cf538c8534f0e1347b07cab328f2843945a6f488762fd11eea782 class_member
hash vh1:d9915ac55c385a8406d4b65a0dc54e1c8e86965595ece32723554a2606525023 self_receiver
hash vh1:598f37a3c706eb8ce68bc528bd45ff0d35a049840ed0323626bca2a29fba9bec as_method
hash vh1:fe848cca069fe49b4f35f0863a856dc70c0aafc3891dfc985a81aabc741f3dcd sign_member
hash vh1:1673fb5640eb427f80fe8ef422af621d6d4b78985c1475a2be83d75cca995c50 class_supers
hash vh1:8d7374fede2222fc3b27efde07249c94e88b2e20ec81b5d962237c84d413e7dc constraints
hash vh1:6ea436c12415b9cf87887a6ee018dd012f1ddbdcd68f39faf6b5c7f8af1ec652 given_clause
hash vh1:00efb3cbd9fb7e8455a17ffe6df7fa082459945acb9da114b23dafe8ea9a2a27 angle_group
hash vh1:24d13daeaa4fbaf53c889d2dbb75ec3b3b0f090ff1c4155ba6fef7801011c594 instance_decl
hash vh1:b308b0e29983123854a0c9e3d5ec316a7058e4c51b9eb775b72c5b76e8244b2c instance_body
hash vh1:d6b2e78aabb54bea765601ba789557eaee70bd98230c66e0200583c3b257fd80 walk_member_for_tails
