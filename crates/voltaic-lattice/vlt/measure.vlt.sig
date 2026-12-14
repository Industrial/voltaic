# voltaic 2 signature sidecar — generated, do not edit
quantity_type : &UnitExpr -> &mut Store -> Ty @ unit shared, store shared
arithmetic : BinaryOp -> Ty -> Ty -> Span -> &mut Store -> Ty @ op owned, left owned, right owned, span owned, store owned
settled : &Ty -> &Ty -> &Ty -> bool -> &[Dimension] -> Vec<(Ty, Ty)> @ left shared, right shared, result shared, product shared, units shared
measured : &Ty -> &[Dimension] -> Option<(Dimension, Ty)> ! none @ ty shared, units shared
shaped : &Dimension -> Ty -> Ty @ dimension shared, number owned
