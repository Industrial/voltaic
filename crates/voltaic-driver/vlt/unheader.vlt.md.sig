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
hash vh1:add6eededabd9381ddfcb86f620a68456d89a830841f0c323f00a0f77544e592 unheader
hash vh1:32cd94fc8c1e9364acdb3b5c3d54d3a9997aaeba2b8f3f71377753aced51bf9c headers
hash vh1:9fe4f241e2fe97625c33d22db1d9354940cb2a74bab044bdbaeb681485ebc1fa header_of
