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
hash vh1:532c7ebd787f2c2e32f649049cb9471288d05774c3faed94587a3dda470d3816 VALUE
hash vh1:e29adedd322341b947fbaaa18efa74016e43c2688ac2bd10dd10be3f84025cbf HIDDEN
hash vh1:809a0a5959f38d485dea32d14958f2edb2e535e829175965e629a07574121e9f REPORT
hash vh1:b86a099d96ffd2a26ac4acf45e25c8911f7190cbaacce2ec8644b4cbe41d94eb SHOWN
hash vh1:69ebb08d62ab7cbfea6c294d92ce8dbaff508c7f91fc6f7236ee6b71b28c81f3 scaffold
hash vh1:0ba0e44d0abe1de5296e4fb165857e506383d22f0402ffcd3cb27ca30b1425d2 Answer
hash vh1:42fe59d87ff8729c645245e0695302f1e5ec599249090a0aaa51684b836ca5e6 Answer::judgement
hash vh1:2611719e734f1628b8a611d08271380f8a9a97864cf788794dbd10f4fd0de769 Answer::read
hash vh1:2886933a8e73d70e16b8dd262be867843eeac6f2bec06e2d49f4e15653fb92ec Session
hash vh1:6db88d692119215250ccbdc4074bc071e7667fb0cd8fa5d60ded4f578cb89091 Session::told
hash vh1:61f8b5715f27e221aaf7b7e2fe77314f5b244c4aa8778c0fb68b9e2d021b9055 Session::source
hash vh1:5448ffe9d95627f23e0044cb9cb641c9bb419de40b3b91861dfe50268cf6a23f Session::compile
hash vh1:f034b5520a382096494d49b5f15e75bdb79393f0996c4f7e101e94cdaf9924b7 Session::run_compiler
hash vh1:1db4938d58e2eaac4af62c30e9d1b482dffdeae103a2e6bdca3f983dce547370 Session::evaluate
hash vh1:c15519455ac8fa2e3991a3ea686299dd20773315dd81cbc8b50463f8c2daba18 Session::define
hash vh1:50b14f44c533e11a9101b06cc04d6f087374585fb7e2c99c7a318b4f49245921 Session::bind
hash vh1:ca94e33172da6b8856ceddb9529a2d97a1095949f689443881975cc95c02bc40 Session::open
hash vh1:442bd5088b012b20ca349ab1b1d453d35782570e1ce49b551cf622b1c91d19d4 Options
hash vh1:64aa5335cce0583268fe76b81b886ff0dfef41aeff47e5ab92519527c5b98f83 Options::take
hash vh1:038ba1e8808970ada7c87582dbea107434b47887cbfe05e7cf328758ea4fdcb9 Options::open
hash vh1:03cc94c88321480e0ef2559e63734815df6630f9758d872b593c90a18cc88de1 Options::new
