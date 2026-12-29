# voltaic interface 1.0 — generated, do not edit
edition 4.0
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
raise_panics : &mut [Inferred] -> &Store -> &Outcome -> () ! mut d + diverge @ definitions shared, store shared, outcome shared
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
Form.Plain variant 0
Form.Literal variant 0
Form.Nested variant 0
Operand.Scalar variant 0
Operand.Sequence variant 0
Operand.Array variant 1
Operand.Stream variant 1
Operand.Foreign variant 1
Operand.Unknown variant 0
BroadcastShape.Zip variant 0
BroadcastShape.Arrays variant 1
BroadcastShape.Scaled variant 2
hash vh1:ff426d33fe5b59935634c076dee00dd8e049f704bac9cef968cd9f1ae16d4366 Form
hash vh1:55f9b705d5d7a2c4f6f06eb7523f1ac057d73c13ff7bcb8cfe9b6f7ac2fa3be9 Form::of
hash vh1:9e58fbb41c130b24a1656aebbb1599a0e7e12b39fa36083bfa34c40c21a9740f Broadcast
hash vh1:67767380cd19e7ba7c613994ca60188966668e6499265b3413c20077f54b9748 Broadcast::shape
hash vh1:3eddd952b864ac517af3000c66e6c718c920d9254b92f1ea356b0e823d3c5787 Operand
hash vh1:412f4bc0022993f5fa43a4bb03696524102f35254f436b1a1bcb8f17cb48b1ac BroadcastShape
hash vh1:d493ef8175f9800614f033e2f572d2573bfb5360d55530faff58c87fb9ba1652 BroadcastShape::panics
hash vh1:2c8ec55875fe1221a564422a8526cf8e15bcc92796343cf24e0297ec819d59ba operand_of
hash vh1:e99216254fe9b4ddd0430f2087de99d77bea0965e3f77d9051a081818d0fd63f shape_of
hash vh1:c4da6eeddf250e48d9a17599c913a3a9e6e5c6b47681fabeaedb7951c0955dee record
hash vh1:60e1b8c96a49e81ebbceffcd3b87a8185769ce8c4dd6317411e15b35156b4744 raise_panics
hash vh1:c2a249a30e9297f98e0bc257e8dbc271cb4ed00aea637b36e4048c9860482d42 holds
