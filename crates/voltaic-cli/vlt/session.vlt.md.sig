# voltaic interface 1.0 — generated, do not edit
edition 4.0
scaffold : &str
judgement : Answer -> &str -> String @ it shared, name shared
read : &str -> String -> Option<Answer> ! none @ text shared, row owned
told : Session -> Vec<voltaic_diag::Diagnostic> -> String @ it shared, diagnostics shared
source : Session -> &str -> String @ it shared, expression shared
compile : Session -> &str -> Result<(PathBuf, String), String> ! fail String + io + mut ident @ it shared, expression shared
run_compiler : Session -> &Path -> Result<(PathBuf, Output), String> ! fail String + io @ it shared, vrs shared
evaluate : Session -> &str -> Result<Answer, String> ! fail String + io + mut ident @ it shared, expression shared
define : Session -> &str -> Result<Vec<String>, String> ! fail String + io + mut ident @ it unique, definition owned
bind : Session -> &str -> &str -> Result<Answer, String> ! fail String + io + mut ident @ it unique, name shared, value shared
open : Option<PathBuf> -> Option<Project> -> Result<Session, String> ! fail String + io @ kept shared, project owned
cargo_build : &Path -> &Project -> Result<(PathBuf, Output), String> ! fail String + io @ dir shared, project shared
drop : Session -> () ! io @ it unique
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
instance Drop Session
hash vh1:8bd6e3cf43800c841d2e7f66d9113a8b84f94e00c5ddc35db76da7fceeebeb40 VALUE
hash vh1:b82ae28c93a827e13f36cac138b81ece0ccec620ff9f1edc316ace16594b4ac1 HIDDEN
hash vh1:865db680cd92e554bca115825f8cd12c97ec8f311cdafcd907f782a068dc8ed5 REPORT
hash vh1:c30fd0fbad19fe0f8b359503d9e2a00a35915eb06218169f40f3358515ffaa8a SHOWN
hash vh1:69ebb08d62ab7cbfea6c294d92ce8dbaff508c7f91fc6f7236ee6b71b28c81f3 scaffold
hash vh1:0ba0e44d0abe1de5296e4fb165857e506383d22f0402ffcd3cb27ca30b1425d2 Answer
hash vh1:42fe59d87ff8729c645245e0695302f1e5ec599249090a0aaa51684b836ca5e6 Answer::judgement
hash vh1:2611719e734f1628b8a611d08271380f8a9a97864cf788794dbd10f4fd0de769 Answer::read
hash vh1:2886933a8e73d70e16b8dd262be867843eeac6f2bec06e2d49f4e15653fb92ec Session
hash vh1:6db88d692119215250ccbdc4074bc071e7667fb0cd8fa5d60ded4f578cb89091 Session::told
hash vh1:a59bc4dc66f1cbe5eb22d98e6b7c44ac18bd2063fb7d4d63e5dada03974a6a54 Session::source
hash vh1:9703e4f104bebe072928299afd7ea3c7a64d6ebfca1f1743d7f2fdf27e3360b1 Session::compile
hash vh1:fe42224cedae9f1e37d54d6475b9f5049b38f58c00a091872697fc37ae04b9ec Session::run_compiler
hash vh1:9cd9e608c48a840cce9fd45801595a8f54e5a1ff33c494673deaabc00db3ab48 Session::evaluate
hash vh1:1ff4eac58996f00e476f45c5264609500e868514bde520b9226d14b6cfb9e320 Session::define
hash vh1:716b71d690f24cbae8c0bf36c62de221fd5d70191246df0a9ec41c06bbc466c3 Session::bind
hash vh1:ca94e33172da6b8856ceddb9529a2d97a1095949f689443881975cc95c02bc40 Session::open
hash vh1:442bd5088b012b20ca349ab1b1d453d35782570e1ce49b551cf622b1c91d19d4 Options
hash vh1:eabb50b42485c56a0d3384292e769c0ee863d751d39f470acad3450fe42f1e7e Options::take
hash vh1:038ba1e8808970ada7c87582dbea107434b47887cbfe05e7cf328758ea4fdcb9 Options::open
hash vh1:03cc94c88321480e0ef2559e63734815df6630f9758d872b593c90a18cc88de1 Options::new
