# voltaic 2 signature sidecar — generated, do not edit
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
