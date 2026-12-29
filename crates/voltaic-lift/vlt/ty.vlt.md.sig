# voltaic interface 1.0 — generated, do not edit
edition 4.0
lift_type : &syn::Type -> Result<String, String> ! fail String + mut called + diverge @ ty shared
bounds : Vec<&syn::TypeParamBound> -> Result<String, String> ! fail String + mut called + diverge @ items shared
type_path : &syn::Path -> Result<String, String> ! fail String + mut called + diverge @ path shared
spine : &str -> String ! mut arrow + mut depth + mut last @ text shared
atom : &str -> String @ text shared
hash vh1:0b93397cc65cca18e3373d344dbeded71bcbd7bf8c3a37d4e94fe90e6919d0e4 lift_type
hash vh1:3f0852749dcbaba4cff03453ac7cfe057369a2eca3d0547d70ebdd9f0a0f00b4 type_path
hash vh1:c23891576a1594baa74bb5fc12592d41a737592768627bc94286f0758e139ce1 spine
hash vh1:489fbfb48e4952e862086d062225d0daa829546e1f50bd22d0ed36339cb40f60 atom
