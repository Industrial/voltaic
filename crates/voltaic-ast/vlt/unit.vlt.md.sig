# voltaic 2 signature sidecar — generated, do not edit
rust_name : UnitDecl -> String @ it shared
is_dimensionless : Dimension -> bool @ it shared
times : Dimension -> &Dimension -> Dimension @ it shared, other shared
over : Dimension -> &Dimension -> Dimension @ it shared, other shared
raised : Dimension -> i32 -> Dimension @ it shared, by owned
rust_name : Dimension -> String @ it shared
base : usize -> &str -> Dimension @ index owned, name shared
combined : &[Power] -> &[Power] -> i32 -> Dimension ! mut powers @ left shared, right shared, sign shared
spelled : Power -> i32 -> String @ it shared, count shared
capital : &str -> String @ name shared
UnitDecl.name field
UnitDecl.definition field
UnitDecl.dimension field
UnitDecl.visibility field
UnitDecl.span field
UnitDecl.leading field
UnitDecl.rust_name method
UnitExpr.text field
UnitExpr.factors field
UnitExpr.dimension field
UnitExpr.span field
UnitFactor.name field
UnitFactor.exponent field
Dimension.powers field
Dimension.is_dimensionless method
Dimension.times method
Dimension.over method
Dimension.raised method
Dimension.rust_name method
Dimension.base method
Dimension.combined method
Power.base field
Power.name field
Power.exponent field
Power.spelled method
