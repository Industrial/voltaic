# voltaic 2 signature sidecar — generated, do not edit
admits : Ranged -> i128 -> bool @ it shared, value shared
ranged_types : &Program -> Vec<Ranged> @ program shared
ranged_type : &DataDecl -> Option<Ranged> ! none @ d shared
negated : &Expr -> &mut Store -> Ty @ e shared, store shared
ranged_literals : &Store -> &Outcome -> &[Ranged] -> Vec<RangedLiteral> @ store shared, outcome shared, table shared
Ranged.name field
Ranged.low field
Ranged.high field
Ranged.width field
Ranged.admits method
RangedLiteral.span field
RangedLiteral.owner field
