# voltaic interface 1.0 — generated, do not edit
edition 4.0
alias_target : &mut Parser -> &Ident -> Result<String, ParseError> ! fail ParseError + diverge @ p shared, spelling shared
const_decl : &mut Parser -> Vec<Trivia> -> usize -> Visibility -> Result<ConstDecl, ParseError> ! fail ParseError + panic @ p shared, leading owned, start owned, visibility owned
value_decl : &mut Parser -> Vec<Trivia> -> usize -> Visibility -> Result<ConstDecl, ParseError> ! fail ParseError + panic @ p shared, leading owned, start owned, visibility owned
binds_a_value : &Parser -> bool ! mut depth + mut n + diverge @ p shared
class_block_line : &Parser -> bool ! mut last + mut n + mut plain + mut span + diverge @ p shared
class_block_header : &Parser -> Option<(String, Span)> ! none + mut last + mut n + mut plain + mut span + diverge @ p shared
not_a_header : &TokenKind -> bool @ __vlt_a0 shared
header_word : &TokenKind -> bool @ __vlt_a0 shared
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
hash vh1:2e25ff866a435ad40ab681148edcd8135030aa966aa28516976ae292bb487f7e const_decl
hash vh1:8735c13da025c81e50b0dc39bcfd4acb6741f777f51ccb714e1ee407dcdd7f8e value_decl
hash vh1:09380ee08be8fda73e194fb98719127d14fdce45ac0c06b6b21d06a8e7fb0cb8 binds_a_value
hash vh1:5239ab37e595c725e0c2fd4161b6bd489c0ee07de0a357f6e328993b3d2e153c class_block_line
hash vh1:7ea24ab00446995944fb1574ad847644ffa5232a1fc0dc20731504fa1685011d declares_an_operator
hash vh1:f85cbe949911085862efc4894dcb3502ece799c4622fbcd543a63263e3cc800a extern_block
hash vh1:91b98cec39b9d2a5055ed9a7cdd90490e279f9f836eb8969eb6ce97455ea4c95 import_decl
hash vh1:77702557b6f0c96d413c2dcc28ef2beb391e7fcae666ad64b2953c361c5158ec import_path
hash vh1:173c6dd088691a0c7deebfc219e8f3a2135c66c68c2985cf502f715717bf527c local_test
hash vh1:00f204af2850e58d645b9566af4aeadb2dcfc1b2a233fbff40ac3b83a95dac79 module_decl
hash vh1:74e6501656d2623a3dc2fa5855b6b825e6de9adbe5bf4fe93e8e8c6073826508 operator_decl
hash vh1:e6f0272c2cc4d031072b09b17e389d5263b62ce3caff026a97662d6edf00132f pattern_synonym
hash vh1:ab8bee2470c41e43b50b265e7e7b9eecb1539b7e9a000fd8770127a580e63c70 retired_spelling
hash vh1:1db0735af231091e9d7809225649b846585845db055b541db82b25a6b187c045 rewritten
hash vh1:1c9f7db786aab453b2e836589bddafbee91f1a3c775ee8b9809b84697a72da33 starts_a_declaration
hash vh1:96fd4e6e4966017615c88f9e1cfd59a5854c4a38c4eda7f792190d66f4a0d0d0 test_decl
hash vh1:80bc590252c7614a23f7782a0a009922ae38342bec17151ff4e480eada38c1d2 type_alias
hash vh1:93b5b3eb3d6d94cd1bcc34498e5825e75c902d0aa59710d4bd4f45a4cb189b29 retired_export
hash vh1:ca539487aa12c2639daff4350934aaa43456256c72a4b98e32a5a9ebbd3ee66b visibility
hash vh1:ef10f8de0790d9bfbf967e3f72bf4d268d214e3a3d3bbc5dc08ce99e898b6355 walk_item_for_tails
