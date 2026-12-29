# voltaic interface 1.0 — generated, do not edit
edition 4.0
from_env : Skip ! io
rust_tokens : &str -> String ! mut at + mut depth + mut hashes + mut spaced + diverge @ text shared
is_doc_comment : &str -> bool @ piece shared
line_comment_end : &[char] -> usize -> usize ! mut at + diverge @ chars shared, start shared
block_comment_end : &[char] -> usize -> usize ! mut at + mut depth + diverge @ chars shared, start shared
quoted_end : &[char] -> usize -> usize ! mut at + diverge @ chars shared, start shared
character_at : &[char] -> usize -> bool @ chars shared, start shared
raw_string_end : &[char] -> usize -> Option<usize> ! none + mut at + mut hashes + diverge @ chars shared, start shared
closes : &[char] -> usize -> usize -> bool @ chars shared, from shared, hashes shared
skip_key : &str -> &Path -> Option<&Path> -> String ! io + mut at + mut depth + mut hashes + mut index + mut spaced + diverge @ emitted shared, source shared, project shared
put : &mut blake3::Hasher -> &[u8] -> () @ hasher shared, bytes shared
compiler_identity : String ! io
rustc_verbose : String ! io
package_files : &Path -> &Path -> Vec<PathBuf> ! io + mut index + diverge @ root shared, source shared
walk_package : &Path -> &mut Vec<PathBuf> -> () ! io + diverge @ dir shared, into shared
path_dependencies : &Path -> Vec<PathBuf> ! io @ root shared
skip_store : &Path -> PathBuf ! io @ source shared
record_path : &Path -> PathBuf ! io @ source shared
is_recorded : &Path -> &str -> bool ! io @ source shared, key shared
record : &Path -> &str -> () ! io @ source shared, key shared
NO_SKIP_VARIABLE : &str
SKIP_STORE_VARIABLE : &str
SKIP_ENVIRONMENT : &[&str]
Skip.from_env method
Skip.Allowed variant 0
Skip.Never variant 0
Skip.Verified variant 0
hash vh1:6f712039b5d31b7a1441581a407a37174e702afe72bb844b18961758e43fa2b4 NO_SKIP_VARIABLE
hash vh1:93aa127f2f79786673d2ceb8c5ddd3fdc2388d7c3c29840a700e8606d9ca25fa SKIP_STORE_VARIABLE
hash vh1:166da831a34a020d26c1ba65e9137792d6b65342148da6ab6da8d5484e50c641 SKIP_ENVIRONMENT
hash vh1:1a59ecf267dd0b75390b08ef8ab95dbc0e153ccdfab4675a09877fbac00a8929 Skip
hash vh1:0b498e3714861620aa2a445d70ab8958ecc6d15b6073327d457114c6fc66b804 Skip::from_env
hash vh1:340679588bcd5785b293d70b5176ac6b884ff4c7895ceaab9587ebb9dcf020a3 rust_tokens
hash vh1:bc86fbda561c8b9c7a114029aac42b6d51fabc118bc04fd86ebb20e1280d917b skip_key
hash vh1:cc8da7e41ade1bf2166cdc09ec81818300e74848b9ccffa2db7a1866942a06f5 package_files
hash vh1:4e2dbda55cc95ccc35d833427d570fe5b9822497062b2312d331d5e5a59aa4e2 skip_store
hash vh1:589886f20f12be5c5c2533aa2213af846290a60c5872ae104130cf4594cf8181 is_recorded
hash vh1:657166fddcdad21b1c568247afdbc1955d09a5c22cfeba004f1b0d017cb18c57 record
