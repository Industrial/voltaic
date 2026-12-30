# voltaic interface 1.0 — generated, do not edit
edition 4.0
lift : &str -> &Path -> Result<Lifted, String> ! fail String + mut absorbed + mut changed + mut data_impl + mut data_reasons + mut data_text + mut done + mut forced + mut from + mut impl_reasons + mut kept + mut lifted_impls + mut moved + mut round + diverge @ source owned, path owned
lift_with : &str -> &Path -> bool -> Result<Lifted, String> ! fail String + mut absorbed + mut changed + mut data_impl + mut data_reasons + mut data_text + mut done + mut forced + mut from + mut impl_reasons + mut kept + mut lifted_impls + mut moved + mut round + diverge @ source owned, path owned, verify owned
lift_as : &str -> &Path -> bool -> bool -> Result<Lifted, String> ! fail String + mut absorbed + mut changed + mut data_impl + mut data_reasons + mut data_text + mut done + mut forced + mut from + mut impl_reasons + mut kept + mut lifted_impls + mut moved + mut round + diverge @ source shared, path shared, verify shared, idiomatic owned
finish : Rendered -> usize -> bool -> Option<String> -> &str -> Lifted @ rendered shared, count owned, verified owned, note owned, generated shared
narrow : &[(usize, usize, usize)] -> usize -> &mut Forced -> bool @ marks shared, offset shared, state shared
owner : &[(usize, usize, usize)] -> usize -> &[Option<String>] -> Option<usize> ! none @ regions shared, offset shared, forced shared
describe : &syn::Item -> String @ item shared
type_name : &syn::Item -> Option<String> ! none @ __vlt_a0 shared
render : &str -> &syn::File -> &[Option<String>] -> &Forced -> Result<Rendered, String> ! fail String + mut absorbed + mut data_impl + mut data_reasons + mut data_text + mut from + mut impl_reasons + mut kept + mut lifted_impls @ source shared, file shared, forced shared, stmts shared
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
hash vh1:4736270f0bce2901c61b01517cc2108b44db8985d07e605fefda4e32652982d9 lift
hash vh1:f3685ed5d8627571ad690e4fa75a6b6c5fc9788f7d80eafd98f4cad9b7832eba lift_with
hash vh1:248b9ccc6410c34818eafbc38f9e4ba3b189c9b7bd61ed0ed5d58f2c6c7750bc lift_as
