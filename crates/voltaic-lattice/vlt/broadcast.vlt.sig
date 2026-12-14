# voltaic 2 signature sidecar — generated, do not edit
of : &Expr -> Form @ e shared
shape : Broadcast -> &Outcome -> Result<BroadcastShape, (String, String)> ! fail (String, String) + diverge @ it shared, outcome shared
panics : BroadcastShape -> bool @ it shared
operand_of : &Ty -> Form -> Operand ! diverge @ t owned, form shared
peeled : &Ty -> &Ty ! diverge @ t owned
classify : &Ty -> Operand @ t shared
bracketed : &str -> Operand @ inner shared
streams : &str -> bool @ name shared
shape_of : BinaryOp -> Operand -> Operand -> Result<BroadcastShape, (String, String)> ! fail (String, String) @ op owned, left shared, right shared
scaled : Option<String> -> bool -> BroadcastShape @ length owned, scalar_left owned
unknown : &str -> &str -> (String, String) @ spelled shared, side shared
nested : &str -> &str -> (String, String) @ spelled shared, side shared
stream : &str -> &str -> (String, String) @ spelled shared, shown shared
foreign : &str -> &str -> (String, String) @ spelled shared, shown shared
scalars : BinaryOp -> (String, String) @ op shared
record : &Expr -> Ty -> Ty -> &mut Store -> Ty @ e shared, left owned, right owned, store shared
raise_panics : &mut [Inferred] -> &Store -> &Outcome -> () ! fail (String, String) + mut d + diverge @ definitions shared, store shared, outcome shared
holds : &Expr -> bool ! diverge @ __vlt_a0 shared
within : &Block -> bool ! diverge @ block shared
Form.of method
Broadcast.span field
Broadcast.op field
Broadcast.left field
Broadcast.left_form field
Broadcast.right field
Broadcast.right_form field
Broadcast.shape method
Operand.0 field
BroadcastShape.0 field
BroadcastShape.length field
BroadcastShape.scalar_left field
BroadcastShape.panics method
