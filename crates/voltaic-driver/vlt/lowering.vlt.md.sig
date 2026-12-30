# voltaic interface 1.0 — generated, do not edit
edition 4.0
access : Lowering -> Option<Access> ! none @ it shared
derives : Lowering -> Option<Vec<String>> ! none @ it shared
base : Lowering -> Option<&str> ! none @ it shared
reference : Access -> &str @ it owned
has : Oracle -> &str -> bool @ it shared, word shared
lookup : &str -> &[Oracle] -> Option<&Oracle> ! none @ constructor shared, table shared
trait_constructor : &str -> String @ name shared
trait_bound : &str -> Option<&str> ! none @ constructor shared
kind_refusals : &Program -> Vec<Unresolved> @ program shared
oracles : &Program -> (Vec<Oracle>, Vec<Unresolved>) ! mut found + mut total + diverge @ program shared
copied_classes : &Program -> Vec<String> @ program shared
copied_instance : &Program -> &InstanceDecl -> &str -> Result<Oracle, (String, Span)> ! fail (String, Span) @ program shared, block shared, owner shared
copied_members : &Program -> Vec<(String, String, FnDecl)> @ program shared
instance_key : &str -> &str -> String @ owner shared, constructor shared
class_members : &Program -> &str -> Vec<String> @ program shared, owner shared
declared_instances : &Program -> Vec<(String, String)> @ program shared
erase : &mut Program -> () ! mut program @ program shared
erase_from : &mut Program -> &[String] -> () ! mut program @ program unique, kinded shared
kinded_classes : &Program -> Vec<String> @ program shared
kinded_class : &InstanceDecl -> &[String] -> Option<String> ! none @ block shared, kinded shared
erased : &Item -> &[String] -> bool @ __vlt_a0 shared, kinded shared
relocated : &[Trivia] -> Vec<Trivia> @ leading shared
relocate : &Trivia -> Option<Trivia> ! none @ t shared
prepend : &mut Item -> Vec<Trivia> -> () @ item shared, carried shared
leading_mut : &mut Item -> &mut Vec<Trivia> @ item shared
read : &InstanceDecl -> &str -> Result<Oracle, (String, Span)> ! fail (String, Span) + mut found + mut total + diverge @ block shared, owner shared
stacked_refusal : &str -> &str -> String -> String @ form shared, read_as shared, message owned
access_of : &str -> &[&str] -> Span -> Result<Option<Lowering>, (String, Span)> ! fail (String, Span) @ form owned, modifiers owned, at owned
modifiers_of : &str -> &[&str] -> Span -> Result<Vec<String>, (String, Span)> ! fail (String, Span) @ form shared, words shared, at owned
lift_of : &[&str] -> Span -> Result<Option<String>, (String, Span)> ! fail (String, Span) + mut found @ words shared, at owned
derives_of : &[&str] -> Span -> Result<Vec<String>, (String, Span)> ! fail (String, Span) + mut found @ words shared, at owned
stacked : Access -> &str -> Lowering @ access owned, base shared
is_name : &str -> bool @ word shared
lowering_of : &[Trivia] -> Span -> &str -> Result<(String, Span), (String, Span)> ! fail (String, Span) @ leading shared, at owned, owner shared
lowering_word : &str -> Option<String> ! none @ text shared
stray_member : &InstanceDecl -> Option<Ident> ! none @ block shared
member : &InstanceDecl -> &str -> Option<&FnDecl> ! none @ block shared, name shared
bind_shape : &FnDecl -> &str -> Result<Lowering, (String, Span)> ! fail (String, Span) @ f shared, form owned
bind_refused : &str -> String @ __vlt_a0 shared
is_statement_bind : &Expr -> &str -> &str -> bool @ body shared, m owned, k shared
is_awaited_bind : &Expr -> &str -> &str -> bool @ body shared, m shared, k shared
is_applied_bind : &Expr -> &str -> &str -> bool @ body shared, m shared, k shared
closure_method : &Expr -> &str -> &str -> Option<Ident> ! none @ body shared, m shared, k shared
method_ref : &Expr -> Option<Ident> ! none @ e shared
names_local : &Expr -> &str -> bool @ __vlt_a0 shared, name shared
pure_shape : &FnDecl -> Result<Pure, (String, Span)> ! fail (String, Span) + mut total + diverge @ f shared
equation : &FnDecl -> Option<(Vec<&str>, &Expr)> ! none @ f shared
uses : &Expr -> &str -> Option<usize> ! none + mut total + diverge @ e shared, name shared
all_uses : &[Expr] -> &str -> Option<usize> ! none + mut total + diverge @ items shared, name shared
shape_refusal : String -> Span -> Unresolved @ message owned, span owned
TRAITS : &[(&str, &str)]
Lowering.0 field
Lowering.access field
Lowering.base field
Lowering.access method
Lowering.derives method
Lowering.base method
Access.reference method
Pure.param field
Pure.body field
Oracle.r#class field
Oracle.constructor field
Oracle.rest field
Oracle.lowering field
Oracle.pure field
Oracle.modifiers field
Oracle.lift field
Oracle.span field
Oracle.has method
Oracle.lookup method
Lowering.Statement variant 0
Lowering.Closure variant 1
Lowering.Awaited variant 0
Lowering.Parameter variant 1
Lowering.Stacked variant 2
Lowering.Copied variant 0
Lowering.Resumable variant 1
Access.Exclusive variant 0
Access.Borrowed variant 0
hash vh1:0758e5e31bc5422934c20f18696489ab456c967f51cd14d2546dd217ee0e6bab Lowering
hash vh1:bdb17e29973d3311becd04000e921415a0e1645e82c97d246798a0adec84fca8 Lowering::access
hash vh1:1ca688078af936437f774e630d1c7bbfc07c8ba11347ded401694526925ad469 Lowering::derives
hash vh1:72be34c81e11053e2cd47357741c3ed5344dc9361dc7d1b23db1cdc1689def40 Lowering::base
hash vh1:3752e07d5c2269b0109c7328a2aa1d80446841b42c7b6f27d4c73ec9dbfb2a23 Access
hash vh1:3b2c972921e83d3fe2ebb414727e6c307fbe38adbf34410ed3024af368f90c89 Access::reference
hash vh1:91c59ff5bf3d74fc8cfc53e4573a1acc128733bae1dd7413c48ac53899db6666 Pure
hash vh1:7e4b5ebca02e81f9a2b36b0cc0338b39d86429d46c2b0c53e6d693ade3d1d26a Oracle
hash vh1:89bb69dc0688c4757addef7f992caa0fcfeaeb5e9ab61362f63c51d3e450a6ee Oracle::has
hash vh1:2a1b4d41116e1bc22964ff0c4b2dc353decf9329d51fa62142cce322e1a210ad TRAITS
hash vh1:3d44b1eebe424e8ced3d4141e943f11b7faeec4f399380e1a1a4d26c9f810d28 trait_constructor
hash vh1:521c0661721358b586bd0c09b64884dba80807b0f86a6a764183a90626afb75c trait_bound
hash vh1:651f2560687cb5769da75e94dfe8c50aaf6954d5fd16859865a0fab1f27d169e Oracle::lookup
hash vh1:333478220d95dd9f29c2e1bdbe283da808b842837c869c123b47f7fd6981e67d kind_refusals
hash vh1:6ef4836d32cb91809229dfe70bc175a8f915ab59ddb3e0a9c0966e2360ddb1a0 oracles
hash vh1:f745eb816a57d3ae55ef989504adea012f75a6f9f98d5520ec6bc670412a11f1 copied_classes
hash vh1:f2bf5a16c1fa15fe684ec3953d52542c81aed5bff3b6c1e71ec0b77fad440fbd copied_members
hash vh1:6216a76de594ee54ede71662e921ccefb0a5786437770afdb68f210308ae3082 instance_key
hash vh1:f8bc15a418ce7fe20c8fe5b082e8ec2c134993c4939500e4839f8e6e7670e50e declared_instances
hash vh1:e413f202391c19416e590bdf6c584a542f58f7c5c5deb06e47a7064103f16605 erase
hash vh1:53bc314141b9efa85f1335155472afb6854053748a35963e3a3189b15c75b3ae kinded_classes
hash vh1:8b6511049d8ca57e4284357e46977926e85624d6f9c81c760b636f9644fd258d erased
hash vh1:8834cdcfe48185a8b987bb4daf91139fd2f8e41f846a9ea22d2c9c6183347d2b relocated
hash vh1:5bb0468a18697420a55c528cc8ddb525a9b4ab4d707783542c31bbe947948d52 prepend
hash vh1:a476c0f98a157a1f73c953723c5abb8401141130cb9cf86f6594915487ebb1eb leading_mut
hash vh1:1001f8b03c2e7a26de49858e6dd7bd70fc4e6ab5188eb1e627f3fa427f854a60 read
