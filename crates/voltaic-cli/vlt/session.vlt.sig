# voltaic 2 signature sidecar — generated, do not edit
scaffold : &str
judgement : Answer -> &str -> String @ it shared, name shared
read : &str -> String -> Option<Answer> ! none @ text shared, row owned
told : Session -> Vec<voltaic_diag::Diagnostic> -> String @ it shared, diagnostics shared
source : Session -> &str -> String @ it shared, expression shared
compile : Session -> &str -> Result<(PathBuf, String), String> ! fail String + io + mut ident @ it shared, expression shared
run_compiler : Session -> &Path -> Result<(PathBuf, Output), String> ! fail String + io @ it shared, vrs shared
evaluate : Session -> &str -> Result<Answer, String> ! fail String + io + mut ident @ it shared, expression shared
define : Session -> &str -> Result<Vec<String>, String> ! fail String + io + mut ident @ it shared, definition owned
bind : Session -> &str -> &str -> Result<Answer, String> ! fail String + io + mut ident @ it shared, name shared, value shared
open : Option<PathBuf> -> Option<Project> -> Result<Session, String> ! fail String + io @ kept shared, project owned
cargo_build : &Path -> &Project -> Result<(PathBuf, Output), String> ! fail String + io @ dir shared, project shared
drop : Session -> () ! io @ it shared
indented : &str -> &str -> &mut String -> () @ text shared, prefix shared, out shared
main_row : &Program -> String @ program shared
hide_value : &mut Program -> () ! mut ident @ program shared
hide_in : &mut FnDecl -> () ! mut ident @ decl shared
hide_in_block : &mut Block -> () ! mut ident @ block shared
hide_binder : &mut Pattern -> () ! mut ident @ pattern shared
judgements : &str -> &str -> Vec<String> @ text shared, written shared
defined_names : &Program -> Vec<String> @ program shared
take : Options -> &[String] -> usize -> Result<usize, String> ! fail String + mut it @ it unique, args shared, i shared
open : Options -> Result<Session, String> ! fail String + io @ it shared
new : Options
VALUE : &str
HIDDEN : &str
REPORT : &str
SHOWN : &str
NEXT : std::sync::atomic::AtomicUsize
Answer.ty field
Answer.debug field
Answer.row field
Answer.judgement method
Answer.read method
Session.definitions field
Session.values field
Session.dir field
Session.owned field
Session.project field
Session.found field
Session.told method
Session.source method
Session.compile method
Session.run_compiler method
Session.evaluate method
Session.define method
Session.bind method
Session.open method
Session.drop method
Options.loads field
Options.session field
Options.project field
Options.standalone field
Options.take method
Options.open method
Options.new method
