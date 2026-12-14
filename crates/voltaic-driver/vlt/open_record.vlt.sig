# voltaic 2 signature sidecar — generated, do not edit
shown : Opening -> String @ it shared
SHAPE_HELP : &str
COPY_HELP : &str
PUBLISH_HELP : &str
FIELD_HELP : &str
open : &mut Program -> (Vec<Opening>, Vec<Unresolved>) ! mut at + mut copy + mut depth + mut f + mut index + mut n + diverge @ program shared
close : &mut Program -> &[Opening] -> &Store -> &Outcome -> &Declarations -> Vec<Unresolved> ! none + mut at + mut copy + diverge @ program shared, openings shared, store shared, outcome shared, known shared
record_site : &mut Expr -> &Plan -> () ! mut ? @ e shared, plan shared
rename_site : &mut Expr -> &Renames -> () ! mut id @ e shared, renames shared
note : &Expr -> &Plan -> () @ e shared, plan shared
mark : &Expr -> &Plan -> () @ e shared, plan shared
compares : BinaryOp -> bool @ __vlt_a0 shared
field_of : &Expr -> &Plan -> Option<(Span, String)> ! none @ e shared, plan shared
binders_of : &FnDecl -> usize -> Vec<String> @ f shared, index shared
moves : &FnDecl -> usize -> &[Field] -> bool @ f owned, index owned, fields shared
rewrite_with : &mut FnDecl -> usize -> Vec<Field> -> () @ f owned, index owned, fields owned
copyable : &str -> bool @ ty shared
parse_record : &str -> Result<(String, Vec<Field>), String> ! fail String + mut at + mut copy + mut depth + mut f + mut index + mut n + diverge @ text shared
split_top : &str -> Vec<String> ! mut depth @ text shared
reference_prefix : &str -> bool @ prefix shared
fresh_generic : &[String] -> String ! mut n + diverge @ taken shared
trait_for : &[Field] -> &[(String, String)] -> String ! mut n + diverge @ fields shared, taken shared
span_of : &Program -> &str -> Option<Span> ! none @ program shared, name shared
owner_at : &Store -> &Outcome -> &Declarations -> &Opening -> Span -> Option<String> ! none @ store shared, outcome shared, known owned, opening shared, at shared
names : &Item -> &str -> bool @ __vlt_a0 shared, function shared
record_of : &Ty -> &Declarations -> Option<String> ! none @ resolved shared, known shared
lacking : &Opening -> &str -> &Declarations -> Option<String> ! none @ opening shared, owner shared, known shared
candidates : &[Opening] -> &str -> &Declarations -> &[String] -> Vec<String> ! none @ openings shared, trait_name shared, known shared, taken shared
copy_name : &str -> &str -> String @ function shared, owner shared
copy_out : &mut Program -> &Opening -> &[String] -> () ! mut copy @ program shared, opening shared, owners shared
declare : &mut Program -> &[Opening] -> &str -> &[String] -> () @ program shared, openings shared, trait_name shared, owners shared
refusal : Span -> String -> String -> Unresolved @ span owned, shown owned, help owned
Field.name field
Field.ty field
Opening.function field
Opening.index field
Opening.generic field
Opening.prefix field
Opening.fields field
Opening.trait_name field
Opening.span field
Opening.copies field
Opening.public field
Opening.shown method
Plan.binders field
Plan.fields field
Plan.rewrite field
Plan.seen field
Plan.safe field
Renames.sites field
Renames.named field
