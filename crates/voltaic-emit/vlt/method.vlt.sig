# voltaic 2 signature sidecar — generated, do not edit
enter : MemberTable -> MemberScope @ table shared
is_known : &str -> bool @ name shared
drop : MemberScope -> () @ self shared
from_items : &[Item] -> MemberTable @ items shared
gather : &[Item] -> MemberTable -> () @ items shared, self shared
gather_members : &[ClassMember] -> MemberTable -> () @ members shared, self shared
enter : MethodTable -> MethodScope @ table shared
is_method : Span -> bool @ at shared
drop : MethodScope -> () @ self shared
from_spans : &[Span] -> MethodTable @ every shared
holds : Span -> MethodTable -> bool @ at shared, self shared
len : MethodTable -> usize @ self shared
is_empty : MethodTable -> bool @ self shared
STD_METHODS : &[&str]
MemberScope.previous field
MemberScope.enter method
MemberScope.is_known method
MemberScope.drop method
MemberTable.names field
MemberTable.from_items method
MemberTable.gather method
MemberTable.gather_members method
MethodScope.previous field
MethodScope.enter method
MethodScope.is_method method
MethodScope.drop method
MethodTable.spans field
MethodTable.from_spans method
MethodTable.holds method
MethodTable.len method
MethodTable.is_empty method
