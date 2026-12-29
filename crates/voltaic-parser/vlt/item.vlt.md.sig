# voltaic 2 signature sidecar — generated, do not edit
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
