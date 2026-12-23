# voltaic 2 signature sidecar — generated, do not edit
emit_unit_decl : &mut Sink<'_> -> &UnitDecl -> usize -> () @ out shared, decl shared, indent shared
emit_units : &mut Sink<'_> -> &[Dimension] -> () @ out shared, units shared
at_its_declaration : &Dimension -> bool @ unit shared
wrapper : &Dimension -> String @ unit shared
same_unit : &Dimension -> String @ unit shared
across : &Dimension -> &Dimension -> &[Dimension] -> String @ left shared, right shared, units shared
operator : &str -> &str -> &str -> Option<&str> -> &str -> &str -> String @ trait_name shared, method shared, name shared, rhs shared, output shared, body shared
assigning : &str -> &str -> &str -> &str -> bool -> String @ trait_name shared, method shared, name shared, spelled shared, same shared
