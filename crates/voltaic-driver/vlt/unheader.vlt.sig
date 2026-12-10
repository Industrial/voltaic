# voltaic 2 signature sidecar — generated, do not edit
unheader : &Program -> &[Requirement] -> (Vec<Spread>, Vec<Kept>) ! none + mut ? + mut decl @ program shared, upstream shared
headers : &Program -> &[Requirement] -> Vec<(Span, Header)> ! none @ program shared, upstream shared
headers_in : &[Item] -> Vec<Known> -> &mut Vec<(Span, Header)> -> () ! none @ items shared, known shared, found shared
unheader_items : &[Item] -> Vec<Known> -> &mut Vec<Spread> -> &mut Vec<Kept> -> () ! none + mut ? + mut decl @ items shared, known shared, spreads shared, kept shared
header_of : &InstanceDecl -> &[Known] -> Header ! none @ block shared, classes shared
member_name : &ClassMember -> String @ member shared
takes_self : &ClassMember -> bool ! none @ __vlt_a0 shared
self_at : &FnDecl -> Option<usize> ! none @ f shared
is_self : &Pattern -> bool @ __vlt_a0 shared
receiver_type : &TypeApp -> String @ target shared
spread : InstanceDecl -> Vec<Item> ! none + mut ? + mut decl @ block shared
item_of : ClassMember -> &Ident -> &str -> Option<Item> ! none + mut ? + mut decl @ member shared, head owned, shown owned
unheaded : FnDecl -> &Ident -> &str -> FnDecl ! mut ? + mut decl @ f shared, head owned, shown shared
owned_by : FnDecl -> &Ident -> FnDecl ! mut decl @ f shared, head shared
bound_self : &Pattern -> Option<Ident> ! none @ pattern shared
Header.0 field
Kept.span field
Kept.target field
Kept.reason field
Spread.span field
Spread.items field
