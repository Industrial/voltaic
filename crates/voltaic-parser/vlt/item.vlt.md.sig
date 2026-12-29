# voltaic interface 1.0 — generated, do not edit
edition 4.0
alias_target : &mut Parser -> &Ident -> Result<String, ParseError> ! fail ParseError + diverge @ p shared, spelling shared
const_decl : &mut Parser -> Vec<Trivia> -> usize -> Visibility -> Result<ConstDecl, ParseError> ! fail ParseError + panic @ p shared, leading owned, start owned, visibility owned
value_decl : &mut Parser -> Vec<Trivia> -> usize -> Visibility -> Result<ConstDecl, ParseError> ! fail ParseError + panic @ p shared, leading owned, start owned, visibility owned
binds_a_value : &Parser -> bool ! mut depth + mut n + diverge @ p shared
own_type_class_block : &Parser -> Option<ParseError> ! none + mut last + mut n + mut span + diverge @ p shared
foreign_class_block : &Parser -> bool ! mut last + mut n + mut span + diverge @ p shared
class_block_header : &Parser -> Option<(String, Span)> ! none + mut last + mut n + mut span + diverge @ p shared
not_a_header : &TokenKind -> bool @ __vlt_a0 shared
capitalised : &TokenKind -> Option<String> ! none @ kind shared
starts_a_signature : &Parser -> bool @ p shared
ends_the_line : &TokenKind -> bool @ __vlt_a0 shared
opens : &TokenKind -> bool @ __vlt_a0 shared
closes : &TokenKind -> bool @ __vlt_a0 shared
declares_an_operator : &Parser -> bool @ p shared
extern_block : &mut Parser -> Vec<Trivia> -> usize -> Result<ExternBlock, ParseError> ! fail ParseError + panic + diverge @ p shared, leading owned, start owned
import_decl : &mut Parser -> Vec<Trivia> -> usize -> Visibility -> Result<ImportDecl, ParseError> ! fail ParseError + mut depth + panic + diverge @ p shared, leading owned, start owned, visibility owned
import_path : &mut Parser -> Result<String, ParseError> ! fail ParseError + mut depth + diverge @ p shared
local_test : &mut Parser -> Result<(), ParseError> ! fail ParseError + panic @ p shared
module_decl : &mut Parser -> Vec<Trivia> -> usize -> Visibility -> Result<ModuleDecl, ParseError> ! fail ParseError + panic @ p shared, leading owned, start owned, visibility owned
operator_decl : &mut Parser -> Vec<Trivia> -> usize -> Result<OperatorDecl, ParseError> ! fail ParseError + panic + diverge @ p shared, leading owned, start owned
pattern_synonym : &mut Parser -> Vec<Trivia> -> usize -> Result<PatternSynonym, ParseError> ! fail ParseError + panic + diverge @ p shared, leading owned, start owned
retired_spelling : &Ident -> Option<ParseError> ! none @ name shared
rewritten : &str -> &str -> &str -> String @ text shared, var shared, subject shared
starts_a_declaration : &Parser -> bool @ p shared
test_decl : &mut Parser -> Vec<Trivia> -> usize -> Result<TestDecl, ParseError> ! fail ParseError + panic @ p shared, leading owned, start owned
type_alias : &mut Parser -> Vec<Trivia> -> usize -> Visibility -> Result<TypeAlias, ParseError> ! fail ParseError + panic + diverge @ p shared, leading owned, start owned, visibility owned
synonym_params : &mut Parser -> Option<String> ! none + diverge @ p shared
retired_export : &Parser -> ParseError @ p shared
visibility : &mut Parser -> Result<Visibility, ParseError> ! fail ParseError + panic + diverge @ p shared
walk_item_for_tails : &Item -> &mut Vec<ParseError> -> () ! diverge @ item shared, problems shared
hash vh1:6ad4ed436f32ef456085b93066e59c1ec4d901f03cbd3eb4c51821dba2d29c32 alias_target
hash vh1:77d6ff9cea9604af1318fca17e36370ef28899343f88100f386525b5408deef6 const_decl
hash vh1:8498714ebcd1e5358336b568b32532556f4465ddc3dfcb6587ae7ed6b2024a06 value_decl
hash vh1:1a896cc1513081c119eb42bc0b05e318567da7da66d19ced81c6e31e4242bf1a binds_a_value
hash vh1:e58fc0f49254eccc082c598d5ab32ce5f5e79e85edd954ebfd641e8e3e98d7aa own_type_class_block
hash vh1:ff21f9730bf79be20b04d407843900cbe92e0e34562fc509b0ef4b77c23fb1b9 foreign_class_block
hash vh1:14944d5d784ee892bd06e5cad3e3c9875fb3ed884f0012e71169e29ea31ac1b3 declares_an_operator
hash vh1:ae2f7e4d0ac7a7090805affe5ab7698a8b9b9705371da552c5ebb92d8564955e extern_block
hash vh1:52b9106d6d0d99a74a5ff8aa9b22c85e5b707baa73a4c946cea2a54b1a6c4ce4 import_decl
hash vh1:2e4a79359e8b3256f4a80350b0eaec83a6551a1d323ec274c15effd30d908109 import_path
hash vh1:756a4898d9c28ce8feab2d523dd46b3b1dddb70d0bdcffdb5384af5fe198227f local_test
hash vh1:b5f2b8970093bcbc8d4e4ede0a8e837a8fc00cd6fca2f17c88867572fed7c1bb module_decl
hash vh1:2d2b9e881f2ad1326ef98c7c1b84e324fde1665243159c718bafb463186663ec operator_decl
hash vh1:8e48838d070280f33d48a61e8bed2fa251a6f9b8ea94a5d0d766347871a2688e pattern_synonym
hash vh1:e2387ffd3208e5121cab75c80ec0f0ece62a521317f56e903eff3e3fc80ec4e3 retired_spelling
hash vh1:cf37768bca7fb961a8724e3b311f698334e911729dd74743ef90a32a529a9c32 rewritten
hash vh1:44cd301c75f5b945d9076f00fa218c36e0b9ee02e54be95fcc2d9d2b8920943f starts_a_declaration
hash vh1:0cc1ae15326ed855c8afa9845aee740e41e90fc8258be1ed1d2b0983b79e3634 test_decl
hash vh1:70d7aeefe077072552ed761a25c782c5a2125f027cfbed557e3d303c45e3bfb4 type_alias
hash vh1:22a44eb855bbde4432026a04c708da1412ad6bea06d648b6ee65898a1e400461 retired_export
hash vh1:bf09263430ba5979177990ea65e52c166421a7cbb63c75ee7a1a5b4d660095de visibility
hash vh1:007c41e6d881f4d797c1ca70611372dc3d6ef690c79710184d792ee9dd3190e9 walk_item_for_tails
