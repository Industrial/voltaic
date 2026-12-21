# voltaic 2 signature sidecar — generated, do not edit
shape : &str -> &str -> Shape @ ty shared, guard shared
integer : i128 -> i128 -> Shape @ low shared, high shared
shape_of : &str -> &[String] -> Result<Shape, String> ! fail String + mut current + mut depth + diverge @ text shared, known shared
referent : &str -> &[String] -> Result<Shape, String> ! fail String + mut current + mut depth + diverge @ text shared, known owned
owned : &str -> &[String] -> Result<Shape, String> ! fail String + mut current + mut depth + diverge @ text shared, known owned
product : &str -> &[String] -> Result<Shape, String> ! fail String + mut current + mut depth + diverge @ inner shared, known shared
sequence : &str -> &[String] -> Result<Shape, String> ! fail String + mut current + mut depth + diverge @ inner shared, known shared
array : &str -> &[String] -> Result<Shape, String> ! fail String + mut current + mut depth + diverge @ inner shared, known shared
generic : &str -> Option<&str> -> &[String] -> Result<Shape, String> ! fail String + mut current + mut depth + diverge @ head shared, inside shared, known shared
optional : &str -> &[String] -> Result<Shape, String> ! fail String + mut current + mut depth + diverge @ inner shared, known shared
map : &str -> &str -> &[String] -> Result<Shape, String> ! fail String + mut current + mut depth + diverge @ key shared, entry shared, known shared
atom : &str -> &[String] -> Result<Shape, String> ! fail String @ text shared, known shared
split_top : &str -> Vec<String> ! mut current + mut depth @ text shared
SAFE : i128
Shape.ty field
Shape.guard field
