# voltaic interface 1.0 — generated, do not edit
edition 4.0
is_literate : &Path -> bool @ path shared
is_voltaic : &Path -> bool @ path shared
is_sidecar : &Path -> bool @ path shared
sidecar_stem : &str -> String @ name shared
source_stem : &Path -> Option<String> ! none @ path shared
replace_suffix : &Path -> &str -> PathBuf @ path shared, ext owned
literate_twin : &Path -> Option<PathBuf> ! none @ path shared
clash : &Path -> Option<String> ! none @ path shared
voltaic_text : &Path -> String -> String ! mut end + mut first + mut i + mut k + mut last + mut open + diverge @ path shared, text owned
translate : &str -> String ! mut end + mut first + mut i + mut k + mut last + mut open + diverge @ text shared
code_blocks : &str -> Vec<(usize, usize)> ! mut i + mut open + diverge @ text shared
roles_of : &[&str] -> Vec<Role> ! mut open @ lines shared
inside : bool -> Role -> Role @ counted shared, role owned
fence_of : &str -> usize -> Option<(char, usize, String)> ! none @ trimmed shared, indent shared
closes : &str -> char -> usize -> bool @ trimmed shared, mark shared, least shared
counts : &str -> bool @ info shared
run_end : &[Role] -> usize -> usize ! mut end + diverge @ roles shared, start shared
marker_for : &[&str] -> &[Role] -> usize -> usize -> &str ! mut k + diverge @ lines shared, roles shared, start shared, end shared
opens_with_item : &[&str] -> &[Role] -> usize -> bool ! mut k + diverge @ lines shared, roles shared, start shared
documentable : &str -> bool @ line shared
prose_run : &[&str] -> &[Role] -> usize -> usize -> &str -> Vec<String> ! mut first + mut k + mut last + diverge @ lines shared, roles shared, start shared, end shared, marker shared
flush : Vec<String> -> Vec<String> ! diverge @ run shared
commented : &str -> &str -> bool -> String @ marker shared, line shared, bare shared
Role.Prose variant 0
Role.Bare variant 0
Role.Fence variant 0
Role.Code variant 0
hash vh1:fa1ea20b95c10c90bd8523c4f9960f59a1f9e17c7ac560019660cb088b4e93c1 Role
hash vh1:e0666e4c5a3b6ed98d0b8f754fc6e478dd8da089ca0ea387efb6b374831a704e is_literate
hash vh1:857f6751281f5511b9f0bd6586e0d904e58ccfa1a412d951e5e9ebc5285044e3 is_voltaic
hash vh1:5b54ef67166e413ef121a25f160af06f5c6951e03506d2af70f5c6bc89da06fa is_sidecar
hash vh1:015cd0a7b6158e2195d3bcde218a9f83612d1cb77226ec82f043590fb2442ad1 sidecar_stem
hash vh1:4429d99a5637fbe6e5702377a44bf5bbdd6b071d86aa00fa4b80350771e8a4b2 source_stem
hash vh1:0244badb339e75cbe237ca7705f08f459e75cc9f01c65b1fe0a0850b6cdd8fd1 replace_suffix
hash vh1:416be914cc9bfa61b8d446f1e7f8a349e727b6c2956cfca904a53c3ee7213c24 literate_twin
hash vh1:a95ed0bdaac0896d9c3c1e9e93926769c029084d50198d1480c20b16a4866265 clash
hash vh1:ebf8cd75a7e3225840399ce3aaa924f3ca4d355b0b70eb291005dea5afa8a5af voltaic_text
hash vh1:333f2395484c4867b3722ad5c7cd2b886b070fe883057ac13949bf49bc8d22dc translate
hash vh1:49a538f2ae5f729a4326708ac403230bd43f7f6dcc15ef9c6b4fb44de28390c4 code_blocks
hash vh1:12bf51fa4427002431c48a702503043a96c1c5162a4af0b9063f39cf57e7dfce counts
hash vh1:79bca47e585701bd6cf8cc1ff19fc59f39fddf067ee8c8673b5b63e4767866bf documentable
