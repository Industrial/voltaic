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
hash vh1:5eb938e0260436ec96d5bfdb299dad17d7cae95e001d336c143b62a02ef4d77c replace_suffix
hash vh1:0415b5883bcb377cb285feb17562aeaacddb2121f84fbc4e3e8cd108329c6cab literate_twin
hash vh1:bf09b3f7fc5f0e45a7fb761c6a9ef31d6ad48ca340b6ffcc93619a1fd106886e clash
hash vh1:cce583c67f8de66ede8cafe128d9171fe1f556bc8d877d7b7a1ec6288fd08e5c voltaic_text
hash vh1:c3700414aa4e1ac4dc5754c0c9e9f2e7904efe513775f6d8bf72ff26599710b2 translate
hash vh1:3b27859425db8de59a99f0822f658c69486afe389fef67cba0a42d8ada13d300 code_blocks
hash vh1:12bf51fa4427002431c48a702503043a96c1c5162a4af0b9063f39cf57e7dfce counts
hash vh1:124eedaca73066a118bd738d5460e2dc3bf226a3d6180dd150db94bbed971806 documentable
