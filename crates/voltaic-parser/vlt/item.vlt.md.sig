# voltaic interface 1.0 — generated, do not edit
edition 4.0
alias_target : &mut Parser -> &Ident -> Result<String, ParseError> ! fail ParseError + diverge @ p shared, spelling shared
const_decl : &mut Parser -> Vec<Trivia> -> usize -> Visibility -> Result<ConstDecl, ParseError> ! fail ParseError + panic @ p shared, leading owned, start owned, visibility owned
value_decl : &mut Parser -> Vec<Trivia> -> usize -> Visibility -> Result<ConstDecl, ParseError> ! fail ParseError + panic @ p shared, leading owned, start owned, visibility owned
binds_a_value : &Parser -> bool ! mut depth + mut n + diverge @ p shared
own_type_class_block : &Parser -> Option<ParseError> ! none + mut last + mut n + mut span + diverge @ p shared
foreign_class_block : &Parser -> bool ! none + mut last + mut n + mut span + diverge @ p shared
constructor_block : &Parser -> bool ! none @ p shared
kinded_arity : &[Token] -> &str -> Option<usize> ! none @ toks shared, name shared
arity_after : &[Token] -> usize -> Option<usize> ! none @ toks shared, at shared
word_of : &Token -> Option<String> ! none @ t shared
class_named : &[Token] -> usize -> &str -> bool @ toks shared, from shared, name shared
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
hash vh1:18e6fb3fbe651c29156e2492a1a92dd16c6c1968545cc0729cbe140d4e506038 alias_target
hash vh1:6ee68364ab93fbff94aa7d649eb17fa2cc202a16d502af9db904ef57b7015e0f const_decl
hash vh1:02b7fe5a267c518c2b55852df71ecba33a88565fe29618cfdc72d473bad61f19 value_decl
hash vh1:09380ee08be8fda73e194fb98719127d14fdce45ac0c06b6b21d06a8e7fb0cb8 binds_a_value
hash vh1:10ea45cb24f1c67b43c5796ee3098332fd2597e82afc1a64faa5fb19b2bbc7e4 own_type_class_block
hash vh1:0e124a7968461c5f317df311f948e6968717c8d9d883fe47dfcf490e9f23ab03 foreign_class_block
hash vh1:7ea24ab00446995944fb1574ad847644ffa5232a1fc0dc20731504fa1685011d declares_an_operator
hash vh1:c70184c6e0c7b60410322c3323da7db8d524d032d811a65a8bfb7519b8150677 extern_block
hash vh1:1d125b77b2505451da2a6150c173d51b82dc83efd8d0301c9f9a30a66e8c0460 import_decl
hash vh1:dcb3858bf4298485f52216ac550c82ee85ed16dcc01fa39c2020b8ce996f6d31 import_path
hash vh1:0e1be88f7c60a1c9f6e181d7dff8cb7e21049cdcdcd1a7953a0dc800fa133575 local_test
hash vh1:8818b8196b64cff6e340ee38721ee88fea38bedc035e3aa359b2433ffa575304 module_decl
hash vh1:11686917fd7f196944352a5e8e6ed0859729eca166d4d2f97cae8e2d8d1583f3 operator_decl
hash vh1:f995d4ead01d298037f7a91d6fa7a863107038da2522f0a81b7c23e2631c3968 pattern_synonym
hash vh1:ab8bee2470c41e43b50b265e7e7b9eecb1539b7e9a000fd8770127a580e63c70 retired_spelling
hash vh1:1db0735af231091e9d7809225649b846585845db055b541db82b25a6b187c045 rewritten
hash vh1:1c9f7db786aab453b2e836589bddafbee91f1a3c775ee8b9809b84697a72da33 starts_a_declaration
hash vh1:cf3924362d53fce756236d632553a2a3c12a2e6b35446ab88d46212d9aff88a6 test_decl
hash vh1:3804c9955191a24e86a70bc5d3c5204c81e2f4940e34548585e85064b2c674f2 type_alias
hash vh1:93b5b3eb3d6d94cd1bcc34498e5825e75c902d0aa59710d4bd4f45a4cb189b29 retired_export
hash vh1:ca539487aa12c2639daff4350934aaa43456256c72a4b98e32a5a9ebbd3ee66b visibility
hash vh1:ef10f8de0790d9bfbf967e3f72bf4d268d214e3a3d3bbc5dc08ce99e898b6355 walk_item_for_tails
