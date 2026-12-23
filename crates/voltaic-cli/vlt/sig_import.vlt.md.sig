# voltaic 2 signature sidecar — generated, do not edit
sig_import : &[String] -> Result<(), String> ! fail String + io + mut cached + mut failed + mut imported + mut index + mut out + mut plain + mut refused + mut std_dir + mut std_only + diverge @ args shared
convert_files : &[PathBuf] -> &Path -> bool -> Result<(), String> ! fail String + io + mut refused + diverge @ files shared, target shared, plain shared
import_locked : &Path -> &Path -> bool -> Result<(), String> ! fail String + io + mut cached + mut failed + mut imported + diverge @ root shared, target shared, plain shared
convert_one : &Path -> &Path -> bool -> Result<String, String> ! fail String + io + diverge @ json shared, target shared, plain shared
read_crate : &Path -> bool -> Result<Crate, String> ! fail String + io @ json shared, plain owned
std_json_dir : Option<PathBuf> ! none + io
import_std : &Path -> &Path -> bool -> Result<String, String> ! fail String + io @ dir shared, target shared, plain shared
refusal : &str -> u64 -> bool -> String @ shown shared, found shared, plain owned
convert : &Crate -> Converted ! diverge @ krate shared
visit : &Crate -> Id -> &str -> &str -> u32 -> &mut Vec<(Id, String)> -> () ! diverge @ krate shared, id owned, prefix shared, named shared, depth shared, reached shared
joined : &str -> &str -> String @ prefix shared, name shared
rows_of : &Crate -> &Item -> &str -> &[(Id, String)] -> &str -> (&[(String, String)], &[Provided]) -> Vec<String> @ krate shared, item shared, path shared, reached shared, crate_name shared, tables shared
impl_rows : &Crate -> Id -> &[Id] -> &str -> &[(Id, String)] -> &str -> (&[(String, String)], &[Provided]) -> Vec<String> @ krate shared, owner shared, impls shared, path shared, reached shared, crate_name shared, tables shared
provided_in : &Crate -> &[(Id, String)] -> &str -> &[(String, String)] -> Vec<(String, String, Option<String>)> @ krate shared, reached shared, crate_name shared, family shared
filled : &str -> &Own -> Option<String> ! none + mut text + diverge @ template shared, own shared
method_rows : &str -> &[Method] -> Vec<String> @ path shared, methods shared
positions_of : &Type -> Vec<String> @ for_ shared
PRELUDE : &[&str]
LETTERS : &str
CLOSURES : &[&str]
SELF_MARK : &str
Converted.name field
Converted.version field
Converted.text field
Own.text field
Own.assoc field
