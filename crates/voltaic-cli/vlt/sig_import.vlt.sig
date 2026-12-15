# voltaic 2 signature sidecar — generated, do not edit
sig_import : &[String] -> Result<(), String> ! fail String + io + mut cached + mut failed + mut imported + mut index + mut out + mut plain + mut refused + diverge @ args shared
convert_files : &[PathBuf] -> &Path -> bool -> Result<(), String> ! fail String + io + mut refused + diverge @ files shared, target shared, plain shared
import_locked : &Path -> &Path -> bool -> Result<(), String> ! fail String + io + mut cached + mut failed + mut imported + diverge @ root shared, target shared, plain shared
convert_one : &Path -> &Path -> bool -> Result<String, String> ! fail String + io + diverge @ json shared, target shared, plain owned
refusal : &str -> u64 -> bool -> String @ shown shared, found shared, plain owned
convert : &Crate -> Converted ! diverge @ krate shared
visit : &Crate -> Id -> &str -> &str -> u32 -> &mut Vec<(Id, String)> -> () ! diverge @ krate shared, id owned, prefix shared, named shared, depth shared, reached shared
joined : &str -> &str -> String @ prefix shared, name shared
rows_of : &Crate -> &Item -> &str -> &[(Id, String)] -> &str -> Vec<String> ! diverge @ krate shared, item shared, path shared, reached shared, crate_name shared
impl_rows : &Crate -> &[Id] -> &str -> &[(Id, String)] -> &str -> Vec<String> ! diverge @ krate shared, impls shared, path shared, reached shared, crate_name shared
is_generic_free : &Generics -> bool @ generics shared
is_lifetime : &GenericParamDefKind -> bool @ __vlt_a0 shared
variables_of : &Generics -> Option<Vec<String>> ! none @ generics shared
function_text : &Crate -> &Function -> &[String] -> Option<&str> -> &[(Id, String)] -> &str -> Option<String> ! none + diverge @ krate shared, f shared, outer shared, self_text shared, reached shared, crate_name shared
map_type : &Crate -> &Type -> &[String] -> Option<&str> -> &[(Id, String)] -> &str -> Option<String> ! none + diverge @ krate owned, t shared, variables owned, self_text owned, reached owned, crate_name owned
path_text : &Crate -> &rustdoc_types::Path -> &[String] -> Option<&str> -> &[(Id, String)] -> &str -> Option<String> ! none + diverge @ krate shared, p shared, variables shared, self_text shared, reached shared, crate_name shared
type_head : &Crate -> &rustdoc_types::Path -> &[(Id, String)] -> &str -> Option<String> ! none @ krate shared, p shared, reached shared, crate_name shared
is_type_item : &Crate -> Id -> bool @ krate shared, id shared
is_type_kind : &ItemEnum -> bool @ __vlt_a0 shared
PRELUDE : &[&str]
LETTERS : &str
Converted.name field
Converted.version field
Converted.text field
