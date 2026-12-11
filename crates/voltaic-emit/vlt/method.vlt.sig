# voltaic 2 signature sidecar — generated, do not edit
enter : MemberTable -> MemberScope @ table shared
is_known : &str -> bool @ name shared
drop : MemberScope -> () @ self shared
gather : &[Item] -> MemberTable -> () @ items shared, self shared
gather_members : &[ClassMember] -> MemberTable -> () @ members shared, self shared
from_items : &[Item] -> MemberTable @ items shared
enter : MethodTable -> MethodScope @ table shared
is_method : Span -> bool @ at shared
drop : MethodScope -> () @ self shared
holds : Span -> MethodTable -> bool @ at shared, self shared
len : MethodTable -> usize @ self shared
is_empty : MethodTable -> bool @ self shared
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
