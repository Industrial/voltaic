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
instance Drop Session
hash vh1:532c7ebd787f2c2e32f649049cb9471288d05774c3faed94587a3dda470d3816 VALUE
hash vh1:e29adedd322341b947fbaaa18efa74016e43c2688ac2bd10dd10be3f84025cbf HIDDEN
hash vh1:809a0a5959f38d485dea32d14958f2edb2e535e829175965e629a07574121e9f REPORT
hash vh1:b86a099d96ffd2a26ac4acf45e25c8911f7190cbaacce2ec8644b4cbe41d94eb SHOWN
hash vh1:69ebb08d62ab7cbfea6c294d92ce8dbaff508c7f91fc6f7236ee6b71b28c81f3 scaffold
hash vh1:0ba0e44d0abe1de5296e4fb165857e506383d22f0402ffcd3cb27ca30b1425d2 Answer
hash vh1:42fe59d87ff8729c645245e0695302f1e5ec599249090a0aaa51684b836ca5e6 Answer::judgement
hash vh1:a11237c7d60de706582554b53790640d2849ffc96cba33f20f4349c0a6b13da7 Answer::read
hash vh1:2886933a8e73d70e16b8dd262be867843eeac6f2bec06e2d49f4e15653fb92ec Session
hash vh1:6db88d692119215250ccbdc4074bc071e7667fb0cd8fa5d60ded4f578cb89091 Session::told
hash vh1:4eb77bb62b0ff12dba11a00e271fc827bf6c7ca400898f2bb2173c191217dc85 Session::source
hash vh1:2efce92a5847ca77c313da86729aabccd8932cd31f4b8e2cc87a8537b371745b Session::compile
hash vh1:db20b4cecbd93918cc015d03c7d4636a86bff26d38dc36c1ee124dc9ea3fe3fc Session::run_compiler
hash vh1:379251f17c5ff79f95e31a945e8430c3b7db0da4ca7832a1a87f0733eb30026a Session::evaluate
hash vh1:1841d74ee87af61db4a587eb4b8bb1ae8bcad4e7fc3435db78ecc611035104e9 Session::define
hash vh1:9aa8197d9274e2b5266e0c19dfe3fd77331d4d147783732d3fb13ea62a130638 Session::bind
hash vh1:5e3d82ad75599bf2a59d5ae403c8cfb331345b8ced1009988a16b1d6efeec3b7 Session::open
hash vh1:f2cfa98d184b617a1c6082960c60a5277f9f4486cf206cfada34a2d5f14cbea3 NEXT
hash vh1:442bd5088b012b20ca349ab1b1d453d35782570e1ce49b551cf622b1c91d19d4 Options
hash vh1:64aa5335cce0583268fe76b81b886ff0dfef41aeff47e5ab92519527c5b98f83 Options::take
hash vh1:98454f57e4e37c51482d231493828fd2d949f5bc59e7f42dd616c1e1932c3bc5 Options::open
hash vh1:03cc94c88321480e0ef2559e63734815df6630f9758d872b593c90a18cc88de1 Options::new
