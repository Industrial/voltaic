# voltaic 2 signature sidecar — generated, do not edit
over : Vec<(String, String)> -> Scope @ every_method owned
knows_type : Scope -> &str -> bool @ self shared, name shared
is_record : Scope -> &str -> bool @ self shared, name shared
knows_function : Scope -> &str -> bool @ self shared, key shared
is_fallible : Scope -> &str -> bool @ self shared, key shared
is_current : Scope -> &str -> bool @ self shared, key shared
method_owners : Scope -> &str -> Vec<String> @ self shared, name shared
field_type : Scope -> &str -> &str -> Option<String> ! none @ self owned, owner shared, field shared
param_type : Scope -> &str -> Option<String> ! none @ self owned, name shared
hint : Scope -> &Expr -> Option<String> ! none @ self owned, expr shared
constructor : Scope -> &str -> Option<String> ! none @ self shared, path shared
bare : Scope -> &str -> Option<String> ! none @ self shared, name shared
qualified : Scope -> &str -> &str -> Option<String> ! none @ self shared, head shared, name shared
resolved : Scope -> &str -> String @ self shared, head shared
function : Scope -> &str -> Option<String> ! none @ self shared, path shared
joined : &str -> &str -> String @ owner shared, name shared
type_head : &str -> &Scope -> String @ text shared, scope shared
Scope.types field
Scope.records field
Scope.newtypes field
Scope.constructors field
Scope.fields field
Scope.functions field
Scope.fallible field
Scope.every_method field
Scope.owner field
Scope.current field
Scope.params field
Scope.short field
Scope.over method
Scope.knows_type method
Scope.is_record method
Scope.knows_function method
Scope.is_fallible method
Scope.is_current method
Scope.method_owners method
Scope.field_type method
Scope.param_type method
Scope.hint method
Scope.constructor method
Scope.bare method
Scope.qualified method
Scope.resolved method
Scope.function method
