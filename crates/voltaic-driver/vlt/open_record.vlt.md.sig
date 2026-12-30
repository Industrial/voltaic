# voltaic interface 1.0 — generated, do not edit
edition 4.0
shown : Opening -> String @ it shared
SHAPE_HELP : &str
COPY_HELP : &str
PUBLISH_HELP : &str
FIELD_HELP : &str
open : &mut Program -> (Vec<Opening>, Vec<Unresolved>) ! mut at + mut copy + mut depth + mut f + mut index + mut n + diverge @ program shared
close : &mut Program -> &[Opening] -> &Store -> &Outcome -> &Declarations -> Vec<Unresolved> ! mut at + mut copy + diverge @ program shared, openings shared, store shared, outcome shared, known shared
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
candidates : &[Opening] -> &str -> &Declarations -> &[String] -> Vec<String> @ openings shared, trait_name shared, known shared, taken shared
copy_name : &str -> &str -> String @ function shared, owner shared
copy_out : &mut Program -> &Opening -> &[String] -> () ! mut copy @ program shared, opening shared, owners shared
declare : &mut Program -> &[Opening] -> &str -> &[String] -> () @ program shared, openings shared, trait_name shared, owners shared
refusal : Span -> String -> String -> Unresolved @ span owned, shown owned, help owned
opening_lines : &Program -> String ! mut at + mut copy + mut depth + mut f + mut index + mut n + diverge @ program shared
close_imported : &mut Program -> &Path -> &Store -> &Outcome -> &Declarations -> Vec<Unresolved> ! io @ program shared, from shared, store shared, outcome shared, known shared
imported_openings : &Program -> &Path -> Vec<(String, Opening)> ! io @ program shared, from shared
opening_in : &str -> &str -> &str -> Option<Opening> ! none @ text shared, named shared, local shared
record_at : &Store -> &Outcome -> &Declarations -> &Expr -> Option<String> ! none @ store shared, outcome shared, known owned, arg shared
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
hash vh1:c0c8b5580e7dcde8701bab733307e243d0e1ba464799a66e2f73d0dea6b4d77f Field
hash vh1:a1580039419826d802bb2183e018ff04a326e5be18b66a412798bb8ccdb8bd79 Opening
hash vh1:6c62d1a0d29bfd5392f8670544f3a1d039dc2cd4263e5e11f2e5e1cafa9a7ffd Opening::shown
hash vh1:b160d0a207f6b67f7ecf48dc341fc7a1ac752a239b0aa97752807c3e14923be1 Plan
hash vh1:394675fa0a156586b24bf83bbe3e0986eb6cf28220ce8319c6d4a288d8a10ab4 Renames
hash vh1:1ba6eb3654b14e4ca78cf88fde75d92f774aeeaab2ad45aed1bb98688ee0d591 open
hash vh1:14cca7fb2c53df25bb4097fdc3fb98a5864dc946bac9628722d4f5614c56519f close
hash vh1:e5a92602d94beac5e7b2098f070a6050d36c11d4ae066884df61842be3cc8120 record_site
hash vh1:87b862c79cfb2d97142fc0220d379d60f49095b3442ab6e76a0b77d1009a8059 rename_site
hash vh1:bd31da1642bc3dec3ae4868c67790915f47805e7096018b0d2fa2449562736bc opening_lines
hash vh1:d622c48dec8f591398cbc03939c1a86466adab0e248619c2991f1a868627992b close_imported
