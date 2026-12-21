# voltaic 2 signature sidecar — generated, do not edit
sig_import : &[String] -> Result<(), String> ! fail String + io + mut at + mut cached + mut failed + mut imported + mut index + mut out + mut plain + mut refused + mut std_dir + mut std_only + diverge @ args shared
convert_files : &[PathBuf] -> &Path -> bool -> Result<(), String> ! fail String + io + mut refused + diverge @ files shared, target shared, plain shared
import_locked : &Path -> &Path -> bool -> Result<(), String> ! fail String + io + mut cached + mut failed + mut imported + diverge @ root shared, target shared, plain shared
convert_one : &Path -> &Path -> bool -> Result<String, String> ! fail String + io + diverge @ json shared, target shared, plain shared
read_crate : &Path -> bool -> Result<Crate, String> ! fail String + io @ json shared, plain owned
std_json_dir : Option<PathBuf> ! none + io
import_std : &Path -> &Path -> bool -> Result<String, String> ! fail String + io + mut at + diverge @ dir shared, target shared, plain shared
refusal : &str -> u64 -> bool -> String @ shown shared, found shared, plain owned
convert : &Crate -> Converted ! diverge @ krate shared
visit : &Crate -> Id -> &str -> &str -> u32 -> &mut Vec<(Id, String)> -> () ! diverge @ krate shared, id owned, prefix shared, named shared, depth shared, reached shared
joined : &str -> &str -> String @ prefix shared, name shared
rows_of : &Crate -> &Item -> &str -> &[(Id, String)] -> &str -> &[(String, String)] -> Vec<String> ! diverge @ krate shared, item shared, path shared, reached shared, crate_name shared, family shared
impl_rows : &Crate -> Id -> &[Id] -> &str -> &[(Id, String)] -> &str -> &[(String, String)] -> Vec<String> ! diverge @ krate owned, owner shared, impls shared, path shared, reached owned, crate_name owned, family owned
method_rows : &str -> &[(String, Option<String>, bool)] -> Vec<String> @ path shared, methods shared
method_text : &Crate -> &Function -> &[String] -> &str -> &[(Id, String)] -> &str -> &[(String, String)] -> Option<String> ! none + diverge @ krate owned, f shared, outer shared, self_text shared, reached owned, crate_name owned, family owned
is_from : &Crate -> &rustdoc_types::Path -> bool @ krate shared, named shared
converted_from : &Crate -> &rustdoc_types::Path -> &[(Id, String)] -> &str -> &[(String, String)] -> String ! diverge @ krate shared, named shared, reached shared, crate_name shared, family shared
is_for : Id -> &Type -> bool @ owner shared, __vlt_a1 shared
trait_reachable : &Crate -> &rustdoc_types::Path -> &[(Id, String)] -> bool @ krate shared, named shared, reached shared
is_generic_free : &Generics -> bool @ generics shared
is_lifetime : &GenericParamDefKind -> bool @ __vlt_a0 shared
variables_of : &Generics -> Option<Vec<String>> ! none @ generics shared
function_text : &Crate -> &Function -> &[String] -> Option<&str> -> &[(Id, String)] -> &str -> &[(String, String)] -> Option<String> ! none + diverge @ krate shared, f shared, outer shared, self_text shared, reached shared, crate_name shared, family shared
map_type : &Crate -> &Type -> &[String] -> Option<&str> -> &[(Id, String)] -> &str -> &[(String, String)] -> Option<String> ! none + diverge @ krate owned, t shared, variables owned, self_text owned, reached owned, crate_name owned, family owned
path_text : &Crate -> &rustdoc_types::Path -> &[String] -> Option<&str> -> &[(Id, String)] -> &str -> &[(String, String)] -> Option<String> ! none + diverge @ krate shared, p shared, variables shared, self_text shared, reached shared, crate_name shared, family shared
type_head : &Crate -> &rustdoc_types::Path -> &[(Id, String)] -> &str -> &[(String, String)] -> Option<String> ! none @ krate shared, p shared, reached shared, crate_name shared, family shared
is_primitive_for : &Crate -> Id -> &Type -> bool @ krate shared, owner shared, for_ shared
is_type_item : &Crate -> Id -> bool @ krate shared, id shared
is_type_kind : &ItemEnum -> bool @ __vlt_a0 shared
is_family : &str -> bool @ name shared
named_in : &str -> &str -> String @ crate_name shared, rel owned
canonical_std : &str -> String @ rel shared
convert_family : &[Crate] -> Converted ! mut at + diverge @ krates shared
std_version : &str -> String @ written shared
PRELUDE : &[&str]
LETTERS : &str
FAMILY : &[&str]
HIDDEN : &[&str]
Converted.name field
Converted.version field
Converted.text field
