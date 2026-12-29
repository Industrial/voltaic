# voltaic interface 1.0 — generated, do not edit
edition 4.0
enter : MemberTable -> MemberScope @ table shared
is_known : &str -> bool @ name shared
drop : MemberScope -> () @ it unique
gather : MemberTable -> &[Item] -> () @ it unique, items shared
gather_members : MemberTable -> &[ClassMember] -> () @ it unique, members shared
from_items : &[Item] -> MemberTable @ items shared
enter : MethodTable -> MethodScope @ table shared
is_method : Span -> bool @ at shared
drop : MethodScope -> () @ it unique
holds : MethodTable -> Span -> bool @ it shared, at shared
len : MethodTable -> usize @ it shared
is_empty : MethodTable -> bool @ it shared
from_spans : &[Span] -> MethodTable @ every shared
STD_METHODS : &[&str]
MemberScope.previous field
MemberScope.enter method
MemberScope.is_known method
MemberScope.drop method
MemberTable.names field
MemberTable.gather method
MemberTable.gather_members method
MemberTable.from_items method
MethodScope.previous field
MethodScope.enter method
MethodScope.is_method method
MethodScope.drop method
MethodTable.spans field
MethodTable.holds method
MethodTable.len method
MethodTable.is_empty method
MethodTable.from_spans method
instance Drop MemberScope
instance Drop MethodScope
hash vh1:2a62af2b4476023a52239942465ec9d77b9d29b3f3a08e2f7d43f7d8a4261ccf STD_METHODS
hash vh1:9e42dcc35ca5331c104bd5dffa1f32a2e03b9b3ead2e4bbcce3bebcbc5300285 MemberScope
hash vh1:18cd20964cec654a69b4eeb5cfb2b1869725a5cc1839eebe7c851e3564b42544 MemberScope::enter
hash vh1:ac95e1ca52ed8e05ea95f12d7344da5d6346cf5107ef29e0cd7011c27b470c88 MemberScope::is_known
hash vh1:cdede3b6895ee119a216d62d249a025cd4d3f415e8d49c5308a3e62246fa3602 MemberTable
hash vh1:f5f8233db3a3d959a7812a388acebc87ff8b7ab37d6783fc1b3fa4cc876475c5 MemberTable::from_items
hash vh1:9486d45d55a3a6856d465b3c542f59f79929a6fc20ddd513f88a5407ec3c0373 MethodScope
hash vh1:e33a768ca1be92b07f943fa31da825a10efd0078702f059ab0d4fa9f686a247a MethodScope::enter
hash vh1:7548bfb70ac63bb2b506f20dc3ff1283406e22a6e405920b16ef54a20a24d952 MethodScope::is_method
hash vh1:16d0a748d828e56a3232c50304e433ebf83ff0d7a8869d1adbe6948b88d344d2 MethodTable
hash vh1:831acdea32552980ae2247d84c5a3421c0e8dd1218ce844b6a4003d2fa0e9744 MethodTable::holds
hash vh1:45224d9063e93f75a98bf683bc554bf3e0bab68add525999b8a15a9ccf33300d MethodTable::len
hash vh1:c812e89a119759aa3dffcdca4b57767a3dcaed099b36234b0c9822d225434e75 MethodTable::is_empty
hash vh1:5f1257cb17048bc4f985ee8ed6c7d0df1adceb63d566eda35f0d1663f8c1b9d3 MethodTable::from_spans
