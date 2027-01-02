# voltaic interface 1.0 — generated, do not edit
edition 4.0
lift : &str -> &Path -> Result<Lifted, String> ! fail String + mut absorbed + mut classes + mut data_classes + mut data_impl + mut data_reasons + mut data_text + mut from + mut impl_reasons + mut kept + mut lifted_impls @ source owned, path owned
lift_with : &str -> &Path -> bool -> Result<Lifted, String> ! fail String + mut absorbed + mut classes + mut data_classes + mut data_impl + mut data_reasons + mut data_text + mut from + mut impl_reasons + mut kept + mut lifted_impls @ source owned, path owned, verify owned
lift_as : &str -> &Path -> bool -> bool -> Result<Lifted, String> ! fail String + mut absorbed + mut classes + mut data_classes + mut data_impl + mut data_reasons + mut data_text + mut from + mut impl_reasons + mut kept + mut lifted_impls @ source shared, path shared, verify shared, idiomatic owned
attempt : &str -> &Path -> bool -> &syn::File -> &mut Vec<Option<String>> -> &mut Forced -> Result<Option<Lifted>, String> ! fail String + mut absorbed + mut changed + mut classes + mut data_classes + mut data_impl + mut data_reasons + mut data_text + mut done + mut forced + mut from + mut impl_reasons + mut kept + mut lifted_impls + mut moved @ source shared, path shared, verify shared, file shared, forced unique, state shared
finish : Rendered -> usize -> bool -> Option<String> -> &str -> Lifted @ rendered shared, count owned, verified owned, note owned, generated shared
narrow : &[(usize, usize, usize)] -> usize -> &mut Forced -> bool @ marks shared, offset shared, state shared
owner : &[(usize, usize, usize)] -> usize -> &[Option<String>] -> Option<usize> ! none @ regions shared, offset shared, forced shared
set_apart : &syn::File -> usize -> &mut Forced -> bool @ file shared, index shared, state shared
describe : &syn::Item -> String @ item shared
type_name : &syn::Item -> Option<String> ! none @ __vlt_a0 shared
render : &str -> &syn::File -> &[Option<String>] -> &Forced -> Result<Rendered, String> ! fail String + mut absorbed + mut classes + mut data_classes + mut data_impl + mut data_reasons + mut data_text + mut from + mut impl_reasons + mut kept + mut lifted_impls @ source shared, file shared, forced shared, stmts shared
first_impl : &syn::File -> &str -> Option<usize> ! none @ file shared, name shared
impl_named : &syn::Item -> &str -> bool @ __vlt_a0 shared, name shared
constructor_import : &syn::Item -> &[String] -> bool @ item shared, types shared
class_home : &syn::File -> &syn::ItemImpl -> Option<(String, Vec<(String, String)>)> ! none @ file shared, i shared
declares : &syn::Item -> &str -> bool @ __vlt_a0 shared, name shared
homed : &[ClassBlock] -> &str -> Vec<usize> @ classes shared, name shared
class_lines : &[ClassBlock] -> &[usize] -> Vec<String> @ classes shared, homes shared
class_hatches : &Option<(String, Vec<String>, Vec<Hatch>)> -> Vec<Hatch> @ __vlt_a0 shared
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
hash vh1:fac54ef8136a023402a2b1aa4aa12a8d8fe5aff23d548d492292ddc20acb4aa1 lift
hash vh1:917059ee8d858f1f7165cf88f5cbdf8f9d8f995f55e00751a70ed0b44bdd7057 lift_with
hash vh1:7fe0feac1c26676c8bd5a6f28b54ed8d6b4412c06c0676cd813de26bcb05ac99 lift_as
