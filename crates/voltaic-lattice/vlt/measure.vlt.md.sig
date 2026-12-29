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
hash vh1:fe8e711d575dce66477249dad9a241f99acb3e906a20eddfa7b492386e4c16fa quantity_type
hash vh1:7a1485206cded9678704e8db3e650ec080b80767bc678d0f17836adb3bb3317d arithmetic
hash vh1:1b670173710f59787a57acb2275accfb8a6265f322bcf56c9ccb3930f6f48d83 settled
hash vh1:58abf80286125daf2ac9f723766d836148864c69116da25583a8ee6c7ab6af0e binary_type
