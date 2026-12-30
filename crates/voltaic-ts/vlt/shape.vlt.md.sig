# voltaic interface 1.0 — generated, do not edit
edition 4.0
arity : &Scope -> &str -> Option<usize> ! none @ scope shared, name shared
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
atom : &str -> &Scope -> Result<Shape, String> ! fail String + none @ text shared, known shared
split_top : &str -> Vec<String> ! mut current + mut depth @ text shared
SAFE : i128
Shape.ty field
Shape.guard field
Known.name field
Known.arity field
Scope.known field
Scope.params field
hash vh1:e87e0565686181d58f812f1e461b099e737f9f8ef2de91ac3d303f1b0db72e75 SAFE
hash vh1:225e3208e7a2c0fa304cf3417d6ff1301e7ed3835fe1ccaef350dc42f93ecbc5 Shape
hash vh1:5509a42911263b2a6d79e00eaebc5c4da1b08cf81601265a55f793c53e414d09 Known
hash vh1:72bf846858d87a6d1c16973688a9361e9a59e4b5bc4a8509f9f2bf068048c808 Scope
hash vh1:545b156bf86f042a901e4e61f6c4f5f43f6c6bc33cf23572edb1f1cf9ad0b4df arity
hash vh1:dc0d3bfa287b4bdcf02b8bfdf0976e4fb80a0b0c215156332e9fd64222296c8a within
hash vh1:233b99f770b5ff7dd598610d00c6446b43bb6c02094ed14fd9a2bbf73a0073fe guard_of
hash vh1:73d2fc9c02a202f83d9e084fe8ca40d99804d0e6ba348298abef9585838849f3 shape
hash vh1:76180f86454798a106e26bee93b8b0fba67afd5838ce31ead63b88b0c6a694fd integer
hash vh1:ac003f76855e52cd9463bba0eb46194071778bfb8eed64d0d91deacdf309893e shape_of
hash vh1:aa6ef148d5065c4f97c5b4018413d58713b8711a244bd573b6f41a94d480b965 split_top
