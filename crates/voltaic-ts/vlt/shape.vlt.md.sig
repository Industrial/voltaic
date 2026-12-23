# voltaic 2 signature sidecar — generated, do not edit
arity : &Scope -> &str -> Option<usize> ! fail String + none + mut current + mut depth + diverge @ scope shared, name shared
within : &Scope -> &[String] -> Scope @ scope shared, params shared
guard_of : &str -> String @ param shared
shape : &str -> &str -> Shape @ ty shared, guard shared
integer : i128 -> i128 -> Shape @ low shared, high shared
shape_of : &str -> &Scope -> Result<Shape, String> ! fail String + none + mut current + mut depth + diverge @ text shared, known shared
referent : &str -> &Scope -> Result<Shape, String> ! fail String + none + mut current + mut depth + diverge @ text shared, known owned
owned : &str -> &Scope -> Result<Shape, String> ! fail String + none + mut current + mut depth + diverge @ text shared, known owned
product : &str -> &Scope -> Result<Shape, String> ! fail String + mut current + mut depth + diverge @ inner shared, known shared
sequence : &str -> &Scope -> Result<Shape, String> ! fail String + mut current + mut depth + diverge @ inner shared, known shared
array : &str -> &Scope -> Result<Shape, String> ! fail String + mut current + mut depth + diverge @ inner shared, known shared
generic : &str -> Option<&str> -> &Scope -> Result<Shape, String> ! fail String + none + mut current + mut depth + diverge @ head shared, inside shared, known shared
applied : &str -> &[String] -> &Scope -> Result<Shape, String> ! fail String + mut current + mut depth + diverge @ head shared, parts shared, known shared
optional : &str -> &Scope -> Result<Shape, String> ! fail String + mut current + mut depth + diverge @ inner shared, known shared
map : &str -> &str -> &Scope -> Result<Shape, String> ! fail String + mut current + mut depth + diverge @ key shared, entry shared, known shared
atom : &str -> &Scope -> Result<Shape, String> ! fail String + none + mut current + mut depth + diverge @ text shared, known shared
split_top : &str -> Vec<String> ! mut current + mut depth @ text shared
SAFE : i128
Shape.ty field
Shape.guard field
Known.name field
Known.arity field
Scope.known field
Scope.params field
