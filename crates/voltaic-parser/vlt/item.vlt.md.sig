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
hash vh1:61231cb7b64cda4720be70023150cae3d80c277c43cf73462b239c2c1186d3d2 alias_target
hash vh1:95a759f0e55a3fa59d9da16e836ca692f71d0aaf51f49338cba36ca00d04a6a9 const_decl
hash vh1:31b77f5c25d307347b5eb01156d74391d640df1e24f91c399699f09232fc4cb9 value_decl
hash vh1:09380ee08be8fda73e194fb98719127d14fdce45ac0c06b6b21d06a8e7fb0cb8 binds_a_value
hash vh1:5239ab37e595c725e0c2fd4161b6bd489c0ee07de0a357f6e328993b3d2e153c class_block_line
hash vh1:7ea24ab00446995944fb1574ad847644ffa5232a1fc0dc20731504fa1685011d declares_an_operator
hash vh1:e3dc8c0ed1cfe0e79424a7f404fd831f140894e0b911cb99d50cbd369f034ce4 extern_block
hash vh1:91b98cec39b9d2a5055ed9a7cdd90490e279f9f836eb8969eb6ce97455ea4c95 import_decl
hash vh1:77702557b6f0c96d413c2dcc28ef2beb391e7fcae666ad64b2953c361c5158ec import_path
hash vh1:c3a165e43dcfabfad95f4e0b4df914a5d4dd50904a28830fb254f48c2441373d local_test
hash vh1:6c46a9bfe1dd08f558bc23440c11e396acf7563224106aafa6679c093f3e1df7 module_decl
hash vh1:3c31f3ff3b10072d6f2fcfef3eaa08cbdc4b41500b041d0c76b8d1bfff6283e2 operator_decl
hash vh1:d65bbc9fab8960c336d053cd17be17884f492caa017df9abc7996d810944bd10 pattern_synonym
hash vh1:ab8bee2470c41e43b50b265e7e7b9eecb1539b7e9a000fd8770127a580e63c70 retired_spelling
hash vh1:1db0735af231091e9d7809225649b846585845db055b541db82b25a6b187c045 rewritten
hash vh1:1c9f7db786aab453b2e836589bddafbee91f1a3c775ee8b9809b84697a72da33 starts_a_declaration
hash vh1:ae4ea186e1909d879602dd59507507924cd60f563966ed4e9301c69c81e620db test_decl
hash vh1:13842ce5b4ee176413076e9d55e17e13afbc9440c72e0e19e3db706087190d78 type_alias
hash vh1:93b5b3eb3d6d94cd1bcc34498e5825e75c902d0aa59710d4bd4f45a4cb189b29 retired_export
hash vh1:a92d6c7dc01a46e3b67cee1d7409ad6503196a05e42647c76a74c429d325b8e3 visibility
hash vh1:38e1166c62650406d3521f14f759bdd9e6c50d65372159719440e13b27993202 walk_item_for_tails
