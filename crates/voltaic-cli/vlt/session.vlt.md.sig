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
hash vh1:bb2eeff05e92a4e5ece881f09599cd49e6008abed33e994be5089ca28fe1460f scaffold
hash vh1:0ba0e44d0abe1de5296e4fb165857e506383d22f0402ffcd3cb27ca30b1425d2 Answer
hash vh1:aff0bb50c216dcc6f5f31c545b48a8720efde93b8db7644da16e578c8d379b8a Answer::judgement
hash vh1:a11237c7d60de706582554b53790640d2849ffc96cba33f20f4349c0a6b13da7 Answer::read
hash vh1:2886933a8e73d70e16b8dd262be867843eeac6f2bec06e2d49f4e15653fb92ec Session
hash vh1:559a45cef8802558e2e2f136758e0abf2670c61c747aff04eaf7716e1f24ea71 Session::told
hash vh1:454e932553a4e022a7f727f35e2d4d1de75ae11d7583207dd40cd561fc72b3c8 Session::source
hash vh1:d0e30adebb5304ea1580f446b5b12106701f322210728ed40a1528d6b9667ad2 Session::compile
hash vh1:6533b3f3c3e0c6481434209a9bc1077d0fb98bac8943f79f4e2e7f5e0be336bc Session::run_compiler
hash vh1:eb5198a53661dada0237aab6fe0845bd2fce8269cbac86b74b48a04c4f87077f Session::evaluate
hash vh1:6a1131e7f82284203c62848823a15d54d7b3c630e7c590456a6a423c225c9773 Session::define
hash vh1:3d51488d97e1146d148af8aa3bdd93b96fbf181b67aad901073bff5108f10bb1 Session::bind
hash vh1:17b78564455cd1bc5712dd7f44f6f7ba92b020f887467bc94d509df39184458c Session::open
hash vh1:a1e06968e42c3f3f448107f887092121f7dae3907eaa3d2baa74768ce1e5a1ec NEXT
hash vh1:442bd5088b012b20ca349ab1b1d453d35782570e1ce49b551cf622b1c91d19d4 Options
hash vh1:56ffb0b2a1d7edb6b43c1f3164d935ce769e337d41072db3c30d787c3a959ddc Options::take
hash vh1:3211e9a137027b88fe78dc0e433887a4eac66ae270139d5f9f21652e8c794242 Options::open
hash vh1:ec006c09314d7a87d7efdfb132ac4ab55b38620a83765987e52d4d4647932cde Options::new
