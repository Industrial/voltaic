# voltaic interface 1.0 — generated, do not edit
edition 4.0
lift : &str -> &Path -> Result<Lifted, String> ! fail String + mut absorbed + mut changed + mut data_impl + mut data_reasons + mut data_text + mut done + mut forced + mut from + mut impl_reasons + mut kept + mut lifted_impls + mut marks + mut moved + mut regions + mut round + diverge @ source owned, path owned
lift_with : &str -> &Path -> bool -> Result<Lifted, String> ! fail String + mut absorbed + mut changed + mut data_impl + mut data_reasons + mut data_text + mut done + mut forced + mut from + mut impl_reasons + mut kept + mut lifted_impls + mut marks + mut moved + mut regions + mut round + diverge @ source owned, path owned, verify owned
lift_as : &str -> &Path -> bool -> bool -> Result<Lifted, String> ! fail String + mut absorbed + mut changed + mut data_impl + mut data_reasons + mut data_text + mut done + mut forced + mut from + mut impl_reasons + mut kept + mut lifted_impls + mut marks + mut moved + mut regions + mut round + diverge @ source shared, path shared, verify shared, idiomatic owned
finish : Rendered -> usize -> bool -> Option<String> -> &str -> Lifted @ rendered shared, count owned, verified owned, note owned, generated shared
narrow : &[(usize, usize, usize)] -> usize -> &mut Forced -> bool @ marks shared, offset shared, state shared
owner : &[(usize, usize, usize)] -> usize -> &[Option<String>] -> Option<usize> ! none @ regions shared, offset shared, forced shared
describe : &syn::Item -> String @ item shared
type_name : &syn::Item -> Option<String> ! none @ __vlt_a0 shared
render : &str -> &syn::File -> &[Option<String>] -> &Forced -> Result<Rendered, String> ! fail String + mut absorbed + mut data_impl + mut data_reasons + mut data_text + mut from + mut impl_reasons + mut kept + mut lifted_impls + mut marks + mut regions @ source shared, file shared, forced shared, stmts shared
first_impl : &syn::File -> &str -> Option<usize> ! none @ file shared, name shared
constructor_import : &syn::Item -> &[String] -> bool @ item shared, types shared
lift_item : &str -> &Forced -> &syn::Item -> &mut Vec<Hatch> -> Result<Vec<String>, String> ! fail String @ source owned, stmts owned, item shared, hatches owned
impl_hatches : &Option<(Members, Vec<Hatch>)> -> Vec<Hatch> @ __vlt_a0 shared
gap_text : &str -> Result<String, String> ! fail String @ gap shared
Lifted.text field
Lifted.hatches field
Lifted.items field
Lifted.kept field
Lifted.verified field
Lifted.note field
Lifted.generated field
Rendered.text field
Rendered.hatches field
Rendered.regions field
Rendered.marks field
Rendered.kept field
hash vh1:249fad62c48a3d446d086df7d499478ad1112d89184f076dd569753f91acaaa2 Lifted
hash vh1:2eaf1ff6a10281d7da49b5ad82658911fc278af91f25d1fc0dba2ad35ed5562b Rendered
hash vh1:a7cb77c8e8095f920ea1c2d9dbe844551f2921de646c3022928658416dd88489 lift
hash vh1:adc69a898103676702fa8e12912f8762e6b33fdf1027f1273f8620f977aa38c3 lift_with
hash vh1:1988afd4493e73e846595288d72ab81855ca152267a257e988a90a1a5fefa1a3 lift_as
