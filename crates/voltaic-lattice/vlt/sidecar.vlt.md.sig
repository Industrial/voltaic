# voltaic 2 signature sidecar — generated, do not edit
find : Sidecar -> &str -> Option<&Published> ! none + diverge @ it shared, name shared
member : Sidecar -> &str -> &str -> Option<&Member> ! none + diverge @ it shared, owner shared, name shared
declares : Sidecar -> &str -> bool @ it shared, owner shared
len : Sidecar -> usize @ it shared
is_empty : Sidecar -> bool @ it shared
new : Sidecar
is_breaking : Change -> bool @ it shared
name : Change -> &str @ it shared
fmt : Change -> &mut Formatter<'_> -> Result @ it shared, f shared
read : &str -> Judgement ! mut depth + mut head + mut needs + mut previous + mut row + mut ty @ text shared
top_level_split : &str -> &str -> Option<(String, String)> ! none + mut depth + mut previous @ text shared, separator shared
mode_rank : &str -> u8 @ __vlt_a0 shared
narrows : &str -> &str -> bool ! diverge @ before shared, after shared
judgement_of : &crate::generate::Inferred -> &crate::driver::Outcome -> String ! mut index + mut rest + diverge @ definition shared, outcome shared
judgement_as : &crate::generate::Inferred -> &Ty -> String ! mut index + mut rest + diverge @ definition shared, typed shared
shown_binder : &str -> &str @ name owned
read_binder : &str -> String @ name shared
read_effect : &str -> String @ text shared
annotated : &Ty -> &crate::row::Row -> &str -> String ! mut index + mut rest + diverge @ typed shared, row shared, owner shared
marked : &crate::row::Row -> &str -> usize -> Option<String> ! none @ row shared, owner shared, index shared
parameter_text : &Ty -> Option<String> -> String @ param shared, mark shared
signature_of : &crate::generate::Inferred -> &crate::driver::Outcome -> Option<String> ! none + diverge @ definition shared, outcome shared
of_report : &Report -> &crate::driver::Outcome -> Sidecar ! mut index + mut rest + diverge @ found shared, outcome owned
head_text : &voltaic_ast::SignatureHead -> Option<String> ! none @ head shared
render_sidecar : &Sidecar -> String @ sidecar shared
clause_word : bool -> &str @ ensures shared
read_sidecar : &str -> Sidecar @ text shared
contract_line : &str -> Option<crate::promise::Stated> ! none @ line shared
refines_line : &str -> Option<Refines> ! none @ line shared
required_line : &str -> Option<Required> ! none @ line shared
compare : &Sidecar -> &Sidecar -> Vec<Change> ! diverge @ before shared, after shared
contract_changes : &Sidecar -> &Sidecar -> Vec<Change> ! diverge @ before shared, after shared
contract_change : &Sidecar -> &Sidecar -> &str -> bool -> Option<Change> ! none @ before shared, after shared, name shared, ensures shared
clauses_of : &Sidecar -> &str -> bool -> Vec<String> @ sidecar shared, name shared, ensures shared
shown_clauses : &[String] -> String @ every shared
unwritten : &Report -> &crate::driver::Outcome -> Vec<Unwritten> ! mut index + mut rest + diverge @ found shared, outcome owned
breaking : &[Change] -> usize @ every shared
HEADER : &str
Published.name field
Published.judgement field
Member.owner field
Member.name field
Member.is_field field
Required.class_name field
Required.name field
Required.signature field
Refines.type_name field
Refines.predicate field
Refines.check field
Sidecar.published field
Sidecar.members field
Sidecar.requirements field
Sidecar.refinements field
Sidecar.contracts field
Sidecar.lazies field
Sidecar.exports field
Sidecar.find method
Sidecar.member method
Sidecar.declares method
Sidecar.len method
Sidecar.is_empty method
Sidecar.new method
Change.0 field
Change.name field
Change.before field
Change.after field
Change.clause field
Change.verb field
Change.breaking field
Change.is_breaking method
Change.name method
Change.fmt method
Judgement.ty field
Judgement.row field
Judgement.needs field
Judgement.modes field
Judgement.read method
Unwritten.name field
Unwritten.inferred field
Unwritten.signature field
Unwritten.span field
