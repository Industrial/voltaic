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
hash vh1:21962b8aef1655969e216bf3e68168c0a0f8b74f98111776a0a028aa4c2c9e2b unheader
hash vh1:449e7b542a2116ba34af1d0d5735e3eb497f367dcbaeb590ffc0ba74c208703d headers
hash vh1:b501120115b85bb22443ccd98e823e2f555c63b13c7a4b47f288439b60f065e7 header_of
