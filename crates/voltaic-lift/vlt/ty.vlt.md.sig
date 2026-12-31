# voltaic interface 1.0 — generated, do not edit
edition 4.0
lift_type : &syn::Type -> Result<String, String> ! fail String + mut called + diverge @ ty shared
bounds : Vec<&syn::TypeParamBound> -> Result<String, String> ! fail String + mut called + diverge @ items shared
type_path : &syn::Path -> Result<String, String> ! fail String + mut called + diverge @ path shared
spine : &str -> String ! mut arrow + mut depth + mut last @ text shared
atom : &str -> String @ text shared
hash vh1:2748552b06232829e2c641818263bba93b82ebae9ba2cfb70f3314c8858f8ae2 lift_type
hash vh1:e8087276216983e11ec979052253742ef764f7939470c214094c44e6aac23127 type_path
hash vh1:be8c51f85737e4eca472313450358d51ab0165ff1cd0b84018c46003c17e4bf9 spine
hash vh1:489fbfb48e4952e862086d062225d0daa829546e1f50bd22d0ed36339cb40f60 atom
