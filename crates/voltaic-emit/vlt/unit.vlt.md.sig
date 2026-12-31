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
hash vh1:bce7e0bf17de77d5557b3ca3ca5804297d3f01dc8ff95903cfa396254cd935e8 emit_unit_decl
hash vh1:6d2add83a006be96eaa9e2c8a9f1dfdde93d8ecb9b8d8a780d644f298096a55c emit_units
