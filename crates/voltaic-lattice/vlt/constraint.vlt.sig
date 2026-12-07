# voltaic 2 signature sidecar — generated, do not edit
is_written : Obligation -> bool @ self shared
new : Obligation -> Provenance -> Constraint @ obligation owned, provenance owned
holes : Constraint -> Vec<Variable> @ self shared
types : Constraint -> Vec<&Ty> @ self shared
Obligation.left field
Obligation.right field
Obligation.recv field
Obligation.name field
Obligation.result field
Obligation.callee field
Obligation.args field
Obligation.shape field
Obligation.field field
Obligation.lhs field
Obligation.rhs field
Obligation.collection field
Obligation.element field
Obligation.is_written method
Constraint.obligation field
Constraint.provenance field
Constraint.new method
Constraint.holes method
Constraint.types method
