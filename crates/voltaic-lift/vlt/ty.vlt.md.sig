# voltaic interface 1.0 — generated, do not edit
edition 4.0
lift_type : &syn::Type -> Result<String, String> ! fail String + mut called + diverge @ ty shared
bounds : Vec<&syn::TypeParamBound> -> Result<String, String> ! fail String + mut called + diverge @ items shared
type_path : &syn::Path -> Result<String, String> ! fail String + mut called + diverge @ path shared
spine : &str -> String ! mut arrow + mut depth + mut last @ text shared
atom : &str -> String @ text shared
hash vh1:979880b3b1ae87678c4a017b61fb6f126d01d1dc86904d629ab0b5e5e6120df6 lift_type
hash vh1:2867ad114c3aa6421fa68327cbb689bab532b337508fda5088db9f83cdb50753 type_path
hash vh1:4151f3a597730b2abe03e94db0df3dca10c66e48e4b6b2c70f6023c852ccf1b6 spine
hash vh1:932949870c71ed96f7ad53b54535a6727b3f597972341f29b93797cbe0bee86f atom
