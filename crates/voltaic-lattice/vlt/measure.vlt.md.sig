# voltaic interface 1.0 — generated, do not edit
edition 4.0
quantity_type : &UnitExpr -> &mut Store -> Ty @ unit shared, store shared
arithmetic : BinaryOp -> Ty -> Ty -> Span -> &mut Store -> Ty @ op owned, left owned, right owned, span owned, store owned
settled : &Ty -> &Ty -> &Ty -> bool -> &[Dimension] -> Vec<(Ty, Ty)> @ left shared, right shared, result shared, product shared, units shared
measured : &Ty -> &[Dimension] -> Option<(Dimension, Ty)> ! none @ ty shared, units shared
shaped : &Dimension -> Ty -> Ty @ dimension shared, number owned
binary_type : BinaryOp -> Ty -> Ty -> voltaic_ast::Span -> &mut Store -> Ty @ op shared, left owned, right owned, span shared, store shared
is_comparison : BinaryOp -> bool @ __vlt_a0 shared
is_arithmetic : BinaryOp -> bool @ __vlt_a0 shared
hash vh1:d5fb5a1f99feead0099b286aee215b059dd3a7ae4aca15dbda0875fd95e58f4d quantity_type
hash vh1:a76a70d0081d3f8dba815f6e6dcd26dfb7f6d870ece99019446c31d5442d0f0d arithmetic
hash vh1:c7ad4980a5a32215ead4ea36e817418224506ba49d89dd33c5e4010b75fee82b settled
hash vh1:aaec12eee53bd3630a65e9b151d2f984c826b01787ad232c91a2830ed438ffeb binary_type
