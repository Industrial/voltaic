# voltaic 2 signature sidecar — generated, do not edit
attach : &mut Program -> &[Requirement] -> Vec<Attached> ! mut ? + mut existing + mut param @ program shared, upstream owned
published_names : &[Requirement] -> Vec<(String, Vec<String>)> @ upstream shared
attach_items : &mut Vec<Item> -> Vec<(String, Vec<String>)> -> Vec<Attached> ! mut ? + mut existing + mut param @ items shared, known shared
receiver_of : &FnDecl -> Option<(usize, TypeExpr)> ! none @ f shared
requirement_names : &ClassDecl -> (String, Vec<String>) @ c shared
attaching_class : &[(String, Vec<String>)] -> &str -> Option<String> ! none @ classes shared, member shared
as_member : &mut FnDecl -> usize -> () ! mut ? + mut param @ decl shared, at shared
rename_receivers : &mut FnDecl -> &[String] -> () @ decl shared, binders shared
rename_site : &mut Expr -> &Rename -> () ! mut id @ e shared, rename shared
instance_of : Option<String> -> TypeExpr -> FnDecl -> InstanceDecl @ class_name shared, target shared, decl shared
Rename.binder field
Rename.shadowed field
Attached.at field
Attached.class_name field
Attached.target field
Attached.span field
