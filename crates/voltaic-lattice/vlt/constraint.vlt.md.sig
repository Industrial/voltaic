# voltaic interface 1.0 — generated, do not edit
edition 4.0
is_written : Obligation -> bool @ it shared
holes : Constraint -> Vec<Variable> ! diverge @ it shared
types : Constraint -> Vec<&Ty> @ it shared
new : Obligation -> Provenance -> Constraint @ obligation owned, provenance owned
Obligation.left field
Obligation.right field
Obligation.recv field
Obligation.name field
Obligation.args field
Obligation.result field
Obligation.callee field
Obligation.shape field
Obligation.field field
Obligation.lhs field
Obligation.rhs field
Obligation.collection field
Obligation.element field
Obligation.product field
Obligation.units field
Obligation.is_written method
Constraint.obligation field
Constraint.provenance field
Constraint.holes method
Constraint.types method
Constraint.new method
Obligation.Unify variant 2
Obligation.Member variant 4
Obligation.Callable variant 3
Obligation.Payload variant 4
Obligation.Arithmetic variant 3
Obligation.Element variant 2
Obligation.Measured variant 5
hash vh1:dd2fab42a57bc5874c947a8d3324cb78fe4eba41869033cd86f95ddb4b9cfc42 Obligation
hash vh1:0e401a126957cdd09446d36add0a6f095cc56008ed1394ab4fd1adae9b5a4bc0 Obligation::is_written
hash vh1:bf5101dc3b58d43c3eaa5ff295381f7761e9cb29b1814f5325c3897325644cf6 Constraint
hash vh1:f378bea1ba88db1394bc71f38973b937071a4ad1d45b2ff654d715635f214995 Constraint::holes
hash vh1:0a70457eb32db6f58154ad901840d8036b3ca8f629eeac05963e1f8c84d3907e Constraint::types
hash vh1:fa015967059f657b99140c719083d4322c0481a4878153bffcdc8e5fbd5cff38 Constraint::new
