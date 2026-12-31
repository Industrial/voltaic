# voltaic interface 1.0 — generated, do not edit
edition 4.0
lift_type : &syn::Type -> Result<String, String> ! fail String + mut called + diverge @ ty shared
bounds : Vec<&syn::TypeParamBound> -> Result<String, String> ! fail String + mut called + diverge @ items shared
type_path : &syn::Path -> Result<String, String> ! fail String + mut called + diverge @ path shared
spine : &str -> String ! mut arrow + mut depth + mut last @ text shared
atom : &str -> String @ text shared
hash vh1:87e04d4ab2b14a6d14f1b1cd7f3eca2a0510909767c96034e5f585cc325d5cb4 lift_type
hash vh1:6e07bedd27e6cdfd9906e9912d896eadf9853198784cccd7c91af5862da0c353 type_path
hash vh1:c23891576a1594baa74bb5fc12592d41a737592768627bc94286f0758e139ce1 spine
hash vh1:489fbfb48e4952e862086d062225d0daa829546e1f50bd22d0ed36339cb40f60 atom
