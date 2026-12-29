# voltaic interface 1.0 — generated, do not edit
edition 4.0
emit_unit_decl : &mut Sink<'_> -> &UnitDecl -> usize -> () @ out shared, decl shared, indent shared
emit_units : &mut Sink<'_> -> &[Dimension] -> () @ out shared, units shared
at_its_declaration : &Dimension -> bool @ unit shared
wrapper : &Dimension -> String @ unit shared
same_unit : &Dimension -> String @ unit shared
across : &Dimension -> &Dimension -> &[Dimension] -> String @ left shared, right shared, units shared
operator : &str -> &str -> &str -> Option<&str> -> &str -> &str -> String @ trait_name shared, method shared, name shared, rhs shared, output shared, body shared
assigning : &str -> &str -> &str -> &str -> bool -> String @ trait_name shared, method shared, name shared, spelled shared, same shared
hash vh1:627c20e37708c588cf261c0831f1bf58f17050be5039fa0bf43f8ecf6d91e150 emit_unit_decl
hash vh1:a81edc3e901f04a8671f6bc5aab8686169743a93194964286fdfb9cafaca4ec8 emit_units
