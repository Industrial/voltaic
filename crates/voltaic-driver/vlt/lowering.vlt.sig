# voltaic 2 signature sidecar — generated, do not edit
access : Lowering -> Option<Access> ! none @ it shared
derives : Lowering -> Option<Vec<String>> ! none @ it shared
base : Lowering -> Option<&str> ! none @ it shared
reference : Access -> &str @ it shared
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
names_local : &Expr -> &str -> bool @ e shared, name shared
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
