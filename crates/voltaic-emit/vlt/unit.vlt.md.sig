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
hash vh1:9e73706ff955d186704a5fc8ec7789de9c4127fcc2d199db038facc2d0cc7023 emit_unit_decl
hash vh1:a54818213e3ba46f98c3e9eba28831e1af15e27f15e52ba55f1be8b387a728b7 emit_units
