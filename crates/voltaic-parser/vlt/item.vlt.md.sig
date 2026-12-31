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
hash vh1:ef64396360b9693741e37c2d0a5cceba1c7c0e6b711692a8a24ea25c9a5e9a25 const_decl
hash vh1:0b5eff4d8fe251e6e4e528ece2050360b4971b18fe470be4986b38802181ec3a value_decl
hash vh1:09380ee08be8fda73e194fb98719127d14fdce45ac0c06b6b21d06a8e7fb0cb8 binds_a_value
hash vh1:6bef27faecba6438b7faec0ad8d04f6fc4dfa5292990de939c56677a56971e3e own_type_class_block
hash vh1:48332ebaee7db1623b4ec0859aa9575a066e443a56e93e28e5b6ebd203d52fd3 foreign_class_block
hash vh1:7ea24ab00446995944fb1574ad847644ffa5232a1fc0dc20731504fa1685011d declares_an_operator
hash vh1:f85cbe949911085862efc4894dcb3502ece799c4622fbcd543a63263e3cc800a extern_block
hash vh1:91b98cec39b9d2a5055ed9a7cdd90490e279f9f836eb8969eb6ce97455ea4c95 import_decl
hash vh1:77702557b6f0c96d413c2dcc28ef2beb391e7fcae666ad64b2953c361c5158ec import_path
hash vh1:468cff08dfb5b93e4d570c57e1d3741cfd810ed92c835b2d49e4bbbad717fd39 local_test
hash vh1:5fb893e4353f287a3ed3db8b2b600767714a71329dfe79644d2f253b94c75140 module_decl
hash vh1:74e6501656d2623a3dc2fa5855b6b825e6de9adbe5bf4fe93e8e8c6073826508 operator_decl
hash vh1:e6f0272c2cc4d031072b09b17e389d5263b62ce3caff026a97662d6edf00132f pattern_synonym
hash vh1:ab8bee2470c41e43b50b265e7e7b9eecb1539b7e9a000fd8770127a580e63c70 retired_spelling
hash vh1:1db0735af231091e9d7809225649b846585845db055b541db82b25a6b187c045 rewritten
hash vh1:1c9f7db786aab453b2e836589bddafbee91f1a3c775ee8b9809b84697a72da33 starts_a_declaration
hash vh1:5771bb75cc68f6a7fb08d289f3fca644ac7f9de214ec4b6efaf95e0b1ed7ca6d test_decl
hash vh1:80bc590252c7614a23f7782a0a009922ae38342bec17151ff4e480eada38c1d2 type_alias
hash vh1:93b5b3eb3d6d94cd1bcc34498e5825e75c902d0aa59710d4bd4f45a4cb189b29 retired_export
hash vh1:ca539487aa12c2639daff4350934aaa43456256c72a4b98e32a5a9ebbd3ee66b visibility
hash vh1:ef10f8de0790d9bfbf967e3f72bf4d268d214e3a3d3bbc5dc08ce99e898b6355 walk_item_for_tails
