# voltaic interface 1.0 — generated, do not edit
edition 4.0
function_ir : &str -> &str -> &Path -> Option<String> ! none + io + mut inside + mut rest + diverge @ source shared, name shared, scratch shared
module_ir : &str -> &str -> &Path -> Option<String> ! none + io + mut inside + mut rest + diverge @ source shared, name shared, scratch shared
function_asm : &str -> &str -> &Path -> Option<String> ! none + io + mut inside + mut rest + diverge @ source shared, name shared, scratch shared
compiled : &str -> &str -> &Path -> &str -> &str -> Option<String> ! none + io @ source shared, name shared, scratch shared, emit shared, extension shared
listing_of : &str -> &str -> String ! mut inside @ text shared, name shared
strip_asm_comment : &str -> &str @ line owned
labels_renamed : &str -> String ! mut rest + diverge @ listing owned
renamed_after : &str -> &str -> String ! mut rest + diverge @ listing shared, prefix shared
alpha_renamed : &str -> String ! mut rest + diverge @ body shared
body_of : &str -> &str -> String ! mut inside @ text shared, name shared
bodies_of : &str -> String ! mut inside @ text shared
mark_target : &str -> &str -> String @ source shared, name shared
strip_debug : &str -> &str @ line owned
hash vh1:df63d4feb683a5a7e45e67a544ab7bccb3fa778ed3163f8cc56127de9a1da5c7 function_ir
hash vh1:d360f5392b88a710b159a377a036818b9377ddaaa31e640a86fb3dd5d5612559 module_ir
hash vh1:27cca9266a018ceffabf11e886eb01745eaf61611ddb8c877b307c5d36a30083 function_asm
hash vh1:136abb52155eeff7ee55685e8d5b323b4c4f2725e26d77ab112c8fb8b325f6d4 compiled
hash vh1:bcbdd15dd00cdbb1ec7e86ef3ff8d256ecd2d8c9af5d76d241671ddac8705137 listing_of
hash vh1:c691e40b2a5b6e4a4e660568a11bdbd5576495b5b9a46b767ac7947d7093d9a9 strip_asm_comment
hash vh1:07ab888d25895b5df12dc2e60875826b993cceced1d05157ff0c72ffa6846acd labels_renamed
hash vh1:6c14204b6a964df5eb24c086e77b3c03881482f2ba7222629ae85d86d5b9f7db renamed_after
hash vh1:71de6008188f77d8ddfbe57192a0a30f4803e87cdee6b50dc2a7c2c79d4899e7 alpha_renamed
hash vh1:6020f42aef743f28f707d2171ecf1d4c67a13b7e0a22be732e78543579106a3b body_of
hash vh1:7a2a402224be13817682d0a50e50cf8c8b925b6d21f390764f7afe55d7ae060a bodies_of
hash vh1:13be57aad327a375155b402b52e873ad484e62fd891c12d5bc1ee0614235d174 mark_target
hash vh1:f6b6111f35550d5a5732ff76e126c23c58a6d8d67a3b4c629b038567456dca63 strip_debug
