# voltaic interface 1.0 — generated, do not edit
edition 4.0
unheader : &Program -> &[Requirement] -> (Vec<Spread>, Vec<Kept>) ! mut ? + mut decl @ program shared, upstream shared
headers : &Program -> &[Requirement] -> Vec<(Span, Header)> @ program shared, upstream shared
headers_in : &[Item] -> Vec<Known> -> &mut Vec<(Span, Header)> -> () @ items shared, known shared, found shared
unheader_items : &[Item] -> Vec<Known> -> &mut Vec<Spread> -> &mut Vec<Kept> -> () ! mut ? + mut decl @ items shared, known shared, spreads shared, kept shared
header_of : &InstanceDecl -> &[Known] -> Header @ block shared, classes shared
member_name : &ClassMember -> String @ member shared
takes_self : &ClassMember -> bool @ __vlt_a0 shared
self_at : &FnDecl -> Option<usize> ! none @ f shared
is_self : &Pattern -> bool @ __vlt_a0 shared
receiver_type : &TypeApp -> String @ target shared
spread : InstanceDecl -> Vec<Item> ! mut ? + mut decl @ block shared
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
Header.Goes variant 0
Header.Keeps variant 0
Header.Stuck variant 1
hash vh1:6224095ab2a2634888e8572d4ecab47f5c5e027e88281fb35dd128d78388d25d Header
hash vh1:9641757d4990fc14cf53308d6f94e6c80495be6feea732458c2d8613705853a5 Kept
hash vh1:c377782c4479b97659aa6d3a41d9871d74aac22c812cdd9214175db2098c5c6b Spread
hash vh1:6cc405d7a6b889c8295dab89cddd8be8be5d85c2fdd502f391403e100f945891 unheader
hash vh1:10b7d17590f1896a5138efef5bc037707f3f271bcc73792aefa2b8564c4ff25e headers
hash vh1:1083049d50026cddb6cba31c772d312c81b8b18d5b69dd6738545b96d3564772 header_of
